# Neue Felder und Äcker: Bild-Prompt und Metadaten

## So geht es
1. Bei Gemini das Bild `assets/gebaeude_roh/biomasse_1.webp` als Stil-Vorlage hochladen und den Prompt ganz kopieren.
2. Prüfen: sechs Felder in der richtigen Reihenfolge, weißer Abstand dazwischen, keine Schrift.
3. Bild speichern als `assets/bogen_roh/bogen_24.png` (auch jpg oder webp) oder an Claude schicken. Zerschneiden und Einbauen macht Claude.

## Bogen 24
Reihenfolge: Getreidefeld, Kartoffelacker, Kleefeld, Blühwiese, Sonnenblumenfeld, Heckenacker

```
One image, 3:2 landscape, with exactly SIX separate isometric farm fields arranged in a grid of 3 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every field: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Every plot is a flat square field, shown as a diamond, all diamonds exactly the same size. The crop fills the whole plot right up to the edges, with a narrow earth path around it. No fence, no large buildings, very flat so it reads as ground.
Very important: wide empty pure white space between all fields. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The fields:
1. top left: ripe golden wheat field with straight drill rows, a few red poppies and blue cornflowers at the edge, one round straw bale
2. top center: potato field with long earth ridges, dark green potato plants with small white flowers, a few wooden crates of potatoes and a hand hoe
3. top right: dense red clover field with pink flower heads, a small wooden beehive box, a few butterflies
4. bottom left: wildflower meadow with many colours, poppies, daisies, cornflowers, yellow flowers, a small insect hotel on a post
5. bottom center: sunflower field with rows of tall sunflowers all facing the same way, a few empty rows of earth at the front
6. bottom right: small vegetable and grain field divided into three strips, framed on two sides by a wild hedge with bushes, berries and one old tree
```

## Metadaten
Vorschlag, Preise sind Grundpreise 1980. Alle laufen von allein, ohne Erfindung und ohne Material. Zahlen stimme ich beim Einbau auf die Jahrzehnt-Ziele ab.

| id | Name | ab | Größe | Preis | Bauzeit | Einnahmen je Monat | Arbeitsplätze | Wirkung | Was man lernt |
|---|---|---|---|---|---|---|---|---|---|
| getreidefeld | Getreidefeld | 1980 | 3x3 | 2500 € | 20 Tage | 45 € | 2 | CO2 -1 t | Kurze Wege vom Feld zum Bäcker sparen Lastwagen-Fahrten. |
| kartoffelacker | Kartoffelacker | 1980 | 2x2 | 2000 € | 20 Tage | 35 € | 2 | CO2 -1 t | Wechselt man jedes Jahr die Frucht, bleiben Schädlinge weg. |
| kleefeld | Kleefeld | 1981 | 2x2 | 1500 € | 15 Tage | 20 € | 1 | Wasser +1 % | Klee holt mit Bakterien Stickstoff aus der Luft: weniger Kunstdünger. |
| bluehwiese | Blühwiese | 1983 | 2x2 | 1200 € | 15 Tage | 0 € | 0 | Zufriedenheit +1 | Viele Blüten füttern Bienen und andere Insekten. |
| sonnenblumen | Sonnenblumenfeld | 1985 | 3x3 | 3000 € | 25 Tage | 55 € | 2 | CO2 -1 t | Öl vom Feld statt von weit her. |
| heckenacker | Acker mit Hecke | 1986 | 3x3 | 3500 € | 30 Tage | 40 € | 2 | Wasser +2 % | Hecken halten die Erde bei Wind und Regen fest. |

**Fertig sind schon** als Gebäude: Bio-Hof, Obstwiese mit Bienen, Marktgarten, Gewächshaus.
**Nur als Boden malen** (gibt es schon): „🌾 Acker“ unter Einstellungen → Stadt planen.

## Sender am Berg (Bogen 25, ein einzelnes Bild)
Der Bauplatz am Berg steht schon im Spiel. Den Sender baue ich ein, sobald das Bild da ist: `assets/bogen_roh/bogen_25.png`.

```
One single isometric game building, centered, 1:1 square image.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
True isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
A small 1980s weather and warning radio transmitter on a rocky square plot, shown as a diamond: a tall slim red and white lattice mast with two round antennas, a small brick equipment hut with a warning lamp, a wind vane, some grass, rocks and two small fir trees, a low wooden fence along the two front edges.
Plain pure white background, wide white space around, no grid lines, no text, no numbers, no labels, no logo, no people.
```

| id | Name | ab | Größe | Preis | Bauzeit | Einnahmen je Monat | Arbeitsplätze | Wirkung | Was man lernt |
|---|---|---|---|---|---|---|---|---|---|
| sender | Wetter- und Warnsender | 1983 | 2x2 nur am Berg | 7000 € | 60 Tage | 60 € | 2 | Zufriedenheit +1 | Bei Smog warnt das Radio: Autos stehen lassen und drinnen bleiben. 1985 gab es im Ruhrgebiet Smog-Alarm. |
