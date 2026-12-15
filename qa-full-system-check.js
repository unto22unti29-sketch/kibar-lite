const { chromium } = require('playwright');
(async()=>{
 const browser=await chromium.launch({headless:true});
 const errors=[],external=[];
 for(const role of ['SUPERADMIN','ADMIN','PETUGAS','PETERNAK']){
  const page=await browser.newPage({viewport:{width:1365,height:900}});
  page.on('pageerror',e=>errors.push(role+': '+e.message));
  page.on('request',r=>{if(!r.url().startsWith('http://127.0.0.1:4173/'))external.push(r.url())});
  await page.goto('http://127.0.0.1:4173/?simulation=1');
  await page.locator('[data-role="'+role+'"]').click();
  if(role==='SUPERADMIN') await page.locator('#email').fill('superadmin@kibar.test');
  else await page.locator('#phone').fill('08120000000'+({ADMIN:2,PETUGAS:3,PETERNAK:4}[role]));
  await page.locator('#password').fill('KIBARdemo1!');
  await page.locator('#loginBtn').click();
  await page.locator('#app').waitFor({state:'visible',timeout:10000});
  await page.locator('[data-page="records"]:visible').first().click();
  await page.locator('#searchRecords').fill('Mawar');
  await page.locator('#filterRecords').click();
  await page.locator('[data-select-record]').first().waitFor({state:'visible',timeout:10000});
  const groupedCards=page.locator('[data-animal-card]');
  if(await groupedCards.count()!==1) throw new Error(role+': repeat IB records must render as one animal card');
  if(!(await page.locator('.animal-history-btn.ib').textContent()).includes('2 catatan')) throw new Error(role+': IB history count should be two');
  for(const selector of ['.animal-history-btn.ib','.animal-history-btn.pkb','.animal-history-btn.birth','.animal-action-ib','.animal-action-pkb','.animal-detail-btn']){
   if(await page.locator(selector).count()!==1) throw new Error(role+': missing history/action control '+selector);
  }
  await page.locator('.animal-history-btn.ib').click();
  await page.locator('#animalHistoryModal').waitFor({state:'visible'});
  if(await page.locator('#animalHistoryModal .animal-history-item').count()!==2) throw new Error(role+': IB history modal should show both service records');
  await page.locator('.animal-history-close').click();
  const selection=page.locator('[data-select-record]').first();
  await selection.check();
  if(!(await selection.isChecked()))throw new Error(role+': animal checkbox did not become checked');
  if(!(await selection.locator('xpath=ancestor::article[@data-animal-card]').evaluate(el=>el.classList.contains('is-selected'))))throw new Error(role+': selected animal card style did not update');
  await selection.uncheck();
  if(await selection.isChecked())throw new Error(role+': animal checkbox did not clear');
  await selection.check();
  if(role!=='PETERNAK'){
   const before=await page.evaluate(()=>({count:window.__KIBAR_SIMULATION__.db.inseminations.length,first:window.__KIBAR_SIMULATION__.db.inseminations.find(x=>x.id==='ib-1')}));
   await page.locator('[data-record-action="ib"]').first().click();
   await page.locator('#ibEditForm').waitFor({state:'visible',timeout:5000});
   for(const id of ['#ibEditDate','#ibEditBull','#ibEditBatch']) if(!(await page.locator(id).inputValue())) throw new Error(role+': IB repeat field '+id+' is empty');
   await page.waitForFunction(()=>{const n=document.querySelector('#ibEditNumber');return n&&n.value!=='Menghitung…'&&!!document.querySelector('#ibEditSave')&&!document.querySelector('#ibEditSave').disabled});
   await page.locator('#ibEditSave').click();
   await page.locator('#ibEditPage').waitFor({state:'detached',timeout:5000});
   await page.locator('#kibarSuccessPopup button').click();
   const after=await page.evaluate(()=>({count:window.__KIBAR_SIMULATION__.db.inseminations.length,first:window.__KIBAR_SIMULATION__.db.inseminations.find(x=>x.id==='ib-1'),audit:window.__KIBAR_SIMULATION__.db.kibar_audit_logs.slice(-1)[0]}));
   if(after.count!==before.count+1) throw new Error(role+': IB repeat did not append exactly one new transaction');
   if(JSON.stringify(after.first)!==JSON.stringify(before.first)) throw new Error(role+': original IB record was modified');
   if(after.audit?.action!=='IB_REPEAT_CREATED') throw new Error(role+': repeat IB audit event missing');
  }
  if(role!=='PETERNAK'){
   await page.locator('[data-page="pkb"]:visible').first().click();
   await page.locator('[data-page="birth"]:visible').first().click();
  } else {
   if(await page.locator('#pkbNav').isVisible()||await page.locator('#birthNav').isVisible()) throw new Error('PETERNAK unexpectedly has operational input navigation');
  }
  await page.close();
 }
 const portal=await browser.newPage({viewport:{width:390,height:844}});
 portal.on('pageerror',e=>errors.push('STAFF_PORTAL: '+e.message));
 portal.on('request',r=>{if(!r.url().startsWith('http://127.0.0.1:4173/'))external.push(r.url())});
 await portal.goto('http://127.0.0.1:4173/petugas/?simulation=1');
 await portal.waitForURL(url=>url.searchParams.get('portal')==='petugas'&&url.searchParams.get('simulation')==='1');
 if(await portal.locator('.roles [data-role]').count()!==4)throw new Error('General login must retain four role choices');
 if(await portal.locator('.roles').isVisible())throw new Error('Public Petugas portal must hide general role selector');
 if(await portal.locator('#tabUp').isVisible())throw new Error('Public Petugas portal must not show registration/other portal tab');
 if((await portal.locator('#loginPhone span').textContent()).trim()!=='Nomor WhatsApp')throw new Error('Public Petugas portal must show WhatsApp identifier');
 await portal.screenshot({path:'qa-screenshots/petugas-login-mobile.png',fullPage:true});
 await portal.locator('#phone').fill('081200000003');
 await portal.locator('#password').fill('KIBARdemo1!');
 await portal.locator('#loginBtn').click();
 await portal.locator('#app').waitFor({state:'visible',timeout:10000});
 if(!(await portal.locator('#app').isVisible()))throw new Error('Petugas portal login did not open the application dashboard');if(!(await portal.locator('#whoName').textContent()).toLowerCase().includes('petugas'))throw new Error('Petugas portal did not open the Petugas dashboard');
 await portal.close();
 if(errors.length)throw new Error('JS errors: '+errors.join('; '));
 if(external.length)throw new Error('External requests: '+external.join(', '));
 await browser.close();
 console.log('PASS: four general roles, dedicated Petugas login UI/auth, repeat IB append-only, navigation, zero external network requests.');
})().catch(e=>{console.error(e);process.exit(1)});
