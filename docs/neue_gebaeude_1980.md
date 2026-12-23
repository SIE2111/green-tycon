# Zehn neue Gebäude der 1980er: Bild-Prompts und Metadaten

## So geht es
1. Bei Gemini das Bild `assets/gebaeude_roh/biomasse_1.webp` als Stil-Vorlage hochladen und den Prompt ganz kopieren.
2. Prüfen: Anzahl und Reihenfolge richtig, überall weißer Abstand, keine Schrift. Sonst neu erzeugen lassen.
3. Bild an Claude schicken oder speichern: `assets/bogen_roh/bogen_22.png` und `assets/bogen_roh/bogen_23.png` (auch jpg oder webp). Das Zerschneiden und Freistellen macht Claude.

## Bild 1 von 2 (Bogen 22)
Reihenfolge: Fahrrad-Werkstatt, Schrebergärten, Dorfbäckerei, Milchhof mit Pfandflaschen, Flohmarkt, Regenwasser-Speicher

```
One image, 3:2 landscape, with exactly SIX separate isometric game buildings arranged in a grid of 3 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
The buildings are big and generous: each one fills most of its plot, only a narrow green strip stays free along the edges. Parks, forests and fields fill the whole plot.
Each building stands on its own square plot, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds are drawn at exactly the same size in the picture; on plots with more tiles everything is drawn smaller and with more detail.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left (plot of 2x2 tiles): small 1980s bicycle repair workshop, brick shed with a wide open wooden gate and a workbench inside, old bicycles leaning at a rack, spare wheels on the wall, an air pump and a wooden tool cart in the yard
2. top center (plot of 3x3 tiles): allotment garden colony with four small plots, tiny colourful wooden garden huts, vegetable beds, bean poles, apple trees, rain barrels, a compost heap and narrow gravel paths
3. top right (plot of 2x2 tiles): cosy small-town bakery from around 1980, half-timbered house with a brick oven chimney, big shop window full of bread, striped awning, flour sacks and a delivery bicycle with a basket in front
4. bottom left (plot of 2x2 tiles): small dairy with a white tiled building and a round silver milk tank, stacks of crates with glass milk bottles, metal milk churns on a wooden ramp and an old small milk truck
5. bottom center (plot of 2x2 tiles): open-air flea market on a cobbled square, six wooden stalls with colourful cloth roofs, second-hand books, toys, lamps, chairs and clothes racks, a big tree in the middle
6. bottom right (plot of 2x2 tiles): rainwater storage station: a large round wooden water tank and a low brick cistern with a hand pump, a small shed whose gutters lead into the tanks, watering cans and green flower beds around
```

## Bild 2 von 2 (Bogen 23)
Reihenfolge: Busbahnhof, Froschteich, Luftmessstation, Energieberatung

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
The buildings are big and generous: each one fills most of its plot, only a narrow green strip stays free along the edges. Parks, forests and fields fill the whole plot.
Each building stands on its own square plot, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds are drawn at exactly the same size in the picture; on plots with more tiles everything is drawn smaller and with more detail.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left (plot of 3x3 tiles): small-town bus station from the early 1980s, long platform roof with curved concrete beams, two old cream and red city buses at the stops, a waiting hall with a big clock without numbers, benches and trees
2. top right (plot of 3x3 tiles): natural frog pond biotope with reeds, water lilies, a wooden boardwalk and a small lookout hide, wildflower meadow, willow trees and a pile of dead wood for insects
3. bottom left (plot of 2x2 tiles): 1980s air quality monitoring station: a white container cabin with intake pipes and round filter heads on the roof, a slim lattice mast with a wind vane and anemometer, a warning lamp, lawn and a small gravel path
4. bottom right (plot of 2x2 tiles): friendly energy advice centre in a renovated townhouse, half of the front wall opened to show thick insulation layers, new double-glazed windows, a small model boiler and radiators in the shop window, bench and flower tubs
```

## Metadaten
Preis ist der Grundpreis 1980. Alle laufen von allein, brauchen keine Erfindung und kein Material.

| id | Name | Art | ab | Größe | Preis | Bauzeit | Einnahmen je Monat | Arbeitsplätze | Wirkung |
|---|---|---|---|---|---|---|---|---|---|
| radwerkstatt | Fahrrad-Werkstatt | Umwelt und Verkehr | 1980 | 2x2 | 2500 € | 25 Tage | 50 € | 4 | CO2 -2 t, Feinstaub -1 µg |
| schrebergarten | Schrebergärten | Freizeit | 1980 | 3x3 | 3500 € | 35 Tage | 30 € | 1 | Zufriedenheit +1 |
| baeckerei | Dorfbäckerei | Einkaufen | 1980 | 2x2 | 4000 € | 40 Tage | 80 € | 6 | CO2 -1 t |
| milchhof | Milchhof mit Pfandflaschen | Versorgung | 1981 | 2x2 | 5500 € | 55 Tage | 108 € | 8 | Restmüll -9 kg |
| flohmarkt | Flohmarkt | Freizeit | 1981 | 2x2 | 3000 € | 30 Tage | 58 € | 3 | Restmüll -7 kg, Zufriedenheit +1 |
| zisterne | Regenwasser-Speicher | Versorgung | 1981 | 2x2 | 4500 € | 45 Tage | 37 € | 1 | Wasser +4 % |
| busbahnhof | Busbahnhof | Umwelt und Verkehr | 1982 | 3x3 | 9000 € | 90 Tage | 150 € | 20 | CO2 -5 t, Feinstaub -4 µg |
| froschteich | Froschteich | Freizeit | 1982 | 3x3 | 3500 € | 35 Tage | 0 € | 1 | Zufriedenheit +1 |
| luftmess | Luftmessstation | Umwelt und Verkehr | 1983 | 2x2 | 6000 € | 60 Tage | 50 € | 3 | Zufriedenheit +1 |
| energieberatung | Energieberatung | Energie | 1984 | 2x2 | 7000 € | 70 Tage | 70 € | 5 | CO2 -4 t |
| fischzucht | Fischzucht | Versorgung | 1982 | 3x3 | 6000 € | 60 Tage | 90 € | 3 | CO2 -1 t, Fische für den Fluss kosten die Hälfte |
| dachgartenblock | Wohnblock mit Dachgarten | Wohnen | 1980 | 3x3 | 22000 € | 220 Tage | 330 € | 0 | Wohnungen für 100 Menschen, Wasser +2 % |

## Text auf der Baukarte

- **Fahrrad-Werkstatt:** Reparieren statt wegwerfen: Ein Rad, das fährt, spart viele Autofahrten.
- **Schrebergärten:** Eigenes Gemüse und ein Platz im Grünen: Gärten kühlen die Stadt, und viele Tiere leben dort.
- **Dorfbäckerei:** Brot mit Mehl vom Hof nebenan: kurze Wege, und die Leute kommen zu Fuß.
- **Milchhof mit Pfandflaschen:** Eine Pfandflasche aus Glas wird bis zu 50-mal neu gefüllt. Das spart viel Müll.
- **Flohmarkt:** Was du nicht mehr brauchst, freut jemand anderen. Gebrauchtes muss niemand neu herstellen.
- **Regenwasser-Speicher:** Regen gießt die Gärten. So bleibt mehr sauberes Grundwasser zum Trinken.
- **Busbahnhof:** Ein voller Bus ersetzt viele Autos. So kommt je Person weniger CO2 in die Luft.
- **Froschteich:** Ein Zuhause für Frösche, Libellen und Vögel. Je mehr Arten, desto gesünder ist die Natur.
- **Luftmessstation:** Sie misst den Dreck in der Luft und warnt bei Smog. Sauber machen müssen ihn andere.
- **Energieberatung:** Hier lernen die Leute, dicht zu machen und weniger zu heizen. Das spart Kohle und Geld.

- **Fischzucht:** Karpfen leben hier vor allem von dem, was im Teich wächst: Wasserflöhe und Larven. Im Nebenbecken wachsen junge Fische für unseren Fluss. (Bild-Prompt: docs/gebaeude_prompts.md, fischzucht_1.png)
- **Wohnblock mit Dachgarten:** Auf dem Dach wachsen Gemüse und Blumen. Die Erde dort saugt Regen auf, und im Sommer kühlen die Pflanzen. (Bild-Prompt: docs/gebaeude_prompts.md, dachgartenblock_1.png)

## Einzelne Beschreibungen (falls du ein Gebäude allein erzeugen willst)

- **Fahrrad-Werkstatt** (`assets/gebaeude_roh/radwerkstatt_1.png`, 2x2): small 1980s bicycle repair workshop, brick shed with a wide open wooden gate and a workbench inside, old bicycles leaning at a rack, spare wheels on the wall, an air pump and a wooden tool cart in the yard
- **Schrebergärten** (`assets/gebaeude_roh/schrebergarten_1.png`, 3x3): allotment garden colony with four small plots, tiny colourful wooden garden huts, vegetable beds, bean poles, apple trees, rain barrels, a compost heap and narrow gravel paths
- **Dorfbäckerei** (`assets/gebaeude_roh/baeckerei_1.png`, 2x2): cosy small-town bakery from around 1980, half-timbered house with a brick oven chimney, big shop window full of bread, striped awning, flour sacks and a delivery bicycle with a basket in front
- **Milchhof mit Pfandflaschen** (`assets/gebaeude_roh/milchhof_1.png`, 2x2): small dairy with a white tiled building and a round silver milk tank, stacks of crates with glass milk bottles, metal milk churns on a wooden ramp and an old small milk truck
- **Flohmarkt** (`assets/gebaeude_roh/flohmarkt_1.png`, 2x2): open-air flea market on a cobbled square, six wooden stalls with colourful cloth roofs, second-hand books, toys, lamps, chairs and clothes racks, a big tree in the middle
- **Regenwasser-Speicher** (`assets/gebaeude_roh/zisterne_1.png`, 2x2): rainwater storage station: a large round wooden water tank and a low brick cistern with a hand pump, a small shed whose gutters lead into the tanks, watering cans and green flower beds around
- **Busbahnhof** (`assets/gebaeude_roh/busbahnhof_1.png`, 3x3): small-town bus station from the early 1980s, long platform roof with curved concrete beams, two old cream and red city buses at the stops, a waiting hall with a big clock without numbers, benches and trees
- **Froschteich** (`assets/gebaeude_roh/froschteich_1.png`, 3x3): natural frog pond biotope with reeds, water lilies, a wooden boardwalk and a small lookout hide, wildflower meadow, willow trees and a pile of dead wood for insects
- **Luftmessstation** (`assets/gebaeude_roh/luftmess_1.png`, 2x2): 1980s air quality monitoring station: a white container cabin with intake pipes and round filter heads on the roof, a slim lattice mast with a wind vane and anemometer, a warning lamp, lawn and a small gravel path
- **Energieberatung** (`assets/gebaeude_roh/energieberatung_1.png`, 2x2): friendly energy advice centre in a renovated townhouse, half of the front wall opened to show thick insulation layers, new double-glazed windows, a small model boiler and radiators in the shop window, bench and flower tubs
