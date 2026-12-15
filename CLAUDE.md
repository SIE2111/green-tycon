# Green Tycoon – Projektkontext für Claude Code

Sprache: Kommunikation, UI-Texte und Kommentare auf Deutsch.

## Spielidee
Öko-Wirtschaftssimulation für Kinder ab 12. Spieler = junger Student, später Bürgermeister von Smogville (fiktiv, 5.000 Einwohner, ab 1980 bis Gegenwart). Ziel: die verschmutzte Industriestadt in eine grüne Öko-Metropole verwandeln.
- Spielfigur: der Student heißt fest "Max" (kein Namenseingabefeld nötig). K.I. spricht ihn mit "Max" an.
- Begleiter: Retro-Roboter "K.I." (KI-Dialoge)
- Gegenspieler: Kohlebaron Viktor Brachvogel ("Tycoon") und korrupter Bürgermeister Thomas Lindner
- Stil: Cartoon, kindgerecht, hell. Smogville anfangs grau/verraucht, später grün.

- Quelle der Geschichte: Projekt-Dokument green_tycoon_masterhandbuch.md (Max Student 1980, 2020 Bürgermeister mit 60, 2034 Fusionsdurchbruch mit Dr. Anna Weber, Ziel 2040 CO2 = 0, "Greenest City of the Century"). Startkapital im Spiel 5.000 € (mit Lohn 800 €/Monat und Lebenshaltung 700 €/Monat) (Handbuch nennt 1.000 €, aber Grundstücke kosten 3.000–12.000 €).

## Technik
- Godot 4 (GDScript), Versionierung in GitHub: https://github.com/SIE2111/green-tycon (Branch main)
- Manager-Autoloads liegen in scripts/managers/ (nicht in docs/)
- Backend: Supabase-Projekt "green-tycoon" (ID zxvhlughktfdepnmrirj, eu-central-1, Free-Tier)
- Tabellen (alle mit RLS): profiles, player_inventory, player_properties, game_logs; Auto-Profil-Trigger bei Registrierung
- Edge Function `ki-dialogue` (GPT-4o-mini, verify_jwt=true). Der OPENAI_API_KEY liegt als Supabase-Secret, NIE im Client oder Repo.
- Im Client nur den Publishable Key (sb_publishable_...) verwenden. Nie service_role-Key oder DB-Passwort.

## Architektur-Regeln
- Gebäude-Stil (Entscheidung 11.12.2026): isometrische, gezeichnete Gebäudebilder auf Kachel-Grundstücken (2x2 bis 6x6), je 4 Ausbaustufen (`assets/gebaeude/<id>_<stufe>.png`). Bilder erzeugt der Nutzer mit Gemini nach `docs/gebaeude_prompts.md`; Rohbilder in `assets/gebaeude_roh/`, freistellen mit `python tools/gebaeude_freistellen.py`. Vorbild: `scenes/GebaeudeTest.tscn`.
- Straßen, Wasser, Felder: Form zeichnet der Code (verbinden sich automatisch, Brücke über Wasser), Gemini liefert nur Texturen von oben (`assets/boden/<art>.png`). Landschaftsobjekte (Bäume, Wald, Berge …) sind freigestellte Bilder in `assets/landschaft/`, wie Gebäude, aber ohne Stufen.
- Trotzdem einfach halten: KEIN TileMap-Node, keine Leitungs-Layer, kein freies Raster-Bausystem. Der Boden wird nur gezeichnet; Bauplätze sind eine feste Dictionary-Liste (Kachel-Position, Größe, Stufe). Gebäude werden per Mausklick gewählt/gebaut (BuildingPlacer.gd).
- Spiellogik in 12 Manager-Skripten als Autoloads.
- Kindgerecht halten: einfach, keine komplexen Systeme.

## Stand
Fertig: Phase 2 (Login/Auth), Phase 3 (Manager, BuildingPlacer, Dashboard, KIDialogPanel), Phase 4 (KIManager mit Edge Function).
Vorbereitet, Umsetzungsstand im Repo prüfen: Phase 5 (MainMap), 5b (Platzhalter-Wahrzeichen), 5c (Smogville-Hintergrund mit klickbaren Gebäuden: Dom, Rathaus, Brunnen, alte Fabrik, Kohlekraftwerk, Fluss, Altstadt, Universität).
Umbau Kachel-Stil (11.12.2026): Die Spielkarte (BuildingMap.gd, Szene MainMap) nutzt jetzt TileWorld.gd statt des gemalten Bildes smogville_1980.jpg. objs haben "kachel" + "groesse"; "rect" wird daraus berechnet. "Erweitern" heißt "Modernisieren" (MAX_LEVEL 4), Pro Gebäude nur 1 Bild (<id>_1); Stufen 2-4 erzeugt TileWorld per Code (Farb-Shader, weniger Rauch, Bäume/Solar/Hecke). Nur Altindustrie hat zusätzlich <id>_4 (sauber umgebaut). Eigene Stufenbilder haben Vorrang. Gebäude ohne Bild = Platzhalter-Klotz. Fehlende Bilder: siehe docs/gebaeude_prompts.md. Planungsmodus (Knopf "Karte planen"): Straßen/Wasser/Acker/Sand per Maus malen, gespeichert in user://karte.save. Luftverschmutzung: TileWorld.setze_luft(CO2/500) macht Bäume grau, legt Dunst und gelblichen Schleier über die Karte. Boden-Texturen in assets/boden (strasse, gras, wasser, sand, feld fertig; Wasser fliesst per Shader).
Gebäude haben feste Größen (BAU_GROESSE, sonst 2x2); auf größeren Grundstücken wird der Rest ein eigener Bauplatz (_teile_grundstueck). Leere Plätze dürfen rechteckig sein (groesse x tiefe). 1 Spieljahr = 6 Minuten (YEAR_SECONDS). Zeit läuft ohne Arbeit mit 1/10 (LEERLAUF). Karte 56x56 Kacheln (TileWorld N + 2*RAND): Stadt von 1980 in der Mitte (im_kern), rundherum Umland mit Ringstraße. Jedes Gebäude braucht eine Anbindung ans Wegenetz der Stadt: bis 4 Kacheln (ZUFAHRT_MAX) baut sich der Weg selbst, sonst Warnzeichen, Hinweis und Max kommt nicht hinein (TileWorld.ohne_weg, _angebunden). Planen-Menü öffnet nur der Knopf "Karte planen". Zum Start liegen gut 20 Grundstücke zum Kaufen an den Straßen (_startplots_anlegen). Shop: Artikel je Jahrzehnt in scripts/ShopArtikel.gd, Liste in docs/shop_artikel.md. Erfindungen je Jahrzehnt mit Umwelt-Nutzen in scripts/ErfindungsKatalog.gd, Liste in docs/erfindungen.md. Der Reiter "Shop" öffnet direkt den Laden. Der erste Reiter "Übersicht" zeigt Max' Projekte (scripts/Projekte.gd, auch die Monatsrechnung: Gewinn oder Verlust im Monat, Wert, CO2, Zufriedenheit); die Zeitkarte gibt es nicht mehr. Leiste unten: obere Zeile nur Kennzahlen (KENNZAHLEN), Knöpfe nur in der unteren. Kaufen gehört zum Bauen-Fenster (Filter "Kaufen"). Wischen mit dem Finger in allen ScrollContainern: Autoload scripts/Wischen.gd. K.I. sitzt rechts oben neben der Uhr (assets/ki_roboter.png, mit Nachricht ki_roboter_neu.png, beim Überlegen _denkt, beim Jubeln _freut) und wackelt dann. Max' Studentenbude ist von der Stadt gemietet (MIETE_MONAT). Wohnblöcke bringen Miete je Bewohner (_miete_kopf). Die Reiter "Bauen" und "Erfinden" öffnen das Fenster nach Jahrzehnten (_katalog_auf). Bauwerke: Umwelt-Nutzen und Filter-Art in scripts/BauKatalog.gd, Metadaten in docs/bauwerke.md und .csv (erzeugt mit `python tools/bauwerke_liste.py`). Wohnhäuser bringen Einwohner (WOHNPLAETZE). Eigene leere Grundstücke nebeneinander zählen zusammen (_zusammen_platz, _zusammenlegen); ein zu kleines eigenes wird beim Bauen vergrößert. Ab 1990 (GRUND_WAHL_AB) kauft man neue Grundstücke nach Größe und klickt die Stelle selbst auf der Karte an (_grund_waehlen). Max betritt nur Gebäude, in denen er etwas entscheidet (zarter goldener Umriss auf der Karte, _raum_key, TileWorld.setze_rand); alle anderen laufen allein. Fabriken brauchen Material aus anderen Werken (scripts/Material.gd: Einmalkauf, Liefervertrag, grüne Quelle halb so teuer und ohne CO2; ohne Material Stillstand). Freizeit-Gebäude (Kategorie "freizeit", Punkte in BauKatalog.FREUDE) heben die Zufriedenheit um höchstens 30, je größer die Stadt, desto mehr braucht sie davon (_freizeit). Noch fehlende Bilder mit Kopier-Knopf: docs/gemini_offen.html (`python tools/gemini_offen.py`), Steckbrief von K.I.: docs/ki_roboter.md. Artikel-Bilder für Shop und Labor: assets/items/<id>.png (ohne Bild = Emoji), Prompts in docs/artikelbogen.md (`python tools/artikelbogen.py`); fertige Bögen nach assets/bogen_roh/bogen_A<nr>.*, dann `python tools/artikel_schneiden.py`. Bilder-Arbeitsliste: docs/bauplan.html (`python tools/bauplan_seite.py`). Fehlende Gebäudebilder kommen als Sammelbilder: Prompts in docs/bilderbogen.md, Bild nach assets/bogen_roh/bogen_<nr>.png, dann `python tools/bogen_schneiden.py` und `python tools/gebaeude_freistellen.py`; Zuordnung in tools/bilderbogen.json (Nummern nicht mehr ändern), Prompt-Texte neu erzeugen mit `python tools/bilderbogen_text.py`.
Offen (durch den Umbau weitgehend ersetzt): Phase 5d (scrollbare Weltkarte, ca. 20-fach; Berge/Bergbau oben rechts, Felder/Wald links, Dörfer unten, Fluss diagonal, Stadt in der Mitte). Wartet auf Kenney.nl-Assets (Nature Kit, Tiny Town, beide CC0).

## Offene manuelle Punkte (nicht per Tool machbar)
- Supabase Dashboard: Authentication → Providers → Email → "Confirm email" ausschalten
- Supabase Dashboard: Edge Functions → Secrets → OPENAI_API_KEY gesetzt?

## Arbeitsweise
- Specs liegen in docs/ (phase*.md). Auftrag kommt als kurzer Satz: "Setze docs/<datei>.md um".
- Vor Beginn immer erst den Ist-Zustand des Repos prüfen (git log, Szenen, Skripte), nichts doppelt bauen.
- Nach jeder Phase committen und pushen.
