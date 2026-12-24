import test from "node:test";
import assert from "node:assert/strict";
import { buildCanonicalReport, CSV_HEADERS, CSV_FIELDS_BY_SHEET } from "../../src/document-converter/canonical-report.js";

const animal = { id:"animal-1", farmer_name:"Peternak A", animal_name:"Induk A", village:"Desa A", district:"Tuban", dam_type:"Sapi" };
const ib = (id, date, extra={}) => ({ id, animal_id:"animal-1", ib_date:date, ib_number:1, dam_age_years:4, farmer_name:"Peternak A", animal_name:"Induk A", ...extra });

test("PKB recommendation follows the reminder calendar-month rule, including month-end clamp", () => {
 const report=buildCanonicalReport({inseminations:[ib("ib-1","2026-10-31")],animals:[animal],
  pkbRecords:[{id:"pkb-1",insemination_id:"ib-1",exam_date:"2027-02-28",status:"POSITIF",is_superseded:false}],birthRecords:[]});
 assert.equal(report.sheets.ib[0].suggestedPkbDate,"28/02/2027");
 assert.equal(report.sheets.ib[0].actualPkbDate,"28/02/2027");
 assert.equal(report.sheets.ib[0].suggestedBirthDate,"12/08/2027");
});

test("birth recommendation requires effective positive PKB and actual dates come from operational records", () => {
 const report=buildCanonicalReport({inseminations:[ib("ib-1","2026-08-10")],animals:[animal],
  pkbRecords:[{id:"pkb-1",insemination_id:"ib-1",exam_date:"2026-12-10",status:"POSITIF",is_superseded:false}],
  birthRecords:[{id:"birth-1",insemination_id:"ib-1",birth_date:"2027-05-24",calf_name:"Pedet A",calf_sex:"BETINA",calf_age_months:0,calf_age_days:0,is_superseded:false}]});
 assert.equal(report.sheets.ib[0].suggestedBirthDate,"22/05/2027");
 assert.equal(report.sheets.ib[0].actualBirthDate,"24/05/2027");
 assert.equal(report.sheets.birth[0].suggestedBirthDate,"22/05/2027");
 assert.equal(report.sheets.birth[0].birthDate,"24/05/2027");
 const negative=buildCanonicalReport({inseminations:[ib("ib-1","2026-08-10")],animals:[animal],
  pkbRecords:[{id:"pkb-1",insemination_id:"ib-1",exam_date:"2026-12-10",status:"NEGATIF",is_superseded:false}],birthRecords:[]});
 assert.equal(negative.sheets.ib[0].suggestedBirthDate,"");
});

test("newest IB supersedes old-cycle schedule; superseded records do not become actual reports", () => {
 const report=buildCanonicalReport({inseminations:[ib("ib-old","2026-01-10"),ib("ib-new","2026-08-10",{ib_number:2})],animals:[animal],
  pkbRecords:[
   {id:"pkb-old",insemination_id:"ib-old",exam_date:"2026-05-10",status:"POSITIF",is_superseded:false},
   {id:"pkb-new",insemination_id:"ib-new",exam_date:"2026-12-10",status:"POSITIF",is_superseded:false},
   {id:"pkb-sup",insemination_id:"ib-new",exam_date:"2026-12-20",status:"NEGATIF",is_superseded:true}
  ],
  birthRecords:[
   {id:"birth-old",insemination_id:"ib-old",birth_date:"2026-10-22",is_superseded:false},
   {id:"birth-new",insemination_id:"ib-new",birth_date:"2027-05-24",is_superseded:false}
  ]});
 assert.equal(report.sheets.ib.length,1);
 assert.equal(report.sheets.ib[0].suggestedPkbDate,"10/12/2026");
 assert.equal(report.sheets.ib[0].actualPkbDate,"10/12/2026");
 assert.equal(report.sheets.ib[0].suggestedBirthDate,"22/05/2027");
 assert.equal(report.sheets.ib[0].actualBirthDate,"24/05/2027");
 const oldPkb=report.sheets.pkb.find(row=>row.pkbDate==="10/05/2026");
 assert.equal(oldPkb.suggestedPkbDate,"");
});

test("export headers and field mappings remain aligned and contain no action column", () => {
 for(const sheet of ["ib","pkb","birth"]) assert.equal(CSV_HEADERS[sheet].length,CSV_FIELDS_BY_SHEET[sheet].length);
 for(const label of ["Saran Kunjungan PKB","Laporan PKB Aktual","Saran Kunjungan Kelahiran","Laporan Kelahiran Aktual"]) assert.ok(CSV_HEADERS.ib.includes(label));
 assert.ok(CSV_HEADERS.pkb.includes("Saran Kunjungan PKB"));
 assert.ok(CSV_HEADERS.pkb.includes("Laporan PKB Aktual"));
 assert.ok(CSV_HEADERS.birth.includes("Saran Kunjungan Kelahiran"));
 assert.ok(CSV_HEADERS.birth.includes("Laporan Kelahiran Aktual"));
 assert.ok(!CSV_HEADERS.ib.some(header=>/aksi|edit/i.test(header)));
});
