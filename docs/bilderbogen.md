# Sammelbilder für Gemini

23 Bilder statt 130 einzelner: Auf jedem Bild sind mehrere Gebäude, das Spiel-Werkzeug schneidet sie auseinander.

## So geht es
1. Prompt kopieren und das Bild **Biomasse-Heizwerk** (`assets/gebaeude_roh/biomasse_1.webp`) als Stil-Vorlage mit hochladen. Wenn möglich die höchste Auflösung wählen.
2. Kurz prüfen: Anzahl richtig, Reihenfolge richtig, überall weißer Abstand, keine Schrift. Sonst neu erzeugen lassen.
3. Bild speichern und Claude die Nummer sagen, zum Beispiel „Bogen 1 fertig“.

Ablage für das Werkzeug: `assets/bogen_roh/bogen_01.png` (auch jpg oder webp), dann `python tools/bogen_schneiden.py` und `python tools/gebaeude_freistellen.py`.

## Bogen 01: Gärtnerei, Bioladen, Energiespar-Reihenhäuser, Erste Solarhäuser, Blockheizkraftwerk, Gründach-Siedlung
Ab 1980. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 3x3 tiles): small plant nursery with one greenhouse, rows of young trees and flower beds, a potting shed, rain barrels and a wheelbarrow
2. top center (plot of 2x2 tiles): small 1980s organic food shop in a cosy brick house with a green striped awning, wooden crates of vegetables in front, a bicycle rack and a herb garden
3. top right (plot of 3x3 tiles): row of four narrow terraced houses from the 1980s with thick insulated walls, red tiled roofs, small front gardens and rain barrels
4. bottom left (plot of 2x2 tiles): two experimental 1980s solar houses with large sloped south-facing glass fronts, solar collectors on the roof and a small greenhouse
5. bottom center (plot of 2x2 tiles): combined heat and power plant: compact brick building with a short steel chimney and pipes
6. bottom right (plot of 3x3 tiles): small housing estate with green grass roofs and gardens
```

## Bogen 02: Bio-Bauernhof, Bauernmarkt-Halle, Fahrradfabrik, Trinkwasserwerk
Ab 1982. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 4x4 tiles): small organic farm with a farmhouse, a red barn, a vegetable field, an orchard meadow with a few cows and chickens, a small tractor
2. top right (plot of 3x3 tiles): open farmers market hall with a wooden timber roof, rows of colourful stalls with vegetables, bread and flowers, a small square with a tree
3. bottom left (plot of 4x4 tiles): friendly small bicycle factory, brick hall with saw-tooth glass roof, finished bicycles lined up outside, a loading ramp and a test track
4. bottom right (plot of 2x2 tiles): friendly waterworks with a round brick water tower, a small pump house, two covered round basins and meadows
```

## Bogen 03: Mülltrennanlage, Müllheizkraftwerk, Holzhaus-Siedlung, Obsthof mit Imkerei
Ab 1991. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 3x3 tiles): waste sorting hall with conveyor belts, colored bins and a truck at the gate
2. top right (plot of 4x4 tiles): waste-to-energy plant with a big hall, a slim tall chimney and a garbage truck ramp
3. bottom left (plot of 4x4 tiles): eco village of five wooden houses with grass roofs around a shared garden, gravel paths, a pond and a wooden playground
4. bottom right (plot of 4x4 tiles): orchard farm with rows of blossoming apple trees, colourful wooden beehives, a small farm shop and ladders with fruit baskets
```

## Bogen 04: Altlasten-Sanierung, Natur-Kaufhaus, Sonnen-Wohnhaus, S-Bahn-Ausbau, Auwald-Renaturierung, Gas-Kombikraftwerk
Ab 1994. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 4x4 tiles): soil cleanup site with excavators, white tents and piles of earth, warning fences
2. top center (plot of 3x3 tiles): two-storey eco department store with a wooden facade, large shop windows, climbing plants, flower tubs and a bicycle stand at the entrance
3. top right (plot of 2x2 tiles): four-storey apartment building painted warm yellow with balconies full of plants, solar collectors on the flat roof and a green courtyard
4. bottom left (plot of 5x5 tiles): commuter rail station with red train, platform roof and overhead wires
5. bottom center (plot of 5x5 tiles): restored riverside floodplain forest with ponds, reeds, ducks and a wooden walkway
6. bottom right (plot of 4x4 tiles): modern gas combined-cycle power plant, grey hall, two slim chimneys, transformer yard
```

## Bogen 05: Altbau-Dämmung, Solardach-Programm, Biogasanlage, Pelletheizwerk, Erdwärme-Heizwerk, Emissionshandel-Büro
Ab 1995. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 2x2 tiles): old brick house wrapped in scaffolding getting new insulation, workers' materials
2. top center (plot of 3x3 tiles): row of town houses with dark blue solar panels on every roof
3. top right (plot of 3x3 tiles): biogas plant with two green domed fermenter tanks, a corn silage heap and pipes
4. bottom left (plot of 2x2 tiles): wood pellet heating plant with a tall silo, a small hall and a pellet truck
5. bottom center (plot of 2x2 tiles): geothermal heating station: small drilling tower next to a low technical building
6. bottom right (plot of 2x2 tiles): small modern office building with a screen showing a falling CO2 chart
```

## Bogen 06: Solarmodul-Fabrik, Windpark, Grüner Gewerbepark, Forschungszentrum, Windrad-Fabrik, Solar-Gewächshäuser
Ab 2000. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 4x4 tiles): modern solar panel factory, white hall with blue solar panels covering the roof and facade, stacks of finished panels, electric forklift, small office wing
2. top center (plot of 6x6 tiles): wind farm on a meadow with three tall white wind turbines, a small transformer house, a gravel path and grazing sheep
3. top right (plot of 6x6 tiles): green business park with four small modern office and workshop buildings, grass roofs, solar panels, trees, a shared pond and bicycle shelters
4. bottom left (plot of 4x4 tiles): green research centre, modern glass and wood buildings around a round laboratory dome, solar panels, a small test wind turbine, an experimental plant garden
5. bottom center (plot of 5x5 tiles): wind turbine factory, long hall with open gate, huge white rotor blades and tower segments lying in the yard, a yellow crane
6. bottom right (plot of 3x3 tiles): four long modern glass greenhouses full of tomatoes and salad, solar panels in between, a heat storage tank and a small packing hall
```

## Bogen 07: Offshore-Windpark, Solarsiedlung, Passivhaus-Siedlung, Solarthermie-Großanlage, Niedrigenergie-Schule, Kunststoff-Recycling-Fabrik
Ab 2003. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 4x4 tiles): offshore wind turbines in the sea on yellow foundations, water fills the plot
2. top center (plot of 4x4 tiles): solar housing estate, rows of colourful modern houses with roofs completely covered in blue solar panels, car-free path with trees in the middle
3. top right (plot of 4x4 tiles): modern passive house estate, compact white houses with big windows and wooden facades
4. bottom left (plot of 3x3 tiles): large field of solar thermal collectors with a round heat storage tank
5. bottom center (plot of 3x3 tiles): low-energy school building with a green roof, schoolyard and solar panels
6. bottom right (plot of 3x3 tiles): plastic recycling factory, hall with green stripes, bales of colourful pressed bottles, conveyor belt leading into the building, silos with granulate
```

## Bogen 08: Grünes Einkaufszentrum, Solarturm-Kraftwerk, Solarpark, Pumpspeicher-Kraftwerk, E-Auto-Werk, Klima-Gewerbepark
Ab 2004. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 6x6 tiles): green shopping centre with a glass entrance hall, living green roof, solar panels, trees in the car park, bicycle racks and a bus stop
2. top center (plot of 5x5 tiles): solar tower power plant, slim concrete tower with a glowing tip in the centre, circles of tilted mirrors around it, a small turbine house
3. top right (plot of 5x5 tiles): large solar park with many rows of solar panels on a green meadow, sheep grazing
4. bottom left (plot of 4x4 tiles): pumped storage power plant: upper lake on a hill, pipeline down to a turbine house
5. bottom center (plot of 5x5 tiles): electric car factory, large bright hall with solar roof, rows of colourful small electric cars outside, charging stations and trees
6. bottom right (plot of 5x5 tiles): climate-neutral business park, curved glass office buildings with vertical gardens, small wind turbines, solar carports and a water channel
```

## Bogen 09: Biodiesel-Tankstelle, Reparatur- und Second-Hand-Haus, Car-Sharing-Zentrale, Stadtgarten-Netz, Bürger-Solardächer, Plusenergie-Häuser
Ab 2006. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 2x2 tiles): small filling station with green pumps and a yellow rapeseed field behind
2. top center (plot of 2x2 tiles): repair cafe and second-hand shop in a renovated brick house, open workshop door with tools, used furniture and bicycles outside, colourful bunting
3. top right (plot of 2x2 tiles): car sharing station with three small colorful cars and a charging sign
4. bottom left (plot of 2x2 tiles): urban garden with raised beds, a greenhouse, tool shed and sunflowers
5. bottom center (plot of 2x2 tiles): neighborhood houses with solar roofs and a small community info board
6. bottom right (plot of 2x2 tiles): two modern plus-energy houses with large sloped solar roofs, wooden facade, electric car at a charging point and a small garden
```

## Bogen 10: Smart-Grid-Quartier, Bike-Sharing-Netz, LED-Straßenbeleuchtung, Unverpackt-Laden, Klimaschutz-Zentrale, Holz-Hochhaus
Ab 2012. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 2x2 tiles): modern quarter control station with antennas, a battery container and cables
2. top center (plot of 2x2 tiles): bike sharing station with a row of identical green rental bikes
3. top right (plot of 2x2 tiles): street corner with modern LED street lamps and a small control box
4. bottom left (plot of 2x2 tiles): zero-waste shop with big windows showing glass dispensers of grains, wooden sign board without text, potted plants and cargo bike in front
5. bottom center (plot of 2x2 tiles): modern climate office with glass facade, green roof and a big wall screen
6. bottom right (plot of 2x2 tiles): ten-storey wooden high-rise apartment tower with timber facade, plants on all balconies and a small green square in front
```

## Bogen 11: Wärmepumpen-Siedlung, Fisch-und-Gemüse-Farm, Windpark-Repowering, Wasserstoff-Anlage, Großwärmepumpe-Fernwärme, Mehrgenerationen-Klimahaus
Ab 2013. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 4x4 tiles): modern housing estate with heat pump units beside every house
2. top center (plot of 3x3 tiles): aquaponics farm, glass hall with large round fish tanks below and green vegetable racks above, water pipes, solar roof
3. top right (plot of 3x3 tiles): two giant modern wind turbines replacing old small ones (stumps visible)
4. bottom left (plot of 3x3 tiles): hydrogen plant with electrolyzer halls, white spherical tanks and pipelines
5. bottom center (plot of 3x3 tiles): large heat pump plant at a river with big pipes and a modern technical hall
6. bottom right (plot of 4x4 tiles): multi-generation climate house, U-shaped wooden building with green roof around a garden courtyard, playground, raised beds and benches
```

## Bogen 12: Batteriespeicher, Biomethan-Anlage, Fassadenbegrünung, E-Ladepark, H2-Tankstelle, Mini-Wald-Netz
Ab 2016. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 3x3 tiles): battery storage park: rows of white battery containers and a transformer
2. top center (plot of 2x2 tiles): biomethane upgrading plant with tall gas columns, domed tanks and pipes
3. top right (plot of 2x2 tiles): city building completely covered in green climbing plants and balcony gardens
4. bottom left (plot of 3x3 tiles): electric car charging park with canopy roof, solar panels and many chargers
5. bottom center (plot of 2x2 tiles): hydrogen filling station with blue H2 sign and a modern canopy
6. bottom right (plot of 2x2 tiles): tiny dense mini forest patch with a wooden fence and an info sign
```

## Bogen 13: Shopping-Center mit Dachpark, Batteriefabrik, Stadtwald, Agri-PV-Feld, Grünes Logistikzentrum, Wasserstoff-Stahlwerk
Ab 2017. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 6x6 tiles): shopping mall with a large public park on its roof, trees, playground and cafe on top, glass facade and green walls, tram stop in front
2. top center (plot of 5x5 tiles): battery factory, long white and green hall with solar roof, rows of large battery containers, two small wind turbines, electric truck
3. top right (plot of 5x5 tiles): young city forest with mixed trees, paths, benches and a small lookout tower
4. bottom left (plot of 5x5 tiles): farm field with raised solar panels on stilts, crops growing underneath
5. bottom center (plot of 6x6 tiles): green logistics centre, large hall with grass roof and solar panels, electric delivery vans at loading docks, cargo bikes and a small train track
6. bottom right (plot of 5x5 tiles): modern green steel works with hydrogen tanks, blast furnace without smoke
```

## Bogen 14: Riesen-Windrad, Wärmepumpen-Fabrik, Holz-Modulhäuser, Batterie-Recycling-Werk, Null-Müll-Kaufhaus, Solar-Carport-Park
Ab 2022. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 3x3 tiles): one gigantic modern wind turbine with a wide tower base, seen completely with all rotor blades, small service building and wildflower meadow
2. top center (plot of 3x3 tiles): heat pump factory, modern hall with wooden and white facade, finished heat pump units on pallets, green roof with solar panels
3. top right (plot of 3x3 tiles): modern modular housing made of stacked wooden boxes in different pastel colours, roof gardens, solar panels and shared terraces
4. bottom left (plot of 3x3 tiles): modern battery recycling factory, clean white halls, sorting area, trucks
5. bottom center (plot of 4x4 tiles): zero-waste department store made from reused bricks and windows, glass atrium, rooftop greenhouse, exchange stalls on the forecourt
6. bottom right (plot of 3x3 tiles): large parking lot fully covered with solar carport roofs
```

## Bogen 15: Wärmespeicher-Großanlage, CO2-Filteranlage, Algen-Bioreaktor-Fassade, Häuser aus dem 3D-Drucker, CO2-Untergrundspeicher, Vertikal-Farm-Hochhaus
Ab 2023. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 2x2 tiles): huge round insulated heat storage tower with a small pump house
2. top center (plot of 2x2 tiles): direct air capture plant: wall of large fans in a modern frame
3. top right (plot of 2x2 tiles): modern building with green glowing algae bioreactor panels on the facade
4. bottom left (plot of 2x2 tiles): two futuristic round 3D-printed clay houses with layered walls, domed green roofs, round windows and a small garden
5. bottom center (plot of 2x2 tiles): CO2 storage site: injection well head, pipes going into the ground, control hut
6. bottom right (plot of 3x3 tiles): tall glass vertical farm tower with green plants on every floor
```

## Bogen 16: Kreislauf-Fabrik, Moor-Renaturierung, Geothermie-Kraftwerk, Vertikaler Wald, CO2-Baustoff-Fabrik, Höhenwind-Kraftwerk
Ab 2027. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 4x4 tiles): circular economy factory with green roof, recycling loop symbol made of pipes
2. top center (plot of 3x3 tiles): restored wet moor with water pools, cotton grass, birch trees and a boardwalk
3. top right (plot of 3x3 tiles): geothermal power plant with steam rising from cooling units, drill tower
4. bottom left (plot of 4x4 tiles): vertical forest, two residential towers with trees and bushes growing on every balcony, small park with a pond at the foot
5. bottom center (plot of 3x3 tiles): futuristic factory turning CO2 into bricks, rows of round air intake fans, glass pipes, stacks of light grey bricks, green facade
6. bottom right (plot of 3x3 tiles): high-altitude wind power station, round landing platform with a winch house and a large white power kite with small rotors on a tether above it
```

## Bogen 17: Wind-Sonne-Speicher-Kraftwerk, Shopping-Garten, Fusionskraftwerk, Klimaneutrales Stadtviertel, Weltraum-Solar-Empfang
Ab 2028. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 3:2 landscape, with exactly FIVE separate isometric game buildings arranged in a grid of 3 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
The buildings are big and generous: each one fills most of its plot, only a narrow green strip stays free along the edges. Parks, forests and fields fill the whole plot.
Each building stands on its own square plot, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds are drawn at exactly the same size in the picture; on plots with more tiles everything is drawn smaller and with more detail.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left (plot of 5x5 tiles): hybrid power plant with two wind turbines, a field of solar panels and rows of white battery containers next to a small control building
2. top center (plot of 5x5 tiles): shopping garden under a large transparent dome, small shops between palm trees and flowers, curved walkways, solar glass panels
3. top right (plot of 5x5 tiles): futuristic fusion power plant with a round dome reactor, glowing blue, clean campus
4. bottom left (plot of 6x6 tiles): climate-neutral city quarter with several curved green-roof buildings, rooftop gardens, solar facades, a car-free plaza with trees and a small tram
5. bottom center (plot of 4x4 tiles): space solar receiving station: big field of antennas pointing to the sky
```

## Bogen 18: Supraleiter-Stromtrasse, Smart-City-Zentrale, Solar-Meerwasser-Entsalzung, Autonomes ÖPNV-Zentrum, Bürger-Energie-Insel
Ab 2033. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 3:2 landscape, with exactly FIVE separate isometric game buildings arranged in a grid of 3 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
The buildings are big and generous: each one fills most of its plot, only a narrow green strip stays free along the edges. Parks, forests and fields fill the whole plot.
Each building stands on its own square plot, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds are drawn at exactly the same size in the picture; on plots with more tiles everything is drawn smaller and with more detail.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left (plot of 2x2 tiles): futuristic superconducting power line: silver tube on pylons crossing a field
2. top center (plot of 3x3 tiles): futuristic city control center with glass dome, antennas and green terraces
3. top right (plot of 4x4 tiles): solar seawater desalination plant at the coast with solar mirrors and white tanks
4. bottom left (plot of 3x3 tiles): autonomous public transport hub with small self-driving shuttles and glass roof
5. bottom center (plot of 4x4 tiles): community energy island in a lake with small wind turbine, solar and a jetty
```

## Bogen 19: Würstelbude, Gasthaus, Spielplatz, Kino, Freibad, Sportplatz
Ab 1980. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 2x2 tiles): small wooden sausage stand with a striped awning, grill with a little smoke, a few high tables and benches under a chestnut tree
2. top center (plot of 2x2 tiles): cosy two-storey traditional country inn with flower boxes, wooden shutters and a shady beer garden with tables under chestnut trees
3. top right (plot of 2x2 tiles): children's playground with a wooden climbing tower, slide, swings, sandpit and shady trees
4. bottom left (plot of 2x2 tiles): small 1980s cinema with a rounded art deco facade, a lit canopy over the entrance, blank poster frames and a ticket booth
5. bottom center (plot of 4x4 tiles): outdoor swimming pool complex with a large blue pool, a children's pool, a diving board, a slide, sunbathing lawn with parasols, changing cabins with solar collectors on the roof
6. bottom right (plot of 4x4 tiles): football pitch with goals, running track around it, small wooden grandstand and a clubhouse with a green roof
```

## Bogen 20: Bio-Restaurant, Theater, Stadtpark mit Café, Stadtbibliothek, Vergnügungspark, Eiscafé
Ab 1991. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 2x2 tiles): elegant small restaurant in a brick villa with large windows, a terrace with set tables, herb garden and climbing plants
2. top center (plot of 3x3 tiles): classic city theatre with columns, broad entrance steps, a triangular gable, red curtains behind tall windows and a small square with lanterns
3. top right (plot of 4x4 tiles): city park with large trees, a pond with a small wooden bridge, fountain, winding paths, benches, flower beds and a little glass café pavilion
4. bottom left (plot of 3x3 tiles): city library, brick building with a large glass reading room, green roof and a quiet reading garden with benches
5. bottom center (plot of 6x6 tiles): amusement park with a big ferris wheel, a wooden roller coaster, a carousel, bumper cars tent, small snack stalls, colourful flags and solar panels on the roofs
6. bottom right (plot of 2x2 tiles): small pastel-coloured ice cream parlour with a big ice cream cone sculpture on the roof, terrace with round tables and parasols
```

## Bogen 21: Tierpark, Mitmach-Museum, Kletterhalle, Konzertbühne im Park, Dachgarten-Restaurant, Solar-Erlebnisbad
Ab 2003. Reihenfolge: von links nach rechts, oben zuerst.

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
1. top left (plot of 5x5 tiles): wildlife park with natural enclosures for deer, storks, otters and donkeys, a pond, wooden viewing platforms, trees and a timber entrance house
2. top center (plot of 3x3 tiles): modern hands-on science museum with a glass cube and a white dome, a small wind turbine model and a water wheel exhibit in the garden
3. top right (plot of 3x3 tiles): climbing gym in a converted old brick factory hall, tall colourful outdoor climbing wall with grips, green roof with solar panels
4. bottom left (plot of 4x4 tiles): open-air concert stage with a curved wooden shell roof covered with solar panels, semicircular grass terraces with benches, string lights between trees
5. bottom center (plot of 2x2 tiles): modern building with a rooftop garden restaurant, glass greenhouse on the roof, vegetable beds between the tables, green facade
6. bottom right (plot of 5x5 tiles): large water park with a glass dome full of palm trees, long colourful water slides winding outside, outdoor pools and solar panels
```

## Bogen 22: Fahrrad-Werkstatt, Schrebergärten, Dorfbäckerei, Milchhof mit Pfandflaschen, Flohmarkt, Regenwasser-Speicher
Ab 1980. Reihenfolge: von links nach rechts, oben zuerst.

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

## Bogen 23: Busbahnhof, Froschteich, Luftmessstation, Energieberatung
Ab 1982. Reihenfolge: von links nach rechts, oben zuerst.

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
