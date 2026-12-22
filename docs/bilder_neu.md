# Neue Bilder für Gemini (Stand 22.12.2026)

Jeden Block in Gemini kopieren. Das fertige Bild in den genannten Ordner legen und Claude Bescheid sagen.


Brücke und Bahnschranke kurz mit Steckbrief: docs/bruecke_schranke.md.
Heute zeichnet der Code alle vier selbst (einfache Formen). Mit diesen Bildern sehen sie echter aus.
Freigestellt (transparenter Hintergrund) speichern; danach baut Claude sie ein.

### 1. Brücke der 1990er `bruecke_1990` → `assets/landschaft/bruecke_1990.png`
Ein Stück, das sich wiederholt (eine Kachel lang), schräg wie die Karte (isometrisch, 2:1).
```
Isometric 2:1 game tile, cartoon style, bright and friendly, for a city builder game for kids.
One straight segment of a modern concrete road bridge from the 1990s over a river, seen from
the same isometric angle as the map, running from the lower left to the upper right.
Light grey concrete deck with dark asphalt, a white dashed middle line, a narrow red bike lane
and a footpath on one side, simple blue painted steel railings on both sides, one slim concrete
pillar under the middle standing in a little bit of blue water. The segment must tile seamlessly
at both ends (the ends are cut straight). No cars, no people, no text.
Transparent background, PNG, 512x512.
```

### 2. Bahnschranke `schranke_auf`, `schranke_zu` → `assets/verkehr/schranke_auf.png`, `schranke_zu.png`
Zwei Bilder im selben Stil und Format: einmal offen, einmal geschlossen.
```
Cartoon game sprite, bright and friendly, isometric view (2:1), for a city builder game for kids.
A German railway level crossing barrier (Bahnschranke): a short grey post with a small box,
a long red-and-white striped barrier arm, a red flashing light on a white sign with a black
border and a white St. Andrew's cross (Andreaskreuz) next to it.
Picture A: barrier arm OPEN, pointing straight up, light off.
Picture B: barrier arm CLOSED, lying horizontally to the left, red light glowing.
Both pictures same size and same post position. No train, no road, no text.
Transparent background, PNG, 256x256 each.
```

### 3. Holzfäller `holzfaeller` → Bogen `assets/bogen_roh/bogen_M11.png`, dann `python tools/verkehr_schneiden.py`
Sechs Bilder in einer Reihe, gleich groß, Füße auf gleicher Höhe.
```
Sprite sheet, cartoon style, bright and friendly, for a city builder game for kids, isometric
view from the front-left. One forest worker (lumberjack) from Germany in the 1980s: red-black
checked shirt, green work trousers, orange safety helmet with a face visor, work gloves, brown
boots, an axe. Six poses in one row, same size, feet on the same line:
1-2: walking with the axe over the shoulder (two steps),
3-4: swinging the axe at a tree (axe up, axe down), tree not shown,
5-6: walking and carrying a short log on the shoulder (two steps).
No text. Plain white background with clear gaps between the poses, PNG, 1536x256.
```

### 4. Riesenrad-Gondel `gondel` → `assets/kirmes/gondel_1.png` bis `gondel_4.png`
Vier Gondeln in verschiedenen Farben, sie hängen immer senkrecht.
```
Cartoon game sprite sheet, bright and friendly, for a city builder game for kids.
Four Ferris wheel gondolas in a row, seen from the front, same size: a round-cornered cabin with
a small curved roof, a short hanging bar with a ring on top, big windows, two happy little
passengers waving inside. Colours: 1 red, 2 yellow, 3 blue, 4 green, each with white trim.
No wheel, no text. Plain white background with clear gaps, PNG, 1024x256.
```
