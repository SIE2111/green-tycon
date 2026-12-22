# Bogen V9: Moderne Triebwagen-Garnitur (Wunsch des Nutzers 22.12.2026)

Ein Zug aus drei Teilen, die zusammen eine Garnitur ergeben: vorne ein Kopfwagen mit Führerstand, in der Mitte ein Mittelwagen, hinten ein Kopfwagen. Jedes Teil wird zweimal gezeichnet (Fahrt nach unten rechts und nach oben rechts), wie bei Bogen V8.

Die Wagen sollen sich lückenlos aneinanderreihen (Faltenbalg-Übergang an den Enden), darum alle drei gleich lang, gleich hoch, gleiche Farben.

| Spalte | Name | id | Rolle | im Spiel |
|---|---|---|---|---|
| 1 | Kopfwagen | `tw_kopf` | vorne, mit Führerstand und Stromabnehmer | 2000 bis 2040 |
| 2 | Mittelwagen | `tw_mitte` | ohne Führerstand, beide Enden mit Faltenbalg, 1 bis 3 Stück | 2000 bis 2040 |
| 3 | Endwagen | `tw_ende` | hinten, mit Führerstand | 2000 bis 2040 |

Ziel im Spiel: `assets/verkehr/<id>_v.png` (Fahrt nach unten rechts) und `<id>_h.png` (Fahrt nach oben rechts), je etwa 224 x 160 bis 187 Pixel nach dem Schneiden, mit Mipmaps beim Import. Weitere Lackfarben als `_f1`, `_f2`. Schneiden: Bogen nach `assets/bogen_roh/bogen_V9.*`, dann `python tools/verkehr_schneiden.py`.

Umwelt-Bezug für den Text im Spiel: Elektrische Triebwagen fahren mit Strom statt Diesel, am Bahnhof entsteht kein Abgas. Mit sauberem Strom fahren sie ohne CO2. Ein voller Zug ersetzt viele Autos.

## Prompt

```
One wide image, 16:9 landscape, with exactly SIX separate drawings arranged in a grid of 3 columns and 2 rows: three different parts of ONE modern electric multiple-unit regional train, each part shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The railway tracks in the game run diagonally.
Top row: the train part drives towards the lower right corner of the picture: you see its front end (or the end that is coming towards us) and one long side, and the roof from above.
Bottom row: the same part drives towards the upper right corner of the picture: you see its back end and one long side, and the roof from above. Same design, same colours and same size as the drawing above it.
All three parts belong to the same train: same height, same length, same white body with a leaf green stripe and a thin dark grey skirt, same big light blue windows, same flat modern roof with air-conditioning boxes. They must fit together when put in a row, end to end.
All wheels (railway bogies) stand on the ground. No driver visible. No licence plate text, no brand logo, no number, no smoke.
Column 1: the HEAD CAR: a streamlined, rounded driver cabin at the front end with a big dark windscreen and two small headlights; a grey pantograph (current collector) on the roof; the other end is flat with a rubber bellows gangway.
Column 2: the MIDDLE CAR: no driver cabin, both ends flat with a rubber bellows gangway, a row of big windows and two sliding doors, roof with air-conditioning boxes and no pantograph.
Column 3: the TAIL CAR: a streamlined, rounded driver cabin at the back end, the other end flat with a rubber bellows gangway; one pantograph on the roof; a small bicycle symbol on the side.
Very important: wide empty pure white space between all six drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Hinweis zum Einbau

Im Spiel fehlt noch der Code, der die drei Teile zu einer Garnitur zusammensetzt (Bahn.gd, Spalte "folge"). Sobald die Bilder da sind: `tw_kopf` vorn, `tw_mitte` 1 bis 3 Mal, `tw_ende` hinten, ab 2000, solange der Bahnhof elektrisch ist.
