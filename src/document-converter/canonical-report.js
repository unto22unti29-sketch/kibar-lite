/**
 * KIBAR Smart Document Converter — isolated, read-only mapping core.
 * Only operational records supplied by the caller are mapped. No DB writes,
 * guessed identity, fabricated child rows, or implicit expiry classification.
 */
export const CONVERTER_VERSION = "0.2.0";
export const MARK = Object.freeze({ DOUBTFUL: "RAGU", EXPIRED: "EXPIRED" });

const text = v => v == null ? "" : String(v).trim();
const dateValue = v => {
  if (!v) return null;
  const d = new Date(`${String(v).slice(0,10)}T00:00:00Z`);
  return Number.isNaN(d.getTime()) ? null : d;
};
export const formatDate = v => {
  const d = dateValue(v);
  return d ? [String(d.getUTCDate()).padStart(2,"0"),String(d.getUTCMonth()+1).padStart(2,"0"),d.getUTCFullYear()].join("/") : "";
};
const yearOf = v => dateValue(v)?.getUTCFullYear() ?? null;
const ageAt = years => {
  if (years == null || !Number.isFinite(Number(years)) || Number(years) < 0) return MARK.DOUBTFUL;
  const months = Math.round(Number(years) * 12);
  return `${Math.floor(months/12)} tahun ${months%12} bulan`;
};
const stableAnimalKey = ib => text(ib?.animal_id) || `unlinked:${text(ib?.id)}`;
const inYear = (date, year) => !year || yearOf(date) === Number(year);
const markIfMissing = (value, status) => value || status || "";
const groupOrder = (ib, order) => order.get(stableAnimalKey(ib)) ?? Number.MAX_SAFE_INTEGER;

export function buildCanonicalReport(input, { year = null, classifyExpiredBefore = null } = {}) {
  const ibs = Array.isArray(input?.inseminations) ? input.inseminations : [];
  const animals = new Map((input?.animals || []).map(a => [text(a.id), a]));
  const pkbs = Array.isArray(input?.pkbRecords) ? input.pkbRecords : [];
  const births = Array.isArray(input?.birthRecords) ? input.birthRecords : [];
  const exceptions = [];
  const groups = new Map();
  const sortedIB = [...ibs].sort((a,b) => (dateValue(a.ib_date)?.getTime() ?? 0) - (dateValue(b.ib_date)?.getTime() ?? 0) || text(a.id).localeCompare(text(b.id)));
  for (const ib of sortedIB) {
    const key = stableAnimalKey(ib);
    if (!groups.has(key)) groups.set(key, []);
    groups.get(key).push(ib);
  }
  const order = new Map([...groups.keys()].map((key,index)=>[key,index]));
  const ibById = new Map(ibs.map(ib=>[text(ib.id),ib]));
  const animalFor = ib => animals.get(text(ib?.animal_id));
  const identityStatus = (ib, record, id) => {
    if (!ib || !ib.animal_id || !animalFor(ib)) {
      exceptions.push({record,id:text(id),status:MARK.DOUBTFUL,reason:!ib ? "Relasi ke IB tidak ditemukan" : !ib.animal_id ? "Identitas ternak permanen tidak tersedia" : "animal_id tidak ditemukan pada data animals"});
      return MARK.DOUBTFUL;
    }
    return "";
  };
  const expiredStatus = (date, isSuperseded=false) =>
    isSuperseded || (classifyExpiredBefore && date && date < classifyExpiredBefore) ? MARK.EXPIRED : "";

  const ibRows = [];
  let serial = 0;
  for (const [key, group] of groups) {
    const first = group[0], animal = animalFor(first);
    const identity = identityStatus(first,"IB",first.id);
    const row = {
      no:++serial,
      farmer:text(animal?.farmer_name)||text(first.farmer_name),
      address:[text(animal?.village)||text(first.village),text(animal?.district)||text(first.district)].filter(Boolean).join(", "),
      animalName:text(animal?.animal_name)||text(first.animal_name),
      ibDate:formatDate(first.ib_date),
      damType:text(animal?.dam_type)||text(first.dam_type),
      damAge:ageAt(first.dam_age_years),
      bull:text(first.bull),batch:text(first.batch),
      ib1:"",ib2:"",ib3:"",ibOther:"",
      _key:key,_order:order.get(key)
    };
    group.forEach((record,index)=>{
      const date= formatDate(record.ib_date);
      if(index===0) row.ib1=date;
      else if(index===1) row.ib2=date;
      else if(index===2) row.ib3=date;
      else row.ibOther=[row.ibOther,date].filter(Boolean).join("; ");
      if(!record.animal_id) identityStatus(record,"IB",record.id);
    });
    if(row.damAge===MARK.DOUBTFUL) exceptions.push({record:"IB",id:text(first.id),status:MARK.DOUBTFUL,reason:"Usia indukan tidak tersedia atau tidak valid"});
    if(inYear(first.ib_date,year)) ibRows.push(row);
  }

  const pkbRows = pkbs.filter(p=>inYear(p.exam_date,year)).sort((a,b)=>{
    const ai=ibById.get(text(a.insemination_id)),bi=ibById.get(text(b.insemination_id));
    return groupOrder(ai,order)-groupOrder(bi,order) || (dateValue(a.exam_date)?.getTime()??0)-(dateValue(b.exam_date)?.getTime()??0) || text(a.id).localeCompare(text(b.id));
  }).map((p,index)=>{
    const ib=ibById.get(text(p.insemination_id)),animal=animalFor(ib),status=identityStatus(ib,"PKB",p.id);
    const expired=expiredStatus(p.exam_date,p.is_superseded);
    return {no:index+1,farmer:text(animal?.farmer_name)||text(ib?.farmer_name),
      animalName:markIfMissing(text(animal?.animal_name)||text(ib?.animal_name),status),
      ibNumber:ib?.ib_number??"",ibDate:formatDate(ib?.ib_date),pkbDate:formatDate(p.exam_date),
      result:text(p.status),notes:expired,_key:ib?stableAnimalKey(ib):""};
  });

  const birthRows = births.filter(b=>inYear(b.birth_date,year)).sort((a,b)=>{
    const ai=ibById.get(text(a.insemination_id)),bi=ibById.get(text(b.insemination_id));
    return groupOrder(ai,order)-groupOrder(bi,order) || (dateValue(a.birth_date)?.getTime()??0)-(dateValue(b.birth_date)?.getTime()??0) || text(a.id).localeCompare(text(b.id));
  }).map((b,index)=>{
    const ib=ibById.get(text(b.insemination_id)),animal=animalFor(ib),status=identityStatus(ib,"Kelahiran",b.id);
    const positive=pkbs.filter(p=>p.insemination_id===b.insemination_id && !p.is_superseded && String(p.status||"").toUpperCase()==="POSITIF").sort((a,c)=>(dateValue(c.exam_date)?.getTime()??0)-(dateValue(a.exam_date)?.getTime()??0))[0];
    const expired=expiredStatus(b.birth_date,b.is_superseded);
    return {no:index+1,farmer:text(animal?.farmer_name)||text(ib?.farmer_name),
      motherName:markIfMissing(text(animal?.animal_name)||text(ib?.animal_name),status),
      ibDate:formatDate(ib?.ib_date),positivePkbDate:formatDate(positive?.exam_date),
      birthDate:formatDate(b.birth_date),childNumber:1,childName:text(b.calf_name),
      sex:text(b.calf_sex),notes:expired,_key:ib?stableAnimalKey(ib):""};
  });

  // Live schema has one calf per birth_records row; twins cannot be inferred.
  return {version:CONVERTER_VERSION,year:year?Number(year):null,
    sheets:{ib:ibRows,pkb:pkbRows,birth:birthRows},exceptions,
    metadata:{source:"operational tables only",readOnly:true,generatedAt:new Date().toISOString()}};
}

export const CSV_HEADERS = Object.freeze({
  ib:["No","Nama Peternak / ID Peternak","Alamat","Nama Ternak","Tanggal IB","Jenis Indukan","Usia Indukan","Kode Bull","Kode Batch","IB 1","IB 2","IB 3","IB Lain"],
  pkb:["No","Nama Peternak","Nama Ternak","IB Ke-","Tanggal IB (acuan)","Tanggal PKB","Hasil PKB","Keterangan"],
  birth:["No","Nama Peternak","Nama Indukan","Tanggal IB Acuan","Tanggal PKB Positif","Tanggal Lahir","Anak Ke-","Nama Anak","Jenis Kelamin"]
});
const CSV_FIELDS = Object.freeze({
  ib:["no","farmer","address","animalName","ibDate","damType","damAge","bull","batch","ib1","ib2","ib3","ibOther"],
  pkb:["no","farmer","animalName","ibNumber","ibDate","pkbDate","result","notes"],
  birth:["no","farmer","motherName","ibDate","positivePkbDate","birthDate","childNumber","childName","sex"]
});
export function toCSV(rows, headers, fieldsOrDelimiter=",", maybeDelimiter=",") {
  const fields = Array.isArray(fieldsOrDelimiter) ? fieldsOrDelimiter : null;
  const delimiter = fields ? maybeDelimiter : fieldsOrDelimiter;
  const quote = value => {
    const s=value==null?"":String(value);
    return /["\r\n,;]/.test(s) ? `"${s.replaceAll('"','""')}"` : s;
  };
  const keys=fields || Object.keys(rows[0]||{}).filter(k=>!k.startsWith("_")).slice(0,headers.length);
  return [headers.map(quote).join(delimiter),...rows.map(row=>keys.map(key=>quote(row[key])).join(delimiter))].join("\r\n");
}
export function sheetCSV(report, sheet) {
  return toCSV(report.sheets[sheet],CSV_HEADERS[sheet],CSV_FIELDS[sheet]);
}
export const CSV_FIELDS_BY_SHEET = CSV_FIELDS;
