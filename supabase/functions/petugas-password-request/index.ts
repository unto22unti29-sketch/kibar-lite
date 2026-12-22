import { createClient } from "npm:@supabase/supabase-js@2";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS","Content-Type":"application/json"};
const reply=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:cors});
const b64=(bytes:Uint8Array)=>btoa(String.fromCharCode(...bytes));
Deno.serve(async(req)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return reply({error:"Method tidak diizinkan."},405);
 try{
  const token=(req.headers.get("Authorization")??"").replace(/^Bearer\s+/i,"");
  const url=Deno.env.get("SUPABASE_URL")!, anon=Deno.env.get("SUPABASE_ANON_KEY")??JSON.parse(Deno.env.get("SUPABASE_PUBLISHABLE_KEYS")??"{}").default;
  const service=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")??JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS")??"{}").default;
  if(!token||!url||!anon||!service)return reply({error:"Sesi atau konfigurasi server tidak tersedia."},401);
  const userClient=createClient(url,anon,{global:{headers:{Authorization:"Bearer "+token}},auth:{persistSession:false,autoRefreshToken:false}});
  const {data:u,error:ue}=await userClient.auth.getUser(token);if(ue||!u.user)return reply({error:"Sesi tidak valid."},401);
  const {data:p,error:pe}=await userClient.from("profiles").select("id,role,approval_status").eq("id",u.user.id).maybeSingle();
  if(pe||!p||p.role!=="PETUGAS"||p.approval_status!=="APPROVED")return reply({error:"Hanya Petugas aktif yang dapat mengajukan perubahan password."},403);
  const body=await req.json(),password=String(body.password??""),confirmation=String(body.confirmation??"");
  if(password.length<8||password.length>128)return reply({error:"Password harus 8–128 karakter."},400);
  if(password!==confirmation)return reply({error:"Konfirmasi password tidak sama."},400);
  const admin=createClient(url,service,{auth:{persistSession:false,autoRefreshToken:false}});
  const {data:keyData,error:keyError}=await admin.rpc("kibar_get_password_request_key");
  if(keyError||!keyData)return reply({error:"Layanan keamanan belum siap."},500);
  const raw=Uint8Array.from(keyData.match(/.{2}/g)!,pair=>parseInt(pair,16));
  const key=await crypto.subtle.importKey("raw",raw,{name:"AES-GCM"},false,["encrypt"]);
  const iv=crypto.getRandomValues(new Uint8Array(12));
  const encrypted=await crypto.subtle.encrypt({name:"AES-GCM",iv},key,new TextEncoder().encode(password));
  const cipher=b64(new Uint8Array(encrypted));
  const {error:expireError}=await admin.from("petugas_password_requests").update({status:"SUPERSEDED",password_ciphertext:"",password_iv:""}).eq("user_id",u.user.id).eq("status","PENDING");
  if(expireError)return reply({error:"Pengajuan sebelumnya gagal diperbarui."},500);
  const {error:insertError}=await admin.from("petugas_password_requests").insert({user_id:u.user.id,password_ciphertext:cipher,password_iv:b64(iv),status:"PENDING",expires_at:new Date(Date.now()+86400000).toISOString()});
  if(insertError)return reply({error:"Pengajuan gagal disimpan."},500);
  await admin.from("kibar_audit_logs").insert({actor_id:u.user.id,entity_type:"profile",entity_id:u.user.id,action:"PETUGAS_PASSWORD_REQUESTED",old_values:{},new_values:{status:"PENDING"},source:"profile_security"});
  return reply({ok:true,status:"PENDING",message:"Pengajuan tersimpan dan menunggu persetujuan Admin/Super Admin."});
 }catch(e){return reply({error:"Pengajuan gagal diproses."},500);}
});