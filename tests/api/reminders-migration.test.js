const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { Client } = require('pg');

const databaseUrl = process.env.KIBAR_TEST_DATABASE_URL;
const root = path.join(__dirname, '..', '..');
const fixtureSql = fs.readFileSync(path.join(root, 'tests/sql/reminders_persisted_fixture.sql'), 'utf8');
const forwardSql = fs.readFileSync(path.join(root, 'tests/sql/reminders_persisted_forward.sql'), 'utf8');
const rollbackSql = fs.readFileSync(path.join(root, 'tests/sql/reminders_persisted_rollback.sql'), 'utf8');

async function asAuthenticated(client, userId, action) {
  await client.query('BEGIN');
  try {
    await client.query('SET LOCAL ROLE authenticated');
    await client.query(
      "select set_config('request.jwt.claim.sub',$1,true)",
      [userId],
    );
    const result = await action();
    await client.query('ROLLBACK');
    return result;
  } catch (error) {
    await client.query('ROLLBACK');
    throw error;
  }
}

test('persisted reminder forward migration, RLS isolation, idempotency and non-destructive rollback', {
  skip: !databaseUrl && 'KIBAR_TEST_DATABASE_URL is not configured; CI supplies an isolated PostgreSQL service.',
}, async () => {
  const admin = new Client({ connectionString: databaseUrl });
  await admin.connect();
  const databaseName = 'kibar_reminders_test';
  await admin.query(`DROP DATABASE IF EXISTS ${databaseName} WITH (FORCE)`);
  await admin.query(`CREATE DATABASE ${databaseName}`);
  await admin.end();

  const testUrl = new URL(databaseUrl);
  testUrl.pathname = '/' + databaseName;
  const client = new Client({ connectionString: testUrl.toString() });
  await client.connect();

  const staffA = '10000000-0000-4000-8000-000000000001';
  const staffB = '10000000-0000-4000-8000-000000000002';
  const adminId = '10000000-0000-4000-8000-000000000003';
  const animalA = '20000000-0000-4000-8000-000000000001';
  const animalB = '20000000-0000-4000-8000-000000000002';
  const ibA = '30000000-0000-4000-8000-000000000001';
  const ibB = '30000000-0000-4000-8000-000000000002';
  const pkbA = '40000000-0000-4000-8000-000000000001';
  const pkbB = '40000000-0000-4000-8000-000000000002';
  const birthA = '50000000-0000-4000-8000-000000000001';
  const ibANewer = '30000000-0000-4000-8000-000000000003';
  const pkbANewer = '40000000-0000-4000-8000-000000000003';
  const birthANewer = '50000000-0000-4000-8000-000000000003';

  try {
    await client.query(fixtureSql);
    await client.query(
      "insert into public.profiles(id,role,approval_status) values ($1,'PETUGAS','APPROVED'),($2,'PETUGAS','APPROVED'),($3,'ADMIN','APPROVED')",
      [staffA, staffB, adminId],
    );
    await client.query(
      `insert into public.inseminations
        (id,created_by,farmer_profile_id,animal_id,ib_date,animal_name,farmer_name,district,village,dam_type,created_at)
       values
        ($1,$2,null,$3,'2026-01-31','Induk A','Peternak A','Tuban','Desa A','Sapi','2026-01-31T08:00:00Z'),
        ($4,$5,null,$3,'2026-01-31','Induk B','Peternak B','Tuban','Desa B','Sapi','2026-01-31T08:00:00Z')`,
      [ibA, staffA, animalA, ibB, staffB],
    );
    await client.query(
      `insert into public.pkb_records(id,insemination_id,created_by,exam_date,status,is_automatic,is_superseded,created_at)
       values
        ($1,$2,$3,'2026-05-31','POSITIF',false,false,'2026-05-31T08:00:00Z'),
        ($4,$5,$6,'2026-05-31','NEGATIF',false,false,'2026-05-31T08:00:00Z')`,
      [pkbA, ibA, staffA, pkbB, ibB, staffB],
    );

    const operationalBefore = await client.query(
      'select (select count(*) from public.inseminations)::int as ib, (select count(*) from public.pkb_records)::int as pkb, (select count(*) from public.birth_records)::int as birth',
    );

    await client.query(forwardSql);
    const afterFirstApply = await client.query(
      'select (select count(*) from public.inseminations)::int as ib, (select count(*) from public.pkb_records)::int as pkb, (select count(*) from public.birth_records)::int as birth',
    );
    assert.deepEqual(afterFirstApply.rows[0], operationalBefore.rows[0], 'forward migration must not create or rewrite operational records');

    const initial = await client.query(
      'select insemination_id, reminder_type, due_date::text, state, completed_record_id from public.kibar_service_reminders order by insemination_id, reminder_type',
    );
    assert.equal(initial.rows.length, 3, 'positive PKB creates a birth follow-up; negative PKB does not');
    const initialPkbA = initial.rows.find(row => row.insemination_id === ibA && row.reminder_type === 'PKB');
    const initialBirthA = initial.rows.find(row => row.insemination_id === ibA && row.reminder_type === 'KELAHIRAN');
    const initialPkbB = initial.rows.find(row => row.insemination_id === ibB && row.reminder_type === 'PKB');
    assert.deepEqual(
      { due: initialPkbA.due_date, state: initialPkbA.state, completed: initialPkbA.completed_record_id },
      { due: '2026-05-31', state: 'SELESAI', completed: pkbA },
    );
    assert.deepEqual(
      { due: initialBirthA.due_date, state: initialBirthA.state, completed: initialBirthA.completed_record_id },
      { due: '2026-11-12', state: 'TERJADWAL', completed: null },
    );
    assert.deepEqual(
      { due: initialPkbB.due_date, state: initialPkbB.state, completed: initialPkbB.completed_record_id },
      { due: '2026-05-31', state: 'SELESAI', completed: pkbB },
    );

    // Reapplying the forward migration must not duplicate reminder rows.
    await client.query(forwardSql);
    const afterSecondApply = await client.query('select count(*)::int as count from public.kibar_service_reminders');
    assert.equal(afterSecondApply.rows[0].count, 3);

    // A manual NEGATIF correction cancels a previously scheduled birth follow-up.
    await client.query("update public.pkb_records set status='NEGATIF' where id=$1", [pkbA]);
    const cancelledInitialBirth = await client.query(
      "select state, cancelled_reason from public.kibar_service_reminders where insemination_id=$1 and reminder_type='KELAHIRAN'",
      [ibA],
    );
    assert.deepEqual(cancelledInitialBirth.rows[0], { state: 'DIBATALKAN', cancelled_reason: 'PKB_NEGATIF' });

    // Correcting PKB back to POSITIF reopens the same follow-up; manual birth then completes it.
    await client.query("update public.pkb_records set status='POSITIF' where id=$1", [pkbA]);
    const reopenedBirth = await client.query(
      "select state from public.kibar_service_reminders where insemination_id=$1 and reminder_type='KELAHIRAN'",
      [ibA],
    );
    assert.equal(reopenedBirth.rows[0].state, 'TERJADWAL');

    // Manual birth entry completes the existing birth reminder; it does not create a second one.
    await client.query(
      `insert into public.birth_records(id,insemination_id,created_by,birth_date,is_automatic,is_superseded,created_at)
       values ($1,$2,$3,'2026-11-12',false,false,'2026-11-12T08:00:00Z')`,
      [birthA, ibA, staffA],
    );
    const completedBirth = await client.query(
      "select state, completed_record_id from public.kibar_service_reminders where insemination_id=$1 and reminder_type='KELAHIRAN'",
      [ibA],
    );
    assert.deepEqual(completedBirth.rows[0], { state: 'SELESAI', completed_record_id: birthA });

    // A later IB for the same permanent animal supersedes all reminders from the older cycle.
    await client.query(
      `insert into public.inseminations
        (id,created_by,farmer_profile_id,animal_id,ib_date,animal_name,farmer_name,district,village,dam_type,created_at)
       values ($1,$2,null,$3,'2026-03-01','Induk A','Peternak A','Tuban','Desa A','Sapi','2026-03-01T08:00:00Z')`,
      [ibANewer, staffA, animalA],
    );
    const historical = await client.query(
      "select state from public.kibar_service_reminders where insemination_id=$1 order by reminder_type",
      [ibA],
    );
    assert.ok(historical.rows.every(row => row.state === 'SELESAI'), 'older IB reminders remain stored; visibility-scoped latest-IB selection happens in the API');
    const newPkb = await client.query(
      "select due_date::text, state from public.kibar_service_reminders where insemination_id=$1 and reminder_type='PKB'",
      [ibANewer],
    );
    assert.deepEqual(newPkb.rows[0], { due_date: '2026-07-01', state: 'TERJADWAL' });

    // Latest manual PKB NEGATIF does not create a birth follow-up.
    await client.query(
      `insert into public.pkb_records(id,insemination_id,created_by,exam_date,status,is_automatic,is_superseded,created_at)
       values ($1,$2,$3,'2026-07-01','NEGATIF',false,false,'2026-07-01T08:00:00Z')`,
      [pkbANewer, ibANewer, staffA],
    );
    const cancelledBirth = await client.query(
      "select state, cancelled_reason from public.kibar_service_reminders where insemination_id=$1 and reminder_type='KELAHIRAN'",
      [ibANewer],
    );
    assert.equal(cancelledBirth.rowCount, 0, 'negative PKB must not create a birth reminder');

    // Correcting the latest PKB to POSITIF creates exactly one birth follow-up; a birth then completes it.
    await client.query("update public.pkb_records set status='POSITIF' where id=$1", [pkbANewer]);
    const newBirthReminder = await client.query(
      "select due_date::text, state from public.kibar_service_reminders where insemination_id=$1 and reminder_type='KELAHIRAN'",
      [ibANewer],
    );
    assert.deepEqual(newBirthReminder.rows[0], { due_date: '2026-12-13', state: 'TERJADWAL' });
    await client.query(
      `insert into public.birth_records(id,insemination_id,created_by,birth_date,is_automatic,is_superseded,created_at)
       values ($1,$2,$3,'2026-12-13',false,false,'2026-12-13T08:00:00Z')`,
      [birthANewer, ibANewer, staffA],
    );
    const newBirthCompleted = await client.query(
      "select state, completed_record_id from public.kibar_service_reminders where insemination_id=$1 and reminder_type='KELAHIRAN'",
      [ibANewer],
    );
    assert.deepEqual(newBirthCompleted.rows[0], { state: 'SELESAI', completed_record_id: birthANewer });

    // The persisted reminder table inherits parent IB visibility for each authenticated role.
    const staffAVisible = await asAuthenticated(client, staffA, async () =>
      client.query('select distinct i.created_by from public.kibar_service_reminders r join public.inseminations i on i.id=r.insemination_id')
    );
    assert.deepEqual(staffAVisible.rows.map(row => row.created_by), [staffA]);

    const staffBVisible = await asAuthenticated(client, staffB, async () =>
      client.query('select distinct i.created_by from public.kibar_service_reminders r join public.inseminations i on i.id=r.insemination_id')
    );
    assert.deepEqual(staffBVisible.rows.map(row => row.created_by), [staffB]);

    const adminVisible = await asAuthenticated(client, adminId, async () =>
      client.query('select distinct i.created_by from public.kibar_service_reminders r join public.inseminations i on i.id=r.insemination_id order by i.created_by')
    );
    assert.deepEqual(adminVisible.rows.map(row => row.created_by), [staffA, staffB]);

    // Simulate the existing archive/restore order: child records are removed before the IB,
    // then restored after the parent. Reminder rows must be removed/rebuilt without touching other cycles.
    const ibArchive = '30000000-0000-4000-8000-000000000005';
    const pkbArchive = '40000000-0000-4000-8000-000000000005';
    const birthArchive = '50000000-0000-4000-8000-000000000005';
    await client.query(
      `insert into public.inseminations
        (id,created_by,farmer_profile_id,animal_id,ib_date,animal_name,farmer_name,district,village,dam_type,created_at)
       values ($1,$2,null,$3,'2026-02-01','Induk Archive','Peternak B','Tuban','Desa B','Sapi','2026-02-01T08:00:00Z')`,
      [ibArchive, staffB, animalB],
    );
    await client.query(
      `insert into public.pkb_records(id,insemination_id,created_by,exam_date,status,is_automatic,is_superseded,created_at)
       values ($1,$2,$3,'2026-06-01','POSITIF',false,false,'2026-06-01T08:00:00Z')`,
      [pkbArchive, ibArchive, staffB],
    );
    await client.query(
      `insert into public.birth_records(id,insemination_id,created_by,birth_date,is_automatic,is_superseded,created_at)
       values ($1,$2,$3,'2026-11-13',false,false,'2026-11-13T08:00:00Z')`,
      [birthArchive, ibArchive, staffB],
    );
    const beforeArchive = await client.query(
      "select reminder_type, state from public.kibar_service_reminders where insemination_id=$1 order by reminder_type",
      [ibArchive],
    );
    assert.deepEqual(beforeArchive.rows, [
      { reminder_type: 'KELAHIRAN', state: 'SELESAI' },
      { reminder_type: 'PKB', state: 'SELESAI' },
    ]);

    await client.query('delete from public.birth_records where id=$1', [birthArchive]);
    await client.query('delete from public.pkb_records where id=$1', [pkbArchive]);
    await client.query('delete from public.inseminations where id=$1', [ibArchive]);
    const afterArchive = await client.query(
      'select count(*)::int as count from public.kibar_service_reminders where insemination_id=$1',
      [ibArchive],
    );
    assert.equal(afterArchive.rows[0].count, 0);

    await client.query(
      `insert into public.inseminations
        (id,created_by,farmer_profile_id,animal_id,ib_date,animal_name,farmer_name,district,village,dam_type,created_at)
       values ($1,$2,null,$3,'2026-02-01','Induk Archive','Peternak B','Tuban','Desa B','Sapi','2026-02-01T08:00:00Z')`,
      [ibArchive, staffB, animalB],
    );
    await client.query(
      `insert into public.pkb_records(id,insemination_id,created_by,exam_date,status,is_automatic,is_superseded,created_at)
       values ($1,$2,$3,'2026-06-01','POSITIF',false,false,'2026-06-01T08:00:00Z')`,
      [pkbArchive, ibArchive, staffB],
    );
    await client.query(
      `insert into public.birth_records(id,insemination_id,created_by,birth_date,is_automatic,is_superseded,created_at)
       values ($1,$2,$3,'2026-11-13',false,false,'2026-11-13T08:00:00Z')`,
      [birthArchive, ibArchive, staffB],
    );
    const afterRestore = await client.query(
      "select reminder_type, state from public.kibar_service_reminders where insemination_id=$1 order by reminder_type",
      [ibArchive],
    );
    assert.deepEqual(afterRestore.rows, [
      { reminder_type: 'KELAHIRAN', state: 'SELESAI' },
      { reminder_type: 'PKB', state: 'SELESAI' },
    ]);

    const remindersBeforeRollback = await client.query('select count(*)::int as count from public.kibar_service_reminders');
    const operationalBeforeRollback = await client.query(
      'select (select count(*) from public.inseminations)::int as ib, (select count(*) from public.pkb_records)::int as pkb, (select count(*) from public.birth_records)::int as birth',
    );

    await client.query(rollbackSql);

    const remindersAfterRollback = await client.query('select count(*)::int as count from public.kibar_service_reminders');
    const operationalAfterRollback = await client.query(
      'select (select count(*) from public.inseminations)::int as ib, (select count(*) from public.pkb_records)::int as pkb, (select count(*) from public.birth_records)::int as birth',
    );
    assert.equal(remindersAfterRollback.rows[0].count, remindersBeforeRollback.rows[0].count, 'rollback must retain reminder state');
    assert.deepEqual(operationalAfterRollback.rows[0], operationalBeforeRollback.rows[0], 'rollback must not alter operational records');

    const triggerCount = await client.query(
      "select count(*)::int as count from pg_trigger where not tgisinternal and tgname like 'kibar_service_reminders_%'",
    );
    assert.equal(triggerCount.rows[0].count, 0, 'rollback must detach all reminder triggers');

    await assert.rejects(
      () => asAuthenticated(client, staffA, () => client.query('select * from public.kibar_service_reminders')),
      /permission denied for table kibar_service_reminders/,
    );

    // After rollback, new operational records still save, but no new reminder rows are generated.
    const countBeforeNewIb = remindersAfterRollback.rows[0].count;
    await client.query(
      `insert into public.inseminations
        (id,created_by,farmer_profile_id,animal_id,ib_date,animal_name,farmer_name,district,village,dam_type,created_at)
       values ('30000000-0000-4000-8000-000000000004',$1,null,'20000000-0000-4000-8000-000000000004','2026-04-01','Induk C','Peternak C','Tuban','Desa C','Sapi','2026-04-01T08:00:00Z')`,
      [staffB],
    );
    const countAfterNewIb = await client.query('select count(*)::int as count from public.kibar_service_reminders');
    assert.equal(countAfterNewIb.rows[0].count, countBeforeNewIb);
  } finally {
    await client.end();
    const cleanup = new Client({ connectionString: databaseUrl });
    await cleanup.connect();
    await cleanup.query(`DROP DATABASE IF EXISTS ${databaseName} WITH (FORCE)`);
    await cleanup.end();
  }
});
