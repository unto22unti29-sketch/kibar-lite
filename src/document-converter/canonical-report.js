/**
 * KIBAR Smart Document Converter — isolated, read-only mapping core.
 * No database writes. No guessed identity, dates, ages, or child rows.
 * Browser/Node-compatible pure functions; UI and export adapters are separate.
 */
export const CONVERTER_VERSION = "0.1.0";
export const MARK = Object.freeze({ DOUBTFUL: "RAGU", EXPIRED: "EXPIRED" });

const text = (v) => v == null ? "" : String(v).trim();
const dateValue = (v) => {
  if (!v) return null;
  const d = new Date(`${String(v).slice(0, 10)}T00:00:00`);
  return Number.isNaN(d.getTime()) ? null : d;
};
export const formatDate = (v) => {
  const d = dateValue(v);
  return d ? new Intl.DateTimeFormat("id-ID", {day:"2-digit",month:"2-digit",year:"numeric",timeZone:"UTC"}).format(d) : "";
};
const yearOf = (v) => dateValue(v)?.getUTCFullYear() ?? null;
const ageAt = (years, months, at) => {
  if (years == null || !Number.isFinite(Number(years)) || !at) return "";
  const total = Math.max(0, Math.floor(Number(years) * 12 + Number(months || 0)));
  return `${Math.floor(total / 12)} tahun ${total % 12} bulan`;
};
const markIf = (value, status) => value || (status === MARK.DOUBTFUL || status === MARK.EXPIRED ? status : "");
const stableAnimalKey = (ib) => text(ib.animal_id) || `unlinked:${text(ib.id)}`;
const inYear = (date, year) => !year || yearOf(date) === Number(year);

/**
 * Input shape: { inseminations, animals, pkbRecords, birthRecords }.
 * Rows are derived from live operational records supplied by caller under RLS.
 * No QA tables should be passed here.
 */
export function buildCanonicalReport(input, { year = null, classifyExpiredBefore = null } = {}) {
  const ibs = Array.isArray(input?.inseminations) ? input.inseminations : [];
  const animals = new Map((input?.animals || []).map(a => [text(a.id), a]));
  const pkbs = Array.isArray(input?.pkbRecords) ? input.pkbRecords : [];
  const births = Array.isArray(input?.birthRecords) ? input.birthRecords : [];
  const exceptions = [];
  const orderedGroups = new Map();

  const sortedIB = [...ibs].sort((a,b) => (dateValue(a.ib_date)?.getTime() ?? 0) - (dateValue(b.ib_date)?.getTime() ?? 0) || text(a.id).localeCompare(text(b.id)));
  for (const ib of sortedIB) {
    const key = stableAnimalKey(ib);
    if (!orderedGroups.has(key)) orderedGroups.set(key, []);
    orderedGroups.get(key).push(ib);
  }
  const firstSeen = new Map([...orderedGroups.keys()].map((k,i)=>[k,i]));

  const statusFor = (recordDate, entityId, label) => {
    if (classifyExpiredBefore && recordDate && recordDate < classifyExpiredBefore) return MARK.EXPIRED;
    if (!entityId) {
      exceptions.push({record:label, id:"", status:MARK.DOUBTFUL, reason:"Identitas ternak permanen tidak tersedia"});
      return MARK.DOUBTFUL;
    }
    return "";
  };

  const ibRows = [];
  let no = 0;
  for (const [key, group] of orderedGroups) {
    const first = group[0];
    const animal = animals.get(text(first.animal_id));
    const linked = Boolean(first.animal_id && animal);
    const status = statusFor(first.ib_date, linked ? first.animal_id : "", "IB");
    if (first.animal_id && !animal) exceptions.push({record:"IB",id:text(first.id),status:MARK.DOUBTFUL,reason:"animal_id tidak ditemukan pada data animals"});
    const displayName = text(animal?.animal_name) || text(first.animal_name);
    const row = {
      no: ++no,
      farmer: text(animal?.farmer_name) || text(first.farmer_name),
      address: [text(animal?.village) || text(first.village), text(animal?.district) || text(first.district)].filter(Boolean).join(", "),
      animalName: markIf(displayName, status),
      ibDate: markIf(formatDate(first.ib_date), status),
      damType: markIf(text(animal?.dam_type) || text(first.dam_type), status),
      damAge: markIf(ageAt(first.dam_age_years, 0, first.ib_date), first.dam_age_years == null ? MARK.DOUBTFUL : status),
      bull: markIf(text(first.bull), status),
      batch: markIf(text(first.batch), status),
      ib1:"", ib2:"", ib3:"", ibOther:"",
      _key:key, _order:firstSeen.get(key), _groupSize:group.length
    };
    group.forEach((record, index) => {
      const value = formatDate(record.ib_date);
      if (index === 0) row.ib1 = value;
      else if (index === 1) row.ib2 = value;
      else if (index === 2) row.ib3 = value;
      else row.ibOther = [row.ibOther, value].filter(Boolean).join("; ");
      if (!record.animal_id) exceptions.push({record:"IB",id:text(record.id),status:MARK.DOUBTFUL,reason:"IB belum terhubung ke identitas ternak permanen"});
    });
    if (inYear(first.ib_date, year)) ibRows.push(row);
  }

  const ibById = new Map(ibs.map(x=>[text(x.id),x]));
  const pkbRows = pkbs.filter(p=>inYear(p.exam_date,year)).sort((a,b)=>{
    const ai=ibById.get(text(a.insemination_id)), bi=ibById.get(text(b.insemination_id));
    return (firstSeen.get(stableAnimalKey(ai||{})) ?? 999999) - (firstSeen.get(stableAnimalKey(bi||{})) ?? 999999)
      || (dateValue(a.exam_date)?.getTime() ?? 0) - (dateValue(b.exam_date)?.getTime() ?? 0);
  }).map((p,i)=>{
    const ib=ibById.get(text(p.insemination_id));
    const animal=ib ? animals.get(text(ib.animal_id)) : null;
    const valid=Boolean(ib && ib.animal_id && animal);
    const status=valid ? "" : MARK.DOUBTFUL;
    if (!valid) exceptions.push({record:"PKB",id:text(p.id),status:MARK.DOUBTFUL,reason:"Relasi PKB ke IB/identitas ternak tidak lengkap"});
    return {no:i+1,farmer:text(animal?.farmer_name)||text(ib?.farmer_name),animalName:markIf(text(animal?.animal_name)||text(ib?.animal_name),status),
      ibNumber:ib?.ib_number ?? "",ibDate:formatDate(ib?.ib_date),pkbDate:markIf(formatDate(p.exam_date),status),
      result:markIf(text(p.status),status),notes:p.is_superseded ? "EXPIRED" : "" ,_key:ib?stableAnimalKey(ib):""};
  });

  const birthRows = births.filter(b=>inYear(b.birth_date,year)).sort((a,b)=>{
    const ai=ibById.get(text(a.insemination_id)), bi=ibById.get(text(b.insemination_id));
    return (firstSeen.get(stableAnimalKey(ai||{})) ?? 999999) - (firstSeen.get(stableAnimalKey(bi||{})) ?? 999999)
      || (dateValue(a.birth_date)?.getTime() ?? 0) - (dateValue(b.birth_date)?.getTime() ?? 0);
  }).map((b,i)=>{
    const ib=ibById.get(text(b.insemination_id));
    const animal=ib ? animals.get(text(ib.animal_id)) : null;
    const valid=Boolean(ib && ib.animal_id && animal);
    const status=valid ? "" : MARK.DOUBTFUL;
    if (!valid) exceptions.push({record:"Kelahiran",id:text(b.id),status:MARK.DOUBTFUL,reason:"Relasi kelahiran ke IB/identitas ternak tidak lengkap"});
    return {no:i+1,farmer:text(animal?.farmer_name)||text(ib?.farmer_name),motherName:markIf(text(animal?.animal_name)||text(ib?.animal_name),status),
      ibDate:formatDate(ib?.ib_date),positivePkbDate:"",birthDate:markIf(formatDate(b.birth_date),status),childNumber:1,
      childName:text(b.calf_name),sex:markIf(text(b.calf_sex),status),_key:ib?stableAnimalKey(ib):""};
  });

  // Current operational birth_records is one row per insemination, with a single calf_name/calf_sex.
  // Never fabricate twins or split a single record into multiple children.
  return {version:CONVERTER_VERSION, year:year ? Number(year) : null, sheets:{ib:ibRows,pkb:pkbRows,birth:birthRows}, exceptions,
    metadata:{source:"operational tables only",readOnly:true,generatedAt:new Date().toISOString()}};
}

export const CSV_HEADERS = Object.freeze({
  ib:["No","Nama Peternak / ID Peternak","Alamat","Nama Ternak","Tanggal IB","Jenis Indukan","Usia Indukan","Kode Bull","Kode Batch","IB 1","IB 2","IB 3","IB Lain"],
  pkb:["No","Nama Peternak","Nama Ternak","IB Ke-","Tanggal IB (acuan)","Tanggal PKB","Hasil PKB","Keterangan"],
  birth:["No","Nama Peternak","Nama Indukan","Tanggal IB Acuan","Tanggal PKB Positif","Tanggal Lahir","Anak Ke-","Nama Anak","Jenis Kelamin"]
});
export function toCSV(rows, headers, delimiter = ",") {
  const quote = value => {
    const s = value == null ? "" : String(value);
    return /["\r\n,;]/.test(s) ? `"${s.replaceAll('"','""')}"` : s;
  };
  return [headers.map(quote).join(delimiter), ...rows.map(row=>Object.values(row).slice(0,headers.length).map(quote).join(delimiter))].join("\r\n");
}
