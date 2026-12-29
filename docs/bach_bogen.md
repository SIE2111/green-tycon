# Bilder für Bach, kleine Brücken, Berg mit Tunnel, Burg und Almhütten

Vier Bilder für Gemini. Der Bach und die Brücken sind schon im Spiel, der Code zeichnet sie. Mit den Bildern werden sie schöner.
Berg, Burg und Almhütten sind seit 29.12.2026 im Spiel (`python tools/berg_schneiden.py --haeuser`).
Bitte die Bilder hier schicken oder nach `assets/bogen_roh/` legen, mit dem Namen aus der Überschrift.

## Bogen B1: Bach und kleine Brücken (`bogen_B1`)

Bei Gemini `assets/landschaft/bruecke.png` mit hochladen, damit der Stil passt.

| Streifen von oben | id | im Spiel |
|---|---|---|
| 1 | `bachufer` | Erde und Kies am Rand des Bachs, von oben gesehen |
| 2 | `steg` | Holzbohlen vom Steg, von oben gesehen |
| 3 | `gelaender_stein` | Steinbrücke für die alte Straße, von der Seite |
| 4 | `gelaender_stahl` | Brücke für die neue Straße, von der Seite |
| 5 | `gelaender_holz` | Holzsteg für Wege und Radwege, von der Seite |

```
One image, 16:9 landscape, 1600 x 900, plain pure magenta background (#FF00FF), completely flat.
Use the uploaded picture as the reference for the drawing style.
Show FIVE separate horizontal strips, one below the other, each exactly 1300 pixels wide, all starting at the same left edge, with wide magenta gaps between them. Every strip is a perfectly straight rectangle without any perspective.
1. (150 pixels high) The bank of a small natural stream seen exactly from above: brown earth, fine gravel, small rounded grey stones, a little moss. Even all over, nothing that stands out, can be repeated left to right without a seam.
2. (150 pixels high) A wooden footbridge deck seen exactly from above: 14 weathered brown planks side by side, each plank runs from the top edge to the bottom edge, thin dark gaps, small nail heads.
3. (130 pixels high) A small old STONE road bridge seen exactly from the side: the upper 60 percent is a low wall of hewn grey-beige natural stones with a lighter cap stone on top, the lower 40 percent is the side of the bridge with ONE wide, flat arch opening in the middle. The opening itself is filled with the pure magenta background colour.
4. (130 pixels high) A small MODERN road bridge seen exactly from the side: the upper 60 percent is a simple light grey steel railing with thin vertical bars (between the bars pure magenta), the lower 40 percent is a slim light concrete slab with one wide rectangular opening below it, the opening is pure magenta.
5. (130 pixels high) A small WOODEN footbridge seen exactly from the side: the upper 60 percent is a railing of round brown wooden posts with two horizontal rails (between them pure magenta), the lower 40 percent is a thick wooden beam on two short posts, below the beam pure magenta.
Strips 3, 4 and 5 run through to their left and right ends, so that several pieces can stand next to each other.
Style: hand-drawn cartoon, thin dark ink outlines, soft watercolour shading, light from the upper left, clear shapes that are still readable when the picture is very small.
No water, no road, no people, no animals, no text, no letters, no numbers, no labels, no logo.
```

## Bogen B2: Großer Berg mit Tunnel (`bogen_B2`)

Ersetzt den jetzigen Berg, 18 x 18 Kacheln (jetzt 12 x 12).
Bei Gemini zwei Bilder mit hochladen: `assets/landschaft/berg.png` (Stil) und `docs/berg_skizze.png` (wo was hinkommt).

Der Berg selbst ist leer, alles andere sind eigene Gebäude oder bewegt sich im Spiel:

- Burg, Almhütten, Windräder, Messstation und Sender: eigene Gebäude auf den freien Plätzen
- Zaun und Kühe: haben wir schon vom Weide-Spiel, die Kühe gehen herum
- Wasserfall und Bach: im Bild ist nur die trockene Rinne, das fließende Wasser macht das Spiel
- Weg hinauf zur Burg: ist im Bild, darauf gehen im Spiel Leute

```
One single large mountain for an isometric city building game, square image, 2048 x 2048, plain pure white background.
Two pictures are uploaded: the painted mountain is the reference for the drawing style, the simple coloured sketch shows only WHERE things are. Follow the positions of the sketch, but do not copy its flat colours, lines or words.
Isometric view from above at 30 degrees, 2:1 diamond footprint, the whole mountain fits completely into the picture with a white margin all around.
The mountain: three rocky grey peaks of different height at the back, a little snow on the highest one, steep rock faces, scree at the foot, dark spruce trees in small groups on the lower slopes.
ROAD TUNNEL: at the foot of the front RIGHT side, in the middle of that side, one tunnel portal of hewn grey stone with a round arch and a dark opening, wide enough for a two-lane road. The ground directly in front of the portal is flat and empty, no road is drawn.
FOOTPATH: one clearly visible light gravel path, wide enough for three people side by side, starts at the front corner of the mountain, winds up in three wide bends past the alpine meadow and ends at the large terrace. It is never hidden by rock or trees.
SEVEN EMPTY FLAT TERRACES without any building, each a level diamond shape in the same isometric 2:1 view, well separated and never hidden:
- one LARGE terrace in the upper middle, one third of the width of the mountain, short grass and a little rock, the path ends here (for a castle)
- three green ones on a wide alpine meadow in the middle of the front side, each one ninth of the width of the mountain (for alpine huts), with wild flowers around them
- two on the high left and right ridges, bare short grass, each one ninth of the width (for wind turbines)
- one rocky one on the left shoulder, one ninth of the width
DRY STREAM BED: a narrow channel of smooth grey stones without any water runs from beside the meadow over one steep rock step down to the front LEFT foot of the mountain and ends there at the edge.
The lower edge fades softly into grass, no thick earth slab, no straight cut edge.
Natural colours, fresh green meadow, hand-drawn cartoon with thin dark ink outlines and soft watercolour shading, light from the upper left.
No castle, no huts, no fences, no animals, no people, no vehicles, no wind turbines, no water, no sky, no clouds, no text, no letters, no numbers, no logo, no shadow on the white background.
```

## Bogen B3: Burg (`bogen_B3`)

Steht oben auf dem Berg, 6 x 6 Kacheln. Bei Gemini `assets/gebaeude/dom_1.png` mit hochladen.

```
One single medieval castle for an isometric city building game, square image, 1600 x 1600, plain pure white background.
Use the uploaded picture as the reference for the drawing style, the viewing angle and the level of detail.
Isometric view from above at 30 degrees, 2:1 diamond footprint, the whole castle fits completely into the picture with a white margin all around.
The castle stands on level ground, short grass with a little grey rock: a strong square keep with a pointed red-brown tiled roof, a great hall with small arched windows, a small chapel, a round corner tower, a curtain wall with battlements and a covered wooden walkway around an inner courtyard with an old stone well and a linden tree.
The gatehouse with an open wooden gate is in the middle of the front LEFT side. A light gravel path, wide enough for three people side by side, leads from the lower left edge through the gate into the courtyard, the courtyard is clearly visible.
The walls are old grey-beige natural stone, slightly weathered, with a little ivy, and a few small openings high up in the keep for bats and swifts.
The lower edge fades softly into grass, no thick earth slab, no straight cut edge.
Friendly, not gloomy. Hand-drawn cartoon with thin dark ink outlines and soft watercolour shading, light from the upper left.
No people, no knights, no flags with symbols, no sky, no text, no letters, no numbers, no logo, no shadow on the white background.
```

## Bogen B4: Almhütten (`bogen_B4`)

Vier eigene Gebäude für die Plätze auf der Bergwiese, je 2 x 2 Kacheln. Bei Gemini `assets/landschaft/bauernhof_felder.png` mit hochladen.

| Platz | id | Gebäude |
|---|---|---|
| oben links | `almhuette` | Almhütte mit Käserei |
| oben rechts | `almstall` | Almstall für die Kühe |
| unten links | `almjause` | Jausenstation mit Tischen |
| unten rechts | `almsolar` | Schutzhütte mit Solardach, ab 2000 |

```
One image, square, 2048 x 2048, plain pure white background, divided into an invisible 2 x 2 grid. In the middle of each quarter exactly ONE building, wide white gaps between them, nothing touches or overlaps.
Use the uploaded picture as the reference for the drawing style.
Every building in the same isometric view from above at 30 degrees, on a small 2:1 diamond of alpine meadow, all four diamonds exactly the same size, the entrance on the front LEFT side.
Top left: a traditional wooden ALPINE HUT with a stone base, a shingle roof weighted with stones, a stone chimney, red geraniums at the small windows, a bench by the wall, two milk cans and a small rack with round cheeses.
Top right: a low wooden ALPINE COW SHED with a wide open door, a shingle roof, hay inside, a hollowed-out log as a drinking trough beside it (empty).
Bottom left: an ALPINE INN: a larger wooden hut with a balcony full of flowers, a terrace of wooden planks with three tables with benches and two plain cream-coloured parasols.
Bottom right: a MODERN MOUNTAIN REFUGE: a compact, simple house of light wood with large windows, dark solar panels covering the whole sloping roof, a rain barrel at the wall.
The edge of each diamond fades softly into short grass with a few wild flowers, no thick earth slab.
Hand-drawn cartoon with thin dark ink outlines and soft watercolour shading, light from the upper left, clear shapes that are still readable when small.
No fences, no animals, no people, no sky, no text, no letters, no numbers, no labels, no grid lines, no logo, no shadow on the white background.
```
