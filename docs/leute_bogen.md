# Bilder für Tänzer, Kletterer und Leute auf der Liege (Bogen M13, M14, M15)

Alle drei gehören zu Figuren, die ab 1990 auf der Karte leben: junge Leute tanzen vor Musikcafé, Tanzlokal und Öko-Tanzclub, Kletterer steigen an der Felswand der Hochalm hinauf, Spaziergänger legen sich auf eine Liege. Bis die Bilder da sind, zeichnet das Spiel einfache Formen.

| Bogen | Vorlage zum Hochladen | Bild ablegen als |
|---|---|---|
| M13 Tänzer | `assets/gebaeude/tanzlokal_1.png` | `assets/bogen_roh/bogen_M13.png` (oder .jpg) |
| M14 Kletterer | `assets/landschaft/hochalm.png` | `assets/bogen_roh/bogen_M14.png` |
| M15 Liegende | `assets/landschaft/liege.png` | `assets/bogen_roh/bogen_M15.png` |

Danach: `python tools/leute_schneiden.py`

## Bogen M13: junge Leute tanzen

| Spalte | oben (`_1`) | unten (`_2`) |
|---|---|---|
| 1 | `tanz_1_1` | `tanz_1_2` |
| 2 | `tanz_2_1` | `tanz_2_2` |
| 3 | `tanz_3_1` | `tanz_3_2` |
| 4 | `tanz_4_1` | `tanz_4_2` |
| 5 | `tanz_5_1` | `tanz_5_2` |

```
One wide image, 16:9 landscape, with exactly TEN separate drawings arranged in a grid of 5 columns and 2 rows: five different young people dancing, each one in two dance poses, one above the other.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture.
All five are about 18 to 20 years old, everyday clothes of the 1990s, happy faces, natural friendly dancing. Slightly big head and simple strong colours, so that each figure stays readable at only 40 pixels height. All ten figures have the same body size, always the full body from hair to shoes, all face roughly to the lower right.
Column 1: a young man with short blond hair, red T-shirt, wide blue jeans, white sneakers with a grey sole. Top: both arms up, left knee raised. Bottom: arms bent at the sides, right knee raised.
Column 2: a young woman with dark skin and long black braids, yellow sweater, purple trousers, brown shoes. Top: hips to the left, right arm up. Bottom: hips to the right, left arm up.
Column 3: a young man with black hair and glasses, green chequered shirt open over a grey T-shirt, beige trousers. Top: clapping hands above his head. Bottom: hands apart, one step to the side.
Column 4: a young woman with a red ponytail, turquoise denim jacket, orange T-shirt, dark blue jeans. Top: turning, ponytail flying to the left. Bottom: turning back, ponytail flying to the right.
Column 5: a young person in a wheelchair with short brown curls, blue hooded sweater, dark trousers. Top: both arms up, laughing. Bottom: hands on the wheels, the wheelchair turned slightly.
Each person looks exactly the same in both poses.
Very important: wide empty pure white space between all ten drawings and around them. Nothing touches or overlaps a neighbour, also not hands and hair.
Plain pure white background, no shadow on the ground, no music notes, no motion lines, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen M14: Kletterer an der Felswand

| Spalte | oben (`_1`) | unten (`_2`) |
|---|---|---|
| 1 | `kletter_1_1` | `kletter_1_2` |
| 2 | `kletter_2_1` | `kletter_2_2` |
| 3 | `kletter_3_1` | `kletter_3_2` |
| 4 | `sichern_1` | `sichern_2` |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: three different rock climbers and one helper, each one in two poses, one above the other.
Use the uploaded picture of the mountain only as a reference for the camera angle, the drawing style and the colours. DO NOT draw any rock, wall, mountain or grass. The people hang on nothing, the rock is added later.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
All of them: climbing helmet and climbing harness around hips and thighs. Slightly big head and simple strong colours, so that each figure stays readable at only 40 pixels height. All eight figures have the same body size, always the full body from helmet to shoes.
Columns 1 to 3 are climbers, seen from BEHIND, climbing straight up on a steep rock face which would be in front of them, turned slightly to the upper left. Small chalk bag at the back of the harness. Top: left arm stretched far up, right arm bent, right knee pulled up, left leg stretched. Bottom: the mirrored move, right arm stretched far up, left arm bent, left knee pulled up, right leg stretched.
Column 1: a young woman with a brown ponytail, red helmet, turquoise T-shirt, grey trousers.
Column 2: a young man with dark skin, yellow helmet, orange T-shirt, dark blue trousers.
Column 3: an older man with a grey beard, blue helmet, light green T-shirt, brown trousers.
Column 4 is the helper who stands on the ground at the bottom of the wall, seen from behind, turned slightly to the upper left: a woman with short blond hair, orange helmet, purple jacket, black trousers. Top: she looks up and holds the rope in front of her body with both hands. Bottom: the same, one hand pulls the rope down. Only a very short piece of rope is visible in her hands.
Each person looks exactly the same in both poses.
Very important: no rock, no long ropes. Wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen M15: Leute auf der Liege

Dieselben Personen wie auf der Straße, nur liegend. **Die Liege nicht mitzeichnen**, die steht schon im Spiel.

| Platz | id |
|---|---|
| oben 1 bis 4 | `mensch_arbeiter_liegt`, `mensch_einkauf_liegt`, `mensch_schulkind_liegt`, `mensch_opa_liegt` |
| unten 1 bis 4 | `mensch_buero_liegt`, `mensch_studentin_liegt`, `mensch_jogger_liegt`, `mensch_jute_liegt` |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: eight different people, each one resting on a sun lounger.
Use the uploaded picture of the wooden lounger only as a reference for the camera angle, the lying direction, the slope of the backrest and the drawing style. DO NOT draw the lounger. The people lie on nothing, the lounger is added later.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like the lounger in the uploaded picture.
Pose: every person lies on the back exactly as if on this lounger: the head and the upper body rest on the raised backrest, the legs are stretched out along the flat part, the feet point in the direction of the foot end of the lounger in the uploaded picture. Relaxed and fully dressed, everyday clothes, shoes on. Everything the person holds rests on the lap or in the hands.
Slightly big head and simple strong colours, so that the figure stays readable at only 30 pixels height. Friendly and dignified. All adults are drawn equally big, the child a little smaller.
Top row, column 1: factory worker man, blue work overalls, dark flat cap pulled over the eyes, hands folded on the belly
Top row, column 2: woman with short brown hair, red 1980s coat, dark skirt and dark tights, hands on her paper shopping bag on the lap
Top row, column 3: school child with brown hair, yellow rain jacket, blue trousers, both hands behind the head, looking at the sky
Top row, column 4: elderly man with a brown hat, glasses, grey-brown tweed jacket, his walking stick lying across his lap
Bottom row, column 1: office man with short dark hair, grey suit, dark red tie, holding a newspaper without any readable text
Bottom row, column 2: young woman with curly brown hair and round glasses, blue denim jacket, beige skirt over long tights, reading an open book
Bottom row, column 3: sporty woman with a black ponytail, turquoise T-shirt, black leggings, eyes closed, holding a reusable water bottle
Bottom row, column 4: man with brown hair and a full beard, mustard yellow sweater, dark blue trousers, arms crossed behind the head
Very important: no lounger, no chair, no bench, no towel. Wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no grass, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```
