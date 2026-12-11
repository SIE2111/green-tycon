# Green Tycoon – Projektkontext für Claude Code

Sprache: Kommunikation, UI-Texte und Kommentare auf Deutsch.

## Spielidee
Öko-Wirtschaftssimulation für Kinder ab 12. Spieler = junger Student, später Bürgermeister von Smogville (fiktiv, 5.000 Einwohner, ab 1980 bis Gegenwart). Ziel: die verschmutzte Industriestadt in eine grüne Öko-Metropole verwandeln.
- Spielfigur: der Student heißt fest "Max" (kein Namenseingabefeld nötig). K.I. spricht ihn mit "Max" an.
- Begleiter: Retro-Roboter "K.I." (KI-Dialoge)
- Gegenspieler: Kohlebaron Viktor Brachvogel ("Tycoon") und korrupter Bürgermeister Thomas Lindner
- Stil: Cartoon, kindgerecht, hell. Smogville anfangs grau/verraucht, später grün.

- Quelle der Geschichte: Projekt-Dokument green_tycoon_masterhandbuch.md (Max Student 1980, 2020 Bürgermeister mit 60, 2034 Fusionsdurchbruch mit Dr. Anna Weber, Ziel 2040 CO2 = 0, "Greenest City of the Century"). Startkapital im Spiel 15.000 € (Handbuch nennt 1.000 €, aber Grundstücke kosten 3.000–12.000 €).

## Technik
- Godot 4 (GDScript), Versionierung in GitHub: https://github.com/SIE2111/green-tycon (Branch main)
- Manager-Autoloads liegen in scripts/managers/ (nicht in docs/)
- Backend: Supabase-Projekt "green-tycoon" (ID zxvhlughktfdepnmrirj, eu-central-1, Free-Tier)
- Tabellen (alle mit RLS): profiles, player_inventory, player_properties, game_logs; Auto-Profil-Trigger bei Registrierung
- Edge Function `ki-dialogue` (GPT-4o-mini, verify_jwt=true). Der OPENAI_API_KEY liegt als Supabase-Secret, NIE im Client oder Repo.
- Im Client nur den Publishable Key (sb_publishable_...) verwenden. Nie service_role-Key oder DB-Passwort.

## Architektur-Regeln
- KEIN Grid-/TileMap-System, keine Isometrie, keine Leitungs-Layer. Gebäude werden per Mausklick platziert (BuildingPlacer.gd). Grundstücke = einfache Dictionary-Liste (plot_old_quarry, plot_coal_yard, plot_empty_field).
- Spiellogik in 12 Manager-Skripten als Autoloads.
- Kindgerecht halten: einfach, keine komplexen Systeme.

## Stand
Fertig: Phase 2 (Login/Auth), Phase 3 (Manager, BuildingPlacer, Dashboard, KIDialogPanel), Phase 4 (KIManager mit Edge Function).
Vorbereitet, Umsetzungsstand im Repo prüfen: Phase 5 (MainMap), 5b (Platzhalter-Wahrzeichen), 5c (Smogville-Hintergrund mit klickbaren Gebäuden: Dom, Rathaus, Brunnen, alte Fabrik, Kohlekraftwerk, Fluss, Altstadt, Universität).
Offen: Phase 5d (scrollbare Weltkarte, ca. 20-fach; Berge/Bergbau oben rechts, Felder/Wald links, Dörfer unten, Fluss diagonal, Stadt in der Mitte). Wartet auf Kenney.nl-Assets (Nature Kit, Tiny Town, beide CC0).

## Offene manuelle Punkte (nicht per Tool machbar)
- Supabase Dashboard: Authentication → Providers → Email → "Confirm email" ausschalten
- Supabase Dashboard: Edge Functions → Secrets → OPENAI_API_KEY gesetzt?

## Arbeitsweise
- Specs liegen in docs/ (phase*.md). Auftrag kommt als kurzer Satz: "Setze docs/<datei>.md um".
- Vor Beginn immer erst den Ist-Zustand des Repos prüfen (git log, Szenen, Skripte), nichts doppelt bauen.
- Nach jeder Phase committen und pushen.
