# Sammelbilder für Gemini

24 Bilder statt 102 einzelner: Auf jedem Bild sind mehrere Gebäude, das Spiel-Werkzeug schneidet sie auseinander.

## So geht es
1. Prompt kopieren und das Bild **Biomasse-Heizwerk** (`assets/gebaeude_roh/biomasse_1.webp`) als Stil-Vorlage mit hochladen. Wenn möglich die höchste Auflösung wählen.
2. Kurz prüfen: Anzahl richtig, Reihenfolge richtig, überall weißer Abstand, keine Schrift. Sonst neu erzeugen lassen.
3. Bild speichern und Claude die Nummer sagen, zum Beispiel „Bogen 1 fertig“.

Ablage für das Werkzeug: `assets/bogen_roh/bogen_01.png` (auch jpg oder webp), dann `python tools/bogen_schneiden.py` und `python tools/gebaeude_freistellen.py`.

## Bogen 01: Gärtnerei, Bioladen, Energiespar-Reihenhäuser, Erste Solarhäuser, Blockheizkraftwerk, Gründach-Siedlung
Größe 2x2, ab 1980. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 3:2 landscape, with exactly SIX separate isometric game buildings arranged in a grid of 3 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 2x2 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: small plant nursery with one greenhouse, rows of young trees and flower beds, a potting shed, rain barrels and a wheelbarrow
2. top center: small 1980s organic food shop in a cosy brick house with a green striped awning, wooden crates of vegetables in front, a bicycle rack and a herb garden
3. top right: row of four narrow terraced houses from the 1980s with thick insulated walls, red tiled roofs, small front gardens and rain barrels
4. bottom left: two experimental 1980s solar houses with large sloped south-facing glass fronts, solar collectors on the roof and a small greenhouse
5. bottom center: combined heat and power plant: compact brick building with a short steel chimney and pipes
6. bottom right: small housing estate with green grass roofs and gardens
```

## Bogen 02: Bio-Bauernhof, Bauernmarkt-Halle, Fahrradfabrik, Trinkwasserwerk
Größe 3x3, ab 1982. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 3x3 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: small organic farm with a farmhouse, a red barn, a vegetable field, an orchard meadow with a few cows and chickens, a small tractor
2. top right: open farmers market hall with a wooden timber roof, rows of colourful stalls with vegetables, bread and flowers, a small square with a tree
3. bottom left: friendly small bicycle factory, brick hall with saw-tooth glass roof, finished bicycles lined up outside, a loading ramp and a test track
4. bottom right: friendly waterworks with a round brick water tower, a small pump house, two covered round basins and meadows
```

## Bogen 03: Mülltrennanlage, Müllheizkraftwerk, Holzhaus-Siedlung, Obsthof mit Imkerei
Größe 3x3, ab 1991. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 3x3 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: waste sorting hall with conveyor belts, colored bins and a truck at the gate
2. top right: waste-to-energy plant with a big hall, a slim tall chimney and a garbage truck ramp
3. bottom left: eco village of five wooden houses with grass roofs around a shared garden, gravel paths, a pond and a wooden playground
4. bottom right: orchard farm with rows of blossoming apple trees, colourful wooden beehives, a small farm shop and ladders with fruit baskets
```

## Bogen 04: Altlasten-Sanierung, Natur-Kaufhaus, Sonnen-Wohnhaus, S-Bahn-Ausbau
Größe 3x3, ab 1994. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 3x3 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: soil cleanup site with excavators, white tents and piles of earth, warning fences
2. top right: two-storey eco department store with a wooden facade, large shop windows, climbing plants, flower tubs and a bicycle stand at the entrance
3. bottom left: four-storey apartment building painted warm yellow with balconies full of plants, solar collectors on the flat roof and a green courtyard
4. bottom right: commuter rail station with red train, platform roof and overhead wires
```

## Bogen 05: Altbau-Dämmung, Solardach-Programm, Biogasanlage, Pelletheizwerk, Erdwärme-Heizwerk, Emissionshandel-Büro
Größe 2x2, ab 1995. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 3:2 landscape, with exactly SIX separate isometric game buildings arranged in a grid of 3 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 2x2 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: old brick house wrapped in scaffolding getting new insulation, workers' materials
2. top center: row of town houses with dark blue solar panels on every roof
3. top right: biogas plant with two green domed fermenter tanks, a corn silage heap and pipes
4. bottom left: wood pellet heating plant with a tall silo, a small hall and a pellet truck
5. bottom center: geothermal heating station: small drilling tower next to a low technical building
6. bottom right: small modern office building with a screen showing a falling CO2 chart
```

## Bogen 06: Solarmodul-Fabrik, Windpark, Grüner Gewerbepark, Forschungszentrum
Größe 4x4, ab 1996. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 4x4 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: modern solar panel factory, white hall with blue solar panels covering the roof and facade, stacks of finished panels, electric forklift, small office wing
2. top right: wind farm on a meadow with three tall white wind turbines, a small transformer house, a gravel path and grazing sheep
3. bottom left: green business park with four small modern office and workshop buildings, grass roofs, solar panels, trees, a shared pond and bicycle shelters
4. bottom right: green research centre, modern glass and wood buildings around a round laboratory dome, solar panels, a small test wind turbine, an experimental plant garden
```

## Bogen 07: Auwald-Renaturierung, Gas-Kombikraftwerk, Offshore-Windpark, Solarsiedlung
Größe 3x3, ab 1997. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 3x3 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: restored riverside floodplain forest with ponds, reeds, ducks and a wooden walkway
2. top right: modern gas combined-cycle power plant, grey hall, two slim chimneys, transformer yard
3. bottom left: offshore wind turbines in the sea on yellow foundations, water fills the plot
4. bottom right: solar housing estate, rows of colourful modern houses with roofs completely covered in blue solar panels, car-free path with trees in the middle
```

## Bogen 08: Windrad-Fabrik, Solar-Gewächshäuser, Grünes Einkaufszentrum, Solarturm-Kraftwerk
Größe 4x4, ab 2001. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 4x4 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: wind turbine factory, long hall with open gate, huge white rotor blades and tower segments lying in the yard, a yellow crane
2. top right: four long modern glass greenhouses full of tomatoes and salad, solar panels in between, a heat storage tank and a small packing hall
3. bottom left: green shopping centre with a glass entrance hall, living green roof, solar panels, trees in the car park, bicycle racks and a bus stop
4. bottom right: solar tower power plant, slim concrete tower with a glowing tip in the centre, circles of tilted mirrors around it, a small turbine house
```

## Bogen 09: Passivhaus-Siedlung, Solarthermie-Großanlage, Niedrigenergie-Schule, Kunststoff-Recycling-Fabrik
Größe 3x3, ab 2005. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 3x3 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: modern passive house estate, compact white houses with big windows and wooden facades
2. top right: large field of solar thermal collectors with a round heat storage tank
3. bottom left: low-energy school building with a green roof, schoolyard and solar panels
4. bottom right: plastic recycling factory, hall with green stripes, bales of colourful pressed bottles, conveyor belt leading into the building, silos with granulate
```

## Bogen 10: Biodiesel-Tankstelle, Reparatur- und Second-Hand-Haus, Car-Sharing-Zentrale, Stadtgarten-Netz, Bürger-Solardächer, Plusenergie-Häuser
Größe 2x2, ab 2006. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 3:2 landscape, with exactly SIX separate isometric game buildings arranged in a grid of 3 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 2x2 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: small filling station with green pumps and a yellow rapeseed field behind
2. top center: repair cafe and second-hand shop in a renovated brick house, open workshop door with tools, used furniture and bicycles outside, colourful bunting
3. top right: car sharing station with three small colorful cars and a charging sign
4. bottom left: urban garden with raised beds, a greenhouse, tool shed and sunflowers
5. bottom center: neighborhood houses with solar roofs and a small community info board
6. bottom right: two modern plus-energy houses with large sloped solar roofs, wooden facade, electric car at a charging point and a small garden
```

## Bogen 11: Solarpark, Pumpspeicher-Kraftwerk, E-Auto-Werk, Klima-Gewerbepark
Größe 4x4, ab 2008. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 4x4 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: large solar park with many rows of solar panels on a green meadow, sheep grazing
2. top right: pumped storage power plant: upper lake on a hill, pipeline down to a turbine house
3. bottom left: electric car factory, large bright hall with solar roof, rows of colourful small electric cars outside, charging stations and trees
4. bottom right: climate-neutral business park, curved glass office buildings with vertical gardens, small wind turbines, solar carports and a water channel
```

## Bogen 12: Smart-Grid-Quartier, Bike-Sharing-Netz, LED-Straßenbeleuchtung, Unverpackt-Laden, Klimaschutz-Zentrale, Holz-Hochhaus
Größe 2x2, ab 2012. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 3:2 landscape, with exactly SIX separate isometric game buildings arranged in a grid of 3 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 2x2 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: modern quarter control station with antennas, a battery container and cables
2. top center: bike sharing station with a row of identical green rental bikes
3. top right: street corner with modern LED street lamps and a small control box
4. bottom left: zero-waste shop with big windows showing glass dispensers of grains, wooden sign board without text, potted plants and cargo bike in front
5. bottom center: modern climate office with glass facade, green roof and a big wall screen
6. bottom right: ten-storey wooden high-rise apartment tower with timber facade, plants on all balconies and a small green square in front
```

## Bogen 13: Wärmepumpen-Siedlung, Fisch-und-Gemüse-Farm, Windpark-Repowering, Wasserstoff-Anlage
Größe 3x3, ab 2013. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 3x3 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: modern housing estate with heat pump units beside every house
2. top right: aquaponics farm, glass hall with large round fish tanks below and green vegetable racks above, water pipes, solar roof
3. bottom left: two giant modern wind turbines replacing old small ones (stumps visible)
4. bottom right: hydrogen plant with electrolyzer halls, white spherical tanks and pipelines
```

## Bogen 14: Batteriespeicher, Biomethan-Anlage, Fassadenbegrünung, E-Ladepark, H2-Tankstelle, Mini-Wald-Netz
Größe 2x2, ab 2016. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 3:2 landscape, with exactly SIX separate isometric game buildings arranged in a grid of 3 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 2x2 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: battery storage park: rows of white battery containers and a transformer
2. top center: biomethane upgrading plant with tall gas columns, domed tanks and pipes
3. top right: city building completely covered in green climbing plants and balcony gardens
4. bottom left: electric car charging park with canopy roof, solar panels and many chargers
5. bottom center: hydrogen filling station with blue H2 sign and a modern canopy
6. bottom right: tiny dense mini forest patch with a wooden fence and an info sign
```

## Bogen 15: Shopping-Center mit Dachpark, Batteriefabrik, Stadtwald, Agri-PV-Feld
Größe 4x4, ab 2017. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 4x4 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: shopping mall with a large public park on its roof, trees, playground and cafe on top, glass facade and green walls, tram stop in front
2. top right: battery factory, long white and green hall with solar roof, rows of large battery containers, two small wind turbines, electric truck
3. bottom left: young city forest with mixed trees, paths, benches and a small lookout tower
4. bottom right: farm field with raised solar panels on stilts, crops growing underneath
```

## Bogen 16: Großwärmepumpe-Fernwärme, Mehrgenerationen-Klimahaus, Riesen-Windrad, Wärmepumpen-Fabrik
Größe 3x3, ab 2021. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 3x3 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: large heat pump plant at a river with big pipes and a modern technical hall
2. top right: multi-generation climate house, U-shaped wooden building with green roof around a garden courtyard, playground, raised beds and benches
3. bottom left: one gigantic modern wind turbine with a wide tower base, seen completely with all rotor blades, small service building and wildflower meadow
4. bottom right: heat pump factory, modern hall with wooden and white facade, finished heat pump units on pallets, green roof with solar panels
```

## Bogen 17: Wärmespeicher-Großanlage, CO2-Filteranlage, Algen-Bioreaktor-Fassade, Häuser aus dem 3D-Drucker, CO2-Untergrundspeicher, Vertikal-Farm-Hochhaus
Größe 2x2, ab 2023. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 3:2 landscape, with exactly SIX separate isometric game buildings arranged in a grid of 3 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 2x2 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: huge round insulated heat storage tower with a small pump house
2. top center: direct air capture plant: wall of large fans in a modern frame
3. top right: modern building with green glowing algae bioreactor panels on the facade
4. bottom left: two futuristic round 3D-printed clay houses with layered walls, domed green roofs, round windows and a small garden
5. bottom center: CO2 storage site: injection well head, pipes going into the ground, control hut
6. bottom right: tall glass vertical farm tower with green plants on every floor
```

## Bogen 18: Holz-Modulhäuser, Batterie-Recycling-Werk, Null-Müll-Kaufhaus, Solar-Carport-Park
Größe 3x3, ab 2024. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 3x3 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: modern modular housing made of stacked wooden boxes in different pastel colours, roof gardens, solar panels and shared terraces
2. top right: modern battery recycling factory, clean white halls, sorting area, trucks
3. bottom left: zero-waste department store made from reused bricks and windows, glass atrium, rooftop greenhouse, exchange stalls on the forecourt
4. bottom right: large parking lot fully covered with solar carport roofs
```

## Bogen 19: Grünes Logistikzentrum, Wasserstoff-Stahlwerk, Wind-Sonne-Speicher-Kraftwerk, Shopping-Garten
Größe 4x4, ab 2026. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 4x4 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: green logistics centre, large hall with grass roof and solar panels, electric delivery vans at loading docks, cargo bikes and a small train track
2. top right: modern green steel works with hydrogen tanks, blast furnace without smoke
3. bottom left: hybrid power plant with two wind turbines, a field of solar panels and rows of white battery containers next to a small control building
4. bottom right: shopping garden under a large transparent dome, small shops between palm trees and flowers, curved walkways, solar glass panels
```

## Bogen 20: Kreislauf-Fabrik, Moor-Renaturierung, Geothermie-Kraftwerk, Vertikaler Wald
Größe 3x3, ab 2027. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 3x3 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: circular economy factory with green roof, recycling loop symbol made of pipes
2. top right: restored wet moor with water pools, cotton grass, birch trees and a boardwalk
3. bottom left: geothermal power plant with steam rising from cooling units, drill tower
4. bottom right: vertical forest, two residential towers with trees and bushes growing on every balcony, small park with a pond at the foot
```

## Bogen 21: CO2-Baustoff-Fabrik, Höhenwind-Kraftwerk, Solar-Meerwasser-Entsalzung, Autonomes ÖPNV-Zentrum
Größe 3x3, ab 2032. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly FOUR separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 3x3 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: futuristic factory turning CO2 into bricks, rows of round air intake fans, glass pipes, stacks of light grey bricks, green facade
2. top right: high-altitude wind power station, round landing platform with a winch house and a large white power kite with small rotors on a tether above it
3. bottom left: solar seawater desalination plant at the coast with solar mirrors and white tanks
4. bottom right: autonomous public transport hub with small self-driving shuttles and glass roof
```

## Bogen 22: Supraleiter-Stromtrasse, Smart-City-Zentrale
Größe 2x2, ab 2033. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, wide landscape, with exactly TWO separate isometric game buildings arranged in a grid of 2 columns and 1 row.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 2x2 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. left: futuristic superconducting power line: silver tube on pylons crossing a field
2. right: futuristic city control center with glass dome, antennas and green terraces
```

## Bogen 23: Fusionskraftwerk, Klimaneutrales Stadtviertel, Weltraum-Solar-Empfang
Größe 4x4, ab 2034. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly THREE separate isometric game buildings arranged in a grid of 2 columns and 2 rows.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 4x4 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. top left: futuristic fusion power plant with a round dome reactor, glowing blue, clean campus
2. top right: climate-neutral city quarter with several curved green-roof buildings, rooftop gardens, solar facades, a car-free plaza with trees and a small tram
3. bottom left: space solar receiving station: big field of antennas pointing to the sky
```

## Bogen 24: Bürger-Energie-Insel
Größe 3x3, ab 2039. Reihenfolge: von links nach rechts, oben zuerst.

```
One image, 1:1 square, with exactly ONE separate isometric game buildings arranged in a grid of 1 columns and 1 row.
Use the uploaded picture only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for every building: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building stands on its own square plot of 3x3 isometric tiles, shown as a diamond with grass and paths, a low wooden fence along the two front edges and a low dense green hedge (no fence) along the two back edges. All diamonds have exactly the same size.
Very important: wide empty pure white space between all buildings and around them. Nothing touches or overlaps, no shadow reaches a neighbour.
Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. center: community energy island in a lake with small wind turbine, solar and a jetty
```
