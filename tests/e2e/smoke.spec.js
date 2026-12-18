const { test, expect } = require('@playwright/test');

test.describe('KIBAR Mandiri 8.1A - static smoke checks', () => {
  test('serves the KIBAR application shell', async ({ page }) => {
    const response = await page.goto('/');
    expect(response, 'HTTP response should exist').not.toBeNull();
    expect(response.status()).toBe(200);
    await expect(page).toHaveTitle(/KIBAR LITE/i);
    await expect(page.locator('body')).toContainText(/KIBAR LITE/i);
  });

  test('declares Indonesian language and mobile viewport', async ({ page }) => {
    await page.goto('/');
    await expect(page.locator('html')).toHaveAttribute('lang', 'id');
    const viewport = await page.locator('meta[name="viewport"]').getAttribute('content');
    expect(viewport).toContain('width=device-width');
  });

  test('does not render a blank document on tablet portrait width', async ({ page }) => {
    await page.setViewportSize({ width: 768, height: 1024 });
    await page.goto('/');
    const bodyText = (await page.locator('body').innerText()).trim();
    expect(bodyText.length).toBeGreaterThan(20);
    await expect(page.locator('body')).toBeVisible();
  });
});
