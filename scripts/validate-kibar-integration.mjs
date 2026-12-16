import { readFileSync } from 'node:fs';
import { Script } from 'node:vm';
import assert from 'node:assert/strict';

const html = readFileSync(new URL('../index.html', import.meta.url), 'utf8');
const petugas = readFileSync(new URL('../petugas/index.html', import.meta.url), 'utf8');

const inlineScripts = [...html.matchAll(/<script(?:\s[^>]*)?>([\s\S]*?)<\/script>/gi)]
  .map((match) => match[1])
  .filter((source) => source.trim().length > 0);

assert.equal(inlineScripts.length, 1, 'Expected exactly one inline application script.');
new Script(inlineScripts[0], { filename: 'index.html:inline-script' });

assert.ok(html.includes('https://ulrkpktdtchsrcdoevum.supabase.co'), 'Application must use the approved existing KIBAR Lite Supabase project.');
assert.ok(html.includes('sb.auth.signInWithPassword('), 'Real Supabase password authentication must be present.');
assert.ok(html.includes("sb.from('profiles').select('*').eq('id',data.user.id).maybeSingle()"), 'Login must resolve the authenticated user profile from the database.');
assert.ok(html.includes('if(p.role!==role)'), 'Selected login role must be checked against the authenticated profile role.');

for (const table of ['profiles', 'animals', 'inseminations', 'pkb_records', 'birth_records', 'kibar_villages', 'kibar_audit_logs', 'kibar_repair_queue', 'kibar_spam_items']) {
  assert.ok(html.includes("from('" + table + "')") || html.includes('from("' + table + '")'), 'Missing integration reference for public.' + table);
}

assert.doesNotMatch(html, /mock:\/\/kibar-lite|mock-supabase\.js|SIMULASI CODEX/i, 'Simulation adapter/banner must not be present.');
assert.doesNotMatch(html, /SUPABASE_SERVICE_ROLE_KEY|SUPABASE_SECRET_KEYS|service_role/i, 'Server-side Supabase secrets must never be shipped to the browser.');
assert.ok(petugas.includes('portal=petugas'), 'Petugas portal must route into the integrated application.');

const ibStart = html.indexOf("$('ibForm').onsubmit");
const pkbStart = html.indexOf("$('pkbForm').onsubmit");
const ibSubmit = ibStart >= 0 && pkbStart > ibStart ? html.slice(ibStart, pkbStart) : '';
const animalLinkExists = ibSubmit.includes('row.animal_id=animalId')
  && ibSubmit.includes("sb.from('animals').select")
  && ibSubmit.includes("sb.from('animals').insert");

console.log('PASS: inline JavaScript syntax');
console.log('PASS: existing Supabase project URL and real auth/profile role verification');
console.log('PASS: required KIBAR table integration references');
console.log('PASS: mock adapter removed and no server-side Supabase secret in browser bundle');
console.log('PASS: Petugas portal route');
const pkbFormStart = html.indexOf("$('pkbForm').onsubmit");
const birthStart = html.indexOf("$('birthForm').onsubmit");
const pkbSubmit = pkbFormStart >= 0 && birthStart > pkbFormStart ? html.slice(pkbFormStart, birthStart) : '';
const birthSubmit = birthStart >= 0 ? html.slice(birthStart, html.indexOf('function showSuccessToast', birthStart) > birthStart ? html.indexOf('function showSuccessToast', birthStart) : undefined) : '';

assert.ok(pkbSubmit.includes('insemination_id:selectedPkbIb.id'), 'Manual PKB must link to the explicitly selected IB record.');
assert.ok(pkbSubmit.includes('created_by:me.id'), 'Manual PKB must set created_by to the authenticated profile ID for the INSERT policy.');
assert.ok(pkbSubmit.includes('is_automatic:false'), 'Manual PKB must be explicitly marked as non-automatic.');
assert.ok(birthSubmit.includes('insemination_id:selectedBirthLatestIb.id'), 'Manual birth must link to the selected latest IB record.');
assert.ok(birthSubmit.includes('created_by:me.id'), 'Manual birth must set created_by to the authenticated profile ID for the INSERT policy.');
assert.ok(birthSubmit.includes('is_automatic:false'), 'Manual birth must be explicitly marked as non-automatic.');
const birthSearchStart = html.indexOf('function searchBirthIb()');
const birthSearchEnd = html.indexOf("$('birthSearchButton').onclick", birthSearchStart);
const birthSearch = birthSearchStart >= 0 && birthSearchEnd > birthSearchStart ? html.slice(birthSearchStart, birthSearchEnd) : '';
assert.ok(birthSearch.includes("query.eq('created_by',me.id)"), 'Petugas birth search must scope candidate IB rows to the signed-in creator; this is UI defense-in-depth, not a substitute for RLS.');
assert.ok(birthSubmit.includes("insemination_id:selectedBirthLatestIb.id"), 'Birth insert must use the selected latest IB record.');

console.log('PASS: manual PKB and birth payloads include owner and required parent IB linkage');
assert.ok(animalLinkExists, 'IB submission must verify or create a canonical animals row and persist its id in inseminations.animal_id.');
assert.ok(html.includes('Periksa ternak terdaftar'), 'IB form must expose explicit existing-animal lookup before submission.');
assert.ok(html.includes("sb.from('animals').select('id,animal_name,farmer_name,district,village,dam_type,created_at')"), 'SUPERADMIN livestock registry must read canonical animals records.');
assert.doesNotMatch(html, /deleteSelectedAnimals|animalSelectAll|sb\\.from\\('inseminations'\\)\\.delete\\(\\)\\.in\\('id',ids\\)/, 'Livestock registry must not mislabel or execute bulk IB deletion as animal deletion.');
console.log('PASS: IB verifies or creates a canonical animal and links animal_id');
console.log('Static integration checks completed. No database requests or writes were performed.');
