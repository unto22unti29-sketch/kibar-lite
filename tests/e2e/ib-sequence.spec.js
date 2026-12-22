const { test, expect } = require('@playwright/test');
const fs = require('node:fs');
const path = require('node:path');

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


test.describe('KIBAR 8.1A - migration security contracts', () => {
  test('Batch ownership migration excludes legacy rows and serializes first operational inserts', async () => {
    const migration = fs.readFileSync(path.join(process.cwd(), 'supabase/migrations/20261221203000_kibar_81a_immutable_batch_owner.sql'), 'utf8');
    expect(migration).toContain("ownership_basis text not null default 'FIRST_NEW_OPERATIONAL_IB'");
    expect(migration).toContain('pg_advisory_xact_lock(hashtextextended(v_batch_key, 81081))');
    expect(migration).toContain("if tg_op = 'UPDATE' then");
    expect(migration).toContain('insert into public.ib_batch_ownership');
    expect(migration).toContain("before insert or update of bull, batch");
    expect(migration).not.toMatch(/insert\s+into\s+public\.ib_batch_ownership[\s\S]*?select[\s\S]*?from\s+public\.inseminations/i);
  });

  test('staff documents stay private and admin access requires approved ADMIN/SUPERADMIN', async () => {
    const migration = fs.readFileSync(path.join(process.cwd(), 'supabase/migrations/20261222210000_kibar_staff_profile_documents.sql'), 'utf8');
    expect(migration).toContain("values ('staff-private','staff-private',false,5242880");
    expect(migration).toContain("bucket_id = 'staff-private'");
    expect(migration).toContain("(storage.foldername(name))[2] = auth.uid()::text");
    expect(migration).toContain("p.role in ('ADMIN','SUPERADMIN') and p.approval_status = 'APPROVED'");
    expect(migration).toContain("actor.role in ('ADMIN','SUPERADMIN')");
    expect(migration).toContain("actor.approval_status = 'APPROVED'");
    expect(migration).toContain('revoke all on function public.kibar_guard_staff_admin_fields() from public, anon, authenticated');
  });

  test('staff document metadata enforces owner identity, allowed MIME types and 5 MB maximum', async () => {
    const migration = fs.readFileSync(path.join(process.cwd(), 'supabase/migrations/20261222210000_kibar_staff_profile_documents.sql'), 'utf8');
    expect(migration).toContain("mime_type in ('application/pdf','image/jpeg')");
    expect(migration).toContain('file_size <= 5242880');
    expect(migration).toContain('storage_path text not null unique');
    expect(migration).toContain("storage_path like ('documents/' || user_id::text || '/%')");
    expect(migration).toContain("storage_path like ('documents/' || auth.uid()::text || '/%')");
  });

  test('ADMIN cannot change role; only approved SUPERADMIN can change role fields', async () => {
    const migration = fs.readFileSync(path.join(process.cwd(), 'supabase/migrations/20261222210000_kibar_staff_profile_documents.sql'), 'utf8');
    expect(migration).toContain("v_actor_role not in ('ADMIN'::public.kibar_role, 'SUPERADMIN'::public.kibar_role)");
    expect(migration).toContain("v_actor_role <> 'SUPERADMIN'::public.kibar_role");
    expect(migration).toContain("Hanya SUPERADMIN yang boleh mengubah role akun.");
    expect(migration).toContain("old.role = 'SUPERADMIN'::public.kibar_role");
  });

  test('staff document batch uploads metadata atomically and cleans uploaded objects after failure', async () => {
    // This is a source-contract test: read the checked-in application source
    // directly instead of depending on browser navigation or script execution.
    const source = fs.readFileSync(path.join(process.cwd(), 'index.html'), 'utf8');
    expect(source).toContain('const uploadedPaths=[],metadataRows=[]');
    expect(source).toContain("sb.from('staff_support_documents').insert(metadataRows).select('id')");
    expect(source).toContain("sb.storage.from('staff-private').remove(uploadedPaths)");
    expect(source).toContain('Tidak ada metadata batch yang dinyatakan berhasil.');
  });
});

test.describe('KIBAR 8.1A - login role selector resilience', () => {
  test('role selector remains interactive when Supabase CDN SDK cannot load', async ({ page }) => {
    await page.route('https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2', route => route.abort());
    await page.goto('/');
    const admin = page.locator('[data-role="ADMIN"]');
    await admin.click();
    await expect(admin).toHaveClass(/active/);
    await expect(page.locator('#loginEmail')).toHaveClass(/hide/);
    await expect(page.locator('#loginPhone')).not.toHaveClass(/hide/);
    await expect(page.locator('#loginBtn')).toBeDisabled();
  });

  test('clicking ADMIN switches the actual authentication payload to the WhatsApp alias', async ({ page }) => {
    await page.addInitScript(() => {
      window.supabase = {
        createClient: () => ({
          auth: {
            getSession: async () => ({ data: { session: null }, error: null }),
            signInWithPassword: async credentials => {
              window.__kibarLoginAttempt = credentials;
              return { data: { user: null }, error: new Error('TEST_AUTH_STOP') };
            },
            signOut: async () => ({ error: null })
          },
          from: () => { throw new Error('Profile lookup must not run after mocked auth failure'); },
          functions: { invoke: async () => ({ data: null, error: null }) }
        })
      };
    });
    await page.route('https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2', route => route.abort());
    await page.goto('/');
    await page.locator('[data-role="ADMIN"]').click();
    await page.locator('#phone').fill('081234567890');
    await page.locator('#password').fill('dummy-password');
    await page.locator('#loginBtn').click();
    await expect.poll(() => page.evaluate(() => window.__kibarLoginAttempt?.email)).toBe('6281234567890@kibar.id');
    await expect(page.locator('#authMsg')).toContainText('TEST_AUTH_STOP');
  });

  test('dedicated Petugas portal keeps the role fixed to PETUGAS', async ({ page }) => {
    await page.goto('/?portal=petugas');
    await expect(page.locator('#loginPhone')).not.toHaveClass(/hide/);
    await expect(page.locator('#loginEmail')).toHaveClass(/hide/);
    await expect(page.locator('#auth')).toHaveClass(/staff-portal/);
  });
});
