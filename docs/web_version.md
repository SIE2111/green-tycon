# Web-Version

Stand 18.12.2026. Godot 4.7.2, Export-Vorgabe „Web“ (export_presets.cfg), ohne Threads, damit keine besonderen Server-Einstellungen nötig sind.

## Bauen und ansehen
- Export-Vorlagen einmal installieren (Godot: Editor → Export-Vorlagen verwalten, oder `web_nothreads_release.zip` nach `%APPDATA%\Godot\export_templates\4.7.2.stable`).
- Bauen: `Godot --headless --path . --export-release Web build/web/index.html`
- Ansehen: Vorschau „web“ (`.claude/launch.json`), Adresse http://localhost:8060/web/index.html. Nach jedem neuen Export in einen neuen Ordner exportieren oder den Browser-Cache leeren, sonst lädt der Browser die alte Spieldatei.
- Größe: ca. 157 MB Spieldaten (index.pck) und 38 MB Engine (index.wasm). Rohbilder sind ausgeschlossen (exclude_filter, .gdignore).

## GitHub Pages (seit 19.12.2026)
`.github/workflows/web.yml` baut nach jedem Push auf main und veröffentlicht unter https://sie2111.github.io/green-tycon/.
Einmalig im Browser einstellen: Repository öffentlich (im kostenlosen Tarif nötig) und unter Settings → Pages → Source „GitHub Actions“.

## Emojis
Browser haben keine System-Emojis. `scripts/Schriften.gd` (Autoload) hängt `assets/fonts/NotoColorEmoji-Auswahl.ttf` als Ersatzschrift an. Die Schrift enthält nur die im Spiel vorkommenden Emojis (ca. 2,4 MB). Kommen neue Emojis dazu: `python tools/emoji_schrift.py <NotoColorEmoji-Regular.ttf>` (siehe dort). Noto Color Emoji steht unter der SIL Open Font License.

## Speichern
Spielstand und Einstellungen liegen im Browser (IndexedDB), also nur auf diesem Gerät und in diesem Browser. `BuildingMap._save_game` speichert alle 5 Sekunden und beim Verlassen des Tabs. Offen: Spielstand zusätzlich in Supabase, damit er auf andere Geräte mitgeht.

## Vor der Veröffentlichung noch offen
- Cloud-Spielstand, Gast-Modus ohne E-Mail (Kinder, Datenschutz), `TEST_BONUS` in BuildingMap.gd auf 0
- Schrift auf dem Handy zu klein, Ladezeit beim ersten Start
- Datenschutzerklärung und Impressum, Mengenbegrenzung der K.I.-Antworten
