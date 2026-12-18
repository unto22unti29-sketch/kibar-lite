const crypto = require("node:crypto");
const COOKIE = "kibar_drive_oauth_state";
function sign(value) {
  return crypto.createHmac("sha256", process.env.VAULT_STATE_SECRET).update(value).digest("base64url");
}
module.exports = async (req, res) => {
  if (req.method !== "GET") return res.status(405).json({ error: "method_not_allowed" });
  const { GOOGLE_CLIENT_ID, GOOGLE_REDIRECT_URI, VAULT_STATE_SECRET } = process.env;
  if (!GOOGLE_CLIENT_ID || !GOOGLE_REDIRECT_URI || !VAULT_STATE_SECRET) {
    return res.status(503).json({ error: "oauth_not_configured", required: ["GOOGLE_CLIENT_ID", "GOOGLE_REDIRECT_URI", "VAULT_STATE_SECRET"] });
  }
  const state = crypto.randomBytes(32).toString("base64url");
  const signed = state + "." + sign(state);
  res.setHeader("Set-Cookie", COOKIE + "=" + signed + "; HttpOnly; Secure; SameSite=Lax; Path=/api/drive/oauth; Max-Age=600");
  const url = new URL("https://accounts.google.com/o/oauth2/v2/auth");
  url.searchParams.set("client_id", GOOGLE_CLIENT_ID);
  url.searchParams.set("redirect_uri", GOOGLE_REDIRECT_URI);
  url.searchParams.set("response_type", "code");
  url.searchParams.set("scope", "https://www.googleapis.com/auth/drive.file");
  url.searchParams.set("access_type", "offline");
  url.searchParams.set("prompt", "consent");
  url.searchParams.set("state", state);
  return res.redirect(302, url.toString());
};