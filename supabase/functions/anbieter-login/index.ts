// Green Tycoon: Anmelden mit Apple und Google (Tabellen und Regeln in supabase/anbieter.sql).
// Geheimnisse (Supabase-Secrets): GT_GOOGLE_ID, GT_GOOGLE_GEHEIM, GT_APPLE_ID (Services ID), GT_APPLE_TEAM, GT_APPLE_KEY_ID, GT_APPLE_KEY.
// Fehlt etwas davon, bietet das Spiel den Anbieter nicht an. Anleitung: docs/login_apple_google.md
const RUECKWEG = "https://yahvzxcjthiayfemmrvd.supabase.co/functions/v1/anbieter-login/zurueck";
const ZIEL: Record<string, string> = { app: "greentycoon://anmeldung?", web: "https://sie2111.github.io/green-tycon/#" };
const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const antwort = (d: unknown) => new Response(JSON.stringify(d), { headers: { ...CORS, "Content-Type": "application/json" } });
const weiter = (ziel: string, was: string) => new Response(null, { status: 303, headers: { Location: ZIEL[ziel] + was, "Cache-Control": "no-store", "Referrer-Policy": "no-referrer" } });
const geheimnis = (n: string) => Deno.env.get(n)?.trim() ?? "";
const text = (x: unknown, n: number) => String(x ?? "").trim().slice(0, n);

const da: Record<string, () => boolean> = {
  apple: () => ["GT_APPLE_ID", "GT_APPLE_TEAM", "GT_APPLE_KEY_ID", "GT_APPLE_KEY"].every((n) => geheimnis(n) !== ""),
  google: () => ["GT_GOOGLE_ID", "GT_GOOGLE_GEHEIM"].every((n) => geheimnis(n) !== ""),
};

const zufall = () => [...crypto.getRandomValues(new Uint8Array(32))].map((b) => b.toString(16).padStart(2, "0")).join("");
async function hash(t: string) {
  return [...new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(t)))].map((b) => b.toString(16).padStart(2, "0")).join("");
}

async function db(name: string, werte: Record<string, unknown>) {
  const dienst = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const r = await fetch(Deno.env.get("SUPABASE_URL")! + "/rest/v1/rpc/" + name, {
    method: "POST",
    headers: { apikey: dienst, Authorization: "Bearer " + dienst, "Content-Type": "application/json", "Content-Profile": "greentycoon" },
    body: JSON.stringify(werte),
  });
  if (!r.ok) { console.error("Datenbank", name, r.status); return { ok: false, fehler: "server" }; }
  return await r.json();
}

const b64url = (b: Uint8Array) => btoa(String.fromCharCode(...b)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");

// Apple will statt eines Passworts einen selbst unterschriebenen Ausweis (ES256)
async function appleAusweis() {
  const roh = geheimnis("GT_APPLE_KEY").replace(/-----[^-]+-----/g, "").replace(/\\n|\s+/g, "");
  const key = await crypto.subtle.importKey("pkcs8", Uint8Array.from(atob(roh), (z) => z.charCodeAt(0)), { name: "ECDSA", namedCurve: "P-256" }, false, ["sign"]);
  const jetzt = Math.floor(Date.now() / 1000);
  const teil = (o: unknown) => b64url(new TextEncoder().encode(JSON.stringify(o)));
  const inhalt = teil({ alg: "ES256", kid: geheimnis("GT_APPLE_KEY_ID") }) + "." +
    teil({ iss: geheimnis("GT_APPLE_TEAM"), iat: jetzt, exp: jetzt + 300, aud: "https://appleid.apple.com", sub: geheimnis("GT_APPLE_ID") });
  const u = await crypto.subtle.sign({ name: "ECDSA", hash: "SHA-256" }, key, new TextEncoder().encode(inhalt));
  return inhalt + "." + b64url(new Uint8Array(u));
}

async function zugang(anbieter: string) {
  return anbieter === "apple" ? { client_id: geheimnis("GT_APPLE_ID"), client_secret: await appleAusweis() }
    : { client_id: geheimnis("GT_GOOGLE_ID"), client_secret: geheimnis("GT_GOOGLE_GEHEIM") };
}

// Code gegen den Ausweis des Spielers tauschen. Er kommt direkt vom Anbieter (TLS), geprueft werden Aussteller, Empfaenger, Ablauf, Nonce
async function einloesen(anbieter: string, code: string, nonce: string) {
  const r = await fetch(anbieter === "apple" ? "https://appleid.apple.com/auth/token" : "https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({ ...(await zugang(anbieter)), grant_type: "authorization_code", code, redirect_uri: RUECKWEG }),
  });
  const d = await r.json().catch(() => ({}));
  if (!r.ok || !d.id_token) { console.error(anbieter, r.status, text(d.error, 60)); return null; }
  const b = String(d.id_token).split(".")[1].replace(/-/g, "+").replace(/_/g, "/");
  const p = JSON.parse(new TextDecoder().decode(Uint8Array.from(atob(b), (z) => z.charCodeAt(0))));
  const von = anbieter === "apple" ? ["https://appleid.apple.com"] : ["https://accounts.google.com", "accounts.google.com"];
  const an = geheimnis(anbieter === "apple" ? "GT_APPLE_ID" : "GT_GOOGLE_ID");
  if (!von.includes(p.iss) || p.aud !== an || !(p.exp * 1000 > Date.now()) || p.nonce !== nonce || !p.sub) { console.error(anbieter, "Ausweis passt nicht"); return null; }
  const geprueft = p.email_verified === true || p.email_verified === "true";
  return { sub: String(p.sub), email: geprueft ? text(p.email, 120) : "", auffrisch: anbieter === "apple" ? (d.refresh_token ?? null) : null };
}

async function zurueck(req: Request) {
  const w = req.method === "POST" ? new URLSearchParams(await req.text()) : new URL(req.url).searchParams;
  const v = await db("anbieter_zurueck", { p_state_hash: await hash(w.get("state") ?? "") });
  if (!v.ok) return new Response("Diese Anmeldung ist abgelaufen. Geh bitte zurueck zum Spiel und versuche es noch einmal.", { status: 400, headers: { "Content-Type": "text/plain; charset=utf-8" } });
  const code = w.get("code");
  if (!code) return weiter(v.ziel, "fehler=abgebrochen");
  const wer = await einloesen(v.anbieter, code, v.nonce).catch((e) => { console.error(String(e).slice(0, 200)); return null; });
  if (!wer) return weiter(v.ziel, "fehler=anbieter");
  const neu = zufall();
  const f = await db("anbieter_fertig", { p_id: v.id, p_code_hash: await hash(neu), p_sub: wer.sub, p_email: wer.email, p_auffrisch: wer.auffrisch });
  return weiter(v.ziel, f.ok ? "anmeldung=" + neu : "fehler=anbieter");
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });
  if (new URL(req.url).pathname.endsWith("/zurueck")) return await zurueck(req);
  if (req.method !== "POST") return antwort({ ok: false, fehler: "server" });
  let d: Record<string, unknown> = {};
  try { d = (await req.json()) ?? {}; } catch { /* leer */ }

  if (d.aktion === "liste") {
    const liste = Object.keys(da).filter((a) => da[a]());
    const sitzung = text(d.sitzung, 200);
    if (sitzung === "" || liste.length === 0) return antwort({ ok: true, anbieter: liste, verknuepft: [] });
    const k = await db("anbieter_von", { p_sitzung: sitzung });
    return antwort({ ok: true, anbieter: liste, verknuepft: (k.liste ?? []).map((x: { anbieter: string }) => x.anbieter) });
  }

  if (d.aktion === "start") {
    const anbieter = text(d.anbieter, 10), ziel = text(d.ziel, 5), gh = text(d.geheim_hash, 64);
    if (!Object.hasOwn(da, anbieter) || !da[anbieter]() || !Object.hasOwn(ZIEL, ziel) || !/^[0-9a-f]{64}$/.test(gh)) return antwort({ ok: false, fehler: "server" });
    const state = zufall(), nonce = zufall();
    const s = await db("anbieter_start", { p_state_hash: await hash(state), p_geheim_hash: gh, p_anbieter: anbieter, p_ziel: ziel, p_nonce: nonce, p_sitzung: text(d.sitzung, 200) });
    if (!s.ok) return antwort({ ok: false, fehler: s.fehler });
    const q = new URLSearchParams({ client_id: geheimnis(anbieter === "apple" ? "GT_APPLE_ID" : "GT_GOOGLE_ID"), redirect_uri: RUECKWEG, response_type: "code", state, nonce });
    if (anbieter === "apple") { q.set("scope", "email"); q.set("response_mode", "form_post"); }
    else { q.set("scope", "openid email"); q.set("prompt", "select_account"); }
    return antwort({ ok: true, url: (anbieter === "apple" ? "https://appleid.apple.com/auth/authorize?" : "https://accounts.google.com/o/oauth2/v2/auth?") + q });
  }

  if (d.aktion === "abholen") {
    return antwort(await db("anbieter_abholen", { p_code_hash: await hash(text(d.code, 200)), p_geheim_hash: await hash(text(d.geheim, 200)), p_name: text(d.name, 60), p_stadt: text(d.stadt, 30) }));
  }

  if (d.aktion === "trennen") {   // vor dem Loeschen des Kontos: Apple verlangt, dass die Verbindung dort endet
    const k = await db("anbieter_von", { p_sitzung: text(d.sitzung, 200) });
    for (const x of k.liste ?? []) {
      if (x.anbieter !== "apple" || !x.auffrisch || !da.apple()) continue;
      const r = await fetch("https://appleid.apple.com/auth/revoke", {
        method: "POST",
        headers: { "Content-Type": "application/x-www-form-urlencoded" },
        body: new URLSearchParams({ ...(await zugang("apple")), token: x.auffrisch, token_type_hint: "refresh_token" }),
      });
      if (!r.ok) { console.error("Apple trennen", r.status); return antwort({ ok: false, fehler: "anbieter" }); }
    }
    return antwort({ ok: true });
  }
  return antwort({ ok: false, fehler: "server" });
});
