# Weingarten, Hopfen, Weingut, Brauerei und Musiklokale: drei Bilder

Alles ist schon im Spiel. Die Felder zeichnet das Spiel selbst, die Gebäude leihen sich bis zu diesen Bildern ein ähnliches Haus.

## So geht es
1. Prompt ganz kopieren, das genannte Bild als Vorlage in Gemini mit hochladen.
2. Prüfen: Anzahl und Reihenfolge richtig, überall Abstand, keine Schrift.
3. Bild mit der Nummer an Claude schicken.

| Bogen | Vorlage zum Hochladen | Inhalt |
|---|---|---|
| 43 | `assets/gebaeude_roh/biomasse_1.webp` | Weingut, Brauerei, Weingarten, Hopfenfeld |
| 44 | `assets/gebaeude_roh/biomasse_1.webp` | Musikcafé, Tanzlokal, Öko-Tanzclub |
| L1 | `assets/landschaft/baum_laub.png` | Reben, Hopfen und die Leute, die dort arbeiten |

## Metadaten

| id | Name | ab | Größe | Preis | Geld je Monat etwa | Arbeitsplätze | Wirkung | Was man lernt |
|---|---|---|---|---|---|---|---|---|
| weingarten | Weingarten | 1990 | 3x3 | 4.000 € | 65 € | 3 | CO2 -1 t, Wasser +1 % | Gras zwischen den Reben hält die Erde bei Regen fest. |
| hopfenfeld | Hopfenfeld | 1990 | 3x3 | 4.000 € | 60 € | 3 | CO2 -1 t | Hopfen klettert in einem Sommer 7 Meter hoch. |
| weingut | Weingut | 1991 | 3x3 | 16.000 € | 300 € | 12 | CO2 -1 t, Recycling +2 %, Zufriedenheit | Die Schalen der Trauben werden Dünger. |
| brauerei | Brauerei | 1992 | 3x3 | 20.000 € | 375 € | 25 | CO2 -2 t, Recycling +3 %, Zufriedenheit | Pfandflaschen, und der Treber füttert die Kühe. |
| musikcafe | Musikcafé | 1991 | 2x2 | 9.000 € | 140 € | 8 | Zufriedenheit | Säfte und Kuchen aus der Region. |
| tanzlokal | Tanzlokal | 1993 | 3x3 | 15.000 € | 270 € | 15 | Zufriedenheit | Dicke Wände halten den Lärm drinnen. |
| oekoclub | Öko-Tanzclub | 2009 | 3x3 | 24.000 € | 430 € | 20 | Zufriedenheit, CO2 -2 t, Strom +1 % | Der Tanzboden macht ein wenig Strom. |

Die Preise gelten vor dem Aufschlag der Jahrzehnte. Das Weingut braucht zuerst einen Weingarten, die Brauerei ein Hopfenfeld.

## Bogen 43: Weingut, Brauerei, Weingarten, Hopfenfeld

Ergibt: `weingut_1`, `brauerei_1`, `weingarten_1`, `hopfenfeld_1`

```
One image, 1:1 square, with exactly TWO separate isometric game buildings and TWO separate isometric fields arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each one fills most of its own square plot, shown as a diamond. The entrance is on the front right edge of the plot, open to the street without a fence there. All diamonds have exactly the same size.
Very important: wide empty pure white space between all of them and around them. Nothing touches or overlaps. Plain pure white background, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo, no people, no smoke.
The four plots:
1. top left: Austrian family winery, long whitewashed farmhouse with a red tiled roof and a large round wooden gate, a small wing with big modern windows, an arched cellar entrance built into a small grassy mound, old wooden wine press in the yard, three oak barrels, crates of dark blue grapes, a vine growing over a wooden pergola with two tables
2. top right: small town brewery from around 1990, red brick building with tall arched windows, behind the glass two shining copper brewing kettles, a short brick chimney without smoke, three tall steel tanks beside the building, stacks of crates with brown returnable bottles, wooden barrels, one hop plant climbing up the wall, a small beer garden with two tables under a chestnut tree
3. bottom left: vineyard, five straight rows of green vines with dark blue grapes on wooden posts and wires, fresh grass with small flowers between the rows, a wooden crate full of grapes at the front corner
4. bottom right: hop field, four rows of very tall wooden poles joined by wires at the top, dense green hop plants climbing up long strings to the top, light green hop cones, grass between the rows
```

## Bogen 44: Musikcafé, Tanzlokal, Öko-Tanzclub

Ergibt: `musikcafe_1`, `tanzlokal_1`, `oekoclub_1`

```
One image, wide landscape, with exactly THREE separate isometric game buildings arranged in one row.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each one fills most of its own square plot, shown as a diamond. The entrance is on the front right edge of the plot, open to the street without a fence there. All diamonds have exactly the same size.
Very important: wide empty pure white space between all of them and around them. Nothing touches or overlaps. Plain pure white background, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo, no people, no smoke.
Friendly places for young people, evening atmosphere only through warm light in the windows, the sky is not shown.
The buildings:
1. left: small music café from around 1990, colourful two-storey corner house, big window front with a small stage, a guitar and a piano behind the glass, striped awning, a big guitar sculpture on the roof, terrace with round tables, coloured chairs and a string of lights, a full bicycle rack
2. center: dance hall from the 1990s, wide brick hall with a rounded roof, thick insulated walls, coloured glass blocks glowing in pink, blue and yellow, a big mirror ball under the canopy above the double door, two large loudspeaker sculptures beside the entrance, potted palms, a covered bicycle stand
3. right: modern eco dance club from around 2009, wooden and glass building with a curved green roof and solar panels, through the big glass front you see a dance floor of glowing coloured square tiles, a roof terrace with string lights and plants, a rainwater tank, a long bicycle rack
```

## Bogen L1: Reben, Hopfen und Leute

Ergibt in `assets/felder/`: `rebe_1` bis `rebe_4`, `hopfen_1` bis `hopfen_4`, `winzer_1`, `winzer_2`, `hopfenbauer_1`, `hopfenbauer_2`

```
One image, 4:3 landscape, with exactly TWELVE separate drawings for a children's city building game, arranged in a grid of 4 columns and 3 rows.
Use the uploaded picture only as a reference for drawing style and camera angle.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, bright, friendly, clear shapes that are still easy to recognise when small.
Camera: isometric view from the south, 30 degrees from above, light from the upper left.
Every drawing stands alone in the middle of its cell. Wide empty space between all of them, nothing touches or overlaps. No ground plate, no soil, no cast shadow on the background.
Background: one flat, pure magenta colour (#FF00FF) everywhere, no gradient. No magenta or neon pink inside the drawings.
No text, no numbers, no labels, no grid lines, no frames, no logo, no insects.
Row 1, the SAME grapevine four times, one single plant with a gnarled brown trunk, about as wide as it is tall, no posts, no wires:
1. in spring with a few small light green leaves
2. in early summer with dense green leaves, no grapes
3. in late summer with dense green leaves and four dark blue-violet bunches of grapes
4. in autumn with yellow, orange and red leaves, no grapes
Row 2, the SAME hop plant four times, one single very slim and very tall plant that climbs straight up one string, about seven times as tall as it is wide, it fills the full height of its cell, no pole:
5. with small light green leaves all the way up
6. with dense dark green leaves all the way up
7. with dense dark green leaves and many light green hop cones
8. with yellow-brown leaves
Row 3, two people, always the full body from hat to boots, all four figures the same size, about 40 pixels tall in the game, so simple strong colours:
9. a winegrower, woman with a straw hat, red shirt, green apron, blue trousers, walking to the lower right, a wicker basket full of blue grapes on her back
10. the same woman standing, seen from the side facing right, she cuts a bunch of grapes at chest height with small red pruning shears, no plant is drawn
11. a hop farmer, man with a grey beard, straw hat, blue shirt, brown apron, walking to the lower right, a coil of string over his shoulder
12. the same man standing, seen from the side facing right, both hands raised to tie up a plant, no plant is drawn
```
