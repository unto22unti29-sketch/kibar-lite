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
    const token = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
    if (!token) return reply({ error: "Sesi login diperlukan." }, 401);

    const url = Deno.env.get("SUPABASE_URL")!;
    const publishable = Deno.env.get("SUPABASE_ANON_KEY")
      ?? JSON.parse(Deno.env.get("SUPABASE_PUBLISHABLE_KEYS") ?? "{}").default;
    const secret = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")
      ?? JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") ?? "{}").default;
    if (!url || !publishable || !secret) return reply({ error: "Konfigurasi server belum lengkap." }, 500);

    const userClient = createClient(url, publishable, {
      global: { headers: { Authorization: "Bearer " + token } },
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { data: authData, error: authError } = await userClient.auth.getUser(token);
    if (authError || !authData.user) return reply({ error: "Sesi tidak valid." }, 401);

    const { data: actor, error: actorError } = await userClient
      .from("profiles").select("id, role, approval_status")
      .eq("id", authData.user.id).maybeSingle();
    if (actorError || !actor || actor.approval_status !== "APPROVED" ||
        !["SUPERADMIN", "ADMIN"].includes(actor.role)) {
      return reply({ error: "Tidak memiliki kewenangan mengubah akun." }, 403);
    }

    const body = await req.json();
    const targetId = String(body.user_id ?? "");
    const fullName = String(body.full_name ?? "").trim();
    const phone = normalizePhone(String(body.phone ?? ""));
    const password = body.password == null ? "" : String(body.password);
    const workDistrict = String(body.work_district ?? "").trim();
    if (!targetId) return reply({ error: "ID akun wajib diisi." }, 400);
    if (fullName.length < 2) return reply({ error: "Nama minimal 2 karakter." }, 400);
    if (!/^62[0-9]{8,13}$/.test(phone)) return reply({ error: "Nomor WhatsApp tidak valid." }, 400);
    if (password && password.length < 8) return reply({ error: "Password minimal 8 karakter." }, 400);
    if (targetId === actor.id) return reply({ error: "Gunakan pengaturan akun sendiri untuk mengubah profil akun yang sedang dipakai." }, 400);

    const admin = createClient(url, secret, { auth: { persistSession: false, autoRefreshToken: false } });
    const { data: target, error: targetError } = await admin.from("profiles")
      .select("id, phone, full_name, role, approval_status")
      .eq("id", targetId).maybeSingle();
    if (targetError || !target) return reply({ error: "Akun tidak ditemukan." }, 404);
    if (target.role === "SUPERADMIN" || (actor.role === "ADMIN" && target.role !== "PETERNAK" && target.role !== "PETUGAS")) {
      return reply({ error: "Role Anda tidak diizinkan mengubah akun ini." }, 403);
    }

    const { data: duplicate } = await admin.from("profiles").select("id")
      .eq("phone", phone).neq("id", targetId).maybeSingle();
    if (duplicate) return reply({ error: "Nomor WhatsApp sudah digunakan akun lain." }, 409);

    const authUpdate: Record<string, unknown> = {
      email: loginAlias(phone),
      email_confirm: true,
      user_metadata: { full_name: fullName, login_phone: phone, work_district: workDistrict },
    };
    if (password) authUpdate.password = password;
    const { error: updateAuthError } = await admin.auth.admin.updateUserById(targetId, authUpdate);
    if (updateAuthError) return reply({ error: "Kredensial login gagal diperbarui: " + updateAuthError.message }, 400);

    const { error: updateProfileError } = await admin.from("profiles").update({
      phone, full_name: fullName, work_district: workDistrict || null,
    }).eq("id", targetId);
    if (updateProfileError) return reply({ error: "Kredensial berubah, tetapi profil gagal diperbarui. Hubungi SUPERADMIN." }, 500);

    await admin.from("kibar_audit_logs").insert({
      actor_id: actor.id, entity_type: "profile", entity_id: targetId,
      action: "EDIT_ACCOUNT_PROFILE",
      old_values: { full_name: target.full_name, phone: target.phone },
      new_values: { full_name: fullName, phone, work_district: workDistrict, password_changed: Boolean(password) },
      source: "user_management",
    });

    return reply({ ok: true, account: { id: targetId, full_name: fullName, phone }, password_changed: Boolean(password) });
  } catch (error) {
    return reply({ error: error instanceof Error ? error.message : "Terjadi kesalahan server." }, 500);
  }
});