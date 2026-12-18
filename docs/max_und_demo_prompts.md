# Bilder für Max je Jahrzehnt und für die Demonstranten

Alle Prompts für Gemini. Zum Hochladen immer `assets/max.png` (Max als Student) dazunehmen, damit Gesicht und Zeichenstil gleich bleiben.

## Teil 1: Max wird je Jahrzehnt älter

| Jahrzehnt | Rolle | Alter | Standbild | Laufbilder (4 Schritte) |
|---|---|---|---|---|
| 1980er | Student | 20 | `assets/max.png` (gibt es) | `assets/max_lauf_1..4.png` (gibt es) |
| 1990er | Erfinder | 30 | `assets/max_erfinder.png` | `assets/max_erfinder_lauf_1..4.png` |
| 2000er | Unternehmer | 40 | `assets/max_unternehmer.png` (gibt es) | `assets/max_unternehmer_lauf_1..4.png` (gibt es) |
| 2010er | Direktor | 50 | `assets/max_direktor.png` | `assets/max_direktor_lauf_1..4.png` |
| 2020er | Bürgermeister | 60 | `assets/max_buergermeister.png` | `assets/max_buergermeister_lauf_1..4.png` |
| 2030er | Tycoon | 70 | `assets/max_tycoon.png` | `assets/max_tycoon_lauf_1..4.png` |

**Ablauf je Rolle:** Standbild als `assets/bogen_roh/max_<rolle>.png` und Laufbild als `assets/bogen_roh/max_<rolle>_lauf.jpeg` ablegen und mir Bescheid sagen. Ich stelle frei und schneide die vier Schritte (`python tools/laufbild_teilen.py assets/bogen_roh/max_<rolle>_lauf.jpeg max_<rolle>_lauf`). Fehlt ein Bild, zeigt das Spiel das der Rolle davor.

### Standbild Erfinder (1990er)
```
The same young man as in the uploaded picture, same face, same drawing style and same proportions, now about 30 years old and an inventor: a white lab coat open over a green shirt, rolled-up sleeves, safety goggles pushed up on his forehead, dark blue jeans, sturdy brown boots, a small screwdriver in one hand and a rolled-up blueprint under the other arm, curious friendly smile, one person, full body from head to feet, standing, same viewing direction as the uploaded picture, plain pure white background, no shadow, no text.
```

### Standbild Direktor (2010er)
```
The same man as in the uploaded picture, same face and drawing style, now about 50 years old, a few gray hairs at the temples and a few small smile lines, a company director of a green company: dark green suit jacket, white shirt, a subtle green tie, dark trousers, polished brown shoes, a tablet in one hand, calm self-assured smile, one person, full body from head to feet, standing, same viewing direction, plain pure white background, no shadow, no text.
```

### Standbild Bürgermeister (2020er)
```
The same man as in the uploaded picture, same face and drawing style, now about 60 years old with gray hair and a short gray beard, the mayor of a town: dignified dark green coat over a suit, white shirt, a golden mayor's chain around his neck, a rolled document in one hand, warm and wise smile, one person, full body from head to feet, standing, same viewing direction, plain pure white background, no shadow, no text.
```

### Standbild Tycoon (2030er)
```
The same man as in the uploaded picture, same face and drawing style, now about 70 years old with white hair, a well-kept white beard and a relaxed upright posture, a respected green tycoon: elegant dark green long jacket, a small green leaf pin on the lapel, light trousers, a wooden walking stick with a golden top, proud and kind smile, one person, full body from head to feet, standing, same viewing direction, plain pure white background, no shadow, no text.
```

### Laufbilder (für jede Rolle, ein Bild mit vier Schritten)
Mit dem neuen Standbild und `assets/max_lauf_1.png` hochladen. `<Rolle>` ersetzen durch Erfinder, Direktor, Bürgermeister oder Tycoon.
```
The <Rolle> from the first uploaded picture, four frames of a walk cycle side by side in one row, walking to the right like in the second uploaded picture: 1 left foot forward, 2 legs passing, 3 right foot forward, 4 legs passing. Exactly the same person, clothes, size and ground line in all four frames, full body, clearly separated by white space, plain pure white background, no shadow, no text, wide image.
```

## Teil 2: Demonstranten vor Brachvogels Fabrik (ab 2000)

Bürger ziehen mit Schildern vor die Fabrik. Gleicher Aufbau wie die Verkehrsbögen (`docs/verkehrsbogen.md`): vier Figuren, oben von vorn, unten dieselbe von hinten.

- **Vorlage zum Hochladen:** `assets/gebaeude/wuerstelbude_1.png` (Blickwinkel und Stil)
- **Bogen nach:** `assets/bogen_roh/bogen_M10.png`, dann sage ich Bescheid und schneide sie nach `assets/verkehr/demo_1..4_v.png` und `_h.png`.

### Bogen M10: Demonstranten
```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different people, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The people walk on the diagonal streets of the game.
Top row: the person walks towards the lower right corner of the picture: you see the front, one side, and the head from above.
Bottom row: the same person walks towards the upper right corner of the picture: you see the back, one side, and the head from above. Same design, same colours and same size as the drawing above it.
All people are about the same height, simple friendly cartoon proportions, calm peaceful protesters (no anger, no violence), each holding a hand-made sign above the head on a wooden stick. The signs only show simple pictures and big symbols, no readable words: a green leaf, a smiling sun, a clean blue sky with a cloud crossed out by a red ring, a gas mask with a red cross.
Column 1: a young woman with a green knitted hat and a leaf sign
Column 2: an old man with a flat cap and a sun sign
Column 3: a boy with a backpack and a clean-sky sign
Column 4: a mother with a baby in a carrier and a gas-mask sign
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```
