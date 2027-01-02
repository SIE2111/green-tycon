"""Bogen A9 bis A22: Bilder fuer alle Erfindungen, je 9 auf einem Bild, nach Jahr sortiert.

Wird von tools/artikelbogen.py eingelesen. Reihenfolge und Nummern nicht mehr aendern, sobald Bilder da sind.
Je Zeile: id | deutscher Name | englische Beschreibung
"""
TEXT = {
    "A9": ("Erfindungen 1980 bis 1983", """
russfilter | Zyklonfilter | industrial cyclone dust separator: a tall steel cone with a spiral inlet pipe on top and a dust bucket below
staubfang | Gewebefilter | baghouse filter: steel box cut open to show a row of long white fabric filter tubes, with a pipe on each side
taschenlampe | Solar-Taschenlampe | yellow flashlight with a small solar panel on its side, switched on with a warm light beam
dynamo | Fahrrad-Dynamo | bicycle bottle dynamo touching a piece of bicycle wheel, with a cable to a small glowing bicycle lamp
wasserspar | Wasserspar-Perlator | chrome water tap with a round screw-on aerator and a soft bubbly stream of water
ofenfilter | Elektrofilter | electrostatic filter: steel box cut open to show upright metal plates with small blue sparks between them and grey dust on the plates
kompostbox | Komposter-Box | wooden garden compost bin filled with vegetable scraps and dark soil, a small green sprout on top
recyclingpapier | Recyclingpapier-Set | stack of light brown recycled paper sheets tied with string, next to a blank notebook and a pencil
miniwind | Mini-Windrad | small garden wind turbine with three blades and a tail fin on a short pole, with a little battery box at the foot
"""),
    "A10": ("Erfindungen 1983 bis 1986", """
fahrradanhaenger | Fahrrad-Anhänger | two-wheeled wooden bicycle trailer loaded with a crate of vegetables, with a drawbar
waermetauscher | Wärmetauscher | plate heat exchanger: a thick pack of steel plates with two red and two blue pipe ends
kraftfilter | Nasswäscher | wet scrubber: tall steel tower cut open to show water spray nozzles washing grey smoke, with a water basin below
windpumpe | Windpumpe | farm wind pump with a many-bladed metal wheel on a lattice tower, water flowing from a pipe into a trough
katalysator | Katalysator | car catalytic converter: oval steel housing cut open to show a fine honeycomb, with a pipe on both ends
windrad | Windrad | white 1980s wind turbine with three blades on a tube tower, small machine house
solarwasser | Solar-Warmwasserspeicher | solar water heater: flat dark collector panel with a round horizontal water tank on top on a small frame
solarkocher | Solarkocher | shiny parabolic mirror dish solar cooker with a black pot in its focus
rauchfilter | Rauchgasfilter-Modul | square green steel filter module with a pleated filter insert half pulled out, flanged pipes left and right
"""),
    "A11": ("Erfindungen 1986 bis 1989", """
abwasserfilter | Abwasser-Filter | glass water filter column with layers of gravel, sand and charcoal, brown water going in on top, clear water coming out below
solarrechner | Solar-Taschenrechner | pocket calculator with a small solar cell strip above an empty display and blank coloured buttons
solarkollektor | Solarkollektor | flat solar heat collector panel with a black absorber and copper pipes behind glass, standing on a tilted frame
denox | Stickoxid-Katalysator | large industrial catalyst block: steel frame filled with square ceramic honeycomb elements, one element pulled out
fermenter | Biogas-Fermenter | small round biogas digester with a green dome roof, a pipe and some corn and manure beside it
daemmplatte | Wärmedämm-Platte | stack of thick light yellow insulation boards leaning against a piece of brick wall
fckwfrei | FCKW-freier Kühlschrank | rounded white 1989 refrigerator with the door open showing food, with a green leaf sticker
solarmodul | Solarmodul | blue solar panel with visible cells in an aluminium frame on a tilted stand
waermerueck | Wärmerückgewinnungs-Gerät | ventilation box cut open to show a diamond-shaped heat exchanger core, two round red and two round blue air ducts
"""),
    "A12": ("Erfindungen 1991 bis 1995", """
plastikrecycler | Kunststoff-Recycler | small machine with a funnel full of plastic bottles on top and colourful plastic granules pouring into a box below
sparlampe | Energiesparlampe | compact fluorescent lamp with spiral glass tube, glowing warm white
biodieselmotor | Biodiesel-Motor | green painted diesel engine with a belt and a small canister of yellow plant oil and a yellow rapeseed flower beside it
brennwert | Brennwertkessel | white wall-mounted gas condensing boiler with a small window showing a blue flame, pipes at the bottom
dreifachglas | Dreifach-Verglasung | cut corner of a window frame showing three glass panes one behind the other
ebike | E-Bike | 1990s city bicycle with a battery box on the frame and a hub motor
pelletpresse | Pelletpresse | small steel pellet press with sawdust in the funnel and a pile of wood pellets in front
mehrwegbecher | Mehrweg-Becher | stack of reusable green and beige cups beside one cup with a lid
akku | Akku | four rechargeable round batteries standing in a small green charger
"""),
    "A13": ("Erfindungen 1995 bis 1998", """
wechselrichter | PV-Wechselrichter | grey and red solar inverter box with cooling fins, two thick cables and small green lights
gearless | Getriebelose Windturbine | wind turbine machine house cut open to show a big flat ring generator with copper coils, three short blade stumps
partikelfilter | Partikelfilter | diesel particulate filter: round steel can cut open to show a honeycomb half black with soot, exhaust pipe on both ends
niedrigenergiehaus | Niedrigenergiehaus-Bausatz | small wooden house model with thick insulated walls, the roof lifted slightly above the house
hybridauto | Hybrid-Auto | small green 1997 sedan car with a cutaway showing an engine in front and a battery in the back
aplusfridge | Sparsamer Kühlschrank | modern silver refrigerator with a green leaf symbol and a small power plug beside it
hybridbus | Hybrid-Bus | white and green city bus with a battery box on the roof
rotorblatt | GFK-Rotorblatt | one long white curved wind turbine blade lying on two wooden supports, cut end showing the hollow inside
dreiliter | Drei-Liter-Auto | tiny silver aerodynamic car next to a small fuel canister
"""),
    "A14": ("Erfindungen 2000 bis 2004", """
waermepumpe | Wärmepumpe | outdoor heat pump unit with one big round fan grille, on a small concrete base, two insulated pipes
pelletkessel | Pelletkessel | red and grey pellet boiler with a round door showing fire and a pellet hopper on the side
fairlampe | Solar-Lampe fürs Dorf | round orange solar lantern with a carrying handle, glowing, with a small solar panel connected by a cable
vakuumroehre | Vakuumröhren-Kollektor | solar collector made of a row of dark glass vacuum tubes under a silver header pipe on a tilted frame
led | LED-Leuchte | LED light bulb with a metal cooling body, glowing bright, next to three tiny single LEDs
biogasmodul | Biogas-Kraftmodul | green gas engine with a generator on a steel base frame, yellow gas pipe
energierouter | Energiespar-Router | white wifi router with two antennas, green lights and a small green leaf on the case
duennschicht | Dünnschicht-Modul | thin bendable black solar foil, partly rolled up
fussbodenheizung | Niedertemperatur-Heizung | cut piece of a wooden floor showing red heating pipes in loops underneath
"""),
    "A15": ("Erfindungen 2005 bis 2007", """
turbine5 | 5-MW-Windturbine | big white offshore wind turbine on a yellow foundation standing in a small piece of sea
eauto | E-Auto | small blue electric car with a charging cable plugged in
windfern | Windrad-Fernüberwachung | small white wind turbine beside a computer screen that shows a simple green curve, with radio waves between them
steckdose | Stromspar-Steckdose | white power strip with one red glowing switch and one green plug
co2app | CO2-Rechner-App | smartphone showing a green footprint symbol and a simple coloured bar
hanfdaemm | Hanf-Dämmstoff | thick roll of fluffy beige hemp insulation with a green hemp plant stalk beside it
solarlader | Solar-Ladegerät | foldable solar charger with three panels opened, connected to a small phone
liion | Lithium-Ionen-Akku | flat blue lithium battery pack with a row of round cells visible through a window, red and black cable
solartasche | Solar-Handy-Tasche | green backpack with a solar panel on the front and a phone charging in the side pocket
"""),
    "A16": ("Erfindungen 2008 bis 2012", """
aerogel | Aerogel-Dämmstoff | block of nearly transparent bluish aerogel with a flower lying on top, above a small flame
pluginhybrid | Plug-in-Hybrid-Auto | red compact car with a charging plug in the front fender and a small fuel cap at the back
smartmeter | Smart-Meter | white digital electricity meter with a blank green display, small light and an antenna
betonspeicher | Beton-Wärmespeicher | big concrete block cut open to show glowing orange pipes inside
heimspeicher | Heimspeicher | slim white home battery cabinet on a wall piece with a green charge level light
thermostat | Smart-Thermostat | round wall thermostat with a glowing orange and blue ring and an empty display
batteriezelle | Batteriezelle | one large silver prismatic battery cell with two terminals, beside one round cell cut open to show the rolled layers
kwk | Mikro-KWK-Gerät | small blue cabinet cut open to show a little engine, with a red water pipe on one side and a yellow power cable on the other
wallbox | Wallbox | white wall charger for electric cars on a wall piece with a coiled green charging cable
"""),
    "A17": ("Erfindungen 2013 bis 2016", """
etaxi | Elektro-Taxi | cream-coloured electric taxi with a blank yellow roof light and a charging cable
co2waesche | CO2-Wäscher | carbon capture unit: two tall steel columns connected by pipes, next to a round tank holding captured gas
eroller | E-Roller | mint green electric motor scooter with a battery pack under the open seat
dachwindrad | Dach-Windrad | small vertical axis wind turbine with curved blades on a piece of red tiled roof
schnelllader | Schnellladesäule | tall white and green fast charging station with two thick cables
solarradweg | Solar-Radwegplatte | square road slab with solar cells under rough glass, with a bicycle wheel standing on it
ebus | Elektro-Bus | modern green and white electric city bus with a charging arm touching its roof
plusenergie | Plusenergiehaus-Paket | modern small house with a full solar roof and a green arrow of light going from the house to a power pole
lastenrad | Elektro-Lastenrad | electric cargo bike with a big wooden box in front carrying groceries
"""),
    "A18": ("Erfindungen 2016 bis 2021", """
power2gas | Power-to-Gas-Modul | shipping container cut open showing pipes and tanks, a blue electric flash on one side and a yellow gas pipe on the other
smarthome | Smart-Home-Zentrale | small round white home hub with a glowing blue ring next to a little house model with lit windows
sortierkamera | KI-Sortierkamera | camera on an arm above a conveyor belt with a bottle, a can and a paper box, a green light beam on the bottle
turbine8 | 8-MW-Windturbine | giant white wind turbine with very long blades, with a tiny ordinary house beside its foot for scale
lithiumrecycling | Lithium-Recycling-Anlage | machine taking in old batteries on one side and giving out a tray with clean shiny metal powder in three colours
brennstoffzelle | Brennstoffzelle | fuel cell stack: many thin plates pressed between two metal end plates, blue hose in and small water drops coming out
elektrolyseur | Elektrolyseur-Modul | electrolyser: clear tank with water and two metal plates with rising bubbles, two pipes leading to small gas bottles
schwimmpv | Schwimm-PV-Plattform | solar panels on a floating platform on a small piece of blue water
h2tank | Wasserstofftank | large white horizontal hydrogen tank with a blue stripe on two supports, with a valve and a pressure gauge
"""),
    "A19": ("Erfindungen 2022 bis 2025", """
altbauwp | Altbau-Wärmepumpe | heat pump unit standing in front of a piece of an old brick house facade with a radiator under the window
solarziegel | Solar-Dachziegel | small section of a red tiled roof where several tiles are dark shiny solar tiles
wasserstoffzug | Wasserstoff-Zug | short blue regional train car with tanks on the roof and a small puff of white steam
balkonkraft | Balkonkraftwerk | balcony railing with two solar panels hanging on it, flower pots and a cable to a plug
festkoerper | Festkörperakku | thin solid battery made of neat coloured layers, gold, white and grey, slightly separated to show them
hanfbeton | Hanfbeton | light beige building block with visible hemp fibres, a green hemp leaf leaning on it
balkonspeicher | Balkon-Speicher | small grey battery box on balcony floor tiles with a solar panel plugged in
perowskit | Perowskit-Tandemzelle | solar cell of two layers, a shiny reddish brown layer sliding over a dark blue layer, with a sun ray
agritracker | Agri-PV-Tracker | tilting solar panel on a tall post above rows of lettuce
"""),
    "A20": ("Erfindungen 2025 bis 2031", """
kinetz | KI-Netzsteuerung | control desk with a glowing screen showing a simple net of dots and lines, connected to a small power pole
plastikenzym | Plastik-Enzym | glass laboratory flask with green liquid in which pieces of a plastic bottle dissolve into bubbles
recyclingroboter | Recycling-Roboter | friendly orange robot arm picking a can from a small pile of rubbish, with three coloured bins
efuel | E-Fuel-Anlage | small plant with two steel towers and a tank, beside it a fuel canister with clear blue liquid
gruenzement | Grüner Zement | open paper sack of grey-green cement with a trowel and a small sprout growing from it
eflug | Elektroflug-Antrieb | electric aircraft engine with a propeller and visible copper coils, on a stand
autobus | Autonomer Elektro-Bus | small rounded self-driving shuttle bus in white and green with big windows and sensors on the roof, empty inside
co2modul | CO2-Filtermodul | direct air capture unit: steel box with one large fan and white filter cassettes, one pulled out
raumluft | Raumluft-CO2-Filter | slim white indoor air purifier with a round grille and a green plant growing on top
"""),
    "A21": ("Erfindungen 2031 bis 2034", """
algenkraft | Algen-Biokraftstoff | row of glass tubes with bright green algae water next to a fuel canister with green liquid
solarroboter | Solar-Pflegeroboter | small cleaning robot with a round brush driving on a tilted solar panel
algenduenger | Algen-Dünger | open sack of green algae fertiliser granules beside a strong young tomato plant
nanosolar | Nano-Solarfolie | shimmering transparent solar film being rolled onto a window pane
bioplastik | Bioplastik-Modul | light green bioplastic bottle and bowl next to a corn cob and a small sprout
wasserrecycler | Haus-Wasserrecycler | compact blue cabinet with a water loop: sink on top, clear pipes, filter cartridges and a small tank
quanten | Quanten-Netzoptimierer | golden quantum computer chandelier of round plates and thin tubes hanging in a glass cylinder
fusionsmagnet | Fusions-Magnet | huge D-shaped superconducting magnet coil with copper and steel layers, on a stand
fusionproto | Fusions-Prototyp | doughnut-shaped fusion reactor cut open to show glowing pink plasma inside
"""),
    "A22": ("Erfindungen 2034 bis 2038", """
wetterki | Wetter-KI | small weather station with wind cups and a glowing blue crystal ball showing a cloud, sun and rain
salzbatterie | Salzbatterie-Großspeicher | large insulated steel tank cut open to show glowing orange molten salt, white salt crystals in front
photosynthese | Künstliches Photosynthese-Blatt | glossy artificial leaf made of green glass cells in a thin metal frame, with small bubbles rising
supraleiter | Supraleiter-Kabel | thick cable cut open to show silver and golden layers around a frosty blue cooling channel
meeresplastik | Meeresplastik-Sammler | small solar-powered catamaran boat collecting plastic bottles from a piece of blue water with a conveyor
heilbeton | Selbstheilender Beton | grey concrete block with a crack that is half closed by white crystals
plasmaverwerter | Plasma-Müllverwerter | steel furnace cut open to show a bright violet plasma beam melting rubbish, glassy black stones coming out
raumsolarantenne | Weltraum-Solar-Antenne | large round mesh receiving antenna on the ground with a small solar satellite above it connected by a soft light beam
fassadenmodul | Klima-Fassadenmodul | wall panel divided into plants, solar cells and a small shading slat window
"""),
}

BOGEN = {}
for _nr, (_titel, _text) in TEXT.items():
    _art = [tuple(t.strip() for t in z.split("|")) for z in _text.strip().splitlines()]
    assert len(_art) == 9 and all(len(a) == 3 for a in _art), _nr
    BOGEN[_nr] = (_titel, 3, 3, _art)

# Bogen A23 (31.12.2026): Roboter fuer Haus und Garten, nur 6 Dinge
BOGEN["A23"] = ("Roboter für Haus und Garten", 3, 2, [
    ("saugroboter", "Saugroboter", "round flat white robot vacuum cleaner with a green light ring and a small side brush, standing at its little charging station"),
    ("maehroboter", "Mähroboter", "low green robot lawn mower with two big rear wheels on a small patch of fresh cut grass"),
    ("beetroboter", "Beet-Roboter", "small friendly four-wheeled garden robot with a camera eye and a little hoe arm, pulling a weed next to a lettuce plant"),
    ("haushelfer", "Haushaltshelfer-Roboter", "friendly white and green household robot with a round head, two simple arms and soft wheels instead of legs, holding a small stack of folded towels"),
    ("naturpool", "Naturpool", "small oval natural swimming pool with clear blue water, a wooden deck on one side and gravel with reeds and water lilies on the other side"),
    ("poolroboter", "Poolroboter", "blue and white pool cleaning robot with rubber tracks and round brushes, with a few water drops and a rolled up pool cover on its back"),
])

# Bogen A24 bis A28 (1.1.2027): die grossen Ideen aus scripts/Ideenliste.gd, je Jahrzehnt zehn
BOGEN["A24"] = ("Große Ideen 1990er", 5, 2, [
    ("glascontainer", "Glas-Sammelcontainer", "a dark green steel bottle bank container with two round openings, a few green, brown and clear glass bottles beside it"),
    ("regentank", "Regenwasser-Tanks", "large dark green plastic rainwater tank connected to a short piece of roof gutter and downpipe, with a small tap"),
    ("laermholz", "Lärmschutzwände aus Altholz", "short section of a noise barrier made of weathered reused wooden planks between two steel posts"),
    ("muellwagen", "Müllwagen mit Kammern", "1990s rubbish truck with two separate loading chambers in two different colours"),
    ("parkautomat", "Solar-Parkscheinautomaten", "parking ticket machine on a post with a small tilted solar panel on top"),
    ("radhaus", "Fahrrad-Überdachungen", "bicycle shelter with a curved glass roof on steel posts with three bicycles underneath"),
    ("spuelkasten", "Sparspülkästen", "white toilet cistern with two flush buttons, a small and a big one, with a water drop"),
    ("daemmfenster", "Dämmfenster zum Nachrüsten", "house window with a wooden frame and double glazing, one corner cut away to show the two panes and the gap between them"),
    ("komposttonne", "Kompost-Tonnen", "brown plastic compost wheelie bin with an open lid full of vegetable scraps"),
    ("fischtreppe", "Fischtreppen aus Fertigteilen", "concrete and wooden fish ladder made of small stepped pools with flowing water and two jumping fish"),
])
BOGEN["A25"] = ("Große Ideen 2000er", 5, 2, [
    ("solarhalte", "Solar-Buswartehäuser", "small bus stop shelter with glass walls and a solar panel roof, with a lit timetable sign"),
    ("pfandautomat", "Pfand-Rückgabeautomaten", "reverse vending machine with a round opening, a plastic bottle half inserted"),
    ("radleih", "Fahrrad-Leihstationen", "bicycle rental station with a terminal post and three identical bicycles locked in a rack"),
    ("holzfertig", "Holz-Fertighäuser", "small prefabricated wooden house, one wall panel being set in place, large windows"),
    ("gruendachmatte", "Gründach-Matten", "rolled up green roof mat of sedum plants, partly unrolled on a piece of flat roof"),
    ("hausklaer", "Kleine Kläranlagen fürs Haus", "small home sewage treatment tank buried in soil, cut open to show three chambers with water getting cleaner"),
    ("solarpumpe", "Solar-Wasserpumpen", "water pump powered by a small solar panel, clear water pouring into a stone trough"),
    ("muellpresse", "Solar-Müllpressen", "public litter bin with a built-in solar panel lid"),
    ("trinksaeule", "Trinkwasser-Säulen", "drinking water column made of steel with a tap, a reusable bottle being filled"),
    ("erdsonde", "Erdwärme-Sonden", "geothermal probe, a block of soil cut open to show a long U-shaped pipe going deep down, red and blue"),
])
BOGEN["A26"] = ("Große Ideen 2010er", 5, 2, [
    ("ladelaterne", "Lade-Laternen", "street lamp post with a charging socket and a cable plugged into a small electric car front"),
    ("carport", "Solar-Carports", "car parking roof made of solar panels on steel posts with one small electric car underneath"),
    ("radturm", "Fahrrad-Parktürme", "tall round bicycle parking tower cut open to show bicycles stored on several levels"),
    ("modulholz", "Stapelbare Holz-Wohnungen", "three stacked wooden apartment modules with windows and small balconies"),
    ("pflanzwand", "Grüne Pflanzenwände", "free standing green plant wall panel full of different leaves and flowers in a steel frame"),
    ("windbaum", "Windbäume", "tree shaped metal mast with many small leaf like wind turbines on its branches"),
    ("duschwaerme", "Wärme-Duschwannen", "shower tray with a coiled copper heat exchanger visible underneath, cut open, with warm water drops"),
    ("altplastikbank", "Möbel aus Altplastik", "park bench made of colourful recycled plastic planks"),
    ("smarttonne", "Schlaue Mülltonnen", "grey rubbish bin with a small sensor on the lid and three radio signal arcs above it"),
    ("luftsaeule", "Luftmess-Säulen", "slim air quality measuring column with small vents and a green light ring"),
])
BOGEN["A27"] = ("Große Ideen 2020er", 5, 2, [
    ("baumgrube", "Schwammstadt-Baumkästen", "young tree in a block of soil cut open to show a box of gravel and honeycomb cells holding rain water around the roots"),
    ("solarzaun", "Solar-Zäune", "fence made of upright solar panels between wooden posts on a strip of grass"),
    ("kuehlhalte", "Kühle Haltestellen", "wooden bus stop with a plant covered roof and fine water mist spraying"),
    ("holzturm", "Holz-Windradtürme", "wind turbine tower made of curved laminated wood segments with white rotor blades"),
    ("steckerspeicher", "Stecker-Speicher", "small compact home battery box with a power cable and plug, a little sun symbol shaped light"),
    ("akkutausch", "Akku-Tauschstationen", "battery swap cabinet with several compartments, one door open showing a battery, an electric cargo scooter beside it"),
    ("paketbox", "Solar-Paketstationen", "parcel locker station with many doors and a solar panel roof, one door open with a parcel"),
    ("trockenklo", "Wasserlose Stadt-Toiletten", "small wooden waterless public toilet cabin with a vent pipe and a plant roof"),
    ("reihenpumpe", "Wärmepumpen-Pakete für Reihenhäuser", "large outdoor heat pump unit with a fan, connected by insulated pipes to three tiny terraced houses"),
    ("laermgruen", "Begrünte Lärmwände", "noise barrier wall overgrown with climbing plants"),
])
BOGEN["A29"] = ("Fahrrad", 3, 1, [
    ("alurad", "Leichtes Alu-Fahrrad", "modern light aluminium city bicycle with gears, side view"),
    ("nabendynamo", "Nabendynamo mit LED-Licht", "bicycle front wheel with a thick hub dynamo and a small bright LED headlight"),
    ("pedelec", "E-Bike", "electric bicycle with a battery on the down tube and a motor at the pedals, side view"),
])
BOGEN["A30"] = ("Boten und Zusteller", 3, 1, [
    ("thermobox", "Mehrweg-Warmhaltebox", "insulated reusable food delivery box with its lid open and two reusable food containers inside"),
    ("kurierrad", "Kurier-E-Bike", "electric courier bicycle with a yellow delivery box on the rear rack, side view"),
    ("paketrad", "E-Paketrad", "electric cargo bicycle with a large box in front holding several parcels, side view"),
])
BOGEN["A28"] = ("Große Ideen 2030er (Zukunft)", 5, 2, [
    ("solarladen", "Solar-Fensterläden", "house window with two open wooden shutters covered with solar cells"),
    ("reparaturbot", "Reparatur-Roboter", "friendly repair robot with two small arms fixing an old radio on a workbench"),
    ("steckstein", "Haus-Bausteine zum Wiederverwenden", "stack of interlocking wooden building blocks with round pegs, one block being placed on top"),
    ("algenwand", "Algen-Fassaden", "facade panel of glass tubes filled with bright green algae water with small bubbles"),
    ("kapselbahn", "Lieferkapseln", "small rounded electric delivery capsule on a short elevated rail with a parcel visible through its window"),
    ("nebelnetze", "Nebel-Sammelnetze", "tall fine mesh net between two poles catching fog, water drops running into a gutter and a jug"),
    ("schattenfolie", "Solar-Schattendächer", "large sail shaped sun shade with thin flexible solar film on three poles"),
    ("spuelroboter", "Verpackungs-Spülroboter", "dishwashing machine with a robot arm stacking clean reusable food containers"),
    ("pflanzdrohne", "Baumpflanz-Drohnen", "flying drone dropping seed pods onto small sprouting tree seedlings on a slope"),
    ("waermeturm", "Wärme-Speichertürme", "tall insulated heat storage tower cut open to show warm red water on top and blue water at the bottom"),
])
