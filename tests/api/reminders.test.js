const test = require('node:test');
const assert = require('node:assert/strict');
const handler = require('../../api/reminders');

function responseRecorder() {
  return {
    headers: {},
    statusCode: 200,
    body: null,
    setHeader(name, value) { this.headers[name] = value; },
    status(code) { this.statusCode = code; return this; },
    json(value) { this.body = value; return this; },
  };
}

test('reminders API rejects unsupported methods', async () => {
  const res = responseRecorder();
  await handler({ method: 'POST', headers: {} }, res);
  assert.equal(res.statusCode, 405);
  assert.equal(res.headers.Allow, 'GET');
  assert.equal(res.body.error, 'Method not allowed');
});

test('reminders API fails closed when server credentials are absent', async (t) => {
  const keys = ['NEON_DATABASE_URL', 'SUPABASE_URL', 'SUPABASE_ANON_KEY'];
  const previous = Object.fromEntries(keys.map(key => [key, process.env[key]]));
  for (const key of keys) delete process.env[key];
  t.after(() => {
    for (const key of keys) {
      if (previous[key] === undefined) delete process.env[key];
      else process.env[key] = previous[key];
    }
  });
  const res = responseRecorder();
  await handler({ method: 'GET', headers: {} }, res);
  assert.equal(res.statusCode, 503);
  assert.equal(res.body.error, 'Reminder service temporarily unavailable');
  assert.match(res.headers['Cache-Control'], /no-store/);
});

test('reminders API rejects missing bearer token', async (t) => {
  const keys = ['SUPABASE_URL', 'SUPABASE_ANON_KEY'];
  const previous = Object.fromEntries(keys.map(key => [key, process.env[key]]));
  process.env.SUPABASE_URL = 'https://example.supabase.co';
  process.env.SUPABASE_ANON_KEY = 'test-anon-key';
  process.env.SUPABASE_SERVICE_ROLE_KEY = 'test-service-key';
  t.after(() => {
    for (const key of keys) {
      if (previous[key] === undefined) delete process.env[key];
      else process.env[key] = previous[key];
    }
  });
  const res = responseRecorder();
  await handler({ method: 'GET', headers: {} }, res);
  assert.equal(res.statusCode, 401);
  assert.equal(res.body.error, 'Authentication required');
});

function mockResponse(data, status = 200) {
  return new Response(JSON.stringify(data), { status, headers: { 'content-type': 'application/json' } });
}

async function invokeWithSupabase(fixtures) {
  const originalFetch = global.fetch;
  const requested = [];
  global.fetch = async (url) => {
    const parsed = new URL(url);
    requested.push(parsed);
    if (parsed.pathname === '/auth/v1/user') return mockResponse({ id: 'petugas-1' });
    const table = parsed.pathname.split('/').pop();
    if (table === 'profiles') return mockResponse([{ id: 'petugas-1', role: 'PETUGAS', approval_status: 'APPROVED' }]);
    if (Object.prototype.hasOwnProperty.call(fixtures, table)) return mockResponse(fixtures[table]);
    throw new Error('Unexpected data source: ' + parsed.href);
  };
  const res = responseRecorder();
  try {
    await handler({ method: 'GET', headers: { authorization: 'Bearer test-token' } }, res);
  } finally {
    global.fetch = originalFetch;
  }
  return { statusCode: res.statusCode, body: res.body, requested };
}

test('reminders derive from operational Supabase IB, PKB and birth records', async (t) => {
  const oldUrl = process.env.SUPABASE_URL, oldKey = process.env.SUPABASE_ANON_KEY;
  process.env.SUPABASE_URL = 'https://example.supabase.co';
  process.env.SUPABASE_ANON_KEY = 'test-anon-key';
  t.after(() => { if (oldUrl === undefined) delete process.env.SUPABASE_URL; else process.env.SUPABASE_URL = oldUrl; if (oldKey === undefined) delete process.env.SUPABASE_ANON_KEY; else process.env.SUPABASE_ANON_KEY = oldKey; });
  const { statusCode, body, requested } = await invokeWithSupabase({
    inseminations: [{ id: 'ib-1', created_by: 'petugas-1', animal_id: 'animal-1', ib_date: '2026-12-18', animal_name: 'Ternak Kipas', farmer_name: 'Peternak Uji Mariam', district: 'Tuban', village: 'Desa Uji', dam_type: 'Sapi', created_at: '2026-12-18T09:00:00Z' }],
    pkb_records: [{ id: 'pkb-1', insemination_id: 'ib-1', created_by: 'petugas-1', exam_date: '2027-04-18', status: 'POSITIF', is_automatic: false, is_superseded: false, created_at: '2027-04-18T02:00:00Z' }],
    birth_records: [],
  });
  assert.equal(statusCode, 200);
  assert.equal(body.source, 'supabase_operational_records');
  assert.equal(body.items.length, 2);
  assert.equal(body.items.find(x => x.reminder_type === 'PKB').effective_status, 'SELESAI');
  assert.equal(body.items.find(x => x.reminder_type === 'KELAHIRAN').due_date, '2027-09-30');
  assert.ok(requested.every(url => url.hostname === 'example.supabase.co'));
});

test('newest IB supersedes older animal reminders', async (t) => {
  const oldUrl = process.env.SUPABASE_URL, oldKey = process.env.SUPABASE_ANON_KEY;
  process.env.SUPABASE_URL = 'https://example.supabase.co';
  process.env.SUPABASE_ANON_KEY = 'test-anon-key';
  t.after(() => { if (oldUrl === undefined) delete process.env.SUPABASE_URL; else process.env.SUPABASE_URL = oldUrl; if (oldKey === undefined) delete process.env.SUPABASE_ANON_KEY; else process.env.SUPABASE_ANON_KEY = oldKey; });
  const { statusCode, body } = await invokeWithSupabase({
    inseminations: [
      { id: 'ib-old', created_by: 'petugas-1', animal_id: 'animal-1', ib_date: '2026-01-01', animal_name: 'Sapi A', farmer_name: 'Peternak A', district: 'Tuban', village: 'Desa A', created_at: '2026-01-01T00:00:00Z' },
      { id: 'ib-new', created_by: 'petugas-1', animal_id: 'animal-1', ib_date: '2026-12-18', animal_name: 'Sapi A', farmer_name: 'Peternak A', district: 'Tuban', village: 'Desa A', created_at: '2026-12-18T00:00:00Z' },
    ],
    pkb_records: [{ id: 'pkb-old', insemination_id: 'ib-old', created_by: 'petugas-1', exam_date: '2026-05-01', status: 'POSITIF', is_superseded: false, created_at: '2026-05-01T00:00:00Z' }],
    birth_records: [],
  });
  assert.equal(statusCode, 200);
  assert.equal(body.items.length, 1);
  assert.equal(body.items[0].insemination_id, 'ib-new');
  assert.equal(body.items[0].reminder_type, 'PKB');
});


test('ADMIN reminder export scope is narrowed to one approved Petugas without impersonation', async (t) => {
  const oldUrl = process.env.SUPABASE_URL, oldKey = process.env.SUPABASE_ANON_KEY;
  process.env.SUPABASE_URL = 'https://example.supabase.co';
  process.env.SUPABASE_ANON_KEY = 'test-anon-key';
  t.after(() => {
    if (oldUrl === undefined) delete process.env.SUPABASE_URL; else process.env.SUPABASE_URL = oldUrl;
    if (oldKey === undefined) delete process.env.SUPABASE_ANON_KEY; else process.env.SUPABASE_ANON_KEY = oldKey;
  });
  const adminId = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  const staffId = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  const requested = [];
  const originalFetch = global.fetch;
  global.fetch = async (url) => {
    const parsed = new URL(url); requested.push(parsed);
    if (parsed.pathname === '/auth/v1/user') return mockResponse({ id: adminId });
    const table = parsed.pathname.split('/').pop();
    if (table === 'profiles' && parsed.searchParams.get('id') === 'eq.' + adminId) {
      return mockResponse([{ id: adminId, role: 'ADMIN', approval_status: 'APPROVED' }]);
    }
    if (table === 'profiles' && parsed.searchParams.get('id') === 'eq.' + staffId) {
      return mockResponse([{ id: staffId, role: 'PETUGAS', approval_status: 'APPROVED' }]);
    }
    if (table === 'inseminations') {
      assert.equal(parsed.searchParams.get('created_by'), 'eq.' + staffId);
      return mockResponse([{ id: 'ib-selected', created_by: staffId, animal_id: 'animal-selected', ib_date: '2026-12-01', animal_name: 'Sapi Terpilih', farmer_name: 'Peternak Terpilih', district: 'Tuban', village: 'Desa Uji', created_at: '2026-12-01T00:00:00Z' }]);
    }
    if (table === 'pkb_records' || table === 'birth_records' || table === 'animals') return mockResponse([]);
    throw new Error('Unexpected data source: ' + parsed.href);
  };
  const res = responseRecorder();
  try {
    await handler({ method: 'GET', query: { staff_id: staffId }, headers: { authorization: 'Bearer admin-token' } }, res);
  } finally {
    global.fetch = originalFetch;
  }
  assert.equal(res.statusCode, 200);
  assert.equal(res.body.ok, true);
  assert.equal(res.body.items.length, 1);
  assert.equal(res.body.items[0].insemination_id, 'ib-selected');
  assert.ok(requested.some(url => url.pathname.endsWith('/inseminations') && url.searchParams.get('created_by') === 'eq.' + staffId));
});


test('ADMIN aggregate mode returns per-Petugas counts from one database RPC without loading animal rows', async (t) => {
  const oldUrl = process.env.SUPABASE_URL, oldKey = process.env.SUPABASE_ANON_KEY;
  const oldPersisted = process.env.KIBAR_PERSISTED_REMINDERS_ENABLED;
  const oldAggregate = process.env.KIBAR_ADMIN_REMINDER_AGGREGATION_ENABLED;
  process.env.SUPABASE_URL = 'https://example.supabase.co';
  process.env.SUPABASE_ANON_KEY = 'test-anon-key';
  process.env.KIBAR_PERSISTED_REMINDERS_ENABLED = 'true';
  process.env.KIBAR_ADMIN_REMINDER_AGGREGATION_ENABLED = 'true';
  t.after(() => {
    if (oldUrl === undefined) delete process.env.SUPABASE_URL; else process.env.SUPABASE_URL = oldUrl;
    if (oldKey === undefined) delete process.env.SUPABASE_ANON_KEY; else process.env.SUPABASE_ANON_KEY = oldKey;
    if (oldPersisted === undefined) delete process.env.KIBAR_PERSISTED_REMINDERS_ENABLED; else process.env.KIBAR_PERSISTED_REMINDERS_ENABLED = oldPersisted;
    if (oldAggregate === undefined) delete process.env.KIBAR_ADMIN_REMINDER_AGGREGATION_ENABLED; else process.env.KIBAR_ADMIN_REMINDER_AGGREGATION_ENABLED = oldAggregate;
  });
  const adminId = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  const requested = [];
  const originalFetch = global.fetch;
  global.fetch = async (url) => {
    const parsed = new URL(url); requested.push(parsed);
    if (parsed.pathname === '/auth/v1/user') return mockResponse({ id: adminId });
    if (parsed.pathname.endsWith('/profiles')) return mockResponse([{ id: adminId, role: 'ADMIN', approval_status: 'APPROVED' }]);
    if (parsed.pathname.endsWith('/rpc/kibar_admin_reminder_summary')) {
      return mockResponse([
        { staff_id: 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', staff_name: 'Rahman', reminder_type: 'PKB', pending_count: 12 },
        { staff_id: 'cccccccc-cccc-4ccc-8ccc-cccccccccccc', staff_name: 'Siti', reminder_type: 'KELAHIRAN', pending_count: 7 },
      ]);
    }
    throw new Error('Unexpected data read in aggregate mode: ' + parsed.href);
  };
  const res = responseRecorder();
  try {
    await handler({ method: 'GET', query: { view: 'admin-summary' }, headers: { authorization: 'Bearer admin-token' } }, res);
  } finally {
    global.fetch = originalFetch;
  }
  assert.equal(res.statusCode, 200);
  assert.equal(res.body.source, 'database_aggregate');
  assert.equal(res.body.summary.pkb, 12);
  assert.equal(res.body.summary.birth, 7);
  assert.equal(res.body.items.length, 2);
  assert.equal(requested.filter(url => url.pathname.endsWith('/rpc/kibar_admin_reminder_summary')).length, 1);
  assert.ok(!requested.some(url => /inseminations|pkb_records|birth_records/.test(url.pathname)));
});
