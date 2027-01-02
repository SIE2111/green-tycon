# Menschen und Fahrzeuge für die Karte

Bisher zeichnet das Spiel Menschen, Räder, Autos, Busse und Lastwagen aus einfachen Formen. Hier sind die Prompts für schöne Bilder.

- **Vorlage zum Hochladen:** `assets/gebaeude/wuerstelbude_1.png` (zeigt Blickwinkel und Stil)
- **Aufbau:** je Bogen 4 Figuren, oben von vorn, unten dieselbe von hinten. Links und rechts spiegelt das Spiel selbst.
- **Zielnamen:** `assets/verkehr/<id>_v.png` (vorn) und `<id>_h.png` (hinten)

Diese Datei wird erzeugt mit `python tools/verkehrsbogen.py`, Texte dort ändern.

## Bogen V1: Autos 1980er und 1990er

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Kleinwagen | `auto_klein_alt` | 1980 bis 1998 |
| 2 | Limousine | `auto_limousine_alt` | 1980 bis 1998 |
| 3 | Kombi | `auto_kombi_alt` | 1980 bis 1998 |
| 4 | Lieferwagen | `lieferwagen_alt` | 1980 bis 1998 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different vehicles, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the vehicle drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above.
Bottom row: the same vehicle drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above. Same design, same colours and same size as the drawing above it.
All wheels stand on the ground. The windows are light blue glass, no driver visible. No licence plate text, no brand logo, no exhaust smoke. All four vehicles are drawn equally long, no matter how big they are in reality.
Column 1: small boxy 1970s hatchback car, faded orange paint, chrome bumpers
Column 2: boxy 1980s family sedan, dull olive green paint
Column 3: long boxy 1980s station wagon, beige paint, luggage on a roof rack
Column 4: old rounded 1970s delivery van, cream and dark red paint
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V2: Autos 1998 bis 2020

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Kleinwagen | `auto_klein` | 1998 bis 2025 |
| 2 | Kombi | `auto_kombi` | 1998 bis 2025 |
| 3 | Familien-Van | `auto_van` | 1998 bis 2025 |
| 4 | Lieferwagen | `lieferwagen` | 1998 bis 2025 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different vehicles, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the vehicle drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above.
Bottom row: the same vehicle drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above. Same design, same colours and same size as the drawing above it.
All wheels stand on the ground. The windows are light blue glass, no driver visible. No licence plate text, no brand logo, no exhaust smoke. All four vehicles are drawn equally long, no matter how big they are in reality.
Column 1: small rounded 2000s city car, bright red paint
Column 2: modern station wagon, silver paint
Column 3: modern family minivan, dark blue paint
Column 4: modern high delivery van, plain white paint without any writing
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V3: Elektroautos ab 2012

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | E-Kleinwagen | `eauto_klein` | 2012 bis 2040 |
| 2 | E-Limousine | `eauto_limousine` | 2015 bis 2040 |
| 3 | E-Lieferwagen | `eauto_lieferwagen` | 2015 bis 2040 |
| 4 | Solar-Auto | `eauto_solar` | 2028 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different vehicles, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the vehicle drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above.
Bottom row: the same vehicle drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above. Same design, same colours and same size as the drawing above it.
All wheels stand on the ground. The windows are light blue glass, no driver visible. No licence plate text, no brand logo, no exhaust smoke. All four vehicles are drawn equally long, no matter how big they are in reality.
Column 1: cute small electric city car, mint green paint, white roof, closed smooth front without a grille
Column 2: sleek electric sedan, light blue paint, glass roof, closed smooth front without a grille
Column 3: small boxy friendly electric delivery van, white and leaf green paint
Column 4: futuristic rounded small car, white paint, dark blue solar cells on the roof and the hood
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V4: Busse und große Wagen

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Linienbus 1980 | `bus_alt` | 1980 bis 2000 |
| 2 | Linienbus 2000 | `bus` | 2000 bis 2015 |
| 3 | E-Bus | `ebus` | 2015 bis 2040 |
| 4 | Müllwagen | `muellwagen` | 1980 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different vehicles, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the vehicle drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above.
Bottom row: the same vehicle drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above. Same design, same colours and same size as the drawing above it.
All wheels stand on the ground. The windows are light blue glass, no driver visible. No licence plate text, no brand logo, no exhaust smoke. All four vehicles are drawn equally long, no matter how big they are in reality.
Column 1: 1970s rounded city bus, warm yellow paint with a cream stripe
Column 2: modern low floor city bus, red paint with a white stripe
Column 3: modern electric city bus, green and white paint, flat battery box on the roof
Column 4: friendly orange garbage truck with a round loading body
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V5: Lastwagen

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Alter Laster mit Kisten | `laster_pritsche` | 1980 bis 2005 |
| 2 | Alter Kofferlaster | `laster_koffer_alt` | 1980 bis 2005 |
| 3 | Laster mit Plane | `laster` | 2005 bis 2040 |
| 4 | E-Laster | `elaster` | 2022 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different vehicles, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the vehicle drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above.
Bottom row: the same vehicle drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above. Same design, same colours and same size as the drawing above it.
All wheels stand on the ground. The windows are light blue glass, no driver visible. No licence plate text, no brand logo, no exhaust smoke. All four vehicles are drawn equally long, no matter how big they are in reality.
Column 1: old rounded 1970s flatbed truck, dark blue driver cabin, open wooden loading bed full of wooden crates
Column 2: boxy 1980s delivery truck, dark red driver cabin, closed cream coloured cargo box
Column 3: modern truck, white driver cabin, cargo area covered with a dark green tarpaulin
Column 4: modern electric truck, smooth rounded leaf green driver cabin with a closed front without a grille, white cargo box with dark blue solar cells on the roof
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V6: Sattelschlepper 1980 bis 2020

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Sattelschlepper 1980er | `sattel_80` | 1980 bis 1990 |
| 2 | Sattelschlepper 1990er | `sattel_90` | 1990 bis 2000 |
| 3 | Sattelschlepper 2000er | `sattel_00` | 2000 bis 2012 |
| 4 | Sattelschlepper 2010er | `sattel_10` | 2012 bis 2025 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different vehicles, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the vehicle drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above.
Bottom row: the same vehicle drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above. Same design, same colours and same size as the drawing above it.
All wheels stand on the ground. The windows are light blue glass, no driver visible. No licence plate text, no brand logo, no exhaust smoke. All four vehicles are drawn equally long, no matter how big they are in reality.
Column 1: long semi-trailer truck with three trailer axles, 1980s flat fronted tractor unit in mustard yellow, plain cream box trailer
Column 2: long semi-trailer truck with three trailer axles, 1990s tractor unit in dark red with a small roof spoiler, grey box trailer with side guards
Column 3: long semi-trailer truck with three trailer axles, 2000s aerodynamic tractor unit in deep blue, trailer covered with a light grey tarpaulin
Column 4: long semi-trailer truck with three trailer axles, 2010s streamlined tractor unit in white, white box trailer with side skirts and a small rear spoiler
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V7: Sattelschlepper 2020 bis 2040 (ab 2030 ausgedacht)

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Sattelschlepper mit Fluessiggas | `sattel_20` | 2020 bis 2035 |
| 2 | E-Sattelschlepper | `sattel_e20` | 2022 bis 2035 |
| 3 | Wasserstoff-Sattelschlepper | `sattel_h30` | 2030 bis 2040 |
| 4 | Selbstfahrender E-Sattelschlepper | `sattel_e30` | 2032 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different vehicles, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the vehicle drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above.
Bottom row: the same vehicle drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above. Same design, same colours and same size as the drawing above it.
All wheels stand on the ground. The windows are light blue glass, no driver visible. No licence plate text, no brand logo, no exhaust smoke. All four vehicles are drawn equally long, no matter how big they are in reality.
Column 1: long semi-trailer truck with three trailer axles, 2020s tractor unit in silver grey with a round gas tank behind the cabin, dark teal box trailer
Column 2: long semi-trailer truck with three trailer axles, 2020s electric tractor unit in leaf green with a closed front without a grille and big battery packs on the side, white box trailer
Column 3: long semi-trailer truck with three trailer axles, future hydrogen tractor unit in turquoise with upright hydrogen tanks behind the cabin, smooth white trailer with rounded front
Column 4: long semi-trailer truck with three trailer axles, future self driving electric tractor unit, very low rounded white and green pod without a steering wheel, smooth trailer covered with dark blue solar cells on the roof
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V8: Zuege

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Alte Diesellok | `zug_diesellok` | 1980 bis 2005 |
| 2 | Alter Personenwagen | `zug_wagen_alt` | 1980 bis 2005 |
| 3 | Gueterwagen | `zug_gueter` | 1980 bis 2040 |
| 4 | Moderner E-Triebwagen | `zug_elektro` | 2000 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different vehicles, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the vehicle drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above.
Bottom row: the same vehicle drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above. Same design, same colours and same size as the drawing above it.
All wheels stand on the ground. The windows are light blue glass, no driver visible. No licence plate text, no brand logo, no exhaust smoke. All four vehicles are drawn equally long, no matter how big they are in reality.
Column 1: old 1970s diesel locomotive on railway bogies, dark red with a cream stripe, two driver cabins
Column 2: old 1970s railway passenger coach on railway bogies, faded dark green, row of small square windows
Column 3: closed brown railway freight wagon on railway bogies with a sliding door and a slightly rounded roof
Column 4: modern electric regional train car on railway bogies, white and leaf green, large windows, a pantograph on the roof
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V9: Triebwagen-Garnitur

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Triebwagen Kopfwagen | `tw_kopf` | 2000 bis 2040 |
| 2 | Triebwagen Mittelwagen | `tw_mitte` | 2000 bis 2040 |
| 3 | Triebwagen Endwagen | `tw_ende` | 2000 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different vehicles, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the vehicle drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above.
Bottom row: the same vehicle drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above. Same design, same colours and same size as the drawing above it.
All wheels stand on the ground. The windows are light blue glass, no driver visible. No licence plate text, no brand logo, no exhaust smoke. All four vehicles are drawn equally long, no matter how big they are in reality.
Column 1: head car of a modern electric multiple-unit train, white with a leaf green stripe, streamlined driver cabin at the front, pantograph on the roof
Column 2: middle car of a modern electric multiple-unit train, white with a leaf green stripe, no driver cabin, bellows gangway at both ends
Column 3: tail car of a modern electric multiple-unit train, white with a leaf green stripe, streamlined driver cabin at the back, pantograph, small bicycle symbol
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V10: Kleiner Triebwagen in sechs Ansichten

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Kleiner Triebwagen nach rechts unten (oben) und rechts oben (unten) | `tw_klein` | 2000 bis 2040 |
| 2 | Kleiner Triebwagen nach rechts (oben) und nach links (unten) | `tw_klein_o` | 2000 bis 2040 |
| 3 | Kleiner Triebwagen auf uns zu (oben) und von uns weg (unten) | `tw_klein_s` | 2000 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different vehicles, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the vehicle drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above.
Bottom row: the same vehicle drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above. Same design, same colours and same size as the drawing above it.
All wheels stand on the ground. The windows are light blue glass, no driver visible. No licence plate text, no brand logo, no exhaust smoke. All four vehicles are drawn equally long, no matter how big they are in reality.
Column 1: small single-car electric railcar, white with a leaf green stripe, driver cabins at both ends, one pantograph on the roof
Column 2: small single-car electric railcar, white with a leaf green stripe, driver cabins at both ends, one pantograph on the roof
Column 3: small single-car electric railcar, white with a leaf green stripe, driver cabins at both ends, one pantograph on the roof
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V11: Traktoren und Mähdrescher

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Traktor 1980 | `traktor_alt` | 1980 bis 2000 |
| 2 | Traktor ab 2000 | `traktor` | 2000 bis 2025 |
| 3 | Elektro-Traktor (ausgedacht) | `etraktor` | 2025 bis 2040 |
| 4 | Mähdrescher | `maehdrescher` | 1980 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different vehicles, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the vehicle drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above.
Bottom row: the same vehicle drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above. Same design, same colours and same size as the drawing above it.
All wheels stand on the ground. The windows are light blue glass, no driver visible. No licence plate text, no brand logo, no exhaust smoke. All four vehicles are drawn equally long, no matter how big they are in reality.
Column 1: small friendly 1970s farm tractor, faded red paint, big rear wheels, small front wheels, open seat with a simple roll bar
Column 2: modern farm tractor, leaf green paint, closed glass cabin, big rear wheels, small front wheels
Column 3: future electric farm tractor, white and leaf green, rounded closed cabin, dark blue solar cells on the cabin roof, no exhaust pipe
Column 4: combine harvester, warm yellow paint, wide cutting header with a reel at the front, glass cabin, grain tank on top
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V17: Einsatzfahrzeuge 1980er und 1990er

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Löschfahrzeug | `einsatz_feuer_alt` | 1980 bis 2000 |
| 2 | Polizeiauto | `einsatz_polizei_alt` | 1980 bis 2000 |
| 3 | Rettungswagen | `einsatz_rettung_alt` | 1980 bis 2000 |
| 4 | Tanklöschfahrzeug für Waldbrände | `einsatz_tank` | 1980 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different vehicles, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the vehicle drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above.
Bottom row: the same vehicle drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above. Same design, same colours and same size as the drawing above it.
All wheels stand on the ground. The windows are light blue glass, no driver visible. No licence plate text, no brand logo, no exhaust smoke. All four vehicles are drawn equally long, no matter how big they are in reality.
Column 1: 1970s fire engine, bright red paint, white bumper, rounded cab, folded ladder on the roof, hose reels and roller shutters on the side, two small blue beacon lights on the cab roof, not lit
Column 2: boxy 1980s police sedan, white body with green doors and green bonnet, one blue beacon light on the roof, not lit, no writing
Column 3: 1970s ambulance van, cream white paint with one red stripe along the side, high roof, frosted rear windows, one blue beacon light on the roof, not lit, no cross and no writing
Column 4: off-road forest fire truck, red cab, big silver-red water tank body, high ground clearance, large wheels, water cannon on the roof, blue beacon light on the cab roof, not lit
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V18: Einsatzfahrzeuge ab 2000

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Löschfahrzeug | `einsatz_feuer` | 2000 bis 2020 |
| 2 | Polizeiauto | `einsatz_polizei` | 2000 bis 2040 |
| 3 | Rettungswagen | `einsatz_rettung` | 2000 bis 2040 |
| 4 | Elektro-Löschfahrzeug | `einsatz_feuer_e` | 2020 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different vehicles, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the vehicle drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above.
Bottom row: the same vehicle drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above. Same design, same colours and same size as the drawing above it.
All wheels stand on the ground. The windows are light blue glass, no driver visible. No licence plate text, no brand logo, no exhaust smoke. All four vehicles are drawn equally long, no matter how big they are in reality.
Column 1: modern 2000s fire engine, bright red paint with bright yellow reflective stripes, square cab with big windscreen, aluminium ladder on the roof, blue light bar on the cab roof, not lit
Column 2: modern police station wagon, silver white paint with a wide blue stripe along the side, blue light bar on the roof, not lit, no writing
Column 3: modern ambulance with a square box body, white paint with bright orange-red stripes, blue light bar on the cab roof, not lit, no cross and no writing
Column 4: modern electric fire engine, smooth rounded design, red and white paint with a thin leaf green line, very big windscreen, slim blue light strip on the roof edge, not lit, no exhaust pipe
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V12: Boote ab 1980 und 1990

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Kohlekahn (Brachvogel) | `boot_kohle` | 1980 bis 2020 |
| 2 | Ruderboot | `boot_ruder` | 1980 bis 2040 |
| 3 | Ausflugsschiff mit Diesel | `boot_ausflug` | 1990 bis 2040 |
| 4 | Kanu | `boot_kanu` | 1990 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different river boats, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the boat sails towards the lower right corner of the picture: you see its bow and one long side, and the deck from above.
Bottom row: the same boat sails towards the upper right corner of the picture: you see its stern and one long side, and the deck from above. Same design, same colours and same size as the drawing above it.
Draw only the boats, no water, no waves, no reflection: each hull ends in a clean straight waterline at the bottom. No name on the hull, no flag, no brand logo, no smoke. All four boats are drawn equally long, no matter how big they are in reality.
Column 1: long flat old river barge, rusty dark red and black hull, open hold full of black coal, small wheelhouse and a short black chimney at the back
Column 2: small brown wooden rowing boat, a man and a child inside, two oars in the water
Column 3: small 1990s river excursion ship, white hull with a dark blue stripe, long passenger cabin with big windows, open deck with benches at the back, short exhaust chimney
Column 4: slim leaf green canoe with two paddling people in orange life jackets
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V13: Saubere Boote ab 2000

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Solar-Ausflugsschiff | `boot_solar` | 2000 bis 2040 |
| 2 | Tretboot | `boot_tret` | 2000 bis 2040 |
| 3 | Elektro-Fähre | `boot_faehre` | 2015 bis 2040 |
| 4 | Müllsammel-Boot | `boot_muell` | 2020 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different river boats, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the boat sails towards the lower right corner of the picture: you see its bow and one long side, and the deck from above.
Bottom row: the same boat sails towards the upper right corner of the picture: you see its stern and one long side, and the deck from above. Same design, same colours and same size as the drawing above it.
Draw only the boats, no water, no waves, no reflection: each hull ends in a clean straight waterline at the bottom. No name on the hull, no flag, no brand logo, no smoke. All four boats are drawn equally long, no matter how big they are in reality.
Column 1: modern river excursion ship, white hull with a leaf green stripe, big glass passenger cabin, the whole slightly curved roof covered with dark blue solar cells, no chimney
Column 2: small yellow pedal boat with two seats, two children pedalling, small sun roof
Column 3: small modern electric passenger ferry, flat white and turquoise hull with a railing, two bicycles on the open deck, small glass wheelhouse, no chimney
Column 4: small solar powered river cleaning boat with two hulls, a conveyor belt at the front lifting plastic bottles out of the water into an open container, solar panels on the roof, green and white
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V14: Elektro-Frachtschiff

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Elektro-Frachtschiff | `boot_fracht` | 2021 bis 2040 |

```
One square image, 1:1, with exactly TWO separate drawings, one above the other, of the same object: long flat modern electric cargo river barge, dark green hull with a white stripe, row of colourful shipping containers on the open deck, the two containers closest to the back are bright green battery containers with a big yellow lightning bolt, modern white wheelhouse with big windows at the back, no chimney.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top drawing: the boat sails towards the lower right corner of the picture: you see its bow and one long side, and the deck from above.
Bottom drawing: the same boat sails towards the upper right corner of the picture: you see its stern and one long side, and the deck from above. Same design, same colours and same size as the drawing above it.
Draw only the boats, no water, no waves, no reflection: each hull ends in a clean straight waterline at the bottom. No name on the hull, no flag, no brand logo, no smoke.
Very important: wide empty pure white space between the two drawings and around them. They do not touch or overlap.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen M1: Menschen 1980er

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Arbeiter | `mensch_arbeiter` | 1980 bis 2000 |
| 2 | Frau mit Einkaufstasche | `mensch_einkauf` | 1980 bis 2040 |
| 3 | Schulkind | `mensch_schulkind` | 1980 bis 2040 |
| 4 | Opa mit Hut | `mensch_opa` | 1980 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different people, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the person walks towards the lower right corner of the picture: you see the face and the front.
Bottom row: the same person walks towards the upper right corner of the picture: you see the back and the back of the head. Same design, same colours and same size as the drawing above it.
Full body from head to shoes, in the middle of a step, both feet visible. Slightly big head and simple strong colours, so that the figure stays readable at only 40 pixels height. Friendly and dignified. All four are drawn equally high.
Column 1: factory worker man, blue work overalls, flat cap, lunch tin in one hand
Column 2: woman in a red 1980s coat and a skirt, full shopping bag in one hand
Column 3: school child with a big square colourful satchel on the back, yellow rain jacket
Column 4: elderly man with a brown hat, grey jacket and a walking stick
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen M2: Menschen in der Stadt

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Mann im Anzug | `mensch_buero` | 1980 bis 2040 |
| 2 | Studentin | `mensch_studentin` | 1980 bis 2040 |
| 3 | Mutter mit Kinderwagen | `mensch_kinderwagen` | 1980 bis 2040 |
| 4 | Mann mit Hund | `mensch_hund` | 1980 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different people, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the person walks towards the lower right corner of the picture: you see the face and the front.
Bottom row: the same person walks towards the upper right corner of the picture: you see the back and the back of the head. Same design, same colours and same size as the drawing above it.
Full body from head to shoes, in the middle of a step, both feet visible. Slightly big head and simple strong colours, so that the figure stays readable at only 40 pixels height. Friendly and dignified. All four are drawn equally high.
Column 1: man in a grey suit and tie, brown leather briefcase in one hand
Column 2: young student woman with curly hair, denim jacket, green backpack, books under one arm
Column 3: mother in a blue dress pushing a baby pram
Column 4: man in a checked shirt walking a small brown dog on a short leash, the dog close to his leg
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen M3: Menschen ab 2000

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Joggerin | `mensch_jogger` | 2000 bis 2040 |
| 2 | Mann mit Jutebeutel | `mensch_jute` | 2000 bis 2040 |
| 3 | Frau im Rollstuhl | `mensch_rollstuhl` | 2000 bis 2040 |
| 4 | Gärtnerin | `mensch_gaertner` | 2000 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different people, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the person walks towards the lower right corner of the picture: you see the face and the front.
Bottom row: the same person walks towards the upper right corner of the picture: you see the back and the back of the head. Same design, same colours and same size as the drawing above it.
Full body from head to shoes, in the middle of a step, both feet visible. Slightly big head and simple strong colours, so that the figure stays readable at only 40 pixels height. Friendly and dignified. All four are drawn equally high.
Column 1: running woman with a ponytail, turquoise sports shirt, black leggings
Column 2: young bearded man, mustard yellow pullover, jute bag with vegetables over one shoulder
Column 3: smiling woman in a light modern wheelchair, purple jacket
Column 4: woman gardener with a straw hat, green apron, small potted plant in both hands
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen M12: Kinder

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Schulmädchen | `mensch_maedchen` | 1980 bis 2040 |
| 2 | Schuljunge | `mensch_junge` | 1980 bis 2040 |
| 3 | Kindergartenkind mit Regenmantel | `mensch_kitakind_1` | 1980 bis 2040 |
| 4 | Kindergartenkind mit Teddy | `mensch_kitakind_2` | 1980 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different people, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the person walks towards the lower right corner of the picture: you see the face and the front.
Bottom row: the same person walks towards the upper right corner of the picture: you see the back and the back of the head. Same design, same colours and same size as the drawing above it.
Full body from head to shoes, in the middle of a step, both feet visible. Slightly big head and simple strong colours, so that the figure stays readable at only 40 pixels height. Friendly and dignified. All four are drawn equally high.
Column 1: schoolgirl, about 9 years old, two braids, red jacket, blue trousers, green school bag
Column 2: schoolboy, about 10 years old, dark curly hair, blue pullover, brown trousers, orange school bag
Column 3: kindergarten girl, about 5 years old, green raincoat, yellow rubber boots, small round lunch bag
Column 4: kindergarten boy, about 5 years old, striped pullover, dungarees, holding a teddy bear
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen M10: Demonstranten

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Demonstrantin mit Blattschild | `demo_1` | 2000 bis 2040 |
| 2 | Alter Mann mit Sonnenschild | `demo_2` | 2000 bis 2040 |
| 3 | Junge mit Himmel-Schild | `demo_3` | 2000 bis 2040 |
| 4 | Mutter mit Baby und Gasmaske-Schild | `demo_4` | 2000 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different people, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the person walks towards the lower right corner of the picture: you see the face and the front.
Bottom row: the same person walks towards the upper right corner of the picture: you see the back and the back of the head. Same design, same colours and same size as the drawing above it.
Full body from head to shoes, in the middle of a step, both feet visible. Slightly big head and simple strong colours, so that the figure stays readable at only 40 pixels height. Friendly and dignified. All four are drawn equally high.
Column 1: young woman with a green knitted hat holding a leaf sign on a stick above her head
Column 2: old man with a flat cap holding a smiling sun sign on a stick above his head
Column 3: boy with a backpack holding a clean blue sky sign on a stick above his head
Column 4: mother with a baby in a carrier holding a gas mask sign on a stick above her head
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen V19: Eisverkäufer für den Unipark

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Eisverkäufer mit Dreirad | `eis_alt` | 1980 bis 2000 |
| 2 | Eisverkäuferin mit E-Lastenrad | `eis_rad` | 2000 bis 2040 |
| 3 | Kind mit Eis | `mensch_eiskind` | 1980 bis 2040 |
| 4 | Frau mit Eisbecher | `mensch_eisfrau` | 1980 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different people, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the person walks towards the lower right corner of the picture: you see the face and the front.
Bottom row: the same person walks towards the upper right corner of the picture: you see the back and the back of the head. Same design, same colours and same size as the drawing above it.
Full body from head to shoes, in the middle of a step, both feet visible. Slightly big head and simple strong colours, so that the figure stays readable at only 40 pixels height. Friendly and dignified. All four are drawn equally high.
Column 1: friendly ice cream seller, white jacket and white paper cap, riding an old cargo tricycle with a cream and pink cooling box in front, red and white striped parasol above the box, one big painted ice cream cone on the box, no writing
Column 2: friendly ice cream seller woman, mint green apron, riding a modern electric cargo bicycle with a white and mint green cooling box in front, mint green and white striped parasol with small solar cells on top, no writing
Column 3: happy child, about 8 years old, striped T-shirt and shorts, licking a big ice cream cone
Column 4: woman in a light yellow summer dress and a sun hat, holding a small ice cream cup and a spoon
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen R1: Radfahrer

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Radfahrer | `rad_mann` | 1980 bis 2040 |
| 2 | Radfahrerin mit Korb | `rad_frau` | 1980 bis 2040 |
| 3 | Kind mit Helm | `rad_kind` | 1990 bis 2040 |
| 4 | Lastenrad | `rad_lasten` | 2010 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different cyclists, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the cyclist rides towards the lower right corner of the picture: you see the face and the front wheel first.
Bottom row: the same cyclist rides towards the upper right corner of the picture: you see the back and the rear wheel first. Same design, same colours and same size as the drawing above it.
Both wheels stand on the ground, feet on the pedals, the gaps inside the wheels are pure white. Slightly big head and simple strong colours, so that the figure stays readable at only 45 pixels height. All four are drawn equally high.
Column 1: man in a brown jacket riding a simple black city bicycle
Column 2: woman in an orange dress riding a green bicycle with a flower basket in front
Column 3: child with a blue helmet riding a small red bicycle
Column 4: father with a helmet riding a cargo bicycle, a laughing child sits in the wooden box in front
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```

## Bogen R2: Boten und Zusteller

| Spalte | Name | id | im Spiel |
|---|---|---|---|
| 1 | Fahrradbote | `kurier_rad` | 2022 bis 2040 |
| 2 | Fahrradbotin | `kurier_botin` | 2022 bis 2040 |
| 3 | Essenszusteller | `kurier_essen` | 2022 bis 2040 |
| 4 | Paketzustellerin | `kurier_paket` | 2022 bis 2040 |

```
One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different cyclists, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: the cyclist rides towards the lower right corner of the picture: you see the face and the front wheel first.
Bottom row: the same cyclist rides towards the upper right corner of the picture: you see the back and the rear wheel first. Same design, same colours and same size as the drawing above it.
Both wheels stand on the ground, feet on the pedals, the gaps inside the wheels are pure white. Slightly big head and simple strong colours, so that the figure stays readable at only 45 pixels height. All four are drawn equally high.
Column 1: young male bicycle courier with a helmet and a big square yellow messenger backpack on a slim electric bicycle
Column 2: young female bicycle courier with a helmet and a blue jacket on an electric bicycle with a yellow box on the rear rack
Column 3: food delivery rider with a helmet and an orange jacket on an electric bicycle, carrying a big square red insulated food box on the back
Column 4: female parcel deliverer with a helmet on a three-wheeled electric cargo bicycle with a large box full of brown parcels behind the seat
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo.
```
