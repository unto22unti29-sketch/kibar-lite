import test from "node:test";
import assert from "node:assert/strict";
import { buildCanonicalReport, CSV_HEADERS, CSV_FIELDS_BY_SHEET } from "../../src/document-converter/canonical-report.js";

const animal={id:"animal-1",farmer_name:"Peternak A",animal_name:"Induk A",village:"Desa A",district:"Tuban",dam_type:"Sapi"};
const ib=(id,date,extra={})=>({id,animal_id:"animal-1",ib_date:date,ib_number:1,dam_age_years:4,farmer_name:"Peternak A",animal_name:"Induk A",...extra});
const reminder=(insemination_id,type,due_date,effective_status="AKAN_DATANG")=>({insemination_id,reminder_type:type,due_date,effective_status});

test("preview takes PKB and birth due dates from reminder-service payload, including completed reminders",()=>{
 const report=buildCanonicalReport({inseminations:[ib("ib-1","2026-08-10")],animals:[animal],
  pkbRecords:[{id:"pkb-1",insemination_id:"ib-1",exam_date:"2026-12-10",status:"POSITIF",is_superseded:false}],
  birthRecords:[{id:"birth-1",insemination_id:"ib-1",birth_date:"2027-05-24",calf_name:"Pedet A",calf_sex:"BETINA",calf_age_months:0,calf_age_days:0,is_superseded:false}],
  reminderItems:[reminder("ib-1","PKB","2026-12-10","SELESAI"),reminder("ib-1","KELAHIRAN","2027-05-22","SELESAI")]});
 assert.equal(report.sheets.ib[0].suggestedPkbDate,"10/12/2026");
 assert.equal(report.sheets.ib[0].actualPkbDate,"10/12/2026");
 assert.equal(report.sheets.ib[0].suggestedBirthDate,"22/05/2027");
 assert.equal(report.sheets.ib[0].actualBirthDate,"24/05/2027");
 assert.equal(report.sheets.pkb[0].suggestedPkbDate,"10/12/2026");
 assert.equal(report.sheets.pkb[0].suggestedBirthDate,"22/05/2027");
 assert.equal(report.sheets.birth[0].suggestedBirthDate,"22/05/2027");
});

test("newer IB cycle receives the reminder schedule; old cycles do not inherit it",()=>{
 const report=buildCanonicalReport({inseminations:[ib("ib-old","2026-01-10"),ib("ib-new","2026-08-10",{ib_number:2})],animals:[animal],
  pkbRecords:[{id:"pkb-old",insemination_id:"ib-old",exam_date:"2026-05-10",status:"POSITIF"},{id:"pkb-new",insemination_id:"ib-new",exam_date:"2026-12-10",status:"POSITIF"}],
  birthRecords:[],
  reminderItems:[reminder("ib-new","PKB","2026-12-10","SELESAI"),reminder("ib-new","KELAHIRAN","2027-05-22","AKAN_DATANG")]});
 assert.equal(report.sheets.ib[0].suggestedPkbDate,"10/12/2026");
 assert.equal(report.sheets.ib[0].suggestedBirthDate,"22/05/2027");
 const old=report.sheets.pkb.find(row=>row.ibDate==="10/01/2026");
 assert.equal(old.suggestedPkbDate,"");
 const current=report.sheets.pkb.find(row=>row.ibDate==="10/08/2026");
 assert.equal(current.suggestedPkbDate,"10/12/2026");
});

test("negative PKB has no birth reminder, and all export header-field mappings remain aligned",()=>{
 const report=buildCanonicalReport({inseminations:[ib("ib-1","2026-08-10")],animals:[animal],
  pkbRecords:[{id:"pkb-1",insemination_id:"ib-1",exam_date:"2026-12-10",status:"NEGATIF"}],birthRecords:[],
  reminderItems:[reminder("ib-1","PKB","2026-12-10","SELESAI")]});
 assert.equal(report.sheets.ib[0].suggestedBirthDate,"");
 for(const sheet of ["ib","pkb","birth"])assert.equal(CSV_HEADERS[sheet].length,CSV_FIELDS_BY_SHEET[sheet].length);
 for(const label of ["Saran Kunjungan PKB","Laporan PKB Aktual","Saran Kunjungan Kelahiran","Laporan Kelahiran Aktual"])assert.ok(CSV_HEADERS.ib.includes(label));
 assert.ok(!CSV_HEADERS.ib.some(header=>/aksi|edit/i.test(header)));
});
