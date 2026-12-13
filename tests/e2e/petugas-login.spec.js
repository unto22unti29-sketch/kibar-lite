const { test, expect } = require('@playwright/test');

test.describe('Portal Petugas — smoke tests tanpa transaksi database', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/petugas/');
  });

  test('menampilkan form login dan kontrol utama', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Masuk ke Aplikasi' })).toBeVisible();
    await expect(page.locator('#loginPhone')).toBeVisible();
    await expect(page.locator('#loginPassword')).toBeVisible();
    await expect(page.locator('#loginBtn')).toBeVisible();
    await expect(page.locator('#openRegister')).toBeVisible();
  });

  test('membuka dan menampilkan form pendaftaran petugas', async ({ page }) => {
    await page.locator('#openRegister').click();
    await expect(page.getByRole('heading', { name: 'Pendaftaran Petugas' })).toBeVisible();
    await expect(page.locator('#fullName')).toBeVisible();
    await expect(page.locator('#phone')).toBeVisible();
    await expect(page.locator('#district')).toBeVisible();
    await expect(page.locator('#newPassword')).toBeVisible();
    await expect(page.locator('#confirmPassword')).toBeVisible();
  });

  test('kontrol tampil/sembunyi password bekerja', async ({ page }) => {
    await expect(page.locator('#loginPassword')).toHaveAttribute('type', 'password');
    await page.locator('[data-eye="loginPassword"]').click();
    await expect(page.locator('#loginPassword')).toHaveAttribute('type', 'text');
  });

  test('halaman tetap dapat digunakan pada viewport ponsel', async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await page.reload();
    await expect(page.locator('#loginBtn')).toBeVisible();
    await expect(page.locator('body')).toHaveJSProperty('scrollWidth', 390);
  });
});
