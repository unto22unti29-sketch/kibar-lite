const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const root = path.join(__dirname, '..', '..');
const migrationDir = path.join(root, 'supabase', 'migrations');
const rollbackDir = path.join(root, 'supabase', 'rollback');

test('every persisted-reminder migration has an exact paired rollback file', () => {
  const migrations = fs.readdirSync(migrationDir)
    .filter((name) => /^\d+_.*persisted_reminders.*\.sql$/i.test(name));

  for (const migration of migrations) {
    const rollback = path.join(rollbackDir, migration);
    assert.ok(
      fs.existsSync(rollback),
      `Missing paired rollback for ${migration}; refusing to accept an unpaired stateful migration.`,
    );
    assert.ok(
      fs.statSync(rollback).isFile(),
      `Rollback path for ${migration} is not a regular file.`,
    );
  }
});

test('persisted-reminder rollback contract forbids operational-table destruction', () => {
  const contractPath = path.join(root, 'docs', 'KIBAR_PERSISTED_REMINDERS_ROLLBACK.md');
  const contract = fs.readFileSync(contractPath, 'utf8');

  for (const required of [
    'Application rollback',
    'Trigger/function rollback',
    'Data preservation',
    'Scheduler rollback',
    'Verification',
    'inseminations',
    'pkb_records',
    'birth_records',
  ]) {
    assert.ok(contract.includes(required), `Rollback contract is missing: ${required}`);
  }
});
