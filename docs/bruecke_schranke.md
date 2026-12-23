# Bilder: Brücke und Bahnschranke (Gemini)

Heute zeichnet das Spiel beide selbst aus einfachen Formen. Mit diesen Bildern sehen sie schöner aus.
Beide Bilder sind freiwillig: Fehlt eins, bleibt alles wie jetzt.

**Vorlage zum Hochladen:** `assets/gebaeude/wuerstelbude_1.png` (zeigt Blickwinkel und Stil).
Danach den weißen Hintergrund entfernen (PNG mit Durchsichtigkeit) und eng zuschneiden. Den Einbau macht Claude.

## Steckbrief

| | Brücke | Bahnschranke |
|---|---|---|
| id | `bruecke_1990` | `schranke_auf`, `schranke_zu` |
| Datei | `assets/landschaft/bruecke_1990.png` | `assets/verkehr/schranke_auf.png`, `assets/verkehr/schranke_zu.png` |
| Anzahl Bilder | 1 | 2 (offen und zu) |
| Größe | 512x512 | je 256x256 |
| Blick | isometrisch 2:1, wie die Karte | isometrisch 2:1, wie die Karte |
| Richtung | läuft von links unten nach rechts oben; die andere Richtung spiegelt das Spiel | Schranke steht rechts neben der Straße; die andere Seite spiegelt das Spiel |
| Fläche | 1 Kachel, wiederholt sich über den ganzen Fluss | steht am Rand einer Kachel |
| Fuß / Anker | Mitte unten auf der Kachel | Fuß des Pfostens unten in der Mitte |
| im Spiel ab | 1990 (Max baut sie, 20.000 € einmalig je Wasserfeld) | 1980 an jedem Bahnübergang |
| zu, wenn | – | ein Zug kommt (Autos warten) |
| Umwelt im Text | kürzere Wege sparen Sprit und CO2 | – |

## 1. Brücke der 1990er
```
One straight segment of a modern concrete road bridge from the 1990s over a river, isometric 2:1 view, running from the lower left to the upper right.
Light grey concrete deck, dark asphalt with a white dashed middle line, a narrow red bike lane and a footpath on one side, simple blue steel railings on both sides, one slim concrete pillar under the middle standing in a little blue water.
Both ends are cut straight, so that many segments fit together seamlessly.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, friendly, for children aged 12 and up. Light from the upper left.
No cars, no people, no text. Plain pure white background, 512x512.
```

## 2. Bahnschranke (zwei Bilder)
```
Two separate drawings side by side with wide white space between them, same size, the post in exactly the same place:
a German railway level crossing barrier, isometric 2:1 view: short grey post with a small box, long red-and-white striped barrier arm, a red signal light and a white St. Andrew's cross with red border on a pole next to it.
Left drawing: barrier OPEN, arm pointing straight up, light off.
Right drawing: barrier CLOSED, arm lying horizontally to the left, red light glowing.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, friendly, for children aged 12 and up. Light from the upper left.
No train, no road, no text. Plain pure white background.
```
Links = `schranke_auf.png`, rechts = `schranke_zu.png`.

**Fertig (23.12.2026):** Beide Bilder sind im Spiel (`python tools/deko_schneiden.py`). Von der Schranke wird nur der Pfosten genommen (`schranke_pfosten.png`), den Arm bewegt das Spiel selbst.
