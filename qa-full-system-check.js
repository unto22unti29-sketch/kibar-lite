const { chromium } = require('playwright');
(async()=>{
 const browser=await chromium.launch({headless:true});
 const errors=[],external=[];
 for(const role of ['SUPERADMIN','ADMIN','PETUGAS','PETERNAK']){
  const page=await browser.newPage({viewport:{width:1365,height:900}});
  page.on('pageerror',e=>errors.push(role+': '+e.message));
  page.on('request',r=>{if(!r.url().startsWith('http://127.0.0.1:4173/'))external.push(r.url())});
  await page.goto('http://127.0.0.1:4173/');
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
  const selection=page.locator('[data-select-record]').first();
  await selection.check();
  if(!(await selection.isChecked()))throw new Error(role+': animal checkbox did not become checked');
  if(!(await selection.locator('xpath=ancestor::article[@data-animal-card]').evaluate(el=>el.classList.contains('is-selected'))))throw new Error(role+': selected animal card style did not update');
  await selection.uncheck();
  if(await selection.isChecked())throw new Error(role+': animal checkbox did not clear');
  await selection.check();
  if(role!=='PETERNAK'){
   await page.locator('[data-record-action="ib"]').first().click();
   await page.locator('#ibEditForm').waitFor({state:'visible',timeout:5000});
   for(const id of ['#ibEditDate','#ibEditBull','#ibEditBatch']) if(!(await page.locator(id).inputValue())) throw new Error(role+': IB edit field '+id+' is empty');
   const animalId=await page.locator('#ibEditPage').getAttribute('id');
   await page.locator('#ibEditCancel').click();
   if(await page.locator('#ibEditPage').count()) throw new Error(role+': IB edit cancel did not close page');
  }
  if(role!=='PETERNAK'){
   await page.locator('[data-page="pkb"]:visible').first().click();
   await page.locator('[data-page="birth"]:visible').first().click();
  } else {
   if(await page.locator('#pkbNav').isVisible()||await page.locator('#birthNav').isVisible()) throw new Error('PETERNAK unexpectedly has operational input navigation');
  }
  await page.close();
 }
 if(errors.length)throw new Error('JS errors: '+errors.join('; '));
 if(external.length)throw new Error('External requests: '+external.join(', '));
 await browser.close();
 console.log('PASS: four demo roles login, navigate search/PKB/birth, selection control, zero external network requests.');
})().catch(e=>{console.error(e);process.exit(1)});
