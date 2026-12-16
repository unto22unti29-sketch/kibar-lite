const { chromium } = require('playwright');
const fs = require('node:fs');
const path = require('node:path');

const outputDir = path.resolve('visual-qa-output');
const targetUrl = process.env.KIBAR_DEMO_URL;
const phone = process.env.KIBAR_DEMO_PHONE;
const password = process.env.KIBAR_DEMO_PASSWORD;

function normalizePhone(value) {
  const digits = String(value || '').replace(/\\D/g, '');
  if (digits.startsWith('0')) return '62' + digits.slice(1);
  if (digits.startsWith('8')) return '62' + digits;
  return digits;
}

async function main() {
  if (!targetUrl || !phone || !password) {
    throw new Error('Required URL or DEMO credentials are missing. Values are intentionally not printed.');
  }
  fs.mkdirSync(outputDir, { recursive: true });

  const browser = await chromium.launch({ headless: true });
  const context = await browser.newContext({
    viewport: { width: 1440, height: 1000 },
    deviceScaleFactor: 1
  });
  const page = await context.newPage();
  let consoleErrorCount = 0;
  let pageErrorCount = 0;
  page.on('console', message => {
    if (message.type() === 'error') consoleErrorCount += 1;
  });
  page.on('pageerror', () => { pageErrorCount += 1; });

  try {
    await page.goto(targetUrl, { waitUntil: 'domcontentloaded', timeout: 60000 });
    await page.locator('#email').waitFor({ state: 'visible', timeout: 30000 });
    await page.screenshot({ path: path.join(outputDir, '00-login-desktop.jpg'), type: 'jpeg', quality: 82, fullPage: true });

    const email = normalizePhone(phone) + '@kibar.id';
    await page.locator('#email').fill(email);
    await page.locator('#password').fill(password);
    await page.locator('#loginBtn').click();

    await page.locator('#appView').waitFor({ state: 'visible', timeout: 45000 });
    await page.locator('#page-dashboard').waitFor({ state: 'visible', timeout: 30000 });
    await page.waitForTimeout(1500);

    const pages = [
      ['dashboard', 'dashboard'],
      ['animals', 'animals'],
      ['ib', 'ib'],
      ['pkb', 'pkb'],
      ['birth', 'birth']
    ];

    for (const [key, section] of pages) {
      const nav = page.locator('[data-page="' + key + '"]');
      await nav.waitFor({ state: 'visible', timeout: 15000 });
      await nav.click();
      await page.locator('#page-' + section).waitFor({ state: 'visible', timeout: 15000 });
      await page.waitForTimeout(500);
      await page.screenshot({
        path: path.join(outputDir, key + '-desktop.jpg'),
        type: 'jpeg',
        quality: 82,
        fullPage: true
      });
    }

    await page.setViewportSize({ width: 390, height: 844 });
    for (const [key] of pages) {
      await page.locator('[data-page="' + key + '"]').click();
      await page.locator('#page-' + key).waitFor({ state: 'visible', timeout: 15000 });
      await page.waitForTimeout(350);
      await page.screenshot({
        path: path.join(outputDir, key + '-mobile.jpg'),
        type: 'jpeg',
        quality: 82,
        fullPage: true
      });
    }

    const report = {
      result: 'PASS',
      target: new URL(targetUrl).origin,
      capturedPages: pages.map(([key]) => key),
      viewports: ['1440x1000', '390x844'],
      screenshots: fs.readdirSync(outputDir).filter(name => name.endsWith('.jpg')).sort(),
      consoleErrorCount,
      pageErrorCount,
      dataMutation: 'NONE — navigation and screenshots only; no forms submitted and no create/update/delete actions invoked.'
    };
    fs.writeFileSync(path.join(outputDir, 'visual-qa-report.json'), JSON.stringify(report, null, 2));
    console.log(JSON.stringify(report, null, 2));
    if (pageErrorCount > 0) process.exitCode = 1;
  } catch (error) {
    await page.screenshot({
      path: path.join(outputDir, 'failure-state.jpg'),
      type: 'jpeg',
      quality: 82,
      fullPage: true
    }).catch(() => {});
    console.error('Visual QA failed. Error details:', error.message);
    console.error('Credential values are never printed.');
    process.exitCode = 1;
  } finally {
    await browser.close();
  }
}

main().catch(error => {
  console.error('Visual QA runner failed:', error.message);
  process.exitCode = 1;
});
