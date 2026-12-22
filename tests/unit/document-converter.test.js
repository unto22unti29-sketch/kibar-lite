import test from "node:test";
import assert from "node:assert/strict";
import { buildCanonicalReport, formatDate, MARK, sheetCSV } from "../../src/document-converter/canonical-report.js";

test("formats dates DD/MM/YYYY",()=>assert.equal(formatDate("2026-05-03"),"03/05/2026"));
test("preserves valid fields but marks missing stable identity",()=>{
 const r=buildCanonicalReport({inseminations:[{id:"i1",animal_id:null,ib_date:"2026-05-03",animal_name:"Mawar",farmer_name:"Sari"}]});
 assert.equal(r.sheets.ib[0].animalName,"Mawar");assert.equal(r.sheets.ib[0].damAge,MARK.DOUBTFUL);
 assert.ok(r.exceptions.some(x=>x.id==="i1"));
});
test("maps IB dates by stored ib_number, not transaction count",()=>{
 const r=buildCanonicalReport({inseminations:[
  {id:"i1",animal_id:"a",ib_date:"2026-01-01",ib_number:1},
  {id:"i2",animal_id:"a",ib_date:"2026-02-01",ib_number:3},
  {id:"i3",animal_id:"a",ib_date:"2026-03-01",ib_number:4}],
  animals:[{id:"a",animal_name:"Mawar"}]});
 const row=r.sheets.ib[0];assert.equal(row.ib1,"01/01/2026");assert.equal(row.ib2,"");assert.equal(row.ib3,"01/02/2026");assert.equal(row.ibOther,"01/03/2026");
});
test("flags duplicate stored IB number instead of overwriting it",()=>{
 const r=buildCanonicalReport({inseminations:[
  {id:"i1",animal_id:"a",ib_date:"2026-01-01",ib_number:1},
  {id:"i2",animal_id:"a",ib_date:"2026-02-01",ib_number:1}],
  animals:[{id:"a"}]});
 assert.ok(r.exceptions.some(x=>x.reason.includes("duplikat")));
});
test("keeps every PKB history including rechecks",()=>{
 const r=buildCanonicalReport({inseminations:[{id:"i",animal_id:"a",ib_date:"2026-01-01"}],animals:[{id:"a"}],
 pkbRecords:[{id:"p1",insemination_id:"i",exam_date:"2026-04-01",status:"POSITIF"},{id:"p2",insemination_id:"i",exam_date:"2026-04-20",status:"NEGATIF"}]});
 assert.equal(r.sheets.pkb.length,2);
});
test("does not invent twins from current one-calf birth schema",()=>{
 const r=buildCanonicalReport({inseminations:[{id:"i",animal_id:"a",ib_date:"2026-01-01"}],animals:[{id:"a"}],
 birthRecords:[{id:"b",insemination_id:"i",birth_date:"2026-10-01",calf_name:"Anak",calf_sex:"female"}]});
 assert.equal(r.sheets.birth.length,1);assert.equal(r.sheets.birth[0].childNumber,1);
});
test("filters each sheet by its own transaction date",()=>{
 const r=buildCanonicalReport({inseminations:[{id:"i",animal_id:"a",ib_date:"2025-12-30"}],animals:[{id:"a"}],
 pkbRecords:[{id:"p",insemination_id:"i",exam_date:"2026-04-01"}],birthRecords:[{id:"b",insemination_id:"i",birth_date:"2026-11-01"}]},{year:2026});
 assert.equal(r.sheets.ib.length,0);assert.equal(r.sheets.pkb.length,1);assert.equal(r.sheets.birth.length,1);
});
test("exports exceptions as a dedicated CSV sheet",()=>{
 const r=buildCanonicalReport({inseminations:[{id:"i",animal_id:null,ib_date:"2026-01-01"}]});
 assert.match(sheetCSV(r,"exceptions"),/RAGU/);
});

test("keeps group shading stable for all rows of one animal",()=>{
 const r=buildCanonicalReport({inseminations:[
  {id:"a1",animal_id:"a",ib_date:"2026-01-01",ib_number:1},
  {id:"a2",animal_id:"a",ib_date:"2026-02-01",ib_number:2},
  {id:"b1",animal_id:"b",ib_date:"2026-01-05",ib_number:1}
 ],animals:[{id:"a",animal_name:"Mawar"},{id:"b",animal_name:"Melati"}],
 pkbRecords:[
  {id:"p1",insemination_id:"a1",exam_date:"2026-04-01",status:"POSITIF"},
  {id:"p2",insemination_id:"a2",exam_date:"2026-04-02",status:"NEGATIF"},
  {id:"p3",insemination_id:"b1",exam_date:"2026-04-03",status:"POSITIF"}
 ]});
 assert.notEqual(r.sheets.ib[0]._shade,r.sheets.ib[1]._shade);
 assert.equal(r.sheets.pkb[0]._shade,r.sheets.ib[0]._shade);
 assert.equal(r.sheets.pkb[1]._shade,r.sheets.ib[0]._shade);
 assert.equal(r.sheets.pkb[2]._shade,r.sheets.ib[1]._shade);
});
test("marks EXPIRED only when source explicitly says superseded",()=>{
 const r=buildCanonicalReport({inseminations:[{id:"i",animal_id:"a",ib_date:"2010-01-01"}],animals:[{id:"a"}],
 pkbRecords:[
  {id:"old",insemination_id:"i",exam_date:"2010-04-01",status:"POSITIF",is_superseded:false},
  {id:"sup",insemination_id:"i",exam_date:"2010-05-01",status:"NEGATIF",is_superseded:true}
 ]});
 assert.equal(r.sheets.pkb.find(x=>x.pkbDate==="01/04/2010").notes,"");
 assert.equal(r.sheets.pkb.find(x=>x.pkbDate==="01/05/2010").notes,MARK.EXPIRED);
});
test("formats stored integer maternal age without inventing fractional months",()=>{
 const r=buildCanonicalReport({inseminations:[{id:"i",animal_id:"a",ib_date:"2026-01-01",dam_age_years:3}],animals:[{id:"a"}]});
 assert.equal(r.sheets.ib[0].damAge,"3 tahun 0 bulan");
});
