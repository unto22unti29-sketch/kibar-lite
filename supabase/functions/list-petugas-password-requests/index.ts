import {createClient} from "npm:@supabase/supabase-js@2";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS","Content-Type":"application/json"};
const reply=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:cors});
Deno.serve(async(req)=>{if(req.method==="OPTIONS")return new Response("ok",{headers:cors});try{
 const token=(req.headers.get("Authorization")??"").replace(/^Bearer\s+/i,"");const url=Deno.env.get("SUPABASE_URL")!,anon=Deno.env.get("SUPABASE_ANON_KEY")??JSON.parse(Deno.env.get("SUPABASE_PUBLISHABLE_KEYS")??"{}").default,service=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")??JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS")??"{}").default;
 if(!token)return reply({error:"Sesi login diperlukan."},401);
 const uclient=createClient(url,anon,{global:{headers:{Authorization:"Bearer "+token}},auth:{persistSession:false,autoRefreshToken:false}});const {data:u,error:ue}=await uclient.auth.getUser(token);if(ue||!u.user)return reply({error:"Sesi tidak valid."},401);
 const {data:a}=await uclient.from("profiles").select("role,approval_status").eq("id",u.user.id).maybeSingle();if(!a||a.approval_status!=="APPROVED"||!["ADMIN","SUPERADMIN"].includes(a.role))return reply({error:"Akses ditolak."},403);
 const admin=createClient(url,service,{auth:{persistSession:false,autoRefreshToken:false}});
 const now=new Date().toISOString();
 const {data:expired,error:expiredError}=await admin.from("petugas_password_requests").select("id").eq("status","PENDING").lte("expires_at",now);
 if(expiredError)return reply({error:"Gagal memeriksa masa berlaku pengajuan."},500);
 if(expired?.length){const {error:cleanError}=await admin.from("petugas_password_requests").update({status:"EXPIRED",password_ciphertext:"",password_iv:""}).in("id",expired.map(x=>x.id)).eq("status","PENDING");if(cleanError)return reply({error:"Gagal membersihkan pengajuan kedaluwarsa."},500);}
 const {data:rows,error}=await admin.from("petugas_password_requests").select("id,user_id,status,requested_at,expires_at").in("status",["PENDING","PROCESSING"]).gt("expires_at",now).order("requested_at",{ascending:false});
 if(error)return reply({error:"Gagal membaca pengajuan."},500);
 const ids=[...new Set((rows??[]).map(x=>x.user_id))];let profiles:any[]=[];
 if(ids.length){const result=await admin.from("profiles").select("id,full_name,phone,role,approval_status").in("id",ids);if(result.error)return reply({error:"Gagal membaca identitas Petugas."},500);profiles=result.data??[];}
 return reply({requests:(rows??[]).filter(x=>profiles.some(p=>p.id===x.user_id&&p.role==="PETUGAS"&&p.approval_status==="APPROVED")).map(x=>({...x,profile:profiles.find(p=>p.id===x.user_id)}))});
}catch{return reply({error:"Gagal memuat pengajuan."},500)}});