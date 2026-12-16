const { test, expect } = require('@playwright/test');

test('KIBAR Lite login page renders and remains usable on desktop and mobile viewports', async ({ page }) => {
  const pageErrors = [];
  page.on('pageerror', error => pageErrors.push(error.message));

  await page.setViewportSize({ width: 1365, height: 900 });
  await page.goto('http://127.0.0.1:4173/', { waitUntil: 'networkidle' });

  await expect(page).toHaveTitle(/KIBAR LITE/i);
  await expect(page.locator('body')).toBeVisible();
  await expect(page.locator('.auth')).toBeVisible();
  await expect(page.locator('.auth input').first()).toBeVisible();

  const desktopScreenshot = await page.screenshot({ fullPage: true });
  expect(desktopScreenshot.length).toBeGreaterThan(1000);

  await page.setViewportSize({ width: 1024, height: 768 });
  await expect(page.locator('.auth')).toBeVisible();
  await expect(page.locator('.auth input').first()).toBeVisible();
  const tabletLandscapeScreenshot = await page.screenshot({ fullPage: true });
  expect(tabletLandscapeScreenshot.length).toBeGreaterThan(1000);

  await page.setViewportSize({ width: 768, height: 1024 });
  await expect(page.locator('.auth')).toBeVisible();
  await expect(page.locator('.auth input').first()).toBeVisible();
  const tabletPortraitScreenshot = await page.screenshot({ fullPage: true });
  expect(tabletPortraitScreenshot.length).toBeGreaterThan(1000);

  await page.setViewportSize({ width: 390, height: 844 });
  await expect(page.locator('.auth')).toBeVisible();
  await expect(page.locator('.auth input').first()).toBeVisible();
  const mobileScreenshot = await page.screenshot({ fullPage: true });
  expect(mobileScreenshot.length).toBeGreaterThan(1000);
  expect(pageErrors, 'uncaught browser JavaScript errors').toEqual([]);
});

test('login role selector switches between email and WhatsApp fields without submitting credentials', async ({ page }) => {
  await page.goto('http://127.0.0.1:4173/', { waitUntil: 'networkidle' });

  await expect(page.getByRole('status')).toContainText('MODE QA TERISOLASI');
  await expect(page.locator('#loginEmail')).toBeVisible();
  await expect(page.locator('#loginPhone')).toBeHidden();

  await page.locator('[data-role="PETUGAS"]').click();
  await expect(page.locator('#loginEmail')).toBeHidden();
  await expect(page.locator('#loginPhone')).toBeVisible();
  await expect(page.locator('#phone')).toHaveAttribute('placeholder', '08xxxxxxxxxx');

  await page.locator('[data-role="ADMIN"]').click();
  await expect(page.locator('#loginPhone')).toBeVisible();

  await page.locator('[data-role="SUPERADMIN"]').click();
  await expect(page.locator('#loginEmail')).toBeVisible();
  await expect(page.locator('#loginPhone')).toBeHidden();
});


test('QA mode exposes only the approved QA write RPC allowlist', async ({ page }) => {
  await page.goto('http://127.0.0.1:4173/', { waitUntil: 'networkidle' });
  const guard = await page.locator('script').allTextContents();
  const source = guard.join('\\n');
  expect(source).toContain('kibar_qa_create_ib_v2');
  expect(source).toContain('kibar_qa_create_pkb');
  expect(source).toContain('kibar_qa_create_birth');
  expect(source).toContain('kibar_qa_confirm_birth');
  expect(source).not.toContain("sb.from('pkb_records').insert");
  expect(source).not.toContain("sb.from('birth_records').insert");
});


test('dedicated Petugas portal redirects to WhatsApp login on tablet and mobile', async ({ page }) => {
  const pageErrors = [];
  page.on('pageerror', error => pageErrors.push(error.message));

  await page.setViewportSize({ width: 1024, height: 768 });
  await page.goto('http://127.0.0.1:4173/petugas/', { waitUntil: 'networkidle' });
  await expect(page).toHaveURL(/portal=petugas/);
  await expect(page.locator('#loginPhone')).toBeVisible();
  await expect(page.locator('#loginEmail')).toBeHidden();

  await page.setViewportSize({ width: 390, height: 844 });
  await expect(page.locator('#loginPhone')).toBeVisible();
  await expect(page.locator('.auth')).toBeVisible();
  expect(pageErrors, 'uncaught Petugas portal JavaScript errors').toEqual([]);
});

test('deployed preview UI-only mode blocks every Supabase request before network access', async ({ page }) => {
  const outgoingSupabaseRequests = [];
  page.on('request', request => {
    if (request.url().includes('ulrkpktdtchsrcdoevum.supabase.co')) outgoingSupabaseRequests.push(request.url());
  });

  await page.goto('http://127.0.0.1:4173/?previewMode=ui-only', { waitUntil: 'networkidle' });
  await expect(page.getByRole('status')).toContainText('MODE UI-ONLY');
  const result = await page.evaluate(async () => {
    if (typeof window.__KIBAR_PREVIEW_TEST_FETCH__ !== 'function') {
      throw new Error('UI-only preview guard test hook was not initialized');
    }
    const response = await window.__KIBAR_PREVIEW_TEST_FETCH__('https://ulrkpktdtchsrcdoevum.supabase.co/rest/v1/profiles?select=id');
    const body = await response.json();
    return { status: response.status, message: body.message };
  });
  expect(result.status).toBe(403);
  expect(result.message).toContain('UI-only');
  expect(outgoingSupabaseRequests).toEqual([]);
});
