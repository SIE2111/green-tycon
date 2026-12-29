// Green Tycoon: Nachricht an den Support aus dem Spiel (Wunsch des Nutzers 29.12.2026, wie in Mein Kochbuch).
// Prueft die Sitzung (spiel_support_vorbereiten, hoechstens 10 am Tag). RESEND_API_KEY liegt nur hier als Secret.
// Die Bestaetigung an den Spieler enthaelt seine Nachricht nicht: Die Adresse eines Kontos ist nicht geprueft.
const AN = "support@homearchive.at";
const VON = "Green Tycoon <spiel@homearchive.at>";
const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const antwort = (d: unknown) => new Response(JSON.stringify(d), { headers: { ...CORS, "Content-Type": "application/json" } });
const text = (x: unknown, laenge: number) => String(x ?? "").trim().slice(0, laenge);

function mail(key: string, inhalt: Record<string, unknown>) {
  return fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: { Authorization: "Bearer " + key, "Content-Type": "application/json" },
    body: JSON.stringify({ from: VON, ...inhalt }),
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });
  if (req.method !== "POST") return antwort({ ok: false, fehler: "server" });
  const key = Deno.env.get("RESEND_API_KEY")?.trim();
  if (!key) return antwort({ ok: false, fehler: "mail_aus" });
  let d: Record<string, unknown> = {};
  try { d = await req.json(); } catch { /* leer */ }
  const betreff = text(d?.betreff, 120).replace(/[\r\n]+/g, " ");
  const nachricht = text(d?.nachricht, 5000);
  const angaben = text(d?.angaben, 6000);
  if (!nachricht) return antwort({ ok: false, fehler: "leer" });

  const dienst = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const r = await fetch(Deno.env.get("SUPABASE_URL")! + "/rest/v1/rpc/spiel_support_vorbereiten", {
    method: "POST",
    headers: { apikey: dienst, Authorization: "Bearer " + dienst, "Content-Type": "application/json", "Content-Profile": "greentycoon" },
    body: JSON.stringify({ p_sitzung: text(d?.sitzung, 200) }),
  });
  if (!r.ok) { console.error("Datenbank", r.status); return antwort({ ok: false, fehler: "server" }); }
  const s = await r.json();
  if (!s.ok) return antwort({ ok: false, fehler: s.fehler });

  const m = await mail(key, {
    to: [AN],
    ...(s.email ? { reply_to: s.email } : {}),
    subject: "[Green Tycoon] " + (betreff || "Nachricht aus dem Spiel"),
    text: `Von: ${s.name} <${s.email || "keine E-Mail"}>\nSpieler-ID: ${s.id}\nZeitpunkt: ${new Date().toISOString()}\n${"-".repeat(40)}\n\n${nachricht}\n\n${"-".repeat(40)}\n${angaben}`,
  });
  if (!m.ok) {
    console.error("Resend", m.status, (await m.text()).replace(/[^\s"(]+@[^\s")]+/g, "***").slice(0, 200));
    return antwort({ ok: false, fehler: "versand" });
  }
  if (s.email) {
    const en = d?.sprache === "en";
    const b = await mail(key, {
      to: [s.email],
      subject: en ? "Green Tycoon: we have received your message" : "Green Tycoon: deine Nachricht ist angekommen",
      text: en ? `Hello ${s.name},\n\nthank you for your message. We have received it and will get back to you as soon as possible.`
        : `Hallo ${s.name},\n\ndanke für deine Nachricht. Wir haben sie erhalten und melden uns so bald wie möglich.`,
    });
    if (!b.ok) console.error("Bestaetigung", b.status);   // die Nachricht selbst ist angekommen
  }
  return antwort({ ok: true });
});
