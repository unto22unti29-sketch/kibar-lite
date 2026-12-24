/**
 * KIBAR Smart Document Converter — read-only canonical report mapping.
 * Operational source records only. Stable IDs are used for all relationships.
 */
export const CONVERTER_VERSION = "0.3.0";
export const MARK = Object.freeze({ DOUBTFUL: "RAGU", EXPIRED: "EXPIRED" });
const s = v => v == null ? "" : String(v).trim();
const date = v => {
  if (!v) return null;
  const d = new Date(String(v).slice(0,10) + "T00:00:00Z");
  return Number.isNaN(d.getTime()) ? null : d;
};
const millis = v => date(v)?.getTime() ?? Number.MAX_SAFE_INTEGER;
export const formatDate = v => {
  const d=date(v);
  return d ? [String(d.getUTCDate()).padStart(2,"0"),String(d.getUTCMonth()+1).padStart(2,"0"),d.getUTCFullYear()].join("/") : "";
};
const inPeriod = (v,y,month) => { const d=date(v); return !!d && (!y || d.getUTCFullYear()===Number(y)) && (!month || d.getUTCMonth()+1===Number(month)); };
const animalKey = ib => s(ib?.animal_id) || "unlinked:"+s(ib?.id);
const reminderAnimalKey = ib => ib?.animal_id
 ? "id:"+s(ib.animal_id)
 : [ib?.animal_name,ib?.farmer_name,ib?.district,ib?.village,ib?.dam_type||""].map(v=>s(v).toLocaleLowerCase("id-ID")).join("|");
const addCalendarMonths = (value,months) => {
 const d=date(value);if(!d)return null;
 const day=d.getUTCDate(),target=new Date(Date.UTC(d.getUTCFullYear(),d.getUTCMonth()+months,1));
 const last=new Date(Date.UTC(target.getUTCFullYear(),target.getUTCMonth()+1,0)).getUTCDate();
 target.setUTCDate(Math.min(day,last));return target;
};
const addDays = (d,n) => d ? new Date(d.getTime()+n*86400000) : null;
const latestByDate = (rows,field) => [...rows].sort((a,b)=>String(b[field]||"").localeCompare(String(a[field]||""))||String(b.created_at||"").localeCompare(String(a.created_at||"")))[0]||null;
const buildReminderSchedules = (ibs,pkbs,births,reminderItems=[]) => {
 const latest=new Map();
 for(const ib of ibs){const key=reminderAnimalKey(ib),old=latest.get(key);
  if(!old||String(ib.ib_date||"")>String(old.ib_date||"")||(ib.ib_date===old.ib_date&&String(ib.created_at||"")>String(old.created_at||"")))latest.set(key,ib);
 }
 const byIb=new Map();
 for(const ib of latest.values()){
  const pkb=latestByDate(pkbs.filter(p=>p.insemination_id===ib.id&&p.is_superseded!==true),"exam_date");
  const birth=latestByDate(births.filter(b=>b.insemination_id===ib.id&&b.is_superseded!==true),"birth_date");
  const items=reminderItems.filter(item=>s(item.insemination_id)===s(ib.id));
  const pkbReminder=items.find(item=>item.reminder_type==="PKB");
  const birthReminder=items.find(item=>item.reminder_type==="KELAHIRAN");
  byIb.set(s(ib.id),{effectivePkbId:s(pkb?.id),effectiveBirthId:s(birth?.id),suggestedPkbDate:formatDate(pkbReminder?.due_date),actualPkbDate:formatDate(pkb?.exam_date),suggestedBirthDate:formatDate(birthReminder?.due_date),actualBirthDate:formatDate(birth?.birth_date)});
 }
 return byIb;
};
const ageAt = v => {
  if(v==null || !Number.isFinite(Number(v)) || Number(v)<0) return MARK.DOUBTFUL;
  const m=Math.round(Number(v)*12);
  return Math.floor(m/12)+" tahun "+(m%12)+" bulan";
};
const expired = (_d,superseded) => superseded ? MARK.EXPIRED : "";
const headers = {
 ib:["No","Nama Peternak","Alamat","Nama Ternak","Tanggal IB","Jenis Indukan","Usia Indukan","Kode Bull","Kode Batch","IB 1","IB 2","IB 3","IB Lain","Saran Kunjungan PKB","Laporan PKB Aktual","Saran Kunjungan Kelahiran","Laporan Kelahiran Aktual"],
 pkb:["No","Nama Peternak","Nama Ternak","IB Ke-","Tanggal IB (acuan)","Saran Kunjungan PKB","Laporan PKB Aktual","Hasil PKB","Keterangan","Saran Kunjungan Kelahiran","Laporan Kelahiran Aktual"],
 birth:["No","Nama Peternak","Nama Indukan","Tanggal IB Acuan","Tanggal PKB Positif","Saran Kunjungan Kelahiran","Laporan Kelahiran Aktual","Anak Ke-","Nama Anak","Jenis Kelamin","Usia Anak"],
 exceptions:["Jenis Data","ID Sumber","Status","Alasan"]
};
export const CSV_HEADERS = Object.freeze(headers);
const fields = {
 ib:["no","farmer","address","animalName","ibDate","damType","damAge","bull","batch","ib1","ib2","ib3","ibOther","suggestedPkbDate","actualPkbDate","suggestedBirthDate","actualBirthDate"],
 pkb:["no","farmer","animalName","ibNumber","ibDate","suggestedPkbDate","pkbDate","result","notes","suggestedBirthDate","actualBirthDate"],
 birth:["no","farmer","motherName","ibDate","positivePkbDate","suggestedBirthDate","birthDate","childNumber","childName","sex","childAge"],
 exceptions:["record","id","status","reason"]
};
export const CSV_FIELDS_BY_SHEET = Object.freeze(fields);

export function buildCanonicalReport(input={}, {year=null,month=null,groupByCreator=false}={}) {
 const ibs=Array.isArray(input.inseminations)?input.inseminations:[];
 const animals=new Map((input.animals||[]).map(a=>[s(a.id),a]));
 const pkbs=Array.isArray(input.pkbRecords)?input.pkbRecords:[];
 const births=Array.isArray(input.birthRecords)?input.birthRecords:[];
 const exceptions=[], exceptionKeys=new Set();
 const addException=(record,id,reason)=>{
  const k=[record,s(id),reason].join("|");
  if(!exceptionKeys.has(k)){exceptionKeys.add(k);exceptions.push({record,id:s(id),status:MARK.DOUBTFUL,reason});}
 };
 const ibById=new Map(ibs.map(x=>[s(x.id),x]));
 const reminderSchedules=buildReminderSchedules(ibs,pkbs,births,input.reminderItems);
 const groups=new Map();
 const ordered=[...ibs].sort((a,b)=>millis(a.ib_date)-millis(b.ib_date)||s(a.id).localeCompare(s(b.id)));
 for(const ib of ordered){const k=animalKey(ib)+(groupByCreator?"|staff:"+s(ib.created_by):"");if(!groups.has(k))groups.set(k,[]);groups.get(k).push(ib);}
 const groupOrder=new Map([...groups.keys()].map((k,i)=>[k,i]));
 const staffNames=new Map((input.staffProfiles||[]).map(p=>[s(p.id),s(p.full_name)]));
 const staffName=id=>staffNames.get(s(id))||"Petugas tidak teridentifikasi";
 const latestIbForGroup=group=>group.reduce((best,row)=>!best||String(row.ib_date||"")>String(best.ib_date||"")||(row.ib_date===best.ib_date&&String(row.created_at||"")>String(best.created_at||""))?row:best,null);
 const emptyReminderSchedule=()=>({suggestedPkbDate:"",actualPkbDate:"",suggestedBirthDate:"",actualBirthDate:""});
 const animalOf=ib=>animals.get(s(ib?.animal_id));
 const identity=(ib,record,id)=>{
  if(!ib){addException(record,id,"Relasi ke IB tidak ditemukan");return MARK.DOUBTFUL;}
  if(!ib.animal_id){addException(record,id,"Identitas ternak permanen belum terhubung");return MARK.DOUBTFUL;}
  if(!animalOf(ib)){addException(record,id,"animal_id tidak ditemukan pada tabel animals");return MARK.DOUBTFUL;}
  return "";
 };
 const ibRows=[];
 let serial=0;
 for(const [key,group] of groups){
  const selected=group.filter(x=>inPeriod(x.ib_date,year,month));
  if(!selected.length) continue;
  const first=group[0], animal=animalOf(first), slots=new Set(), otherNumbers=new Set();
  for(const ib of selected){
   const n=Number(ib.ib_number);
   if(Number.isInteger(n)&&n>=1){
    if(slots.has(n)){addException("IB",ib.id,"Nomor IB tersimpan duplikat pada ternak yang sama");}
    else slots.add(n);
    if(n>3)otherNumbers.add(n);
   } else addException("IB",ib.id,"Nomor IB kosong atau tidak valid; tanggal tidak dipaksakan ke slot IB");
   identity(ib,"IB",ib.id);
  }
  const age=ageAt(first.dam_age_years);
  if(age===MARK.DOUBTFUL)addException("IB",first.id,"Usia indukan tidak tersedia atau tidak valid");
  ibRows.push({
   _staffId:s(latestIbForGroup(group)?.created_by),_staffName:staffName(latestIbForGroup(group)?.created_by),
   no:++serial,farmer:s(animal?.farmer_name)||s(first.farmer_name),
   address:[s(animal?.village)||s(first.village),s(animal?.district)||s(first.district)].filter(Boolean).join(", "),
   animalName:s(animal?.animal_name)||s(first.animal_name),ibDate:formatDate(selected[0]?.ib_date),
   damType:s(animal?.dam_type)||s(first.dam_type),damAge:age,bull:s(first.bull),batch:s(first.batch),
   ib1:slots.has(1)?"✓":"",ib2:slots.has(2)?"✓":"",ib3:slots.has(3)?"✓":"",ibOther:[...otherNumbers].sort((a,b)=>a-b).join(", "),
   ...(reminderSchedules.get(s(latestIbForGroup(group)?.id))||emptyReminderSchedule()),
   _key:key,_order:groupOrder.get(key),_shade:groupOrder.get(key)%2
  });
 }
 const pkbRows=pkbs.filter(p=>inPeriod(p.exam_date,year,month)).sort((a,b)=>{
  const ai=ibById.get(s(a.insemination_id)),bi=ibById.get(s(b.insemination_id));
  return (groupOrder.get(animalKey(ai))??Number.MAX_SAFE_INTEGER)-(groupOrder.get(animalKey(bi))??Number.MAX_SAFE_INTEGER)||millis(a.exam_date)-millis(b.exam_date)||s(a.id).localeCompare(s(b.id));
 }).map((p,i)=>{
  const ib=ibById.get(s(p.insemination_id)),a=animalOf(ib),idStatus=identity(ib,"PKB",p.id);
  if(!ib) addException("PKB",p.id,"Relasi insemination_id tidak ditemukan");
  const schedule=ib?reminderSchedules.get(s(ib.id)):null;
  const isEffectivePkb=!!schedule&&s(schedule.effectivePkbId)===s(p.id)&&p.is_superseded!==true;
  return {_staffId:s(p.created_by),_staffName:staffName(p.created_by),no:i+1,farmer:s(a?.farmer_name)||s(ib?.farmer_name),animalName:s(a?.animal_name)||s(ib?.animal_name)||idStatus,
   ibNumber:ib?.ib_number??"",ibDate:formatDate(ib?.ib_date),suggestedPkbDate:schedule?.suggestedPkbDate||"",pkbDate:formatDate(p.exam_date),result:s(p.status),suggestedBirthDate:schedule?.suggestedBirthDate||"",actualBirthDate:isEffectivePkb?schedule.actualBirthDate:"",
   notes:expired(p.exam_date,p.is_superseded),_key:ib?animalKey(ib):"",_shade:ib?(groupOrder.get(animalKey(ib))??0)%2:0};
 });
 const birthRows=births.filter(b=>inPeriod(b.birth_date,year,month)).sort((a,b)=>{
  const ai=ibById.get(s(a.insemination_id)),bi=ibById.get(s(b.insemination_id));
  return (groupOrder.get(animalKey(ai))??Number.MAX_SAFE_INTEGER)-(groupOrder.get(animalKey(bi))??Number.MAX_SAFE_INTEGER)||millis(a.birth_date)-millis(b.birth_date)||s(a.id).localeCompare(s(b.id));
 }).map((b,i)=>{
  const ib=ibById.get(s(b.insemination_id)),a=animalOf(ib),idStatus=identity(ib,"Kelahiran",b.id);
  if(!ib)addException("Kelahiran",b.id,"Relasi insemination_id tidak ditemukan");
  const positive=pkbs.filter(p=>p.insemination_id===b.insemination_id&&!p.is_superseded&&s(p.status).toUpperCase()==="POSITIF")
   .sort((x,y)=>millis(y.exam_date)-millis(x.exam_date))[0];
  const schedule=ib?reminderSchedules.get(s(ib.id)):null;
  const isEffectiveBirth=!!schedule&&s(schedule.effectiveBirthId)===s(b.id)&&b.is_superseded!==true;
  return {_staffId:s(b.created_by),_staffName:staffName(b.created_by),no:i+1,farmer:s(a?.farmer_name)||s(ib?.farmer_name),motherName:s(a?.animal_name)||s(ib?.animal_name)||idStatus,
   ibDate:formatDate(ib?.ib_date),positivePkbDate:formatDate(positive?.exam_date),suggestedBirthDate:schedule?.suggestedBirthDate||"",birthDate:formatDate(b.birth_date),
   childNumber:1,childName:s(b.calf_name),sex:s(b.calf_sex),childAge:b.calf_age_months!=null&&b.calf_age_days!=null&&String(b.calf_age_months).trim()!==""&&String(b.calf_age_days).trim()!==""&&Number.isInteger(Number(b.calf_age_months))&&Number(b.calf_age_months)>=0&&Number.isInteger(Number(b.calf_age_days))&&Number(b.calf_age_days)>=0?Number(b.calf_age_months)+" bulan "+Number(b.calf_age_days)+" hari":"",notes:expired(b.birth_date,b.is_superseded),
   _key:ib?animalKey(ib):"",_shade:ib?(groupOrder.get(animalKey(ib))??0)%2:0};
 });
 return {version:CONVERTER_VERSION,year:year?Number(year):null,month:month?Number(month):null,exceptions,sheets:{ib:ibRows,pkb:pkbRows,birth:birthRows,exceptions},
  metadata:{source:"operational tables only",readOnly:true,generatedAt:new Date().toISOString(),
   limitation:"Skema birth_records saat ini hanya menyimpan satu anak per record; data kembar tidak dapat direkonstruksi tanpa tabel anak terpisah."}};
}
export function toCSV(rows,head,fieldList=[]) {
 const q=v=>{const x=v==null?"":String(v);return /["\r\n,;]/.test(x)?'"'+x.replaceAll('"','""')+'"':x;};
 return [head.map(q).join(","),...rows.map(r=>fieldList.map(k=>q(r[k])).join(","))].join("\r\n");
}
export function sheetCSV(report,sheet){return toCSV(report.sheets[sheet],CSV_HEADERS[sheet],CSV_FIELDS_BY_SHEET[sheet]);}
