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

  await page.setViewportSize({ width: 390, height: 844 });
  await expect(page.locator('.auth')).toBeVisible();
  await expect(page.locator('.auth input').first()).toBeVisible();

  const mobileScreenshot = await page.screenshot({ fullPage: true });
  expect(mobileScreenshot.length).toBeGreaterThan(1000);
  expect(pageErrors, 'uncaught browser JavaScript errors').toEqual([]);
});
