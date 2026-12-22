import test from "node:test";
import assert from "node:assert/strict";
import { buildCanonicalReport, formatDate, MARK } from "../../src/document-converter/canonical-report.js";

test("formats dates as DD/MM/YYYY", () => {
  assert.equal(formatDate("2026-05-03"), "03/05/2026");
});
test("does not invent identity and keeps valid display fields", () => {
  const report = buildCanonicalReport({
    inseminations:[{id:"ib1",animal_id:null,ib_date:"2026-05-03",animal_name:"Mawar",farmer_name:"Sari",dam_age_years:null}],
    animals:[],pkbRecords:[],birthRecords:[]
  });
  assert.equal(report.sheets.ib[0].animalName,"Mawar");
  assert.equal(report.sheets.ib[0].damAge,MARK.DOUBTFUL);
  assert.ok(report.exceptions.some(x=>x.id==="ib1" && x.status===MARK.DOUBTFUL));
});
test("keeps every PKB history row, including rechecks", () => {
  const report = buildCanonicalReport({
    inseminations:[{id:"ib1",animal_id:"a1",ib_date:"2026-01-01",animal_name:"Mawar"}],
    animals:[{id:"a1",animal_name:"Mawar"}],
    pkbRecords:[{id:"p1",insemination_id:"ib1",exam_date:"2026-04-01",status:"positive"},{id:"p2",insemination_id:"ib1",exam_date:"2026-04-20",status:"negative"}],
    birthRecords:[]
  });
  assert.equal(report.sheets.pkb.length,2);
});
test("does not fabricate twin rows from the current one-record birth model", () => {
  const report = buildCanonicalReport({
    inseminations:[{id:"ib1",animal_id:"a1",ib_date:"2026-01-01",animal_name:"Mawar"}],
    animals:[{id:"a1",animal_name:"Mawar"}],pkbRecords:[],
    birthRecords:[{id:"b1",insemination_id:"ib1",birth_date:"2026-10-01",calf_name:"Anak Mawar",calf_sex:"female"}]
  });
  assert.equal(report.sheets.birth.length,1);
  assert.equal(report.sheets.birth[0].childNumber,1);
});
test("filters each sheet using its own transaction date", () => {
  const report = buildCanonicalReport({
    inseminations:[{id:"ib1",animal_id:"a1",ib_date:"2025-12-30",animal_name:"Mawar"}],
    animals:[{id:"a1",animal_name:"Mawar"}],
    pkbRecords:[{id:"p1",insemination_id:"ib1",exam_date:"2026-04-01",status:"positive"}],
    birthRecords:[{id:"b1",insemination_id:"ib1",birth_date:"2026-11-01",calf_name:"Anak",calf_sex:"male"}]
  },{year:2026});
  assert.equal(report.sheets.ib.length,0);
  assert.equal(report.sheets.pkb.length,1);
  assert.equal(report.sheets.birth.length,1);
});
