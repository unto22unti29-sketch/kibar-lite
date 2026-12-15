const { chromium } = require('playwright');
const fs = require('fs');

(async () => {
  const html = fs.readFileSync('index.html', 'utf8');
  for (const forbidden of ['kibarSimulationMode', 'mock://kibar-lite', 'synthetic-only', '/simulasi/mock-supabase.js', 'SIMULASI CODEX 1.0']) {
    if (html.includes(forbidden)) throw new Error('Client bundle still contains forbidden simulation marker: ' + forbidden);
  }
  if (!html.includes('https://ulrkpktdtchsrcdoevum.supabase.co')) throw new Error('Production Supabase endpoint is not configured.');
  if (!html.includes('sb_publishable_')) throw new Error('Supabase publishable key is missing.');
  for (const required of ['const PREVIEW_READ_ONLY=true;', 'const previewFetch=async(input,init={})=>{', "url.searchParams.get('grant_type')||parsed.grant_type", "grantType==='password'||grantType==='refresh_token'", "path.startsWith('/rest/v1/')", "path.startsWith('/functions/v1/')", "path.startsWith('/rpc/')", "MODE UJI COBA 8.0 · READ-ONLY"]) {
    if (!html.includes(required)) throw new Error('Read-only Preview guard is missing: ' + required);
  }
  for (const required of [
    "select('id,animal_id,farmer_profile_id,animal_name,farmer_name,district,village,dam_type,ib_date,created_at,bull,batch,created_by')",
    "select('id,insemination_id,exam_date,status,pregnancy_age_months,is_automatic,is_superseded')",
    "select('id,insemination_id,birth_date,calf_name,calf_sex,confirmation_status')"
  ]) {
    if (!html.includes(required)) throw new Error('Expected narrow reproduction-history query is missing: ' + required);
  }
  if (!html.includes('catatan IB lain milik identitas ternak yang sama tidak ikut dipilih otomatis.')) {
    throw new Error('Permanent-delete scope warning is missing.');
  }
  if (!html.includes('Hanya catatan IB yang dipilih beserta PKB dan kelahiran yang terhubung melalui relasi database yang akan dihapus.')) {
    throw new Error('Permanent-delete confirmation scope is missing.');
  }

  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  await page.route('https://ulrkpktdtchsrcdoevum.supabase.co/**', route => route.abort());

  await page.goto('http://127.0.0.1:4173/', { waitUntil: 'domcontentloaded' });
  await page.locator('#loginBtn').waitFor({ state: 'visible' });
  if (!(await page.locator('#auth').isVisible())) throw new Error('Main login shell is not visible.');
  if (await page.locator('text=SIMULASI CODEX 1.0').count()) throw new Error('Simulation banner is visible.');

  await page.goto('http://127.0.0.1:4173/petugas/', { waitUntil: 'domcontentloaded' });
  await page.waitForURL(url => url.searchParams.get('portal') === 'petugas');
  await page.locator('#loginBtn').waitFor({ state: 'visible' });
  await page.locator('#auth.staff-portal').waitFor({ state: 'attached' });
  if (await page.locator('.roles:visible').count()) throw new Error('General role selector must be hidden in Petugas portal.');
  if (await page.locator('#loginPhone:visible').count() !== 1) throw new Error('Petugas WhatsApp login field is not visible.');

  await page.setViewportSize({ width: 768, height: 1024 });
  if (!(await page.locator('#loginBtn').isVisible())) throw new Error('Login action disappeared at tablet viewport.');
  if (errors.length) throw new Error('Browser JavaScript errors: ' + errors.join('; '));
  await browser.close();
  console.log('PASS: live Supabase client configuration, no mock path/branding, main login, Petugas portal, mobile and tablet shell.');
})().catch(error => { console.error(error); process.exit(1); });
