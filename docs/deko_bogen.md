# Deko-Bogen für das Stadtbild (ein Bild, 20 Dinge, mit Blumenbeeten und kleiner Recycling-Anlage)

Ein Sammelbild, wie die anderen Bögen: Bild nach `assets/bogen_roh/bogen_D1.png` legen, dann schneide ich es und mache
`assets/landschaft/<id>.png` daraus. Im Spiel gibt es **Bank, Liege und Gartentisch mit Sessel** schon (mit Platzhalter);
Die **Mini-Recycling-Station (Nr. 13)** ist ein Gebäude (2x2) und ersetzt das Altglas-Ersatzbild; die anderen sind für weitere Deko im Stadtbild gedacht.

Reihenfolge im Bogen, von links nach rechts und oben nach unten (5 Spalten, 4 Reihen):

| Nr | id | Was |
|---|---|---|
| 1 | bank | Parkbank aus Holz, grün, mit Lehne |
| 2 | liege | Sonnenliege mit hellblauer Auflage und Handtuch |
| 3 | gartentisch | runder Gartentisch mit weiß-rotem Sonnenschirm und Korbsessel mit grünem Kissen |
| 4 | muelleimer | kleiner Mülleimer mit Deckel, daneben zwei Mülltrennungs-Tonnen (gelb und blau) |
| 5 | blumenkuebel | großer Holztrog mit bunten Blumen |
| 6 | fahrradstaender | Fahrradständer mit zwei geparkten Fahrrädern |
| 7 | laterne | alte Straßenlaterne aus dunklem Metall |
| 8 | trinkbrunnen | kleiner Trinkbrunnen aus Stein mit Wasserstrahl |
| 9 | spielgeraet | kleine Schaukel und Wippe |
| 10 | pergola | Holz-Pergola mit Wein bewachsen, darunter zwei Stühle |
| 11 | vogelhaus | Vogelhaus auf einem Pfosten, ein Vogel sitzt davor |
| 12 | beet | kleines Gemüsebeet mit Holzrahmen, Salat und Möhren |
| 13 | minirecycling | kleine Recycling-Station der 1980er: Holzschuppen mit Wellblechdach, drei Sammelbehälter (grün Glas, blau Papier, gelb Plastik), Handwagen mit Flaschenkisten, Schild mit Recycling-Zeichen (2x2 Kacheln, etwas größer als die anderen) |
| 14 | komposter | zwei Komposter-Holzboxen mit Erde und Gemüseresten |
| 15 | wertstoffinsel | kleine Wertstoffinsel mit vier bunten Containern für Glas, Papier, Plastik und Metall |
| 16 | regentonne | Regentonne aus Holz unter einem Fallrohr, daneben eine Gießkanne |
| 17 | beet_tulpen | rundes Blumenbeet mit roten und gelben Tulpen, kleiner Steinrand |
| 18 | beet_rosen | rechteckiges Beet mit rosa und weißen Rosen und einem niedrigen Buchsbaum-Rand |
| 19 | beet_wildblumen | Wildblumenwiese mit Mohn, Kornblumen und Margeriten, ein Schmetterling und eine Biene |
| 20 | beet_sonnenblumen | Beet mit hohen Sonnenblumen und Lavendel davor |

```
Cartoon game asset sheet for a city builder game for kids aged 12+, bright friendly colours, clean outlines,
soft shading, light from the top left. A grid of 20 small park, garden, flower bed and recycling decorations in 5 columns and 4 rows,
every object in its own cell, all in the same isometric view (about 30 degrees from above, seen from the front-left),
all about the same size, each standing on its own small diamond-shaped patch of grass of 1 isometric tile with
a clear gap between the cells. No fence, no text, no numbers, plain pure white background, PNG, 2560x2048.
Left to right, top to bottom:
1 a classic wooden park bench with a backrest, forest-green slats and dark metal armrests;
2 a wooden sun lounger with a thin light-blue cushion, a folded white towel at the foot end;
3 a round garden table with a white-and-red striped sun umbrella and one wicker armchair with a green cushion;
4 a small litter bin with a lid and two sorting bins, one yellow and one blue;
5 a big wooden planter trough full of colourful flowers;
6 a bicycle rack with two parked bicycles;
7 an old-fashioned street lamp made of dark metal with a warm glass lantern;
8 a small stone drinking fountain with a little jet of water;
9 a small swing and a seesaw;
10 a wooden pergola covered with grape vines, two chairs underneath;
11 a birdhouse on a wooden post with a little bird in front of it;
12 a small vegetable bed in a wooden frame with lettuce and carrots;
13 a tiny recycling collection point from the 1980s: a small wooden shed with a corrugated tin roof, in front of it three big collection bins (green for glass, blue for paper, yellow for plastic), a hand cart with crates of empty bottles, a small sign with the recycling symbol (three arrows in a triangle), this one is a little bigger than the others and stands on a patch of 2 by 2 tiles;
14 two wooden compost boxes filled with soil and vegetable scraps;
15 a small recycling island with four colourful containers for glass, paper, plastic and metal;
16 a wooden rain barrel under a downpipe with a watering can next to it;
17 a round flower bed with red and yellow tulips and a small stone edge;
18 a rectangular rose bed with pink and white roses and a low boxwood hedge border;
19 a wildflower meadow patch with poppies, cornflowers and daisies, a butterfly and a bee;
20 a flower bed with tall sunflowers and lavender in front.
```

**Fertig (23.12.2026):** Der Bogen liegt als `assets/bogen_roh/bogen_D1.jpeg` im Projekt, zuschneiden mit `python tools/deko_schneiden.py`.
