# Bilder für die Karten-Spiele (ein Bild, 20 Dinge)

Für „Schafe am Deich“, „Pferdekoppel“, „Hühner im Obstgarten“, „Bienenweide“, „Krötenzaun“ und den Lieblingsplatz.
Das Bild nach `assets/bogen_roh/bogen_S1.png` legen, dann `python tools/weide_schneiden.py` (Ziel `assets/spiele/<id>.png`).
Bis dahin zeichnet der Code einfache Formen. Die Bilder mit `_hinten` machen aus zwei Drehungen vier.

Prompt für Gemini:

> Ein Bild mit 20 einzelnen Dingen für ein Kinderspiel, im Stil einer gezeichneten isometrischen Aufbau-Simulation
> (Cartoon, hell, freundlich, weiche Schatten, Blick schräg von oben im Winkel 2:1). Raster mit 5 Spalten und 4 Reihen,
> jedes Ding mittig in seinem Feld, nichts berührt sich, kein Boden, keine Schrift. Hintergrund einfarbig kräftiges Pink
> (#FF00FF). Reihe 1: braune Erdkröte; blauer Sammeleimer; kleiner Hühnerstall aus Holz mit rotem Dach und Klappe nach
> vorne links; derselbe Stall um 90 Grad gedreht, von hinten; offener Pferde-Unterstand aus Holz. Reihe 2: derselbe
> Unterstand von hinten; rundes Sandbad für Hühner; flacher Wassernapf; Fuchs, der lauert; Bienenstock (bunte Beute).
> Reihe 3: Jakobskreuzkraut (hoher Stängel, viele kleine gelbe Blüten); Herbstzeitlose (lila Kelche ohne Blätter);
> Löwenzahn; blühende Salweide mit gelben Kätzchen; Apfelbaum. Reihe 4: Klee-Polster mit weißen Blüten; Lavendel;
> Fetthenne mit rosa Blüten; Efeu, der an einem Holzpfahl rankt; rote Geranie.

Dazu für den Lieblingsplatz (Rückansichten, gleicher Stil, Bogen S2, 1 Reihe, 2 Spalten):

> Zwei Dinge auf kräftig pinkem Hintergrund (#FF00FF), gleicher Stil: eine grüne Parkbank von hinten gesehen, um 90 Grad
> gedreht; ein runder Gartentisch mit rot-weißem Sonnenschirm, der Stuhl steht hinten links.

| Nr | id | Nr | id |
|---|---|---|---|
| 1 | kroete | 11 | jakobskreuzkraut |
| 2 | eimer | 12 | herbstzeitlose |
| 3 | stall | 13 | loewenzahn |
| 4 | stall_hinten | 14 | salweide |
| 5 | unterstand | 15 | apfelbaum |
| 6 | unterstand_hinten | 16 | klee |
| 7 | sandbad | 17 | lavendel |
| 8 | napf | 18 | fetthenne |
| 9 | fuchs | 19 | efeu |
| 10 | bienenstock | 20 | geranie |

Bogen S2: 1 bank_hinten, 2 gartentisch_hinten.

Für die Schatzsuche (gleicher Stil, Bogen S4, 1 Reihe, 2 Spalten, Datei `assets/bogen_roh/bogen_S4.png`):

> Zwei einzelne Dinge für ein Kinderspiel, im Stil einer gezeichneten isometrischen Aufbau-Simulation (Cartoon, hell,
> freundlich, Blick schräg von oben im Winkel 2:1), nebeneinander, nichts berührt sich, kein Boden, keine Schrift.
> Hintergrund einfarbig kräftiges Pink (#FF00FF). Links: eine offene alte Holztruhe mit Messingbeschlägen, noch etwas
> Erde daran, darin bunte Samentütchen mit gemaltem Gemüse. Rechts: ein kleines frisch gegrabenes Loch mit einem Häufchen
> dunkler Erde und einem Spaten daneben.

Bogen S4: 1 truhe, 2 loch.
