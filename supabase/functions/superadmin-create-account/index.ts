import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json",
};
const reply = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: cors });

function normalizePhone(input: string) {
  const digits = input.replace(/[^0-9]/g, "");
  if (digits.startsWith("0")) return "62" + digits.slice(1);
  if (digits.startsWith("8")) return "62" + digits;
  return digits;
}
function loginAlias(phone: string) {
  return phone + "@kibar.id";
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return reply({ error: "Method not allowed" }, 405);

  try {
    const authHeader = req.headers.get("Authorization") ?? "";
    const token = authHeader.replace(/^Bearer\s+/i, "");
    if (!token) return reply({ error: "Sesi login diperlukan." }, 401);

    const url = Deno.env.get("SUPABASE_URL")!;
    const publishable = Deno.env.get("SUPABASE_ANON_KEY")
      ?? JSON.parse(Deno.env.get("SUPABASE_PUBLISHABLE_KEYS") ?? "{}").default;
    const secret = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")
      ?? JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") ?? "{}").default;
    if (!url || !publishable || !secret) {
      return reply({ error: "Konfigurasi server Supabase belum lengkap." }, 500);
    }

    const userClient = createClient(url, publishable, {
      global: { headers: { Authorization: "Bearer " + token } },
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { data: userData, error: userError } = await userClient.auth.getUser(token);
    if (userError || !userData.user) return reply({ error: "Sesi tidak valid." }, 401);

    const { data: actor, error: actorError } = await userClient
      .from("profiles")
      .select("role, approval_status")
      .eq("id", userData.user.id)
      .maybeSingle();
    if (actorError || actor?.role !== "SUPERADMIN" || actor?.approval_status !== "APPROVED") {
      return reply({ error: "Hanya SUPERADMIN aktif yang boleh membuat akun." }, 403);
    }

    const body = await req.json();
    const fullName = String(body.full_name ?? "").trim();
    const phone = normalizePhone(String(body.phone ?? ""));
    const password = String(body.password ?? "");
    const role = String(body.role ?? "").toUpperCase();

    if (fullName.length < 2) return reply({ error: "Nama minimal 2 karakter." }, 400);
    if (!/^62[0-9]{8,13}$/.test(phone)) return reply({ error: "Nomor WhatsApp tidak valid. Gunakan nomor Indonesia." }, 400);
    if (password.length < 8) return reply({ error: "Password minimal 8 karakter." }, 400);
    if (!["ADMIN", "PETUGAS", "PETERNAK"].includes(role)) {
      return reply({ error: "Role yang dapat dibuat: ADMIN, PETUGAS, atau PETERNAK." }, 400);
    }

    const admin = createClient(url, secret, {
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { data: existing } = await admin.from("profiles").select("id").eq("phone", phone).maybeSingle();
    if (existing) return reply({ error: "Nomor WhatsApp ini sudah terdaftar." }, 409);

    const email = loginAlias(phone);
    const { data: created, error: createError } = await admin.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: { full_name: fullName, requested_role: role, login_phone: phone },
    });
    if (createError || !created.user) {
      return reply({ error: createError?.message ?? "Gagal membuat akun." }, 400);
    }

    const { error: profileError } = await admin.from("profiles").update({
      phone,
      full_name: fullName,
      role,
      requested_role: role,
      approval_status: "APPROVED",
      approved_at: new Date().toISOString(),
      approved_by: userData.user.id,
    }).eq("id", created.user.id);

    if (profileError) {
      await admin.auth.admin.deleteUser(created.user.id);
      return reply({ error: "Akun Auth gagal dihubungkan ke profil: " + profileError.message }, 500);
    }

    await admin.from("kibar_audit_logs").insert({
      actor_id: userData.user.id,
      entity_type: "profile",
      entity_id: created.user.id,
      action: "SUPERADMIN_CREATE_ACCOUNT",
      old_values: null,
      new_values: { full_name: fullName, phone, role },
      source: "superadmin_dashboard",
    });

    return reply({
      ok: true,
      account: { id: created.user.id, full_name: fullName, phone, role, approval_status: "APPROVED" },
      login_method: "WhatsApp + password",
    }, 201);
  } catch (error) {
    return reply({ error: error instanceof Error ? error.message : "Terjadi kesalahan server." }, 500);
  }
});