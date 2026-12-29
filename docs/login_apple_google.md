# Anmelden mit Apple und Google einrichten

Im Spiel ist alles fertig. Die Knöpfe erscheinen von selbst, sobald unten alle Werte eingetragen sind. Bis dahin ändert sich für niemanden etwas.

**Wichtig:** Schlüssel und Geheimnisse trägst du nur selbst bei Supabase ein. Nie in den Chat kopieren und nie ins Projekt legen.

**Reihenfolge:** Zuerst Apple, dann Google. Apple verlangt, dass eine App mit Google-Anmeldung auch eine gleichwertige Anmeldung wie „Mit Apple anmelden“ anbietet.

Diese Adresse brauchst du zweimal, sie muss genau stimmen:

```
https://yahvzxcjthiayfemmrvd.supabase.co/functions/v1/anbieter-login/zurueck
```

## 1. Apple (developer.apple.com/account)

Alles liegt unter „Certificates, Identifiers & Profiles“.

1. **App vorbereiten:** Identifiers → `at.homearchive.greentycoon` öffnen → „Sign in with Apple“ anhaken (als „primary App ID“) → Save.
2. **Services ID anlegen:** Identifiers → + → „Services IDs“ → Continue.
   - Description: `Green Tycoon` (das sieht der Spieler)
   - Identifier: `at.homearchive.greentycoon.login`
   - Continue → Register
3. **Services ID einstellen:** die neue Services ID öffnen → „Sign in with Apple“ anhaken → Configure.
   - Primary App ID: die App `at.homearchive.greentycoon`
   - Domains and Subdomains: `yahvzxcjthiayfemmrvd.supabase.co`
   - Return URLs: die lange Adresse von oben
   - Done → Continue → Save
4. **Schlüssel anlegen:** Keys → + → Name `Green Tycoon Login` → „Sign in with Apple“ anhaken → Configure → die App wählen → Save → Continue → Register → **Download**. Die Datei (.p8) gibt es nur einmal, gut aufheben.
   - Die **Key ID** steht beim Schlüssel (10 Zeichen).
   - Die **Team ID** steht in deinem Entwickler-Konto bei „Membership details“ (10 Zeichen).
5. **E-Mails zustellen:** Services → „Sign in with Apple for Email Communication“ → Configure → + → `homearchive.at` eintragen, dazu die Subdomain, falls bei Resend eine eingestellt ist. Sonst kommen E-Mails (neues Passwort, Support) bei Spielern nicht an, die ihre Adresse bei Apple verbergen.

## 2. Google (console.cloud.google.com)

1. Neues Projekt anlegen, zum Beispiel `Green Tycoon`.
2. „Google Auth Platform“ öffnen → **Get started**: App-Name `Green Tycoon`, deine Support-Adresse, Audience **External**.
3. **Branding:** Startseite, Datenschutz und AGB eintragen. Google verlangt sie auf einer eigenen Domain, zum Beispiel homearchive.at. Bei Authorized domains `homearchive.at` und `yahvzxcjthiayfemmrvd.supabase.co` eintragen. **Kein Logo hochladen**, sonst verlangt Google eine Prüfung.
4. **Data Access:** nur `openid` und `.../auth/userinfo.email`.
5. **Clients** → Create client → **Web application** → Name `Green Tycoon`. Bei „Authorized redirect URIs“ die lange Adresse von oben → Create. Client ID und Client secret gleich notieren.
6. **Audience** → **Publish app**.

Ohne die Marken-Prüfung von Google steht im Fenster vielleicht die Supabase-Adresse statt „Green Tycoon“. Anmelden geht trotzdem. Die Prüfung kannst du später machen.

## 3. Bei Supabase eintragen

supabase.com → Projekt **Homearchive** → Edge Functions → Secrets:

| Name | Wert |
|---|---|
| `GT_APPLE_ID` | `at.homearchive.greentycoon.login` (die Services ID) |
| `GT_APPLE_TEAM` | Team ID |
| `GT_APPLE_KEY_ID` | Key ID |
| `GT_APPLE_KEY` | ganzer Inhalt der .p8-Datei (mit einem Texteditor öffnen) |
| `GT_GOOGLE_ID` | Client ID, endet auf `.apps.googleusercontent.com` |
| `GT_GOOGLE_GEHEIM` | Client secret |

## 4. Ausprobieren

1. https://sie2111.github.io/green-tycon/ neu laden: Die beiden Knöpfe sind da.
2. Dein bestehendes Konto: wie immer mit Passwort anmelden → Einstellungen → „🔑 Anmelden“ → „Mit Apple verknüpfen“ oder „Mit Google verknüpfen“. Dein Spielstand bleibt.
3. Am iPhone brauchst du dafür Build 80 oder neuer.

Klappt etwas nicht, sag mir, was auf dem Bildschirm steht. Die häufigste Ursache ist eine nicht ganz gleiche Rückweg-Adresse („redirect_uri_mismatch“ bei Google, „invalid_request“ oder „invalid_client“ bei Apple).

Quellen: [Apple: Sign in with Apple fürs Web](https://developer.apple.com/help/account/capabilities/configure-sign-in-with-apple-for-the-web/), [Apple: Schlüssel](https://developer.apple.com/help/account/keys/create-a-private-key/), [Apple: E-Mail-Weiterleitung](https://developer.apple.com/help/account/capabilities/configure-private-email-relay-service/), [Apple: Regel 4.8](https://developer.apple.com/app-store/review/guidelines/), [Google: Einstieg](https://support.google.com/cloud/answer/15544987), [Google: Branding](https://support.google.com/cloud/answer/15549049), [Google: Audience](https://support.google.com/cloud/answer/15549945), [Google: Anmeldung über den Server](https://developers.google.com/identity/protocols/oauth2/web-server). Die Stelle für die Team ID und die Knopf-Namen beim Apple-Schlüssel sind aus Erfahrung, nicht nachgelesen.
