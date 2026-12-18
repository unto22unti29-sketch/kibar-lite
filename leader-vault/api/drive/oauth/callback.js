const crypto = require("node:crypto");
const COOKIE = "kibar_drive_oauth_state";
function encrypt(value) {
  const key = Buffer.from(process.env.VAULT_TOKEN_ENCRYPTION_KEY || "", "base64");
  if (key.length !== 32) throw new Error("VAULT_TOKEN_ENCRYPTION_KEY must be base64 for exactly 32 bytes");
  const iv = crypto.randomBytes(12);
  const cipher = crypto.createCipheriv("aes-256-gcm", key, iv);
  const ciphertext = Buffer.concat([cipher.update(JSON.stringify(value), "utf8"), cipher.final()]);
  return { ciphertext: ciphertext.toString("base64"), iv: iv.toString("base64"), tag: cipher.getAuthTag().toString("base64") };
}
function safeEqual(a, b) {
  const x = Buffer.from(a), y = Buffer.from(b);
  return x.length === y.length && crypto.timingSafeEqual(x, y);
}
module.exports = async (req, res) => {
  if (req.method !== "GET") return res.status(405).send("Method not allowed");
  const clearCookie = COOKIE + "=; HttpOnly; Secure; SameSite=Lax; Path=/api/drive/oauth; Max-Age=0";
  res.setHeader("Set-Cookie", clearCookie);
  const { code, state, error } = req.query;
  if (error) return res.status(400).send("Google OAuth was cancelled or denied. Return to KIBAR Leader Vault and retry.");
  const raw = (req.headers.cookie || "").split(";").map(x => x.trim()).find(x => x.startsWith(COOKIE + "="))?.slice(COOKIE.length + 1) || "";
  const [savedState, signature] = raw.split(".");
  const expected = crypto.createHmac("sha256", process.env.VAULT_STATE_SECRET || "").update(savedState || "").digest("base64url");
  if (!code || !state || !savedState || !signature || !safeEqual(state, savedState) || !safeEqual(signature, expected)) return res.status(400).send("OAuth state validation failed. Please restart the connection from the Vault.");
  const required = ["GOOGLE_CLIENT_ID","GOOGLE_CLIENT_SECRET","GOOGLE_REDIRECT_URI","VAULT_STATE_SECRET","VAULT_TOKEN_ENCRYPTION_KEY","SUPABASE_URL","SUPABASE_SERVICE_ROLE_KEY"];
  if (required.some(k => !process.env[k])) return res.status(503).send("Vault OAuth backend is not fully configured.");
  try {
    const tokenResponse = await fetch("https://oauth2.googleapis.com/token", {
      method: "POST", headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({ code, client_id: process.env.GOOGLE_CLIENT_ID, client_secret: process.env.GOOGLE_CLIENT_SECRET, redirect_uri: process.env.GOOGLE_REDIRECT_URI, grant_type: "authorization_code" })
    });
    const tokens = await tokenResponse.json();
    if (!tokenResponse.ok || !tokens.refresh_token) return res.status(502).send("Google did not return a refresh token. Revoke the app grant in Google Account security and retry with consent.");
    const encrypted = encrypt({ refresh_token: tokens.refresh_token, scope: tokens.scope, token_type: tokens.token_type, connected_at: new Date().toISOString() });
    const db = await fetch(process.env.SUPABASE_URL + "/rest/v1/vault_google_connections?id=eq.primary", {
      method: "PATCH",
      headers: { apikey: process.env.SUPABASE_SERVICE_ROLE_KEY, Authorization: "Bearer " + process.env.SUPABASE_SERVICE_ROLE_KEY, "Content-Type": "application/json", Prefer: "return=minimal" },
      body: JSON.stringify({ encrypted_token: encrypted })
    });
    if (db.status === 404 || db.status === 406) throw new Error("Vault token table missing; apply the reviewed additive migration first.");
    if (!db.ok) throw new Error("Secure token persistence failed (HTTP " + db.status + ").");
    return res.redirect(303, "/?drive=connected");
  } catch (e) {
    return res.status(500).send("Google connection was not saved. " + (process.env.NODE_ENV === "development" ? e.message : "Check Vault server logs."));
  }
};