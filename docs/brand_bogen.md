# Brand und Feuerwehrleute (Bogen B1)

Etwa alle zwei Jahre brennt ein Einfamilienhaus oder ein Stück Wald (scripts/Einsatz.gd). Bis zum Bild zeichnet das Spiel Flammen und Feuerwehrleute selbst. Haus und Bäume werden im Spiel verrußt, dafür braucht es kein Bild. Rohbild nach `assets/bogen_roh/bogen_B1.*`, dann `python tools/brand_schneiden.py`, Ziel `assets/brand/`.

Reihe 1: flamme_1, flamme_2, flamme_3, flamme_4. Reihe 2: feuerwehrmann_spritze, feuerwehrfrau_funk, baum_verkohlt, baum_jung.

```
Sprite sheet on a flat pure magenta background (#FF00FF), 4 columns and 2 rows, wide empty gaps between all objects. Use the uploaded picture only as a reference for drawing style and camera angle, do not draw the building.
Hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, friendly, for children aged 12 and up. Camera from above at about 30 degrees, light from the upper left.
Top row: the same fire in four animation frames, all equally high and equally wide, flat at the bottom: bright orange and yellow flames with dark orange edges and a few small sparks, no smoke. 1) flames leaning to the left, 2) flames straight up and tall, 3) flames leaning to the right, 4) flames wide with three tips.
Bottom row: 1) a firefighter in a dark blue suit with yellow reflective stripes and a yellow helmet, seen from the side facing right, legs apart, holding a brass fire hose nozzle with both hands pointing up to the right, no water, 2) a woman firefighter in the same suit talking into a hand radio, standing, 3) a burnt black tree with bare branches, 4) a small young tree with fresh light green leaves growing next to a black burnt stump.
All objects centred in their cell, nothing touches or crosses a cell. No ground, no shadow on the background, no pink or magenta inside the objects, no text, no numbers, no logo.
```
