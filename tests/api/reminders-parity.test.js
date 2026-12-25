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

function jsonResponse(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'content-type': 'application/json' },
  });
}

async function invoke({ userId = 'petugas-a', role = 'PETUGAS', inseminations = [], pkbRecords = [], birthRecords = [], persistedEnabled = false, persistedRows = [], persistedError = false }) {
  const oldUrl = process.env.SUPABASE_URL;
  const oldKey = process.env.SUPABASE_ANON_KEY;
  const oldFetch = global.fetch;
  const oldPersistedFlag = process.env.KIBAR_PERSISTED_REMINDERS_ENABLED;
  process.env.SUPABASE_URL = 'https://kibar-test.supabase.co';
  process.env.SUPABASE_ANON_KEY = 'test-anon-key';
  process.env.KIBAR_PERSISTED_REMINDERS_ENABLED = persistedEnabled ? 'true' : 'false';

  const requested = [];
  global.fetch = async (url) => {
    const parsed = new URL(url);
    requested.push(parsed);
    if (parsed.pathname === '/auth/v1/user') return jsonResponse({ id: userId });
    const table = parsed.pathname.split('/').pop();
    if (table === 'profiles') {
      return jsonResponse([{ id: userId, role, approval_status: 'APPROVED' }]);
    }
    if (table === 'inseminations') {
      let rows = inseminations;
      const owner = parsed.searchParams.get('created_by');
      if (owner?.startsWith('eq.')) rows = rows.filter(row => row.created_by === owner.slice(3));
      const farmer = parsed.searchParams.get('farmer_profile_id');
      if (farmer?.startsWith('eq.')) rows = rows.filter(row => row.farmer_profile_id === farmer.slice(3));
      return jsonResponse(rows);
    }
    if (table === 'kibar_service_reminders') {
      if (persistedError) return jsonResponse({ error: 'table unavailable' }, 503);
      const inValue = parsed.searchParams.get('insemination_id') || '';
      const ids = inValue.startsWith('in.(') && inValue.endsWith(')')
        ? inValue.slice(4, -1).split(',').filter(Boolean)
        : [];
      return jsonResponse(persistedRows.filter(row => ids.includes(row.insemination_id)));
    }
    if (table === 'pkb_records' || table === 'birth_records') {
      const inValue = parsed.searchParams.get('insemination_id') || '';
      const ids = inValue.startsWith('in.(') && inValue.endsWith(')')
        ? inValue.slice(4, -1).split(',').filter(Boolean)
        : [];
      const rows = table === 'pkb_records' ? pkbRecords : birthRecords;
      return jsonResponse(rows.filter(row => ids.includes(row.insemination_id)));
    }
    throw new Error('Unexpected Supabase endpoint: ' + parsed.href);
  };

  const res = responseRecorder();
  try {
    await handler({ method: 'GET', headers: { authorization: 'Bearer test-token' } }, res);
    return { statusCode: res.statusCode, body: res.body, requested };
  } finally {
    global.fetch = oldFetch;
    if (oldUrl === undefined) delete process.env.SUPABASE_URL;
    else process.env.SUPABASE_URL = oldUrl;
    if (oldKey === undefined) delete process.env.SUPABASE_ANON_KEY;
    else process.env.SUPABASE_ANON_KEY = oldKey;
    if (oldPersistedFlag === undefined) delete process.env.KIBAR_PERSISTED_REMINDERS_ENABLED;
    else process.env.KIBAR_PERSISTED_REMINDERS_ENABLED = oldPersistedFlag;
  }
}

const baseIb = (id, animalId, date = '2026-01-10', createdBy = 'petugas-a') => ({
  id, animal_id: animalId, created_by: createdBy, farmer_profile_id: null,
  ib_date: date, animal_name: 'Induk A', farmer_name: 'Peternak A',
  district: 'Tuban', village: 'Desa A', dam_type: 'Sapi',
  created_at: date + 'T08:00:00Z',
});

test('latest non-superseded NEGATIF PKB prevents birth reminder even if an older PKB was POSITIF', async () => {
  const result = await invoke({
    inseminations: [baseIb('ib-a', 'animal-a')],
    pkbRecords: [
      { id: 'pkb-old', insemination_id: 'ib-a', exam_date: '2026-05-10', status: 'POSITIF', is_superseded: true, created_at: '2026-05-10T00:00:00Z' },
      { id: 'pkb-new', insemination_id: 'ib-a', exam_date: '2026-06-10', status: 'NEGATIF', is_superseded: false, created_at: '2026-06-10T00:00:00Z' },
    ],
  });
  assert.equal(result.statusCode, 200);
  assert.equal(result.body.items.filter(item => item.reminder_type === 'PKB').length, 1);
  assert.equal(result.body.items.some(item => item.reminder_type === 'KELAHIRAN'), false);
  assert.equal(result.body.items[0].completed_record_id, 'pkb-new');
});

test('non-superseded birth record completes the birth reminder while superseded birth rows are ignored', async () => {
  const result = await invoke({
    inseminations: [baseIb('ib-a', 'animal-a')],
    pkbRecords: [
      { id: 'pkb-positive', insemination_id: 'ib-a', exam_date: '2026-05-10', status: 'POSITIF', is_superseded: false, created_at: '2026-05-10T00:00:00Z' },
    ],
    birthRecords: [
      { id: 'birth-old', insemination_id: 'ib-a', birth_date: '2026-10-01', is_superseded: true, created_at: '2026-10-01T00:00:00Z' },
      { id: 'birth-manual', insemination_id: 'ib-a', birth_date: '2026-10-15', is_automatic: false, is_superseded: false, created_at: '2026-10-15T00:00:00Z' },
    ],
  });
  assert.equal(result.statusCode, 200);
  const birth = result.body.items.find(item => item.reminder_type === 'KELAHIRAN');
  assert.ok(birth);
  assert.equal(birth.effective_status, 'SELESAI');
  assert.equal(birth.completed_record_id, 'birth-manual');
});

test('PETUGAS reminder API scopes parent IBs to the authenticated officer before reading child records', async () => {
  const result = await invoke({
    userId: 'petugas-a',
    role: 'PETUGAS',
    inseminations: [
      baseIb('ib-a', 'animal-a', '2026-01-10', 'petugas-a'),
      baseIb('ib-b', 'animal-b', '2026-02-10', 'petugas-b'),
    ],
    pkbRecords: [
      { id: 'pkb-a', insemination_id: 'ib-a', exam_date: '2026-05-10', status: 'NEGATIF', is_superseded: false, created_at: '2026-05-10T00:00:00Z' },
      { id: 'pkb-b', insemination_id: 'ib-b', exam_date: '2026-06-10', status: 'NEGATIF', is_superseded: false, created_at: '2026-06-10T00:00:00Z' },
    ],
  });
  assert.equal(result.statusCode, 200);
  assert.deepEqual(result.body.items.map(item => item.insemination_id), ['ib-a']);
  const ibRequest = result.requested.find(url => url.pathname.endsWith('/inseminations'));
  assert.equal(ibRequest.searchParams.get('created_by'), 'eq.petugas-a');
  const childRequest = result.requested.find(url => url.pathname.endsWith('/pkb_records'));
  assert.equal(childRequest.searchParams.get('insemination_id'), 'in.(ib-a)');
});

test('persisted reminder read path matches the legacy response shape and calculations', async () => {
  const inseminations = [baseIb('ib-a', 'animal-a')];
  const pkbRecords = [
    { id: 'pkb-a', insemination_id: 'ib-a', exam_date: '2026-05-10', status: 'POSITIF', is_superseded: false, created_at: '2026-05-10T00:00:00Z' },
  ];
  const birthRecords = [];
  const legacy = await invoke({ inseminations, pkbRecords, birthRecords });
  const persisted = await invoke({
    inseminations,
    pkbRecords,
    birthRecords,
    persistedEnabled: true,
    persistedRows: [
      { id: 'reminder-pkb-a', insemination_id: 'ib-a', reminder_type: 'PKB', due_date: '2026-05-10', state: 'SELESAI', completed_record_id: 'pkb-a', cancelled_reason: null, created_at: '2026-05-10T00:00:00Z' },
      { id: 'reminder-birth-a', insemination_id: 'ib-a', reminder_type: 'KELAHIRAN', due_date: '2026-10-22', state: 'TERJADWAL', completed_record_id: null, cancelled_reason: null, created_at: '2026-05-10T00:00:00Z' },
    ],
  });
  assert.equal(legacy.statusCode, 200);
  assert.equal(persisted.statusCode, 200);
  assert.equal(persisted.body.source, 'persisted_service_reminders');
  assert.deepEqual(persisted.body.items, legacy.body.items);
  assert.deepEqual(persisted.body.summary, legacy.body.summary);
});

test('persisted reminder read failure falls back to the existing operational-record calculation', async () => {
  const result = await invoke({
    inseminations: [baseIb('ib-a', 'animal-a')],
    pkbRecords: [
      { id: 'pkb-a', insemination_id: 'ib-a', exam_date: '2026-05-10', status: 'NEGATIF', is_superseded: false, created_at: '2026-05-10T00:00:00Z' },
    ],
    persistedEnabled: true,
    persistedError: true,
  });
  assert.equal(result.statusCode, 200);
  assert.equal(result.body.source, 'supabase_operational_records');
  assert.equal(result.body.items.length, 1);
  assert.equal(result.body.items[0].reminder_type, 'PKB');
});

test('persisted latest-IB selection matches each caller scope when two petugas record the same animal', async () => {
  const inseminations = [
    baseIb('ib-staff-a', 'animal-shared', '2026-01-10', 'petugas-a'),
    baseIb('ib-staff-b', 'animal-shared', '2026-02-10', 'petugas-b'),
  ];
  const persistedRows = [
    { id: 'reminder-a', insemination_id: 'ib-staff-a', reminder_type: 'PKB', due_date: '2026-05-10', state: 'TERJADWAL', completed_record_id: null, cancelled_reason: null, created_at: '2026-01-10T08:00:00Z' },
    { id: 'reminder-b', insemination_id: 'ib-staff-b', reminder_type: 'PKB', due_date: '2026-06-10', state: 'TERJADWAL', completed_record_id: null, cancelled_reason: null, created_at: '2026-02-10T08:00:00Z' },
  ];

  const legacyStaffA = await invoke({ userId: 'petugas-a', role: 'PETUGAS', inseminations, persistedEnabled: false });
  const persistedStaffA = await invoke({ userId: 'petugas-a', role: 'PETUGAS', inseminations, persistedEnabled: true, persistedRows });
  assert.deepEqual(persistedStaffA.body.items, legacyStaffA.body.items);
  assert.deepEqual(persistedStaffA.body.items.map(item => item.insemination_id), ['ib-staff-a']);

  const legacyAdmin = await invoke({ userId: 'admin-1', role: 'ADMIN', inseminations, persistedEnabled: false });
  const persistedAdmin = await invoke({ userId: 'admin-1', role: 'ADMIN', inseminations, persistedEnabled: true, persistedRows });
  assert.deepEqual(persistedAdmin.body.items, legacyAdmin.body.items);
  assert.deepEqual(persistedAdmin.body.items.map(item => item.insemination_id), ['ib-staff-b']);
});

test('unlinked legacy IB rows preserve the existing composite identity grouping', async () => {
  const inseminations = [
    baseIb('legacy-old', null, '2026-01-10', 'petugas-a'),
    baseIb('legacy-new', null, '2026-02-10', 'petugas-a'),
    { ...baseIb('legacy-other-farmer', null, '2026-03-10', 'petugas-a'), farmer_name: 'Peternak B' },
  ];
  const persistedRows = [
    { id: 'legacy-reminder-old', insemination_id: 'legacy-old', reminder_type: 'PKB', due_date: '2026-05-10', state: 'TERJADWAL', completed_record_id: null, cancelled_reason: null, created_at: '2026-01-10T08:00:00Z' },
    { id: 'legacy-reminder-new', insemination_id: 'legacy-new', reminder_type: 'PKB', due_date: '2026-06-10', state: 'TERJADWAL', completed_record_id: null, cancelled_reason: null, created_at: '2026-02-10T08:00:00Z' },
    { id: 'legacy-reminder-other', insemination_id: 'legacy-other-farmer', reminder_type: 'PKB', due_date: '2026-07-10', state: 'TERJADWAL', completed_record_id: null, cancelled_reason: null, created_at: '2026-03-10T08:00:00Z' },
  ];
  const legacy = await invoke({ inseminations });
  const persisted = await invoke({ inseminations, persistedEnabled: true, persistedRows });
  assert.deepEqual(persisted.body.items, legacy.body.items);
  assert.deepEqual(persisted.body.items.map(item => item.insemination_id), ['legacy-new', 'legacy-other-farmer']);
});
