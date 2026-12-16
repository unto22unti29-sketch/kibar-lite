const { chromium } = require('playwright');
const fs = require('node:fs');
const path = require('node:path');

const outputDir = path.resolve('visual-qa-output');
const targetUrl = process.env.KIBAR_DEMO_URL;
const phone = process.env.KIBAR_DEMO_PHONE;
const password = process.env.KIBAR_DEMO_PASSWORD;

async function main() {
  if (!targetUrl || !phone || !password) {
    throw new Error('Target URL or DEMO credentials are missing. Secret values are never printed.');
  }
  const parsed = new URL(targetUrl);
  if (!parsed.hostname.endsWith('.vercel.app') || !parsed.hostname.startsWith('kibar-lite-9bqv2beai-')) {
    throw new Error('Blocked target: Visual QA is restricted to the approved KIBAR DEMO PETUGAS deployment.');
  }

  fs.mkdirSync(outputDir, { recursive: true });
  const browser = await chromium.launch({ headless: true });
  const context = await browser.newContext({ viewport: { width: 1440, height: 1000 }, deviceScaleFactor: 1 });
  const page = await context.newPage();
  let consoleErrorCount = 0;
  let pageErrorCount = 0;
  page.on('console', message => { if (message.type() === 'error') consoleErrorCount += 1; });
  page.on('pageerror', () => { pageErrorCount += 1; });

  const captures = [];
  try {
    await page.goto(targetUrl, { waitUntil: 'domcontentloaded', timeout: 60000 });
    await page.locator('#auth').waitFor({ state: 'visible', timeout: 30000 });
    await page.screenshot({ path: path.join(outputDir, '00-login-desktop.jpg'), type: 'jpeg', quality: 84, fullPage: true });

    // The approved DEMO PETUGAS login uses WhatsApp phone, not email.
    await page.getByRole('button', { name: /PETUGAS/i }).click();
    await page.locator('#phone').waitFor({ state: 'visible', timeout: 10000 });
    await page.locator('#phone').fill(phone);
    await page.locator('#password').fill(password);
    await page.locator('#loginBtn').click();

    await page.locator('#auth').waitFor({ state: 'hidden', timeout: 45000 });
    await page.locator('#app').waitFor({ state: 'visible', timeout: 15000 });
    await page.locator('#page-home').waitFor({ state: 'visible', timeout: 15000 });
    await page.waitForTimeout(1200);

    const pages = [
      { key: 'dashboard', nav: null, page: '#page-home' },
      { key: 'ib', nav: '#ibNav', page: '#page-ib' },
      { key: 'pkb', nav: '#pkbNav', page: '#page-pkb' },
      { key: 'birth', nav: '#birthNav', page: '#page-birth' },
      { key: 'records', nav: '#recordsNav', page: '#page-records' }
    ];

    async function captureViewport(label) {
      for (const item of pages) {
        if (item.nav) {
          const nav = page.locator(item.nav);
          if (!(await nav.count()) || !(await nav.isVisible())) {
            captures.push({ page: item.key, viewport: label, status: 'SKIP_NAV_NOT_AVAILABLE_FOR_ROLE' });
            continue;
          }
          await nav.click();
        }
        await page.locator(item.page).waitFor({ state: 'visible', timeout: 15000 });
        await page.waitForTimeout(600);
        const filename = item.key + '-' + label + '.jpg';
        await page.screenshot({ path: path.join(outputDir, filename), type: 'jpeg', quality: 84, fullPage: true });
        captures.push({ page: item.key, viewport: label, status: 'CAPTURED', file: filename });
      }
    }

    await captureViewport('desktop');
    await page.setViewportSize({ width: 390, height: 844 });
    await captureViewport('mobile');

    const report = {
      result: captures.some(x => x.status === 'CAPTURED') ? 'CAPTURED' : 'FAILED',
      target: parsed.origin + parsed.pathname,
      role: 'PETUGAS',
      captures,
      consoleErrorCount,
      pageErrorCount,
      dataMutation: 'NONE — navigation and screenshots only; no forms submitted and no create/update/delete actions invoked.'
    };
    fs.writeFileSync(path.join(outputDir, 'visual-qa-report.json'), JSON.stringify(report, null, 2));
    console.log(JSON.stringify(report, null, 2));
    if (!captures.some(x => x.status === 'CAPTURED') || pageErrorCount > 0) process.exitCode = 1;
  } catch (error) {
    await page.screenshot({ path: path.join(outputDir, 'failure-state.jpg'), type: 'jpeg', quality: 84, fullPage: true }).catch(() => {});
    const report = {
      result: 'FAILED',
      target: parsed.origin + parsed.pathname,
      error: error.message,
      consoleErrorCount,
      pageErrorCount,
      dataMutation: 'NONE — no create/update/delete actions invoked.'
    };
    fs.writeFileSync(path.join(outputDir, 'visual-qa-report.json'), JSON.stringify(report, null, 2));
    console.error('Visual QA failed:', error.message);
    process.exitCode = 1;
  } finally {
    await browser.close();
  }
}

main().catch(error => {
  console.error('Visual QA runner failed:', error.message);
  process.exitCode = 1;
});
