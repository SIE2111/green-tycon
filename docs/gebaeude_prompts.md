# Gebäude-Bilder für Gemini (Green Tycoon)

Vorlage ist das Bild „Biomasse-Heizwerk“ (gezeichnet, isometrisch, eigenes Grundstück mit Zaun).
Jedes Gebäude steht auf einem Grundstück aus Kacheln: 1×1, 2×2, 3×3 oder 4×4.

## So gehst du vor
1. Den **Grund-Prompt** kopieren.
2. `[GRÖSSE]` und `[BESCHREIBUNG]` durch die Zeile aus der Liste unten ersetzen.
3. Bild in Downloads speichern und Claude sagen, welches Gebäude es ist (Datei wird `<id>_1.png`).
4. Tipp: Das Biomasse-Bild jedes Mal als Stil-Vorlage mit hochladen. Dann bleiben alle Bilder einheitlich.

**Schneller:** mehrere Gebäude auf einem Bild, fertige Prompts in `docs/bilderbogen.md`.

## Grund-Prompt (immer gleich lassen)

```
Isometric game building illustration, hand-drawn ink outlines with soft watercolor and
gouache shading, slightly weathered, detailed but readable, style of a classic city
building game. Camera: true isometric 2:1 view from the south, 30 degrees from above,
light from the upper left, soft shadow to the lower right.
The building stands on its own square plot of [GRÖSSE] isometric tiles, the plot is a
diamond shape with grass, paths and a low fence along the edges, the plot fills the
full image width. Nothing outside the plot.
Plain pure white background, no text, no labels, no logo, no border, no people.
Square image 1024x1024, plot centered, bottom tip of the diamond close to the lower edge.
Building: [BESCHREIBUNG]
```

## Ausbaustufen: nur 1 Bild pro Gebäude!
Die Stufen 2 bis 4 erzeugt das Spiel selbst: frischere Farben, weniger Rauch, Bäume (ab Stufe 2),
Solarmodule (ab Stufe 3), Hecke und mehr Grün (Stufe 4).
- **Jedes Gebäude:** nur `<id>_1.png` erzeugen.
- **Nur die alten Dreckschleudern** (`kohlekraftwerk`, `alte_fabrik`, `gewerbehalle`): zusätzlich `<id>_4.png`
  = die komplett umgebaute, saubere Version (wird nach „Umbauen“ gezeigt).
- Ein eigenes Bild für Stufe 2 oder 3 ist möglich, aber nicht nötig.

Prompt für die saubere Version (`_4`): Stufe-1-Bild bei Gemini hochladen, dann:
```
Use the uploaded image only as a reference for camera angle, plot size and drawing style.
Same isometric view, same square plot, plain pure white background, no text.
Redraw the site completely transformed into a clean green version of the year 2040:
[UMBAU]
Many trees and green areas, solar panels on all roofs, no smoke, no coal, bright friendly colors.
```
| id | UMBAU |
|---|---|
| kohlekraftwerk | the cooling towers are now covered in green plants and used as a climbing park, the turbine hall is a modern battery storage and hydrogen plant with glass roof, the smokestack is gone |
| alte_fabrik | the old brick hall is a modern recycling and innovation center with glass extensions, green roofs and a small wind turbine, one chimney kept as a monument with plants |
| gewerbehalle | the warehouse is a bright e-mobility hub with solar canopy, charging stations and electric delivery vans |

### Deko-Bilder für die Stufen (einmalig, gelten für alle Gebäude)
Wie Landschaftsobjekte (Teil D), speichern in `assets/landschaft_roh/`:
`baum_laub`, `baum_nadel` (stehen schon in Teil D) und zusätzlich:
| id | Größe | Beschreibung |
|---|---|---|
| anbau_solar | 1x1 | one short row of three tilted solar panels on metal stands on grass |
| hecke | 1x1 | a short straight green hedge with a few flowers |

Größen: `1x1` = klein (Kiosk, Station), `2x2` = normal (wie Biomasse-Bild), `3x3` = groß (Kraftwerk), `4x4` = sehr groß (Park, Werk). Einkaufszentren, Gewerbeparks und Stadtviertel sind bis 6x6 groß; gültig ist immer die Größe in `docs/bauwerke.md`.

---

## A. Bestehende Wahrzeichen von Smogville
Am Ende der Beschreibung ergänzen: `dirty, grey soot, smoggy, 1980s industrial town`.

| id | Größe | Beschreibung |
|---|---|---|
| dom | 3x3 | large gothic cathedral with two pointed towers, dark slate roof, stained glass windows, small square in front |
| rathaus | 2x2 | old brick town hall with a clock tower, slate roof, wide stairs at the entrance |
| brunnen_alt | 1x1 | round stone fountain on a cobblestone square with benches and street lamps |
| alte_fabrik | 3x3 | old red-brick factory hall with two tall brick chimneys, sawtooth roof, rails and crates in the yard |
| kohlekraftwerk | 4x4 | coal power plant with two big cooling towers, a tall smokestack, coal heaps and a conveyor belt |
| wohnblock_west | 3x3 | block of old brick tenement houses with steep roofs, shops on the ground floor, laundry on balconies |
| wohnblock_ost | 3x3 | block of old narrow brick town houses with a small inner courtyard, chimneys, a corner pub with a sign |
| altstadt | 2x2 | group of narrow old town houses with steep roofs and small chimneys around a little alley |
| universitaet | 3x3 | historic university building around a courtyard, central tower with a small spire, trees in the yard |
| gewerbehalle | 3x3 | large old industrial warehouse hall with loading docks, trucks and pallets |
| studentenbude | 1x1 | narrow old town house with a small attic flat, bicycle at the door (home of the student Max) |
| laden | 1x1 | small old tool shop with a shop window full of tools and a sign above the door |
| tycoon_buero | 2x2 | pompous dark office villa of a coal baron, black iron fence, golden details, expensive black car in front |

---

## B. Neubauten (aus dem Spiel, sortiert nach Jahr)

| id | Größe | Beschreibung |
|---|---|---|
| recycling | 2x2 | recycling yard with colored containers, a small office hut and a sorting roof |
| altglas | 1x1 | small glass collection point with green, white and brown bottle containers |
| kompost | 2x2 | composting site with long brown compost rows, a small shed and a wheel loader |
| abgaspruef | 1x1 | small car emission test station with one garage bay and a sign pole |
| entschwefelung | 2x2 | flue gas desulfurization unit: tall scrubber tower with pipes next to a chimney |
| staubfilter | 2x2 | industrial dust filter plant with large filter boxes, ducts and a short clean chimney |
| klaeranlage | 3x3 | sewage treatment plant with round clarifier basins, walkways and a small control building |
| fernwaerme | 2x2 | district heating station with insulated pipes, pumps and a brick pump house |
| parkride | 3x3 | park-and-ride train stop with a platform roof, parked cars and bike racks |
| radweg | 2x2 | crossing of red bike lanes with a small bike bridge, trees and a bike service station |
| solarthermie | 4x4 | Solarthermie-Feld mit 3 Ausbaustufen (_1, _2, _3), siehe Abschnitt M |
| kleinwasser | 2x2 | small hydro power station at a river weir with a stone turbine house |
| bhkw | 2x2 | combined heat and power plant: compact brick building with a short steel chimney and pipes |
| muelltrennung | 4x4 | large recycling plant: long sorting hall with open side showing conveyor belts and workers, magnet over a belt for metal, big separate bunkers for paper, glass, metal and plastic, pressed bales, two trucks in the yard, weighbridge at the gate, no chimney |
| mhkw | 3x3 | waste-to-energy plant with a big hall, a slim tall chimney and a garbage truck ramp |
| gruendach | 2x2 | small housing estate with green grass roofs and gardens |
| wind | 3x3 | three white wind turbines (1990s style) on a green meadow with a gravel path |
| altlasten | 3x3 | soil cleanup site with excavators, white tents and piles of earth, warning fences |
| daemmung | 2x2 | old brick house wrapped in scaffolding getting new insulation, workers' materials |
| biomasse | 2x2 | biomass heating plant (siehe Vorlagebild): brick hall, silo, conveyor to wood chip shed |
| alterbahnhof | 4x4 | old small town railway station from 1900, red brick station building with a clock and a gabled roof, wooden platform canopy, one straight railway track running along the front edge of the plot, a wooden bench, luggage cart and an old semaphore signal |
| kohlelager | 4x4 | open coal storage yard next to a river, three big black coal heaps under open sky, dark muddy ground with black puddles, a conveyor belt and a small wheel loader, dirty, save as kohlelager_1 |
| kohlelager (sauber) | 4x4 | the same coal yard after the upgrade: coal heaps under a large open-sided roof, sealed concrete ground, a drainage channel leading into a clean water collection basin with reed plants, save as kohlelager_4 |
| sbahn | 3x3 | commuter rail station with red train, platform roof and overhead wires |
| auwald | 3x3 | restored riverside floodplain forest with ponds, reeds, ducks and a wooden walkway |
| gaskombi | 3x3 | modern gas combined-cycle power plant, grey hall, two slim chimneys, transformer yard |
| solardach | 2x2 | row of town houses with dark blue solar panels on every roof |
| biogas | 2x2 | biogas plant with two green domed fermenter tanks, a corn silage heap and pipes |
| pellet | 2x2 | wood pellet heating plant with a tall silo, a small hall and a pellet truck |
| erdwaerme | 2x2 | geothermal heating station: small drilling tower next to a low technical building |
| offshore | 3x3 | offshore wind turbines in the sea on yellow foundations, water fills the plot |
| passivhaus | 3x3 | modern passive house estate, compact white houses with big windows and wooden facades |
| emissionsamt | 1x1 | small modern office building with a screen showing a falling CO2 chart |
| biodiesel | 1x1 | small filling station with green pumps and a yellow rapeseed field behind |
| solarthermiegross | 3x3 | large field of solar thermal collectors with a round heat storage tank |
| niedrigschule | 3x3 | low-energy school building with a green roof, schoolyard and solar panels |
| solar | 4x4 | large solar park with many rows of solar panels on a green meadow, sheep grazing |
| carsharing | 1x1 | car sharing station with three small colorful cars and a charging sign |
| urbangarden | 2x2 | urban garden with raised beds, a greenhouse, tool shed and sunflowers |
| buergersolar | 2x2 | neighborhood houses with solar roofs and a small community info board |
| smartgrid | 2x2 | modern quarter control station with antennas, a battery container and cables |
| pumpspeicher | 4x4 | pumped storage power plant: upper lake on a hill, pipeline down to a turbine house |
| waermepumpe | 3x3 | modern housing estate with heat pump units beside every house |
| bikesharing | 1x1 | bike sharing station with a row of identical green rental bikes |
| ledstrasse | 1x1 | street corner with modern LED street lamps and a small control box |
| klimazentrale | 2x2 | modern climate office with glass facade, green roof and a big wall screen |
| speicher | 2x2 | battery storage park: rows of white battery containers and a transformer |
| biomethan | 2x2 | biomethane upgrading plant with tall gas columns, domed tanks and pipes |
| fassadengruen | 2x2 | city building completely covered in green climbing plants and balcony gardens |
| ladepark | 2x2 | electric car charging park with canopy roof, solar panels and many chargers |
| repowering | 3x3 | two giant modern wind turbines replacing old small ones (stumps visible) |
| wasserstoff | 3x3 | hydrogen plant with electrolyzer halls, white spherical tanks and pipelines |
| h2tankstelle | 1x1 | hydrogen filling station with blue H2 sign and a modern canopy |
| grosswp | 3x3 | large heat pump plant at a river with big pipes and a modern technical hall |
| stadtwald | 4x4 | young city forest with mixed trees, paths, benches and a small lookout tower |
| tinyforest | 1x1 | tiny dense mini forest patch with a wooden fence and an info sign |
| waermespeicher | 2x2 | huge round insulated heat storage tower with a small pump house |
| agripv | 4x4 | farm field with raised solar panels on stilts, crops growing underneath |
| batterierecycling | 3x3 | modern battery recycling factory, clean white halls, sorting area, trucks |
| carport | 3x3 | large parking lot fully covered with solar carport roofs |
| kreislauf | 3x3 | circular economy factory with green roof, recycling loop symbol made of pipes |
| h2stahl | 4x4 | modern green steel works with hydrogen tanks, blast furnace without smoke |
| moor | 3x3 | restored wet moor with water pools, cotton grass, birch trees and a boardwalk |
| co2filter | 2x2 | direct air capture plant: wall of large fans in a modern frame |
| algen | 2x2 | modern building with green glowing algae bioreactor panels on the facade |
| geothermie | 3x3 | geothermal power plant with steam rising from cooling units, drill tower |
| co2speicher | 2x2 | CO2 storage site: injection well head, pipes going into the ground, control hut |
| vertfarm | 2x2 | tall glass vertical farm tower with green plants on every floor |
| supratrasse | 2x2 | futuristic superconducting power line: silver tube on pylons crossing a field |
| fusion | 4x4 | futuristic fusion power plant with a round dome reactor, glowing blue, clean campus |
| entsalzung | 3x3 | solar seawater desalination plant at the coast with solar mirrors and white tanks |
| oepnv | 3x3 | autonomous public transport hub with small self-driving shuttles and glass roof |
| smartcity | 2x2 | futuristic city control center with glass dome, antennas and green terraces |
| raumsolar | 4x4 | space solar receiving station: big field of antennas pointing to the sky |
| energieinsel | 3x3 | community energy island in a lake with small wind turbine, solar and a jetty |

---

### B2. Neue grüne Bauwerke: Wohnen, Gewerbe, Einkaufen, Energie

Mit dem Grund-Prompt von oben verwenden. Preise und Werte: `docs/bauwerke.md`.

| id | Name | Jahr | Größe | Beschreibung |
|---|---|---|---|---|
| bioladen | Bioladen | 1981 | 2x2 | small 1980s organic food shop in a cosy brick house with a green striped awning, wooden crates of vegetables in front, a bicycle rack and a herb garden |
| markthalle | Bauernmarkt-Halle | 1983 | 3x3 | open farmers market hall with a wooden timber roof, rows of colourful stalls with vegetables, bread and flowers, a small square with a tree |
| reihenhaus | Energiespar-Reihenhäuser | 1984 | 2x2 | row of four narrow terraced houses from the 1980s with thick insulated walls, red tiled roofs, small front gardens and rain barrels |
| fahrradfabrik | Fahrradfabrik | 1985 | 3x3 | friendly small bicycle factory, brick hall with saw-tooth glass roof, finished bicycles lined up outside, a loading ramp and a test track |
| solarhaus | Erste Solarhäuser | 1987 | 2x2 | two experimental 1980s solar houses with large sloped south-facing glass fronts, solar collectors on the roof and a small greenhouse |
| holzsiedlung | Holzhaus-Siedlung | 1992 | 3x3 | eco village of five wooden houses with grass roofs around a shared garden, gravel paths, a pond and a wooden playground |
| naturkaufhaus | Natur-Kaufhaus | 1994 | 3x3 | two-storey eco department store with a wooden facade, large shop windows, climbing plants, flower tubs and a bicycle stand at the entrance |
| sonnenhaus | Sonnen-Wohnhaus | 1995 | 3x3 | four-storey apartment building painted warm yellow with balconies full of plants, solar collectors on the flat roof and a green courtyard |
| solarfabrik | Solarmodul-Fabrik | 1996 | 4x4 | modern solar panel factory, white hall with blue solar panels covering the roof and facade, stacks of finished panels, electric forklift, small office wing |
| windpark | Windpark | 1997 | 4x4 | wind farm on a meadow with three tall white wind turbines, a small transformer house, a gravel path and grazing sheep |
| gewerbepark | Grüner Gewerbepark | 1998 | 4x4 | green business park with four small modern office and workshop buildings, grass roofs, solar panels, trees, a shared pond and bicycle shelters |
| windradfabrik | Windrad-Fabrik | 2001 | 4x4 | wind turbine factory, long hall with open gate, huge white rotor blades and tower segments lying in the yard, a yellow crane |
| solarsiedlung | Solarsiedlung | 2003 | 3x3 | solar housing estate, rows of colourful modern houses with roofs completely covered in blue solar panels, car-free path with trees in the middle |
| gruencenter | Grünes Einkaufszentrum | 2004 | 4x4 | green shopping centre with a glass entrance hall, living green roof, solar panels, trees in the car park, bicycle racks and a bus stop |
| reparaturhaus | Reparatur- und Second-Hand-Haus | 2006 | 2x2 | repair cafe and second-hand shop in a renovated brick house, open workshop door with tools, used furniture and bicycles outside, colourful bunting |
| solarturm | Solarturm-Kraftwerk | 2007 | 4x4 | solar tower power plant, slim concrete tower with a glowing tip in the centre, circles of tilted mirrors around it, a small turbine house |
| kunststoffwerk | Kunststoff-Recycling-Fabrik | 2008 | 3x3 | plastic recycling factory, hall with green stripes, bales of colourful pressed bottles, conveyor belt leading into the building, silos with granulate |
| plusenergiehaus | Plusenergie-Häuser | 2011 | 2x2 | two modern plus-energy houses with large sloped solar roofs, wooden facade, electric car at a charging point and a small garden |
| unverpackt | Unverpackt-Laden | 2014 | 2x2 | zero-waste shop with big windows showing glass dispensers of grains, wooden sign board without text, potted plants and cargo bike in front |
| eautowerk | E-Auto-Werk | 2014 | 4x4 | electric car factory, large bright hall with solar roof, rows of colourful small electric cars outside, charging stations and trees |
| holzhochhaus | Holz-Hochhaus | 2015 | 2x2 | ten-storey wooden high-rise apartment tower with timber facade, plants on all balconies and a small green square in front |
| klimapark | Klima-Gewerbepark | 2016 | 4x4 | climate-neutral business park, curved glass office buildings with vertical gardens, small wind turbines, solar carports and a water channel |
| dachparkcenter | Shopping-Center mit Dachpark | 2017 | 4x4 | shopping mall with a large public park on its roof, trees, playground and cafe on top, glass facade and green walls, tram stop in front |
| batteriefabrik | Batteriefabrik | 2019 | 4x4 | battery factory, long white and green hall with solar roof, rows of large battery containers, two small wind turbines, electric truck |
| klimahaus | Mehrgenerationen-Klimahaus | 2021 | 3x3 | multi-generation climate house, U-shaped wooden building with green roof around a garden courtyard, playground, raised beds and benches |
| riesenwindrad | Riesen-Windrad | 2022 | 3x3 | one gigantic modern wind turbine with a wide tower base, seen completely with all rotor blades, small service building and wildflower meadow |
| wpfabrik | Wärmepumpen-Fabrik | 2023 | 3x3 | heat pump factory, modern hall with wooden and white facade, finished heat pump units on pallets, green roof with solar panels |
| modulhaus | Holz-Modulhäuser | 2024 | 3x3 | modern modular housing made of stacked wooden boxes in different pastel colours, roof gardens, solar panels and shared terraces |
| nullmuell | Null-Müll-Kaufhaus | 2025 | 3x3 | zero-waste department store made from reused bricks and windows, glass atrium, rooftop greenhouse, exchange stalls on the forecourt |
| gruenlogistik | Grünes Logistikzentrum | 2026 | 4x4 | green logistics centre, large hall with grass roof and solar panels, electric delivery vans at loading docks, cargo bikes and a small train track |
| hybridkraftwerk | Wind-Sonne-Speicher-Kraftwerk | 2028 | 4x4 | hybrid power plant with two wind turbines, a field of solar panels and rows of white battery containers next to a small control building |
| druckhaus | Häuser aus dem 3D-Drucker | 2030 | 2x2 | two futuristic round 3D-printed clay houses with layered walls, domed green roofs, round windows and a small garden |
| waldturm | Vertikaler Wald | 2031 | 3x3 | vertical forest, two residential towers with trees and bushes growing on every balcony, small park with a pond at the foot |
| co2fabrik | CO2-Baustoff-Fabrik | 2032 | 3x3 | futuristic factory turning CO2 into bricks, rows of round air intake fans, glass pipes, stacks of light grey bricks, green facade |
| marktgarten | Shopping-Garten | 2033 | 4x4 | shopping garden under a large transparent dome, small shops between palm trees and flowers, curved walkways, solar glass panels |
| hoehenwind | Höhenwind-Kraftwerk | 2034 | 3x3 | high-altitude wind power station, round landing platform with a winch house and a large white power kite with small rotors on a tether above it |
| klimaviertel | Klimaneutrales Stadtviertel | 2036 | 4x4 | climate-neutral city quarter with several curved green-roof buildings, rooftop gardens, solar facades, a car-free plaza with trees and a small tram |
| gaertnerei | Gärtnerei | 1980 | 2x2 | small plant nursery with one greenhouse, rows of young trees and flower beds, a potting shed, rain barrels and a wheelbarrow |
| biohof | Bio-Bauernhof | 1982 | 3x3 | small organic farm with a farmhouse, a red barn, a vegetable field, an orchard meadow with a few cows and chickens, a small tractor |
| trinkwasser | Trinkwasserwerk | 1990 | 3x3 | friendly waterworks with a round brick water tower, a small pump house, two covered round basins and meadows |
| obsthof | Obsthof mit Imkerei | 1993 | 3x3 | orchard farm with rows of blossoming apple trees, colourful wooden beehives, a small farm shop and ladders with fruit baskets |
| forschungszentrum | Forschungszentrum | 1999 | 4x4 | green research centre, modern glass and wood buildings around a round laboratory dome, solar panels, a small test wind turbine, an experimental plant garden |
| gewaechshaus | Solar-Gewächshäuser | 2002 | 4x4 | four long modern glass greenhouses full of tomatoes and salad, solar panels in between, a heat storage tank and a small packing hall |
| aquaponik | Fisch-und-Gemüse-Farm | 2018 | 3x3 | aquaponics farm, glass hall with large round fish tanks below and green vegetable racks above, water pipes, solar roof |

## C. Boden-Texturen (für Straßen, Wasser, Wiese, Acker)
Straßen und Flüsse zeichnet das Spiel selbst, damit sie immer nahtlos anschließen.
Von Gemini kommt nur die **Oberfläche, gerade von oben gesehen** (nicht schräg!).
Speichern als `assets/boden_roh/<id>.png`.

Grund-Prompt Textur:
```
Seamless tileable texture, seen straight from above (top-down, flat, no perspective),
hand-drawn ink and watercolor style matching a classic city building game, soft colors,
even lighting, no shadows of objects, no borders, no text. Square image 1024x1024.
Texture: [BESCHREIBUNG]
```

| id | Beschreibung |
|---|---|
| gras | short green meadow grass with tiny flowers and slight color variation |
| strasse | old grey cobblestone road surface, worn stones |
| wasser | calm river water, blue-green with soft light ripples |
| feld | ploughed brown farm field with straight furrows |
| sand | light sandy river bank with small pebbles |

Später möglich: `asphalt` (moderne Straße), `weg` (Feldweg), `schotter`.

## D. Landschaftsobjekte
Wie Gebäude (isometrisch, weißer Hintergrund, gleicher Grund-Prompt), aber **ohne Grundstück und ohne Zaun**:
Statt „The building stands on its own square plot …“ diesen Satz verwenden:
`The object stands on a small diamond-shaped patch of grass of [GRÖSSE] isometric tiles, no fence, the patch fills the full image width.`
Speichern als `assets/landschaft_roh/<id>.png`.

| id | Größe | Beschreibung |
|---|---|---|
| brunnen | 2x2 | town square with a big old stone fountain with a basin and a figure on top, cobblestone paving, four benches, two old street lamps, flower pots, a few pigeons, no fence (plot has no border, light cobblestone fills the whole diamond) |
| baum_laub | 1x1 | single large deciduous tree (oak), round green crown |
| baum_nadel | 1x1 | single tall dark green fir tree |
| wald | 2x2 | dense group of mixed trees, small forest patch |
| felsen | 1x1 | group of grey rocks with a little moss |
| berg | 3x3 | rocky mountain with grey cliffs and a little snow on the top |
| bergwerk | 3x3 | old mine entrance in a hillside with rails, mine carts and a wooden head frame |
| bauernhof | 3x3 | small farm with farmhouse, red barn, haystacks and a tractor |
| teich | 2x2 | small pond with reeds and water lilies |
| bauernhof_felder | 8x8 | big farm: a farmhouse, a red barn, a silo, a tractor and a farmyard in one corner, the rest of the diamond is 8 by 8 neat rectangular fields of grain, corn, vegetables, meadow and one orchard, narrow field tracks between them, a few hedges, no fence around the whole patch (fixed landscape) |
| see | 5x5 | big natural lake with a sandy and reedy shore, a few lily pads, two small wooden jetties and a tiny stream leaving the lake at the middle of the lower-right edge; the whole diamond is the lake and its green shore, no fence (fixed landscape) |
| huegel_wald | 4x4 | small green hill covered with a dense mixed forest of oaks and firs, a few rocks at the foot of the hill, a narrow footpath winding up, no fence (fixed landscape) |
| dorf_haus | 1x1 | small village house with a red tile roof and a tiny garden |
| windmuehle | 1x1 | old wooden windmill (historic, not a wind turbine) |

---

## Hinweise
- Weißer Hintergrund ist Absicht: Den mache ich beim Einbau automatisch durchsichtig.
- Wenn ein Bild „zu dunkel“ oder „zu bunt“ wird: am Ende ergänzen `same colors and brightness as the reference image`.
- Rauch kommt nicht ins Bild hinein (den macht das Spiel selbst). Falls Gemini trotzdem Rauch malt: `no smoke` ergänzen.


## E. Allee-Baeume (je 1x1, Landschaft, ohne Stil-Vorlage)
baum_laub_2 (Linde, gross, rund), baum_ahorn (roter Herbst-Ahorn), baum_birke (weisse Rinde, hell), baum_kastanie (breit, mit Bluetenkerzen), baum_pappel (schlank, hoch). Prompt siehe Chat.

## F. Figuren für Büros (Gespräch im Raum)
Dateiname: `assets/npc_<raum>.png`, Hochformat, freigestellt (weißer Hintergrund, dann `python tools/gebaeude_freistellen.py` oder Transparenz), ganze Figur von Kopf bis Fuß, Füße unten am Bildrand.

**npc_rathaus (Bürgermeister Thomas Lindner)**
```
Full-body character illustration, hand-drawn ink outlines with soft watercolor and gouache shading, cartoon style for a children's game (age 12+), same style as a classic city building game. A pompous, self-satisfied town mayor in his late 50s, round belly, small round glasses, thin combed-over grey hair, a bushy moustache, dark red three-piece suit with a gold watch chain and a golden mayor's chain of office around his neck, holding a rolled-up document in one hand, the other hand tucked into his vest, chin raised, smug look. Standing straight, facing slightly to the left, feet visible at the bottom edge. Plain pure white background, no shadow on the floor, no text. Portrait format 2:5 (for example 800x2000), figure centered and filling the height.
```
Für die Uni (Professor Brandt) und den Laden-Verkäufer (Fritz) gibt es Figuren-Prompts auf Wunsch: `npc_uni` (Professor, grauer Kittel, Brille, Buch) und `npc_laden` ist schon da.

**zimmer_gewerbe (Hintergrund der Werkstatt, Querformat 16:9, z. B. 1254x704)**
```
Interior background illustration for a children's game, hand-drawn ink outlines with soft watercolor and gouache shading, same style as a classic city building game. The inside of an old 1980s craftsman workshop in a brick industrial hall: a big sturdy wooden workbench in the middle back with a vise, hand tools hanging on a pegboard wall (hammers, wrenches, saws), a small lathe and a drill press on the left, shelves with metal parts, wooden crates and paint cans on the right, a big arched window with warm daylight and a hint of grey smog outside, a stone floor with a few oil stains. Empty room, no people. Wide landscape 16:9, camera straight on at eye level, the floor visible in the lower third so that characters can stand on it. No text.
```

**npc_gewerbe (Meister Hans, der Arbeiter / Werkstatt-Meister)**
```
Full-body character illustration, hand-drawn ink outlines with soft watercolor and gouache shading, cartoon style for a children's game (age 12+). A friendly gruff master craftsman in his early 50s, strong arms, short grey beard, flat cap, blue work overalls with a leather apron, rolled-up sleeves, sooty hands, a folding ruler in the pocket and a pencil behind the ear, holding a big wrench in one hand, a kind, proud smile. Standing straight, facing slightly to the left, feet visible at the bottom edge. Plain pure white background, no floor shadow, no text. Portrait format 2:5 (for example 800x2000), figure centered and filling the height.
```

**zimmer_rathaus (Büro des Bürgermeisters, 16:9)**
```
Interior background illustration for a children's game, hand-drawn ink outlines with soft watercolor and gouache shading, same style as a classic city building game. A grand but stuffy 1980s town hall mayor's office: a huge dark wooden desk in the middle back with a green leather top, a red leather armchair behind it, a city flag and a framed portrait of the town founder on the wall, tall windows with heavy red curtains showing a grey smoggy town square, a big city map on the wall, a marble bust on a shelf, a thick patterned carpet, parquet floor in the lower third. Empty room, no people, no text. Wide landscape 16:9, straight-on eye-level view.
```

**zimmer_werkzeugladen (Laden, 16:9)**
```
Interior background illustration for a children's game, hand-drawn ink outlines with soft watercolor and gouache shading, same style as a classic city building game. A cosy old hardware and tool shop: a long wooden counter with an old brass cash register, wall shelves full of tool boxes, soldering irons, cables, screws in small drawers, hanging saws and hammers, a small window with warm daylight, wooden plank floor in the lower third. Empty room, no people, no text. Wide landscape 16:9, straight-on eye-level view.
```

**zimmer_uni (Büro des Professors, 16:9)**
```
Interior background illustration for a children's game, hand-drawn ink outlines with soft watercolor and gouache shading, same style as a classic city building game. A professor's study at an old university: tall bookshelves full of books, a blackboard with physics formulas and a sketch of a solar panel, a large desk with papers, a globe and a desk lamp, a skeleton model of an atom on a shelf, a big arched window with a grey smoggy town outside, wooden parquet floor in the lower third. Empty room, no people, no text. Wide landscape 16:9, straight-on eye-level view.
```

**npc_uni (Professor Brandt)**
```
Full-body character illustration, hand-drawn ink outlines with soft watercolor and gouache shading, cartoon style for a children's game (age 12+). A friendly absent-minded university professor in his late 50s, wild grey hair, round glasses, tweed jacket with elbow patches, bow tie, a stack of books under one arm and a piece of chalk in the other hand, warm smile. Standing straight, facing slightly to the left, feet visible at the bottom edge. Plain pure white background, no floor shadow, no text. Portrait format 2:5 (for example 800x2000), figure centered and filling the height.
```


## G. Kleine Siedlungshäuser (3 Varianten, je 1x1, Landschaft)
Speichern als `assets/landschaft_roh/dorf_haus.png`, `dorf_haus2.png`, `dorf_haus3.png` (weißer Hintergrund bleibt, den macht Claude durchsichtig).
Ohne Stil-Vorlage, jeder Prompt ist fertig zum Kopieren:

**dorf_haus (rotes Ziegeldach)**
```
Isometric game building illustration, hand-drawn ink outlines with soft watercolor and gouache shading, slightly weathered, detailed but readable, style of a classic city building game. Camera: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left, soft shadow to the lower right.
The object stands on a small diamond-shaped patch of grass of 1 isometric tile, no fence, the patch fills the full image width. Nothing outside the patch.
Plain pure white background, no text, no labels, no logo, no border, no people, no smoke.
Square image 1024x1024, object centered, bottom tip of the diamond close to the lower edge.
Building: small cosy settlement house of the 1980s, white plastered walls, steep red clay tile roof, small chimney, two windows with green shutters, wooden front door, tiny garden with a low hedge and a few flowers.
```

**dorf_haus2 (Fachwerk)**
```
(same text as above, only the last line changes)
Building: small half-timbered settlement house, dark brown timber beams with cream plaster, brown shingle roof, a small porch with a bench, a rain barrel, vegetable beds in front.
```

**dorf_haus3 (Siedlungsbungalow)**
```
(same text as above, only the last line changes)
Building: small single-storey bungalow, light yellow walls, grey flat-pitched roof, a carport on the side, a small lawn, a letter box and a bicycle leaning at the wall.
```

## H. Dekade 1 (1980er): Reihenfolge zum Erzeugen
Alle Beschreibungen stehen in Abschnitt B. Rohbild nach `assets/gebaeude_roh/<id>.png`, dann `python tools/gebaeude_freistellen.py`.
Schon fertig: recycling. Noch offen (nach Jahr): altglas, kompost, abgaspruef, entschwefelung, staubfilter, klaeranlage, fernwaerme, parkride, radweg, solarthermie, kleinwasser.
Zusätzlich: `wohnblock_nord` und `wohnblock_sued` (je 3x3, mehrstöckiges Mietshaus aus Backstein, Flachdach, Balkone, kleiner Hof mit Bäumen).


## I. Innenräume der Neubauten mit Chef/Chefin im selben Bild (1980er)
Pro Gebäude **ein** Bild: Zimmer und Person zusammen. Speichern als `assets/zimmer_<id>.png` (1600x900, querformat). Gespeichert im Spiel: Unten liegt der Text, deshalb Person und Möbel **in der oberen zwei Dritteln** des Bildes.
Ohne Bild zeigt das Spiel einen Platzhalter mit Symbol. Mit Bild entfällt die extra Figur.

Grund-Prompt (immer gleich):
```
Interior scene illustration for a family-friendly city building game, hand-drawn ink outlines with soft watercolor and gouache shading, warm slightly weathered look, detailed but readable, Germany in the 1980s. Wide 16:9 image 1600x900.
The room is shown from the front like a stage, the back wall and floor are visible. One friendly cartoon person stands inside the room, in the middle-right of the image, full body visible from head to feet, standing on the floor, looking at the viewer with a welcoming smile. Keep the lower third of the image calm (floor only, no important details, no text), because a text box covers it. No text, no logo, no border, no other people.
Scene: [SZENE]
```
[SZENE] je Gebäude:

| id | Szene |
|---|---|
| recycling | small office of a recycling yard, window view to colored containers, shelves with sorted bottles and paper, a scale; person: Frau Krause, woman in green work vest with gloves |
| altglas | tiny hut of a glass collection point, crates with green, white and brown bottles, a ledger on a table; person: Herr Brandl, man in overalls and cap |
| kompost | shed at a composting site, wheelbarrow, rakes, a jar of black soil, window view to brown compost rows; person: Frau Moos, woman farmer in rubber boots and headscarf |
| abgaspruef | garage test bay with a car on a roller test bench, exhaust hose, measuring devices; person: Herr Dr. Winter, man in white lab coat with clipboard |
| entschwefelung | control room with pipes, big gauges and a window to a scrubber tower; person: Frau Sommer, engineer woman with hard hat and glasses |
| staubfilter | control room next to big filter boxes, dust gauges, dusty shelves; person: Herr Kurz, worker in hard hat and blue overall |
| klaeranlage | lab corner of a sewage plant, water sample bottles, microscope, window view to round basins; person: Frau Dr. Wasser, woman scientist in lab coat |
| fernwaerme | boiler room with big insulated pipes, valves, pressure gauges; person: Herr Heiß, man in work trousers with a wrench |
| parkride | station office with timetables, ticket counter, window view to a train and parked cars; person: Frau Fahrplan, woman railway clerk in uniform with cap |
| radweg | bike workshop and office with bikes on the wall, tools, a city map with red bike lanes; person: Herr Speiche, man in cycling jersey with helmet |
| solarthermie | office with a model house showing solar tubes, a water tank, charts; person: Frau Sonnenschein, woman in light blouse with a clipboard |
| kleinwasser | turbine house with a big turbine, wooden floor, window view to a river weir; person: Herr Strom, man in overalls with a hard hat |

## J. Dreierbild: Anlage + Bürogebäude auf einem Grundstück, Person und Innenraum auf EINEM Bild
Ein Gemini-Bild pro Gebäude (quadratisch, 1:1), Speichern in `assets/dreier_roh/<id>.png`, dann `python tools/dreierbild_teilen.py`.
Das Werkzeug schneidet: Anlage mit Büro -> `assets/gebaeude/<id>_1.png`, Person -> `assets/npc_<id>.png`, Innenraum -> `assets/zimmer_<id>.png` (1600x900).

Grund-Prompt (Teile in [ ] ersetzen):
```
One square image 1:1 with THREE separate illustrations on a plain pure white background, clearly separated by white space, no frames, no text, no labels, no logo. Family-friendly city building game, hand-drawn ink outlines with soft watercolor and gouache shading, warm slightly weathered look, Germany in the 1980s.
TOP LEFT (about 60 percent of the width, upper 40 percent of the image): [ANLAGE] together with [BUERO], both standing on ONE shared diamond-shaped plot with grass, paths and a low fence around the whole plot, isometric 2:1 view from the south, 30 degrees from above, light from the upper left, the plot fills the whole width of this part, no people.
TOP RIGHT (the other 40 percent, upper 40 percent): [PERSON], one friendly cartoon person, full body from head to feet, standing, welcoming smile, on white background, no shadow on the floor.
BOTTOM (the whole width, lower 55 percent): the interior of the office, a wide 16:9 room seen from the front like a stage with back wall and floor, [RAUM], no people in the room, the lower part of the room is calm floor.
```
Die Teile je Gebäude (ANLAGE und PERSON/RAUM wie in Abschnitt I):

| id | [BUERO] |
|---|---|
| altglas | small brick office hut with a flat roof, a stack of glass crates beside the door |
| kompost | small wooden office cabin with a green roof and a window with flower box |
| abgaspruef | small white office building with a flat roof and a big window to the garage |
| entschwefelung | small grey concrete office building with a flat roof and a pipe on the wall |
| staubfilter | small blue-grey office building with a flat roof and a dusty window |
| klaeranlage | small modern office building with a flat roof and a wide window towards the basins |
| fernwaerme | small red brick office building with a flat roof and a short chimney |
| parkride | small station office building with a pitched roof and a ticket window |
| radweg | small wooden bike shop building with bikes leaning at the wall |
| solarthermie | small house-like office with a few solar tubes on the pitched roof |
| kleinwasser | small stone office building with a pitched roof next to the weir |


## K. Arbeiter-Wohnblock (Industrie), 3x3
Wie ein Gebäude (Grund-Prompt aus dem Anfang, `[GRÖSSE]` = 3). Speichern als `assets/gebaeude_roh/wohnblock_industrie.png`, dann `python tools/gebaeude_freistellen.py`. Danach in `BILD` den Eintrag `wohnblock_industrie` auf `wohnblock_industrie` stellen.
Beschreibung: dark sooty brick workers' tenement block of five floors for factory workers, flat tar roof with many small chimneys, laundry hanging on balconies, small courtyard with a bench and one dead tree, a coal heap at the side, soot-stained walls


## L. Kohlekraftwerk: Person und Leitstand
Dreierbild wie in J, Datei `assets/dreier_roh/kraftwerk.png`, dann `python tools/dreierbild_teilen.py`. Das Werkzeug legt auch `assets/gebaeude/kraftwerk_1.png` an, das wird nicht gebraucht (das Spiel nimmt `kohlekraftwerk_1.png`) und kann gelöscht werden.
- [ANLAGE] = small coal power plant with one cooling tower and one chimney
- [BUERO] = small grey control building with a flat roof and a big window to the plant
- [PERSON] = shift supervisor Otto, a stocky man of about 50 in a grey overall and a white hard hat, a clipboard under his arm, sooty smudge on the cheek
- [RAUM] = power plant control room: a big wall of old analog dials, switches and blinking lamps, a long desk with a telephone and a coffee mug, a window with a view to the cooling tower, dim yellowish light


## M. Solarthermie-Feld 4x4, 3 Stufen
Eigenes Feld mit Kollektoren (Bauplatz 4x4). Bilder: `assets/gebaeude_roh/solarthermie_1.png`, `_2.png`, `_3.png`, danach `python tools/gebaeude_freistellen.py` und `python tools/landschaft_flach.py`.
Stufe 1: small field with a few rows of flat solar thermal collectors and one small pump house. Stufe 2: more rows of collectors, a pipe line and a small buffer tank. Stufe 3: the whole plot full of collectors, a big round heat storage tank, neat pipes.
Person und Zimmer als Dreierbild wie in J (Frau Sonnenschein, Büro mit Modellhaus), `assets/dreier_roh/solarthermie.png`; die Anlage daraus ersetzt dann Stufe 1, wenn du das willst.


## N. Kleinwasserkraftwerk quer im Fluss (Bauplatz "Bauplatz im Fluss (Wehr)", 2x2 bei Kachel 12/9)
Der Bauplatz ist genau so breit wie der Fluss. Das Bild ist die Raute selbst: Wasser, Wehr und Turbinenhaus. Die Ufer sind die obere linke und die untere rechte Kante der Raute, das Wasser fließt von der oberen rechten zur unteren linken Ecke. Als Dreierbild wie in J (`assets/dreier_roh/kleinwasser.png`), nur mit diesem [ANLAGE]:
- [ANLAGE] = a flat diamond-shaped patch of river water, the upper-left and lower-right edges are stone river banks, the water flows from the upper-right corner to the lower-left corner, a low stone weir with white foaming water crosses the river from bank to bank, a small stone turbine house with a pitched roof standing on the lower-right bank end of the weir, a fish ladder at the weir, no soil cross-section
- [BUERO] = nothing extra, the turbine house is the office


## N2. Kleinwasserkraftwerk: Ausbaustufen 2 bis 4 (freiwillig, sonst zeichnet das Spiel Stufe 1 mit Zusatz)
Gleicher Aufbau wie in N (gleiche Raute, gleiches Wehr, gleiche Blickrichtung, gleiche Größe), nur die Anlage wird größer. Speichern als `assets/gebaeude_roh/kleinwasser_<stufe>.png`, dann `python tools/gebaeude_freistellen.py`.
- Stufe 2: the same picture, a slightly larger turbine house with one bigger turbine visible at the outlet, a bit more white water
- Stufe 3: the same picture, an extended turbine house with two large turbines, a new fish ladder next to the weir
- Stufe 4: the same picture, a modern turbine house with a green roof and large windows, two modern fish-friendly turbines, a wide natural fish pass with stones and plants

## O. Windrad 4x4 (hoch), mit Person und Innenraum
Dreierbild wie in J, `assets/dreier_roh/wind.png`. Anlage = hohes Windrad auf 4x4-Platte (Bild wird hoch, das ist gewollt). Person: Frau Böe. Raum: Steuerraum im Turmfuß.


## P. Dekade 2 (1990er), Reihenfolge und Teile fuer das Dreierbild (Grund-Prompt aus J)
Reihenfolge nach Jahr: bhkw 1990, muelltrennung 1991, mhkw 1992, gruendach 1993, wind 1994 (4x4, Abschnitt O), altlasten 1994, daemmung 1995, biomasse 1996, sbahn 1996, auwald 1997, gaskombi 1998, solardach 1999.
Speichern als `assets/dreier_roh/<id>.png`. Die Raeume stehen schon in `Interior.gd`.

| id | [ANLAGE] + [BUERO] | [PERSON] | [RAUM] |
|---|---|---|---|
| bhkw | compact brick combined heat and power plant with a short steel chimney and pipes + small office hut | Herr Kessel, man in blue overalls with a wrench | engine room with a big green engine, pipes and a gauge wall, window to the yard |
| muelltrennung | waste sorting hall with conveyor belts, colored bins and a truck at the gate + small glass office | Frau Trenner, woman in orange high-visibility vest with gloves | control room with screens showing conveyor belts, sample bottles and papers on the desk |
| mhkw | waste-to-energy plant with a big hall, a slim tall chimney and a garbage truck ramp + small office building | Herr Asche, man in grey overall with a white hard hat | control room with a big panel of dials, window to the furnace hall |
| gruendach | small housing estate with green grass roofs and gardens + small community house with a green roof | Frau Gras, woman in a gardening apron with a watering can | community room with plants everywhere, a model of a green roof, seed jars on shelves |
| wind | siehe Abschnitt O | Frau Böe | siehe O |
| altlasten | soil cleanup site with excavators, white tents, piles of earth and warning fences + small site container office | Dr. Boden, man in white protective suit with a clipboard and safety glasses | container office with soil samples in jars, a map of the site, a microscope |
| daemmung | old brick house wrapped in scaffolding getting new insulation, material stacks + small site hut | Herr Putz, man in white work clothes with a spatula and a cap | site office with insulation samples, a thermal camera picture on the wall, a blueprint |
| biomasse | biomass heating plant: brick hall, silo, conveyor to a wood chip shed + small office hut | Frau Holz, woman in a green work jacket with wood chips on her sleeve | boiler room with a big boiler, a heap of wood chips seen through a window, pipes |
| sbahn | commuter rail station with a red train, platform roof and overhead wires + small ticket building | Herr Schaffner, man in a blue railway uniform with a signal paddle | station master office with a timetable board, a telephone, a model train |
| auwald | restored riverside floodplain forest with ponds, reeds, ducks and a wooden walkway + small forester house | Frau Aue, woman in a green forester jacket with binoculars | forester house room with stuffed birds, a nature map, binoculars on the desk, window to the forest |
| gaskombi | modern gas combined-cycle power plant, grey hall, two slim chimneys, transformer yard + small control building | Herr Turbo, man in a dark blue overall with a tablet | control room with big screens, turbine pictures, a coffee machine |
| solardach | row of town houses with dark blue solar panels on every roof + small advice office with solar panels | Frau Strahl, woman in a business suit with a solar panel sample | advice office with a model house with panels, charts and a roof map |

## Q) Verdorrtes, schmutziges Gras (Boden-Textur)

Speichern als `assets/boden/gras_duerr.png` (quadratisch). Das Spiel nimmt es automatisch für alle freien Wiesen.

```
Seamless tileable ground texture, viewed straight from above (top-down, no perspective), square 1:1. Withered dirty grass of a polluted industrial town around 1980: sparse dry yellow-brown and grey-olive grass tufts, patches of bare trodden earth, a few small pebbles, light soot dust and dark grime specks. Hand-drawn with soft watercolor and gouache shading, family-friendly, muted warm-grey colours, even flat lighting, no shadows, no objects, no litter, no text, no frame, the edges must match perfectly when repeated side by side.
```

## R) Sandweg (Boden-Textur fuer die Wege zu den Haeusern)

Speichern als `assets/boden/pfad.png` (quadratisch). Die Form (schmaler Weg, Ecken, Anschluss an die Strasse) zeichnet das Spiel selbst.

```
Seamless tileable ground texture, viewed straight from above (top-down, no perspective), square 1:1. A trodden sandy dirt path surface: light ochre-beige compacted sand with tiny pebbles, grains and a few faint footprints, small darker patches. Hand-drawn with soft watercolor and gouache shading, family-friendly, warm muted colours, even flat lighting, no shadows, no grass, no borders, no edges of a path, no objects, no text, no frame, the edges must match perfectly when repeated side by side.
```

## S) Flusswasser und Ufersand (Boden-Texturen)

Beide quadratisch. Die wellige Uferkante, Schaum, Steine und Schilf zeichnet das Spiel selbst.

`assets/boden/wasser.png`
```
Seamless tileable water texture of a slow river, viewed straight from above (top-down, no perspective), square 1:1. Murky slightly polluted river water of an industrial town around 1980: muted grey-green blue with soft ripples, gentle light reflections and a few darker swirls. Hand-drawn with soft watercolor and gouache shading, family-friendly, even flat lighting, no shore, no objects, no boats, no fish, no text, no frame, the edges must match perfectly when repeated side by side.
```

`assets/boden/sand.png`
```
Seamless tileable ground texture of a river bank, viewed straight from above (top-down, no perspective), square 1:1. Damp grey-beige sand mixed with fine gravel, small pebbles, tiny dry plant bits and patches of darker mud. Hand-drawn with soft watercolor and gouache shading, family-friendly, muted colours, even flat lighting, no water, no grass tufts, no objects, no litter, no text, no frame, the edges must match perfectly when repeated side by side.
```

## T) Zementwerk mit Chefin (Dreierbild, `assets/dreier_roh/zementwerk.jpeg`)

```
One square image 1:1 with THREE separate illustrations on a plain pure white background, clearly separated by white space, no frames, no text, no labels, no logo. Family-friendly city building game, hand-drawn ink outlines with soft watercolor and gouache shading, warm slightly weathered look, a polluted industrial town in Germany around 1980.
TOP LEFT (about 60 percent of the width, upper 40 percent of the image): an old cement works standing on ONE diamond-shaped square plot of 6 by 6 tiles: a long inclined rotary kiln on concrete supports, a tall preheater tower, three round grey cement silos, one very tall concrete chimney, conveyor belts, a limestone pile, a loading yard with a cement truck, everything dusted grey, a low concrete wall around the whole plot. Isometric 2:1 view from the south, 30 degrees from above, light from the upper left, the plot fills the whole width of this part, flat tile without soil cross-section, no people, no smoke.
TOP RIGHT (the other 40 percent, upper 40 percent): Frau Steinbach, the manager of the cement works, a confident woman around 50 with short dark blonde hair, a white hard hat, a brown leather jacket over a blouse, trousers and sturdy boots, a rolled building plan under her arm, friendly but strict, one cartoon person, full body from head to feet, standing, on white background, no shadow on the floor.
BOTTOM (the whole width, lower 55 percent): the interior of the control room and kiln hall of the cement works, a wide 16:9 room seen from the front like a stage with back wall and floor, a big window looking at the glowing rotary kiln, a control desk with round gauges, switches and lamps, sacks of cement stacked at the side, grey dust on the floor, no people in the room, the lower part of the room is calm empty floor.
```

## U) Glashütte mit Chefin (Dreierbild, `assets/dreier_roh/glashuette.jpeg`)

```
One square image 1:1 with THREE separate illustrations on a plain pure white background, clearly separated by white space, no frames, no text, no labels, no logo. Family-friendly city building game, hand-drawn ink outlines with soft watercolor and gouache shading, warm slightly weathered look, a polluted industrial town in Germany around 1980.
TOP LEFT (about 60 percent of the width, upper 40 percent of the image): an old glassworks standing on ONE diamond-shaped square plot of 4 by 4 tiles: a red brick hall with tall arched windows glowing orange inside, a conical brick kiln chimney, a small office house, wooden crates with straw and bottles, a sand pile and a heap of broken green glass, a low brick wall around the whole plot. Isometric 2:1 view from the south, 30 degrees from above, light from the upper left, the plot fills the whole width of this part, flat tile without soil cross-section, no people, no smoke.
TOP RIGHT (the other 40 percent, upper 40 percent): Frau Kristall, the master glassblower and owner, a warm cheerful woman around 40 with red hair tied up under a headscarf, safety glasses pushed up, a linen shirt and leather apron, holding a long glass blowing pipe with a small glowing glass bubble, one cartoon person, full body from head to feet, standing, on white background, no shadow on the floor.
BOTTOM (the whole width, lower 55 percent): the interior of the glassworks, a wide 16:9 room seen from the front like a stage with back wall and floor, a round brick furnace with a bright orange opening, workbenches with glass blowing tools, shelves full of colourful bottles and vases shining in the light, sooty wooden beams, no people in the room, the lower part of the room is calm empty floor.
```

## V) Lagerhalle mit Lagerist (Dreierbild, `assets/dreier_roh/lagerhalle.jpeg`)

```
One square image 1:1 with THREE separate illustrations on a plain pure white background, clearly separated by white space, no frames, no text, no labels, no logo. Family-friendly city building game, hand-drawn ink outlines with soft watercolor and gouache shading, warm slightly weathered look, a polluted industrial town in Germany around 1980.
TOP LEFT (about 60 percent of the width, upper 40 percent of the image): a simple warehouse standing on ONE diamond-shaped square plot of 4 by 4 tiles: a long brick storage hall with a low corrugated metal roof, two big sliding doors, a loading ramp, stacked wooden crates and barrels, pallets, a small forklift, a delivery van, a wire fence around the whole plot. Isometric 2:1 view from the south, 30 degrees from above, light from the upper left, the plot fills the whole width of this part, flat tile without soil cross-section, no people, no smoke.
TOP RIGHT (the other 40 percent, upper 40 percent): Paul, the warehouse keeper, a friendly young man around 25 with curly brown hair, a blue work jacket, a pencil behind the ear and a clipboard in his hand, one cartoon person, full body from head to feet, standing, on white background, no shadow on the floor.
BOTTOM (the whole width, lower 55 percent): the inside of the warehouse, a wide 16:9 room seen from the front like a stage with back wall and floor, tall wooden and metal shelves with cardboard boxes and crates, an open sliding door with daylight, a hand pallet truck and a small desk with a delivery book, no people in the room, the lower part of the room is calm empty floor.
```

## W) Werkhalle mit Meisterin (Innenraum für alle Fabriken, `assets/zimmer_werkhalle.png`)

```
Interior scene illustration for a family-friendly city building game, hand-drawn ink outlines with soft watercolor and gouache shading, warm slightly weathered look, detailed but readable. Wide 16:9 image 1600x900.
The room is shown from the front like a stage, the back wall and floor are visible. One friendly cartoon person stands inside the room, in the middle-right of the image, full body visible from head to feet, standing on the floor, looking at the viewer with a welcoming smile. Keep the lower third of the image calm (floor only, no important details, no text), because a text box covers it. No text, no logo, no border, no other people.
Scene: bright, tidy production hall of a small green factory, a short conveyor belt, a workbench with tools, shelves with metal parts, glass panes and wooden boards, big windows with a view to trees and a wind turbine; person: Petra, forewoman around 45 with a green work jacket, safety glasses pushed up into her short brown hair and a tablet-sized clipboard
```

## FZ) Forschungszentrum von innen (`assets/zimmer_forschungszentrum.png`)
Bisher wird der Raum der Forschungshalle mitbenutzt.

```
Interior scene illustration for a family-friendly city building game, hand-drawn ink outlines with soft watercolor and gouache shading, warm slightly weathered look, detailed but readable. Use the uploaded picture only as a reference for drawing style. Wide 16:9 image 1600x900.
The room is shown from the front like a stage, the back wall and floor are visible. One friendly cartoon person stands inside the room, in the middle-right of the image, full body visible from head to feet, standing on the floor, looking at the viewer with a welcoming smile. Keep the left third free of furniture in the foreground, because the player stands there. Keep the lower third of the image calm (floor only, no important details), because a text box covers it. No text, no letters, no logo, no border, no other people.
Scene: bright modern research laboratory with a glass roof, a long lab table with microscopes, glass flasks with green plants, a small solar panel test stand, a model of a wind turbine, screens with simple curves, shelves with plant trays, large windows with a view to a green city; person: Dr. Luft, scientist around 40 with a white lab coat over a green sweater, dark hair tied in a bun, round glasses and a tablet in one hand
```

## X) Freizeit-Gebäude (machen die Menschen glücklicher)
Kommen als Sammelbilder, Bogen 19 bis 21 in `docs/bilderbogen.md`.

| id | Name | ab | Größe | Beschreibung |
|---|---|---|---|---|
| wuerstelbude | Würstelbude | 1980 | 2x2 | small wooden sausage stand with a striped awning, grill with a little smoke, a few high tables and benches under a chestnut tree |
| gasthaus | Gasthaus | 1981 | 2x2 | cosy two-storey traditional country inn with flower boxes, wooden shutters and a shady beer garden with tables under chestnut trees |
| spielplatz | Spielplatz | 1983 | 2x2 | children's playground with a wooden climbing tower, slide, swings, sandpit and shady trees |
| kino | Kino | 1984 | 2x2 | small 1980s cinema with a rounded art deco facade, a lit canopy over the entrance, blank poster frames and a ticket booth |
| freibad | Freibad | 1986 | 4x4 | outdoor swimming pool complex with a large blue pool, a children's pool, a diving board, a slide, sunbathing lawn with parasols, changing cabins with solar collectors on the roof |
| sportplatz | Sportplatz | 1988 | 4x4 | football pitch with goals, running track around it, small wooden grandstand and a clubhouse with a green roof |
| restaurant | Bio-Restaurant | 1991 | 2x2 | elegant small restaurant in a brick villa with large windows, a terrace with set tables, herb garden and climbing plants |
| theater | Theater | 1992 | 3x3 | classic city theatre with columns, broad entrance steps, a triangular gable, red curtains behind tall windows and a small square with lanterns |
| stadtpark | Stadtpark mit Café | 1994 | 4x4 | city park with large trees, a pond with a small wooden bridge, fountain, winding paths, benches, flower beds and a little glass café pavilion |
| bibliothek | Stadtbibliothek | 1996 | 3x3 | city library, brick building with a large glass reading room, green roof and a quiet reading garden with benches |
| vergnuegungspark | Vergnügungspark | 1997 | 6x6 | amusement park with a big ferris wheel, a wooden roller coaster, a carousel, bumper cars tent, small snack stalls, colourful flags and solar panels on the roofs |
| eiscafe | Eiscafé | 2001 | 2x2 | small pastel-coloured ice cream parlour with a big ice cream cone sculpture on the roof, terrace with round tables and parasols |
| tierpark | Tierpark | 2003 | 5x5 | wildlife park with natural enclosures for deer, storks, otters and donkeys, a pond, wooden viewing platforms, trees and a timber entrance house |
| museum | Mitmach-Museum | 2006 | 3x3 | modern hands-on science museum with a glass cube and a white dome, a small wind turbine model and a water wheel exhibit in the garden |
| kletterhalle | Kletterhalle | 2012 | 3x3 | climbing gym in a converted old brick factory hall, tall colourful outdoor climbing wall with grips, green roof with solar panels |
| konzertbuehne | Konzertbühne im Park | 2015 | 4x4 | open-air concert stage with a curved wooden shell roof covered with solar panels, semicircular grass terraces with benches, string lights between trees |
| dachrestaurant | Dachgarten-Restaurant | 2022 | 2x2 | modern building with a rooftop garden restaurant, glass greenhouse on the roof, vegetable beds between the tables, green facade |
| erlebnisbad | Solar-Erlebnisbad | 2031 | 5x5 | large water park with a glass dome full of palm trees, long colourful water slides winding outside, outdoor pools and solar panels |

## HF) Import-Export-Firma (1990): Gebäude, Person und Raum auf einem Bild
Dreierbild wie in J. Speichern als `assets/dreier_roh/handelsfirma.png` (oder .jpeg), dann `python tools/dreierbild_teilen.py handelsfirma` und `python tools/vorschau_bilder.py`.

| Teil | Beschreibung |
|---|---|
| Gebäude | `handelsfirma`, 3x3, ab 1990, 16.000 €, 8 Arbeitsplätze |
| Person | Einkäufer Marco |
| Raum | Handelsbüro mit Weltkarte |

```
One square image 1:1 with THREE separate illustrations on a plain pure white background, clearly separated by white space, no frames, no text, no labels, no logo. Family-friendly city building game, hand-drawn ink outlines with soft watercolor and gouache shading, warm slightly weathered look, Germany in the 1990s. Use the uploaded picture only as a reference for the drawing style.
TOP LEFT (about 60 percent of the width, upper 40 percent of the image): a small import-export trading company: a two-storey brick office building with large windows and a blue roof, attached to a warehouse with a loading ramp, three colourful shipping containers, stacked wooden crates, a small delivery truck and a few solar panels on the roof, all standing on ONE shared diamond-shaped plot with paving, a little grass and a low fence around the whole plot, isometric 2:1 view from the south, 30 degrees from above, light from the upper left, the plot fills the whole width of this part, no people.
TOP RIGHT (the other 40 percent, upper 40 percent): Marco, the buyer of the company, around 40, short dark curly hair, friendly moustache, light blue shirt with rolled-up sleeves, brown waistcoat, colourful tie, a notebook and pen in one hand, one friendly cartoon person, full body from head to feet, standing, welcoming smile, on white background, no shadow on the floor.
BOTTOM (the whole width, lower 55 percent): the interior of the trading office, a wide 16:9 room seen from the front like a stage with back wall and floor: a big world map without any letters with coloured pins and threads on the back wall, a wooden desk with a telephone, a fax machine, a globe and a 1990s computer, shelves with product samples (coffee sacks, wooden toys, rolls of cotton, olive oil bottles), open crates, a window with a view to the loading yard with containers, no people in the room, the lower part of the room is calm floor.
```

## Großes Flusskraftwerk, 1990er (Rohbild nach assets/gebaeude_roh/flusskraft_1.png)

Bis das Bild da ist, zeigt das Spiel das Kleinwasserkraftwerk.

```
Isometric game building illustration, hand-drawn ink outlines with soft watercolor and gouache shading, slightly weathered, detailed but readable, style of a classic city building game. Camera: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left. The building stands on its own diamond-shaped plot of 2 by 2 isometric tiles that is completely river water, the plot fills the full image width, nothing outside the plot. Plain pure white background, no text, no labels, no logo, no people. Square image 1024x1024. Building: a modern run-of-river hydroelectric power station of the 1990s: a concrete weir with three gates and white foaming water, a long light-brick turbine house with large windows showing two big blue turbine generators, a walkway with a railing on top, a stepped fish ladder along one side, a small power transformer with cables
```

## Marco neu (assets/npc_handelsfirma.png), er sah wie Max aus

```
One friendly cartoon person for a family-friendly city building game, hand-drawn ink outlines with soft watercolor and gouache shading. Marco, a buyer of a trading company around 55: completely bald head, clean-shaven with no moustache, round red glasses, big friendly smile, round belly, bright yellow knitted sweater over a white shirt, dark grey trousers, a telephone receiver in one hand and a small globe under the other arm. Full body from head to feet, standing, facing the viewer, plain pure white background, no shadow on the floor, no text, no other people. Portrait format.
```

## Max' Labor, 1990er: Gebäude, Forscherin und Raum auf einem Bild
Dreierbild wie in J. Speichern als `assets/dreier_roh/maxlabor.png` (oder .jpeg), dann `python tools/dreierbild_teilen.py maxlabor` und `python tools/vorschau_bilder.py`.

```
One square image 1:1 with THREE separate illustrations on a plain pure white background, clearly separated by white space, no frames, no text, no labels, no logo. Family-friendly city building game, hand-drawn ink outlines with soft watercolor and gouache shading, warm slightly weathered look, Germany in the 1990s. Use the uploaded picture only as a reference for the drawing style.
TOP LEFT (about 60 percent of the width, upper 40 percent of the image): a modern small research laboratory: two storeys, light brick and large windows showing lab benches and glass flasks, a flat green roof with solar panels and a small test wind turbine, a fume extractor pipe, a side workshop with an open gate and a half-built prototype inside, bicycles and young trees at the entrance, all standing on ONE shared diamond-shaped plot of 3 by 3 tiles with paving, a little grass and a low fence around the whole plot, isometric 2:1 view from the south, 30 degrees from above, light from the upper left, the plot fills the whole width of this part, no people, no smoke.
TOP RIGHT (the other 40 percent, upper 40 percent): Lena, a young researcher around 28, brown hair in a ponytail, round glasses, open white lab coat over a green sweater, jeans and sneakers, holding a notebook and a small solar cell, one friendly cartoon person, full body from head to feet, standing, welcoming smile, on white background, no shadow on the floor.
BOTTOM (the whole width, lower 55 percent): the inside of the laboratory, a wide 16:9 room seen from the front like a stage with back wall and floor: a long lab bench with a microscope and glass flasks with green algae, a soldering station and measuring devices, a beige computer with a tube monitor, a drawing board with simple sketches of a wind turbine, a small solar panel test stand, a half-built electric motor prototype on a workbench, shelves with material boxes (glass panes, metal parts, plastic granulate, electronic parts), large windows with a view to a town with trees, no people in the room, the lower part of the room is calm floor.
```

## Frau Huber, Zimmerbild (assets/zimmer_altstadt_r.png, freiwillig)

```
Cozy old apartment back room used as a small hobby laboratory, workbench with soldering iron, flasks and measuring devices, lace curtains, an old tiled stove, a shelf with preserving jars, a kind grey-haired landlady with round glasses, floral apron and grey cardigan standing on the right holding a wooden spoon, soft hand-painted cartoon style, lower third kept calm for text, 1600x900, no text.
```

## Wohnblöcke (Rohbilder nach assets/gebaeude_roh/<name>.png, dann `python tools/gebaeude_freistellen.py`)

Bis die Bilder da sind, zeigt das Spiel die alten Wohnblöcke.

### wohnblock_industrie_4.png (Arbeiter-Wohnblock nach dem Umbau, gilt für alle Arbeiterblöcke)
Unbedingt das Bild `assets/gebaeude/wohnblock_industrie_1.png` mit hochladen. Der Rohbau bleibt, nur Fassade, Fenster, Balkone und Hof werden neu.

```
Edit the uploaded picture. Keep the building shell exactly as it is: the same L-shaped block with the inner corner facing the viewer, the same five storeys, the same size, roof outline, chimneys, window positions, door positions, camera angle, plot shape and position in the image. Do not move, add or remove any part of the structure. Only renovate it: new warm light insulating plaster facade with a red brick ground floor, new modern tight windows with white frames in the same openings, new wooden and steel balconies with flower boxes where the old balconies are, solar panels on the flat roof. Renovate the yard: the coal heap is gone, instead a bicycle shelter, a rain barrel, vegetable beds, green grass, the dead tree is now a young green tree, repaired fence. Same hand-drawn ink and watercolor style, brighter and friendlier colors, plain pure white background, no text, no people.
```

### fischzucht_1.png (ab 1982)

```
Isometric game building illustration, hand-drawn ink outlines with soft watercolor and
gouache shading, slightly weathered, detailed but readable, style of a classic city
building game. Camera: true isometric 2:1 view from the south, 30 degrees from above,
light from the upper left, soft shadow to the lower right.
The building stands on its own square plot of 3x3 isometric tiles, the plot is a
diamond shape with grass, paths and a low fence along the edges, the plot fills the
full image width. Nothing outside the plot.
Plain pure white background, no text, no labels, no logo, no border, no people.
Square image 1024x1024, plot centered, bottom tip of the diamond close to the lower edge.
Building: a small natural fish farm: two shallow earth ponds with reeds, water lilies and grassy banks filling most of the plot, a narrow wooden footbridge and a small sluice gate between them, a round raised basin with clear flowing water for young fish, a little wooden fisherman's hut with nets hanging to dry, a small rowing boat, buckets and willow trees
```

### dachgartenblock_1.png (ab 1980)

```
Isometric game building illustration, hand-drawn ink outlines with soft watercolor and
gouache shading, slightly weathered, detailed but readable, style of a classic city
building game. Camera: true isometric 2:1 view from the south, 30 degrees from above,
light from the upper left, soft shadow to the lower right.
The building stands on its own square plot of 3x3 isometric tiles, the plot is a
diamond shape with grass, paths and a low fence along the edges, the plot fills the
full image width. Nothing outside the plot.
Plain pure white background, no text, no labels, no logo, no border, no people.
Square image 1024x1024, plot centered, bottom tip of the diamond close to the lower edge.
Building: a friendly small-town apartment block from around 1980, four storeys, flat roof that is completely a lush roof garden: raised vegetable beds, flowers, small shrubs, a wooden pergola with climbing plants, a little garden shed, a rain barrel, benches and a safe railing around the edge; cream plaster walls with brown and orange balconies full of flower boxes, ivy on one wall, simple wooden entrance door, bicycle rack and a small lawn with a young tree in front, no solar panels
```

### niedrigblock_1.png (ab 1990)

```
Isometric game building illustration, hand-drawn ink outlines with soft watercolor and
gouache shading, slightly weathered, detailed but readable, style of a classic city
building game. Camera: true isometric 2:1 view from the south, 30 degrees from above,
light from the upper left, soft shadow to the lower right.
The building stands on its own square plot of 3x3 isometric tiles, the plot is a
diamond shape with grass, paths and a low fence along the edges, the plot fills the
full image width. Nothing outside the plot.
Plain pure white background, no text, no labels, no logo, no border, no people.
Square image 1024x1024, plot centered, bottom tip of the diamond close to the lower edge.
Building: a 1990s low-energy apartment block, four storeys, thick insulated walls in pale yellow and terracotta, double glazed windows with wooden frames, simple pitched roof with a few solar water heating panels, balconies, bicycle shed, young trees
```

### passivblock_1.png (ab 2000)

```
Isometric game building illustration, hand-drawn ink outlines with soft watercolor and
gouache shading, slightly weathered, detailed but readable, style of a classic city
building game. Camera: true isometric 2:1 view from the south, 30 degrees from above,
light from the upper left, soft shadow to the lower right.
The building stands on its own square plot of 3x3 isometric tiles, the plot is a
diamond shape with grass, paths and a low fence along the edges, the plot fills the
full image width. Nothing outside the plot.
Plain pure white background, no text, no labels, no logo, no border, no people.
Square image 1024x1024, plot centered, bottom tip of the diamond close to the lower edge.
Building: a 2000s passive house apartment block, compact cube shape, very thick walls with deep window reveals, large windows on the sunny side with external wooden sun shutters, white and natural wood facade, flat roof with solar panels and a small ventilation unit, green front garden
```

### klimablock_1.png (ab 2010)

```
Isometric game building illustration, hand-drawn ink outlines with soft watercolor and
gouache shading, slightly weathered, detailed but readable, style of a classic city
building game. Camera: true isometric 2:1 view from the south, 30 degrees from above,
light from the upper left, soft shadow to the lower right.
The building stands on its own square plot of 3x3 isometric tiles, the plot is a
diamond shape with grass, paths and a low fence along the edges, the plot fills the
full image width. Nothing outside the plot.
Plain pure white background, no text, no labels, no logo, no border, no people.
Square image 1024x1024, plot centered, bottom tip of the diamond close to the lower edge.
Building: a 2010s climate-friendly apartment block built with timber, five storeys, wooden facade, green roof with plants, many solar panels, vertical garden on one wall, large balconies with plants, cargo bikes and an electric car charging post
```

## Max wird mit jedem Jahrzehnt älter (Stand 18.12.2026)

Rollen: 1980 Student (`max.png`), 1990 Erfinder, 2000 Unternehmer (`max_unternehmer.png`, gibt es schon), 2010 Direktor, 2020 Bürgermeister, 2030 Tycoon. Fehlt ein Bild, gilt das der Rolle davor, bis dahin bleibt alles wie bisher. Jede neue Rolle braucht ein Standbild und ein Laufbild (vier Schritte).

Ablauf je Rolle: Standbild nach `assets/bogen_roh/max_<rolle>.png`, Laufbild nach `assets/bogen_roh/max_<rolle>_lauf.jpeg` legen und mir Bescheid sagen. Ich stelle frei und schneide: `python tools/laufbild_teilen.py assets/bogen_roh/max_<rolle>_lauf.jpeg max_<rolle>_lauf`. Rollen-Namen: erfinder, direktor, buergermeister, tycoon.

Immer das Standbild von `assets/max.png` zum Hochladen dazunehmen, damit Gesicht und Stil gleich bleiben. Max wird mit jedem Jahrzehnt etwa zehn Jahre älter (Handbuch: 2020 ist er 60).

### Erfinder (1990er, etwa 30)
```
The same young man as in the uploaded picture, same face, same drawing style and same proportions, now about 30 years old and an inventor: a white lab coat open over a green shirt, rolled-up sleeves, safety goggles pushed up on his forehead, dark blue jeans, sturdy brown boots, a small screwdriver in one hand and a rolled-up blueprint under the other arm, curious friendly smile, one person, full body from head to feet, standing, same viewing direction as the uploaded picture, plain pure white background, no shadow, no text.
```

### Direktor (2010er, etwa 50)
```
The same man as in the uploaded picture, same face and drawing style, now about 50 years old, a few gray hairs at the temples and a few small smile lines, a company director of a green company: dark green suit jacket, white shirt, a subtle green tie, dark trousers, polished brown shoes, a tablet in one hand, calm self-assured smile, one person, full body from head to feet, standing, same viewing direction, plain pure white background, no shadow, no text.
```

### Bürgermeister (2020er, etwa 60)
```
The same man as in the uploaded picture, same face and drawing style, now about 60 years old with gray hair and a short gray beard, the mayor of a town: dignified dark green coat over a suit, white shirt, a golden mayor's chain around his neck, a rolled document in one hand, warm and wise smile, one person, full body from head to feet, standing, same viewing direction, plain pure white background, no shadow, no text.
```

### Tycoon (2030er, etwa 70)
```
The same man as in the uploaded picture, same face and drawing style, now about 70 years old with white hair, a well-kept white beard and a relaxed upright posture, a respected green tycoon: elegant dark green long jacket, a small green leaf pin on the lapel, light trousers, a wooden walking stick with a golden top, proud and kind smile, one person, full body from head to feet, standing, same viewing direction, plain pure white background, no shadow, no text.
```

### Laufbilder für jede Rolle (vier Schritte in einem Bild)
Mit dem neuen Standbild und `assets/max_lauf_1.png` hochladen. Ersetze `<Rolle>` durch Erfinder, Direktor, Bürgermeister oder Tycoon.
```
The <Rolle> from the first uploaded picture, four frames of a walk cycle side by side in one row, walking to the right like in the second uploaded picture: 1 left foot forward, 2 legs passing, 3 right foot forward, 4 legs passing. Exactly the same person, clothes, size and ground line in all four frames, full body, clearly separated by white space, plain pure white background, no shadow, no text, wide image.
```

## Max als junger Unternehmer (jetzt ab 2000)

Ohne diese Bilder bleibt Max wie als Student. Bei beiden Prompts die alten Bilder mit hochladen.

### 1. Standbild: `assets/max_unternehmer.png`
Mit `assets/max.png` hochladen.
```
The same young man as in the uploaded picture, same face, same hair, same drawing style and same proportions, now a few years older and a young entrepreneur: smart dark green blazer with rolled-up sleeves over a light shirt, no tie, dark blue jeans, clean brown shoes, a leather notebook under one arm, confident friendly smile, one person, full body from head to feet, standing, same viewing direction as the uploaded picture, plain pure white background, no shadow, no text.
```

### 2. Laufbilder: ein Bild mit vier Schritten
Mit dem neuen Standbild und `assets/max_lauf_1.png` hochladen. Ich schneide die vier Figuren dann auseinander (`max_unternehmer_lauf_1.png` bis `_4.png`).
```
The young entrepreneur from the first uploaded picture, four frames of a walk cycle side by side in one row, walking to the right like in the second uploaded picture: 1 left foot forward, 2 legs passing, 3 right foot forward, 4 legs passing. Exactly the same person, clothes, size and ground line in all four frames, full body, clearly separated by white space, plain pure white background, no shadow, no text, wide image.
```

## Max' grünes Haus (assets/gebaeude/maxhaus_1.png, ab 1990)

Als Stilvorlage ein Wohnhaus-Bild aus dem Spiel mit hochladen.

```
Isometric game building illustration, hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, bright and friendly, style of a classic city building game. Camera: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left, soft shadow to the lower right. The building stands on its own square plot of 2x2 isometric tiles, the plot is a diamond shape with grass, paths and a low wooden fence along the edges, the plot fills the full image width. Nothing outside the plot. Plain pure white background, no text, no labels, no logo, no border, no people. Square image 1024x1024, plot centered, bottom tip of the diamond close to the lower edge.
Building: a modern small eco family house, two storeys, warm wooden facade and white plaster, large south windows, one roof part is a flat green roof with plants and flowers, the other slanted part is covered with solar panels, a small heat pump unit beside the wall, a rain barrel at the gutter, a bicycle shelter, a vegetable bed and a young fruit tree in the garden
```


## Max' Wohnzimmer (assets/zimmer_wohnzimmer.png, 1600x900)
```
Gezeichneter Cartoon-Innenraum im Querformat 16:9, gleicher Stil wie die anderen Zimmerbilder. Ein gemütliches, helles Wohnzimmer in einem umweltfreundlichen Haus der 1990er: Holzboden, Sofa mit Wolldecke, Lesesessel, Bücherregal, viele Zimmerpflanzen, großes Fenster mit Blick auf die Stadt und Solarmodule auf dem Nachbardach, niedriger Tisch mit Notizblock, Skizzen und einer Teetasse, Stehlampe. Keine Personen, keine Werkbank, kein Labor, kein Text. Möbel in den oberen zwei Dritteln, unten ruhiger Boden.
```

## Geheimlabor im Keller (assets/zimmer_geheimlabor.png, 1600x900)
```
Gezeichneter Cartoon-Innenraum im Querformat 16:9, gleicher Stil wie die anderen Zimmerbilder. Ein geheimes, sehr modernes Forschungslabor im Keller um das Jahr 2000: Ziegelgewölbe mit neuen Metallregalen, versteckte Tür hinter einem Regal, Arbeitstische mit Glaskolben, Röhrenmonitore und Computer, ein Tank mit grünen Algen, ein Sandbehälter mit Rohren, Pilzblöcke in einem Regal, warmes Licht und blaue Anzeigen. Keine Personen, kein Text. Möbel in den oberen zwei Dritteln, unten ruhiger Boden.
```

## Max' Zukunftshaus (assets/gebaeude/maxvilla_1.png, ab 2000)
```
Isometrische Ansicht, gleicher Zeichenstil, Blickwinkel und helle Farben wie die anderen Gebäude, quadratisches Grundstück, freigestellt vor einfarbig magentafarbenem Hintergrund. Ein großes, sehr modernes grünes Wohnhaus um das Jahr 2000: helles Holz und große Glasfronten, zwei Stockwerke, Flachdach mit Gründach, viele Solarmodule, Wärmepumpe an der Seite, Regenwassertank, Teich, Obstbäume, Gemüsebeete, Fahrräder, ein kleines Elektroauto an der Ladesäule. Ein schmales Kellerfenster mit bläulichem Licht verrät das Labor. Haustür vorne in der Mitte. Keine Personen, kein Text.
```

## Asphalt von oben (assets/boden/asphalt.png, freiwillig)
```
Nahtlos kachelbare Textur von oben, gezeichneter Cartoon-Stil: glatter dunkelgrauer Asphalt mit feiner Körnung, ohne Markierungen, ohne Schatten, quadratisch 1024x1024.
```

## Max' Verkaufsladen: Gebäude, Verkäufer und Raum auf einem Bild
Speichern als `assets/dreier_roh/verkaufsladen.png` (oder .jpeg), dann `python tools/dreierbild_teilen.py verkaufsladen` und `python tools/vorschau_bilder.py`.

```
One square image 1:1 with THREE separate illustrations on a plain pure white background, clearly separated by white space, no frames, no text, no labels, no logo. Family-friendly city building game, hand-drawn ink outlines with soft watercolor and gouache shading, warm slightly weathered look, Germany in the 1990s. Use the uploaded picture only as a reference for the drawing style.
TOP LEFT (about 60 percent of the width, upper 40 percent of the image): a small bright shop of the 1990s: one storey with a large shop window showing electronic devices and boxes, a green and white striped awning, a flat green roof with a few solar panels, wooden crates at the entrance, a bicycle stand with bicycles and a young tree, all standing on ONE shared diamond-shaped plot of 3 by 3 tiles with paving, a little grass and a low fence around the whole plot, isometric 2:1 view from the south, 30 degrees from above, light from the upper left, the plot fills the whole width of this part, no people.
TOP RIGHT (the other 40 percent, upper 40 percent): Toni, a friendly shop keeper around 40, short blond hair, clean-shaven with no moustache, no glasses, orange shirt with rolled-up sleeves, green apron, jeans, holding a cardboard box with a small electronic device, one friendly cartoon person, full body from head to feet, standing, welcoming smile, on white background, no shadow on the floor.
BOTTOM (the whole width, lower 55 percent): the inside of the shop, a wide 16:9 room seen from the front like a stage with back wall and floor: wooden shelves with boxes and small electric devices, a sales counter with an old cash register, a large shop window to a town street with trees, a few potted plants, no people in the room, the lower part of the room is calm floor.
```

## Max' Technikwerk: Gebäude, Vorarbeiterin und Raum auf einem Bild
Bis das Bild da ist, zeigt das Spiel das Montagewerk. Speichern als `assets/dreier_roh/technikwerk.png`, dann `python tools/dreierbild_teilen.py technikwerk` und `python tools/vorschau_bilder.py`.

```
One square image 1:1 with THREE separate illustrations on a plain pure white background, clearly separated by white space, no frames, no text, no labels, no logo. Family-friendly city building game, hand-drawn ink outlines with soft watercolor and gouache shading, warm slightly weathered look, Germany in the 1990s. Use the uploaded picture only as a reference for the drawing style.
TOP LEFT (about 60 percent of the width, upper 40 percent of the image): a medium workshop factory for machines: a long brick hall with a sawtooth roof with solar panels, a big open roller gate showing a half-built engine and a boiler, an outdoor crane, stacks of steel pipes and plastic barrels at the side, a small office annex, a bicycle stand and young trees, all standing on ONE shared diamond-shaped plot of 3 by 3 tiles with paving, a little grass and a low fence around the whole plot, isometric 2:1 view from the south, 30 degrees from above, light from the upper left, the plot fills the whole width of this part, no people, no smoke.
TOP RIGHT (the other 40 percent, upper 40 percent): Mara, a master mechanic around 45, short dark hair under a cap, blue work jacket with the sleeves rolled up, work trousers, safety boots, holding a large wrench and a small electric motor, one friendly cartoon person, full body from head to feet, standing, confident smile, on white background, no shadow on the floor.
BOTTOM (the whole width, lower 55 percent): the inside of the machine workshop, a wide 16:9 room seen from the front like a stage with back wall and floor: a big workbench with an engine block, a lathe and a drill press, a boiler on a stand, shelves with steel pipes, plastic parts and gears, a hanging chain hoist, large windows, no people in the room, the lower part of the room is calm floor.
```

## I. Sägewerk mit Holzplatz (4x4, 3 Ausbaustufen)

Ziel: `assets/gebaeude/saegewerk_1.png`, `saegewerk_2.png`, `saegewerk_3.png` (Rohbilder nach `assets/bogen_roh/`, dann freistellen). Immer das Biomasse-Bild als Stil-Vorlage mit hochladen. Grund-Prompt von oben benutzen, `[GRÖSSE]` = 4x4.
Umwelt-Bezug (für den Spieltext): Holz aus nachhaltiger Forstwirtschaft, für jeden gefällten Baum wird einer nachgepflanzt; Sägespäne werden zu Pellets.

**Stufe 1: altes Sägewerk (1980er)**
```
[GRÖSSE]=4x4. Building: an old family sawmill with a long weathered wooden shed with a corrugated metal roof, a tall saw blade house, a small rusty chimney with a bit of smoke, a big open timber yard (Holzplatz) filling the front half of the plot with stacks of raw logs, piles of sawn boards on wooden racks, a log crane on rails, a tractor with a trailer, sawdust heaps, a muddy dirt yard, wooden fence.
```
**Stufe 2: modernisiert (1990er)**
```
[GRÖSSE]=4x4. Same sawmill, same position and same size as stage 1, but renovated: the shed has new fresh wood cladding and a green metal roof, a sawdust filter silo next to the chimney (no smoke), the timber yard is tidy with neat log stacks sorted by size, a modern yellow log loader, a few young trees planted along the fence, a small sign with a green leaf, gravel instead of mud.
```
**Stufe 3: grünes Holzwerk (2000er)**
```
[GRÖSSE]=4x4. Same sawmill, same position and same size, now a modern green timber works: solar panels on the roof, a pellet press building with bagged wood pellets on pallets, covered board storage, an electric log loader, rows of young trees in a nursery strip at the edge of the plot (replanting), flower strip along the fence, a small charging station, clean tidy yard, no smoke at all.
```

## J. Max' Zukunftshaus: Wohnzimmer und Geheimlabor, viel moderner (ab 2000)
Gelten nur, wenn Max in der Villa wohnt. Bilder 1600x900 (16:9), gleicher Stil wie die anderen Zimmerbilder. Dateinamen:
`assets/zimmer_wohnzimmer_villa.png` und `assets/zimmer_geheimlabor_villa.png`. Fehlt ein Bild, nimmt das Spiel das alte Zimmerbild.

### Wohnzimmer (Villa)
```
Gezeichneter Cartoon-Innenraum im Querformat 16:9, gleicher Stil wie die anderen Zimmerbilder, aber viel moderner und größer wirkend. Ein riesiges, helles Wohnzimmer in einem hochmodernen Zukunftshaus: raumhohe Glasfront mit Blick auf eine grüne Stadt mit Windrädern und Solardächern, offener Raum mit hoher Decke, helles Holz und weißer Sichtbeton, tiefes modulares Sofa, ein schwebender Kamin ohne Rauch, Wandbildschirm mit Klimadaten, Zimmerpflanzen-Wand (Vertikalgarten), kleiner Schreibtisch mit Hologramm-Skizze, Ladestation für ein E-Bike, Solar-Stehlampe, sanftes warmes Licht. Keine Personen, kein Labor, kein Text. Möbel in den oberen zwei Dritteln, unten ruhiger Boden.
```

### Geheimlabor (Villa), kommt erst ab 2010 (bis dahin bleibt das alte Bild)
```
Gezeichneter Cartoon-Innenraum im Querformat 16:9, gleicher Stil wie die anderen Zimmerbilder, aber viel moderner und größer wirkend. Ein geheimes Hightech-Forschungslabor im Keller eines Zukunftshauses: glatte weiße und graphitfarbene Wände mit LED-Streifen, große Flachbildschirme mit Diagrammen, ein Algen-Bioreaktor aus Glasröhren mit grün leuchtender Flüssigkeit, ein 3D-Drucker, ein kleiner Windkanal hinter Glas, Regale mit Pilzblöcken und Pflanzen unter Pflanzenlampen, eine halb offene Geheimtür im Bücherregal, blaue und grüne Anzeigen, saubere Arbeitstische. Keine Personen, kein Text. Möbel in den oberen zwei Dritteln, unten ruhiger Boden.
```

### Gebäude Zukunftshaus (4x4), falls auch das Haus moderner und größer werden soll
Stil-Vorlage Biomasse-Bild hochladen. Datei: `assets/gebaeude/maxvilla_1.png`.
```
Isometric game building illustration, hand-drawn ink outlines with soft watercolor and gouache shading, style of a classic city building game, camera true isometric 2:1 from the south, 30 degrees from above, light from the upper left. The building stands on its own square plot of 4x4 isometric tiles with a low fence, plot fills the full image width, plain pure white background, no text, no people, square image 1024x1024.
Building: a large, very modern futuristic green villa: flowing curved white concrete and light wood shapes, huge glass walls, three levels with terraces full of plants, a green roof garden with a small wind turbine, solar panels on every roof, a glass dome over the basement lab with a soft blue glow, a pond, an electric car at a charging station, fruit trees, entrance door in the middle of the front side.
```

## Sägewerk: Gebäude, Sägemeister und Raum auf einem Bild (ersetzt das Stufe-1-Bild aus Abschnitt I)
Speichern als `assets/dreier_roh/saegewerk.png`, dann `python tools/dreierbild_teilen.py saegewerk` und `python tools/vorschau_bilder.py`. Stufe 2 und 3 bleiben einzelne Bilder aus Abschnitt I.

```
One square image 1:1 with THREE separate illustrations on a plain pure white background, clearly separated by white space, no frames, no text, no labels, no logo. Family-friendly city building game, hand-drawn ink outlines with soft watercolor and gouache shading, warm slightly weathered look, Germany in the 1980s. Use the uploaded picture only as a reference for the drawing style.
TOP LEFT (about 60 percent of the width, upper 40 percent of the image): an old family sawmill: a long weathered wooden shed with a corrugated metal roof, a tall saw house, a small rusty chimney with a little smoke, and in front a big open timber yard (Holzplatz) with stacks of raw logs, boards drying on wooden racks, a log crane on rails, a tractor with a trailer, sawdust heaps, all standing on ONE shared diamond-shaped plot of 4 by 4 tiles with a muddy yard, a little grass and a low wooden fence around the whole plot, isometric 2:1 view from the south, 30 degrees from above, light from the upper left, the plot fills the whole width of this part, no people.
TOP RIGHT (the other 40 percent, upper 40 percent): Sepp, the sawmill master, a sturdy friendly man around 55, grey moustache, red checked wool shirt, brown work trousers, leather apron, ear protection hanging around his neck, wood-chip dusted boots, holding a fresh wooden board under one arm, one friendly cartoon person, full body from head to feet, standing, proud smile, on white background, no shadow on the floor.
BOTTOM (the whole width, lower 55 percent): the inside of the sawmill, a wide 16:9 room seen from the front like a stage with back wall and floor: a big circular saw and a band saw on a long work bench with a log being cut, stacks of fresh boards, a workbench with tools, sawdust on the floor, a big sliding door to the timber yard with logs outside, a chalkboard with simple drawings, warm light from high windows, no people in the room, the lower part of the room is calm floor.
```

Für den Spieltext (Umwelt): Holz nur aus nachhaltiger Forstwirtschaft (für jeden gefällten Baum wird einer nachgepflanzt), Sägespäne werden zu Pellets und ersetzen Heizöl.

## R) Brachvogels Werksgelände (Alte Fabrik, Grundstück 5 x 5; Stufe 1 ist fertig, gemalter Rauch wurde entfernt)
Datei: `assets/gebaeude_roh/fabrikwerk_1.png`, danach `python tools/gebaeude_freistellen.py`. Das Spiel nimmt das Bild
von selbst; bis dahin stehen zwei alte Hallen auf dem Gelände. Querformat, mindestens 2048 x 1400.

```
Isometric game building illustration, hand-drawn ink outlines with soft watercolor and
gouache shading, slightly weathered, detailed but readable, style of a classic city
building game. Camera: true isometric 2:1 view from the south, 30 degrees from above,
light from the upper left, soft shadow to the lower right.
One large industrial works site on a single RECTANGULAR plot of 6 x 4 isometric tiles:
the long side (6 tiles) runs from the upper left to the lower right, the short side
(4 tiles) from the lower left to the upper right. The plot fills the full image width,
with cobblestones and an old brick wall with iron fence along the edges. Nothing outside
the plot. On the plot: a large old red-brick factory with sawtooth roof and four tall
smoking brick chimneys; an old office tower of dark red brick, five floors, with a clock
and a company flag; a big arched entrance portal with iron gate in the front wall; a
shipping station with loading ramp, roll-up doors, stacked crates and two old trucks.
Dirty, grey soot, smoggy, 1980s industrial town.
Plain pure white background, no text, no labels, no logo, no border, no people.
```

Für den sauberen Umbau `fabrikwerk_4.png`: siehe Abschnitt S.

## Chemiewerk Brachvogel (`chemiewerk`, 4×4, ab 2000)
Gespeichert als `assets/gebaeude_roh/chemiewerk_1.png`, dann `python tools/gebaeude_freistellen.py`.
Grund-Prompt von oben, `[GRÖSSE]` = `4x4`, `[BESCHREIBUNG]` =
```
an old, dirty chemical plant owned by a greedy coal baron: tall silver distillation columns,
large round storage tanks and spherical gas tanks, a tangle of pipes on steel bridges,
two red-and-white striped chimneys with grey-yellow smoke, a flare stack with a small flame,
rusty metal sheds, barrels and a loading bay with a tank truck, grey stained concrete,
hardly any green. No signs, no lettering.
```

## Großkraftwerk Brachvogel (`grosskraftwerk`, 4×4, ab 2000)
Gespeichert als `assets/gebaeude_roh/grosskraftwerk_1.png`, dann `python tools/gebaeude_freistellen.py`.
Grund-Prompt von oben, `[GRÖSSE]` = `4x4`, `[BESCHREIBUNG]` =
```
a huge dirty coal power plant owned by a greedy coal baron: two wide concrete cooling towers
with white steam, one very tall red-and-white striped chimney with dark grey smoke, a big
grey boiler house, long covered conveyor belts, a large black coal pile with an excavator,
transformers and high-voltage lines, grey stained concrete, hardly any green. No signs,
no lettering.
```

## S) Geschichte 2020: Max wird Bürgermeister (4 Bilder)

### 1. Grünes Stahlwerk `fabrikwerk_4` (in `assets/gebaeude_roh/`)
Das Bild des alten Fabrikgeländes (`fabrikwerk_1`) als Vorlage hochladen. Querformat, mindestens 2048 x 1400.
```
Use the uploaded image as reference for camera angle, plot shape and drawing style. Same isometric view,
same plot, plain pure white background, no text, no people. The same site rebuilt as a modern green steel
works of the year 2025: a bright modern melting hall with an electric arc furnace glowing softly behind a
large glass front, neat stacks of sorted scrap metal, new shiny steel coils and beams ready for delivery,
solar panels on every roof, green roofs, the old brick office tower renovated with its clock, the old
chimneys gone except one kept as a monument without smoke, electric trucks, trees and flower strips,
a low green fence. No smoke, no coal, bright friendly colors.
```

### 2. Neuer Kohleplatz `kohlelager_neu_1` (in `assets/gebaeude_roh/`, Grundstück 4x4)
Grund-Prompt von oben, `[GRÖSSE]` = `4x4`, `[BESCHREIBUNG]` =
```
a former coal yard turned into an energy meadow by the river: rows of solar panels standing high above a
colourful flower meadow, sheep grazing between them, a small battery container, a clear rain water pond
with reeds, a wooden footpath and a bench, young trees. No coal, no smoke, no signs.
```

### 3. Max' Büro im Rathaus `zimmer_rathaus_max` (16:9)
```
Wide 16:9 room of a family-friendly cartoon game, hand-drawn ink outlines with soft watercolor and gouache
shading, seen from the front like a stage with back wall and floor: a bright mayor's office in a German town
hall around 2020, a big wooden desk with a laptop, a city map with green areas on the wall, tall windows with
a view over a clean green town with wind turbines and a church, plants, a model of a solar roof, a town flag
with a green leaf. No people, no text, the lower part of the room is calm floor.
```

### 4. Sekretärin `npc_sommer` (Ganzkörper, weißer Hintergrund)
```
Frau Sommer, a friendly young town hall secretary around 25, auburn hair in a ponytail, round green glasses,
mustard yellow cardigan, dark blue trousers, holding a tablet, one friendly cartoon person, full body from head to
feet, standing, warm smile, hand-drawn ink outlines with soft watercolor and gouache shading, plain pure
white background, no shadow, no text.
```

## H) Labor 2 bei Frau Huber (`assets/zimmer_altstadt_r.png`, 20.12.2026)

Frau Huber selbst gibt es schon (`assets/npc_altstadt_r.png`). Es fehlt nur ihr Hinterzimmer im Wohnblock der Altstadt, das Max als Labor mietet. Frau Huber steht NICHT im Bild (sie ist eigene Figur und geht nach der Begrüßung weg). Speichern als `assets/zimmer_altstadt_r.png` (1600x900).

```
Wide 16:9 room of a family-friendly cartoon game, hand-drawn ink outlines with soft watercolor and gouache
shading, seen from the front like a stage with back wall and floor, around 1990: the cosy back room of an old
lady's flat in an old town apartment building, flowered wallpaper, a crocheted doily and a pot plant on the
windowsill, an old wooden wardrobe, a framed family photo, a radiator under the window. A young inventor has
turned half of the room into a small workshop lab: a sturdy wooden workbench with a vise, a soldering station,
a desk lamp, test tubes in a rack, a small solar panel and a tiny wind wheel model, a shelf with labelled boxes
and tools on a pegboard, cables neatly tied. Window with a view of grey rooftops and some green trees. No
people, no text, no logo, the lower third of the image is calm floor (wooden floorboards with a rug).
```

## T) Moderner Umbau: Stahlwerk, Glashütte und Zementwerk ohne Schornstein (22.12.2026; fertige Prompts mit Grund-Prompt in docs/prompts_jetzt.md, auch zementwerk_4)

Nach dem Umbauen zeigt das Spiel von selbst `<id>_4.png`, sobald es da ist. Mit dem Grund-Prompt von oben verwenden, speichern in `assets/gebaeude_roh/`, dann `python tools/gebaeude_freistellen.py`. Gleicher Grundriss wie das alte Bild, damit der Umbau wiedererkennbar bleibt.

### 1. Stahlwerk modern `giesserei_4` (`[GRÖSSE]` = `6x6`)
```
the same steel works rebuilt as a modern clean factory, about the year 2010: the long hall with
the same shape, but bright light grey and green metal walls, large glass windows, the whole roof
covered with solar panels, NO chimneys at all, instead a modern electric arc furnace building with
a silver box and thick power cables to a small green transformer, an overhead crane over neat
stacks of new steel beams, a clean concrete yard, a short rail siding with a modern flat wagon,
scrap metal sorted in tidy bays for recycling, trees and hedges along the fence, a few bicycles.
No smoke, no signs, no lettering.
```

### 2. Glashütte modern `glashuette_4` (`[GRÖSSE]` = `4x4`)
```
the same glassworks rebuilt as a modern clean factory, about the year 2010: the brick hall with
the same shape, but cleaned bricks, large new glass windows and a bright green roof with solar
panels, NO chimney at all, instead a small modern electric melting furnace annex with a silver
heat exchanger and pipes, glass recycling containers in green, brown and white next to a sorting
belt with piles of clean glass shards, pallets with new bottles and window panes, the little
office house with solar roof, flower beds, trees and a hedge along the fence.
No smoke, no signs, no lettering.
```

## U) Brücke 1990er, Bahnschranke, Holzfäller, Riesenrad-Gondel (22.12.2026, Wunsch des Nutzers)

Brücke und Bahnschranke kurz mit Steckbrief: docs/bruecke_schranke.md.
Heute zeichnet der Code alle vier selbst (einfache Formen). Mit diesen Bildern sehen sie echter aus.
Freigestellt (transparenter Hintergrund) speichern; danach baut Claude sie ein.

### 1. Brücke der 1990er `bruecke_1990` → `assets/landschaft/bruecke_1990.png`
Ein Stück, das sich wiederholt (eine Kachel lang), schräg wie die Karte (isometrisch, 2:1).
```
Isometric 2:1 game tile, cartoon style, bright and friendly, for a city builder game for kids.
One straight segment of a modern concrete road bridge from the 1990s over a river, seen from
the same isometric angle as the map, running from the lower left to the upper right.
Light grey concrete deck with dark asphalt, a white dashed middle line, a narrow red bike lane
and a footpath on one side, simple blue painted steel railings on both sides, one slim concrete
pillar under the middle standing in a little bit of blue water. The segment must tile seamlessly
at both ends (the ends are cut straight). No cars, no people, no text.
Transparent background, PNG, 512x512.
```

### 2. Bahnschranke `schranke_auf`, `schranke_zu` → `assets/verkehr/schranke_auf.png`, `schranke_zu.png`
Zwei Bilder im selben Stil und Format: einmal offen, einmal geschlossen.
```
Cartoon game sprite, bright and friendly, isometric view (2:1), for a city builder game for kids.
A German railway level crossing barrier (Bahnschranke): a short grey post with a small box,
a long red-and-white striped barrier arm, a red flashing light on a white sign with a black
border and a white St. Andrew's cross (Andreaskreuz) next to it.
Picture A: barrier arm OPEN, pointing straight up, light off.
Picture B: barrier arm CLOSED, lying horizontally to the left, red light glowing.
Both pictures same size and same post position. No train, no road, no text.
Transparent background, PNG, 256x256 each.
```

### 3. Holzfäller `holzfaeller` → Bogen `assets/bogen_roh/bogen_M11.png`, dann `python tools/verkehr_schneiden.py`
Sechs Bilder in einer Reihe, gleich groß, Füße auf gleicher Höhe.
```
Sprite sheet, cartoon style, bright and friendly, for a city builder game for kids, isometric
view from the front-left. One forest worker (lumberjack) from Germany in the 1980s: red-black
checked shirt, green work trousers, orange safety helmet with a face visor, work gloves, brown
boots, an axe. Six poses in one row, same size, feet on the same line:
1-2: walking with the axe over the shoulder (two steps),
3-4: swinging the axe at a tree (axe up, axe down), tree not shown,
5-6: walking and carrying a short log on the shoulder (two steps).
No text. Plain white background with clear gaps between the poses, PNG, 1536x256.
```

### 4. Riesenrad-Gondel `gondel` → `assets/kirmes/gondel_1.png` bis `gondel_4.png`
Vier Gondeln in verschiedenen Farben, sie hängen immer senkrecht.
```
Cartoon game sprite sheet, bright and friendly, for a city builder game for kids.
Four Ferris wheel gondolas in a row, seen from the front, same size: a round-cornered cabin with
a small curved roof, a short hanging bar with a ring on top, big windows, two happy little
passengers waving inside. Colours: 1 red, 2 yellow, 3 blue, 4 green, each with white trim.
No wheel, no text. Plain white background with clear gaps, PNG, 1024x256.
```

## Mini-Recycling-Station (minirecycling.png, 2 x 2, Stufe 1)

Isometrische Cartoon-Ansicht, hell und kindgerecht, freigestellt auf einfarbigem Hintergrund, wie die anderen Gebäude: eine kleine Recycling-Sammelstelle auf einem 2 x 2 Grundstück. Ein kleiner Holzschuppen mit Wellblechdach, davor drei bunte Sammelbehälter für Glas, Papier und Plastik, ein Handwagen mit Flaschenkisten, ein kleines Schild mit Recycling-Zeichen (drei Pfeile im Kreis). Ein freundlicher Helfer in grüner Weste sortiert Flaschen. Zeit: 1980er, einfach und etwas gebraucht, nichts Modernes. Im Spiel steht bis zum eigenen Bild das Bild der Altglas-Sammelstelle (BILD_ERSATZ).

## Zehn neue Gebäude für die frühen 1980er (23.12.2026)
Kommen als Sammelbilder, Bogen 22 und 23 in `docs/bilderbogen.md`. Die Bilder sind fertig.

| id | Name | ab | Größe | Beschreibung |
|---|---|---|---|---|
| radwerkstatt | Fahrrad-Werkstatt | 1980 | 2x2 | small 1980s bicycle repair workshop, brick shed with a wide open wooden gate and a workbench inside, old bicycles leaning at a rack, spare wheels on the wall, an air pump and a wooden tool cart in the yard |
| schrebergarten | Schrebergärten | 1980 | 3x3 | allotment garden colony with four small plots, tiny colourful wooden garden huts, vegetable beds, bean poles, apple trees, rain barrels, a compost heap and narrow gravel paths |
| baeckerei | Dorfbäckerei | 1980 | 2x2 | cosy small-town bakery from around 1980, half-timbered house with a brick oven chimney, big shop window full of bread, striped awning, flour sacks and a delivery bicycle with a basket in front |
| milchhof | Milchhof mit Pfandflaschen | 1981 | 2x2 | small dairy with a white tiled building and a round silver milk tank, stacks of crates with glass milk bottles, metal milk churns on a wooden ramp and an old small milk truck |
| flohmarkt | Flohmarkt | 1981 | 2x2 | open-air flea market on a cobbled square, six wooden stalls with colourful cloth roofs, second-hand books, toys, lamps, chairs and clothes racks, a big tree in the middle |
| zisterne | Regenwasser-Speicher | 1981 | 2x2 | rainwater storage station: a large round wooden water tank and a low brick cistern with a hand pump, a small shed whose gutters lead into the tanks, watering cans and green flower beds around |
| busbahnhof | Busbahnhof | 1982 | 3x3 | small-town bus station from the early 1980s, long platform roof with curved concrete beams, two old cream and red city buses at the stops, a waiting hall with a big clock without numbers, benches and trees |
| froschteich | Froschteich | 1982 | 3x3 | natural frog pond biotope with reeds, water lilies, a wooden boardwalk and a small lookout hide, wildflower meadow, willow trees and a pile of dead wood for insects |
| luftmess | Luftmessstation | 1983 | 2x2 | 1980s air quality monitoring station: a white container cabin with intake pipes and round filter heads on the roof, a slim lattice mast with a wind vane and anemometer, a warning lamp, lawn and a small gravel path |
| energieberatung | Energieberatung | 1984 | 2x2 | friendly energy advice centre in a renovated townhouse, half of the front wall opened to show thick insulation layers, new double-glazed windows, a small model boiler and radiators in the shop window, bench and flower tubs |

## Zimmer für Brachvogels neue Werke (assets/zimmer_grosskraftwerk.png, assets/zimmer_chemiewerk.png)

Bis die Bilder da sind, zeigt das Spiel die Räume vom Kraftwerk und vom Stahlwerk.

- **zimmer_grosskraftwerk**: Gezeichnetes Cartoon-Bild im selben Stil wie die anderen Zimmer, Querformat 16:9, Leitwarte eines großen Kohlekraftwerks der 1980er: lange Pulte mit runden Zeigern und Lämpchen, großes Fenster mit Blick auf zwei Kühltürme mit Dampf und einen rauchenden Schornstein. Keine Personen, keine Schrift, unten freier Boden.
- **zimmer_chemiewerk**: Gezeichnetes Cartoon-Bild im selben Stil wie die anderen Zimmer, Querformat 16:9, Halle eines alten Chemiewerks der 1980er: große Kessel und Tanks, viele Rohre mit Ventilen, Fässer, ein Pult mit Zeigern, trübe Fenster. Keine Personen, keine Schrift, unten freier Boden.
