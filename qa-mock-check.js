const { chromium } = require('playwright');
const path = require('path');
const fs = require('fs');
(async()=>{
 const browser=await chromium.launch({headless:true});
 const page=await browser.newPage();
 const errors=[]; const external=[];
 page.on('pageerror',e=>errors.push(e.message));
 page.on('request',r=>{if(!r.url().startsWith('http://127.0.0.1:4173/')) external.push(r.url());});
 await page.goto('http://127.0.0.1:4173/qa-mock.html');
 await page.waitForSelector('.animal');
 const out='qa-screenshots';fs.mkdirSync(out,{recursive:true});
 for(const [name,w,h] of [['hp',390,844],['tablet',768,1024]]){
  await page.setViewportSize({width:w,height:h});
  for(const [tab,file] of [['search','pencarian'],['pkb','input-pkb'],['birth','input-kelahiran']]){
   await page.locator('[data-tab="'+tab+'"]').click();
   await page.screenshot({path:path.join(out,file+'-'+name+'-'+w+'x'+h+'.png'),fullPage:true});
  }
 }
 await page.locator('[data-tab="search"]').click();
 await page.getByLabel('Cari nama ternak atau peternak').fill('Mawar');
 if(await page.locator('.animal').count()!==1) throw new Error('Pencarian nama ternak gagal');
 await page.locator('.animal').click();
 if(await page.locator('.animal').getAttribute('aria-pressed')!=='true') throw new Error('Kartu tidak terpilih');
 await page.locator('.animal').click();
 if(await page.locator('.animal').getAttribute('aria-pressed')!=='false') throw new Error('Pembatalan pilihan gagal');
 await page.getByLabel('Cari nama ternak atau peternak').fill('nama-tidak-ada');
 if(!(await page.getByText('Tidak ada data yang cocok')).isVisible()) throw new Error('Empty state tidak muncul');
 await page.getByLabel('Cari nama ternak atau peternak').fill('');
 await page.locator('#district').selectOption('Tuban');
 await page.locator('#village').selectOption('Latsari');
 await page.locator('#reset').click();
 if(await page.locator('#district').inputValue()!==''||await page.locator('#village').inputValue()!=='') throw new Error('Reset filter tidak bersih');
 await page.locator('[data-tab="pkb"]').click();
 await page.locator('#pkbDate').fill('2026-12-15');await page.locator('#pkbResult').selectOption('POSITIF');await page.locator('#savePkb').click();
 if(!(await page.locator('#pkbNotice').isVisible())) throw new Error('Konfirmasi PKB tidak muncul');
 await page.locator('[data-tab="birth"]').click();
 await page.locator('#birthDate').fill('2026-12-15');await page.locator('#calves').selectOption('1');await page.locator('#saveBirth').click();
 if(!(await page.locator('#birthNotice').isVisible())) throw new Error('Konfirmasi kelahiran tidak muncul');
 if(errors.length) throw new Error('JavaScript errors: '+errors.join('; '));
 if(external.length) throw new Error('External network request detected: '+external.join(', '));
 await browser.close();
 console.log('PASS: search, empty state, filters/reset, select/unselect, PKB, birth, mobile/tablet screenshots, no external requests.');
})().catch(e=>{console.error(e);process.exit(1);});
