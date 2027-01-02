"""Prompts fuer die Artikel-Bilder (Shop und Labor) schreiben: docs/artikelbogen.md

Ein Bogen = ein Bild mit mehreren Gegenstaenden. Reihenfolge = Reihenfolge der ids in BOGEN.
Fertige Einzelbilder kommen nach assets/items/<id>.png.

Aufruf (im Projektordner):  python tools/artikelbogen.py
"""
from pathlib import Path

import erfindungsbogen

ROOT = Path(__file__).resolve().parent.parent

# Bogen -> (Titel, Spalten, Reihen, [(id, deutscher Name, englische Beschreibung)])
BOGEN = {
    "A1": ("Labor-Werkzeug 1980 bis 2010", 3, 3, [
        ("messgeraet", "Messgeräte", "analog multimeter with a needle dial and two test leads, next to a steel caliper"),
        ("chemiesatz", "Chemie-Ausrüstung", "small chemistry set: round flask with green liquid on a stand over a burner, and a wooden rack with three test tubes"),
        ("oszilloskop", "Oszilloskop", "1980s oscilloscope with a round green screen showing a wave, with many knobs"),
        ("pc", "Labor-Computer", "beige 1990 desktop computer with a tube monitor showing a simple green line chart, keyboard and mouse"),
        ("windkanal", "Windkanal", "small laboratory wind tunnel: a big round fan funnel, a glass test tube section with a tiny wind turbine model inside, on steel legs"),
        ("pruefstand", "Prüfstand", "test bench: steel frame with a small electric motor clamped on it, two pressure gauges and cables"),
        ("cnc", "CNC-Fräse", "compact CNC milling machine in a grey and green housing with a glass door and a control panel"),
        ("hochspannung", "Hochspannungs-Prüffeld", "high voltage test tower with stacked brown ceramic insulators, a shiny metal ball on top and one small blue spark"),
        ("vakuum", "Vakuumkammer", "round stainless steel vacuum chamber with a thick porthole window, bolts, a valve and a pump"),
    ]),
    "A2": ("Labor-Werkzeug ab 2012", 2, 2, [
        ("drucker3d", "3D-Drucker", "desktop 3D printer with an open frame, printing a small green gear wheel, with a spool of green filament"),
        ("reinraum", "Reinraum", "small clean room cabin with glass walls, a white ceiling with filters and an empty white protective suit hanging inside"),
        ("mikroskop", "Elektronenmikroskop", "electron microscope: tall white column on a desk with two monitors showing a crystal structure"),
        ("supercomputer", "Supercomputer", "three tall dark server cabinets side by side with rows of small green lights and a leaf shaped light on the front"),
    ]),
    "A3": ("Shop 1980er", 5, 2, [
        ("jutebeutel", "Jutebeutel", "natural jute shopping bag with two handles, filled with bread and vegetables"),
        ("dichtband", "Fenster-Dichtband", "roll of grey foam sealing tape, partly unrolled, leaning on a small wooden window corner"),
        ("fahrrad", "Stadtfahrrad", "green 1980s city bicycle with a basket and a lamp, seen from the side"),
        ("schubkarre", "Schubkarre und Schaufel", "wheelbarrow filled with earth and a shovel stuck in it"),
        ("regentonne", "Regentonne", "wooden rain barrel with a tap, a piece of downpipe and a watering can"),
        ("betonmischer", "Betonmischer", "orange drum concrete mixer on two wheels"),
        ("steinwolle", "Dämmwolle fürs Dach", "thick yellow roll of insulation wool, half unrolled"),
        ("altglascontainer", "Mehrweg-Kiste", "wooden crate with green and brown returnable glass bottles"),
        ("baugeruest", "Baugerüst", "small two-storey scaffold with wooden boards and a ladder"),
        ("setzlinge", "Baum-Setzlinge", "wooden box with six small tree seedlings in earth"),
    ]),
    "A4": ("Shop 1990er", 5, 2, [
        ("akkus", "Akkus mit Ladegerät", "battery charger with four rechargeable batteries and a small green light"),
        ("trennset", "Mülltrenn-Eimer", "four small bins side by side in blue, yellow, brown and grey, with lids"),
        ("akkuschrauber", "Akku-Bohrschrauber", "cordless drill driver with a battery pack and a few screws"),
        ("lehmputz", "Lehmputz", "open paper sack of clay plaster with a bucket and a trowel"),
        ("rcbeton", "Recycling-Beton", "grey concrete block with visible pieces of red brick inside, next to a small pile of rubble"),
        ("minibagger", "Minibagger", "small yellow mini excavator on tracks"),
        ("zellulose", "Zellulose-Dämmung", "open sack of grey cellulose flakes next to a bundle of old newspapers without readable text"),
        ("zisterne", "Regenwasser-Zisterne", "round concrete underground water tank, cut open so that the blue water inside is visible, with a pipe and a lid"),
        ("cad", "CAD-Bauprogramm", "1990s computer monitor showing a simple house plan made of lines, with a ruler and rolled paper plans"),
        ("oekostrom", "Ökostrom-Vertrag", "sheet of paper with a green seal, a power plug with a leaf, and a tiny wind turbine"),
    ]),
    "A5": ("Shop 2000er", 3, 3, [
        ("lasermesser", "Laser-Entfernungsmesser", "handheld laser distance meter with a red laser beam"),
        ("dreifachfenster", "Passivhaus-Fenster", "wooden window with a cut corner that shows three glass panes"),
        ("holzrahmen", "Holzrahmen-Bausatz", "timber wall frame of a small house with stacked wooden beams beside it"),
        ("waermebild", "Wärmebild-Kamera", "handheld thermal camera, its screen shows a small house in red, yellow and blue"),
        ("gruendachset", "Gründach-Set", "cut piece of a green roof with visible layers: wood, mat, soil and small flowering plants"),
        ("gps", "GPS-Vermessung", "surveying tripod with a round white satellite receiver on top and a handheld device"),
        ("carsharing", "Carsharing-Karte", "small green car with a plain plastic card and a car key in front of it"),
        ("bewegungsmelder", "Bewegungsmelder", "white motion sensor with a glowing energy saving lamp"),
        ("sparpumpe", "Sparsame Heizungspumpe", "small modern green heating pump with two copper pipe ends"),
    ]),
    "A6": ("Shop 2010er", 3, 3, [
        ("insektenhotel", "Insektenhotel", "wooden insect hotel with a small roof, filled with reeds, pine cones and drilled wood, two bees"),
        ("massivholz", "Massivholz-Platten", "stack of thick cross laminated timber panels with visible layers"),
        ("hochbeet", "Hochbeet", "wooden raised garden bed with lettuce, carrots and tomatoes"),
        ("drohne", "Vermessungs-Drohne", "white camera drone with four rotors"),
        ("bim", "Digitales Baumodell", "tablet with a small transparent blue 3D house model floating above it"),
        ("bauteilboerse", "Bauteil-Börse", "old wooden door, a window frame and some used beams leaning together"),
        ("fassadengruen", "Grüne Fassade", "piece of a house wall with a window, covered with climbing plants on a wire grid"),
        ("luftsensor", "Feinstaub-Sensoren", "small white air sensor box on a pole with a green light and a little cloud"),
        ("ebagger", "Elektro-Bagger", "modern green excavator with a charging cable plugged in"),
    ]),
    "A7": ("Shop 2020er", 4, 2, [
        ("pflanzenkohle", "Pflanzenkohle", "sack of black biochar with a small green plant growing from a heap of it"),
        ("betondrucker", "3D-Betondrucker", "large 3D concrete printer on a steel frame, printing a curved wall layer by layer"),
        ("schwammpflaster", "Schwammstadt-Pflaster", "cut block of paving stones with grass joints, rain water seeping into the layers below"),
        ("waermeplan", "Wärmeplan der Stadt", "unfolded city map with tiny houses coloured in red, orange and green, without any text"),
        ("klimabaeume", "Klimabäume", "three young trees with root balls wrapped in jute"),
        ("holzmodul", "Holz-Fertigmodule", "complete prefabricated wooden room module with a window, hanging on crane ropes"),
        ("pilzdaemmung", "Dämmung aus Pilzen", "light beige insulation block with fine white mushroom threads and two small mushrooms on it"),
        ("materialpass", "Digitaler Materialpass", "clipboard tablet with a simple house symbol and small coloured squares for wood, brick, steel and glass, without any text"),
    ]),
    "A8": ("Shop 2030er", 4, 2, [
        ("bauroboter", "Bau-Roboter-Team", "two friendly small construction robots on tracks, one carries a brick, one holds a trowel"),
        ("hkran", "Wasserstoff-Kran", "modern green and white mobile crane with a hydrogen tank, a small white puff of steam"),
        ("co2ziegel", "CO2-Speicher-Ziegel", "stack of light grey-green bricks with tiny bubbles inside"),
        ("algenfassade", "Algen-Fassade", "glass wall panel filled with bright green bubbling algae water in a steel frame"),
        ("moor", "Moor-Wiedervernässung", "round cut piece of a wet moor with reeds, moss, a small pond and a duck"),
        ("nebelfaenger", "Nebelfänger", "fog net stretched between two poles with water drops running into a small tank"),
        ("stadtzwilling", "Digitaler Stadtzwilling", "round table with a small glowing blue hologram of a green city"),
        ("baumdrohnen", "Baumpflanz-Drohnen", "two drones dropping seed balls over small sprouting trees"),
    ]),
}

# Erfindungen: Bogen A9 bis A22
BOGEN.update(erfindungsbogen.BOGEN)

ZAHL = {3: "THREE", 4: "FOUR", 6: "SIX", 8: "EIGHT", 9: "NINE", 10: "TEN"}
FORMAT = {(3, 1): "One very wide image, 3:1 landscape,", (3, 3): "One square image", (2, 2): "One square image", (5, 2): "One very wide image, 16:9 landscape,", (4, 2): "One wide image, 16:9 landscape,", (3, 2): "One wide image, 3:2 landscape,"}


def prompt(spalten, reihen, artikel):
    n = len(artikel)
    assert n == spalten * reihen
    zeilen = "\n".join(f"{i + 1}. row {i // spalten + 1}, column {i % spalten + 1}: {a[2]}" for i, a in enumerate(artikel))
    return f"""{FORMAT[(spalten, reihen)]} with exactly {ZAHL[n]} separate single objects arranged in a grid of {spalten} columns and {reihen} rows.
Use the uploaded picture only as a reference for drawing style and level of detail.
Style: warm, softly painted game item illustrations with thin dark outlines and gentle shading, rich natural colours, friendly, for a children's city building game.
Every object is seen slightly from above at a three-quarter angle, light from the upper left. Big simple shapes that stay readable when the picture is only 64 pixels wide.
Very important: all objects are drawn at about the same size in the picture, no matter how big they are in reality. Parts that belong to one object touch each other, so that each object is one compact group.
Very important: wide empty pure white space between all objects and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo, no people.
The objects:
{zeilen}"""


if __name__ == "__main__":
    t = ["# Artikel-Bilder für Shop, Labor und Erfindungen", "",
         "Ohne Bild zeigt das Spiel ein Emoji. Jeder Bogen ist ein Bild mit mehreren Gegenständen. "
         "Stil-Vorlage zum Hochladen: `assets/items/werkbank.png`. Einzelbilder kommen nach `assets/items/<id>.png`.", "",
         "Diese Datei wird erzeugt mit `python tools/artikelbogen.py`, Texte dort ändern.", ""]
    for nr, (titel, sp, re_, art) in BOGEN.items():
        t += [f"## Bogen {nr}: {titel}", "Von links nach rechts, oben zuerst: " + ", ".join(f"{a[1]} (`{a[0]}`)" for a in art), "",
              "```", prompt(sp, re_, art), "```", ""]
    (ROOT / "docs/artikelbogen.md").write_text("\n".join(t), encoding="utf-8", newline="\n")
    print(len(BOGEN), "Bögen,", sum(len(b[3]) for b in BOGEN.values()), "Artikel")
