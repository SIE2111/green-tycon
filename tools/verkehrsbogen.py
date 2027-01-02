"""Prompts fuer Menschen und Fahrzeuge auf der Karte schreiben: docs/verkehrsbogen.md

Ein Bogen = 4 Figuren oder Fahrzeuge, jedes zweimal: obere Reihe von vorn, untere Reihe von hinten.
Das Spiel spiegelt die Bilder fuer die anderen beiden Fahrtrichtungen. Zielnamen:
assets/verkehr/<id>_v.png (faehrt nach rechts unten) und <id>_h.png (faehrt nach rechts oben).

Aufruf (im Projektordner):  python tools/verkehrsbogen.py
"""
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
VORLAGE = "assets/gebaeude/wuerstelbude_1.png"

# Bogen -> (Titel, Art, [(id, deutscher Name, ab Jahr, bis Jahr, englische Beschreibung)])
BOGEN = {
    "V1": ("Autos 1980er und 1990er", "auto", [
        ("auto_klein_alt", "Kleinwagen", 1980, 1998, "small boxy 1970s hatchback car, faded orange paint, chrome bumpers"),
        ("auto_limousine_alt", "Limousine", 1980, 1998, "boxy 1980s family sedan, dull olive green paint"),
        ("auto_kombi_alt", "Kombi", 1980, 1998, "long boxy 1980s station wagon, beige paint, luggage on a roof rack"),
        ("lieferwagen_alt", "Lieferwagen", 1980, 1998, "old rounded 1970s delivery van, cream and dark red paint"),
    ]),
    "V2": ("Autos 1998 bis 2020", "auto", [
        ("auto_klein", "Kleinwagen", 1998, 2025, "small rounded 2000s city car, bright red paint"),
        ("auto_kombi", "Kombi", 1998, 2025, "modern station wagon, silver paint"),
        ("auto_van", "Familien-Van", 1998, 2025, "modern family minivan, dark blue paint"),
        ("lieferwagen", "Lieferwagen", 1998, 2025, "modern high delivery van, plain white paint without any writing"),
    ]),
    "V3": ("Elektroautos ab 2012", "auto", [
        ("eauto_klein", "E-Kleinwagen", 2012, 2040, "cute small electric city car, mint green paint, white roof, closed smooth front without a grille"),
        ("eauto_limousine", "E-Limousine", 2015, 2040, "sleek electric sedan, light blue paint, glass roof, closed smooth front without a grille"),
        ("eauto_lieferwagen", "E-Lieferwagen", 2015, 2040, "small boxy friendly electric delivery van, white and leaf green paint"),
        ("eauto_solar", "Solar-Auto", 2028, 2040, "futuristic rounded small car, white paint, dark blue solar cells on the roof and the hood"),
    ]),
    "V4": ("Busse und große Wagen", "auto", [
        ("bus_alt", "Linienbus 1980", 1980, 2000, "1970s rounded city bus, warm yellow paint with a cream stripe"),
        ("bus", "Linienbus 2000", 2000, 2015, "modern low floor city bus, red paint with a white stripe"),
        ("ebus", "E-Bus", 2015, 2040, "modern electric city bus, green and white paint, flat battery box on the roof"),
        ("muellwagen", "Müllwagen", 1980, 2040, "friendly orange garbage truck with a round loading body"),
    ]),
    "V5": ("Lastwagen", "auto", [
        ("laster_pritsche", "Alter Laster mit Kisten", 1980, 2005, "old rounded 1970s flatbed truck, dark blue driver cabin, open wooden loading bed full of wooden crates"),
        ("laster_koffer_alt", "Alter Kofferlaster", 1980, 2005, "boxy 1980s delivery truck, dark red driver cabin, closed cream coloured cargo box"),
        ("laster", "Laster mit Plane", 2005, 2040, "modern truck, white driver cabin, cargo area covered with a dark green tarpaulin"),
        ("elaster", "E-Laster", 2022, 2040, "modern electric truck, smooth rounded leaf green driver cabin with a closed front without a grille, white cargo box with dark blue solar cells on the roof"),
    ]),
    "V6": ("Sattelschlepper 1980 bis 2020", "auto", [
        ("sattel_80", "Sattelschlepper 1980er", 1980, 1990, "long semi-trailer truck with three trailer axles, 1980s flat fronted tractor unit in mustard yellow, plain cream box trailer"),
        ("sattel_90", "Sattelschlepper 1990er", 1990, 2000, "long semi-trailer truck with three trailer axles, 1990s tractor unit in dark red with a small roof spoiler, grey box trailer with side guards"),
        ("sattel_00", "Sattelschlepper 2000er", 2000, 2012, "long semi-trailer truck with three trailer axles, 2000s aerodynamic tractor unit in deep blue, trailer covered with a light grey tarpaulin"),
        ("sattel_10", "Sattelschlepper 2010er", 2012, 2025, "long semi-trailer truck with three trailer axles, 2010s streamlined tractor unit in white, white box trailer with side skirts and a small rear spoiler"),
    ]),
    "V7": ("Sattelschlepper 2020 bis 2040 (ab 2030 ausgedacht)", "auto", [
        ("sattel_20", "Sattelschlepper mit Fluessiggas", 2020, 2035, "long semi-trailer truck with three trailer axles, 2020s tractor unit in silver grey with a round gas tank behind the cabin, dark teal box trailer"),
        ("sattel_e20", "E-Sattelschlepper", 2022, 2035, "long semi-trailer truck with three trailer axles, 2020s electric tractor unit in leaf green with a closed front without a grille and big battery packs on the side, white box trailer"),
        ("sattel_h30", "Wasserstoff-Sattelschlepper", 2030, 2040, "long semi-trailer truck with three trailer axles, future hydrogen tractor unit in turquoise with upright hydrogen tanks behind the cabin, smooth white trailer with rounded front"),
        ("sattel_e30", "Selbstfahrender E-Sattelschlepper", 2032, 2040, "long semi-trailer truck with three trailer axles, future self driving electric tractor unit, very low rounded white and green pod without a steering wheel, smooth trailer covered with dark blue solar cells on the roof"),
    ]),
    "V8": ("Zuege", "auto", [
        ("zug_diesellok", "Alte Diesellok", 1980, 2005, "old 1970s diesel locomotive on railway bogies, dark red with a cream stripe, two driver cabins"),
        ("zug_wagen_alt", "Alter Personenwagen", 1980, 2005, "old 1970s railway passenger coach on railway bogies, faded dark green, row of small square windows"),
        ("zug_gueter", "Gueterwagen", 1980, 2040, "closed brown railway freight wagon on railway bogies with a sliding door and a slightly rounded roof"),
        ("zug_elektro", "Moderner E-Triebwagen", 2000, 2040, "modern electric regional train car on railway bogies, white and leaf green, large windows, a pantograph on the roof"),
    ]),
    "V9": ("Triebwagen-Garnitur", "auto", [
        ("tw_kopf", "Triebwagen Kopfwagen", 2000, 2040, "head car of a modern electric multiple-unit train, white with a leaf green stripe, streamlined driver cabin at the front, pantograph on the roof"),
        ("tw_mitte", "Triebwagen Mittelwagen", 2000, 2040, "middle car of a modern electric multiple-unit train, white with a leaf green stripe, no driver cabin, bellows gangway at both ends"),
        ("tw_ende", "Triebwagen Endwagen", 2000, 2040, "tail car of a modern electric multiple-unit train, white with a leaf green stripe, streamlined driver cabin at the back, pantograph, small bicycle symbol"),
    ]),
    "V10": ("Kleiner Triebwagen in sechs Ansichten", "auto", [
        ("tw_klein", "Kleiner Triebwagen nach rechts unten (oben) und rechts oben (unten)", 2000, 2040, "small single-car electric railcar, white with a leaf green stripe, driver cabins at both ends, one pantograph on the roof"),
        ("tw_klein_o", "Kleiner Triebwagen nach rechts (oben) und nach links (unten)", 2000, 2040, "small single-car electric railcar, white with a leaf green stripe, driver cabins at both ends, one pantograph on the roof"),
        ("tw_klein_s", "Kleiner Triebwagen auf uns zu (oben) und von uns weg (unten)", 2000, 2040, "small single-car electric railcar, white with a leaf green stripe, driver cabins at both ends, one pantograph on the roof"),
    ]),
    "V11": ("Traktoren und Mähdrescher", "auto", [
        ("traktor_alt", "Traktor 1980", 1980, 2000, "small friendly 1970s farm tractor, faded red paint, big rear wheels, small front wheels, open seat with a simple roll bar"),
        ("traktor", "Traktor ab 2000", 2000, 2025, "modern farm tractor, leaf green paint, closed glass cabin, big rear wheels, small front wheels"),
        ("etraktor", "Elektro-Traktor (ausgedacht)", 2025, 2040, "future electric farm tractor, white and leaf green, rounded closed cabin, dark blue solar cells on the cabin roof, no exhaust pipe"),
        ("maehdrescher", "Mähdrescher", 1980, 2040, "combine harvester, warm yellow paint, wide cutting header with a reel at the front, glass cabin, grain tank on top"),
    ]),
    "V17": ("Einsatzfahrzeuge 1980er und 1990er", "auto", [
        ("einsatz_feuer_alt", "Löschfahrzeug", 1980, 2000, "1970s fire engine, bright red paint, white bumper, rounded cab, folded ladder on the roof, hose reels and roller shutters on the side, two small blue beacon lights on the cab roof, not lit"),
        ("einsatz_polizei_alt", "Polizeiauto", 1980, 2000, "boxy 1980s police sedan, white body with green doors and green bonnet, one blue beacon light on the roof, not lit, no writing"),
        ("einsatz_rettung_alt", "Rettungswagen", 1980, 2000, "1970s ambulance van, cream white paint with one red stripe along the side, high roof, frosted rear windows, one blue beacon light on the roof, not lit, no cross and no writing"),
        ("einsatz_tank", "Tanklöschfahrzeug für Waldbrände", 1980, 2040, "off-road forest fire truck, red cab, big silver-red water tank body, high ground clearance, large wheels, water cannon on the roof, blue beacon light on the cab roof, not lit"),
    ]),
    "V18": ("Einsatzfahrzeuge ab 2000", "auto", [
        ("einsatz_feuer", "Löschfahrzeug", 2000, 2020, "modern 2000s fire engine, bright red paint with bright yellow reflective stripes, square cab with big windscreen, aluminium ladder on the roof, blue light bar on the cab roof, not lit"),
        ("einsatz_polizei", "Polizeiauto", 2000, 2040, "modern police station wagon, silver white paint with a wide blue stripe along the side, blue light bar on the roof, not lit, no writing"),
        ("einsatz_rettung", "Rettungswagen", 2000, 2040, "modern ambulance with a square box body, white paint with bright orange-red stripes, blue light bar on the cab roof, not lit, no cross and no writing"),
        ("einsatz_feuer_e", "Elektro-Löschfahrzeug", 2020, 2040, "modern electric fire engine, smooth rounded design, red and white paint with a thin leaf green line, very big windscreen, slim blue light strip on the roof edge, not lit, no exhaust pipe"),
    ]),
    "V12": ("Boote ab 1980 und 1990", "boot", [
        ("boot_kohle", "Kohlekahn (Brachvogel)", 1980, 2020, "long flat old river barge, rusty dark red and black hull, open hold full of black coal, small wheelhouse and a short black chimney at the back"),
        ("boot_ruder", "Ruderboot", 1980, 2040, "small brown wooden rowing boat, a man and a child inside, two oars in the water"),
        ("boot_ausflug", "Ausflugsschiff mit Diesel", 1990, 2040, "small 1990s river excursion ship, white hull with a dark blue stripe, long passenger cabin with big windows, open deck with benches at the back, short exhaust chimney"),
        ("boot_kanu", "Kanu", 1990, 2040, "slim leaf green canoe with two paddling people in orange life jackets"),
    ]),
    "V13": ("Saubere Boote ab 2000", "boot", [
        ("boot_solar", "Solar-Ausflugsschiff", 2000, 2040, "modern river excursion ship, white hull with a leaf green stripe, big glass passenger cabin, the whole slightly curved roof covered with dark blue solar cells, no chimney"),
        ("boot_tret", "Tretboot", 2000, 2040, "small yellow pedal boat with two seats, two children pedalling, small sun roof"),
        ("boot_faehre", "Elektro-Fähre", 2015, 2040, "small modern electric passenger ferry, flat white and turquoise hull with a railing, two bicycles on the open deck, small glass wheelhouse, no chimney"),
        ("boot_muell", "Müllsammel-Boot", 2020, 2040, "small solar powered river cleaning boat with two hulls, a conveyor belt at the front lifting plastic bottles out of the water into an open container, solar panels on the roof, green and white"),
    ]),
    "V14": ("Elektro-Frachtschiff", "boot", [
        ("boot_fracht", "Elektro-Frachtschiff", 2021, 2040, "long flat modern electric cargo river barge, dark green hull with a white stripe, row of colourful shipping containers on the open deck, the two containers closest to the back are bright green battery containers with a big yellow lightning bolt, modern white wheelhouse with big windows at the back, no chimney"),
    ]),
    "M1": ("Menschen 1980er", "mensch", [
        ("mensch_arbeiter", "Arbeiter", 1980, 2000, "factory worker man, blue work overalls, flat cap, lunch tin in one hand"),
        ("mensch_einkauf", "Frau mit Einkaufstasche", 1980, 2040, "woman in a red 1980s coat and a skirt, full shopping bag in one hand"),
        ("mensch_schulkind", "Schulkind", 1980, 2040, "school child with a big square colourful satchel on the back, yellow rain jacket"),
        ("mensch_opa", "Opa mit Hut", 1980, 2040, "elderly man with a brown hat, grey jacket and a walking stick"),
    ]),
    "M2": ("Menschen in der Stadt", "mensch", [
        ("mensch_buero", "Mann im Anzug", 1980, 2040, "man in a grey suit and tie, brown leather briefcase in one hand"),
        ("mensch_studentin", "Studentin", 1980, 2040, "young student woman with curly hair, denim jacket, green backpack, books under one arm"),
        ("mensch_kinderwagen", "Mutter mit Kinderwagen", 1980, 2040, "mother in a blue dress pushing a baby pram"),
        ("mensch_hund", "Mann mit Hund", 1980, 2040, "man in a checked shirt walking a small brown dog on a short leash, the dog close to his leg"),
    ]),
    "M3": ("Menschen ab 2000", "mensch", [
        ("mensch_jogger", "Joggerin", 2000, 2040, "running woman with a ponytail, turquoise sports shirt, black leggings"),
        ("mensch_jute", "Mann mit Jutebeutel", 2000, 2040, "young bearded man, mustard yellow pullover, jute bag with vegetables over one shoulder"),
        ("mensch_rollstuhl", "Frau im Rollstuhl", 2000, 2040, "smiling woman in a light modern wheelchair, purple jacket"),
        ("mensch_gaertner", "Gärtnerin", 2000, 2040, "woman gardener with a straw hat, green apron, small potted plant in both hands"),
    ]),
    "M12": ("Kinder", "mensch", [
        ("mensch_maedchen", "Schulmädchen", 1980, 2040, "schoolgirl, about 9 years old, two braids, red jacket, blue trousers, green school bag"),
        ("mensch_junge", "Schuljunge", 1980, 2040, "schoolboy, about 10 years old, dark curly hair, blue pullover, brown trousers, orange school bag"),
        ("mensch_kitakind_1", "Kindergartenkind mit Regenmantel", 1980, 2040, "kindergarten girl, about 5 years old, green raincoat, yellow rubber boots, small round lunch bag"),
        ("mensch_kitakind_2", "Kindergartenkind mit Teddy", 1980, 2040, "kindergarten boy, about 5 years old, striped pullover, dungarees, holding a teddy bear"),
    ]),
    "M10": ("Demonstranten", "mensch", [
        ("demo_1", "Demonstrantin mit Blattschild", 2000, 2040, "young woman with a green knitted hat holding a leaf sign on a stick above her head"),
        ("demo_2", "Alter Mann mit Sonnenschild", 2000, 2040, "old man with a flat cap holding a smiling sun sign on a stick above his head"),
        ("demo_3", "Junge mit Himmel-Schild", 2000, 2040, "boy with a backpack holding a clean blue sky sign on a stick above his head"),
        ("demo_4", "Mutter mit Baby und Gasmaske-Schild", 2000, 2040, "mother with a baby in a carrier holding a gas mask sign on a stick above her head"),
    ]),
    "V19": ("Eisverkäufer für den Unipark", "mensch", [
        ("eis_alt", "Eisverkäufer mit Dreirad", 1980, 2000, "friendly ice cream seller, white jacket and white paper cap, riding an old cargo tricycle with a cream and pink cooling box in front, red and white striped parasol above the box, one big painted ice cream cone on the box, no writing"),
        ("eis_rad", "Eisverkäuferin mit E-Lastenrad", 2000, 2040, "friendly ice cream seller woman, mint green apron, riding a modern electric cargo bicycle with a white and mint green cooling box in front, mint green and white striped parasol with small solar cells on top, no writing"),
        ("mensch_eiskind", "Kind mit Eis", 1980, 2040, "happy child, about 8 years old, striped T-shirt and shorts, licking a big ice cream cone"),
        ("mensch_eisfrau", "Frau mit Eisbecher", 1980, 2040, "woman in a light yellow summer dress and a sun hat, holding a small ice cream cup and a spoon"),
    ]),
    "R1": ("Radfahrer", "rad", [
        ("rad_mann", "Radfahrer", 1980, 2040, "man in a brown jacket riding a simple black city bicycle"),
        ("rad_frau", "Radfahrerin mit Korb", 1980, 2040, "woman in an orange dress riding a green bicycle with a flower basket in front"),
        ("rad_kind", "Kind mit Helm", 1990, 2040, "child with a blue helmet riding a small red bicycle"),
        ("rad_lasten", "Lastenrad", 2010, 2040, "father with a helmet riding a cargo bicycle, a laughing child sits in the wooden box in front"),
    ]),
    "R2": ("Boten und Zusteller", "rad", [
        ("kurier_rad", "Fahrradbote", 2022, 2040, "young male bicycle courier with a helmet and a big square yellow messenger backpack on a slim electric bicycle"),
        ("kurier_botin", "Fahrradbotin", 2022, 2040, "young female bicycle courier with a helmet and a blue jacket on an electric bicycle with a yellow box on the rear rack"),
        ("kurier_essen", "Essenszusteller", 2022, 2040, "food delivery rider with a helmet and an orange jacket on an electric bicycle, carrying a big square red insulated food box on the back"),
        ("kurier_paket", "Paketzustellerin", 2022, 2040, "female parcel deliverer with a helmet on a three-wheeled electric cargo bicycle with a large box full of brown parcels behind the seat"),
    ]),
}
WAS = {
    "boot": ("river boats", "the boat sails towards the lower right corner of the picture: you see its bow and one long side, and the deck from above",
             "the same boat sails towards the upper right corner of the picture: you see its stern and one long side, and the deck from above",
             "Draw only the boats, no water, no waves, no reflection: each hull ends in a clean straight waterline at the bottom. No name on the hull, no flag, no brand logo, no smoke. All four boats are drawn equally long, no matter how big they are in reality."),
    "auto": ("vehicles", "the vehicle drives towards the lower right corner of the picture: you see its front and one long side, and the roof from above",
             "the same vehicle drives towards the upper right corner of the picture: you see its back and one long side, and the roof from above",
             "All wheels stand on the ground. The windows are light blue glass, no driver visible. No licence plate text, no brand logo, no exhaust smoke. All four vehicles are drawn equally long, no matter how big they are in reality."),
    "mensch": ("people", "the person walks towards the lower right corner of the picture: you see the face and the front",
               "the same person walks towards the upper right corner of the picture: you see the back and the back of the head",
               "Full body from head to shoes, in the middle of a step, both feet visible. Slightly big head and simple strong colours, so that the figure stays readable at only 40 pixels height. Friendly and dignified. All four are drawn equally high."),
    "rad": ("cyclists", "the cyclist rides towards the lower right corner of the picture: you see the face and the front wheel first",
            "the same cyclist rides towards the upper right corner of the picture: you see the back and the rear wheel first",
            "Both wheels stand on the ground, feet on the pedals, the gaps inside the wheels are pure white. Slightly big head and simple strong colours, so that the figure stays readable at only 45 pixels height. All four are drawn equally high."),
}


def prompt(art, figuren):
    name, vorn, hinten, extra = WAS[art]
    spalten = "\n".join(f"Column {i + 1}: {f[4]}" for i, f in enumerate(figuren))
    if len(figuren) == 1:   # ein einzelnes Fahrzeug, oben von vorn, unten von hinten
        einzeln = extra.split(" All four")[0]
        return f"""One square image, 1:1, with exactly TWO separate drawings, one above the other, of the same object: {figuren[0][4]}.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top drawing: {vorn}.
Bottom drawing: {hinten}. Same design, same colours and same size as the drawing above it.
{einzeln}
Very important: wide empty pure white space between the two drawings and around them. They do not touch or overlap.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo."""
    return f"""One wide image, 16:9 landscape, with exactly EIGHT separate drawings arranged in a grid of 4 columns and 2 rows: four different {name}, each one shown twice.
Use the uploaded picture only as a reference for the camera angle, the drawing style and the colours. Do not draw the building.
Style: hand-drawn isometric city building game, thin dark ink outlines, soft watercolour shading, warm natural colours, friendly, for children aged 12 and up. Light from the upper left.
Camera: isometric view from above at about 30 degrees, exactly like in the uploaded picture. The streets in the game run diagonally.
Top row: {vorn}.
Bottom row: {hinten}. Same design, same colours and same size as the drawing above it.
{extra}
{spalten}
Very important: wide empty pure white space between all eight drawings and around them. Nothing touches or overlaps a neighbour.
Plain pure white background, no shadow on the ground, no street, no grid lines, no frames, no text, no letters, no numbers, no labels, no logo."""


if __name__ == "__main__":
    t = ["# Menschen und Fahrzeuge für die Karte", "",
         "Bisher zeichnet das Spiel Menschen, Räder, Autos, Busse und Lastwagen aus einfachen Formen. Hier sind die Prompts für schöne Bilder.", "",
         f"- **Vorlage zum Hochladen:** `{VORLAGE}` (zeigt Blickwinkel und Stil)",
         "- **Aufbau:** je Bogen 4 Figuren, oben von vorn, unten dieselbe von hinten. Links und rechts spiegelt das Spiel selbst.",
         "- **Zielnamen:** `assets/verkehr/<id>_v.png` (vorn) und `<id>_h.png` (hinten)", "",
         "Diese Datei wird erzeugt mit `python tools/verkehrsbogen.py`, Texte dort ändern.", ""]
    for nr, (titel, art, fig) in BOGEN.items():
        t += [f"## Bogen {nr}: {titel}", "", "| Spalte | Name | id | im Spiel |", "|---|---|---|---|"]
        t += [f"| {i + 1} | {f[1]} | `{f[0]}` | {f[2]} bis {f[3]} |" for i, f in enumerate(fig)]
        t += ["", "```", prompt(art, fig), "```", ""]
    (ROOT / "docs/verkehrsbogen.md").write_text("\n".join(t), encoding="utf-8", newline="\n")
    print(len(BOGEN), "Bögen,", sum(len(b[2]) for b in BOGEN.values()), "Figuren")
