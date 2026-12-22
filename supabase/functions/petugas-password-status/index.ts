import {createClient} from "npm:@supabase/supabase-js@2";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS","Content-Type":"application/json"};
const reply=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:cors});
Deno.serve(async(req)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return reply({error:"Method tidak diizinkan."},405);
 try{
  const token=(req.headers.get("Authorization")??"").replace(/^Bearer\s+/i,"");
  const url=Deno.env.get("SUPABASE_URL")!;
  const anon=Deno.env.get("SUPABASE_ANON_KEY")??JSON.parse(Deno.env.get("SUPABASE_PUBLISHABLE_KEYS")??"{}").default;
  const service=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")??JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS")??"{}").default;
  if(!token||!url||!anon||!service)return reply({error:"Sesi atau konfigurasi server tidak tersedia."},401);
  const uc=createClient(url,anon,{global:{headers:{Authorization:"Bearer "+token}},auth:{persistSession:false,autoRefreshToken:false}});
  const {data:u,error:ue}=await uc.auth.getUser(token);
  if(ue||!u.user)return reply({error:"Sesi tidak valid."},401);
  const {data:p,error:pe}=await uc.from("profiles").select("role,approval_status").eq("id",u.user.id).maybeSingle();
  if(pe||!p||p.role!=="PETUGAS"||p.approval_status!=="APPROVED")return reply({error:"Akses ditolak."},403);
  const admin=createClient(url,service,{auth:{persistSession:false,autoRefreshToken:false}});
  const body=await req.json().catch(()=>({}));
  const acknowledgeId=String(body?.acknowledge_request_id??"");
  if(acknowledgeId){
   const {data:ack,error:ackError}=await admin.from("petugas_password_requests")
    .update({notification_shown_at:new Date().toISOString()})
    .eq("id",acknowledgeId).eq("user_id",u.user.id).eq("status","APPROVED")
    .is("notification_shown_at",null).select("id").maybeSingle();
   if(ackError)return reply({error:"Konfirmasi tampilan notifikasi belum tersimpan."},500);
   return reply({ok:true,acknowledged:!!ack});
  }
  const {data:r,error}=await admin.from("petugas_password_requests")
   .select("id,status,requested_at,expires_at,notification_shown_at")
   .eq("user_id",u.user.id).order("requested_at",{ascending:false}).limit(1).maybeSingle();
  if(error)return reply({error:"Status pengajuan tidak dapat dibaca."},500);
  if(r?.status==="PENDING"&&new Date(r.expires_at).getTime()<=Date.now()){
   const {error:expireError}=await admin.from("petugas_password_requests")
    .update({status:"EXPIRED",password_ciphertext:"",password_iv:""}).eq("id",r.id).eq("status","PENDING");
   if(expireError)return reply({error:"Status pengajuan belum dapat diperbarui."},500);
   r.status="EXPIRED";
  }
  return reply({status:r?.status??"NONE",request_id:r?.id??null,notify_approval:r?.status==="APPROVED"&&!r?.notification_shown_at,requested_at:r?.requested_at??null,expires_at:r?.expires_at??null});
 }catch{return reply({error:"Gagal membaca status pengajuan."},500)}
});