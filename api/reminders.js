const { Pool } = require('pg');

let pool;
function getPool() {
  if (!process.env.NEON_DATABASE_URL) throw new Error('NEON_DATABASE_URL is not configured');
  if (!pool) {
    pool = new Pool({
      connectionString: process.env.NEON_DATABASE_URL,
      max: 3,
      idleTimeoutMillis: 10000,
      connectionTimeoutMillis: 8000,
      application_name: 'kibar-81a-reminders-api',
      ssl: { rejectUnauthorized: true },
    });
  }
  return pool;
}

function send(res, status, body) {
  res.setHeader('Cache-Control', 'no-store, private');
  res.setHeader('Vary', 'Authorization');
  return res.status(status).json(body);
}

async function authenticate(req) {
  const supabaseUrl = process.env.SUPABASE_URL;
  const anonKey = process.env.SUPABASE_ANON_KEY;
  const serviceKey = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!supabaseUrl || !anonKey || !serviceKey) {
    const error = new Error('Authentication service is not configured');
    error.status = 503;
    throw error;
  }

  const header = req.headers.authorization || '';
  const match = /^Bearer ([A-Za-z0-9._~-]+)$/.exec(header);
  if (!match || match[1].length > 8192) {
    const error = new Error('Authentication required');
    error.status = 401;
    throw error;
  }

  const base = supabaseUrl.replace(/\/$/, '');
  const authResponse = await fetch(base + '/auth/v1/user', {
    method: 'GET',
    headers: { apikey: anonKey, Authorization: 'Bearer ' + match[1] },
    signal: AbortSignal.timeout(8000),
  });
  if (!authResponse.ok) {
    const error = new Error('Invalid or expired session');
    error.status = 401;
    throw error;
  }
  const user = await authResponse.json();
  if (!user || typeof user.id !== 'string') {
    const error = new Error('Invalid authenticated identity');
    error.status = 401;
    throw error;
  }

  const profileUrl = new URL(base + '/rest/v1/profiles');
  profileUrl.searchParams.set('id', 'eq.' + user.id);
  profileUrl.searchParams.set('select', 'id,role,approval_status');
  profileUrl.searchParams.set('limit', '1');
  const profileResponse = await fetch(profileUrl, {
    headers: {
      apikey: serviceKey,
      Authorization: 'Bearer ' + serviceKey,
    },
    signal: AbortSignal.timeout(8000),
  });
  if (!profileResponse.ok) {
    const error = new Error('Unable to verify application profile');
    error.status = 503;
    throw error;
  }
  const profiles = await profileResponse.json();
  const profile = Array.isArray(profiles) ? profiles[0] : null;
  const allowedRoles = new Set(['ADMIN', 'SUPERADMIN', 'PETUGAS', 'PETERNAK']);
  if (!profile || profile.id !== user.id || profile.approval_status !== 'APPROVED' || !allowedRoles.has(profile.role)) {
    const error = new Error('Account is not approved for KIBAR access');
    error.status = 403;
    throw error;
  }
  return { id: profile.id, role: profile.role };
}

module.exports = async function handler(req, res) {
  if (req.method !== 'GET') {
    res.setHeader('Allow', 'GET');
    return send(res, 405, { error: 'Method not allowed' });
  }

  let client;
  try {
    const identity = await authenticate(req);
    const db = getPool();
    client = await db.connect();
    await client.query('BEGIN READ ONLY');
    await client.query('SET LOCAL ROLE kibar_app_runtime');
    await client.query("SELECT set_config('app.user_id', $1, true), set_config('app.role', $2, true)", [identity.id, identity.role]);

    const result = await client.query(
      `SELECT
         r.id,
         r.insemination_id,
         r.animal_id,
         r.reminder_type,
         r.due_date,
         r.status,
         CASE
           WHEN r.status IN ('SELESAI'::reminder_status, 'DIBATALKAN'::reminder_status) THEN r.status::text
           WHEN r.due_date < (now() AT TIME ZONE 'Asia/Jakarta')::date THEN 'TERLAMBAT'
           WHEN r.due_date = (now() AT TIME ZONE 'Asia/Jakarta')::date THEN 'HARI_INI'
           ELSE 'AKAN_DATANG'
         END AS effective_status,
         r.completed_record_id,
         r.cancelled_reason,
         r.source_ib_date,
         i.animal_name,
         i.farmer_name,
         i.district,
         i.village
       FROM service_reminders r
       JOIN inseminations i ON i.id = r.insemination_id
       ORDER BY r.due_date ASC, r.created_at ASC
       LIMIT 500`
    );
    await client.query('COMMIT');

    const items = result.rows;
    const summary = {
      total: items.length,
      pkb: items.filter(x => x.reminder_type === 'PKB' && !['SELESAI', 'DIBATALKAN'].includes(x.effective_status)).length,
      birth: items.filter(x => x.reminder_type === 'KELAHIRAN' && !['SELESAI', 'DIBATALKAN'].includes(x.effective_status)).length,
      overdue: items.filter(x => x.effective_status === 'TERLAMBAT').length,
      today: items.filter(x => x.effective_status === 'HARI_INI').length,
      upcoming: items.filter(x => x.effective_status === 'AKAN_DATANG').length,
      completed: items.filter(x => x.effective_status === 'SELESAI').length,
      cancelled: items.filter(x => x.effective_status === 'DIBATALKAN').length,
    };
    return send(res, 200, { ok: true, summary, items });
  } catch (error) {
    if (client) {
      try { await client.query('ROLLBACK'); } catch (_) {}
    }
    const status = Number.isInteger(error.status) ? error.status : 503;
    if (status >= 500) console.error('KIBAR reminders API failure:', error.message);
    return send(res, status, {
      error: status === 401 || status === 403 ? error.message : 'Reminder service temporarily unavailable',
    });
  } finally {
    if (client) client.release();
  }
};
