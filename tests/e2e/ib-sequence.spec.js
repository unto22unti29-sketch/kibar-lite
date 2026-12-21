const { test, expect } = require('@playwright/test');

test.describe('KIBAR 8.1A - IB sequence source contract', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/');
  });

  test('IB pertama exposes an editable positive integer field', async ({ page }) => {
    const field = page.locator('#ibSequence');
    await expect(field).toHaveAttribute('type', 'number');
    await expect(field).toHaveAttribute('min', '1');
    await expect(field).toHaveAttribute('step', '1');
    await expect(field).not.toHaveAttribute('readonly', '');
    await expect(field).not.toBeDisabled();
    await expect(field).toHaveValue('1');
  });

  test('initial IB persists the petugas-entered number and rejects invalid values', async ({ page }) => {
    const scripts = await page.locator('script').allTextContents();
    const source = scripts.join('\n');
    expect(source).toContain("const enteredNumber=Number($('ibSequence').value)");
    expect(source).toContain('!Number.isInteger(enteredNumber)||enteredNumber<1');
    expect(source).toContain('row.ib_number=enteredNumber');
    expect(source).toContain("sb.from('inseminations').insert(row)");
  });

  test('repeat IB exposes editable number and derives recommendation from latest saved number + 1', async ({ page }) => {
    const scripts = await page.locator('script').allTextContents();
    const source = scripts.join('\n');
    expect(source).toContain('id="ibEditNumber" type="number" min="1" step="1"');
    expect(source).toContain("select('id,ib_date,animal_id,ib_number,created_at')");
    expect(source).toContain("(Number(latest?.ib_number)||0)+1");
    expect(source).toContain('ib_number:number');
    expect(source).toContain('Number.isInteger(number)||number<1');
    expect(source).toContain("action:'IB_REPEAT_CREATED'");
    expect(source).not.toContain('IB_REPEAT_CREATED_IN_SIMULATION');
  });

  test('latest repeat ordering has a deterministic id tie-breaker', async ({ page }) => {
    const scripts = await page.locator('script').allTextContents();
    const source = scripts.join('\n');
    expect(source).toContain("String(b.created_at||'').localeCompare(String(a.created_at||''))||String(b.id||'').localeCompare(String(a.id||''))");
  });

  test('initial sequence lookup uses saved IB number and deterministic ordering', async ({ page }) => {
    const scripts = await page.locator('script').allTextContents();
    const source = scripts.join('\n');
    expect(source).toContain("select('ib_number').eq('animal_id',animalId).order('created_at',{ascending:false}).order('id',{ascending:false}).limit(1).maybeSingle()");
    expect(source).toContain('Number(data?.ib_number)||0)+1');
    expect(source).toContain('Riwayat IB belum dapat dibaca; nomor belum direkomendasikan.');
  });
});
