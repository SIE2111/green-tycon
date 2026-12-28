// Green Tycoon: Passwort vergessen. Schickt einen Code (30 Minuten gueltig) an die E-Mail des Kontos (Resend).
// Ohne Anmeldung erreichbar, deshalb: hoechstens 3 Mails je Konto und Tag (spiel_passwort_vorbereiten),
// und die Antwort verraet nie, ob es das Konto gibt. RESEND_API_KEY liegt nur hier als Secret.
const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const antwort = (d: unknown) => new Response(JSON.stringify(d), { headers: { ...CORS, "Content-Type": "application/json" } });
const sicher = (t: string) => t.replace(/[&<>"]/g, (z) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[z]!));

// warum Resend ablehnt, ohne E-Mail-Adressen
const grund = async (r: Response) => (await r.text()).replace(/[^\s"(]+@[^\s")]+/g, "***").slice(0, 200);

async function schicke(wer: string, key: string) {
  const dienst = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const r = await fetch(Deno.env.get("SUPABASE_URL")! + "/rest/v1/rpc/spiel_passwort_vorbereiten", {
    method: "POST",
    headers: { apikey: dienst, Authorization: "Bearer " + dienst, "Content-Type": "application/json", "Content-Profile": "greentycoon" },
    body: JSON.stringify({ p_wer: wer }),
  });
  if (!r.ok) { console.error("Datenbank", r.status); return; }
  const d = await r.json();
  if (!d.ok) return;
  const m = await fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: { Authorization: "Bearer " + key, "Content-Type": "application/json" },
    body: JSON.stringify({
      from: "Green Tycoon <spiel@homearchive.at>",
      to: [d.email],
      subject: "Green Tycoon: dein Code für ein neues Passwort",
      text: `Hallo ${d.name}!\n\nDein Code: ${d.code}\n\nGib ihn im Spiel ein und wähle ein neues Passwort. Der Code gilt 30 Minuten.\n\nWarst du das nicht? Dann lösche diese Mail einfach, dein Passwort bleibt gleich.`,
      html: `<p>Hallo ${sicher(d.name)}!</p><p>Dein Code:</p><p style="font-size:28px;font-weight:bold;letter-spacing:4px">${d.code}</p><p>Gib ihn im Spiel ein und wähle ein neues Passwort. Der Code gilt 30 Minuten.</p><p>Warst du das nicht? Dann lösche diese Mail einfach, dein Passwort bleibt gleich.</p>`,
    }),
  });
  if (!m.ok) console.error("Resend", m.status, await grund(m));
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });
  if (req.method !== "POST") return antwort({ ok: false, fehler: "server" });
  const key = Deno.env.get("RESEND_API_KEY")?.trim();   // beim Einfuegen rutscht leicht ein Leerzeichen mit
  if (!key) return antwort({ ok: false, fehler: "mail_aus" });
  let wer = "";
  try { wer = String((await req.json()).wer ?? "").trim().slice(0, 120); } catch { /* leer */ }
  if (!wer) return antwort({ ok: false, fehler: "server" });
  // im Hintergrund: die Antwort kommt gleich schnell, egal ob es das Konto gibt
  // @ts-ignore EdgeRuntime gibt es nur in Supabase
  EdgeRuntime.waitUntil(schicke(wer, key).catch((e) => console.error(String(e))));
  return antwort({ ok: true });
});
