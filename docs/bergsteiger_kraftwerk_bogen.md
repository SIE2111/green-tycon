# Bilder für die Bergsteiger (M17) und das größere Wasserkraftwerk (SW4)

Beides läuft schon im Spiel: Die Bergsteiger sind bis dahin einfach gezeichnet, das Kraftwerk behält beim Ausbau sein jetziges Haus.

| Bogen | Was | Vorlage mitschicken | Speichern als |
|---|---|---|---|
| M17 | vier Bergsteiger, von hinten und von vorne | `assets/landschaft/gebirge.png` | `assets/bogen_roh/bogen_M17.png` (oder .jpg) |
| SW4 | Wasserkraftwerk nach Ausbau 1 und 2 | `assets/landschaft/kraftwerk_haus.png` | `assets/bogen_roh/bogen_SW4.png` |

Danach: `python tools/leute_schneiden.py` (M17) und `python tools/staumauer_schneiden.py` (SW4).

## Bogen M17: Bergsteigergruppe

| Spalte | oben, von hinten | unten, von vorne |
|---|---|---|
| 1 | `bergsteiger_1_h` | `bergsteiger_1_v` |
| 2 | `bergsteiger_2_h` | `bergsteiger_2_v` |
| 3 | `bergsteiger_3_h` | `bergsteiger_3_v` |
| 4 | `bergsteiger_4_h` | `bergsteiger_4_v` |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different mountaineers, each one twice, one above the other.
Use the uploaded picture of the mountain only as a reference for the camera angle, the drawing style and the colours. DO NOT draw any rock, snow, mountain or grass.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: from above at about 30 degrees.
All of them wear a climbing helmet, a climbing harness, a big hiking backpack and sturdy mountain boots, and hold one hiking pole in the right hand. Slightly big head and simple strong colours, so that each figure stays readable at only 40 pixels height. All eight figures have the same body size, always the full body from helmet to boots.
Top row: seen from BEHIND, walking uphill to the upper right, one foot in front, body leaning slightly forward, the backpack clearly visible.
Bottom row: the same four people seen from the FRONT, walking downhill to the lower left, one foot in front, faces visible and happy.
Column 1, the guide: a woman with a brown ponytail, red helmet, orange jacket, dark grey trousers, blue backpack with a coiled rope on top.
Column 2: a young man with dark skin, yellow helmet, turquoise jacket, brown trousers, green backpack.
Column 3: an older man with a grey beard, white helmet with a blue stripe, red jacket, dark blue trousers, brown backpack.
Column 4: a young woman with short black hair, green helmet, purple jacket, beige trousers, orange backpack.
Each person looks exactly the same in both pictures.
Very important: no rope between the people. Wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour, also not the poles.
Plain pure white background, no shadow, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen SW4: Wasserkraftwerk, Ausbau 1 und 2

```
Zeichne zwei einzelne Spielbilder nebeneinander, mit viel Abstand, sie berühren sich nicht. Beide zeigen dasselbe WASSERKRAFTWERK wie die Vorlage, nur größer ausgebaut. Zeichenstil, Blickwinkel (schräg von oben, isometrisch 2:1), Farben, Licht von links oben, Steinsockel, helle Wände, rotes Ziegeldach und grünes Holztor bleiben genau wie in der Vorlage. Die Giebelseite mit dem Tor zeigt nach LINKS UNTEN, die lange Seite mit den Rundbogenfenstern nach RECHTS UNTEN, das graugrüne Druckrohr kommt hinten rechts an das Haus.
Links, AUSBAU 1: dasselbe Haus. Neben dem Tor steht auf einem kleinen Betonsockel ein grauer Transformator mit Kühlrippen und drei weißen Isolatoren, davor ein niedriger Zaun. Am Dach sitzt ein kleiner Lüftungsaufsatz. Aus der Steinöffnung unten kommt mehr weißes Wasser.
Rechts, AUSBAU 2: das Haus ist nach rechts hinten um die Hälfte länger, mit fünf Rundbogenfenstern und zwei Lüftungsaufsätzen am Dach. Hinten rechts kommen ZWEI dicke graugrüne Druckrohre nebeneinander an. Unten an der langen Seite gibt es zwei Steinöffnungen mit kräftigem weißem Wasser. Neben dem Tor der Transformator mit Zaun wie links.
Beide Häuser im selben Maßstab: Tor und Fenster sind überall gleich groß.
NICHT zeichnen: Schlucht, Stausee, Menschen, Tiere, Strommasten, Text.
Hintergrund: eine einzige Farbe, reines Magenta (#FF00FF). Beide Bilder sind vollständig zu sehen, mit Rand. Querformat, so groß wie möglich.
```
