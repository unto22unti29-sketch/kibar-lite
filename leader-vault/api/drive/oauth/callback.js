const crypto = require("node:crypto");

const COOKIE = "kibar_drive_oauth_state";
const REQUIRED = [
  "GOOGLE_CLIENT_ID",
  "GOOGLE_CLIENT_SECRET",
  "GOOGLE_REDIRECT_URI",
  "VAULT_STATE_SECRET",
  "VAULT_TOKEN_ENCRYPTION_KEY",
  "SUPABASE_URL",
  "SUPABASE_SERVICE_ROLE_KEY"
];

function logFailure(diagnosticId, stage, reason, extra = {}) {
  // Never log OAuth codes, cookies, tokens, secrets, request URLs or response bodies.
  console.error(JSON.stringify({
    event: "vault_oauth_callback_failed",
    diagnosticId,
    stage,
    reason,
    ...extra
  }));
}

function encrypt(value) {
  const key = Buffer.from(process.env.VAULT_TOKEN_ENCRYPTION_KEY || "", "base64");
  if (key.length !== 32) {
    const error = new Error("invalid_encryption_key");
    error.reason = "invalid_encryption_key";
    throw error;
  }
  const iv = crypto.randomBytes(12);
  const cipher = crypto.createCipheriv("aes-256-gcm", key, iv);
  const ciphertext = Buffer.concat([
    cipher.update(JSON.stringify(value), "utf8"),
    cipher.final()
  ]);
  return {
    ciphertext: ciphertext.toString("base64"),
    iv: iv.toString("base64"),
    tag: cipher.getAuthTag().toString("base64")
  };
}

function safeEqual(a, b) {
  const x = Buffer.from(a);
  const y = Buffer.from(b);
  return x.length === y.length && crypto.timingSafeEqual(x, y);
}

function readCookie(req) {
  return (req.headers.cookie || "")
    .split(";")
    .map(value => value.trim())
    .find(value => value.startsWith(COOKIE + "="))
    ?.slice(COOKIE.length + 1) || "";
}

module.exports = async (req, res) => {
  if (req.method !== "GET") return res.status(405).send("Method not allowed");

  const diagnosticId = crypto.randomUUID();
  let stage = "configuration";
  res.setHeader("X-Vault-Diagnostic-Id", diagnosticId);
  res.setHeader("Cache-Control", "no-store");
  res.setHeader(
    "Set-Cookie",
    COOKIE + "=; HttpOnly; Secure; SameSite=Lax; Path=/api/drive/oauth; Max-Age=0"
  );

  try {
    const missing = REQUIRED.filter(name => !process.env[name]);
    if (missing.length) {
      logFailure(diagnosticId, stage, "missing_environment_variables", { missing });
      return res.status(503).send(
        "Vault OAuth configuration is incomplete. Missing: " +
        missing.join(", ") + ". Diagnostic ID: " + diagnosticId
      );
    }

    const { code, state, error } = req.query || {};
    if (error) {
      logFailure(diagnosticId, "google_authorization", "authorization_denied");
      return res.status(400).send(
        "Google authorization was cancelled or denied. Diagnostic ID: " + diagnosticId
      );
    }

    stage = "state_validation";
    const raw = readCookie(req);
    const [savedState, signature] = raw.split(".");
    const expected = crypto
      .createHmac("sha256", process.env.VAULT_STATE_SECRET)
      .update(savedState || "")
      .digest("base64url");

    if (
      !code || !state || !savedState || !signature ||
      !safeEqual(String(state), savedState) ||
      !safeEqual(signature, expected)
    ) {
      logFailure(diagnosticId, stage, "state_or_cookie_invalid", {
        hasCode: Boolean(code),
        hasState: Boolean(state),
        hasStateCookie: Boolean(savedState && signature)
      });
      return res.status(400).send(
        "OAuth state validation failed. Restart the connection from the Vault. Diagnostic ID: " +
        diagnosticId
      );
    }

    stage = "google_token_exchange";
    const tokenResponse = await fetch("https://oauth2.googleapis.com/token", {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({
        code: String(code),
        client_id: process.env.GOOGLE_CLIENT_ID,
        client_secret: process.env.GOOGLE_CLIENT_SECRET,
        redirect_uri: process.env.GOOGLE_REDIRECT_URI,
        grant_type: "authorization_code"
      })
    });

    let tokens;
    try {
      tokens = await tokenResponse.json();
    } catch {
      logFailure(diagnosticId, stage, "google_token_response_not_json", {
        httpStatus: tokenResponse.status
      });
      return res.status(502).send(
        "Google token exchange returned an unreadable response. Diagnostic ID: " +
        diagnosticId
      );
    }

    if (!tokenResponse.ok) {
      const googleError = typeof tokens.error === "string"
        ? tokens.error.slice(0, 80)
        : "unknown_google_error";
      logFailure(diagnosticId, stage, "google_token_exchange_rejected", {
        httpStatus: tokenResponse.status,
        googleError
      });
      return res.status(502).send(
        "Google token exchange failed (" + googleError +
        "). Check OAuth client and redirect URI. Diagnostic ID: " + diagnosticId
      );
    }

    if (!tokens.refresh_token) {
      logFailure(diagnosticId, stage, "refresh_token_missing", {
        grantedScope: typeof tokens.scope === "string" ? tokens.scope.slice(0, 300) : null
      });
      return res.status(502).send(
        "Google did not return a refresh token. Revoke this app's access in Google Account security, then reconnect with consent. Diagnostic ID: " +
        diagnosticId
      );
    }

    stage = "token_encryption";
    const encrypted = encrypt({
      refresh_token: tokens.refresh_token,
      scope: tokens.scope,
      token_type: tokens.token_type,
      connected_at: new Date().toISOString()
    });

    stage = "supabase_persistence";
    const supabaseUrl = process.env.SUPABASE_URL.replace(/\/+$/, "");
    const db = await fetch(
      supabaseUrl + "/rest/v1/vault_google_connections?id=eq.primary",
      {
        method: "PATCH",
        headers: {
          apikey: process.env.SUPABASE_SERVICE_ROLE_KEY,
          Authorization: "Bearer " + process.env.SUPABASE_SERVICE_ROLE_KEY,
          "Content-Type": "application/json",
          Prefer: "return=representation"
        },
        body: JSON.stringify({ encrypted_token: encrypted })
      }
    );

    const dbText = await db.text();
    let savedRows = [];
    if (dbText) {
      try {
        savedRows = JSON.parse(dbText);
      } catch {
        logFailure(diagnosticId, stage, "supabase_response_not_json", {
          httpStatus: db.status
        });
        return res.status(502).send(
          "Vault database returned an unexpected response. Diagnostic ID: " + diagnosticId
        );
      }
    }

    if (!db.ok) {
      let dbCode = "unknown_supabase_error";
      try {
        const body = JSON.parse(dbText);
        if (typeof body.code === "string") dbCode = body.code.slice(0, 40);
      } catch {}
      logFailure(diagnosticId, stage, "supabase_write_rejected", {
        httpStatus: db.status,
        supabaseCode: dbCode
      });
      return res.status(502).send(
        "Vault database rejected the secure token save (HTTP " + db.status +
        ", code " + dbCode + "). Diagnostic ID: " + diagnosticId
      );
    }

    if (!Array.isArray(savedRows) || savedRows.length !== 1 || savedRows[0].id !== "primary") {
      logFailure(diagnosticId, stage, "supabase_primary_row_not_updated", {
        httpStatus: db.status,
        returnedRows: Array.isArray(savedRows) ? savedRows.length : 0
      });
      return res.status(502).send(
        "Vault database did not confirm that the primary connection row was updated. Diagnostic ID: " +
        diagnosticId
      );
    }

    console.info(JSON.stringify({
      event: "vault_oauth_callback_succeeded",
      diagnosticId,
      stage: "complete"
    }));
    return res.redirect(303, "/?drive=connected");
  } catch (error) {
    const reason = error && typeof error.reason === "string"
      ? error.reason
      : "unexpected_server_error";
    logFailure(diagnosticId, stage, reason);
    return res.status(500).send(
      "Google connection was not saved. Diagnostic ID: " + diagnosticId
    );
  }
};
