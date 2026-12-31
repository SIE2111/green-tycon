# Fahrzeuge genau von vorn und von hinten (Bogen V15 und V16)

In Kurven und auf schrägen Straßen fahren die Fahrzeuge am Bildschirm gerade nach unten oder oben. Dafür braucht es Bilder von vorn und von hinten. Ohne sie bleibt in Kurven das schräge Bild, auf schrägen Straßen zeichnet das Spiel einen einfachen Kasten (VerkehrTeil._von_vorn).

Ziel: `assets/verkehr/<id>_vorn.png` und `<id>_hinten.png`. Rohbild nach `assets/bogen_roh/bogen_<Nr>.*`, Vorlage zum Hochladen: `docs/vorlage_<Nr>.png`.

## Bogen V15
Spalten: bus_alt, auto_klein_alt, auto_limousine_alt, auto_kombi_alt

```
Sprite sheet on a flat pure magenta background (#FF00FF), 4 columns and 2 rows, wide empty gaps between all objects. Use the uploaded picture as the exact reference: the same four vehicles, same colours, same details, same drawing style and line width.
Top row: each vehicle seen exactly from the front, driving straight towards the viewer. Bottom row: the same vehicle seen exactly from behind, driving straight away from the viewer, in the same column.
The camera looks down at 30 degrees from the horizontal, so the front (or back) AND the whole roof behind it are visible above it. No side of the vehicle is visible, everything is perfectly symmetrical, all vertical edges are exactly vertical, no perspective narrowing.
Columns from left to right: 1) the yellow 1960s city bus with a cream stripe, 2) the small orange 1970s hatchback, 3) the olive green 1980s sedan, 4) the beige 1970s station wagon with luggage on the roof.
Hand-drawn ink outlines, soft watercolour shading, light from the upper left. All vehicles centred in their cell, nothing touches or crosses a cell. No ground, no shadow on the background, no bright magenta inside the objects. No people, no text, no numbers, empty licence plates, no logo, no brand names.
```

## Bogen V16
Spalten: laster_koffer_alt, laster_pritsche, lieferwagen_alt, muellwagen

```
Sprite sheet on a flat pure magenta background (#FF00FF), 4 columns and 2 rows, wide empty gaps between all objects. Use the uploaded picture as the exact reference: the same four vehicles, same colours, same details, same drawing style and line width.
Top row: each vehicle seen exactly from the front, driving straight towards the viewer. Bottom row: the same vehicle seen exactly from behind, driving straight away from the viewer, in the same column.
The camera looks down at 30 degrees from the horizontal, so the front (or back) AND the whole roof behind it are visible above it. No side of the vehicle is visible, everything is perfectly symmetrical, all vertical edges are exactly vertical, no perspective narrowing.
Columns from left to right: 1) the truck with the dark red cab and the tall cream box body, 2) the old blue truck with wooden crates on an open wooden platform, 3) the red and cream 1960s delivery van, 4) the orange garbage truck, its loading mechanism is at the back.
Hand-drawn ink outlines, soft watercolour shading, light from the upper left. All vehicles centred in their cell, nothing touches or crosses a cell. No ground, no shadow on the background, no bright magenta inside the objects. No people, no text, no numbers, empty licence plates, no logo, no brand names.
```

## Züge auf steilen und waagrechten Gleisen (28.12.2026)

Nicht mehr nötig (29.12.2026): scripts/ZugBild.gd zeichnet Diesellok, Personen- und Güterwagen in jeder Richtung aus den vorhandenen Bildern. Nur wer es noch schöner möchte: `zug_diesellok_s_v/_s_h/_o_v/_o_h` und `zug_wagen_alt_s_v/_s_h/_o_v/_o_h`
(s_v = von vorn, s_h = von hinten, o_v = Seite nach rechts, o_h = Seite nach links), nach `assets/verkehr/`.

Prompt (Bild der alten Diesellok bzw. des Personenwagens als Vorlage mitschicken):

> Same vehicle as in the attached picture, same cartoon style and colours. Draw it four times in a 2x2 grid on a plain magenta background (#FF00FF), seen from a high isometric game camera (looking down at about 30 degrees):
> top left: seen exactly from the front, driving towards the viewer; top right: exactly from the back, driving away;
> bottom left: exactly from the side, facing right; bottom right: exactly from the side, facing left.
> No rails, no ground, no shadow, no text.

## Elektrische Lok für Güterzüge (Bogen V20, kein Muss)

Seit 31.12.2026 fahren auch Güterzüge. Nach der Oberleitung zieht sie bis zu diesem Bild der E-Triebwagen. Vorlage zum Hochladen: `assets/verkehr/zug_diesellok_v.png`. Links `zug_elok_v`, rechts `zug_elok_h`.

```
One wide image, 16:9 landscape, plain pure white background, with exactly TWO separate drawings side by side of the SAME electric freight locomotive.
Use the uploaded picture as the reference for the camera angle, size, drawing style and colours.
Isometric view from above at about 30 degrees. The locomotive: four axles, box-shaped body in dark green with a light grey roof, driver's cabs at both ends, one raised pantograph on the roof, no wires.
Left: driving to the lower right, you see the front and the right side. Right: driving to the upper right, you see the back and the right side.
Hand-drawn, thin dark ink outlines, soft watercolour shading, light from the upper left. Wide white space around both.
No rails, no wagons, no people, no shadow on the ground, no text, no letters, no numbers, no logo.
```
