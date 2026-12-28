# Markt am Brunnen: Stände und Ständler

Vorlage: ein fertiges Gebäudebild hochladen (zum Beispiel `assets/gebaeude/apotheke_1.png`), Prompt kopieren, das Bild mit der Bogen-Nummer an Claude schicken.
Die Bilder kommen nach `assets/markt/<name>.png` und werden dort von selbst verwendet (`scripts/Marktplatz.gd`). Beide Bögen sind seit 28.12.2026 im Spiel, geschnitten mit `python tools/markt_schneiden.py`. Der Ständler ist gleich mit im Bild. Die lange Theke schaut in den Bildern nach rechts unten; für Stände, die nach links schauen, spiegelt das Spiel das Bild.

## Bogen 39: Marktstände mit Ständlern, 1980er

Ergibt: `stand_1` bis `stand_6`.

```
One wide image, 3:2 landscape, with exactly SIX separate isometric market stalls arranged in a grid of 3 columns and 2 rows. It is a weekly farmers market in an old European town around 1980.
Use the uploaded picture only as a reference for drawing style and camera angle.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every stall: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left. The long open sales side of every stall faces the lower RIGHT of the picture, all six exactly the same way.
Each stall is one compact wooden market stall: a wooden counter with goods, four slim posts and a sloped striped canvas roof. The friendly stallholder stands BEHIND the counter under the roof, clearly visible from the head to the hips, looking at the customers, one hand on the goods. The roof is high enough that it does not cover the face. Nothing stands in front of the counter.
All six stalls have exactly the same size and the same proportions between person and stall.
Very important: wide empty pure white space between all stalls and around them. Nothing touches or overlaps. Plain pure white background, no ground, no shadow outside the stall, no grid lines, no frames, no text, no letters, no numbers, no logo, no customers.
The stalls:
1. top row, left: fruit stall, red and white striped roof, wooden crates with red and yellow apples, pears and plums, an old kitchen scale; stallholder: cheerful farmer woman around 50 with a headscarf and a blue apron
2. top row, middle: vegetable stall, dark green and white striped roof, crates with cabbage, carrots, potatoes, leeks and pumpkins; stallholder: old farmer with a grey moustache, straw hat and green apron
3. top row, right: bread stall, ochre and white striped roof, big round loaves, rolls in baskets, braided bread; stallholder: friendly young baker with a white cap and white apron
4. bottom row, left: cheese and egg stall, blue and white striped roof, large cheese wheels, butter, a basket full of eggs, glass milk bottles; stallholder: woman with a brown braid, white blouse and blue apron
5. bottom row, middle: flower stall, purple and white striped roof, buckets with tulips, sunflowers and daisies, small herb pots; stallholder: smiling grandmother with white hair, glasses and a purple apron
6. bottom row, right: honey and jam stall, olive green and white striped roof, jars of golden honey, jam jars, beeswax candles, a small straw beehive; stallholder: beekeeper man with a beard, beige jacket and hat
```

## Bogen 40: Marktstände mit Ständlern, ab 2000

Ergibt: `stand_1_2000` bis `stand_6_2000`.

```
One wide image, 3:2 landscape, with exactly SIX separate isometric market stalls arranged in a grid of 3 columns and 2 rows. It is a modern farmers market with regional organic food after the year 2000. Goods lie loose in reusable crates, paper bags and cloth bags, there is no plastic. Every canvas roof has one small solar panel on top.
Use the uploaded picture only as a reference for drawing style and camera angle.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every stall: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left. The long open sales side of every stall faces the lower RIGHT of the picture, all six exactly the same way.
Each stall is one compact wooden market stall: a wooden counter with goods, four slim posts and a sloped striped canvas roof. The friendly stallholder stands BEHIND the counter under the roof, clearly visible from the head to the hips, looking at the customers, one hand on the goods. The roof is high enough that it does not cover the face. Nothing stands in front of the counter.
All six stalls have exactly the same size and the same proportions between person and stall.
Very important: wide empty pure white space between all stalls and around them. Nothing touches or overlaps. Plain pure white background, no ground, no shadow outside the stall, no grid lines, no frames, no text, no letters, no numbers, no logo, no customers.
The stalls:
1. top row, left: fruit stall, red and cream striped roof, reusable crates with apples, pears, berries in paper trays, a digital scale without any numbers; stallholder: young farmer woman with a ponytail and a red apron
2. top row, middle: vegetable stall, dark green and cream striped roof, crates with colourful carrots, tomatoes, kale, beetroot and pumpkins; stallholder: man around 40 with a short beard, checked shirt and green apron
3. top row, right: bread stall, ochre and cream striped roof, wholemeal loaves, rolls, linen bread bags; stallholder: young baker woman with dark curly hair and a cream apron
4. bottom row, left: cheese and egg stall, blue and cream striped roof, a glass cooling counter with cheese wheels, eggs in reusable boxes, refillable glass milk bottles; stallholder: man with glasses, white shirt and blue apron
5. bottom row, middle: flower stall, purple and cream striped roof, seasonal flowers, wild flower bunches wrapped in brown paper, herb pots; stallholder: young woman with short hair and a purple apron
6. bottom row, right: honey and jam stall, olive green and cream striped roof, honey in returnable glass jars, jam jars, beeswax wraps, a small wooden insect hotel; stallholder: old beekeeper woman with a grey braid and a beige vest
```
