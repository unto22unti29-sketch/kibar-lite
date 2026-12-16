import { readFileSync } from 'node:fs';
import { Script } from 'node:vm';
import assert from 'node:assert/strict';

const root = process.cwd();
const html = readFileSync(new URL('../index.html', import.meta.url), 'utf8');
const petugas = readFileSync(new URL('../petugas/index.html', import.meta.url), 'utf8');

const inlineScripts = [...html.matchAll(/<script(?:\\s[^>]*)?>([\\s\\S]*?)<\\/script>/gi)]
  .map((match) => match[1])
  .filter((source) => source.trim().length > 0);

assert.equal(inlineScripts.length, 1, 'Expected exactly one inline application script.');
new Script(inlineScripts[0], { filename: 'index.html:inline-script' });

assert.match(html, /https:\\/\\/ulrkpktdtchsrcdoevum\\.supabase\\.co/, 'Application must use the approved existing KIBAR Lite Supabase project.');
assert.match(html, /sb\\.auth\\.signInWithPassword\\(/, 'Real Supabase password authentication must be present.');
assert.match(html, /sb\\.from\\(['"]profiles['"]\\)\\.select\\(['"]\\*['"]\\)\\.eq\\(['"]id['"],data\\.user\\.id\\)/, 'Login must resolve the authenticated user profile from the database.');
assert.match(html, /if\\(p\\.role!==role\\)/, 'Selected login role must be checked against the authenticated profile role.');

for (const table of ['profiles', 'inseminations', 'pkb_records', 'birth_records', 'kibar_villages', 'kibar_audit_logs', 'kibar_repair_queue', 'kibar_spam_items']) {
  assert.ok(html.includes(`from('${table}')`) || html.includes(`from("${table}")`), `Missing integration reference for public.${table}`);
}

assert.doesNotMatch(html, /mock:\\/\\/kibar-lite|mock-supabase\\.js|SIMULASI CODEX/i, 'Simulation adapter/banner must not be present.');
assert.doesNotMatch(html, /SUPABASE_SERVICE_ROLE_KEY|SUPABASE_SECRET_KEYS|service_role/i, 'Server-side Supabase secrets must never be shipped to the browser.');
assert.match(petugas, /portal=petugas/, 'Petugas portal must route into the integrated application.');

const animalLinkExists = /animal_id\\s*:\\s*[^,}]+/.test(html);
console.log('PASS: inline JavaScript syntax');
console.log('PASS: existing Supabase project URL and real auth/profile role verification');
console.log('PASS: required KIBAR table integration references');
console.log('PASS: mock adapter removed and no server-side Supabase secret in browser bundle');
console.log('PASS: Petugas portal route');
if (!animalLinkExists) {
  console.warn('GAP: IB submission does not currently link an animals.id through inseminations.animal_id; canonical livestock identity remains an integration follow-up.');
}
console.log('Static integration checks completed. No database requests or writes were performed.');
