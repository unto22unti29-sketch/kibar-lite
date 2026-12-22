import { createClient } from "npm:@supabase/supabase-js@2";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS","Content-Type":"application/json"};
const reply=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:cors});
Deno.serve(async(req)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return reply({error:"Method tidak diizinkan."},405);
 let admin:any=null,requestId="",actorId="",authUpdated=false;
 try{
  const token=(req.headers.get("Authorization")??"").replace(/^Bearer\s+/i,"");
  const url=Deno.env.get("SUPABASE_URL")!,anon=Deno.env.get("SUPABASE_ANON_KEY")??JSON.parse(Deno.env.get("SUPABASE_PUBLISHABLE_KEYS")??"{}").default;
  const service=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")??JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS")??"{}").default;
  if(!token||!url||!anon||!service)return reply({error:"Sesi atau konfigurasi server tidak tersedia."},401);
  const userClient=createClient(url,anon,{global:{headers:{Authorization:"Bearer "+token}},auth:{persistSession:false,autoRefreshToken:false}});
  const {data:u,error:ue}=await userClient.auth.getUser(token);if(ue||!u.user)return reply({error:"Sesi tidak valid."},401);
  actorId=u.user.id;
  const {data:actor,error:ae}=await userClient.from("profiles").select("id,role,approval_status").eq("id",actorId).maybeSingle();
  if(ae||!actor||actor.approval_status!=="APPROVED"||!["ADMIN","SUPERADMIN"].includes(actor.role))return reply({error:"Tidak memiliki kewenangan persetujuan."},403);
  const body=await req.json();requestId=String(body.request_id??"");
  if(!requestId)return reply({error:"ID pengajuan wajib diisi."},400);
  admin=createClient(url,service,{auth:{persistSession:false,autoRefreshToken:false}});
  const {data:reqRow,error:readError}=await admin.from("petugas_password_requests").select("id,user_id,password_ciphertext,password_iv,status,expires_at").eq("id",requestId).maybeSingle();
  if(readError||!reqRow)return reply({error:"Pengajuan tidak ditemukan."},404);
  if(reqRow.status!=="PENDING")return reply({error:"Pengajuan sudah diproses atau tidak lagi aktif."},409);
  if(new Date(reqRow.expires_at).getTime()<Date.now()){await admin.from("petugas_password_requests").update({status:"EXPIRED",password_ciphertext:"",password_iv:""}).eq("id",requestId).eq("status","PENDING");return reply({error:"Masa berlaku pengajuan sudah habis."},410);}
  const {data:target,error:te}=await admin.from("profiles").select("id,role,approval_status").eq("id",reqRow.user_id).maybeSingle();
  if(te||!target||target.role!=="PETUGAS"||target.approval_status!=="APPROVED")return reply({error:"Akun Petugas tidak valid."},403);
  const {data:claim,error:claimError}=await admin.from("petugas_password_requests").update({status:"PROCESSING",decided_by:actorId}).eq("id",requestId).eq("status","PENDING").select("id").maybeSingle();
  if(claimError||!claim)return reply({error:"Pengajuan sedang diproses oleh admin lain."},409);
  const {data:keyData,error:keyError}=await admin.rpc("kibar_get_password_request_key");if(keyError||!keyData)throw new Error("KEY_UNAVAILABLE");
  const raw=Uint8Array.from(keyData.match(/.{2}/g)!,pair=>parseInt(pair,16));
  const key=await crypto.subtle.importKey("raw",raw,{name:"AES-GCM"},false,["decrypt"]);
  const plain=await crypto.subtle.decrypt({name:"AES-GCM",iv:Uint8Array.from(atob(reqRow.password_iv),c=>c.charCodeAt(0))},key,Uint8Array.from(atob(reqRow.password_ciphertext),c=>c.charCodeAt(0)));
  const password=new TextDecoder().decode(plain);
  if(password.length<8||password.length>128)throw new Error("INVALID_PASSWORD");
  const {error:updateError}=await admin.auth.admin.updateUserById(target.id,{password});
  if(updateError)throw new Error("AUTH_UPDATE_FAILED");
  authUpdated=true;
  const {error:doneError}=await admin.from("petugas_password_requests").update({status:"APPROVED",decided_at:new Date().toISOString(),password_ciphertext:"",password_iv:""}).eq("id",requestId).eq("status","PROCESSING");
  if(doneError)throw new Error("STATUS_UPDATE_FAILED");
  await admin.from("kibar_audit_logs").insert({actor_id:actorId,entity_type:"profile",entity_id:target.id,action:"PETUGAS_PASSWORD_APPROVED",old_values:{status:"PENDING"},new_values:{status:"APPROVED"},source:"user_management"});
  return reply({ok:true,status:"APPROVED"});
 }catch(e){
  if(admin&&requestId&&!authUpdated)await admin.from("petugas_password_requests").update({status:"FAILED",password_ciphertext:"",password_iv:"",failure_code:"PROCESS_FAILED"}).eq("id",requestId).eq("status","PROCESSING");
  if(authUpdated)return reply({error:"Password Auth sudah berhasil diperbarui, tetapi pencatatan status akhir belum terkonfirmasi. Jangan ulangi reset; periksa status pengajuan dan akun Petugas."},500);
  return reply({error:"Persetujuan gagal. Password belum berhasil diperbarui; pengajuan ditandai gagal."},500);
 }
});