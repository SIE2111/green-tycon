# Menschen auf der Bank (Bogen M11)

Spaziergänger setzen sich auf eine Bank und gehen nach einer Weile weiter. Es sind dieselben Personen wie auf der Straße, nur sitzend. **Die Bank nicht mitzeichnen**, die steht schon im Spiel.

Beim Erzeugen als Vorlage hochladen: das Bild der Bank `assets/landschaft/bank.png` (wegen Blickrichtung und Sitzhöhe).

Fertiges Bild nach `assets/bogen_roh/bogen_M11.png` (oder .jpeg), dann `python tools/sitzende_schneiden.py`. Ziel: `assets/verkehr/<id>_sitzt.png`.

| Platz | Person | id | im Spiel |
|---|---|---|---|
| oben 1 | Arbeiter mit Jausenbrot | `mensch_arbeiter` | 1980 bis 2000 |
| oben 2 | Frau mit Einkaufstasche | `mensch_einkauf` | ab 1980 |
| oben 3 | Schulkind mit Apfel | `mensch_schulkind` | ab 1980 |
| oben 4 | Opa mit Stock | `mensch_opa` | ab 1980 |
| unten 1 | Mann im Anzug mit Zeitung | `mensch_buero` | ab 1980 |
| unten 2 | Studentin mit Buch | `mensch_studentin` | ab 1980 |
| unten 3 | Joggerin mit Trinkflasche | `mensch_jogger` | ab 2000 |
| unten 4 | Mann mit Stofftasche | `mensch_jute` | ab 2000 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: eight different people, each one SITTING.
Use the uploaded picture of the park bench only as a reference for the camera angle, the sitting direction, the seat height and the drawing style. DO NOT draw the bench. The people sit on nothing, the bench is added later.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like the bench in the uploaded picture.
Pose: every person sits upright and relaxed exactly as if on this bench, the back towards the upper left, the face, the knees and the feet pointing towards the lower right corner of the picture. Thighs horizontal, knees bent, lower legs hanging down, both feet visible at the same height. Everything the person holds rests on the lap or in the hands, nothing stands beside the person.
Slightly big head and simple strong colours, so that the figure stays readable at only 30 pixels height. Friendly and dignified. All adults are drawn equally big, the child a little smaller.
Top row, column 1: factory worker man, blue work overalls, dark flat cap, eating a sandwich
Top row, column 2: woman with short brown hair, red 1980s coat, dark skirt, paper shopping bag with a baguette on her lap
Top row, column 3: school child with brown hair, yellow rain jacket, blue trousers, colourful satchel on the back, holding an apple, feet not reaching the ground
Top row, column 4: elderly man with a brown hat, glasses, grey-brown tweed jacket, both hands on his walking stick
Bottom row, column 1: office man with short dark hair, grey suit, dark red tie, reading a newspaper without any readable text
Bottom row, column 2: young woman with curly brown hair and round glasses, blue denim jacket, beige skirt, reading an open book
Bottom row, column 3: sporty woman with a black ponytail, turquoise T-shirt, black leggings, holding a reusable water bottle
Bottom row, column 4: man with brown hair and a full beard, mustard yellow sweater, dark blue trousers, cloth bag with vegetables on his lap
Very important: no bench, no chair, no seat. Wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no grass, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```
