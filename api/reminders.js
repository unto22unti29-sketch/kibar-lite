const DAY_MS = 24 * 60 * 60 * 1000;

function send(res, status, body) {
  res.setHeader('Cache-Control', 'no-store, private');
  res.setHeader('Vary', 'Authorization');
  return res.status(status).json(body);
}

function apiError(message, status) {
  const error = new Error(message);
  error.status = status;
  return error;
}

async function supabaseGet(base, anonKey, token, path, params = {}) {
  const url = new URL(base + '/rest/v1/' + path);
  for (const [key, value] of Object.entries(params)) url.searchParams.set(key, value);
  const response = await fetch(url, {
    method: 'GET',
    headers: {
      apikey: anonKey,
      Authorization: 'Bearer ' + token,
      Accept: 'application/json',
    },
    signal: AbortSignal.timeout(12000),
    cache: 'no-store',
  });
  if (!response.ok) {
    const detail = await response.text().catch(() => '');
    console.error('KIBAR reminder Supabase read failed:', path, response.status, detail.slice(0, 500));
    throw apiError('Data reminder dari database operasional belum dapat dibaca.', 503);
  }
  return response.json();
}

async function readAll(base, anonKey, token, table, select, filters) {
  const rows = [];
  const pageSize = 1000;
  for (let offset = 0; offset < 10000; offset += pageSize) {
    const page = await supabaseGet(base, anonKey, token, table, {
      select,
      ...filters,
      order: 'created_at.desc',
      limit: String(pageSize),
      offset: String(offset),
    });
    rows.push(...(Array.isArray(page) ? page : []));
    if (!Array.isArray(page) || page.length < pageSize) return rows;
  }
  throw apiError('Data reminder melebihi batas pembacaan aman. Perlu pemeriksaan Admin.', 503);
}

async function authenticate(req) {
  const baseUrl = process.env.SUPABASE_URL;
  const anonKey = process.env.SUPABASE_ANON_KEY;
  if (!baseUrl || !anonKey) throw apiError('Authentication service is not configured', 503);

  const header = req.headers.authorization || '';
  const match = /^Bearer ([A-Za-z0-9._~-]+)$/.exec(header);
  if (!match || match[1].length > 8192) throw apiError('Authentication required', 401);

  const base = baseUrl.replace(/\/$/, '');
  const response = await fetch(base + '/auth/v1/user', {
    method: 'GET',
    headers: { apikey: anonKey, Authorization: 'Bearer ' + match[1] },
    signal: AbortSignal.timeout(8000),
    cache: 'no-store',
  });
  if (!response.ok) throw apiError('Invalid or expired session', 401);
  const user = await response.json();
  if (!user || typeof user.id !== 'string') throw apiError('Invalid authenticated identity', 401);

  const profiles = await supabaseGet(base, anonKey, match[1], 'profiles', {
    select: 'id,role,approval_status',
    id: 'eq.' + user.id,
    limit: '1',
  });
  const profile = Array.isArray(profiles) ? profiles[0] : null;
  const allowedRoles = new Set(['ADMIN', 'SUPERADMIN', 'PETUGAS', 'PETERNAK']);
  if (!profile || profile.id !== user.id || profile.approval_status !== 'APPROVED' || !allowedRoles.has(profile.role)) {
    throw apiError('Account is not approved for KIBAR access', 403);
  }
  return { id: profile.id, role: profile.role, token: match[1], base, anonKey };
}

function dateOnly(value) {
  const match = String(value || '').match(/^(\d{4})-(\d{2})-(\d{2})/);
  if (!match) return null;
  const date = new Date(Date.UTC(Number(match[1]), Number(match[2]) - 1, Number(match[3])));
  return Number.isNaN(date.getTime()) ? null : date;
}

function isoDate(date) {
  return date.toISOString().slice(0, 10);
}

function addCalendarMonths(value, months) {
  const date = dateOnly(value);
  if (!date) return null;
  const day = date.getUTCDate();
  const target = new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth() + months, 1));
  const lastDay = new Date(Date.UTC(target.getUTCFullYear(), target.getUTCMonth() + 1, 0)).getUTCDate();
  target.setUTCDate(Math.min(day, lastDay));
  return target;
}

function addDays(date, days) {
  if (!date) return null;
  return new Date(date.getTime() + days * DAY_MS);
}

function effectiveStatus(dueDate, today) {
  if (dueDate < today) return 'TERLAMBAT';
  if (dueDate === today) return 'HARI_INI';
  return 'AKAN_DATANG';
}

function animalIdentity(row) {
  if (row.animal_id) return 'id:' + row.animal_id;
  return [row.animal_name, row.farmer_name, row.district, row.village, row.dam_type || '']
    .map(value => String(value || '').trim().toLocaleLowerCase('id-ID')).join('|');
}

function latestByDate(rows, field) {
  return [...rows].sort((a, b) =>
    String(b[field] || '').localeCompare(String(a[field] || '')) ||
    String(b.created_at || '').localeCompare(String(a.created_at || ''))
  )[0] || null;
}

module.exports = async function handler(req, res) {
  if (req.method !== 'GET') {
    res.setHeader('Allow', 'GET');
    return send(res, 405, { error: 'Method not allowed' });
  }

  try {
    const identity = await authenticate(req);

    // Lightweight monitoring-only aggregate for administrative roles.
    // It deliberately returns per-Petugas counts, never operational animal actions.
    if (req.query?.view === 'admin-summary') {
      if (!['ADMIN', 'SUPERADMIN'].includes(identity.role)) {
        throw apiError('Admin reminder summary is restricted to ADMIN and SUPERADMIN', 403);
      }
      if (process.env.KIBAR_ADMIN_REMINDER_AGGREGATION_ENABLED === 'true' &&
          process.env.KIBAR_PERSISTED_REMINDERS_ENABLED === 'true') {
        const rows = await supabaseGet(identity.base, identity.anonKey, identity.token,
          'rpc/kibar_admin_reminder_summary', {});
        if (!Array.isArray(rows)) throw apiError('Invalid admin reminder summary response', 503);
        const items = rows.map(row => ({
          staff_id: row.staff_id,
          staff_name: row.staff_name || 'Petugas tanpa nama',
          reminder_type: row.reminder_type,
          pending_count: Number(row.pending_count || 0),
        })).filter(row => row.staff_id && ['PKB', 'KELAHIRAN'].includes(row.reminder_type));
        const summary = {
          total: items.reduce((sum, row) => sum + row.pending_count, 0),
          pkb: items.filter(row => row.reminder_type === 'PKB').reduce((sum, row) => sum + row.pending_count, 0),
          birth: items.filter(row => row.reminder_type === 'KELAHIRAN').reduce((sum, row) => sum + row.pending_count, 0),
        };
        return send(res, 200, { ok: true, source: 'database_aggregate', summary, items });
      }
      // Until the additive SQL is explicitly installed and both flags are enabled,
      // preserve the existing legacy response path rather than breaking the dashboard.
    }

    const scope = {};
    if (identity.role === 'PETUGAS') scope.created_by = 'eq.' + identity.id;
    if (identity.role === 'PETERNAK') scope.farmer_profile_id = 'eq.' + identity.id;

    // Admin report exports may request one approved Petugas context at a time.
    // This narrows the operational read without impersonating or changing the caller identity.
    const requestedStaffId = typeof req.query?.staff_id === 'string' ? req.query.staff_id.trim() : '';
    if (requestedStaffId) {
      if (!['ADMIN', 'SUPERADMIN'].includes(identity.role)) {
        throw apiError('Only ADMIN or SUPERADMIN may select a Petugas report scope', 403);
      }
      if (!/^[0-9a-f-]{36}$/i.test(requestedStaffId)) {
        throw apiError('Invalid Petugas selection', 400);
      }
      const selectedProfiles = await supabaseGet(identity.base, identity.anonKey, identity.token, 'profiles', {
        select: 'id,role,approval_status',
        id: 'eq.' + requestedStaffId,
        role: 'eq.PETUGAS',
        approval_status: 'eq.APPROVED',
        limit: '1',
      });
      if (!Array.isArray(selectedProfiles) || selectedProfiles.length !== 1 || selectedProfiles[0].id !== requestedStaffId) {
        throw apiError('Selected Petugas is unavailable or not approved', 403);
      }
      scope.created_by = 'eq.' + requestedStaffId;
    }

    // Reminder reads the same Supabase records used by manual IB, search, history and dashboard.
    // RLS remains active because every request carries the authenticated user's access token.
    const inseminations = await readAll(
      identity.base, identity.anonKey, identity.token, 'inseminations',
      'id,created_by,farmer_profile_id,animal_id,ib_date,animal_name,farmer_name,district,village,dam_type,created_at',
      scope
    );

    if (!inseminations.length) {
      return send(res, 200, { ok: true, source: 'supabase_operational_records', summary: { total: 0, pkb: 0, birth: 0, overdue: 0, today: 0, upcoming: 0, completed: 0, cancelled: 0 }, items: [] });
    }

    const ibIds = inseminations.map(row => row.id).filter(Boolean);
    const inFilter = 'in.(' + ibIds.join(',') + ')';

    // Shadow-read gate: legacy calculation remains the default and is the fallback on any stored-read error.
    if (process.env.KIBAR_PERSISTED_REMINDERS_ENABLED === 'true') {
      try {
        const storedRows = await readAll(
          identity.base, identity.anonKey, identity.token, 'kibar_service_reminders',
          'id,insemination_id,reminder_type,due_date,state,completed_record_id,cancelled_reason,created_at',
          { insemination_id: inFilter }
        );
        const ibById = new Map(inseminations.map(row => [row.id, row]));
        // Match the legacy API: latest IB is selected only within the caller's RLS-visible IB set.
        // This is essential when two petugas have separate records for the same permanent animal.
        const latestIbByAnimal = new Map();
        for (const row of inseminations) {
          const key = animalIdentity(row);
          const previous = latestIbByAnimal.get(key);
          if (!previous || String(row.ib_date) > String(previous.ib_date) ||
              (row.ib_date === previous.ib_date && String(row.created_at) > String(previous.created_at))) {
            latestIbByAnimal.set(key, row);
          }
        }
        const latestIbIds = new Set([...latestIbByAnimal.values()].map(row => row.id));
        const today = isoDate(new Date(Date.now() + 7 * 60 * 60 * 1000));
        const items = storedRows
          .filter(row => latestIbIds.has(row.insemination_id))
          .filter(row => !['DIBATALKAN', 'DIGANTIKAN'].includes(row.state))
          .flatMap(row => {
            const ib = ibById.get(row.insemination_id);
            if (!ib) return [];
            const completed = row.state === 'SELESAI';
            const dueDate = String(row.due_date || '').slice(0, 10);
            if (!dateOnly(dueDate)) return [];
            return [{
              id: (row.reminder_type === 'PKB' ? 'pkb:' : 'kelahiran:') + ib.id,
              insemination_id: ib.id,
              animal_id: ib.animal_id,
              reminder_type: row.reminder_type,
              due_date: dueDate,
              status: completed ? 'SELESAI' : null,
              effective_status: completed ? 'SELESAI' : effectiveStatus(dueDate, today),
              completed_record_id: row.completed_record_id || null,
              cancelled_reason: row.cancelled_reason || null,
              source_ib_date: ib.ib_date,
              animal_name: ib.animal_name,
              farmer_name: ib.farmer_name,
              district: ib.district,
              village: ib.village,
            }];
          });

        items.sort((a, b) => a.due_date.localeCompare(b.due_date) || a.reminder_type.localeCompare(b.reminder_type));
        const summary = {
          total: items.length,
          pkb: items.filter(x => x.reminder_type === 'PKB' && x.effective_status !== 'SELESAI').length,
          birth: items.filter(x => x.reminder_type === 'KELAHIRAN' && x.effective_status !== 'SELESAI').length,
          overdue: items.filter(x => x.effective_status === 'TERLAMBAT').length,
          today: items.filter(x => x.effective_status === 'HARI_INI').length,
          upcoming: items.filter(x => x.effective_status === 'AKAN_DATANG').length,
          completed: items.filter(x => x.effective_status === 'SELESAI').length,
          cancelled: 0,
        };
        return send(res, 200, { ok: true, source: 'persisted_service_reminders', summary, items });
      } catch (persistedError) {
        console.error('KIBAR persisted reminder read failed; using legacy calculation:', persistedError.message);
      }
    }

    const [pkbRows, birthRows] = await Promise.all([
      readAll(identity.base, identity.anonKey, identity.token, 'pkb_records',
        'id,insemination_id,created_by,exam_date,status,is_automatic,is_superseded,created_at',
        { insemination_id: inFilter }),
      readAll(identity.base, identity.anonKey, identity.token, 'birth_records',
        'id,insemination_id,created_by,birth_date,is_automatic,is_superseded,created_at',
        { insemination_id: inFilter }),
    ]);

    const pkbByIb = new Map();
    for (const row of pkbRows) {
      if (!pkbByIb.has(row.insemination_id)) pkbByIb.set(row.insemination_id, []);
      pkbByIb.get(row.insemination_id).push(row);
    }
    const birthsByIb = new Map();
    for (const row of birthRows) {
      if (!birthsByIb.has(row.insemination_id)) birthsByIb.set(row.insemination_id, []);
      birthsByIb.get(row.insemination_id).push(row);
    }

    // Newest IB per animal supersedes the older animal's pending schedule.
    const latestIbByAnimal = new Map();
    for (const row of inseminations) {
      const key = animalIdentity(row);
      const previous = latestIbByAnimal.get(key);
      if (!previous || String(row.ib_date) > String(previous.ib_date) ||
          (row.ib_date === previous.ib_date && String(row.created_at) > String(previous.created_at))) {
        latestIbByAnimal.set(key, row);
      }
    }

    const today = isoDate(new Date(Date.now() + 7 * 60 * 60 * 1000));
    const items = [];
    for (const ib of latestIbByAnimal.values()) {
      const pkbDue = addCalendarMonths(ib.ib_date, 4);
      if (!pkbDue) continue;
      const pkbRecords = (pkbByIb.get(ib.id) || []).filter(row => row.is_superseded !== true);
      const effectivePkb = latestByDate(pkbRecords, 'exam_date');
      const pkbDone = Boolean(effectivePkb);
      const pkbDueText = isoDate(pkbDue);
      items.push({
        id: 'pkb:' + ib.id,
        insemination_id: ib.id,
        animal_id: ib.animal_id,
        reminder_type: 'PKB',
        due_date: pkbDueText,
        status: pkbDone ? 'SELESAI' : null,
        effective_status: pkbDone ? 'SELESAI' : effectiveStatus(pkbDueText, today),
        completed_record_id: effectivePkb?.id || null,
        cancelled_reason: null,
        source_ib_date: ib.ib_date,
        animal_name: ib.animal_name,
        farmer_name: ib.farmer_name,
        district: ib.district,
        village: ib.village,
      });

      if (effectivePkb?.status !== 'POSITIF') continue;
      const birthDue = addDays(addCalendarMonths(ib.ib_date, 9), 12);
      if (!birthDue) continue;
      const birthRecords = (birthsByIb.get(ib.id) || []).filter(row => row.is_superseded !== true);
      const completedBirth = latestByDate(birthRecords, 'birth_date');
      const dueText = isoDate(birthDue);
      items.push({
        id: 'kelahiran:' + ib.id,
        insemination_id: ib.id,
        animal_id: ib.animal_id,
        reminder_type: 'KELAHIRAN',
        due_date: dueText,
        status: completedBirth ? 'SELESAI' : null,
        effective_status: completedBirth ? 'SELESAI' : effectiveStatus(dueText, today),
        completed_record_id: completedBirth?.id || null,
        cancelled_reason: null,
        source_ib_date: ib.ib_date,
        animal_name: ib.animal_name,
        farmer_name: ib.farmer_name,
        district: ib.district,
        village: ib.village,
      });
    }

    items.sort((a, b) => a.due_date.localeCompare(b.due_date) || a.reminder_type.localeCompare(b.reminder_type));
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
    return send(res, 200, { ok: true, source: 'supabase_operational_records', summary, items });
  } catch (error) {
    const status = Number.isInteger(error.status) ? error.status : 503;
    if (status >= 500) console.error('KIBAR reminders API failure:', error.message);
    return send(res, status, {
      error: status === 401 || status === 403 ? error.message : 'Reminder service temporarily unavailable',
    });
  }
};
