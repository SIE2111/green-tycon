# Phase 6 – Rauch aus den Schornsteinen (Green Tycoon)

Ziel: Die Karte soll lebendiger wirken. Aus der Alten Fabrik und dem Kohlekraftwerk steigt Rauch auf. Je sauberer die Stadt wird, desto weniger Rauch.

WICHTIG: Erst den Ist-Zustand prüfen, nichts doppelt bauen. Kindgerecht und einfach halten. Kein Grid-System.

## 1. Ist-Zustand prüfen
- Welche Szene wird beim Start angezeigt (zuletzt lief `MainMenu.tscn`)? Dort sitzen die Gebäude (Alte Fabrik, Kohlekraftwerk, Universität, Altstadt, Büro des Tycoons) bisher als farbige Rechtecke mit Text.
- Wie wird der Schadstoff-Wert geführt (im Spiel oben links steht "CO2: 500.0 t")? Welcher Manager hält diesen Wert? Nur lesen, nicht umbauen.

## 2. Rauch-Szene
- Neue wiederverwendbare Szene `scenes/Smoke.tscn` mit `CPUParticles2D` (kein GPU-Partikelsystem, damit es auch im Web-Export läuft).
- Weiche graue Rauchwolken, die nach oben steigen, sich leicht seitlich bewegen, größer und durchsichtiger werden und dann verschwinden.
- Kein Bild nötig: Textur per Code als weicher Kreis (GradientTexture2D) erzeugen.
- Exportierte Variable `intensity` (0.0 bis 1.0), die Menge und Deckkraft steuert.

## 3. Einbau
- Je eine Smoke-Instanz an Alte Fabrik und Kohlekraftwerk, oberhalb des Gebäudes.
- Die Position über einen eigenen Knoten `ChimneyPoint` (Marker2D) einstellbar machen, damit sie später zum echten Bild passt.

## 4. Kopplung an den Schadstoff
- `intensity` aus dem aktuellen CO2-Wert ableiten: Startwert 500 t entspricht 1.0, bei 0 t gibt es keinen Rauch.
- Aktualisierung nur bei Änderung des Werts (Signal nutzen, falls vorhanden), nicht jedes Frame.

## 5. Test
- Spiel starten: Rauch steigt aus Fabrik und Kraftwerk auf, keine Fehler in der Konsole.
- Zum Test den CO2-Wert kurz auf 0 setzen: Rauch verschwindet.

## 6. Abschluss
- Committen und pushen. Kurz erklären, was geändert wurde (auf Deutsch, einfache Worte).
