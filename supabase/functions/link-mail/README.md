// Green Tycoon: schickt den Spiel-Link an die E-Mail-Adresse des angemeldeten Kontos (Resend).
// Prueft die Sitzung selbst (spiel_mail_vorbereiten, hoechstens 3 Mails am Tag). Der Schluessel RESEND_API_KEY liegt nur hier als Secret.
// Absender: spiel@homearchive.at (Domain bei Resend geprueft). Siehe supabase/anmeldung.sql, Funktion spiel_mail_vorbereiten.
// Deployt mit verify_jwt=false (Sitzung wird in der Datenbank geprueft). Quelltext hier nur zur Dokumentation.

Der deployte Quelltext steht in Supabase (Edge Function link-mail, Version 1).
