import { createClient } from "npm:@supabase/supabase-js@2";

const allowedOrigin = (origin: string) =>
  origin === "https://kibar-lite.netlify.app" ||
  /^https:\/\/(?:deploy-preview-\d+--)?kibar-lite\.netlify\.app$/.test(origin) ||
  /^https:\/\/kibar-lite-fighter-demo-(?:[a-z0-9]+|git-codex-kiba-[a-z0-9]+)-unto22unti29-4154\.vercel\.app$/.test(origin);

function response(body: unknown, status = 200, origin = "") {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "Content-Type": "application/json",
      "Access-Control-Allow-Origin": origin,
      "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type, x-supabase-api-version",
      "Access-Control-Allow-Methods": "POST, OPTIONS",
      "Vary": "Origin",
    },
  });
}

function normalizePhone(input: string) {
  const digits = input.replace(/\D/g, "");
  if (digits.startsWith("0")) return "62" + digits.slice(1);
  if (digits.startsWith("8")) return "62" + digits;
  return digits;
}

async function sha256(value: string) {
  const bytes = new TextEncoder().encode(value);
  const digest = await crypto.subtle.digest("SHA-256", bytes);
  return [...new Uint8Array(digest)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

Deno.serve(async (req: Request) => {
  const origin = req.headers.get("Origin") ?? "";
  if (!allowedOrigin(origin)) return new Response("Origin tidak diizinkan.", { status: 403 });
  if (req.method === "OPTIONS") return response({ ok: true }, 200, origin);
  if (req.method !== "POST") return response({ error: "Method not allowed." }, 405, origin);

  try {
    const url = Deno.env.get("SUPABASE_URL");
    const secret = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")
      ?? JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") ?? "{}").default;
    if (!url || !secret) return response({ error: "Konfigurasi server belum lengkap." }, 500, origin);

    const body = await req.json();
    const fullName = String(body.full_name ?? "").trim();
    const phone = normalizePhone(String(body.phone ?? ""));
    const district = String(body.work_district ?? "").trim();
    const password = String(body.password ?? "");
    if (fullName.length < 2 || fullName.length > 100) return response({ error: "Nama harus 2–100 karakter." }, 400, origin);
    if (!/^62[0-9]{8,13}$/.test(phone)) return response({ error: "Nomor WhatsApp tidak valid." }, 400, origin);
    const districts = ["Bancar","Bangilan","Grabagan","Jatirogo","Jenu","Kenduruan","Kerek","Merakurak","Montong","Palang","Parengan","Plumpang","Rengel","Semanding","Senori","Singgahan","Soko","Tambakboyo","Tuban","Widang"];
    if (!districts.includes(district)) return response({ error: "Pilih kecamatan yang tersedia." }, 400, origin);
    if (password.length < 8 || password.length > 72) return response({ error: "Password harus 8–72 karakter." }, 400, origin);

    const ip = (req.headers.get("x-forwarded-for") ?? req.headers.get("x-real-ip") ?? "unknown").split(",")[0].trim();
    if (!ip || ip === "unknown") return response({ error: "Permintaan tidak dapat diverifikasi. Coba lagi." }, 400, origin);
    const [ipHash, phoneHash] = await Promise.all([sha256(ip), sha256(phone)]);
    const admin = createClient(url, secret, { auth: { persistSession: false, autoRefreshToken: false } });

    const { error: attemptError } = await admin.from("kibar_registration_attempts")
      .insert({ ip_hash: ipHash, phone_hash: phoneHash });
    if (attemptError) return response({ error: "Layanan pendaftaran sedang bermasalah. Coba beberapa saat lagi." }, 503, origin);

    const hourAgo = new Date(Date.now() - 60 * 60 * 1000).toISOString();
    const [ipAttempts, phoneAttempts] = await Promise.all([
      admin.from("kibar_registration_attempts").select("id", { count: "exact", head: true }).eq("ip_hash", ipHash).gte("created_at", hourAgo),
      admin.from("kibar_registration_attempts").select("id", { count: "exact", head: true }).eq("phone_hash", phoneHash).gte("created_at", hourAgo),
    ]);
    if (ipAttempts.error || phoneAttempts.error) return response({ error: "Gagal memeriksa keamanan pendaftaran." }, 503, origin);
    if ((ipAttempts.count ?? 0) > 5 || (phoneAttempts.count ?? 0) > 3) {
      return response({ error: "Terlalu banyak percobaan pendaftaran. Silakan coba lagi dalam satu jam." }, 429, origin);
    }

    const alias = phone + "@kibar.id";
    const { data: existing, error: existingError } = await admin.from("profiles")
      .select("id").eq("phone", phone).maybeSingle();
    if (existingError) return response({ error: "Gagal memeriksa nomor WhatsApp." }, 503, origin);
    if (existing) return response({ error: "Nomor WhatsApp sudah terdaftar. Silakan langsung masuk." }, 409, origin);

    const { data: created, error: createError } = await admin.auth.admin.createUser({
      email: alias,
      password,
      email_confirm: true,
      user_metadata: {
        full_name: fullName,
        requested_role: "PETUGAS",
        login_phone: phone,
        work_district: district,
      },
    });
    if (createError) {
      const message = /already|registered|exists/i.test(createError.message)
        ? "Nomor WhatsApp sudah terdaftar. Silakan langsung masuk."
        : "Pendaftaran gagal diproses. Periksa data lalu coba lagi.";
      return response({ error: message }, 400, origin);
    }
    if (!created.user) return response({ error: "Akun tidak berhasil dibuat." }, 500, origin);

    const { data: profile, error: profileError } = await admin.from("profiles")
      .select("id, role, approval_status, full_name, phone")
      .eq("id", created.user.id).maybeSingle();
    if (profileError || !profile || profile.role !== "PETUGAS" || profile.approval_status !== "APPROVED") {
      await admin.auth.admin.deleteUser(created.user.id);
      return response({ error: "Profil petugas gagal dibuat otomatis. Silakan coba lagi." }, 500, origin);
    }

    return response({
      ok: true,
      message: "Pendaftaran berhasil. Akun petugas langsung aktif dan dapat digunakan untuk masuk.",
      account: { full_name: profile.full_name, phone: profile.phone, role: profile.role },
    }, 201, origin);
  } catch (_error) {
    return response({ error: "Terjadi kesalahan server. Silakan coba lagi." }, 500, req.headers.get("Origin") ?? "");
  }
});
