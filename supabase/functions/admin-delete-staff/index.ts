import { createClient } from "npm:@supabase/supabase-js@2";
const cors = {"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS","Content-Type":"application/json"};
const reply=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:cors});
Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS") return new Response("ok",{headers:cors});
 if(req.method!=="POST") return reply({error:"Method not allowed"},405);
 try{
  const token=(req.headers.get("Authorization")??"").replace(/^Bearer\s+/i,"");
  if(!token)return reply({error:"Sesi login diperlukan."},401);
  const url=Deno.env.get("SUPABASE_URL")!;
  const publishable=Deno.env.get("SUPABASE_ANON_KEY")??JSON.parse(Deno.env.get("SUPABASE_PUBLISHABLE_KEYS")??"{}").default;
  const secret=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")??JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS")??"{}").default;
  if(!url||!publishable||!secret)return reply({error:"Konfigurasi server belum lengkap."},500);
  const userClient=createClient(url,publishable,{global:{headers:{Authorization:"Bearer "+token}},auth:{persistSession:false,autoRefreshToken:false}});
  const {data:u,error:ue}=await userClient.auth.getUser(token);
  if(ue||!u.user)return reply({error:"Sesi tidak valid."},401);
  const {data:actor,error:ae}=await userClient.from("profiles").select("id,role,approval_status").eq("id",u.user.id).maybeSingle();
  if(ae||!actor||actor.approval_status!=="APPROVED"||!["ADMIN","SUPERADMIN"].includes(actor.role))return reply({error:"Tidak memiliki kewenangan."},403);
  const body=await req.json();const targetId=String(body.user_id??"");
  if(!targetId||targetId===actor.id)return reply({error:"Pilih akun petugas yang valid."},400);
  const admin=createClient(url,secret,{auth:{persistSession:false,autoRefreshToken:false}});
  const {data:target,error:te}=await admin.from("profiles").select("id,role,full_name").eq("id",targetId).maybeSingle();
  if(te||!target)return reply({error:"Petugas tidak ditemukan."},404);
  if(target.role!=="PETUGAS")return reply({error:"Hanya akun PETUGAS yang dapat dihapus melalui menu ini."},403);
  const {error:delError}=await admin.auth.admin.deleteUser(targetId);
  if(delError)return reply({error:"Gagal menghapus akun: "+delError.message},400);
  await admin.from("kibar_audit_logs").insert({actor_id:actor.id,entity_type:"profile",entity_id:targetId,action:"DELETE_STAFF_ACCOUNT",old_values:{full_name:target.full_name,role:target.role},source:"staff_management"});
  return reply({ok:true});
 }catch(e){return reply({error:e instanceof Error?e.message:"Kesalahan server."},500);}
});