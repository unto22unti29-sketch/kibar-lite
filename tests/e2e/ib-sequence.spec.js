const { test, expect } = require('@playwright/test');

test.describe('KIBAR 8.1A - IB sequence source contract', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/');
  });

  test('IB pertama uses the agreed editable 1–15 sequence selector', async ({ page }) => {
    const field = page.locator('#ibSequence');
    await expect(field).toHaveJSProperty('tagName', 'SELECT');
    await expect(field.locator('option')).toHaveCount(15);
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
    expect(source).toContain('id="ibEditNumber" required');
    expect(source).toContain('<option value="15">15</option>');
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

test.describe('KIBAR 8.1A - Bull and Batch pairing contract', () => {
  test.beforeEach(async ({ page }) => { await page.goto('/'); });

  test('Batch suggestions are restricted to the currently selected Bull', async ({ page }) => {
    const source = (await page.locator('script').allTextContents()).join('\\n');
    expect(source).toContain("ibBullBatchPairs.filter(p=>p.bull_normalized===selectedBull).map(p=>p.batch)");
    expect(source).toContain("const selectedBull=String($('ibBull')?.value||'').trim().toLocaleLowerCase('id')");
    expect(source).toContain("if(kind==='bull'){const batchInput=$('ibBatch');if(batchInput){batchInput.value='';");
  });

  test('Bull focus refreshes saved pair data and suppression list before showing suggestions', async ({ page }) => {
    const source = (await page.locator('script').allTextContents()).join('\\n');
    expect(source).toContain("sb.from('ib_suggestion_suppressions').select('kind,normalized_value')");
    expect(source).toContain("input.addEventListener('focus',async()=>{const ok=await refreshIbBullBatchPairs()");
    expect(source).toContain("ibSuppressedSuggestions=hiddenResult.data||[]");
  });

  test('successful IB save reloads persisted Bull-Batch pairs instead of trusting local-only suggestions', async ({ page }) => {
    const source = (await page.locator('script').allTextContents()).join('\\n');
    expect(source).toContain("const pairsRefreshed=await refreshIbBullBatchPairs()");
    expect(source).toContain("fetchAllIbBullBatchRows()");
  });
  test('legacy Bull-Batch history is suggestion-only and does not become a permanent owner', async ({ page }) => {
    const source = (await page.locator('script').allTextContents()).join('\\n');
    expect(source).toContain('Histori demo lama hanya menjadi sumber saran, bukan pemilik Batch.');
    expect(source).toContain('ibBatchOwners=new Map();ibBatchOwnershipConflicts=[]');
    expect(source).not.toContain('ibBatchOwners.set(batchKey');
    expect(source).not.toContain('earliest historical IB');
  });

  test('new Bull-Batch ownership is enforced by the database trigger, not legacy UI history', async ({ page }) => {
    const source = (await page.locator('script').allTextContents()).join('\\n');
    expect(source).toContain('trigger DB mencatat pemilik dari data baru');
    expect(source).not.toContain('Batch sudah menjadi milik Bull');
  });

  test('repeat IB refreshes suggestions and delegates permanent ownership enforcement to the database trigger', async ({ page }) => {
    const source = (await page.locator('script').allTextContents()).join('\\n');
    expect(source).toContain('const ownershipLoaded=await refreshIbBullBatchPairs()');
    expect(source).toContain('Histori lama tidak menjadi kunci; trigger DB mengunci pasangan baru secara atomik.');
    expect(source).toContain("sb.from('inseminations').insert({created_by:me.id");
    expect(source).not.toContain('ibBatchOwners.get(normalizeIbPairValue(changes.batch))');
  });

  test('startup uses the same ownership resolver before exposing Bull and Batch recommendations', async ({ page }) => {
    const source = (await page.locator('script').allTextContents()).join('\\n');
    expect(source).toContain("const refreshed=await refreshIbBullBatchPairs()");
    expect(source).toContain("if(!refreshed){");
    expect(source).toContain("ibBullSuggestions=[];ibBatchSuggestions=[];ibBullBatchPairs=[]");
    expect(source).not.toContain("ibBatchSuggestions=[...new Set(rows.map(x=>(x.batch||'').trim()).filter(Boolean))]");
  });

  test('KUDA can be suggested as a Bull sample without hardcoding or inserting fixture data', async ({ page }) => {
    const source = (await page.locator('script').allTextContents()).join('\\n');
    expect(source).toContain("kind==='bull'?ibBullSuggestions");
    expect(source).toContain("rowsResult.map(x=>[normalize(x.bull),String(x.bull||'').trim()])");
    expect(source).not.toContain("ibBullSuggestions.push('KUDA')");
    expect(source).not.toContain("bull:'KUDA'");
  });

  test('historical pairs remain available as suggestions without owner priority', async ({ page }) => {
    const source = (await page.locator('script').allTextContents()).join('\\n');
    expect(source).toContain('ibBullBatchPairs=[...new Map(rowsResult.map(row=>');
    expect(source).toContain("ibBullBatchPairs.filter(p=>p.bull_normalized===selectedBull).map(p=>p.batch)");
  });

});
