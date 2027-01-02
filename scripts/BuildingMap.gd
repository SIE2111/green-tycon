extends CanvasLayer
# Smogville: die Kachel-Welt (TileWorld.gd) mit anklickbaren Gebaeuden und freien Bauplaetzen.
# Klick auf ein Gebaeude oeffnet ein Fenster mit: Kaufen, Modernisieren, Umbauen,
# Abreissen, Neubauen (je nachdem, was gerade moeglich ist).
# Jedes Gebaeude hat eine Kachel-Position (kachel = linke obere Kachel) und eine Groesse (1 bis 4).
# "rect" wird beim Start aus der Kachel-Position berechnet (Welt-Pixel).

const KIHelferScript = preload("res://scripts/KIHelfer.gd")
const KIWissenScript = preload("res://scripts/KIWissen.gd")
const StadtGenerator = preload("res://scripts/StadtGenerator.gd")
const TileWorldScript = preload("res://scripts/TileWorld.gd")
const ProduktionScript = preload("res://scripts/Produktion.gd")
var prod = ProduktionScript.new(self)   # Fertigung in den Werken und Lager
const MaterialScript = preload("res://scripts/Material.gd")
const HandelScript = preload("res://scripts/Handel.gd")
const IdeenScript = preload("res://scripts/Ideen.gd")
var handel = HandelScript.new(self)   # Import-Export-Firma
var ideen = IdeenScript.new(self)     # Wohnzimmer und Geheimlabor
var mat = MaterialScript.new(self)   # Material fuer die Fabriken
const FilterScript = preload("res://scripts/Filter.gd")
const KlimaScript = preload("res://scripts/Klima.gd")
const BauKatalogScript := preload("res://scripts/BauKatalog.gd")
const KatalogScript := preload("res://scripts/ErfindungsKatalog.gd")
const ShopArtikelScript := preload("res://scripts/ShopArtikel.gd")
var laden_art = ShopArtikelScript.new()   # Umwelt- und Bau-Artikel aus dem Laden
var projekte = preload("res://scripts/Projekte.gd").new(self)   # Uebersicht aller Projekte
var klima = KlimaScript.new(self)      # Luft, Wasser, Strom, Recycling, Klimageschichte, Technik-Linien
var musik: Node = null   # Hintergrundmusik (scripts/Musik.gd)
var _mus_b: Button
var einfuehrung = preload("res://scripts/Einfuehrung.gd").new(self)   # K.I. erklaert beim ersten Start die Kennzahlen
var ziel_tipp = preload("res://scripts/ZielTipp.gd").new(self)   # Knopf "Tipp" bei jedem Jahrzehnt-Ziel
var ziel = preload("res://scripts/Dekadenziel.gd").new(self)   # Umweltziel je Jahrzehnt, Verlaengerung
var filt = FilterScript.new(self)        # Filter, Brachvogel und Lindner
const KohleScript = preload("res://scripts/Kohle.gd")
const BrachvogelScript = preload("res://scripts/Brachvogel.gd")
var buerger = preload("res://scripts/Buergermeister.gd").new(self)   # ab 2020: Max als Buergermeister
var netz = preload("res://scripts/Netz.gd").new(self)   # Strassen und Schienen wachsen Jahr fuer Jahr
const Stadt = preload("res://scripts/Stadt.gd")
var brach = BrachvogelScript.new(self)      # Brachvogels Story ab 2000: mehr CO2, neue Werke, Lindner
var kohle = KohleScript.new(self)        # Brachvogels Kohlelager am Fluss
const BahnstromScript = preload("res://scripts/Bahnstrom.gd")
const LehreScript = preload("res://scripts/Lehre.gd")
var aendern = preload("res://scripts/Aendern.gd").new(self)   # Knopf "Aendern", Band und Weichen-Wahl
var auftraege = preload("res://scripts/Auftraege.gd").new(self)   # Auftragsbrett: kleine Hilfen und das Flussprojekt
const BauFenster := preload("res://scripts/BauFenster.gd")
const LagerFenster := preload("res://scripts/LagerFenster.gd")
const FabrikFenster := preload("res://scripts/FabrikFenster.gd")
const FilterFenster := preload("res://scripts/FilterFenster.gd")
const WerFenster := preload("res://scripts/WerFenster.gd")
var turbine = preload("res://scripts/Turbine.gd").new(self)   # Wasserkraftwerk ausbauen
var gelaende = preload("res://scripts/Gelaende.gd").new(self)   # Huegel und Steine, planieren
var regeln = preload("res://scripts/Verkehrsregeln.gd").new(self)   # Ampeln, Einbahnen, Tempo, Schilder
var stromnetz = preload("res://scripts/Stromnetz.gd").new(self)   # Umspannstationen und Masten von Hand
var antrag = preload("res://scripts/Grundantrag.gd").new(self)   # Grund beim Buergermeister beantragen
var erftest = preload("res://scripts/ErfindungsTest.gd").new(self)   # vier Fragen vor jeder Erfindung
var lehre = LehreScript.new(self)   # Max lehrt ab 2000 an der Uni
var einsatz = preload("res://scripts/Einsatz.gd").new(self)   # Feuerwehr, Polizei, Rettung und der Brand alle zwei Jahre
var marktplatz = preload("res://scripts/Marktplatz.gd").new(self)   # Leute am Brunnen, Samstagsmarkt
var treff = preload("res://scripts/Treffpunkte.gd").new(self)   # Kindergarten, Schule, Bank, Supermarkt und die Leute davor
var busbahnhof = preload("res://scripts/Busbahnhof.gd").new(self)   # Busse fahren hinein und wieder hinaus
var steg = preload("res://scripts/Anlegestelle.gd").new(self)   # Ausflugsschiff und Boote
var bahnstrom = BahnstromScript.new(self)   # Oberleitung ab 1990
const PRIVAT := ["maxvilla", "maxhaus"]   # Max' eigenes Zuhause: keine Arbeitsplaetze, kein Stadt-Projekt
const BETRIEBE := ["montage_klein", "montagewerk", "lagerhalle", "lager_gross", "zentrallager", "technikwerk", "handelsfirma", "verkaufsladen", "radladen", "autohaus"]   # eigene Betriebe, keine Umwelt-Anlagen
const MAX_LEVEL := 4
# Welches Gebaeudebild (assets/gebaeude/<bild>_<stufe>.png) gehoert zu welchem Ort?
# Neubauten verwenden ihren Typ als Bildnamen (z. B. biomasse_1.png).
const BILD := {
	"dom": "dom", "burg": "burg", "friedhof": "friedhof", "unipark": "unipark", "talstation": "seilbahn", "rathaus": "rathaus", "fabrik": "alte_fabrik", "giesserei": "giesserei", "zementwerk": "zementwerk", "glashuette": "glashuette", "kraftwerk": "kohlekraftwerk", "kohlelager": "kohlelager", "grosskraftwerk": "grosskraftwerk", "chemiewerk": "chemiewerk",
	"uni": "universitaet", "gewerbe": "gewerbehalle", "altstadt_w": "wohnblock_west", "altstadt_r": "wohnblock_ost",
	"altstadt_l": "studentenbude", "werkzeugladen": "laden", "greissler": "greissler",
	"altbau_1": "wohnblock_ost", "altbau_2": "wohnblock_west", "altbau_3": "wohnblock_ost", "altbau_4": "wohnblock_west", "altbau_5": "wohnblock_ost", "altbau_6": "wohnblock_west",
	"wohnblock_nord": "wohnblock_west", "wohnblock_sued": "wohnblock_ost", "wohnblock_industrie": "wohnblock_industrie", "wohnblock_ind2": "wohnblock_industrie", "wohnblock_ind3": "wohnblock_industrie", "wohnblock_ind4": "wohnblock_industrie", "wohnblock_ind5": "wohnblock_industrie", "wohnblock_ind6": "wohnblock_industrie", "wohnblock_ind7": "wohnblock_industrie", "wohnblock_ind8": "wohnblock_industrie", "wohnblock_ind9": "wohnblock_industrie", "wohnblock_ind10": "wohnblock_industrie",
}

# Wie viele Menschen wohnen wo? Anteil an der Einwohnerzahl (Summe 100). Der Rest lebt in den Siedlungshaeusern am Stadtrand.
const BEWOHNER_ANTEIL := {"altstadt_w": 7.2, "altstadt_r": 7.2, "wohnblock_nord": 7.2, "wohnblock_sued": 7.2, "wohnblock_industrie": 7.0, "wohnblock_ind2": 7.0, "wohnblock_ind3": 7.0, "wohnblock_ind4": 7.0, "wohnblock_ind5": 7.0, "wohnblock_ind6": 7.0, "wohnblock_ind7": 7.0, "wohnblock_ind8": 7.0, "wohnblock_ind9": 7.0, "wohnblock_ind10": 7.0}
const SIEDLUNG_ANTEIL := 1.2

# Arbeitsplaetze je Gebaeude (Wahrzeichen nach Id, Neubauten nach Typ; sonst aus dem Preis geschaetzt)
const ARBEIT_ID := {"fabrik": 300, "giesserei": 220, "zementwerk": 180, "glashuette": 60, "kraftwerk": 600, "gewerbe": 300, "uni": 250, "rathaus": 80, "werkzeugladen": 5, "dom": 6}
const ARBEIT_TYP := {"radladen": 8, "autohaus": 20, "punkthochhaus": 4, "terrassenhaus": 10, "ziegelhochhaus": 5, "solarhochhaus": 5, "passivhochhaus": 5, "zwillingsturm": 10, "sendeturm": 18, "badeanstalt": 10, "weingarten": 3, "hopfenfeld": 3, "weingut": 12, "brauerei": 25, "musikcafe": 8, "tanzlokal": 15, "oekoclub": 20, "almhuette": 3, "almstall": 2, "almjause": 5, "almsolar": 4, "apotheke": 5, "altschule": 12, "feuerwehr": 20, "rettung": 10, "krankenhaus": 80, "arzt": 4, "polizei": 15, "kindergarten": 8, "schule": 25, "bankhaus": 12, "supermarkt": 20, "anlegestelle": 4, "bauernhof": 8, "getreidefeld": 2, "kartoffelacker": 2, "kleefeld": 1, "bluehwiese": 0, "sonnenblumen": 2, "heckenacker": 2, "sender": 2, "fischzucht": 3, "radwerkstatt": 4, "schrebergarten": 1, "baeckerei": 6, "milchhof": 8, "flohmarkt": 3, "zisterne": 1, "busbahnhof": 20, "froschteich": 1, "luftmess": 3, "energieberatung": 5, "minirecycling": 3, "saegewerk": 25, "technikwerk": 20, "verkaufsladen": 8, "handelsfirma": 8, "recycling": 40, "altglas": 6, "kompost": 25, "abgaspruef": 12, "entschwefelung": 30, "staubfilter": 25, "klaeranlage": 45, "fernwaerme": 35, "parkride": 20, "radweg": 15, "solarthermie": 20, "kleinwasser": 18, "flusskraft": 30, "lagerhalle": 6, "montagewerk": 20, "montage_klein": 6, "lager_gross": 10, "zentrallager": 5, "wuerstelbude": 3, "spielplatz": 1, "sportplatz": 5, "stadtpark": 6}
# Neue Wohnhaeuser: so viele Menschen haben darin Platz. Sie ziehen Monat fuer Monat zu (_zuzug_monat).
# Ein Block: 5 Stockwerke, je Stock 5 bis 10 Wohnungen mit etwa 4 Leuten, also 150 bis 200 (Wunsch des Nutzers).
# Hochhaeuser (12 und mehr Stockwerke) haben 240 bis 480 (Wunsch des Nutzers 31.12.2026). Nur das Klima-Viertel ist ein ganzes Quartier. Jede Ausbaustufe 10 % mehr (WOHN_STUFE).
const WOHNPLAETZE := {"punkthochhaus": 240, "terrassenhaus": 400, "ziegelhochhaus": 280, "solarhochhaus": 300, "passivhochhaus": 320, "zwillingsturm": 480, "dachgartenblock": 100, "einfamilienhaus": 5, "gartenblock": 120, "niedrigblock": 150, "passivblock": 160, "klimablock": 180, "reihenhaus": 60, "solarhaus": 40, "holzsiedlung": 100, "sonnenhaus": 150, "solarsiedlung": 120, "plusenergiehaus": 60, "holzhochhaus": 180, "klimahaus": 160, "modulhaus": 150, "druckhaus": 80, "waldturm": 200, "klimaviertel": 500}
const WOHN_STUFE := 0.1

func _plaetze_in(o: Dictionary) -> float:
	return float(WOHNPLAETZE[o["type"]]) * (1.0 + WOHN_STUFE * maxf(0.0, float(o["level"]) - 1.0))
# Arbeitsplaetze in Firmen und Fabriken nach Groesse des Grundstuecks (Kacheln je Seite)
const ARBEIT_NACH_GROESSE := {2: 40, 3: 110, 4: 200, 5: 320, 6: 450}
const ARBEIT_GROSS := {"radladen": 25, "autohaus": 60, "technikwerk": 45, "verkaufsladen": 30, "handelsfirma": 40, "lagerhalle": 15, "montagewerk": 45, "montage_klein": 15, "lager_gross": 25, "zentrallager": 10, "forschungshalle": 0, "maxlabor": 25, "vergnuegungspark": 250, "tierpark": 120, "erlebnisbad": 160, "gruencenter": 260, "dachparkcenter": 320, "nullmuell": 180, "naturkaufhaus": 90, "markthalle": 60}
const ERWERB_ANTEIL := 0.45   # so viele Einwohner koennen arbeiten (Kinder, Rentner, Studenten ausgenommen)

func _arbeitsplaetze(o: Dictionary) -> int:
	var oid: String = String(o["id"])
	if String(o["type"]) in PRIVAT:
		return 0
	if String(o["type"]) == "forschungshalle":
		return mitarbeiter
	if ARBEIT_ID.has(oid):
		return int(ARBEIT_ID[oid])
	var t: String = String(o["type"])
	if WOHNPLAETZE.has(t):
		return 0   # hier wird gewohnt, nicht gearbeitet
	if ARBEIT_GROSS.has(t):
		return int(ARBEIT_GROSS[t])
	if NEW_BUILDINGS.has(t) and BauKatalogScript.art(t) == "arbeit":   # Firmen und Fabriken: nach Flaeche
		return int(ARBEIT_NACH_GROESSE.get(_bau_g(t), 40))
	if ARBEIT_TYP.has(t):
		return int(ARBEIT_TYP[t])
	if NEW_BUILDINGS.has(t):
		return maxi(5, int(round(float(NEW_BUILDINGS[t][1]) / 600.0)))
	return 0

func _arbeit_summe() -> int:
	var n := 0
	for o in objs:
		n += _arbeitsplaetze(o)
	return n

func _bewohner(oid: String) -> int:
	return int(round(population * float(BEWOHNER_ANTEIL.get(oid, 0.0)) / 100.0))
const YEAR_SECONDS := 2880.0   # 1 Spieljahr = 48 Minuten bei vollem Tempo (23.12.2026: 4-mal langsamer, Wunsch des Nutzers)
const END_YEAR := 2040
const START_POP := 5000.0
# Produkte: Id -> [Name, Verkaufspreis pro Stueck, Forschungskosten]
var PRODUCTS := {
	"stahl": ["Stahl", 60.0, 0.0],
	"taschenlampe": ["Solar-Taschenlampen", 40.0, 300.0],
	"dynamo": ["Fahrrad-Dynamos", 70.0, 600.0],
	"wasserspar": ["Wasserspar-Perlatoren", 25.0, 400.0],
	"kompostbox": ["Komposter-Boxen", 35.0, 400.0],
	"recyclingpapier": ["Recyclingpapier-Sets", 30.0, 500.0],
	"miniwind": ["Mini-Windräder", 120.0, 900.0],
	"fahrradanhaenger": ["Fahrrad-Anhänger", 55.0, 600.0],
	"waermetauscher": ["Wärmetauscher", 190.0, 4000.0],
	"windpumpe": ["Windpumpen", 90.0, 1000.0],
	"katalysator": ["Katalysatoren", 200.0, 4000.0],
	"windrad": ["Kleinwindräder", 220.0, 5000.0],
	"solarwasser": ["Solar-Warmwasserspeicher", 200.0, 4500.0],
	"solarkocher": ["Solarkocher", 130.0, 1000.0],
	"rauchfilter": ["Rauchgasfilter-Module", 220.0, 4500.0],
	"russfilter": ["Zyklonfilter", 2000.0, 100.0],
	"staubfang": ["Gewebefilter", 3000.0, 100.0],
	"ofenfilter": ["Elektrofilter", 4500.0, 100.0],
	"kraftfilter": ["Nasswäscher", 6000.0, 100.0],
	"denox": ["Stickoxid-Katalysator", 9000.0, 4000.0],
	"co2waesche": ["CO2-Wäscher", 90000.0, 60000.0],
	"abwasserfilter": ["Abwasser-Filter", 210.0, 5000.0],
	"solarrechner": ["Solar-Taschenrechner", 70.0, 900.0],
	"solarkollektor": ["Solarkollektoren", 180.0, 3500.0],
	"fermenter": ["Biogas-Fermenter", 250.0, 6000.0],
	"daemmplatte": ["Wärmedämm-Platten", 200.0, 5000.0],
	"fckwfrei": ["FCKW-freie Kühlschränke", 270.0, 7000.0],
	"solarmodul": ["Solarmodule", 250.0, 3000.0],
	"waermerueck": ["Wärmerückgewinnungs-Geräte", 260.0, 5000.0],
	"plastikrecycler": ["Kunststoff-Recycler", 280.0, 6000.0],
	"sparlampe": ["Sparlampen-Straßenlicht", 400.0, 800.0],
	"biodieselmotor": ["Biodiesel-Motoren", 330.0, 8000.0],
	"brennwert": ["Brennwertkessel", 300.0, 6500.0],
	"dreifachglas": ["Dreifach-Verglasung", 350.0, 9000.0],
	"ebike": ["Elektro-Lieferwagen", 500.0, 1500.0],
	"pelletpresse": ["Pelletpressen", 340.0, 8500.0],
	"mehrwegbecher": ["Mehrweg-Spülanlagen", 450.0, 800.0],
	"akku": ["Akkus", 300.0, 9000.0],
	"wechselrichter": ["PV-Wechselrichter", 400.0, 10000.0],
	"gearless": ["Getriebelose Windturbinen", 400.0, 12000.0],
	"partikelfilter": ["Partikelfilter", 350.0, 8000.0],
	"niedrigenergiehaus": ["Niedrigenergiehaus-Bausätze", 420.0, 11000.0],
	"hybridauto": ["Hybrid-Autos", 450.0, 12000.0],
	"aplusfridge": ["A+-Kühlschränke", 380.0, 9500.0],
	"hybridbus": ["Hybrid-Busse", 550.0, 13000.0],
	"rotorblatt": ["GFK-Rotorblätter", 450.0, 12000.0],
	"dreiliter": ["Drei-Liter-Autos", 500.0, 14000.0],
	"waermepumpe": ["Wärmepumpen", 900.0, 20000.0],
	"pelletkessel": ["Pelletkessel", 500.0, 12000.0],
	"fairlampe": ["Solar-Lampen fürs Dorf", 80.0, 1000.0],
	"vakuumroehre": ["Vakuumröhren-Kollektoren", 600.0, 14000.0],
	"led": ["LED-Leuchten", 90.0, 1200.0],
	"biogasmodul": ["Biogas-Kraftmodule", 650.0, 15000.0],
	"energierouter": ["Energiespar-Router", 120.0, 1500.0],
	"duennschicht": ["Dünnschicht-Module", 600.0, 20000.0],
	"fussbodenheizung": ["Niedertemperatur-Heizungen", 550.0, 13000.0],
	"turbine5": ["5-MW-Windturbinen", 900.0, 25000.0],
	"eauto": ["E-Autos", 500.0, 15000.0],
	"windfern": ["Windrad-Fernüberwachung", 700.0, 18000.0],
	"steckdose": ["Stromspar-Steckdosen", 70.0, 900.0],
	"co2app": ["CO2-Rechner-Apps", 80.0, 1000.0],
	"hanfdaemm": ["Hanf-Dämmstoff", 500.0, 12000.0],
	"solarlader": ["Solar-Ladegeräte", 100.0, 1500.0],
	"liion": ["Lithium-Ionen-Akkus", 800.0, 28000.0],
	"solartasche": ["Solar-Handy-Taschen", 140.0, 1800.0],
	"aerogel": ["Aerogel-Dämmstoff", 700.0, 22000.0],
	"pluginhybrid": ["Plug-in-Hybrid-Autos", 900.0, 26000.0],
	"smartmeter": ["Smart-Meter", 400.0, 25000.0],
	"betonspeicher": ["Beton-Wärmespeicher", 900.0, 30000.0],
	"heimspeicher": ["Heimspeicher", 950.0, 28000.0],
	"thermostat": ["Smart-Thermostate", 160.0, 2000.0],
	"batteriezelle": ["Batteriezellen", 600.0, 30000.0],
	"kwk": ["Mikro-KWK-Geräte", 1000.0, 30000.0],
	"wallbox": ["Wallboxen", 180.0, 2200.0],
	"etaxi": ["Elektro-Taxis", 1300.0, 38000.0],
	"eroller": ["E-Roller", 150.0, 2500.0],
	"dachwindrad": ["Dach-Windräder", 200.0, 2500.0],
	"schnelllader": ["Schnellladesäulen", 1100.0, 35000.0],
	"solarradweg": ["Solar-Radwegplatten", 1600.0, 45000.0],
	"ebus": ["Elektro-Busse", 1500.0, 40000.0],
	"plusenergie": ["Plusenergiehaus-Pakete", 1700.0, 50000.0],
	"alurad": ["Leichtes Alu-Fahrrad", 110.0, 900.0],
	"nabendynamo": ["Nabendynamo mit LED-Licht", 45.0, 700.0],
	"pedelec": ["E-Bike", 190.0, 2500.0],
	"lastenrad": ["Elektro-Lastenräder", 160.0, 2000.0],
	"thermobox": ["Mehrweg-Warmhalteboxen", 90.0, 1600.0],
	"kurierrad": ["Kurier-E-Bikes", 850.0, 20000.0],
	"paketrad": ["E-Paketräder", 1300.0, 35000.0],
	"power2gas": ["Power-to-Gas-Module", 1500.0, 50000.0],
	"smarthome": ["Smart-Home-Zentralen", 200.0, 2500.0],
	"sortierkamera": ["KI-Sortierkameras", 1800.0, 55000.0],
	"turbine8": ["8-MW-Windturbinen", 2000.0, 60000.0],
	"lithiumrecycling": ["Lithium-Recycling-Anlagen", 2200.0, 65000.0],
	"brennstoffzelle": ["Brennstoffzellen", 3000.0, 60000.0],
	"elektrolyseur": ["Elektrolyseur-Module", 3200.0, 80000.0],
	"schwimmpv": ["Schwimm-PV-Plattformen", 2700.0, 65000.0],
	"h2tank": ["Wasserstofftanks", 3500.0, 70000.0],
	"altbauwp": ["Altbau-Wärmepumpen", 2800.0, 70000.0],
	"solarziegel": ["Solar-Dachziegel", 2900.0, 75000.0],
	"wasserstoffzug": ["Wasserstoff-Züge", 3700.0, 95000.0],
	"balkonkraft": ["Balkonkraftwerke", 250.0, 3000.0],
	"festkoerper": ["Festkörperakkus", 3800.0, 90000.0],
	"hanfbeton": ["Hanfbeton", 2500.0, 70000.0],
	"balkonspeicher": ["Balkon-Speicher", 300.0, 3500.0],
	"perowskit": ["Perowskit-Tandemzellen", 4500.0, 100000.0],
	"agritracker": ["Agri-PV-Tracker", 3000.0, 80000.0],
	"kinetz": ["KI-Netzsteuerungen", 4000.0, 80000.0],
	"plastikenzym": ["Plastik-Enzyme", 4800.0, 115000.0],
	"recyclingroboter": ["Recycling-Roboter", 5000.0, 110000.0],
	"saugroboter": ["Saugroboter", 2600.0, 60000.0],
	"maehroboter": ["Mähroboter", 2900.0, 65000.0],
	"beetroboter": ["Beet-Roboter", 4200.0, 90000.0],
	"efuel": ["E-Fuel-Anlagen", 5500.0, 120000.0],
	"gruenzement": ["Grüner Zement", 5600.0, 125000.0],
	"eflug": ["Elektroflug-Antriebe", 6000.0, 120000.0],
	"autobus": ["Autonome Elektro-Busse", 6300.0, 140000.0],
	"co2modul": ["CO2-Filtermodule", 5000.0, 100000.0],
	"raumluft": ["Raumluft-CO2-Filter", 6200.0, 130000.0],
	"algenkraft": ["Algen-Biokraftstoff", 6000.0, 130000.0],
	"solarroboter": ["Solar-Pflegeroboter", 6800.0, 140000.0],
	"algenduenger": ["Algen-Dünger", 450.0, 6000.0],
	"haushelfer": ["Haushaltshelfer-Roboter", 6400.0, 135000.0],
	"naturpool": ["Naturpools", 360.0, 9000.0],
	"poolroboter": ["Poolroboter", 420.0, 10500.0],
	"nanosolar": ["Nano-Solarfolien", 6500.0, 130000.0],
	"bioplastik": ["Bioplastik-Module", 6500.0, 110000.0],
	"wasserrecycler": ["Haus-Wasserrecycler", 400.0, 5000.0],
	"quanten": ["Quanten-Netzoptimierer", 7500.0, 150000.0],
	"fusionsmagnet": ["Fusions-Magnete", 8800.0, 180000.0],
	"fusionproto": ["Fusions-Prototypen", 10000.0, 200000.0],
	"wetterki": ["Wetter-KI", 7600.0, 160000.0],
	"salzbatterie": ["Salzbatterie-Großspeicher", 8000.0, 160000.0],
	"photosynthese": ["Künstliche Photosynthese-Blätter", 8200.0, 170000.0],
	"supraleiter": ["Supraleiter-Kabel", 7000.0, 150000.0],
	"meeresplastik": ["Meeresplastik-Sammler", 7200.0, 150000.0],
	"heilbeton": ["Selbstheilender Beton", 7000.0, 140000.0],
	"plasmaverwerter": ["Plasma-Müllverwerter", 9000.0, 190000.0],
	"raumsolarantenne": ["Weltraum-Solar-Antennen", 9500.0, 200000.0],
	"fassadenmodul": ["Klima-Fassadenmodule", 8500.0, 175000.0],
}
const SMALL_ORDER := ["taschenlampe", "dynamo", "wasserspar", "kompostbox", "recyclingpapier", "miniwind", "fahrradanhaenger", "windpumpe", "solarkocher", "solarrechner", "sparlampe", "ebike", "mehrwegbecher", "fairlampe", "led", "energierouter", "steckdose", "co2app", "solarlader", "solartasche", "thermostat", "wallbox", "eroller", "dachwindrad", "lastenrad", "smarthome", "balkonkraft", "balkonspeicher", "algenduenger", "wasserrecycler"]
const SMALL_PER_YEAR := 10.0
var PRODUCT_ORDER := ["stahl", "waermetauscher", "katalysator", "windrad", "solarwasser", "rauchfilter", "abwasserfilter", "solarkollektor", "fermenter", "daemmplatte", "fckwfrei", "alurad", "solarmodul", "nabendynamo", "pedelec", "thermobox", "kurierrad", "paketrad", "waermerueck", "plastikrecycler", "biodieselmotor", "brennwert", "dreifachglas", "naturpool", "pelletpresse", "akku", "wechselrichter", "gearless", "partikelfilter", "niedrigenergiehaus", "hybridauto", "aplusfridge", "hybridbus", "rotorblatt", "poolroboter", "dreiliter", "waermepumpe", "pelletkessel", "vakuumroehre", "biogasmodul", "duennschicht", "fussbodenheizung", "turbine5", "eauto", "windfern", "hanfdaemm", "liion", "aerogel", "pluginhybrid", "smartmeter", "betonspeicher", "heimspeicher", "batteriezelle", "kwk", "etaxi", "schnelllader", "solarradweg", "ebus", "plusenergie", "power2gas", "sortierkamera", "turbine8", "lithiumrecycling", "brennstoffzelle", "saugroboter", "elektrolyseur", "maehroboter", "schwimmpv", "h2tank", "altbauwp", "solarziegel", "wasserstoffzug", "festkoerper", "hanfbeton", "perowskit", "agritracker", "kinetz", "beetroboter", "plastikenzym", "recyclingroboter", "efuel", "gruenzement", "eflug", "autobus", "co2modul", "haushelfer", "raumluft", "algenkraft", "solarroboter", "nanosolar", "bioplastik", "quanten", "fusionsmagnet", "fusionproto", "wetterki", "salzbatterie", "photosynthese", "supraleiter", "meeresplastik", "heilbeton", "plasmaverwerter", "raumsolarantenne", "fassadenmodul"]
const MAX_STOCK := 200.0
const TEUER_AB := 100.0   # von teurer Ware wird weniger gebaut

# Teure Dinge brauchen laenger: je hoeher der Preis, desto weniger Stueck schafft man im Jahr
func _stueck(pid: String, n: float) -> float:
	var preis: float = float(PRODUCTS[pid][1])
	return maxf(1.0, floorf(n * sqrt(TEUER_AB / preis))) if preis > TEUER_AB else n

# Ab den 1990ern (Wunsch des Nutzers) bringt eine Erfindung nur noch Geld, wenn Max sie selbst
# produzieren laesst und verkauft: keine Lizenz, kein Werkstatt-Vertrag, kein Eigenbau nebenbei
func _nur_produktion(pid: String) -> bool:
	return int(PRODUCT_YEAR.get(pid, 1980)) >= CHEF_AB and not filt.FILTER.has(pid)

# Vor 1990 kann auch die Alte Fabrik eine Erfindung bauen: Max bekommt Provision oder verkauft die Rechte
# Wo verkauft Max eine fertige Erfindung? Die Schritte aus dem K.I.-Wissen (Wunsch des Nutzers 22.12.2026)
func _verkauf_rat(pid: String) -> String:
	if _ki == null or _ki.wissen == null:
		return ""
	var t: String = _ki.wissen._weiter("erf", pid)
	return t.substr(t.find("\n") + 1) if t.contains("\n") else t

func _fabrik_satz(pid: String) -> String:
	if _nur_produktion(pid) or filt.FILTER.has(pid) or pid == "stahl" or FABRIK_NO.has(pid) or sold.has(pid) or licenses.has(pid) or not _aktiv(pid):
		return ""
	return "Auch die Alte Fabrik kann sie bauen: Verhandle dort, dann bekommst du Geld für jedes verkaufte Stück."

func _eigenbau(pid: String) -> float:
	return 0.0 if _nur_produktion(pid) else _stueck(pid, SMALL_PER_YEAR)
const WAGE := 9600.0 # Max' Nebenjob in der Werkstatt pro Jahr (wird monatlich gezahlt: 800 EUR)
const LEBEN_MONAT := 700.0 # Miete, Essen und Kleinkram pro Monat
# Ab 1990 hat Max sein Studium geschafft und ist junger Unternehmer mit eigener Firma
const CHEF_AB := 1990
const CHEF_GEHALT := 1600.0     # jeden Monat, vorher der Nebenjob mit 800
const MAX_CHEF_TEX := "res://assets/max_unternehmer.png"

func _chef() -> bool:
	return _year() >= CHEF_AB

func _lohn_monat() -> float:
	return CHEF_GEHALT if _chef() else WAGE / 12.0

# Max wird mit jedem Jahrzehnt aelter und reifer: je Rolle ein Standbild und vier Laufbilder
# (assets/max_<rolle>.png und max_<rolle>_lauf_1..4.png). Fehlt ein Bild, gilt das der Rolle davor.
const MAX_ROLLEN := [
	[1980, "student", "Student"], [1990, "erfinder", "Erfinder"], [2000, "unternehmer", "Unternehmer"],
	[2010, "direktor", "Direktor"], [2020, "buergermeister", "Bürgermeister"], [2030, "tycoon", "Tycoon"]]
const MAX_DATEI := {
	"student": ["res://assets/max.png", "res://assets/max_lauf_%d.png"],
	"erfinder": ["res://assets/max_erfinder.png", "res://assets/max_erfinder_lauf_%d.png"],
	"unternehmer": ["res://assets/max_unternehmer.png", "res://assets/max_unternehmer_lauf_%d.png"],
	"direktor": ["res://assets/max_direktor.png", "res://assets/max_direktor_lauf_%d.png"],
	"buergermeister": ["res://assets/max_buergermeister.png", "res://assets/max_buergermeister_lauf_%d.png"],
	"tycoon": ["res://assets/max_tycoon.png", "res://assets/max_tycoon_lauf_%d.png"]}

func _max_rolle_nr() -> int:
	var nr: int = 0
	for i in MAX_ROLLEN.size():
		if _year() >= int(MAX_ROLLEN[i][0]):
			nr = i
	return nr

func _max_rolle_name() -> String:
	return String(MAX_ROLLEN[_max_rolle_nr()][2])

# Die Rolle, deren Bild gerade gilt: die aktuelle, sonst die davor (ab 1990 zuletzt der Unternehmer, sonst der Student)
func _max_genutzt() -> String:
	var nr: int = _max_rolle_nr()
	for i in range(nr, -1, -1):
		var id: String = String(MAX_ROLLEN[i][1])
		if ResourceLoader.exists(String(MAX_DATEI[id][0])):
			return id
		if i == 1 and ResourceLoader.exists(String(MAX_DATEI["unternehmer"][0])):
			return "unternehmer"
	return "student"

func _max_bild() -> String:
	return String(MAX_DATEI[_max_genutzt()][0])

func _max_lauf_muster() -> String:
	return String(MAX_DATEI[_max_genutzt()][1])

const MIETE_MONAT := 150.0 # davon Miete fuer die Studentenbude, sie gehoert der Stadt
const TAGE_MONAT := 30.4
var _monat_tage: float = 0.0
# Einnahmen im Jahr je Gebaeude, gebucht wird jeden Monat ein Zwoelftel. Ein Neubau hat sich nach etwa 4 bis 8 Jahren bezahlt gemacht.
const INCOME := {"radladen": 2400.0, "autohaus": 9000.0, "punkthochhaus": 4680.0, "terrassenhaus": 8100.0, "ziegelhochhaus": 7380.0, "solarhochhaus": 9450.0, "passivhochhaus": 10800.0, "zwillingsturm": 16200.0, "sendeturm": 7200.0, "badeanstalt": 2600.0, "weingarten": 780.0, "hopfenfeld": 720.0, "weingut": 3600.0, "brauerei": 4500.0, "musikcafe": 1700.0, "tanzlokal": 3200.0, "oekoclub": 5200.0, "almhuette": 1200.0, "almstall": 1100.0, "almjause": 2000.0, "almsolar": 2000.0, "apotheke": 2000.0, "altschule": 2750.0, "feuerwehr": 4000.0, "rettung": 2500.0, "krankenhaus": 7500.0, "arzt": 2000.0, "polizei": 3250.0, "kindergarten": 2250.0, "schule": 3750.0, "bankhaus": 4500.0, "supermarkt": 3500.0, "anlegestelle": 3600.0, "getreidefeld": 540.0, "kartoffelacker": 420.0, "kleefeld": 240.0, "bluehwiese": 0.0, "sonnenblumen": 660.0, "heckenacker": 480.0, "sender": 720.0, "fischzucht": 1080.0, "dachgartenblock": 3960.0, "radwerkstatt": 600.0, "schrebergarten": 360.0, "baeckerei": 960.0, "milchhof": 1300.0, "flohmarkt": 700.0, "zisterne": 450.0, "busbahnhof": 1800.0, "froschteich": 0.0, "luftmess": 600.0, "energieberatung": 840.0, "einfamilienhaus": 300.0, "saegewerk": 3000.0, "maxhaus": 0.0, "maxvilla": 0.0, "gartenblock": 4500.0, "niedrigblock": 4200.0, "passivblock": 5400.0, "klimablock": 6600.0, "maxlabor": 0.0, "handelsfirma": 0.0, "verkaufsladen": 0.0, "technikwerk": 0.0, "recycling": 1980.0, "altglas": 1200.0, "kompost": 1200.0, "abgaspruef": 1620.0, "entschwefelung": 1620.0, "staubfilter": 1620.0, "klaeranlage": 2400.0, "fernwaerme": 2820.0, "parkride": 3180.0, "radweg": 1200.0, "solarthermie": 1620.0, "kleinwasser": 3600.0, "flusskraft": 12000.0, "forschungshalle": 0.0, "lagerhalle": 0.0, "montagewerk": 0.0, "montage_klein": 0.0, "lager_gross": 0.0, "zentrallager": 0.0, "bhkw": 2400.0, "muelltrennung": 2400.0, "mhkw": 5580.0, "gruendach": 1980.0, "wind": 1620.0, "altlasten": 4800.0, "daemmung": 2820.0, "biomasse": 3600.0, "sbahn": 6000.0, "auwald": 2820.0, "gaskombi": 7980.0, "solardach": 3600.0, "biogas": 3180.0, "pellet": 2400.0, "erdwaerme": 5580.0, "offshore": 4800.0, "passivhaus": 3600.0, "emissionsamt": 1980.0, "biodiesel": 1980.0, "solarthermiegross": 4020.0, "niedrigschule": 3600.0, "solar": 4800.0, "carsharing": 1620.0, "urbangarden": 1620.0, "buergersolar": 3180.0, "smartgrid": 7200.0, "pumpspeicher": 10020.0, "waermepumpe": 4020.0, "bikesharing": 1980.0, "ledstrasse": 2400.0, "klimazentrale": 2820.0, "speicher": 6000.0, "biomethan": 5580.0, "fassadengruen": 2820.0, "ladepark": 4800.0, "repowering": 6420.0, "wasserstoff": 8160.0, "h2tankstelle": 3240.0, "grosswp": 9480.0, "stadtwald": 5400.0, "tinyforest": 1320.0, "waermespeicher": 8160.0, "agripv": 6840.0, "batterierecycling": 12240.0, "carport": 4080.0, "kreislauf": 10920.0, "h2stahl": 21720.0, "moor": 4920.0, "co2filter": 4440.0, "algen": 5160.0, "geothermie": 5880.0, "co2speicher": 6480.0, "vertfarm": 4440.0, "supratrasse": 8760.0, "fusion": 14640.0, "entsalzung": 5880.0, "oepnv": 6480.0, "smartcity": 7320.0, "raumsolar": 18360.0, "energieinsel": 8160.0, "bioladen": 1680.0, "markthalle": 3360.0, "reihenhaus": 2880.0, "fahrradfabrik": 4020.0, "solarhaus": 1920.0, "holzsiedlung": 4800.0, "naturkaufhaus": 5280.0, "sonnenhaus": 5760.0, "solarfabrik": 7980.0, "windpark": 6000.0, "gewerbepark": 8640.0, "windradfabrik": 9120.0, "solarsiedlung": 6240.0, "gruencenter": 10080.0, "reparaturhaus": 2640.0, "solarturm": 8400.0, "kunststoffwerk": 6780.0, "plusenergiehaus": 2880.0, "unverpackt": 3120.0, "eautowerk": 13440.0, "holzhochhaus": 7680.0, "klimapark": 12000.0, "dachparkcenter": 12960.0, "batteriefabrik": 13980.0, "klimahaus": 9600.0, "riesenwindrad": 8820.0, "wpfabrik": 10560.0, "modulhaus": 8160.0, "nullmuell": 11520.0, "gruenlogistik": 13920.0, "hybridkraftwerk": 13620.0, "druckhaus": 4320.0, "waldturm": 14880.0, "co2fabrik": 6000.0, "marktgarten": 8400.0, "hoehenwind": 6420.0, "klimaviertel": 20400.0, "gaertnerei": 1560.0, "biohof": 3120.0, "bauernhof": 2400.0, "trinkwasser": 4020.0, "obsthof": 3600.0, "forschungszentrum": 4800.0, "gewaechshaus": 6780.0, "aquaponik": 7980.0, "wuerstelbude": 720.0, "gasthaus": 2160.0, "spielplatz": 0.0, "kino": 3180.0, "freibad": 2820.0, "sportplatz": 1200.0, "restaurant": 3600.0, "theater": 3180.0, "stadtpark": 1200.0, "bibliothek": 780.0, "vergnuegungspark": 12000.0, "eiscafe": 1920.0, "tierpark": 5220.0, "museum": 3600.0, "kletterhalle": 4020.0, "konzertbuehne": 4800.0, "dachrestaurant": 6420.0, "erlebnisbad": 4380.0}
# Alte und umgebaute Werke: Anteil vom Kaufpreis im Jahr, dazu kommt der Verkauf ihrer Ware (_ware)
const WERK_ERTRAG := {"industrie": 0.08, "umgebaut": 0.12}
const InteriorScript = preload("res://scripts/Interior.gd")
const GeldFehltScript = preload("res://scripts/GeldFehlt.gd")
const RautenKnopfScript = preload("res://scripts/RautenKnopf.gd")

const TYPE_NAMES := {
	"weingarten": "Weingarten",
	"hopfenfeld": "Hopfenfeld",
	"weingut": "Weingut",
	"brauerei": "Brauerei",
	"musikcafe": "Musikcafé",
	"badeanstalt": "Badeanstalt",
	"tanzlokal": "Tanzlokal",
	"oekoclub": "Öko-Tanzclub",
	"industrie": "Industrieanlage",
	"wohn": "Wohnhaeuser",
	"denkmal": "Denkmal / Rathaus",
	"laden": "Werkzeug-Laden",
	"greissler": "Greißler",
	"leer": "Freie Fläche",
	"baustelle": "Baustelle",
	"abriss": "Abriss",
	"umgebaut": "Umgebaut (sauber)",
	"recycling": "Recyclinghof",
	"minirecycling": "Mini-Recycling-Station",
	"altglas": "Altglas-Sammelstelle",
	"kompost": "Kompostieranlage",
	"abgaspruef": "Abgas-Prüfstelle",
	"entschwefelung": "Rauchgas-Entschwefelung",
	"staubfilter": "Staubfilter-Anlage",
	"klaeranlage": "Kläranlage",
	"fernwaerme": "Fernwärmenetz",
	"parkride": "Park-and-Ride-Bahnhof",
	"radweg": "Fahrradweg-Netz",
	"solarthermie": "Solarthermie-Feld",
	"kleinwasser": "Kleinwasserkraftwerk",
	"flusskraft": "Flusskraftwerk",
	"bhkw": "Blockheizkraftwerk",
	"muelltrennung": "Große Recyclinganlage",
	"mhkw": "Müllheizkraftwerk",
	"gruendach": "Gründach-Siedlung",
	"wind": "Windrad",
	"forschungshalle": "Max' Forschungshalle",
	"maxlabor": "Max' eigenes Labor",
	"maxhaus": "Max' grünes Haus",
	"maxvilla": "Max' Zukunftshaus",
	"dachgartenblock": "Wohnblock mit Dachgarten",
	"gartenblock": "Garten-Wohnblock",
	"niedrigblock": "Niedrigenergie-Wohnblock",
	"passivblock": "Passivhaus-Wohnblock",
	"klimablock": "Klima-Wohnblock",
	"punkthochhaus": "Punkt-Hochhaus",
	"terrassenhaus": "Terrassen-Hochhaus",
	"ziegelhochhaus": "Ziegel-Hochhaus",
	"solarhochhaus": "Solar-Hochhaus",
	"passivhochhaus": "Passiv-Hochhaus",
	"zwillingsturm": "Zwillingstürme mit Garten-Brücke",
	"sendeturm": "Aussichts- und Sendeturm",
	"lagerhalle": "Lagerhalle klein",
	"lager_gross": "Lagerhalle groß",
	"zentrallager": "Zentrallager",
	"montage_klein": "Montagehalle klein",
	"montagewerk": "Montagehalle groß",
	"technikwerk": "Technikwerk",
	"handelsfirma": "Import-Export-Firma",
	"verkaufsladen": "Verkaufsladen",
	"radladen": "Fahrrad-Geschäft",
	"autohaus": "Autohaus",
	"altlasten": "Altlasten-Sanierung",
	"daemmung": "Altbau-Dämmung",
	"biomasse": "Biomasse-Heizwerk",
	"sbahn": "Moderner Bahnhof",
	"auwald": "Auwald-Renaturierung",
	"gaskombi": "Gas-Kombikraftwerk",
	"solardach": "Solardach-Programm",
	"biogas": "Biogasanlage",
	"pellet": "Pelletheizwerk",
	"erdwaerme": "Erdwärme-Heizwerk",
	"offshore": "Offshore-Windpark",
	"passivhaus": "Passivhaus-Siedlung",
	"emissionsamt": "Emissionshandel-Büro",
	"biodiesel": "Biodiesel-Tankstelle",
	"solarthermiegross": "Solarthermie-Großanlage",
	"niedrigschule": "Niedrigenergie-Schule",
	"solar": "Solarpark",
	"carsharing": "Car-Sharing-Zentrale",
	"urbangarden": "Stadtgarten-Netz",
	"buergersolar": "Bürger-Solardächer",
	"smartgrid": "Smart-Grid-Quartier",
	"pumpspeicher": "Pumpspeicher-Kraftwerk",
	"waermepumpe": "Wärmepumpen-Siedlung",
	"bikesharing": "Bike-Sharing-Netz",
	"ledstrasse": "LED-Straßenbeleuchtung",
	"klimazentrale": "Klimaschutz-Zentrale",
	"speicher": "Batteriespeicher",
	"biomethan": "Biomethan-Anlage",
	"fassadengruen": "Fassadenbegrünung",
	"ladepark": "E-Ladepark",
	"repowering": "Windpark-Repowering",
	"wasserstoff": "Wasserstoff-Anlage",
	"h2tankstelle": "H2-Tankstelle",
	"grosswp": "Großwärmepumpe-Fernwärme",
	"stadtwald": "Stadtwald",
	"tinyforest": "Mini-Wald-Netz",
	"waermespeicher": "Wärmespeicher-Großanlage",
	"agripv": "Agri-PV-Feld",
	"batterierecycling": "Batterie-Recycling-Werk",
	"carport": "Solar-Carport-Park",
	"kreislauf": "Kreislauf-Fabrik",
	"h2stahl": "Wasserstoff-Stahlwerk",
	"moor": "Moor-Renaturierung",
	"co2filter": "CO2-Filteranlage",
	"algen": "Algen-Bioreaktor-Fassade",
	"geothermie": "Geothermie-Kraftwerk",
	"co2speicher": "CO2-Untergrundspeicher",
	"vertfarm": "Vertikal-Farm-Hochhaus",
	"supratrasse": "Supraleiter-Stromtrasse",
	"fusion": "Fusionskraftwerk",
	"entsalzung": "Solar-Meerwasser-Entsalzung",
	"oepnv": "Autonomes ÖPNV-Zentrum",
	"smartcity": "Smart-City-Zentrale",
	"raumsolar": "Weltraum-Solar-Empfang",
	"energieinsel": "Bürger-Energie-Insel",
	"bioladen": "Bioladen",
	"markthalle": "Bauernmarkt-Halle",
	"reihenhaus": "Energiespar-Reihenhäuser",
	"einfamilienhaus": "Einfamilienhaus",
	"fahrradfabrik": "Fahrradfabrik",
	"saegewerk": "Sägewerk mit Holzplatz",
	"feuerwehr": "Feuerwehr",
	"rettung": "Rettung",
	"krankenhaus": "Krankenhaus",
	"arzt": "Arztpraxis",
	"apotheke": "Alte Apotheke",
	"polizei": "Polizei",
	"altschule": "Alte Schule",
	"kindergarten": "Kindergarten",
	"schule": "Schule",
	"bankhaus": "Stadtbank",
	"supermarkt": "Supermarkt",
	"solarhaus": "Erste Solarhäuser",
	"holzsiedlung": "Holzhaus-Siedlung",
	"naturkaufhaus": "Natur-Kaufhaus",
	"sonnenhaus": "Sonnen-Wohnhaus",
	"solarfabrik": "Solarmodul-Fabrik",
	"windpark": "Windpark",
	"gewerbepark": "Grüner Gewerbepark",
	"windradfabrik": "Windrad-Fabrik",
	"solarsiedlung": "Solarsiedlung",
	"gruencenter": "Grünes Einkaufszentrum",
	"reparaturhaus": "Reparatur- und Second-Hand-Haus",
	"solarturm": "Solarturm-Kraftwerk",
	"kunststoffwerk": "Kunststoff-Recycling-Fabrik",
	"plusenergiehaus": "Plusenergie-Häuser",
	"unverpackt": "Unverpackt-Laden",
	"eautowerk": "Hybrid-Werk",
	"holzhochhaus": "Holz-Hochhaus",
	"klimapark": "Klima-Gewerbepark",
	"dachparkcenter": "Shopping-Center mit Dachpark",
	"batteriefabrik": "Batteriefabrik",
	"klimahaus": "Mehrgenerationen-Klimahaus",
	"riesenwindrad": "Riesen-Windrad",
	"wpfabrik": "Wärmepumpen-Fabrik",
	"modulhaus": "Holz-Modulhäuser",
	"nullmuell": "Null-Müll-Kaufhaus",
	"gruenlogistik": "Grünes Logistikzentrum",
	"hybridkraftwerk": "Wind-Sonne-Speicher-Kraftwerk",
	"druckhaus": "Häuser aus dem 3D-Drucker",
	"waldturm": "Vertikaler Wald",
	"co2fabrik": "CO2-Baustoff-Fabrik",
	"marktgarten": "Shopping-Garten",
	"hoehenwind": "Höhenwind-Kraftwerk",
	"klimaviertel": "Klimaneutrales Stadtviertel",
	"wuerstelbude": "Würstelbude",
	"radwerkstatt": "Fahrrad-Werkstatt",
	"schrebergarten": "Schrebergärten",
	"baeckerei": "Dorfbäckerei",
	"milchhof": "Milchhof mit Pfandflaschen",
	"flohmarkt": "Flohmarkt",
	"zisterne": "Regenwasser-Speicher",
	"busbahnhof": "Busbahnhof",
	"getreidefeld": "Getreidefeld",
	"kartoffelacker": "Kartoffelacker",
	"kleefeld": "Kleefeld",
	"bluehwiese": "Blühwiese",
	"sonnenblumen": "Sonnenblumenfeld",
	"heckenacker": "Acker mit Hecke",
	"almhuette": "Almhütte",
	"almstall": "Almstall mit Kühen",
	"almjause": "Jausenstation",
	"almsolar": "Solarhütte",
	"sender": "Wetter- und Warnsender",
	"anlegestelle": "Anlegestelle",
	"froschteich": "Froschteich",
	"fischzucht": "Fischzucht",
	"luftmess": "Luftmessstation",
	"energieberatung": "Energieberatung",
	"gasthaus": "Gasthaus",
	"spielplatz": "Spielplatz",
	"kino": "Kino",
	"freibad": "Freibad",
	"sportplatz": "Sportplatz",
	"restaurant": "Bio-Restaurant",
	"theater": "Theater",
	"stadtpark": "Stadtpark mit Café",
	"bibliothek": "Stadtbibliothek",
	"vergnuegungspark": "Vergnügungspark",
	"eiscafe": "Eiscafé",
	"tierpark": "Tierpark",
	"museum": "Mitmach-Museum",
	"kletterhalle": "Kletterhalle",
	"konzertbuehne": "Konzertbühne im Park",
	"dachrestaurant": "Dachgarten-Restaurant",
	"erlebnisbad": "Solar-Erlebnisbad",
	"gaertnerei": "Gärtnerei",
	"biohof": "Bio-Bauernhof",
	"bauernhof": "Bauernhof",
	"trinkwasser": "Trinkwasserwerk",
	"obsthof": "Obsthof mit Imkerei",
	"forschungszentrum": "Forschungszentrum",
	"gewaechshaus": "Solar-Gewächshäuser",
	"aquaponik": "Fisch-und-Gemüse-Farm",
}

# Ab welchem Jahr gibt es das? Pro Jahrzehnt zeigt die Kartenhand nur dessen Eintraege.
const BUILD_YEAR := {"radladen": 2000, "autohaus": 2000, "punkthochhaus": 1984, "terrassenhaus": 1988, "ziegelhochhaus": 1994, "solarhochhaus": 2004, "passivhochhaus": 2012, "zwillingsturm": 2022, "sendeturm": 2000, "badeanstalt": 1990, "weingarten": 1990, "hopfenfeld": 1990, "weingut": 1991, "brauerei": 1992, "musikcafe": 1991, "tanzlokal": 1993, "oekoclub": 2009, "almhuette": 1984, "almstall": 1987, "almjause": 1992, "almsolar": 2001, "apotheke": 9999, "altschule": 9999, "feuerwehr": 9999, "rettung": 9999, "krankenhaus": 9999, "arzt": 9999, "polizei": 9999, "kindergarten": 9999, "schule": 9999, "bankhaus": 9999, "supermarkt": 9999, "anlegestelle": 1990, "getreidefeld": 1980, "kartoffelacker": 1980, "kleefeld": 1981, "bluehwiese": 1983, "sonnenblumen": 1985, "heckenacker": 1986, "sender": 1983, "fischzucht": 1982, "dachgartenblock": 1980, "radwerkstatt": 1980, "schrebergarten": 1980, "baeckerei": 1980, "milchhof": 1981, "flohmarkt": 1981, "zisterne": 1981, "busbahnhof": 1982, "froschteich": 1989, "luftmess": 1988, "energieberatung": 1987, "minirecycling": 1980, "einfamilienhaus": 1980, "saegewerk": 9999, "maxhaus": 1990, "maxvilla": 2000, "gartenblock": 1995, "niedrigblock": 1990, "passivblock": 2000, "klimablock": 2010, "maxlabor": 9999, "handelsfirma": 1990, "verkaufsladen": 1990, "technikwerk": 1990, "recycling": 1981, "altglas": 1980, "kompost": 1982, "abgaspruef": 1984, "entschwefelung": 1990, "staubfilter": 1991, "klaeranlage": 1986, "fernwaerme": 1990, "parkride": 1991, "radweg": 1990, "solarthermie": 1988, "kleinwasser": 1990, "flusskraft": 1993, "bhkw": 1990, "muelltrennung": 1990, "mhkw": 1992, "gruendach": 1993, "wind": 1994, "forschungshalle": 1996, "lagerhalle": 1980, "montagewerk": 1980, "montage_klein": 1980, "lager_gross": 1980, "zentrallager": 2000, "altlasten": 1994, "daemmung": 1995, "biomasse": 1996, "sbahn": 1996, "auwald": 1997, "gaskombi": 2000, "solardach": 1999, "biogas": 2000, "pellet": 2001, "erdwaerme": 2002, "offshore": 2003, "passivhaus": 2005, "emissionsamt": 2005, "biodiesel": 2006, "solarthermiegross": 2006, "niedrigschule": 2007, "solar": 2008, "carsharing": 2009, "urbangarden": 2009, "buergersolar": 2010, "smartgrid": 2012, "pumpspeicher": 2013, "waermepumpe": 2013, "bikesharing": 2014, "ledstrasse": 2014, "klimazentrale": 2015, "speicher": 2016, "biomethan": 2016, "fassadengruen": 2017, "ladepark": 2018, "repowering": 2019, "wasserstoff": 2020, "h2tankstelle": 2020, "grosswp": 2021, "stadtwald": 2022, "tinyforest": 2023, "waermespeicher": 2023, "agripv": 2024, "batterierecycling": 2025, "carport": 2026, "kreislauf": 2027, "h2stahl": 2028, "moor": 2029, "co2filter": 2030, "algen": 2030, "geothermie": 2031, "co2speicher": 2032, "vertfarm": 2033, "supratrasse": 2033, "fusion": 2034, "entsalzung": 2035, "oepnv": 2036, "smartcity": 2037, "raumsolar": 2038, "energieinsel": 2039, "bioladen": 1981, "markthalle": 1985, "reihenhaus": 1984, "fahrradfabrik": 1990, "solarhaus": 1987, "holzsiedlung": 1992, "naturkaufhaus": 1994, "sonnenhaus": 1995, "solarfabrik": 2000, "windpark": 1997, "gewerbepark": 2001, "windradfabrik": 2001, "solarsiedlung": 2003, "gruencenter": 2004, "reparaturhaus": 2006, "solarturm": 2007, "kunststoffwerk": 2008, "plusenergiehaus": 2011, "unverpackt": 2014, "eautowerk": 2000, "holzhochhaus": 2015, "klimapark": 2016, "dachparkcenter": 2017, "batteriefabrik": 2019, "klimahaus": 2021, "riesenwindrad": 2022, "wpfabrik": 2023, "modulhaus": 2024, "nullmuell": 2025, "gruenlogistik": 2026, "hybridkraftwerk": 2028, "druckhaus": 2030, "waldturm": 2031, "co2fabrik": 2032, "marktgarten": 2033, "hoehenwind": 2034, "klimaviertel": 2036, "gaertnerei": 1980, "biohof": 1983, "bauernhof": 1980, "trinkwasser": 1990, "obsthof": 1993, "forschungszentrum": 2002, "gewaechshaus": 2002, "aquaponik": 2018, "wuerstelbude": 1980, "gasthaus": 1981, "spielplatz": 1989, "kino": 1991, "freibad": 1990, "sportplatz": 1992, "restaurant": 1991, "theater": 1992, "stadtpark": 1994, "bibliothek": 1996, "vergnuegungspark": 2000, "eiscafe": 2001, "tierpark": 2003, "museum": 2006, "kletterhalle": 2012, "konzertbuehne": 2015, "dachrestaurant": 2022, "erlebnisbad": 2031}
const BUILD_EMOJI := {"radladen": "🚲", "autohaus": "🚗", "punkthochhaus": "🏢", "terrassenhaus": "🏢", "ziegelhochhaus": "🧱", "solarhochhaus": "☀️", "passivhochhaus": "🏢", "zwillingsturm": "🌆", "sendeturm": "📡", "badeanstalt": "🏊", "weingarten": "🌿", "hopfenfeld": "🌿", "weingut": "🧺", "brauerei": "🍺", "musikcafe": "🎵", "tanzlokal": "🎵", "oekoclub": "⚡", "almhuette": "⛰️", "almstall": "🐄", "almjause": "🥛", "almsolar": "☀️", "apotheke": "➕", "altschule": "📣", "feuerwehr": "🧯", "rettung": "🚐", "krankenhaus": "➕", "arzt": "➕", "polizei": "🚙", "kindergarten": "🧸", "schule": "🏫", "bankhaus": "💶", "supermarkt": "🛒", "anlegestelle": "🚢", "getreidefeld": "🌾", "kartoffelacker": "🥕", "kleefeld": "🌱", "bluehwiese": "🌼", "sonnenblumen": "🌻", "heckenacker": "🌳", "sender": "📡", "fischzucht": "🐟", "dachgartenblock": "🌿", "radwerkstatt": "🔧", "schrebergarten": "🥕", "baeckerei": "🍞", "milchhof": "🥛", "flohmarkt": "🧺", "zisterne": "💧", "busbahnhof": "🚌", "froschteich": "🐸", "luftmess": "🌫️", "energieberatung": "🌡️", "minirecycling": "♻️", "einfamilienhaus": "🏠", "saegewerk": "🪵", "maxhaus": "🏡", "maxvilla": "🏘️", "gartenblock": "🏡", "niedrigblock": "🏢", "passivblock": "🏢", "klimablock": "🏢", "maxlabor": "🔬", "handelsfirma": "🚢", "verkaufsladen": "🏪", "technikwerk": "⚙️", "recycling": "♻️", "altglas": "🍾", "kompost": "🍂", "abgaspruef": "🚗", "entschwefelung": "🧪", "staubfilter": "🌫️", "klaeranlage": "💧", "fernwaerme": "♨️", "parkride": "🚉", "radweg": "🚲", "solarthermie": "🌡️", "kleinwasser": "🌊", "flusskraft": "🌊", "bhkw": "🔥", "muelltrennung": "🗑️", "mhkw": "🏭", "gruendach": "🌿", "wind": "💨", "forschungshalle": "🌬️", "lagerhalle": "📦", "montagewerk": "🔩", "montage_klein": "🔧", "lager_gross": "📦", "zentrallager": "🤖", "altlasten": "🧹", "daemmung": "🧱", "biomasse": "🪵", "sbahn": "🚆", "auwald": "🦆", "gaskombi": "⚡", "solardach": "🔆", "biogas": "🌽", "pellet": "🔥", "erdwaerme": "🌋", "offshore": "🌊", "passivhaus": "🏡", "emissionsamt": "📊", "biodiesel": "⛽", "solarthermiegross": "🌡️", "niedrigschule": "🏫", "solar": "☀️", "carsharing": "🚙", "urbangarden": "🥕", "buergersolar": "🌞", "smartgrid": "📡", "pumpspeicher": "⛰️", "waermepumpe": "🏘️", "bikesharing": "🚲", "ledstrasse": "💡", "klimazentrale": "🌍", "speicher": "🔋", "biomethan": "🌽", "fassadengruen": "🌿", "ladepark": "🔌", "repowering": "💨", "wasserstoff": "💧", "h2tankstelle": "⛽", "grosswp": "♨️", "stadtwald": "🌳", "tinyforest": "🌱", "waermespeicher": "🛢️", "agripv": "🌾", "batterierecycling": "🔋", "carport": "🚗", "kreislauf": "🔄", "h2stahl": "🏭", "moor": "🌾", "co2filter": "🌀", "algen": "🧫", "geothermie": "🌋", "co2speicher": "🕳️", "vertfarm": "🥬", "supratrasse": "⚡", "fusion": "⚛️", "entsalzung": "🌊", "oepnv": "🚌", "smartcity": "🏙️", "raumsolar": "🛰️", "energieinsel": "🏝️", "bioladen": "🥕", "markthalle": "🧺", "reihenhaus": "🏘️", "fahrradfabrik": "🚲", "solarhaus": "☀️", "holzsiedlung": "🏡", "naturkaufhaus": "🛍️", "sonnenhaus": "🏢", "solarfabrik": "🏭", "windpark": "🌬️", "gewerbepark": "🏬", "windradfabrik": "⚙️", "solarsiedlung": "🌞", "gruencenter": "🛒", "reparaturhaus": "🔧", "solarturm": "🗼", "kunststoffwerk": "♻️", "plusenergiehaus": "🏠", "unverpackt": "🥛", "eautowerk": "🚙", "holzhochhaus": "🌲", "klimapark": "🏢", "dachparkcenter": "🎡", "batteriefabrik": "🔋", "klimahaus": "👪", "riesenwindrad": "🌀", "wpfabrik": "♨️", "modulhaus": "📦", "nullmuell": "🛍️", "gruenlogistik": "🚚", "hybridkraftwerk": "⚡", "druckhaus": "🖨️", "waldturm": "🌳", "co2fabrik": "🧱", "marktgarten": "🌺", "hoehenwind": "🎈", "klimaviertel": "🌆", "gaertnerei": "🌱", "biohof": "🐄", "bauernhof": "🚜", "trinkwasser": "🚰", "obsthof": "🐝", "forschungszentrum": "🔬", "gewaechshaus": "🍅", "aquaponik": "🐟", "wuerstelbude": "🌭", "gasthaus": "🥨", "spielplatz": "🤸", "kino": "🎬", "freibad": "🏊", "sportplatz": "⚽", "restaurant": "🍽️", "theater": "🎭", "stadtpark": "⛲", "bibliothek": "📚", "vergnuegungspark": "🎡", "eiscafe": "🍨", "tierpark": "🦌", "museum": "🏛️", "kletterhalle": "🧗", "konzertbuehne": "🎵", "dachrestaurant": "🌿", "erlebnisbad": "🌊"}
var PRODUCT_YEAR := {"thermobox": 2022, "kurierrad": 2022, "paketrad": 2022, "russfilter": 1980, "staubfang": 1980, "ofenfilter": 1982, "kraftfilter": 1984, "denox": 1988, "co2waesche": 2014, "stahl": 1980, "taschenlampe": 1980, "dynamo": 1980, "wasserspar": 1981, "kompostbox": 1982, "recyclingpapier": 1983, "miniwind": 1983, "fahrradanhaenger": 1983, "waermetauscher": 1983, "windpumpe": 1984, "katalysator": 1984, "windrad": 1985, "solarwasser": 1985, "solarkocher": 1986, "rauchfilter": 1986, "abwasserfilter": 1986, "solarrechner": 1987, "solarkollektor": 1987, "fermenter": 1988, "daemmplatte": 1989, "fckwfrei": 1989, "solarmodul": 1990, "waermerueck": 1990, "plastikrecycler": 1990, "sparlampe": 1990, "biodieselmotor": 1990, "brennwert": 1990, "dreifachglas": 1990, "ebike": 1994, "pelletpresse": 1994, "mehrwegbecher": 1995, "akku": 1995, "wechselrichter": 1995, "gearless": 1996, "partikelfilter": 1996, "niedrigenergiehaus": 1996, "hybridauto": 1997, "aplusfridge": 1997, "hybridbus": 1998, "rotorblatt": 1998, "dreiliter": 1999, "waermepumpe": 2000, "pelletkessel": 2001, "fairlampe": 2002, "vakuumroehre": 2002, "led": 2003, "biogasmodul": 2003, "energierouter": 2004, "duennschicht": 2004, "fussbodenheizung": 2004, "turbine5": 2005, "eauto": 2005, "windfern": 2005, "steckdose": 2006, "co2app": 2006, "hanfdaemm": 2006, "solarlader": 2007, "liion": 2007, "solartasche": 2008, "aerogel": 2008, "pluginhybrid": 2009, "smartmeter": 2010, "betonspeicher": 2011, "heimspeicher": 2011, "thermostat": 2012, "batteriezelle": 2012, "kwk": 2012, "wallbox": 2013, "etaxi": 2013, "eroller": 2014, "dachwindrad": 2014, "schnelllader": 2014, "solarradweg": 2014, "ebus": 2015, "plusenergie": 2015, "alurad": 1981, "nabendynamo": 2000, "pedelec": 2000, "lastenrad": 2016, "power2gas": 2016, "smarthome": 2017, "sortierkamera": 2017, "turbine8": 2018, "lithiumrecycling": 2018, "brennstoffzelle": 2020, "elektrolyseur": 2021, "schwimmpv": 2021, "h2tank": 2022, "altbauwp": 2022, "solarziegel": 2022, "wasserstoffzug": 2022, "balkonkraft": 2023, "festkoerper": 2023, "hanfbeton": 2023, "balkonspeicher": 2024, "perowskit": 2024, "agritracker": 2024, "kinetz": 2025, "plastikenzym": 2025, "recyclingroboter": 2026, "efuel": 2027, "gruenzement": 2027, "eflug": 2028, "autobus": 2029, "co2modul": 2030, "raumluft": 2030, "algenkraft": 2031, "solarroboter": 2031, "algenduenger": 2032, "nanosolar": 2032, "bioplastik": 2032, "wasserrecycler": 2033, "quanten": 2033, "fusionsmagnet": 2033, "fusionproto": 2034, "wetterki": 2034, "salzbatterie": 2035, "photosynthese": 2035, "supraleiter": 2036, "meeresplastik": 2036, "heilbeton": 2037, "plasmaverwerter": 2037, "raumsolarantenne": 2038, "fassadenmodul": 2038, "saugroboter": 2020, "maehroboter": 2021, "beetroboter": 2025, "haushelfer": 2030, "naturpool": 1992, "poolroboter": 1998}
# Neubau: Typ -> [Name, Preis, CO2-Einsparung in Tonnen]
const NEW_BUILDINGS := {
	"recycling": ["Recyclinghof", 10000.0, 5.0],
	"minirecycling": ["Mini-Recycling-Station", 2500.0, 1.0],
	"altglas": ["Altglas-Sammelstelle", 6000.0, 2.0],
	"kompost": ["Kompostieranlage", 9000.0, 4.0],
	"abgaspruef": ["Abgas-Prüfstelle", 10500.0, 0.0],   # Filter und Pruefstellen senken Schadstoffe, nicht CO2
	"entschwefelung": ["Rauchgas-Entschwefelung", 13500.0, 0.0],
	"staubfilter": ["Staubfilter-Anlage", 12000.0, 0.0],
	"klaeranlage": ["Kläranlage", 18000.0, 4.0],
	"fernwaerme": ["Fernwärmenetz", 21000.0, 9.0],
	"forschungshalle": ["Max' Forschungshalle (Windkanal)", 25000.0, 1.0],
	"maxlabor": ["Max' eigenes Labor", 15000.0, 0.0],
	"maxhaus": ["Max' grünes Haus", 40000.0, 1.0],
	"maxvilla": ["Max' Zukunftshaus mit Geheimlabor", 25000.0, 2.0],
	"dachgartenblock": ["Wohnblock mit Dachgarten", 22000.0, 0.0],
	"gartenblock": ["Garten-Wohnblock", 50000.0, 4.0],
	"niedrigblock": ["Niedrigenergie-Wohnblock", 45000.0, 3.0],
	"passivblock": ["Passivhaus-Wohnblock", 60000.0, 5.0],
	"klimablock": ["Klima-Wohnblock", 75000.0, 7.0],
	"punkthochhaus": ["Punkt-Hochhaus", 52000.0, 1.0],
	"terrassenhaus": ["Terrassen-Hochhaus", 90000.0, 2.0],
	"ziegelhochhaus": ["Ziegel-Hochhaus", 82000.0, 3.0],
	"solarhochhaus": ["Solar-Hochhaus", 105000.0, 6.0],
	"passivhochhaus": ["Passiv-Hochhaus", 120000.0, 7.0],
	"zwillingsturm": ["Zwillingstürme mit Garten-Brücke", 180000.0, 9.0],
	"sendeturm": ["Aussichts- und Sendeturm", 48000.0, 0.0],
	"montage_klein": ["Montagehalle klein", 3000.0, 0.0],
	"montagewerk": ["Montagehalle groß", 18000.0, 0.0],
	"lagerhalle": ["Lagerhalle klein", 2500.0, 0.0],
	"lager_gross": ["Lagerhalle groß", 8000.0, 0.0],
	"zentrallager": ["Zentrallager, vollautomatisch", 30000.0, 0.0],
	"technikwerk": ["Technikwerk", 36000.0, 0.0],
	"handelsfirma": ["Import-Export-Firma", 16000.0, 0.0],
	"verkaufsladen": ["Verkaufsladen", 12000.0, 0.0],
	"radladen": ["Fahrrad-Geschäft", 10000.0, 0.0],
	"autohaus": ["Autohaus", 30000.0, 0.0],
	"parkride": ["Park-and-Ride-Bahnhof", 24000.0, 5.0],
	"radweg": ["Fahrradweg-Netz", 7500.0, 4.0],
	"solarthermie": ["Solarthermie-Feld", 12000.0, 2.0],
	"kleinwasser": ["Kleinwasserkraftwerk", 14000.0, 8.0],
	"flusskraft": ["Großes Flusskraftwerk", 32000.0, 24.0],
	"bhkw": ["Blockheizkraftwerk", 13000, 4.0],
	"muelltrennung": ["Große Recyclinganlage", 50000, 4.0],
	"mhkw": ["Müllheizkraftwerk", 30500, 4.0],
	"gruendach": ["Gründach-Siedlung", 11000, 3.0],
	"wind": ["Windrad", 9000, 5.0],
	"altlasten": ["Altlasten-Sanierung", 26500, 4.0],
	"daemmung": ["Altbau-Dämmung", 15500, 4.0],
	"biomasse": ["Biomasse-Heizwerk", 19500, 5.0],
	"sbahn": ["Moderner Bahnhof", 33000, 6.0],
	"auwald": ["Auwald-Renaturierung", 15500, 3.0],
	"gaskombi": ["Gas-Kombikraftwerk", 44000, 7.0],
	"solardach": ["Solardach-Programm", 19500, 4.0],
	"biogas": ["Biogasanlage", 16500, 7.0],
	"pellet": ["Pelletheizwerk", 12500, 5.0],
	"erdwaerme": ["Erdwärme-Heizwerk", 28500, 6.0],
	"offshore": ["Offshore-Windpark", 24500, 10.0],
	"passivhaus": ["Passivhaus-Siedlung", 18500, 7.0],
	"emissionsamt": ["Emissionshandel-Büro", 10000, 3.0],
	"biodiesel": ["Biodiesel-Tankstelle", 10000, 3.0],
	"solarthermiegross": ["Solarthermie-Großanlage", 20500, 5.0],
	"niedrigschule": ["Niedrigenergie-Schule", 18500, 4.0],
	"solar": ["Solarpark", 24500, 7.0],
	"carsharing": ["Car-Sharing-Zentrale", 8000, 2.0],
	"urbangarden": ["Stadtgarten-Netz", 8000, 2.0],
	"buergersolar": ["Bürger-Solardächer", 17000, 6.0],
	"smartgrid": ["Smart-Grid-Quartier", 38000, 6.0],
	"pumpspeicher": ["Pumpspeicher-Kraftwerk", 52000, 7.0],
	"waermepumpe": ["Wärmepumpen-Siedlung", 21000, 7.0],
	"bikesharing": ["Bike-Sharing-Netz", 10500, 2.0],
	"ledstrasse": ["LED-Straßenbeleuchtung", 12500, 3.0],
	"klimazentrale": ["Klimaschutz-Zentrale", 14500, 2.0],
	"speicher": ["Batteriespeicher", 31500, 8.0],
	"biomethan": ["Biomethan-Anlage", 29500, 6.0],
	"fassadengruen": ["Fassadenbegrünung", 14500, 2.0],
	"ladepark": ["E-Ladepark", 25000, 6.0],
	"repowering": ["Windpark-Repowering", 33500, 7.0],
	"wasserstoff": ["Wasserstoff-Anlage", 34000, 9.0],
	"h2tankstelle": ["H2-Tankstelle", 13500, 3.0],
	"grosswp": ["Großwärmepumpe-Fernwärme", 39500, 8.0],
	"stadtwald": ["Stadtwald", 22500, 7.0],
	"tinyforest": ["Mini-Wald-Netz", 5500, 2.0],
	"waermespeicher": ["Wärmespeicher-Großanlage", 34000, 6.0],
	"agripv": ["Agri-PV-Feld", 28500, 8.0],
	"batterierecycling": ["Batterie-Recycling-Werk", 51000, 7.0],
	"carport": ["Solar-Carport-Park", 17000, 3.0],
	"kreislauf": ["Kreislauf-Fabrik", 45500, 10.0],
	"h2stahl": ["Wasserstoff-Stahlwerk", 90500, 13.0],
	"moor": ["Moor-Renaturierung", 20500, 6.0],
	"co2filter": ["CO2-Filteranlage", 18500, 8.0],
	"algen": ["Algen-Bioreaktor-Fassade", 21500, 6.0],
	"geothermie": ["Geothermie-Kraftwerk", 24500, 8.0],
	"co2speicher": ["CO2-Untergrundspeicher", 27000, 9.0],
	"vertfarm": ["Vertikal-Farm-Hochhaus", 18500, 5.0],
	"supratrasse": ["Supraleiter-Stromtrasse", 36500, 7.0],
	"fusion": ["Fusionskraftwerk", 61000, 16.0],
	"entsalzung": ["Solar-Meerwasser-Entsalzung", 24500, 4.0],
	"oepnv": ["Autonomes ÖPNV-Zentrum", 27000, 5.0],
	"smartcity": ["Smart-City-Zentrale", 30500, 6.0],
	"raumsolar": ["Weltraum-Solar-Empfang", 76500, 13.0],
	"energieinsel": ["Bürger-Energie-Insel", 34000, 6.0],
	"bioladen": ["Bioladen", 7000.0, 1.0],
	"markthalle": ["Bauernmarkt-Halle", 14000.0, 2.0],
	"reihenhaus": ["Energiespar-Reihenhäuser", 12000.0, 2.0],
	"einfamilienhaus": ["Einfamilienhaus", 4000.0, 0.0],
	"fahrradfabrik": ["Fahrradfabrik", 18000.0, 3.0],
	"saegewerk": ["Sägewerk mit Holzplatz", 24000.0, 2.0],
	"kindergarten": ["Kindergarten", 18000.0, 0.0],   # diese zehn stehen schon, nicht zu bauen (Treffpunkte.gd)
	"schule": ["Schule", 30000.0, 0.0],
	"bankhaus": ["Stadtbank", 36000.0, 0.0],
	"supermarkt": ["Supermarkt", 28000.0, 0.0],
	"altschule": ["Alte Schule", 22000.0, 0.0],
	"feuerwehr": ["Feuerwehr", 32000.0, 0.0],
	"rettung": ["Rettung", 20000.0, 0.0],
	"krankenhaus": ["Krankenhaus", 60000.0, 0.0],
	"arzt": ["Arztpraxis", 16000.0, 0.0],
	"apotheke": ["Alte Apotheke", 16000.0, 0.0],
	"polizei": ["Polizei", 26000.0, 0.0],
	"solarhaus": ["Erste Solarhäuser", 14000.0, 2.0],
	"holzsiedlung": ["Holzhaus-Siedlung", 20000.0, 3.0],
	"naturkaufhaus": ["Natur-Kaufhaus", 22000.0, 2.0],
	"sonnenhaus": ["Sonnen-Wohnhaus", 24000.0, 3.0],
	"solarfabrik": ["Solarmodul-Fabrik", 34000.0, 4.0],
	"windpark": ["Windpark", 32000.0, 8.0],
	"gewerbepark": ["Grüner Gewerbepark", 36000.0, 3.0],
	"windradfabrik": ["Windrad-Fabrik", 38000.0, 6.0],
	"solarsiedlung": ["Solarsiedlung", 28000.0, 5.0],
	"gruencenter": ["Grünes Einkaufszentrum", 42000.0, 4.0],
	"reparaturhaus": ["Reparatur- und Second-Hand-Haus", 11000.0, 2.0],
	"solarturm": ["Solarturm-Kraftwerk", 44000.0, 10.0],
	"kunststoffwerk": ["Kunststoff-Recycling-Fabrik", 30000.0, 6.0],
	"plusenergiehaus": ["Plusenergie-Häuser", 22000.0, 4.0],
	"unverpackt": ["Unverpackt-Laden", 13000.0, 3.0],
	"eautowerk": ["Hybrid-Werk", 40000.0, 9.0],
	"holzhochhaus": ["Holz-Hochhaus", 32000.0, 6.0],
	"klimapark": ["Klima-Gewerbepark", 50000.0, 7.0],
	"dachparkcenter": ["Shopping-Center mit Dachpark", 54000.0, 6.0],
	"batteriefabrik": ["Batteriefabrik", 60000.0, 10.0],
	"klimahaus": ["Mehrgenerationen-Klimahaus", 42000.0, 5.0],
	"riesenwindrad": ["Riesen-Windrad", 46000.0, 9.0],
	"wpfabrik": ["Wärmepumpen-Fabrik", 44000.0, 7.0],
	"modulhaus": ["Holz-Modulhäuser", 40000.0, 6.0],
	"nullmuell": ["Null-Müll-Kaufhaus", 48000.0, 6.0],
	"gruenlogistik": ["Grünes Logistikzentrum", 58000.0, 8.0],
	"hybridkraftwerk": ["Wind-Sonne-Speicher-Kraftwerk", 66000.0, 13.0],
	"druckhaus": ["Häuser aus dem 3D-Drucker", 36000.0, 3.0],
	"waldturm": ["Vertikaler Wald", 62000.0, 6.0],
	"co2fabrik": ["CO2-Baustoff-Fabrik", 64000.0, 8.0],
	"marktgarten": ["Shopping-Garten", 68000.0, 6.0],
	"hoehenwind": ["Höhenwind-Kraftwerk", 70000.0, 10.0],
	"klimaviertel": ["Klimaneutrales Stadtviertel", 85000.0, 10.0],
	"wuerstelbude": ["Würstelbude", 3000.0, 0.0],
	"radwerkstatt": ["Fahrrad-Werkstatt", 2500.0, 2.0],
	"schrebergarten": ["Schrebergärten", 3500.0, 0.0],
	"baeckerei": ["Dorfbäckerei", 4000.0, 1.0],
	"milchhof": ["Milchhof mit Pfandflaschen", 5500.0, 0.0],
	"flohmarkt": ["Flohmarkt", 3000.0, 0.0],
	"zisterne": ["Regenwasser-Speicher", 4500.0, 0.0],
	"busbahnhof": ["Busbahnhof", 9000.0, 5.0],
	"fischzucht": ["Fischzucht", 6000.0, 1.0],
	"getreidefeld": ["Getreidefeld", 2500.0, 1.0],
	"kartoffelacker": ["Kartoffelacker", 2000.0, 1.0],
	"kleefeld": ["Kleefeld", 1500.0, 0.0],
	"bluehwiese": ["Blühwiese", 1200.0, 0.0],
	"sonnenblumen": ["Sonnenblumenfeld", 3000.0, 1.0],
	"heckenacker": ["Acker mit Hecke", 3500.0, 0.0],
	"almhuette": ["Almhütte", 7000.0, 0.0],
	"almstall": ["Almstall mit Kühen", 7500.0, 0.0],
	"almjause": ["Jausenstation", 11000.0, 1.0],
	"almsolar": ["Solarhütte", 12000.0, 2.0],
	"sender": ["Wetter- und Warnsender", 7000.0, 0.0],
	"anlegestelle": ["Anlegestelle", 9000.0, 0.0],   # das Schiff rechnet Anlegestelle.gd
	"froschteich": ["Froschteich", 3500.0, 0.0],
	"luftmess": ["Luftmessstation", 6000.0, 0.0],
	"energieberatung": ["Energieberatung", 7000.0, 4.0],
	"gasthaus": ["Gasthaus", 9000.0, 0.0],
	"spielplatz": ["Spielplatz", 5000.0, 0.0],   # bringt Zufriedenheit, kein CO2 (Wunsch des Nutzers)
	"kino": ["Kino", 14000.0, 0.0],
	"weingarten": ["Weingarten", 4000.0, 1.0],
	"hopfenfeld": ["Hopfenfeld", 4000.0, 1.0],
	"weingut": ["Weingut", 16000.0, 1.0],
	"brauerei": ["Brauerei", 20000.0, 2.0],
	"musikcafe": ["Musikcafé", 9000.0, 0.0],
	"badeanstalt": ["Badeanstalt", 13000.0, 0.0],
	"tanzlokal": ["Tanzlokal", 15000.0, 0.0],
	"oekoclub": ["Öko-Tanzclub", 24000.0, 2.0],
	"freibad": ["Freibad", 20000.0, 0.0],
	"sportplatz": ["Sportplatz", 12000.0, 0.0],
	"restaurant": ["Bio-Restaurant", 16000.0, 1.0],
	"theater": ["Theater", 24000.0, 0.0],
	"stadtpark": ["Stadtpark mit Café", 15000.0, 2.0],
	"bibliothek": ["Stadtbibliothek", 17000.0, 1.0],
	"vergnuegungspark": ["Vergnügungspark", 60000.0, 0.0],
	"eiscafe": ["Eiscafé", 8000.0, 0.0],
	"tierpark": ["Tierpark", 35000.0, 2.0],
	"museum": ["Mitmach-Museum", 28000.0, 0.0],
	"kletterhalle": ["Kletterhalle", 26000.0, 1.0],
	"konzertbuehne": ["Konzertbühne im Park", 30000.0, 0.0],
	"dachrestaurant": ["Dachgarten-Restaurant", 32000.0, 1.0],
	"erlebnisbad": ["Solar-Erlebnisbad", 65000.0, 1.0],
	"gaertnerei": ["Gärtnerei", 6500.0, 2.0],
	"bauernhof": ["Bauernhof", 9000.0, 1.0],
	"biohof": ["Bio-Bauernhof", 13000.0, 3.0],
	"trinkwasser": ["Trinkwasserwerk", 19000.0, 2.0],
	"obsthof": ["Obsthof mit Imkerei", 15000.0, 2.0],
	"forschungszentrum": ["Forschungszentrum", 40000.0, 2.0],
	"gewaechshaus": ["Solar-Gewächshäuser", 30000.0, 5.0],
	"aquaponik": ["Fisch-und-Gemüse-Farm", 34000.0, 6.0],
}

# --- Labor, Skills, Werkzeug ---------------------------------------------
# Erfinden geht nur mit Labor (Stufe nach Jahrzehnt), Skills (Uni oder Fabrik) und Werkzeug (Shop).
# Skill: Id -> [Name, Emoji, ab Jahr, Uni-Kurs Preis (1 Jahr), Fabrik-Praktikum Jahre (0 = nur Uni)]
const SKILLS := {
	"elektro": ["Elektrotechnik", "⚡", 1980, 300.0, 2],
	"mechanik": ["Mechanik", "⚙️", 1980, 300.0, 2],
	"umwelt": ["Umwelttechnik", "🌱", 1980, 400.0, 2],
	"chemie": ["Chemie", "🧪", 1980, 500.0, 3],
	"physik": ["Physik", "⚛️", 1980, 800.0, 0],
	"informatik": ["Informatik", "💻", 1985, 1500.0, 0],
	"werkstoff": ["Werkstofftechnik", "🧱", 1990, 2500.0, 3],
	"regelung": ["Regelungstechnik / KI", "🤖", 2010, 6000.0, 0],
}
# Werkzeug: Id -> [Name, Emoji, Preis, ab Jahr]
const TOOLS := {
	"loetkolben": ["Lötkolben-Set", "🔧", 100.0, 1980],
	"werkbank": ["Werkbank", "🔨", 150.0, 1980],
	"messgeraet": ["Messgeräte", "📏", 250.0, 1980],
	"chemiesatz": ["Chemie-Ausrüstung", "⚗️", 350.0, 1980],
	"oszilloskop": ["Oszilloskop", "📟", 800.0, 1985],
	"pc": ["Labor-Computer", "🖥️", 1500.0, 1990],
	"windkanal": ["Windkanal", "🌬️", 6000.0, 1990],
	"pruefstand": ["Prüfstand", "🛠️", 8000.0, 1995],
	"cnc": ["CNC-Fräse", "🏭", 12000.0, 2000],
	"hochspannung": ["Hochspannungs-Prüffeld", "⚡", 15000.0, 2005],
	"vakuum": ["Vakuumkammer", "⭕", 20000.0, 2010],
	"drucker3d": ["3D-Drucker", "🖨️", 6000.0, 2012],
	"reinraum": ["Reinraum", "🧼", 40000.0, 2012],
	"mikroskop": ["Elektronenmikroskop", "🔬", 50000.0, 2015],
	"supercomputer": ["Supercomputer-Zugang", "🧠", 100000.0, 2025],
}
# Erfindung -> [[Skills], [Werkzeuge]]
const REQ := {
	"russfilter": [["umwelt"], ["werkbank"]],
	"staubfang": [["umwelt"], ["werkbank"]],
	"ofenfilter": [["umwelt", "elektro"], ["werkbank", "messgeraet"]],
	"kraftfilter": [["umwelt", "chemie"], ["werkbank", "chemiesatz"]],
	"denox": [["umwelt", "chemie"], ["chemiesatz", "messgeraet"]],
	"co2waesche": [["umwelt", "chemie"], ["chemiesatz", "vakuum"]],
	"recyclingpapier": [["umwelt"], ["werkbank"]],
	"katalysator": [["chemie"], ["chemiesatz", "messgeraet"]],
	"taschenlampe": [["elektro"], ["loetkolben"]],
	"dynamo": [["elektro", "mechanik"], ["werkbank", "loetkolben"]],
	"miniwind": [["mechanik"], ["werkbank"]],
	"windrad": [["mechanik", "elektro"], ["werkbank", "messgeraet"]],
	"solarkocher": [["physik"], ["werkbank"]],
	"rauchfilter": [["chemie", "umwelt"], ["chemiesatz", "messgeraet"]],
	"solarkollektor": [["physik"], ["werkbank", "messgeraet"]],
	"fermenter": [["chemie", "umwelt"], ["chemiesatz"]],
	"daemmplatte": [["chemie"], ["messgeraet"]],
	"solarmodul": [["physik", "elektro"], ["loetkolben", "messgeraet"]],
	"waermerueck": [["mechanik", "umwelt"], ["messgeraet", "werkbank"]],
	"sparlampe": [["elektro"], ["loetkolben", "oszilloskop"]],
	"brennwert": [["mechanik", "chemie"], ["messgeraet", "werkbank"]],
	"ebike": [["elektro", "mechanik"], ["werkbank", "loetkolben"]],
	"akku": [["chemie", "elektro"], ["chemiesatz", "oszilloskop"]],
	"gearless": [["mechanik", "elektro"], ["windkanal", "pc"]],
	"partikelfilter": [["chemie", "werkstoff"], ["pruefstand", "messgeraet"]],
	"hybridauto": [["mechanik", "elektro"], ["pruefstand", "pc"]],
	"dreiliter": [["mechanik", "werkstoff"], ["pruefstand", "pc"]],
	"waermepumpe": [["mechanik", "physik"], ["pruefstand", "pc"]],
	"pelletkessel": [["mechanik", "umwelt"], ["pruefstand"]],
	"fairlampe": [["elektro", "umwelt"], ["loetkolben"]],
	"led": [["elektro", "physik"], ["oszilloskop", "pc"]],
	"duennschicht": [["physik", "werkstoff"], ["pc", "cnc"]],
	"turbine5": [["mechanik", "elektro"], ["windkanal", "cnc"]],
	"eauto": [["elektro", "mechanik"], ["pruefstand", "pc"]],
	"steckdose": [["elektro"], ["loetkolben", "oszilloskop"]],
	"solarlader": [["elektro"], ["loetkolben", "messgeraet"]],
	"liion": [["chemie", "elektro"], ["chemiesatz", "hochspannung"]],
	"aerogel": [["chemie", "werkstoff"], ["chemiesatz", "messgeraet"]],
	"smartmeter": [["elektro", "informatik"], ["pc", "oszilloskop"]],
	"betonspeicher": [["werkstoff", "umwelt"], ["cnc", "messgeraet"]],
	"batteriezelle": [["chemie", "elektro"], ["vakuum", "hochspannung"]],
	"eroller": [["elektro", "mechanik"], ["werkbank", "drucker3d"]],
	"schnelllader": [["elektro", "informatik"], ["hochspannung", "pc"]],
	"ebus": [["elektro", "mechanik"], ["pruefstand", "hochspannung"]],
	"alurad": [["mechanik"], ["werkbank"]],
	"nabendynamo": [["elektro", "mechanik"], ["werkbank", "loetkolben"]],
	"pedelec": [["elektro", "mechanik"], ["werkbank", "loetkolben"]],
	"lastenrad": [["mechanik", "elektro"], ["werkbank", "drucker3d"]],
	"thermobox": [["werkstoff", "umwelt"], ["drucker3d", "messgeraet"]],
	"kurierrad": [["mechanik", "elektro"], ["werkbank", "loetkolben"]],
	"paketrad": [["mechanik", "elektro"], ["werkbank", "pruefstand"]],
	"power2gas": [["chemie", "umwelt"], ["chemiesatz", "vakuum"]],
	"smarthome": [["informatik", "elektro"], ["pc", "drucker3d"]],
	"turbine8": [["mechanik", "werkstoff"], ["windkanal", "cnc"]],
	"brennstoffzelle": [["chemie", "physik"], ["reinraum", "vakuum"]],
	"elektrolyseur": [["chemie", "elektro"], ["reinraum", "hochspannung"]],
	"h2tank": [["werkstoff", "mechanik"], ["cnc", "vakuum"]],
	"altbauwp": [["mechanik", "physik"], ["pruefstand", "drucker3d"]],
	"balkonkraft": [["elektro", "physik"], ["loetkolben", "drucker3d"]],
	"festkoerper": [["chemie", "werkstoff"], ["reinraum", "mikroskop"]],
	"perowskit": [["physik", "chemie"], ["reinraum", "mikroskop"]],
	"kinetz": [["informatik", "regelung"], ["supercomputer"]],
	"recyclingroboter": [["informatik", "mechanik"], ["drucker3d", "supercomputer"]],
	"efuel": [["chemie", "umwelt"], ["vakuum", "mikroskop"]],
	"eflug": [["elektro", "werkstoff"], ["windkanal", "supercomputer"]],
	"co2modul": [["chemie", "werkstoff"], ["reinraum", "mikroskop"]],
	"algenkraft": [["chemie", "umwelt"], ["mikroskop", "supercomputer"]],
	"nanosolar": [["physik", "werkstoff"], ["reinraum", "mikroskop"]],
	"bioplastik": [["chemie", "werkstoff"], ["mikroskop", "drucker3d"]],
	"quanten": [["informatik", "physik"], ["supercomputer"]],
	"fusionproto": [["physik", "regelung"], ["supercomputer", "vakuum"]],
	"salzbatterie": [["chemie", "elektro"], ["hochspannung", "mikroskop"]],
	"supraleiter": [["physik", "werkstoff"], ["vakuum", "supercomputer"]],
	"heilbeton": [["werkstoff", "chemie"], ["mikroskop", "cnc"]],
	"raumsolarantenne": [["physik", "elektro"], ["supercomputer", "reinraum"]],
	"wasserspar": [["umwelt"], ["werkbank"]],
	"kompostbox": [["umwelt"], ["werkbank"]],
	"fahrradanhaenger": [["mechanik"], ["werkbank"]],
	"waermetauscher": [["mechanik"], ["werkbank", "messgeraet"]],
	"windpumpe": [["mechanik"], ["werkbank"]],
	"solarwasser": [["physik", "mechanik"], ["messgeraet"]],
	"abwasserfilter": [["chemie", "umwelt"], ["chemiesatz"]],
	"solarrechner": [["elektro", "physik"], ["loetkolben", "oszilloskop"]],
	"fckwfrei": [["mechanik", "chemie"], ["messgeraet", "chemiesatz"]],
	"plastikrecycler": [["chemie", "werkstoff"], ["chemiesatz", "pc"]],
	"biodieselmotor": [["chemie", "mechanik"], ["chemiesatz", "werkbank"]],
	"dreifachglas": [["werkstoff", "physik"], ["messgeraet", "pc"]],
	"pelletpresse": [["mechanik", "umwelt"], ["werkbank", "pc"]],
	"wechselrichter": [["elektro", "physik"], ["oszilloskop", "pc"]],
	"mehrwegbecher": [["umwelt"], ["werkbank"]],
	"niedrigenergiehaus": [["werkstoff", "umwelt"], ["messgeraet", "pc"]],
	"aplusfridge": [["mechanik", "physik"], ["pruefstand", "pc"]],
	"hybridbus": [["mechanik", "elektro"], ["pruefstand", "pc"]],
	"rotorblatt": [["werkstoff", "mechanik"], ["windkanal", "pc"]],
	"vakuumroehre": [["physik", "mechanik"], ["pruefstand", "pc"]],
	"biogasmodul": [["mechanik", "chemie"], ["pruefstand", "pc"]],
	"fussbodenheizung": [["mechanik", "physik"], ["pruefstand", "pc"]],
	"energierouter": [["elektro", "informatik"], ["pc", "oszilloskop"]],
	"windfern": [["informatik", "elektro"], ["pc", "oszilloskop"]],
	"hanfdaemm": [["umwelt", "werkstoff"], ["messgeraet", "cnc"]],
	"co2app": [["informatik", "umwelt"], ["pc"]],
	"solartasche": [["elektro"], ["loetkolben", "messgeraet"]],
	"pluginhybrid": [["elektro", "mechanik"], ["pruefstand", "hochspannung"]],
	"heimspeicher": [["chemie", "elektro"], ["hochspannung", "pc"]],
	"kwk": [["mechanik", "chemie"], ["pruefstand", "pc"]],
	"thermostat": [["informatik", "elektro"], ["pc", "drucker3d"]],
	"wallbox": [["elektro"], ["loetkolben", "messgeraet"]],
	"etaxi": [["elektro", "mechanik"], ["pruefstand", "hochspannung"]],
	"dachwindrad": [["mechanik", "elektro"], ["werkbank", "drucker3d"]],
	"solarradweg": [["physik", "werkstoff"], ["cnc", "vakuum"]],
	"plusenergie": [["werkstoff", "umwelt"], ["drucker3d", "pc"]],
	"sortierkamera": [["informatik", "regelung"], ["pc", "drucker3d"]],
	"lithiumrecycling": [["chemie", "umwelt"], ["vakuum", "chemiesatz"]],
	"schwimmpv": [["werkstoff", "physik"], ["cnc", "pc"]],
	"solarziegel": [["physik", "werkstoff"], ["reinraum", "cnc"]],
	"wasserstoffzug": [["mechanik", "chemie"], ["pruefstand", "vakuum"]],
	"hanfbeton": [["werkstoff", "umwelt"], ["cnc", "mikroskop"]],
	"agritracker": [["mechanik", "informatik"], ["cnc", "pc"]],
	"balkonspeicher": [["elektro", "informatik"], ["pc", "drucker3d"]],
	"plastikenzym": [["chemie", "umwelt"], ["mikroskop", "vakuum"]],
	"gruenzement": [["chemie", "werkstoff"], ["vakuum", "mikroskop"]],
	"autobus": [["informatik", "regelung"], ["supercomputer", "hochspannung"]],
	"raumluft": [["chemie", "werkstoff"], ["mikroskop", "reinraum"]],
	"solarroboter": [["informatik", "regelung"], ["supercomputer", "drucker3d"]],
	"algenduenger": [["chemie", "umwelt"], ["mikroskop", "drucker3d"]],
	"wasserrecycler": [["umwelt", "chemie"], ["drucker3d", "mikroskop"]],
	"fusionsmagnet": [["physik", "werkstoff"], ["vakuum", "supercomputer"]],
	"wetterki": [["informatik", "regelung"], ["supercomputer"]],
	"photosynthese": [["chemie", "physik"], ["reinraum", "mikroskop"]],
	"meeresplastik": [["mechanik", "informatik"], ["drucker3d", "supercomputer"]],
	"plasmaverwerter": [["physik", "chemie"], ["vakuum", "supercomputer"]],
	"fassadenmodul": [["werkstoff", "umwelt"], ["mikroskop", "cnc"]],
	"saugroboter": [["mechanik", "elektro"], ["pc", "drucker3d"]],
	"maehroboter": [["mechanik", "informatik"], ["pc", "drucker3d"]],
	"beetroboter": [["informatik", "umwelt"], ["pc", "drucker3d"]],
	"haushelfer": [["informatik", "regelung"], ["supercomputer", "drucker3d"]],
	"naturpool": [["umwelt", "chemie"], ["werkbank", "chemiesatz"]],
	"poolroboter": [["mechanik", "elektro"], ["pruefstand", "pc"]],
}
# Labor: Stufe 1..5 kostet (Einrichten / Ausbauen)
const LAB_COSTS := [400.0, 3000.0, 6000.0, 12000.0, 25000.0]
const LAB_NAMES := ["Kein Labor", "Hobby-Labor", "Werkstatt-Labor", "Forschungslabor", "Hightech-Labor", "Spitzenlabor"]

var lab_level: int = 0
var lab_untermiete := false      # Stufe 2 steht zur Untermiete bei Frau Huber (Altstadt Ost)
const UNTERMIETE_MONAT := 1500.0   # Frau Huber, jeden Monat (Wunsch des Nutzers, 20.12.2026)
var huber_miete := UNTERMIETE_MONAT   # was Max mit ihr ausgemacht hat

# Eigenes Labor-Gebaeude: ohne das gibt es hoechstens Stufe 2
func _eigenlabor() -> bool:   # die Forschungshalle ist Max' Labor (maxlabor: nur noch in alten Staenden)
	return not _owned_of_type("forschungshalle").is_empty() or not _owned_of_type("maxlabor").is_empty() or String(_find(_heim_id()).get("type", "")) == "maxvilla"

# Wo Max forscht: bei Frau Huber oder in der Forschungshalle; das Geheimlabor ist zu Hause
func _forsch_id() -> String:
	if lab_untermiete:
		return "altstadt_r"
	for t in ["forschungshalle", "maxlabor"]:
		var o: Dictionary = _owned_of_type(t)
		if not o.is_empty():
			return String(o["id"])
	return ""

# Max' aktuelles Buero, die einzige rote Tuer: am Anfang Bude und Labor in einem, dann das Zimmer bei Frau Huber,
# dann die Forschungshalle; ohne eigenes Labor sein Zuhause
func _buero_id() -> String:
	var f: String = _forsch_id()
	return f if f != "" else _heim_id()

# Hat Max ein besseres Labor, ist die Bude nur noch seine Wohnung (Wunsch des Nutzers 30.12.2026).
# "" = er ist nicht umgezogen, sonst der Satz, wo sein Labor jetzt ist
func _labor_umgezogen(id: String = MAX_HOME) -> String:
	var neu: String = _forsch_id()
	if neu == "" or neu == id:
		return ""
	return "Mein Labor ist jetzt im Zimmer bei Frau Huber." if neu == "altstadt_r" else "Mein Labor ist jetzt in der Forschungshalle." if String(_find(neu)["type"]) == "forschungshalle" else "Mein Labor ist jetzt in einem eigenen Haus."

# Aus dem Raum gleich in ein anderes Haus von Max
func _wechsle_haus(raum, id: String) -> void:
	if raum != null and is_instance_valid(raum):
		raum._leave()
	_raum_offen = null
	_sofort_in.call_deferred(id)

# Wartung (Wunsch des Nutzers 22.12.2026: Geld ab 2000 knapper): Daecher, Leitungen, Windraeder und Filter
# brauchen Pflege. Ab 2000 kostet jedes eigene Bauwerk jeden Monat einen Teil seines Baupreises.
const WARTUNG := {2000: 0.09, 2010: 0.12, 2020: 0.13, 2030: 0.13}   # Anteil am Baupreis im Jahr

func _wartung_monat() -> float:
	var anteil: float = float(WARTUNG.get(clampi(_year() / 10 * 10, 1980, 2030), 0.0))
	if anteil <= 0.0:
		return 0.0
	var summe := 0.0
	for o in objs:
		if o["owner"] == "player" and NEW_BUILDINGS.has(o["type"]) and not (o["type"] in PRIVAT) and float(o.get("bau_left", 0.0)) <= 0.0:
			summe += _grund_bauwert(o["type"]) * treff.wert_mal(o) * stufen_faktor(int(o["level"]))
		elif o["owner"] == "player" and WERK_ERTRAG.has(o["type"]):   # gekaufte Werke: nach ihrem Preis
			summe += float(o["price"])
	return summe * anteil / 12.0

func _labor_miete() -> float:
	return huber_miete if lab_untermiete else 0.0

# Ist das eigene Labor fertig gebaut, zieht Max dort ein: mindestens Stufe 2, die Untermiete endet
func _labor_einzug() -> void:
	if not _eigenlabor() or (lab_level >= 2 and not lab_untermiete):
		return
	if lab_level < 2:
		lab_level = 2
		_lab_left = 0.0
	lab_untermiete = false
	_show_toast("🔬 Max ist in sein eigenes Labor eingezogen.")
var skills: Array = ["elektro"] # Max hat Elektrotechnik im Studium gelernt
var tools: Array = []
var _learning: Dictionary = {} # Skill-Id -> Tage bis fertig
var _learn_hpd: Dictionary = {} # Skill-Id -> Stunden pro Tag, die das Lernen braucht
var _inv_left: Dictionary = {} # Erfindung -> noch offene Stunden
var _days_done: float = 0.0
var _last_done: String = ""
var _last_done_ms: int = 0
# Was die Alte Fabrik NICHT bauen kann (Erfindung -> Begruendung von Herrn Brachvogel)
const FABRIK_NO := {
	"kompostbox": "Eine Kompostbox? Das ist Gartenbedarf, keine Fabrikware.",
	"recyclingpapier": "Papier machen wir nicht. Wir haben weder Zellstoff noch eine Papiermaschine.",
	"windpumpe": "Eine Windpumpe wird auf dem Hof gebaut, nicht am Fließband.",
	"energierouter": "Elektronische Steuergeräte? Dafür fehlt uns die Leiterplatten-Fertigung.",
	"co2app": "Eine App? Ich baue Dinge, die man anfassen kann.",
	"smarthome": "Das ist Software und Elektronik. Damit kenne ich mich nicht aus.",
	"algenduenger": "Algen sind etwas für Biologen, nicht für meine Maschinen.",
	"wasserrecycler": "Dafür bräuchten wir eine ganz andere Anlage. Das machen die Stadtwerke.",
}

# Lizenzen: Erfindung -> Anteil (z.B. 0.10), die Alte Fabrik baut und verkauft, wir bekommen den Anteil vom Umsatz
var licenses: Dictionary = {}

# Werkstatt-Vertraege: Meister Hans baut Erfindungen von Hand, Max bekommt einen Anteil vom Verkauf
const WERKSTATT_OK := ["kompostbox", "windpumpe", "recyclingpapier", "algenduenger"]
const WERKSTATT_UNITS := 150.0   # Stueck pro Jahr
# Wer den Vertrag macht: was aus Holz ist, baut Sepp im Saegewerk, den Rest Meister Hans
func _wk_ort(pid: String) -> String:
	return "saegewerk" if "holz" in prod.stoffe(pid) else "gewerbe"
# ---- Forschungshalle (Windkanal): eigenes Gebaeude, braucht Mitarbeiter ----
const MA_GEHALT := 700.0          # pro Mitarbeiter und Monat
const MA_ANZEIGE := 300.0         # Stellenanzeige
const MA_BONUS_STUNDEN := 3.0     # mehr Erfinder-Stunden pro Tag und Mitarbeiter
const MA_NAMEN := ["Anna Berg", "Tim Falk", "Lea Sommer", "Jonas Roth", "Mia Wendt", "Paul Kern", "Nora Heck", "Ben Auer"]
var mitarbeiter: int = 0
# Arbeiter in Max' eigenen Werken ab 1990 (Wunsch des Nutzers 22.12.2026): je Werk bis WERK_MA_MAX, jeder baut einen Auftrag mehr
# gleichzeitig und kostet MA_GEHALT jeden Monat
const WERK_MA_MAX := 3
var werk_ma: Dictionary = {}   # Werk-Art -> Anzahl

func _werk_ma_summe() -> int:
	var n := 0
	for k in werk_ma:
		n += int(werk_ma[k])
	return n

func _werk_ma_liste(t: String) -> Array:
	var n: int = int(werk_ma.get(t, 0))
	var l: Array = []
	if n < WERK_MA_MAX:
		l.append(["ein", "✔ Arbeiter einstellen (%d von %d) · %d € jeden Monat" % [n, WERK_MA_MAX, int(MA_GEHALT)], true])
	else:
		l.append(["info", "Mehr als %d Arbeiter passen nicht in die Halle." % WERK_MA_MAX, false])
	if n > 0:
		l.append(["weg", "👋 Einen Arbeiter entlassen (%d von %d)" % [n, WERK_MA_MAX], true])
	return l

func _werk_ma_tat(t: String, code: String) -> String:
	var n: int = int(werk_ma.get(t, 0))
	if code == "ein" and n < WERK_MA_MAX:
		werk_ma[t] = n + 1
		_rebuild_hand(true)
		return "Willkommen im Werk! Jetzt arbeiten hier %d. Ein Auftrag mehr läuft gleichzeitig, das Gehalt von %d € geht jeden Monat ab." % [n + 1, int(MA_GEHALT)]
	if code == "weg" and n > 0:
		werk_ma[t] = n - 1
		_rebuild_hand(true)
		return "Ein Arbeiter ist gegangen. Das spart %d € jeden Monat." % int(MA_GEHALT)
	return ""
var _anzeige_tage: float = -1.0   # >= 0: Stellenanzeige laeuft, noch so viele Tage
var _bewerber: String = ""
var _bewerber_fach: String = ""
# Das Team in der Forschungshalle (Wunsch des Nutzers 22.12.2026): [[Name, Fach]], Fach wie beim Lehrauftrag (Lehre.FACH).
# Wer ein Fach kann, macht Erfindungen dieses Fachs schneller (TEAM_FAKTOR).
var team: Array = []
const TEAM_FAKTOR := 0.85
var _ki_gesagt: Dictionary = {}   # Bauhinweise, die K.I. schon gegeben hat

func _halle() -> Dictionary:
	for t in ["forschungshalle", "maxlabor"]:   # das alte eigene Labor (aeltere Staende) zaehlt wie die Forschungshalle
		for o in objs:
			if o["owner"] == "player" and o["type"] == t:
				return o
	return {}

func _halle_plaetze() -> int:
	var h: Dictionary = _halle()
	return 0 if h.is_empty() else mini(4, 1 + int(h["level"]))

func _halle_aktiv() -> bool:
	return not _halle().is_empty() and mitarbeiter >= 1

# Einmal je Geraet: Am iPhone klingt K.I. mit einer nachgeladenen Stimme viel schoener (Wunsch des Nutzers 26.12.2026).
# Apple laesst Apps Stimmen nicht selbst laden.
var _stimme_tipp_geprueft := false
func _stimme_tipp() -> void:
	if _stimme_tipp_geprueft or _ki._nachricht != "" or einfuehrung.offen():
		return
	_stimme_tipp_geprueft = true
	var stimme = load("res://scripts/Stimme.gd")
	var c := ConfigFile.new()
	c.load("user://einstellungen.cfg")
	if not stimme.an() or bool(c.get_value("spiel", "stimme_tipp", false)) or not stimme.nur_einfach():
		return
	c.set_value("spiel", "stimme_tipp", true)
	c.save("user://einstellungen.cfg")
	_ki.zeige(stimme.TIPP)

# K.I. sagt, wann Max etwas bauen soll
var _ki_takt: float = 0.0

func _ki_bauhinweise(dt: float) -> void:
	if _ki == null or dash == null:
		return
	_ki_takt += dt
	if _ki_takt >= 3.0:
		_stimme_tipp()
	if _ki_takt < 3.0:
		return
	_ki_takt = 0.0
	if treff.ki_hinweis():
		return
	if not _ki_gesagt.has("demo") and not _demo_werke().is_empty():
		_ki_gesagt["demo"] = true
		_ki.zeige("📢 Max, vor den Werken ohne Filter marschieren Demonstranten! Sie wollen saubere Luft. Das drückt die Zufriedenheit in der Stadt (je Werk etwas). Bau Filter ein. Brachvogel nimmt erst welche, wenn der Druck auf den Bürgermeister zu groß wird.")
		return
	var brett: String = auftraege.ki_tipp() if _ki._nachricht == "" else ""
	if brett != "":
		_ki.zeige(brett)
		return
	for t in BAU_BRAUCHT.keys():
		if _ki_gesagt.has(t) or not _build_ok(t) or _bau_sperre(t) != "" or not NEW_BUILDINGS.has(t):
			continue
		var da := false
		for o in objs:
			if o["owner"] == "player" and (o["type"] == t or String(o.get("bau_t", "")) == t):
				da = true
		if da:
			continue
		_ki_gesagt[t] = true
		var gn: int = _bau_g(t)
		var platz := "" if not _plot_fuer(t).is_empty() else ("Dafür brauchst du erst ein freies Grundstück%s (Bauen, dann „Kaufen“)." % ((" %dx%d" % [gn, gn]) if gn > 1 else ""))
		_ki.sage("bau_jetzt", {"gebaeude": String(NEW_BUILDINGS[t][0]), "platz": platz})
		return
	if _year() >= 1990 and not _ki_gesagt.has("handelsfirma"):
		_ki_gesagt["handelsfirma"] = true
		if _bau_objekt("handelsfirma").is_empty():
			_ki.sage("handel_bauen", {"preis": projekte.punkte(_bau_preis("handelsfirma"))})
			return
	if _build_ok("forschungshalle") and _halle().is_empty() and not _ki_gesagt.has("halle_bauen") and _year() >= 1990 and (("mechanik" in skills) or ("windrad" in researched)):
		_ki_gesagt["halle_bauen"] = true
		_ki.sage("halle_bauen")
	elif not _halle().is_empty() and mitarbeiter == 0 and not _ki_gesagt.has("halle_personal"):
		_ki_gesagt["halle_personal"] = true
		_ki.sage("halle_personal")

# Admin (Wunsch des Nutzers): der Spieler "admin" darf alles, auch im fertigen Spiel (Name ist vergeben, nur mit Passwort)
# Wunsch des Nutzers (1.1.2027): In seinem Konto „Michael“ sind Staumauer und Seilbahn einmal gleich fertig
func _projekte_fuer_michael() -> void:
	if String(NetworkManager.user_name).strip_edges().to_lower() != "michael" or _ki_gesagt.has("michael_v1"):
		return
	_ki_gesagt["michael_v1"] = true
	var stadt = auftraege.stadt
	for id in ["staudamm", "seilbahn"]:
		stadt.stand[id] = stadt.MONATE
		if stadt.aktiv == id:
			stadt.aktiv = ""

func _ist_admin() -> bool:
	return OS.is_debug_build() or String(NetworkManager.user_name).strip_edges().to_lower() == "admin"

# Admin-Schalter in den Einstellungen: spaetere Jahrzehnte offen, alles ansehen und ohne Sperren bauen
# (ohne Erfindung und Material, Geld und Grundstueck braucht es weiter). Wird nicht gespeichert.
var _admin_zukunft: bool = false

# Alle drei Monate meldet sich K.I. mit etwas Neuem (Wunsch des Nutzers): abwechselnd eine Erfindung,
# die Max jetzt angehen kann, oder ein Quiz (AI-Coins, wenn gleich die erste Antwort stimmt)
var _ki_monat: int = 0

# Kann Max gerade weder etwas Neues bauen noch erfinden (alles laeuft schon oder das Geld fehlt)?
# Nur dann schlaegt K.I. die kleinen Spiele am Auftragsbrett vor (Wunsch des Nutzers 23.12.2026).
func _nichts_zu_tun() -> bool:
	if not _bau_voll() and NEW_BUILDINGS.keys().any(func(t): return _build_ok(t) and _bau_sperre(t) == "" and _owned_of_type(t).is_empty() and _money_ok(_bau_preis(t))):
		return false
	return not (_pending.size() < _erf_plaetze() and _erf_offen().any(func(p): return not p in _pending and _missing(p).is_empty() and _money_ok(_mat_preis(p))))

func _ki_monatstipp() -> void:
	if _ki == null or _ki._nachricht != "" or TileWorldScript.SIM:
		return
	# Am iPhone: nach dem ersten fertigen Bauwerk einmal fragen, ob K.I. an das Spiel erinnern darf (Wunsch des Nutzers 29.12.2026)
	if Erinnerung.geht() and not Erinnerung.gefragt() and objs.any(func(o): return o["owner"] == "player" and NEW_BUILDINGS.has(o["type"])):
		Erinnerung.gefragt_merken()
		_ki.wichtig(Erinnerung.TEXT_FRAGE, "📣 Ja, erinnere mich", func(): _show_toast(Erinnerung.setze(true)))
		_ki_oeffnen = true
		return
	if not _ki_gesagt.has("felder"):   # Wunsch des Nutzers 23.12.2026
		_ki_gesagt["felder"] = true
		_ki.zeige("🌾 Max, Felder und Bauern sind wichtig für die Umwelt: Sie machen unser Essen und pflegen die Landschaft. Bau zuerst einen Bauernhof, dann kannst du Felder anlegen.")
		return
	if not _ki_gesagt.has("dunst_aus") and _fuehrung_text() == "" and _welt.dunst_an and klima.smog() > 0.5:   # Wunsch des Nutzers 28.12.2026
		_ki_gesagt["dunst_aus"] = true
		_ki.zeige("☁ Max, stört dich der Dunst über der Stadt? " + KIWissenScript.DUNST_AUS)
		return
	if _recyclinghof_fertig() and _ki_container():   # die Station stand schon, bevor es den Hinweis gab
		return
	if not _ki_gesagt.has("wohnbau_tipp") and _fuehrung_text() == "":   # Wunsch des Nutzers 28.12.2026
		var gruende: Array = objs.filter(func(o): return _gefoerdert(o) and _stadt_angebot(o))
		if not gruende.is_empty():
			_ki_gesagt["wohnbau_tipp"] = true
			gruende.sort_custom(func(a, b): return int(a["groesse"]) > int(b["groesse"]))
			var gid: String = String(gruende[0]["id"])
			_ki.wichtig("🏘️ Max, hinter dem Dom entsteht ein Wohnviertel. Der Baugrund kostet dort nur 30 %, wenn du Wohnhäuser baust. Ein Wohnblock braucht je Bewohner viel weniger Boden als einzelne Häuser: So bleibt mehr Wiese übrig.", "📍 Grund ansehen", func(): _ansehen(gid))
			return
	if _ki_freier_grund():
		return
	if _ki_badeanstalt():
		return
	_ki_monat += 1
	if _ki_monat % 3 != 0:
		return
	var erst_quiz: bool = (_ki_monat / 3) % 2 == 0
	for runde in 2:
		if erst_quiz == (runde == 0):
			for j in range(_year(), 1979, -1):
				var q: Array = klima.quiz_frage(j)
				if not q.is_empty():
					_ki.zeige("🧠 Max, Lust auf ein Quiz? Eine Frage zum Jahr %d. Stimmt gleich deine erste Antwort, gibt es %s." % [j, aicoins.text(klima.QUIZ_COINS)], KIHelferScript.ROBOTER_NEU, q)
					return
		else:
			for pid in PRODUCT_ORDER:
				if pid in researched or pid in _pending or pid == "stahl" or filt.FILTER.has(pid) or _ki_gesagt.has("erf_" + pid):
					continue
				if not _prod_ok(pid) or not _prod_visible(pid) or not _missing(pid).is_empty():
					continue
				_ki_gesagt["erf_" + pid] = true
				_ki.zeige("💡 Max, jetzt kannst du etwas Neues erfinden: %s. %s Schau im Reiter „Erfinden“ nach!" % [PRODUCTS[pid][0], String(KatalogScript.NUTZEN.get(pid, ["", ""])[1])])
				_ki.nur_solange(func(): return not (pid in researched) and not _pending.has(pid))
				return

# Mitarbeiter direkt an der Forschungshalle suchen (dieselben Karten stehen auch im Bauen-Fenster)
func _personal_aktionen() -> void:
	var pl: int = _halle_plaetze()
	_info.text += "\n\n🧑‍🔬 Mitarbeiter: %d von %d. Der Windkanal braucht mindestens einen, jeder kostet %d € jeden Monat." % [mitarbeiter, pl, int(MA_GEHALT)]
	var dann := func(tat: Callable):
		tat.call()
		_show_popup.call_deferred("")
	if _bewerber != "":
		_add_action("✔ %s einstellen" % _bewerber, 0.0, dann.bind(_einstellen))
		_add_action("🙅 Ablehnen", 0.0, dann.bind(_ablehnen))
	elif _anzeige_tage >= 0.0:
		_info.text += "\n⏳ Die Stellenanzeige läuft noch %d Tage." % int(ceil(_anzeige_tage))
	elif mitarbeiter < pl:
		_add_action("📢 Stellenanzeige aufgeben", MA_ANZEIGE, dann.bind(_stelle_ausschreiben))
	if mitarbeiter > 0:
		_add_action("👋 Einen Mitarbeiter entlassen", 0.0, dann.bind(_kuendigen))

# Dasselbe im Raum der Halle
func _personal_liste() -> Array:
	var l: Array = []
	var pl: int = _halle_plaetze()
	if _bewerber != "":
		l.append(["ja", "✔ %s einstellen (Fach: %s)" % [_bewerber, _fach_text(_bewerber_fach)], mitarbeiter < pl])
		l.append(["nein", "🙅 Ablehnen", true])
	elif _anzeige_tage >= 0.0:
		l.append(["info", "⏳ Die Anzeige läuft noch %d Tage" % int(ceil(_anzeige_tage)), false])
	elif mitarbeiter < pl:
		l.append(["anzeige", "📢 Stellenanzeige aufgeben, %d € einmalig" % int(MA_ANZEIGE), _money_ok(MA_ANZEIGE)])
	if mitarbeiter > 0:
		l.append(["weg", "👋 Einen Mitarbeiter entlassen (%d von %d)" % [mitarbeiter, pl], true])
	return l

func _personal_tat(code: String) -> String:
	match code:
		"ja":
			_einstellen()
			return "Willkommen im Team! Jetzt sind es %d." % mitarbeiter
		"nein":
			_ablehnen()
			return "Die Stelle bleibt frei."
		"anzeige":
			_stelle_ausschreiben()
			return "Es hat sich sofort jemand gemeldet." if _bewerber != "" else "Die Anzeige läuft."
		"weg":
			_kuendigen()
			return "Ein Mitarbeiter wurde entlassen."
	return ""

func _stelle_ausschreiben() -> void:
	if _halle().is_empty() or mitarbeiter >= _halle_plaetze() or _anzeige_tage >= 0.0 or _bewerber != "":
		return
	if not _pay(MA_ANZEIGE):
		return
	_anzeige_tage = 0.0 if skills.size() >= 2 else 45.0
	_show_toast("Stellenanzeige geschaltet." if _anzeige_tage > 0.0 else "Ein Uni-Absolvent hat sich sofort gemeldet!")
	_anzeige_vor(0.0)   # sofort gemeldet: der Bewerber ist gleich da
	_rebuild_hand(true)

func _anzeige_vor(tage: float) -> void:
	if _anzeige_tage < 0.0:
		return
	_anzeige_tage = maxf(0.0, _anzeige_tage - tage)
	if _anzeige_tage <= 0.0:
		_anzeige_tage = -1.0
		_bewerber = _freier_name()
		_bewerber_fach = lehre.FACH.keys()[randi() % lehre.FACH.size()]
		_show_toast("%s hat sich auf deine Stelle beworben. Klick auf die Forschungshalle: einstellen." % _bewerber)
		_rebuild_hand(true)

func _einstellen() -> void:
	if _bewerber == "" or mitarbeiter >= _halle_plaetze():
		return
	mitarbeiter += 1
	team.append([_bewerber, _bewerber_fach])
	_team_abgleich()
	_show_toast("%s arbeitet jetzt in der Forschungshalle. Gehalt: %d EUR im Monat." % [_bewerber, int(MA_GEHALT)])
	_bewerber = ""
	_rebuild_hand(true)

func _ablehnen() -> void:
	_bewerber = ""
	_rebuild_hand(true)

func _fach_text(f: String) -> String:
	if not lehre.FACH.has(f):
		return "Allrounder"
	return "%s %s" % [lehre.FACH[f][1], lehre.FACH[f][0]]

func _freier_name() -> String:
	var frei: Array = MA_NAMEN.filter(func(n): return not team.any(func(t): return t[0] == n))
	return frei[randi() % frei.size()] if not frei.is_empty() else MA_NAMEN[randi() % MA_NAMEN.size()]

# team passt immer zur Zahl der Mitarbeiter (alte Spielstaende kannten nur die Zahl)
func _team_abgleich() -> void:
	while team.size() > mitarbeiter:
		team.pop_back()
	var faecher: Array = lehre.FACH.keys()
	while team.size() < mitarbeiter:
		var i: int = team.size()
		var n: String = MA_NAMEN[i % MA_NAMEN.size()]
		if team.any(func(t): return t[0] == n):
			n = _freier_name()
		team.append([n, faecher[i % faecher.size()]])

# Max macht die erste Erfindung, je zwei Mitarbeiter als Team die naechste; wer uebrig ist, hilft Max
func _team_aufgabe(i: int) -> String:
	if _pending.is_empty():
		return "wartet auf eine neue Erfindung (im Labor: „Was erfinden wir?“)"
	var k: int = mini(_pending.size(), _erf_plaetze())
	var nr: int = 0
	if i > 0 and (i - 1) / TEAM_GROESSE + 1 < k:
		nr = (i - 1) / TEAM_GROESSE + 1
	var pid: String = _pending[nr]
	return "%s %s, %s" % ["erfindet" if i == 0 or nr > 0 else "hilft bei", PRODUCTS[pid][0], _inv_rest_text(pid)]

func _team_zeilen() -> Array:
	var l: Array = [["info", "🧑 Max · Chef · %s" % _team_aufgabe(0), false]]
	for i in team.size():
		l.append(["info", "%s · %s · %s" % [team[i][0], _fach_text(String(team[i][1])), _team_aufgabe(i + 1)], false])
	if team.is_empty():
		l.append(["info", "Noch niemand eingestellt: „📢 Mitarbeiter suchen oder einstellen“", false])
	return l

func _team_karten() -> void:
	if _halle().is_empty():
		return
	_neue_zeile()
	_hand_cards.add_child(_card("👥", "Dein Team", "%d von %d" % [mitarbeiter, _halle_plaetze()], "Einstellen in der Forschungshalle: „📢 Mitarbeiter suchen oder einstellen“. Jeder kostet %d € jeden Monat und hilft mit. Je zwei sind ein Team und erfinden gleichzeitig eine eigene Sache. Wer das Fach kann, hilft noch mehr." % int(MA_GEHALT), true, Callable(), "kopf"))
	_hand_cards.add_child(_card("🧑", "Max", "Chef", _team_aufgabe(0), true, Callable()))
	for i in team.size():
		_hand_cards.add_child(_card(lehre.FACH.get(String(team[i][1]), ["", "🧑‍🔬"])[1], String(team[i][0]), _fach_text(String(team[i][1])), _team_aufgabe(i + 1), true, Callable()))

# Erfindungen schneller, wenn jemand im Team das Fach kann
func _team_faktor(pid: String) -> float:
	if _halle().is_empty():
		return 1.0
	for t in team:
		if klima.ERFINDUNG.has(String(t[1])) and klima.ERFINDUNG[String(t[1])].has(pid):
			return TEAM_FAKTOR
	return 1.0

func _kuendigen() -> void:
	if mitarbeiter > 0:
		mitarbeiter -= 1
		_team_abgleich()
		_show_toast("Ein Mitarbeiter wurde entlassen. Das spart %d EUR im Monat." % int(MA_GEHALT))
		_rebuild_hand(true)

# Lagerhalle und eigenes Montagewerk, dazu die laufenden Bestellungen
func _owned_anzahl(t: String) -> int:
	return objs.filter(func(o): return String(o["owner"]) == "player" and String(o["type"]) == t).size()

# Gebaeude der Art t, das Max gehoert (steht oder wird gerade gebaut)
func _bau_objekt(t: String) -> Dictionary:
	for o in objs:
		if String(o["owner"]) == "player" and (String(o["type"]) == t or String(o.get("bau_t", "")) == t):
			return o
	return {}

# Solar, Wind und Wasserkraft darf Max beliebig oft bauen (Wunsch des Nutzers 25.12.2026), wie Wohnhaeuser
const MEHRMALS := ["solar", "solarturm", "agripv", "wind", "windpark", "offshore", "riesenwindrad", "hoehenwind", "hybridkraftwerk", "kleinwasser", "flusskraft", "speicher",
	"solarthermie", "solarthermiegross", "solardach", "buergersolar", "carport", "ladepark", "zisterne",
	"getreidefeld", "kartoffelacker", "kleefeld", "bluehwiese", "sonnenblumen", "heckenacker", "weingarten", "hopfenfeld", "obsthof", "gewaechshaus",   # Felder, Parks und Natur (Wunsch des Nutzers 27.12.2026)
	"spielplatz", "sportplatz", "stadtpark", "schrebergarten", "froschteich", "urbangarden", "tinyforest", "stadtwald", "moor", "auwald",
	"sbahn", "parkride", "busbahnhof"]   # Bahnhoefe und Busbahnhof (Wunsch des Nutzers 27.12.2026)

static func _mehrmals(t: String) -> bool:
	return WOHNPLAETZE.has(t) or t in MEHRMALS

# Diese Bauwerke darf man mehrmals bauen: Dann steht neben "steht" eine zweite Karte zum Neubauen
func _bau_karten(t: String) -> Array:
	var l: Array = [_bau_karte(t)]
	if _mehrmals(t) and not _bau_objekt(t).is_empty() and not (BAU_PLOT.has(t) and _sonder_platz(t).is_empty()):
		l.append(_bau_karte(t, true))
	return l

func _bau_katalog_betrieb() -> void:
	for t in BETRIEBE:   # dieselben Karten wie bei den 1980ern
		for k in _bau_karten(t):
			k.custom_minimum_size.x = 240
			_hand_cards.add_child(k)
	# Laufende Auftraege stehen in der Uebersicht, Personal in der Forschungshalle: hier nur Gebaeude (Wunsch des Nutzers)

var werkstatt: Dictionary = {}   # Erfindung -> Max' Anteil (z.B. 0.40)
var _wk_gehandelt: Dictionary = {}

func _wk_einnahme(pid: String) -> float:
	if not _aktiv(pid):
		return 0.0
	return WERKSTATT_UNITS * float(PRODUCTS[pid][1]) * float(werkstatt.get(pid, 0.0)) * gewinn_faktor()

# Erfindungen, die dieses Werk gegen Anteil baut (nur von vor 1990), auch mit laufendem Vertrag
func _wk_offen(ort: String) -> Array:
	return WERKSTATT_OK.filter(func(pid): return _wk_ort(pid) == ort and not _nur_produktion(pid) and pid in researched and not sold.has(pid) and (werkstatt.has(pid) or _aktiv(pid)))

func _wk_monat(pid: String) -> float:   # mit Vertrag der vereinbarte Anteil, sonst 40 %
	return _wk_einnahme(pid) / 12.0 if werkstatt.has(pid) else WERKSTATT_UNITS * float(PRODUCTS[pid][1]) * _anteil_basis(pid) * gewinn_faktor() / 12.0

func _wk_abschluss(code: String) -> String:
	var teile: PackedStringArray = code.split("|")
	var pid: String = teile[0]
	var modus: String = teile[1]
	if werkstatt.has(pid) or modus == "info":
		return "Das läuft schon, Max."
	if not _aktiv(pid):
		return "Das kauft keiner mehr, Junge. %s" % _veraltet_grund(pid)
	var nm: String = String(PRODUCTS[pid][0])
	var rate: float = _anteil_basis(pid)
	var text := ""
	if modus == "verhandeln":
		_wk_gehandelt[pid] = true
		var w: float = randf()
		if w < 0.35:
			rate = 0.55
			text = "Hm. Du hast einen guten Draht zu mir, Junge. Fünfundfünfzig Prozent für dich, aber sag es keinem."
		else:
			text = "Es bleibt bei meinem Angebot. Material, Arbeit und die Halle kosten Geld."
			return text + " Möchtest du trotzdem abschließen?"
	else:
		text = "Abgemacht. Handschlag!"
	werkstatt[pid] = rate
	_vertrag_neu(pid, rate)
	_rebuild_hand()
	return "%s Ich baue ein Jahr lang %d Stück %s. Du bekommst %d Prozent, das sind etwa %d Euro im Monat." % [text, int(WERKSTATT_UNITS), nm, roundi(rate * 100.0), int(_wk_einnahme(pid) / 12.0)]
var deal_year: Dictionary = {} # Erfindung -> Jahr des Vertrags/Verkaufs
var lic_earned: Dictionary = {} # Erfindung -> bisher erhaltene Provision
var sold: Dictionary = {} # Erfindung -> Verkaufspreis (Rechte komplett an die Fabrik verkauft)
var _lic_blocked: Dictionary = {} # Erfindung -> Jahr, in dem erneut verhandelt werden darf
# Jede Erfindung verkauft sich nur begrenzte Zeit (Markt gesaettigt, Technik veraltet): 10 bis 15 Jahre
var res_year: Dictionary = {}   # Erfindung -> Jahr, in dem sie fertig wurde

func _life(pid: String) -> int:
	if VERALTET.has(pid):   # feste Jahreszahl mit Grund
		return int(VERALTET[pid][0]) - _res_year(pid)
	if pid in SAUBER_FAHREN:   # saubere Fahrzeuge bleiben gefragt
		return 999
	var p: float = float(PRODUCTS[pid][1])
	return 10 if p < 100.0 else (12 if p < 300.0 else 15)

# Wunsch des Nutzers: Saubere Fahrzeuge veralten nicht. Was alt und schmutzig ist, faellt mit einem echten Grund weg.
const SAUBER_FAHREN := ["ebike", "eauto", "ebus", "etaxi", "eroller", "lastenrad", "wasserstoffzug", "autobus", "eflug", "fahrradanhaenger", "dynamo", "alurad", "nabendynamo", "pedelec", "kurierrad", "paketrad"]
const VERALTET := {
	"biodieselmotor": [2010, "Motoren mit Biodiesel werden durch Elektroantriebe ersetzt."],
	"hybridauto": [2030, "Ab der vierten Dekade verkaufen sich Autos mit Verbrennungsmotor nicht mehr."],
	"dreiliter": [2030, "Ab der vierten Dekade verkaufen sich Autos mit Verbrennungsmotor nicht mehr."],
	"pluginhybrid": [2035, "Autos mit Verbrennungsmotor dürfen neu nicht mehr verkauft werden (EU-Regel ab 2035)."],
	"hybridbus": [2030, "Städte kaufen nur noch Busse ohne Abgas."],
	"sparlampe": [2023, "Energiesparlampen enthalten Quecksilber, die EU hat sie 2023 verboten. LEDs ersetzen sie."],
	"katalysator": [2000, "Alle neuen Autos haben ab Werk einen Katalysator, Nachrüsten braucht keiner mehr."],
}

func _veraltet_grund(pid: String) -> String:
	return String(VERALTET[pid][1]) if VERALTET.has(pid) else "Es gibt inzwischen Besseres."

func _res_year(pid: String) -> int:
	if not res_year.has(pid):
		res_year[pid] = _year()
	return int(res_year[pid])

# Verkauft sich die Erfindung noch?
func _aktiv(pid: String) -> bool:
	return _year() < _res_year(pid) + _life(pid)

func _rest_jahre(pid: String) -> int:
	return maxi(0, _res_year(pid) + _life(pid) - _year())

const LICENSE_UNITS := 100.0 # Stueckzahl pro Jahr, die die Fabrik herstellt und verkauft
const LICENSE_TEUER := 300.0 # ab diesem Stueckpreis verkauft sie immer weniger davon (teure Ware ist selten)
var _home_visits: int = 0
var _home_lab_seen: int = 0
var _besuche: Dictionary = {}   # Raum -> {"n": Besuche, "stand": was Max beim letzten Mal hatte}
var _tasks_panel: PanelContainer = null
var _ui_acc: float = 0.0
var _uhr_takt := 0.0
var _uhr_bogen: Node2D = null
const DAY_HOURS := 24.0       # Max' Tag: 24 Stunden, davon 10 fix Schlaf (Wunsch des Nutzers 27.12.2026)
const SCHLAF := 10.0
const ARBEITSTAG := 10.0      # Handwerker und Forscher: So viele Stunden arbeiten sie am Tag
const DAYS_PER_YEAR := 365.0

# Benoetigte Labor-Stufe nach Zeitalter der Erfindung
func _lab_need(pid: String) -> int:
	var y: int = int(PRODUCT_YEAR.get(pid, 1980))
	if y < 1990:
		return 1
	if y < 2000:
		return 2
	if y < 2010:
		return 3
	if y < 2020:
		return 4
	return 5

# Was fehlt fuer diese Erfindung? Liste von Texten (leer = alles da)
func _missing(pid: String) -> Array:
	var m: Array = []
	var need: int = _lab_need(pid)
	if lab_level < need:
		m.append("Labor Stufe %d" % need if lab_level > 0 else "Labor einrichten")
	var r: Array = REQ.get(pid, [[], []])
	for s in r[0]:
		if not (s in skills):
			m.append("Skill " + String(SKILLS[s][0]))
	for t in r[1]:
		if t == "windkanal" and _halle().is_empty():   # der Windkanal steht nur dort
			m.append("Forschungshalle")
		elif not (t in tools):
			m.append(String(TOOLS[t][0]))
		elif t == "windkanal" and not _halle_aktiv():
			m.append("Forschungshalle mit Mitarbeiter")
	return m

# Erklaert, wo man bekommt, was fuer die Erfindung fehlt (fuer Max' Antworten)
func _missing_help(pid: String) -> String:
	var lines: Array = []
	var need: int = _lab_need(pid)
	if lab_level < need:
		var lc: float = 0.0
		for lv in range(lab_level, need):
			lc += float(LAB_COSTS[lv])
		lines.append("Labor Stufe %d: Karte „Labor“ in der Leiste unten, einrichten bzw. ausbauen (zusammen %d €)." % [need, int(lc)])
	var r: Array = REQ.get(pid, [[], []])
	for sid in r[0]:
		if sid in skills:
			continue
		var sd: Array = SKILLS[sid]
		if _learning.has(sid):
			lines.append("Skill %s: den lernst du gerade, noch %d Tage." % [sd[0], int(ceil(float(_learning[sid])))])
			continue
		var t: String = "Skill %s: Klicke auf der Karte die Universität an und wähle „Uni-Kurs“ (%d €, 4 h pro Tag, 3 Monate)" % [sd[0], int(sd[3])]
		if int(sd[4]) > 0 and _year() < 1990:
			t += " oder die Alte Fabrik und „Praktikum“ (gratis, 6 h pro Tag, %d Monate)" % (int(sd[4]) * 3)
		t += "."
		if int(sd[2]) > _year():
			t = "Skill %s: gibt es erst ab %d." % [sd[0], int(sd[2])]
		lines.append(t)
	for tid in r[1]:
		if tid in tools:
			continue
		var td: Array = TOOLS[tid]
		if int(td[3]) > _year():
			lines.append("%s: gibt es erst ab %d." % [td[0], int(td[3])])
		else:
			lines.append("%s: im Werkzeug-Laden (Karte „Shop“), %d €." % [td[0], int(td[2])])
	return "\n".join(lines)

# Kurzform fuer Karten: "Labor 2 ✖  ⚡ ✔  🔧 ✖"
func _req_chips(pid: String) -> String:
	var need: int = _lab_need(pid)
	var s: String = "Labor %d %s" % [need, "✔" if lab_level >= need else "✖"]
	var r: Array = REQ.get(pid, [[], []])
	for sk in r[0]:
		s += "  %s%s" % [SKILLS[sk][1], "✔" if sk in skills else "✖"]
	for t in r[1]:
		s += "  %s%s" % [TOOLS[t][1], "✔" if t in tools else "✖"]
	return s

# owner: "city", "korf" oder "player"; forsale=false: kann man noch nicht kaufen
var objs: Array = [
	{"id": "werkzeugladen", "name": "Werkzeug-Laden", "kachel": Vector2i(5, 14), "groesse": 2, "rect": Rect2(), "owner": "city", "type": "laden", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": "Hier gibt es Lötkolben, Werkbank und alles fürs Labor."},
	{"id": "greissler", "name": "Greißler", "kachel": Vector2i(5, 16), "groesse": 2, "rect": Rect2(), "owner": "city", "type": "greissler", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": "Lebensmittel ums Eck. Wenn Max der Magen knurrt, gibt es hier eine Jause."},
	{"id": "dom", "name": "Dom", "kachel": Vector2i(1, 0), "groesse": 6, "rect": Rect2(), "owner": "city", "type": "denkmal", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": "Der Dom gehoert der Stadt und steht unter Denkmalschutz."},
	{"id": "rathaus", "name": "Rathaus", "kachel": Vector2i(0, 12), "groesse": 4, "rect": Rect2(), "owner": "city", "type": "denkmal", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": "Hier sitzt Buergermeister Lindner. Erst als Buergermeister (2020) gehoert es dir."},
	{"id": "fabrik", "name": "Alte Fabrik", "kachel": Vector2i(19, 8), "groesse": 5, "tiefe": 5, "rect": Rect2(), "owner": "korf", "type": "industrie", "level": 1, "emission": 130.0, "price": 40000.0, "forsale": true, "hint": ""},
	{"id": "gewerbegrund_1", "name": "Sägewerk mit Holzplatz", "kachel": Vector2i(2, 16), "groesse": 4, "rect": Rect2(), "owner": "city", "type": "saegewerk", "level": 1, "emission": 0.0, "price": 24000.0, "forsale": true, "hint": "Das Sägewerk von Sepp: Holz für Bretter und Balken, aus nachwachsendem Wald. Kauf es, dann kannst du es ausbauen."},
	{"id": "gewerbegrund_2", "name": "Gewerbegrund Süd", "kachel": Vector2i(18, 24), "groesse": 4, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 12000.0, "forsale": true, "hint": "Große Fläche, zum Beispiel für eine große Montagehalle."},
	{"id": "giesserei", "name": "Stahlwerk Eisenhart", "kachel": Vector2i(26, 15), "groesse": 6, "rect": Rect2(), "owner": "korf", "type": "industrie", "level": 1, "emission": 40.0, "price": 55000.0, "forsale": true, "hint": "Hier wird Eisen gegossen. Herr Eisenhart führt den Betrieb für Brachvogel."},
	{"id": "zementwerk", "name": "Zementwerk Steinbach", "kachel": Vector2i(26, 22), "groesse": 6, "rect": Rect2(), "owner": "korf", "type": "industrie", "level": 1, "emission": 35.0, "price": 60000.0, "forsale": true, "hint": "Hier wird Zement gebrannt. Frau Steinbach leitet das Werk für Brachvogel."},
	{"id": "glashuette", "name": "Glashütte Kristall", "kachel": Vector2i(2, 22), "groesse": 4, "rect": Rect2(), "owner": "kristall", "type": "industrie", "level": 1, "emission": 10.0, "price": 30000.0, "forsale": true, "hint": "Frau Kristall gehört die Glashütte selbst. Sie bläst Flaschen und Scheiben aus Glas."},
	{"id": "kraftwerk", "name": "Kohlekraftwerk", "kachel": Vector2i(19, 2), "groesse": 4, "rect": Rect2(), "owner": "korf", "type": "industrie", "level": 1, "emission": 250.0, "price": 250000.0, "forsale": true, "hint": ""},
	{"id": "uni", "name": "Universitaet", "kachel": Vector2i(-5, 7), "groesse": 4, "rect": Rect2(), "owner": "city", "type": "wohn", "level": 1, "emission": 0.0, "price": 25000.0, "forsale": false, "hint": ""},
	{"id": "gewerbe", "name": "Gewerbehalle", "kachel": Vector2i(8, 7), "groesse": 3, "rect": Rect2(), "owner": "korf", "type": "industrie", "level": 1, "emission": 50.0, "price": 30000.0, "forsale": true, "hint": ""},
	{"id": "altstadt_w", "name": "Altstadt West", "kachel": Vector2i(4, 7), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "wohn", "level": 1, "emission": 25.0, "price": 54000.0, "forsale": true, "hint": ""},
	{"id": "altstadt_r", "name": "Altstadt Ost", "kachel": Vector2i(1, 7), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "wohn", "level": 1, "emission": 25.0, "price": 66000.0, "forsale": true, "hint": ""},
	{"id": "altstadt_l", "name": "Max' Studentenbude", "kachel": Vector2i(5, 12), "groesse": 2, "rect": Rect2(), "owner": "player", "type": "wohn", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": "Deine Dachgeschosswohnung. Hier faengt alles an."},
	{"id": "wohnblock_nord", "name": "Wohnblock Nord", "kachel": Vector2i(8, 3), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "wohn", "level": 1, "emission": 20.0, "price": 60000.0, "forsale": true, "hint": "Mietshaus mit vielen kleinen Wohnungen."},
	{"id": "wohnblock_sued", "name": "Wohnblock Süd", "kachel": Vector2i(1, 17), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "wohn", "level": 1, "emission": 20.0, "price": 72000.0, "forsale": true, "hint": "Mietshaus mit vielen kleinen Wohnungen."},
	{"id": "wohnblock_industrie", "name": "Arbeiter-Wohnblock", "kachel": Vector2i(19, 14), "groesse": 3, "rect": Rect2(), "owner": "korf", "type": "wohn", "level": 1, "emission": 3.5, "price": 48000.0, "forsale": true, "hint": "Hier wohnen die Arbeiter der Fabriken, mitten im Ruß."},
	{"id": "wohnblock_ind2", "name": "Arbeiter-Wohnblock 2", "kachel": Vector2i(26, 7), "groesse": 3, "rect": Rect2(), "owner": "korf", "type": "wohn", "level": 1, "emission": 3.5, "price": 48000.0, "forsale": true, "hint": "Hier wohnen die Arbeiter der Fabriken, mitten im Ruß."},
	{"id": "wohnblock_ind3", "name": "Arbeiter-Wohnblock 3", "kachel": Vector2i(29, 7), "groesse": 3, "rect": Rect2(), "owner": "korf", "type": "wohn", "level": 1, "emission": 3.5, "price": 48000.0, "forsale": true, "hint": "Hier wohnen die Arbeiter der Fabriken, mitten im Ruß."},
	{"id": "wohnblock_ind4", "name": "Arbeiter-Wohnblock 4", "kachel": Vector2i(32, 7), "groesse": 3, "rect": Rect2(), "owner": "korf", "type": "wohn", "level": 1, "emission": 3.5, "price": 48000.0, "forsale": true, "hint": "Hier wohnen die Arbeiter der Fabriken, mitten im Ruß."},
	{"id": "wohnblock_ind5", "name": "Arbeiter-Wohnblock 5", "kachel": Vector2i(26, 10), "groesse": 3, "rect": Rect2(), "owner": "korf", "type": "wohn", "level": 1, "emission": 3.5, "price": 48000.0, "forsale": true, "hint": "Hier wohnen die Arbeiter der Fabriken, mitten im Ruß."},
	{"id": "wohnblock_ind6", "name": "Arbeiter-Wohnblock 6", "kachel": Vector2i(29, 10), "groesse": 3, "rect": Rect2(), "owner": "korf", "type": "wohn", "level": 1, "emission": 3.5, "price": 48000.0, "forsale": true, "hint": "Hier wohnen die Arbeiter der Fabriken, mitten im Ruß."},
	{"id": "wohnblock_ind7", "name": "Arbeiter-Wohnblock 7", "kachel": Vector2i(32, 10), "groesse": 3, "rect": Rect2(), "owner": "korf", "type": "wohn", "level": 1, "emission": 3.5, "price": 48000.0, "forsale": true, "hint": "Hier wohnen die Arbeiter der Fabriken, mitten im Ruß."},
	{"id": "wohnblock_ind8", "name": "Arbeiter-Wohnblock 8", "kachel": Vector2i(26, 3), "groesse": 3, "rect": Rect2(), "owner": "korf", "type": "wohn", "level": 1, "emission": 3.5, "price": 48000.0, "forsale": true, "hint": "Hier wohnen die Arbeiter der Fabriken, mitten im Ruß."},
	{"id": "wohnblock_ind9", "name": "Arbeiter-Wohnblock 9", "kachel": Vector2i(29, 3), "groesse": 3, "rect": Rect2(), "owner": "korf", "type": "wohn", "level": 1, "emission": 3.5, "price": 48000.0, "forsale": true, "hint": "Hier wohnen die Arbeiter der Fabriken, mitten im Ruß."},
	{"id": "wohnblock_ind10", "name": "Arbeiter-Wohnblock 10", "kachel": Vector2i(32, 3), "groesse": 3, "rect": Rect2(), "owner": "korf", "type": "wohn", "level": 1, "emission": 3.5, "price": 48000.0, "forsale": true, "hint": "Hier wohnen die Arbeiter der Fabriken, mitten im Ruß."},
	{"id": "kindergarten", "name": "Kindergarten", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "kindergarten", "level": 1, "emission": 0.0, "price": 18000.0, "forsale": true, "hint": ""},
	{"id": "schule", "name": "Schule", "kachel": Vector2i(-40, -40), "groesse": 4, "rect": Rect2(), "owner": "city", "type": "schule", "level": 1, "emission": 0.0, "price": 30000.0, "forsale": true, "hint": ""},
	{"id": "bankhaus", "name": "Stadtbank", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "bankhaus", "level": 1, "emission": 0.0, "price": 36000.0, "forsale": true, "hint": ""},
	{"id": "supermarkt", "name": "Supermarkt", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "supermarkt", "level": 1, "emission": 0.0, "price": 28000.0, "forsale": true, "hint": ""},
	{"id": "feuerwehr", "name": "Feuerwehr", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "feuerwehr", "level": 1, "emission": 0.0, "price": 32000.0, "forsale": true, "hint": ""},
	{"id": "rettung", "name": "Rettung", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "rettung", "level": 1, "emission": 0.0, "price": 20000.0, "forsale": true, "hint": ""},
	{"id": "krankenhaus", "name": "Krankenhaus", "kachel": Vector2i(-40, -40), "groesse": 4, "rect": Rect2(), "owner": "city", "type": "krankenhaus", "level": 1, "emission": 0.0, "price": 60000.0, "forsale": true, "hint": ""},
	{"id": "apotheke", "name": "Alte Apotheke", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "apotheke", "level": 1, "emission": 0.0, "price": 16000.0, "forsale": true, "hint": ""},
	{"id": "arzt", "name": "Arztpraxis", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "arzt", "level": 1, "emission": 0.0, "price": 16000.0, "forsale": true, "hint": ""},
	{"id": "polizei", "name": "Polizei", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "polizei", "level": 1, "emission": 0.0, "price": 26000.0, "forsale": true, "hint": ""},
	{"id": "altschule", "name": "Alte Schule", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "altschule", "level": 1, "emission": 0.0, "price": 22000.0, "forsale": true, "hint": ""},
	{"id": "unipark", "name": "Unipark", "kachel": Vector2i(-40, -40), "groesse": 7, "tiefe": 5, "rect": Rect2(), "owner": "city", "type": "denkmal", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": "Der Park vor der Universität, mit Pavillon, Kiosk und Stadtcafé. Große Bäume geben Schatten und verdunsten Wasser. Darum ist es an heißen Tagen im Park kühler als auf der Straße."},
	{"id": "friedhof", "name": "Friedhof", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "denkmal", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": "Ein stiller Ort neben dem Dom. Alte Friedhöfe sind auch grüne Inseln: In Mauern, Hecken und alten Bäumen leben viele Tiere."},
	{"id": "altbau_1", "name": "Altstadt-Haus 1", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "denkmal", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": "Dieses alte Haus in der Innenstadt gehört der Stadt und steht unter Denkmalschutz."},
	{"id": "altbau_2", "name": "Altstadt-Haus 2", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "denkmal", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": "Dieses alte Haus in der Innenstadt gehört der Stadt und steht unter Denkmalschutz."},
	{"id": "altbau_3", "name": "Altstadt-Haus 3", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "denkmal", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": "Dieses alte Haus in der Innenstadt gehört der Stadt und steht unter Denkmalschutz."},
	{"id": "altbau_4", "name": "Altstadt-Haus 4", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "denkmal", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": "Dieses alte Haus in der Innenstadt gehört der Stadt und steht unter Denkmalschutz."},
	{"id": "altbau_5", "name": "Altstadt-Haus 5", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "denkmal", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": "Dieses alte Haus in der Innenstadt gehört der Stadt und steht unter Denkmalschutz."},
	{"id": "altbau_6", "name": "Altstadt-Haus 6", "kachel": Vector2i(-40, -40), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "denkmal", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": "Dieses alte Haus in der Innenstadt gehört der Stadt und steht unter Denkmalschutz."},
	{"id": "plot_old_quarry", "name": "Alter Steinbruch", "kachel": Vector2i(-3, 4), "groesse": 2, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 15000.0, "forsale": true, "hint": ""},
	{"id": "plot_coal_yard", "name": "Kohle-Lagerplatz", "kachel": Vector2i(23, 4), "groesse": 2, "rect": Rect2(), "owner": "korf", "type": "leer", "level": 0, "emission": 0.0, "price": 35000.0, "forsale": true, "hint": ""},
	{"id": "plot_empty_field", "name": "Brachland am Ostufer", "kachel": Vector2i(22, 14), "groesse": 2, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 8000.0, "forsale": true, "hint": ""},
	{"id": "bauplatz_nord", "name": "Acker im Norden", "kachel": Vector2i(-6, 4), "groesse": 2, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 12000.0, "forsale": true, "hint": ""},
	{"id": "bauplatz_berg", "name": "Bergkuppe am Gipfel", "kachel": Vector2i(35, -42), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 9000.0, "forsale": true, "hint": "Oben auf dem Berg weht viel Wind: gut für ein Windrad, eine Messstation oder den Sender."},
	{"id": "bauplatz_berg2", "name": "Bergkuppe über dem Wald", "kachel": Vector2i(27, -32), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 9000.0, "forsale": true, "hint": "Oben auf dem Berg weht viel Wind: gut für ein Windrad, eine Messstation oder den Sender."},
	{"id": "bauplatz_alm", "name": "Almplatz am Bach", "kachel": Vector2i(36, -33), "groesse": 2, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 3000.0, "forsale": true, "hint": "Auf der Alm ist nur Platz für Almhütten."},
	{"id": "bauplatz_alm2", "name": "Almplatz an der Klamm", "kachel": Vector2i(40, -31), "groesse": 2, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 3000.0, "forsale": true, "hint": "Auf der Alm ist nur Platz für Almhütten."},
	{"id": "bauplatz_alm3", "name": "Almplatz beim Tunnel", "kachel": Vector2i(35, -26), "groesse": 2, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 3000.0, "forsale": true, "hint": "Auf der Alm ist nur Platz für Almhütten."},
	{"id": "bauplatz_alm4", "name": "Almplatz unter der Burg", "kachel": Vector2i(31, -33), "groesse": 2, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 3000.0, "forsale": true, "hint": "Auf der Alm ist nur Platz für Almhütten."},
	{"id": "bauplatz_hochalm", "name": "Hochalm am Schneegipfel", "kachel": Vector2i(51, -51), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 12000.0, "forsale": true, "hint": "Hoch oben weht der Wind stärker als im Tal: der beste Platz für ein Windrad."},
	{"id": "bauplatz_hochalm2", "name": "Hochalm am Grat", "kachel": Vector2i(47, -47), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 12000.0, "forsale": true, "hint": "Hoch oben weht der Wind stärker als im Tal: der beste Platz für ein Windrad."},
	{"id": "bauplatz_hochalm3", "name": "Hochalm über dem Wald", "kachel": Vector2i(55, -47), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 12000.0, "forsale": true, "hint": "Hoch oben weht der Wind stärker als im Tal: der beste Platz für ein Windrad."},
	{"id": "bauplatz_hochalm4", "name": "Hochalm an der Kletterwand", "kachel": Vector2i(52, -43), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 12000.0, "forsale": true, "hint": "Hoch oben weht der Wind stärker als im Tal: der beste Platz für ein Windrad."},
	{"id": "burg", "name": "Burg auf dem Berg", "kachel": Vector2i(30, -39), "groesse": 3, "rect": Rect2(), "owner": "city", "type": "denkmal", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": "Die alte Burg gehört der Stadt. Sie steht oben, weil man von dort weit sieht. Dicke Mauern halten im Sommer kühl, ganz ohne Strom."},
	{"id": "bauplatz_wehr", "name": "Bauplatz im Fluss (Wehr)", "kachel": Vector2i(12, 9), "groesse": 4, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 12000.0, "forsale": true, "hint": "Genau so breit wie der Fluss. Hier darf nur ein Wasserkraftwerk gebaut werden."},
	{"id": "bauplatz_wehr2", "name": "Bauplatz im Fluss (Wehr 2)", "kachel": Vector2i(12, 2), "groesse": 4, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 12000.0, "forsale": true, "hint": "Genau so breit wie der Fluss. Hier darf nur ein Wasserkraftwerk gebaut werden."},
	{"id": "bauplatz_wehr3", "name": "Bauplatz im Fluss (Wehr 3)", "kachel": Vector2i(12, 13), "groesse": 4, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 12000.0, "forsale": true, "hint": "Genau so breit wie der Fluss. Hier darf nur ein Wasserkraftwerk gebaut werden."},
	{"id": "bauplatz_wehr4", "name": "Bauplatz im Fluss (Wehr 4)", "kachel": Vector2i(12, 19), "groesse": 4, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 12000.0, "forsale": true, "hint": "Genau so breit wie der Fluss. Hier darf nur ein Wasserkraftwerk gebaut werden."},
	{"id": "bauplatz_steg", "name": "Bauplatz am Flussufer", "kachel": Vector2i(14, 24), "groesse": 2, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 8000.0, "forsale": true, "hint": "Im flachen Wasser gleich an der Straße. Hier darf nur eine Anlegestelle für Boote gebaut werden."},
	{"id": "bauplatz_fluss", "name": "Bauplatz am Fluss", "kachel": Vector2i(8, 12), "groesse": 2, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 15000.0, "forsale": true, "hint": ""},
	{"id": "bauplatz_ost", "name": "Wiese am Ostufer", "kachel": Vector2i(19, 17), "groesse": 2, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 12000.0, "forsale": true, "hint": ""},
	{"id": "bauplatz_sued", "name": "Bauplatz Südstadt", "kachel": Vector2i(4, 17), "groesse": 2, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": 14000.0, "forsale": true, "hint": ""},
]

var dash = null
var _welt # TileWorld: Boden, Strassen, Gebaeudebilder
var _karten_ebene: Control   # Klickflaechen der Gebaeude, unter allen Menues
var _haze: ColorRect
var _area: Control
var _buttons: Dictionary = {}
# Spielerliste: aktuell nur Max, spaeter bis zu 6 Spieler (Besitzer "player" = Spieler am Zug)
const PLAYERS := [
	{"id": "p1", "name": "Max", "color": Color(0.3, 1.0, 0.4)},
]
var _cur_player: int = 0
var _rings: Dictionary = {}
const MAX_HOME := "altstadt_l" # Max' Zuhause
const MAX_TEX := "res://assets/max.png"
const MAX_IMG_H := 44.0 # Hoehe von Max im Stadtbild (Bildpunkte)
const MAX_SPEED := 230.0 # Bildpunkte pro Sekunde (zu Fuss)
# Max wird je Jahrzehnt schneller: [ab Jahr, Fahrzeug, Symbol, Tempo mal zu Fuss, Satz fuer die Jahresmeldung]. Alles ohne Abgase.
# Ab 2020 ist es Zukunft und erfunden (Robo-Shuttle gibt es als Versuch, die Magnetkapsel nicht).
const MAX_FAHRT := [
	[1980, "zu Fuß", "🚶", 1.0, ""],
	[1990, "Fahrrad", "🚲", 1.5, "Max fährt jetzt Fahrrad: schneller als zu Fuß und ganz ohne Abgase."],
	[2000, "E-Bike", "🚲", 2.0, "Max fährt jetzt E-Bike: Der Motor hilft beim Treten, und der Strom kann aus Sonne und Wind kommen."],
	[2010, "Elektroauto", "🚗", 3.0, "Max fährt jetzt Elektroauto: schnell, leise und ohne Auspuff. Wie sauber es ist, hängt vom Strom ab."],
	[2020, "Elektro-Shuttle", "🚐", 4.0, "Max nimmt jetzt ein selbstfahrendes Elektro-Shuttle. Solche Versuchs-Busse gibt es schon in echten Städten."],
	[2030, "Magnet-Kapsel", "🚄", 5.0, "Max reist jetzt in einer Magnet-Kapsel. Das ist erfunden: Die Schwebebahn fährt ohne Reibung und nur mit Ökostrom."]]

func _fahrt_nr() -> int:
	var nr: int = 0
	for i in MAX_FAHRT.size():
		if _year() >= int(MAX_FAHRT[i][0]):
			nr = i
	return nr

func _max_tempo() -> float:
	return MAX_SPEED * float(MAX_FAHRT[_fahrt_nr()][3])
var _max_loc: String = "altstadt_l" # Gebaeude, in/bei dem Max gerade ist
var _max_pos: Vector2 = Vector2.ZERO # Position (Bildpunkte)
var _max_sprite: TextureRect
var _max_walk: Tween = null
var _max_bob: float = 0.0
var _walking: bool = false
var _geht_zu := ""        # dorthin ist Max unterwegs: um den Tuerknopf dreht sich ein Kreis
var _kreis_an := false
var _pending: Array = [] # Erfindungen, die bis zum Jahreswechsel fertig werden
const RING_SCALE := 0.26
var _rauch_staerke: float = 1.0 # 0..1 aus dem CO2-Wert
var _popup: PanelContainer
var _title: Label
var _info: Label
var _actions: VBoxContainer
var _current: Dictionary = {}
var _bau_wunsch: String = ""   # Grundstueck, auf dem als Naechstes gebaut werden soll ("Hier bauen")
var _scale: float = 1.0
var _clock: Control
var _toast: PanelContainer     # Meldung oben in der Mitte
var _toast_text: Label
var _zieh_toast   # Meldung verschieben (Ziehen.gd)
var _toast_tw: Tween
var _skip: Button
var aicoins = preload("res://scripts/AICoins.gd").new(self)   # Beschleuniger und Jahressprung
var _awards: Dictionary = {}
var _ended: bool = false
var population: float = START_POP
var researched: Array = ["stahl"]
var stock: Dictionary = {}
var _offset: Vector2 = Vector2.ZERO
var _zoom: float = 3.8
var _pan: Vector2 = Vector2.ZERO
var _dragging: bool = false
var _drag_moved: float = 0.0
var _zoom_box: HBoxContainer
# Planungsmodus: Strassen, Wasser, Felder per Mausklick setzen
var _plan_mode: bool = false
var _plan_tool: String = "strasse"
const PLOT_TOOL := "plot_frei"
const PLOT_MAX := 6
var _plot_breite: int = 2   # Groesse neuer Bauplaetze, im Planen-Menue einstellbar
var _plot_tiefe: int = 2
var _plan_toggle: Button
var _plan_box: VBoxContainer
var _plan_tools: VBoxContainer
var _plan_scroll: ScrollContainer
var _plan_painting: bool = false
var _plan_last: Vector2i = Vector2i(-9999, -9999)
const PLAN_TOOLS := [
	["hand", "🖐️ Karte schieben"], ["bewegen", "✋ Verschieben"], ["weg", "🗑️ Abreißen, entfernen"],
	["plot_frei", "🏗️ Bauplatz setzen"],
	["", "Straßen und Wege"], ["strasse", "🛣️ Neue Straße"], ["strasse_alt", "🧱 Alte Straße (Pflaster)"], ["landstrasse", "🛣️ Landstraße (ohne Gehsteig)"], ["zeichen", "🚸 Ampel und Schilder"], ["parkplatz", "🅿️ Parkplatz"], ["parkplatz_sand", "🅿️ Parkplatz aus Sand"], ["autobahn", "🛣️ Autobahn (ab 2000)"], ["auffahrt", "↗️ Auf- und Abfahrt (ab 2000)"], ["bruecke", "🛤 Brücke (ab 1990)"], ["ueberfuehrung", "🛤 Überführung (ab 1990)"], ["unterfuehrung", "🕳️ Unterführung (ab 1990)"], ["sperre", "🚧 Straßensperre"], ["strasse_weg", "❌ Straße weg"], ["pfad", "🥾 Kleiner Weg"], ["pfad_asphalt", "🚶 Fußweg aus Asphalt (ab 1990)"], ["pfad_weg", "❌ Weg weg"], ["radweg", "🚲 Radweg"], ["radweg_weg", "❌ Radweg weg"], ["wanderweg", "🥾 Wanderweg"], ["wanderweg_weg", "❌ Wanderweg weg"],
	["", "Schienen"], ["gleis", "🛤️ Schienen"], ["gleis_strom", "⚡ Schienen mit Strom"], ["gleis_weg", "❌ Schienen weg"], ["signal", "🔴 Signal"], ["prellbock", "⛔ Prellbock"],
	["", "Strom"], ["umspann", "🔌 Umspannstation (3x3)"], ["holzmast", "⚡ Mast aus Holz"], ["strommast", "⚡ Hochspannungsmast"],
	["", "Gelände"], ["neu_huegel2", "⛰️ Kleiner Hügel (2x2)"], ["neu_huegel3", "⛰️ Hügel (3x3)"], ["neu_huegel4", "⛰️ Großer Hügel (4x4)"],
	["neu_steine", "🪨 Steine"], ["neu_felsen", "🪨 Felsen"], ["planieren", "🚜 Planieren"],
	["neu_baum_laub", "🌳 Laubbaum setzen"], ["neu_baum_nadel", "🌲 Tanne setzen"],
	["gras", "🌱 Wiese"], ["wasser", "💧 Wasser"], ["bach", "🌊 Bach"], ["bach_weg", "❌ Bach weg"], ["neu_teich", "💧 Teich (2x2)"], ["sand", "🏖️ Sand"], ["feld", "🌾 Acker"],
	["", "Schmuck"], ["neu_bank", "🪑 Bank"], ["neu_liege", "🛋️ Liege"], ["neu_gartentisch", "⛱️ Gartentisch mit Sessel"],
	["neu_brunnen", "⛲ Brunnenplatz (2x2)"],
]
# Selber bauen kostet Geld, je Feld oder je Stueck (Wunsch des Nutzers 28.12.2026: nicht mehr gratis, ab 50 Euro).
# Abreissen, Verschieben, Wiese und Wasser bleiben kostenlos, ebenso Wege, die das Spiel von selbst baut.
const PLAN_PREIS := {"bach": 60, "pfad": 50, "pfad_asphalt": 80, "radweg": 80, "wanderweg": 50, "strasse_alt": 120, "landstrasse": 120, "strasse": 150, "parkplatz": 200, "parkplatz_sand": 80, "gleis": 250, "gleis_strom": 350, "signal": 400, "auffahrt": 2000, "umspann": 5000, "holzmast": 100, "strommast": 500,
	"neu_baum_laub": 50, "neu_baum_nadel": 50, "neu_bank": 80, "neu_liege": 100, "neu_felsen": 100, "neu_gartentisch": 150, "neu_teich": 400, "neu_brunnen": 500}
const PLAN_GROESSE := {"neu_huegel2": 2, "neu_huegel3": 3, "neu_huegel4": 4, "neu_steine": 1, "neu_baum_laub": 1, "neu_baum_nadel": 1, "neu_wald": 2, "neu_felsen": 1, "neu_bank": 1, "neu_liege": 1, "neu_gartentisch": 1, "neu_teich": 2, "neu_brunnen": 2}
var _plan_buttons: Dictionary = {}   # Werkzeug-Id -> Knopf im Planungsmodus
# Natur bindet CO2: Tonnen pro Jahr je Objekt (Baeume, Wald, See ...)
const NATUR_CO2 := {"baum_laub": 0.03, "baum_nadel": 0.03, "wald": 0.15, "huegel_wald": 0.5, "see": 0.4, "teich": 0.1, "bauernhof_felder": 0.3, "brunnen": 0.02}
# "↩ Zurueck" nimmt immer nur den letzten Schritt zurueck, bis alles wie am Anfang ist (Wunsch des Nutzers 26.12.2026)
var _schritte: Array = []          # [{"stand": Stand davor, "geld": dabei bezahlt}]
var _schritt_letzt: Dictionary = {}
var _schritt_geld: float = 0.0     # seit dem letzten Schritt bezahlt
var _schritt_uhr: float = 0.0
var _schritt_getan: bool = false  # hat der Spieler etwas angetippt? Was das Spiel selbst aendert, ist kein Schritt
var _plan_grab: Dictionary = {}   # {"art": "obj"|"land", "id"/"i", "g", "off": Vector2i}
const CARD_H := 150.0
const MAX_IDEEN := 10   # so viele Erfindungs-Ideen zeigt Max gleichzeitig
const QUESTS := [
	{"id": "q1", "text": "Richte dein Labor ein (Karte „Labor“, 400 €), kaufe im „Shop“ einen Lötkolben (100 €) und erfinde die Solar-Taschenlampe (Material 50 €).", "target": "altstadt_l", "reward": 200.0},
	{"id": "q2", "text": "Spare Geld und kaufe das Brachland am Fluss (Bauen, dann „Kaufen“, 8.000 €).", "target": "plot_empty_field", "reward": 300.0},
	{"id": "q3", "text": "Baue deine erste saubere Anlage: zuerst die kleine Mini-Recycling-Station (Karte „Bauen“, 2.500 €), ab 1981 den Recyclinghof (10.000 €).", "target": "plot_empty_field", "reward": 0.0},
	{"id": "q4", "text": "Belege in der Universität deinen ersten Kurs, dann erfindest du große Produkte.", "target": "uni", "reward": 500.0},
	{"id": "q5", "text": "Erfinde in der Uni dein erstes großes Produkt (Karte „Erfinden“, ab 1985 das Windrad).", "target": "uni", "reward": 1000.0},
	{"id": "q6", "text": "Wenn Brachvogel pleite ist (ab 2020): Kaufe die Alte Fabrik und baue sie sauber um.", "target": "fabrik", "reward": 0.0},
	{"id": "q7", "text": "Bringe den CO2-Wert auf 0 bis 2040. Du schaffst das, Max!", "target": "", "reward": 0.0},
]
var _quest_i: int = 0
var _quest_drawn: bool = false # Auftragskarte muss gezogen werden
var _draw_btn: Button
var _ki: Control
var _ki_smog_gemeldet := false
var _arrow_bis: int = 0   # Pfeil zum Auftragsziel nur kurz zeigen, wenn die K.I. gefragt wurde
var _quest_label: Label
var _arrow: Label
var _arrow_off: float = 0.0
var _hand: PanelContainer
var _hand_cards: Container   # aktuelle Zeile: eine Gruppe steht immer in einer Zeile
var _hand_rows: VBoxContainer
const GRUND_SICHTBAR := 12      # so viele Grundstuecke stehen im Kaufen-Reiter (guenstigste zuerst)
const NEU_SICHTBAR := 3         # so viele offene Karten je Gruppe zu Beginn, der Rest kommt nach und nach
var _sel_win: PanelContainer = null
var _sel_title: Label = null
var _sel_open: bool = false
var _info_bar: HBoxContainer
var _hand_tabs: HBoxContainer
var _cat: String = "bauen"
var _hand_sig: String = ""
const CATEGORIES := [
	["inventar", "📋 Übersicht"],
	["bauen", "🏗️ Bauen & Kaufen"],
	["erfinden", "💡 Erfinden"],
	["lager", "📦 Lager"],
	["labor", "🔬 Labor"],
	["d_co2", "🌍 Klima"],
	["shop", "🛒 Shop"],
	["preise", "🏆 Preise"],
]

# --- Spielstand: wird automatisch gespeichert und beim Start geladen ---
const SAVE_PATH := "user://spielstand.save"
var _no_save: bool = false

func _save_game() -> void:
	if _no_save or dash == null or TileWorldScript.SIM:
		return
	var od: Dictionary = {}
	for o in objs:
		od[o["id"]] = {"owner": o["owner"], "type": o["type"], "level": o["level"], "emission": o["emission"], "forsale": o["forsale"], "bau_t": o.get("bau_t", ""), "alt_t": o.get("alt_t", ""), "bau_left": o.get("bau_left", 0), "bau_ganz": o.get("bau_ganz", 0.0), "modern": o.get("modern", ""), "modern_left": o.get("modern_left", 0.0), "modern_ganz": o.get("modern_ganz", 0.0), "look": o.get("look", ""), "ewerk": o.get("ewerk", false), "fern_doppel": o.has("fern_doppel"), "bus_ort": o.get("bus_ort", []), "bus_feld": o.get("bus_feld", [])}
	var d: Dictionary = {
		"v": 1, "tempo_v": 1, "uid": NetworkManager.user_id, "saved_at": Time.get_unix_time_from_system(), "year": int(TimelineManager.current_year), "capital": dash.player_capital, "co2": dash.current_co2,
		"population": population, "zuzug": _zuzug, "wegzug": _wegzug, "zu_summe": _zu_summe, "weg_summe": _weg_summe, "researched": researched, "pending": _pending, "inv_left": _inv_left, "inv_halb": true,
		"artikel": laden_art.speichern(), "lehre": lehre.speichern(), "erftest": erftest.speichern(), "einsatz": einsatz.speichern(), "auftraege": auftraege.speichern(), "learning": _learning, "learn_hpd": _learn_hpd, "skills": skills, "tools": tools, "lab_level": lab_level,
		"stock": stock, "awards": _awards, "quest_i": _quest_i, "quest_drawn": _quest_drawn, "ended": _ended,
		"max_loc": _max_loc, "home_visits": _home_visits, "home_lab_seen": _home_lab_seen, "huber_miete": huber_miete, "besuche": _besuche, "days_done": _days_done, "hunger": _hunger_in, "licenses": licenses, "vertrag_aus": vertrag_aus, "vertrag_rest": vertrag_rest, "vertrag_anteil": vertrag_anteil, "werkstatt": werkstatt, "produktion": prod.speichern(), "material": mat.speichern(), "antrag": antrag.speichern(), "gelaende": gelaende.speichern(), "handel": handel.speichern(), "filter": filt.speichern(), "quiz": klima.quiz, "ziel": ziel.speichern(), "verkauft": projekte.verkauft, "lagerkosten": projekte.lagerkosten, "mitarbeiter": mitarbeiter, "werk_ma": werk_ma, "bewerber": _bewerber, "bewerber_fach": _bewerber_fach, "team": team, "anzeige_tage": _anzeige_tage, "box_bau": _box_bau, "lab_left": _lab_left, "lab_untermiete": lab_untermiete, "ideen_ecke": ideen.speichern(), "bude": bude, "matpakete": matpakete, "fabrikjob": _job, "ai_coins": aicoins.coins, "bau_extra": _bau_extra, "bahn": _bahn_ort, "weiche": [_welt.bahn.weiche, _welt.bahn.wagen_zahl] + ([_welt.bahn.kreis._fern_y] if _welt.bahn.kreis.hat_fern() else []) if _welt.bahn != null and _welt.bahn.hat_weiche() else [], "kohle": kohle.speichern(), "lage_v": _lage_v, "gleis_v": _gleis_v, "brach": brach.speichern(), "bahnstrom": bahnstrom.elektrisch, "steg": steg.speichern(), "ki_gesagt": _ki_gesagt, "res_year": res_year, "sold": sold, "deal_year": deal_year, "lic_earned": lic_earned, "lic_blocked": _lic_blocked,
		"objs": od,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_var(d)
		f.close()
	else:
		Support.melde("Dein Spielstand lässt sich gerade nicht speichern", "Speichern: " + error_string(FileAccess.get_open_error()))

# Aeltere Staende (vor dem 24.12.2026): Was schon laeuft, wird auch 5-mal schneller fertig
func _schneller_umrechnen(d: Dictionary) -> void:
	for was in ["learning", "inv_left"]:
		for k in d[was]:
			d[was][k] = float(d[was][k]) / 5.0
	d["lab_left"] = float(d.get("lab_left", 0.0)) / 5.0
	for oid in d["objs"]:
		var s: Dictionary = d["objs"][oid]
		for was in ["bau_left", "bau_ganz", "modern_left", "modern_ganz"]:
			s[was] = float(s.get(was, 0.0)) / 5.0

# Wie viele Tage noch bis zur fertigen Erfindung? Ueberall Tage, wie beim Bauen und bei der Uni
func _inv_rest_text(pid: String) -> String:
	if _research_hours() <= 0.0:
		return "keine freie Zeit"
	return "noch " + _tage_text(float(_inv_left.get(pid, float(_inv_hours(pid)))) / _erf_je_stunden(pid))

func _load_game() -> bool:
	if TileWorldScript.SIM or not FileAccess.file_exists(SAVE_PATH):
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var d = f.get_var()
	f.close()
	if not (d is Dictionary) or int(d.get("v", 0)) != 1:
		return false
	if int(d.get("tempo_v", 0)) < 1:
		_schneller_umrechnen(d)
	TimelineManager.current_year = int(d["year"])
	dash.player_capital = float(d["capital"])
	dash.current_co2 = float(d["co2"])
	population = float(d["population"])
	_zuzug = int(d.get("zuzug", 0))
	_zu_summe = float(d.get("zu_summe", 0.0))
	_weg_summe = float(d.get("weg_summe", 0.0))
	ideen.laden(d.get("ideen_ecke", {}))
	bude = String(d.get("bude", "miete"))
	_wegzug = int(d.get("wegzug", 0))
	researched = d["researched"]
	_pending = d["pending"]
	_inv_left = d["inv_left"]
	if not d.has("inv_halb"):   # was schon laeuft, dauert auch nur noch halb so lang
		for p in _inv_left:
			_inv_left[p] = float(_inv_left[p]) / 2.0
	_learning = d["learning"]
	_learn_hpd = d["learn_hpd"]
	skills = d["skills"]
	tools = d["tools"]
	laden_art.laden(d.get("artikel", []))
	lab_level = int(d["lab_level"])
	stock = d["stock"]
	_awards = d["awards"]
	_quest_i = int(d["quest_i"])
	_quest_drawn = bool(d["quest_drawn"])
	_ended = bool(d["ended"])
	_max_loc = String(d["max_loc"])
	_home_visits = int(d["home_visits"])
	_home_lab_seen = int(d["home_lab_seen"])
	_besuche = d.get("besuche", {})
	_days_done = float(d["days_done"])
	_letzte_uhr = float(d.get("saved_at", 0.0))   # was seither vergangen ist, wird gleich nachgeholt
	_hunger_in = float(d.get("hunger", 120.0))
	licenses = d.get("licenses", {})
	werkstatt = d.get("werkstatt", {})
	vertrag_rest = d.get("vertrag_rest", {})
	vertrag_anteil = d.get("vertrag_anteil", {})
	vertrag_aus = d.get("vertrag_aus", {})
	if not d.has("vertrag_aus"):   # aeltere Staende
		for pid in vertrag_anteil:
			if not licenses.has(pid) and not werkstatt.has(pid):
				vertrag_aus[pid] = "werk" if FABRIK_NO.has(pid) else "fabrik"
	prod.laden(d.get("produktion", {}))
	handel.laden(d.get("handel", {}))
	mat.laden(d.get("material", {}))
	antrag.laden(d.get("antrag", {}))
	gelaende.laden(d.get("gelaende", {}))
	filt.laden(d.get("filter", {}))
	klima.quiz = d.get("quiz", {})
	ziel.laden(d.get("ziel", {}))
	mitarbeiter = int(d.get("mitarbeiter", 0))
	werk_ma = d.get("werk_ma", {})
	_bewerber = String(d.get("bewerber", ""))
	_bewerber_fach = String(d.get("bewerber_fach", ""))
	team = d.get("team", [])
	_team_abgleich()
	_anzeige_tage = float(d.get("anzeige_tage", -1.0))
	_box_bau = d.get("box_bau", [])
	_lab_left = float(d.get("lab_left", 0.0))
	lab_untermiete = bool(d.get("lab_untermiete", false))
	huber_miete = float(d.get("huber_miete", UNTERMIETE_MONAT))
	_bahn_ort = d.get("bahn", [])
	_weiche_alt = d.get("weiche", [])
	kohle.laden(d.get("kohle", {}))
	_lage_v = int(d.get("lage_v", 0))
	_gleis_v = int(d.get("gleis_v", 0))
	brach.laden(d.get("brach", {}))
	bahnstrom.elektrisch = bool(d.get("bahnstrom", false))
	steg.laden(d.get("steg", {}))
	lehre.laden(d.get("lehre", {}))
	erftest.laden(d.get("erftest", {}))
	einsatz.laden(d.get("einsatz", {}))
	auftraege.laden(d.get("auftraege", {}))
	aicoins.coins = int(d.get("ai_coins", aicoins.START))
	_bau_extra = int(d.get("bau_extra", 0))
	aicoins.auffrischen()
	matpakete = d.get("matpakete", [])
	_job = d.get("fabrikjob", {})
	_ki_gesagt = d.get("ki_gesagt", {})
	_projekte_fuer_michael()
	res_year = d.get("res_year", {})
	sold = d.get("sold", {})
	deal_year = d.get("deal_year", {})
	lic_earned = d.get("lic_earned", {})
	_lic_blocked = d.get("lic_blocked", {})
	projekte.laden(d)
	var od: Dictionary = d["objs"]
	_objs_stand = od.duplicate()
	for o in objs:
		if od.has(o["id"]):
			var s: Dictionary = od[o["id"]]
			o["owner"] = s["owner"]
			o["type"] = s["type"]
			o["level"] = s["level"]
			o["emission"] = s["emission"]
			o["forsale"] = (s["forsale"] and o["id"] != "uni") or o["id"] == "glashuette"   # Frau Kristall verkauft seit 29.12.2026, auch in alten Staenden; die Uni gehoert der Stadt und ist nie zu kaufen
			o["bau_t"] = s.get("bau_t", "")
			o["bau_left"] = float(s.get("bau_left", 0))
			o["bau_ganz"] = float(s.get("bau_ganz", 0.0))
			o["modern"] = s.get("modern", "")
			o["modern_left"] = float(s.get("modern_left", 0.0))
			o["modern_ganz"] = float(s.get("modern_ganz", 0.0))
			o["alt_t"] = s.get("alt_t", "")
			o["look"] = s.get("look", "")
			o["ewerk"] = s.get("ewerk", s.get("type", "") == "eautowerk")   # frueher gebaute E-Auto-Werke bleiben, was sie sind
			if s.get("fern_doppel", false):
				o["fern_doppel"] = true
			o["bus_ort"] = s.get("bus_ort", [])
			o["bus_feld"] = s.get("bus_feld", [])
			_sync_property(o)
	return true

func _after_load() -> void:
	_einzug_nachholen()
	_max_pos = _door_of(_max_loc)
	_place_max()
	if dash != null:
		dash.update_dashboard_ui()
	_grundpreise_neu()
	antrag.auffrischen()
	_refresh_all()
	_update_quest_ui()
	_rebuild_hand(true)
	_show_toast("Spielstand geladen: Jahr %d." % _year())

# Einstellungen: kompletter Neustart (Zeit, Geld, Karte, alles auf Anfang)
var _einst_layer: Control = null
const Recht = preload("res://scripts/RechtFenster.gd")
const Erinnerung = preload("res://scripts/Erinnerung.gd")

func _einstellungen() -> void:
	if _einst_layer != null:
		_einst_layer.queue_free()
	if _plan_mode:
		_set_plan_mode(false)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var layer := Control.new()
	layer.z_index = 100
	layer.size = vp
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(ev: InputEvent):   # neben das Fenster tippen schliesst es (am Handy immer ein Ausweg)
		if ev is InputEventMouseButton and ev.pressed and is_instance_valid(layer):
			layer.queue_free()
			_einst_layer = null)
	layer.add_child(dim)
	var pc := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.16, 0.11, 0.07, 0.98)
	st.border_color = Color(0.55, 0.38, 0.18)
	st.set_border_width_all(4)
	st.set_corner_radius_all(10)
	st.set_content_margin_all(18)
	pc.add_theme_stylebox_override("panel", st)
	layer.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.custom_minimum_size = Vector2(680, 0)
	var aussen := VBoxContainer.new()   # Kopfzeile bleibt stehen, nur v rollt (Wunsch des Nutzers)
	aussen.add_theme_constant_override("separation", 10)
	pc.add_child(aussen)
	var t := Label.new()
	t.text = "⚙️ Einstellungen"
	t.add_theme_font_size_override("font_size", 26)
	var kopf := HBoxContainer.new()   # Schliessen auch oben, nicht nur ganz unten
	aussen.add_child(kopf)
	aussen.add_child(v)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(t)
	var x_oben := Button.new()
	x_oben.text = "✖"
	x_oben.focus_mode = Control.FOCUS_NONE
	x_oben.custom_minimum_size = Vector2(48, 44)
	x_oben.pressed.connect(func():
		layer.queue_free()
		_einst_layer = null)
	kopf.add_child(x_oben)
	var planen := Button.new()
	planen.text = "🗺️ Stadt planen"
	planen.focus_mode = Control.FOCUS_NONE
	planen.custom_minimum_size = Vector2(0, 52)
	planen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	planen.pressed.connect(func():
		layer.queue_free()
		_einst_layer = null
		_stadt_planen())
	var erklaeren := Button.new()
	erklaeren.text = "🤖 Einführung ansehen"
	erklaeren.focus_mode = Control.FOCUS_NONE
	erklaeren.custom_minimum_size = Vector2(0, 52)
	erklaeren.pressed.connect(func():
		layer.queue_free()
		_einst_layer = null
		einfuehrung.zeige())
	_einst_zeile(v, "🎲 Spiel", [planen, erklaeren])
	var stimmen := Button.new()
	stimmen.text = "🔊 Stimme wählen"
	stimmen.focus_mode = Control.FOCUS_NONE
	stimmen.custom_minimum_size = Vector2(0, 52)
	stimmen.pressed.connect(func():
		layer.queue_free()
		_einst_layer = null
		load("res://scripts/StimmenFenster.gd").oeffne(self))
	var sprache := Button.new()   # Deutsch oder Englisch (Wunsch des Nutzers 25.12.2026)
	sprache.text = "🌐 Switch to English" if not Sprache.an else "🌐 Auf Deutsch wechseln"
	sprache.focus_mode = Control.FOCUS_NONE
	sprache.custom_minimum_size = Vector2(0, 52)
	sprache.pressed.connect(func():
		Sprache.waehle(not Sprache.an)
		layer.queue_free()
		_einst_layer = null
		_clock.queue_redraw()
		_einstellungen())
	_einst_zeile(v, "💭 Sprache", [stimmen, sprache])
	if musik != null:
		var stueck := Button.new()
		var laut := Button.new()
		var zeigen := func():
			stueck.text = "🎵 %s" % tr(musik.wahl_name() if musik.an else "Aus")
			laut.text = "🔊 %s" % tr(musik.laut_name())
			_musik_knopf()
		for k in [[stueck, func(): load("res://scripts/MusikFenster.gd").oeffne(self, zeigen)], [laut, musik.naechste_lautstaerke]]:
			k[0].focus_mode = Control.FOCUS_NONE
			k[0].pressed.connect(func():
				k[1].call()
				zeigen.call())
		zeigen.call()
		_einst_zeile(v, "🎵 Musik", [stueck, laut])
	if Erinnerung.geht():
		var erinnern := Button.new()
		erinnern.text = "📣 Nach 3 Tagen Pause: %s" % ("an" if Erinnerung.an() else "aus")
		erinnern.focus_mode = Control.FOCUS_NONE
		erinnern.pressed.connect(func():
			_show_toast(Erinnerung.setze(not Erinnerung.an()))
			erinnern.text = "📣 Nach 3 Tagen Pause: %s" % ("an" if Erinnerung.an() else "aus"))
		_einst_zeile(v, "📣 Erinnerung", [erinnern])
	# Name der Stadt aendern (Wunsch des Nutzers 22.12.2026)
	var name_feld := LineEdit.new()
	name_feld.text = Stadt.name_der_stadt()
	name_feld.max_length = 24
	name_feld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_feld.custom_minimum_size = Vector2(0, 44)
	var name_ok := Button.new()
	name_ok.text = "✔ Ändern"
	name_ok.focus_mode = Control.FOCUS_NONE
	name_ok.custom_minimum_size = Vector2(0, 44)
	var name_setzen := func(_x = null):
		Stadt.setze(name_feld.text)
		name_feld.text = Stadt.name_der_stadt()
		name_feld.release_focus()
		_rebuild_hand(true)
		_show_toast("Die Stadt heißt jetzt %s." % Stadt.name_der_stadt())
	name_ok.pressed.connect(name_setzen)
	name_feld.text_submitted.connect(name_setzen)
	_einst_zeile(v, "🏙️ Stadtname", [name_feld, name_ok])
	# Link zum Spiel per E-Mail weitergeben: oeffnet das E-Mail-Programm mit fertigem Text, Max drueckt dort auf Senden
	var mail_feld := LineEdit.new()
	mail_feld.placeholder_text = "E-Mail-Adresse"
	mail_feld.text = NetworkManager.user_email   # mit Konto: gleich die eigene Adresse, sonst eintippen
	mail_feld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mail_feld.custom_minimum_size = Vector2(0, 44)
	mail_feld.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
	var mail_ok := Button.new()
	mail_ok.text = "📤️ Link schicken"
	mail_ok.focus_mode = Control.FOCUS_NONE
	mail_ok.custom_minimum_size = Vector2(0, 44)
	var mail_senden := func(_x = null):
		var an: String = mail_feld.text.strip_edges()
		if not (an.contains("@") and an.get_slice("@", 1).contains(".")) or an.contains(" "):
			_show_toast("Bitte eine richtige E-Mail-Adresse eintippen, zum Beispiel name@beispiel.de.")
			return
		mail_feld.release_focus()
		DisplayServer.clipboard_set(SPIEL_LINK)
		if NetworkManager.user_email != "" and an.to_lower() == NetworkManager.user_email.to_lower() and NetworkManager.access_token != "":
			# an die eigene Adresse des Kontos: das Spiel schickt die Mail selbst
			var a: Dictionary = await NetworkManager.link_mail()
			if a.get("ok", false):
				_show_toast("Der Link ist unterwegs an %s. Schau auch im Spam-Ordner nach." % an)
				return
			var f: String = String(a.get("fehler", ""))
			if f == "zu_viele":
				_show_toast("Heute sind schon 3 Mails verschickt. Morgen geht es wieder. Der Link ist kopiert.")
				return
			# sonst weiter mit dem E-Mail-Programm
		OS.shell_open("mailto:%s?subject=%s&body=%s" % [an.uri_encode(), tr("Spiel mit: Green Tycoon").uri_encode(),
			(tr("Hallo!\n\nMach mit bei Green Tycoon: Wir machen aus %s eine grüne Stadt.\nHier geht es zum Spiel: %s\n") % [Stadt.name_der_stadt(), SPIEL_LINK]).uri_encode()])
		_show_toast("Dein E-Mail-Programm öffnet sich mit dem Link. Dort nur noch auf Senden drücken. Der Link ist auch kopiert.")
	mail_ok.pressed.connect(mail_senden)
	mail_feld.text_submitted.connect(mail_senden)
	_einst_zeile(v, "👥 Einladen", [mail_feld, mail_ok])
	var hilfe := Button.new()   # Nachricht an den Support (Wunsch des Nutzers 29.12.2026)
	hilfe.text = "📤️ Nachricht an den Support"
	hilfe.focus_mode = Control.FOCUS_NONE
	hilfe.pressed.connect(func(): Support.oeffne())
	_einst_zeile(v, "🤝 Hilfe", [hilfe])
	var admin_knoepfe: Array = []   # kommen ganz nach unten
	if _ist_admin():   # nur fuer den Admin: im Debug-Start oder angemeldet als "admin"
		for bis in [0, 2030]:
			var sim := Button.new()
			sim.text = "🤖 Jahrzehnt durchspielen" if bis == 0 else "🤖 Bis 2040 durchspielen"
			sim.focus_mode = Control.FOCUS_NONE
			sim.custom_minimum_size = Vector2(0, 52)
			sim.pressed.connect(func():
				layer.queue_free()
				_einst_layer = null
				_simulation_im_spiel(bis))
			admin_knoepfe.append(sim)
		var zuk := Button.new()
		zuk.text = "🔑 Spätere Jahrzehnte: %s" % ("an" if _admin_zukunft else "aus")
		zuk.focus_mode = Control.FOCUS_NONE
		zuk.custom_minimum_size = Vector2(0, 52)
		zuk.pressed.connect(func():
			_admin_zukunft = not _admin_zukunft
			zuk.text = "🔑 Spätere Jahrzehnte: %s" % ("an" if _admin_zukunft else "aus")
			_rebuild_hand(true)
			_show_toast("Spätere Jahrzehnte sind offen: Bauen und Erfinden zeigen alles, Bauen geht ohne Erfindung und Material." if _admin_zukunft else "Wieder wie im normalen Spiel."))
		admin_knoepfe.append(zuk)
		var geld := Button.new()
		geld.text = "💰 500.000 € aufs Konto"
		geld.focus_mode = Control.FOCUS_NONE
		geld.custom_minimum_size = Vector2(0, 52)
		geld.pressed.connect(func():
			dash.player_capital += 500000.0
			dash.update_dashboard_ui()
			_save_game()
			_show_toast("500.000 € sind auf deinem Konto."))
		admin_knoepfe.append(geld)
	if Recht.Texte.FERTIG:
		var recht: Array = []
		for r in [["📜 Regeln (AGB)", "agb"], ["🔒 Datenschutz", "datenschutz"]]:
			var rb := Button.new()
			rb.text = r[0]
			rb.focus_mode = Control.FOCUS_NONE
			rb.pressed.connect(func(): Recht.zeige(self, r[1]))
			recht.append(rb)
		_einst_zeile(v, "⚖️ Rechtliches", recht)
	var weg: Array = []   # was etwas loescht, steht zusammen in einer eigenen Zeile
	if CloudSpeicher.aktiv():   # nur mit Anmeldung
		var ab := Button.new()
		ab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ab.text = "🚪 Abmelden"
		ab.focus_mode = Control.FOCUS_NONE
		ab.custom_minimum_size = Vector2(0, 52)
		ab.pressed.connect(func():
			_save_game()
			await CloudSpeicher.hochladen()
			CloudSpeicher.nach_abmeldung_aufraeumen()
			NetworkManager.abmelden()
			ResetManager.reset_alles()   # nichts vom alten Spiel im Speicher lassen
			Stadt.setze(Stadt.STANDARD)   # der Name der Stadt gehoert zum Konto
			get_tree().change_scene_to_file("res://scenes/MainScreen.tscn"))
		var wer := Label.new()
		wer.text = NetworkManager.user_name
		wer.clip_text = true
		wer.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_einst_zeile(v, "🧑 Konto", [wer, ab])
		var mit: Array = []   # Apple und Google (Wunsch des Nutzers 29.12.2026), nur was eingerichtet ist
		for a in Anbieter.liste:
			var ak := Button.new()
			ak.icon = load("res://assets/login/%s.svg" % a)
			ak.add_theme_constant_override("icon_max_width", 22)
			ak.text = tr("✔ %s ist verknüpft" if Anbieter.verknuepft.has(a) else "Mit %s verknüpfen") % Anbieter.NAMEN[a]
			ak.focus_mode = Control.FOCUS_NONE
			ak.disabled = Anbieter.verknuepft.has(a)
			ak.pressed.connect(func():
				ak.disabled = true
				_save_game()   # im Web laedt die Seite neu
				await CloudSpeicher.hochladen()
				var satz: String = await Anbieter.verbinde(a)
				_show_toast(satz)
				if is_instance_valid(ak):
					ak.disabled = Anbieter.verknuepft.has(a)
					if ak.disabled:
						ak.text = tr("✔ %s ist verknüpft") % Anbieter.NAMEN[a])
			mit.append(ak)
		if not mit.is_empty():
			_einst_zeile(v, "🔑 Anmelden", mit)
		var konto := Button.new()
		konto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		konto.text = "✖ Konto löschen"
		konto.focus_mode = Control.FOCUS_NONE
		konto.custom_minimum_size = Vector2(0, 52)
		konto.pressed.connect(func():
			layer.queue_free()
			_einst_layer = null
			_confirm_buy("Dein Konto, dein Spielstand in der Cloud und das Spiel auf diesem Gerät werden gelöscht. Das kann niemand zurückholen. Danach musst du dich neu anmelden.", "", _konto_loeschen, "Konto wirklich löschen?", "Ja, Konto löschen"))
		weg.append(konto)
	var reset := Button.new()
	reset.text = "🗑️ Spiel neu anfangen"
	reset.focus_mode = Control.FOCUS_NONE
	reset.custom_minimum_size = Vector2(0, 52)
	reset.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reset.pressed.connect(func():
		layer.queue_free()
		_einst_layer = null
		_confirm_buy("Alles geht verloren: Jahr, Geld, Gebäude, Erfindungen und die Karte. Das Spiel beginnt wieder im Jahr 1980.", "", _new_game, "Wirklich alles zurücksetzen?", "Ja, ganz neu starten"))
	weg.push_front(reset)
	_einst_zeile(v, "⚠️ Löschen", weg)
	for b in weg:
		b.add_theme_color_override("font_color", Color(1.0, 0.62, 0.52))
	for i in range(0, admin_knoepfe.size(), 2):
		_einst_zeile(v, "🧪 Admin" if i == 0 else "", admin_knoepfe.slice(i, i + 2))
	pc.position = (vp - Vector2(460, 390)) / 2.0
	_einst_layer = layer
	add_child(layer)
	pc.reset_size()
	pc.position = ((vp - pc.get_combined_minimum_size()) / 2.0).max(Vector2(8, 8))
	fenster_rollbar(pc, true, v)

# Eine Zeile in den Einstellungen: links, worum es geht, rechts zwei gleich breite Felder oder Knoepfe (Wunsch des Nutzers 28.12.2026)
func _musik_knopf() -> void:
	_mus_b.text = "🎵 Musik" if musik.an else "🔇 Musik"

func _einst_zeile(v: Control, titel: String, dinge: Array) -> void:
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 10)
	v.add_child(reihe)
	var l := Label.new()
	l.text = titel
	l.custom_minimum_size = Vector2(150, 0)
	l.add_theme_font_size_override("font_size", 17)
	l.add_theme_color_override("font_color", Color(0.93, 0.87, 0.70))
	reihe.add_child(l)
	for d in dinge:
		d.custom_minimum_size = Vector2(250, 48)
		d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if d is Button:
			d.autowrap_mode = TextServer.AUTOWRAP_OFF
			for z in [["normal", Color(0.26, 0.19, 0.12)], ["hover", Color(0.34, 0.25, 0.16)], ["pressed", Color(0.2, 0.14, 0.09)]]:
				d.add_theme_stylebox_override(z[0], _leisten_kasten(z[1], Color(0.5, 0.38, 0.22), 2))
		reihe.add_child(d)

# Zu hohe Fenster rollen (Wunsch des Nutzers 22.12.2026, vor allem am Handy): ist das Fenster hoeher als der
# Bildschirm, kommt sein Inhalt in einen ScrollContainer; mit dem Finger wischen geht ueber Wischen.gd.
# inhalt: nur dieser Teil rollt (z. B. ohne Kopfzeile); sonst das ganze Fenster.
func fenster_rollbar(pc: Control, mitte: bool = true, inhalt: Control = null) -> void:
	await get_tree().process_frame
	if not is_instance_valid(pc) or pc.get_child_count() == 0:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	if inhalt == null:
		inhalt = pc.get_child(0)
	var eltern: Node = inhalt.get_parent()
	if inhalt is ScrollContainer or eltern is ScrollContainer or pc.get_combined_minimum_size().y <= vp.y - 16.0:
		return
	var rand: float = pc.get_combined_minimum_size().y - inhalt.get_combined_minimum_size().y
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size = Vector2(inhalt.get_combined_minimum_size().x + 12.0, vp.y - 16.0 - rand)
	var stelle: int = inhalt.get_index()
	eltern.remove_child(inhalt)
	sc.add_child(inhalt)
	inhalt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	eltern.add_child(sc)
	eltern.move_child(sc, stelle)
	pc.reset_size()
	if mitte:
		pc.position.y = 8.0
	else:
		pc.position.y = clampf(pc.position.y, 8.0, maxf(8.0, vp.y - pc.size.y - 8.0))

func _new_game() -> void:
	_no_save = true
	CloudSpeicher.loeschen()   # sonst kaeme der alte Stand aus der Cloud zurueck
	ResetManager.reset_alles()   # Jahr, Lager, Besitz, Tutorial ... auf Anfang
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	if FileAccess.file_exists("user://karte.save"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://karte.save"))
	var cfg := ConfigFile.new()   # nach dem Zuruecksetzen kommt die Geschichte wieder (Wunsch des Nutzers 22.12.2026)
	if cfg.load("user://einstellungen.cfg") == OK:
		cfg.erase_section_key("spiel", "intro_gesehen_" + NetworkManager.user_id)
		cfg.save("user://einstellungen.cfg")
	get_tree().change_scene_to_file("res://scenes/Intro.tscn")

# Der Roboter spielt auf dem echten Stand (scripts/Simulation.gd, im_spiel); der Stand davor wird gesichert
func _simulation_im_spiel(bis: int) -> void:
	var sim = load("res://scripts/Simulation.gd").new()
	sim.im_spiel = true
	sim.c = self
	sim.letzte = bis if bis > 0 else int(ziel.dek())
	add_child(sim)

func _notification(what: int) -> void:
	# Schliessen, Tab oder App verlassen, Handy in den Hintergrund: sofort speichern
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_save_game()
		if dash != null:
			Erinnerung.vormerken(self)

const TEST_BONUS := 0.0 # frueher 4000 (ist jetzt im Startkapital 5.000 enthalten); nur zum Testen: Zusatzkapital beim Spielstart (auf 0 setzen zum Abschalten)

func setup(dashboard) -> void:
	dash = dashboard
	if dash.has_node("TopBar"):   # Geld, CO2 und Jahr stehen unten in der Leiste
		dash.get_node("TopBar").visible = false
	var loaded: bool = _load_game()
	_gross_ziehen()
	_fabrik_tiefe()
	_strassen_zu_gebaeuden()
	_groessen_anpassen()
	if not loaded and dash != null and TEST_BONUS > 0.0:
		dash.player_capital += TEST_BONUS
		dash.update_dashboard_ui()
	if loaded:
		call_deferred("_after_load")
	call_deferred("_ki_start")
	var st := Timer.new()
	st.wait_time = 5.0
	st.autostart = true
	st.timeout.connect(_save_game)
	add_child(st)
	if dash != null and dash.has_signal("co2_changed"):
		dash.co2_changed.connect(_on_co2_changed)
	call_deferred("_rebuild_hand", true)
	call_deferred("_center_on", _door_of(_max_loc))
	if dash != null:
		call_deferred("_on_co2_changed", float(dash.current_co2))

var start_emission: Dictionary = {}   # id -> t CO2 zu Spielbeginn (fuer die Uebersicht)

# Bilder schon vor dem Aufbau im Hintergrund laden: die Entpackung (je Bild gut 20 ms) laeuft dann auf mehreren Kernen,
# waehrend der Hauptfaden die Stadt aufbaut (Wunsch des Nutzers 22.12.2026: Laden dauert zu lange)
func _bilder_vorladen(pfade: Array) -> void:
	for p in pfade:
		if ResourceLoader.exists(p) and ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			ResourceLoader.load_threaded_request(p)

func _gebaeude_pfade() -> Array:
	var l: Array = []
	for o in objs:
		var namen: Array = [String(BILD.get(o["id"], "")), String(o["type"]), String(o.get("bau_t", "")), String(o.get("alt_t", ""))]
		for nm in namen:
			if nm == "" or nm == "leer":
				continue
			var ers: String = String(TileWorldScript.BILD_ERSATZ.get(nm, nm))
			for st in range(1, 5):
				l.append(TileWorldScript.GEBAEUDE_PFAD % [ers, st])
	var jahr: int = _year()   # Autos, Laster und Menschen dieses Jahres
	var teil = load("res://scripts/VerkehrTeil.gd")
	for id in teil.BILDER:
		var bd: Array = teil.BILDER[id]
		if jahr < int(bd[1]) or jahr >= int(bd[2]):
			continue
		for lack in int(bd[5]):
			for r in ["_v", "_h"]:
				l.append(teil.BILD_PFAD % (id + ("_f%d" % lack if lack > 0 else "") + r))
	return l

func _ready() -> void:
	preload("res://scripts/ProjektTest.gd").zuruecklegen()   # App mitten im Projekt-Test beendet: alter Stand zurueck
	if Anbieter.meldung != "":   # Konto im Web gerade mit Apple oder Google verknuepft
		get_tree().create_timer(2.5).timeout.connect(func(): _show_toast(Anbieter.nimm_meldung()))
	_bilder_vorladen(_gebaeude_pfade())
	for o in objs:
		start_emission[o["id"]] = float(o["emission"])
	layer = -1
	_area = Control.new()
	_area.set_anchors_preset(Control.PRESET_FULL_RECT)
	_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_area)

	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.1, 0.12)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_area.add_child(bg)

	_welt = TileWorldScript.new()
	_bilder_vorladen(_welt.land.map(func(l): return TileWorldScript.LANDSCHAFT_PFAD % str(l[0])))
	_area.add_child(_welt)
	# Smog-Schleier ueber der ganzen Ansicht (je mehr CO2, desto dichter)
	_haze = ColorRect.new()
	_haze.set_anchors_preset(Control.PRESET_FULL_RECT)
	_haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_haze.color = Color(0.6, 0.58, 0.52, 0.0)
	_area.add_child(_haze)
	# Klickflaechen der Karte: eigene Ebene unter allen Menues. Klicks gehen nach der Reihenfolge im Baum,
	# sonst fangen spaeter angelegte Grundstuecke die Klicks auf die Leiste ab.
	_karten_ebene = Control.new()
	_karten_ebene.set_anchors_preset(Control.PRESET_FULL_RECT)
	_karten_ebene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_area.add_child(_karten_ebene)

	# Neues Spiel (keine gespeicherte Karte): Stadt zufaellig, aber schoen aufbauen
	var alte_karte: bool = _welt.hat_karte()
	if not alte_karte:
		_stadt_wuerfeln(true)
	for o in objs.duplicate():   # die Altstadt-Haeuser rund um den Dom gibt es nur in neuen Staedten (24.12.2026)
		if String(o["id"]).begins_with("altbau_") and not _welt.objekt_pos.has(o["id"]):
			objs.erase(o)
		elif TileWorldScript.Hochalm.platz(o["id"]):   # kommt dazu, sobald die Hochalm steht (_hochalm_anlegen)
			if not _welt.land.any(func(l): return l[0] == "hochalm"):
				objs.erase(o)
				_hoch_fehlt.append(o)
		elif _berg_platz(o) and not _welt.objekt_pos.has(o["id"]) and _welt.land.any(func(l): return l[0] == "berg"):   # alte Stadt mit dem kleinen Berg
			objs.erase(o)
			if not String(o["id"]).begins_with("bauplatz_berg"):
				_berg_fehlt.append(o)
		elif alte_karte and o["id"] in treff.PLAETZE and not _welt.objekt_pos.has(o["id"]) and not _welt.entfernt.has(o["id"]):
			objs.erase(o)
			treff.fehlen.append(o)   # kommt dazu, sobald Bahn und Kohlelager stehen
	for o in objs:
		if _welt.objekt_groesse.has(o["id"]):
			o["groesse"] = int(_welt.objekt_groesse[o["id"]])
		elif GROSS_VORHER.has(o["id"]):   # alte Karte: waechst erst nach dem Laden, siehe _gross_ziehen()
			o["groesse"] = GROSS_VORHER[o["id"]]
		if alte_karte and o["id"] == "fabrik":   # die Karte kennt nur die Breite; auf 5 x 5 waechst sie erst nach dem Laden
			o["tiefe"] = 3
	for o in objs:   # der Unipark ist nur an seinem festen Platz 5 Kacheln tief
		if o["id"] == "unipark" and _welt.objekt_pos.has("unipark") and _welt.objekt_pos["unipark"] != treff.PARK_ORT + Vector2i(0, 1 if _welt.haupt_y() == 6 else 0):
			o["tiefe"] = 4
			o["groesse"] = 4
	_arbeiterviertel_platzieren()
	# Vom Spieler geplante Aenderungen anwenden (Karte planen)
	for o in objs.duplicate():
		if _welt.entfernt.has(o["id"]):
			objs.erase(o)
	for o in objs:   # auch die Gruende von Anfang an kosten je nach Lage
		if o["type"] == "leer" and o["owner"] != "player":
			o["price"] = snappedf(float(o["price"]) * _lage_faktor(o["kachel"], int(o["groesse"]), _tiefe(o)), 100.0)
	for np in _welt.neue_plots:
		objs.append(_plot_dict(String(np["id"]), String(np["name"]), np["kachel"], int(np["groesse"]), int(np.get("tiefe", 0))))
		if np.has("von"):   # Rest eines eigenen Grundstuecks
			objs.back()["owner"] = "player"
			objs.back()["forsale"] = false
	_laden_vergroessern()
	_greissler_setzen()
	treff.setzen()
	_welt._ebene.add_child(treff)
	_welt._ebene.add_child(marktplatz)
	for o in objs:
		if _welt.objekt_pos.has(o["id"]):
			o["kachel0"] = o["kachel"]
			o["kachel"] = _welt.objekt_pos[o["id"]]
	_plaetze_reparieren()
	for o in objs:
		_objekt_ui(o)
	_wehr_zurueck()
	_max_namen()

	_haus_wege()
	_build_max()
	_build_popup()
	_build_hand()
	_ki = KIHelferScript.new()
	_area.add_child(_ki)
	_ki.kontext_cb = _ki_kontext
	_ki.quiz_cb = klima.quiz_antwort
	_ki.blase_auf.connect(func(): _toast.visible = false)   # sonst verdeckt die Meldung die Sprechblase
	_ki.wissen = KIWissenScript.new(self)
	_ki.hilfe_angefragt.connect(func():
		_arrow_bis = Time.get_ticks_msec() + 15000
		_place_arrow()
		get_tree().create_timer(15.2).timeout.connect(_place_arrow))
	_build_quest_ui()
	_build_hud()
	get_viewport().size_changed.connect(_layout)
	var pendel = load("res://scripts/SchienenZug.gd").new()   # Zug auf selbst gemalten Gleisen
	pendel.welt = _welt
	pendel.map = self
	_welt.add_child(pendel)
	_schienenzug = pendel
	_stellwerk = load("res://scripts/Stellwerk.gd").new()   # eigene Signale
	_stellwerk.welt = _welt
	_stellwerk.map = self
	_welt.add_child(_stellwerk)
	_refresh_all()
	if not _welt.startplots:
		_strassen_zu_gebaeuden()   # zuerst die Strassen, dann die Grundstuecke daneben
		_startplots_anlegen()
		_refresh_all()
	else:   # aelterer Spielstand: Feldblock und Grundstuecke spaeterer Jahrzehnte nachholen
		var block: bool = not _welt.feldblock and _feldblock()
		if _dekaden_grund() > 0 or block:
			_refresh_all()
	_grundpreise_neu()
	_layout()

# Eingang: in der Mitte der Seite, an der der Weg oder die Strasse ankommt.
# Vorne (sichtbare Seiten) hat Vorrang. aussen = am Grundstuecksrand, sonst ein Stueck drinnen.
func _door_of(id: String, aussen: bool = false) -> Vector2:
	var o: Dictionary = _find(id)
	var k := Vector2(o["kachel"])
	var g: int = int(o["groesse"])
	var tief: int = _tiefe(o)
	var beste := Vector2i(0, 1)
	var naechste := 999
	for d in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]:
		var lang: int = g if d.x == 0 else tief
		for schritt in mini(naechste, TileWorldScript.ZUFAHRT_MAX):
			var gefunden := false
			for l in [(lang - 1) / 2, lang / 2]:
				var t: Vector2i = o["kachel"]
				t += Vector2i(l, tief + schritt if d.y > 0 else -1 - schritt) if d.x == 0 else Vector2i(g + schritt if d.x > 0 else -1 - schritt, l)
				gefunden = gefunden or _ist_weg(t) or _welt.zufahrten.has(t)
			if gefunden:
				naechste = schritt
				beste = d
				break
	var mitte: Vector2 = k + Vector2(g, tief) / 2.0
	var rand_punkt: Vector2 = mitte + Vector2(beste) * Vector2(g, tief) / 2.0
	if aussen:
		return _welt.iso(rand_punkt)
	# kleiner gezeichnete Gebaeude: weiter hinein, bis zum Bild
	var rein: float = 0.35 + maxf(0.0, g - float(TileWorldScript.MASSSTAB.get(o["type"], TileWorldScript.MASSSTAB.get(o["id"], g)))) / 2.0
	return _welt.iso(rand_punkt - Vector2(beste) * rein)

func _build_max() -> void:
	_max_pos = _door_of(_max_loc)
	_max_sprite = TextureRect.new()
	_max_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_max_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_max_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_max_sprite.z_index = 20
	var tex: Texture2D = null
	if ResourceLoader.exists(_max_bild()):
		tex = load(_max_bild())
	_max_sprite.texture = tex
	_max_sprite.visible = tex != null
	_area.add_child(_max_sprite)

func _place_max() -> void:
	if _max_sprite == null:
		return
	var h: float = MAX_IMG_H * _scale
	var w: float = h * 0.33
	var t: Texture2D = _max_sprite.texture
	if t != null:   # breitere Bilder (Laufschritt, ausgestreckte Hand) nicht kleiner zeichnen
		w = maxf(w, h * t.get_width() / float(t.get_height()))
	_max_sprite.visible = not _nur_anruf()   # er sitzt zu Hause
	_max_sprite.size = Vector2(w, h)
	_max_sprite.pivot_offset = Vector2(w / 2.0, h)
	var hub: float = _welt.bruecken_hub(_welt.kachel_von(_max_pos)) + _welt.neue_bruecke_hub(_welt.kachel_von(_max_pos)) if _welt != null else 0.0   # oben auf der Bruecke
	_max_sprite.position = _offset + _max_pos * _scale - Vector2(w / 2.0, h) + Vector2(0, -(_max_bob + hub) * _scale)
	_fahrzeug_zeichen()

# Kleines Symbol ueber Max zeigt sein Fahrzeug (zu Fuss: keins)
func _fahrzeug_zeichen() -> void:
	if _max_sprite == null:
		return
	var l: Label = _max_sprite.get_node_or_null("Fahrzeug")
	if l == null:
		l = Label.new()
		l.name = "Fahrzeug"
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_max_sprite.add_child(l)
	var f: Array = MAX_FAHRT[_fahrt_nr()]
	l.text = String(f[2]) if _fahrt_nr() > 0 else ""
	var sz: Vector2 = _max_sprite.size
	var fs: int = clampi(int(sz.y * 0.2), 12, 40)
	l.add_theme_font_size_override("font_size", fs)
	l.size = Vector2(sz.x, fs * 1.4)
	l.pivot_offset = l.size / 2.0
	l.position = Vector2(0, -fs * 1.3)
	l.scale.x = _max_sprite.scale.x   # Spiegeln des Bildes ausgleichen, das Symbol bleibt aufrecht

# Ist hier ein Weg? (Strasse, Bruecke oder Platz)
func _ist_weg(t: Vector2i) -> bool:
	return _welt.strassen.has(t) or _welt.wege.has(t) or _welt.boden.get(t, "gras") == "platz" or _welt.park_weg(t)

func _kachel_mitte(t: Vector2i) -> Vector2:
	return _welt.iso(Vector2(t) + Vector2(0.5, 0.5))

# Wegkachel direkt am Gebaeude (naechste zum Eingang); sonst die naechste Wegkachel ueberhaupt
func _weg_am_haus(id: String) -> Vector2i:
	var o: Dictionary = _find(id)
	var a: Vector2i = o["kachel"]
	var g: int = int(o["groesse"])
	var tuer: Vector2 = _door_of(id)
	var beste := Vector2i(-9999, -9999)
	var bd := INF
	for x in range(-1, g + 1):
		for y in range(-1, _tiefe(o) + 1):
			if x >= 0 and y >= 0 and x < g and y < _tiefe(o):
				continue
			var t := a + Vector2i(x, y)
			if _ist_weg(t):
				var d: float = _kachel_mitte(t).distance_to(tuer)
				if d < bd:
					bd = d
					beste = t
	if beste.x > -9000:
		return beste
	for t in _welt.strassen.keys():
		var d2: float = _kachel_mitte(t).distance_to(tuer)
		if d2 < bd:
			bd = d2
			beste = t
	return beste

# Kuerzester Weg auf Strassen (Breitensuche); leer, wenn es keinen gibt
func _weg_suche(von: Vector2i, nach: Vector2i) -> Array:
	if von == nach:
		return [von]
	var vorher: Dictionary = {von: von}
	var warte: Array = [von]
	var i := 0
	while i < warte.size():
		var t: Vector2i = warte[i]
		i += 1
		for n in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var u: Vector2i = t + n
			if vorher.has(u) or not _ist_weg(u):
				continue
			vorher[u] = t
			if u == nach:
				var weg: Array = [u]
				var c: Vector2i = u
				while c != von:
					c = vorher[c]
					weg.push_front(c)
				return weg
			warte.append(u)
	return []

# ---- Anbindung: ohne Strasse oder Weg kommt Max in kein Gebaeude ----
const WEG_HINWEIS := "⚠️ Hier führt keine Straße und kein Weg hin. Max kommt nicht hinein. Bau eine Verbindung zur Stadt."
var _weg_gemeldet: Dictionary = {}   # id -> true (Hinweis schon gezeigt)

func _angebunden(id: String) -> bool:
	return not _welt.ohne_weg.has(id)

# Neue eigene Gebaeude ohne Anbindung melden, Warnzeichen auffrischen
func _pruefe_anbindung() -> void:
	for id in _weg_gemeldet.keys():
		if _angebunden(id):
			_weg_gemeldet.erase(id)
			if _rings.has(id):
				_rings[id].queue_redraw()
	for id in _welt.ohne_weg.keys():
		if _weg_gemeldet.has(id) or not _rings.has(id):
			continue
		if _plan_mode:
			return   # erst fertig planen lassen
		_weg_gemeldet[id] = true
		_rings[id].queue_redraw()
		var o: Dictionary = _find(id)
		if not o.is_empty() and o["owner"] == "player":
			var nm: String = String(NEW_BUILDINGS[o["bau_t"]][0]) if o["type"] == "baustelle" and NEW_BUILDINGS.has(o.get("bau_t", "")) else String(o["name"])
			_show_toast("⚠️ „%s“ hat keine Straße und keinen Weg. Klick das Gebäude an und bau eine Verbindung, sonst kommt Max nicht hinein." % nm)

# Liegt das Glasfaserkabel, bleibt Max zu Hause und ruft an (28.12.2026, Wunsch des Nutzers; Videoanruf.gd)
func _nur_anruf() -> bool:
	return auftraege != null and auftraege.stadt.fertig("glasfaser")

func _nach_hause() -> void:
	var heim: String = _heim_id()
	if _max_loc == heim and not _walking or _find(heim).is_empty():
		return
	for tw in [_max_walk, _max_bob_lauf]:
		if tw != null:
			tw.kill()
	_walking = false
	_max_bob = 0.0
	_max_loc = heim
	_max_steht()
	_set_max_pos(_door_of(heim))
	_redraw_rings()

# wozu: was Max dort macht. Unterwegs sagt eine kurze Meldung, wohin er geht (Wunsch des Nutzers 30.12.2026)
func _walk_max_to(id: String, done: Callable, wozu: String = "") -> void:
	if _nur_anruf():
		_nach_hause()
		_popup.visible = false
		done.call()
		return
	_welt._rechne_zufahrten()
	if not _angebunden(id):
		_show_toast("⚠️ Zu „%s“ führt keine Straße und kein Weg. Max kommt nicht hin. Bau erst eine Verbindung („Einstellungen“, dann „Stadt planen“)." % _schild_name(_find(id)))
		return
	_walking = true
	_geht_zu = id
	_popup.visible = false
	var target: Vector2 = _door_of(id)
	if _max_walk != null:
		_max_walk.kill()
	if _max_pos.distance_to(target) < 6.0:
		_walking = false
		done.call()
		return
	# Route: Tuer -> Weg am Haus -> Strassen entlang -> Weg am Ziel -> Tuer. Max geht nur auf Wegen.
	var punkte: Array = [_max_pos]
	var start_id: String = _max_loc if not _find(_max_loc).is_empty() else ""
	if start_id != "":
		var ta: Vector2i = _weg_am_haus(start_id)
		var tb: Vector2i = _weg_am_haus(id)
		var weg: Array = _weg_suche(ta, tb)
		punkte.insert(1, _door_of(start_id, true))   # durch den Eingang hinaus
		for t in weg:
			punkte.append(_kachel_mitte(t))
		punkte.append(_door_of(id, true))
	punkte.append(target)
	var gesamt := 0.0
	for i in range(1, punkte.size()):
		gesamt += (punkte[i - 1] as Vector2).distance_to(punkte[i])
	var tempo: float = _max_tempo()
	var dur_ges: float = gesamt / tempo
	var info := ""
	if _toast_bild != Engine.get_process_frames():   # sonst hat der Knopf gerade selbst etwas gesagt
		var ziel: String = tr(_schild_name(_find(id)))
		info = "🚶 Max ist unterwegs: %s" % ziel if wozu == "" else "🚶 Max ist unterwegs: %s. Dort bestellt er %s." % [ziel, wozu]
		_show_toast(info)
	_max_walk = create_tween()
	for i in range(1, punkte.size()):
		var von: Vector2 = punkte[i - 1]
		var nach: Vector2 = punkte[i]
		var seg: float = von.distance_to(nach)
		if seg < 1.0:
			continue
		_max_walk.tween_callback(func():
			if _max_sprite != null:
				_max_sprite.scale.x = 1.0 if nach.x >= von.x else -1.0
				_fahrzeug_zeichen())
		_max_walk.tween_method(_set_max_pos, von, nach, seg / tempo)
	# Wippen beim Gehen
	var steps: int = maxi(1, int(dur_ges / 0.3))
	var bob := create_tween()
	_max_bob_lauf = bob
	bob.set_loops(steps)
	bob.tween_method(_set_max_bob, 0.0, 6.0, 0.15)
	bob.tween_method(_set_max_bob, 6.0, 0.0, 0.15)
	_max_walk.tween_callback(func():
		_max_bob = 0.0
		_max_loc = id
		_walking = false
		_max_steht()
		_place_max()
		_redraw_rings()
		if info != "" and _toast_info == info:   # angekommen
			_toast.hide()
		done.call())

var _max_bob_lauf: Tween = null

# Knopf „Heim“: Max ist sofort in seinem aktuellen Labor (rote Tuer), ohne Labor daheim, egal wo er gerade ist.
# Mit Glasfaser arbeitet er zu Hause.
func _heim_sofort() -> void:
	if _raum_offen != null and is_instance_valid(_raum_offen):
		return
	_sofort_in(_heim_id() if _nur_anruf() else _buero_id())

func _sofort_in(id: String) -> void:
	var o: Dictionary = _find(id)
	var rk: String = _raum_key(o) if not o.is_empty() else ""
	if rk == "":
		return
	for tw in [_max_walk, _max_bob_lauf]:
		if tw != null:
			tw.kill()
	_walking = false
	_max_bob = 0.0
	_popup.visible = false
	_current = o
	_max_loc = String(o["id"])
	_set_max_pos(_door_of(_max_loc))
	_max_steht()
	_place_max()
	_redraw_rings()
	_open_room_now(rk)

func _set_max_pos(p: Vector2) -> void:
	_max_pos = p
	_place_max()

func _set_max_bob(v: float) -> void:
	_max_bob = v
	if _walking:
		_max_schritt()
	_place_max()

# Beim Gehen: vier Laufbilder. Gibt es fuer den Unternehmer noch keine, watschelt sein Standbild.
func _max_schritt() -> void:
	var zeit: int = Time.get_ticks_msec()
	var pfad: String = _max_lauf_muster() % (int(zeit / 160) % 4 + 1)
	if ResourceLoader.exists(pfad):
		_max_sprite.texture = load(pfad)
	else:
		_max_sprite.rotation = sin(zeit * 0.012) * 0.09

func _max_steht() -> void:
	_max_sprite.rotation = 0.0
	if ResourceLoader.exists(_max_bild()):
		_max_sprite.texture = load(_max_bild())

var _tuer: Button = null   # gruener Knopf "Hineingehen" im Gebaeude-Fenster

# Zeigt den Knopf bei jedem Gebaeude, das Max betreten kann. Ohne Strasse oder Weg ist er grau.
func _zeige_tuer(o: Dictionary) -> void:
	var raum: String = _raum_key(o)
	_tuer.visible = raum != ""
	if raum == "":
		return
	var anruf: bool = _nur_anruf() and o["id"] != _heim_id()
	var offen: bool = anruf or _angebunden(String(o["id"]))
	_tuer.disabled = not offen
	if anruf:
		_tuer.text = "💻 Anrufen"
	elif not offen:
		_tuer.text = "🚪 Hineingehen: erst einen Weg bauen"
	elif raum == "werkzeugladen":
		_tuer.text = "🛒 In den Laden hineingehen"
	elif o["id"] == _heim_id():
		_tuer.text = "🚪 Nach Hause gehen"
	else:
		_tuer.text = "🚪 Hineingehen"

var _popup_rolle: ScrollContainer
var _zieh_popup   # Gebaeude-Fenster am Titel verschieben (Ziehen.gd, Wunsch des Nutzers 23.12.2026)
var _popup_innen: VBoxContainer

func _build_popup() -> void:
	_popup = PanelContainer.new()
	_popup.visible = false
	_popup.z_index = 70   # ueber Zoom- und oberen Knoepfen (55), wie die grossen Fenster; Meldungen (80) bleiben darueber
	var grund := StyleBoxFlat.new()
	grund.bg_color = Color(0.13, 0.15, 0.13, 0.96)
	grund.border_color = Color(0.55, 0.78, 0.45)
	grund.set_border_width_all(2)
	grund.set_corner_radius_all(10)
	grund.set_content_margin_all(12)
	_popup.add_theme_stylebox_override("panel", grund)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	_popup.add_child(box)
	var griff := Panel.new()   # heller Strich oben: hier anfassen und verschieben
	var gs := StyleBoxFlat.new()
	gs.bg_color = Color(0.8, 0.9, 0.75, 0.8)
	gs.set_corner_radius_all(3)
	griff.add_theme_stylebox_override("panel", gs)
	griff.custom_minimum_size = Vector2(90, 6)
	griff.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	griff.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(griff)
	_zieh_popup = preload("res://scripts/Ziehen.gd").new(_popup, "gebaeude")
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 22)
	box.add_child(_title)
	_tuer = Button.new()   # immer gleich unter dem Namen
	_tuer.focus_mode = Control.FOCUS_NONE
	_tuer.custom_minimum_size = Vector2(340, 52)
	_tuer.clip_text = true
	_tuer.add_theme_font_size_override("font_size", 18)
	for z in [["normal", Color(0.2, 0.55, 0.28)], ["hover", Color(0.26, 0.66, 0.34)], ["pressed", Color(0.15, 0.42, 0.22)], ["disabled", Color(0.3, 0.32, 0.3)]]:
		var st := StyleBoxFlat.new()
		st.bg_color = z[1]
		st.set_corner_radius_all(8)
		st.set_content_margin_all(8)
		_tuer.add_theme_stylebox_override(z[0], st)
	_tuer.pressed.connect(_enter)
	box.add_child(_tuer)
	# Text und Knoepfe rollen, wenn das Fenster zu hoch wird: "Schliessen" bleibt immer sichtbar
	_popup_rolle = ScrollContainer.new()
	_popup_rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_popup_rolle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(_popup_rolle)
	_popup_innen = VBoxContainer.new()
	_popup_innen.add_theme_constant_override("separation", 8)
	_popup_innen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_popup_rolle.add_child(_popup_innen)
	_info = Label.new()
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.custom_minimum_size = Vector2(340, 0)
	_popup_innen.add_child(_info)
	_actions = VBoxContainer.new()
	_actions.add_theme_constant_override("separation", 6)
	_popup_innen.add_child(_actions)
	_actions.child_entered_tree.connect(_als_knopf)
	var close := Button.new()
	close.text = "Schliessen"
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(_close)
	box.add_child(close)
	_area.add_child(_popup)
	_popup.visibility_changed.connect(func(): if _popup.visible: _popup.move_to_front())   # Klicks gehoeren dem Fenster, nicht den verdeckten Knoepfen

# Karte mit Maus oder Finger schieben (29.12.2026, Wunsch des Nutzers: ganz herausgezoomt ging es fast nicht).
# Viele Bewegungen in einem Bild werden zusammengefasst, und die Stadt steht solange still, damit es fluessig laeuft.
const UEBER_RAND := 0.3   # so weit darf man ueber den Kartenrand hinaus schieben (Anteil vom Bildschirm)
const SCHIEB_RUHE := 200  # Millisekunden nach der letzten Bewegung geht das Leben weiter
var _schieb_offen := false
var _schieb_zeit := -9999
var _schieb_still := false

func _schiebe(rel: Vector2) -> void:
	_pan += rel
	_schieb_offen = true
	_schieb_zeit = Time.get_ticks_msec()

func _schieben_vor() -> void:
	if _schieb_offen:
		_layout(true)
	var still: bool = Time.get_ticks_msec() - _schieb_zeit < SCHIEB_RUHE
	if still != _schieb_still:
		_schieb_still = still
		_welt.process_mode = Node.PROCESS_MODE_DISABLED if still else Node.PROCESS_MODE_INHERIT

func _layout(nur_karte := false) -> void:
	_schieb_offen = false
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var welt: Vector2 = _welt.welt_groesse()
	var alt_scale: float = _scale
	_scale = maxf(vp.x / welt.x, vp.y / welt.y) * _zoom # Welt fuellt den ganzen Bildschirm
	var img_px: Vector2 = welt * _scale
	# Verschieben begrenzen: etwas ueber den Rand hinaus, damit man auch ganz herausgezoomt schieben kann
	var bau: Rect2i = _welt.BAULAND   # und immer bis zum Strich ganz aussen
	var ueber := Vector2(_welt.iso(Vector2(bau.end.x, bau.position.y)).x - welt.x, _welt.iso(Vector2(bau.end)).y - welt.y)
	for ax in [0, 1]:
		var extra: float = maxf((img_px[ax] - vp[ax]) / 2.0, 0.0) + vp[ax] * UEBER_RAND + ueber[ax] * _scale
		_pan[ax] = clampf(_pan[ax], -extra, extra)
	_offset = Vector2((vp.x - img_px.x) / 2.0, (vp.y - img_px.y) / 2.0) + _pan
	_welt.position = _offset
	_welt.scale = Vector2(_scale, _scale)
	for o in objs:
		var b: Button = _buttons[o["id"]]
		var r: Rect2 = o["rect"]
		b.position = _offset + r.position * _scale
		b.size = r.size * _scale
		if "welt_scale" in b:
			b.welt_scale = _scale
			b.flach = _ist_flach(o)
		var rg: Control = _rings[o["id"]]
		rg.position = b.position
		rg.size = b.size
		if not nur_karte or _scale != alt_scale:
			rg.queue_redraw()
	if nur_karte:   # beim Schieben und Zoomen bleibt die Bedienung, wo sie ist
		_place_max()
		_place_hand()
		_place_quest()
		_place_arrow()
		_place_popup()
		return
	if _rund_box != null:   # oben ganz rechts, links neben K.I. (Wunsch des Nutzers)
		_rund_platz.call_deferred()
		_knoepfe_oben()
	if _zoom_box != null:
		_zoom_box.position = Vector2(16, 10.0)
	if _plan_box != null:
		_plan_box.position = Vector2(16, 58.0)
	if _clock != null:
		var cvp: Vector2 = get_viewport().get_visible_rect().size
		_clock.position = Vector2(cvp.x - CLOCK_D - 10.0, 10.0)
	if _tasks_panel != null:
		_update_tasks_panel()
	_place_max()
	_place_hand()
	_place_quest()
	_place_arrow()
	_place_popup()

func _build_hud() -> void:

	_toast = PanelContainer.new()
	_toast.visible = false
	_toast.z_index = 80   # auch ueber den grossen Fenstern
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tst := StyleBoxFlat.new()
	tst.bg_color = Color(0.99, 0.96, 0.86, 0.98)
	tst.border_color = Color(0.3, 0.55, 0.25)
	tst.set_border_width_all(3)
	tst.border_width_left = 10
	tst.set_corner_radius_all(12)
	tst.shadow_color = Color(0, 0, 0, 0.45)
	tst.shadow_size = 8
	tst.content_margin_left = 20
	tst.content_margin_right = 16
	tst.content_margin_top = 9
	tst.content_margin_bottom = 9
	_toast.add_theme_stylebox_override("panel", tst)
	_toast_text = Label.new()
	_toast_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_text.add_theme_font_size_override("font_size", 18)
	_toast_text.add_theme_color_override("font_color", Color(0.16, 0.12, 0.05))
	_toast_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast.add_child(_toast_text)
	_area.add_child(_toast)
	_zieh_toast = preload("res://scripts/Ziehen.gd").new(_toast, "meldung")
	_zieh_toast.tipp = _toast.hide   # antippen: Meldung ist gleich weg (Wunsch des Nutzers)

	_zoom_box = HBoxContainer.new()
	_zoom_box.z_index = 55
	for spec in [["−", -0.4], ["+", 0.4]]:
		var zb := Button.new()
		zb.tooltip_text = "Karte kleiner" if spec[1] < 0.0 else "Karte größer"
		zb.draw.connect(_zeichne_lupe.bind(zb, spec[1] > 0.0))
		zb.focus_mode = Control.FOCUS_NONE
		zb.custom_minimum_size = Vector2(56, 44)
		var d: float = spec[1]
		zb.pressed.connect(func(): _set_zoom(_zoom + d))
		_zoom_box.add_child(zb)
	# Knopf: Wolken und Dunst an/aus (merkt sich die Wahl)
	var cfg := ConfigFile.new()
	cfg.load("user://einstellungen.cfg")
	var dunst_an: bool = bool(cfg.get_value("anzeige", "dunst", true))
	_welt.setze_dunst(dunst_an)
	var wb := Button.new()
	wb.text = "☁ aus" if dunst_an else "☁ an"
	wb.tooltip_text = "Wolken und Dunst an/aus"
	wb.focus_mode = Control.FOCUS_NONE
	wb.custom_minimum_size = Vector2(80, 44)
	wb.pressed.connect(func():
		var neu: bool = not _welt.dunst_an
		_welt.setze_dunst(neu)
		wb.text = "☁ aus" if neu else "☁ an"
		_dunstschleier()
		var c2 := ConfigFile.new()
		c2.load("user://einstellungen.cfg")
		c2.set_value("anzeige", "dunst", neu)
		c2.save("user://einstellungen.cfg"))
	_zoom_box.add_child(wb)
	var sb := Button.new()
	sb.text = "🔍 Suchen"
	sb.tooltip_text = "Gebäude suchen"
	sb.focus_mode = Control.FOCUS_NONE
	sb.custom_minimum_size = Vector2(100, 44)
	sb.pressed.connect(suche.auf)
	_zoom_box.add_child(sb)
	var stimme = load("res://scripts/Stimme.gd")   # Stimmen ein/aus, gilt fuer Raeume, Einfuehrung und K.I.
	var st_b := Button.new()
	st_b.text = "🔊 Stimme" if stimme.an() else "🔇 Stimme"
	st_b.tooltip_text = "Stimmen ein- oder ausschalten"
	st_b.focus_mode = Control.FOCUS_NONE
	st_b.custom_minimum_size = Vector2(100, 44)
	st_b.add_to_group("stimm_knopf")   # der Schalter im Raum beschriftet ihn mit
	st_b.pressed.connect(func():
		var an: bool = not stimme.an()
		var c4 := ConfigFile.new()
		c4.load("user://einstellungen.cfg")
		c4.set_value("spiel", "sprache_an", an)
		c4.save("user://einstellungen.cfg")
		if not an:
			stimme.stopp()
		else:
			stimme.sprich("Die Stimme ist an, Max.")   # gleich zu hoeren, ob der Ton geht
		st_b.text = "🔊 Stimme" if an else "🔇 Stimme")
	_zoom_box.add_child(st_b)
	if not TileWorldScript.SIM:   # Hintergrundmusik (Wunsch des Nutzers 29.12.2026)
		musik = preload("res://scripts/Musik.gd").new()
		add_child(musik)
		_mus_b = Button.new()
		_mus_b.tooltip_text = "Musik ein- oder ausschalten"
		_mus_b.focus_mode = Control.FOCUS_NONE
		_mus_b.custom_minimum_size = Vector2(96, 44)
		_mus_b.pressed.connect(func():
			musik.schalte(not musik.an)
			_musik_knopf())
		_musik_knopf()
		_zoom_box.add_child(_mus_b)
	var heim_b := Button.new()
	heim_b.text = "🏠 Heim"
	heim_b.tooltip_text = "Sofort in Max' Labor, ohne Fußweg"
	heim_b.focus_mode = Control.FOCUS_NONE
	heim_b.custom_minimum_size = Vector2(90, 44)
	heim_b.pressed.connect(_heim_sofort)
	_zoom_box.add_child(heim_b)
	var aend_b := Button.new()
	aend_b.text = "🛠️ Ändern"
	aend_b.tooltip_text = "Verschieben, abreißen, Straße oder Gleis ändern"
	aend_b.focus_mode = Control.FOCUS_NONE
	aend_b.custom_minimum_size = Vector2(110, 44)
	aend_b.pressed.connect(aendern.menue)
	_zoom_box.add_child(aend_b)
	_zoom_box.add_theme_constant_override("separation", 6)
	for b in _zoom_box.get_children():   # gleiche Farben wie die Leiste unten (Wunsch des Nutzers 28.12.2026)
		for z in [["normal", Color(0.2, 0.14, 0.09, 0.9), Color(0.72, 0.53, 0.25)], ["hover", Color(0.3, 0.21, 0.13, 0.95), Color(0.95, 0.75, 0.35)], ["pressed", Color(0.16, 0.36, 0.16, 0.95), Color(0.6, 0.9, 0.45)], ["hover_pressed", Color(0.2, 0.42, 0.2, 0.95), Color(0.7, 1.0, 0.55)]]:
			var kasten := _leisten_kasten(z[1], z[2], 2)
			kasten.set_corner_radius_all(14)
			kasten.content_margin_left = 12
			kasten.content_margin_right = 12
			kasten.shadow_color = Color(0, 0, 0, 0.35)
			kasten.shadow_size = 4
			b.add_theme_stylebox_override(z[0], kasten)
		b.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82))
	_area.add_child(_zoom_box)

	_tasks_panel = PanelContainer.new()
	_tasks_panel.z_index = 66
	_tasks_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tps := StyleBoxFlat.new()
	tps.bg_color = Color(0.08, 0.08, 0.1, 0.78)
	tps.set_corner_radius_all(8)
	tps.set_content_margin_all(8)
	_tasks_panel.add_theme_stylebox_override("panel", tps)
	var tbox := VBoxContainer.new()
	tbox.add_theme_constant_override("separation", 3)
	tbox.custom_minimum_size = Vector2(250, 0)
	tbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rolle := ScrollContainer.new()   # zu lang: scrollen statt ueber die Menueleiste
	rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolle.add_child(tbox)
	_tasks_panel.add_child(rolle)
	_area.add_child(_tasks_panel)

	_build_plan_ui()

	_rund_box = HBoxContainer.new()   # oben ganz rechts, links neben K.I. (Wunsch des Nutzers)
	_rund_box.z_index = 55
	_rund_box.add_theme_constant_override("separation", 6)
	_area.add_child(_rund_box)
	aicoins.baue_knopf(_rund_box, Vector2(MUENZE_D, MUENZE_D))
	auftraege.baue_knopf(_area, Vector2(0, 40))   # Auftragsbrett: gross, ueber dem Tagesplan (Wunsch des Nutzers 26.12.2026)

	# Grosse Kalenderuhr: Zeiger laeuft durch das Jahr, Jahreszahl in der Mitte
	_clock = Control.new()
	_clock.custom_minimum_size = Vector2(CLOCK_D, CLOCK_D + 30.0)
	_clock.size = Vector2(CLOCK_D, CLOCK_D + 30.0)
	_clock.z_index = 40
	_clock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clock.draw.connect(_draw_clock)
	_uhr_bogen = Node2D.new()   # es wird gebaut, gelernt oder erfunden: dunkelgelber Bogen kreist auf dem Rand
	_uhr_bogen.position = Vector2(CLOCK_D, CLOCK_D) / 2.0
	_uhr_bogen.draw.connect(func():
		for i in 2:
			_uhr_bogen.draw_arc(Vector2.ZERO, CLOCK_D / 2.0 - 3.0, PI * i, PI * i + TAU * 0.3, 24, Color(0.78, 0.56, 0.02), 6.0, true))
	_clock.add_child(_uhr_bogen)
	_area.add_child(_clock)
	_skip = Button.new()   # die ganze Uhr ist antippbar (Wunsch des Nutzers 27.12.2026, vorher ein eigener Knopf "Jahr")
	_skip.flat = true
	_skip.focus_mode = Control.FOCUS_NONE
	_skip.size = Vector2(CLOCK_D, CLOCK_D)
	for st_n in ["normal", "hover", "pressed", "disabled"]:
		_skip.add_theme_stylebox_override(st_n, StyleBoxEmpty.new())
	_skip.pressed.connect(_uhr_fenster)
	_clock.add_child(_skip)

const CLOCK_D := 150.0
const RUND_D := 44.0
const MUENZE_D := 72.0   # AI-Coin-Knopf oben (Wunsch des Nutzers 29.12.2026: groesser, wie eine echte Muenze)
var _rund_box: HBoxContainer = null

# Beim Planen sind AI-Coins und Auftraege weg, danach gleich wieder da
func _knoepfe_oben() -> void:
	if _rund_box != null:
		_skip.visible = not _plan_mode
		aicoins.knopf.visible = not _plan_mode
		auftraege.knopf.visible = not _plan_mode

func _rund_platz() -> void:
	if _rund_box == null:
		return
	var rechts: float = get_viewport().get_visible_rect().size.x - CLOCK_D - 20.0
	if _ki != null and _ki.get("_knopf") != null:
		rechts = _ki._knopf.position.x
	_rund_box.reset_size()
	_rund_box.position = Vector2(rechts - _rund_box.size.x - 10.0, 10.0)   # runde Knoepfe Jahr und AI-Coins links oben (Wunsch des Nutzers)
const MONTHS := ["Jan", "Feb", "Mär", "Apr", "Mai", "Jun", "Jul", "Aug", "Sep", "Okt", "Nov", "Dez"]

func _year_progress() -> float:
	return clampf(_days_done / DAYS_PER_YEAR, 0.0, 0.999)

# Ist nichts in Arbeit (Bau, Abriss, Lernen, Erfinden, Fertigung ...), vergeht die Zeit nur langsam
const LEERLAUF := 0.4   # Zeit-Tempo, wenn nichts in Arbeit ist (23.12.2026 wieder wie vor dem 22.12., Wunsch des Nutzers)

const ARBEITS_UHR := 1.0   # sobald etwas laeuft (Bauen, Herstellen, Lernen, Erfinden ...): 1 Spieltag = 8 Sekunden, ueberall gleich
# 26.12.2026: Kalender doppelt so schnell und jede Arbeit doppelt so viele Spieltage (Wunsch des Nutzers): in echten
# Minuten gleich lang, aber pro Jahr geht nur halb so viel

# Hoechstens drei Bauwerke gleichzeitig: Neubau, Modernisieren und Umbauen zusammen (Wunsch des Nutzers 23.12.2026). Abriss zaehlt nicht.
const BAU_GLEICHZEITIG := 3

func _baustellen() -> Array:
	return objs.filter(func(o): return o["owner"] == "player" and (o["type"] == "baustelle" or _im_umbau(o)))

# Fuer AI-Coins geht ein vierter Bau dazu (Wunsch des Nutzers 28.12.2026): 0 = nein, 1 = bezahlt, 2 = der vierte laeuft
var _bau_extra := 0

func _bau_voll() -> bool:
	return _baustellen().size() >= BAU_GLEICHZEITIG + (1 if _bau_extra > 0 else 0)

# Sobald wieder hoechstens drei Baustellen da sind, ist der bezahlte Platz verbraucht
func _bau_extra_pruefen() -> void:
	if _bau_extra == 0:
		return
	if _baustellen().size() > BAU_GLEICHZEITIG:
		_bau_extra = 2
	elif _bau_extra == 2:
		_bau_extra = 0

func _bau_voll_knopf() -> String:
	return "⏳ Schon %d Baustellen" % _baustellen().size() + ("" if _bau_extra > 0 else tr(" · vierter Bau ⚡ %d") % aicoins.BAU_EXTRA)

# Alle Handwerker haben zu tun: den vierten Bau anbieten, danach geht es gleich weiter
func _bau_voll_fragen(danach: Callable) -> void:
	if _bau_extra > 0 or _ohne_umweg():
		_show_toast(_bau_voll_satz())
		return
	_confirm_buy("Schon %d Baustellen. Noch %s, dann ist wieder Platz. Oder es kommen gleich mehr Handwerker dazu." % [_baustellen().size(), _tage_text(_bau_frei_in())], "⚡ %d AI-Coins" % aicoins.BAU_EXTRA, func():
		if _bau_voll() and aicoins.zahle(aicoins.BAU_EXTRA):
			_bau_extra = 1
			_rebuild_hand(true)
			danach.call(), "👷 Vierter Bau?", "Ja, dazunehmen")

# Was gerade gebaut wird und wann der naechste Platz frei ist
func _bau_voll_satz() -> String:
	var namen: Array = []
	for o in _baustellen():
		var neu: bool = o["type"] == "baustelle"
		namen.append(String(NEW_BUILDINGS[o["bau_t"]][0]) if neu and NEW_BUILDINGS.has(o.get("bau_t", "")) else String(o["name"]))
	return "🚧 Mehr als %d Bauwerke gleichzeitig schaffen die Handwerker nicht: %s. Noch %s, dann ist wieder Platz." % [namen.size(), ", ".join(namen), _tage_text(_bau_frei_in())]

# Tage, bis wieder ein Platz frei ist; mit bezahltem vierten Bau muessen zwei fertig werden
func _bau_frei_in() -> float:
	var l: Array = _baustellen().map(func(o): return float(o["bau_left"]) if o["type"] == "baustelle" else float(o["modern_left"]))
	l.sort()
	return 0.0 if l.is_empty() else l[clampi(l.size() - BAU_GLEICHZEITIG, 0, l.size() - 1)]

func _wird_gebaut() -> bool:
	return _lab_left > 0.0 or objs.any(func(o): return o["type"] == "baustelle" or o["type"] == "abriss" or _im_umbau(o))

func _etwas_laeuft() -> bool:
	return not _ended and (einsatz.arbeitet() or not _learning.is_empty() or not _pending.is_empty() or not _laufende_arbeiten().is_empty())

# ---- Max geht in einer Fabrik arbeiten: feste Tage, 8 Stunden am Tag, Lohn am Ende ----
const FABRIKJOB_ORTE := ["fabrik", "giesserei", "zementwerk", "glashuette", "kraftwerk"]
const FABRIKJOB_STUNDEN := 8.0
const FABRIKJOB := {"woche": ["1 Woche", 7, 450.0], "monat": ["1 Monat", 30, 2000.0], "quartal": ["3 Monate", 90, 6000.0]}   # [Name, Tage, Lohn]; 2.000 € im Monat (Wunsch des Nutzers 26.12.2026)
const FABRIKJOB_ALTE_FABRIK := 0.75   # in der Alten Fabrik nur 1.500 € im Monat

func _job_grundlohn(ort: String, k: String) -> float:
	var lohn: float = float(FABRIKJOB[k][2])
	if ort == "fabrik":
		return roundf(lohn * FABRIKJOB_ALTE_FABRIK / 50.0) * 50.0
	return lohn
var _job: Dictionary = {}   # {"ort", "rest", "ganz", "lohn"}; leer = keine Fabrikarbeit

func _job_liste(ort: String) -> Array:
	if not _job.is_empty():
		return [["info", "⏳ Max arbeitet schon: %s, noch %s" % [_find(_job["ort"])["name"], _tage_text(float(_job["rest"]))], false],
			["ende", "🚪 Früher aufhören · Lohn bis heute +%s €" % projekte.punkte(_job_rest_lohn()), true]]
	if _free_hours() < FABRIKJOB_STUNDEN:
		return [["info", "🔒 Dafür braucht Max %d freie Stunden am Tag (frei: %d). Erst muss der Kurs fertig sein." % [int(FABRIKJOB_STUNDEN), int(_free_hours())], false]]
	var l: Array = []
	for k in FABRIKJOB:
		var d: Array = FABRIKJOB[k]
		l.append([k, "👷 %s (%d Tage) · Lohn %s €" % [d[0], d[1], projekte.punkte(_job_grundlohn(ort, k) * gewinn_faktor())], true])
	return l

# Frueher aufhoeren (Wunsch des Nutzers 24.12.2026): Max bekommt den Lohn fuer die Tage, die er schon gearbeitet hat
func _job_rest_lohn() -> float:
	var teil: float = 1.0 - maxf(0.0, float(_job["rest"])) / float(_job["ganz"])
	return maxf(0.0, floorf(float(_job["lohn"]) * teil) - float(_job.get("bezahlt", 0.0)))

func _job_ende() -> String:
	if _job.is_empty():
		return "Max arbeitet gerade nicht."
	var lohn: float = _job_rest_lohn()
	_job = {}
	if dash != null:
		dash.player_capital += lohn
		dash.update_dashboard_ui()
	_last_done = "Fabrikarbeit: +%s €" % projekte.punkte(lohn)
	_last_done_ms = Time.get_ticks_msec()
	_rebuild_hand(true)
	return "Max hört früher auf. Lohn bis heute: +%s €. Jetzt hat er wieder Zeit." % projekte.punkte(lohn)

var _job_frage_ms: int = -99999   # erst fragen, dann aufhoeren
func _job_knopf(box: Control) -> void:
	var sicher: bool = Time.get_ticks_msec() - _job_frage_ms < 6000
	var b := Button.new()
	b.text = "Wirklich? Lohn bis heute: +%s €" % projekte.punkte(_job_rest_lohn()) if sicher else "🚪 Früher aufhören"
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 36)
	b.add_theme_font_size_override("font_size", 13)
	b.pressed.connect(func():
		if Time.get_ticks_msec() - _job_frage_ms < 6000:
			_job_frage_ms = -99999
			_show_toast("👷 " + _job_ende())
		else:
			_job_frage_ms = Time.get_ticks_msec()
		_update_tasks_panel.call_deferred())
	box.add_child(b)

func _job_start(ort: String, k: String) -> String:
	if k == "ende":
		return _job_ende()
	if not FABRIKJOB.has(k) or not _job.is_empty() or _free_hours() < FABRIKJOB_STUNDEN:
		return "Das geht gerade nicht."
	var d: Array = FABRIKJOB[k]
	_job = {"ort": ort, "rest": float(d[1]), "ganz": float(d[1]), "lohn": _job_grundlohn(ort, k) * gewinn_faktor()}
	_rebuild_hand(true)
	return "Abgemacht: %d Tage lang jeden Tag %d Stunden. Lohn zusammen %s Euro, ausbezahlt jeden Monat." % [d[1], int(FABRIKJOB_STUNDEN), projekte.punkte(_job["lohn"])]

func _job_vor(tage: float) -> void:
	if _job.is_empty():
		return
	_job["rest"] = float(_job["rest"]) - tage
	# Lohn jeden Monat (Wunsch des Nutzers), der Rest am Ende
	var gearbeitet: float = float(_job["ganz"]) - maxf(0.0, float(_job["rest"]))
	var monate: int = int(gearbeitet / TAGE_MONAT) if float(_job["rest"]) > 0.0 else int(ceil(float(_job["ganz"]) / TAGE_MONAT))
	var schon: float = float(_job.get("bezahlt", 0.0))
	var soll: float = _job["lohn"] if float(_job["rest"]) <= 0.0 else roundf(float(_job["lohn"]) * minf(1.0, monate * TAGE_MONAT / float(_job["ganz"])))
	if soll > schon and dash != null:
		dash.player_capital += soll - schon
		dash.update_dashboard_ui()
		_job["bezahlt"] = soll
		if float(_job["rest"]) > 0.0:
			_show_toast("👷 Monatslohn: +%s €." % projekte.punkte(soll - schon))
	if float(_job["rest"]) > 0.0:
		return
	var lohn: float = soll - schon
	var ort: String = _find(_job["ort"])["name"]
	var dazu := ""
	if _find(_job["ort"])["type"] == "saegewerk":   # Sepp gibt Holz dazu: 1, 2 oder 3 Ladungen
		var n: int = 1 if float(_job["ganz"]) < 20.0 else (2 if float(_job["ganz"]) < 60.0 else 3)
		auftraege.holz_dazu(n)
		dazu = " Sepp schenkt dir Holz (%d×): Jedes Mal wird ein Gebäude aus Holz %d %% billiger." % [n, int(auftraege.HOLZ_RABATT * 100.0)]
	_job = {}
	_last_done = "Fabrikarbeit: +%s €" % projekte.punkte(lohn)
	_last_done_ms = Time.get_ticks_msec()
	_show_toast("👷 Geschafft! Deine Arbeit ist zu Ende (%s). Letzter Lohn: +%s €.%s" % [ort, projekte.punkte(lohn), dazu])
	_rebuild_hand(true)

# Name im Tagesplan, auch AICoins sucht danach
func _umbau_titel(o: Dictionary) -> String:
	return "🔧 %s %s" % ["Modernisieren:" if o["modern"] == "stufe" else "Umbau:", String(NEW_BUILDINGS[o["type"]][0]) if NEW_BUILDINGS.has(o["type"]) else String(o["name"])]

# Alles ausser Kursen und Erfindungen, das gerade Zeit braucht: [Text, Rest-Tage, Tage insgesamt (0 = unbekannt)]
func _laufende_arbeiten(mit_stadt: bool = true) -> Array:
	var l: Array = []
	for o in objs:
		var rest: float = float(o.get("bau_left", 0.0))
		if o["type"] == "baustelle" and NEW_BUILDINGS.has(o["bau_t"]):
			var d: Array = NEW_BUILDINGS[o["bau_t"]]
			l.append(["🚧 " + String(d[0]), rest, maxf(rest, _neubau_tage(o["bau_t"]))])
		elif o["type"] == "abriss":
			l.append(["🔨 Abriss " + _schild_name(o), rest, maxf(rest, _bau_tage(float(o["price"])) * 0.1)])
	for o in objs:
		if _im_umbau(o):
			l.append([_umbau_titel(o), float(o["modern_left"]), float(o["modern_ganz"])])
	for e in filt.arbeiten():
		l.append(e.slice(0, 3))
	if not _job.is_empty():
		l.append(["👷 Fabrikarbeit", float(_job["rest"]), float(_job["ganz"])])
	if mit_stadt and auftraege.stadt.laeuft():   # der Tagesplan zeigt es eigens in Blau
		var sp: Dictionary = auftraege.stadt.eintrag(auftraege.stadt.aktiv)
		l.append(["%s %s" % [sp["emoji"], sp["name"]], auftraege.stadt.rest_tage(), auftraege.stadt.MONATE * TAGE_MONAT])
	if _lab_left > 0.0:
		l.append(["🔬 %s" % LAB_NAMES[lab_level + 1], _lab_left, maxf(_lab_left, _lab_tage(lab_level))])
	for a in prod.auftraege:
		var ganz_a: float = prod.dauer(a["werk"], int(a["n"]), a["pid"] if a.get("art", "") == "auftrag" and a.has("v") else "") if prod.WERKE.has(a["werk"]) and not filt.FILTER.has(a["pid"]) else float(a["rest"])
		if filt.FILTER.has(a["pid"]):
			ganz_a = filt.dauer(a["pid"], a["werk"])
		l.append(["🏭 %d × %s" % [int(a["n"]), PRODUCTS[a["pid"]][0]], float(a["rest"]), maxf(float(a["rest"]), ganz_a), " · Gewerbehalle" if a["werk"] == "gewerbe" else ""])
	for h in handel.reisen:
		l.append(["🚢 " + handel.name_von(h["art"], h["ware"]), float(h["rest"]), float(h["ganz"])])
	for b in mat.bestellt:
		l.append([mat.titel(b), float(b["rest"]), float(b["ganz"])])
	for b in _box_bau:
		l.append(["📦 Aufbau " + _aufsteller_name(String(b[0])), float(b[1]), 0.0])
	if _anzeige_tage >= 0.0:
		l.append(["📢 Stellenanzeige", _anzeige_tage, 0.0])
	l.append_array(auftraege.arbeiten())
	l.append_array(antrag.arbeiten())
	l.append_array(turbine.arbeiten())
	for a in gelaende.arbeiten:
		l.append([gelaende.titel(a), float(a["rest"]), float(gelaende.TAGE[a["id"]])])
	for e in ideen.laufend():
		l.append(["💡 " + String(e[0]), float(e[1]), 0.0])
	l.sort_custom(func(x, y): return float(x[1]) < float(y[1]))
	return l

func _process(delta: float) -> void:
	zeit_faktor = float(ZEIT_STUFEN[_zeit_stufe()][1])
	_schieben_vor()
	_bilder_vor()
	_lang_pruefen()
	_pfeil_auffrischen()
	_kreis_auffrischen()
	_greif_pruefen()
	_rand_schieben(delta)
	_schritt_achten(delta)
	aendern.schritt()
	_eintritt_auffrischen()
	auftraege.marken_lage()
	_fest_vor()
	_fertig_vor()
	einsatz.tick(delta)
	_uhr_takt -= delta
	if _clock != null:
		if _uhr_takt <= 0.0:   # das Zifferblatt einmal je Sekunde, der kreisende Bogen dreht sich als eigener Knoten
			_uhr_takt = 1.0
			_clock.queue_redraw()
			_uhr_bogen.visible = _laeuft_da
		_uhr_bogen.rotation = fmod(Time.get_ticks_msec() / 1000.0 * 1.6, TAU)
	_tick_nr = (_tick_nr + 1) % 6   # das Rechnen nur jedes sechste Bild, der Kalender laeuft trotzdem gleichmaessig (29.12.2026)
	if _tick_nr == 0:
		_laeuft_da = _etwas_laeuft()
	if dash != null and not _ended and not einfuehrung.offen() and not ziel.zeugnis_offen():   # beim Lesen steht die Zeit
		# Wird nichts gemacht, laeuft die Zeit auf der langsamsten Stufe und kostet kein bezahltes Tempo (Wunsch des Nutzers 2.1.2027)
		var tempo: float = ARBEITS_UHR * zeit_faktor if _laeuft_da else LEERLAUF * float(ZEIT_STUFEN[0][1])
		_zeit_vor(delta * DAYS_PER_YEAR / YEAR_SECONDS * tempo, _tick_nr == 0, _laeuft_da)
		_bau_extra_pruefen()
	_pause_pruefen()
	TileWorldScript.FeldFahrzeug.uhr += delta * maxf(1.0, zeit_faktor)
	_ui_acc += delta
	if _schieb_still:
		pass   # beim Schieben warten die Pruefungen
	elif _arbeiten.is_empty() and _ui_acc >= 0.5:
		_ui_acc = 0.0
		_runde += 1
		_arbeiten = [_bautrupp.auffrischen, _strom_anschliessen, _arbeit_ziele, _arbeit_werke, _arbeit_gleise, _arbeit_orte, _tor_strassen_vor, _arbeit_welt]
		if _runde % 2 == 0:
			_arbeiten.append(_update_info_bar)
		if _runde % 4 == 1:
			_arbeiten.append(_update_tasks_panel)
	elif not _arbeiten.is_empty():
		(_arbeiten.pop_front() as Callable).call()

# Was mehrmals in der Sekunde nachzusehen ist, laeuft nacheinander, je Bild nur ein Teil: Alles auf einmal ruckelte
# in grossen Staedten (29.12.2026, gemessen im Jahr 2000)
var _arbeiten: Array = []
var _bautrupp = preload("res://scripts/Bautrupp.gd").new(self)
var _runde := 0
var _tick_nr := 0
var _laeuft_da := false
var _tage_offen := 0.0

# So viele Spieltage gehen vorbei; rechnen: gleich weiterrechnen, sonst erst gesammelt
func _zeit_vor(tage: float, rechnen: bool, bezahlt: bool = true) -> void:
	if bezahlt:
		_zeit_verbrauchen(tage)
	if _days_done + tage >= DAYS_PER_YEAR:
		_tage_vor()
		_next_year()
	else:
		_days_done += tage
		_tage_offen += tage
		if rechnen:
			_tage_vor()

# ---- Im Hintergrund wird weitergebaut (Wunsch des Nutzers 1.1.2027) ----
# War die App weg (Hintergrund, Ruhezustand, geschlossen), vergeht die Zeit beim Zurueckkommen nach, auf der langsamsten
# Stufe, auch wenn nichts in Arbeit ist (Wunsch des Nutzers 2.1.2027), hoechstens ein Spieljahr. Gemessen an der echten Uhr,
# nicht an Ereignissen des Fensters: Am PC laeuft das Spiel ohne Fokus weiter, das darf nicht doppelt zaehlen.
const PAUSE_AB := 30.0     # Sekunden ohne ein einziges Bild
var _letzte_uhr := 0.0     # echte Uhr beim letzten Bild, nach dem Laden: Zeit des Speicherns

func _pause_pruefen() -> void:
	var jetzt: float = Time.get_unix_time_from_system()
	var weg: float = jetzt - _letzte_uhr if _letzte_uhr > 0.0 else 0.0
	_letzte_uhr = jetzt
	if weg > PAUSE_AB:
		_nachholen(weg)

# Geht ohne Max wirklich etwas voran? Ein Stadt-Projekt mit offener Frage im Rathaus oder eine Erfindung ohne freie
# Zeit stehen still, dafuer soll kein Jahr vergehen
func _baut_weiter() -> bool:
	return not _laufende_arbeiten(false).is_empty() or not _learning.is_empty() or not _pending.is_empty() and _research_hours() > 0.0 or auftraege.stadt.laeuft() and auftraege.stadt.offen == 0

func _datum_text() -> String:
	var tag: int = clampi(int(_days_done), 0, 364)
	var mon := 0
	while tag >= MONATSLAENGE[mon]:
		tag -= MONATSLAENGE[mon]
		mon += 1
	return "%d.%d." % [tag + 1, mon + 1]

func _nachholen(sekunden: float) -> void:
	if dash == null or TileWorldScript.SIM:
		return
	var tage_ganz := 0.0
	handel.pause = true   # nichts Neues von selbst bestellen
	while sekunden > 0.0 and tage_ganz < DAYS_PER_YEAR and not _ended and not einfuehrung.offen() and not ziel.zeugnis_offen():
		var je_sekunde: float = DAYS_PER_YEAR / YEAR_SECONDS * float(ZEIT_STUFEN[0][1]) * (ARBEITS_UHR if _baut_weiter() else LEERLAUF)
		var tage: float = minf(1.0, sekunden * je_sekunde)
		sekunden -= tage / je_sekunde
		tage_ganz += tage
		_zeit_vor(tage, true, false)
	handel.pause = false
	if tage_ganz < 1.0:
		return
	_bau_extra_pruefen()
	dash.update_dashboard_ui()
	_update_tasks_panel()
	_save_game()
	_show_toast("📅 Heute ist der %s%d." % [_datum_text(), _year()])   # nur das Datum, nicht die vergangene Zeit (Wunsch des Nutzers 2.1.2027)

func _tage_vor() -> void:
	var tage: float = _tage_offen
	_tage_offen = 0.0
	if tage <= 0.0:
		return
	_advance_days(tage)
	_hunger_tick(tage)
	erftest.vor(tage)

# Alle fertigen Kraftwerke kommen ans Stromnetz (Wunsch des Nutzers 1.1.2027, Stromleitung.gd). Neue hier eintragen.
const StromErklaert = preload("res://scripts/StromErklaert.gd")
const AM_NETZ := ["kraftwerk", "grosskraftwerk", "kleinwasser", "flusskraft", "pumpspeicher", "speicher", "wind", "windpark", "offshore", "riesenwindrad", "hoehenwind", "repowering",
	"solar", "solarturm", "buergersolar", "agripv", "almsolar", "biogas", "biomasse", "biomethan", "bhkw", "mhkw", "gaskombi", "geothermie", "hybridkraftwerk", "fusion", "raumsolar", "energieinsel"]
func _strom_anschliessen() -> void:
	var l: Array = []
	for o in objs:
		var art: String = String(o["type"])
		if art in ["leer", "baustelle", "abriss"] or int(o.get("level", 0)) <= 0:
			continue
		if art in AM_NETZ or String(o["id"]) in ["kraftwerk", "grosskraftwerk"]:
			if not String(o["id"]).begins_with("bauplatz_berg") and not String(o["id"]).begins_with("bauplatz_alm") and not String(o["id"]).begins_with("bauplatz_hochalm"):   # oben am Berg liegt ein Erdkabel, Masten stuenden unten in der Wiese (Meldung des Nutzers 1.1.2027)
				l.append([o["kachel"], maxi(int(o["groesse"]), _tiefe(o))])
	var hoch = _welt.hochalm
	var wasser: bool = hoch != null and hoch.damm != null and hoch.damm.teil >= 1.0
	if _welt.strom == null:
		if l.is_empty() and not wasser and _welt.stromnetz["masten"].is_empty() and _welt.stromnetz["stationen"] == null:
			return
		_strom_neu()
	_welt.strom.setzen(l, wasser)

func _strom_neu() -> Node:
	_welt.strom = preload("res://scripts/Stromleitung.gd").new()
	_welt.strom.welt = _welt
	_welt.add_child(_welt.strom)
	return _welt.strom

func _arbeit_ziele() -> void:
	# letztes Ziel geschafft: sofort ins neue Jahrzehnt, auch lange vor dem zehnten Jahr (Wunsch des Nutzers 29.12.2026)
	if ziel.pruefen() and not _ended and not ziel.zeugnis_offen() and _confirm_layer == null and auftraege._spiel == "" and _karte_frei() and not _area.has_node("ProjektFest"):
		_next_year(true)
	_ki_bauhinweise(0.5)
	_pruefe_anbindung()
	for wid in _welt.ohne_weg:   # roter Rand blinkt
		if _rings.has(wid):
			_rings[wid].queue_redraw()

func _arbeit_werke() -> void:
	_restzeiten()
	projekte.auffrischen()
	if _welt.bahn == null:
		_bahn_anlegen()
	kohle.anlegen()
	brach.tick()
	_grund_nachschub()
	buerger.tick()

func _arbeit_gleise() -> void:
	if _welt.aussenring != null and not _plan_mode and _welt.aussenring.hinten_pruefen():
		_welt.setze_randbaeume(_year())
		_welt.queue_redraw()
	_gleis_gruende()
	_gleis_abstand()
	netz.ring_auffrischen(_welt)
	bahnstrom.anlegen()

func _arbeit_orte() -> void:
	_werk_lage()
	kohle.nah_halten()
	if bahnstrom.elektrisch and _welt.bahn != null and not _welt.bahn.elektrisch:
		_welt.bahn.elektrifiziert()
	steg.tick()
	busbahnhof.tick()
	treff.nachholen()
	_berg_umzug()
	_hochalm_anlegen()
	_bergweg_neu()
	_bergfuss_raeumen()
	_gleis_strassen_raeumen()
	_badesee_anlegen()
	_seilbahn_anlegen()
	gelaende.anlegen()
	gelaende.auffrischen()

func _tor_strassen_vor() -> void:
	if not _plan_mode:
		_tor_strassen()

func _arbeit_welt() -> void:
	_welt.verkehr.setze(population, _year())
	_welt.setze_asphalt(auftraege.stadt.belag() if auftraege != null else 0.0)
	_welt.setze_radwege(_year(), _radweg_orte(), _rad_ab())   # neues Fahrradweg-Netz: Radwege rundherum gleich zeigen
	_welt.verkehr.fabriken = _laster_ziele()
	_welt.verkehr.liefer_orte = _liefer_ziele()
	_welt.verkehr.kuriere = _kurier_arten()
	_welt.verkehr.demo_orte = _demo_werke().map(func(o): return [o["kachel"], int(o["groesse"])])
	_welt.verkehr.saege_orte = objs.filter(func(o): return o["type"] == "saegewerk").map(func(o): return [o["kachel"], int(o["groesse"])])

# Max' eigene Transporter fahren von seiner Fabrik ins Geschaeft und zurueck (Wunsch des Nutzers 2.1.2027)
# Boten und Zusteller auf dem Rad fahren von selbst, sobald ihre Erfindung da ist (Wunsch des Nutzers 2.1.2027)
func _kurier_arten() -> Array:
	if _year() < 2022:
		return []
	return ["kurierrad", "thermobox", "paketrad"].filter(func(p): return p in researched)

# Ware ist fertig: dann (nur dann) faehrt Max' Transporter einmal ins Fachgeschaeft (Wunsch des Nutzers 2.1.2027)
func liefern(pid: String) -> void:
	if _welt == null or _welt.verkehr == null:
		return
	for e in [["rad", "radladen"], ["auto", "autohaus"]]:
		if pid in prod.LADEN[e[1]]:
			_welt.verkehr.lieferungen[e[0]] = mini(2, int(_welt.verkehr.lieferungen.get(e[0], 0)) + 1)

func _liefer_ziele() -> Array:
	var res: Array = []
	for e in [["rad", "radladen", ["fahrradfabrik", "montagewerk", "montage_klein"]], ["auto", "autohaus", ["eautowerk", "technikwerk"]]]:
		var laden_o: Dictionary = _owned_of_type(e[1])
		if laden_o.is_empty():
			continue
		for t in e[2]:
			var werk_o: Dictionary = _owned_of_type(t)
			if not werk_o.is_empty():
				res.append([e[0], [werk_o["kachel"], int(werk_o["groesse"])], [laden_o["kachel"], int(laden_o["groesse"])]])
				break
	return res

# Radwege an den Strassen erst, wenn Max' Fahrradfabrik steht, dann jedes Jahr ein Stueck weiter (Wunsch des Nutzers 22.12.2026)
func _rad_ab() -> int:
	if not _ki_gesagt.has("radfabrik_jahr"):
		if not objs.any(func(o): return o["type"] == "fahrradfabrik" and o["owner"] == "player"):
			return 0
		_ki_gesagt["radfabrik_jahr"] = _year()
	return int(_ki_gesagt["radfabrik_jahr"])

# Jedes Fahrradweg-Netz bekommt gleich Radwege an den Strassen rundherum (Wunsch des Nutzers)
func _radweg_orte() -> Array:
	return objs.filter(func(o): return o["type"] == "radweg").map(func(o): return Vector2(o["kachel"]) + Vector2.ONE * float(o["groesse"]) / 2.0)

# ---- Grundstuecke am Gleis: Park-and-ride und S-Bahnhof gehen nur am Gleis, ein Feld bleibt dazwischen frei ----
# Am grossen Gleis oder an eigenen Schienen, die Max in "Stadt planen" bis an den Grund legt (Wunsch des Nutzers)
const BAU_GLEIS := ["parkride", "sbahn"]
const GLEIS_PLOTS := 3
const GLEIS_PREIS := 9000.0
const SEE_PREIS := 8000.0   # Bauplatz am Badesee, immer gleich

func _am_gleis(k: Vector2i, g: int) -> bool:
	var ring: Dictionary = _awards.get("ring", {})
	if ring.has("platz") and Vector2i(int(ring["platz"][0]), int(ring["platz"][1])) == k:
		return true   # Bahnhofsgrund am Schienenkreis: die Gleise laufen hindurch
	if _am_haupt(k):
		return true
	for i in g:   # eigene Schienen rundherum, direkt daran oder mit einem Feld dazwischen
		for t in [k + Vector2i(i, -2), k + Vector2i(i, g + 1), k + Vector2i(-2, i), k + Vector2i(g + 1, i), k + Vector2i(i, -1), k + Vector2i(i, g), k + Vector2i(-1, i), k + Vector2i(g, i)]:
			if _welt.schienen.has(t):
				return true
	return false

# Nur wo Menschen wohnen, lernen oder Ruhe brauchen, bleibt wegen des Laerms ein Feld zwischen Haus und Schienen frei.
# Bahnhof, Fabriken, Lager, Laeden und leere Grundstuecke duerfen direkt ans Gleis (Wunsch des Nutzers 25.12.2026)
const GLEIS_RUHE := ["schule", "altschule", "kindergarten", "krankenhaus", "denkmal", "niedrigschule", "bibliothek", "schrebergarten"]

func _braucht_ruhe(o: Dictionary) -> bool:
	if o.is_empty():
		return false
	var t: String = String(o.get("bau_t", "")) if o["type"] == "baustelle" else String(o["type"])
	return t == "wohn" or t in PRIVAT or WOHNPLAETZE.has(t) or t in GLEIS_RUHE

func _gleis_zu_nah(k: Vector2i) -> bool:
	return [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].any(func(d): return _braucht_ruhe(_obj_bei(k + d)))

# Groesster Gleis-Bau: so gross werden die Gruende am Gleis
func _gleis_g() -> int:
	var g := 1
	for t in BAU_GLEIS:
		g = maxi(g, _bau_g(t))
	return g

# Welches Gleis-Gebaeude steht oder entsteht hier? "" = keines
func _gleis_art(o: Dictionary) -> String:
	var t: String = String(o.get("bau_t", "")) if o["type"] == "baustelle" else String(o["type"])
	return t if t in BAU_GLEIS else ""

# Wo beginnt ein Gleis-Bau? Beim Park-and-ride laeuft das grosse Gleis am Bahnsteig im Bild vorbei (Bild parkride_gleis_1 ohne
# gemaltes Gleis), beim Modernen Bahnhof zwischen den Bahnsteigen durch (Wunsch des Nutzers 30.12.2026)
# Liegt dort auch das zweite Gleis, beginnt er ein Feld weiter rechts und hat Platz fuer beide (Wunsch des Nutzers 31.12.2026)
# fern: an der Geraden gegenueber, rechts draussen (Wunsch des Nutzers 31.12.2026)
func _gleis_x(t: String, y: int, fern: bool = false) -> int:
	var l: Array = _welt.bahn.gleis_lage(fern, y, _bau_g(t))
	return l[0] - (0 if t == "parkride" else TileWorldScript.BAHNHOF_LINKS) + int(l[1])

func _gleis_doppel(y: int, g: int, fern: bool = false) -> bool:
	return _welt.bahn.gleis_lage(fern, y, g)[1]

# Erste freie Spalte rechts neben dem Gleis, dort liegt der Grund
func _gleis_grund_x(y: int, g: int, fern: bool = false) -> int:
	var l: Array = _welt.bahn.gleis_lage(fern, y, g)
	return l[0] + 1 + int(l[1])

# Passt der Bahnhof oder das Park-and-ride mit allem, was dazugehoert, an diese Stelle am grossen Gleis?
func _bahnhof_frei(t: String, y: int, g: int, ausser: String = "", fern: bool = false) -> bool:
	var l: Array = _welt.bahn.gleis_lage(fern, y, g)
	if l[0] < -900 or not _gleis_frei(Vector2i(_gleis_x(t, y, fern), y), g, ausser, true):
		return false
	if t == "parkride" or not l[1]:
		return true
	return range(y, y + g).all(func(r): return _gleis_frei(Vector2i(l[0] - TileWorldScript.BAHNHOF_LINKS, r), 1, ausser, true))

func _am_haupt(k: Vector2i) -> bool:
	return _welt.bahn != null and (k.x >= _welt.bahn.spalte - TileWorldScript.BAHNHOF_LINKS and k.x <= _welt.bahn.spalte + 2 or _am_fern(k))

func _am_fern(k: Vector2i) -> bool:
	var ab: int = k.x - _welt.bahn.fern_spalte() if _welt.bahn != null else -99
	return ab >= -TileWorldScript.BAHNHOF_LINKS and ab <= 2 and k.y > -_welt.RAND + 1 and k.y < _welt.N + _welt.RAND - 5

# Ist dieser Platz am grossen Gleis frei? Die Spalte des Gleises darf dabei sein, Baeume weichen
func _gleis_frei(k: Vector2i, g: int, ausser: String = "", bahnhof: bool = false) -> bool:
	var b = _welt.bahn
	if b.kreis != null and (k.y < b.kreis.anfang + 2.0 or k.y + g > b.kreis.ende - 2.0):
		return false
	if k.y < b.bahnhof.y + 4 and k.y + g > b.bahnhof.y:
		return false
	var fern: bool = b.ist_fern(k.x)   # dort darf er auf die Felder, die fuers Gleis freigehalten sind
	for i in g * g:
		var t := k + Vector2i(i % g, i / g)
		if not (_welt.BAULAND.has_point(t) if fern else _welt.kachel_gueltig(t)) or not bahnhof and b.im_weg(t) or _welt.strassen.has(t) or _welt.schienen.has(t) or _welt.bach.has(t) or _welt.wege.has(t) or _welt.radwege.has(t) or _welt.reserviert.has(t) or _welt.boden.get(t, "gras") in ["wasser", "sand"]:
			return false
		if auftraege.orte.belegt(t):
			return false
		var da: Dictionary = _obj_bei(t, ausser)
		if not da.is_empty() and not (_stadt_angebot(da) and _zweck(da) == ""):   # ein unverkauftes Grundstueck der Stadt weicht
			return false
		var li: int = _welt.land_index_bei(t)
		if li >= 0 and (_welt.land_fest(li) or str(_welt.land[li][0]).begins_with("box_")):
			return false
	return true

func _gleis_raeumen(k: Vector2i, g: int, tiefe: int) -> void:
	var feld := Rect2i(k, Vector2i(g, tiefe))
	for o in objs.duplicate():
		if _stadt_angebot(o) and _zweck(o) == "" and feld.intersects(Rect2i(o["kachel"], Vector2i(int(o["groesse"]), _tiefe(o)))):
			_obj_entferne(o)
	_land_raeumen(feld)

func _bahnhof_raeumen(k: Vector2i, g: int) -> void:
	var d := int(_gleis_doppel(k.y, g, _am_fern(k)))   # an zwei Gleisen auch das Feld unter dem hinteren Bahnsteig
	_gleis_raeumen(k - Vector2i(d, 0), g + d, g)

# Beim Baubeginn rueckt das Gebaeude ganz ans grosse Gleis. true = der Platz ist fertig, nichts mehr teilen
func _gleis_anlegen(o: Dictionary, t: String) -> bool:
	if not t in BAU_GLEIS or not _am_haupt(o["kachel"]):
		return false
	var g: int = _bau_g(t)
	var k0: Vector2i = o["kachel"]
	var fern: bool = _am_fern(k0)
	var best := Vector2i(-999, 0)
	var note := -1
	var spiel: int = maxi(0, _tiefe(o) - g)
	for dy in range(-6, spiel + 7):   # auf dem Grund, sonst ein paar Felder daneben
		var k := Vector2i(_gleis_x(t, k0.y + dy, fern), k0.y + dy)
		var n: int = StadtGenerator.zufahrt(_welt, k, g, "alle") + (100 - 10 * maxi(-dy, dy - spiel) if dy < 0 or dy > spiel else 200)
		if n > note and _bahnhof_frei(t, k.y, g, String(o["id"]), fern):
			note = n
			best = k
	if best.x < -900:
		return false
	_bahnhof_raeumen(best, g)
	_fern_merken(o, best)
	_setze_lage(o, best, g)
	_welt.baue_landschaft()
	_welt.speichern()
	return true

# Drueben liegt das zweite Gleis rundherum links vom grossen: steht der Bahnhof ueber beiden, merkt er es sich
func _fern_merken(o: Dictionary, k: Vector2i) -> void:
	if _am_fern(k) and _welt.bahn.gleis_lage(true, k.y, int(_bau_g(_gleis_art(o)) if _gleis_art(o) != "" else _gleis_g()))[0] < _welt.bahn.fern_spalte():
		o["fern_doppel"] = true
	else:
		o.erase("fern_doppel")

func _gleis_gruende() -> void:
	if _welt.bahn == null or _plan_mode:
		return
	for o in objs.duplicate():   # unverkaufte Gruende mit Abstand zum Gleis (bis 30.12.2026) verschwinden, neue kommen unten dazu
		if String(o["id"]).begins_with("gleis_") and o["type"] == "leer" and o["owner"] == "city" and (_zweck(o) != "bahn" or not o["kachel"].x in [_welt.bahn.spalte + 1, _gleis_grund_x(o["kachel"].y, int(o["groesse"]))]):
			_obj_entferne(o)
			_gleis_warten.erase("neu")
	# Was noch mit Abstand am grossen Gleis steht oder gar nicht am Gleis, rueckt heran: so nah wie moeglich an der alten Stelle
	for o in objs.duplicate():
		var art: String = _gleis_art(o)
		if art == "" or o["id"] == "ring_bahnhof" or o["owner"] != "player" or _gleis_warten.get(o["id"], 0) > Time.get_ticks_msec():
			continue
		var g: int = int(o["groesse"])
		var k: Vector2i = o["kachel"]
		var alt: bool = k.x == _welt.bahn.spalte + 2 or k.x + g == _welt.bahn.spalte - 1
		var neu_bild: bool = art == "sbahn" and k.x == _welt.bahn.spalte + 1 and not range(-1, g + 1, g + 1).any(func(y): return _welt.schienen.has(k + Vector2i(1, y)) or _welt.schienen.has(k + Vector2i(2, y)))   # stand mit gemaltem Zug daneben
		if k.x == _gleis_x(art, k.y) or not alt and not neu_bild and _am_gleis(k, g):
			continue
		_gleis_warten[o["id"]] = Time.get_ticks_msec() + 60000   # geht es nicht, erst in einer Minute wieder suchen
		var best := Vector2i(-999, 0)
		var note := INF
		for y in range(k.y - 40, k.y + 41):
			var z := Vector2i(_gleis_x(art, y), y)
			var n: float = absf(y - k.y) + (0.0 if StadtGenerator.zufahrt(_welt, z, g, "alle") > 0 else 8.0)
			if n < note and _bahnhof_frei(art, y, g, String(o["id"])):
				note = n
				best = z
		if best.x < -900:
			continue
		_bahnhof_raeumen(best, g)
		_setze_lage(o, best, g)
		_welt._rechne_zufahrten()
		if _welt.ohne_weg.has(o["id"]):
			_weg_automatisch(o, 0.0)
		_welt.baue_landschaft()
		_welt.speichern()
		_refresh_all()
		_layout()
		_show_toast("🚆 %s steht jetzt direkt am Gleis." % NEW_BUILDINGS[art][0])
	# Immer ein paar Gruende direkt am Gleis anbieten, am Anfang drei, danach nie weniger als zwei
	var alle: Array = objs.filter(func(o): return String(o["id"]).begins_with("gleis_"))
	var frei: int = alle.filter(func(o): return _zweck(o) == "bahn" and o["type"] == "leer" and o["owner"] == "city" and o["forsale"]).size()
	if frei >= 2 or _gleis_warten.get("neu", 0) > Time.get_ticks_msec():
		return
	_gleis_warten["neu"] = Time.get_ticks_msec() + _gleis_pause   # beim Start rueckt die Stadt noch zurecht: bald wieder suchen, ohne Platz immer seltener
	_gleis_pause = mini(_gleis_pause * 2, 600000)
	var nr: int = 0
	for o in alle:
		nr = maxi(nr, int(String(o["id"]).get_slice("_", 1)))
	var g: int = _gleis_g()
	var neu := 0
	for k in _gleis_orte(g):
		if frei + neu >= GLEIS_PLOTS:
			break
		if not _gleis_grund_frei(k, g):   # ein eben angelegter liegt schon da
			continue
		nr += 1
		neu += 1
		_gleis_raeumen(k - Vector2i(1, 0), g + 1, g)
		_plot_anlegen("gleis_%d_bahn" % nr, "Grund am Gleis %d" % nr, k, g, g)
	if neu > 0:
		_welt.baue_landschaft()
		_welt.speichern()
		_refresh_all()
		_layout()

var _gleis_pause := 8000
var _gleis_warten: Dictionary = {}   # Kennung -> erst dann wieder suchen (Millisekunden)

# Nur der Bahnhof steht direkt am Gleis. Was auf aelteren Karten zu nah steht, rueckt einmal weg.
var _gleis_v: int = 0

func _gleis_abstand() -> void:
	if _welt.bahn == null or _gleis_v >= 1:
		return
	_gleis_v = 1
	_welt._rechne_netz()
	var umzug := false
	for o in objs.duplicate():
		var g: int = int(o["groesse"])
		var tief: int = _tiefe(o)
		if o["id"] == "bahnhof" or o["id"] == "ring_bahnhof" or _ist_wehr(String(o["id"])) or not _welt.neben_gleis(o["kachel"], g, tief):
			continue
		var k: Vector2i = _abstand_platz(o, g, tief)
		if k.x < -90:
			if _stadt_angebot(o):
				_obj_entferne(o)   # unverkauftes Grundstueck ohne Platz: weg damit
				umzug = true
			continue
		_land_raeumen(Rect2i(k, Vector2i(g, tief)))
		_setze_lage(o, k, g, tief)
		if o["id"] == kohle.ID:
			kohle.ort = [k.x, k.y]
			kohle.auffrischen()
		_welt._rechne_zufahrten()
		if o["type"] != "leer" and _welt.ohne_weg.has(o["id"]):
			_weg_automatisch(o, 0.0)
		umzug = true
	if umzug:
		_strassen_zu_gebaeuden()
		_welt.baue_landschaft()
		_welt.speichern()
		_max_pos = _door_of(_max_loc)
		_refresh_all()
		_layout()
	_save_game.call_deferred()

# Naechste freie Stelle mit Abstand zum Gleis, am liebsten mit Strasse. Baeume duerfen weichen.
func _abstand_platz(o: Dictionary, g: int, tief: int) -> Vector2i:
	var best := Vector2i(-99, -99)
	var note := INF
	for dx in range(-14, 15):
		for dy in range(-14, 15):
			var k: Vector2i = (o["kachel"] as Vector2i) + Vector2i(dx, dy)
			var n: float = Vector2(dx, dy).length()
			if n >= note or not _startplot_frei(k, g, tief, {}) or not _welt.kachel_gueltig(k):
				continue
			if StadtGenerator.zufahrt(_welt, k, g, "alle", tief) == 0:
				n += 20.0
				if n >= note:
					continue
			var frei := true
			for i in g * tief:
				var t := k + Vector2i(i % g, i / g)
				var li: int = _welt.land_index_bei(t)
				if not _obj_bei(t, String(o["id"])).is_empty() or _welt.wege.has(t) or _welt.radwege.has(t) or (li >= 0 and (_welt.land_fest(li) or str(_welt.land[li][0]).begins_with("box_"))):
					frei = false
					break
			if frei:
				note = n
				best = k
	return best

# Freie Flaechen rechts am grossen Gleis: mit Strasse daneben zuerst, dann moeglichst nah am Bahnhof
func _gleis_grund_frei(k: Vector2i, g: int) -> bool:
	if not treff.bleibt_frei(_welt.bahn, k, g):   # sonst raeumt ihn die Stadt gleich wieder weg, und so ging es endlos hin und her (1.1.2027)
		return false
	return _gleis_frei(k, g) and (k.x > _welt.bahn.spalte + 1 or _gleis_frei(k - Vector2i(1, 0), g))

# Dasselbe an der Geraden gegenueber, die Stellen am Ausweichgleis zuerst
func _fern_orte(g: int) -> Array:
	var l: Array = []
	if _welt.bahn == null or _welt.bahn.fern_spalte() < -900:
		return l
	for y in range(-_welt.RAND + 2, _welt.N + _welt.RAND - 5):
		if _welt.bahn.gleis_lage(true, y, g)[0] > -900:
			l.append(Vector2i(_gleis_grund_x(y, g, true), y))
	var mitte: float = _welt.bahn.kreis._fern_y if _welt.bahn.kreis.hat_fern() else _welt.N / 2.0
	l.sort_custom(func(a, b): return absf(a.y + g / 2.0 - mitte) < absf(b.y + g / 2.0 - mitte))
	return l

func _gleis_orte(g: int) -> Array:
	var mitte: float = _welt.bahn.bahnhof.y + 2.0
	var orte: Array = []
	for y in range(-_welt.RAND, _welt.N + _welt.RAND - g):
		var k := Vector2i(_gleis_grund_x(y, g), y)
		if _gleis_grund_frei(k, g):
			var weit: float = absf(y + g / 2.0 - (_welt.bahn.weiche if _welt.bahn.hat_weiche() else mitte))   # das Ausweichgleis braucht Platz, ab 2000 noch etwas mehr
			orte.append([k, absf(y + g / 2.0 - mitte) + (60.0 if weit < _welt.bahn.stand(7) + _welt.bahn.WEICHE + g / 2.0 + 1.0 else 0.0) - (100.0 if StadtGenerator.zufahrt(_welt, k, g, "alle") > 0 else 0.0) + (0.0 if _bahnhof_frei("sbahn", y, g) else 30.0)])   # links Platz fuer den Modernen Bahnhof
	orte.sort_custom(func(a, b): return a[1] < b[1])
	return orte.map(func(e): return e[0])

# ---- Eisenbahn: freie Spalte fuer das Gleis und 4x4 fuer den alten Bahnhof suchen ----
var _weiche_alt: Array = []
var _bahn_ort: Array = []   # [x, y], steht im Spielstand, damit die Bahn nicht umzieht

func _bahn_passt(k: Vector2i) -> bool:
	for y in range(-_welt.RAND, _welt.N + _welt.RAND):
		var t := Vector2i(int(floor(k.x + 3.12)), y)
		if not _obj_bei(t).is_empty():
			return false
		var li: int = _welt.land_index_bei(t)
		if li >= 0 and str(_welt.land[li][0]).begins_with("box_"):
			return false
	for x in 4:
		for y in 4:
			var t := k + Vector2i(x, y)
			if not _obj_bei(t).is_empty() or _welt.strassen.has(t) or _welt.boden.get(t, "gras") in ["wasser", "sand"]:
				return false
			var li: int = _welt.land_index_bei(t)
			if li >= 0 and (_welt.land_fest(li) or str(_welt.land[li][0]).begins_with("box_")):
				return false
	return true

func _bahn_anlegen() -> void:
	if _bahn_ort.size() == 2:
		_welt.lege_bahn(Vector2i(int(_bahn_ort[0]), int(_bahn_ort[1])))
		_welt.bahn.je = int(_ki_gesagt.get("zuege", 2))
		if _welt.bahn.kreis != null:
			_welt.bahn.kreis.ohne = _ki_gesagt.get("gleis2_ohne", []).duplicate()
		_welt.bahn.gemerkt = _weiche_alt.slice(0, 2)
		if _weiche_alt.size() > 2:
			_welt.bahn.gemerkt_fern = float(_weiche_alt[2])
		for o in objs:   # beim Laden standen sie schon da, bevor das Gleis lag: jetzt das Bild ohne gemalten Zug
			if _gleis_art(o) != "":
				_place_bau_img(o)
		return
	var alle: Array = []
	for x in range(-_welt.RAND, _welt.N + _welt.RAND - 4):
		for y in range(-_welt.RAND, _welt.N + _welt.RAND - 4):
			alle.append(Vector2i(x, y))
	var mitte := Vector2(_welt.N / 2.0 - 2.0, _welt.N / 2.0 - 2.0)   # moeglichst nah an der Stadtmitte
	alle.sort_custom(func(a, b): return Vector2(a).distance_squared_to(mitte) < Vector2(b).distance_squared_to(mitte))
	var eng: Dictionary = {}   # Spalten, an denen ein Gebaeude direkt neben dem Gleis stuende
	for o in objs:
		for x in range(-1, int(o["groesse"]) + 1):
			eng[(o["kachel"] as Vector2i).x + x] = true
	# Aufteilung (Wunsch des Nutzers 28.12.2026): Bahn auf der Stadtseite des Flusses, rechts davon Werke und ganz draussen das Saegewerk im Wald
	var links: Array = alle.filter(func(k): return k.x + 4 < WASSER_X)
	for versuch in [[2, links], [0, links], [2, alle], [1, alle], [0, alle]]:   # 2: nicht durch den Wald des Saegewerks. Geht es nur dicht an Haeusern vorbei, ruecken die danach weg (_gleis_abstand)
		var stufe: int = versuch[0]
		for k in versuch[1]:
			if not (stufe > 0 and eng.has(k.x + 3)) and not (stufe == 2 and k.x + 4 > SAEGE_ORT.x - 3 and k.x < SAEGE_ORT.x + 7) and _bahn_passt(k):
				_bahn_ort = [k.x, k.y]
				_welt.lege_bahn(k)
				_welt.speichern()
				return

# Werke, zu denen Lastwagen fahren: alle Fabriken, Max' Hallen und die Import-Export-Firma.
# Steht eine Fabrik still, kommt auch kein Lastwagen.
func _laster_ziele() -> Array:
	var l: Array = []
	for o in objs:
		var t: String = o["type"]
		if t == "industrie" or (t == "umgebaut" and ARBEIT_ID.has(o["id"]) and prod.WERKE.has(o["id"])) or t in BETRIEBE or (MaterialScript.FABRIKEN.has(t) and not mat.steht.has(o["id"])):
			l.append([o["kachel"], int(o["groesse"])])
	return l

# Plan: CO2 folgt den Zielen der Jahrzehnte (Dekadenziel.gd). Gruen = im Plan, Gelb = knapp dahinter, Rot = zu weit weg.
func _plan_target() -> float:
	return ziel.co2_soll(_year())

func _plan_status() -> int:
	var diff: float = float(dash.current_co2) - _plan_target()
	if diff <= 0.0:
		return 0
	if diff <= 60.0:
		return 1
	return 2

func _draw_clock() -> void:
	var c := Vector2(CLOCK_D, CLOCK_D) / 2.0
	var r: float = CLOCK_D / 2.0 - 3.0
	var font: Font = ThemeDB.fallback_font
	_clock.draw_circle(c, r, Color(0.08, 0.07, 0.06, 0.88))
	# Jahreszeiten-Ring: Winter blau, Fruehling gruen, Sommer gelb, Herbst orange
	var cols := [Color(0.45, 0.65, 0.95), Color(0.45, 0.85, 0.45), Color(0.98, 0.85, 0.30), Color(0.95, 0.55, 0.20)]
	for s in 4:
		var a0: float = -PI / 2.0 + (float(s) - 0.5) * TAU / 4.0 + PI / 12.0 * 0.0
		_clock.draw_arc(c, r - 5.0, a0 + TAU * 0.0, a0 + TAU / 4.0, 20, cols[s], 8.0, true)
	_clock.draw_arc(c, r, 0, TAU, 48, Color(0.93, 0.87, 0.70), 3.0, true)
	var prog: float = _year_progress()
	var cur_month: int = clampi(int(prog * 12.0), 0, 11)
	for m in 12:
		var ang: float = -PI / 2.0 + (float(m) + 0.5) * TAU / 12.0
		var dir := Vector2(cos(ang), sin(ang))
		_clock.draw_line(c + dir * (r - 14.0), c + dir * (r - 20.0), Color(1, 1, 1, 0.7), 2.0)
		var mc := Color(1, 1, 0.5) if m == cur_month else Color(0.85, 0.85, 0.85, 0.85)
		var txt: String = MONTHS[m]
		var tp: Vector2 = c + dir * (r - 31.0)
		_clock.draw_string(font, tp + Vector2(-9, 4), tr(txt), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, mc)
	# Zeiger
	var ha: float = -PI / 2.0 + prog * TAU
	var hd := Vector2(cos(ha), sin(ha))
	var scol := [Color(0.35, 0.95, 0.4), Color(1.0, 0.85, 0.2), Color(1.0, 0.3, 0.25)]
	var stxt := ["Im Plan", "Knapp dahinter", "Im Rückstand"]
	var stt: int = _plan_status() if dash != null else 0
	_clock.draw_line(c + hd * (r - 22.0), c + hd * (r - 2.0), scol[stt], 5.0, true)
	_clock.draw_circle(c + hd * (r - 22.0), 5.0, scol[stt])
	# Jahreszahl
	var ys: String = str(_year())
	var fs := 22
	var w: float = font.get_string_size(ys, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	_clock.draw_string(font, c + Vector2(-w / 2.0, 8.0), tr(ys), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.98, 0.92, 0.7))
	var datum: String = _datum_text()   # Datum statt der Uhrzeit (Wunsch des Nutzers 28.12.2026)
	var zb: float = font.get_string_size(datum, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	_clock.draw_rect(Rect2(c + Vector2(-zb / 2.0 - 5.0, -27.0), Vector2(zb + 10.0, 16.0)), Color(0.05, 0.16, 0.09))
	_clock.draw_string(font, c + Vector2(-zb / 2.0, -14.5), datum, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.55, 1.0, 0.6) if _etwas_laeuft() else Color(1.0, 0.75, 0.35))   # orange: Die Zeit laeuft langsam (steht im Tagesplan)
	if zeit_faktor > 0.5:   # Max hat die Zeit schneller gestellt
		_clock.draw_string(font, c + Vector2(12.0, 21.5), "2×" if zeit_faktor < 1.5 else "4×", HORIZONTAL_ALIGNMENT_CENTER, 18.0, 12, Color(1.0, 0.75, 0.35))
	if not _plan_mode:   # Zeichen "vorspulen": Antippen oeffnet _uhr_fenster
		var m2: Vector2 = c + Vector2(0, 23.0)
		_clock.draw_circle(m2, 10.5, Color(0.93, 0.87, 0.70), true, -1.0, true)
		_clock.draw_circle(m2, 9.2, Color(0.2, 0.45, 0.28), true, -1.0, true)
		for dx in [-5.0, 0.5]:
			_clock.draw_colored_polygon(PackedVector2Array([m2 + Vector2(dx, -4.5), m2 + Vector2(dx + 5.5, 0), m2 + Vector2(dx, 4.5)]), Color(1.0, 0.97, 0.86))
	# Plan-Ampel unter der Uhr
	var py: float = CLOCK_D + 2.0
	var lbl: String = "⏳ Verlängerung" if ziel.aktiv else stxt[stt]
	# klein und ganz rechts, damit der Knopf "Auftraege" frei bleibt (Wunsch des Nutzers 27.12.2026)
	var lb: float = font.get_string_size(tr(lbl), HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	var lx: float = CLOCK_D - lb - 24.0
	_clock.draw_rect(Rect2(lx, py + 3, lb + 24.0, 20), Color(0.08, 0.07, 0.06, 0.88), true)
	_clock.draw_circle(Vector2(lx + 9.0, py + 13), 5.0, scol[stt])
	_clock.draw_string(font, Vector2(lx + 18.0, py + 17), tr(lbl), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.95, 0.95, 0.9))

const ZOOM_MAX := 11.0   # am Handy weit hineinzoomen, damit die Bilder gross werden (Wunsch des Nutzers, vorher 4.7)

func _set_zoom(z: float) -> void:
	var nz: float = clampf(z, 1.0, ZOOM_MAX) # nie kleiner als der Bildschirm: Bild bleibt immer vollflaechig
	if nz == _zoom:
		return
	_pan *= nz / _zoom
	_zoom = nz
	_layout(true)

# Einfamilienhaus-Bloecke mit Sandwegen anlegen (nur einmal je Karte)
func _haus_wege() -> void:
	var belegt: Dictionary = {}
	for o in objs:
		for x in int(o["groesse"]):
			for y in _tiefe(o):
				belegt[(o["kachel"] as Vector2i) + Vector2i(x, y)] = true
	_welt.haus_bloecke_anlegen(belegt)

# Steht im neuen Land im Osten/Sueden (nicht im gewuerfelten Stadtkern)
func _im_neuen_land(id: String) -> bool:
	for np in _welt.neue_plots:
		if np["id"] == id and np.has("von"):
			id = String(np["von"])   # Teil eines Grundstuecks: zaehlt wie das ganze
			break
	return id in ["giesserei", "zementwerk", "glashuette", "gewerbegrund_1", "gewerbegrund_2"] or (id.begins_with("wohnblock_ind") and id != "wohnblock_industrie")

# Die zusaetzlichen Arbeiter-Wohnbloecke (Osten). Belegte Stellen (z. B. eigene
# Bauplaetze des Spielers) werden nicht angetastet, der Block sucht sich dann Platz daneben.
# Der Laden war frueher 1x1 und ist jetzt 2x2: auf alten Karten waechst er an seinem Platz,
# oder er zieht an eine freie Stelle an der Strasse. Findet sich nichts, bleibt er klein.
func _laden_vergroessern() -> void:
	var lid := "werkzeugladen"
	if _welt.objekt_groesse.has(lid):
		return
	var laden := _find(lid)
	if laden.is_empty():
		return
	var g: int = int(laden["groesse"])
	var belegt: Dictionary = {}
	for o in objs:
		if o["id"] == lid:
			continue
		var a: Vector2i = _welt.objekt_pos.get(o["id"], o["kachel"])
		for x in int(o["groesse"]):
			for y in _tiefe(o):
				belegt[a + Vector2i(x, y)] = true
	for i in _welt.land.size():
		if _welt.land_fest(i) or str(_welt.land[i][0]).begins_with("box_"):
			for x in int(_welt.land[i][2]):
				for y in int(_welt.land[i][2]):
					belegt[(_welt.land[i][1] as Vector2i) + Vector2i(x, y)] = true
	var alt: Vector2i = _welt.objekt_pos.get(lid, laden["kachel"])
	var neu := Vector2i(-99, -99)
	var beste := 0
	for ecke in [Vector2i(0, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1)]:
		var k: Vector2i = alt + ecke
		var zu: int = StadtGenerator.zufahrt(_welt, k, g, "xy")
		if zu > beste and StadtGenerator._frei(_welt, belegt, k, g):
			beste = zu
			neu = k
	if neu.x < -90:
		var rng := RandomNumberGenerator.new()
		rng.seed = 1980
		neu = StadtGenerator._waehle(_welt, belegt, lid, g, rng)
	if neu.x < -90:
		laden["groesse"] = 1
		return
	_welt.objekt_pos[lid] = neu
	_welt.objekt_groesse[lid] = g
	# Baeume unter dem groesseren Laden wegraeumen
	for i in range(_welt.land.size() - 1, -1, -1):
		var b: Vector2i = _welt.land[i][1]
		var bg: int = int(_welt.land[i][2])
		if not _welt.land_fest(i) and b.x < neu.x + g and b.x + bg > neu.x and b.y < neu.y + g and b.y + bg > neu.y:
			_welt.land.remove_at(i)
	_welt.baue_landschaft()
	_welt.speichern()

# Der Greissler steht so nah wie moeglich beim Werkzeug-Laden, an einer Strasse (auch in alten Staenden)
func _greissler_setzen() -> void:
	var gid := "greissler"
	if _welt.objekt_pos.has(gid):
		return
	var haus := _find(gid)
	if haus.is_empty():
		return
	var g: int = int(haus["groesse"])
	var belegt: Dictionary = {}
	for o in objs:
		if o["id"] == gid or treff._weicht(o) and _buttons.has(o["id"]) or o["id"] == "gewerbegrund_1" and not _buttons.has(o["id"]):   # beim Umzug weichen leere Angebote; das Saegewerk zieht gleich in den Wald
			continue
		var a: Vector2i = _welt.objekt_pos.get(o["id"], o["kachel"])
		for x in int(o["groesse"]):
			for y in _tiefe(o):
				belegt[a + Vector2i(x, y)] = true
	for i in _welt.land.size():
		if _welt.land_fest(i) or str(_welt.land[i][0]).begins_with("box_"):
			for x in int(_welt.land[i][2]):
				for y in int(_welt.land[i][2]):
					belegt[(_welt.land[i][1] as Vector2i) + Vector2i(x, y)] = true
	var laden := _find("werkzeugladen")
	var mitte: Vector2i = _welt.objekt_pos.get("werkzeugladen", laden.get("kachel", haus["kachel"]))
	var neu := Vector2i(-99, -99)
	var best := 9999.0
	var schule: Dictionary = _find("altschule")
	var vor_schule := Rect2i(3, 12, 2, 3)   # der kleine Park vor der Alten Schule bleibt frei
	if not schule.is_empty() and schule["kachel"].x > -40:
		vor_schule = Rect2i(schule["kachel"] + Vector2i(int(schule["groesse"]), 0), Vector2i(2, 3))
	for dx in range(-14, 15):
		for dy in range(-14, 15):
			var k: Vector2i = mitte + Vector2i(dx, dy)
			var weit: float = Vector2(dx, dy).length()
			if weit < best and not Rect2i(treff.PARK_ORT, Vector2i(7, 5)).intersects(Rect2i(k, Vector2i(g, g))) and not vor_schule.intersects(Rect2i(k, Vector2i(g, g))) and StadtGenerator.zufahrt(_welt, k, g, "xy") > 0 and StadtGenerator._frei(_welt, belegt, k, g):
				best = weit
				neu = k
	if StadtGenerator._frei(_welt, belegt, StadtGenerator.GREISSLER, g) and StadtGenerator.zufahrt(_welt, StadtGenerator.GREISSLER, g, "alle") > 0:
		neu = StadtGenerator.GREISSLER
	if neu.x < -90:
		var rng := RandomNumberGenerator.new()
		rng.seed = 1981
		neu = StadtGenerator._waehle(_welt, belegt, gid, g, rng)
	if neu.x < -90:
		objs.erase(haus)
		return
	_welt.objekt_pos[gid] = neu
	_welt.objekt_groesse[gid] = g
	for i in range(_welt.land.size() - 1, -1, -1):
		var b: Vector2i = _welt.land[i][1]
		var bg: int = int(_welt.land[i][2])
		if not _welt.land_fest(i) and b.x < neu.x + g and b.x + bg > neu.x and b.y < neu.y + g and b.y + bg > neu.y:
			_welt.land.remove_at(i)
	_welt.baue_landschaft()
	_welt.speichern()

# ---- Max hat manchmal Hunger (Wunsch des Nutzers 25.12.2026): dann faellt ihm nichts ein, bis er beim Greissler isst ----
const HUNGER_TAGE := Vector2(90.0, 150.0)   # so viele Spieltage haelt eine Jause
const JAUSE := {   # code: [Zeichen und Name, Preis, was Max dazu sagt]
	"apfel": ["🍎 Äpfel vom Bauern in der Nähe", 2, "Knackig! Obst aus der Nähe, das gerade reif ist, braucht keine weite Reise und kein langes Kühlen."],
	"brot": ["🍞 Brot mit Butter", 4, "Gut! Das Brot kommt ohne Plastik in meine Tasche. Weniger Verpackung heißt weniger Müll."],
	"wasser": ["🚰 Wasser in die eigene Flasche", 1, "Frisch! Leitungswasser braucht keine Lastwagen und keine Einwegflasche. Das spart viel CO2."],
	"joghurt": ["🥛 Joghurt im Pfandglas", 3, "Fein! Das Glas bringe ich zurück, es wird gewaschen und neu gefüllt. So entsteht weniger Müll."],
}
const MITTAG := {   # warmes Essen haelt laenger satt (MITTAG_SATT)
	"suppe": ["🍲 Gemüsesuppe vom Feld", 6, "Das wärmt! Gemüse aus dem Freiland braucht kein geheiztes Glashaus und spart so CO2."],
	"linsen": ["🥣 Linseneintopf", 7, "Stark! Linsen haben viel Eiweiß, ähnlich wie Fleisch, machen aber viel weniger CO2."],
	"erdaepfel": ["🍲 Erdäpfelgulasch", 8, "Herrlich! Erdäpfel wachsen in der Nähe und lassen sich gut ohne Heizen lagern."],
	"laibchen": ["🍲 Fleischlaibchen mit Erdäpfeln", 10, "Lecker! Aber Fleisch macht viel mehr CO2 als Gemüse. Darum gibt es das nicht jeden Tag."],
}
const MITTAG_SATT := 1.5
var _hunger_in: float = 120.0

func _hungrig() -> bool:
	return _hunger_in <= 0.0 and not _ohne_umweg() and not _find("greissler").is_empty()

func _hunger_tick(tage: float) -> void:
	if _hunger_in <= 0.0 or _ohne_umweg():
		return
	_hunger_in -= tage
	if _hungrig():
		_show_toast("🍽️ Max knurrt der Magen. Beim Greißler gibt es eine Jause.")

func _hunger_satz() -> String:
	return "Mein Magen knurrt, mir fällt nichts ein. Zuerst eine Jause beim Greißler!"

func _zum_greissler() -> void:
	_walk_max_to("greissler", func(): _open_room_now("greissler"))

func _jause_liste(karte: Dictionary = JAUSE) -> Array:
	var l: Array = []
	for code in karte:
		l.append([code, "%s · %d €" % [karte[code][0], karte[code][1]], true])
	return l

func _jause(code: String) -> String:
	var warm: bool = MITTAG.has(code)
	var karte: Dictionary = MITTAG if warm else JAUSE
	if not karte.has(code):
		return ""
	var preis: float = float(karte[code][1])
	if not _pay(preis):
		return "Dafür reicht das Geld noch nicht. %s" % GeldFehltScript.satz(preis, float(dash.player_capital) if dash != null else 0.0)
	_hunger_in = randf_range(HUNGER_TAGE.x, HUNGER_TAGE.y) * (MITTAG_SATT if warm else 1.0)
	return "%s Jetzt kann ich wieder denken." % karte[code][2]

# Dom, Rathaus und Studentenbude sind jetzt doppelt so gross (Kantenlaenge), die Alte Fabrik hat eine zweite Halle (6x3).
# Alte Karten: Sie wachsen nach dem Laden und ziehen dafuer an die naechste freie Stelle mit Strasse.
const GROSS_VORHER := {"dom": 3, "rathaus": 2, "fabrik": 3, "altstadt_l": 1}

func _gross_merken() -> void:
	for id in GROSS_VORHER:
		var o: Dictionary = _find(id)
		if not o.is_empty():
			_welt.objekt_groesse[id] = int(o["groesse"])

func _gross_ziehen() -> void:
	var umzug := false
	for id in GROSS_VORHER:
		var o: Dictionary = _find(id)
		if o.is_empty() or _welt.objekt_groesse.has(id):
			continue
		umzug = true
		var g: int = GROSS_VORHER[id] * 2
		var tief: int = 3 if id == "fabrik" else g
		var k := Vector2i(-99, -99)
		if not o["type"] in ["leer", "baustelle", "abriss"]:
			k = _gross_platz(o, g, tief)
		if k.x < -90:
			_welt.objekt_groesse[id] = int(o["groesse"])   # kein Platz: bleibt klein
			continue
		var feld := Rect2i(k, Vector2i(g, tief))
		for x in objs.duplicate():
			if _stadt_angebot(x) and feld.intersects(Rect2i(x["kachel"], Vector2i(int(x["groesse"]), _tiefe(x)))):
				_obj_entferne(x)
		for i in range(_welt.land.size() - 1, -1, -1):
			if feld.intersects(Rect2i(_welt.land[i][1], Vector2i.ONE * int(_welt.land[i][2]))):
				_welt.land.remove_at(i)
		_setze_lage(o, k, g, tief)
		if id == "fabrik" and o["type"] == "industrie":   # die zweite Halle verbrennt auch Kohle
			dash.current_co2 += float(start_emission[id]) - float(o["emission"])
			o["emission"] = start_emission[id]
	if not umzug:
		return
	_welt.baue_landschaft()
	_welt.speichern()
	_save_game.call_deferred()   # Karte und Spielstand muessen zusammenpassen
	_max_pos = _door_of(_max_loc)
	_layout()

# Fabrikgelaende, Kohlelager und Saegewerk an ihren Platz (auch in alten Spielstaenden)
const SAEGE_ORT := Vector2i(42, 19)   # weit draussen im Osten, mitten in 10 x 10 Kacheln Wald
const WASSER_X := 12   # erste Kachel des Flusses: links davon die Stadt, rechts die Werke
var _lage_v: int = 0

# Baeume direkt vor einem Sandweg oder Gleis verdecken ihn mit ihrem Wiesenfleck: dort keinen Baum (Wunsch des Nutzers 22.12.2026)
func _baeume_vom_weg() -> void:
	if _awards.get("baeume_weg", false):   # nur einmal: selbst gepflanzte Baeume am Weg bleiben (Wunsch des Nutzers 23.12.2026)
		return
	_awards["baeume_weg"] = true
	var vorher: int = _welt.land.size()
	for i in range(_welt.land.size() - 1, -1, -1):
		var l: Array = _welt.land[i]
		if not str(l[0]).begins_with("baum") or _welt.land_fest(i):
			continue
		var t: Vector2i = l[1]
		if [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].any(func(d): return _welt.wege.has(t + d) or _welt.schienen.has(t + d)) \
				or _welt.strassen.has(t) or _welt.radwege.has(t):   # Schienen, Strassen und Wege werden nicht von Baeumen verdeckt (Wunsch des Nutzers 22.12.2026)
			_welt.land.remove_at(i)
	if _welt.land.size() != vorher:
		_welt.baue_landschaft()
		_welt.speichern()

# Baeume, die schon zu nah am grossen Gleis stehen, kommen einmal weg; spaeter selbst gepflanzte bleiben
func _baeume_vom_gleis() -> void:
	if _awards.get("baeume_gleis", false) or _welt.aussenring == null:
		return
	_awards["baeume_gleis"] = true
	var vorher: int = _welt.land.size()
	for i in range(_welt.land.size() - 1, -1, -1):
		if str(_welt.land[i][0]).begins_with("baum") and not _welt.land_fest(i) and _welt.baum_zu_nah(_welt.land[i][1]):
			_welt.land.remove_at(i)
	if _welt.land.size() != vorher:
		_welt.baue_landschaft()
		_welt.speichern()

# Rund um Fabriken und Werke liegt Sand statt Wiese (Wunsch des Nutzers 22.12.2026): ein Feld breit und auf dem eigenen Grund (23.12.2026), nur auf freier Wiese.
# Jedes Werk einmal, danach darf der Spieler es im Planen wieder umfaerben.
func _werk_sand() -> void:
	var fertig: Array = _awards.get("werk_sand2", [])   # 2: jetzt auch auf dem eigenen Grund, alte Werke einmal neu
	var neu := false
	for o in objs:
		if not (String(o["type"]) == "industrie" or String(o["id"]) == kohle.ID):
			continue
		var schluessel := "%s@%d,%d" % [o["id"], (o["kachel"] as Vector2i).x, (o["kachel"] as Vector2i).y]
		if schluessel in fertig:
			continue
		fertig.append(schluessel)
		var a: Vector2i = o["kachel"]
		for x in range(-1, int(o["groesse"]) + 1):
			for y in range(-1, _tiefe(o) + 1):
				var k: Vector2i = a + Vector2i(x, y)
				var eigen: bool = x >= 0 and y >= 0 and x < int(o["groesse"]) and y < _tiefe(o)   # eigener Grund: kein Gruenstreifen bis zum Bild (Wunsch des Nutzers 23.12.2026)
				if not _welt.kachel_gueltig(k) or _welt.orte_zu.has(k) or (_tile_belegt(k) and not eigen):
					continue
				if _welt.boden.get(k, "gras") != "gras" or _welt.strassen.has(k) or _welt.wege.has(k) or _welt.radwege.has(k) or _welt.schienen.has(k):
					continue
				if _welt.bahn != null and (k.x == _welt.bahn.spalte or _welt.bahn.im_weg(k)):
					continue
				_welt.male(k, "sand")
				neu = true
	_awards["werk_sand2"] = fertig
	if neu:
		_welt.speichern()

func _werk_lage() -> void:
	_fabrik_vergroessern()
	_werk_sand()
	_baeume_vom_weg()
	_baeume_vom_gleis()
	if _lage_v == 1:
		_saege_lichtung()
	if _lage_v >= 1:
		if _lage_v < 3 and _saege_falsch():   # aeltere Staende: das Saegewerk stand noch mitten in der Stadt
			_saege_nach_draussen()
			_lage_fertig()
		_lage_v = 3
		return
	_lage_v = 3
	_saege_nach_draussen()
	var k: Dictionary = _find(kohle.ID)
	var f: Dictionary = _find("fabrik")
	if not k.is_empty() and not f.is_empty() and Vector2(k["kachel"]).distance_to(Vector2(f["kachel"])) > 12.0:
		var neu: Array = kohle.suche()
		if neu.size() == 2:
			kohle.ort = neu
			var ziel_k := Vector2i(int(neu[0]), int(neu[1]))
			_land_raeumen(Rect2i(ziel_k, Vector2i(4, 4)))
			_setze_lage(k, ziel_k, 4)
			kohle.auffrischen()
	if not k.is_empty():
		_weg_automatisch(k, 0.0)   # Sandweg zur naechsten Strasse
	_lage_fertig()

func _saege_falsch() -> bool:
	var o: Dictionary = _find("gewerbegrund_1")
	return not o.is_empty() and o["type"] == "saegewerk" and o["owner"] != "player" and not _im_umbau(o) and o["kachel"].x < WASSER_X

func _lage_fertig() -> void:
	if _max_loc == "gewerbegrund_1":
		_max_pos = _door_of("gewerbegrund_1")
	_welt.baue_landschaft()
	_welt.speichern()
	_refresh_all()
	_layout()
	_save_game.call_deferred()

func _land_raeumen(feld: Rect2i) -> void:
	for i in range(_welt.land.size() - 1, -1, -1):
		if feld.intersects(Rect2i(_welt.land[i][1], Vector2i.ONE * int(_welt.land[i][2]))) and not _welt.land_fest(i):
			_welt.land.remove_at(i)

# Die Karte merkt sich nur die Breite. Ohne das hier war die Fabrik nach dem Laden 5 x 3 und zeigte wieder die alten Hallen (23.12.2026).
func _fabrik_tiefe() -> void:
	var o: Dictionary = _find("fabrik")
	if o.is_empty() or int(o["groesse"]) != 5 or _tiefe(o) >= 5:
		return
	var feld := Rect2i(o["kachel"], Vector2i(5, 5))
	var im_weg: Array = objs.filter(func(x): return x["id"] != "fabrik" and feld.intersects(Rect2i(x["kachel"], Vector2i(int(x["groesse"]), _tiefe(x)))))
	if not im_weg.all(_stadt_angebot):   # dort hat Max inzwischen gebaut
		return
	for x in im_weg:
		_obj_entferne(x)
	_land_raeumen(feld)
	_setze_lage(o, o["kachel"], 5, 5)

# Alte Fabrik mit Bueroturm, Portal und Versand: 5 x 5 (so ist das Bild). Leere Grundstuecke der Stadt weichen ihr.
func _fabrik_vergroessern() -> void:
	var o: Dictionary = _find("fabrik")
	if o.is_empty() or _tiefe(o) >= 5:
		return
	# Der Sand um die alten Hallen ist kein Hindernis: erst Wiese, _werk_sand streut ihn am neuen Platz wieder
	var sand: Array = []
	var a: Vector2i = o["kachel"]
	for x in range(-1, int(o["groesse"]) + 1):
		for y in range(-1, _tiefe(o) + 1):
			var t: Vector2i = a + Vector2i(x, y)
			if t.x >= _welt.ufer_ende() and _welt.boden.get(t, "gras") == "sand":   # davor gehoert der Sand zum Fluss
				sand.append(t)
				_welt.boden[t] = "gras"
	var k: Vector2i = _gross_platz(o, 5, 5)
	if k.x < -90:
		for t in sand:
			_welt.boden[t] = "sand"
		return
	var feld := Rect2i(k, Vector2i(5, 5))
	for x in objs.duplicate():
		if _stadt_angebot(x) and feld.intersects(Rect2i(x["kachel"], Vector2i(int(x["groesse"]), _tiefe(x)))):
			_obj_entferne(x)
	_land_raeumen(feld)
	_setze_lage(o, k, 5, 5)
	var neu_sand: Array = _awards.get("werk_sand2", [])
	_awards["werk_sand2"] = neu_sand.filter(func(e): return not String(e).begins_with("fabrik@"))
	_welt.baue_landschaft()
	_welt.speichern()
	if _max_loc == "fabrik":
		_max_pos = _door_of("fabrik")
	_refresh_all()
	_layout()
	_save_game.call_deferred()

# Lichtung rechts neben dem Saegewerk (24.12.2026): Im dichten Wald waren die Holzfaeller nicht zu sehen
func _lichtung() -> Rect2i:
	return Rect2i(SAEGE_ORT + Vector2i(4, 0), Vector2i(3, 7))

# Staende von vorher: Baeume auf der Lichtung einmal wegnehmen
func _saege_lichtung() -> void:
	var o: Dictionary = _find("gewerbegrund_1")
	if o.is_empty() or String(o["type"]) != "saegewerk" or o["kachel"] != SAEGE_ORT:
		return
	for i in range(_welt.land.size() - 1, -1, -1):
		if str(_welt.land[i][0]) in ["baum_laub", "baum_nadel"] and _lichtung().has_point(_welt.land[i][1]):
			_welt.land.remove_at(i)
	_welt.baue_landschaft()
	_welt.speichern()
	_save_game.call_deferred()

# Platz fuer 10 x 10 Kacheln Wald rechts vom Fluss, moeglichst nah an SAEGE_ORT (Wunsch des Nutzers 28.12.2026: immer draussen im Wald)
func _saege_platz() -> Vector2i:
	var voll: Dictionary = {}
	for x in objs:
		if x["id"] != "gewerbegrund_1" and not _stadt_angebot(x):
			for i in int(x["groesse"]) * _tiefe(x):
				voll[(x["kachel"] as Vector2i) + Vector2i(i % int(x["groesse"]), i / int(x["groesse"]))] = true
	var best := Vector2i(-99, -99)
	var note := INF
	for x in range(26, _welt.PLAN_MAX - 7):
		for y in range(_welt.PLAN_MIN + 3, _welt.PLAN_MAX - 7):
			var k := Vector2i(x, y)
			var weit: float = Vector2(k).distance_squared_to(Vector2(SAEGE_ORT))
			if weit < note and range(100).all(func(i): return _saege_frei(k + Vector2i(i % 10 - 3, i / 10 - 3), voll, k == SAEGE_ORT)):
				note = weit
				best = k
	return best

func _saege_frei(t: Vector2i, voll: Dictionary, stamm: bool) -> bool:
	if voll.has(t) or _welt.schienen.has(t) or (_welt.bahn != null and absi(t.x - _welt.bahn.spalte) <= 1):
		return false
	var li: int = _welt.land_index_bei(t)
	if stamm:   # der gewohnte Platz: Strasse am Rand stoert nicht
		return true
	return not _welt.strassen.has(t) and not _welt.reserviert.has(t) and _welt.boden.get(t, "gras") == "gras" and (li < 0 or not _welt.land_fest(li))

# Das Saegewerk steht draussen im Wald, ein Sandweg fuehrt zur Ringstrasse
func _saege_nach_draussen() -> void:
	var o: Dictionary = _find("gewerbegrund_1")
	if o.is_empty() or String(o["type"]) != "saegewerk":
		return
	var ort: Vector2i = _saege_platz()
	if ort.x < -90:
		return
	var wald := Rect2i(ort - Vector2i(3, 3), Vector2i(10, 10))
	for x in objs.duplicate():   # leere Angebote weichen
		if x != o and _stadt_angebot(x) and wald.intersects(Rect2i(x["kachel"], Vector2i(int(x["groesse"]), _tiefe(x)))):
			_obj_entferne(x)
	_land_raeumen(wald)
	_setze_lage(o, ort, 4)
	var weg_y: int = ort.y + 2
	if ort == SAEGE_ORT:
		for x in range(_welt.RING_OST + 1, ort.x):
			_welt.male(Vector2i(x, weg_y), "pfad")
	else:
		_weg_automatisch(o, 0.0)
	var licht := Rect2i(ort + Vector2i(4, 0), Vector2i(3, 7))
	for x in range(wald.position.x, wald.end.x):
		for y in range(wald.position.y, wald.end.y):
			var t := Vector2i(x, y)
			if Rect2i(ort, Vector2i(4, 4)).has_point(t) or licht.has_point(t) or (y == weg_y and x < ort.x):
				continue
			if _welt.kachel_gueltig(t) and not _welt.strassen.has(t) and not _welt.wege.has(t) and _welt.boden.get(t, "gras") == "gras":
				_welt.land.append(["baum_nadel" if (x * 7 + y * 3) % 5 < 3 else "baum_laub", t, 1])

# Jedes fremde Gebaeude braucht eine richtige Strasse: entweder direkt daneben oder vorne (dort sind im
# Bild die Tore) hoechstens 2 Felder weit weg. Sonst wird von der Vorderseite aus eine Strasse gebaut.
# Zur Einfahrt jeder Fabrik fuehrt eine Strasse, dort wo im Bild das Tor ist (Wunsch des Nutzers 27.12.2026). Die meisten haben
# Tore an beiden vorderen Seiten, dann reicht eine davon. Je Fabrik und Platz nur einmal, danach darf Max alles umbauen.
const TOR_LINKS := ["fabrik", "zentrallager"]          # nur links vorne
const TOR_RECHTS := ["glashuette", "recycling", "kompost", "montagewerk", "montage_klein", "lager_gross"]   # nur rechts vorne
const TOR_WEIT := 12                                  # laengere Strassen baut das Spiel nicht von selbst

func _tore(o: Dictionary) -> Array:
	var k: Vector2i = o["kachel"]
	var g: int = int(o["groesse"])
	var t: int = _tiefe(o)
	var links: Array = [k + Vector2i(g / 2, t), k + Vector2i((g - 1) / 2, t)]
	var rechts: Array = [k + Vector2i(g, t / 2), k + Vector2i(g, (t - 1) / 2)]
	var art: String = o["id"] if o["id"] in TOR_LINKS + TOR_RECHTS else o["type"]
	return links if art in TOR_LINKS else rechts if art in TOR_RECHTS else links + rechts

func _tor_strassen() -> void:
	var fertig: Dictionary = _ki_gesagt.get_or_add("tore", {})
	var offen: Array = objs.filter(func(o): return fertig.get(o["id"]) != o["kachel"] and _buttons.has(o["id"]) and (treff._ist_fabrik(o) or o["type"] in ["recycling", "muelltrennung"]) \
		and not o["type"] in ["leer", "baustelle", "abriss", "saegewerk"] and o["id"] != kohle.ID)
	if offen.is_empty():
		return
	_welt._rechne_netz()
	var neu := false
	for o in offen:
		fertig[o["id"]] = o["kachel"]
		var tore: Array = _tore(o)
		if tore.any(func(t): return _welt._an_strasse(t)):
			continue
		for angebote in [false, true]:   # zuerst ohne, dann ueber leere Angebote der Stadt
			var zu: Dictionary = {}
			for x in objs:
				if not (angebote and treff._weicht(x)):
					for i in int(x["groesse"]) * _tiefe(x):
						zu[(x["kachel"] as Vector2i) + Vector2i(i % int(x["groesse"]), i / int(x["groesse"]))] = true
			for l in _welt.land:
				if not (str(l[0]).begins_with("baum") or str(l[0]) == "felsen"):
					for i in int(l[2]) * int(l[2]):
						zu[(l[1] as Vector2i) + Vector2i(i % int(l[2]), i / int(l[2]))] = true
			var weg: Array = _strasse_suchen(tore, zu, true)
			if weg.is_empty() or weg.size() > TOR_WEIT:
				continue
			for t in weg:
				treff._angebote_weg(t, 1)
				_welt.strassen[t] = true
				_welt.boden.erase(t)
				_welt.wege.erase(t)
				var li: int = _welt.land_index_bei(t)
				if li >= 0:
					_welt.land.remove_at(li)
			_welt._rechne_netz()
			neu = true
			break
	if neu:
		treff._fertig()

func _strassen_zu_gebaeuden() -> void:
	_welt._rechne_netz()
	var zu: Dictionary = {}
	for o in objs:
		for i in int(o["groesse"]):
			for j in _tiefe(o):
				zu[(o["kachel"] as Vector2i) + Vector2i(i, j)] = true
	for l in _welt.land:
		if not (str(l[0]).begins_with("baum") or str(l[0]) == "felsen"):
			for i in int(l[2]):
				for j in int(l[2]):
					zu[(l[1] as Vector2i) + Vector2i(i, j)] = true
	var neu := false
	for o in objs:
		if o["owner"] == "player" or o["type"] in ["leer", "baustelle", "abriss", "saegewerk"] or o["id"] == kohle.ID or _berg_platz(o):
			continue   # auf den Berg fuehrt keine Strasse; Saegewerk und Kohlelager haben Sandwege
		var k: Vector2i = o["kachel"]
		var g: int = int(o["groesse"])
		var tief: int = _tiefe(o)
		if range(g).any(func(i): return _welt._an_strasse(k + Vector2i(i, tief)) or _welt._an_strasse(k + Vector2i(i, -1))) \
				or range(tief).any(func(i): return _welt._an_strasse(k + Vector2i(g, i)) or _welt._an_strasse(k + Vector2i(-1, i))):
			continue
		var start: Array = []   # Felder vor den beiden vorderen Seiten, die Mitte zuerst
		for i in g:
			var m: int = g / 2 + (i + 1) / 2 * (1 if i % 2 == 1 else -1)
			start.append_array([k + Vector2i(m, tief), k + Vector2i(g, mini(m, tief - 1))])
		if start.slice(0, 2).any(func(t): return not zu.has(t) and not _welt.boden.get(t, "gras") in ["wasser", "sand"] and _welt._an_strasse(t + (Vector2i(0, 1) if t.y == k.y + tief else Vector2i(1, 0)))):
			continue   # der kurze Weg nach vorne baut sich von selbst
		for t in _strasse_suchen(start, zu):
			_welt.strassen[t] = true
			_welt.wege.erase(t)
			var li: int = _welt.land_index_bei(t)
			if li >= 0:
				_welt.land.remove_at(li)
			neu = true
		_welt._rechne_netz()
	if neu:
		_welt.baue_landschaft()
		_welt.queue_redraw()
		_welt.speichern()

# Kuerzester Weg ueber freie Felder bis zur naechsten Strasse: Felder fuer die neue Strasse, [] = geht nicht
func _strasse_suchen(start: Array, zu: Dictionary, sand: bool = false) -> Array:
	var vorher: Dictionary = {}
	var schlange: Array = []
	for t in start:
		if not zu.has(t) and _strasse_geht(t, sand) and _welt.kachel_gueltig(t) and not _welt.zu_nah_am_wasser(t):
			vorher[t] = t
			schlange.append(t)
	var i := 0
	while i < schlange.size():
		var t: Vector2i = schlange[i]
		i += 1
		for d in [Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1)]:
			var u: Vector2i = t + d
			if _welt._an_strasse(u):
				var weg: Array = [t]
				while vorher[t] != t:
					t = vorher[t]
					weg.append(t)
				return weg
			if not vorher.has(u) and not zu.has(u) and _welt.kachel_gueltig(u) and _strasse_geht(u, sand):
				vorher[u] = t
				schlange.append(u)
	return []

func _strasse_geht(t: Vector2i, sand: bool) -> bool:   # der Sand um die Werke ist kein Hindernis
	if _welt.flaeche_frei(t, 1):
		return true
	return sand and _welt.boden.get(t, "gras") == "sand" and not _welt.zu_nah_am_wasser(t) and not (_welt.strassen.has(t) or _welt.schienen.has(t) or _welt.reserviert.has(t)) \
		and (_welt.bahn == null or absi(t.x - _welt.bahn.spalte) > 1)

# Naechste Stelle fuer g x g mit Strasse vor dem Eingang. Baeume und unverkaufte Grundstuecke der Stadt weichen.
func _gross_platz(o: Dictionary, g: int, tief: int) -> Vector2i:
	_welt._rechne_netz()
	var zu: Dictionary = {}
	for x in objs:
		if x != o:
			for i in int(x["groesse"]):
				for j in _tiefe(x):
					zu[(x["kachel"] as Vector2i) + Vector2i(i, j)] = 1 if _stadt_angebot(x) else 2
	for l in _welt.land:
		if not (str(l[0]).begins_with("baum") or str(l[0]) == "felsen"):
			for i in int(l[2]):
				for j in int(l[2]):
					zu[(l[1] as Vector2i) + Vector2i(i, j)] = 2
	for t in _welt.wege:
		zu[t] = 2
	var mitte: Vector2 = Vector2(o["kachel"]) + Vector2.ONE * float(o["groesse"]) / 2.0
	var best := Vector2i(-99, -99)
	var note := INF
	for x in range(-TileWorldScript.RAND, TileWorldScript.N + TileWorldScript.RAND - g + 1):
		for y in range(-TileWorldScript.RAND, TileWorldScript.N + TileWorldScript.RAND - tief + 1):
			var k := Vector2i(x, y)
			var n: float = (Vector2(k) + Vector2(g, tief) / 2.0).distance_to(mitte)
			if n >= note or not _welt.flaeche_frei(k, g, tief) or StadtGenerator.zufahrt(_welt, k, g, String(StadtGenerator.EINGANG[o["id"]]), tief) == 0:
				continue
			for i in g * tief:
				var t := k + Vector2i(i % g, i / g)
				n += 999.0 if int(zu.get(t, 0)) == 2 or _welt.boden.get(t, "gras") == "platz" else 0.1 * int(zu.get(t, 0))
			if n < note and n < 900.0:
				note = n
				best = k
	return best

func _arbeiterviertel_platzieren() -> void:
	var neu: Array = []
	for o in objs:
		var oid: String = o["id"]
		if _im_neuen_land(oid) and not _welt.objekt_pos.has(oid):
			neu.append(o)
	if neu.is_empty():
		return
	var belegt: Dictionary = {}
	for o in objs:
		if neu.has(o) or _welt.entfernt.has(o["id"]):
			continue
		var a: Vector2i = _welt.objekt_pos.get(o["id"], o["kachel"])
		for x in int(o["groesse"]):
			for y in _tiefe(o):
				belegt[a + Vector2i(x, y)] = true
	for np in _welt.neue_plots:
		if neu.any(func(o): return o["id"] == np["id"]):
			continue
		var pk: Vector2i = _welt.objekt_pos.get(np["id"], np["kachel"])
		for x in int(np["groesse"]):
			for y in int(np.get("tiefe", np["groesse"])):
				belegt[pk + Vector2i(x, y)] = true
	for i in _welt.land.size():
		if _welt.land_fest(i) or str(_welt.land[i][0]).begins_with("box_"):
			for x in int(_welt.land[i][2]):
				for y in int(_welt.land[i][2]):
					belegt[(_welt.land[i][1] as Vector2i) + Vector2i(x, y)] = true
	for o in neu:
		var g3: int = int(o["groesse"])
		var k: Vector2i = _block_platz(o["kachel"], belegt, g3)
		_welt.objekt_pos[o["id"]] = k
		o["kachel"] = k
		for x in g3:
			for y in g3:
				belegt[k + Vector2i(x, y)] = true
		# Baeume und Felsen unter dem Block wegraeumen
		for i in range(_welt.land.size() - 1, -1, -1):
			if _welt.land_fest(i):
				continue
			var a: Vector2i = _welt.land[i][1]
			var g: int = int(_welt.land[i][2])
			if a.x < k.x + g3 and a.x + g > k.x and a.y < k.y + g3 and a.y + g > k.y:
				_welt.land.remove_at(i)
	_welt.baue_landschaft()
	_welt.speichern()

func _block_frei(k: Vector2i, belegt: Dictionary, gr: int) -> bool:
	if not _welt.flaeche_frei(k, gr) or k.x + gr > TileWorldScript.N + 4 or k.y + gr > TileWorldScript.N + 4:
		return false
	for x in gr:
		for y in gr:
			var t := k + Vector2i(x, y)
			if belegt.has(t) or _welt.boden.get(t, "gras") == "platz":
				return false
	return true

func _block_platz(wunsch: Vector2i, belegt: Dictionary, gr: int) -> Vector2i:
	if _block_frei(wunsch, belegt, gr):
		return wunsch
	var best := wunsch
	var note := 99999.0
	for x in range(-4, TileWorldScript.N + 2):
		for y in range(-4, TileWorldScript.N + 2):
			var k := Vector2i(x, y)
			if not _block_frei(k, belegt, gr):
				continue
			var n: float = Vector2(k).distance_to(Vector2(wunsch))
			if x < 0 or y < 0:
				n += 50.0   # lieber im Osten/Sueden als noerdlich am See
			if StadtGenerator.zufahrt(_welt, k, gr, "alle") == 0:
				n += 100.0
			if n < note:
				note = n
				best = k
	return best

# Stadt neu wuerfeln. vor_aufbau = true: Objekte haben noch keine Knoepfe/Bilder
func _stadt_wuerfeln(vor_aufbau: bool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var plan: Dictionary = {}
	for versuch in 6:
		var offen: Array = []
		for o in objs:
			if _im_neuen_land(String(o["id"])):
				continue   # diese stehen im Arbeiterviertel, siehe _arbeiterviertel_platzieren()
			offen.append({"id": o["id"], "groesse": int(o["groesse"]), "tiefe": _tiefe(o), "kachel": o.get("kachel0", o["kachel"])})
		plan = StadtGenerator.wuerfeln(_welt, offen, _welt.LANDSCHAFT, rng)
		break
	_welt.objekt_pos = plan["pos"]
	_welt.land = plan["land"]
	_gross_merken()
	_arbeiterviertel_platzieren()
	if not vor_aufbau:
		for o in objs:
			if not o.has("kachel0"):
				o["kachel0"] = o["kachel"]
			o["kachel"] = _welt.objekt_pos.get(o["id"], o["kachel"])
			o["rect"] = _welt.flaeche_rect(o["kachel"], int(o["groesse"]), _tiefe(o))
			_place_bau_img(o)
		_layout()
	_welt.baue_landschaft()   # entfernt auch alles, was auf Strasse oder Wasser steht
	_welt.speichern()

func _ki_start() -> void:
	if not _ki_gesagt.has("einfuehrung"):   # auch einmal bei alten Spielstaenden, die Kennzahlen sind neu
		einfuehrung.zeige(_ki_start)
	elif _ki != null:
		_ki.sage("start")
		_ki.call_deferred("sage", "auftrag_neu")

# Am Anfang ist das Geld knapp (Wunsch des Nutzers): zuerst billige Container und der erste Filter.
const ANFANG_CONTAINER := 6

# Wie und wo verdient Max Geld? (Wunsch des Nutzers 22.12.2026: K.I. sagt es, zum Beispiel in der Fabrik)
func _geld_tipp() -> String:
	return "So verdienst du Geld: 1. Arbeiten gehen: Tür antippen, dann „Hier arbeiten und Geld verdienen“. Bei Sepp im Sägewerk gibt es %d € im Monat und Holz dazu, in der Alten Fabrik %d €. 2. Erfindungen herstellen lassen und verkaufen. 3. Eigene Gebäude und Wohnhäuser bringen jeden Monat Einnahmen." % [int(_job_grundlohn("saegewerk", "monat")), int(_job_grundlohn("fabrik", "monat"))]

func _ki_anfang() -> String:
	if _year() >= 1990:
		return ""
	# Drei Schritte mit Pfeil und Text gleichzeitig (Wunsch des Nutzers 22.12.2026), danach nur noch Tipps
	var f: String = _fuehrung_text()
	if f != "":
		return f
	var tipps: Array = []
	if auftraege.holz == 0 and not auftraege._saege().is_empty() and auftraege._saege()["owner"] != "player":
		tipps.append("Kennst du Sepp vom Sägewerk draußen im Wald? Tipp auf seine Tür und arbeite bei ihm, Max. Er schenkt dir Holz, und Gebäude aus Holz werden %d %% billiger." % [int(auftraege.HOLZ_RABATT * 100.0)])
	var da := 0
	for c in CONTAINER:
		da += _aufsteller_anzahl(c)
	if da < ANFANG_CONTAINER and not _recyclinghof_fertig():
		if ideen.frei("minirecycling") and _owned_of_type("recycling").is_empty() and _owned_of_type("minirecycling").is_empty():
			tipps.append("Bau die Mini-Recycling-Station, Max (%d € einmalig)! Erst wenn sie steht, lohnen sich Container für Altglas und Altpapier: Sie holt sie ab, und daraus wird neues Glas und Papier." % int(_bau_preis("minirecycling")))
	elif da < ANFANG_CONTAINER:
		tipps.append("Stell Container auf, Max! Altglas %d €, Altpapier %d € einmalig. Was getrennt gesammelt wird, wird wieder zu neuem Glas und Papier. Fenster „Bauen & Kaufen“, dann „Aufstellen“." % [int(CONTAINER["altglas"][2]), int(CONTAINER["altpapier"][2])])
	var filter: String = _ki_filter_schritt()
	if filter != "":
		tipps.append(filter)
	if lab_level >= 1 and ideen.darf_denken():
		tipps.append("Geh in deine Bude und denk nach, Max: Dir fällt die nächste Idee ein." if _labor_umgezogen() == "" else "Geh in dein Labor und denk nach, Max: Dir fällt die nächste Idee ein.")
	if dash != null and dash.player_capital < 3000.0:
		tipps.append("Brauchst du Geld, Max? " + _geld_tipp())
	if tipps.is_empty() and not auftraege.angebot.is_empty() and _nichts_zu_tun():
		tipps.append("Die Leute brauchen Hilfe, Max: %s. Tipp oben rechts auf das Auftragsbrett 📋, dafür gibt es AI-Coins." % ", ".join(auftraege.angebot.map(func(i): return auftraege.KLEIN[i][0])))
	if tipps.is_empty():
		return ""
	if not ("taschenlampe" in researched or "taschenlampe" in _pending):
		tipps.append(String(QUESTS[0]["text"]))
	var t: String = tipps[_plan_runde % tipps.size()]
	_plan_runde += 1
	return t

# Gelber Pfeil am Anfang (Wunsch des Nutzers 22.12.2026): zeigt, wo Max den naechsten Schritt macht,
# bis die Solar-Taschenlampe erfunden und der erste Filter verkauft ist. ["tab", Reiter] oder ["obj", Gebaeude-Id]
var _leitpfeil: Control = null

func _pfeil_ziel() -> Array:
	if _spiel_an():
		return []
	if _year() >= 1990 or _ohne_umweg():
		return []
	# Nur drei Schritte mit Pfeil, danach kommt Max allein weiter und K.I. sagt, was als Nächstes geht
	if not ideen.gedacht():
		return ["obj", MAX_HOME] if not _find(MAX_HOME).is_empty() else []
	if lab_level < 1:
		return [] if _lab_left > 0.0 else ["tab", "labor"]
	var fw: String = _fuehrung_werkzeug()
	if fw != "":
		return ["karte", fw] if _shop_panel != null else ["tab", "shop"]
	var erste: String = ideen.erste_offen()
	if researched.size() <= 1 and _pending.is_empty() and PRODUCTS.has(erste):
		# gekauft, Laden zu: Reiter "Erfinden", dann die Karte der gewaehlten Erfindung (Wunsch des Nutzers 22.12.2026)
		return ["karte", erste] if _katalog != null and _katalog_art == "erfinden" else ["tab", "erfinden"]
	if researched.size() <= 1 and _pending.is_empty() and not _find(MAX_HOME).is_empty():
		return ["obj", MAX_HOME]   # gekauft, Laden zu: zurueck in die Bude und erfinden
	var ziel_fabrik: String = _erste_erfindung_ziel()
	if ziel_fabrik != "" and Time.get_ticks_msec() >= _pfeil_fabrik_ab and not _find(ziel_fabrik).is_empty():
		return ["obj", ziel_fabrik]   # die erste Erfindung ist fertig, K.I. hat es erklaert: jetzt verkaufen
	return []

var _pfeil_fabrik_ab: int = 0   # erst nach der Erklaerung von K.I. zeigt der Pfeil zur Fabrik

# Wohin mit der ersten fertigen Erfindung? "" = schon verkauft oder noch nichts erfunden
func _erste_erfindung_ziel() -> String:
	for pid in researched:
		if pid == "stahl" or filt.FILTER.has(pid) or _nur_produktion(pid):
			continue
		if sold.has(pid) or licenses.has(pid) or werkstatt.has(pid) or vertrag_anteil.has(pid):
			return ""
		if not FABRIK_NO.has(pid):
			return "fabrik"
		return prod.werk_ziel(_wk_ort(pid)) if pid in WERKSTATT_OK else ""
	return ""

# Der Text zum Pfeil: gleicher Schritt, gleiche Reihenfolge
func _fuehrung_text() -> String:
	if not ideen.gedacht():
		return "Willkommen, Max! Geh zuerst in deine Bude und denk nach: Dort fallen dir die ersten Ideen ein."
	if lab_level < 1 and _lab_left <= 0.0:
		return "Gut, Max! Jetzt richtest du dein Labor ein: Reiter „Labor“ (%d € einmalig)." % int(LAB_COSTS[0])
	var fw: String = _fuehrung_werkzeug()
	if fw != "" and _shop_panel != null:
		return "Hier ist %s (%d € einmalig). Tipp es an und kauf es." % ["der Lötkolben" if fw == "loetkolben" else "die Werkbank", int(TOOLS[fw][2])]
	if fw != "":
		return "Das Labor steht! Kauf im „Shop“ einen Lötkolben und eine Werkbank (%d € einmalig), dann kannst du erfinden." % int(TOOLS["loetkolben"][2] + TOOLS["werkbank"][2])
	var zf: String = _erste_erfindung_ziel()
	if zf != "" and Time.get_ticks_msec() >= _pfeil_fabrik_ab:
		return "Deine erste Erfindung ist fertig! Geh jetzt in die %s und verhandle, damit sie gebaut und verkauft wird." % ("Alte Fabrik zu Herrn Brachvogel" if zf == "fabrik" else ("Gewerbehalle" if zf == "gewerbe" else "Werkstatt im Sägewerk"))
	if lab_level >= 1 and researched.size() <= 1 and _pending.is_empty():
		var e1: String = ideen.erste_offen()
		if PRODUCTS.has(e1):
			return "Werkzeug gekauft! Öffne „Erfinden“ und wähle: %s." % PRODUCTS[e1][0]
		return "Lötkolben und Werkbank gekauft! Geh zurück in deine Bude und erfinde dort deine erste Sache."
	return ""

# Wo steht das Ziel auf dem Schirm? (Mitte oben; null = gerade nicht sichtbar)
func _pfeil_punkt(z: Array):
	if z[0] == "karte":   # Karte im offenen Shop- oder Erfinden-Fenster
		var fenster: Control = _shop_panel if _shop_panel != null else (_katalog if _katalog_art == "erfinden" else null)
		if fenster == null or not is_instance_valid(fenster):
			return null
		for k in fenster.find_children("*", "PanelContainer", true, false):
			if k.has_meta("karte_id") and String(k.get_meta("karte_id")) == String(z[1]) and k.is_visible_in_tree():
				var r: Rect2 = k.get_global_rect()
				if not fenster.get_global_rect().grow(-8).encloses(r):
					return null
				return Vector2(r.get_center().x, r.position.y + 2.0)
		return null
	if z[0] == "tab":
		for t in _hand_tabs.get_children():
			if t is Button and t.has_meta("cat") and String(t.get_meta("cat")) == String(z[1]) and t.is_visible_in_tree():
				var r: Rect2 = t.get_global_rect()
				return Vector2(r.get_center().x, r.position.y)
		return null
	if not _karte_frei() or _sel_open or _shop_panel != null or not _buttons.has(z[1]):
		return null
	var b: Control = _buttons[z[1]]
	if not is_instance_valid(b) or not b.is_visible_in_tree():
		return null
	var tr: Transform2D = b.get_global_transform_with_canvas()
	var oben: Vector2 = tr * (b.size / 2.0) + Vector2(0.0, 18.0)   # knapp ueber dem Tuerknopf
	var vp: Vector2 = get_viewport().get_visible_rect().size
	if oben.x < 0.0 or oben.x > vp.x or oben.y < 40.0 or oben.y > vp.y - _hand_height():
		return null   # Gebaeude gerade nicht im Bild
	return oben

func _pfeil_auffrischen() -> void:
	if _hand_tabs == null or _sel_win == null:
		return
	var z: Array = [] if is_instance_valid(_raum_offen) else _pfeil_ziel()   # im Raum laege er ueber den Fenstern
	var p = _pfeil_punkt(z) if not z.is_empty() else null
	if p == null:
		if _leitpfeil != null:
			_leitpfeil.visible = false
		return
	if _leitpfeil == null:
		# selbst gezeichnet, damit er ueberall gelb ist (Emoji-Pfeile sind blau)
		_leitpfeil = Control.new()
		_leitpfeil.z_index = 95
		_leitpfeil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var form := PackedVector2Array([Vector2(-9, -44), Vector2(9, -44), Vector2(9, -20), Vector2(22, -20), Vector2(0, 0), Vector2(-22, -20), Vector2(-9, -20)])
		var rand := Polygon2D.new()
		var dick := PackedVector2Array()
		for q in form:
			dick.append(q * 1.18 + Vector2(0, 2))
		rand.polygon = dick
		rand.color = Color(0.4, 0.2, 0.0)
		_leitpfeil.add_child(rand)
		var innen := Polygon2D.new()
		innen.polygon = form
		innen.color = Color(1.0, 0.84, 0.1)
		_leitpfeil.add_child(innen)
		_sel_win.get_parent().add_child(_leitpfeil)
	# Im Raum (eigene Ebene darueber) wandert der Pfeil mit hinein, sonst waere er verdeckt
	var pfeil_ebene: Node = _raum_offen if _raum_offen != null and is_instance_valid(_raum_offen) else _sel_win.get_parent()
	if _leitpfeil.get_parent() != pfeil_ebene:
		_leitpfeil.get_parent().remove_child(_leitpfeil)
		pfeil_ebene.add_child(_leitpfeil)
	_leitpfeil.visible = true
	var hupf: float = absf(sin(Time.get_ticks_msec() / 220.0)) * 12.0   # huepft auf und ab
	_leitpfeil.global_position = (p as Vector2) - Vector2(0.0, 4.0 + hupf)   # Spitze zeigt auf das Ziel

# Der naechste Schritt bis zum ersten verkauften Filter ("" = schon einer eingebaut)
func _ki_filter_schritt() -> String:
	if not filt.eingebaut.is_empty() or not filt.einbau.is_empty():
		return ""
	var erloes: int = int(float(PRODUCTS["russfilter"][1]) * gewinn_faktor())
	var t := "Filter bringen Geld: Für einen Zyklonfilter zahlt eine Fabrik %d €, und aus dem Schornstein kommt weniger Staub. Nächster Schritt: " % erloes
	if int(prod.lager.get("russfilter", 0)) > 0:
		return t + "in das Stahlwerk gehen und „Filter anbieten“ wählen."
	if prod.auftraege.any(func(a): return String(a["pid"]) == "russfilter"):
		return ""
	if "russfilter" in _pending:
		return ""
	if "russfilter" in researched:
		return t + "Filter bauen lassen, bei Meister Hans in der Gewerbehalle (%d €)." % int(filt.fremd_preis("russfilter"))
	if not ("umwelt" in skills):
		return "" if "umwelt" in _learning else t + "in der Universität den Kurs Umwelttechnik belegen (%d €)." % int(SKILLS["umwelt"][3])
	if not ("werkbank" in tools):
		return t + "im „Shop“ eine Werkbank kaufen (%d €)." % int(TOOLS["werkbank"][2])
	if lab_level < 1:
		return t + "das Labor einrichten (Reiter „Labor“, %d €)." % int(LAB_COSTS[0])
	return t + "den Zyklonfilter erfinden (Reiter „Erfinden“)."

# Was ist laut Spielplan als Naechstes dran? Nimmt reihum die offenen Jahrzehnt-Ziele.
var _plan_runde := 0

func _ki_plan() -> String:
	var anfang: String = _ki_anfang()
	if anfang != "":
		return anfang
	if _plan_runde % 2 == 0 and _wohn_arbeit_noetig():   # jedes zweite Mal: Wohnen und Arbeit, aber nur, wenn das Ziel noch offen ist
		_plan_runde += 1
		return _wohn_arbeit_rat()
	var offen: Array = ziel.ziele().filter(func(z): return not ziel.geschafft(z))
	if offen.is_empty():
		return "Alle Ziele der %der sind geschafft, super, Max! Spare schon für das nächste Jahrzehnt." % ziel.dek()
	var z: Array = offen[_plan_runde % offen.size()]
	_plan_runde += 1
	var k: String = z[0]
	var t := "Ziel der %der: %s %s." % [ziel.dek(), ziel.name_von(k), ziel.stand_text(z)]
	if k == "ideen":
		for pid in PRODUCT_ORDER:
			if pid != "stahl" and not (pid in researched) and not (pid in _pending) and _prod_ok(pid) and _prod_visible(pid):
				return t + " Erfinde als Nächstes: %s (Karte „Erfinden“)." % PRODUCTS[pid][0]
		return t + " Neue Erfindungen kommen mit den nächsten Jahren."
	var wahl := ""
	for b in NEW_BUILDINGS:
		if int(BUILD_YEAR.get(b, 1980)) > _year() or b in PRIVAT or not _bau_objekt(b).is_empty():
			continue
		if (k == "bauwerke" or ziel.hilft(b, k)) and _bau_sperre(b) == "" and (wahl == "" or _bau_preis(b) < _bau_preis(wahl)):
			wahl = b
	if wahl == "":
		return t + " Modernisiere deine Gebäude oder erfinde etwas Neues, dann kannst du wieder bauen."
	t += " Bau als Nächstes: %s (%s €)." % [NEW_BUILDINGS[wahl][0], projekte.punkte(_bau_preis(wahl))]
	var fehlt: float = _bau_preis(wahl) - (float(dash.player_capital) if dash != null else 0.0)
	if fehlt > 0.0:
		return t + " Dir fehlen noch %s €, die kommen mit den Monaten." % projekte.punkte(fehlt)
	var g: int = int(BAU_GROESSE.get(wahl, 2))
	return t + (" Du hast schon Platz dafür." if not _plot_fuer(wahl).is_empty() else " Kauf zuerst ein Grundstück %dx%d (Bauen, dann „Kaufen“)." % [g, g])

func _ki_kontext() -> Dictionary:
	var fehlt: Array = []
	var q: Dictionary = QUESTS[mini(_quest_i, QUESTS.size() - 1)]
	var c: Dictionary = {
		"year": _year(), "era": TimelineManager.current_era_name,
		"co2": int(dash.current_co2) if dash != null else 0, "co2_ziel": int(_plan_target()) if dash != null else 0,
		"kapital": int(dash.player_capital) if dash != null else 0, "einwohner": int(population), "zuzug": _zuzug_erklaerung(),
		"labor_stufe": lab_level, "werkzeug": tools, "skills": skills, "erfindungen_fertig": researched,
		"freie_stunden": int(_free_hours()),
		"umweltziel": ziel.ki_antwort(), "feinstaub": klima.menge_text("staub"), "restmuell_je_einwohner": klima.menge_text("muell"), "wasser_prozent": int(klima.wert("wasser")), "sauberer_strom_prozent": int(klima.wert("strom")), "recycling_prozent": int(klima.wert("recycling")),
		"auftrag": {"nr": _quest_i + 1, "von": QUESTS.size(), "text": String(q["text"])},
		"auftrag_fehlt": fehlt, "ort": "stadt",
		# Ganz am Anfang fuehren die Auftraege, danach die Jahrzehnt-Ziele
		"plan": "" if _year() < 1990 and _quest_i <= 2 and _ki_anfang() == "" else _ki_plan(),
	}
	if not _pending.is_empty():
		c["erfindung_laeuft"] = String(PRODUCTS[String(_pending[0])][0])
	if not _current.is_empty():
		c["ausgewaehlt"] = {"id": _current["id"], "name": _current["name"], "typ": _current["type"], "preis": int(_current["price"])}
	return c

# ---- Viele Grundstuecke zum Kaufen: freie Wiesen an den Strassen ----
const START_NAMEN := ["Birkenwiese", "Mühlacker", "Froschwiese", "Sonnenhang", "Alter Obstgarten", "Schäferwiese", "Lerchenfeld", "Kirschgarten", "Distelacker", "Krähenfeld", "Hasenwiese", "Lindenplatz", "Rübenacker", "Kleefeld", "Mohnwiese", "Storchenwiese", "Haselgrund", "Holunderweg", "Igelwiese", "Fuchsacker", "Ginsterfeld", "Bienenweide", "Amselgrund", "Wacholderfeld", "Marktwiese", "Schlehengrund", "Gänsewiese", "Kornblumenfeld", "Ulmenhof", "Brombeerhang"]
const START_GROESSEN := [[2, 2], [3, 3], [2, 4], [2, 2], [4, 4], [2, 3], [3, 2], [2, 2], [4, 2], [3, 3]]
const START_WEIT := 4        # so weit darf die naechste Strasse hoechstens weg sein

# Wo schon etwas steht. ohne_angebote: unverkaufte Grundstuecke der Stadt zaehlen nicht
func _belegte_kacheln(ohne_angebote: bool = false) -> Dictionary:
	_welt._rechne_zufahrten()
	var zu: Dictionary = {}   # hier duerfen keine Grundstuecke hin
	for t in _welt.wege.keys() + _welt.zufahrten.keys():
		zu[t] = true
	for st in _welt.stiche:
		for i in 21:
			var p: Vector2 = (st[0] as Vector2).lerp(st[1], i / 20.0)
			for q in [Vector2(-0.3, -0.3), Vector2(0.3, 0.3)]:
				zu[Vector2i((p + q).floor())] = true
	for o in objs:
		if ohne_angebote and _stadt_angebot(o) and _zweck(o) == "":
			continue
		for x in int(o["groesse"]):
			for y in _tiefe(o):
				zu[(o["kachel"] as Vector2i) + Vector2i(x, y)] = true
	for l in _welt.land:
		for x in int(l[2]):
			for y in int(l[2]):
				zu[(l[1] as Vector2i) + Vector2i(x, y)] = true
	return zu

# Kacheln nahe an einer Strasse, die naechsten zuerst: [Entfernung, Zufall, Kachel]
func _strassennahe_kacheln() -> Array:
	var felder: Array = []
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var weit: Dictionary = {}   # von den Strassen aus Feld fuer Feld nach aussen, das geht viel schneller als rund um jedes Feld zu suchen
	var rand_felder: Array = _welt.strassen.keys()
	for k in rand_felder:
		weit[k] = 0
	for d in range(1, START_WEIT + 1):
		var naechste: Array = []
		for k in rand_felder:
			for r in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if not weit.has(k + r):
					weit[k + r] = d
					naechste.append(k + r)
		rand_felder = naechste
	var von: int = -TileWorldScript.RAND
	var bis: int = TileWorldScript.N + TileWorldScript.RAND
	for k in weit:
		if k.x < von or k.y < von or k.x >= bis or k.y >= bis:
			continue
		var fern: int = 0 if _welt.im_kern(k) else 10   # zu Beginn lieber in der Stadt als im Umland
		felder.append([fern + (0 if weit[k] <= 1 else weit[k]), rng.randf(), k])
	felder.sort()
	return felder

# Unbebautes Grundstueck, das die Stadt noch verkauft und das beim Start zufaellig verteilt wurde
func _stadt_angebot(o: Dictionary) -> bool:
	return o["owner"] == "city" and o["type"] == "leer" and String(o["id"]).begins_with("start_") and not "_antrag_" in String(o["id"])

# ---- Eigene leere Grundstuecke nebeneinander zaehlen zusammen ----
const WIESE_PREIS := 500.0   # je Feld freie Wiese zwischen den Grundstuecken
var _zusammen_merk: Dictionary = {}   # Groesse -> Ergebnis, gilt nur waehrend das Fenster gefuellt wird

# Lage g x g, die ganz aus eigenen leeren Grundstuecken besteht: {"k": Kachel} oder {}. Fehlende Wiese
# kommt beim Bauen nicht heimlich dazu, die kauft Max vorher ("Nebenan dazukaufen").
func _zusammen_platz(g: int, t: String = "") -> Dictionary:
	var art: String = "w" if WOHNPLAETZE.has(t) else "i" if _ist_industrie(t) else ""   # Wohnbau- und Industriegrund zaehlen nur fuer das, was dort stehen darf
	var merk: String = "%d%s" % [g, art]
	var topf: String = "eigen_" + art
	if _zusammen_merk.has(merk):
		return _zusammen_merk[merk]
	if not _zusammen_merk.has(topf):
		var alle: Dictionary = {}
		for o in objs:
			if _eigen_leer(o) and _zweck(o) != "bahn" and not _nur_fuer(o, t):
				for x in int(o["groesse"]):
					for y in _tiefe(o):
						alle[(o["kachel"] as Vector2i) + Vector2i(x, y)] = String(o["id"])
		_zusammen_merk[topf] = alle
		_zusammen_merk_leeren.call_deferred()
	var eigen: Dictionary = _zusammen_merk[topf]
	var best: Dictionary = {}
	var geprueft: Dictionary = {}
	for e in eigen:
		for dx in g:
			for dy in g:
				var k: Vector2i = (e as Vector2i) - Vector2i(dx, dy)
				if geprueft.has(k):
					continue
				geprueft[k] = true
				var ids: Dictionary = {}
				for i in g * g:
					var feld := k + Vector2i(i % g, i / g)
					if not eigen.has(feld):
						ids = {}
						break
					ids[eigen[feld]] = true
				if not ids.is_empty() and (best.is_empty() or ids.has(_bau_wunsch)):   # gewaehltes Grundstueck zuerst
					best = {"k": k}
	_zusammen_merk[merk] = best
	return best

func _eigen_leer(o: Dictionary) -> bool:
	return o["owner"] == "player" and o["type"] == "leer" and not _ist_wehr(String(o["id"])) and not _berg_platz(o) and not _ist_see(o)

# Um ein Feld (oder mehr) vergroessertes Quadrat rund um ein eigenes Grundstueck: freie Wiese und
# unverkaufte Grundstuecke der Stadt kosten je Feld, eigene leere sind gratis. {"k", "g", "kosten"} oder {}
func _groesser_platz(o: Dictionary, ziel: int = 0) -> Dictionary:
	if not _eigen_leer(o):
		return {}
	var breit: int = int(o["groesse"])
	var tief: int = _tiefe(o)
	var g: int = maxi(ziel, maxi(breit, tief) + (1 if breit == tief else 0))   # ziel: gleich so gross wie noetig
	if g > BAU_MAX:
		return {}
	var zu: Dictionary = _belegte_kacheln(true)
	var eigen: Dictionary = {}
	for e in objs:
		if _eigen_leer(e) and (_zweck(e) in ["", _zweck(o)]):
			for x in int(e["groesse"]):
				for y in _tiefe(e):
					eigen[(e["kachel"] as Vector2i) + Vector2i(x, y)] = true
	var best: Dictionary = {}
	for dx in g - breit + 1:
		for dy in g - tief + 1:
			var k: Vector2i = (o["kachel"] as Vector2i) - Vector2i(dx, dy)
			var n := 0
			for i in g * g:
				var t := k + Vector2i(i % g, i / g)
				if eigen.has(t):
					continue
				n += 1
				if not _startplot_frei(t, 1, 1, zu):
					n = 9999
					break
			if n < 9999 and (best.is_empty() or n * WIESE_PREIS < float(best["kosten"])):
				best = {"k": k, "g": g, "kosten": n * WIESE_PREIS}
	return best

func _nebenan_kaufen(oid: String, ziel: int = 0) -> void:
	var gr: Dictionary = _groesser_platz(_find(oid), ziel)
	if gr.is_empty() or not _pay(float(gr["kosten"])):
		return
	_close()
	var neu: Dictionary = _zusammenlegen(gr["k"], int(gr["g"]))
	if _grund_fuer.has(oid):
		_grund_fuer[neu["id"]] = _grund_fuer[oid]
	if _bau_wunsch == oid:
		_bau_wunsch = neu["id"]
	_refresh_all()
	_save_game()
	_ansehen(neu["id"])
	_show_toast("Dein Grundstück ist jetzt %dx%d groß." % [gr["g"], gr["g"]])

# Macht aus den Grundstuecken unter der Flaeche ein einziges; was uebersteht, bleibt eigenes Grundstueck
func _zusammenlegen(k: Vector2i, g: int) -> Dictionary:
	var flaeche := Rect2i(k, Vector2i(g, g))
	var alte: Array = objs.filter(func(o): return (_eigen_leer(o) or _stadt_angebot(o)) and flaeche.intersects(Rect2i(o["kachel"], Vector2i(int(o["groesse"]), _tiefe(o)))))
	var aus: Array = []
	var nr := 0
	var stempel: int = Time.get_ticks_usec()
	for o in alte:
		var id: String = o["id"]
		aus.append(id)
		_welt.teilung = _welt.teilung.filter(func(e): return e["id"] != id and not e["teile"].any(func(t): return t[0] == id))
		var k0: Vector2i = o["kachel"]
		var breit: int = int(o["groesse"])
		var tief: int = _tiefe(o)
		_obj_entferne(o)
		var voll: Dictionary = {}
		for tg in range(mini(breit, tief), BAU_STANDARD - 1, -1):
			for x in breit - tg + 1:
				for y in tief - tg + 1:
					var r := Rect2i(k0 + Vector2i(x, y), Vector2i(tg, tg))
					if r.intersects(flaeche) or voll.keys().any(func(v): return r.intersects(v)):
						continue
					voll[r] = true
					_plot_anlegen("start_%d_%sr%d" % [stempel, ZWECK_ID.get(_zweck(o), ""), nr], String(o["name"]).trim_suffix(" (Rest)") + " (Rest)", r.position, tg, tg)
					objs[-1]["owner"] = o["owner"]
					objs[-1]["forsale"] = o["forsale"]
					nr += 1
	alte.sort_custom(func(x, y): return x["owner"] == "player" and y["owner"] != "player")
	_plot_anlegen("start_%d_%sz" % [stempel, "".join(alte.map(func(o): return ZWECK_ID.get(_zweck(o), "")).filter(func(z): return z != "").slice(0, 1))], "Mein Grundstück" if alte.is_empty() else String(alte[0]["name"]).trim_suffix(" (Rest)"), k, g, g)
	_welt.neue_plots[-1]["aus"] = aus   # damit die alten Grundstuecke nach dem Zuruecksetzen nicht wiederkommen
	var neu: Dictionary = objs[-1]
	neu["owner"] = "player"
	neu["forsale"] = false
	_welt.speichern()
	_layout()
	return neu

# Guenstigstes Angebot, auf dem ein g x g grosses Gebaeude Platz findet (notfalls mit Wiese daneben):
# {"o": Grundstueck, "wiese": Felder, die Max danach dazukauft} oder {}
func _bestes_angebot(g: int, t: String = "") -> Dictionary:
	var zu: Dictionary = _belegte_kacheln(true)
	var best: Dictionary = {}
	for o in objs:
		if o["type"] != "leer" or o["owner"] == "player" or not o["forsale"] or _ist_wehr(String(o["id"])) or _nur_fuer(o, t) or _spart_auf(o, t):
			continue
		var feld := Rect2i(o["kachel"], Vector2i(int(o["groesse"]), _tiefe(o)))
		var wiese := 9999
		if mini(feld.size.x, feld.size.y) >= g:
			wiese = 0
		elif _stadt_angebot(o) and _zweck(o) == "":
			for x in range(feld.position.x - g + 1, feld.end.x):
				for y in range(feld.position.y - g + 1, feld.end.y):
					var n := 0
					for i in g * g:
						var k := Vector2i(x + i % g, y + i / g)
						if feld.has_point(k):
							continue
						n += 1
						if not _startplot_frei(k, 1, 1, zu):
							n = 9999
							break
					if n <= g * g - BAU_STANDARD * BAU_STANDARD:
						wiese = mini(wiese, n)
		if wiese == 9999:
			continue
		var kosten: float = float(o["price"]) + wiese * WIESE_PREIS
		if best.is_empty() or kosten < float(best["kosten"]):
			best = {"o": o, "wiese": wiese, "kosten": kosten}
	return best

# Eigenes freies Grundstueck, das mit Land daneben gross genug wird, wenn das guenstiger ist als ein neues: {"id", "kosten"} oder {}
var _dazu_merk: Dictionary = {}   # gilt, bis das Bauen-Fenster neu gefuellt oder ein Knopf gedrueckt wird

# Das markierte oder schon fuer dieses Gebaeude gekaufte Grundstueck geht immer vor, auch wenn ein anderes billiger waere.
var _bau_ziel: String = ""   # Gebaeude, fuer das Max gerade Grund sucht

func _vergroessern(t: String) -> Dictionary:
	var g: int = _bau_g(t)
	if _dazu_merk.has(t):
		return _dazu_merk[t]
	var best: Dictionary = {}
	for o in objs:
		if _eigen_leer(o) and not _nur_fuer(o, t) and (o["id"] == _bau_wunsch or _grund_fuer.get(o["id"], "") == t):
			var gr: Dictionary = _groesser_platz(o, g)
			if not gr.is_empty() and (best.is_empty() or o["id"] == _bau_wunsch):
				best = {"id": o["id"], "kosten": gr["kosten"]}
	if not best.is_empty():
		_dazu_merk[t] = best
		return best
	for o in objs:
		if _nur_fuer(o, t):
			continue
		var gr: Dictionary = _groesser_platz(o, g)
		if not gr.is_empty() and (best.is_empty() or float(gr["kosten"]) < float(best["kosten"])):
			best = {"id": o["id"], "kosten": gr["kosten"]}
	if not best.is_empty():
		var neu: float = _grund_preis(g) if _year() >= GRUND_WAHL_AB else float(_bestes_angebot(g, t).get("kosten", INF))
		if neu < float(best["kosten"]):
			best = {}
	_dazu_merk[t] = best
	return best

func _land_dazu(t: String) -> void:
	_dazu_merk.clear()
	_bau_ziel = t
	var v: Dictionary = _vergroessern(t)
	if v.is_empty():
		return
	_grund_fuer[v["id"]] = t
	_ansehen(v["id"])
	_show_toast("📍 „%s“ ist noch zu klein für: %s. Kauf das Land daneben dazu." % [_find(v["id"])["name"], NEW_BUILDINGS[t][0]])

func _grundstueck_fuer_bau(t: String) -> void:
	if not BAU_PLOT.has(t) and not _blaetter_liste(t).is_empty():   # Grundstuecke der passenden Groesse durchblaettern
		_bau_ziel = t
		_blaettern_start(t)
		return
	if not BAU_PLOT.has(t):
		_dazu_merk.clear()
		_bau_ziel = t
		if not _vergroessern(t).is_empty():
			_land_dazu(t)
		else:
			var a: Dictionary = _bestes_angebot(_bau_g(t), t)
			if a.is_empty() or _year() >= GRUND_WAHL_AB:
				antrag.hin(t)
				_show_toast("Gerade ist kein Grundstück groß genug. Beantrage eines beim Bürgermeister.")
				return
			_grund_fuer[a["o"]["id"]] = t
			_ansehen(a["o"]["id"])
			var dazu: String = "" if int(a["wiese"]) == 0 else " und danach das Land daneben (%s €)" % projekte.punkte(int(a["wiese"]) * WIESE_PREIS)
			_show_toast("📍 Hier passt: %s. Kauf dieses Grundstück%s, dann kannst du bauen." % [NEW_BUILDINGS[t][0], dazu])
		return
	var o: Dictionary = _sonder_platz(t)
	if o.is_empty():
		_set_cat("kaufen")
		return
	_ansehen(o["id"])
	_show_toast("Dieses Grundstück passt für: %s." % String(NEW_BUILDINGS[t][0]))

# ---- Grundstuecke durchblaettern (Wunsch des Nutzers): nur die, die gross genug sind, eigene zuerst ----
var _blaettern: Dictionary = {}   # {"t": Gebaeude, "liste": Ids, "i": Nummer}

func _blaetter_liste(t: String) -> Array:
	var g: int = _bau_g(t)
	var l: Array = []
	for o in objs:
		if o["type"] != "leer" or _ist_wehr(String(o["id"])) or (mini(int(o["groesse"]), _tiefe(o)) < g and not _berg_passt(t, o)):
			continue
		if not (o["owner"] == "player" or (o["forsale"] and not _unverkaeuflich(o))):
			continue
		if (t in BAU_GLEIS and not _am_gleis(o["kachel"], int(o["groesse"]))) or _nur_fuer(o, t):
			continue
		l.append(o)
	# eigene zuerst, dann die billigsten
	l.sort_custom(func(a, b): return [0 if a["owner"] == "player" else 1, int(_spart_auf(a, t)), float(a["price"])] < [0 if b["owner"] == "player" else 1, int(_spart_auf(b, t)), float(b["price"])])
	return l.map(func(o): return String(o["id"]))

func _blaettern_start(t: String) -> void:
	var liste: Array = _blaetter_liste(t)
	if liste.is_empty():
		return
	_blaettern_zeigen(t, liste, 0)

func _blaettern_zeigen(t: String, liste: Array, i: int) -> void:
	i = posmod(i, liste.size())
	var oid: String = liste[i]
	_grund_fuer[oid] = t
	_ansehen(oid)
	_blaettern = {"t": t, "liste": liste, "i": i}
	var o: Dictionary = _find(oid)
	var eigen: bool = o["owner"] == "player"
	# zwei Gruppen in der Liste: erst Max' eigene, dann die zum Kaufen; geblaettert wird in der gewaehlten
	var erstes: int = liste.find_custom(func(id): return _find(id)["owner"] != "player")
	if erstes < 0:
		erstes = liste.size()
	var von: int = 0 if eigen else erstes
	var anzahl: int = erstes if eigen else liste.size() - erstes
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 6)
	var zurueck := Button.new()
	zurueck.text = "‹ Zurück"
	zurueck.custom_minimum_size = Vector2(150, 64)
	zurueck.add_theme_font_size_override("font_size", 22)
	zurueck.focus_mode = Control.FOCUS_NONE
	zurueck.pressed.connect(func(): _blaettern_zeigen(t, liste, von + posmod(i - von - 1, anzahl)))
	var mitte := Label.new()
	mitte.text = "📍 %d von %d · %dx%d · %s" % [i - von + 1, anzahl, int(o["groesse"]), _tiefe(o), "gehört dir" if eigen else "%s €" % projekte.punkte(float(o["price"]))]
	mitte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mitte.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var vor := Button.new()
	vor.text = "Weiter ›"
	vor.custom_minimum_size = Vector2(150, 64)
	vor.add_theme_font_size_override("font_size", 22)
	vor.focus_mode = Control.FOCUS_NONE
	vor.pressed.connect(func(): _blaettern_zeigen(t, liste, von + posmod(i - von + 1, anzahl)))
	# farbig (Wunsch des Nutzers): beide gruen
	for paar in [[zurueck, Color(0.2, 0.55, 0.28)], [vor, Color(0.2, 0.55, 0.28)]]:
		var kn: Button = paar[0]
		var farbe: Color = paar[1]
		kn.add_theme_stylebox_override("normal", _leisten_kasten(farbe, Color(0.93, 0.87, 0.70), 2))
		kn.add_theme_stylebox_override("hover", _leisten_kasten(farbe.lightened(0.15), Color(0.93, 0.87, 0.70), 2))
		kn.add_theme_stylebox_override("pressed", _leisten_kasten(farbe.darkened(0.25), Color(0.93, 0.87, 0.70), 2))
	for c in [zurueck, mitte, vor]:
		reihe.add_child(c)
	_actions.add_child(reihe)
	_actions.move_child(reihe, 0)
	# Immer gleich zu sehen, was geht (Wunsch des Nutzers 2.1.2027): eigenes Grundstueck, neues kaufen oder selbst markieren
	var wahl := HBoxContainer.new()
	wahl.add_theme_constant_override("separation", 6)
	var tun: Array = [
		["🏠 Meine (%d)" % erstes, eigen, func():
			if erstes > 0:
				_blaettern_zeigen(t, liste, 0)
			else:
				_show_toast("Du hast gerade kein freies Grundstück, das groß genug ist.")],
		["🛒 Neu kaufen (%d)" % (liste.size() - erstes), not eigen, func():
			if erstes < liste.size():
				_blaettern_zeigen(t, liste, erstes)
			else:
				_show_toast("Gerade wird kein passendes Grundstück verkauft. Markier selbst eine Stelle.")],
		["🗺️ Selbst markieren", false, func():
			_blaettern = {}
			_close()
			antrag.hin(t)],
	]
	for e in tun:
		var kn := Button.new()
		kn.text = e[0]
		kn.focus_mode = Control.FOCUS_NONE
		kn.custom_minimum_size = Vector2(0, 52)
		kn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var grund: Color = Color(0.2, 0.55, 0.28) if e[1] else Color(0.23, 0.2, 0.16)
		for z in ["normal", "hover", "pressed"]:
			kn.add_theme_stylebox_override(z, _leisten_kasten(grund if z == "normal" else grund.lightened(0.12), Color(0.93, 0.87, 0.70), 2))
		kn.pressed.connect(e[2])
		wahl.add_child(kn)
	_actions.add_child(wahl)
	_actions.move_child(wahl, 0)
	var schon: Array = _actions.get_children().filter(func(c): return c is Button and c.text.begins_with("🏗️ %s bauen" % NEW_BUILDINGS[t][0]))
	var nehmen := Button.new()
	nehmen.focus_mode = Control.FOCUS_NONE
	nehmen.custom_minimum_size = Vector2(0, 44)
	nehmen.text = "🏗️ Hier bauen: %s" % NEW_BUILDINGS[t][0]
	nehmen.pressed.connect(func():
		_blaettern = {}
		if eigen:
			_bau_wunsch = oid
			_bau_fragen(t)
		else:
			_kauf_im_buero(oid))
	if eigen and not schon.is_empty():   # nur ein Bau-Knopf, der mit dem Preis (Meldung des Nutzers 2.1.2027)
		nehmen.queue_free()
		schon[0].pressed.connect(func(): _blaettern = {})
		_actions.move_child(schon[0], 2)
	elif eigen:   # fremder Grund: "Gleich kaufen" und "Im Buero verhandeln" stehen schon im Fenster darunter
		_actions.add_child(nehmen)
		_actions.move_child(nehmen, 2)
	else:
		nehmen.queue_free()
	_place_popup.call_deferred()
	_neben_fenster.call_deferred(oid)   # das Fenster ist jetzt groesser als beim Oeffnen

# ---- Grundstueck kaufen und den Platz selbst aussuchen: erst die Groesse, dann ein Klick auf die Karte ----
const GRUND_WAHL_AB := 1990            # vorher gibt es nur die Grundstuecke aus der Kaufen-Liste
var _grund_g: int = 2
var _grund_typ: String = ""            # Gebaeude, fuer das gesucht wird ("" = einfach so)
var _grund_zu: Dictionary = {}         # belegte Kacheln waehrend der Suche
var _grund_fuer: Dictionary = {}       # Grundstueck-Id -> Gebaeude, das dort hin soll

# Ohne Stelle: der billigste Preis ganz draussen. Mit Stelle: der Preis genau dort.
func _grund_preis(g: int, k: Vector2i = Vector2i(999, 999)) -> float:
	return float(_plot_dict("start_", "", k, g, g)["price"])

func _grund_frei(k: Vector2i) -> bool:
	return range(_grund_g * _grund_g).all(func(i): return _welt.kachel_gueltig(k + Vector2i(i % _grund_g, i / _grund_g))) and _startplot_frei(k, _grund_g, _grund_g, _grund_zu, true)

func _grund_nehmen(k: Vector2i, preis: float) -> void:
	if not _grund_frei(k) or not _pay(preis):
		return
	var neu: Dictionary = _zusammenlegen(k, _grund_g)
	if _grund_typ != "":
		_grund_fuer[neu["id"]] = _grund_typ
	_set_plan_mode(false)
	_refresh_all()
	_save_game()
	_ansehen(neu["id"])
	_show_toast("Gekauft! Das Grundstück %dx%d gehört jetzt dir." % [_grund_g, _grund_g])

# Vier 3x3-Felder direkt nebeneinander (zusammen 6x6): zum Zusammenlegen fuer grosse Gebaeude
func _feldblock() -> bool:
	var zu: Dictionary = _belegte_kacheln()
	for f in _strassennahe_kacheln():
		var k: Vector2i = f[2]
		if not _startplot_frei(k, 6, 6, zu):
			continue
		var stempel: int = Time.get_ticks_usec()
		for i in 4:
			_plot_anlegen("start_%d_feld%d" % [stempel, i], "Vierfeld %d" % (i + 1), k + Vector2i(i % 2, i / 2) * 3, 3, 3)
		_welt.feldblock = true
		_welt.speichern()
		return true
	return false

# Zu Spielbeginn fliesst schon ein Bach vom Berg in den Fluss (Wunsch des Nutzers 29.12.2026); ueber Strassen kommt von selbst
# eine kleine Bruecke (Bach.gd). Gesucht wird ein Weg, der nichts Gebautem im Weg ist.
# Alte Stadt: Der grosse Berg ersetzt den kleinen, wenn dort draussen nichts im Weg steht
var _berg_fehlt: Array = []

func _berg_umzug() -> void:
	var alt: Array = _welt.land.filter(func(l): return l[0] == "berg")
	if alt.is_empty() or _ki_gesagt.has("gebirge"):
		return
	_ki_gesagt["gebirge"] = true
	# die vorderste Reihe ist nur Wiese: Was dort schon steht, bleibt davor stehen
	var feld := Rect2i(TileWorldScript.Berg.ORT, Vector2i(TileWorldScript.Berg.GROESSE, TileWorldScript.Berg.GROESSE - 1))
	var stich: Array = _welt.strassen.keys().filter(func(k): return feld.has_point(k) and k.y != TileWorldScript.Berg.STRASSE)   # blinde Strassen der gewachsenen Stadt
	for x in range(feld.position.x, feld.end.x):
		if not _welt.strassen.has(Vector2i(x, TileWorldScript.Berg.STRASSE)):   # sehr alte Stadt ohne Ringstrasse: ein Tunnel ohne Strasse passt nicht
			return
		for y in range(feld.position.y, feld.end.y):
			var k := Vector2i(x, y)
			if _welt.orte_zu.has(k) or _welt.schienen.has(k) or _welt.wege.has(k):
				return
	for o in objs:
		if not _berg_platz(o) and Rect2i(o["kachel"], Vector2i(int(o["groesse"]), _tiefe(o))).intersects(feld):
			return
	for i in range(_welt.land.size() - 1, -1, -1):
		if _welt.land[i][0] == "berg" or (not _welt.land_fest(i) and feld.has_point(_welt.land[i][1])):
			_welt.land.remove_at(i)
	for k in stich:
		_welt.strassen.erase(k)
	TileWorldScript.Berg.ort = TileWorldScript.Berg.ORT
	_welt.land.append(["gebirge", TileWorldScript.Berg.ORT, TileWorldScript.Berg.GROESSE])
	_welt.baue_landschaft()
	for o in objs:
		if _berg_platz(o):
			_setze_lage(o, TileWorldScript.Berg.kachel_von(String(o["id"]), 3), 3)
	for o in _berg_fehlt:
		objs.append(o)
		_welt.objekt_pos[o["id"]] = o["kachel"]
		_objekt_ui(o)
		_place_bau_img(o)
	_berg_fehlt.clear()
	_welt.setze_randbaeume(_year())
	_start_bach()
	_welt.queue_redraw()
	_welt.speichern()

# Weg fuer Fussgaenger und Radfahrer vorne um den Berg herum, von der Strasse links vom Tunnel zur Strasse rechts davon
func _bergweg() -> void:
	var o: Vector2i = _welt.Berg.ort
	var weg: Array = range(1, 4).map(func(i): return Vector2i(o.x - 3, _welt.Berg.STRASSE + i))   # vor dem gemauerten Eingang; der Fuss des Bergs reicht im Bild bis hierher
	for x in range(o.x - 3, o.x + _welt.Berg.GROESSE + 1):
		weg.append(Vector2i(x, _welt.Berg.STRASSE + 4))
	var zu: Dictionary = _belegte_kacheln()
	if _welt.strassen.has(weg[0] + Vector2i.UP) and _welt.strassen.has(weg[-1] + Vector2i.RIGHT) and weg.all(func(k): return _bach_frei(k, zu) and not _welt.strassen.has(k)):
		for k in weg:
			_welt.male(k, "pfad")

# Der Weg zweigte zuerst direkt am Berg ab, dort steht jetzt der Tunneleingang: einmal zwei Felder weiter
func _bergweg_neu() -> void:
	if _plan_mode or _ki_gesagt.has("bergweg2") or not _welt.land.any(func(l): return l[0] == "gebirge"):
		return
	_ki_gesagt["bergweg2"] = true
	var o: Vector2i = _welt.Berg.ort
	var alt: Array = range(1, 4).map(func(i): return Vector2i(o.x - 1, _welt.Berg.STRASSE + i))
	if not alt.all(func(k): return _welt.wege.has(k)):
		return
	var neu: Array = range(1, 5).map(func(i): return Vector2i(o.x - 3, _welt.Berg.STRASSE + i)) + [Vector2i(o.x - 2, _welt.Berg.STRASSE + 4)]
	var zu: Dictionary = _belegte_kacheln()
	if not _welt.strassen.has(neu[0] + Vector2i.UP) or not neu.all(func(k): return _welt.wege.has(k) or not zu.has(k) and not _welt.strassen.has(k) and not _welt.bach.has(k) and not _welt.schienen.has(k) and not _welt.orte_zu.has(k)):
		return
	for k in neu:
		_welt.male(k, "pfad")
	for k in alt:
		_welt.male(k, "pfad_weg")
	_welt.queue_redraw()
	_welt.speichern()

# Eine Strasse, die LAENGS auf dem grossen Gleis liegt (alte Staende, 1.1.2027), gibt es nicht: dort lagen auf der ganzen
# Laenge Bretter. Quer darueber (Strasse links oder rechts daneben) bleibt der Bahnuebergang.
func _gleis_strassen_raeumen() -> void:
	var b = _welt.bahn
	if _plan_mode or b == null:
		return
	var x := int(floor(b.bahnhof.x + b.GLEIS))
	var weg: Array = []
	for k in _welt.strassen:
		var laengs: bool = k.x == x and k.y >= -_welt.RAND and k.y < _welt.N + _welt.RAND and str(_welt.strassen[k]) in ["true", "pflaster", "landstrasse"]
		if laengs and not _welt.strassen.has(k + Vector2i(1, 0)) and not _welt.strassen.has(k - Vector2i(1, 0)) and not _welt.kreuz_felder.has(k):
			weg.append(k)
	if weg.is_empty():
		return
	for k in weg:
		_welt.strassen.erase(k)
	_welt._rechne_zufahrten()
	_welt.queue_redraw()
	b.queue_redraw()
	if b.kreis != null:
		b.kreis.queue_redraw()
	_welt.verkehr._schranken_setzen()

# Bis 30.12.2026 wuchs die Stadt vom Tunnel aus mit einer Sackgasse unter den Fuss des Bergs: einmal wegraeumen.
# Was Max selbst gemalt hat (asphalt_neu) und was zu einem Gebaeude fuehrt, bleibt.
func _bergfuss_raeumen() -> void:
	if _plan_mode or _ki_gesagt.has("bergfuss2"):
		return
	_ki_gesagt["bergfuss2"] = true
	var weg: Array = _welt.strassen.keys().filter(func(k): return _welt.am_bergfuss(k) and not _welt.asphalt_neu.has(k))
	if weg.is_empty():
		return
	var arme := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	var haus := func(k): return objs.any(func(o): return not _berg_platz(o) and Rect2i(o["kachel"], Vector2i(int(o["groesse"]), _tiefe(o))).grow(1).has_point(k))
	var vorher: Dictionary = _welt.strassen.duplicate()
	var ohne: Array = _welt.ohne_weg.keys()
	for k in weg:
		_welt.strassen.erase(k)
	_welt._rechne_zufahrten()
	if _welt.ohne_weg.keys().any(func(id): return not id in ohne):   # ein Haus braucht sie: nur die toten Enden
		_welt.strassen = vorher
		var tot: Array = []
		var i := 0
		while i < weg.size():
			var k: Vector2i = weg[i]
			i += 1
			if not haus.call(k) and arme.filter(func(d): return _welt.verbunden(k, d) and not k + d in tot).size() <= 1:
				tot.append(k)
				weg.erase(k)
				i = 0
		weg = tot
	for k in weg:
		_welt.strassen.erase(k)
	_welt._rechne_zufahrten()
	_welt.queue_redraw()
	_welt.speichern()

func _start_bach() -> void:
	if not _welt.bach.is_empty():
		return
	var berg: Array = _welt.land.filter(func(l): return l[0] == "gebirge")
	if berg.is_empty():
		return
	_bergweg()
	# Aus der Rinne im Berg am rechten Rand heraus, in einer grossen Schleife aussen um den Berg und die Ecke der Ringstrasse,
	# dann in Schlingen nach links bis in den Fluss (Wunsch des Nutzers 29.12.2026)
	var belegt: Dictionary = _belegte_kacheln()
	var links := 0
	while links < 40 and _welt.boden.get(Vector2i(links, -15), "gras") != "wasser":
		links += 1
	while _welt.boden.get(Vector2i(links, -15), "gras") == "wasser":
		links += 1
	for schwung in [3.2, 2.8, 2.4, 1.8, 0.9, 0.0]:
		for mitte in [-13, -12, -14, -15, -11, -16, -17]:
			for phase in [0.0, 1.6, 3.1, 4.7]:
				var bett: Array = _bach_bett(links, mitte, schwung, phase)
				if bett.all(func(k): return _bach_frei(k, belegt)):
					for k in bett:
						_welt.male(k, "bach")
					return

func _bach_bett(links: int, mitte: int, schwung: float, phase: float) -> Array:
	var o := Vector2(_welt.Berg.ort)
	var p: Array = [o + Vector2(17.5, 8.5), o + Vector2(18.5, 8.5), o + Vector2(21.3, 8.0), o + Vector2(23.4, 10.6), o + Vector2(22.3, 13.8), o + Vector2(24.6, 16.8), o + Vector2(24.2, 20.4), Vector2(o.x + 22.0, mitte + 0.5), Vector2(o.x + 20.0, mitte + 0.5)]
	var linie: Array = []
	for i in range(1, p.size() - 2):
		for s in 24:
			linie.append((p[i] as Vector2).cubic_interpolate(p[i + 1], p[i - 1], p[i + 2], s / 24.0))
	var quer: Array = range(links, int(p[-2].x) + 1).filter(func(x): return range(mitte - 4, mitte + 5).any(func(y): return _welt.strassen.has(Vector2i(x, y)) or _welt.schienen.has(Vector2i(x, y))))
	var x: float = p[-2].x
	while x > links:   # vor und hinter jeder Strasse laeuft er gerade, dort liegt eine Bruecke
		var ruhig: float = minf(1.0, maxf(0.0, (x - links - 1.0) / 3.0))
		for q in quer:
			ruhig = minf(ruhig, clampf((absf(x - q - 0.5) - 1.5) / 2.5, 0.0, 1.0))
		linie.append(Vector2(x, mitte + 0.5 + schwung * ruhig * (sin(x * 0.72 + phase) + 0.3 * sin(x * 1.45 + phase * 2.0))))
		x -= 0.05
	var bett: Array = []
	for t in linie:
		var k := Vector2i((t as Vector2).floor())
		if bett.is_empty():
			bett.append(k)
		while bett[-1] != k:   # immer Kante an Kante
			var d: Vector2i = k - bett[-1]
			bett.append(bett[-1] + (Vector2i(signi(d.x), 0) if absi(d.x) > 0 else Vector2i(0, signi(d.y))))
	var l: Array = []
	for k in bett:   # Hin und Her an einer Kachelkante faellt weg
		if l.has(k):
			l = l.slice(0, l.find(k))
		for i in l.size() - 1:   # kommt er sich selbst zu nahe, nimmt er die Abkuerzung (sonst entsteht eine Pfuetze)
			if absi(l[i].x - k.x) + absi(l[i].y - k.y) == 1:
				l = l.slice(0, i + 1)
				break
		l.append(k)
	return l

func _bach_frei(k: Vector2i, zu: Dictionary, senkrecht: bool = false) -> bool:
	if zu.has(k) or not _welt.kachel_gueltig(k) or _welt.wege.has(k) or _welt.wege.has(k + Vector2i.UP) or _welt.schienen.has(k) or _welt.neben_gleis(k, 1, 1):
		return false
	var i: int = _welt.land_index_bei(k)
	if i >= 0 and _welt.land_fest(i):
		return false
	if _welt.strassen.has(k):   # Strassen nur gerade kreuzen
		var laengs := Vector2i(0, 1) if senkrecht else Vector2i(1, 0)
		return not _welt.strassen.has(k + laengs) and not _welt.strassen.has(k - laengs)
	return true

func _startplots_anlegen() -> void:
	_start_bach()
	treff.wohnviertel()   # der gefoerderte Baugrund hat seinen festen Platz
	_feldblock()   # zuerst, solange noch viel Platz ist
	var zu: Dictionary = _belegte_kacheln()
	var felder: Array = _strassennahe_kacheln()
	for o in objs:   # auch rund um den Feldblock bleibt Wiese
		if String(o["id"]).contains("_feld"):
			for x in range(-1, int(o["groesse"]) + 1):
				for y in range(-1, _tiefe(o) + 1):
					zu[(o["kachel"] as Vector2i) + Vector2i(x, y)] = true
	for f in felder:   # ein grosser, billiger Acker draussen fuer den Bauernhof, im Sueden: im Norden braucht das Kohlelager seinen Weg (24.12.2026)
		var hk: Vector2i = f[2]
		if Vector2(hk).distance_to(DOM_MITTE) < 18.0 or hk.y < 12 or not _startplot_frei(hk, 5, 5, zu):
			continue
		_plot_anlegen("start_%d_hof" % Time.get_ticks_usec(), "Acker am Stadtrand", hk, 5, 5)
		for x in range(-1, 6):
			for y in range(-1, 6):
				zu[hk + Vector2i(x, y)] = true
		break
	var n := 0
	for gi in START_NAMEN.size() * 2:
		if n >= START_NAMEN.size():
			break
		var mass: Array = START_GROESSEN[gi % START_GROESSEN.size()]
		for f in felder:
			var k: Vector2i = f[2]
			if not _startplot_frei(k, mass[0], mass[1], zu):
				continue
			_plot_anlegen("start_%d_%d" % [Time.get_ticks_usec(), n], START_NAMEN[n], k, mass[0], mass[1])
			# ein Streifen Wiese bleibt rundherum frei
			for x in range(-1, int(mass[0]) + 1):
				for y in range(-1, int(mass[1]) + 1):
					zu[k + Vector2i(x, y)] = true
			n += 1
			break
	_welt.startplots = true
	_welt.grund_bis = 1980
	_dekaden_grund()
	_welt.speichern()

# Jedes neue Jahrzehnt verkauft die Stadt neue Grundstuecke, auch grosse fuer die neuen Gebaeude
const DEKADEN_GROESSEN := [3, 4, 4, 5, 6, 3]
const DEKADEN_NAMEN := ["Neufeld", "Südhang", "Weidengrund", "Windwiese", "Sonnenfeld", "Auenweg"]

func _dekaden_grund() -> int:
	var neu := 0
	while _welt.grund_bis < ziel.dek():
		_welt.grund_bis += 10
		var zu: Dictionary = _belegte_kacheln()
		var felder: Array = _strassennahe_kacheln()
		for i in DEKADEN_GROESSEN.size():
			var g: int = DEKADEN_GROESSEN[i]
			for f in felder:
				var k: Vector2i = f[2]
				if not _startplot_frei(k, g, g, zu):
					continue
				_plot_anlegen("start_d%d_%d" % [_welt.grund_bis, i], "%s %d" % [DEKADEN_NAMEN[i], _welt.grund_bis], k, g, g)
				for x in range(-1, g + 1):   # ein Streifen Wiese bleibt rundherum frei
					for y in range(-1, g + 1):
						zu[k + Vector2i(x, y)] = true
				neu += 1
				break
		_welt.speichern()
	return neu

# Wird es eng (hoechstens 10 Grundstuecke zu kaufen), legt die Stadt 30 % mehr an als bisher (Wunsch des Nutzers 22.12.2026)
const GRUND_KNAPP := 10
const GRUND_NACHSCHUB := 0.3
var _grund_pruefung: int = 0

# Ein grosses Grundstueck ist immer zu haben (3x3 und 4x4), sonst koennen manche Bauwerke nirgends stehen
func _grosse_nachlegen() -> void:
	for g in [4, 3]:
		if objs.any(func(o): return _stadt_angebot(o) and _zweck(o) == "" and int(o["groesse"]) >= g and _tiefe(o) >= g):
			continue
		var zu: Dictionary = _belegte_kacheln()
		for f in _strassennahe_kacheln():
			var k: Vector2i = f[2]
			if not _startplot_frei(k, g, g, zu):
				continue
			_plot_anlegen("start_%d_gross%d" % [Time.get_ticks_usec(), g], "Großes Grundstück", k, g, g)
			_welt.speichern()
			break

# Jedes Jahr weist die Stadt neue Gruende aus: Industriegruende am rechten Ufer zum halben Preis und normales Bauland
# (Wunsch des Nutzers 30.12.2026: es kam nichts mehr dazu, solange weit draussen noch zehn unverkauft waren)
const JAHR_INDUSTRIE := [[4, 4], [3, 3], [5, 5]]
const JAHR_BAULAND := [[3, 3], [2, 2], [4, 4], [2, 3]]
const JAHR_FREI := 25          # so viele unverkaufte normale Gruende sind genug
const JAHR_INDUSTRIE_FREI := 6

func _jahres_grund() -> void:
	if _year() < 1981 or _year() >= END_YEAR or int(_ki_gesagt.get("grund_jahr", 0)) >= _year() or _plan_mode or _spiel_an():
		return
	var erstes: bool = not _ki_gesagt.has("grund_jahr")
	_ki_gesagt["grund_jahr"] = _year()
	var zu: Dictionary = _belegte_kacheln()
	var felder: Array = _strassennahe_kacheln()
	var offen: Array = objs.filter(_stadt_angebot)
	var ind: int = offen.filter(func(o): return _zweck(o) == "industrie").size()
	var land_frei: int = offen.filter(func(o): return _zweck(o) == "").size()
	var werke: Vector2 = Vector2(_find("fabrik").get("kachel", Vector2i(24, 10)))
	var ost: Array = felder.filter(func(f): return f[2].x >= TileWorldScript.UFER_OST + 1)
	ost.sort_custom(func(a, b): return Vector2(a[2]).distance_to(werke) < Vector2(b[2]).distance_to(werke))
	var neu: Array = []
	var stempel: int = Time.get_ticks_usec()
	for i in mini(4 if erstes else 2, JAHR_INDUSTRIE_FREI - ind):
		var m: Array = JAHR_INDUSTRIE[(i + _year()) % JAHR_INDUSTRIE.size()]
		var id: String = _grund_setzen("start_%d_industrie_%d" % [stempel, i], "Industriegrund %d-%d" % [_year(), i + 1], m, ost, zu)
		if id != "":
			neu.append(id)
	var industrie: int = neu.size()
	if land_frei < JAHR_FREI:
		for i in 2:
			var m: Array = JAHR_BAULAND[(i + _year() * 2) % JAHR_BAULAND.size()]
			var id: String = _grund_setzen("start_n%d_j%d" % [stempel, i], "Bauland %d-%d" % [_year(), i + 1], m, felder, zu)
			if id != "":
				neu.append(id)
	if neu.is_empty():
		return
	_welt.speichern()
	_grundpreise_neu()
	_refresh_all()
	_layout()
	if _ki == null:
		return
	var erster: String = neu[0]
	var text: String = "📍 Max, die Stadt verkauft %d neue Grundstücke." % neu.size()
	if industrie > 0:
		text += " %d davon sind Industriegründe am rechten Ufer: halber Preis, nur für Fabriken, Hallen, Energie und Recycling." % industrie
	_ki.zeige(text)
	_ki.knopf_dazu("📍 Grund ansehen", func(): _ansehen(erster))

func _grund_setzen(id: String, nm: String, mass: Array, felder: Array, zu: Dictionary) -> String:
	for f in felder:
		var k: Vector2i = f[2]
		if not _startplot_frei(k, mass[0], mass[1], zu):
			continue
		_plot_anlegen(id, nm, k, mass[0], mass[1])
		for x in range(-1, int(mass[0]) + 1):   # ein Streifen Wiese bleibt rundherum frei
			for y in range(-1, int(mass[1]) + 1):
				zu[k + Vector2i(x, y)] = true
		return id
	return ""

func _grund_nachschub() -> void:
	if not _welt.startplots or Time.get_ticks_msec() - _grund_pruefung < 8000:
		return
	_grund_pruefung = Time.get_ticks_msec()
	_grosse_nachlegen()
	_jahres_grund()
	var frei := 0
	var alle := 0
	for o in objs:
		if String(o["id"]).begins_with("start_") and not String(o["id"]).contains("_feld") and _zweck(o) == "":
			alle += 1
			if _stadt_angebot(o):
				frei += 1
	if frei > GRUND_KNAPP:
		return
	var soll: int = maxi(3, ceili(float(alle) * GRUND_NACHSCHUB))
	var zu: Dictionary = _belegte_kacheln()
	var felder: Array = _strassennahe_kacheln()
	var neu := 0
	var nr := 0
	while neu < soll and nr < soll * 3:
		var mass: Array = START_GROESSEN[nr % START_GROESSEN.size()]
		nr += 1
		for f in felder:
			var k: Vector2i = f[2]
			if not _startplot_frei(k, mass[0], mass[1], zu):
				continue
			_plot_anlegen("start_n%d_%d" % [Time.get_ticks_usec(), neu], "Neues Bauland %d" % (alle + neu + 1), k, mass[0], mass[1])
			for x in range(-1, int(mass[0]) + 1):   # ein Streifen Wiese bleibt rundherum frei
				for y in range(-1, int(mass[1]) + 1):
					zu[k + Vector2i(x, y)] = true
			neu += 1
			break
	if neu > 0:
		_welt.speichern()
		_grundpreise_neu()
		_refresh_all()
		_layout()
		if _ki != null:
			_ki.zeige("📍 Max, die Stadt hat %d neue Grundstücke zum Kaufen ausgewiesen." % neu)

func _startplot_frei(k: Vector2i, g: int, tiefe: int, zu: Dictionary, weit: bool = false) -> bool:   # weit: auch ausserhalb bis zum Strich, wenn Max selbst waehlt
	for x in g:   # das Schnelle zuerst
		for y in tiefe:
			var t := k + Vector2i(x, y)
			if zu.has(t) or _welt.strassen.has(t) or _welt.boden.get(t, "gras") != "gras":
				return false
	if not weit and (k.x + g > TileWorldScript.N + TileWorldScript.RAND or k.y + tiefe > TileWorldScript.N + TileWorldScript.RAND) or not _welt.flaeche_frei(k, g, tiefe) or _welt.neben_gleis(k, g, tiefe):
		return false
	return _welt.vorgarten == null or not _welt.vorgarten.schulpark().intersects(Rect2i(k, Vector2i(g, tiefe)))   # der Schulpark bleibt frei

# Nach dem Zuruecksetzen: Grundstuecke (samt ihren Teilen) ruecken weg, wenn dort schon etwas anderes steht
func _grund_ausweichen() -> void:
	for o in objs.duplicate():
		var id: String = o["id"]
		if _teil_von(id) != "" or _ist_wehr(id) or _berg_platz(o) or _ist_see(o):
			continue
		if not (id.begins_with("start_") or id.begins_with("plot_") or id.begins_with("bauplatz_") or _im_neuen_land(id)):
			continue
		var gruppe: Array = objs.filter(func(x): return x == o or _teil_von(x["id"]) == id)
		var lo: Vector2i = o["kachel"]
		var hi: Vector2i = lo
		for t in gruppe:
			lo = lo.min(t["kachel"])
			hi = hi.max((t["kachel"] as Vector2i) + Vector2i(int(t["groesse"]), _tiefe(t)))
		var belegt: Dictionary = {}
		for x in objs:
			if not gruppe.has(x):
				for i in int(x["groesse"]):
					for j in _tiefe(x):
						belegt[(x["kachel"] as Vector2i) + Vector2i(i, j)] = true
		for l in _welt.land:
			for i in int(l[2]):
				for j in int(l[2]):
					belegt[(l[1] as Vector2i) + Vector2i(i, j)] = true
		var d: Vector2i = _block_platz(lo, belegt, maxi(hi.x - lo.x, hi.y - lo.y)) - lo
		if d == Vector2i.ZERO:
			continue
		for t in gruppe:
			_setze_lage(t, (t["kachel"] as Vector2i) + d, int(t["groesse"]), _tiefe(t))
		for e in _welt.teilung:
			if gruppe.any(func(x): return x["id"] == e["id"]):
				e["k"] += d
				e["k1"] += d
				for t in e["teile"]:
					t[1] += d

# Vor dem Wuerfeln/Zuruecksetzen: ungekaufte Start-Grundstuecke weg, danach neu verteilen
func _startplots_weg() -> void:
	for o in objs.duplicate():
		if String(o["id"]).begins_with("start_") and String(o["owner"]) != "player":
			_obj_entferne(o)
	_welt.startplots = false
	_ki_gesagt.erase("wohnviertel")

# Kantenlaenge in y-Richtung; leere Grundstuecke duerfen rechteckig sein (groesse x tiefe)
func _tiefe(o: Dictionary) -> int:
	return int(o.get("tiefe", o["groesse"]))

# Grund am Dom ist teuer, je weiter draussen, desto billiger (mal 1,4 bis mal 0,5)
const DOM_MITTE := Vector2(4, 3)
const LAGE_TEUER := 1.4
const LAGE_BILLIG := 0.5

func _lage_faktor(k: Vector2i, g: int, tiefe: int) -> float:
	if _acker(k, g, tiefe):
		return LAGE_BILLIG
	var weit: float = (Vector2(k) + Vector2(g, tiefe) / 2.0).distance_to(DOM_MITTE)
	return clampf(LAGE_TEUER - (weit - 6.0) * 0.03, LAGE_BILLIG, LAGE_TEUER)

# Ab 1990 kostet Grund je Kachel (Wunsch des Nutzers 22.12.2026): ganz draussen und auf dem Acker
# 1.000 €, in der Innenstadt am Dom 10.000 €, dazwischen nach Entfernung. Die 1980er bleiben billig,
# damit Max mit seinem Startgeld anfangen kann.
const GRUND_KACHEL_AB := 1990
const KACHEL_INNEN := 5000.0   # Wunsch des Nutzers 26.12.2026: vorher 10.000, in der Stadt zu teuer
const KACHEL_AUSSEN := 1000.0

func _grund_kachelpreis(k: Vector2i, g: int, tiefe: int) -> float:
	var weit: float = (Vector2(k) + Vector2(g, tiefe) / 2.0).distance_to(DOM_MITTE)
	var je: float = clampf(KACHEL_INNEN - (weit - 6.0) * (KACHEL_INNEN - KACHEL_AUSSEN) / 30.0, KACHEL_AUSSEN, KACHEL_INNEN)
	if _acker(k, g, tiefe):
		je = KACHEL_AUSSEN
	return snappedf(je * g * tiefe, 100.0)

# Liegt der Grund zur Haelfte auf Acker? Dann ist er so billig wie ganz draussen
func _acker(k: Vector2i, g: int, tiefe: int) -> bool:
	var acker := 0
	for x in g:
		for y in tiefe:
			if _welt != null and _welt.boden.get(k + Vector2i(x, y), "gras") == "feld":
				acker += 1
	return acker * 2 >= g * tiefe

# Preise aller Gruende, die noch zu kaufen sind, neu rechnen (beim Laden und jedes Jahr)
func _grundpreise_neu() -> void:
	if _year() < GRUND_KACHEL_AB:
		return
	for o in objs:
		if o["type"] != "leer" or String(o["owner"]) == "player" or not o["forsale"]:
			continue
		o["price"] = snappedf(_grund_kachelpreis(o["kachel"], int(o["groesse"]), _tiefe(o)) * _zweck_faktor(o), 100.0)
		if _zweck(o) == "bahn":
			o["price"] = GLEIS_PREIS
		elif _ist_see(o):
			o["price"] = SEE_PREIS
		if antrag.genehmigt.has(o["id"]):   # zugesagt ist zugesagt
			o["price"] = float(antrag.genehmigt[o["id"]]["preis"])
		if float(_kauf_preis.get(o["id"], 0.0)) > float(o["price"]):
			_kauf_preis.erase(o["id"])

func _plot_dict(id: String, nm: String, k: Vector2i, g: int, tiefe: int = 0) -> Dictionary:
	if tiefe <= 0:
		tiefe = g
	var preis: float = 1000.0 + 500.0 * g * tiefe if id.begins_with("start_") else 4500.0 * (g + tiefe) / 2.0
	preis = snappedf(preis * _lage_faktor(k, g, tiefe), 100.0)
	if _year() >= GRUND_KACHEL_AB:
		preis = _grund_kachelpreis(k, g, tiefe)
	preis = snappedf(preis * _zweck_faktor({"id": id}), 100.0)
	if _zweck({"id": id}) == "bahn":
		preis = GLEIS_PREIS
	if _ist_see({"id": id}):
		preis = SEE_PREIS
	if AntragScript.fuer(id) in BAU_GLEIS:   # ein Bahnhof kostet am Gleis nie mehr als auf einem Bahngrund
		preis = minf(preis, GLEIS_PREIS)
	if id == TileWorldScript.Seilbahn.PLATZ:   # gehoert immer der Stadt
		return {"id": id, "name": nm, "kachel": k, "groesse": g, "tiefe": tiefe, "rect": Rect2(), "owner": "city", "type": "denkmal", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": "Ein Motor in der Station zieht alle Gondeln mit Strom. So kommen alle ohne Auto und ohne Abgase auf den Berg."}
	return {"id": id, "name": nm, "kachel": k, "groesse": g, "tiefe": tiefe, "rect": Rect2(), "owner": "city", "type": "leer", "level": 0, "emission": 0.0, "price": preis, "forsale": true, "hint": ""}

# Klickflaeche und Markierungsring fuer ein Objekt anlegen
func _objekt_ui(o: Dictionary) -> void:
	o["rect"] = _welt.flaeche_rect(o["kachel"], int(o["groesse"]), _tiefe(o))
	var b: Button = RautenKnopfScript.new()
	b.gr = int(o["groesse"])
	b.tiefe = _tiefe(o)
	b.kachel_h = TileWorldScript.KACHEL_H
	b.vorne = _knopf_vorne
	b.klein = o["id"] in KLEINE_HAEUSER
	b.focus_mode = Control.FOCUS_NONE
	b.flat = false
	for st in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:   # unsichtbar, auch bei Plaetzen, die erst spaeter dazukommen
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var oid: String = o["id"]
	b.pressed.connect(func(): _antippen(oid))
	_karten_ebene.add_child(b)
	_buttons[oid] = b
	var ring := Control.new()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.draw.connect(_draw_ring.bind(ring, oid))
	_karten_ebene.add_child(ring)
	_rings[oid] = ring
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE if _plan_mode else Control.MOUSE_FILTER_STOP
	b.mouse_entered.connect(func():
		if _plan_mode:
			return
		ring.set_meta("hover", true); ring.queue_redraw(); _welt.plot_hover(oid, true); _welt.setze_durchsicht(oid); _schild_zeigen(oid))
	b.mouse_exited.connect(func(): ring.set_meta("hover", false); ring.queue_redraw(); _welt.plot_hover(oid, false); _welt.setze_durchsicht(String(_current.get("id", ""))); _schild_weg(oid))

# Namensschild am Mauszeiger (Wunsch des Nutzers)
var _schild: PanelContainer = null
var _schild_id := ""

func _schild_name(o: Dictionary) -> String:
	var t: String = String(o["type"])
	if t == "baustelle" and NEW_BUILDINGS.has(String(o.get("bau_t", ""))):
		return "🚧 " + String(NEW_BUILDINGS[o["bau_t"]][0])
	return String(NEW_BUILDINGS[t][0]) if NEW_BUILDINGS.has(t) else String(o["name"])

func _schild_zeigen(oid: String) -> void:
	var o: Dictionary = _find(oid)
	if o.is_empty():
		return
	if _schild == null:
		_schild = PanelContainer.new()
		_schild.z_index = 60
		_schild.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_schild.add_theme_stylebox_override("panel", projekte._kasten(Color(0.13, 0.17, 0.15, 0.95), 8, Color(0.55, 0.78, 0.45), 2))
		var l := Label.new()
		l.add_theme_font_size_override("font_size", 17)
		_schild.add_child(l)
		_area.add_child(_schild)
	_schild_id = oid
	(_schild.get_child(0) as Label).text = _schild_name(o)
	_schild.visible = true
	_schild.reset_size()
	_schild_setzen(get_viewport().get_mouse_position())

func _schild_setzen(maus: Vector2) -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var p := maus + Vector2(-_schild.size.x / 2.0, -_schild.size.y - 14.0)   # ueber dem Zeiger
	_schild.global_position = Vector2(clampf(p.x, 4.0, maxf(4.0, vp.x - _schild.size.x - 4.0)), maxf(4.0, p.y))

func _schild_weg(oid: String) -> void:
	if _schild != null and _schild_id == oid:
		_schild.visible = false

# Trifft der Punkt dieses Gebaeude? Bodenraute immer; darueber nur dort, wo das Bild etwas zeigt
# (sonst verdecken hohe, grosse Fabriken mit ihrer unsichtbaren Flaeche Gebaeude dahinter).
const KLEINE_HAEUSER := ["altstadt_l", "werkzeugladen", "greissler"]   # klein, mit Beschriftung: grosszuegig anklickbar

func _knopf_trifft(o: Dictionary, b: Button, gpunkt: Vector2) -> bool:
	if o["id"] in KLEINE_HAEUSER:
		var r: Rect2 = o["rect"]   # ganzes Haus samt Beschriftung, auch wenn weit herausgezoomt ist
		return Rect2(_offset + r.position * _scale, r.size * _scale).merge(b.get_global_rect()).grow(6.0).has_point(gpunkt)
	var lokal: Vector2 = gpunkt - b.global_position
	var g: int = int(o["groesse"])
	if RautenKnopfScript.trifft(lokal, b.size, g, TileWorldScript.KACHEL_H, _scale, true, _tiefe(o)):
		return true
	if _ist_flach(o):
		return false   # leere Plaetze liegen flach: Sie fangen keine Klicks von den Plaetzen dahinter ab
	var bild: int = _welt.bild_trifft(String(o["id"]), gpunkt)
	if bild >= 0:
		return bild == 1
	return RautenKnopfScript.trifft(lokal, b.size, g, TileWorldScript.KACHEL_H, _scale, false, _tiefe(o))

# Liegt der Punkt auf dem Haus selbst oder auf seinem Boden (nicht nur im Rand eines kleinen Hauses)?
func _knopf_selbst(o: Dictionary, b: Button, gpunkt: Vector2) -> bool:
	var lokal: Vector2 = gpunkt - b.global_position
	var g: int = int(o["groesse"])
	if RautenKnopfScript.trifft(lokal, b.size, g, TileWorldScript.KACHEL_H, _scale, true, _tiefe(o)):
		return true
	var bild: int = _welt.bild_trifft(String(o["id"]), gpunkt)
	return bild == 1 if bild >= 0 else RautenKnopfScript.trifft(lokal, b.size, g, TileWorldScript.KACHEL_H, _scale, false, _tiefe(o))

# Liegt dieser Knopf an der Stelle ganz vorne? (Gebaeude weiter vorne verdecken die hinteren)
# Leere Plaetze, Unipark und Friedhof liegen flach: Sie fangen keine Klicks von den Haeusern dahinter ab
func _ist_flach(o: Dictionary) -> bool:
	return o["type"] == "leer" or o["id"] in ["unipark", "friedhof"]

func _knopf_vorne(knopf: Button, gpunkt: Vector2) -> bool:
	var beste: Button = null
	var tiefe := -INF   # links oben auf der Karte sind die Werte negativ
	for o in objs:
		var b: Button = _buttons.get(o["id"])
		if b == null or not b.visible:
			continue
		if not _knopf_trifft(o, b, gpunkt):
			continue
		var k: Vector2i = o["kachel"]
		var t: float = float(k.x + k.y + int(o["groesse"])) + float(b.get_index()) * 0.001
		if o["id"] in KLEINE_HAEUSER:
			# Haus und eigener Boden gehen immer vor. Der grosszuegige Rand zaehlt nur, wo sonst nichts liegt,
			# sonst war Max' Grund daneben nicht anzuklicken (Meldung des Nutzers 2.1.2027)
			t = t + 1000.0 if _knopf_selbst(o, b, gpunkt) else -1000000.0
		if t > tiefe:
			tiefe = t
			beste = b
	return beste == knopf

func _obj_bei(k: Vector2i, ausser: String = "") -> Dictionary:
	for o in objs:
		if String(o["id"]) == ausser:
			continue
		var a: Vector2i = o["kachel"]
		var g: int = int(o["groesse"])
		if k.x >= a.x and k.y >= a.y and k.x < a.x + g and k.y < a.y + _tiefe(o):
			return o
	return {}

# Passt eine g x g Flaeche an diese Stelle? (keine Gebaeude, Strasse oder Wasser)
func _plan_platz_frei(k: Vector2i, g: int, ausser: String = "", tiefe: int = 0) -> bool:
	if tiefe <= 0:
		tiefe = g
	if not _welt.kachel_gueltig(k) or not _welt.kachel_gueltig(k + Vector2i(g - 1, tiefe - 1)):
		return false   # nicht ueber den Kartenrand hinaus
	var eigene_ok: bool = ausser != "" and not _braucht_ruhe(_find(ausser))   # verschieben: was keine Ruhe braucht, darf an die Schienen
	if not _welt.flaeche_frei(k, g, tiefe, eigene_ok) or (ausser != "" and _welt.neben_gleis(k, g, tiefe, eigene_ok)):
		return false
	for x in g:
		for y in tiefe:
			if auftraege.orte.belegt(k + Vector2i(x, y)):   # Spiel-Orte bleiben frei
				return false
			if not _obj_bei(k + Vector2i(x, y), ausser).is_empty():
				return false
			# Bei Landschaft (Baeume, Kisten ...) darf nichts uebereinander stehen
			var li: int = _welt.land_index_bei(k + Vector2i(x, y))
			if li >= 0 and not (not _plan_grab.is_empty() and _plan_grab.get("art", "") == "land" and int(_plan_grab.get("i", -2)) == li):
				return false
	return true

# Gebaeude, die ausserhalb der Karte oder uebereinander stehen (alter Fehler beim Verschieben), kommen an ihren alten
# oder den naechsten freien Platz zurueck.
func _plaetze_reparieren() -> void:
	var belegt: Dictionary = {}   # Kachel -> Objekt-Id
	var schlecht: Array = []
	var ordnung: Array = objs.filter(func(o): return not o.has("kachel0") or o["kachel0"] == o["kachel"]) + objs.filter(func(o): return o.has("kachel0") and o["kachel0"] != o["kachel"])
	for o in ordnung:
		if _berg_platz(o):   # liegt fest im Bild, zum Teil ueber dem Kartenrand
			continue
		var ok := true
		var feld: Array = []
		for x in int(o["groesse"]):
			for y in _tiefe(o):
				var t: Vector2i = (o["kachel"] as Vector2i) + Vector2i(x, y)
				feld.append(t)
				if not _welt.kachel_gueltig(t) or belegt.has(t):
					ok = false
		if ok:
			for t in feld:
				belegt[t] = o["id"]
		else:
			schlecht.append(o)
	for o in schlecht:
		var g: int = int(o["groesse"])
		var td: int = _tiefe(o)
		var start: Vector2i = o.get("kachel0", o["kachel"])
		var ziel := Vector2i(-9999, -9999)
		for r in range(0, 14):
			for dx in range(-r, r + 1):
				for dy in range(-r, r + 1):
					if maxi(absi(dx), absi(dy)) != r or ziel.x > -9999:
						continue
					var k: Vector2i = start + Vector2i(dx, dy)
					var frei: bool = _welt.flaeche_frei(k, g, td)
					for x in g:
						for y in td:
							var t: Vector2i = k + Vector2i(x, y)
							if not _welt.kachel_gueltig(t) or belegt.has(t):
								frei = false
					if frei:
						ziel = k
		if ziel.x > -9999:
			o["kachel"] = ziel
			_welt.objekt_pos[o["id"]] = ziel
			for x in g:
				for y in td:
					belegt[ziel + Vector2i(x, y)] = o["id"]
			print("Platz repariert: %s -> %s" % [o["id"], str(ziel)])

func _obj_verschiebe(o: Dictionary, k: Vector2i) -> void:
	o["kachel"] = k
	_welt.objekt_pos[o["id"]] = k
	o["rect"] = _welt.flaeche_rect(k, int(o["groesse"]), _tiefe(o))
	_place_bau_img(o)
	_layout()
	_welt.speichern()
	_welt._rechne_zufahrten()
	if _welt.ohne_weg.has(o["id"]):   # kein Weg dort: ein kleiner Weg zur naechsten Strasse wird gleich mitgebaut
		var n: int = _weg_automatisch(o, 0.0)
		if n < 0:
			_show_toast("%s steht ohne Straße. Zieh es näher an eine Straße, dann baut sich der Weg von selbst." % _schild_name(o))
		elif n > 0:
			_show_toast("%s: ein kleiner Weg (%d Kacheln) zur Straße wurde gleich mitgebaut." % [_schild_name(o), n])

# Baut einen kleinen Weg vom Gebaeude zur naechsten Strasse oder zum naechsten Weg der Stadt.
# Gibt die Zahl der Kacheln zurueck, -1 wenn keiner moeglich ist (zu weit, Wasser oder Gebaeude im Weg).
func _weg_automatisch(o: Dictionary, preis_je_kachel: float, lang: bool = false) -> int:   # lang: auch weite Wege, dann als Strasse (fuer den Roboter)
	var k0: Vector2i = o["kachel"]
	if _berg_platz(o):   # auf den Berg fuehrt der Pfad im Bild
		return 0
	var g: int = int(o["groesse"])
	var td: int = _tiefe(o)
	var vorher: Dictionary = {}
	var schlange: Array = []
	var voll: Dictionary = {}
	for x in g:
		for y in td:
			voll[k0 + Vector2i(x, y)] = true
	var rand: Array = []
	for i in g:
		rand.append(k0 + Vector2i(i, -1)); rand.append(k0 + Vector2i(i, td))
	for j in td:
		rand.append(k0 + Vector2i(-1, j)); rand.append(k0 + Vector2i(g, j))
	var mitte: Vector2i = k0 + Vector2i(g / 2, td / 2)
	rand.sort_custom(func(a, b): return (a - mitte).length_squared() < (b - mitte).length_squared())
	for t in rand:
		if _weg_tauglich(t, voll):
			vorher[t] = t
			schlange.append(t)
	var ende := Vector2i(-9999, -9999)
	var i := 0
	while i < schlange.size() and ende.x == -9999:
		var t: Vector2i = schlange[i]
		i += 1
		if _welt.netz.has(t):
			ende = t
			break
		for n in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]:
			var u: Vector2i = t + n
			if _welt.netz.has(u) and not voll.has(u):
				if not vorher.has(u):
					vorher[u] = t
				ende = u
				break
			if not vorher.has(u) and _weg_tauglich(u, voll) and schlange.size() < 4000:
				vorher[u] = t
				schlange.append(u)
	if ende.x == -9999:
		return -1
	var kette: Array = []
	var c: Vector2i = ende
	while true:
		if not _welt.netz.has(c):
			kette.append(c)
		if vorher[c] == c:
			break
		c = vorher[c]
	if kette.size() > (400 if lang else 40):
		return -1
	if preis_je_kachel > 0.0 and not _pay(preis_je_kachel * kette.size()):
		_geld_fehlt(preis_je_kachel * kette.size())
		return 0
	if _plan_mode and preis_je_kachel > 0.0:
		_schritt_geld += preis_je_kachel * kette.size()
	for t in kette:
		_welt.male(t, "strasse" if lang and kette.size() > 40 and not _welt.zu_nah_am_wasser(t) else "pfad")
	_welt.speichern()
	_welt._rechne_zufahrten()
	return kette.size()

func _weg_tauglich(t: Vector2i, voll: Dictionary) -> bool:
	return _welt.kachel_gueltig(t) and not voll.has(t) and not _welt.orte_zu.has(t) and _welt.boden.get(t, "gras") != "wasser" and not _welt.strassen.has(t) and not _tile_belegt(t) and _welt.land_index_bei(t) < 0 and not _welt._abgeschnitten(t)

func _obj_entferne(o: Dictionary) -> void:
	var oid: String = o["id"]
	objs.erase(o)
	_buttons[oid].queue_free()
	_buttons.erase(oid)
	_rings[oid].queue_free()
	_rings.erase(oid)
	_welt.entferne_knoten(oid)
	var idx := -1
	for i in _welt.neue_plots.size():
		if _welt.neue_plots[i]["id"] == oid:
			idx = i
	if idx >= 0:
		_welt.neue_plots.remove_at(idx)
	else:
		_welt.entfernt.append(oid)
	_welt.speichern()

func _plot_anlegen(oid: String, nm: String, k: Vector2i, g: int, tiefe: int) -> void:
	_welt.neue_plots.append({"id": oid, "name": nm, "kachel": k, "groesse": g, "tiefe": tiefe})
	var o := _plot_dict(oid, nm, k, g, tiefe)
	objs.append(o)
	_objekt_ui(o)
	_place_bau_img(o)

func _plot_neu(k: Vector2i, g: int, tiefe: int) -> void:
	var oid := "plot_neu_%d" % Time.get_ticks_msec()
	var nm := "Neuer Bauplatz %dx%d" % [g, tiefe]
	_plot_anlegen(oid, nm, k, g, tiefe)
	_refresh_all()
	_layout()
	_buttons[oid].mouse_filter = Control.MOUSE_FILTER_IGNORE   # waehrend des Planens nicht anklickbar
	_welt.speichern()
	if mini(g, tiefe) < BAU_STANDARD:
		_show_toast("Bauplatz %dx%d angelegt. Für ein Gebäude braucht es mindestens %dx%d." % [g, tiefe, BAU_STANDARD, BAU_STANDARD])

# Gefoerderter Baugrund im Wohnviertel (Wunsch des Nutzers 28.12.2026): kostet nur 30 %, dafuer nur fuer Wohnhaeuser
# Die Hochalm mit dem Eisenbahntunnel kommt dazu, sobald das grosse Gleis liegt, auch in alten Staedten, wenn dort Platz ist
var _hoch_fehlt: Array = []

func _hochalm_anlegen() -> void:
	var ring = _welt.aussenring
	if _hoch_fehlt.is_empty() or _plan_mode or ring == null or ring.aussen < 0.0 or int(_ki_gesagt.get("hochalm", 0)) >= _year() or not _welt.land.any(func(l): return l[0] == "gebirge"):
		return
	_ki_gesagt["hochalm"] = _year()   # steht etwas im Weg: naechstes Jahr noch einmal
	var H = TileWorldScript.Hochalm
	var feld := Rect2i(H.ORT, Vector2i.ONE * H.GROESSE)
	for x in range(feld.position.x, feld.end.x):
		for y in range(feld.position.y, feld.end.y):
			var k := Vector2i(x, y)
			if _welt.strassen.has(k) or _welt.wege.has(k) or _welt.radwege.has(k) or _welt.schienen.has(k) or _welt.orte_zu.has(k):
				return
	for o in objs:
		if not _berg_platz(o) and Rect2i(o["kachel"], Vector2i(int(o["groesse"]), _tiefe(o))).intersects(feld):
			return
	for k in _welt.bach.keys():   # ein Bach darf bleiben: Er kommt dann aus der Alm heraus (Wunsch des Nutzers 31.12.2026)
		if feld.has_point(k):
			_welt.bach.erase(k)
	for i in range(_welt.land.size() - 1, -1, -1):
		if not _welt.land_fest(i) and feld.has_point(_welt.land[i][1]):
			_welt.land.remove_at(i)
	_welt.land.append(["hochalm", H.ORT, H.GROESSE])
	_welt.baue_landschaft()
	for o in _hoch_fehlt:
		o["price"] = snappedf(float(o["price"]) * _lage_faktor(o["kachel"], 3, 3), 100.0)
		objs.append(o)
		_welt.objekt_pos[o["id"]] = o["kachel"]
		_objekt_ui(o)
		_place_bau_img(o)
	_hoch_fehlt.clear()
	_welt.setze_randbaeume(_year())
	_welt.queue_redraw()
	_welt.speichern()

const FOERDERUNG := 0.3

# ---- Badesee (Wunsch des Nutzers 31.12.2026) ----
# Ein grosser See draussen, von Anfang an, auch in alten Staedten, wenn dort Platz ist. Daneben der Bauplatz fuer die Badeanstalt.
static func _ist_see(o: Dictionary) -> bool:
	return String(o.get("id", "")) == TileWorldScript.Badesee.PLATZ

# Stadt-Projekt "Seilbahn auf den Berg" (Wunsch des Nutzers 1.1.2027): Hat es begonnen, sucht sich die Talstation einen Platz an der Strasse unten am Berg
func _seilbahn_anlegen() -> void:
	if not auftraege.stadt.stand.has("seilbahn") or _plan_mode or _spiel_an() or _welt.berg == null or not _find(TileWorldScript.Seilbahn.PLATZ).is_empty():
		return
	if int(_ki_gesagt.get("seilbahn_platz", 0)) >= _year():   # kein Platz: naechstes Jahr noch einmal
		return
	var k: Vector2i = _seilbahn_suchen()
	if k.x == -9999:
		_ki_gesagt["seilbahn_platz"] = _year()
		return
	_land_raeumen(Rect2i(k, Vector2i(2, 2)))
	_welt.baue_landschaft()
	_plot_anlegen(TileWorldScript.Seilbahn.PLATZ, "Talstation der Seilbahn", k, 2, 2)
	_weg_automatisch(_find(TileWorldScript.Seilbahn.PLATZ), 0.0, true)
	_welt.queue_redraw()
	_refresh_all()
	_layout()
	_welt.speichern()

const SEILBAHN_AB := Vector2(21.0, 14.0)   # am liebsten hier (Kacheln ab Berg.ort), rechts vor dem Berg an der Strassenecke

func _seilbahn_suchen() -> Vector2i:
	var zu: Dictionary = _fest_belegt()
	var mitte: Vector2 = Vector2(TileWorldScript.Berg.ort) + SEILBAHN_AB
	var beste := Vector2i(-9999, -9999)
	var wert := 7.0
	for x in range(floori(mitte.x) - 8, floori(mitte.x) + 8):
		for y in range(floori(mitte.y) - 8, floori(mitte.y) + 8):
			var k := Vector2i(x, y)
			var d: float = (Vector2(k) + Vector2.ONE).distance_to(mitte)
			if d >= wert or not [k, k + Vector2i(1, 0), k + Vector2i(0, 1), k + Vector2i(1, 1)].all(func(f): return _feld_leer(f, zu)):
				continue
			wert = d
			beste = k
	return beste

func _badesee_anlegen() -> void:
	if _welt.badesee != null:
		_welt.badesee.setze_offen(objs.any(func(o): return o["type"] == "badeanstalt" and o["owner"] == "player"))
		return
	if _plan_mode or int(_ki_gesagt.get("badesee", 0)) >= _year() or _spiel_an():   # kein Platz: naechstes Jahr noch einmal
		return
	if _welt.aussenring != null and _welt.aussenring.aussen < 0.0 and not _ki_gesagt.has("hochalm") and _see_warten < 12:   # erst Gleis und Hochalm
		_see_warten += 1
		return
	_ki_gesagt["badesee"] = _year()
	var S = TileWorldScript.Badesee
	var k: Vector2i = _see_suchen(S.GROESSE + S.PLATZ_G + 2, S.GROESSE + 2)
	if k.x == -9999:
		return
	k += Vector2i.ONE
	_land_raeumen(Rect2i(k, Vector2i(S.GROESSE + S.PLATZ_G, S.GROESSE)))
	_welt.land.append(["badesee", k, S.GROESSE])
	_welt.baue_landschaft()
	_plot_anlegen(S.PLATZ, "Bauplatz am Badesee", k + S.PLATZ_AB, S.PLATZ_G, S.PLATZ_G)
	_weg_automatisch(_find(S.PLATZ), 0.0, true)
	_welt.setze_randbaeume(_year())
	_welt.queue_redraw()
	_refresh_all()
	_layout()
	_welt.speichern()

var _see_warten := 0

# Freie Flaeche b x t, moeglichst nah an der Stadt, aber ausserhalb der letzten Haeuser. Summen ueber alle Felder, damit es schnell geht.
func _see_suchen(b: int, t: int) -> Vector2i:
	var f: Rect2i = TileWorldScript.SPIELFELD
	var zu: Dictionary = _fest_belegt()
	var w: int = f.size.x + 1
	var summe := PackedInt32Array()
	summe.resize(w * (f.size.y + 1))
	for y in f.size.y:
		var reihe := 0
		for x in f.size.x:
			var k: Vector2i = f.position + Vector2i(x, y)
			if not _feld_leer(k, zu):
				reihe += 1
			summe[(y + 1) * w + x + 1] = summe[y * w + x + 1] + reihe
	var beste := Vector2i(-9999, -9999)
	var wert := INF
	var mitte := Vector2(6, 8)
	for y in f.size.y - t + 1:
		for x in f.size.x - b + 1:
			if summe[(y + t) * w + x + b] - summe[y * w + x + b] - summe[(y + t) * w + x] + summe[y * w + x] > 0:
				continue
			var d: float = (Vector2(f.position) + Vector2(x + b / 2.0, y + t / 2.0)).distance_to(mitte)
			if d >= 20.0 and d < wert:
				wert = d
				beste = f.position + Vector2i(x, y)
	return beste

func _feld_leer(k: Vector2i, zu: Dictionary) -> bool:
	return not (zu.has(k) or _welt.orte_zu.has(k) or _welt.wege.has(k) or _welt.radwege.has(k) or _welt._gleis_zu.has(k) or _welt.am_bergfuss(k) or not _welt.flaeche_frei(k, 1))

# Felder mit Gebaeuden oder festen Dingen
func _fest_belegt() -> Dictionary:
	var zu: Dictionary = {}
	for i in _welt.land.size():
		var l: Array = _welt.land[i]
		if _welt.land_fest(i) or str(l[0]).begins_with("box_") or str(l[0]).begins_with("dorf_haus") or str(l[0]) in ["brunnen", "bauernhof_felder"]:
			for n in int(l[2]) * int(l[2]):
				zu[(l[1] as Vector2i) + Vector2i(n % int(l[2]), n / int(l[2]))] = true
	for o in objs:
		if o.has("kachel") and not _berg_platz(o):
			for x in int(o["groesse"]):
				for y in _tiefe(o):
					zu[(o["kachel"] as Vector2i) + Vector2i(x, y)] = true
	return zu

# K.I. erklaert einmal, dass man auch freie Wiese kaufen kann (Wunsch des Nutzers 31.12.2026), ausser Max hat es schon entdeckt
func _ki_freier_grund() -> bool:
	if _year() < 1981 or _ki_gesagt.has("freier_grund"):
		return false
	_ki_gesagt["freier_grund"] = true
	if objs.any(func(o): return "_antrag_" in String(o["id"])):
		return false
	_ki.wichtig("🗺️ Max, wusstest du das? Du kannst auch freie Wiese kaufen, nicht nur Gründe mit Tafel. Tippe doppelt auf die Stelle, die dir gefällt, oder geh ins Rathaus. Weit draußen ist es am billigsten. Bau aber nur auf so viel Wiese, wie du brauchst: Dort versickert der Regen und Tiere leben dort.", "🏛️ Grund beantragen", func(): antrag.hin(""))
	_ki.nur_solange(func(): return not objs.any(func(o): return "_antrag_" in String(o["id"])))
	_ki_oeffnen = true
	return true

# K.I. sagt ab 1990, dass eine Badeanstalt fehlt (Wunsch des Nutzers)
func _ki_badeanstalt() -> bool:
	if _year() < int(BUILD_YEAR["badeanstalt"]) or _ki_gesagt.has("badeanstalt") or _find(TileWorldScript.Badesee.PLATZ).get("type", "") != "leer":
		return false
	_ki_gesagt["badeanstalt"] = true
	_ki.wichtig("🏊 Max, an unserem Badesee ist fast niemand. Es fehlt eine Badeanstalt mit Umkleiden, Duschen und Rettungsschwimmern! Bau eine, dann kommen die Badegäste und die Leute sind zufriedener. Und wer hier badet, muss nicht weit wegfahren.", "📍 Zum Badesee", func(): _ansehen(TileWorldScript.Badesee.PLATZ))
	_ki.nur_solange(func(): return _find(TileWorldScript.Badesee.PLATZ).get("type", "") == "leer")
	_ki_oeffnen = true
	return true

# Plaetze oben auf dem Berg (Berg.gd): brauchen keine Strasse, werden nie geteilt, zusammengelegt oder verschoben
const BERG_BAU := ["wind", "riesenwindrad", "hoehenwind", "luftmess"]   # passt auch, wenn es sonst mehr Platz braucht

static func _berg_platz(o: Dictionary) -> bool:
	return TileWorldScript.Berg.platz(String(o.get("id", ""))) or TileWorldScript.Hochalm.platz(String(o.get("id", "")))

static func _berg_passt(t: String, o: Dictionary) -> bool:
	return _berg_platz(o) and (t in BERG_BAU and (String(o["id"]).begins_with("bauplatz_berg") or String(o["id"]).begins_with("bauplatz_hochalm")) or BAU_PLOT.has(t) and String(o["id"]).begins_with(String(BAU_PLOT[t])))

static func _gefoerdert(o: Dictionary) -> bool:
	return String(o.get("id", "")).contains("_wohnbau_")

# Industriegrund (Wunsch des Nutzers 30.12.2026): halber Preis, dafuer nur Fabriken, Werke, Hallen, Energie und Recycling
const INDUSTRIE := 0.5
const INDUSTRIE_DAZU := ["recycling", "minirecycling", "muelltrennung", "klaeranlage", "entsalzung", "trinkwasser", "altlasten", "abgaspruef", "staubfilter", "entschwefelung", "nullmuell"]
const ZWECK_ID := {"wohn": "wohnbau_", "industrie": "industrie_"}

static func _ist_industrie(t: String) -> bool:
	return BauKatalogScript.art(t) in ["arbeit", "energie"] or t in INDUSTRIE_DAZU

# Wofuer ist der Grund bestimmt? "" = fuer alles
static func _zweck(o: Dictionary) -> String:
	var id: String = String(o.get("id", ""))
	if id.begins_with("gleis_") and id.ends_with("_bahn"):
		return "bahn"
	if "_antrag_" in id:   # vom Buergermeister genehmigt (Grundantrag.gd)
		return "antrag"
	return "wohn" if id.contains("_wohnbau_") else "industrie" if id.contains("_industrie_") else ""

const AntragScript := preload("res://scripts/Grundantrag.gd")

static func _zweck_faktor(o: Dictionary) -> float:
	if _zweck(o) == "antrag":
		return AntragScript.RABATT if AntragScript.fuer(String(o["id"])) != "" else 1.0
	return {"wohn": FOERDERUNG, "industrie": INDUSTRIE}.get(_zweck(o), 1.0)

func _zweck_satz(o: Dictionary) -> String:
	if _zweck(o) == "antrag":
		return antrag.satz(String(o["id"]))
	return {"wohn": "🏘️ Geförderter Baugrund: Er kostet nur 30 %, dafür dürfen hier nur Wohnhäuser stehen.",
		"industrie": "🏭 Industriegrund: Er kostet nur die Hälfte, dafür dürfen hier nur Fabriken, Hallen, Energie und Recycling stehen.",
		"bahn": "🚆 Bahngrund: Er liegt direkt am großen Gleis. Er ist für Bahnhöfe gedacht, du darfst aber auch alles andere bauen."}.get(_zweck(o), "")

# Der Bahnhofsgrund am Schienenkreis (Netz.gd) ist nur fuer Bahnhof und Park-and-ride: dort laufen die Gleise hindurch
func _nur_fuer(o: Dictionary, t: String) -> bool:
	if _berg_platz(o):   # auf den Kuppen Windraeder und Messstation, auf der Alm nur Huetten (BAU_PLOT)
		return not _berg_passt(t, o)
	if _ist_see(o):
		return t != "badeanstalt"
	if _zweck(o) == "antrag":
		return not AntragScript.fuer(String(o["id"])) in ["", t]
	return String(o["id"]) == "ring_bahnhof" and not (t in BAU_GLEIS) or _gefoerdert(o) and not WOHNPLAETZE.has(t) \
		or _zweck(o) == "industrie" and not _ist_industrie(t)

# Wofuer ist dieser Grund da? "" = fuer alles
func _nur_wofuer(o: Dictionary) -> String:
	var oid: String = String(o.get("id", ""))
	if oid == "":
		return ""
	if oid.begins_with("bauplatz_alm"):
		return tr("Almhütten")
	if _berg_platz(o):
		return tr("Windräder, Messstation und Sender")
	if _ist_see(o):
		return tr("die Badeanstalt")
	if oid == steg.PLATZ:
		return tr("die Anlegestelle")
	if _ist_wehr(oid):
		return tr("Wasserkraftwerke")
	if oid == "ring_bahnhof":
		return tr("Bahnhöfe")
	if _gefoerdert(o):
		return tr("Wohnhäuser")
	if _zweck(o) == "industrie":
		return tr("Fabriken, Hallen, Energie und Recycling")
	var t: String = AntragScript.fuer(oid) if _zweck(o) == "antrag" else ""
	return tr(String(NEW_BUILDINGS[t][0])) if NEW_BUILDINGS.has(t) else ""

func _nur_info(o: Dictionary) -> String:
	return tr("„%s“ ist nur für: %s.") % [tr(String(o["name"])), _nur_wofuer(o)]

# Max hat einen Grund gewaehlt, auf dem das nicht stehen darf: erst kurz sagen, dann weiter (Wunsch des Nutzers 31.12.2026)
func _mit_info(t: String, weiter: Callable) -> Callable:
	var o: Dictionary = _find(_bau_wunsch) if _bau_wunsch != "" else {}
	if o.is_empty() or o["owner"] != "player" or o["type"] != "leer" or _nur_wofuer(o) == "" or (_platz_passt(t, o) if BAU_PLOT.has(t) else not _nur_fuer(o, t) and not _ist_wehr(String(o["id"]))):
		return weiter
	var satz: String = _nur_info(o) + "\n" + tr("Für das hier brauchst du einen anderen Platz: %s.") % tr(String(NEW_BUILDINGS[t][0]))
	return func(): _confirm_buy(satz, "", func():
		_bau_wunsch = ""
		weiter.call(), "Hier geht das nicht", "📍 Anderen Platz suchen")

# Bahngrund ist auch fuer alles andere frei (Wunsch des Nutzers 30.12.2026), wird dafuer aber erst zuletzt vorgeschlagen
func _spart_auf(o: Dictionary, t: String) -> bool:
	return _zweck(o) == "bahn" and not (t in BAU_GLEIS)

# ---- Feste Gebaeudegroessen: Grundstueck teilen, wenn das Gebaeude kleiner ist ----
func _passt_auf(t: String, o: Dictionary) -> bool:
	if BAU_PLOT.has(t) or _ist_wehr(String(o["id"])):
		return BAU_PLOT.has(t) and _platz_passt(t, o)
	if (t in BAU_GLEIS and not _am_gleis(o["kachel"], int(o["groesse"]))) or _nur_fuer(o, t):
		return false
	return mini(int(o["groesse"]), _tiefe(o)) >= _bau_g(t) or _berg_passt(t, o)

# Lage und Groesse eines Grundstuecks aendern (Bild, Klickflaeche und Karte ziehen mit)
func _setze_lage(o: Dictionary, k: Vector2i, g: int, tiefe: int = 0) -> void:
	if tiefe <= 0:
		tiefe = g
	var oid: String = o["id"]
	if not o.has("kachel0"):
		o["kachel0"] = o["kachel"]
	o["kachel"] = k
	o["groesse"] = g
	o["tiefe"] = tiefe
	o["rect"] = _welt.flaeche_rect(k, g, tiefe)
	_welt.objekt_pos[oid] = k
	_welt.objekt_groesse[oid] = g
	if brach.ort.has(oid):   # Brachvogels neue Werke legt das Spiel beim Laden an dieser Stelle wieder an
		brach.ort[oid] = [k.x, k.y]
	for np in _welt.neue_plots:
		if np["id"] == oid:
			np["groesse"] = g
			np["tiefe"] = tiefe
	_buttons[oid].gr = g
	_buttons[oid].tiefe = tiefe
	_place_bau_img(o)

# Das Gebaeude bekommt eine Ecke (am liebsten an der Strasse), der Rest wird in moeglichst grosse
# eigene Bauplaetze aufgeteilt. Streifen mit nur 1 Kachel bleiben Wiese. Rueckgabe: Zahl der Restplaetze.
func _teile_grundstueck(o: Dictionary, g: int) -> int:
	var breit: int = int(o["groesse"])
	var tief: int = _tiefe(o)
	if g > mini(breit, tief) or (g == breit and g == tief) or _berg_platz(o):
		return 0
	var k0: Vector2i = o["kachel"]
	var dx: int = breit - g
	var dy: int = tief - g
	var ecke: Vector2i = k0 + Vector2i(dx, dy)
	var beste := -1
	for e in [Vector2i(dx, dy), Vector2i(0, dy), Vector2i(dx, 0), Vector2i(0, 0)]:
		var n: int = StadtGenerator.zufahrt(_welt, k0 + e, g, "alle")
		if n > beste:
			beste = n
			ecke = k0 + e
	var voll: Dictionary = {}
	for x in g:
		for y in g:
			voll[ecke + Vector2i(x, y)] = true
	var von: String = _teil_von(o["id"])
	if von == "":
		von = o["id"]
	var basis: String = String(o["name"]).trim_suffix(" (Rest)")
	var teile: Array = []
	for tg in range(mini(breit, tief), BAU_STANDARD - 1, -1):
		for x in breit - tg + 1:
			for y in tief - tg + 1:
				var tk: Vector2i = k0 + Vector2i(x, y)
				var frei := true
				for a in tg:
					for b in tg:
						frei = frei and not voll.has(tk + Vector2i(a, b))
				if not frei:
					continue
				for a in tg:
					for b in tg:
						voll[tk + Vector2i(a, b)] = true
				var nr := 1
				while not _find("teil_%s_%d" % [von, nr]).is_empty():
					nr += 1
				var tid: String = "teil_%s_%d" % [von, nr]
				_welt.neue_plots.append({"id": tid, "name": basis + " (Rest)", "kachel": tk, "groesse": tg, "von": von})
				var teil: Dictionary = _plot_dict(tid, basis + " (Rest)", tk, tg)
				teil["owner"] = o["owner"]
				teil["forsale"] = false
				objs.append(teil)
				_objekt_ui(teil)
				_place_bau_img(teil)
				teile.append([tid, tk, tg])
	_welt.teilung.append({"id": o["id"], "k": k0, "g": breit, "h": tief, "k1": ecke, "g1": g, "teile": teile})
	_setze_lage(o, ecke, g)
	_layout()
	_welt.speichern()
	_save_game()
	return teile.size()

# Grundstueck, zu dem dieser Restplatz gehoert ("" = kein Restplatz)
func _teil_von(oid: String) -> String:
	for np in _welt.neue_plots:
		if np["id"] == oid:
			return String(np.get("von", ""))
	return ""

# Ist auf einem geteilten Grundstueck alles wieder abgerissen, wird es wieder ein grosses Grundstueck
func _teilung_pruefen() -> void:
	var geaendert := false
	for i in range(_welt.teilung.size() - 1, -1, -1):
		var e: Dictionary = _welt.teilung[i]
		var o: Dictionary = _find(String(e["id"]))
		if o.is_empty():
			_welt.teilung.remove_at(i)
			continue
		if not _teilung_leer(e, o):
			continue
		for t in e["teile"]:
			var teil: Dictionary = _find(String(t[0]))
			if not _current.is_empty() and _current["id"] == teil["id"]:
				_close()
			_obj_entferne(teil)
			_welt.objekt_pos.erase(t[0])
			_welt.objekt_groesse.erase(t[0])
		_welt.teilung.remove_at(i)
		_setze_lage(o, e["k"], int(e["g"]), int(e["h"]))
		geaendert = true
	if geaendert:
		_layout()
		_welt.speichern()

func _teilung_leer(e: Dictionary, o: Dictionary) -> bool:
	var typ: String = String(o["type"])
	if typ in ["baustelle", "abriss"] or NEW_BUILDINGS.has(typ) or o["kachel"] != e["k1"] or int(o["groesse"]) != int(e["g1"]):
		return false
	var eigene: Array = [o["id"]]
	for t in e["teile"]:
		var teil: Dictionary = _find(String(t[0]))
		if teil.is_empty() or teil["type"] != "leer" or teil["kachel"] != t[1] or int(teil["groesse"]) != int(t[2]):
			return false
		eigene.append(teil["id"])
	# Auf den Wiesenstreifen darf nichts Neues stehen
	for x in int(e["g"]):
		for y in int(e["h"]):
			var k: Vector2i = (e["k"] as Vector2i) + Vector2i(x, y)
			var da: Dictionary = _obj_bei(k)
			if not da.is_empty():
				if not da["id"] in eigene:
					return false
			elif not _welt.flaeche_frei(k, 1) or _welt.land_index_bei(k) >= 0:
				return false
	return true

# Aeltere Spielstaende: Gebaeude, die noch das ganze Grundstueck fuellen, auf ihre feste Groesse bringen
func _groessen_anpassen() -> void:
	_teilung_pruefen()
	for o in objs.duplicate():
		var t: String = String(o.get("bau_t", "")) if o["type"] == "baustelle" else String(o["type"])
		if o["owner"] == "player" and NEW_BUILDINGS.has(t):
			_teile_grundstueck(o, _bau_g(t))

# "Karte zuruecksetzen" stellt alte Plaetze her: geteilte Grundstuecke wandern als Ganzes mit
func _teilung_merken() -> Dictionary:
	var plots: Array = _welt.neue_plots.filter(func(np): return np.has("von") or String(np["id"]).begins_with("start_"))
	return {"teilung": _welt.teilung.duplicate(true), "plots": plots.duplicate(true)}

func _teilung_wiederherstellen(m: Dictionary) -> void:
	var versatz: Dictionary = {}
	_welt.neue_plots.append_array(m["plots"])
	for np in m["plots"]:
		_welt.entfernt.append_array(np.get("aus", []))
	for e in m["teilung"]:
		var o: Dictionary = _find(String(e["id"]))
		if o.is_empty():
			continue
		var v: Vector2i = versatz.get(e["id"], (o.get("kachel0", o["kachel"]) as Vector2i) - (e["k"] as Vector2i))
		versatz[e["id"]] = v
		e["k"] += v
		e["k1"] += v
		_setze_lage(o, e["k1"], int(e["g1"]))
		for t in e["teile"]:
			versatz[t[0]] = v
			t[1] += v
			var teil: Dictionary = _find(String(t[0]))
			if not teil.is_empty():
				_setze_lage(teil, t[1], int(t[2]))
		_welt.teilung.append(e)
	_welt.speichern()

# Huegel kosten weniger, wenn noch Erde vom Planieren da ist
func _plan_preis(tid: String) -> float:
	if tid.begins_with("neu_huegel") or tid == "neu_steine":
		return gelaende.setz_preis(_plan_land_id(tid), int(PLAN_GROESSE[tid]))
	return float(PLAN_PREIS.get(tid, 0))

func _plan_land_id(tid: String) -> String:
	return "huegel" if tid.begins_with("neu_huegel") else tid.substr(4)

func _build_plan_ui() -> void:
	_plan_box = VBoxContainer.new()
	_plan_box.z_index = 45   # offen liegt es ueber allen Menues, siehe _set_plan_mode()
	_plan_box.add_theme_constant_override("separation", 4)
	var toggle := Button.new()
	toggle.text = "✔ Fertig"
	toggle.visible = false   # geoeffnet wird ueber die Einstellungen, der Knopf beendet nur
	toggle.toggle_mode = true
	toggle.focus_mode = Control.FOCUS_NONE
	toggle.toggled.connect(func(an: bool): _set_plan_mode(an, an))
	_plan_toggle = toggle
	_plan_box.add_child(toggle)
	_plan_tools = VBoxContainer.new()
	_plan_tools.visible = false
	_plan_tools.custom_minimum_size = Vector2(190, 0)
	_plan_tools.add_theme_constant_override("separation", 3)
	var hinweis := Label.new()
	hinweis.text = "Verschieben: anklicken und ziehen.\nAbreißen: Gebäude anklicken.\nStraßen: mit der Maus malen.\nRechte Taste bewegt die Karte."
	hinweis.add_theme_font_size_override("font_size", 12)
	hinweis.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	hinweis.add_theme_constant_override("outline_size", 5)
	_plan_tools.add_child(hinweis)
	var gruppe := ButtonGroup.new()
	for spec in PLAN_TOOLS:
		if spec[0] == "":   # Ueberschrift einer Gruppe
			var u := Label.new()
			u.text = spec[1]
			u.add_theme_font_size_override("font_size", 14)
			u.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
			u.add_theme_color_override("font_outline_color", Color(0, 0, 0))
			u.add_theme_constant_override("outline_size", 5)
			_plan_tools.add_child(u)
			continue
		var b := Button.new()
		b.text = spec[1]
		b.toggle_mode = true
		b.button_group = gruppe
		b.focus_mode = Control.FOCUS_NONE
		b.button_pressed = spec[0] == _plan_tool
		var tid: String = spec[0]
		b.pressed.connect(func():
			_plan_tool = tid
			if tid == "planieren":
				_show_toast("Tippe auf einen Hügel oder Steine. Ein Bagger macht den Boden eben.")
			elif _plan_preis(tid) > 0.0:   # beim Waehlen gleich sagen, was es kostet
				_show_toast(("%s: %d € je Stück." if tid.begins_with("neu_") or tid == "signal" else "%s: %d € je Feld.") % [tr(spec[1]), int(_plan_preis(tid))]))
		_plan_buttons[tid] = b
		_plan_tools.add_child(b)
		if tid == PLOT_TOOL:
			_plan_tools.add_child(_plot_eingabe())
	var wuerfel := Button.new()
	wuerfel.text = "🎲 Stadt neu würfeln"
	wuerfel.focus_mode = Control.FOCUS_NONE
	wuerfel.pressed.connect(func():
		_startplots_weg()
		treff.allee_schieben(-1)
		_stadt_wuerfeln(false)
		treff.neu_setzen()
		treff.allee_schieben(1)
		_strassen_zu_gebaeuden()
		_startplots_anlegen()
		_refresh_all()
		_layout()
		_show_toast("Neue Stadt gewürfelt. Gefällt sie dir nicht, würfle nochmal."))
	_plan_tools.add_child(wuerfel)
	var reset := Button.new()
	reset.text = "↩ Karte zurücksetzen"
	reset.focus_mode = Control.FOCUS_NONE
	reset.pressed.connect(func():
		for o in objs.duplicate():
			if String(o["id"]).begins_with("plot_neu_") or _teil_von(o["id"]).begins_with("plot_neu_"):
				_obj_entferne(o)
		_startplots_weg()
		var geteilt: Dictionary = _teilung_merken()
		_welt.zuruecksetzen()
		_gross_merken()
		for o in objs:
			if o.has("kachel0"):
				o["kachel"] = o["kachel0"]
				o["rect"] = _welt.flaeche_rect(o["kachel"], int(o["groesse"]), _tiefe(o))
				_place_bau_img(o)
		_teilung_wiederherstellen(geteilt)
		_grund_ausweichen()
		_strassen_zu_gebaeuden()
		_startplots_anlegen()
		_refresh_all()
		_layout()
		_show_toast("Karte zurückgesetzt."))
	_plan_tools.add_child(reset)
	_plan_scroll = ScrollContainer.new()
	_plan_scroll.visible = false
	_plan_scroll.custom_minimum_size = Vector2(230, 400)
	_plan_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_plan_scroll.add_child(_plan_tools)
	var hg := StyleBoxFlat.new()
	hg.bg_color = Color(0.08, 0.08, 0.1, 0.95)
	hg.set_corner_radius_all(8)
	hg.set_content_margin_all(8)
	_plan_scroll.add_theme_stylebox_override("panel", hg)
	_plan_tools.visible = true
	_plan_box.add_child(_plan_scroll)
	_area.add_child(_plan_box)

# Breite x Tiefe fuer neue Bauplaetze
func _plot_eingabe() -> HBoxContainer:
	var z := HBoxContainer.new()
	for i in 2:
		if i == 1:
			var mal := Label.new()
			mal.text = "x"
			z.add_child(mal)
		var sb := SpinBox.new()
		sb.min_value = 1
		sb.max_value = PLOT_MAX
		sb.value = _plot_breite if i == 0 else _plot_tiefe
		sb.tooltip_text = "Breite in Kacheln" if i == 0 else "Tiefe in Kacheln"
		var ist_breite: bool = i == 0
		sb.value_changed.connect(func(v: float):
			if ist_breite:
				_plot_breite = int(v)
			else:
				_plot_tiefe = int(v)
			sb.get_line_edit().release_focus()
			(_plan_buttons[PLOT_TOOL] as Button).button_pressed = true
			_plan_tool = PLOT_TOOL)
		z.add_child(sb)
	return z

# Einstellungen -> "Stadt planen"
func _stadt_planen() -> void:
	_plan_tool = "bewegen"
	(_plan_buttons["bewegen"] as Button).button_pressed = true
	_set_plan_mode(true, true)
	_show_toast("Stadt planen: Zieh ein Gebäude mit der Maus an seinen neuen Platz. Links wählst du andere Werkzeuge.")

# Gebaeude im Planungsmodus abreissen: gleiche Regeln und Kosten wie im Gebaeude-Fenster
func _plan_abreissen(o: Dictionary) -> void:
	var t: String = String(o["type"])
	if t == "leer":
		if String(o["owner"]) == "player":
			_show_toast("Das Grundstück gehört dir und ist schon leer. Du kannst es verschieben oder bebauen.")
		else:
			_obj_entferne(o)
	elif t == "baustelle" or t == "abriss":
		_show_toast("Hier wird noch gearbeitet. Warte, bis die Baustelle fertig ist.")
	elif _im_umbau(o):
		_show_toast("Hier sind gerade Handwerker. Warte, bis sie fertig sind.")
	elif t == "denkmal" or t == "laden" or t == "greissler" or String(o["id"]) == MAX_HOME or _ist_gedaemmt(o):
		_show_toast("%s gehört fest zur Stadt. Du kannst es aber verschieben." % _schild_name(o))
	elif String(o["owner"]) != "player":
		_show_toast("%s gehört dir nicht. Kauf es zuerst, dann darfst du es abreißen." % _schild_name(o))
	else:
		var oid: String = o["id"]
		var kosten: float = _hauspreis(o) * 0.1
		_confirm_buy("%s wird abgerissen und ist dann weg. Das Grundstück behältst du.%s" % [_schild_name(o), " %d Leute ziehen weg." % _wohnen_hier(o) if _wohnen_hier(o) > 0 else ""], "%s €" % projekte.punkte(kosten), func():
			_current = _find(oid)
			if _current.is_empty():
				return
			_do_demolish()
			var klappt: bool = String(_current["type"]) == "abriss"
			var dauer: String = _tage_text(float(_current.get("bau_left", 1.0)))
			_close()
			_show_toast("Der Abriss läuft und dauert %s." % dauer if klappt else "Dafür reicht dein Geld nicht."), "Wirklich abreißen?", "Ja, abreißen")

# menue = Werkzeugliste zeigen. Das passiert nur ueber die Einstellungen; Karten aus dem
# Aktionsmenue waehlen nur ihr Werkzeug, beendet wird es mit demselben Knopf.
func _set_plan_mode(an: bool, menue: bool = false) -> void:
	_plan_mode = an
	if an:   # beim Planen bleibt kein grosses Fenster offen (2.1.2027)
		if _sel_open:
			_close_sel()
		if projekte != null:
			projekte.zu()
		if _shop_panel != null:
			_toggle_shop()
	_knoepfe_oben()
	_rund_platz.call_deferred()
	if not an:
		_welt.rand_belegt = _tile_belegt
		_welt.setze_randbaeume(_year())   # auf neuen Strassen und Parkplaetzen stehen keine Randbaeume mehr
	_plan_scroll.visible = an and menue
	_plan_box.z_index = 80 if an else 45
	_plan_toggle.set_pressed_no_signal(an)
	_plan_toggle.text = "✔ Fertig"
	_plan_toggle.visible = false   # ersetzt durch das grosse Fenster unten
	aendern.rahmen(an)
	aendern.menue_zu()
	_zeige_fertig_fenster(an)
	aendern.schritt()
	if an:
		_schritte = []
		_stueck_orte = {}
		_schritt_geld = 0.0
		_schritt_getan = false
		_schritt_letzt = _schritt_stand()
		_close()
		_redraw_rings()
		_plan_box.move_to_front()   # Klicks gehen nach der Reihenfolge im Baum, nicht nach z_index
		_close_sel()
	_plan_box.reset_size()
	_plan_painting = false
	if an:
		_close()
	else:
		_info_zu()
		if _plan_tool == "grund":
			antrag.ende()
			_plan_tool = "bewegen"
			(_plan_buttons["bewegen"] as Button).button_pressed = true
		_welt.markiere(Vector2i(-9999, -9999))
		_welt.speichern()
	# Gebaeude-Klickflaechen sperren, solange geplant wird
	for k in _buttons:
		_buttons[k].mouse_filter = Control.MOUSE_FILTER_IGNORE if an else Control.MOUSE_FILTER_STOP

func _schritt_stand() -> Dictionary:
	var pos: Dictionary = {}
	for o in objs:
		pos[o["id"]] = o["kachel"]
	return {"welt": _welt.plan_stand(), "pos": pos, "box": _box_bau.duplicate(true), "orte": auftraege.orte.stand()}

# Hat sich seit dem letzten Mal etwas geaendert? Dann ist das ein Schritt.
func _schritt_merken() -> void:
	var neu: Dictionary = _schritt_stand()
	var alt_pos: Dictionary = _schritt_letzt["pos"]
	var anders: bool = neu["welt"] != _schritt_letzt["welt"] or neu["orte"] != _schritt_letzt["orte"] or neu["pos"].keys().any(func(id): return alt_pos.has(id) and alt_pos[id] != neu["pos"][id])
	if anders and _schritt_getan:
		_schritt_getan = false
		_schritte.append({"stand": _schritt_letzt, "geld": _schritt_geld})
		_schritt_geld = 0.0
		if _schritte.size() > 100:
			_schritte.pop_front()
	_schritt_letzt = neu

# Erst merken, wenn der Finger weg ist: ein Zug mit dem Finger ist ein Schritt
func _schritt_achten(delta: float) -> void:
	if not _plan_mode or _plan_painting or not _plan_grab.is_empty() or not _finger.is_empty() or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return
	_schritt_uhr += delta
	if _schritt_uhr >= 0.25:
		_schritt_uhr = 0.0
		_schritt_merken()

func _schritt_zurueck() -> void:
	_info_zu()
	_schritt_merken()
	if _schritte.is_empty():
		_show_toast("Du bist wieder am Anfang.")
		return
	var s: Dictionary = _schritte.pop_back()
	var stand: Dictionary = s["stand"]
	for o in objs:   # verschobene Gebaeude zurueck an ihren Platz
		if stand["pos"].has(o["id"]) and stand["pos"][o["id"]] != o["kachel"]:
			_obj_verschiebe(o, stand["pos"][o["id"]])
	_welt.plan_setze(stand["welt"])
	_welt._rechne_zufahrten()
	_box_bau = (stand["box"] as Array).duplicate(true)
	auftraege.orte.stelle(stand["orte"])
	if float(s["geld"]) > 0.0 and dash != null:
		dash.player_capital += float(s["geld"])
	_schritt_geld = 0.0
	_schritt_getan = false
	_schritt_letzt = _schritt_stand()
	_fertig_stelle.call_deferred()
	_show_toast("Ein Schritt zurück.")
	if _stueck_orte.has(_schritte.size()):
		_stueck_weiter.callv(_stueck_orte[_schritte.size()])

# Planungsmodus oeffnen und gleich ein Werkzeug waehlen (von den Bauen-Karten aus)
# Grosses Fenster unten in der Mitte, solange Max etwas aufstellt oder plant
var _fertig_fenster: PanelContainer = null
var _fertig_text: Label = null

func _zeige_fertig_fenster(an: bool) -> void:
	if not an:
		if _fertig_fenster != null:
			_fertig_fenster.visible = false
		return
	if _fertig_fenster == null:
		_fertig_fenster = PanelContainer.new()
		_fertig_fenster.z_index = 90
		var pk: StyleBoxFlat = _leisten_kasten(Color(0.14, 0.11, 0.07, 0.98), Color(1.0, 0.8, 0.27), 5)
		pk.set_corner_radius_all(0)
		pk.content_margin_left = 16
		pk.content_margin_right = 12
		pk.content_margin_top = 8
		pk.content_margin_bottom = 8
		pk.shadow_color = Color(0, 0, 0, 0.35)
		pk.shadow_size = 8
		pk.shadow_offset = Vector2(0, 3)
		_fertig_fenster.add_theme_stylebox_override("panel", pk)
		var reihe := HBoxContainer.new()
		reihe.add_theme_constant_override("separation", 14)   # lang und luftig (Wunsch des Nutzers)
		_fertig_fenster.add_child(reihe)
		_fertig_text = Label.new()
		_fertig_text.custom_minimum_size = Vector2(190, 0)
		_fertig_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_fertig_text.clip_text = true
		_fertig_text.add_theme_font_size_override("font_size", 22)
		_fertig_text.add_theme_constant_override("outline_size", 3)
		_fertig_text.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.5))
		_fertig_text.add_theme_color_override("font_color", Color(1.0, 0.97, 0.86))
		_fertig_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		reihe.add_child(_fertig_text)
		var knopf := Button.new()
		knopf.text = "✔ Fertig"
		knopf.focus_mode = Control.FOCUS_NONE
		knopf.custom_minimum_size = Vector2(170, 60)
		knopf.add_theme_font_size_override("font_size", 21)
		knopf.add_theme_stylebox_override("normal", _leisten_kasten(Color(0.2, 0.55, 0.28), Color(0.93, 0.87, 0.70), 2))
		knopf.add_theme_stylebox_override("hover", _leisten_kasten(Color(0.27, 0.66, 0.35), Color(0.93, 0.87, 0.70), 2))
		knopf.add_theme_stylebox_override("pressed", _leisten_kasten(Color(0.14, 0.4, 0.2), Color(0.93, 0.87, 0.70), 2))
		knopf.pressed.connect(func(): _set_plan_mode(false))
		var weg := Button.new()
		weg.text = "↩ Zurück"
		weg.focus_mode = Control.FOCUS_NONE
		weg.custom_minimum_size = Vector2(170, 60)
		weg.add_theme_font_size_override("font_size", 21)
		weg.add_theme_stylebox_override("normal", _leisten_kasten(Color(0.55, 0.25, 0.2), Color(0.93, 0.87, 0.70), 2))
		weg.add_theme_stylebox_override("hover", _leisten_kasten(Color(0.68, 0.32, 0.26), Color(0.93, 0.87, 0.70), 2))
		weg.pressed.connect(_schritt_zurueck)
		reihe.add_child(weg)
		reihe.add_child(knopf)
		_area.add_child(_fertig_fenster)
	_fertig_fenster.visible = true
	_fertig_fenster.move_to_front()
	_fertig_stelle()
	_fertig_stelle.call_deferred()

func _fertig_stelle() -> void:
	if _fertig_fenster == null or not _fertig_fenster.visible:
		return
	var grund: bool = _plan_tool == "grund"
	(_fertig_text.get_parent().get_child(1) as Button).visible = not grund
	(_fertig_text.get_parent().get_child(2) as Button).text = "✖ Abbrechen" if grund else "✔ Fertig"
	if grund:
		_fertig_text.text = "🗺️ Tippe die Stelle an."
	elif _plan_tool.begins_with("box_"):
		var bpid: String = _plan_tool.substr(4)
		_fertig_text.text = "%s aufstellen (%d von %d)\nKlick auf eine freie Stelle." % [_aufsteller_name(bpid), _aufsteller_anzahl(bpid), MAX_AUFSTELLER]
	else:
		_fertig_text.text = aendern.band_text()
	var vp: Vector2 = get_viewport().get_visible_rect().size
	# ganz oben ueber die volle Breite (Wunsch des Nutzers 2.1.2027: sofort sehen, was man gerade tut)
	_fertig_fenster.custom_minimum_size = Vector2(vp.x, 0)
	_fertig_fenster.reset_size()
	_fertig_fenster.position = Vector2.ZERO
	_plan_box.position = Vector2(16, _fertig_fenster.size.y + 8.0)

# ---- Aufsteller: fertige Werkstatt-Erfindungen, die Max in der Stadt aufstellt und vermietet ----
const MAX_AUFSTELLER := 10          # so viele je Sorte
const AUFSTELLER_MIETE := 0.4       # Miete im Monat = 40 % vom Stueckpreis
const AUFSTELLER_PREIS := 3.0       # Aufstellen kostet 3 Stueckpreise
const AUFSTELLER_EMOJI := {"kompostbox": "🍂", "windpumpe": "💨", "recyclingpapier": "♻️", "algenduenger": "🌿"}

# Container, die man ohne Erfindung aufstellen kann: [Name, Bild, Preis, spart t CO2 im Jahr, Recycling-Punkte]
# Was getrennt gesammelt wird, landet nicht im Restmuell (Spielwert: 1 Punkt = gut 2 kg je Einwohner)
const CONTAINER := {
	"altglas": ["Altglas-Container", "🍾", 300.0, 0.3, 0.5],
	"altpapier": ["Altpapier-Container", "📰", 250.0, 0.2, 0.5],
}

# Boxen und Container duerfen ueberall stehen, nur nicht auf Grundstuecken, Wegen, Wasser oder
# uebereinander. Rueckgabe: "" = frei, sonst der Grund
const CONTAINER_ABSTAND := 5   # in jedem Feld von 5x5 Kacheln steht hoechstens ein Container der gleichen Sorte

# Steht schon ein Container der gleichen Sorte im selben 5x5-Feld? Andere Sorten duerfen direkt daneben.
# (der gerade verschobene zaehlt nicht)
func _container_nah(k: Vector2i, sorte: String) -> bool:
	for i in _welt.land.size():
		if str(_welt.land[i][0]) != "box_" + sorte:
			continue
		if _plan_grab.get("art", "") == "land" and int(_plan_grab.get("i", -2)) == i:
			continue
		var d: Vector2i = (_welt.land[i][1] as Vector2i) - k
		if maxi(absi(d.x), absi(d.y)) < CONTAINER_ABSTAND:
			return true
	return false

func _box_hindernis(k: Vector2i, art: String = "") -> String:
	if CONTAINER.has(art.trim_prefix("box_")) and _container_nah(k, art.trim_prefix("box_")):
		return "%s steht schon in der Nähe. Von jeder Sorte geht nur einer je %dx%d Kacheln, eine andere Sorte darf daneben." % [_aufsteller_name(art.trim_prefix("box_")), CONTAINER_ABSTAND, CONTAINER_ABSTAND]
	if not _obj_bei(k).is_empty():
		return "Auf Grundstücken geht das nicht. Nimm eine freie Stelle daneben."
	if not _welt.kachel_gueltig(k):
		return "Das ist außerhalb der Stadt."
	if _welt.strassen.has(k) or _welt.wege.has(k) or _welt.zufahrten.has(k):
		return "Mitten auf dem Weg geht das nicht. Nimm eine Stelle daneben."
	if _welt.boden.get(k, "gras") == "wasser":
		return "Im Wasser geht das nicht."
	var li: int = _welt.land_index_bei(k)
	if li >= 0 and not (_plan_grab.get("art", "") == "land" and int(_plan_grab.get("i", -2)) == li):
		return "Hier steht schon etwas."
	return ""

func _aufsteller_name(pid: String) -> String:
	if CONTAINER.has(pid):
		return String(CONTAINER[pid][0])
	return String(PRODUCTS[pid][0])

func _aufsteller_preis(pid: String) -> float:
	if CONTAINER.has(pid):
		return float(CONTAINER[pid][2])
	return float(PRODUCTS[pid][1]) * AUFSTELLER_PREIS

func _aufsteller_miete(pid: String) -> float:
	return float(PRODUCTS[pid][1]) * AUFSTELLER_MIETE * gewinn_faktor() if _aktiv(pid) else 0.0

var _box_bau: Array = []   # [[pid, Tage bis fertig], ...]: Kisten, die noch aufgebaut werden

func _aufsteller_fertig(pid: String) -> int:
	var w := 0
	for b in _box_bau:
		if b[0] == pid:
			w += 1
	return maxi(0, _aufsteller_anzahl(pid) - w)

func _aufsteller_anzahl(pid: String) -> int:
	var n := 0
	for l in _welt.land:
		if str(l[0]) == "box_" + pid:
			n += 1
	return n

func _aufsteller_miete_summe() -> float:
	var sum := 0.0
	for pid in WERKSTATT_OK:
		sum += _aufsteller_fertig(pid) * _aufsteller_miete(pid)
	return sum

# Erfunden (oder schon in der Werkstatt gefertigt): dann darf Max es aufstellen
func _aufsteller_frei(pid: String) -> bool:
	return pid in researched or werkstatt.has(pid)

# Container gehen erst, wenn Max' Recyclinghof fertig ist (Wunsch des Nutzers 22.12.2026):
# sonst landet das Glas und Papier doch im Muell
func _recyclinghof_fertig() -> bool:
	for o in objs:
		if o["owner"] == "player" and (o["type"] == "recycling" or o["type"] == "minirecycling") and float(o.get("bau_left", 0.0)) <= 0.0:
			return true
	return false

# K.I. sagt, dass jetzt Container gehen, solange noch keiner steht (Wunsch des Nutzers 28.12.2026)
func _ki_container() -> bool:
	if _ki == null or _ohne_umweg() or _ki_gesagt.has("container_tipp") or CONTAINER.keys().any(func(c): return _aufsteller_anzahl(c) > 0):
		return false
	_ki_gesagt["container_tipp"] = true
	_ki.wichtig("♻️ Max, deine Recycling-Station steht! Stell jetzt Container in der Stadt auf: Altglas (%d €) und Altpapier (%d €), einmalig je Stück. Was dort landet, ist kein Restmüll mehr. Am besten dort, wo viele Leute wohnen." % [int(_aufsteller_preis("altglas")), int(_aufsteller_preis("altpapier"))], "🍾 Container aufstellen", _aufsteller_starten.bind("altglas"))
	_ki.nur_solange(func(): return not CONTAINER.keys().any(func(c): return _aufsteller_anzahl(c) > 0))
	_ki_oeffnen = true
	return true

func _container_sperre() -> String:
	if _recyclinghof_fertig():
		return ""
	var hof: Dictionary = _owned_of_type("recycling")
	if hof.is_empty():
		hof = _owned_of_type("minirecycling")
	if not hof.is_empty():
		return "Die Recycling-Station wird noch gebaut. Sobald sie fertig ist, kannst du Container aufstellen."
	if ideen.frei("minirecycling"):
		return "Erst die Mini-Recycling-Station bauen (%d € einmalig). Ohne sie holt niemand Glas und Papier ab, und alles landet doch im Restmüll." % int(_bau_preis("minirecycling"))
	return "Erst in deiner Bude nachdenken: Dort fällt dir eine kleine Recycling-Station ein. Ohne Sammelstelle holt niemand Glas und Papier ab."

# Klick auf einen gesperrten Container: zum Recyclinghof fuehren
func _container_hilfe() -> void:
	_show_toast(_container_sperre())
	var hof: Dictionary = _owned_of_type("recycling")
	if hof.is_empty():
		hof = _owned_of_type("minirecycling")
	if not hof.is_empty():
		_katalog_zu()
		_ansehen(hof["id"])
		return
	if not ideen.frei("minirecycling"):
		_katalog_zu()
		_ansehen(MAX_HOME)   # erst in der Bude nachdenken
		return
	_katalog_auf("bauen", String(NEW_BUILDINGS["minirecycling"][0]))   # gleich die Baukarte zeigen

func _aufsteller_starten(pid: String) -> void:
	if CONTAINER.has(pid) and not _recyclinghof_fertig():
		_container_hilfe()
		return
	_plan_oeffne("box_" + pid)
	_show_toast("%s: Klick auf eine freie Stelle, überall außer auf Grundstücken. Wenn du fertig bist, drück oben „Fertig“." % _aufsteller_name(pid))

func _natur_co2() -> float:
	var sum := 0.0
	for l in _welt.land:
		sum += float(NATUR_CO2.get(str(l[0]), 0.0))
	for cid in CONTAINER:
		sum += _aufsteller_fertig(cid) * float(CONTAINER[cid][3])
	return sum + bahnstrom.co2_spart()

# Wasserfelder von Ufer zu Ufer quer durch k, beide Ufer frei; die kuerzeste Richtung ([] = geht nicht)
func _bruecke_reihe(k: Vector2i) -> Array:
	var beste: Array = []
	if not _welt.kachel_gueltig(k) or _welt.boden.get(k, "gras") != "wasser" or _welt.strassen.has(k):
		return beste
	for d in [Vector2i(1, 0), Vector2i(0, 1)]:
		var reihe: Array = [k]
		var gut := true
		for richtung in [d, -d]:
			var t: Vector2i = k + richtung
			while _welt.kachel_gueltig(t) and _welt.boden.get(t, "gras") == "wasser" and reihe.size() <= 6:
				reihe.append(t)
				t += richtung
			if not _welt.kachel_gueltig(t) or _welt.boden.get(t, "gras") == "wasser" or (_tile_belegt(t) and not _eigener_freier_grund(t)):
				gut = false
		if reihe.any(func(t): return _tile_belegt(t)):   # nicht ueber einen Bauplatz fuer Wasserkraft oder ein Kraftwerk
			gut = false
		if gut and (beste.is_empty() or reihe.size() < beste.size()):
			beste = reihe
	return beste

# Eine ganze moderne Bruecke mit einem Antippen (ab 1990, Wunsch des Nutzers: Max hat lange Wege)
const BRUECKE_AB := 1990
func _bruecke_bauen(k: Vector2i) -> void:
	_plan_painting = false
	if _year() < BRUECKE_AB:
		_show_toast("Neue Brücken gibt es erst ab dem Jahr %d." % BRUECKE_AB)
		return
	var reihe: Array = _bruecke_reihe(k)
	if reihe.is_empty():
		_show_toast("Hier ist ein Bauplatz im Fluss. Tippe daneben auf freies Wasser." if _tile_belegt(k) else "Hier geht es nicht. Tippe auf den Fluss, wo beide Ufer frei sind.")
		return
	var preis: float = BRUECKE_PREIS * reihe.size()
	if not _money_ok(preis):
		_geld_fehlt(preis)
		return
	_confirm_buy("Eine moderne Brücke über den Fluss, mit Radweg. Kürzere Wege sparen Sprit und CO2.", "%d € einmalig" % int(preis), func():
		if not _pay(preis):
			return
		if _plan_mode:
			_schritt_geld += preis
		_bruecke_setzen(reihe)
		_show_toast("Die Brücke steht! Endet an einem Ufer die Straße, zieh sie bis zum nächsten Weg."), "🛤 Brücke bauen", "Ja, bauen")

# Die Brücke steht (bezahlt ist schon): Felder und die Strasse an beiden Ufern
func _bruecke_setzen(reihe: Array) -> void:
	var d: Vector2i = Vector2i(1, 0) if reihe.size() < 2 or (reihe[0] as Vector2i).y == (reihe[1] as Vector2i).y else Vector2i(0, 1)
	var lo: Vector2i = reihe[0]
	var hi: Vector2i = reihe[0]
	for t in reihe:
		_welt.male(t, "bruecke")
		lo = Vector2i(mini(lo.x, t.x), mini(lo.y, t.y))
		hi = Vector2i(maxi(hi.x, t.x), maxi(hi.y, t.y))
	for u in [[lo - d, -d], [hi + d, d]]:   # auf beiden Seiten bis zur naechsten Strasse, sonst nur die Rampe
		var felder: Array = []
		var t: Vector2i = u[0]
		while felder.size() < 5 and not _welt.strassen.has(t) and _welt.kachel_gueltig(t) and not _tile_belegt(t) and _welt.boden.get(t, "gras") != "wasser" and not _welt.schienen.has(t):
			felder.append(t)
			t += u[1]
		if not _welt.strassen.has(t):
			felder = felder.slice(0, 2)
		for f in felder:
			var li: int = _welt.land_index_bei(f)
			if li >= 0 and str(_welt.land[li][0]).begins_with("baum"):
				_welt.land.remove_at(li)
			_welt.strassen[f] = true
			_welt.wege.erase(f)
	_welt.baue_landschaft()
	_welt.queue_redraw()
	_welt.speichern()
	_welt._rechne_zufahrten()

# Ueber- oder Unterfuehrung statt Bahnuebergang (Wunsch des Nutzers 1.1.2027). Noch einmal antippen nimmt sie weg
# Auch im Fenster vom Bahnuebergang und ueber die Suche, nicht nur in „Stadt planen“ (Wunsch des Nutzers 1.1.2027)
func _kreuz_da(k: Vector2i) -> String:
	for a in _welt.kreuzung:
		var e: Array = _welt.kreuzung[a]
		for i in int(e[2]):
			var f: Vector2i = a + (e[1] as Vector2i) * i
			if absi(f.x - k.x) + absi(f.y - k.y) <= 1:
				return String(e[0])
	return ""

func _kreuz_knoepfe(k: Vector2i, knoepfe: Array) -> bool:
	var da: String = _kreuz_da(k)
	if da != "":
		knoepfe.append(["🗑️ Unterführung entfernen" if da == "unter" else "🗑️ Überführung entfernen", func(): _info_zu(); _kreuz_tippen(k)])
		return true
	if _welt.verkehr == null or _welt.kreuz_stelle(k, _welt.verkehr._uebergaenge()).is_empty():
		return false
	for art in [["ueberfuehrung", "🛤️ Überführung bauen (%s €)"], ["unterfuehrung", "🕳️ Unterführung bauen (%s €)"]]:
		knoepfe.append([tr(art[1]) % projekte.punkte(KREUZ_PREIS[art[0]]), func(): _info_zu(); _kreuz_tippen(k, art[0])])
	return true

# Suche: zum naechsten passenden Bahnuebergang schwenken und sein Fenster oeffnen
func _kreuz_zeigen() -> void:
	if _year() < BRUECKE_AB:
		_show_toast("Über- und Unterführungen gibt es erst ab dem Jahr %d." % BRUECKE_AB)
		return
	var ueber: Dictionary = _welt.verkehr._uebergaenge()
	var orte: Array = ueber.keys().filter(func(k): return _kreuz_da(k) == "" and not _welt.kreuz_stelle(k, ueber).is_empty())
	if orte.is_empty():
		_show_toast("Gerade passt kein Bahnübergang. Vor und nach dem Gleis muss die Straße mindestens ein Feld gerade sein.")
		return
	var mitte := Vector2(_welt.kachel_bei((get_viewport().get_visible_rect().size / 2.0 - _offset) / _scale))
	orte.sort_custom(func(a, b): return Vector2(a).distance_to(mitte) < Vector2(b).distance_to(mitte))
	_center_on(_welt.iso(Vector2(orte[0]) + Vector2(0.5, 0.5)))
	_objekt_info(orte[0], Vector2(24, get_viewport().get_visible_rect().size.y / 3.0))

func _kreuz_tippen(k: Vector2i, art: String = _plan_tool) -> void:
	if _year() < BRUECKE_AB:
		_show_toast("Über- und Unterführungen gibt es erst ab dem Jahr %d." % BRUECKE_AB)
		return
	for a in _welt.kreuzung.keys():
		var e: Array = _welt.kreuzung[a]
		for i in int(e[2]):
			var f: Vector2i = a + (e[1] as Vector2i) * i
			if absi(f.x - k.x) + absi(f.y - k.y) <= 1:
				_welt.kreuzung.erase(a)
				_kreuz_fertig()
				_show_toast("Entfernt. Hier ist wieder ein Bahnübergang.")
				return
	var stelle: Array = _welt.kreuz_stelle(k, _welt.verkehr._uebergaenge())
	if stelle.is_empty():
		_show_toast("Tippe auf einen Bahnübergang. Vor und nach dem Gleis muss die Straße mindestens ein Feld gerade sein.")
		return
	var preis: float = KREUZ_PREIS[art]
	if not _money_ok(preis):
		_geld_fehlt(preis)
		return
	_welt.kreuzung[stelle[0]] = ["unter" if art.begins_with("unter") else "ueber", stelle[1], stelle[2]]
	_plan_bezahlen(preis)
	_kreuz_fertig()
	_show_toast("Gebaut für %s €. Autos warten hier nie mehr an der Schranke: Das spart Sprit und CO2." % projekte.punkte(preis))

func _kreuz_fertig() -> void:
	_welt.kreuz_auffrischen()
	_welt.verkehr._schranken_setzen()
	_welt.speichern()

# ---- Moderne Bruecken verschieben oder entfernen (Wunsch des Nutzers 26.12.2026) ----
const KEINE_BRUECKE := Vector2i(-9999, -9999)

func _ist_bruecke(t: Vector2i) -> bool:
	var v = _welt.strassen.get(t, false)
	return typeof(v) == TYPE_STRING and String(v) == "bruecke"

# Die Bruecke liegt ueber dem Wasser: Wer auf die Fahrbahn tippt, trifft oft die Kachel dahinter
func _bruecke_bei(k: Vector2i) -> Vector2i:
	for d in [Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0), Vector2i(0, 1)]:
		if _ist_bruecke(k + d):
			return k + d
	return KEINE_BRUECKE

func _bruecke_felder(k: Vector2i) -> Array:
	var d: Vector2i = Vector2i(1, 0) if _ist_bruecke(k + Vector2i(1, 0)) or _ist_bruecke(k - Vector2i(1, 0)) else Vector2i(0, 1)
	var a: Vector2i = k
	while _ist_bruecke(a - d):
		a -= d
	var l: Array = []
	while _ist_bruecke(a):
		l.append(a)
		a += d
	return l

# Wo die Bruecke nach dem Ziehen um "weg" Kacheln stuende (nur quer zur Fahrbahn); leer = dort geht es nicht
func _bruecke_ziel(felder: Array, weg: Vector2i) -> Array:
	var quer: Vector2i = Vector2i(0, weg.y) if felder.size() < 2 or (felder[0] as Vector2i).y == (felder[1] as Vector2i).y else Vector2i(weg.x, 0)
	if quer == Vector2i.ZERO:
		return felder
	for t in felder:
		_welt.strassen.erase(t)
	var ziel: Array = _bruecke_reihe((felder[0] as Vector2i) + quer)
	for t in felder:
		_welt.strassen[t] = "bruecke"
	return ziel

func _bruecke_weg(felder: Array) -> void:
	for t in felder:
		_welt.male(t, "strasse_weg")
	_welt.speichern()
	_welt._rechne_zufahrten()

func _plan_oeffne(tid: String) -> void:
	_plan_tool = tid
	_set_plan_mode(true)
	_fertig_stelle()
	if _plan_buttons.has(tid):
		(_plan_buttons[tid] as Button).button_pressed = true
	if not tid in ["bewegen", "weg", "hand", "aendern_gleis", "aendern_strasse"]:
		_show_toast("Male oder setze es auf die Karte. Wenn du fertig bist, drück oben „Fertig“.")

# ---- Doppelklick auf Container, Baum, Straße ...: zeigt, was es ist, und erlaubt Verschieben und Entfernen ----
var _info_box: PanelContainer = null

const LAND_NAMEN := {
	"baum_laub": ["Laubbaum", "🌳", "Bäume binden CO2 und machen Schatten."],
	"baum_nadel": ["Tanne", "🌲", "Bäume binden CO2 und filtern Staub aus der Luft."],
	"wald": ["Wald", "🌲", "Ein Wald bindet viel CO2 und ist Heimat für Tiere."],
	"felsen": ["Felsen", "🪨", "Ein Felsen. Er steht nur zur Zierde da."],
	"huegel": ["Hügel", "⛰️", "Hügel machen die Landschaft schön, das freut die Leute. An einem Weinhang scheint die Sonne steiler auf die Reben und kalte Luft fließt ab."],
	"steine": ["Steine", "🪨", "Zwischen Steinen finden Eidechsen und Käfer Unterschlupf."],
	"bank": ["Bank", "🪑", "Hier können sich Leute ausruhen. Das macht die Stadt schöner."],
	"liege": ["Liege", "🛋️", "Eine Liege zum Sonnen und Ausruhen im Grünen."],
	"gartentisch": ["Gartentisch mit Sessel", "⛱️", "Ein Platz zum Sitzen im Freien, mit Sonnenschirm."],
	"teich": ["Teich", "💧", "Ein Teich bindet etwas CO2 und gibt Tieren Wasser."],
	"brunnen": ["Brunnenplatz", "⛲", "Ein Brunnen kühlt die Luft im Sommer."],
}

# Container oder Box unter dem Zeiger; steht ein Gebaeude davor, gilt das Gebaeude (-1 = keine)
func _box_unter_maus(auch_baeume: bool = false) -> int:
	var i: int = _welt.box_unter(_zeiger_pos(), _plan_tile_at_mouse(), auch_baeume)
	if i < 0:
		return -1
	var o: Dictionary = _obj_unter_maus()
	if not o.is_empty() and o["type"] != "leer" and _knopf_trifft(o, _buttons[o["id"]], _zeiger_pos()):   # leere Plaetze liegen flach
		var a: Vector2i = o["kachel"]
		var b: Vector2i = _welt.land[i][1]
		if b.x < a.x + int(o["groesse"]) and b.y < a.y + _tiefe(o):   # die Box steht dahinter
			return -1
	return i

func _objekt_info(k: Vector2i, pos: Vector2, box: int = -1) -> void:
	if _welt.autobahn.ist_block(k):   # die Autobahn hat ihr eigenes Baumenue
		_autobahn_menue(k, pos)
		return
	if box >= 0:
		k = _welt.land[box][1]
	var bhf: Dictionary = _find(bahnstrom.ID)
	if not bhf.is_empty() and Rect2i(Vector2i(bhf["kachel"]) - Vector2i(2, 2), Vector2i(int(bhf["groesse"]) + 4, int(bhf["groesse"]) + 4)).has_point(k):
		_open(bahnstrom.ID)   # Bahnhof und Gleis davor: das Bahnhofs-Fenster mit der Oberleitung
		return
	if box < 0 and _obj_bei(k).is_empty() and not _welt.strassen.has(k) and not _welt.wege.has(k):
		k = _prellbock_nah(k)
	if _popup.visible:   # nie zwei Fenster uebereinander
		_close()
	var drauf: Dictionary = _obj_bei(k)   # ein freier Grund (z. B. am Schienenkreis) mit Gleis, Strasse oder Weg darauf hindert das Stueck-Fenster nicht
	var verkehr_hier: bool = _welt.schienen.has(k) or _welt.strassen.has(k) or _welt.wege.has(k) or _welt.radwege.has(k)
	var grosses: bool = box < 0 and _grosses_gleis(k)
	if not _welt.kachel_gueltig(k) and not _welt.strassen.has(k) and not grosses or (not drauf.is_empty() and not (verkehr_hier and drauf["type"] == "leer")):
		return   # Gebaeude haben ihr eigenes Fenster
	var ort: String = auftraege.orte.unter(k) if box < 0 else ""
	if ort != "":   # fertiger Ort aus einem Spiel
		_info_zeigen("%s %s" % [auftraege.orte.zeichen(ort), tr(auftraege.orte.name_von(ort))], "Das hast du selbst gemacht.", [["✋ Verschieben", func(): _info_zu(); _plan_oeffne("bewegen"); _show_toast("Zieh es an die neue Stelle. Wenn du fertig bist, drück „Fertig“.")],
			["🗑️ Entfernen", func():
				_info_zu()
				_confirm_buy("Der Ort verschwindet von der Karte. Deine AI-Coins behältst du.", "", func(): auftraege.orte.entferne(ort), "Wirklich entfernen?", "Ja, entfernen")]], pos)
		return
	var titel: String = ""
	var text: String = ""
	var knoepfe: Array = []   # [Text, Callable]
	var i: int = box if box >= 0 else _welt.land_index_bei(k)
	if i < 0 and not grosses and not _welt.strassen.has(k) and not _welt.wege.has(k) and not _welt.radwege.has(k):
		i = _welt.land_index_nah(k)   # Baeume sind hoch: auch ein Klick auf die Krone trifft
	var br: Vector2i = _bruecke_bei(k) if box < 0 else KEINE_BRUECKE
	if br != KEINE_BRUECKE:
		i = -1
		var felder: Array = _bruecke_felder(br)
		titel = "🛤 Brücke"
		text = "Die Brücke spart lange Wege, das spart Sprit und CO2."
		knoepfe.append(["✋ Verschieben", func(): _info_zu(); _plan_oeffne("bewegen"); _show_toast("Zieh die Brücke flussauf oder flussab. Wenn du fertig bist, drück „Fertig“.")])
		knoepfe.append(["🗑️ Brücke entfernen", func():
			_info_zu()
			_confirm_buy("Die Brücke wird entfernt. Das Geld dafür ist weg.", "", func(): _bruecke_weg(felder), "Wirklich entfernen?", "Ja, entfernen")])
	elif i >= 0:
		var lid: String = str(_welt.land[i][0])
		var pid: String = lid.trim_prefix("box_")
		if lid.begins_with("box_"):
			titel = "%s %s" % ["🍾" if not CONTAINER.has(pid) else String(CONTAINER[pid][1]), _aufsteller_name(pid)]
			text = ("Spart %s t CO2 im Jahr und Restmüll." % str(CONTAINER[pid][3]).replace(".", ",")) if CONTAINER.has(pid) else "Bringt jeden Monat Miete."
		elif LAND_NAMEN.has(lid):
			var d: Array = LAND_NAMEN[lid]
			titel = "%s %s" % [d[1], d[0]]
			text = String(d[2])
		else:
			titel = lid.capitalize()
		if _welt.land_fest(i):
			text = "Das gehört fest zur Landschaft und bleibt."
		elif lid in gelaende.IDS and gelaende.laeuft_bei(_welt.land[i][1]):
			text = "🚜 Hier arbeitet gerade der Bagger."
		elif lid in gelaende.IDS:
			var hk: Vector2i = _welt.land[i][1]
			var hg: int = int(_welt.land[i][2])
			knoepfe.append(["🚜 " + tr("Planieren") + " (%s €)" % projekte.punkte(gelaende.kosten(_welt.land[i])), func(): _info_zu(); gelaende.frage(hk, hg)])
			knoepfe.append(["✋ Verschieben", func(): _info_zu(); _plan_oeffne("bewegen"); _show_toast("Zieh es an die neue Stelle. Der Bagger dafür kostet %d €." % int(gelaende.schieb_preis(lid, hg)))])
		else:
			knoepfe.append(["✋ Verschieben", func(): _info_zu(); _plan_oeffne("bewegen"); _show_toast("Zieh es mit der Maus an die neue Stelle. Wenn du fertig bist, drück „Fertig“.")])
			knoepfe.append(["🗑️ Entfernen", func():
				_info_zu()
				var j: int = _welt.land_index_bei(k)
				if j < 0:
					return
				if lid.begins_with("box_"):
					_confirm_buy("%s wird entfernt. Das Geld dafür ist weg." % titel, "", func():
						var j2: int = _welt.land_index_bei(k)
						if j2 >= 0:
							_welt.land_loesche(j2), "Wirklich entfernen?", "Ja, entfernen")
				else:
					_welt.land_loesche(j)])
	elif _hauptgleis(k):   # grosses Gleis mit dem Zug: hier geht nur eine Weiche (Wunsch des Nutzers 22.12.2026)
		titel = "🛤️ Großes Gleis"
		text = "Hier fährt der Zug durch die Stadt. Mit einer Weiche zweigst du dein eigenes Gleis ab."
		knoepfe.append(["🔁 Weiche einbauen", func(): _stueck_fenster(k, "gleis", Vector2i.ZERO, pos)])
		_weiche_weg_knopf(k, knoepfe)
		_signal_knoepfe(k, knoepfe)
		_zug_knopf(knoepfe)
		_zweites_gleis_knopf(k, knoepfe)
		_mehr_zuege_knoepfe(knoepfe)
		text += _zug_satz()
	elif grosses:   # zweites Gleis und der Kreis draussen: dort zweigt nichts ab (Meldung des Nutzers 1.1.2027)
		titel = "🛤️ Großes Gleis"
		text = "Hier fahren die großen Züge im Kreis um die Stadt. Eine Weiche für dein Gleis geht nur auf der Strecke am Bahnhof." + _zug_satz()
		_signal_knoepfe(k, knoepfe)
		_zug_knopf(knoepfe)
		_zweites_gleis_knopf(k, knoepfe)
		_mehr_zuege_knoepfe(knoepfe)
	elif _welt.schienen.has(k):
		titel = "🛤️ Gleis"
		text = "Züge bringen viele Menschen und Waren mit wenig CO2 ans Ziel." + _zug_satz()
		_weiche_weg_knopf(k, knoepfe)
		knoepfe.append(["🔁 Weiche einbauen" if _gleis_durch(k).size() == 2 else "➕ Stück anbauen", func(): _stueck_fenster(k, "gleis", Vector2i.ZERO, pos)])
		_prellbock_knopf(k, knoepfe)
		_signal_knoepfe(k, knoepfe)
		_zug_knopf(knoepfe)
		knoepfe.append(["🗑️ Gleis hier entfernen", func(): _stueck_weg(k, "gleis_weg", "gleis", pos)])
	elif _welt.ist_parkplatz(k):
		titel = "🅿️ Parkplatz"
		text = "Stellplätze für Autos. Hier versickert kaum Regen, darum bau ihn nur so groß wie nötig."
		if _welt.sandpark.has(k):
			text = "Auf Sand versickert der Regen und füllt das Grundwasser auf. Das ist besser für die Natur als Asphalt."
		regeln.knoepfe(k, knoepfe, pos)
		knoepfe.append(["🗑️ Parkplatz hier entfernen", func(): _stueck_weg(k, "strasse_weg", "strasse", pos)])
	elif _welt.strassen.has(k):
		titel = "🛣️ Straße"
		text = "Fahrzeuge und Leute nutzen sie, um zu den Häusern zu kommen."
		if _welt.radweg_hier(k):
			text += " Mit Gehsteig und Radweg: Wer radelt oder zu Fuß geht, macht kein CO2."
		if not _welt._ist_autobahn(k) and _welt.boden.get(k, "gras") != "wasser":
			knoepfe.append(["➕ Stück anbauen", func(): _stueck_fenster(k, "strasse", Vector2i.ZERO, pos)])
		if _welt.ist_land(k):
			titel = "🛣️ Landstraße"
		if _welt.boden.get(k, "gras") != "wasser":
			regeln.knoepfe(k, knoepfe, pos)
		if _welt.sperren.has(k):
			text = "Gesperrt: Autos drehen hier um, Leute und Räder kommen vorbei."
			knoepfe.append(["🚧 Sperre wegnehmen", func(): _info_zu(); _sperre_tippen(k)])
		elif _sperre_geht(k):
			knoepfe.append(["🚧 Für Autos sperren", func(): _info_zu(); _sperre_tippen(k)])
		knoepfe.append(["🗑️ Straße hier entfernen", func(): _stueck_weg(k, "strasse_weg", "strasse", pos)])
	elif _welt.boden.get(k, "gras") == "wasser" and _year() < BRUECKE_AB:   # sagen, ab wann es geht (Wunsch des Nutzers)
		titel = "🌊 Der Fluss"
		text = "Eigene Brücken kannst du ab 1990 bauen. Bis dahin führt nur die alte Steinbrücke über den Fluss."
	elif _welt.boden.get(k, "gras") == "wasser":
		titel = "🌊 Der Fluss"
		text = "Hier kannst du eine moderne Brücke bauen."
		knoepfe.append(["🛤 Brücke hier bauen", func(): _info_zu(); _bruecke_bauen(k)])
	elif _welt.radwege.has(k):
		titel = "🚲 Radweg"
		text = "Wer Rad fährt, macht kein CO2 und keinen Feinstaub. Neben einer Straße wird daraus Radweg und Gehsteig."
		knoepfe.append(["➕ Stück anbauen", func(): _stueck_fenster(k, "radweg", Vector2i.ZERO, pos)])
		regeln.knoepfe(k, knoepfe, pos)
		knoepfe.append(["🗑️ Radweg hier entfernen", func(): _stueck_weg(k, "radweg_weg", "radweg", pos)])
	elif _welt.wege.has(k):
		titel = "🥾 Kleiner Weg"
		text = "Ein Fußweg zu den Häusern."
		knoepfe.append(["➕ Stück anbauen", func(): _stueck_fenster(k, "pfad", Vector2i.ZERO, pos)])
		regeln.knoepfe(k, knoepfe, pos)
		knoepfe.append(["🗑️ Weg hier entfernen", func(): _stueck_weg(k, "pfad_weg", "pfad", pos)])
	elif _welt.bach.has(k):
		titel = "🌊 Bach"
		text = "Ein Bach mit flachem Ufer ist Heimat für Frösche, Libellen und kleine Fische. Bei Hitze kühlt er die Luft."
		knoepfe.append(["➕ Bach weitermalen", func(): _info_zu(); _plan_oeffne("bach")])
		knoepfe.append(["🗑️ Bach hier entfernen", func(): _stueck_weg(k, "bach_weg", "bach", pos)])
	elif drauf.is_empty() and _welt.boden.get(k, "gras") in ["gras", "feld"]:   # freie Wiese: diese Stelle beim Buergermeister beantragen
		titel = "🌾 Freie Wiese"
		text = "Hier gehört der Grund der Stadt. Im Rathaus kannst du ihn beantragen."
		knoepfe.append(["🏛️ Beim Bürgermeister beantragen", func(): _info_zu(); antrag.hin("", k)])
	else:
		return
	if box < 0 and _year() >= BRUECKE_AB and (grosses or _welt.strassen.has(k) or _welt.schienen.has(k)):
		var kreuz: Array = []
		if _kreuz_knoepfe(k, kreuz):
			if _kreuz_da(k) == "":
				titel = "🛤️ Bahnübergang"
				text = "Hier warten Autos, bis der Zug vorbei ist. Mit einer Überführung oder Unterführung fährt jeder ohne Warten durch."
			knoepfe = kreuz + knoepfe
	_info_zeigen(titel, text, knoepfe, pos, i)

# Stueck wegnehmen wie beim Anbauen (Wunsch des Nutzers 2.1.2027): oben „Zurück / Fertig“, und gleich geht das Fenster
# zum naechsten Stueck auf, damit man eines nach dem anderen wegnehmen kann
var _weg_schritt := Vector2i.ZERO

func _stueck_weg(k: Vector2i, was: String, art: String, pos: Vector2) -> void:
	_info_zu()
	var erstes: bool = not _plan_mode
	if erstes:
		_plan_oeffne("aendern_gleis" if art == "gleis" else "aendern_strasse")
	else:
		_schritt_merken()   # jedes Stueck ist ein eigener Schritt
	_schritt_getan = true
	_welt.male(k, was)
	_welt.speichern()
	var menge: Dictionary = _welt.bach if art == "bach" else _welt.menge(art)
	for d in [_weg_schritt, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(2, 1), Vector2i(1, 2), Vector2i(-2, -1), Vector2i(-1, -2)]:
		if d != Vector2i.ZERO and menge.has(k + d):
			_weg_schritt = d
			_objekt_info(k + d, pos)
			_welt.markiere(k + d)
			return

func _aendern_tippen(k: Vector2i, pos: Vector2) -> void:
	var gleis: bool = _plan_tool == "aendern_gleis"
	var da: bool = (_welt.schienen.has(k) or _grosses_gleis(k)) if gleis else (_welt.strassen.has(k) or _welt.wege.has(k) or _welt.radwege.has(k) or _welt.bach.has(k))
	if gleis and not da:
		var n: Vector2i = _prellbock_nah(k)
		da = _welt.schienen.has(n)
		k = n if da else k
	if not da:
		_show_toast("Tippe auf ein Gleisstück." if gleis else "Tippe auf ein Straßenstück.")
		return
	_schritt_getan = true
	_objekt_info(k, pos)
	_welt.markiere(k)

# Kleines Fenster auf der Karte: Titel, Text, Knoepfe; rollt und laesst sich verschieben
# fest: bleibt offen, auch wenn Max daneben tippt oder die Karte schiebt, und bleibt dort, wohin er es geschoben hat
# (Stueck anbauen, Wunsch des Nutzers 31.12.2026)
func _info_zeigen(titel: String, text: String, knoepfe: Array, pos: Vector2, i: int = -1, fest: bool = false) -> void:
	_info_zu()
	_info_fest = fest
	_info_box = PanelContainer.new()
	_info_box.z_index = 70
	_info_box.add_theme_stylebox_override("panel", _leisten_kasten(Color(0.2, 0.15, 0.09), Color(0.85, 0.62, 0.25), 3))
	# rollt, wenn es zu hoch ist, und laesst sich mit dem Finger verschieben (Wunsch des Nutzers)
	var rolle := ScrollContainer.new()
	rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_info_box.add_child(rolle)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolle.add_child(v)
	var l0 := Label.new()
	l0.text = titel
	l0.add_theme_font_size_override("font_size", 20)
	l0.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var griff := PanelContainer.new()   # Titelzeile zum Anfassen
	var gst := StyleBoxFlat.new()
	gst.bg_color = Color(0.36, 0.26, 0.13)
	gst.set_corner_radius_all(6)
	gst.content_margin_left = 8
	gst.content_margin_right = 8
	gst.content_margin_top = 3
	gst.content_margin_bottom = 3
	griff.add_theme_stylebox_override("panel", gst)
	griff.mouse_default_cursor_shape = Control.CURSOR_MOVE
	var gz := HBoxContainer.new()
	gz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	griff.add_child(gz)
	gz.add_child(l0)
	var hand := Label.new()
	hand.text = "✋"
	hand.add_theme_font_size_override("font_size", 16)
	gz.add_child(hand)
	v.add_child(griff)
	var aendert: bool = _plan_mode and _plan_tool.begins_with("aendern_")
	var l1 := Label.new()
	l1.text = "" if aendert else text
	l1.visible = l1.text != ""
	l1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l1.custom_minimum_size = Vector2(250, 0)
	l1.add_theme_font_size_override("font_size", 15)
	v.add_child(l1)
	var gitter := GridContainer.new()
	var bilder: bool = knoepfe.filter(func(e): return e.size() > 2).size() >= 3   # viele Bildchen: drei kleinere nebeneinander
	gitter.columns = 3 if bilder else (2 if knoepfe.size() > 1 else 1)
	gitter.add_theme_constant_override("h_separation", 6)
	gitter.add_theme_constant_override("v_separation", 6)
	v.add_child(gitter)
	for kn in knoepfe:
		var b := Button.new()
		b.text = kn[0]
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(190 if bilder else 250, 52)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.pressed.connect(kn[1])
		_als_knopf(b)
		if kn.size() > 2:   # Bildchen zum Stueck, der Name steht darunter (Wunsch des Nutzers 2.1.2027)
			b.text = ""
			b.custom_minimum_size = Vector2(190, 84) if bilder else Vector2(250, 104)
			var bild := Control.new()
			bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bild.set_anchors_preset(Control.PRESET_FULL_RECT)
			var malen: Callable = kn[2]
			bild.draw.connect(func(): malen.call(bild))
			b.add_child(bild)
			var nm := Label.new()
			nm.text = kn[0]
			nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nm.clip_text = true
			nm.add_theme_font_size_override("font_size", 15)
			nm.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
			nm.offset_top = -24
			nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(nm)
		if String(kn[0]).begins_with("🗑️"):
			_rot_knopf(b)
		gitter.add_child(b)
	var zu := Button.new()
	zu.text = "Schließen"
	zu.focus_mode = Control.FOCUS_NONE
	zu.pressed.connect(_info_zu)
	v.add_child(zu)
	_area.add_child(_info_box)
	if i >= 0:   # gelb markieren, solange das Fenster offen ist
		_welt.markiere_flaeche(_welt.land[i][1], int(_welt.land[i][2]))
	_info_anpassen(pos)
	_zieh_info = preload("res://scripts/Ziehen.gd").new(_info_box, "stueck" if fest else "objekt_info", griff)   # am Titel greifen und verschieben
	if fest:
		_zieh_info.anwenden.call_deferred()

# Groesse und Platz des kleinen Fensters; beim Aendern steht es rechts, unter dem Band
func _info_anpassen(pos: Vector2) -> void:
	var rolle: ScrollContainer = _info_box.get_child(0)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var innen: Vector2 = rolle.get_child(0).get_combined_minimum_size()
	var unten: float = _hand_height()
	var oben: float = _fertig_fenster.size.y + 6.0 if _plan_mode and _fertig_fenster != null else 8.0   # das Band „Zurück / Fertig“ bleibt frei
	rolle.custom_minimum_size = Vector2(innen.x, minf(innen.y, vp.y - unten - oben - 24.0))
	_info_box.reset_size()
	if _plan_mode:
		pos = Vector2(vp.x, vp.y / 2.0)
	_info_box.position = Vector2(clampf(pos.x + 16.0, 8.0, vp.x - _info_box.size.x - 8.0), clampf(pos.y - _info_box.size.y / 2.0, oben, maxf(oben, vp.y - unten - _info_box.size.y - 8.0)))

func _rot_knopf(b: Button) -> void:
	var rand := Color(0.9, 0.47, 0.38)
	for z in [["normal", Color(0.42, 0.17, 0.14)], ["hover", Color(0.54, 0.22, 0.18)], ["pressed", Color(0.62, 0.27, 0.22)]]:
		b.add_theme_stylebox_override(z[0], _leisten_kasten(z[1], rand, 2))

var _info_fest := false

var _zieh_info = null
var _rechts_ort := Vector2(-9999, -9999)

# --- Stuecke anbauen (Rechtsklick auf Strasse, Weg oder Gleis, Wunsch des Nutzers 22.12.2026) ---
# Die acht Richtungen im Uhrzeigersinn (auf dem Bildschirm): ein Schritt weiter = 45 Grad nach rechts
const RICHTUNG8 := [Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1)]
# [Name, Straenge]; ein Strang = [ab welcher Kachel des ersten Strangs (0 = Anfang), Drehung je Feld in 45-Grad-Schritten ...]
# Auf den Kacheln passen nur 45-Grad-Schritte, darum gibt es statt 75 Grad die weite Kurve.
# Strassen und Wege: nur noch die Gerade (Wunsch des Nutzers 23.12.2026). Die 90°-Ecke entsteht beim Ziehen von selbst.
const STUECKE := [
	["📏 Gerade", [[0, 0, 0, 0]]],
]
# Grosse Kurve (Wunsch des Nutzers 30.12.2026): Ist das Feld innen frei, macht TileWorld daraus einen weiten Bogen
const STRASSEN_KURVEN := [
	["Kleine Kurve rechts", [[0, 0, 2]], "eng"],
	["Kleine Kurve links", [[0, 0, -2]], "eng"],
	["Große Kurve rechts", [[0, 0, 0, 2, 2]]],
	["Große Kurve links", [[0, 0, 0, -2, -2]]],
]
# Laeuft die Strasse schraeg, geht es mit 45° wieder auf eine gerade Strasse (Wunsch des Nutzers 1.1.2027, vorher gab es nur „Gerade“)
const SCHRAEG_KURVEN := [
	["Kleine Kurve rechts", [[0, 1, 1]]],
	["Kleine Kurve links", [[0, -1, -1]]],
	["Große Kurve rechts", [[0, 0, 1, 1]]],
	["Große Kurve links", [[0, 0, -1, -1]]],
]
# Gleise (Wunsch des Nutzers 22.12.2026): keine Kreuzungen und keine 90°-Kurven, nur Weichen.
# Kleine Kurve 45°, grosse Kurve zweimal 22,5°, die Weiche zweigt auf eine grosse Kurve ab.
# Schritt x.5 = halber Schritt (22,5°, auf den Kacheln ein Rösselsprung wie 2 vor, 1 zur Seite).
const DOPPELGLEIS_AB := 1990
const GLEIS_STUECKE := [
	["📏 Gerade", [[0, 0, 0, 0]]],
	["📏 Doppelgleis gerade", [[0, 0, 0, 0], ["neben", 0, 0, 0]]],   # zwei Gleise auf einmal, ab 1990 (Ja des Nutzers 31.12.2026)
	["Kleine Kurve 45° rechts", [[0, 0, 1, 1]]],
	["Kleine Kurve 45° links", [[0, 0, -1, -1]]],
	["Große Kurve rechts (2 × 22,5°)", [[0, 0, 0.5, 1, 1]]],
	["Große Kurve links (2 × 22,5°)", [[0, 0, -0.5, -1, -1]]],
	["🔁 Weiche rechts", [[0, 0, 0, 0, 0], [0, 0.5, 1, 1]]],
	["🔁 Weiche links", [[0, 0, 0, 0, 0], [0, -0.5, -1, -1]]],
]

var _schienenzug = null   # SchienenZug.gd
var _stellwerk = null     # Stellwerk.gd: eigene Signale

func _dreh(d: Vector2i, schritte: int) -> Vector2i:
	return RICHTUNG8[posmod(RICHTUNG8.find(d) + schritte, 8)]

# Wohin geht das neue Stueck? Am Ende weiter geradeaus, sonst zur ersten freien Seite
func _stueck_richtungen(k: Vector2i, art: String) -> Array:
	var m: Dictionary = _welt.menge(art)
	var nachbarn: Array = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)].filter(func(d): return m.has(k + d)) + _welt.schraeg_von(art, k)
	var frei: Array = RICHTUNG8.filter(func(d): return not m.has(k + d))
	if nachbarn.size() == 1 and frei.has(-(nachbarn[0] as Vector2i)):
		frei.erase(-(nachbarn[0] as Vector2i))
		frei.push_front(-(nachbarn[0] as Vector2i))
	return frei

# Am Ende von Gleis oder Strasse geht es von selbst geradeaus weiter, kein „Richtung drehen“ (Wunsch des Nutzers 31.12.2026).
# Vector2i.ZERO = kein Ende: dort waehlt Max die Richtung
func _stueck_vor(k: Vector2i, art: String) -> Vector2i:
	if not art in ["gleis", "strasse"]:   # Wege und Radwege haben keine Kurven zur Wahl
		return Vector2i.ZERO
	var nachbarn: Array = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)].filter(func(d): return _welt.menge(art).has(k + d) and (art != "strasse" or _welt.verbunden(k, d)))
	if art == "gleis" and _ist_gleisende(k):
		nachbarn = _welt._schienen_bild.anschluesse(k)
	elif art == "strasse":
		nachbarn += _welt.schraeg_von(art, k)
	if nachbarn.size() != 1:
		return Vector2i.ZERO
	var ab := -Vector2(nachbarn[0]).normalized()
	return RICHTUNG8.reduce(func(m, d): return d if Vector2(d).normalized().dot(ab) > Vector2(m).normalized().dot(ab) + 0.01 else m)

func _pfeil(d: Vector2i) -> String:
	var v: Vector2 = _welt.iso(Vector2(d)) - _welt.iso(Vector2.ZERO)
	var w: int = posmod(roundi(v.angle() / (PI / 4.0)), 8)
	return tr(["rechts", "rechts unten", "unten", "links unten", "links", "links oben", "oben", "rechts oben"][w])   # Pfeil-Zeichen fehlen in der Schrift

# Auf dem Bildschirm links oder rechts, nur ein genau senkrechtes Gleis geht nach oben oder unten
func _fahrtrichtung(d: Vector2i) -> String:
	var v: Vector2 = _welt.iso(Vector2(d)) - _welt.iso(Vector2.ZERO)
	return tr(("rechts" if v.x > 0 else "links") if absf(v.x) > 1.0 else ("unten" if v.y > 0 else "oben"))

func _stueck_fenster(k: Vector2i, art: String, f: Vector2i, pos: Vector2) -> void:
	# Mitten in einem Gleis (Wunsch des Nutzers 22.12.2026): hier eine Weiche einsetzen, die in einer grossen Kurve abzweigt
	if art == "gleis":
		var durch: Array = _gleis_durch(k)
		if durch.size() == 2 and _welt.strassen.has(k):   # keine Weiche auf dem Bahnuebergang (Wunsch des Nutzers 31.12.2026)
			_info_zeigen("🛤️ Bahnübergang", "Auf der Straße geht keine Weiche. Tipp das Gleis daneben an.", [["‹ Zurück", func(): _objekt_info(k, pos)]], pos, -1, true)
			_welt.markiere(k)
			return
		if durch.size() == 2:
			# alle vier Kurven gleich zur Wahl, als Bilder mit Vorschau (Wunsch des Nutzers 2.1.2027)
			durch.sort_custom(func(a, b): return _welt.iso(Vector2(a)).x < _welt.iso(Vector2(b)).x)   # Fahrtrichtung links zuerst
			aendern.weiche_wahl(k, durch, pos)
			_welt.markiere(k)
			return
	var richtungen: Array = _stueck_richtungen(k, art)
	if richtungen.is_empty():
		_show_toast("Hier ist rundherum schon alles belegt.")
		return
	var vor: Vector2i = _stueck_vor(k, art)
	if vor != Vector2i.ZERO:
		f = vor
	elif not richtungen.has(f):
		f = richtungen[0]
	var name: String = {"strasse": "Straße", "pfad": "Weg", "gleis": "Gleis", "radweg": "Radweg"}[art]
	var knoepfe: Array = []
	if vor == Vector2i.ZERO:
		knoepfe.append(["🔄 Richtung drehen (jetzt %s)" % _pfeil(f), func(): _stueck_fenster(k, art, richtungen[(richtungen.find(f) + 1) % richtungen.size()], pos)])
	for st in (GLEIS_STUECKE if art == "gleis" else STUECKE + ([] if art != "strasse" else STRASSEN_KURVEN if f.x == 0 or f.y == 0 else SCHRAEG_KURVEN)):
		knoepfe.append([st[0], _stueck_bauen.bind(k, art, f, st), aendern.stueck_bild.bind(f, st[1])])
	if art == "gleis" and (_year() < DOPPELGLEIS_AB or f.x != 0 and f.y != 0):
		knoepfe = knoepfe.filter(func(b): return b[0] != "📏 Doppelgleis gerade")
	if art == "gleis":
		_prellbock_knopf(k, knoepfe)
	knoepfe.append(["‹ Zurück", func(): _objekt_info(k, pos)])
	_info_zeigen("➕ %s anbauen" % name, "Es geht nach %s weiter." % _pfeil(f), knoepfe, pos, -1, true)
	_welt.markiere(k + f)

# Irgendein grosses Gleis: am Bahnhof, das zweite daneben oder der Kreis draussen; Strassen darueber haben ihr eigenes Fenster
func _grosses_gleis(k: Vector2i) -> bool:
	if _welt.bahn == null or _welt.schienen.has(k) or _welt.strassen.has(k):
		return false
	return _hauptgleis(k) or _welt.bahn.im_weg(k) or _welt.aussenring != null and _welt.aussenring.felder().has(k)

# Krafthaus, Staumauer und Umspannstation angetippt (Wunsch des Nutzers 1.1.2027): sagt, was sie tun
func _kraftwerk_info(art: String, pos: Vector2) -> void:
	if art.begins_with("netz_"):
		stromnetz.fenster(int(art.trim_prefix("netz_")), pos)
		return
	var texte := {
		"krafthaus": ["⚡ Wasserkraftwerk", "Das Wasser aus dem Stausee schießt durch das Rohr herunter und dreht hier die Turbine. Der Generator macht daraus Strom, ganz ohne Rauch."],
		"mauer": ["🌊 Staumauer", "Der Stausee ist ein Vorrat: Brauchen viele gleichzeitig Strom, läuft mehr Wasser zum Kraftwerk. Etwas Wasser fließt immer weiter, für Fische und Pflanzen."],
		"station": ["🔌 Umspannstation", "Hier kommt der Strom aller Kraftwerke zusammen. Dann wird die Spannung für die Häuser kleiner gemacht."],
	}
	var knoepfe: Array = []
	var hoch = _welt.hochalm
	var damm_da: bool = hoch != null and hoch.damm != null and hoch.damm.teil >= 1.0
	if art != "station" and not damm_da:
		texte[art][1] = "Hier wird noch gebaut. Ist alles fertig, macht das Wasser Strom für die Stadt."
	elif damm_da:
		if art == "station":
			knoepfe.append(["⚡ Zum Wasserkraftwerk", func(): _info_zu(); _center_on(hoch.schlucht_ort(hoch.damm.HAUS))])
		else:
			if art == "krafthaus":
				var halb: float = auftraege.stadt.FREMD_WERT if auftraege.stadt.verloren.has("staudamm") else 1.0
				texte[art][1] += "\n" + "➕ %s t CO2 weniger im Jahr, %s %% mehr sauberer Strom" % [str(snappedf(15.0 * halb + turbine.co2(), 0.1)).trim_suffix(".0").replace(".", ","), str(snappedf(8.0 * halb + turbine.strom(), 0.1)).trim_suffix(".0")]
				texte[art][1] += turbine.info(knoepfe)
			if _welt.strom != null:
				knoepfe.append(["🔌 Wohin geht der Strom?", func(): _info_zu(); _center_on(_welt.iso(_welt.strom.haus_ort))])
	if art != "station":
		knoepfe.push_front(["⚡ So entsteht der Strom", func():
			var t: Array = StromErklaert.text("speicherwerk", preload("res://scripts/Sprache.gd").an)
			_info_zeigen("⚡ " + t[0], t[1], [], pos)])
	if art == "station":
		var nr: int = maxi(0, _welt.strom.teil_bei((pos - _offset) / _scale))
		if _welt.strom.teile[nr][0] != "station":
			nr = 0
		knoepfe += stromnetz.knoepfe(nr)
	_info_zeigen(texte[art][0], texte[art][1], knoepfe, pos)

func _hauptgleis(k: Vector2i) -> bool:
	return _welt.bahn != null and k.x == _welt.bahn.spalte and not _welt.schienen.has(k)

# Richtungen, in die das Gleis von k aus weiterlaeuft (gerade und schraeg verbunden)
func _gleis_durch(k: Vector2i) -> Array:
	if _hauptgleis(k):   # das grosse Gleis laeuft immer in y-Richtung durch
		return [Vector2i(0, 1), Vector2i(0, -1)]
	var m: Dictionary = _welt.menge("gleis")
	var l: Array = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)].filter(func(d): return m.has(k + d) and not (_welt._schienen_bild != null and _welt._schienen_bild._quer_im_block(k, d)))   # das Gleis daneben zaehlt nicht
	for d in _welt.schraeg_von("gleis", k):
		if not l.has(d):
			l.append(d)
	return l

func _stueck_bauen(k: Vector2i, art: String, f: Vector2i, st: Array) -> void:
	var erstes: bool = not _plan_mode
	if not erstes:
		_schritt_merken()   # jedes Stueck ist ein eigener Schritt
	if erstes:   # unten erscheint „Zurück“ und „Fertig“ wie beim Malen (Wunsch des Nutzers 31.12.2026)
		_plan_oeffne("hand")
	_stueck_orte[_schritte.size()] = [k, art, f]
	_schritt_getan = true
	var werkzeug: String = art
	if art == "gleis" and int(_welt.schienen.get(k, 1)) == 2:
		werkzeug = "gleis_strom"
	if art == "pfad" and typeof(_welt.wege.get(k)) == TYPE_STRING:   # am Asphaltweg geht es mit Asphalt weiter
		werkzeug = "pfad_asphalt"
	if art == "strasse" and _welt.ist_land(k):
		werkzeug = "landstrasse"
	var erster: Array = []   # Kacheln des ersten Strangs
	var gebaut := 0
	var zu_wenig := false
	var pleite := false
	var ende: Vector2i = k
	var zuletzt: Vector2i = f
	var doppelt: bool = st[1].any(func(x): return x[0] is String)
	for strang in st[1]:
		if strang[0] is String:   # das zweite Gleis rechts daneben
			if gebaut > 0:
				var g: Array = _gleis_daneben(k, f, erster.size(), werkzeug)
				gebaut += int(g[0])
				zu_wenig = zu_wenig or g[1]
				pleite = pleite or g[2]
			continue
		var ab: int = int(strang[0])
		var t: Vector2i = k if ab == 0 or erster.size() < ab else erster[ab - 1]
		if ab > 0 and erster.size() < ab:
			continue
		var quert := Vector2i.ZERO   # liegt das letzte Stueck auf einer Strasse, geht es genau so weiter
		for i in range(1, strang.size()):
			var w: float = float(strang[i])
			var d: Vector2i = _dreh(f, int(w)) if is_equal_approx(w, roundf(w)) else _dreh(f, floori(w)) + _dreh(f, ceili(w))
			var neu: Vector2i = t + d
			var auf_strasse: bool = art == "gleis" and _welt.strassen.has(neu)
			if (quert != Vector2i.ZERO and d != quert) or (auf_strasse and not _uebergang_passt(neu, d)) or not _stueck_passt(neu, art, doppelt) or (art == "gleis" and _welt.schienen.has(neu)):   # Gleise kreuzen sich nicht
				zu_wenig = true
				break
			if not _welt.menge(art).has(neu):
				if not _male_bezahlt(neu, werkzeug, art == "strasse" and _welt.asphalt_neu.has(k)):   # an die neue Strasse kommt Asphalt
					pleite = true
					break
				gebaut += 1
			if d.x != 0 and d.y != 0:
				_welt.schraeg_verbinden(art, t, neu)
			if st.size() > 2 and i == 2:   # die Ecke bleibt eng, auch wenn innen Platz fuer einen grossen Bogen ist
				_welt.eng[t] = true
			quert = d if auf_strasse else Vector2i.ZERO
			t = neu
			if strang == st[1][0]:
				ende = neu
				zuletzt = d
			if strang == st[1][0]:
				erster.append(neu)
	_info_zu()
	_welt.speichern()
	_welt._rechne_zufahrten()
	_welt.queue_redraw()
	if _welt._schienen_bild != null:
		_welt._schienen_bild.queue_redraw()
	if zu_wenig and art == "strasse" and _welt._gleis_zu.has(ende + zuletzt):
		_show_toast("Über das große Gleis geht die Straße nur gerade, im rechten Winkel und nicht in einer Kurve.")
	elif zu_wenig:
		_show_toast("%s: %d Felder angebaut. Weiter ging es nicht, dort ist etwas im Weg." % [st[0], gebaut])
	elif pleite:
		pass   # es steht schon da, wie viel Geld fehlt
	elif not erstes:
		pass   # man sieht es, und das Fenster zum Weiterbauen ist offen
	elif art == "gleis":
		_show_toast("Angebaut. Gleis fertig? Dann drück oben „Fertig“, tipp aufs Gleis und stell den Zug auf.")
	else:
		_show_toast("%s angebaut." % st[0])
	_stueck_weiter(ende, art, zuletzt)

# Zweites Gleis rechts neben dem neuen Stueck: [gebaut, etwas im Weg, zu wenig Geld]. Beim Weiterbauen liegt sein Anfang schon da
func _gleis_daneben(k: Vector2i, f: Vector2i, n: int, werkzeug: String) -> Array:
	var gebaut := 0
	for i in n + 1:
		var neu: Vector2i = k + _dreh(f, 2) + f * i
		if _welt.schienen.has(neu):
			continue
		if not _stueck_passt(neu, "gleis", true) or _welt.strassen.has(neu) and not _uebergang_passt(neu, f):
			if i == 0:   # neben dem Anfang ist noch kein Platz: ein Feld spaeter beginnen
				continue
			return [gebaut, true, false]
		if not _male_bezahlt(neu, werkzeug, false):
			return [gebaut, false, true]
		gebaut += 1
	return [gebaut, false, false]

var _stueck_orte: Dictionary = {}   # Zahl der Schritte davor -> [Kachel, Art, Richtung]: „Zurück“ macht dort das Fenster wieder auf

# Am neuen Ende gleich weiterbauen, ohne wieder ins Menue zu gehen (Wunsch des Nutzers 31.12.2026)
func _stueck_weiter(k: Vector2i, art: String, f: Vector2i) -> void:
	if not _welt.menge(art).has(k) and not (art == "gleis" and _hauptgleis(k)):
		return
	if art == "gleis" and _welt.schienen.has(k) and _gleis_durch(k).size() > 1 or _stueck_richtungen(k, art).is_empty():   # angeschlossen: fertig
		return
	_stueck_fenster(k, art, f, Vector2(0, get_viewport().get_visible_rect().size.y / 2.0))

# Der eigene Zug kommt erst, wenn Max sagt, dass das Gleis fertig ist (Wunsch des Nutzers 28.12.2026).
# Wird am Gleis etwas geaendert, ist er wieder weg.
func _zug_knopf(knoepfe: Array) -> void:
	if _schienenzug == null or _welt.schienen.is_empty():
		return
	if _schienenzug.hat_anschluss():
		var offen: bool = _schienenzug.weiche_offen()
		knoepfe.append(["🔁 Weiche stellen: geradeaus" if offen else "🔁 Weiche stellen: auf dein Gleis", func():
			_info_zu()
			_weiche_umstellen()])
	if _schienenzug.signal_fehlt():
		knoepfe.append(["🔴 Signal vor die Weiche (%d €)" % int(PLAN_PREIS["signal"]), func():
			_info_zu()
			_signal_setzen(_schienenzug.signal_platz())])
	var da: bool = _schienenzug.aufgestellt()
	if da and _schienenzug._zug != null and is_instance_valid(_schienenzug._zug):   # Wunsch des Nutzers 30.12.2026
		knoepfe.append(["🔄 Zug umdrehen", func():
			_info_zu()
			if _schienenzug.unterwegs():
				_show_toast("Dein Zug ist auf dem großen Gleis. Nach seiner Runde kommt er von selbst zurück.")
			else:
				_schienenzug._zug.umdrehen()])
	knoepfe.append(["🚆 Zug aufs Gleis schicken", _zug_schicken_fenster])
	if da:
		knoepfe.append(["🗑️ Zug wegnehmen", _zug_weg_fenster])

# Erst sagen, was man will, dann den Zug aussuchen (Wunsch des Nutzers 1.1.2027)
func _zug_schicken_fenster() -> void:
	var wahl: Array = []
	if _schienenzug != null and not _welt.schienen.is_empty():
		wahl.append(["🚆 Mein moderner Zug", func(): _zug_schicken(false)])
		wahl.append(["🚆 Mein Nostalgiezug", func(): _zug_schicken(true)])
	_stadtzug_knopf(wahl, true)
	_zug_wahl_zeigen("🚆 Welcher Zug soll fahren?", wahl)

func _zug_weg_fenster() -> void:
	var wahl: Array = []
	if _schienenzug != null and _schienenzug.aufgestellt():
		wahl.append(["🗑️ Meinen Nostalgiezug" if _schienenzug.nostalgie() else "🗑️ Meinen modernen Zug", func():
			_info_zu()
			_ki_gesagt.erase("zug_sig")
			_schienenzug.pruefen()
			_show_toast("Dein Zug ist weg. Das Gleis bleibt liegen.")])
	_stadtzug_knopf(wahl, false)
	_zug_wahl_zeigen("🗑️ Welcher Zug soll weg?", wahl)

func _zug_wahl_zeigen(titel: String, wahl: Array) -> void:
	var pos: Vector2 = _info_box.position if _info_box != null and is_instance_valid(_info_box) else Vector2(0, get_viewport().get_visible_rect().size.y / 2.0)
	_info_zeigen(titel, "", wahl, pos)

func _zug_schicken(alter: bool) -> void:
	_info_zu()
	if _schienenzug.unterwegs():
		_show_toast("Dein Zug ist auf dem großen Gleis. Nach seiner Runde kommt er von selbst zurück.")
		return
	if _schienenzug.zu_kurz():
		_show_toast("Für einen Zug ist das Gleis noch zu kurz. Er braucht mindestens 4 Felder.")
		return
	_ki_gesagt["zug_sig"] = _schienenzug.signatur()
	_zug_waehlen(alter)
	if not _schienenzug.hat_anschluss() or _schienenzug._zug == null or not is_instance_valid(_schienenzug._zug):
		return
	if not _schienenzug.weiche_offen():
		_weiche_umstellen()
	_schienenzug._zug.losschicken()
	_show_toast("Dein Zug fährt zur Weiche. Ist das große Gleis frei, dreht er eine Runde um die Stadt und kommt zurück.")

func _zug_waehlen(alter: bool) -> void:
	_ki_gesagt["zug_nostalgie"] = alter
	if alter:
		_show_toast("Der Nostalgiezug steht auf deinem Gleis. Seine Dampflok verbrennt Kohle und raucht, darum fährt so ein Zug heute nur noch für Ausflüge.")
	else:
		_show_toast("Der Zug steht auf deinem Gleis. Stell die Weiche um, dann fährt er aufs große Gleis." if _schienenzug.hat_anschluss() else "Der Zug steht auf deinem Gleis.")
	_schienenzug.pruefen()
	var q = _schienenzug._zug   # hinschwenken: er steht ganz hinten auf dem Gleis und war oft nicht im Bild (Meldung 1.1.2027)
	if q != null and is_instance_valid(q):
		_center_on(_welt.iso(q._punkt(q._s - q._spanne / 2.0)))

# Mehr oder weniger Zuege der Stadt auf dem grossen Gleis (Wunsch des Nutzers 1.1.2027): mit dem zweiten Gleis, je Richtung
func _stadtzug_knopf(wahl: Array, mehr: bool) -> void:
	var b = _welt.bahn
	if b == null or b.kreis == null:
		return
	var n: int = mini(b.je, b.max_je())
	if not mehr:
		if b.kreis.doppel_fertig() and n > 1:
			wahl.append(["🗑️ Stadtzüge: einen weniger je Richtung (jetzt %d)" % n, func(): _zuege_stellen(n - 1)])
	elif not b.kreis.doppel_fertig():
		wahl.append(["🔒 Noch ein Stadtzug je Richtung", func():
			_info_zu()
			_show_toast("Mehr Züge gehen erst mit dem zweiten Gleis. Das ist ein Projekt der Stadt im Rathaus.")])
	elif n < b.max_je():
		wahl.append(["🚆 Noch ein Stadtzug je Richtung (jetzt %d)" % n, func(): _zuege_stellen(n + 1)])
	else:
		wahl.append(["🚫 Mehr Stadtzüge gehen nicht", func():
			_info_zu()
			_show_toast("Mehr Züge passen nicht auf die Strecke: Zwischen zwei Zügen muss immer ein Abschnitt frei bleiben.")])

# Ohne eigenes Gleis fehlen die zwei Knoepfe aus _zug_knopf
func _mehr_zuege_knoepfe(knoepfe: Array) -> void:
	if _welt.bahn == null or _welt.bahn.kreis == null:
		return
	var da: Array = knoepfe.map(func(q): return q[0])
	if not da.has("🚆 Zug aufs Gleis schicken"):
		knoepfe.append(["🚆 Zug aufs Gleis schicken", _zug_schicken_fenster])
	if not da.has("🗑️ Zug wegnehmen") and _welt.bahn.kreis.doppel_fertig() and mini(_welt.bahn.je, _welt.bahn.max_je()) > 1:
		knoepfe.append(["🗑️ Zug wegnehmen", _zug_weg_fenster])

func _zuege_stellen(n: int) -> void:
	_info_zu()
	_ki_gesagt["zuege"] = n
	_welt.bahn.je = n
	_save_game()
	if _schienenzug != null and _schienenzug.weiche_offen():
		_show_toast("Gemerkt. Alle Züge fahren, sobald deine Weiche auf geradeaus steht.")
	else:
		_show_toast("🚆 Gemerkt: %d Züge je Richtung. Die Signale halten sie auseinander." % n)

# Zweites Gleis und seine Weichen wegnehmen oder wieder legen (Wunsch des Nutzers 1.1.2027). Das grosse Gleis selbst
# bleibt immer liegen: ohne geschlossenen Kreis faehrt kein Zug mehr.
func _zweites_gleis_knopf(k: Vector2i, knoepfe: Array) -> void:
	var kr = _welt.bahn.kreis
	match kr.stelle(k) if kr != null else "":
		"weg":
			knoepfe.append(["🗑️ Zweites Gleis hier wegnehmen", func():
				_info_zu()
				_confirm_buy("Das zweite Gleis kommt auf diesem Stück weg, an jedem Ende liegt dann eine Weiche. Die Züge warten dort aufeinander. Du kannst es jederzeit wieder legen.", "", func(): kr.nimm_weg(k); _gleis2_neu("🛤️ Das zweite Gleis ist hier weg."), "Wirklich entfernen?", "Ja, entfernen")])
		"neu":
			knoepfe.append(["➕ Zweites Gleis wieder legen", func(): _info_zu(); kr.leg_wieder(k); _gleis2_neu("🛤️ Das zweite Gleis liegt wieder.")])
		"weiche":
			knoepfe.append(["🗑️ Weichen hier wegnehmen", func(): _info_zu(); _weichen_raus(k)])

func _gleis2_neu(satz: String) -> void:
	_ki_gesagt["gleis2_ohne"] = _welt.bahn.kreis.ohne.duplicate()
	_welt.bahn._fern_pruefen()
	_save_game()
	_show_toast(satz)

# Zwei Weichen gibt es nur, wo dem zweiten Gleis etwas im Weg ist: Strassen und Wege raeumt Max weg, sonst steht da, was es ist
func _weichen_raus(k: Vector2i) -> void:
	var f: Dictionary = _welt.bahn.kreis.im_weg_hier(k)
	if not f["haus"].is_empty():
		var o: Dictionary = _find(f["haus"][0])
		_show_toast(tr("Hier ist für das zweite Gleis kein Platz: %s steht im Weg. Verschieb es in „Stadt planen“, dann verschwinden die Weichen von selbst.") % tr(String(o.get("name", "Ein Gebäude"))))
	elif f["ort"] != "":
		_show_toast("Hier ist für das zweite Gleis kein Platz: Ein Ort aus einem Spiel steht im Weg. Verschieb ihn in „Stadt planen“, dann verschwinden die Weichen von selbst.")
	elif f["land"]:
		_show_toast("Hier ist für das zweite Gleis kein Platz: Ein Hügel, Wald, Teich oder Container steht im Weg. Räum ihn in „Stadt planen“ weg, dann verschwinden die Weichen von selbst.")
	elif f["gleis"]:
		_show_toast("Dein eigenes Gleis liegt dort, wo das zweite Gleis hinsoll. Nimm es weg, dann verschwinden die Weichen von selbst.")
	elif not f["wege"].is_empty():
		_confirm_buy("Neben dem Gleis liegt eine Straße oder ein Weg. Dieses Stück kommt weg, dann geht das zweite Gleis ohne Weichen durch.", "", func():
			for q in f["wege"]:
				for menge in [_welt.strassen, _welt.wege, _welt.radwege]:
					menge.erase(q)
			_welt.queue_redraw()
			_welt.speichern()
			_gleis2_neu("🛤️ Das zweite Gleis geht jetzt durch."), "Weichen wegnehmen?", "Ja, wegnehmen")
	else:
		_show_toast("Hier braucht es die Weichen: Daneben ist kein Platz für ein zweites Gleis.")

# Weiche wieder wegnehmen (Wunsch des Nutzers 1.1.2027): Das Stueck von Max' Gleis, das ans grosse Gleis fuehrt, kommt
# weg, sein uebriges Gleis bleibt liegen. Gilt fuer die Weiche in der Naehe der angetippten Stelle.
func _weiche_bei(k: Vector2i) -> Vector2i:
	var beste := Vector2i(-9999, -9999)
	if _schienenzug == null or _welt.bahn == null:
		return beste
	for s in _welt.schienen:
		if _schienenzug._weiche(s) != Vector2i.ZERO and absi(s.y - k.y) <= 6 and absi(s.x - k.x) <= 4 and (s - k).length() < (beste - k).length():
			beste = s
	return beste

func _weiche_weg_knopf(k: Vector2i, knoepfe: Array) -> void:
	var w: Vector2i = _weiche_bei(k)
	if w.x > -9000:
		knoepfe.append(["🗑️ Weiche wegnehmen", func():
			_info_zu()
			_confirm_buy("Das kurze Stück vom großen Gleis zu deinem Gleis kommt weg. Der Rest deines Gleises bleibt liegen.", "", func(): _weiche_weg(w), "Wirklich entfernen?", "Ja, entfernen")])

func _weiche_weg(w: Vector2i) -> void:
	if _welt.bahn.auf_eigenem_gleis():   # ein grosser Zug ist gerade darauf
		_show_toast("Gerade ist ein Zug auf dieser Weiche. Versuch es gleich noch einmal.")
		return
	if _schienenzug.unterwegs():   # sein eigener Zug dreht seine Runde: er kommt sofort herein
		_schienenzug._zug._drinnen()
	var offen: Array = [w]
	while not offen.is_empty():
		var s: Vector2i = offen.pop_back()
		if not _welt.schienen.has(s):
			continue
		var weiter: Array = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)].filter(func(d): return _welt.schienen.has(s + d))
		for d in _welt.schraeg_von("gleis", s):
			if _welt.schienen.has(s + d) and not weiter.has(d):
				weiter.append(d)
		if s != w and weiter.size() > 1:   # hier zweigt schon etwas anderes ab
			continue
		_welt.schienen.erase(s)   # direkt: am grossen Gleis nimmt das Mal-Werkzeug nichts weg
		_welt.signale.erase(s)
		for d in weiter:
			if absi((s + d).x - _welt.bahn.spalte) <= 2:
				offen.append(s + d)
	_welt.queue_redraw()
	_welt._schienen_bild.queue_redraw()
	_welt.speichern()
	_show_toast("🛤️ Die Weiche ist weg.")

func _zug_satz() -> String:
	if _schienenzug == null or not _schienenzug.aufgestellt() or _schienenzug._zug == null or not is_instance_valid(_schienenzug._zug):
		return ""
	if not _schienenzug.hat_anschluss():
		return "\n" + "Dein Zug wartet am Ende. Mit „Zug umdrehen“ fährt er zurück."
	if _schienenzug.unterwegs():
		return "\n" + "Dein Zug dreht gerade eine Runde auf dem großen Gleis."
	if _schienenzug._zug._dir < 0:
		return "\n" + "Dein Zug schaut von der Weiche weg. Dreh ihn um, dann fährt er hin."
	if not _schienenzug.weiche_offen():
		return "\n" + "Die Weiche steht auf geradeaus: Dein Zug wartet davor. Stell sie um, dann fährt er los."
	return "\n" + "Dein Zug wartet an der Weiche, bis das große Gleis frei ist." if _schienenzug.will_hinaus() else ""

func _weiche_umstellen() -> void:
	var offen: bool = _schienenzug.weiche_offen()
	if offen and _welt.bahn != null and _welt.bahn.auf_eigenem_gleis():
		_show_toast("Auf deinem Gleis ist gerade ein Zug. Stell die Weiche um, wenn er wieder draußen ist.")
		return
	if offen and _schienenzug.unterwegs():
		_show_toast("Dein Zug ist gerade auf dem großen Gleis. Stell die Weiche um, wenn er wieder da ist.")
		return
	_ki_gesagt["zug_weiche"] = not offen
	_show_toast("Weiche gestellt: Die Züge fahren geradeaus." if offen else "Weiche gestellt: Züge biegen jetzt auf dein Gleis ab, und dein Zug darf aufs große Gleis.")
	_schienenzug.pruefen()
	_schienenzug._wege_neu()
	_stellwerk.zeigen()

# Wege und Radwege duerfen bis an den Zaun, alles andere haelt den ganzen Platz frei (Wunsch des Nutzers 29.12.2026)
func _ort_im_weg(t: Vector2i, art: String) -> bool:
	return auftraege.orte.kern().has(t) if art in ["pfad", "pfad_asphalt", "radweg"] else auftraege.orte.belegt(t)

func _stueck_passt(t: Vector2i, art: String, doppelt: bool = false) -> bool:
	if not _welt.kachel_gueltig(t) and not (art == "strasse" and _welt.gleis_queren(t)) or _welt.boden.get(t, "gras") == "wasser" or _welt._ist_autobahn(t):
		return false
	if art == "strasse" and not _welt.strassen.has(t) and _welt.zu_nah_am_wasser(t):
		return false
	if _tile_belegt(t) and not (art != "gleis" and _eigener_freier_grund(t)) or _ort_im_weg(t, art):
		return false
	for andere in ["strasse", "pfad", "gleis", "radweg"]:   # nicht auf ein Gleis, eine Strasse oder einen Weg der anderen Art
		if andere != art and _welt.menge(andere).has(t) and not (art == "gleis" and andere == "strasse"):   # Uebergang prueft _uebergang_passt
			return false
	if art == "gleis":
		if _welt.bahn != null and (t.x == _welt.bahn.spalte or _welt.bahn.im_weg(t)):
			return false
		if _gleis_block(t) and not doppelt:
			return false   # vier Gleisfelder im Quadrat gaeben eine Schleife
		return not _gleis_zu_nah(t)
	return true

func _gleis_block(t: Vector2i) -> bool:
	for a in [Vector2i(0, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1)]:
		var voll := true
		for b in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
			var u: Vector2i = t + a + b
			if u != t and not _welt.schienen.has(u):
				voll = false
		if voll:
			return true
	return false

func _info_zu() -> void:
	if _info_box != null and is_instance_valid(_info_box):
		_info_box.queue_free()
		if not _plan_mode:
			_welt.markiere(Vector2i(-9999, -9999))
	_info_box = null

# Letzte Zeigerstelle aus den Ereignissen (Maus und Finger); beim Antippen ist get_mouse_position() noch die alte
var _zeiger_letzt: Vector2 = Vector2.INF
func _zeiger_pos() -> Vector2:
	return _zeiger_letzt if _zeiger_letzt != Vector2.INF else get_viewport().get_mouse_position()

func _plan_tile_at_mouse() -> Vector2i:
	var mp: Vector2 = _zeiger_pos()
	return _welt.kachel_bei((mp - _offset) / _scale)

func _tile_belegt(k: Vector2i) -> bool:
	for o in objs:
		var a: Vector2i = o["kachel"]
		var g: int = int(o["groesse"])
		if k.x >= a.x and k.y >= a.y and k.x < a.x + g and k.y < a.y + _tiefe(o):
			return true
	return false

func _plan_objekt_werkzeug() -> bool:
	return _plan_tool in ["bewegen", "weg", "grund"] or _plan_tool.begins_with("neu_") or _plan_tool.begins_with("plot_") or _plan_tool.begins_with("box_")

# Gebaeude, dessen Bild (auch das hohe Dach) unter der Maus liegt; das vorderste gewinnt
func _obj_unter_maus() -> Dictionary:
	var gp: Vector2 = _zeiger_pos()
	var beste := {}
	var tiefe := -1.0
	for o in objs:
		var b: Button = _buttons.get(o["id"])
		if b == null or not b.visible or not _knopf_trifft(o, b, gp):
			continue
		var kk: Vector2i = o["kachel"]
		var t: float = float(kk.x + kk.y + int(o["groesse"])) + float(b.get_index()) * 0.001
		if t > tiefe:
			tiefe = t
			beste = o
	if beste.is_empty():   # nicht genau aufs Bild getroffen: das ganze Bildrechteck zaehlt
		for o in objs:
			var kn = _welt._knoten.get(o["id"])
			if kn == null or not (kn is Node2D):
				continue
			var r: Rect2 = _welt._bild_rect(kn)
			if r.size != Vector2.ZERO and r.grow(8.0).has_point(gp):
				var kk2: Vector2i = o["kachel"]
				var t2: float = float(kk2.x + kk2.y + int(o["groesse"]))
				if t2 > tiefe:
					tiefe = t2
					beste = o
	return beste

func _plan_greif_land(i: int, k: Vector2i) -> void:
	var l: Array = _welt.land[i]
	if str(l[0]) in gelaende.IDS:
		if gelaende.laeuft_bei(l[1]):
			_show_toast("🚜 Hier arbeitet gerade der Bagger.")
			return
		var preis: float = gelaende.schieb_preis(str(l[0]), int(l[2]))
		if not _money_ok(preis):
			_geld_fehlt(preis)
			return
		_show_toast("Zieh es an die neue Stelle. Der Bagger dafür kostet %d €." % int(preis))
	_plan_grab = {"art": "land", "i": i, "g": int(l[2]), "off": k - (l[1] as Vector2i)}

func _plan_press(k: Vector2i) -> void:
	_plan_grab = {}
	if _plan_tool == "planieren":
		var j: int = _welt.land_index_nah(k)
		if j < 0 or not gelaende.frage(_welt.land[j][1], int(_welt.land[j][2])):
			_show_toast("Hier ist nichts zum Planieren. Tippe auf einen Hügel oder Steine.")
		return
	if _plan_tool in ["bewegen", "weg"] and _welt.strom != null:   # Umspannstation und Masten
		var teil: int = _welt.strom.teil_bei((_zeiger_pos() - _offset) / _scale)
		if teil >= 0 and (_obj_unter_maus().is_empty() or _welt.strom.teile[teil][0] == "station"):
			if _plan_tool == "weg":
				stromnetz.entfernen(teil)
			else:
				_plan_grab = {"art": "strom", "teil": teil, "k": k}
				_show_toast("Du ziehst: %s." % tr(stromnetz.NAME[_welt.strom.teile[teil][0]]))
			return
	if _plan_tool == "bewegen":
		var vorne: int = _box_unter_maus(true)   # Container, Boxen, Brunnen und Baeume gehen vor dem Haus dahinter
		if vorne >= 0:
			_plan_greif_land(vorne, k)
			return
		var o := _obj_unter_maus()
		var br: Vector2i = _bruecke_bei(k)
		if br != KEINE_BRUECKE and o.is_empty():
			_plan_grab = {"art": "bruecke", "felder": _bruecke_felder(br), "k": k}
			_show_toast("Du ziehst die Brücke. Lass los, wo der Rahmen grün ist.")
			return
		var ort: String = auftraege.orte.unter(k)   # fertiger Ort aus einem Spiel (Wunsch des Nutzers 27.12.2026)
		if ort != "" and (o.is_empty() or not _knopf_trifft(o, _buttons[o["id"]], _zeiger_pos())):
			auftraege.orte.greife(ort)
			_plan_grab = {"art": "ort", "ort": ort, "k": k}
			_show_toast("Du ziehst: %s." % auftraege.orte.name_von(ort))
			return
		if o.is_empty():
			for d in [Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, -1), Vector2i(2, 2)]:
				o = _obj_bei(k + d)
				if not o.is_empty():
					break
		if not o.is_empty():
			_plan_grab = {"art": "obj", "id": o["id"], "g": int(o["groesse"]), "t": _tiefe(o), "off": k - (o["kachel"] as Vector2i)}
			_show_toast("Du ziehst: %s. Lass los, wo der Rahmen grün ist." % _schild_name(o))
			return
		var i: int = _welt.land_index_nah(k)
		if i >= 0 and _welt.land_fest(i):
			_show_toast("Der See und der Berg sind fest und lassen sich nicht verschieben.")
		elif i >= 0:
			_plan_greif_land(i, k)
		else:
			pass   # freie Wiese: hier schiebt man die Karte
	elif _plan_tool == "weg":
		var vorne: int = _box_unter_maus(true)
		if vorne >= 0 and not _welt.land_fest(vorne):
			if not gelaende.frage(_welt.land[vorne][1], int(_welt.land[vorne][2])):   # Huegel und Steine: da muss der Bagger her
				_welt.land_loesche(vorne)
			return
		var o := _obj_bei(k)
		if not o.is_empty():
			_plan_abreissen(o)
			return
		var ort: String = auftraege.orte.unter(k)   # fertiger Ort aus einem Spiel
		if ort != "":
			var name_o: String = auftraege.orte.name_von(ort)
			auftraege.orte.entferne(ort)
			_show_toast("Entfernt: %s. Mit „Zurück“ holst du es wieder." % name_o)
			return
		var i: int = _welt.land_index_nah(k)
		if i >= 0 and _welt.land_fest(i):
			_show_toast("Der See und der Berg sind fest und lassen sich nicht entfernen.")
		elif i >= 0:
			if not gelaende.frage(_welt.land[i][1], int(_welt.land[i][2])):
				_welt.land_loesche(i)
		elif _welt.strassen.has(k) or _welt.wege.has(k) or _welt.radwege.has(k):   # Strassenstueck wegnehmen
			_welt.male(k, "strasse_weg" if _welt.strassen.has(k) else ("pfad_weg" if _welt.wege.has(k) else "radweg_weg"))
			_welt.speichern()
			_show_toast("Straßenstück entfernt.")
		elif _welt.bach.has(k):
			_welt.male(k, "bach_weg")
			_welt.speichern()
		else:
			_show_toast("Hier ist nichts zum Abreißen.")
	elif _plan_tool.begins_with("box_"):
		var bpid: String = _plan_tool.substr(4)
		var grund: String = _box_hindernis(k, _plan_tool)
		if grund != "":
			_show_toast(grund)
		elif not CONTAINER.has(bpid) and not _aufsteller_frei(bpid):
			_show_toast("Das gibt es noch nicht. Erfinde es zuerst.")
		elif CONTAINER.has(bpid) and not _recyclinghof_fertig():
			_show_toast(_container_sperre())
		elif _aufsteller_anzahl(bpid) >= MAX_AUFSTELLER:
			_show_toast("Mehr als %d davon passen nicht in die Stadt." % MAX_AUFSTELLER)
		elif _pay(_aufsteller_preis(bpid)):
			_schritt_geld += _aufsteller_preis(bpid)
			_welt.land_neu(_plan_tool, k, 1)
			_box_bau.append([bpid, 0.4 / ARBEIT_TEMPO])
			_fertig_stelle.call_deferred()   # Zaehler im Fenster
			var stand: String = "%s %d von %d: Aufbau läuft (4 Stunden)." % [_aufsteller_name(bpid), _aufsteller_anzahl(bpid), MAX_AUFSTELLER]
			if CONTAINER.has(bpid):
				_show_toast("%s Spart %s t CO2 im Jahr und Restmüll." % [stand, str(CONTAINER[bpid][3]).replace(".", ",")])
			else:
				_show_toast("%s Danach bringt jedes Stück %d EUR Miete im Monat." % [stand, int(_aufsteller_miete(bpid))])
	elif _plan_tool.begins_with("neu_"):
		var g: int = int(PLAN_GROESSE.get(_plan_tool, 1))
		var preis: float = _plan_preis(_plan_tool)
		var lid: String = _plan_land_id(_plan_tool)
		var platz: bool = _plan_platz_frei(k, g)
		if platz and not _money_ok(preis):
			_geld_fehlt(preis)
		elif platz:
			_plan_bezahlen(preis)
			_welt.land_neu(lid, k, g)
			gelaende.gesetzt(lid, g)
			var bind: float = NATUR_CO2.get(lid, 0.0)
			if bind > 0.0:
				_show_toast("Gesetzt. Das bindet etwa %s t CO2 pro Jahr. Gesamt: %s t pro Jahr." % [str(snappedf(bind, 0.01)), str(snappedf(_natur_co2(), 0.1))])
		elif not gelaende.frage(k, g):
			_show_toast("Dort ist kein Platz (Gebäude, Straße oder Wasser).")
	elif _plan_tool == "grund":
		antrag.tippen(antrag.ecke(k))
	elif _plan_tool.begins_with("plot_"):
		if _welt.neben_gleis(k, _plot_breite, _plot_tiefe):
			_show_toast("Zu nah am Gleis. Ein Feld dazwischen bleibt frei.")
		elif _plan_platz_frei(k, _plot_breite, "", _plot_tiefe):
			_plot_neu(k, _plot_breite, _plot_tiefe)
		elif not gelaende.frage(k, _plot_breite, _plot_tiefe):
			_show_toast("Dort ist kein Platz (Gebäude, Straße oder Wasser).")

func _plan_release(k: Vector2i) -> void:
	if _plan_grab.is_empty():
		return
	if _plan_grab["art"] == "bruecke":
		var alt: Array = _plan_grab["felder"]
		var neu: Array = _bruecke_ziel(alt, k - (_plan_grab["k"] as Vector2i))
		_plan_grab = {}
		_welt.markiere(Vector2i(-9999, -9999))
		if neu.is_empty():
			_show_toast("Dort geht keine Brücke: Sie braucht freies Wasser und freie Ufer.")
		elif neu != alt:
			_bruecke_weg(alt)
			_bruecke_setzen(neu)
			_show_toast("Die Brücke steht jetzt hier. Zum Speichern oben „Fertig“.")
		return
	if _plan_grab["art"] == "strom":
		var teil: int = _plan_grab["teil"]
		_plan_grab = {}
		_welt.markiere(Vector2i(-9999, -9999))
		if teil < _welt.strom.teile.size():
			stromnetz.verschiebe(teil, k)
		return
	if _plan_grab["art"] == "ort":
		var satz: String = auftraege.orte.setze(k - (_plan_grab["k"] as Vector2i))
		_plan_grab = {}
		_welt.markiere(Vector2i(-9999, -9999))
		if satz != "":
			_show_toast(satz)
		return
	var ziel: Vector2i = k - (_plan_grab["off"] as Vector2i)
	var g: int = int(_plan_grab["g"])
	if _plan_grab["art"] == "obj":
		_welt.geist_weg(String(_plan_grab["id"]))
		var o := _find(String(_plan_grab["id"]))
		if not o.is_empty():
			if o["id"] == TileWorldScript.Seilbahn.PLATZ:
				_show_toast("Die Talstation gehört an den Berg und bleibt hier.")
			elif _berg_platz(o):
				_show_toast("Der Bauplatz am Berg bleibt am Berg.")
			elif _ist_see(o):
				_show_toast("Die Badeanstalt gehört an den Badesee und bleibt hier.")
			elif String(o["id"]).begins_with("bauplatz_wehr"):
				if _wehr_verschieben(o, ziel):
					_show_toast("%s steht jetzt hier. Zum Speichern oben „Fertig“." % _schild_name(o))
				else:
					_show_toast("Hier ist kein Platz im Fluss (Brücke, Bach, Kraftwerk oder Anlegestelle). Zieh es weiter flussauf oder flussab.")
			elif _ist_wehr(String(o["id"])):
				_show_toast("Die Anlegestelle bleibt hier, neben der Straße am Ufer.")
			elif _gleis_art(o) != "" and not _am_gleis(ziel, g):
				_show_toast("Das muss am Gleis bleiben: rechts am großen Gleis oder an deinen Schienen.")
			elif _gleis_art(o) != "" and _am_haupt(ziel):
				var soll := Vector2i(_gleis_x(_gleis_art(o), ziel.y, _am_fern(ziel)), ziel.y)
				if _bahnhof_frei(_gleis_art(o), ziel.y, g, String(o["id"]), _am_fern(ziel)):
					_bahnhof_raeumen(soll, g)
					_fern_merken(o, soll)
					_obj_verschiebe(o, soll)
					_show_toast("%s steht jetzt hier. Zum Speichern oben „Fertig“." % _schild_name(o))
				else:
					_show_toast("Hier ist am Gleis kein Platz (Straße, Ausweichgleis oder Gebäude im Weg).")
			elif _plan_platz_frei(ziel, g, String(o["id"]), _tiefe(o)):
				_obj_verschiebe(o, ziel)
				_show_toast("%s steht jetzt hier. Zum Speichern oben „Fertig“." % _schild_name(o))
			else:
				var nah := Vector2i(-9999, -9999)   # daneben: naechsten freien Platz in 5 Kacheln nehmen
				var beste_d := 99
				for dx in range(-5, 6):
					for dy in range(-5, 6):
						var z2: Vector2i = ziel + Vector2i(dx, dy)
						if absi(dx) + absi(dy) < beste_d and (_gleis_art(o) == "" or _am_gleis(z2, g)) and _plan_platz_frei(z2, g, String(o["id"]), _tiefe(o)):
							beste_d = absi(dx) + absi(dy)
							nah = z2
				if nah.x > -9999:
					_obj_verschiebe(o, nah)
					_show_toast("Dort war es zu eng. %s steht jetzt am nächsten freien Platz." % _schild_name(o))
				else:
					_show_toast("Hier ist kein Platz für %s (Straße, Wasser oder Gebäude im Weg). Zieh es an eine Stelle, wo der Rahmen grün ist." % _schild_name(o))
	else:
		var i: int = int(_plan_grab["i"])
		var kiste: bool = str(_welt.land[i][0]).begins_with("box_")
		if (_box_hindernis(ziel, str(_welt.land[i][0])) == "") if kiste else _plan_platz_frei(ziel, g):
			var preis: float = gelaende.schieb_preis(str(_welt.land[i][0]), g) if str(_welt.land[i][0]) in gelaende.IDS else 0.0
			if preis > 0.0 and ziel != _welt.land[i][1]:
				_plan_bezahlen(preis)
			_welt.land_verschiebe(i, ziel)
		else:
			_show_toast("Dort ist kein Platz.")
	_plan_grab = {}

func _plan_vorschau(k: Vector2i) -> void:
	if not _plan_grab.is_empty() and _plan_grab["art"] == "ort":
		auftraege.orte.folge(k - (_plan_grab["k"] as Vector2i))
		_welt.markiere(Vector2i(-9999, -9999))
	elif not _plan_grab.is_empty() and _plan_grab["art"] == "strom":
		var gs: int = 3 if _welt.strom.teile[_plan_grab["teil"]][0] == "station" else 1
		var ks: Vector2i = k - Vector2i.ONE * (gs / 2)
		_welt.markiere_flaeche(ks, gs, _welt.strom.ist_frei(ks, gs, _plan_grab["teil"]))
	elif stromnetz.WERKZEUG.has(_plan_tool):
		var gw: int = 3 if _plan_tool == "umspann" else 1
		_welt.markiere_flaeche(k, gw, _welt.strom == null or _welt.strom.ist_frei(k, gw))
	elif not _plan_grab.is_empty() and _plan_grab["art"] == "bruecke":
		var alt: Array = _plan_grab["felder"]
		var neu: Array = _bruecke_ziel(alt, k - (_plan_grab["k"] as Vector2i))
		var l: Array = neu if not neu.is_empty() else alt.map(func(t): return t + k - (_plan_grab["k"] as Vector2i))
		var lo: Vector2i = l[0]
		var hi: Vector2i = l[0]
		for t in l:
			lo = Vector2i(mini(lo.x, t.x), mini(lo.y, t.y))
			hi = Vector2i(maxi(hi.x, t.x), maxi(hi.y, t.y))
		_welt.markiere_flaeche(lo, hi.x - lo.x + 1, not neu.is_empty(), hi.y - lo.y + 1)
	elif not _plan_grab.is_empty():
		var ziel: Vector2i = k - (_plan_grab["off"] as Vector2i)
		var ausser: String = String(_plan_grab["id"]) if _plan_grab["art"] == "obj" else ""
		var gt: int = int(_plan_grab.get("t", _plan_grab["g"]))
		var gut: bool = _plan_platz_frei(ziel, int(_plan_grab["g"]), ausser, gt)
		if ausser.begins_with("bauplatz_wehr"):
			ziel = _wehr_ziel(_find(ausser), ziel)
			gut = _wehr_frei(_find(ausser), ziel)
		_welt.markiere_flaeche(ziel, int(_plan_grab["g"]), gut, gt)
		if _plan_grab["art"] == "obj":
			_welt.geist(ausser, ziel, int(_plan_grab["g"]), gt)
	elif _plan_tool == "bewegen" and _box_unter_maus(true) >= 0:
		var vorne: int = _box_unter_maus(true)   # zeigt, welchen Baum man greift
		_welt.markiere_flaeche(_welt.land[vorne][1], int(_welt.land[vorne][2]))
	elif _plan_tool == "bewegen" and not _obj_unter_maus().is_empty():
		var ob: Dictionary = _obj_unter_maus()   # zeigt, welches Gebaeude man greift
		_welt.markiere_flaeche(ob["kachel"], int(ob["groesse"]), true, _tiefe(ob))
	elif _plan_tool == "grund":
		_welt.markiere_flaeche(antrag.ecke(k), antrag.g, antrag.geht(antrag.ecke(k)) or antrag.geht(antrag.ecke(k), true))
	elif _plan_tool.begins_with("box_"):
		_welt.markiere_flaeche(k, 1, _box_hindernis(k, _plan_tool) == "")
	elif _plan_tool.begins_with("neu_") or _plan_tool.begins_with("plot_"):
		var plot: bool = _plan_tool == PLOT_TOOL
		var g: int = _plot_breite if plot else int(PLAN_GROESSE.get(_plan_tool, 1))
		var gt2: int = _plot_tiefe if plot else g
		_welt.markiere_flaeche(k, g, _plan_platz_frei(k, g, "", gt2), gt2)
	else:
		_welt.markiere(k)

# Beim Ziehen oder Malen an den Rand: die Karte rollt mit
const RAND_SCHIEBEN := 26.0
const RAND_FINGER := 36.0   # am Handy: so nah am Rand schiebt ein gezogenes Gebaeude die Karte mit
const RAND_TEMPO := 380.0

var _greif_warte: Dictionary = {}   # Finger liegt beim Verschieben, noch nichts aufgehoben
const GREIF_NACH := 300   # Millisekunden Festhalten

func _greif_pruefen() -> void:
	if _greif_warte.is_empty():
		return
	if not _plan_mode or _plan_tool != "bewegen" or _finger.size() >= 2 or _zeiger_pos().distance_to(_greif_warte["ort"]) > 22.0:
		_greif_warte = {}   # gewischt: die Karte schieben
	elif Time.get_ticks_msec() - int(_greif_warte["zeit"]) >= GREIF_NACH:
		_greif_warte = {}
		_plan_press(_plan_tile_at_mouse())
		if not _plan_grab.is_empty():
			_dragging = false

var _rand_seit := 0.0   # so lange liegt der Zeiger schon im Randstreifen

func _rand_schieben(delta: float) -> void:
	if not _plan_grab.is_empty():
		_dragging = false   # wer etwas traegt, schiebt nicht zugleich die Karte
	if _plan_mode and not _plan_grab.is_empty() and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and _finger.is_empty() and DisplayServer.get_name() != "Android" and not DisplayServer.is_touchscreen_available():
		_plan_release(_plan_tile_at_mouse())   # Loslassen ging verloren: trotzdem absetzen
		return
	if not _plan_mode or (_plan_grab.is_empty() and not _plan_painting):
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var mp: Vector2 = _zeiger_pos()
	var unten: float = vp.y - _hand_height()
	var oben: float = _fertig_fenster.size.y if _fertig_fenster != null and _fertig_fenster.visible else 0.0   # unter dem Band
	var zone: float = RAND_FINGER if DisplayServer.is_touchscreen_available() else RAND_SCHIEBEN   # der Finger braucht mehr Platz
	var d := Vector2.ZERO
	if mp.x < zone:
		d.x = 1.0 - mp.x / zone
	elif mp.x > vp.x - zone:
		d.x = -(1.0 - (vp.x - mp.x) / zone)
	if mp.y < oben + zone:
		d.y = clampf(1.0 - (mp.y - oben) / zone, 0.0, 1.0)
	elif mp.y > unten - zone and mp.y < unten + zone:
		d.y = -clampf(1.0 - (unten - mp.y) / zone, 0.0, 1.0)
	if d == Vector2.ZERO:
		_rand_seit = 0.0
		return
	_rand_seit += delta
	if _rand_seit < 0.45:   # erst wenn der Finger am Rand bleibt (2.1.2027: sonst rollte die Karte beim Ziehen dauernd mit)
		return
	var alt := _pan
	_pan += d.clampf(-1.0, 1.0) * RAND_TEMPO * delta
	_layout()
	if _pan != alt:
		var k := _plan_tile_at_mouse()
		_plan_vorschau(k)
		if _plan_painting:
			_plan_paint(k)

# Eigener freier Grund: Straßen und Wege darf Max darüber ziehen
func _eigener_freier_grund(k: Vector2i) -> bool:
	for o in objs:
		if o["owner"] == "player" and o["type"] == "leer":
			var a: Vector2i = o["kachel"]
			if k.x >= a.x and k.y >= a.y and k.x < a.x + int(o["groesse"]) and k.y < a.y + _tiefe(o):
				return true
	return false

# Beim Ziehen mit der Maus fehlen oft Kacheln dazwischen: die Luecke wird als Linie gefuellt
func _plan_paint(k: Vector2i) -> void:
	if k == _plan_last:
		return
	var von: Vector2i = _plan_last
	if von.x > -9000 and absi(k.x - von.x) + absi(k.y - von.y) <= 16:
		var n: int = maxi(absi(k.x - von.x), absi(k.y - von.y))
		for i in range(1, n):
			var t: float = float(i) / float(n)
			_plan_paint_eins(Vector2i(roundi(lerpf(von.x, k.x, t)), roundi(lerpf(von.y, k.y, t))))
	_plan_last = k
	_plan_paint_eins(k)

const AUTOBAHN_PREIS := 800.0
const KREUZ_PREIS := {"ueberfuehrung": 20000.0, "unterfuehrung": 30000.0}
const BRUECKE_PREIS := 10000.0   # einmalig je Wasserfeld, moderne Bruecke ab 2000
var _autobahn_hinweis: bool = false

# ---- Autobahn (Wunsch des Nutzers 2.1.2027, scripts/Autobahn.gd) ----
func _autobahn_jahr() -> bool:
	if _year() >= 2000:
		return true
	_show_toast("Autobahnen gibt es erst ab dem Jahr 2000.")
	_plan_painting = false
	return false

func _autobahn_halt(text: String) -> void:
	_show_toast(text)
	_plan_painting = false

# Nach jedem Strich oder Antippen geht das Baumenue am Ende auf (Wunsch des Nutzers 2.1.2027), auch bei der Autobahn
func _baumenue_nach_strich(pos: Vector2) -> void:
	var art: String = {"strasse": "strasse", "strasse_alt": "strasse", "landstrasse": "strasse", "autobahn": "strasse", "pfad": "pfad", "pfad_asphalt": "pfad",
		"radweg": "radweg", "gleis": "gleis", "gleis_strom": "gleis"}.get(_plan_tool, "")
	var k: Vector2i = _plan_last
	if art == "" or k.x < -9000:
		return
	if _welt.autobahn.ist_block(k):
		_autobahn_menue(k, pos)
	elif _welt.menge(art).has(k) and not _welt._ist_autobahn(k) and _welt.boden.get(k, "gras") != "wasser":
		_stueck_fenster(k, art, Vector2i.ZERO, pos)

var _ab_richtung := Vector2i(1, 0)

func _autobahn_menue(k: Vector2i, pos: Vector2) -> void:
	var ab = _welt.autobahn
	var a: Vector2i = ab.anker(k)
	var arme: Array = ab.arme(a)
	var d: Vector2i = -(arme[0] as Vector2i) if arme.size() == 1 else _ab_richtung
	var knoepfe: Array = []
	if arme.size() != 1:
		knoepfe.append(["🔄 Richtung drehen", func():
			_ab_richtung = _dreh(_ab_richtung, 2)
			_autobahn_menue(k, pos)])
	for e in [["📏 Gerade", 0, [[0, 0, 0]]], ["Kurve rechts", 2, [[0, 0, 2]]], ["Kurve links", -2, [[0, 0, -2]]]]:
		var dreh: int = e[1]
		knoepfe.append([e[0], _autobahn_stueck.bind(a, d, dreh, pos), aendern.stueck_bild.bind(d, e[2])])
	if ab.achse(a) != Vector2i.ZERO and not ab.felder(a).any(func(t): return ab.durchlass.has(t)):
		knoepfe.append(["🛣️ Tunnel für eine Straße", _autobahn_tunnel.bind(a, k, pos)])
	if ab.achse(a) != Vector2i.ZERO:   # Auf- und Abfahrt gleich hier, rechts oder links (Wunsch des Nutzers 2.1.2027)
		for e in [["🚗 Auf-/Abfahrt rechts", 2, 1], ["🚗 Auf-/Abfahrt links", -2, -1]]:
			knoepfe.append([e[0], _autobahn_abfahrt.bind(a, _dreh(d, int(e[1])), pos), aendern.stueck_bild.bind(d, [[0, 0, 0, 0, 0], [2, int(e[2]), int(e[2]) * 2]])])
	knoepfe.append(["🗑️ Autobahn hier entfernen", func(): _stueck_weg(k, "strasse_weg", "strasse", pos)])
	_info_zeigen("🛣️ Autobahn", tr("Jedes Stück kostet %s €. Mehr Autos heißt mehr CO2.") % projekte.punkte(AUTOBAHN_PREIS * 4.0), knoepfe, pos, -1, true)
	_welt.markiere_flaeche(a, 2)

# Ein Stueck anhaengen; eine Kurve sind zwei: erst geradeaus, dann zur Seite
func _autobahn_stueck(a: Vector2i, d: Vector2i, dreh: int, pos: Vector2) -> void:
	var erstes: bool = not _plan_mode
	if erstes:
		_plan_oeffne("hand")
	else:
		_schritt_merken()
	_schritt_getan = true
	var ende: Vector2i = a
	var schritte: Array = [d] if dreh == 0 else [d, _dreh(d, dreh)]
	var tool_alt: String = _plan_tool
	_plan_painting = true
	for r in schritte:
		var neu: Vector2i = ende + (r as Vector2i) * 2
		_autobahn_bauen(neu)
		if not _welt.autobahn.bloecke.has(neu):
			break
		ende = neu
	_plan_painting = false
	_plan_tool = tool_alt
	_ab_richtung = schritte[-1]
	_autobahn_menue(ende, pos)

# Auf- und Abfahrt an dieser Seite des Stuecks: auf das erste der zwei Felder daneben, das frei ist
func _autobahn_abfahrt(a: Vector2i, seite: Vector2i, pos: Vector2) -> void:
	var ab = _welt.autobahn
	var ziele: Array = ab.felder(a).map(func(t): return (t as Vector2i) + seite).filter(func(t): return not ab.felder(a).has(t))
	for t in ziele:
		if ab.rampen.has(t):
			_show_toast("Hier ist schon eine Auffahrt.")
			return
	var erstes: bool = not _plan_mode
	if erstes:
		_plan_oeffne("hand")
	else:
		_schritt_merken()
	_schritt_getan = true
	var n: int = ab.rampen.size()
	_plan_painting = true
	for t in ziele:
		if not ab.betrifft(t) and _autobahn_frei(t) and _welt.boden.get(t, "gras") != "wasser":
			_auffahrt_bauen(t)
		if ab.rampen.size() > n:
			break
	_plan_painting = false
	if ab.rampen.size() == n and _money_ok(float(PLAN_PREIS["auffahrt"])):
		_show_toast("Auf dieser Seite ist kein Platz für eine Auffahrt.")
	_autobahn_menue(a, pos)

# Strasse quer unter der Autobahn durch, mit je einem Feld Strasse davor und dahinter, wo Platz ist
func _autobahn_tunnel(a: Vector2i, k: Vector2i, pos: Vector2) -> void:
	var ab = _welt.autobahn
	var erstes: bool = not _plan_mode
	if erstes:
		_plan_oeffne("hand")
	else:
		_schritt_merken()
	_schritt_getan = true
	_plan_painting = true
	_durchlass_bauen(k)
	_plan_painting = false
	var tool_alt: String = _plan_tool
	_plan_tool = "strasse"
	for t in ab.felder(a):
		if not ab.durchlass.has(t):
			continue
		var quer: Vector2i = ab.durchlass[t]
		for s in [t + quer, t - quer]:
			if not ab.betrifft(s) and not _welt.strassen.has(s) and _autobahn_frei(s) and _welt.boden.get(s, "gras") != "wasser":
				_male_bezahlt(s, "strasse")
	_plan_tool = tool_alt
	_autobahn_fertig()
	_autobahn_menue(a, pos)

func _autobahn_frei(t: Vector2i) -> bool:
	var land_i: int = _welt.land_index_bei(t)
	return _welt.kachel_gueltig(t) and not _tile_belegt(t) and not _welt.schienen.has(t) and not _welt.bach.has(t) and not _welt.ist_parkplatz(t) \
		and not _welt.orte_zu.has(t) and not (land_i >= 0 and _welt.land_fest(land_i)) and not (_welt.bahn != null and (t.x == _welt.bahn.spalte or _welt.bahn.im_weg(t)))

# Ein Stueck sind 2 x 2 Felder; Nachbarstuecke haengen von selbst zusammen
func _autobahn_bauen(k: Vector2i) -> void:
	if not _autobahn_jahr():
		return
	var ab = _welt.autobahn
	var a: Vector2i = ab.anker(k)
	if ab.bloecke.has(a):
		return
	var felder: Array = ab.felder(a)
	var preis := 0.0
	var durch: Dictionary = {}
	for t in felder:
		if ab.rampen.has(t) or not _autobahn_frei(t):
			_autobahn_halt("Hier ist kein Platz: Die Autobahn braucht 2 mal 2 freie Felder.")
			return
		if gelaende.frage(t, 1):   # erst planieren
			_plan_painting = false
			return
		preis += BRUECKE_PREIS if _welt.boden.get(t, "gras") == "wasser" else AUTOBAHN_PREIS
		if _welt.strassen.has(t):   # eine Strasse quer darunter bleibt
			var achse := Vector2i.ZERO
			for d in [Vector2i(1, 0), Vector2i(0, 1)]:
				for s in [d, -d]:
					if not t + s in felder and _welt.strassen.has(t + s) and not ab.betrifft(t + s):
						achse = d
			var laengs: Vector2i = Vector2i.ZERO
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if ab.bloecke.has(a + d * 2):
					laengs = Vector2i(absi(d.x), absi(d.y))
			if achse == Vector2i.ZERO or achse == laengs:
				_autobahn_halt("Hier läuft eine Straße. Die Autobahn geht nur quer darüber.")
				return
			for u in felder:
				if Vector2(u - t).cross(Vector2(achse)) == 0.0:
					durch[u] = achse
	if not _pay(preis):
		_geld_fehlt(preis)
		_plan_painting = false
		return
	_schritt_geld += preis
	ab.lege(a, durch)
	for t in felder:   # Baeume weichen
		var i: int = _welt.land_index_bei(t)
		if i >= 0:
			_welt.land.remove_at(i)
	_autobahn_fertig()
	if not _autobahn_hinweis:
		_autobahn_hinweis = true
		_show_toast("Autobahn: %d € je Stück, einmalig. Mit „Auf- und Abfahrt“ kommen Autos hinauf. Mehr Verkehr heißt mehr CO2: Bahn und Rad sind besser fürs Klima." % int(AUTOBAHN_PREIS * 4))

func _auffahrt_bauen(k: Vector2i) -> void:
	if not _autobahn_jahr():
		return
	var ab = _welt.autobahn
	if ab.betrifft(k) or not _autobahn_frei(k) or _welt.boden.get(k, "gras") == "wasser":
		_autobahn_halt("Tippe auf ein freies Feld direkt neben einem geraden Stück Autobahn.")
		return
	var wohin := Vector2i.ZERO
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if not ab.ist_block(k + d) or ab.durchlass.has(k + d):
			continue
		var achse: Vector2i = ab.achse(ab.anker(k + d))
		if achse != Vector2i.ZERO and (wohin == Vector2i.ZERO or Vector2(achse).dot(Vector2(d)) == 0.0):
			wohin = d
	if wohin == Vector2i.ZERO:
		_autobahn_halt("Tippe auf ein freies Feld direkt neben einem geraden Stück Autobahn.")
		return
	if _welt.strassen.has(k):   # nur ein Strassenende, das gerade darauf zulaeuft
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if d != -wohin and d != wohin and _welt.strassen.has(k + d):
				_autobahn_halt("Hier geht die Straße weiter. Die Auffahrt braucht ein Straßenende oder ein freies Feld.")
				return
	var preis: float = float(PLAN_PREIS["auffahrt"])
	if not _pay(preis):
		_geld_fehlt(preis)
		_plan_painting = false
		return
	_schritt_geld += preis
	ab.lege_rampe(k, wohin)
	var i: int = _welt.land_index_bei(k)
	if i >= 0:
		_welt.land.remove_at(i)
	_autobahn_fertig()
	_plan_painting = false
	if not _welt.strassen.has(k - wohin):
		_show_toast("Auffahrt gebaut. Führe jetzt eine Straße bis an ihr unteres Ende.")

# Strasse quer unter der Autobahn durch (nur an einem geraden Stueck)
func _durchlass_bauen(k: Vector2i) -> void:
	var ab = _welt.autobahn
	if ab.rampen.has(k) or ab.durchlass.has(k):
		return
	var a: Vector2i = ab.anker(k)
	var laengs: Vector2i = ab.achse(a)
	if laengs == Vector2i.ZERO:
		_autobahn_halt("Unter der Autobahn geht die Straße nur gerade quer durch, nicht in der Kurve.")
		return
	var achse := Vector2i(laengs.y, laengs.x)
	var preis: float = 2.0 * float(PLAN_PREIS["strasse"])
	if not _pay(preis):
		_geld_fehlt(preis)
		_plan_painting = false
		return
	_schritt_geld += preis
	for t in ab.felder(a):
		if Vector2(t - k).cross(Vector2(achse)) == 0.0:
			ab.durchlass[t] = achse
	_autobahn_fertig()

func _autobahn_fertig() -> void:
	_welt._rechne_zufahrten()
	_welt.queue_redraw()
	_welt.baue_landschaft()
	_welt.speichern()

func _plan_paint_eins(k: Vector2i) -> void:
	if KREUZ_PREIS.has(_plan_tool):   # ein Antippen je Stelle
		if not _plan_painting or k != _prell_letzt:
			_prell_letzt = k
			_kreuz_tippen(k)
		_plan_painting = false
		return
	if _plan_tool.begins_with("wanderweg"):   # auch ueber die Berge, darum ohne die Pruefungen fuer gebaute Wege
		if _plan_tool == "wanderweg" and not _welt.wanderwege.has(k) and not _welt.wander_ok(k):
			return
		_male_bezahlt(k, _plan_tool)
		return
	var weg_art: bool = _plan_tool in ["strasse", "strasse_alt", "landstrasse", "parkplatz", "parkplatz_sand", "strasse_weg", "pfad", "pfad_asphalt", "pfad_weg", "radweg", "radweg_weg"]
	if _tile_belegt(k) and not (weg_art and _eigener_freier_grund(k)):
		_show_toast("Hier steht ein Gebäude oder Bauplatz. Straßen gehen nur auf freiem Boden oder auf deinem eigenen leeren Grund.")
		return
	if not _plan_tool.ends_with("_weg") and not _plan_tool in ["sperre", "prellbock", "signal", "zeichen", "umspann", "holzmast", "strommast"] and _ort_im_weg(k, _plan_tool):
		_show_toast("Hier ist ein Ort aus deinen Spielen. Zieh ihn zuerst mit „Verschieben“ weg.")
		_plan_painting = false
		return
	if _plan_tool == "pfad_asphalt" and _year() < 1990:
		_show_toast("Asphaltierte Fußwege gibt es erst ab dem Jahr 1990.")
		_plan_painting = false
		return
	if _plan_tool == "autobahn":
		_autobahn_bauen(k)
		return
	if _plan_tool == "auffahrt":
		_auffahrt_bauen(k)
		return
	if _plan_tool in ["strasse", "strasse_alt", "landstrasse"] and _welt.autobahn.betrifft(k):
		_durchlass_bauen(k)
		return
	if _plan_tool in ["bruecke", "strasse"] and _welt.boden.get(k, "gras") == "wasser" and not _welt.strassen.has(k):
		_bruecke_bauen(k)
		return
	if _plan_tool == "bruecke":
		_show_toast("Tippe auf den Fluss.")
		return
	if _plan_tool == "bach" and (_welt.ist_parkplatz(k) or _welt._ist_autobahn(k)):
		_show_toast("Unter Parkplatz und Autobahn geht kein Bach durch.")
		return
	if _plan_tool == "bach" and not _welt.kachel_gueltig(k) and _welt._gleis_zu.has(k) and not _welt.bach.has(k) and not _welt.bach_quert(k):
		_show_toast("Der Bach geht nur quer unter dem Gleis durch, nicht in der Kurve.")
		_plan_painting = false
		return
	if _plan_tool.begins_with("parkplatz") and _welt.bach.has(k):
		_show_toast("Hier fließt der Bach. Ein Parkplatz geht nur daneben.")
		return
	if _plan_tool.begins_with("parkplatz"):
		if _welt.schienen.has(k) or (_welt.bahn != null and (k.x == _welt.bahn.spalte or _welt.bahn.im_weg(k))):
			_show_toast("Hier liegt ein Gleis. Ein Parkplatz geht nur daneben.")
			return
		if _welt.boden.get(k, "gras") == "wasser":
			_show_toast("Im Fluss geht kein Parkplatz.")
			return
		if _welt.strassen.has(k) and not _welt.ist_parkplatz(k) and not _welt._doppelt(k):
			return   # beim Ziehen ueber eine Strasse bleibt die Strasse
	if stromnetz.WERKZEUG.has(_plan_tool):
		if not _plan_painting or k != _prell_letzt:
			_prell_letzt = k
			stromnetz.setzen(_plan_tool, k)
		_plan_painting = false
		return
	if _plan_tool == "zeichen":
		if not _plan_painting or k != _prell_letzt:
			_prell_letzt = k
			_zeichen_tippen(k)
		_plan_painting = false
		return
	if _plan_tool == "sperre":   # Antippen setzt sie, noch einmal antippen nimmt sie weg
		if not _plan_painting or k != _prell_letzt:
			_prell_letzt = k
			_sperre_tippen(k)
		_plan_painting = false
		return
	if _plan_tool == "signal":   # Antippen setzt es, noch einmal antippen stellt es um
		if not _plan_painting or k != _prell_letzt:
			_prell_letzt = k
			if _welt.signale.has(k):
				_stellwerk.stellen(k)
			else:
				_signal_setzen(k)
		_plan_painting = false
		return
	if _plan_tool == "prellbock":   # Antippen setzt ihn, noch einmal antippen nimmt ihn weg
		if not _plan_painting or k != _prell_letzt:
			_prell_letzt = k
			_prellbock_tippen(k)
		_plan_painting = false
		return
	if _plan_tool in ["gleis", "gleis_strom"] and _welt.strassen.has(k) and not _welt.schienen.has(k) and not _uebergang_malbar(k):
		_show_toast("Ein Bahnübergang geht nur im rechten Winkel über eine gerade Straße.")
		_plan_painting = false
		return
	if _plan_tool.begins_with("gleis") and _welt.bahn != null and (k.x == _welt.bahn.spalte or _welt.bahn.im_weg(k)):
		_show_toast("Hier liegt schon das große Gleis. Deine Schienen schließen daneben an.")
		return
	if _plan_tool in ["gleis", "gleis_strom"] and _gleis_zu_nah(k):
		_show_toast("Hier braucht jemand Ruhe: Züge sind laut. Zwischen Wohnhaus und Schienen bleibt ein Feld frei.")
		return
	# Schienen haengen immer am Netz (Wunsch des Nutzers 22.12.2026): neben dem grossen Gleis oder an einem eigenen
	if _plan_tool in ["gleis", "gleis_strom"] and not _welt.schienen.has(k) and not _gleis_anschluss(k):
		_show_toast("Schienen müssen ans Netz: Fang am großen Gleis, an deinen Schienen oder an den Gleisen vom Bahnhof an.")
		_plan_painting = false
		return
	if _plan_tool in ["strasse", "strasse_alt", "landstrasse"] and not _welt.strassen.has(k) and _welt.zu_nah_am_wasser(k):
		_show_toast("Straßen halten zwei Felder Abstand zum Wasser. Eigene Brücken gibt es ab 1990." if _year() < BRUECKE_AB else "Straßen halten zwei Felder Abstand zum Wasser. Näher geht es nur zu einer Brücke: Bau zuerst die Brücke.")
		return
	_male_bezahlt(k, _plan_tool, _plan_tool == "strasse")

# Malt ein Feld und kassiert dafuer. Liegt dort schon eines, kostet nur die Art aendern nichts (Oberleitung: der Unterschied).
# false = das Geld reicht nicht
func _male_bezahlt(k: Vector2i, werkzeug: String, neu_belag := false) -> bool:   # neu_belag: "Neue Strasse", gleich mit Asphalt
	if not werkzeug.ends_with("_weg") and not werkzeug in ["gras", "sperre", "signal", "prellbock", "wanderweg"] and gelaende.frage(k, 1):   # erst planieren
		return false
	if neu_belag and _welt.bahn_pflaster.has(k):   # hier bleibt es Pflaster, also auch nichts kassieren
		_show_toast("🚃 Wo die Straßenbahn fährt, bleibt das Pflaster.")
		neu_belag = false
	var preis: float = float(PLAN_PREIS.get(werkzeug, 0))
	match werkzeug:
		"landstrasse":
			if _welt.ist_land(k):
				preis = 0.0
		"strasse", "strasse_alt":
			if _welt.strassen.has(k) and not (neu_belag and not _welt.asphalt_hier(k)):
				preis = 0.0
		"parkplatz", "parkplatz_sand":
			if _welt.ist_parkplatz(k) and _welt.sandpark.has(k) == (werkzeug == "parkplatz_sand"):
				preis = 0.0
		"pfad":
			if _welt.wege.has(k):
				preis = 0.0
		"pfad_asphalt":
			if typeof(_welt.wege.get(k)) == TYPE_STRING:
				preis = 0.0
		"radweg":
			if _welt.radwege.has(k):
				preis = 0.0
		"wanderweg":
			if _welt.wanderwege.has(k):
				preis = 0.0
		"bach":
			if _welt.bach.has(k):
				preis = 0.0
		"gleis":
			if _welt.schienen.has(k):
				preis = 0.0
		"gleis_strom":
			if _welt.schienen.has(k):
				preis = 0.0 if int(_welt.schienen[k]) == 2 else preis - float(PLAN_PREIS["gleis"])
	if preis > 0.0 and not _money_ok(preis):
		_geld_fehlt(preis)
		_plan_painting = false
		return false
	var geaendert: bool = _welt.male(k, werkzeug)
	if neu_belag and _welt.strassen.has(k) and not _welt.asphalt_hier(k):
		_welt.asphalt_neu[k] = true
		_welt.queue_redraw()
		geaendert = true
	if geaendert and preis > 0.0:
		_plan_bezahlen(preis)
	return true

func _plan_bezahlen(preis: float) -> void:
	_pay(preis)
	if _plan_mode:
		_schritt_geld += preis   # "Zurueck" gibt es wieder
	if dash != null:
		dash.update_dashboard_ui()

var _prell_letzt := Vector2i(-9999, -9999)

# Prellbock am Gleisende setzen oder wegnehmen
func _ist_gleisende(k: Vector2i) -> bool:
	return _welt.schienen.has(k) and _welt._schienen_bild != null and _welt._schienen_bild.anschluesse(k).size() == 1

func _prellbock_knopf(k: Vector2i, knoepfe: Array) -> void:
	if _ist_gleisende(k) and not _welt.strassen.has(k):
		knoepfe.append(["⛔ Prellbock entfernen" if _welt._schienen_bild.hat_prellbock(k) else "⛔ Prellbock setzen", func(): _info_zu(); _prellbock_tippen(k)])

# Der Prellbock ragt im Bild ueber das letzte Gleisfeld hinaus: ein Tipp knapp daneben meint auch das Gleisende
func _prellbock_nah(k: Vector2i) -> Vector2i:
	if _welt._schienen_bild == null or _welt.schienen.has(k):
		return k
	for x in range(-1, 2):
		for y in range(-1, 2):
			var e := k + Vector2i(x, y)
			if _welt.schienen.has(e) and _welt._schienen_bild.hat_prellbock(e) and _welt.iso(Vector2(e) + Vector2(0.5, 0.5) - Vector2(_welt._schienen_bild.anschluesse(e)[0]) * 0.35).distance_to(_welt.iso(Vector2(k) + Vector2(0.5, 0.5))) < 75.0:
				return e
	return k

func _prellbock_tippen(k: Vector2i) -> void:
	k = _prellbock_nah(k)
	if not _ist_gleisende(k):
		_show_toast("Der Prellbock kommt an ein Gleisende: Tippe auf das letzte Stück deiner Schienen.")
		return
	if _welt.strassen.has(k):
		_show_toast("Hier fahren Autos übers Gleis. Bau das Gleis noch ein Feld weiter, dann steht dort ein Prellbock.")
		return
	if _welt._schienen_bild.hat_prellbock(k):
		_welt.prellbock[k] = false
		_show_toast("Prellbock entfernt.")
	else:
		_welt.prellbock.erase(k)
		_show_toast("⛔ Prellbock gesetzt. Er stoppt Wagen, bevor sie vom Gleis rollen.")
	_welt._schienen_bild.queue_redraw()
	_welt.speichern()

# Eigenes Signal setzen (Wunsch des Nutzers 29.12.2026), es steht zuerst auf Fahrt
func _signal_setzen(k: Vector2i) -> void:
	var warum: String = _stellwerk.sperre(k)
	if warum != "":
		_show_toast(warum)
		return
	var preis: float = float(PLAN_PREIS["signal"])
	if not _money_ok(preis):
		_geld_fehlt(preis)
		return
	_plan_bezahlen(preis)
	_welt.signale[k] = true
	_stellwerk.zeigen()
	_welt.speichern()
	_show_toast(_stellwerk.VON_SELBST if k == _schienenzug.signal_k else "🟢 Signal steht auf Fahrt. Tippe darauf, dann hält der Zug davor.")

func _signal_knoepfe(k: Vector2i, knoepfe: Array) -> void:
	if _welt.signale.has(k):
		var auf: String = "🟢 Signal auf Fahrt stellen" if k != _schienenzug.signal_k else "🔴 Signal stellt sich wieder selbst"
		knoepfe.append(["🔴 Signal auf Halt stellen" if _welt.signale[k] else auf, func(): _info_zu(); _stellwerk.stellen(k)])
		knoepfe.append(["🗑️ Signal entfernen", func(): _info_zu(); _welt.signale.erase(k); _stellwerk.zeigen(); _welt.speichern()])
	elif _stellwerk.sperre(k) == "":
		knoepfe.append(["🔴 Signal setzen (%d €)" % int(PLAN_PREIS["signal"]), func(): _info_zu(); _signal_setzen(k)])

func _zeichen_tippen(k: Vector2i) -> void:
	_info_zu()
	var l: Array = []
	regeln.knoepfe(k, l, _zeiger_pos())
	if l.is_empty() or _welt.boden.get(k, "gras") == "wasser":
		_show_toast("Tipp auf eine Kreuzung, eine Straße oder einen Weg.")
	else:
		l[0][1].call()

# Strassensperre setzen oder wegnehmen (Wunsch des Nutzers 27.12.2026)
func _sperre_tippen(k: Vector2i) -> void:
	if _welt.sperren.has(k):
		_welt.sperren.erase(k)
		_show_toast("Straßensperre entfernt.")
	elif not _sperre_geht(k):
		_show_toast("Die Sperre kommt auf ein gerades Stück Straße, nicht auf Kreuzung, Brücke, Autobahn oder Bahnübergang.")
		return
	else:
		_welt.sperren[k] = true
		_show_toast("🚧 Straße gesperrt: Autos drehen hier um, Leute und Räder kommen vorbei.")
	_welt.verkehr.sperren_setzen()
	_welt.speichern()

func _sperre_geht(k: Vector2i) -> bool:
	if not _welt.strassen.has(k) or _welt.ist_parkplatz(k) or _welt._ist_autobahn(k) or _welt.schienen.has(k) or _welt.boden.get(k, "gras") == "wasser" or (_welt.bahn != null and k.x == _welt.bahn.spalte):
		return false
	var arme: Array = _welt.verkehr.strassen_arme(k)
	return arme.size() == 1 or arme.size() == 2 and arme[0] == -arme[1]

# Eine Strasse quert man nur gerade: quer zur Fahrtrichtung d geht die Strasse, laengs nicht
func _uebergang_passt(t: Vector2i, d: Vector2i) -> bool:
	if d.x != 0 and d.y != 0:
		return false
	if _welt.ist_parkplatz(t) or str(_welt.strassen.get(t)) == "bruecke":
		return false
	var q := Vector2i(d.y, d.x)
	return not _welt.verbunden(t, d) and not _welt.verbunden(t, -d) and (_welt.verbunden(t, q) or _welt.verbunden(t, -q))

# Beim Malen: das Gleis muss von der Seite kommen, also neben der Strasse schon liegen
func _uebergang_malbar(k: Vector2i) -> bool:
	return [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].any(func(d): return (_welt.schienen.has(k - d) or (_welt.bahn != null and (k - d).x == _welt.bahn.spalte)) and _uebergang_passt(k, d))

func _gleis_anschluss(k: Vector2i) -> bool:
	if _welt.bahn != null and absi(k.x - _welt.bahn.spalte) == 1:
		return true
	if _welt.bahnhof_richtung(k) != Vector2i.ZERO:
		return true
	return [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].any(func(d): return _welt.schienen.has(k + d)) or not _welt.schraeg_von("gleis", k).is_empty()

var _grund_druck := Vector2(-999, -999)   # wo der Finger beim Grundstueck-Waehlen aufgesetzt hat

func _plan_input(event: InputEvent) -> bool:
	# true = Ereignis wurde vom Planungsmodus verarbeitet
	var mp: Vector2 = _zeiger_pos()
	if event is InputEventMouseButton and event.pressed and not (_fertig_fenster != null and _fertig_fenster.visible and _fertig_fenster.get_global_rect().has_point(mp)):
		_schritt_getan = true
	if _plan_box != null and _plan_box.get_global_rect().has_point(mp):
		return false
	if _info_box != null and _info_box.visible and _info_box.get_global_rect().has_point(mp):
		return false   # Klick im Stueck-Fenster malt nichts darunter
	if _fertig_fenster != null and _fertig_fenster.visible and _plan_grab.is_empty() and _fertig_fenster.get_global_rect().has_point(mp):
		return false   # Klick auf "Fertig" oder "Zurueck" greift kein Gebaeude
	if _plan_tool == "hand":
		_welt.markiere(Vector2i(-9999, -9999))
		return false   # linke Maustaste schiebt die Karte wie sonst
	if _plan_tool.begins_with("aendern_"):   # Ziehen schiebt die Karte, Antippen oeffnet das Fenster zum Stueck
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var ab := event as InputEventMouseButton
			if ab.pressed:
				_grund_druck = ab.position
			elif _grund_druck.distance_to(ab.position) < 14.0:
				_dragging = false
				_aendern_tippen(_plan_tile_at_mouse(), ab.position)
				return true
		return false
	if _plan_tool == "grund":   # Ziehen schiebt die Karte, kurzes Antippen waehlt die Stelle (Wunsch des Nutzers)
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var gb := event as InputEventMouseButton
			if gb.pressed:
				_grund_druck = gb.position
			elif _grund_druck.distance_to(gb.position) < 14.0:
				_dragging = false
				antrag.tippen(antrag.ecke(_plan_tile_at_mouse()))
				return true
		elif event is InputEventMouseMotion:
			_plan_vorschau(_plan_tile_at_mouse())
		return false
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if _plan_objekt_werkzeug():
				# Am Handy: Wischen schiebt die Karte, erst kurz Festhalten hebt etwas auf (Wunsch des Nutzers 2.1.2027)
				if _plan_tool == "bewegen" and mb.pressed and _touch_letzt:
					_greif_warte = {"ort": mb.position, "zeit": Time.get_ticks_msec()}
					_plan_grab = {}
					return false
				_greif_warte = {}
				if mb.pressed:
					_plan_press(_plan_tile_at_mouse())
				# Beim Verschieben nichts gegriffen: dann schiebt der Finger die Karte (Wunsch des Nutzers 2.1.2027)
				if _plan_tool == "bewegen" and _plan_grab.is_empty():
					return false
				if not mb.pressed:
					_plan_release(_plan_tile_at_mouse())
				return true
			_plan_painting = mb.pressed
			if mb.pressed:
				_info_zu()
				_plan_last = Vector2i(-9999, -9999)
				_plan_paint(_plan_tile_at_mouse())
			else:
				_welt.speichern()
				_baumenue_nach_strich(mb.position)
			return true
		if mb.button_index == MOUSE_BUTTON_RIGHT or mb.button_index == MOUSE_BUTTON_MIDDLE:
			_dragging = mb.pressed
			_drag_moved = 99.0
			return true
	elif event is InputEventMouseMotion:
		var k := _plan_tile_at_mouse()
		_plan_vorschau(k)
		if _plan_painting:
			_plan_paint(k)
			return true
	return false

var _finger: Dictionary = {}   # Touch-Index -> Position
var _pinch_dist: float = 0.0

# Zwei Finger: zoomen (Abstand) und die Karte schieben (Mitte). Gibt true zurueck, wenn verarbeitet.
func _touch_input(event: InputEvent) -> bool:
	if event is InputEventMagnifyGesture:
		_set_zoom(_zoom * (event as InputEventMagnifyGesture).factor)
		return true
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			_finger[t.index] = t.position
		else:
			_finger.erase(t.index)
		_pinch_dist = 0.0
		if _finger.size() >= 2:
			_dragging = false
		return _finger.size() >= 2
	if event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		_finger[d.index] = d.position
		if _finger.size() >= 2:
			var ps: Array = _finger.values()
			var dist: float = (ps[0] as Vector2).distance_to(ps[1])
			if _pinch_dist > 0.0 and dist > 0.0:
				_set_zoom(_zoom * dist / _pinch_dist)
			_pinch_dist = dist
			_schiebe(d.relative / 2.0)
			return true
	return false

# Mit dem Finger oeffnet erst das zweite Antippen das Gebaeude-Fenster (sonst oeffnet jedes Wischen eines)
var _touch_letzt: bool = false
var _tipp_id: String = ""
var _klick_zeit: int = -9999
var _druck: Dictionary = {}   # gedrueckt halten: {"zeit", "ort"}
const LANG_DRUECKEN := 550    # Millisekunden: so lange halten wirkt wie ein Doppelklick

# Liegt hier ein Knopf, eine Leiste oder ein Fenster ueber der Karte? Sonst oeffnet laengeres Druecken
# auf „Labor“ das Grundstueck, das unsichtbar darunter liegt (25.12.2026)
func _auf_bedienung(ort: Vector2, ab: Node) -> bool:
	for c in ab.get_children():
		if c == _karten_ebene or c == _eintritt_ebene or c == _welt or (c is CanvasItem and not c.visible) or (c is CanvasLayer and not c.visible):
			continue
		if (c == _clock or ((c is BaseButton or c is PanelContainer) and c.mouse_filter != Control.MOUSE_FILTER_IGNORE)) and c.get_global_rect().has_point(ort):
			return true
		if _auf_bedienung(ort, c):
			return true
	return false

# Langes Druecken (am Handy viel leichter als ein Doppeltipp): oeffnet Container, Baeume und Gebaeude
# Laeuft ein Spiel vom Auftragsbrett, ist die Karte dahinter aus: kein Haus, keine Strasse, keine Tuer geht auf (Wunsch des Nutzers 28.12.2026)
func _spiel_an() -> bool:
	return auftraege._spiel != "" and not _plan_mode

func _lang_pruefen() -> void:
	if _spiel_an():
		_druck = {}
	if _druck.is_empty() or Time.get_ticks_msec() - int(_druck["zeit"]) < LANG_DRUECKEN:
		return
	var ort: Vector2 = _druck["ort"]
	_druck = {}
	if _plan_mode:   # im Planmodus: lange auf Strasse, Weg oder Gleis druecken waehlt das Stueck (Kurve, Weiche ...)
		var art: String = _plan_stueck_art(ort)
		if art != "" and _confirm_layer == null:
			_plan_painting = false
			_dragging = false
			_stueck_fenster(_welt.kachel_bei((ort - _offset) / _scale), art, Vector2i.ZERO, ort)
		return
	if _confirm_layer != null or _einst_layer != null or (_info_box != null and _info_box.get_global_rect().has_point(ort)):
		return
	_dragging = false
	_zeiger_letzt = ort
	var box: int = _box_unter_maus(true)
	var haus: Dictionary = {} if box >= 0 else _obj_unter_maus()
	if not haus.is_empty() and _knopf_trifft(haus, _buttons[haus["id"]], ort):
		_lang_offen = String(haus["id"])
		_open(_lang_offen)
	else:
		_objekt_info(_welt.kachel_bei((ort - _offset) / _scale), ort, box)
# Welches Stueck liegt unter dem Finger, und darf langes Druecken im Planmodus dort das Stueck-Fenster oeffnen?
# Nur mit Werkzeugen, die beim Druecken nichts kaputt machen (Wunsch des Nutzers 22.12.2026)
const PLAN_LANG_WERKZEUG := ["hand", "bewegen", "strasse", "strasse_alt", "landstrasse", "pfad", "pfad_asphalt", "radweg", "gleis", "gleis_strom"]

func _plan_stueck_art(ort: Vector2) -> String:
	if not _plan_tool in PLAN_LANG_WERKZEUG:
		return ""
	var k: Vector2i = _welt.kachel_bei((ort - _offset) / _scale)
	if _welt.schienen.has(k):
		return "gleis"
	if _welt.strassen.has(k) and not _welt._ist_autobahn(k) and not _welt.ist_parkplatz(k) and _welt.boden.get(k, "gras") != "wasser":
		return "strasse"
	if _welt.radwege.has(k):
		return "radweg"
	if _welt.wege.has(k):
		return "pfad"
	return ""

var _lang_offen: String = ""   # nach dem langen Druecken oeffnet das Loslassen das Haus nicht noch einmal
var _klick_ort := Vector2.ZERO
var _kraft_druck: String = ""   # Krafthaus, Mauer oder Umspannstation unter dem Finger
var _tipp_zeit: int = 0

func _antippen(oid: String) -> void:
	if _spiel_an():
		return
	if _lang_offen == oid:   # schon durch langes Druecken geoeffnet
		_lang_offen = ""
		return
	_lang_offen = ""
	if _touch_letzt:
		var jetzt: int = Time.get_ticks_msec()
		if _tipp_id != oid or jetzt - _tipp_zeit > 8000:   # Zeit zum Lesen lassen (vorher 0,6 s: wer erst las, kam nie hinein)
			_tipp_id = oid
			_tipp_zeit = jetzt
			var o: Dictionary = _find(oid)
			if not o.is_empty():
				var nm: String = String(o["name"])
				if NEW_BUILDINGS.has(String(o["type"])) and nm.begins_with("Vierfeld"):   # gebaut auf einem Startfeld: Name des Gebaeudes
					nm = String(NEW_BUILDINGS[o["type"]][0])
				_show_toast("%s: Tippe noch einmal, dann öffnet sich das Fenster." % nm)
			return
		_tipp_id = ""
		_toast.visible = false   # "Tippe noch einmal" hat ausgedient und wuerde den Titel verdecken
	_open(oid)

# Wer die Karte schiebt oder mit zwei Fingern zoomt, tippt nichts an: Das Haus wandert unter dem Finger mit,
# darum zaehlte das Loslassen sonst als Antippen (Wunsch des Nutzers 24.12.2026)
const WISCH_AB := 12.0   # so weit darf der Finger beim Tippen wackeln
var _wisch_start := Vector2.ZERO
var _wisch_unten: bool = false

func _wisch_pruefen(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_wisch_unten = event.pressed
		_wisch_start = event.position
		if event.pressed:
			_lang_offen = ""
		return
	var zwei: bool = event is InputEventScreenTouch and event.pressed and event.index > 0
	if not zwei and not (_wisch_unten and event is InputEventMouseMotion and event.position.distance_to(_wisch_start) > WISCH_AB):
		return
	_wisch_unten = false
	_druck = {}              # kein langes Druecken
	_klick_zeit = -9999      # zwei schnelle Wischer sind kein Doppeltipp
	_klicks_abbrechen()
	if zwei:   # der zweite Finger drueckt erst nach diesem Ereignis auf ein Haus
		_klicks_abbrechen.call_deferred()

func _klicks_abbrechen() -> void:
	for ebene in [_karten_ebene, _eintritt_ebene]:   # Knoepfe auf der Karte und Tuerknoepfe
		if ebene != null:
			ebene.propagate_notification(Control.NOTIFICATION_SCROLL_BEGIN)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_touch_letzt = event.device == InputEvent.DEVICE_ID_EMULATION
	elif event is InputEventScreenTouch and event.pressed:
		_touch_letzt = true
	if event is InputEventMouse or event is InputEventScreenTouch or event is InputEventScreenDrag:
		_zeiger_letzt = event.position
	if _ki != null and (event is InputEventMouseButton or event is InputEventKey):
		_ki.aktiv()
	if event is InputEventMouseMotion and _schild != null and _schild.visible:
		_schild_setzen(event.position)
	elif event is InputEventMouseButton and _schild != null:
		_schild.visible = false
	_wisch_pruefen(event)
	if _touch_input(event):
		return
	# Loslassen beim Verschieben zaehlt immer, auch ueber Fenstern und Leisten (sonst bleibt das Gebaeude haengen und springt zurueck)
	if _plan_mode and not _plan_grab.is_empty() and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_plan_release(_plan_tile_at_mouse())
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		var m := DisplayServer.window_get_mode()
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if m == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	# Beim Antippen ist die gemerkte Mausposition noch die alte, darum die Stelle aus dem Ereignis nehmen
	var zeiger: Vector2 = event.position if event is InputEventMouse else get_viewport().get_mouse_position()
	if _popup != null and _popup.visible and _popup.get_global_rect().has_point(zeiger):
		return
	for fenster in [_katalog, _shop_panel, _sel_win, projekte.fenster]:
		if fenster != null and fenster.visible and fenster.get_global_rect().has_point(zeiger):
			if event is InputEventMouseButton and not event.pressed:
				_dragging = false
			return
	if _confirm_layer != null or _einst_layer != null or einfuehrung.offen():   # Fenster offen: Klicks gehoeren nicht der Karte
		return
	var links: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	var doppelt := false
	if links and _auf_bedienung(zeiger, _area):   # Knopf, Leiste oder Fenster: nichts auf der Karte darunter oeffnen
		_druck = {}
		_klick_zeit = -9999
		links = false
	if links:   # selbst gezaehlt: nicht jedes Geraet meldet den Doppeltipp
		_fertig_warte.clear()   # Max tippt selbst: keine Rundfahrt mehr zu fertigen Gebaeuden (Wunsch des Nutzers 22.12.2026)
		doppelt = event.double_click or (Time.get_ticks_msec() - _klick_zeit < 500 and zeiger.distance_to(_klick_ort) < 24.0)
		_klick_zeit = -9999 if doppelt else Time.get_ticks_msec()
		_klick_ort = zeiger
		_druck = {"zeit": Time.get_ticks_msec(), "ort": zeiger} if (not _plan_mode or _plan_stueck_art(zeiger) != "") and not doppelt else {}
	elif event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_druck = {}
	elif not _druck.is_empty() and (event is InputEventMouseMotion or event is InputEventScreenDrag) and event.position.distance_to(_druck["ort"]) > 12.0:
		_druck = {}   # wer wischt, will die Karte schieben
	if _info_box != null and not _info_fest and event is InputEventMouseButton and event.pressed and not doppelt and not _info_box.get_global_rect().has_point(zeiger):
		_info_zu()
	if not _plan_mode and not _spiel_an() and links and zeiger.y < get_viewport().get_visible_rect().size.y - _hand_height() and not (_info_box != null and _info_box.get_global_rect().has_point(zeiger)):
		var signal_k: Vector2i = _stellwerk.unter((zeiger - _offset) / _scale) if _stellwerk != null else Vector2i(-9999, -9999)
		if _welt.signale.has(signal_k):   # ein Tipp auf das Signal stellt es um
			_klick_zeit = -9999
			_druck = {}
			get_viewport().set_input_as_handled()
			_stellwerk.stellen(signal_k)
			return
		if _stellwerk != null and _stellwerk.weichen != null and is_instance_valid(_stellwerk.weichen) and _stellwerk.weichen.unter((zeiger - _offset) / _scale):   # die Tafel an der Weiche genauso
			_klick_zeit = -9999
			_druck = {}
			get_viewport().set_input_as_handled()
			_weiche_umstellen()
			return
		var kraft: String = _welt.hochalm.unter((zeiger - _offset) / _scale) if _welt.hochalm != null else ""
		if kraft == "" and _welt.strom != null and _welt.strom.unter((zeiger - _offset) / _scale):
			kraft = "station"
		elif kraft == "" and _welt.strom != null:
			var mast: int = _welt.strom.teil_bei((zeiger - _offset) / _scale)
			if mast >= 0 and (_obj_unter_maus().is_empty() or doppelt):   # ein Haus davor geht vor
				kraft = "netz_%d" % mast
		if kraft != "":
			doppelt = false
			_druck = {}
		_kraft_druck = kraft   # erst beim Loslassen, sonst geht das Fenster beim Schieben der Karte auf
		var box: int = -1 if kraft != "" else _box_unter_maus(doppelt)   # ein einzelner Tipp durch die Baumkrone oeffnet weiter das Haus
		if box >= 0:
			get_viewport().set_input_as_handled()   # der Klick gilt der Box, nicht dem Haus dahinter
		var haus: Dictionary = {} if box >= 0 else _obj_unter_maus()
		if doppelt and (haus.is_empty() or not _knopf_trifft(haus, _buttons[haus["id"]], zeiger)):   # ein Haus davor hat Vorrang
			_objekt_info(_welt.kachel_bei((zeiger - _offset) / _scale), zeiger, box)
	if _kraft_druck != "" and event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if zeiger.distance_to(_klick_ort) < WISCH_AB and not _plan_mode and not _spiel_an():
			_kraftwerk_info(_kraft_druck, zeiger)
		_kraft_druck = ""
	# Rechtsklick (ohne zu schieben) auf Strasse, Weg oder Gleis: Fenster mit den Stuecken
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		if event.pressed:
			_rechts_ort = zeiger
		elif not _spiel_an() and zeiger.distance_to(_rechts_ort) < 8.0 and zeiger.y < get_viewport().get_visible_rect().size.y - _hand_height():
			var kr: Vector2i = _welt.kachel_bei((zeiger - _offset) / _scale)
			if _welt.strassen.has(kr) or _welt.wege.has(kr) or _welt.radwege.has(kr) or _welt.schienen.has(kr):
				_objekt_info(kr, zeiger)
	if _plan_mode and _plan_input(event):
		if event is InputEventMouseButton:
			return
		if not (event is InputEventMouseMotion and _dragging):
			return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_set_zoom(_zoom + 0.23)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_set_zoom(_zoom - 0.23)
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			# Wer an einem Fenster oder einer Leiste zieht, schiebt nicht die Karte mit (Wunsch des Nutzers 1.1.2027)
			_dragging = mb.pressed and not _auf_bedienung(zeiger, _area)
			_drag_moved = 0.0
	elif event is InputEventMouseMotion and _dragging:
		var rel: Vector2 = (event as InputEventMouseMotion).relative
		_drag_moved += rel.length()
		if _drag_moved > 8.0:
			_schiebe(rel)

const MONATE := ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"]

# Uhr angetippt: Datum, Rest des Jahres, CO2-Soll und "Jahr ueberspringen" (Wunsch des Nutzers 27.12.2026)
# Wie schnell die Zeit laeuft (Wunsch des Nutzers 1.1.2027): Normal ist das fruehere "Langsam" und gratis, "Schneller"
# das fruehere Normal und "Ganz schnell" doppelt so schnell kosten AI-Coins je Spieljahr. Bezahlte Tage bleiben erhalten,
# wenn Max zurueckschaltet. Im Spielstand: _ki_gesagt["tempo"] (Stufe) und "tempo_rest" (Stufe -> Spieltage)
const MONATSLAENGE := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
const ZEIT_STUFEN := [["Normal", 0.5, 0], ["Schneller", 1.0, 10], ["Ganz schnell", 2.0, 20]]
var zeit_faktor := 0.5

func _zeit_rest(i: int) -> float:
	return float((_ki_gesagt.get("tempo_rest", {}) as Dictionary).get(str(i), 0.0))

func _zeit_stufe() -> int:
	var i: int = int(_ki_gesagt.get("tempo", 0))
	return i if i > 0 and i < ZEIT_STUFEN.size() and _zeit_rest(i) > 0.0 else 0

# false = zu wenig AI-Coins
func _zeit_setzen(i: int) -> bool:
	if i > 0 and _zeit_rest(i) <= 0.0:
		if not aicoins.zahle(int(ZEIT_STUFEN[i][2])):
			return false
		var rest: Dictionary = _ki_gesagt.get("tempo_rest", {})
		rest[str(i)] = float(DAYS_PER_YEAR)
		_ki_gesagt["tempo_rest"] = rest
	_ki_gesagt["tempo"] = i
	zeit_faktor = float(ZEIT_STUFEN[i][1])
	_clock.queue_redraw()
	_save_game()
	return true

# Im Takt: die bezahlten Tage verbrauchen
func _zeit_verbrauchen(tage: float) -> void:
	var i: int = _zeit_stufe()
	if i == 0:
		return
	var rest: Dictionary = _ki_gesagt["tempo_rest"]
	rest[str(i)] = float(rest[str(i)]) - tage
	if float(rest[str(i)]) <= 0.0:
		_ki_gesagt["tempo"] = 0
		_show_toast("⏩ Dein schnelles Jahr ist um. Die Zeit läuft wieder normal. Tipp auf die Uhr, wenn du wieder schneller willst.")

func _zeit_wahl() -> Control:
	var reihe := HFlowContainer.new()
	reihe.add_theme_constant_override("h_separation", 8)
	var l := Label.new()
	l.text = "Die Zeit läuft:"
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", Color(0.15, 0.1, 0.05))
	reihe.add_child(l)
	var knoepfe: Array = []
	var info := Label.new()
	info.add_theme_font_size_override("font_size", 15)
	info.add_theme_color_override("font_color", Color(0.35, 0.25, 0.12))
	var faerben := func():
		for i in knoepfe.size():
			var an: bool = _zeit_stufe() == i
			var st := StyleBoxFlat.new()
			st.bg_color = Color(0.25, 0.52, 0.3) if an else Color(0.8, 0.73, 0.58)
			st.set_corner_radius_all(8)
			st.set_content_margin_all(8)
			for n in ["normal", "hover", "pressed"]:
				knoepfe[i].add_theme_stylebox_override(n, st)
			for n in ["font_color", "font_hover_color", "font_pressed_color"]:
				knoepfe[i].add_theme_color_override(n, Color.WHITE if an else Color(0.2, 0.13, 0.06))
			var preis: int = int(ZEIT_STUFEN[i][2])
			knoepfe[i].text = tr(ZEIT_STUFEN[i][0]) + ("" if preis == 0 or _zeit_rest(i) > 0.0 else " · %d ⚡" % preis)
		var s: int = _zeit_stufe()
		info.text = tr("Noch %d Tage bezahlt.") % ceili(_zeit_rest(s)) if s > 0 else tr("Schneller kostet AI-Coins und gilt ein Spieljahr.")
	for i in ZEIT_STUFEN.size():
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 17)
		b.pressed.connect(func():
			var ging: bool = _zeit_setzen(i)
			faerben.call()
			if not ging:
				info.text = tr("Dir fehlen %d AI-Coins.") % (int(ZEIT_STUFEN[i][2]) - aicoins.coins))
		knoepfe.append(b)
		reihe.add_child(b)
	reihe.add_child(info)
	faerben.call()
	return reihe

func _uhr_fenster() -> void:
	if _ended or _plan_mode or dash == null:
		return
	var jahr: int = _year()
	var tage := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	var tag: int = clampi(int(_days_done), 0, 364)
	var rest: int = 365 - tag
	var mon := 0
	while tag >= tage[mon]:
		tag -= tage[mon]
		mon += 1
	var zeilen: Array = [
		"Heute ist der letzte Tag im Jahr." if rest == 1 else "Das Jahr hat noch %d Tage." % rest,
		"CO2 jetzt: %d t, höchstens: %d t" % [int(ceil(float(dash.current_co2))), int(_plan_target())],
		"🏆 Alle Ziele heute geschafft: %s Punkte." % ziel.RanglisteScript.zahl(ziel.punkte_jetzt()),
		"Du hast %d AI-Coins." % aicoins.coins]
	var projekt: String = auftraege.stadt.nach_sprung(int((_monat_tage + DAYS_PER_YEAR - _days_done) / TAGE_MONAT + 0.01))
	if projekt != "":
		zeilen.append("⏩ " + tr(projekt))
	_confirm_buy("\n".join(zeilen.map(func(z): return tr(z))), "", func():
		if not _ended and _year() == jahr and aicoins.zahle(aicoins.SPRUNG):   # sagt sonst, wie viele fehlen
			auftraege.stadt.springe(_next_year), "📅 %d. %s %d" % [tag + 1, tr(MONATE[mon]), jahr], "⏩ Jahr überspringen (%d ⚡)" % aicoins.SPRUNG)
	var box: Array = _confirm_layer.find_children("*", "VBoxContainer", true, false)
	var wahl: Control = _zeit_wahl()
	box[0].add_child(wahl)
	box[0].move_child(wahl, 2)
	for b in _confirm_layer.find_children("*", "Button", true, false):
		if wahl.is_ancestor_of(b):
			continue
		if b.text == "Abbrechen":
			b.text = "Schließen"
		elif aicoins.coins < aicoins.SPRUNG:   # zu wenig: rot, ein Klick sagt, wie viele fehlen
			for fn in ["font_color", "font_hover_color", "font_pressed_color"]:
				b.add_theme_color_override(fn, Color(1.0, 0.5, 0.42))

var _toast_bild := -1      # in diesem Bild kam die letzte Meldung
var _toast_info := ""

func _show_toast(text: String) -> void:
	_toast_bild = Engine.get_process_frames()
	_toast_info = text
	text = Stadt.t(text)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var schrift: Font = _toast_text.get_theme_font("font")
	var breit: float = schrift.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	_toast_text.text = text
	_toast_text.custom_minimum_size = Vector2(clampf(breit + 6.0, 160.0, minf(vp.x - 80.0, 480.0)), 0)
	_toast_stelle()
	_toast_stelle.call_deferred()   # die Hoehe stimmt erst nach dem Umbrechen
	# Farbe des Randes: Warnung orange, sonst gruen
	(_toast.get_theme_stylebox("panel") as StyleBoxFlat).border_color = Color(0.9, 0.5, 0.12) if text.begins_with("⚠") or text.begins_with("Achtung") or text.begins_with("Zu wenig") or text.contains("reicht dein Geld") or text.begins_with("Dir fehlt") else Color(0.3, 0.55, 0.25)
	if _toast_tw != null:
		_toast_tw.kill()
	_toast.modulate = Color(1, 1, 1, 0)
	_toast.visible = true
	_toast_tw = create_tween()
	_toast_tw.tween_property(_toast, "modulate:a", 1.0, 0.2)
	_toast_tw.tween_interval(clampf(4.0 + text.length() / 18.0, 5.0, 16.0))   # langer Text bleibt laenger stehen
	_toast_tw.tween_property(_toast, "modulate:a", 0.0, 0.8)
	_toast_tw.tween_callback(_toast.hide)

var sim_leiste: float = 0.0   # Hoehe der Simulations-Leiste oben (Simulation.gd)

func _toast_stelle() -> void:
	_toast.reset_size()
	var oben: float = 12.0
	if _zoom_box != null and _zoom_box.visible:   # unter die Knoepfe, nicht darueber
		oben = _zoom_box.get_global_rect().end.y + 8.0
	if _rund_box != null and _rund_box.is_visible_in_tree() and aicoins.knopf.visible:
		oben = maxf(oben, aicoins.knopf.get_global_rect().end.y + 8.0)
	oben = maxf(oben, sim_leiste + 8.0)   # waehrend der Simulation unter deren Leiste
	if _plan_mode and _fertig_fenster != null and _fertig_fenster.visible:   # unter das Band beim Aendern
		oben = maxf(oben, _fertig_fenster.size.y + 8.0)
	_toast.position = Vector2((get_viewport().get_visible_rect().size.x - _toast.size.x) / 2.0, oben)
	_zieh_toast.anwenden()

# Mehr Einwohner = mehr Umsatz, aber nicht unbegrenzt: viermal so viele Leute bringen doppelt so viel
# Jedes Jahrzehnt verdient Max deutlich mehr: gilt fuer alles, was hereinkommt
const DEKADE_GEWINN := {1980: 1.0, 1990: 1.0, 2000: 1.3, 2010: 1.3, 2020: 1.3, 2030: 1.3}
# Neubauten kosten mehr, je spaeter sie erfunden wurden. So bleibt das Geld knapp,
# obwohl mit jedem Gebaeude jeden Monat mehr hereinkommt (Rechnung: docs/wirtschaft.md)
const DEKADE_PREIS := {1980: 1.0, 1990: 3.0, 2000: 6.0, 2010: 6.0, 2020: 7.0, 2030: 8.0}   # 20.12.2026 gesenkt (Nutzer: Preise fast zu hoch; vorher 5, 13, 6,5, 9, 10,5)
# Ein Gebaeude, das Geld bringt, bringt im Jahr mindestens so viel vom Baupreis (Wunsch des Nutzers: 10 bis 30 %)
const ERTRAG_MIN := 0.10
const ERTRAG_MAX := 0.30   # mehr bringt ein normales Gebaeude im Jahr nicht (Wunsch des Nutzers: 0 bis 30 %)

func _grund_bauwert(t: String) -> float:
	if t in treff.HAEUSER:
		return float(NEW_BUILDINGS[t][1])
	# Ohne Jahrzehnt-Aufschlag: das kleine Labor und die grosse Recyclinganlage (fest 50.000, Wunsch des Nutzers 26.12.2026)
	var f: float = 1.0 if t in ["maxlabor", "muelltrennung"] else float(DEKADE_PREIS[clampi(int(BUILD_YEAR.get(t, 1980)) / 10 * 10, 1980, 2030)])
	if WOHNPLAETZE.has(t) and int(BUILD_YEAR.get(t, 1980)) / 10 * 10 == 1990:
		f = 1.0   # Wohnbloecke haben schon ihren eigenen Aufschlag
	return float(NEW_BUILDINGS[t][1]) * f

func gewinn_faktor() -> float:
	return float(DEKADE_GEWINN[clampi(_year() / 10 * 10, 1980, 2030)])

func umsatz_faktor() -> float:
	return sqrt(population / START_POP) * gewinn_faktor()

# Jede Ausbaustufe bringt die Haelfte der Grundeinnahmen dazu
func stufen_faktor(stufe: int) -> float:
	return 1.0 + 0.5 * maxi(0, stufe - 1)

# Grundeinnahmen im Jahr; in seiner Studentenbude wohnt Max selbst, die bringt nichts
func _einnahme_jahr(o: Dictionary) -> float:
	if o["id"] == MAX_HOME:
		return BUDE_EINNAHME if bude == "gekauft" else 0.0
	if o["type"] in PRIVAT:   # das alte Haus vermietet Max, sobald er ins neue zieht
		return 0.0 if String(o["id"]) == _heim_id() else 3000.0
	var grund: float = float(o["price"]) * float(WERK_ERTRAG[o["type"]]) if WERK_ERTRAG.has(o["type"]) else float(INCOME.get(o["type"], 0.0))
	if o["type"] in treff.HAEUSER:
		return grund * treff.wert_mal(o) * stufen_faktor(int(o["level"]))
	if BEWOHNER_ANTEIL.has(o["id"]) and o["type"] in ["wohn", "umgebaut"]:   # Miete je Bewohner (Stand 1980, waechst mit umsatz_faktor)
		grund = START_POP * float(BEWOHNER_ANTEIL[o["id"]]) / 100.0 * _miete_kopf(o) * 12.0
	if NEW_BUILDINGS.has(o["type"]) and float(INCOME.get(o["type"], 0.0)) > 0.0 and not WERK_ERTRAG.has(o["type"]):
		# Normale Gebaeude: im Jahr 12 bis 30 % ihres Baupreises (mit Ausbau), nach Einwohnern und Stufe gerechnet.
		# Alle Aufrufer nehmen das noch mal umsatz_faktor(), darum hier wieder geteilt.
		var u: float = maxf(0.01, umsatz_faktor())
		var wert: float = _grund_bauwert(o["type"]) * stufen_faktor(int(o["level"]))
		return clampf(grund * stufen_faktor(int(o["level"])) * u, ERTRAG_MIN * wert, ERTRAG_MAX * wert) / u * (gelaende.HANG if gelaende.am_hang(o) else 1.0) * (turbine.preis_mal() if o["type"] in turbine.WASSER else 1.0)
	return grund * stufen_faktor(int(o["level"]))

# Was im Monat je Bewohner uebrig bleibt, nach Reparaturen und Heizung: alte Haeuser verheizen viel
func _miete_kopf(o: Dictionary) -> float:
	return 0.8 if o["type"] == "wohn" else 1.6

func _year_income() -> float:
	# Mehr Einwohner = mehr Umsatz
	var mult: float = umsatz_faktor()
	var sum: float = 0.0   # Lohn und Lebenshaltung laufen monatlich (siehe _monatsabrechnung)
	for o in objs:
		if o["owner"] == "player" and not MaterialScript.FABRIKEN.has(o["type"]):   # Fabriken: siehe Material.gd
			sum += _einnahme_jahr(o) * mult
	return sum

# Beste erforschte Produkt fuer umgebaute (saubere) Betriebe
func _best_green_product() -> String:
	var best := "stahl"
	for pid in PRODUCT_ORDER:
		if pid in researched:
			best = pid
	return best

# Was ein altes oder umgebautes Werk im Jahr herstellt: [Produkt, Stueck]; leer = nichts
func _ware(o: Dictionary) -> Array:
	if BEWOHNER_ANTEIL.has(o["id"]) or o["id"] == MAX_HOME:   # Wohnhaeuser bringen Miete
		return []
	var lvl: int = maxi(1, int(o["level"]))
	if o["type"] == "industrie":
		return ["stahl", 10.0 * lvl]
	if o["type"] == "umgebaut":
		var pid: String = _best_green_product()
		return [pid, _stueck(pid, 8.0) * lvl]
	return []

# Ein Monat Produktion: Werke und Max' Eigenbau
func _produce() -> void:
	for o in objs:
		if o["owner"] != "player":
			continue
		var w: Array = _ware(o)
		if not w.is_empty():
			stock[w[0]] = minf(MAX_STOCK, float(stock.get(w[0], 0.0)) + w[1] / 12.0)
	# Max baut seine Kleinerfindungen abends in der Werkstatt
	for sp in SMALL_ORDER:
		if sp in researched and not sold.has(sp) and _aktiv(sp):
			stock[sp] = minf(MAX_STOCK, float(stock.get(sp, 0.0)) + _eigenbau(sp) / 12.0)

# Ein Monat Verkauf: Nachfrage waechst mit der Einwohnerzahl. Gibt den Erloes zurueck.
func _sell() -> float:
	var revenue: float = 0.0
	var demand: float = population / 100.0 / 12.0
	for pid in PRODUCT_ORDER + SMALL_ORDER:
		var have: float = float(stock.get(pid, 0.0))
		if have <= 0.0:
			continue
		var n: float = minf(have, demand)
		var geld: float = n * float(PRODUCTS[pid][1]) * gewinn_faktor()
		revenue += geld
		projekte.buche(pid, n, geld, geld)
		stock[pid] = have - n
	return revenue

# ---- Einwohner: wer arbeitet, wer nicht, wie zufrieden sind sie, wer zieht zu oder weg ----
const ZIEL_EINWOHNER := 12000.0   # Spielziel: die Stadt waechst
const KINDER_ANTEIL := 0.20
const RENTNER_ANTEIL := 0.35      # Rentner und Studenten

const ZIEL_REST := 5.0            # t: so wenig CO2 nehmen 2040 die Baeume der Stadt auf, das zaehlt als 0
const ZUZUG_MAX := 0.06           # hoechstens so viel Zuzug im Jahr
const CO2_JE_NEUEM := 0.03        # t CO2 je neuem Einwohner (heizen, fahren), wird bis 2035 weniger

# Ab 1990 werden Autos und Heizungen immer sauberer, ab 2035 bringen neue Leute kein CO2 mehr mit
func _co2_neue_leute() -> float:
	if ziel.aktiv:   # in der Verlaengerung soll niemand festhaengen
		return 0.0
	return _zuzug * CO2_JE_NEUEM * clampf((2035.0 - _year()) / 45.0, 0.0, 1.0)

var _zuzug: int = 0               # im letzten Jahr zugezogen
var _wegzug: int = 0              # im letzten Jahr weggezogen

# Aufteilung: {kinder, rentner, erwerb, arbeit, ohne}
func _leute() -> Dictionary:
	var erwerb: float = population * ERWERB_ANTEIL
	var arbeit: float = minf(erwerb, float(_arbeit_summe()))
	return {"kinder": population * KINDER_ANTEIL, "rentner": population * RENTNER_ANTEIL, "erwerb": erwerb, "arbeit": arbeit, "ohne": erwerb - arbeit}

# Freizeit-Gebaeude (Kino, Park ...) machen die Leute gluecklicher, hoechstens um FREUDE_MAX.
# Jede Modernisierung bringt ein Viertel mehr. Eine groessere Stadt braucht mehr davon.
const FREUDE_MAX := 25.0
const FREUDE_ANTEIL := 0.5   # es braucht viele Freizeit-Angebote, nicht nur eines

func _freizeit() -> float:
	var sum := 0.0
	for o in objs:
		if o["owner"] == "player" and BauKatalogScript.FREUDE.has(o["type"]):
			sum += float(BauKatalogScript.FREUDE[o["type"]]) * (1.0 + 0.25 * maxf(0.0, float(o["level"]) - 1.0))
	return minf(FREUDE_MAX, sum * FREUDE_ANTEIL * minf(1.0, START_POP / maxf(1.0, population)))

# Zufriedenheit 0..100: Arbeit (30), saubere Luft (25), Wasser (10), Recycling (10), sauberer Strom (5),
# dazu Freizeit (bis 25) und neue Wohnungen (bis 10). Eines allein reicht nie.
func _zufrieden() -> float:
	var l: Dictionary = _leute()
	var quote: float = float(l["ohne"]) / maxf(1.0, float(l["erwerb"]))
	var arbeit: float = 1.0 - clampf(quote * 1.5, 0.0, 1.0)
	return maxf(0.0, minf(100.0, 0.25 * klima.wert("luft") + 0.1 * klima.wert("wasser") + 0.1 * klima.wert("recycling") + 0.05 * klima.wert("strom") + 30.0 * arbeit + _freizeit() + _wohn_freude() + gelaende.freude() + handel.freude() + auftraege.freude()) - _demo_abzug()) - ziel.problem("zufrieden")

# Ab 2000 ziehen Demonstranten vor Brachvogels Werke, die noch ohne Filter qualmen: Das druckt die Stimmung.
const DEMO_AB := 2000
const DEMO_JE_WERK := 4.0
const DEMO_MAX := 12.0

func _demo_werke() -> Array:   # jedes Werk, das noch qualmt und keinen Filter hat, egal wem es gehoert (Wunsch des Nutzers 2.1.2027)
	var liste: Array = []
	if _year() < DEMO_AB:
		return liste
	for w in filt.WERKE:
		if w != "saegewerk" and filt.staubt(w) and not brach.vor_start(w) and filt.drin(w).is_empty():
			liste.append(filt.werk_obj(w))
	return liste

func _demo_abzug() -> float:
	return minf(DEMO_MAX, DEMO_JE_WERK * float(_demo_werke().size()))

# Schoene neue oder umgebaute Wohnungen machen die Leute zufriedener
const WOHN_FREUDE := 2.0        # je neuem Wohnhaus
const WOHN_FREUDE_MAX := 10.0

func _wohn_freude() -> float:
	var sum := 0.0
	for o in objs:
		if o["owner"] != "player":
			continue
		if WOHNPLAETZE.has(o["type"]):
			sum += WOHN_FREUDE
		elif o["type"] == "umgebaut" and BEWOHNER_ANTEIL.has(o["id"]):
			sum += WOHN_FREUDE / 2.0
	return minf(WOHN_FREUDE_MAX, sum)

# Wohnungen: die alten Haeuser der Stadt und alles, was Max dazubaut (jede Modernisierung ein Viertel mehr)
const WOHNUNGEN_START := 5100.0

# In ein fertiges Wohnhaus zieht gleich die Haelfte ein, soweit es Arbeit gibt; der Rest kommt nach und nach
# (Wunsch des Nutzers 28.12.2026: nach zwei Wohnbloecken stand der Einwohner-Balken still). Gibt die Zahl zurueck.
const EINZUG_SOFORT := 0.5

func _einziehen(o: Dictionary) -> int:
	var n: float = floorf(maxf(0.0, minf(_plaetze_in(o) * EINZUG_SOFORT, minf(_wohnraum() - population, _stellen_frei()))))
	population += n
	return int(n)

# Haeuser, die schon vorher standen, zaehlen einmal nach
func _einzug_nachholen() -> void:
	if not _ki_gesagt.has("hallen_v1"):   # alte Staende: die Lagerhalle baut weiter, bis die erste Montagehalle steht
		_ki_gesagt["hallen_v1"] = true
		if not _bau_objekt("lagerhalle").is_empty():
			_ki_gesagt["lager_baut"] = true
	_huber_zurueck()
	if _ki_gesagt.has("einzug_v1"):
		return
	_ki_gesagt["einzug_v1"] = true
	var n := 0
	for o in objs:
		if o["owner"] == "player" and WOHNPLAETZE.has(o["type"]):
			n += _einziehen(o)
	if n > 0:
		_show_toast.call_deferred("🏘️ %d Menschen sind in deine Wohnhäuser eingezogen." % n)
		if dash != null:
			dash.update_dashboard_ui.call_deferred()

func _wohnraum() -> float:
	var platz := WOHNUNGEN_START
	for o in objs:
		if o["owner"] == "player" and WOHNPLAETZE.has(o["type"]):
			platz += _plaetze_in(o)
		elif BEWOHNER_ANTEIL.has(o["id"]) and not (o["type"] in ["wohn", "umgebaut"]):   # alter Block abgerissen
			platz -= START_POP * float(BEWOHNER_ANTEIL[o["id"]]) / 100.0
	return platz

# Freie Arbeit: so viele neue Leute koennen noch eine Stelle finden (ein paar finden immer etwas)
func _stellen_frei() -> float:
	return maxf(0.0, float(_arbeit_summe()) - population * ERWERB_ANTEIL) / ERWERB_ANTEIL + 100.0

# Schmutzige Luft macht krank: Ueber STAUB_GUT ziehen Menschen weg und kaum jemand kommt
const STAUB_GUT := 60.0       # µg: bis hierher stoert es niemanden
const STAUB_SCHLIMM := 115.0  # µg wie 1980: jetzt will niemand mehr her
const STAUB_WEGZUG := 0.025   # so viel zieht dann jedes Jahr weg
const WEGZUG_BODEN := 3500.0  # wegen der Luft wird die Stadt nie leerer

func _luft_not() -> float:
	return clampf((klima.menge("staub") - STAUB_GUT) / (STAUB_SCHLIMM - STAUB_GUT), 0.0, 1.0)

# Passen Wohnungen und Arbeit zusammen? "" = ja, sonst sagt K.I., was fehlt
const RAT_AB := 150.0   # Menschen Unterschied
var _rat_art := ""

func _wohn_arbeit_art() -> String:
	var wohnen: float = maxf(0.0, _wohnraum() - population)          # so viele haetten noch eine Wohnung
	var arbeiten: float = float(_arbeit_summe()) / ERWERB_ANTEIL - population   # so viele faenden noch Arbeit
	if arbeiten - wohnen > RAT_AB:
		return "wohnungen"
	if wohnen - arbeiten > RAT_AB:
		return "arbeit"
	return ""

func _wohn_arbeit_rat() -> String:
	var frei: int = int(maxf(0.0, _wohnraum() - population))
	var jobs: int = int(maxf(0.0, float(_arbeit_summe()) - population * ERWERB_ANTEIL))
	match _wohn_arbeit_art():
		"wohnungen":
			return "🏘️ Max, wir haben mehr Arbeit als Wohnungen: %d Stellen sind frei, aber nur %d Menschen finden noch eine Wohnung, und viele bringen ihre Familie mit. Bau Wohnungen, dann ziehen neue Leute zu." % [jobs, frei]
		"arbeit":
			return "🏭 Max, wir haben mehr Wohnungen als Arbeit: %d Plätze zum Wohnen, aber nur %d freie Stellen. Schaff Arbeitsplätze, zum Beispiel mit einer Firma oder Fabrik." % [frei, jobs]
	return ""

# K.I. redet nur ueber Wohnungen und Arbeit, solange das Einwohner-Ziel noch offen ist (Wunsch des Nutzers)
func _wohn_arbeit_noetig() -> bool:
	if _wohn_arbeit_art() == "":
		return false
	for z in ziel.stadtziele():
		if z[0] == "einwohner":
			return not ziel.geschafft(z)
	return true

func _wohn_arbeit_melden() -> void:
	var art: String = _wohn_arbeit_art() if _wohn_arbeit_noetig() else ""
	if art != _rat_art and _ki != null:
		_rat_art = art
		if art != "":
			_ki.zeige(_wohn_arbeit_rat())
			_ki.nur_solange(func(): return _wohn_arbeit_noetig() and _wohn_arbeit_art() == art)

# Jedes Jahr: Zufriedene Leute ziehen zu, wenn es eine Wohnung und Arbeit gibt. Unzufriedene ziehen weg.
# In die Zufriedenheit zaehlen Luft, Wasser, Recycling, Arbeit und Freizeit.
# Wie viele ziehen beim naechsten Jahreswechsel zu und weg? (rechnet nur)
func _zuzug_rechnung() -> Array:
	var z: float = _zufrieden()
	var zu: float = population * clampf((z - 35.0) / 40.0, 0.0, 1.0) * ZUZUG_MAX
	zu *= 1.0 - _luft_not()
	zu = minf(zu, minf(maxf(0.0, _wohnraum() - population), _stellen_frei()))
	var weg: float = population * clampf(maxf(0.0, 35.0 - z) / 35.0 * 0.05, 0.0, 0.05)
	weg += minf(maxf(0.0, population - weg - WEGZUG_BODEN), population * _luft_not() * STAUB_WEGZUG)
	return [zu, weg]

# Warum kommen (nicht mehr) Leute? Fuer die K.I.: Stand in Zahlen und was gerade bremst
func _zuzug_erklaerung() -> String:
	var r: Array = _zuzug_rechnung()
	var frei: int = int(maxf(0.0, _wohnraum() - population))
	var t := "%s Einwohner, Platz für %s: %s Plätze sind frei. Jeden Monat ziehen etwa %d zu und %d weg." % [projekte.punkte(population), projekte.punkte(_wohnraum()), projekte.punkte(frei), int(round(r[0] / 12.0)), int(round(r[1] / 12.0))]
	var bremsen: Array = []
	if frei < 1:
		bremsen.append("Es ist keine Wohnung frei. Bau Wohnhäuser.")
	if _stellen_frei() <= 100.0:
		bremsen.append("Es fehlt Arbeit. Neue Firmen und Fabriken bringen Leute.")
	if _luft_not() > 0.05:
		bremsen.append("Die Luft ist schmutzig: %s Feinstaub. Ab %d µg stört er nicht mehr." % [klima.menge_text("staub"), int(STAUB_GUT)])
	if _zufrieden() < 75.0:
		bremsen.append("Die Leute sind zu %d %% zufrieden. Ab 75 %% kommen am meisten." % int(_zufrieden()))
	if bremsen.is_empty():
		t += "\nAlles passt. Die Leute kommen nach und nach."
	else:
		t += "\nDas bremst: " + " ".join(bremsen)
	return t + "\nTipp: Die Zeit läuft schneller, wenn du etwas baust oder produzierst."

# Jeden Monat ein Zwoelftel, damit man die Einwohnerzahl wachsen sieht
var _zu_summe := 0.0    # seit dem letzten Jahreswechsel
var _weg_summe := 0.0

func _zuzug_monat() -> void:
	var r: Array = _zuzug_rechnung()
	var zu: float = minf(float(r[0]) / 12.0, maxf(0.0, _wohnraum() - population))
	var weg: float = float(r[1]) / 12.0
	_zu_summe += zu
	_weg_summe += weg
	population = maxf(500.0, population + zu - weg)

# Forschung kostet vor allem Zeit; Material nur bei teuren Erfindungen
func _inv_material(pid: String) -> float:
	var c: float = float(PRODUCTS[pid][2])
	if c <= 100.0:
		return 0.0
	var k: float = float(int(round(c * 0.15 / 10.0)) * 10)
	if pid in KLEINGERAET:
		return float(int(round(k * 0.4 / 10.0)) * 10)
	return maxf(k, float(MUSTER_GROSS.get(pid, 0.0)))

# Das Material fuer das erste Muster richtet sich nach der Groesse (Wunsch des Nutzers 1.1.2027: ein Auto kostet viel mehr
# als ein Poolroboter). Grosses kostet mindestens so viel, kleine Helfer nur 40 % vom Wert nach der Lizenz.
const MUSTER_GROSS := {"ebike": 10000.0, "hybridauto": 12000.0, "dreiliter": 12000.0, "eauto": 14000.0, "pluginhybrid": 14000.0, "etaxi": 14000.0,
	"hybridbus": 20000.0, "ebus": 24000.0, "autobus": 28000.0, "wasserstoffzug": 40000.0, "eflug": 45000.0,
	"windrad": 5000.0, "gearless": 9000.0, "rotorblatt": 8000.0, "turbine5": 18000.0, "turbine8": 30000.0,
	"niedrigenergiehaus": 7000.0, "plusenergie": 12000.0}
const KLEINGERAET := ["poolroboter", "saugroboter", "maehroboter"]

# Das Material bezahlt Max automatisch, wenn er mit der Erfindung anfaengt
var matpakete: Array = []       # frueher im Shop gekaufte Pakete aus alten Spielstaenden, gelten noch
func _mat_da(pid: String) -> bool:
	return pid in matpakete or _inv_material(pid) <= 0.0

func _mat_preis(pid: String) -> float:
	return 0.0 if _mat_da(pid) else _inv_material(pid)

# Beim Start: Material bezahlen. false = das Geld reicht nicht (die Meldung kommt von _pay)
func _mat_zahlen(pid: String) -> bool:
	if not _pay(_mat_preis(pid)):
		return false
	matpakete.erase(pid)
	if dash != null:
		dash.update_dashboard_ui()
	return true

func _license_revenue(pid: String) -> float:
	var preis: float = float(PRODUCTS[pid][1])
	var stueck: float = LICENSE_UNITS * (sqrt(LICENSE_TEUER / preis) if preis > LICENSE_TEUER else 1.0)
	return round(stueck * preis / 100.0) * 100.0 * gewinn_faktor()

func _lic_einnahme(pid: String) -> float:
	if not _aktiv(pid) or _nur_produktion(pid):
		return 0.0
	return _license_revenue(pid) * float(licenses.get(pid, 0.0))

func _license_income() -> Array:
	var total := 0.0
	var txt := ""
	for wpid in werkstatt.keys():
		var wv: float = _wk_einnahme(wpid)
		total += wv
		txt += "%s (Werkstatt) +%d EUR  " % [PRODUCTS[wpid][0], int(wv)]
	for pid in licenses.keys():
		var v: float = _lic_einnahme(pid)
		if v <= 0.0:
			continue
		total += v
		txt += "%s +%d EUR  " % [PRODUCTS[pid][0], int(v)]
	return [total, txt.strip_edges()]

# Liste fuer Max' Dialog: [pid, Name, Preis, Anteil (0 = kein Vertrag), gesperrt bis Jahr]
func _license_list() -> Array:
	var out: Array = []
	# Regel: Verlangt ein Gebaeude einen Abnehmer, muss die Erfindung dort auch angeboten werden koennen.
	# Darum stehen diese Erfindungen ganz oben, danach Max' Kleinerfindungen.
	var ids: Array = []
	for pid in BAU_BRAUCHT.values():
		if not FABRIK_NO.has(pid) and not _hat_abnehmer(pid) and not (pid in ids):
			ids.append(pid)
	for pid in SMALL_ORDER + BAU_BRAUCHT.values():
		if not (pid in ids):
			ids.append(pid)
	for pid in ids:
		if pid in researched and not _nur_produktion(pid):
			out.append([pid, PRODUCTS[pid][0], float(PRODUCTS[pid][1]), float(licenses.get(pid, 0.0)), int(_lic_blocked.get(pid, 0)), _license_revenue(pid), float(sold.get(pid, 0.0)), _sale_fair(pid), String(FABRIK_NO.get(pid, "")) if _aktiv(pid) else "Die Zeit für %s ist vorbei. Das will keiner mehr kaufen." % PRODUCTS[pid][0]])
	return out

# mode: "annehmen" (10 %) oder "verhandeln" (Chance auf mehr; schlechter wird es nie)
# Fairer Preis fuer den kompletten Rechte-Verkauf: 10 % Umsatzanteil ueber 5 Jahre
func _sale_fair(pid: String) -> float:
	return float(int(round(_license_revenue(pid) * 0.10 * 5.0 / 10.0)) * 10)

# Angebot der Fabrik auf unseren Wunschpreis: ["ok", ""] oder ["counter", Gegenangebot]
func _sale_offer(pid: String, price: float) -> Array:
	var f: float = _sale_fair(pid)
	if price <= f * 1.25:
		return ["ok", price]
	return ["counter", float(int(round(f * 1.1 / 10.0)) * 10)]

func _sale_done(pid: String, price: float) -> String:
	sold[pid] = price
	deal_year[pid] = _year()
	projekte.buche(pid, 0, price, price)
	licenses.erase(pid)
	vertrag_rest.erase(pid)
	if dash != null:
		dash.player_capital += price
		dash.update_dashboard_ui()
	_rebuild_hand()
	return "Verkauft! Die Alte Fabrik besitzt jetzt die Rechte an %s und zahlt uns einmalig %d Euro. Selbst bauen wir sie nicht mehr." % [PRODUCTS[pid][0], int(price)]

func _license_deal(pid: String, mode: String) -> String:
	if FABRIK_NO.has(pid):
		return String(FABRIK_NO[pid])
	if _nur_produktion(pid):
		return "%s? Das verkaufen Sie selbst, Herr Unternehmer. Lassen Sie es produzieren: Material besorgen, bauen, verkaufen." % PRODUCTS[pid][0]
	if not _aktiv(pid):
		return "%s? Das will keiner mehr kaufen. %s Bringen Sie etwas Neues." % [PRODUCTS[pid][0], _veraltet_grund(pid)]
	if sold.has(pid):
		return "Die Rechte daran haben wir schon verkauft."
	if licenses.has(pid):
		return "Dafür haben wir schon einen Vertrag."
	var nm: String = String(PRODUCTS[pid][0])
	var basis: float = _anteil_basis(pid)
	var rate: float = basis
	var text := "Abgemacht! Die Alte Fabrik baut ein Jahr lang %s und wir bekommen %d %% vom Umsatz, etwa %d Euro im Monat."
	if mode != "annehmen":
		var r: float = randf()
		rate = maxf(basis, 0.15 if r < 0.30 else (0.12 if r < 0.70 else 0.10))
		if rate <= basis:
			text = "Sie bleiben hart. Es bleibt ein Jahr lang bei %s bei %d %%, etwa %d Euro im Monat."
		elif rate >= 0.15:
			text = "Verhandelt wie ein Profi! Ein Jahr lang %s, dafür zahlt uns die Fabrik %d %% vom Umsatz, etwa %d Euro im Monat."
		else:
			text = "Ein Kompromiss: ein Jahr lang %s für %d %% vom Umsatz, etwa %d Euro im Monat."
	licenses[pid] = rate
	_vertrag_neu(pid, rate)
	return text % [nm, roundi(rate * 100.0), int(_license_revenue(pid) * rate / 12.0)]

# ---- Anteil-Vertraege laufen hoechstens ein Jahr (Wunsch des Nutzers 31.12.2026) ----
# Danach geht Max wieder hin und schliesst neu ab, nie schlechter als beim letzten Mal.
const VERTRAG_TAGE := 12.0 * TAGE_MONAT   # genau zwoelf Monatszahlungen
var vertrag_rest: Dictionary = {}     # Erfindung -> Tage, die der Vertrag noch laeuft
var vertrag_anteil: Dictionary = {}   # Erfindung -> Anteil im letzten Vertrag
var vertrag_aus: Dictionary = {}      # Erfindung -> "fabrik" oder "werk": zu Ende, Max kann verlaengern

func _vertrag_bis(pid: String) -> String:   # "14.3.1996"
	var tag: int = int(_days_done + float(vertrag_rest.get(pid, VERTRAG_TAGE)))
	var jahr: int = _year() + tag / 365
	tag %= 365
	var mon := 0
	while tag >= MONATSLAENGE[mon]:
		tag -= MONATSLAENGE[mon]
		mon += 1
	return "%d.%d.%d" % [tag + 1, mon + 1, jahr]

# Zu Ende gegangene Vertraege, die man gleich verlaengern kann; wo = "fabrik", "werk" oder "" fuer alle
func vertrag_offen(wo: String = "") -> Array:
	return vertrag_aus.keys().filter(func(pid): return (wo == "" or vertrag_aus[pid] == wo) and pid in researched and not sold.has(pid) and not licenses.has(pid) and not werkstatt.has(pid) and _aktiv(pid) and not _nur_produktion(pid))

func _vertrag_wert(pid: String) -> float:   # so viel jeden Monat, wenn er weiterlaeuft
	return _wk_monat(pid) if vertrag_aus.get(pid, "") == "werk" else _license_revenue(pid) * _anteil_basis(pid) / 12.0

func vertrag_verlaengern(wo: String = "") -> String:
	var n := 0
	var geld := 0.0
	for pid in vertrag_offen(wo):
		if vertrag_aus[pid] == "werk":
			_wk_abschluss(pid + "|ok")
		else:
			_license_deal(pid, "annehmen")
		if licenses.has(pid) or werkstatt.has(pid):
			n += 1
			geld += _wk_monat(pid) if werkstatt.has(pid) else _lic_einnahme(pid) / 12.0
	if _ki != null:
		_ki.vergiss("Willst du verlängern?")
	_rebuild_hand()
	return tr("1 Vertrag läuft ein Jahr weiter: %s € jeden Monat.") % projekte.punkte(geld) if n == 1 else tr("%d Verträge laufen ein Jahr weiter: zusammen %s € jeden Monat.") % [n, projekte.punkte(geld)]

func _vertrag_neu(pid: String, rate: float) -> void:
	vertrag_rest[pid] = VERTRAG_TAGE
	vertrag_aus.erase(pid)
	vertrag_anteil[pid] = rate
	deal_year[pid] = _year()

func _anteil_basis(pid: String) -> float:   # was Max ohne Verhandeln bekommt
	return maxf(0.4 if pid in WERKSTATT_OK and FABRIK_NO.has(pid) else 0.1, float(vertrag_anteil.get(pid, 0.0)))

func _vertrag_text(pid: String) -> String:
	return _tage_text(float(vertrag_rest.get(pid, VERTRAG_TAGE)))

func _vertraege_vor(tage: float) -> void:
	var aus: Array = []
	for pid in licenses.keys() + werkstatt.keys():
		var rest: float = float(vertrag_rest.get(pid, VERTRAG_TAGE)) - tage   # alte Staende: ab jetzt noch ein Jahr
		vertrag_rest[pid] = rest
		if rest > 0.001:
			continue
		vertrag_anteil[pid] = float(licenses.get(pid, werkstatt.get(pid, 0.0)))
		vertrag_rest.erase(pid)
		vertrag_aus[pid] = "fabrik" if licenses.has(pid) else "werk"
		licenses.erase(pid)
		werkstatt.erase(pid)
		_wk_gehandelt.erase(pid)
		if _aktiv(pid) and not _nur_produktion(pid):
			aus.append(pid)
	if aus.is_empty():
		return
	_rebuild_hand()
	if _ki == null:
		return
	var alle: Array = vertrag_offen()
	if alle.is_empty():
		return
	var geld: float = alle.reduce(func(g, pid): return g + _vertrag_wert(pid), 0.0)
	var namen: Array = alle.slice(0, 5).map(func(pid): return tr(String(PRODUCTS[pid][0])))
	if alle.size() > 5:
		namen.append(tr("%d weitere") % (alle.size() - 5))
	_ki.vergiss("Willst du verlängern?")
	_ki.wichtig("⏳ Ein Jahr ist um, der Vertrag ist zu Ende: %s. Willst du verlängern? Dann bekommst du weiter %s € jeden Monat." % [", ".join(namen), projekte.punkte(geld)], "🤝 Ja, ein Jahr verlängern", func(): _toast_msg(vertrag_verlaengern()))

# Spaetere Dekaden: weniger Stunden je Erfindung, damit man alle 20 einer Dekade schafft
func _zeit_faktor(pid: String) -> float:
	var y: int = int(PRODUCT_YEAR.get(pid, 1980))
	if y >= 2030:
		return 0.12
	if y >= 2020:
		return 0.15
	return ZEIT_FAKTOR

const FORSCHUNGSZENTRUM_FAKTOR := 0.75

func _inv_hours(pid: String) -> int:
	var c: float = float(PRODUCTS[pid][2])
	# Alle Zeiten sind Spielzeit, ZEIT_FAKTOR kuerzt sie auf ein Viertel
	# Das Forschungszentrum hilft bei allen Erfindungen mit
	var hilfe: float = FORSCHUNGSZENTRUM_FAKTOR if not _owned_of_type("forschungszentrum").is_empty() else 1.0
	var bonus: float = hilfe * lehre.faktor(pid) * _team_faktor(pid) * klima.vorwissen(pid)
	var std: float = sqrt(c) * 5.8 * _zeit_faktor(pid) / ERFIND_TEMPO
	var lang: Array = ERFIND_DEKADE[clampi(int(PRODUCT_YEAR.get(pid, 1980)) / 10 * 10, 1980, 2030)]
	var tage: float = float(lang[0]) * clampf(std / float(lang[1]), 0.7, 1.3) * bonus * (1.0 if _halle().is_empty() else pow(MA_SCHNELLER, mitarbeiter))
	if researched.size() < ERFIND_LEICHT:   # die ersten gehen schnell, damit der Anfang nicht langweilig ist
		tage = ERFIND_MIN_TAGE
	return int(ceil(maxf(tage, ERFIND_MIN_TAGE) * _forsch_voll()))

# Halb so lang wie zuerst (Wunsch des Nutzers 29.12.2026, spaeter am Tag): damit kostet „sofort fertig“ auch nur halb so viele AI-Coins.
# Jahrzehnt -> [Tage fuer eine mittlere Erfindung, mittlere Groesse in Stunden]; kleine 0,7-mal, grosse 1,3-mal so lang
const ERFIND_DEKADE := {1980: [89.0, 70.0], 1990: [122.0, 105.0], 2000: [142.0, 138.0], 2010: [150.0, 212.0], 2020: [152.0, 200.0], 2030: [154.0, 205.0]}
const ERFIND_LEICHT := 3
const MA_SCHNELLER := 0.9   # je Mitarbeiter in der Forschungshalle 10 % schneller

# Erfinden dauert Tage, nicht Stunden (Wunsch des Nutzers 22.12.2026): eigenes Tempo, nicht ARBEIT_TEMPO
const ERFIND_TEMPO := 1.25   # 27.12.2026: doppelt so lange (Wunsch des Nutzers, vorher 2,5)
const ERFIND_MIN_TAGE := 20.0   # keine Erfindung ist in weniger Tagen fertig (27.12.2026 verdoppelt, Wunsch des Nutzers)

# Wie viele Tage braucht Max fuer eine Erfindung (bei seinen Forschungsstunden am Tag)?
func _inv_tage(pid: String) -> int:
	return maxi(1, int(ceil(float(_inv_hours(pid)) / maxf(0.1, _erf_je_stunden(pid)))))

func _tage_kurz(n: int) -> String:
	return "1 Tag" if n == 1 else "%d Tage" % n

# Forschen geht pro Tag nur mit 20 % der Tageszeit (Rest: Pausen, Material besorgen, Versuche auswerten)
const RESEARCH_SHARE := 0.25
const ZEIT_FAKTOR := 0.25   # Kurse, Praktika und Erfindungen dauern nur so viel von der alten Zeit
# Max erfindet eine Sache, dazu je zwei Mitarbeiter als Team eine eigene (Wunsch des Nutzers 1.1.2027: 4 Mitarbeiter = 3 Erfindungen).
const TEAM_GROESSE := 2

func _erf_plaetze() -> int:
	return 1 + (0 if _halle().is_empty() else mitarbeiter / TEAM_GROESSE)

# Stunden am Tag fuer die Erfindung an Platz nr, wenn k gleichzeitig laufen. Platz 0 ist Max; wer in keinem
# beschaeftigten Team ist, hilft dort mit. Zusammen wird dadurch nicht mehr erfunden als vorher.
func _platz_stunden(nr: int, k: int) -> float:
	if k <= 1:
		return _research_hours()
	var team_h: float = TEAM_GROESSE * MA_BONUS_STUNDEN
	if nr > 0:
		return team_h
	return maxf(minf(_free_hours(), ARBEITSTAG * RESEARCH_SHARE), _research_hours() - team_h * (k - 1))

# Stunden am Tag fuer diese Erfindung, wenn sie laeuft oder jetzt dazukommt
func _erf_je_stunden(pid: String) -> float:
	var nr: int = _pending.find(pid)
	var k: int = clampi(_pending.size() + (0 if nr >= 0 else 1), 1, _erf_plaetze())
	return _platz_stunden(clampi(nr if nr >= 0 else _pending.size(), 0, k - 1), k)

# Hat Max Zeit fuer eine neue Erfindung? Leer = ja, sonst der Grund.
func _zeit_grund() -> String:
	if _free_hours() < 2.0:
		return "Dein Tag ist voll: Kurse und Arbeit brauchen deine Zeit (frei: %d h). Warte, bis etwas davon fertig ist." % int(_free_hours())
	if _erf_plaetze() > 1 and _pending.size() >= _erf_plaetze():
		return "Alle sind beschäftigt: %d Erfindungen laufen gleichzeitig. Warte, bis eine davon fertig ist." % _pending.size()
	if _pending.size() >= _erf_plaetze():
		return "Du erfindest schon: %s. Es geht immer nur eine Erfindung zur Zeit. Warte, bis sie fertig ist." % PRODUCTS[String(_pending[0])][0]
	return ""

# Forschungsstunden an einem freien Tag, mit Mitarbeitern
func _forsch_voll() -> float:
	var bonus: float = MA_BONUS_STUNDEN * mitarbeiter if not _halle().is_empty() else 0.0
	return ARBEITSTAG * RESEARCH_SHARE + bonus

func _research_hours() -> float:
	return minf(_free_hours(), _forsch_voll())

func _free_hours() -> float:
	var used: float = lehre.stunden() + auftraege.stunden() + filt.stunden()
	for sid in _learning.keys():
		used += float(_learn_hpd.get(sid, 0.0))
	if not _job.is_empty():
		used += FABRIKJOB_STUNDEN
	return maxf(0.0, DAY_HOURS - SCHLAF - used)

# Zeit laeuft: Lernen und Erfinden verbrauchen taeglich Stunden. Gibt Fertig-Meldungen zurueck.
# Jeden Monat: Lohn, Gebaeude, Erfindungen rein, Miete und Essen raus. Reicht das Geld nicht, bleibt es bei 0 (Max schiebt Extra-Schichten).
# Bis Mitte der 90er waechst die Industrie: ohne Umbau steigt das CO2 jeden Monat
const CO2_WACHSTUM_BIS := 1995

func _co2_wachstum() -> void:
	if dash == null or _year() > CO2_WACHSTUM_BIS or ziel.aktiv:   # in der Verlaengerung soll niemand festhaengen
		return
	var industrie := 0.0
	for o in objs:
		if o["type"] == "industrie":
			industrie += float(o["emission"])
	dash.current_co2 += industrie / (100.0 if _year() < 1990 else 50.0) / 12.0   # 1980er halb so viel (etwa 5 t im Jahr), sonst wird das Ziel zu schwer

# Dunstschleier ueber der ganzen Stadt: je schmutziger die Luft, desto dichter
func _dunstschleier() -> void:
	if _haze == null or dash == null or _welt == null:
		return
	_haze.color.a = clampf((klima.smog() - 0.7) / 0.6 * 0.2, 0.0, 0.24) if _welt.dunst_an else 0.0

func _leben_monat() -> float:
	return maxf(200.0, LEBEN_MONAT - laden_art.ersparnis_monat()) - (MIETE_MONAT - _miete_monat())

# Wo wohnt Max? Sobald sein gruenes Haus steht, dort; vorher in der gemieteten Bude
func _heim_id() -> String:
	for t in PRIVAT:   # das neue Haus zuerst
		for o in objs:
			if o["owner"] == "player" and o["type"] == t:
				return String(o["id"])
	return MAX_HOME

# Die alte Bude laeuft weiter, bis Max sie kuendigt oder kauft
const BUDE_PREIS := 12000.0      # einmalig
const BUDE_EINNAHME := 1800.0    # im Jahr von Studenten, waechst wie alle Einnahmen (umsatz_faktor)
var bude := "miete"              # "miete", "gekuendigt" oder "gekauft"

func _miete_monat() -> float:
	return MIETE_MONAT if bude == "miete" else 0.0

func _bude_kuendigen() -> void:
	if bude != "miete" or _heim_id() == MAX_HOME:
		return
	bude = "gekuendigt"
	_show_toast("Mietvertrag gekündigt: Max spart %d € jeden Monat." % int(MIETE_MONAT))
	_close_sel()
	_refresh_all()
	_save_game()

func _bude_kaufen() -> void:
	if bude == "gekauft" or _heim_id() == MAX_HOME or not _pay(BUDE_PREIS):
		return
	bude = "gekauft"
	_show_toast("Gekauft! Studenten mieten die Bude jetzt von Max.")
	_close_sel()
	_refresh_all()
	_save_game()

func _monatsabrechnung() -> void:
	_ki_monatstipp()
	if dash == null:
		return
	buerger.tick()
	_welt.setze_grenze(_year())
	_welt.setze_gruen(_gruen_anteil())
	netz.wachsen()
	_welt.rand_belegt = _tile_belegt
	_welt.setze_randbaeume(_year())
	_welt.setze_radwege(_year(), _radweg_orte(), _rad_ab())
	if _year() >= 2000 and _ki != null and not _awards.has("autobahn_tipp2"):
		_awards["autobahn_tipp2"] = true
		_ki.zeige("🛣️ Ab jetzt kannst du in „Stadt planen“ eine Autobahn bauen. Aber Achtung: Mehr Autos heißt mehr CO2. Bahn, Rad und zu Fuß sind besser fürs Klima.")
	if _year() >= 1990 and _ki != null and not _awards.has("radweg_tipp"):
		_awards["radweg_tipp"] = true
		_ki.zeige("🚲 Die Stadt baut jetzt Radwege und Gehsteige. Wer radelt oder zu Fuß geht, macht kein CO2.")
	if _year() >= 2000 and _ki != null and _awards.has("bruecke_tipp") and not _awards.has("wartung_tipp"):
		_awards["wartung_tipp"] = true
		_ki.zeige("🔧 Max, deine Gebäude werden älter. Dächer, Leitungen und Windräder brauchen Pflege: Ab jetzt kostet das jeden Monat %s €. Was gut gepflegt wird, hält viel länger und spart Rohstoffe." % projekte.punkte(_wartung_monat()))
	if _year() >= BRUECKE_AB and _ki != null and not _awards.has("bruecke_tipp"):
		_awards["bruecke_tipp"] = true
		_ki.zeige("🛤 Max, ab jetzt kannst du Brücken bauen: Tippe doppelt auf den Fluss.")
	prod.monat()
	_zuzug_monat()
	_co2_wachstum()
	# Erfindungen: Provision und Werkstatt-Vertraege
	for pid in licenses:
		var v: float = _lic_einnahme(pid) / 12.0
		lic_earned[pid] = float(lic_earned.get(pid, 0.0)) + v
		projekte.buche(pid, 0, v, v)
	for pid in werkstatt:
		projekte.buche(pid, 0, _wk_einnahme(pid) / 12.0, _wk_einnahme(pid) / 12.0)
	_produce()
	var rein: float = _lohn_monat() + ideen.geld_monat() + bahnstrom.geld_monat() + turbine.geld_monat() + lehre.geld_monat() + auftraege.stadt.geld_monat() + _aufsteller_miete_summe() + (_year_income() + float(_license_income()[0])) / 12.0 + _sell()
	var neu: float = float(dash.player_capital) + rein - _leben_monat() - MA_GEHALT * (mitarbeiter + _werk_ma_summe()) - filt.gebuehr_monat() - _labor_miete() - _wartung_monat()
	if neu < 0.0:
		neu = 0.0
		_show_toast("Achtung: Das Geld reicht nicht für Miete und Essen! Verdiene mehr mit Erfindungen oder geh in einer Fabrik arbeiten.")
		if _ki != null:
			_ki.sage("geld_knapp")
	dash.player_capital = neu
	auftraege.stadt.monat()
	mat.monat()
	dash.update_dashboard_ui()

func _advance_days(days: float) -> String:
	var msg := ""
	var left: float = days
	while left > 0.0:
		var step: float = minf(left, 5.0)
		left -= step
		_monat_tage += step
		_anzeige_vor(step)
		_baustellen_vor(step)
		prod.vor(step)
		handel.vor(step)
		mat.vor(step)
		antrag.vor(step)
		gelaende.vor(step)
		turbine.vor(step)
		ideen.vor(step)
		while _monat_tage >= TAGE_MONAT:
			_monat_tage -= TAGE_MONAT
			_monatsabrechnung()
		_vertraege_vor(step)
		var free: float = _research_hours()
		var finished: Array = []
		for sid in _learning.keys():
			_learning[sid] = float(_learning[sid]) - step
			if float(_learning[sid]) <= 0.0:
				finished.append(sid)
		for sid in finished:
			_learning.erase(sid)
			_learn_hpd.erase(sid)
			if not (sid in skills):
				skills.append(sid)
			msg += "Skill gelernt: %s! " % SKILLS[sid][0]
		msg += lehre.vor(step)
		auftraege.vor(step)
		var tage: float = step
		# Max und jedes Team arbeiten gleichzeitig an ihrer Erfindung
		while not _pending.is_empty() and free > 0.0:
			var dran: Array = _pending.slice(0, _erf_plaetze())
			var raten: Array = []
			var dt: float = tage
			for i in dran.size():
				raten.append(_platz_stunden(i, dran.size()))
				if float(raten[i]) > 0.0:
					dt = minf(dt, float(_inv_left.get(dran[i], 0.0)) / float(raten[i]))
			var fertig: Array = []
			for i in dran.size():
				var rest: float = float(_inv_left.get(dran[i], 0.0)) - float(raten[i]) * dt
				_inv_left[dran[i]] = rest
				if rest <= 0.0001:
					fertig.append(dran[i])
			tage -= dt
			if fertig.is_empty():
				break
			for pid in fertig:
				_pending.erase(pid)
				_inv_left.erase(pid)
				researched.append(pid)
				res_year[pid] = _year()
				_pfeil_fabrik_ab = Time.get_ticks_msec() + 12000   # K.I. spricht erst
				msg += ("Erfindung fertig: %s! Sie verkauft sich etwa %d Jahre. " % [PRODUCTS[pid][0], _life(pid)]) if _life(pid) < 100 else "Erfindung fertig: %s! " % PRODUCTS[pid][0]
				if not prod.werke_fuer(pid).is_empty():
					msg += "Zum Verkaufen lass sie herstellen: %s. " % prod.werk_text(pid)
				if _fabrik_satz(pid) != "":
					msg += _fabrik_satz(pid) + " "
				if _ki != null:
					_ki.sage("erfindung_fertig", {"produkt": PRODUCTS[pid][0], "verkauf": _verkauf_rat(pid)})
					if pid in WERKSTATT_OK and not _ohne_umweg():   # Boxen kann Max gleich in der Stadt aufstellen
						_ki.knopf_dazu("%s In der Stadt aufstellen" % AUFSTELLER_EMOJI[pid], _aufsteller_starten.bind(pid))
					if _ki.wissen != null:
						_ki.wissen.merke_erfindung(pid)
				break
	if msg != "":
		_last_done = msg.strip_edges()
		_last_done_ms = Time.get_ticks_msec()
	if msg != "" and days < DAYS_PER_YEAR - 0.001:
		var qm: String = _check_quests()
		_show_toast(msg + ("\n" + qm if qm != "" else ""))
		_rebuild_hand()
	return msg

# Zeile im Tagesplan mit kleinem Knopf "sofort fertig" (Preis in AI-Coins)
func _mit_turbo(box: VBoxContainer, l: Label, titel: String) -> void:
	var reihe := HBoxContainer.new()
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(196, 0)
	reihe.add_child(l)
	for a in aicoins._arbeiten():
		if a[0] != titel:
			continue
		var k := Button.new()
		k.text = "⚡%d" % aicoins.preis_fuer(titel, a[1])
		k.tooltip_text = "Sofort fertig"
		k.focus_mode = Control.FOCUS_NONE
		k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		k.custom_minimum_size = Vector2(52, 40)   # gross genug fuer den Finger
		k.add_theme_font_size_override("font_size", 13)
		k.add_theme_stylebox_override("normal", _leisten_kasten(Color(0.55, 0.40, 0.05), Color(1.0, 0.79, 0.23), 1))
		k.add_theme_stylebox_override("hover", _leisten_kasten(Color(0.68, 0.50, 0.08), Color(1.0, 0.9, 0.5), 1))
		k.pressed.connect(func(): aicoins.sofort.call_deferred(titel))
		reihe.add_child(k)
		break
	box.add_child(reihe)

const STADT_BLAU := Color(0.3, 0.62, 1.0)

# Das laufende Stadt-Projekt steht oben im Tagesplan, in Blau (Wunsch des Nutzers 26.12.2026)
func _stadt_zeile(box: VBoxContainer) -> void:
	var st = auftraege.stadt
	var p: Dictionary = st.eintrag(st.aktiv)
	var monate: int = int(st.stand.get(st.aktiv, 0))
	var l := Label.new()
	l.text = "%s %s: Monat %d von %d · +%s € jeden Monat" % [p["emoji"], p["name"], monate, st.MONATE, projekte.punkte(p["geld"])]
	if st.verzug > 0:
		l.text += "\n⏳ Verzögert: gerade kein Geld"
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(250, 0)
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", STADT_BLAU.lightened(0.25))
	box.add_child(l)
	var pb := ProgressBar.new()
	pb.custom_minimum_size = Vector2(0, 10)
	pb.show_percentage = false
	pb.max_value = st.MONATE
	pb.value = monate
	var voll := StyleBoxFlat.new()
	voll.bg_color = STADT_BLAU
	pb.add_theme_stylebox_override("fill", voll)
	box.add_child(pb)
	var baustelle := func() -> Variant:
		var ort: Dictionary = st.arbeitsort()
		return ort.get("ort", "rathaus")   # wartet ein Problem, geht es ins Rathaus
	_springbar(l, baustelle)
	_springbar(pb, baustelle)
	if st.offen != 0:
		var b := Button.new()
		b.text = "⚠️ Ins Rathaus gehen"
		b.add_theme_font_size_override("font_size", 13)
		b.pressed.connect(func(): _hinein(["rathaus"]))
		box.add_child(b)

# Tipp auf eine Zeile im Tagesplan springt dorthin, wo gerade gearbeitet wird (Wunsch des Nutzers 1.1.2027).
# wo liefert die Kennung eines Gebaeudes oder eine Kachel (Vector2); "" = nirgends
func _springbar(c: Control, wo: Callable) -> void:
	if c is Label:   # › zeigt: Antippen fuehrt dorthin (Wunsch des Nutzers 2.1.2027)
		var ziel: Variant = wo.call()
		if ziel is Vector2 or String(ziel) != "" and not _find(String(ziel)).is_empty():
			c.text += "  ›"
	c.mouse_filter = Control.MOUSE_FILTER_PASS
	c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var druck: Array = [Vector2.INF]
	c.gui_input.connect(func(e: InputEvent):
		if not (e is InputEventMouseButton) or e.button_index != MOUSE_BUTTON_LEFT:
			return
		if e.pressed:
			druck[0] = e.global_position
		elif e.global_position.distance_to(druck[0]) < 14.0:   # kein Rollen
			_spring_hin.call_deferred(wo.call()))

func _spring_hin(ziel: Variant) -> void:
	if ziel is Vector2:
		_center_on(_welt.iso(ziel))
	elif ziel is String and not _find(ziel).is_empty():   # hinschwenken und gruen umranden wie bei „fertig“
		_fertig_id = ""
		_fertig_warte.erase(ziel)
		_fertig_warte.push_front(ziel)

# Wo laeuft die Arbeit mit diesem Titel (wie in _laufende_arbeiten)?
func _arbeit_wo(titel: String) -> Variant:
	for o in objs:
		if o["type"] == "baustelle" and NEW_BUILDINGS.has(o["bau_t"]) and titel == "🚧 " + String(NEW_BUILDINGS[o["bau_t"]][0]):
			return String(o["id"])
		if o["type"] == "abriss" and titel == "🔨 Abriss " + _schild_name(o) or _im_umbau(o) and titel == _umbau_titel(o):
			return String(o["id"])
	for e in filt.arbeiten():
		if e[0] == titel:
			return String(filt.werk_obj(e[3]["werk"]).get("id", ""))
	for a in prod.auftraege:
		if titel == "🏭 %d × %s" % [int(a["n"]), PRODUCTS[a["pid"]][0]]:
			if not _find(String(a["werk"])).is_empty():
				return String(a["werk"])
			for o in objs:
				if o["type"] == a["werk"] and o["owner"] == "player":
					return String(o["id"])
	if turbine.rest() > 0.0 and titel == turbine.titel():
		return turbine.ort()
	for a in gelaende.arbeiten:
		if titel == gelaende.titel(a):
			return Vector2(float(a["k"][0]), float(a["k"][1])) + Vector2.ONE * float(a["g"]) / 2.0
	if titel.begins_with("🔬"):
		return _buero_id()
	if titel == "👷 Fabrikarbeit":
		return String(_job.get("ort", ""))
	if titel.begins_with("🚢"):
		for o in objs:
			if o["type"] == "handelsfirma":
				return String(o["id"])
	return ""

const PLAN_BAUEN := Color(1.0, 0.72, 0.3)
const PLAN_HERSTELLEN := Color(0.88, 0.66, 1.0)
const PLAN_LIEFERN := Color(0.82, 0.84, 0.86)
const MAX_ZEITZEILEN := 9   # mehr Arbeiten zeigt der Tagesplan nur als Anzahl

func _update_tasks_panel() -> void:
	if _tasks_panel == null:
		return
	# Waehrend ein Knopf darin gedrueckt ist, nicht neu aufbauen (sonst geht der Klick verloren)
	# Am Handy zaehlt, was unter dem Finger liegt: Den Mauszeiger gibt es dort nicht (24.12.2026)
	var unter: Control = get_viewport().gui_get_hovered_control()
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and unter != null and _tasks_panel.is_ancestor_of(unter):
		return
	var rolle: ScrollContainer = _tasks_panel.get_child(0)
	var box: VBoxContainer = rolle.get_child(0)
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	var head := Label.new()
	head.text = "⏱ Tagesplan (%d h pro Tag)" % int(DAY_HOURS)
	head.add_theme_font_size_override("font_size", 14)
	box.add_child(head)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 1)
	var schlaf := ColorRect.new()   # die Nacht: immer 10 Stunden
	schlaf.color = Color(0.2, 0.2, 0.42)
	schlaf.custom_minimum_size = Vector2(0, 12)
	schlaf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	schlaf.size_flags_stretch_ratio = SCHLAF
	bar.add_child(schlaf)
	for sid in _learning.keys():
		var seg := ColorRect.new()
		seg.color = Color(0.35, 0.55, 0.95)
		seg.custom_minimum_size = Vector2(0, 12)
		seg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		seg.size_flags_stretch_ratio = float(_learn_hpd.get(sid, 1.0))
		bar.add_child(seg)
	if lehre.laeuft != "":   # Lehrauftrag: 2 Stunden am Tag
		var ls := ColorRect.new()
		ls.color = Color(0.65, 0.5, 0.95)
		ls.custom_minimum_size = Vector2(0, 12)
		ls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ls.size_flags_stretch_ratio = lehre.stunden()
		bar.add_child(ls)
	if auftraege.stadt.stunden() > 0.0:   # Stadt-Projekt: blau
		var ps := ColorRect.new()
		ps.color = STADT_BLAU
		ps.custom_minimum_size = Vector2(0, 12)
		ps.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ps.size_flags_stretch_ratio = auftraege.stadt.stunden()
		bar.add_child(ps)
	if auftraege.stunden() - auftraege.stadt.stunden() > 0.0:   # Hilfe fuer die Leute und Flussprojekt
		var hs := ColorRect.new()
		hs.color = Color(0.3, 0.75, 0.85)
		hs.custom_minimum_size = Vector2(0, 12)
		hs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hs.size_flags_stretch_ratio = auftraege.stunden() - auftraege.stadt.stunden()
		bar.add_child(hs)
	if filt.stunden() > 0.0:   # Filter einbauen: grau-gruen
		var es := ColorRect.new()
		es.color = Color(0.55, 0.7, 0.6)
		es.custom_minimum_size = Vector2(0, 12)
		es.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		es.size_flags_stretch_ratio = filt.stunden()
		bar.add_child(es)
	if not _job.is_empty():
		var js := ColorRect.new()
		js.color = Color(0.95, 0.65, 0.3)
		js.custom_minimum_size = Vector2(0, 12)
		js.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		js.size_flags_stretch_ratio = FABRIKJOB_STUNDEN
		bar.add_child(js)
	var fr: float = _research_hours()
	if fr > 0.0:
		var fs := ColorRect.new()
		fs.color = Color(0.45, 0.8, 0.45) if not _pending.is_empty() else Color(0.5, 0.5, 0.5, 0.6)
		fs.custom_minimum_size = Vector2(0, 12)
		fs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fs.size_flags_stretch_ratio = fr
		bar.add_child(fs)
	var rest_free: float = _free_hours() - fr
	if rest_free > 0.0:
		var gs := ColorRect.new()
		gs.color = Color(0.5, 0.5, 0.5, 0.6)
		gs.custom_minimum_size = Vector2(0, 12)
		gs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gs.size_flags_stretch_ratio = rest_free
		bar.add_child(gs)
	box.add_child(bar)
	var nacht := Label.new()
	nacht.text = "🌙 %d h Schlaf · noch %d h frei" % [int(SCHLAF), int(_free_hours() - (fr if not _pending.is_empty() else 0.0))]
	nacht.add_theme_font_size_override("font_size", 13)
	nacht.add_theme_color_override("font_color", Color(0.78, 0.8, 0.95))
	box.add_child(nacht)
	if auftraege.stadt.laeuft():
		_stadt_zeile(box)
	for sid in _learning.keys():
		var l := Label.new()
		var sd: Array = SKILLS[sid]
		l.text = "%s %s: %d h/Tag, noch %d Tage" % [sd[1], sd[0], int(_learn_hpd.get(sid, 0.0)), int(ceil(float(_learning[sid])))]
		l.add_theme_font_size_override("font_size", 13)
		l.add_theme_color_override("font_color", Color(0.65, 0.8, 1.0))
		_springbar(l, func() -> Variant: return "uni")
		_mit_turbo(box, l, "🎓 " + String(sd[0]))
	if lehre.laeuft != "":
		var ll := Label.new()
		ll.text = lehre.zeile()
		ll.add_theme_font_size_override("font_size", 13)
		ll.add_theme_color_override("font_color", Color(0.65, 0.8, 1.0))
		_springbar(ll, func() -> Variant: return "uni")
		box.add_child(ll)
	var nr := 0
	for pid in _pending:
		var je: float = _erf_je_stunden(pid)
		var tot: float = float(_inv_hours(pid))
		var rest: float = float(_inv_left.get(pid, tot))
		var dran: bool = nr < _erf_plaetze()
		var l2 := Label.new()
		if dran:
			l2.text = "🔧 %s: noch %s" % [PRODUCTS[pid][0], _tage_lang(rest / maxf(je, 0.1)) if fr > 0.0 else "– keine freie Zeit"]
		else:
			l2.text = "⏳ %s wartet (dann etwa %s)" % [PRODUCTS[pid][0], _tage_lang(tot / maxf(je, 0.1)) if fr > 0.0 else "–"]
		l2.add_theme_font_size_override("font_size", 13)
		l2.add_theme_color_override("font_color", Color(0.7, 1.0, 0.7))
		_springbar(l2, func() -> Variant: return _buero_id())
		_mit_turbo(box, l2, "💡 " + String(PRODUCTS[pid][0]))
		if dran:
			var pb := ProgressBar.new()
			pb.custom_minimum_size = Vector2(0, 10)
			pb.show_percentage = false
			pb.max_value = tot
			pb.value = tot - rest
			box.add_child(pb)
		nr += 1
	var arbeiten: Array = _laufende_arbeiten(false)
	for i in mini(arbeiten.size(), MAX_ZEITZEILEN):
		var la := Label.new()
		var wo: String = String(arbeiten[i][3]) if arbeiten[i].size() > 3 else ""   # wer baut (nur bei Auftraegen nach draussen)
		la.text = "%s%s: noch %s" % [arbeiten[i][0], wo, _tage_lang(float(arbeiten[i][1]))]
		la.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		la.custom_minimum_size = Vector2(250, 0)
		la.add_theme_font_size_override("font_size", 13)
		var titel: String = arbeiten[i][0]
		# Gebaut wird orange, hergestellt und verschifft violett, Lieferungen grau (Wunsch des Nutzers 2.1.2027)
		var farbe: Color = PLAN_HERSTELLEN if titel.begins_with("🏭") or titel.begins_with("🚢") else PLAN_LIEFERN if titel.begins_with("🚚") else PLAN_BAUEN
		la.add_theme_color_override("font_color", farbe)
		if titel.begins_with("🔬"):
			titel = "🔬 Labor-Ausbau"
		var wofuer: String = arbeiten[i][0]
		_springbar(la, func() -> Variant: return _arbeit_wo(wofuer))
		_mit_turbo(box, la, titel)
		if float(arbeiten[i][2]) > 0.0:
			var ab := ProgressBar.new()
			ab.custom_minimum_size = Vector2(0, 8)
			ab.show_percentage = false
			ab.max_value = float(arbeiten[i][2])
			ab.step = 0.01
			ab.value = float(arbeiten[i][2]) - float(arbeiten[i][1])
			var fuell := StyleBoxFlat.new()
			fuell.bg_color = farbe.darkened(0.2)
			ab.add_theme_stylebox_override("fill", fuell)
			box.add_child(ab)
		if titel == "👷 Fabrikarbeit":
			_job_knopf(box)
	if arbeiten.size() > MAX_ZEITZEILEN:
		var lm := Label.new()
		var rest_namen: Array = []
		for i in range(MAX_ZEITZEILEN, arbeiten.size()):   # auch die langen Arbeiten nennen, sonst fehlen sie
			rest_namen.append(String(arbeiten[i][0]).strip_edges())
		lm.text = "… und %d weitere: %s" % [arbeiten.size() - MAX_ZEITZEILEN, ", ".join(rest_namen)]
		lm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lm.custom_minimum_size = Vector2(250, 0)
		lm.add_theme_font_size_override("font_size", 13)
		box.add_child(lm)
	for pid in werkstatt:   # laufende Vertraege: Meister Hans fertigt ausser Haus, ein Jahr lang
		if _wk_einnahme(pid) <= 0.0 or sold.has(pid):
			continue
		var lw := Label.new()
		lw.text = "🤝 %s fertigt %s: jeden Monat +%d €, noch %s" % ["Sägewerk" if _wk_ort(pid) == "saegewerk" else "Gewerbehalle", PRODUCTS[pid][0], int(_wk_einnahme(pid) / 12.0), _vertrag_text(pid)]
		lw.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lw.custom_minimum_size = Vector2(250, 0)
		lw.add_theme_font_size_override("font_size", 13)
		lw.add_theme_color_override("font_color", PLAN_HERSTELLEN)
		var wk: String = _wk_ort(pid)
		_springbar(lw, func() -> Variant: return wk)
		box.add_child(lw)
	for sv in prod.serien:   # Serienvertraege in den eigenen Werken (Wunsch des Nutzers 2.1.2027: auch im Status zeigen)
		var ls := Label.new()
		var ruht: bool = prod.pausiert(sv)
		ls.text = tr("🔁 %s: %d × %s jeden Monat, noch %d Monate%s") % [tr(prod.werk_name(sv["werk"])), int(sv["n"]), tr(PRODUCTS[sv["pid"]][0]), int(sv["rest"]), tr(" · ruht, Lager voll") if ruht else ""]
		ls.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ls.custom_minimum_size = Vector2(250, 0)
		ls.add_theme_font_size_override("font_size", 13)
		ls.add_theme_color_override("font_color", Color(1.0, 0.6, 0.45) if ruht else PLAN_HERSTELLEN)
		var sw: String = String(sv["werk"])
		_springbar(ls, func() -> Variant: return prod.werk_ziel(sw))
		box.add_child(ls)
	if _last_done != "" and Time.get_ticks_msec() - _last_done_ms < 45000:
		var ld := Label.new()
		ld.text = "✔ " + _last_done
		ld.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ld.custom_minimum_size = Vector2(250, 0)
		ld.add_theme_font_size_override("font_size", 13)
		ld.add_theme_color_override("font_color", Color(1, 0.9, 0.4))
		box.add_child(ld)
	if not _etwas_laeuft() and not _ended and LEERLAUF < 1.0:
		var l3 := Label.new()
		l3.text = "🐌 Nichts in Arbeit: Die Zeit läuft langsam.\nSie wird schneller, sobald du etwas baust,\nlernst, erfindest oder bestellst."
		l3.add_theme_font_size_override("font_size", 13)
		box.add_child(l3)
	elif fr <= 0.0 and not _pending.is_empty():
		var l4 := Label.new()
		l4.text = "Keine freie Zeit zum Erfinden!"
		l4.add_theme_font_size_override("font_size", 13)
		l4.add_theme_color_override("font_color", Color(1, 0.6, 0.5))
		box.add_child(l4)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var oben: float = 10.0 + CLOCK_D + 34.0 + 8.0
	var platz: float = vp.y - oben - _hand_height() - 24.0   # endet immer ueber der Menueleiste
	rolle.custom_minimum_size.y = clampf(box.get_combined_minimum_size().y, 0.0, maxf(40.0, platz))
	_tasks_panel.reset_size()
	_tasks_panel.position = Vector2(vp.x - _tasks_panel.size.x - 10.0, oben)
	if auftraege.knopf != null:   # Knopf "Auftraege" direkt ueber dem Tagesplan (Wunsch des Nutzers 26.12.2026)
		auftraege.knopf.position = _tasks_panel.position - Vector2(0, auftraege.knopf.size.y + 4.0)

# sprung = die Verlaengerung endet mitten im Jahr. Geld gibt es jeden Monat (_monatsabrechnung), nicht hier.
func _next_year(sprung: bool = false) -> void:
	if _ended or dash == null:
		return
	var done_txt: String = "" if sprung else _advance_days(maxf(0.0, DAYS_PER_YEAR - _days_done))
	if not sprung:
		_days_done = DAYS_PER_YEAR   # auch ein uebersprungenes Jahr zaehlt ganz
	ziel.pruefen()
	_days_done = 0.0
	var alt: int = ziel.dek()
	var bleibt: bool = ziel.jahresende()   # Ziele nicht geschafft: Verlaengerung, der Kalender steht
	if not bleibt:
		var weiter: int = 10 - _year() % 10 if ziel.fertig_am >= 0.0 else 1   # alles geschafft: gleich ins naechste Jahrzehnt
		if weiter > 1:
			ziel.ueberspringen(weiter - 1)
		TimelineManager.advance_time(weiter)
	if _ki != null:
		var kg: Array = klima.ereignis(_year())
		var zt: String = ziel.ki_text(_year())
		if bleibt:
			_ki.zeige(ziel.ki_verlaengerung())
		elif not kg.is_empty():
			_ki.zeige("%s %d: %s\n%s%s" % [kg[0], _year(), kg[1], kg[2], "\n\n" + zt if zt != "" else ""], KIHelferScript.ROBOTER_NEU, klima.quiz_frage(_year()))
		elif zt != "":
			_ki.zeige(zt)
		else:
			_ki.sage("jahr_neu", {"jahr": _year()})
		if dash != null and float(dash.player_capital) < 500.0:
			_ki.sage("geld_knapp")
	var natur_t: float = 0.0
	_zuzug = int(round(_zu_summe))   # was im Jahr Monat fuer Monat kam
	_wegzug = int(round(_weg_summe))
	_zu_summe = 0.0
	_weg_summe = 0.0
	_wohn_arbeit_melden()
	if not bleibt:
		brach.jahr()
	if not sprung:
		natur_t = _natur_co2()
		_cut_co2(natur_t)
		_cut_co2(-_co2_neue_leute())   # mehr Leute, mehr CO2
	var built_txt: String = _advance_construction()
	dash.update_dashboard_ui()
	var plus: float = projekte.summe(projekte.einnahmen()) - projekte.summe(projekte.ausgaben())
	var msg := "%s %d: Jeden Monat %s%s €" % ["⏳ Verlängerung" if bleibt else "Jahr", TimelineManager.current_year, "+" if plus >= 0.0 else "", projekte.punkte(plus)]
	for epid in researched:
		if epid != "stahl" and epid in SMALL_ORDER and _res_year(epid) + _life(epid) == _year():
			msg += "\n⏳ %s verkaufen sich nicht mehr: Die Zeit dafür ist vorbei. Erfinde etwas Neues!" % PRODUCTS[epid][0]
	if not sprung:
		msg += "\n🌳 Natur und Container haben %s t CO2 gespart." % str(snappedf(natur_t, 0.1))
	if not sprung and _co2_neue_leute() >= 0.05:
		msg += "\n🚗 Neue Einwohner heizen und fahren: +%s t CO2." % str(snappedf(_co2_neue_leute(), 0.1))
	msg += "\nEinwohner: %d (⬆ %d Zuzug, ⬇ %d Wegzug, Zufriedenheit %d %%)" % [int(population), _zuzug, _wegzug, int(_zufrieden())]
	if _wegzug > _zuzug and _luft_not() > 0.0:
		msg += "\n😷 Die Leute ziehen weg, weil die Luft krank macht. Bau Filter für die Werke!"
		if _ki != null:
			_ki.zeige("😷 Max, %d Menschen sind weggezogen: Feinstaub %d µg macht krank! Bau Filter, verkauf sie an die Werke und pflanz Bäume. Unter %d µg bleiben die Leute." % [_wegzug - _zuzug, int(klima.menge("staub")), int(STAUB_GUT)])
	if population >= ZIEL_EINWOHNER and not _awards.has("einwohner"):
		_awards["einwohner"] = true
		msg += "\n🎉 %d Einwohner! Smogville ist zur Großstadt gewachsen." % int(ZIEL_EINWOHNER)
	if built_txt != "":
		msg += "\n" + built_txt
	if done_txt != "":
		msg += "\n" + done_txt
	var award: String = _check_awards()
	if award != "":
		msg += "\n" + award
	var qmsg: String = _check_quests()
	if qmsg != "":
		msg += "\n" + qmsg
	if not bleibt and _year() % 10 == 0 and _year() >= 1990 and String(MAX_FAHRT[_fahrt_nr()][4]) != "":
		msg += "\n" + String(MAX_FAHRT[_fahrt_nr()][4])
	if not bleibt and _year() % 10 == 0 and _year() >= 1990:
		msg += "\n🧑 Max ist älter geworden: Jetzt ist er %s." % _max_rolle_name()
	if TimelineManager.current_year >= END_YEAR:
		_ended = true
		if dash.current_co2 <= ZIEL_REST or not bleibt:
			msg = "2040! CO2 = 0. Smogville ist die Greenest City of the Century!"
		else:
			msg = "2040! Noch %s t CO2 übrig. Das Ziel wurde nicht ganz erreicht." % str(int(dash.current_co2))
		msg += "\nEinwohner: %d von %d (Start: 5000)." % [int(population), int(ZIEL_EINWOHNER)]
	_show_toast(msg)
	if _popup.visible:
		_show_popup("")
	_grundpreise_neu()
	if ziel.dek() != alt or _ended:
		_toast.visible = _ended   # das Zeugnis zeigt alles Wichtige
		ziel.neues_jahrzehnt(alt)
		if _dekaden_grund() > 0:
			_refresh_all()
			_layout()

# Mehr Preise, damit Max zu mehr Geld kommt (Wunsch des Nutzers, 20.12.2026).
# [Id, Zeichen, Name, Wert, Grenze, Bedingung]; das Geld waechst mit den Jahrzehnten (DEKADE_PREIS, hoechstens x4)
const PREIS_LISTE := [
	["umwelt", "🌿", "Deutscher Umweltpreis", "umgebaut", 1, "Baue ein altes Werk sauber um."],
	["jugendforscht", "🔬", "Preis „Jugend forscht“", "ideen", 10, "Mach 10 Erfindungen."],
	["erfinder", "💡", "Erfinderpreis der Stadt", "ideen", 30, "Mach 30 Erfindungen."],
	["filter5", "🧯", "Saubere-Luft-Preis", "filter", 5, "Bau 5 Filter in Werke ein."],
	["himmel", "🌞️", "Blauer-Himmel-Preis", "staub", 40, "Bring den Feinstaub unter 40 µg."],
	["muell", "♻️", "Müll-Spar-Preis", "muell", 150, "Bring den Restmüll unter 150 kg je Einwohner."],
	["wasser", "💧", "Sauberes-Wasser-Preis", "wasser", 60, "Bring das Wasser auf 60 % sauber."],
	["strom", "⚡", "Energiewende-Preis", "strom", 25, "Mach 25 % des Stroms sauber."],
	["wachsen", "🏙️", "Stadt-wächst-Preis", "einwohner", 6000, "Bring die Stadt auf 6.000 Einwohner."],
	["gluecklich", "😊", "Glückliche-Stadt-Preis", "zufrieden", 80, "Bring die Zufriedenheit auf 80 %."],
	["quiz", "🧠", "Klimawissen-Preis", "quiz", 10, "Beantworte 10 Quizfragen richtig."],
	["co2_300", "🌍", "Klimaschutz-Preis", "co2", 300, "Bring das CO2 unter 300 t."],
	["co2_100", "🌍", "Großer Klimapreis", "co2", 100, "Bring das CO2 unter 100 t."],
]
const PREIS_GELD := {"umwelt": 40000.0, "jugendforscht": 8000.0, "erfinder": 20000.0, "filter5": 12000.0, "himmel": 15000.0, "muell": 15000.0, "wasser": 12000.0, "strom": 25000.0, "wachsen": 20000.0, "gluecklich": 20000.0, "quiz": 6000.0, "co2_300": 50000.0, "co2_100": 80000.0}

func _preis_geld(pr: Array) -> float:
	return float(PREIS_GELD[pr[0]]) * minf(4.0, float(DEKADE_PREIS[clampi(_year() / 10 * 10, 1980, 2030)]))

func _preis_erreicht(was: String, grenze: float) -> bool:
	match was:
		"umgebaut":
			return objs.any(func(o): return o["owner"] == "player" and o["type"] == "umgebaut")
		"ideen":
			return researched.filter(func(p): return p != "stahl").size() >= grenze
		"filter":
			var n := 0
			for w in filt.eingebaut:
				n += (filt.eingebaut[w] as Array).size()
			return n >= grenze
		"quiz":
			return klima.quiz.values().filter(func(v): return int(v) > 0).size() >= grenze
		"staub", "muell", "co2":
			return ziel.stand(was) < grenze
	return ziel.stand(was) >= grenze

# Auszeichnungen aus dem Handbuch (einmalige Geld-Boni)
# Preis-Fenster erst zeigen, wenn das Zeugnis des Jahrzehnts zu ist
func _nach_zeugnis(text: String, preis: String, ja: Callable, titel: String, knopf: String, nur: bool) -> void:
	await get_tree().process_frame
	while ziel.zeugnis_offen():
		await get_tree().create_timer(0.3).timeout
	_confirm_buy(text, preis, ja, titel, knopf, nur)

func _check_awards() -> String:
	var text := ""
	if not _awards.has("innovation"):
		for o in objs:
			if o["owner"] == "player" and _is_clean(String(o["type"])):
				_awards["innovation"] = true
				dash.player_capital += 50000.0
				text += "Innovationspreis der Region: einmalig +50.000 € Fördergeld!"
				_nach_zeugnis.call_deferred("Dein erstes sauberes Gebäude steht! Die Region belohnt das mit dem Innovationspreis: Du bekommst einmalig 50.000 €.", "", func(): pass, "🏆 Innovationspreis", "Super!", true)
				break
	for pr in PREIS_LISTE:
		if _awards.has(pr[0]) or not _preis_erreicht(String(pr[3]), float(pr[4])):
			continue
		_awards[pr[0]] = true
		var geld: float = _preis_geld(pr)
		dash.player_capital += geld
		if text != "":
			text += "\n"
		text += "%s %s: einmalig +%s €!" % [pr[1], pr[2], projekte.punkte(geld)]
		_nach_zeugnis.call_deferred("Glückwunsch, Max! Du hast einen Preis gewonnen: %s. Dafür gibt es einmalig %s €." % [pr[2], projekte.punkte(geld)], "", func(): pass, "%s %s" % [pr[1], pr[2]], "Super!", true)
		break   # hoechstens ein Preis auf einmal
	if text != "":
		dash.update_dashboard_ui()
	return text

func _build_quest_ui() -> void:
	_quest_label = Label.new()
	_quest_label.z_index = 58
	_quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_label.add_theme_font_size_override("font_size", 20)
	_quest_label.add_theme_color_override("font_color", Color(0.15, 0.1, 0.05))
	var qs := StyleBoxFlat.new()
	qs.bg_color = Color(0.95, 0.9, 0.78)
	qs.border_color = Color(0.35, 0.22, 0.1)
	qs.set_border_width_all(4)
	qs.set_corner_radius_all(12)
	qs.content_margin_left = 14
	qs.content_margin_right = 14
	qs.content_margin_top = 8
	qs.content_margin_bottom = 8
	_quest_label.add_theme_stylebox_override("normal", qs)
	_quest_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_area.add_child(_quest_label)
	_arrow = Label.new()
	_arrow.text = "⬇️"
	_arrow.z_index = 57
	_arrow.add_theme_font_size_override("font_size", 40)
	_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_area.add_child(_arrow)
	var tw := create_tween()
	tw.set_loops()
	tw.tween_method(func(v: float): _arrow_off = v; _place_arrow(), 0.0, -14.0, 0.5)
	tw.tween_method(func(v: float): _arrow_off = v; _place_arrow(), -14.0, 0.0, 0.5)
	_update_quest_ui()

func _update_quest_ui() -> void:
	if _quest_label == null:
		return
	var q: Dictionary = QUESTS[mini(_quest_i, QUESTS.size() - 1)]
	# Kein Karten-Ziehen mehr: die K.I. gibt den Auftrag direkt aus
	_quest_drawn = true
	_quest_label.text = "🤖 K.I. sagt (Auftrag %d/%d):\n%s" % [_quest_i + 1, QUESTS.size(), q["text"]]
	_quest_label.visible = false   # nicht fest anzeigen: Max fragt die K.I. (Knopf unten links)
	_place_quest()
	_place_arrow()

func _draw_quest() -> void:
	_quest_drawn = true
	_update_quest_ui()
	# Karte umdrehen
	_quest_label.pivot_offset = Vector2(_quest_label.size.x / 2.0, 0)
	_quest_label.scale = Vector2(0.0, 1.0)
	var tw := create_tween()
	tw.tween_property(_quest_label, "scale:x", 1.0, 0.35)

func _place_quest() -> void:
	if _quest_label == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	if _ki != null:
		_ki.platziere(CLOCK_D + 20.0)   # links neben der Uhr
	var w: float = minf(vp.x - 40.0, 780.0)
	_quest_label.custom_minimum_size = Vector2(w, 0)
	_quest_label.size = Vector2(w, 0)
	_quest_label.reset_size()
	_quest_label.position = Vector2((vp.x - w) / 2.0, 6.0)
	call_deferred("_fix_quest_size")

func _fix_quest_size() -> void:
	if _quest_label != null:
		_quest_label.size = Vector2(_quest_label.custom_minimum_size.x, 0)

func _center_on(img_pos: Vector2) -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var img_px: Vector2 = _welt.welt_groesse() * _scale
	_pan = vp / 2.0 - ((vp - img_px) / 2.0 + img_pos * _scale)
	_layout()

func _place_arrow() -> void:
	if _arrow == null:
		return
	var q: Dictionary = QUESTS[mini(_quest_i, QUESTS.size() - 1)]
	var tid: String = String(q["target"])
	_arrow.visible = Time.get_ticks_msec() < _arrow_bis and tid != "" and not _find(tid).is_empty()
	if not _arrow.visible:
		return
	var r: Rect2 = _find(tid)["rect"]
	var top: Vector2 = Vector2(r.position.x + r.size.x * 0.5, r.position.y + r.size.y * 0.25)
	_arrow.position = _offset + top * _scale - Vector2(24, 54) + Vector2(0, _arrow_off)

func _quest_done(i: int) -> bool:
	match String(QUESTS[i]["id"]):
		"q1": return "taschenlampe" in researched or "taschenlampe" in _pending
		"q2":   # irgendein eigenes Grundstueck zaehlt
			var feld: Dictionary = _find("plot_empty_field")   # leer = schon mit dem Nachbarn zusammengelegt
			return feld.is_empty() or feld["owner"] == "player" or objs.any(func(o): return o["owner"] == "player" and (NEW_BUILDINGS.has(o["type"]) or o["type"] == "leer"))
		"q3":
			for o in objs:
				if o["owner"] == "player" and _is_clean(String(o["type"])):
					return true
			return false
		"q4": return not skills.is_empty() or not _learning.is_empty()
		"q5": return researched.any(func(p): return PRODUCT_ORDER.has(p) and p != "stahl")
		"q6": return _find("fabrik")["owner"] == "player" and _find("fabrik")["type"] == "umgebaut"
	return false

# Prueft, ob der aktuelle K.I.-Auftrag erfuellt ist; gibt eine Meldung zurueck
func _check_quests() -> String:
	var msg := ""
	while _quest_i < QUESTS.size() - 1 and _quest_done(_quest_i):
		var rw: float = float(QUESTS[_quest_i]["reward"])
		msg += "Auftrag erfüllt!"
		if _ki != null:
			_ki.sage("auftrag_fertig", {"nr": _quest_i + 1})
		if rw > 0.0 and dash != null:
			dash.player_capital += rw
			dash.update_dashboard_ui()
			msg += " Belohnung +%d EUR." % int(rw)
		msg += " "
		_quest_i += 1
		_quest_drawn = false
		if _ki != null:
			_ki.call_deferred("sage", "auftrag_neu")
	_update_quest_ui()
	return msg.strip_edges()

# Breite Scrollbalken, gut zu greifen (gilt fuer das ganze Spiel)
func _breite_scrollbalken() -> void:
	var th: Theme = ThemeDB.get_default_theme()
	var farben := {"scroll": Color(0, 0, 0, 0.45), "grabber": Color(0.85, 0.65, 0.3), "grabber_highlight": Color(1.0, 0.8, 0.4), "grabber_pressed": Color(1.0, 0.9, 0.55)}
	for typ in ["VScrollBar", "HScrollBar"]:
		for name in farben.keys():
			var sb := StyleBoxFlat.new()
			sb.bg_color = farben[name]
			sb.set_corner_radius_all(8)
			sb.set_content_margin_all(11)   # 22 Pixel breit
			th.set_stylebox(name, typ, sb)

# Runder Knopf: Ecken so gross wie der halbe Knopf
func _rund_kasten(farbe: Color, rand: Color) -> StyleBoxFlat:
	var sb := _leisten_kasten(farbe, rand, 2)
	sb.set_corner_radius_all(int(RUND_D / 2.0))
	sb.corner_detail = 16
	sb.set_content_margin_all(2)
	return sb

# Lupe mit Minus oder Plus fuer die Zoom-Knoepfe: klein = Karte kleiner, gross = Karte groesser
func _zeichne_lupe(b: Button, gross: bool) -> void:
	var r: float = 11.0 if gross else 8.0
	var m: Vector2 = b.size / 2.0 - Vector2.ONE * r * 0.3
	var schraeg := Vector2.ONE.normalized()
	b.draw_line(m + schraeg * r, m + schraeg * (r * 2.05), Color(0.95, 0.72, 0.3), 5.5 if gross else 4.5, true)
	b.draw_circle(m, r, Color(0.72, 0.9, 1.0, 0.95), true, -1.0, true)
	b.draw_circle(m, r, Color(1.0, 0.95, 0.82), false, 2.5, true)
	var z: float = r * 0.52
	b.draw_line(m - Vector2(z, 0), m + Vector2(z, 0), Color(0.12, 0.2, 0.3), 3.0)
	if gross:
		b.draw_line(m - Vector2(0, z), m + Vector2(0, z), Color(0.12, 0.2, 0.3), 3.0)

func _leisten_kasten(farbe: Color, rand: Color, dicke: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = farbe
	sb.border_color = rand
	sb.set_border_width_all(dicke)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	return sb

# Obere Zeile der Leiste: nur Kennzahlen, keine Knoepfe. [Schluessel, Ueberschrift, Antippen zeigt]
const KENNZAHLEN := [
	["geld", "Geld", "inventar"], ["monat", "im Monat", "inventar"], ["jahr", "Jahr", ""],
	["co2", "CO2", "co2"], ["staub", "Feinstaub", "co2"], ["muell", "Restmüll", "co2"], ["wasser", "Wasser", "co2"], ["strom", "Sauberer Strom", "co2"],
	["einwohner", "Einwohner", "leute"], ["ohne", "ohne Arbeit", "leute"], ["zufrieden", "zufrieden", "leute"],
]
var _kennzahl: Dictionary = {}   # Schluessel -> Label mit dem Wert

func _kennzahlen_bauen() -> void:
	for k in KENNZAHLEN:
		if not _kennzahl.is_empty():
			var strich := ColorRect.new()
			strich.color = Color(1, 1, 1, 0.14)
			strich.custom_minimum_size = Vector2(1, 0)
			strich.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_info_bar.add_child(strich)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", -2)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for i in 2:
			var l := Label.new()
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.add_theme_font_size_override("font_size", 12 if i == 0 else 17)
			l.add_theme_color_override("font_color", Color(0.78, 0.72, 0.6) if i == 0 else Color(0.97, 0.94, 0.86))
			v.add_child(l)
			if i == 0:
				l.text = k[1]
			else:
				_kennzahl[k[0]] = l
		var detail: String = k[2]
		if detail != "":
			v.tooltip_text = "Antippen: genauer ansehen"
			v.gui_input.connect(func(ev):
				if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
					if detail == "leute" and (projekte.fenster == null or projekte.lager_modus or projekte.reiter != "leute"):   # die Einwohner stehen in der Uebersicht
						if projekte.fenster != null:
							_close_sel()
						projekte.reiter = "leute"
						_set_cat("inventar")
					elif detail in ["inventar", "leute"]:   # Einnahmen und Ausgaben stehen in der Uebersicht
						_set_cat("inventar")
					else:
						_open_detail(detail))
		_info_bar.add_child(v)

func _setze_kennzahl(k: String, wert: String, farbe: Color = Color(0.97, 0.94, 0.86)) -> void:
	var l: Label = _kennzahl[k]
	if l.text != wert:
		l.text = wert
	if l.get_theme_color("font_color") != farbe:
		l.add_theme_color_override("font_color", farbe)

# Untere Zeile: grosse helle Knoepfe, der offene Reiter ist gelb
func _stil_reiter(b: Button) -> void:
	var dunkel := Color(0.2, 0.12, 0.04)
	b.add_theme_font_size_override("font_size", 17)
	for n in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(n, dunkel)
	b.add_theme_stylebox_override("normal", _leisten_kasten(Color(0.93, 0.88, 0.76), Color(0.55, 0.38, 0.18), 2))
	b.add_theme_stylebox_override("hover", _leisten_kasten(Color(1.0, 0.96, 0.85), Color(0.85, 0.62, 0.25), 2))
	for n in ["pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(n, _leisten_kasten(Color(1.0, 0.76, 0.22), Color(0.4, 0.25, 0.08), 2))
	b.custom_minimum_size.y = 42.0
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _build_hand() -> void:
	_breite_scrollbalken()
	_hand = PanelContainer.new()
	_hand.minimum_size_changed.connect(_place_hand, CONNECT_DEFERRED)   # wird die Leiste hoeher, rueckt sie nach oben
	_hand.z_index = 45
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.13, 0.1, 0.07, 0.96)
	st.border_color = Color(0.85, 0.62, 0.25)
	st.border_width_top = 3
	st.content_margin_left = 8
	st.content_margin_right = 8
	st.content_margin_top = 6
	st.content_margin_bottom = 6
	_hand.add_theme_stylebox_override("panel", st)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	_hand.add_child(vb)
	_info_bar = HBoxContainer.new()
	_info_bar.add_theme_constant_override("separation", 6)
	vb.add_child(_info_bar)
	_kennzahlen_bauen()
	_hand_tabs = HBoxContainer.new()
	_hand_tabs.add_theme_constant_override("separation", 5)
	vb.add_child(_hand_tabs)
	for c in CATEGORIES:
		var tb := Button.new()
		tb.text = String(c[1])
		tb.toggle_mode = true
		tb.focus_mode = Control.FOCUS_NONE
		var cid: String = c[0]
		tb.pressed.connect(func():
			if _plan_mode:   # ein Knopf unten beendet das Verschieben, sonst liegt das Band ueber dem Fenster (2.1.2027)
				_set_plan_mode(false)
			_set_cat(cid))
		tb.set_meta("cat", cid)
		_stil_reiter(tb)
		_hand_tabs.add_child(tb)
	var nb := Button.new()
	nb.text = "⚙️ Einstellungen"
	nb.focus_mode = Control.FOCUS_NONE
	nb.pressed.connect(_einstellungen)
	_stil_reiter(nb)
	_hand_tabs.add_child(nb)
	_area.add_child(_hand)
	# Auswahlfenster: oeffnet sich beim Klick auf einen Reiter
	_sel_win = PanelContainer.new()
	_sel_win.z_index = 70   # ueber dem Tagesplan (66), wie Bauen und Uebersicht
	_sel_win.visible = false
	var ws := StyleBoxFlat.new()
	ws.bg_color = Color(0.12, 0.09, 0.06, 0.96)
	ws.border_color = Color(0.55, 0.38, 0.18)
	ws.set_border_width_all(4)
	ws.set_corner_radius_all(10)
	ws.set_content_margin_all(8)
	_sel_win.add_theme_stylebox_override("panel", ws)
	var wv := VBoxContainer.new()
	wv.add_theme_constant_override("separation", 6)
	_sel_win.add_child(wv)
	# Kopfzeile: hebt sich deutlich ab und bleibt beim Scrollen stehen
	var kopf := PanelContainer.new()
	var ks := StyleBoxFlat.new()
	ks.bg_color = Color(1.0, 0.76, 0.22)
	ks.set_corner_radius_all(8)
	ks.content_margin_left = 14
	ks.content_margin_right = 6
	ks.content_margin_top = 4
	ks.content_margin_bottom = 4
	kopf.add_theme_stylebox_override("panel", ks)
	wv.add_child(kopf)
	var wh := HBoxContainer.new()
	kopf.add_child(wh)
	_sel_title = Label.new()
	_sel_title.add_theme_font_size_override("font_size", 28)
	_sel_title.add_theme_color_override("font_color", Color(0.18, 0.1, 0.02))
	_sel_title.add_theme_color_override("font_outline_color", Color(0.18, 0.1, 0.02))
	_sel_title.add_theme_constant_override("outline_size", 1)
	_sel_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wh.add_child(_sel_title)
	var xb := Button.new()
	xb.text = "✖"
	xb.focus_mode = Control.FOCUS_NONE
	xb.custom_minimum_size = Vector2(48, 40)
	xb.pressed.connect(_close_sel)
	wh.add_child(xb)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	wv.add_child(sc)
	_hand_rows = VBoxContainer.new()
	_hand_rows.add_theme_constant_override("separation", 10)
	_hand_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(_hand_rows)
	_neue_zeile()
	_area.add_child(_sel_win)
	_sel_win.visibility_changed.connect(func():   # sonst faengt die Uhr das Antippen von ✖ ab (28.12.2026)
		if _sel_win.visible:
			_sel_win.move_to_front()
			_toast.move_to_front())   # Meldungen liegen auch darueber
	_rebuild_hand(true)

func _set_cat(cid: String) -> void:
	if _plan_mode:   # sonst liegt das Band ueber dem Fenster und man kommt nicht mehr hinaus (2.1.2027)
		_set_plan_mode(false)
	var laden_offen: bool = _shop_panel != null
	if laden_offen:
		_toggle_shop()
	if cid == "d_co2":
		var klima_offen: bool = _sel_open and _cat == cid
		_close_sel()
		if not klima_offen:
			_open_detail("co2")
		return
	if cid == "shop":   # Max geht in den Laden (erst dort das Fenster, Wunsch des Nutzers 22.12.2026)
		_close_sel()
		if not laden_offen and not _ohne_umweg() and not _find("werkzeugladen").is_empty() and not _im_raum("werkzeugladen"):
			_zum_werkzeug(_fuehrung_werkzeug())
		elif not laden_offen:
			_toggle_shop()
		_place_hand.call_deferred()
		return
	if cid == "inventar" or cid == "lager":   # Uebersicht: Max' Projekte, Lager: nur Vorrat
		var ueb_offen: bool = projekte.fenster != null and projekte.lager_modus == (cid == "lager")
		_close_sel()
		if not ueb_offen:
			_cat = cid
			projekte.lager_modus = cid == "lager"
			projekte.auf()
			_rebuild_hand(true)
		return
	if cid == "kaufen":   # gehoert zum Bauen-Fenster
		_close_sel()
		_bau_filter = "kauf"
		_katalog_auf("bauen")
		return
	if cid in ["bauen", "erfinden"]:   # grosses Fenster nach Jahrzehnten
		var war_offen: bool = _katalog_art == cid
		_close_sel()
		# Ist auf der Karte ein eigenes leeres Grundstueck markiert, wird darauf gebaut
		_bau_wunsch = String(_current["id"]) if _popup.visible and not _current.is_empty() and (_eigen_leer(_current) or _berg_platz(_current) and _current["owner"] == "player" and _current["type"] == "leer") else ""
		if _bau_filter == "kauf" or _bau_filter.begins_with("z_") or _nur_wohnen:
			_bau_filter = "wohnen" if _gefoerdert(_find(_bau_wunsch)) else "alle"
			_nur_wohnen = _bau_filter == "wohnen"
		if not war_offen:
			_hier_vor = _bau_wunsch != ""
			_katalog_auf(cid)
		return
	_katalog_zu()
	if _sel_open and _cat == cid:
		_close_sel()
		return
	_cat = cid
	_sel_open = true
	_sel_win.visible = true
	for c in CATEGORIES:
		if c[0] == cid:
			_sel_title.text = String(c[1])
	_rebuild_hand(true)
	_place_sel()

func _close_sel() -> void:
	_katalog_zu()
	_sel_open = false
	if _sel_win != null:
		_sel_win.visible = false
	for t in _hand_tabs.get_children():
		if t is Button and t.has_meta("cat"):
			t.button_pressed = false

func _place_sel() -> void:
	if _sel_win == null:
		return
	# gleiche Groesse und Lage wie Bauen, Uebersicht und Shop: mittig (Wunsch des Nutzers 22.12.2026)
	var fr: Rect2 = fenster_rahmen()
	_sel_win.custom_minimum_size = fr.size
	_sel_win.size = fr.size
	_sel_win.position = fr.position.round()

# Status einer Erfindung: [Kurztext, Beschreibung]
func _inv_status(pid: String) -> Array:
	var pd: Array = PRODUCTS[pid]
	if sold.has(pid):
		return ["verkauft", "Einmalig verkauft (%d) für %d EUR.\nKeine laufenden Einnahmen mehr." % [int(deal_year.get(pid, 0)), int(sold[pid])]]
	if _nur_produktion(pid):
		return ["produzieren", "Jetzt selbst produzieren: %s. Erst Material besorgen, dann bauen, dann verkaufen." % prod.werk_text(pid)]
	if licenses.has(pid):
		var rate: float = float(licenses[pid])
		return ["Provision %d %%" % int(rate * 100.0), "Fabrik zahlt jeden Monat %d € (%d %% vom Umsatz).\nDer Vertrag läuft noch %s.\nBisher erhalten: %d EUR." % [int(_license_revenue(pid) * rate / 12.0), roundi(rate * 100.0), _vertrag_text(pid), int(lic_earned.get(pid, 0.0))]]
	if FABRIK_NO.has(pid):
		return ["Eigenbau", "Die Fabrik nimmt es nicht. Wir bauen selbst: %d Stück im Jahr, etwa %d € im Monat." % [int(_eigenbau(pid)), int(_eigenbau(pid) * float(pd[1]) * gewinn_faktor() / 12.0)]]
	if filt.FILTER.has(pid):
		return ["erfunden", "Jetzt bauen: selbst in deiner Montagehalle (billiger) oder bei Meister Hans in der Gewerbehalle. Danach an eine Fabrik verkaufen."]
	if pid in SMALL_ORDER:
		return ["Eigenbau", "Wir bauen selbst: %d Stück im Jahr, etwa %d € im Monat.\nTipp: Der Fabrik-Chef zahlt mehr: jeden Monat eine Provision oder einmalig den Kaufpreis." % [int(_eigenbau(pid)), int(_eigenbau(pid) * float(pd[1]) * gewinn_faktor() / 12.0)]]
	return ["erfunden", "Im Spiel freigeschaltet."]

func _site_count() -> int:
	var n := 0
	for o in objs:
		if o["type"] == "baustelle" or o["type"] == "abriss":
			n += 1
	return n

func _own_sales() -> float:
	var own: float = 0.0
	for sp in SMALL_ORDER:
		if sp in researched and not sold.has(sp) and _aktiv(sp):
			own += _eigenbau(sp) * float(PRODUCTS[sp][1]) * gewinn_faktor()
	return own

func _update_info_bar() -> void:
	if _info_bar == null or dash == null:
		return
	var einn: float = projekte.summe(projekte.einnahmen()) - projekte.summe(projekte.ausgaben())
	var gut := Color(0.62, 0.9, 0.5)
	var schlecht := Color(1.0, 0.6, 0.45)
	var gold := Color(1.0, 0.83, 0.35)
	_setze_kennzahl("geld", "💶 %s €" % projekte.punkte(dash.player_capital), gold)
	get_tree().call_group("geld_schild", "set_text", "💶 %s €   " % projekte.punkte(dash.player_capital))
	_setze_kennzahl("monat", "%s%s €" % ["+" if einn >= 0.0 else "", projekte.punkte(einn)], gut if einn >= 0.0 else schlecht)
	_setze_kennzahl("co2", klima.menge_text("co2"), gut if dash.current_co2 <= _plan_target() else schlecht)
	_setze_kennzahl("muell", klima.menge_text("muell"), gut if klima.restmuell() <= 130.0 else schlecht)   # gruen = so wenig wie heute in echt
	_setze_kennzahl("jahr", str(_year()), gold)
	_setze_kennzahl("staub", klima.menge_text("staub"), gut if klima.feinstaub() <= klima.staub_grenze(_year()) else schlecht)
	var l: Dictionary = _leute()
	_setze_kennzahl("einwohner", projekte.punkte(population))
	for k in ["wasser", "strom"]:
		var w: float = klima.wert(k)
		_setze_kennzahl(k, "%d %%" % int(w), gut if w >= 50.0 else schlecht)
	_setze_kennzahl("ohne", projekte.punkte(float(l["ohne"])))
	var z: float = _zufrieden()
	_setze_kennzahl("zufrieden", "%s %d %%" % ["😀" if z >= 70.0 else ("🙂" if z >= 50.0 else ("😐" if z >= 35.0 else "😠")), int(z)], gut if z >= 50.0 else schlecht)
	if _sel_open and _cat.begins_with("d_"):
		_rebuild_hand()

func _open_detail(kind: String) -> void:
	var cid := "d_" + kind
	if _sel_open and _cat == cid:
		_close_sel()
		return
	if _plan_mode:
		_set_plan_mode(false)
	_cat = cid
	_sel_open = true
	_sel_win.visible = true
	var titles := {"co2": "🌍 Umwelt und Klima"}
	_sel_title.text = String(titles[kind])
	_rebuild_hand(true)
	_place_sel()

func _detail_cards(kind: String) -> void:
	match kind:
		"co2":
			_klima_zeile("⬇️ Diese drei müssen runter", "")
			_neue_zeile()
			var dazu := {"co2": "Ziel 2040: 0 t", "staub": "Grenzwert %d" % int(klima.staub_grenze(_year())), "muell": "%d %% Recycling" % int(klima.wert("recycling"))}
			for hk in klima.HAUPT:
				var hd: Dictionary = klima.HAUPT[hk]
				var karte: Control = _card(hd["emoji"], hd["kurz"], "%s, %s" % [klima.menge_text(hk), dazu[hk]], hd["text"], true, Callable())
				karte.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_hand_cards.add_child(karte)
			_klima_zeile("🏭 Die größten Verschmutzer (antippen zum Ansehen)", "")
			_neue_zeile()
			for v in _verschmutzer().slice(0, 6):
				var oid: String = v["id"]
				var vk: Control = _card("🏭", v["name"], v["werte"], v["hilft"], true, func(): _ansehen(oid))
				vk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_hand_cards.add_child(vk)
			_klima_zeile("⬆️ Diese zwei müssen rauf", "")
			_neue_zeile()
			var welt: Array = klima.welt_text(_year())
			var unten: Array = []
			for k in ["wasser", "strom"]:
				var wt: Dictionary = klima.WERTE[k]
				unten.append(_card(wt["emoji"], wt["name"], "%d %%" % int(klima.wert(k)), wt["text"], true, Callable(), "fertig" if klima.wert(k) >= 50.0 else ""))
			unten.append(_card("🌍", "CO2 in der Luft der Welt", welt[0], welt[1], true, Callable()))
			for wk in unten:
				wk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_hand_cards.add_child(wk)
			_klima_zeile("🔬 Forschung wird immer besser", "Jede Technik baut auf der davor auf. Hast du die Schritte davor erfunden, forschst du schneller.")
			for k in klima.LINIEN:
				_klima_zeile("%s %s" % [klima.LINIEN[k][0], klima.LINIEN[k][1]], "%s\n%s" % [klima.LINIEN[k][2], klima.linie_verlauf(k)], false)
			var jahre: Array = klima.GESCHICHTE.keys().filter(func(j): return j <= _year())
			jahre.reverse()
			_klima_zeile("📅 Echte Klimageschichte", "Ab 1981 steht hier, was auf der Welt wirklich passiert ist." if jahre.is_empty() else "Das ist wirklich passiert. Das Neueste steht oben. Quiz gelöst: %d von %d." % [jahre.filter(klima.quiz_geloest).size(), jahre.size()])
			for j in jahre:
				var g: Array = klima.GESCHICHTE[j]
				var kz: Control = _klima_zeile("%s %d: %s%s" % [g[0], j, g[1], "   ✔ Quiz gelöst" if klima.quiz_geloest(j) else ""], g[2], false)
				if not klima.quiz_geloest(j) and _ki != null:
					var qb := Button.new()
					qb.text = "❓ Quizfrage"
					qb.focus_mode = Control.FOCUS_NONE
					qb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
					qb.pressed.connect(func(): _ki.frag_quiz(klima.quiz_frage(j)))
					kz.get_child(0).add_child(qb)

# Wer verschmutzt am meisten? CO2 und Feinstaub zusammen gewertet, die Schlimmsten zuerst
func _verschmutzer() -> Array:
	var l: Array = []
	var co2_alle := 0.0
	var staub_alle := 0.0
	for o in objs:
		var co2: float = float(o.get("emission", 0.0)) + float(AUSSTOSS.get(o["type"], 0.0))
		var staub := 0.0
		if klima.SCHMUTZ.has(o["id"]) and float(o.get("emission", 0.0)) > 0.0:
			staub = -klima.punkte_von(o, "luft") * klima.STAUB_JE_PUNKT
		if co2 <= 0.0 and staub <= 0.0:
			continue
		co2_alle += co2
		staub_alle += staub
		var hilft: String = "💡 " + _verschmutzer_tipp(o)
		var nm: String = String(NEW_BUILDINGS[o["type"]][0]) if NEW_BUILDINGS.has(o["type"]) else String(o["name"])
		l.append({"id": String(o["id"]), "name": nm, "co2": co2, "staub": staub, "hilft": hilft,
			"werte": "%d t CO2%s" % [int(round(co2)), " · %d µg Feinstaub" % int(round(staub)) if staub >= 0.5 else ""]})
	var rang := func(v): return v["co2"] / maxf(1.0, co2_alle) + v["staub"] / maxf(1.0, staub_alle)
	l.sort_custom(func(a, b): return rang.call(a) > rang.call(b))
	return l

# Was man bei diesem Verschmutzer jetzt wirklich tun kann
func _verschmutzer_tipp(o: Dictionary) -> String:
	var id: String = String(o["id"])
	if AUSSTOSS.has(o["type"]):
		return "Später durch Sonne, Wind und Wasser ersetzen und abreißen."
	if _im_umbau(o):
		return "Wird gerade umgebaut."
	var filter_platz: bool = filt.WERKE.has(id) and filt.FILTER.keys().any(func(f): return not filt._ist_co2(f) and filt.platz(id, f) > 0)
	var t: Array = []
	if o["owner"] == "player":
		t.append("Sauber umbauen: dann 0 t CO2.")
	elif brach.vor_start(id):
		t.append("Läuft noch auf kleiner Flamme. Ab dem Jahr 2000 fährt Brachvogel das Werk voll hoch.")
	elif _unverkaeuflich(o):
		t.append("Unverkäuflich: Brachvogel gibt sie nicht her. Gegen Staub hilft hier nichts, gegen CO2 nur saubere Werke anderswo.")
	elif o["forsale"]:
		t.append("Kaufen und sauber umbauen: dann 0 t CO2.")
	if filter_platz and o["owner"] != "player" and id != "fabrik":
		t.append("Gegen Feinstaub: Filter anbieten (Filter senken nur den Staub, nicht das CO2).")
	if id in filt.FILTER["co2waesche"]["nur"] and _year() >= int(PRODUCT_YEAR["co2waesche"]) and not ("co2waesche" in filt.drin(id)):
		t.append("CO2-Wäscher halbiert das CO2.")
	return " ".join(t) if not t.is_empty() else "Mehr geht hier gerade nicht."

# Breite Zeile im Klima-Fenster: gruene Ueberschrift oder heller Kasten mit Text
func _klima_zeile(titel: String, text: String, kopf: bool = true) -> Control:
	_neue_zeile()
	var c: Control = _card("", titel, "", text, true, Callable(), "kopf" if kopf else "")
	c.custom_minimum_size = Vector2.ZERO
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v: Node = c.get_child(0)
	v.get_child(0).text = titel
	v.get_child(1).add_theme_font_size_override("font_size", 14)
	v.get_child(1).visible = text != ""
	v.get_child(2).visible = false
	_hand_cards.add_child(c)
	return c

func _hand_bottom() -> float:
	return 64.0 if OS.get_name() == "Android" else 8.0

func _place_hand() -> void:
	if _hand == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_hand.size = Vector2(vp.x, 0)
	var sz: Vector2 = _hand.get_combined_minimum_size()
	_hand.size = Vector2(vp.x, sz.y)
	_hand.position = Vector2(0, vp.y - sz.y - _hand_bottom())
	if _sel_open:
		_place_sel()

func _hand_height() -> float:
	if _hand == null:
		return 0.0
	return _hand.size.y + _hand_bottom()

func _toast_msg(text: String) -> void:
	_show_toast(text)

func _card(emoji: String, title: String, cost_text: String, desc: String, enabled: bool, cb: Callable, art: String = "") -> Control:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(210, 100)   # flach und breit, damit mehrere Zeilen passen
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.93, 0.88, 0.76) if enabled else Color(0.55, 0.52, 0.47)
	s.border_color = Color(0.35, 0.22, 0.1)
	s.set_border_width_all(3)
	s.set_corner_radius_all(10)
	s.set_content_margin_all(6)
	var dark := Color(0.15, 0.1, 0.05)
	var leise := Color(0.3, 0.2, 0.1)
	if art == "kopf":   # Ueberschrift: dunkelgruen mit heller Schrift
		s.bg_color = Color(0.11, 0.37, 0.31)
		s.border_color = Color(1.0, 0.79, 0.23)
		s.set_border_width_all(4)
		dark = Color(1.0, 0.95, 0.72)
		leise = Color(0.88, 0.96, 0.90)
	elif art == "fertig":   # steht schon: hellgruen
		s.bg_color = Color(0.76, 0.89, 0.66)
		s.border_color = Color(0.2, 0.42, 0.18)
	p.add_theme_stylebox_override("panel", s)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	p.add_child(v)
	var l1 := Label.new()
	l1.text = "%s %s" % [emoji, title]
	l1.add_theme_color_override("font_color", dark)
	l1.add_theme_font_size_override("font_size", 17 if art == "kopf" else 15)
	v.add_child(l1)
	var l2 := Label.new()
	l2.text = desc
	l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l2.add_theme_color_override("font_color", leise)
	l2.add_theme_font_size_override("font_size", 12)
	l2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(l2)
	var l3 := Label.new()
	l3.text = cost_text
	var preisfarbe := Color(0.6, 0.1, 0.1) if not enabled else Color(0.1, 0.4, 0.15)
	if art == "kopf":
		preisfarbe = dark
	l3.add_theme_color_override("font_color", preisfarbe)
	l3.add_theme_font_size_override("font_size", 14)
	v.add_child(l3)
	var betrag: float = GeldFehltScript.betrag(cost_text) if cb.is_valid() else 0.0
	var teuer: bool = betrag > 0.0 and not _money_ok(betrag) and (not enabled or cost_text.contains("Ansehen"))
	if teuer:
		GeldFehltScript.faerbe(l3, Color(0.85, 0.05, 0.05))
	if cb.is_valid():
		var btn := Button.new()
		btn.flat = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.set_anchors_preset(Control.PRESET_FULL_RECT)
		if enabled and (cost_text.ends_with("EUR") or cost_text == "nur Zeit"):
			var ctxt: String = cost_text
			var ttxt: String = "%s %s" % [emoji, title]
			btn.pressed.connect(func(): _confirm_buy(ttxt, ctxt, cb))
		elif teuer and not enabled:
			btn.pressed.connect(func(): _geld_fehlt(betrag))
		else:
			btn.pressed.connect(cb)
		p.add_child(btn)
	return p

# Kauf-Bestaetigung: jeder Kauf muss mit "Ja, kaufen" bestaetigt werden
var _confirm_layer: Control = null

const SPIEL_LINK := "https://sie2111.github.io/green-tycon/"   # Web-Version (GitHub Pages)

func _confirm_buy(what: String, price: String, cb: Callable, title: String = "Kauf bestätigen", yes_text: String = "Ja, kaufen", nur_ok: bool = false, zurueck_cb: Callable = Callable(), extra: Array = [], grund: String = "") -> void:
	if _confirm_layer != null:
		_confirm_layer.queue_free()
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var layer := Control.new()
	layer.z_index = 100
	layer.size = vp
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55 if grund == "" else 0.15)   # mit Grundstueck bleibt die Karte hell
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(dim)
	var pan := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.93, 0.88, 0.76)
	st.border_color = Color(0.35, 0.22, 0.1)
	st.set_border_width_all(4)
	st.set_corner_radius_all(12)
	st.set_content_margin_all(16)
	pan.add_theme_stylebox_override("panel", st)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	pan.add_child(v)
	var dark := Color(0.15, 0.1, 0.05)
	var l0 := Label.new()
	l0.text = title
	l0.add_theme_font_size_override("font_size", 20)
	l0.add_theme_color_override("font_color", dark)
	v.add_child(l0)
	var l1 := Label.new()
	l1.text = Stadt.t(what)
	l1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var pw: float = clampf(vp.x - 40.0, 300.0, 640.0 if grund == "" else 500.0)
	var long_text: bool = what.length() > 160
	l1.custom_minimum_size = Vector2(pw - 40.0, 0)
	l1.add_theme_font_size_override("font_size", 16 if long_text else 18)
	l1.add_theme_color_override("font_color", dark)
	if long_text:
		var scr := ScrollContainer.new()
		scr.custom_minimum_size = Vector2(pw - 24.0, clampf(vp.y * 0.5, 160.0, 420.0))
		scr.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scr.add_child(l1)
		v.add_child(scr)
	else:
		v.add_child(l1)
	var l2 := Label.new()
	l2.text = tr("Preis:") + " " + price
	l2.visible = price != ""
	l2.add_theme_font_size_override("font_size", 18)
	l2.add_theme_color_override("font_color", Color(0.6, 0.1, 0.1))
	v.add_child(l2)
	for e in extra:   # zusaetzliche Knoepfe [Text, Aufruf] ueber "Ja" und "Abbrechen"
		var mehr := Button.new()
		mehr.text = e[0]
		mehr.focus_mode = Control.FOCUS_NONE
		mehr.custom_minimum_size = Vector2(0, 56)
		var tun: Callable = e[1]
		mehr.pressed.connect(func():
			layer.queue_free()
			_confirm_layer = null
			tun.call())
		v.add_child(mehr)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	var yes := Button.new()
	yes.text = yes_text
	yes.focus_mode = Control.FOCUS_NONE
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yes.custom_minimum_size = Vector2(0, 44)
	row.add_child(yes)
	var no := Button.new()
	no.text = "‹ Zurück" if zurueck_cb.is_valid() else "Abbrechen"
	no.focus_mode = Control.FOCUS_NONE
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	no.custom_minimum_size = Vector2(0, 44)
	no.visible = not nur_ok
	row.add_child(no)
	layer.add_child(pan)
	# Im betretenen Laden liegt die Frage vor dem Raum, sonst waere sie unsichtbar dahinter
	var eltern: Node = _shop_panel.get_parent() if _shop_panel != null else _area
	eltern.add_child(layer)
	_confirm_layer = layer
	layer.tree_exited.connect(func():
		if _confirm_layer == layer:
			_confirm_layer = null)
	pan.size = Vector2.ZERO
	pan.position = Vector2((vp.x - pw) / 2.0, vp.y * (0.06 if long_text else 0.3))
	if grund != "":   # Frage rechts, links bleibt das Grundstueck im Sichtfenster (orange umrandet)
		var hoch: float = vp.y - _hand_height()
		pan.position = Vector2(vp.x - pw - 12.0, maxf(6.0, (hoch - pan.get_combined_minimum_size().y) / 2.0))
		_vorschlag_id = grund
		_grund_zeigen(grund, Vector2(vp.x - pw - 12.0, hoch))
		layer.tree_exited.connect(func():
			if _vorschlag_id == grund:
				_vorschlag_id = ""
			_redraw_rings())
	var close_it := func():
		if _confirm_layer != null:
			_confirm_layer.queue_free()
			_confirm_layer = null
	no.pressed.connect(func():
		close_it.call()
		if zurueck_cb.is_valid():
			zurueck_cb.call())
	yes.pressed.connect(func():
		close_it.call()
		cb.call())

func _year() -> int:
	return int(TimelineManager.current_year)

func _decade(y: int) -> int:
	return int(y / 10) * 10

func _is_clean(t: String) -> bool:
	return t == "umgebaut" or (NEW_BUILDINGS.has(t) and not (t in BETRIEBE) and not (t in PRIVAT))

# Gebaeude: nur die, die im aktuellen Jahrzehnt schon moeglich sind (nichts Gesperrtes)
func _build_visible(t: String) -> bool:
	var by: int = int(BUILD_YEAR.get(t, 1980))
	return _decade(by) == _decade(_year()) and by <= _year()

# Erfindungen: aktuelles Jahrzehnt, nicht Erledigtes aus frueheren Jahrzehnten bleibt verfuegbar
func zum_werk(oid: String) -> void:
	if is_instance_valid(_raum_offen):
		_raum_offen._leave.call_deferred()
	_ansehen.call_deferred("fabrik" if brach.bei_brachvogel(oid) else oid)

func zum_bauen(typ: String) -> void:
	if is_instance_valid(_raum_offen):
		_raum_offen._leave.call_deferred()
	_katalog_auf.call_deferred("bauen", String(NEW_BUILDINGS[typ][0]))

# Aus einem Raum hinaus zur Erfindung: ins Labor damit; fehlt noch etwas, zeigt das Fenster „Erfinden“ was
func zum_erfinden(pid: String) -> void:
	if is_instance_valid(_raum_offen):
		_raum_offen._leave.call_deferred()
	if _missing(pid).is_empty():
		_card_invent.call_deferred(pid)
	else:
		_katalog_auf.call_deferred("erfinden")

func _prod_visible(pid: String) -> bool:
	if ideen.gesperrt_erf(pid):
		return false   # fällt Max erst in der Bude ein
	var dy: int = _decade(int(PRODUCT_YEAR.get(pid, 1980)))
	var dc: int = _decade(_year())
	return dy == dc or (dy < dc and not (pid in researched) and not (pid in _pending))

# Ein Bauwerk gibt es erst, wenn die passende Erfindung einen Abnehmer hat
# (Fabrik-Lizenz, Werkstatt-Vertrag oder verkaufte Rechte) und etwas damit anfaengt.
const BAU_BRAUCHT := {
	"kompost": "kompostbox", "abgaspruef": "katalysator", "entschwefelung": "rauchfilter", "staubfilter": "rauchfilter",
	"fernwaerme": "waermetauscher", "radweg": "dynamo", "solarthermie": "solarkollektor",
	"bhkw": "waermetauscher", "muelltrennung": "plastikrecycler", "gruendach": "daemmplatte", "wind": "windrad",
	"daemmung": "daemmplatte", "biomasse": "pelletpresse", "solardach": "solarmodul", "gaskombi": "brennwert",
}

func _hat_abnehmer(pid: String) -> bool:
	return licenses.has(pid) or werkstatt.has(pid) or sold.has(pid) or vertrag_anteil.has(pid) or prod.gefertigt.has(pid)

# Leer = darf gebaut werden, sonst der Grund
# Felder gibt es erst, wenn Max' Bauernhof steht (Wunsch des Nutzers 24.12.2026). Eine Bluehwiese braucht keinen Bauern.
func _braucht_hof(t: String) -> bool:
	return BauKatalogScript.FELDER.has(t) and t != "bluehwiese" and _owned_of_type("bauernhof").is_empty() and _owned_of_type("biohof").is_empty()

# Weingut und Brauerei brauchen zuerst ihr eigenes Feld (31.12.2026); "" = steht schon
const VORHER := {"weingut": "weingarten", "brauerei": "hopfenfeld"}

func _braucht_feld(t: String) -> String:
	return VORHER[t] if VORHER.has(t) and _owned_of_type(VORHER[t]).is_empty() else ""

# Hof auf der Baustelle ({} = keiner)
func _hof_im_bau() -> Dictionary:
	var h: Dictionary = _bau_objekt("bauernhof")
	return h if not h.is_empty() else _bau_objekt("biohof")

func _bau_sperre(t: String) -> String:
	if _admin_zukunft:
		return ""
	if t == "technikwerk" and not prod.hat_lager():
		return "Erst eine Lagerhalle bauen."
	if _braucht_hof(t):
		return "Erst einen Bauernhof bauen: Ohne Bauern gibt es keine Felder."
	if _braucht_feld(t) != "":
		return "Erst ein eigenes Feld: %s." % tr(TYPE_NAMES[VORHER[t]])
	if t == "minirecycling":
		if not ideen.frei("minirecycling"):
			return "Erst in deiner Bude nachdenken: Dort fällt dir die Recycling-Station ein."
		if not _owned_of_type("recycling").is_empty():
			return "Du hast schon einen Recyclinghof."
	var mat_fehlt: String = mat.bau_fehlt(t)
	if mat_fehlt != "":
		return mat.bau_meldung(t, mat_fehlt)
	if not BAU_BRAUCHT.has(t):
		return ""
	var pid: String = BAU_BRAUCHT[t]
	if not PRODUCTS.has(pid):
		return ""
	var nm: String = String(PRODUCTS[pid][0])
	if not (pid in researched):
		return "Erst erfinden: %s." % nm
	if not _hat_abnehmer(pid) and _aktiv(pid):   # veraltete Erfindung = bekannte Technik, kein Abnehmer mehr noetig
		if _nur_produktion(pid):
			return "%s: Lass es zuerst einmal produzieren: %s." % [nm, prod.werk_text(pid)]
		if FABRIK_NO.has(pid):
			return "%s: Brachvogel nimmt das nicht. Geh %s und wähle „%s“." % [nm, "ins Sägewerk" if _wk_ort(pid) == "saegewerk" else "in die Gewerbehalle", "Erfindungen bauen"]
		return "%s: Biete die Erfindung zuerst Brachvogel in der Alten Fabrik an." % nm
	return ""

func _build_ok(t: String) -> bool:
	return _admin_zukunft or _year() >= int(BUILD_YEAR.get(t, 1980))

func _prod_ok(pid: String) -> bool:
	return _admin_zukunft or _year() >= int(PRODUCT_YEAR.get(pid, 1980))

func _money_ok(cost: float) -> bool:
	return dash == null or dash.player_capital >= cost

# Sagen, wie viel fehlt; das Geld unten in der Leiste wird dazu kurz rot
var _geld_tw: Tween = null

func _geld_fehlt(kosten: float) -> void:
	var satz: String = GeldFehltScript.satz(kosten, dash.player_capital)
	_show_toast("⚠ " + satz + (" Tipp: In einer Fabrik kannst du arbeiten und Geld verdienen." if _job.is_empty() else ""))
	_shop_spruch(satz)
	var l: Label = _kennzahl.get("geld")
	if l == null:
		return
	if _geld_tw != null:
		_geld_tw.kill()
	_geld_tw = create_tween()
	get_tree().call_group("geld_schild", "set_modulate", Color(1.0, 0.35, 0.35))
	l.modulate = Color(1.0, 0.35, 0.35)
	_geld_tw.tween_interval(3.0)
	_geld_tw.tween_property(l, "modulate", Color.WHITE, 0.4)
	_geld_tw.tween_callback(func(): get_tree().call_group("geld_schild", "set_modulate", Color.WHITE))

# Knopf fuer etwas, das gerade zu teuer ist: Betrag ist rot, ein Klick sagt, was fehlt
func _zu_teuer(b: Button, kosten: float, cb: Callable) -> void:
	b.disabled = false
	GeldFehltScript.faerbe(b)
	b.pressed.connect(func():
		if _money_ok(kosten):   # inzwischen reicht es
			cb.call()
		else:
			_geld_fehlt(kosten))

# Jedes Bauwerk hat eine feste Groesse (Kantenlaenge in Kacheln), egal wie gross das Grundstueck ist.
# Was hier nicht steht, ist 2x2. Bleibt Platz uebrig, kann dort ein weiteres Gebaeude stehen.
const BAU_GROESSE := {
	"weingarten": 3, "hopfenfeld": 3, "weingut": 3, "brauerei": 3, "tanzlokal": 3, "oekoclub": 3,
	"kindergarten": 3, "altschule": 3, "schule": 4, "supermarkt": 3, "feuerwehr": 3, "krankenhaus": 4,
	"getreidefeld": 3, "kartoffelacker": 2, "kleefeld": 2, "bluehwiese": 2, "sonnenblumen": 3, "heckenacker": 3, "sender": 2,
	"kleinwasser": 4, "flusskraft": 4,   # ueber die ganze Flussbreite
	"schrebergarten": 3, "busbahnhof": 3, "froschteich": 3, "fischzucht": 3,
	"punkthochhaus": 3, "terrassenhaus": 4, "ziegelhochhaus": 3, "solarhochhaus": 3, "passivhochhaus": 3, "zwillingsturm": 4, "sendeturm": 3,
	"maxlabor": 3, "dachgartenblock": 3, "gartenblock": 3, "niedrigblock": 3, "passivblock": 3, "klimablock": 3, "handelsfirma": 3, "verkaufsladen": 3, "radladen": 3, "autohaus": 5, "technikwerk": 3, "klaeranlage": 3, "parkride": 4, "muelltrennung": 4, "recycling": 3, "solarthermiegross": 3, "niedrigschule": 3, "repowering": 3, "wasserstoff": 3, "grosswp": 3, "batterierecycling": 3, "carport": 3, "moor": 3, "geothermie": 3, "oepnv": 3, "markthalle": 3, "kunststoffwerk": 3, "riesenwindrad": 3, "wpfabrik": 3, "modulhaus": 3, "co2fabrik": 3, "hoehenwind": 3, "aquaponik": 3, "speicher": 3, "ladepark": 3, "smartcity": 3, "vertfarm": 3, "naturkaufhaus": 3, "gewaechshaus": 3, "gaertnerei": 3, "reihenhaus": 3, "solardach": 3, "biogas": 3,
	"badeanstalt": 4, "altlasten": 4, "saegewerk": 4, "fahrradfabrik": 4, "obsthof": 4, "mhkw": 4, "gaskombi": 4, "offshore": 4, "passivhaus": 4, "waermepumpe": 4, "kreislauf": 4, "entsalzung": 4, "energieinsel": 4, "forschungshalle": 4, "maxvilla": 4, "lagerhalle": 3, "montagewerk": 4, "montage_klein": 3, "lager_gross": 4, "zentrallager": 4, "solarthermie": 4, "wind": 4, "pumpspeicher": 4, "raumsolar": 4, "solarsiedlung": 4, "klimahaus": 4, "nullmuell": 4, "waldturm": 4, "forschungszentrum": 4, "gruendach": 3,
	"auwald": 5, "sbahn": 5, "holzsiedlung": 4, "biohof": 4, "bauernhof": 5, "solar": 5, "stadtwald": 5, "agripv": 5, "h2stahl": 5, "fusion": 5, "solarfabrik": 4, "windradfabrik": 5, "solarturm": 5, "eautowerk": 5, "klimapark": 5, "batteriefabrik": 5, "hybridkraftwerk": 5, "marktgarten": 5,
	"windpark": 6, "gewerbepark": 6, "gruencenter": 6, "dachparkcenter": 6, "gruenlogistik": 6, "klimaviertel": 6,
	"freibad": 4, "sportplatz": 4, "theater": 3, "stadtpark": 4, "bibliothek": 3, "vergnuegungspark": 6, "tierpark": 5, "museum": 3, "kletterhalle": 3, "konzertbuehne": 4, "erlebnisbad": 5,
}
const BAU_STANDARD := 2
const BAU_MAX := 6

static func _bau_g(t: String) -> int:
	return int(BAU_GROESSE.get(t, BAU_STANDARD))

# Manche Bauwerke gehen nur auf einem bestimmten Bauplatz (Wasserkraft quer im Fluss)
const BAU_PLOT := {"badeanstalt": "bauplatz_see", "kleinwasser": "bauplatz_wehr", "flusskraft": "bauplatz_wehr", "sender": "bauplatz_berg", "almhuette": "bauplatz_alm", "almstall": "bauplatz_alm", "almjause": "bauplatz_alm", "almsolar": "bauplatz_alm", "anlegestelle": "bauplatz_steg"}   # nur im Fluss (bauplatz_wehr, _wehr2, ...) oder am Berg

func _platz_passt(t: String, o: Dictionary) -> bool:
	return String(o["id"]).begins_with(String(BAU_PLOT[t]))

func _platz_wo(t: String) -> String:
	return {"bauplatz_see": "am Badesee", "bauplatz_berg": "am Berg", "bauplatz_alm": "auf der Alm", "bauplatz_steg": "am Flussufer"}.get(BAU_PLOT[t], "im Fluss (Wehr)")

func _ist_wehr(id: String) -> bool:   # Platz im Wasser: Wehre und Anlegestelle
	return id.begins_with("bauplatz_wehr") or id == "bauplatz_steg"

# Ein Fehler beim Wuerfeln der Stadt hat Bauplaetze im Fluss an Land gesetzt: zurueck ins Wasser
# Alles, was Max gehoert, beginnt mit "Max'" (Wunsch des Nutzers, 20.12.2026); alte Staende ziehen nach.
# Die Giesserei heisst jetzt Stahlwerk.
const MAX_FIRMEN := ["montage_klein", "montagewerk", "lagerhalle", "lager_gross", "zentrallager", "technikwerk", "handelsfirma", "verkaufsladen", "radladen", "autohaus", "forschungshalle", "maxlabor", "fahrradfabrik", "windradfabrik", "eautowerk", "solarfabrik", "maxhaus", "maxvilla"]

func _max_namen() -> void:
	for o in objs:
		if o["type"] == "umgebaut":
			o["name"] = preload("res://scripts/WerkTexte.gd").NAMEN.get(o["id"], o["name"])
		if o["id"] == "giesserei" and String(o["name"]) == "Gießerei Eisenhart":
			o["name"] = "Stahlwerk Eisenhart"
		# Max' bleibt nur bei Wohnung, Haus und Labor (Wunsch des Nutzers 22.12.2026)
		if NEW_BUILDINGS.has(o["type"]) and String(o["name"]) == "Max' " + String(NEW_BUILDINGS[o["type"]][0]):
			o["name"] = NEW_BUILDINGS[o["type"]][0]
		if o["type"] == "montagewerk" and String(o["name"]) == "Montagewerk" or o["type"] == "lagerhalle" and String(o["name"]) == "Lagerhalle":   # heissen seit 29.12.2026 so
			o["name"] = NEW_BUILDINGS[o["type"]][0]
		if String(o["name"]) == "S-Bahn-Ausbau":   # heisst seit 30.12.2026 so
			o["name"] = NEW_BUILDINGS["sbahn"][0]
		if String(o["name"]) == "Mülltrennanlage":   # heisst seit 26.12.2026 so
			o["name"] = "Große Recyclinganlage"
		if String(o["name"]) == "Max' grünes Stahlwerk":
			o["name"] = buerger.WERK_NAME

func _wehr_zurueck() -> void:
	var neu := false
	for o in objs:
		if not _ist_wehr(String(o["id"])) or o["type"] != "leer" or _wehr_im_wasser(o["kachel"], int(o["groesse"])):
			continue
		var ziel := Vector2i(-99, -99)
		var start: Vector2i = o.get("kachel0", o["kachel"])
		for r in range(0, 30):
			for dx in range(-r, r + 1):
				for dy in range(-r, r + 1):
					var k: Vector2i = start + Vector2i(dx, dy)
					if ziel.x < -90 and maxi(absi(dx), absi(dy)) == r and _wehr_im_wasser(k, int(o["groesse"])) and range(int(o["groesse"]) * int(o["groesse"])).all(func(i): return _obj_bei(k + Vector2i(i % int(o["groesse"]), i / int(o["groesse"])), String(o["id"])).is_empty()):
						ziel = k
		if ziel.x > -90:
			_setze_lage(o, ziel, int(o["groesse"]))
			neu = true
	if neu:
		_welt.speichern()

# Wasserkraft und ihre leeren Plaetze darf Max flussauf und flussab ziehen (Wunsch des Nutzers 31.12.2026).
# Leere Plaetze der Stadt zaehlen nicht als Hindernis, sie weichen aus.
func _wehr_ziel(o: Dictionary, ziel: Vector2i) -> Vector2i:   # immer quer ueber den ganzen Fluss
	return Vector2i((o["kachel"] as Vector2i).x, ziel.y)

func _wehr_frei(o: Dictionary, k: Vector2i) -> bool:
	var g: int = int(o["groesse"])
	if not _wehr_im_wasser(k, g):
		return false
	for i in g * g:
		var t: Vector2i = k + Vector2i(i % g, i / g)
		if not _welt.kachel_gueltig(t) or _welt.strassen.has(t) or _welt.schienen.has(t):
			return false
		var b := _obj_bei(t, String(o["id"]))
		if not b.is_empty() and not _wehr_leer(b):
			return false
	return true

func _wehr_leer(o: Dictionary) -> bool:
	return String(o["id"]).begins_with("bauplatz_wehr") and o["type"] == "leer"

func _wehr_verschieben(o: Dictionary, ziel: Vector2i) -> bool:
	var k: Vector2i = _wehr_ziel(o, ziel)
	if not _wehr_frei(o, k):
		return false
	var g: int = int(o["groesse"])
	var vorher: Vector2i = o["kachel"]
	var weg: Array = objs.filter(func(b): return b != o and _wehr_leer(b) and absi((b["kachel"] as Vector2i).y - k.y) < g)
	var neu: Array = []   # [Platz, Ort]: erst suchen, dann ziehen
	for b in weg:
		var ort := Vector2i(-999, -999)
		for r in range(0, 60):
			for y in [vorher.y - r, vorher.y + r]:
				var t := Vector2i(vorher.x, y)
				if ort.x < -900 and absi(y - k.y) >= g and _wehr_frei(b, t) and not neu.any(func(n): return absi(n[1].y - y) < g) \
						and not objs.any(func(c): return c != o and not weg.has(c) and _wehr_leer(c) and absi((c["kachel"] as Vector2i).y - y) < g):
					ort = t
		if ort.x < -900:
			return false
		neu.append([b, ort])
	for n in neu:
		_obj_verschiebe(n[0], n[1])
	_obj_verschiebe(o, k)
	return true

func _wehr_im_wasser(k: Vector2i, g: int) -> bool:
	for i in g * g:
		if _welt.boden.get(k + Vector2i(i % g, i / g), "gras") != "wasser":
			return false
	return true

# Naechster freier Platz im Fluss: eigene zuerst
func _sonder_platz(t: String) -> Dictionary:
	var frei: Array = objs.filter(func(o): return _platz_passt(t, o) and o["type"] == "leer")
	for o in frei:
		if o["owner"] == "player":
			return o
	return {} if frei.is_empty() else frei[0]

func _plot_fuer(t: String) -> Dictionary:
	var need: int = _bau_g(t)
	var best: Dictionary = {}
	var wunsch: Dictionary = _find(_bau_wunsch) if _bau_wunsch != "" else {}
	if not wunsch.is_empty() and wunsch["owner"] == "player" and wunsch["type"] == "leer" and _passt_auf(t, wunsch):
		return wunsch
	for o in objs:
		if BAU_PLOT.has(t):
			if _platz_passt(t, o) and o["owner"] == "player" and o["type"] == "leer":
				return o
			continue
		if _ist_wehr(String(o["id"])) or (t in BAU_GLEIS and not _am_gleis(o["kachel"], int(o["groesse"]))) or _nur_fuer(o, t):
			continue
		if o["owner"] == "player" and o["type"] == "leer" and (mini(int(o["groesse"]), _tiefe(o)) >= need or _berg_passt(t, o)):
			# Grund am Gleis heben sich andere Gebaeude bis zuletzt auf
			if best.is_empty() or int(o["groesse"]) * _tiefe(o) + (1000 if String(o["id"]).begins_with("gleis_") or String(o["id"]).begins_with("bauplatz_berg") or String(o["id"]).begins_with("bauplatz_hochalm") else 0) < int(best["groesse"]) * _tiefe(best) + (1000 if String(best["id"]).begins_with("gleis_") or String(best["id"]).begins_with("bauplatz_berg") else 0):
				best = o
	return best

func _owned_of_type(t: String) -> Dictionary:
	for o in objs:
		if o["owner"] == "player" and o["type"] == t:
			return o
	return {}

func _neue_zeile() -> void:
	if _hand_cards != null and _hand_cards.get_child_count() == 0:
		return
	_hand_cards = HBoxContainer.new()
	_hand_cards.add_theme_constant_override("separation", 8)
	_hand_rows.add_child(_hand_cards)

func _rebuild_hand(force: bool = false) -> void:
	if _hand_cards == null:
		return
	var cap: int = int(dash.player_capital) if dash != null else 0
	var owned: String = ""
	for o in objs:
		owned += "%s%s%s," % [o["owner"], o["type"], o["level"]]
	var sig := "%s|%d|%d|%d|%d|%s" % [_cat + (str(int(_days_done / 4.0)) if _cat.begins_with("d_") else ""), cap, researched.size(), _pending.size(), _decade(_year()) * 100 + _year() % 10, owned + "L%d|S%d|T%d|W%d|V%d|%d" % [lab_level, skills.size(), tools.size(), _learning.size(), sold.size(), licenses.size()]]
	if not force and sig == _hand_sig:
		return
	_hand_sig = sig
	if _katalog != null and (force or _katalog_stand() != _katalog_sig):
		_katalog_fuellen()
	for t in _hand_tabs.get_children():
		t.button_pressed = t.has_meta("cat") and ((_sel_open and String(t.get_meta("cat")) == _cat) or String(t.get_meta("cat")) == _katalog_art or (String(t.get_meta("cat")) == "inventar" and projekte.fenster != null and not projekte.lager_modus) or (String(t.get_meta("cat")) == "lager" and projekte.fenster != null and projekte.lager_modus))
	for c in _hand_rows.get_children():
		_hand_rows.remove_child(c)
		c.queue_free()
	_hand_cards = null
	_neue_zeile()
	if _cat.begins_with("d_"):
		_detail_cards(_cat.substr(2))
		call_deferred("_place_hand")
		call_deferred("_place_popup")
		return
	match _cat:
		"labor":
			_team_karten()   # das Team ganz oben
			_labor_zeilen()
		"preise":
			var aw := [
				["innovation", "🏆", "Innovationspreis", "50.000 EUR", "Baue die erste saubere Anlage."],
			]
			for a in aw:
				var got: bool = _awards.has(a[0])
				_hand_cards.add_child(_card(a[1], String(a[2]), "✔ erhalten" if got else String(a[3]), String(a[4]), not got, Callable()))
			for pr in PREIS_LISTE:
				var hat: bool = _awards.has(pr[0])
				_hand_cards.add_child(_card(pr[1], String(pr[2]), "✔ erhalten" if hat else "%s €" % projekte.punkte(_preis_geld(pr)), String(pr[5]), not hat, Callable()))
			_neue_zeile()
			_hand_cards.add_child(_card("🏆", "Rangliste", "%s Punkte" % ziel.RanglisteScript.zahl(ziel.gesamt()), "Jeder Tag früher als geplant ist ein Punkt. Tippen zum Ansehen.", true, func(): ziel.RanglisteScript.oeffne(self, ziel.dek() if ziel.punkte.is_empty() else maxi(1980, ziel.dek() - 10))))
			for sd in ziel.ZIELE:
				if sd == 2010:
					_neue_zeile()
				var sn: String = ziel.stern_text(sd)
				_hand_cards.add_child(_card("🎯", "Ziel der %der" % sd, sn if sn != "" else ("läuft gerade" if sd == ziel.dek() else ("ohne Wertung" if sd < ziel.dek() else "kommt noch")), String(ziel.ZIELE[sd][0]) + ". 3 Sterne ohne Verlängerung, 💡 für alle Quizfragen.", sn == "", Callable()))
			_hand_cards.add_child(_card("🌍", "Grünste Stadt", "2040", "CO2 auf 0 bis zum Jahr 2040.", true, Callable()))
	call_deferred("_place_hand")
	call_deferred("_place_popup")

# Labor-Fenster: eine Zeile je Stufe, daneben das Werkzeug und Wissen, das diese Stufe braucht
func _labor_zeilen() -> void:
	var werkzeug: Dictionary = {}   # Werkzeug -> erste Stufe, die es braucht
	var wissen: Dictionary = {}
	for pid in SMALL_ORDER + PRODUCT_ORDER:
		var r: Array = REQ.get(pid, [[], []])
		for t in r[1]:
			werkzeug[t] = mini(_lab_need(pid), int(werkzeug.get(t, 5)))
		for sk in r[0]:
			wissen[sk] = mini(_lab_need(pid), int(wissen.get(sk, 5)))
	for stufe in range(1, 6):
		_neue_zeile()
		var titel: String = "Stufe %d: %s" % [stufe, LAB_NAMES[stufe]]
		if stufe <= lab_level:
			var wo: String = "Zur Untermiete bei Frau Huber, jeden Monat %d €." % int(huber_miete) if stufe == 2 and lab_untermiete else "Erlaubt Erfindungen ab %d." % [0, 1980, 1990, 2000, 2010, 2020][stufe]
			_hand_cards.add_child(_card("🔬", titel, "✔ eingerichtet", wo, true, Callable()))
		elif stufe > lab_level + 1:
			_hand_cards.add_child(_card("🔒", titel, "erst Stufe %d" % (stufe - 1), "Braucht ein eigenes Labor." if stufe >= 3 else "Erlaubt Erfindungen der 1990er.", false, Callable()))
			continue
		elif _lab_left > 0.0:
			_hand_cards.add_child(_card("🔬", titel, "🔧 im Bau", "Die Handwerker richten gerade alles ein. Die Restzeit steht rechts unter der Uhr.", false, Callable()))
		elif stufe == 1:
			_hand_cards.add_child(_card("🔬", titel, "%d €" % int(LAB_COSTS[0]), "In Max' Dachwohnung. Tippen für die Erklärung.", true, _lab_ask))
		elif stufe == 2:
			_hand_cards.add_child(_card("🛏️", "Zimmer bei Frau Huber mieten", "%d € einmalig" % int(LAB_COSTS[1]), "Geh zu Frau Huber in die Altstadt Ost und verhandle mit ihr. Miete etwa %d € jeden Monat." % int(huber_miete), true, _zu_frau_huber))
			var frei: bool = _build_ok("forschungshalle")
			_hand_cards.add_child(_card("🏠" if frei else "🔒", "Stufe 2 im eigenen Labor", "%d € einmalig" % int(_bau_preis("forschungshalle")) if frei else "ab %d" % int(BUILD_YEAR["forschungshalle"]), "Teurer: deine Forschungshalle auf eigenem Grund (4x4), ohne Miete.", frei, _labor_bauen))
		elif not _eigenlabor():
			var frei3: bool = _build_ok("forschungshalle")
			_hand_cards.add_child(_card("🏠" if frei3 else "🔒", titel, "erst Forschungshalle bauen" if frei3 else "Forschungshalle ab %d" % int(BUILD_YEAR["forschungshalle"]), "Ab Stufe 3 braucht Max sein eigenes Gebäude: die Forschungshalle.", frei3, _labor_bauen))
		else:
			_hand_cards.add_child(_card("🔬", titel, "%d €" % int(LAB_COSTS[lab_level]), "Tippen für die Erklärung: wofür, was reinkommt, welches Werkzeug.", true, _lab_ask))
		for tid in TOOLS:
			if int(werkzeug.get(tid, 1)) != stufe or (not (tid in tools) and (not werkzeug.has(tid) or int(TOOLS[tid][3]) > _year())):
				continue
			var da: bool = tid in tools
			_hand_cards.add_child(_card(String(TOOLS[tid][1]), String(TOOLS[tid][0]), "✔ vorhanden" if da else "%d € · im Laden" % int(TOOLS[tid][2]), "Steht in Max' Labor." if da else "Klick: zum Laden.", true, Callable() if da else _zum_werkzeug.bind(tid)))
		for sid in SKILLS:
			var sd: Array = SKILLS[sid]
			if int(wissen.get(sid, 1)) != stufe or int(sd[2]) > _year():
				continue
			if sid in skills:
				_hand_cards.add_child(_card(String(sd[1]), String(sd[0]), "✔ gelernt", "Du beherrschst %s." % sd[0], false, Callable()))
			elif _learning.has(sid):
				_hand_cards.add_child(_card("⏳", String(sd[0]), "lernt noch", "Noch %d Tage (%d h/Tag)." % [int(ceil(float(_learning[sid]))), int(_learn_hpd.get(sid, 0.0))], false, Callable()))
			else:
				var how: String = "Universität: Kurs %d € (3 Monate)" % int(sd[3])
				if int(sd[4]) > 0 and _year() < 1990:
					how += "\noder Alte Fabrik: Praktikum gratis (%d Monate)" % (int(sd[4]) * 3)
				_hand_cards.add_child(_card(String(sd[1]), String(sd[0]), "fehlt", how, false, Callable()))

func _labor_bauen() -> void:
	_close_sel()
	var o: Dictionary = _bau_objekt("forschungshalle")
	if not o.is_empty():
		_ansehen(String(o["id"]))
		_show_toast("Dein Labor wird gerade gebaut.")
		return
	_katalog_auf("bauen", "Forschungshalle")   # gleich die Baukarte zeigen

# Max geht in den Laden: Fritz begruesst ihn, dann waehlt er aus (Wunsch des Nutzers)
func _zum_werkzeug(tid: String) -> void:
	_tool_wunsch = tid
	_close_sel()
	if _shop_panel != null:
		_toggle_shop()
	_walk_max_to("werkzeugladen", func():
		_open_room_now("werkzeugladen")
		if _fuehrung_werkzeug() != "":   # Fuehrung: nach der Begruessung steht der Loetkolben im Fenster, der Pfeil zeigt darauf
			get_tree().create_timer(1.4).timeout.connect(func():
				if _im_raum("werkzeugladen") and _shop_panel == null:
					_werkzeug_waehlen(_raum_offen)))

# Ist Max gerade beim Schritt „Loetkolben kaufen“ der Fuehrung?
func _fuehrung_werkzeug() -> String:
	if _year() >= 1990 or lab_level < 1 or _ohne_umweg():
		return ""
	for w in ["loetkolben", "werkbank"]:
		if not (w in tools):
			return w
	return ""

func _werkzeug_waehlen(raum: Node) -> void:
	if _shop_panel == null:
		_toggle_shop(raum)
	var wd: Array = _laden_wunsch()
	if not wd.is_empty():
		_shop_zeige.call_deferred(_decade(int(wd[3])))

# Werkzeug oder Artikel, den Max im Laden kaufen wollte (noch nicht gekauft), sonst []
func _laden_wunsch() -> Array:
	if TOOLS.has(_tool_wunsch) and not (_tool_wunsch in tools):
		return TOOLS[_tool_wunsch]
	if laden_art.ARTIKEL.has(_tool_wunsch) and not (_tool_wunsch in laden_art.gekauft):
		return laden_art.ARTIKEL[_tool_wunsch]
	return []

# Aus dem Shop-Fenster draussen: Max geht erst in den Laden (Wunsch des Nutzers)
func _erst_in_laden(id: String, preis: float) -> bool:
	if _ohne_umweg() or _im_raum("werkzeugladen") or _find("werkzeugladen").is_empty():
		return false
	if not _money_ok(preis):
		_geld_fehlt(preis)
		return true
	_show_toast("🛒 Max ruft im Laden an. Dort steht es ganz oben." if _nur_anruf() else "🛒 Max geht in den Laden. Dort steht es ganz oben.")
	_zum_werkzeug(id)
	return true

# Bauen-Fenster, Filter "Kaufen": Angebote der Stadt und von Viktor, das Guenstigste zuerst
func _kauf_karten(leer: bool) -> void:
	var list: Array = objs.filter(func(o): return o["owner"] != "player" and o["forsale"] and not _unverkaeuflich(o) and (o["type"] == "leer") == leer)
	list.sort_custom(func(x, y): return float(x["price"]) < float(y["price"]))
	if leer:   # gefoerderte sind die billigsten: drei davon reichen in der Liste
		list = list.filter(_gefoerdert).slice(0, 3) + list.filter(func(o): return not _gefoerdert(o))
	for o in list.slice(0, GRUND_SICHTBAR if leer else NEU_SICHTBAR):
		var info: String = "Stadt" if o["owner"] == "city" else "Frau Kristall" if o["owner"] == "kristall" else "Viktor Brachvogel"
		_hand_cards.add_child(_card({"wohn": "🏘️", "industrie": "🏭", "bahn": "🚆", "antrag": "🏛️"}[_zweck(o)] if leer and _zweck(o) != "" else {"industrie": "🏭", "leer": "🌾"}.get(o["type"], "🏠"), String(o["name"]), "%d EUR · 👁 Ansehen" % int(o["price"]), ({"wohn": "Nur für Wohnhäuser. ", "industrie": "Nur für Fabriken, Hallen, Energie und Recycling. ", "bahn": "Direkt am Gleis. ", "antrag": "Vom Bürgermeister genehmigt. "}.get(_zweck(o), "") + "Größe %dx%d. Gehört: %s. Klick: erst ansehen." % [int(o["groesse"]), _tiefe(o), info]) if leer else "Gehört: %s. CO2 %d t. Klick: erst ansehen, dann entscheiden." % [info, int(o["emission"])], true, _ansehen.bind(String(o["id"]))))
	if list.is_empty():
		_hand_cards.add_child(_card("🎉", "Alles verkauft", "", "Hier gibt es gerade nichts zu kaufen.", true, Callable()))

func _kauf_platzwahl() -> void:
	_hand_cards.add_child(_card("🗺️", "Grund beantragen", "ab %d EUR" % int(_grund_preis(BAU_STANDARD)), "Du sagst dem Bürgermeister, was du bauen willst, und suchst dir die Stelle selbst aus. Klick: Max geht ins Rathaus.", true, antrag.hin.bind("")))

# Bauen-Fenster: Strassen, Wege, Baeume
func _bau_katalog_stadtbild() -> void:
	var strassen_karten: Array = [["strasse", "🛣️", "Neue Straße", "Asphalt mit Radweg, Gehsteig und Laternen."], ["strasse_alt", "🧱", "Alte Straße", "Pflasterstraße wie früher."], ["landstrasse", "🛣️", "Landstraße", "Dunkler Asphalt ohne Gehsteig, mit runden Kanten."]]
	for spec in strassen_karten + [["parkplatz", "🅿️", "Parkplatz", "Stellplätze neben einer Straße, die Einfahrt kommt von selbst."], ["parkplatz_sand", "🅿️", "Parkplatz aus Sand", "An einer Straße oder einem Sandweg. Hier versickert der Regen im Boden."], ["pfad", "🥾", "Kleiner Weg", "Schmaler Weg zu Häusern."], ["radweg", "🚲", "Radweg", "Neben einer Straße mit Gehsteig."], ["wanderweg", "🥾", "Wanderweg", "Markiert, auch über die Berge. Wer auf dem Weg bleibt, schont Pflanzen und Tiere."], ["bach", "🌊", "Bach", "Unter Straßen, Wegen und Gleisen fließt er durch, mit kleiner Brücke."], ["gleis", "🛤️", "Schienen", "Gleis ohne Stromleitung."], ["gleis_strom", "⚡", "Schienen mit Strom", "Gleis mit Oberleitung für E-Züge."]]:
		var tid: String = spec[0]
		_plan_karte(String(spec[1]), String(spec[2]), String(spec[3]), tid, "je Feld")
	# Autobahn auch hier, nicht nur in „Stadt planen“; vor 2000 grau mit dem Jahr (Wunsch des Nutzers 2.1.2027)
	for spec in [["autobahn", "🛣️", "Autobahn", "Vier Spuren mit Leitplanken. Mehr Autos heißt mehr CO2: Bahn und Rad sind besser.", AUTOBAHN_PREIS * 4.0],
			["auffahrt", "🚗", "Auf- und Abfahrt", "Neben ein gerades Stück Autobahn setzen, dann eine Straße heranführen.", float(PLAN_PREIS["auffahrt"])]]:
		var aid: String = spec[0]
		var ab_da: bool = _year() >= 2000
		var ap: float = spec[4]
		_hand_cards.add_child(_card(spec[1], spec[2], tr("%s € je Stück") % projekte.punkte(ap) if ab_da else "🔒 ab 2000",
				spec[3] if ab_da else "Autobahnen kannst du ab dem Jahr 2000 bauen.", ab_da and _money_ok(ap),
				func():
					if _autobahn_jahr():
						_plan_oeffne(aid)))
	if _year() >= 1990:
		_plan_karte("🚶", "Fußweg aus Asphalt", "Glatt für Kinderwagen und Rollstuhl. Wer gut zu Fuß gehen kann, lässt öfter das Auto stehen.", "pfad_asphalt", "je Feld")
		for spec in [["ueberfuehrung", "🛤️", "Überführung"], ["unterfuehrung", "🕳️", "Unterführung"]]:   # Wunsch des Nutzers 1.1.2027: war nicht zu finden
			var kp: float = KREUZ_PREIS[spec[0]]
			_hand_cards.add_child(_card(spec[1], spec[2], tr("%s € einmalig") % projekte.punkte(kp), "Autos fahren ohne Warten über oder unter dem Gleis durch. Sie kommt an einen Bahnübergang.", _money_ok(kp), func(): _katalog_zu(); _kreuz_zeigen()))
	for spec in [["umspann", "🔌", "Umspannstation", "Macht die Spannung für die Häuser kleiner."], ["holzmast", "⚡", "Mast aus Holz", "Trägt den Strom zu den Häusern."], ["strommast", "⚡", "Hochspannungsmast", "Bringt viel Strom weit weg."]]:
		_plan_karte(spec[1], spec[2], spec[3], spec[0], "je Stück")
	var bild: Array = [["neu_baum_laub", "🌳", "Laubbaum"], ["neu_baum_nadel", "🌲", "Tanne"], ["neu_bank", "🪑", "Bank"], ["neu_liege", "🛋️", "Liege"], ["neu_gartentisch", "⛱️", "Gartentisch mit Sessel"]]
	if _year() >= 1990:
		bild += [["neu_huegel2", "⛰️", "Kleiner Hügel (2x2)"], ["neu_huegel3", "⛰️", "Hügel (3x3)"], ["neu_huegel4", "⛰️", "Großer Hügel (4x4)"], ["neu_steine", "🪨", "Steine"], ["neu_teich", "💧", "Teich (2x2)"], ["neu_brunnen", "⛲", "Brunnenplatz (2x2)"], ["neu_felsen", "🪨", "Felsen"]]
	for spec in bild:
		var tid2: String = spec[0]
		_plan_karte(String(spec[1]), String(spec[2]), "", tid2, "je Stück")

func _plan_karte(emoji: String, titel: String, text: String, tid: String, je: String) -> void:
	var preis: int = int(_plan_preis(tid))
	_hand_cards.add_child(_card(emoji, titel, ("%d EUR je Feld" if je == "je Feld" else "%d EUR je Stück") % preis, text, _money_ok(preis), func(): _plan_oeffne(tid)))

# Bauen-Reiter: Aufsteller (Erfindungen aus der Werkstatt)
func _bau_katalog_aufsteller() -> void:
	for cid in CONTAINER:
		var cn: int = _aufsteller_anzahl(cid)
		if not _recyclinghof_fertig():
			_hand_cards.add_child(_card(String(CONTAINER[cid][1]), _aufsteller_name(cid), "♻️ Erst Recyclinghof", _container_sperre(), true, _container_hilfe))
			continue
		_hand_cards.add_child(_card(String(CONTAINER[cid][1]), _aufsteller_name(cid), "%d EUR" % int(_aufsteller_preis(cid)), "Je Stück: %s t weniger CO2 im Jahr und 1 kg weniger Restmüll je Einwohner. Aufgestellt: %d von %d. Je 5x5 Kacheln nur einer dieser Sorte." % [str(CONTAINER[cid][3]).replace(".", ","), cn, MAX_AUFSTELLER], _money_ok(_aufsteller_preis(cid)) and cn < MAX_AUFSTELLER, _aufsteller_starten.bind(cid)))
	var zu := 0
	for pid in WERKSTATT_OK:
		if not PRODUCTS.has(pid):
			continue
		if not _aufsteller_frei(pid):
			zu += 1
			if zu > 1:
				continue
		var nm: String = _aufsteller_name(pid)
		var emo: String = String(AUFSTELLER_EMOJI.get(pid, "📦"))
		if not _aufsteller_frei(pid):
			_hand_cards.add_child(_card("🔒", nm, "ab %d" % int(PRODUCT_YEAR[pid]) if not _prod_ok(pid) else "gesperrt", "Erst erfinden (Reiter „Erfinden“), dann aufstellen.", false, Callable()))
			continue
		var pid2: String = pid
		var n: int = _aufsteller_anzahl(pid)
		var ok: bool = _money_ok(_aufsteller_preis(pid)) and n < MAX_AUFSTELLER
		_hand_cards.add_child(_card(emo, nm, "%d EUR" % int(_aufsteller_preis(pid)), "Miete %d EUR im Monat pro Stück. Aufgestellt: %d von %d.%s" % [int(float(PRODUCTS[pid][1]) * AUFSTELLER_MIETE * gewinn_faktor()), n, MAX_AUFSTELLER, "" if _aktiv(pid) else " Nicht mehr gefragt, keine Miete." ], ok, func(): _aufsteller_starten(pid2)))

func anzahl_siedlungshaeuser_oder_null() -> int:
	return _welt.anzahl_siedlungshaeuser() if _welt != null else 0

# Vor jedem Bau noch einmal fragen, auch wenn Max schon auf einem Grundstueck steht
func _bau_fragen(t: String) -> void:
	if _am_altbau(t):
		_altbau_fragen()
		return
	var plot: Dictionary = _plot_fuer(t)
	var zusammen: bool = plot.is_empty() and not BAU_PLOT.has(t) and not (t in BAU_GLEIS) and not _zusammen_platz(_bau_g(t), t).is_empty()
	if not _build_ok(t) or _bau_sperre(t) != "" or (plot.is_empty() and not zusammen):
		_card_build(t)   # sagt, was noch fehlt
		return
	if _bau_voll():
		_bau_voll_fragen(_bau_fragen.bind(t))
		return
	if not _money_ok(_bau_preis(t)):
		_geld_fehlt(_bau_preis(t))
		return
	var wunsch: String = _bau_wunsch
	var wo: String = "deinen Grundstücken nebeneinander" if zusammen else "„%s“" % plot["name"]
	var tage: float = _neubau_tage(t)
	_confirm_buy("%s auf %s bauen?\nBauzeit: %s." % [NEW_BUILDINGS[t][0], wo, _tage_text(tage)], "%d €" % int(_bau_preis(t)), func():
		_bau_wunsch = wunsch
		_card_build(t), "🏗️ Bauen?", "Ja, bauen", false, _katalog_auf.bind("bauen"), _grund_knoepfe(t, plot), String(plot.get("id", "")))

# Aus der Bau-Frage heraus: den Grund auf der Karte ansehen und dort mit "Zurueck" und "Weiter" einen anderen waehlen
func _grund_knoepfe(t: String, plot: Dictionary) -> Array:
	var oid: String = String(plot.get("id", ""))
	var liste: Array = [] if BAU_PLOT.has(t) else _blaetter_liste(t)
	if oid == "" and liste.is_empty():
		return []
	return [["📍 Grund zeigen oder anderen wählen", func():
		if liste.has(oid) or oid == "":
			_bau_ziel = t
			_close_sel()
			_blaettern_zeigen(t, liste, maxi(liste.find(oid), 0))
		else:
			_ansehen(oid)]]

func _card_build(t: String) -> void:
	if not _build_ok(t):
		return
	if _bau_sperre(t) != "":
		_show_toast(_bau_sperre(t))
		return
	if _bau_voll():
		_bau_voll_fragen(_card_build.bind(t))
		return
	var plot: Dictionary = _plot_fuer(t)
	if plot.is_empty() and not BAU_PLOT.has(t) and not (t in BAU_GLEIS):
		var z: Dictionary = _zusammen_platz(_bau_g(t), t)
		if not z.is_empty():
			if not _money_ok(_bau_preis(t)):
				_geld_fehlt(_bau_preis(t))
				return
			plot = _zusammenlegen(z["k"], _bau_g(t))
	if plot.is_empty():
		var gn: int = _bau_g(t)
		if BAU_PLOT.has(t):
			_show_toast("Dafür brauchst du den Bauplatz %s (Bauen, dann „Kaufen“)." % _platz_wo(t))
			for o in objs:   # gleich zeigen, wo er liegt
				if o["type"] == "leer" and o["owner"] != "player" and o["forsale"] and _platz_passt(t, o):
					_ansehen(o["id"])
					break
			return
		if t in BAU_GLEIS:
			_show_toast("Dafür brauchst du einen „Grund am Gleis“ (Bauen, dann „Kaufen“). Oder leg in „Stadt planen“ eigene Schienen bis auf ein Feld an deinen Grund.")
			return
		_show_toast("Kaufe zuerst eine freie Fläche (Bauen, dann „Kaufen“)." if gn <= 1 else "Dafür brauchst du eine freie Fläche %dx%d. Kaufe oder plane eine." % [gn, gn])
		return
	_current = plot
	_do_new(t)
	_rebuild_hand()

# Werkzeug-Laden: Auswahl der Artikel mit Preis
var _shop_panel: Control = null

func _enter_shop() -> void:
	_walk_max_to("werkzeugladen", func():
		if _shop_panel == null:
			_toggle_shop())

# Gemeinsame Groesse der grossen Fenster (Uebersicht, Bauen, Erfinden, Shop), Wunsch des Nutzers 22.12.2026:
# alle gleich, seit 30.12.2026 bis ganz hinunter, auch ueber die Leiste (deshalb steht das Geld oben im Fenster, geld_schild),
# und links etwas eingerueckt, damit am Handy die Kamera nichts verdeckt
func fenster_rahmen() -> Rect2:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var links: float = fenster_links()
	var groesse := Vector2(minf(vp.x - links - 10.0, 1060.0), vp.y - 12.0)
	return Rect2(Vector2(maxf(links, (vp.x - groesse.x) / 2.0), 6.0), groesse)

func fenster_links() -> float:
	var links := 44.0
	if OS.has_feature("mobile"):   # so breit ist der Rand mit der Kamera
		var px: float = get_window().size.x / maxf(1.0, get_viewport().get_visible_rect().size.x)
		links = clampf(DisplayServer.get_display_safe_area().position.x / maxf(0.1, px) - 18.0, 44.0, 80.0)
	return links

# Die Leiste mit dem Geld liegt hinter dem Fenster: der Betrag steht deshalb auch in der Titelzeile
func geld_schild(kopf: Node) -> void:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", Color(1.0, 0.83, 0.35))
	l.text = "💶 %s €   " % projekte.punkte(dash.player_capital) if dash != null else ""
	l.add_to_group("geld_schild")
	kopf.add_child(l)

# Das Fenster bleibt mittig, auch wenn der Inhalt es breiter macht als geplant (Handy: sonst rutscht es nach links und
# der Schliessen-Knopf liegt neben dem Bildschirm)
func fenster_mitte(root: Control) -> void:
	var nr: int = root.get_instance_id()   # die Nummer, nicht das Fenster: es kann schon wieder zu sein
	var f := func():
		var fenster = instance_from_id(nr)
		if fenster == null or not fenster.is_inside_tree():
			return
		var vp: Vector2 = get_viewport().get_visible_rect().size
		var p := Vector2(maxf(6.0, minf(maxf(fenster_links(), (vp.x - fenster.size.x) / 2.0), vp.x - fenster.size.x - 6.0)), maxf(6.0, (vp.y - fenster.size.y) / 2.0)).round()
		if fenster.position != p:
			fenster.position = p
	# Umbrechende Zeilen machen es beim Oeffnen kurz viel zu hoch, von selbst wird es nicht wieder kleiner: dann laege
	# der untere Teil ausserhalb und nichts liesse sich rollen
	var kuerzen := func():
		var fenster = instance_from_id(nr)
		if fenster == null or not fenster.is_inside_tree():
			return
		var h: float = maxf(fenster_rahmen().size.y, fenster.get_combined_minimum_size().y)
		if fenster.size.y > h + 1.0:
			fenster.size.y = h
	root.resized.connect(f)
	root.resized.connect(func(): kuerzen.call_deferred())
	f.call_deferred()
	kuerzen.call_deferred()

# raum = der betretene Laden: dann liegt das Fenster dort statt ueber der Karte
func _toggle_shop(raum: Node = null) -> void:
	if _shop_panel != null:
		_shop_panel.queue_free()
		_shop_panel = null
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var rahmen: Rect2 = fenster_rahmen()
	var w: float = rahmen.size.x
	var h: float = rahmen.size.y
	var root := Control.new()
	root.z_index = 70
	root.size = Vector2(w, h)
	root.position = rahmen.position
	var bg := Panel.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.16, 0.11, 0.07, 0.98)
	st.border_color = Color(0.55, 0.38, 0.18)
	st.set_border_width_all(4)
	st.set_corner_radius_all(10)
	bg.add_theme_stylebox_override("panel", st)
	root.add_child(bg)
	if ResourceLoader.exists("res://assets/laden.png"):
		var tr := TextureRect.new()
		tr.texture = load("res://assets/laden.png")
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		root.add_child(tr)
		var dim := ColorRect.new()
		dim.color = Color(0, 0, 0, 0.35)
		dim.set_anchors_preset(Control.PRESET_FULL_RECT)
		root.add_child(dim)
	# Verkaeufer (Bild assets/npc_laden.png), rechts neben den Artikeln
	var right_room: float = 0.0
	if w > 700.0 and ResourceLoader.exists("res://assets/npc_laden.png"):
		var vt := TextureRect.new()
		vt.texture = load("res://assets/npc_laden.png")
		vt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		vt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var fh: float = h * 0.66
		var fw: float = fh * 225.0 / 487.0
		vt.size = Vector2(fw, fh)
		vt.position = Vector2(w - fw - 14.0, h - fh - 6.0)
		vt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(vt)
		right_room = fw + 24.0
		var sp := PanelContainer.new()
		var sps := StyleBoxFlat.new()
		sps.bg_color = Color(0.93, 0.88, 0.76, 0.95)
		sps.set_corner_radius_all(8)
		sps.set_content_margin_all(8)
		sp.add_theme_stylebox_override("panel", sps)
		var sl := Label.new()
		sl.name = "ShopSpruch"
		sl.text = "Guten Tag! Schauen Sie sich in Ruhe um. Für jede Erfindung das passende Werkzeug."
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sl.custom_minimum_size = Vector2(fw + 10.0, 0)
		sl.add_theme_font_size_override("font_size", 14)
		sl.add_theme_color_override("font_color", Color(0.15, 0.1, 0.05))
		sp.add_child(sl)
		sp.position = Vector2(w - fw - 30.0, 60.0)
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(sp)
	var mc := MarginContainer.new()
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		mc.add_theme_constant_override("margin_" + side, 12)
	if right_room > 0.0:
		mc.add_theme_constant_override("margin_right", int(12.0 + right_room))
	root.add_child(mc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	mc.add_child(vb)
	var head := HBoxContainer.new()
	vb.add_child(head)
	var t := Label.new()
	t.name = "ShopTitle"
	t.add_theme_font_size_override("font_size", 22)
	t.add_theme_color_override("font_color", Color(1, 0.92, 0.7))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	var x := Button.new()
	x.text = "✖"
	x.focus_mode = Control.FOCUS_NONE
	x.custom_minimum_size = Vector2(64, 48)
	x.pressed.connect(func(): _toggle_shop())
	head.add_child(x)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	# Sprungknoepfe zu den Jahrzehnten
	var spr := HBoxContainer.new()
	spr.name = "ShopSprung"
	spr.add_theme_constant_override("separation", 6)
	vb.add_child(spr)
	vb.move_child(spr, 1)
	var liste := VBoxContainer.new()
	liste.name = "ShopListe"
	liste.set_meta("spalten", 5 if w > 1100.0 else 4 if w > 800.0 else (3 if w > 560.0 else 2))
	liste.add_theme_constant_override("separation", 8)
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(liste)
	sc.set_meta("liste", liste)
	sc.name = "ShopScroll"
	if raum == null:
		_area.add_child(root)
	else:
		var dunkel := ColorRect.new()   # verdeckt die Knoepfe im Raum, Klick daneben schliesst
		dunkel.color = Color(0, 0, 0, 0.5)
		dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
		dunkel.gui_input.connect(func(ev):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				_toggle_shop())
		raum.add_child(dunkel)
		raum.add_child(root)
		root.tree_exited.connect(func():
			if is_instance_valid(dunkel):
				dunkel.queue_free()
			if _shop_panel == root:
				_shop_panel = null)
	_shop_panel = root
	_fill_shop()
	for dek in ShopArtikelScript.DEKADEN:
		var db := Button.new()
		db.text = "%der" % dek
		db.focus_mode = Control.FOCUS_NONE
		db.pressed.connect(_shop_zeige.bind(dek))
		spr.add_child(db)
	_shop_zeige.call_deferred(clampi(_decade(_year()), 1980, 2030))

# Der Verkaeufer im Shop-Fenster sagt etwas zum Kauf
func _shop_spruch(text: String) -> void:
	var l: Label = _shop_panel.find_child("ShopSpruch", true, false) if _shop_panel != null else null
	if l != null:
		l.text = text

func _fill_shop() -> void:
	if _shop_panel == null:
		return
	var title: Label = _shop_panel.find_child("ShopTitle", true, false)
	var cap: int = int(dash.player_capital) if dash != null else 0
	title.text = "🛒 Werkzeug-Laden    Kapital: %d EUR" % cap
	_fuelle_liste(_shop_panel.find_child("ShopScroll", true, false), _shop_schritte)

func _shop_schritte(liste: VBoxContainer) -> Array:
	var l: Array = []
	# Kuenftige Jahrzehnte zeigen nur ihre Ueberschrift
	for dek in ShopArtikelScript.DEKADEN:
		var block: VBoxContainer = _block(liste, dek)
		var kopf := Label.new()
		kopf.name = "Dek%d" % dek
		kopf.text = "%der: %s" % [dek, ShopArtikelScript.DEKADEN[dek]]
		kopf.add_theme_font_size_override("font_size", 19)
		kopf.add_theme_color_override("font_color", Color(1, 0.92, 0.7))
		block.add_child(kopf)
		if dek > _decade(_year()) and not _admin_zukunft:
			kopf.text = "🔒 %s   (%s)" % [kopf.text, _ab_text(dek)]
			continue
		var grid := GridContainer.new()
		grid.columns = int(liste.get_meta("spalten"))
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		block.add_child(grid)
		var werkzeug: Array = ShopArtikelScript.ids_der_dekade(TOOLS, dek)
		var vornliste: Array = [_tool_wunsch]
		if _fuehrung_werkzeug() != "":
			vornliste += ["loetkolben", "werkbank"]   # die Fuehrung schickt Max zu diesen zwei: sie stehen ganz oben
		for vorn in vornliste:
			if vorn in werkzeug and not (vorn in tools):
				var w: String = vorn
				werkzeug.erase(w)
				l.append([block, func(): grid.add_child(_shop_karte(w, TOOLS[w], false, "Labor-Werkzeug für Erfindungen", _card_tool.bind(w)))])
		var artikel: Array = ShopArtikelScript.ids_der_dekade(laden_art.ARTIKEL, dek)
		if _tool_wunsch in artikel and not (_tool_wunsch in laden_art.gekauft):   # deswegen ist Max hier: ganz vorne
			artikel.erase(_tool_wunsch)
			artikel.push_front(_tool_wunsch)
		for aid in artikel:
			l.append([block, func(): grid.add_child(_shop_karte(aid, laden_art.ARTIKEL[aid], aid in laden_art.gekauft, laden_art.wirkung_text(aid), _card_artikel.bind(aid)))])
		for tid in werkzeug:
			l.append([block, func(): grid.add_child(_shop_karte(tid, TOOLS[tid], tid in tools, "Labor-Werkzeug für Erfindungen", _card_tool.bind(tid)))])
	return l

func _shop_karte(id: String, d: Array, hat: bool, wirkung: String, kaufen: Callable) -> PanelContainer:
	var gibt_es: bool = int(d[3]) <= _year()
	var pc := PanelContainer.new()
	pc.set_meta("karte_id", id)
	pc.custom_minimum_size = Vector2(150, 150)
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.6, 0.75, 0.55, 0.95) if hat else (Color(0.93, 0.87, 0.70, 0.95) if gibt_es else Color(0.62, 0.6, 0.56, 0.9))
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(8)
	pc.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	pc.add_child(v)
	if d.size() > 5:
		pc.tooltip_text = String(d[5])
	# Bild des Artikels (assets/items/<id>.png), sonst das Emoji
	var texte: Array = [[String(d[1]), 36], [String(d[0]), 15], [wirkung, 12]]
	var bild: String = "res://assets/items/%s.png" % id
	if ResourceLoader.exists(bild):
		texte.remove_at(0)
		var tr := TextureRect.new()
		tr.texture = _karten_bild(bild)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(0, 64)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(tr)
	for z in texte:
		var l := Label.new()
		l.text = z[0]
		l.add_theme_font_size_override("font_size", z[1])
		l.add_theme_color_override("font_color", Color(0.2, 0.1, 0.03))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
	var platz := Control.new()
	platz.size_flags_vertical = Control.SIZE_EXPAND_FILL
	platz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(platz)
	var bt := Button.new()
	bt.focus_mode = Control.FOCUS_NONE
	var halle_fehlt: bool = id == "windkanal" and _halle().is_empty()
	bt.disabled = hat or not gibt_es or halle_fehlt
	if hat:
		bt.text = "✔ gekauft"
	elif not gibt_es:
		bt.text = "🔒 ab %d" % int(d[3])
	elif halle_fehlt:
		bt.text = "Erst Forschungshalle"
	else:
		bt.text = "Kaufen  %d EUR" % int(d[2])
		var frage: String = "%s %s" % [d[1], d[0]] + ("\n%s\n%s" % [d[5], wirkung] if d.size() > 5 else "")
		var fragen := func(): _confirm_buy(frage, "%d EUR" % int(d[2]), kaufen)
		if _money_ok(float(d[2])):
			bt.pressed.connect(fragen)
		else:
			_zu_teuer(bt, float(d[2]), fragen)
	v.add_child(bt)
	return pc

# ---- Volle Fenster nach und nach fuellen ----
# Das Fenster ist sofort da. Zuerst kommen alle Ueberschriften und das gewuenschte Jahrzehnt, dann der Rest, je Bild nur
# wenige Karten: Alle auf einmal einzusetzen hielt das Spiel ueber eine halbe Sekunde an (gemessen 29.12.2026).
# Beim Auffrischen werden die Karten ebenso nach und nach ausgetauscht. Jeder Schritt ist [Block, Funktion].
const HAEPPCHEN_MS := 8
const HAEPPCHEN_KARTEN := 3

# Ein Block (Jahrzehnt oder Gruppe) in der Liste; seine Karten kommen spaeter
func _block(liste: VBoxContainer, nr: int) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_theme_constant_override("separation", 8)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.set_meta("nr", nr)
	liste.add_child(b)
	return b

# Lange Knopf-Texte ("Erst erfinden: ...") auf Karten umbrechen, sonst wird das Fenster breiter als der Schirm
func _knoepfe_umbrechen(block: Control, breite: float) -> void:
	for g in block.find_children("*", "GridContainer", true, false):
		var platz: float = breite / maxi(1, g.columns) - 34.0
		for i in range(int(g.get_meta("geprueft", 0)), g.get_child_count()):
			for b in g.get_child(i).find_children("*", "Button", true, false):
				if b.get_combined_minimum_size().x > platz:
					b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		g.set_meta("geprueft", g.get_child_count())

func _fuelle_liste(sc: ScrollContainer, schritte: Callable) -> void:
	var nr: int = int(sc.get_meta("nr", 0)) + 1
	sc.set_meta("nr", nr)
	var kennung: int = sc.get_instance_id()   # nie das Fenster selbst in die Funktion: Es kann inzwischen zu sein
	var gilt := func() -> bool: return _liste_gilt(kennung, nr)
	var alt: VBoxContainer = sc.get_meta("liste")
	var voll: bool = alt.has_meta("voll")   # steht schon alles da: nur auffrischen
	if not voll:
		sc.set_meta("laeuft", true)
	var neu := VBoxContainer.new()
	neu.add_theme_constant_override("separation", 8)
	neu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if alt.has_meta("spalten"):
		neu.set_meta("spalten", alt.get_meta("spalten"))
	await get_tree().process_frame
	await get_tree().process_frame
	if not gilt.call():
		neu.free()
		return
	var l: Array = schritte.call(neu)
	if voll:
		await _liste_auffrischen(sc, alt, neu, l, gilt)
		return
	var ziel_nr: int = int(sc.get_meta("ziel", clampi(_decade(_year()), 1980, 2030)))
	sc.remove_meta("ziel")
	var halt := {"block": _block_von(neu, ziel_nr), "oben": 0.0, "soll": 0}   # dieser Block bleibt beim Fuellen an seinem Platz
	var platz: int = alt.get_index()
	var eltern: Node = alt.get_parent()
	eltern.remove_child(alt)
	alt.queue_free()
	neu.name = alt.name
	eltern.add_child(neu)
	eltern.move_child(neu, platz)
	sc.set_meta("liste", neu)
	var halten := func() -> void: _liste_halten(kennung, nr, halt)
	for b in neu.get_children():
		b.item_rect_changed.connect(halten)
	sc.get_v_scroll_bar().changed.connect(halten)
	var t0: int = Time.get_ticks_msec()
	var n := 0
	while not l.is_empty():
		if n >= HAEPPCHEN_KARTEN or Time.get_ticks_msec() - t0 > HAEPPCHEN_MS:
			await get_tree().process_frame
			if not gilt.call():
				return
			t0 = Time.get_ticks_msec()
			n = 0
			if sc.has_meta("ziel"):   # inzwischen ein anderes Jahrzehnt gewaehlt
				ziel_nr = int(sc.get_meta("ziel"))
				sc.remove_meta("ziel")
				halt["block"] = _block_von(neu, ziel_nr)
				halt["soll"] = sc.scroll_vertical
				halten.call()
		var s: Array = l.pop_at(_naechster_schritt(l, halt["block"]))
		s[1].call()
		_knoepfe_umbrechen(s[0], sc.size.x)
		n += 1
	neu.set_meta("voll", true)
	await get_tree().process_frame
	await get_tree().process_frame
	if gilt.call():
		sc.remove_meta("laeuft")
		sc.get_v_scroll_bar().changed.disconnect(halten)
		if sc.has_meta("ziel"):
			var b: Control = _block_von(neu, int(sc.get_meta("ziel")))
			sc.remove_meta("ziel")
			if b != null:
				sc.scroll_vertical = _hoehe_im_rollbereich(sc, b)

func _liste_gilt(kennung: int, nr: int) -> bool:
	var sc = instance_from_id(kennung)
	return is_instance_valid(sc) and not sc.is_queued_for_deletion() and int(sc.get_meta("nr")) == nr

# Waehrend des Fuellens bleibt der gewaehlte Block oben stehen, auch wenn darueber Karten dazukommen
func _liste_halten(kennung: int, nr: int, halt: Dictionary) -> void:
	if not _liste_gilt(kennung, nr) or not is_instance_valid(halt["block"]):
		return
	var sc: ScrollContainer = instance_from_id(kennung)
	if not sc.has_meta("laeuft"):
		return
	var oben: float = _hoehe_im_rollbereich(sc, halt["block"])
	if sc.scroll_vertical == int(halt["soll"]):
		sc.scroll_vertical = int(oben)
	elif oben != halt["oben"]:   # Max rollt schon selbst: was er sieht, bleibt stehen
		Wischen.versetzt(sc, oben - halt["oben"])
		sc.scroll_vertical += int(oben - halt["oben"])
		halt["oben"] = oben
		halt["soll"] = -1
		return
	halt["oben"] = oben
	halt["soll"] = sc.scroll_vertical

func _block_von(liste: Control, nr: int) -> Control:
	for b in liste.get_children():
		if int(b.get_meta("nr", -1)) == nr:
			return b
	return null

# Erst der gewuenschte Block, dann was darunter kommt, zuletzt was darueber liegt (von unten nach oben)
func _naechster_schritt(l: Array, block: Control) -> int:
	var ab: int = block.get_index() if block != null else 0
	var beste := 0
	var wert := INF
	for i in l.size():
		var d: float = l[i][0].get_index() - ab
		var w: float = d if d >= 0.0 else 1000.0 - d
		if w < wert:
			wert = w
			beste = i
	return beste

# Karten einzeln gegen neue tauschen; hat ein Block jetzt andere oder mehr Karten, wird er ganz getauscht
func _liste_auffrischen(sc: ScrollContainer, alt: VBoxContainer, neu: VBoxContainer, l: Array, gilt: Callable) -> void:
	var t0: int = Time.get_ticks_msec()
	for s in l:
		if Time.get_ticks_msec() - t0 > HAEPPCHEN_MS:
			await get_tree().process_frame
			if not gilt.call():
				neu.free()
				return
			t0 = Time.get_ticks_msec()
		s[1].call()
		_knoepfe_umbrechen(s[0], sc.size.x)
	var nummern := func(v: Control) -> Array: return v.get_children().map(func(b): return [b.get_meta("nr", -1), b.get_child_count()])
	if nummern.call(alt) != nummern.call(neu):   # andere Gruppen: alles auf einmal
		for b in alt.get_children():
			alt.remove_child(b)
			b.queue_free()
		for b in neu.get_children():
			neu.remove_child(b)
			alt.add_child(b)
		neu.free()
		return
	var paare: Array = []   # [Eltern, altes, neues]
	for i in alt.get_child_count():
		for j in alt.get_child(i).get_child_count():
			var a: Node = alt.get_child(i).get_child(j)
			var b: Node = neu.get_child(i).get_child(j)
			if a is Container and a.get_child_count() == b.get_child_count():
				for k in a.get_child_count():
					paare.append([a, a.get_child(k), b.get_child(k)])
			else:
				paare.append([alt.get_child(i), a, b])
	var n := 0
	for p in paare:
		if n >= HAEPPCHEN_KARTEN:
			await get_tree().process_frame
			if not gilt.call():
				neu.free()
				return
			n = 0
		n += 1
		if not is_instance_valid(p[1]) or p[1].get_parent() != p[0]:
			continue
		var stelle: int = p[1].get_index()
		var name_alt: StringName = p[1].name
		p[0].remove_child(p[1])
		p[1].queue_free()
		p[2].get_parent().remove_child(p[2])
		p[0].add_child(p[2])
		p[0].move_child(p[2], stelle)
		p[2].name = name_alt
	neu.free()

# Abstand eines Elements vom oberen Rand des Rollinhalts (die Liste liegt evtl. unter Reitern)
func _hoehe_im_rollbereich(sc: ScrollContainer, c: Control) -> int:
	var y := 0.0
	var n: Node = c
	while n != null and n.get_parent() != sc and n is Control:
		y += (n as Control).position.y
		n = n.get_parent()
	return int(y)

# Kleine Bilder fuer Karten bleiben im Speicher, dann geht das Fenster beim naechsten Mal schneller auf
var _karten_bilder: Dictionary = {}

func _karten_bild(pfad: String) -> Texture2D:
	if not _karten_bilder.has(pfad):
		var huelle: AtlasTexture = null
		if ResourceLoader.exists(pfad):   # erst die leere Huelle, das Bild kommt nebenher dazu: Laden dauert sonst 5 bis 20 ms je Karte
			huelle = AtlasTexture.new()
			_bilder_offen.append(pfad)
		_karten_bilder[pfad] = huelle
	return _karten_bilder[pfad]

var _bilder_offen: Array = []
var _bilder_laden: Array = []

func _bilder_vor() -> void:
	for pfad in _bilder_laden.duplicate():
		if ResourceLoader.load_threaded_get_status(pfad) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_karten_bilder[pfad].atlas = ResourceLoader.load_threaded_get(pfad)
			_bilder_laden.erase(pfad)
	while not _bilder_offen.is_empty() and _bilder_laden.size() < 3:
		var pfad: String = _bilder_offen.pop_front()
		if ResourceLoader.load_threaded_request(pfad) == OK:
			_bilder_laden.append(pfad)

# ---- Grosses Fenster nach Jahrzehnten: Erfindungen und Bauwerke ----
var _katalog: Control = null
var _bau_filter: String = "alle"   # Bauen-Fenster: nur eine Art zeigen
var _katalog_art: String = ""      # "erfinden", "bauen" oder "" (zu)

func _katalog_zu() -> void:
	projekte.zu()
	if _katalog != null:
		_katalog.queue_free()
		_katalog = null
	_katalog_art = ""

var suche = load("res://scripts/Suche.gd").new(self)   # Gebaeude suchen
var _suchwort := ""            # Suche im Bauen-Fenster

# Nach „Hier bauen“ zeigt das Fenster nur, was auf diesem Grundstueck erlaubt ist (Wunsch des Nutzers 29.12.2026)
var _hier_vor := false   # das naechste Oeffnen gilt fuer _bau_wunsch
var _nur_hier := false

func _hier_erlaubt(t: String) -> bool:
	var o: Dictionary = _find(_bau_wunsch)
	return not o.is_empty() and _build_ok(t) and (_mehrmals(t) or _bau_objekt(t).is_empty()) and _passt_auf(t, o)

func _hier_spaeter() -> Array:
	var o: Dictionary = _find(_bau_wunsch)
	var l: Array = BauKatalogScript.NUTZEN.keys().filter(func(t): return int(BUILD_YEAR.get(t, 1980)) < 9999 and not _build_ok(t) and _passt_auf(t, o))
	l.sort_custom(func(a, b): return int(BUILD_YEAR.get(a, 1980)) < int(BUILD_YEAR.get(b, 1980)))
	return l

func _hier_typen() -> Array:
	return BauKatalogScript.NUTZEN.keys().filter(_hier_erlaubt)

func _katalog_auf(art: String, wort: String = "") -> void:
	_nur_hier = _hier_vor and art == "bauen" and not _find(_bau_wunsch).is_empty()
	_hier_vor = false
	var hier: Array = _hier_typen() if _nur_hier else []
	if _nur_hier:
		_bau_filter = "alle"
	_katalog_zu()
	suche.zu()
	_suchwort = wort
	_katalog_art = art
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var root := PanelContainer.new()
	root.z_index = 70
	var fr: Rect2 = fenster_rahmen()
	root.size = fr.size
	root.position = fr.position
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.1, 0.2, 0.13, 0.98) if art == "erfinden" else Color(0.2, 0.15, 0.09, 0.98)
	st.border_color = Color(0.45, 0.7, 0.35) if art == "erfinden" else Color(0.85, 0.62, 0.25)
	st.set_border_width_all(4)
	st.set_corner_radius_all(10)
	st.set_content_margin_all(14)
	root.add_theme_stylebox_override("panel", st)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	root.add_child(vb)
	var kopf := HBoxContainer.new()
	vb.add_child(kopf)
	var t := Label.new()
	t.text = "💡 Erfindungen für die Umwelt" if art == "erfinden" else "🏗️ Bauen und Kaufen" + ((" · erlaubt auf: „%s“" if _nur_hier else " · markiert: „%s“") % String(_find(_bau_wunsch)["name"]) if _bau_wunsch != "" and not _find(_bau_wunsch).is_empty() else "")
	t.add_theme_font_size_override("font_size", 22)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(t)
	var x := Button.new()
	x.text = "✖"
	x.focus_mode = Control.FOCUS_NONE
	x.custom_minimum_size = Vector2(64, 48)   # gross genug fuer den Finger
	x.pressed.connect(_close_sel)
	geld_schild(kopf)
	kopf.add_child(x)
	var marke: Dictionary = _find(_bau_wunsch) if art == "bauen" and _bau_wunsch != "" else {}
	if not marke.is_empty() and marke["type"] == "leer" and _nur_wofuer(marke) != "":   # dieser Grund ist nur fuer Bestimmtes
		var nur := Label.new()
		nur.text = "⚠️ " + _nur_info(marke)
		nur.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nur.add_theme_font_size_override("font_size", 15)
		nur.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
		vb.add_child(nur)
	# Reiter und Filter bleiben beim Rollen oben stehen, das Suchfeld rollt mit (Wunsch des Nutzers 22.12.2026)
	var sc := ScrollContainer.new()
	sc.name = "ShopScroll"
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	var oben := VBoxContainer.new()
	oben.add_theme_constant_override("separation", 8)
	oben.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(oben)
	var spr := HFlowContainer.new()
	spr.add_theme_constant_override("h_separation", 6)
	vb.add_child(spr)
	vb.move_child(spr, sc.get_index())
	var ziele: Array = [[0, "🧰 Aufstellen"], [1, "🌳 Stadtbild"], [2, "🏭 Betrieb"]] if art == "bauen" else []
	for dek in KatalogScript.DEKADEN:
		ziele.append([dek, "%der" % dek])
	if _nur_hier:   # nur Jahrzehnte, in denen etwas dabei ist
		ziele = ziele.filter(func(z): return hier.any(func(t): return _decade(int(BUILD_YEAR[t])) == z[0]))
		if ziele.size() < 2 or hier.size() <= 8:
			ziele.clear()
	for z in ziele:
		var db := Button.new()
		db.text = z[1]
		db.focus_mode = Control.FOCUS_NONE
		db.pressed.connect(func():
			# Aufstellen, Stadtbild und Betrieb gibt es nur in der Ansicht "Alle"
			if _katalog_art == "bauen" and (_bau_filter == "kauf" or (int(z[0]) <= 2 and _bau_filter != "alle")):
				_bau_filter = "alle"
				_katalog_auf("bauen")
			_shop_zeige.call_deferred(z[0], _katalog))   # nach dem Sprung, den das Oeffnen selbst macht
		spr.add_child(db)
	if _nur_hier:
		var ab := Button.new()
		ab.text = "🏗️ Alle Gebäude zeigen"
		ab.focus_mode = Control.FOCUS_NONE
		ab.pressed.connect(func(): _katalog_auf.call_deferred("bauen"))
		spr.add_child(ab)
	if art == "bauen":
		var fz := HFlowContainer.new()
		fz.add_theme_constant_override("h_separation", 6)
		vb.add_child(fz)
		vb.move_child(fz, sc.get_index())
		var gruppe := ButtonGroup.new()
		var arten: Array = ["kauf", "max"] + BauKatalogScript.ARTEN.keys()
		if _nur_hier:   # nur Arten, die hier etwas haben
			arten = arten.filter(func(a): return a == "alle" or hier.any(func(t): return BauKatalogScript.art(t) == a))
			if hier.size() <= 8 or arten.size() < 3:
				arten.clear()
		for fa in arten:
			var fb := Button.new()
			fb.text = "📍 Kaufen" if fa == "kauf" else ("👔 Max' Firmen" if fa == "max" else BauKatalogScript.ARTEN[fa])
			fb.toggle_mode = true
			fb.button_group = gruppe
			fb.button_pressed = fa == _bau_filter
			fb.focus_mode = Control.FOCUS_NONE
			fb.pressed.connect(func():
				_bau_filter = fa
				_katalog_fuellen()
				_shop_zeige(clampi(_decade(_year()), 1980, 2030), root))
			fz.add_child(fb)
	if art == "bauen" and not (_nur_hier and hier.size() <= 8):
		var feld := LineEdit.new()
		feld.placeholder_text = "🔍 Gebäude suchen, z. B. Labor"
		feld.text = wort
		feld.clear_button_enabled = true
		feld.custom_minimum_size = Vector2(0, 40)
		feld.text_changed.connect(func(w: String):
			_suchwort = w
			_katalog_fuellen())
		oben.add_child(feld)
	var liste := VBoxContainer.new()
	liste.name = "KatalogListe"
	liste.add_theme_constant_override("separation", 8)
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	oben.add_child(liste)
	sc.set_meta("liste", liste)
	_area.add_child(root)
	fenster_mitte(root)
	_katalog = root
	_rebuild_hand(true)   # markiert den Reiter und fuellt das Fenster
	_shop_zeige.call_deferred(6 if art == "bauen" and _bau_filter.begins_with("z_") else clampi(_decade(_year()), 1980, 2030), root)

# Inhalt neu aufbauen (auch waehrend das Fenster offen ist, z. B. wenn sich das Geld aendert)
var _katalog_sig: int = 0

# Alles, was die Karten im Fenster veraendert; nur dann lohnt das Neuaufbauen
func _katalog_stand() -> int:
	var l: Array = [_year(), researched.size(), _pending.size(), skills.size(), tools.size(), lab_level, _lab_left > 0.0, _learning.size(), mitarbeiter, _welt.land.size(), _bau_voll()]
	for o in objs:
		if o["owner"] == "player":
			l.append([o["id"], o["type"], o["level"], o["groesse"]])
	for pid in (KatalogScript.NUTZEN if _katalog_art == "erfinden" else {}):
		if not (pid in researched) and _prod_ok(pid):
			l.append([_money_ok(_mat_preis(pid)), _missing(pid).size()])
	for t in (BauKatalogScript.NUTZEN if _katalog_art == "bauen" else {}):
		if _build_ok(t):
			l.append([_money_ok(_bau_preis(t)), _bau_sperre(t)])
	if _katalog_art == "bauen" and _bau_filter == "kauf":
		l.append(objs.filter(func(o): return o["owner"] != "player" and o["forsale"]).size())
	if _katalog_art == "bauen":
		for g in range(BAU_STANDARD, BAU_MAX + 1):
			l.append(_money_ok(_grund_preis(g)))
	return hash(l)

func _katalog_fuellen() -> void:
	_katalog_sig = _katalog_stand()
	_fuelle_liste(_katalog.find_child("ShopScroll", true, false), _katalog_schritte)

# Alle Karten des Fensters als einzelne kleine Schritte
func _katalog_schritte(liste: VBoxContainer) -> Array:
	var l: Array = []
	var erf: bool = _katalog_art == "erfinden"
	_zusammen_merk.clear()
	_dazu_merk.clear()
	if not erf and _suchwort.strip_edges() != "":
		var gefunden: Array = suche.typen(_suchwort)
		if _nur_hier:
			gefunden = gefunden.filter(_hier_erlaubt)
		var such: String = _suchwort.strip_edges().to_lower()
		if not _nur_hier and gefunden.is_empty() and such.length() >= 3 and ["straße", "strasse", "autobahn", "auffahrt", "parkplatz", "parken", "weg", "schienen", "gleis", "baum", "bank", "überführung", "unterführung", "bahnübergang", "schranke"].any(func(s): return s.begins_with(such) or such.begins_with(s)):
			l.append(_gruppe(liste, 1, "Straßen, Wege und Bäume", [_bau_katalog_stadtbild]))
			return l
		if gefunden.is_empty():
			_katalog_kopf(_block(liste, 0), 0, "Nichts gefunden.")
			return l
		var sg := GridContainer.new()
		sg.columns = 4 if _katalog.size.x > 900.0 else (3 if _katalog.size.x > 640.0 else 2)
		sg.add_theme_constant_override("h_separation", 8)
		sg.add_theme_constant_override("v_separation", 8)
		var sblock: VBoxContainer = _block(liste, 0)
		sblock.add_child(sg)
		for t in gefunden:
			l.append([sblock, func():
				for k in ([_bau_karte(t, not _bau_objekt(t).is_empty())] if _nur_hier else _bau_karten(t)):
					sg.add_child(k)])
		return l
	if not erf and _bau_filter == "kauf":
		l.append(_gruppe(liste, 3, "Freie Grundstücke der Stadt", [_kauf_karten.bind(true)]))
		l.append(_gruppe(liste, 4, "Häuser und Fabriken", [_kauf_karten.bind(false)]))
		l.append(_gruppe(liste, 5, "Selbst eine Stelle aussuchen", [_kauf_platzwahl]))
		return l
	if _nur_hier and _hier_typen().is_empty():
		var leer: VBoxContainer = _block(liste, 0)
		_katalog_kopf(leer, 0, "Hier geht gerade noch nichts.")
		for t in _hier_spaeter().slice(0, 3):
			_katalog_kopf(leer, 0, "🔒 %s: ab %d" % [NEW_BUILDINGS[t][0], int(BUILD_YEAR[t])])
		return l
	if _nur_hier and _suchwort == "" and _hier_typen().size() <= 8:   # wenige: alle nebeneinander, ohne Jahrzehnte
		var hg := GridContainer.new()
		hg.columns = 4 if _katalog.size.x > 900.0 else (3 if _katalog.size.x > 640.0 else 2)
		hg.add_theme_constant_override("h_separation", 8)
		hg.add_theme_constant_override("v_separation", 8)
		var hblock: VBoxContainer = _block(liste, 0)
		hblock.add_child(hg)
		var typen: Array = _hier_typen()
		typen.sort_custom(func(a, b): return int(BUILD_YEAR.get(a, 1980)) < int(BUILD_YEAR.get(b, 1980)))
		for t in typen:
			l.append([hblock, func(): hg.add_child(_bau_karte(t, not _bau_objekt(t).is_empty()))])
		return l
	if not erf and _bau_filter == "alle" and not _nur_hier:
		l.append(_gruppe(liste, 0, "Überall aufstellen, nur nicht auf Grundstücken", [_bau_katalog_aufsteller]))
		l.append(_gruppe(liste, 1, "Straßen, Wege und Bäume", [_bau_katalog_stadtbild]))
		l.append(_gruppe(liste, 2, "Dein Betrieb: Hallen und Werke für deine Erfindungen", [_bau_katalog_betrieb]))
	var hilfe: String = _bau_filter.trim_prefix("z_") if not erf and _bau_filter.begins_with("z_") else ""
	if hilfe != "":
		_katalog_kopf(_block(liste, 6), 6, "🎯 Das hilft bei: %s" % ziel.name_von(hilfe))
		if hilfe == "co2":
			l.append(_gruppe(liste, 4, "Alte Werke kaufen und sauber umbauen: Das spart am meisten", [_werke_karten]))
		if hilfe == "staub" or (hilfe == "co2" and _year() >= int(PRODUCT_YEAR["co2waesche"])):   # vor dem CO2-Waescher helfen Filter nicht gegen CO2 (Wunsch des Nutzers)
			var titel_f: String = "Oder Filter verkaufen und einbauen: hilft gegen Rauch (Feinstaub)"
			if hilfe == "co2":   # ehrlich bleiben: normale Filter halten kein CO2 zurueck
				titel_f = "Oder Filter verkaufen: gut gegen Rauch. Gegen CO2 hilft nur der CO2-Wäscher" + ("" if _year() >= 2014 else " (ab 2014)")
			l.append(_gruppe(liste, 8, titel_f, [_filter_karten]))
		var helfer: Array = ziel.erfindungen(hilfe)
		if not helfer.is_empty():
			var eblock: VBoxContainer = _block(liste, 7)
			_katalog_kopf(eblock, 7, "💡 Erfindungen")
			var eg := GridContainer.new()
			eg.columns = 4 if _katalog.size.x > 900.0 else (3 if _katalog.size.x > 640.0 else 2)
			eg.add_theme_constant_override("h_separation", 8)
			eg.add_theme_constant_override("v_separation", 8)
			eblock.add_child(eg)
			for pid in helfer:
				l.append([eblock, func(): eg.add_child(_erf_karte(pid))])
	var daten: Dictionary = KatalogScript.NUTZEN if erf else BauKatalogScript.NUTZEN
	var jahre: Dictionary = PRODUCT_YEAR if erf else BUILD_YEAR
	var titel: Dictionary = KatalogScript.DEKADEN if erf else BauKatalogScript.DEKADEN
	for dek in titel:
		var ids: Array = daten.keys().filter(func(p): return _decade(int(jahre[p])) == dek and (erf or _bau_filter == "alle" or (ziel.hilft(p, hilfe) if hilfe != "" else ((p in MAX_FIRMEN) if _bau_filter == "max" else BauKatalogScript.art(p) == _bau_filter))))
		if _nur_hier:
			ids = ids.filter(_hier_erlaubt)
		ids.sort_custom(func(a, b): return int(jahre[a]) < int(jahre[b]))
		if "minirecycling" in ids:   # steht ganz vorne (Wunsch des Nutzers 24.12.2026)
			ids.erase("minirecycling")
			ids.push_front("minirecycling")
		if erf:   # gleiche Reihenfolge wie in Bude und Labor
			_erf_reihenfolge(ids)
		if ids.is_empty():
			continue
		if dek > _decade(_year()) and not _admin_zukunft:   # kommt erst noch: nur die Ueberschrift
			_katalog_kopf(_block(liste, dek), dek, "🔒 %der: %s   (%s)" % [dek, titel[dek], _ab_text(dek)])
			continue
		var fertig: int = ids.filter(func(p): return (p in researched) if erf else not _bau_objekt(p).is_empty()).size()
		var block: VBoxContainer = _block(liste, dek)
		_katalog_kopf(block, dek, "%der: %s" % [dek, titel[dek]] if _nur_hier else "%der: %s   (%d von %d %s)" % [dek, titel[dek], fertig, ids.size(), "erfunden" if erf else "gebaut"])
		var grid := GridContainer.new()
		grid.columns = 4 if _katalog.size.x > 900.0 else (3 if _katalog.size.x > 640.0 else 2)
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		block.add_child(grid)
		for id in ids:
			l.append([block, func():
				for k in ([_erf_karte(id)] if erf else ([_bau_karte(id, not _bau_objekt(id).is_empty())] if _nur_hier else _bau_karten(id))):
					grid.add_child(k)])
	return l

# Das naechste Jahrzehnt kommt erst, wenn das Umweltziel geschafft ist
func _ab_text(d: int) -> String:
	return "erst das Ziel der %der schaffen" % ziel.dek() if d == ziel.dek() + 10 and not ziel.alle() else "ab %d" % d

# Die vier groessten CO2-Quellen, die Max kaufen oder umbauen kann
func _werke_karten() -> void:
	var l: Array = objs.filter(func(o): return float(o.get("emission", 0.0)) > 0.0 and (o["owner"] == "player" or o["forsale"]))
	l.sort_custom(func(a, b): return float(a["emission"]) > float(b["emission"]))
	for o in l.slice(0, 4):
		var mein: bool = o["owner"] == "player"
		_hand_cards.add_child(_card("🏭", String(o["name"]), "👁 Ansehen", "CO2 %d t. %s" % [int(o["emission"]), "Gehört dir, du kannst es umbauen." if mein else "Kaufen: %s €, danach umbauen." % projekte.punkte(float(o["price"]))], true, _ansehen.bind(String(o["id"]))))

# Werke, die einen Filter nehmen: ein Klick fuehrt zum naechsten Schritt (erfinden, bauen, anbieten)
func _filter_karten() -> void:
	for id in filt.WERKE:
		var o: Dictionary = filt.werk_obj(id)
		if not filt.staubt(id):
			continue
		var passt: Array = filt.FILTER.keys().filter(func(f): return filt.platz(id, f) > 0)
		var text: String = "Eingebaut: %d von %d Filtern." % [filt._rauchfilter(id).size(), int(filt.WERKE[id]["plaetze"])]
		var knopf := "👁 Ansehen"
		var cb: Callable = _ansehen.bind(String(o["id"]))
		if passt.is_empty():
			text += " Hier ist schon alles Passende drin."
		elif passt.any(func(f): return int(prod.lager.get(f, 0)) > 0):
			text += " Du hast einen passenden Filter: geh hinein und biete ihn an."
			knopf = "🧯 Filter anbieten"
			if brach.bei_brachvogel(id):
				text = "Eingebaut: %d von %d Filtern." % [filt._rauchfilter(id).size(), int(filt.WERKE[id]["plaetze"])] + " Du hast einen passenden Filter: biete ihn Brachvogel in der Alten Fabrik an."
				cb = _ansehen.bind("fabrik")
		elif passt.any(func(f): return f in researched):
			text += " Bau zuerst einen Filter, zum Beispiel in der Gewerbehalle."
			knopf = "🏭 Jetzt bauen lassen"
			cb = _ansehen.bind("gewerbe")
		else:
			text += " Erfinde zuerst einen Filter."
			knopf = "💡 Filter erfinden"
			cb = func():
				_bau_filter = "alle"
				_cat = "erfinden"
				_katalog_auf("erfinden")
		_hand_cards.add_child(_card("🧯", String(o["name"]), knopf, text, true, cb))

# Klick auf einen Balken in der Uebersicht: alles, was bei diesem Wert hilft
func _ziel_hilfe(k: String) -> void:
	_close_sel()
	_bau_wunsch = ""
	if k == "ideen":
		_bau_filter = "alle"
		_cat = "erfinden"
		_katalog_auf("erfinden")
		return
	_bau_filter = "alle" if k == "bauwerke" else "z_" + k
	_cat = "bauen"
	_katalog_auf("bauen")

func _zusammen_merk_leeren() -> void:
	_zusammen_merk.clear()

func _katalog_kopf(liste: VBoxContainer, nr: int, text: String) -> void:
	var l := Label.new()
	l.name = "Dek%d" % nr
	l.text = text
	l.add_theme_font_size_override("font_size", 19)
	l.add_theme_color_override("font_color", Color(0.85, 1.0, 0.7) if _katalog_art == "erfinden" else Color(1.0, 0.88, 0.6))
	liste.add_child(l)

func _gruppe(liste: VBoxContainer, nr: int, text: String, fuellen: Array) -> Array:
	var b: VBoxContainer = _block(liste, nr)
	return [b, _katalog_gruppe.bind(b, nr, text, fuellen)]

# Gruppe aus den ueblichen Karten; die Funktionen legen sie in _hand_cards ab
func _katalog_gruppe(liste: VBoxContainer, nr: int, text: String, fuellen: Array) -> void:
	_katalog_kopf(liste, nr, text)
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	liste.add_child(flow)
	var vorher = _hand_cards
	_hand_cards = flow
	for f in fuellen:
		f.call()
	_hand_cards = vorher

# zeilen: [Text, Schriftgroesse]; farbe: "fertig", "offen" oder "zu"
func _katalog_karte(zeilen: Array, farbe: String, knopf: String, aktiv: bool, cb: Callable, bild: Texture2D = null) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(150, 150)
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = {"fertig": Color(0.6, 0.8, 0.55), "offen": Color(0.93, 0.92, 0.78), "zu": Color(0.62, 0.65, 0.6)}[farbe]
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(8)
	pc.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	pc.add_child(v)
	if bild != null:
		var tr := TextureRect.new()
		tr.texture = bild
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(0, 84)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if farbe == "zu":
			tr.modulate = Color(0.75, 0.75, 0.75, 0.8)
		v.add_child(tr)
	for z in zeilen:
		var l := Label.new()
		l.text = z[0]
		l.add_theme_font_size_override("font_size", z[1])
		l.add_theme_color_override("font_color", Color(0.08, 0.18, 0.06))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
	var platz := Control.new()
	platz.size_flags_vertical = Control.SIZE_EXPAND_FILL
	platz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(platz)
	var bt := Button.new()
	bt.focus_mode = Control.FOCUS_NONE
	bt.text = knopf
	bt.disabled = not aktiv
	if aktiv:
		bt.pressed.connect(cb)
	elif cb.is_valid() and not _money_ok(GeldFehltScript.betrag(knopf)):
		_zu_teuer(bt, GeldFehltScript.betrag(knopf), cb)
	v.add_child(bt)
	return pc

# Erfundene Sachen: gibt es mehrere Orte zum Bauen, bekommt jeder seinen Knopf (Wunsch des Nutzers 26.12.2026)
func _bau_orte_karte(zeilen: Array, orte: Array, knopf: String, bild: Texture2D) -> PanelContainer:
	var hin := func(w: String) -> void:
		_katalog_zu()
		_ansehen(prod.werk_ziel(w))
	var k: PanelContainer = _katalog_karte(zeilen, "fertig", knopf if orte.size() == 1 else "🏭 " + prod.ort_name(orte[0]), true, hin.bind(String(orte[0])), bild)
	for i in range(1, orte.size()):
		var bt := Button.new()
		bt.focus_mode = Control.FOCUS_NONE
		bt.text = "🏭 " + prod.ort_name(orte[i])
		bt.pressed.connect(hin.bind(String(orte[i])))
		k.get_child(0).add_child(bt)
	return k

func _erf_karte(pid: String) -> PanelContainer:
	var k: PanelContainer = _erf_karte_roh(pid)
	k.set_meta("karte_id", pid)   # damit der Leitpfeil die Karte findet
	return k

func _markt_satz(pid: String) -> String:
	return (("Noch %d Jahre am Markt, Verkauf %d €." % [_rest_jahre(pid), int(PRODUCTS[pid][1])]) if _rest_jahre(pid) < 100 else "Bleibt gefragt, Verkauf %d €." % int(PRODUCTS[pid][1])) if _aktiv(pid) else "Verkauft sich nicht mehr: " + _veraltet_grund(pid)

func _erf_karte_roh(pid: String) -> PanelContainer:
	var pfad: String = "res://assets/items/%s.png" % pid   # ohne Bild: Emoji
	var bild: Texture2D = _karten_bild(pfad) if ResourceLoader.exists(pfad) else null
	var zeilen: Array = ([] if bild != null else [[String(KatalogScript.NUTZEN[pid][0]), 32]]) + [[String(PRODUCTS[pid][0]), 15], [String(KatalogScript.NUTZEN[pid][1]), 12]]
	if pid in researched:
		if sold.has(pid):   # nie nur „erfunden“ ohne zu sagen, warum es nichts mehr zu tun gibt
			zeilen.append(["Die Rechte gehören jetzt der Alten Fabrik, du hast einmalig %s € bekommen. Damit verdienst du nichts mehr." % projekte.punkte(float(sold[pid])), 11])
			return _katalog_karte(zeilen, "fertig", "✔ Rechte verkauft", false, Callable(), bild)
		if filt.FILTER.has(pid):
			zeilen.append([filt.stand(pid) if filt.anzahl(pid) > 0 else "In deiner Montagehalle oder in der Gewerbehalle bauen, dann an eine Fabrik verkaufen.", 11])
			zeilen.append([filt.noch_platz(pid), 11])
		else:
			zeilen.append([_markt_satz(pid), 11])
		if _fabrik_satz(pid) != "":
			zeilen.append([_fabrik_satz(pid), 11])
		if filt.FILTER.has(pid) and filt.offen(pid) > 0:
			var orte: Array = ["gewerbe"]
			for w in prod.filter_hallen():
				orte.push_front(w)
			return _bau_orte_karte(zeilen, orte, "🏭 Jetzt bauen lassen" if orte == ["gewerbe"] else "🔧 Jetzt bauen", bild)
		var werke: Array = prod.werke_fuer(pid)
		if licenses.has(pid):
			zeilen.append(["Die Alte Fabrik baut sie schon, du bekommst jeden Monat einen Anteil.", 11])
		if _aktiv(pid) and not sold.has(pid) and not werke.is_empty():
			zeilen.append(["Herstellen und verkaufen: %s." % prod.werk_text(pid), 11])
			if _fabrik_satz(pid) != "":   # auch die Alte Fabrik bekommt einen Knopf (Wunsch des Nutzers 26.12.2026)
				werke = werke + ["fabrik"]
			return _bau_orte_karte(zeilen, werke, "🏭 Jetzt herstellen lassen", bild)
		var eigen: Array = prod.EIGENE.filter(func(w): return prod.kann(w, pid) and NEW_BUILDINGS.has(w))
		if _nur_produktion(pid) and _aktiv(pid) and not sold.has(pid) and werke.is_empty() and not eigen.is_empty():
			var bauen := func() -> void:
				_katalog_zu()
				zum_bauen(String(eigen[0]))
			return _katalog_karte(zeilen, "fertig", "🏗️ Erst %s bauen" % prod.werk_name(eigen[0]), true, bauen, bild)
		return _katalog_karte(zeilen, "fertig", "✔ erfunden", false, Callable(), bild)
	if pid in _pending:
		return _katalog_karte(zeilen, "offen", "⏳ in Arbeit", false, Callable(), bild)
	if not _prod_ok(pid):
		return _katalog_karte(zeilen, "zu", "🔒 ab %d" % int(PRODUCT_YEAR[pid]), false, Callable(), bild)
	if ideen.gesperrt_erf(pid):   # gleiche Reihenfolge wie beim Nachdenken in der Bude
		return _katalog_karte(zeilen, "zu", "💭 Fällt Max noch ein", false, Callable(), bild)
	var mehr: String = klima.wirkung_text(pid, klima.ERFINDUNG)
	if mehr != "":
		zeilen.append([mehr, 11])
	var linie: String = klima.linie_text(pid)
	if linie != "":
		zeilen.append([linie, 11])
	zeilen.append(["Dauer etwa %s, Verkauf %d €" % [_tage_kurz(_inv_tage(pid)), int(PRODUCTS[pid][1])], 11])
	zeilen.append([_req_chips(pid), 11])
	var fehlt: Array = _missing(pid)
	if not fehlt.is_empty():
		zeilen.append(["Es fehlt noch: %s." % ", ".join(fehlt), 11])
	var s: Array = _erf_schritt(pid)
	if not s.is_empty():
		return _katalog_karte(zeilen, "offen", s[0], true, s[1], bild)
	var mk: float = _mat_preis(pid)
	if erftest.tage(pid) > 0:
		return _katalog_karte(zeilen, "offen", "⏳ Fragen wieder in %d Tagen" % erftest.tage(pid), true, func():
			_close_sel()
			_card_invent(pid), bild)
	var los := func() -> void:
		_close_sel()
		_card_invent(pid)
	return _katalog_karte(zeilen, "offen", "💡 Erfinden" + (" · Material %d €" % int(mk) if mk > 0.0 else ""), _money_ok(mk), los, bild)

# Was muss Max als Naechstes tun, um das zu erfinden? [Knopf-Text, Funktion fuer den Klick] oder [] = kann losgehen
func _erf_schritt(pid: String) -> Array:
	var warten: Array = []   # laeuft schon, braucht nur noch Zeit
	if lab_level < _lab_need(pid):
		if _lab_left <= 0.0 and _lab_need(pid) >= 3 and not _eigenlabor():   # ab Stufe 3 braucht es das neue Gebaeude
			var da: bool = _build_ok("forschungshalle")
			return ["🏠 Erst Forschungshalle bauen" if da else "🔒 Erst Forschungshalle (ab %d)" % int(BUILD_YEAR["forschungshalle"]), func():
				_show_toast("🏠 Für Labor %d brauchst du ein neues Gebäude: die Forschungshalle auf eigenem Grund (4x4)%s." % [_lab_need(pid), "" if _build_ok("forschungshalle") else ", zu bauen ab %d" % int(BUILD_YEAR["forschungshalle"])])
				if _build_ok("forschungshalle"):
					_labor_bauen()]
		if _lab_left <= 0.0 and lab_level == 1 and not _eigenlabor():   # Stufe 2 gibt es nur mit dem Zimmer von Frau Huber
			return ["🛏️ Erst Zimmer bei Frau Huber mieten", _zu_frau_huber]
		if _lab_left <= 0.0:
			return ["🔬 Erst Labor einrichten" if lab_level == 0 else "🔬 Erst Labor ausbauen", func():
				_set_cat("labor")
				_show_toast("🔬 Dafür brauchst du Labor Stufe %d." % _lab_need(pid))]
		warten = ["⏳ Labor wird ausgebaut", func(): _show_toast("Das Labor ist in %s fertig." % _tage_text(_lab_left))]
	var r: Array = REQ.get(pid, [[], []])
	for sid in r[0]:
		if sid in skills:
			continue
		var name_: String = SKILLS[sid][0]
		if _learning.has(sid):
			warten = ["⏳ Kurs läuft noch", func(): _show_toast("📚 %s lernst du gerade, noch %d Tage." % [name_, int(ceil(float(_learning.get(sid, 0.0))))])]
			continue
		return ["📚 Erst Skill lernen", func():
			_ansehen("uni")
			_show_toast("📚 Lerne zuerst %s: Geh in die Universität und belege den Kurs (%s €)." % [name_, projekte.punkte(float(SKILLS[sid][3]))])]
	for tid in r[1]:
		if tid == "windkanal" and not _halle_aktiv():
			var steht: bool = not _halle().is_empty()
			return ["🧑‍🔬 Erst Mitarbeiter finden" if steht else "🏗️ Erst Forschungshalle", func():
				if steht:   # direkt zur Halle, dort gibt es die Stellenanzeige
					_close_sel()
					_ansehen(_halle()["id"])
					return
				_katalog_auf("bauen", "Forschungshalle")   # gleich die Baukarte zeigen
				_show_toast("Für den Windkanal brauchst du die Forschungshalle und mindestens einen Mitarbeiter.")]
		if not (tid in tools):
			return ["🔧 Erst Werkzeug kaufen", _zum_werkzeug.bind(tid)]
	return warten

var _tool_wunsch: String = ""   # dieses Werkzeug steht im Shop in seinem Jahrzehnt ganz vorne

# Gesperrtes Bauwerk: der Knopf sagt, was zuerst kommt, und ein Klick fuehrt dorthin
# Wunsch des Nutzers: Fehlt Material, heisst der Knopf „Kaufen“, je fehlender Sorte einer; fehlt auch eine Erfindung, ein zweiter
func _material_karte(t: String, zeilen: Array, bild: Texture2D) -> PanelContainer:
	var fehlen: Array = mat.bau_liste(t).filter(func(s): return int(mat.bestand.get(s, 0)) < mat.bau_menge(t, s))
	var erste: String = fehlen[0]
	var karte: PanelContainer = _katalog_karte(zeilen, "offen", _mat_knopf_text(t, erste), true, _mat_kaufen.bind(t, erste), bild)
	var v: VBoxContainer = karte.get_child(0)
	v.get_child(v.get_child_count() - 1).set_meta("sorte", erste)
	for sorte in fehlen.slice(1):
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.text = _mat_knopf_text(t, sorte)
		b.pressed.connect(_mat_kaufen.bind(t, sorte))
		b.set_meta("sorte", sorte)
		v.add_child(b)
	if BAU_BRAUCHT.has(t) and PRODUCTS.has(BAU_BRAUCHT[t]) and not (BAU_BRAUCHT[t] in researched):
		var e := Button.new()
		e.focus_mode = Control.FOCUS_NONE
		e.text = "💡 Erst erfinden: %s" % PRODUCTS[BAU_BRAUCHT[t]][0]
		e.pressed.connect(func():
			_set_cat("erfinden")
			_shop_zeige.call_deferred(_decade(int(PRODUCT_YEAR[BAU_BRAUCHT[t]])), _katalog))
		v.add_child(e)
	if not _owned_of_type("handelsfirma").is_empty() and fehlen.any(func(s): return mat.bau_rest(t, s) > 0):
		var m := Button.new()
		m.focus_mode = Control.FOCUS_NONE
		m.text = "🚢 Alles bei Marco bestellen (%d Tage)" % int(mat.TAGE_IMPORT)
		m.pressed.connect(_mat_holen.bind(t, "handelsfirma"))
		v.add_child(m)
	for b in v.get_children():
		if b is Button and b.has_meta("sorte") and not _money_ok(_mat_fehlpreis(t, String(b.get_meta("sorte")))):
			GeldFehltScript.faerbe(b)
	return karte

func _mat_fehlpreis(t: String, sorte: String) -> float:
	if sorte == "":
		return 0.0
	return mat.bau_rest(t, sorte) * mat.preis(sorte)

func _mat_knopf_text(t: String, sorte: String) -> String:
	var fehlt: int = mat.bau_rest(t, sorte)
	if fehlt == 0:
		return "🚚 %s unterwegs, noch %s" % [mat.name_von(sorte), _tage_text(mat.ankunft(sorte))]
	return "🛒 Bestellen: %s (%s €)" % [mat.menge_text(sorte, fehlt), projekte.punkte(_mat_fehlpreis(t, sorte))]

func _mat_kaufen(t: String, sorte: String) -> void:
	var fehlt: int = mat.bau_rest(t, sorte)
	var k: float = _mat_fehlpreis(t, sorte)
	if fehlt <= 0:
		_show_toast(mat.bau_meldung(t, sorte))
		return
	if not _money_ok(k):
		_geld_fehlt(k)
		return
	if mat.vertrag.has(sorte):   # mit Liefervertrag muss Max nirgends hin
		_mat_vertrag_bestellen(t)
		return
	if mat.beim_werk(sorte):   # erst ins Werk, dort bestellen (Wunsch des Nutzers 30.12.2026)
		_mat_holen(t, String(MaterialScript.SORTEN[sorte]["quelle"]))
		return
	mat.bestelle(sorte, fehlt, t)
	_show_toast("🚚 %s bestellt (%s €). Lieferzeit: %s." % [mat.menge_text(sorte, fehlt), projekte.punkte(k), _tage_text(mat.ankunft(sorte))])
	_rebuild_hand(true)

var _mat_wunsch := ""   # fuer dieses Bauwerk holt Max gerade Material

# Mit Liefervertrag kommt das Baumaterial von selbst (Wunsch des Nutzers 1.1.2027). Bestellt wird, was fehlt, dazu ein
# Monatsbedarf der Fabriken, damit sie nichts davon wegarbeiten. false = kein Vertrag dafuer oder nichts zu bestellen
func _mat_vertrag_bestellen(t: String) -> bool:
	var teile: Array = []
	var summe := 0.0
	for s in mat.bau_liste(t):
		var fehlt: int = mat.bau_rest(t, s)
		if fehlt <= 0 or not mat.vertrag.has(s):
			continue
		var n: int = fehlt + mat.bedarf(s)
		var k: float = n * mat.preis(s)
		if not _money_ok(k):
			_geld_fehlt(k)
			return true
		mat.bestelle(s, n, t)
		summe += k
		teile.append(mat.menge_text(s, n))
	if teile.is_empty():
		return false
	_show_toast("🚚 Dein Liefervertrag bringt %s (%s €). Lieferzeit: %s." % [", ".join(teile), projekte.punkte(summe), _tage_text(mat.TAGE_WERK)])
	_rebuild_hand(true)
	return true

# Max geht ins Werk (oder zu Marco), dort steht seine Bestellung ganz oben
func _mat_holen(t: String, wohin: String) -> void:
	var o: Dictionary = _find(wohin)
	if o.is_empty():
		o = _owned_of_type(wohin)
	if o.is_empty():
		return
	_mat_wunsch = t
	_katalog_zu()
	_close_sel()
	var rk: String = _raum_key(o)
	_walk_max_to(String(o["id"]), func():
		_current = o
		_open_room_now(rk), ", ".join(mat.bau_liste(t).filter(func(s): return mat.bau_rest(t, s) > 0 and (rk == "handelsfirma" or MaterialScript.SORTEN[s]["quelle"] == rk)).map(func(s): return tr(mat.name_von(s)))))

# Bestellungen fuer den Neubau, die in diesem Raum gehen
func _mat_eintraege(rk: String) -> Array:
	var res: Array = []
	if _mat_wunsch == "" or not NEW_BUILDINGS.has(_mat_wunsch):
		return res
	var t: String = _mat_wunsch
	var imp: bool = rk == "handelsfirma"
	var sorten: Array = mat.bau_liste(t).filter(func(s): return mat.bau_rest(t, s) > 0 and (imp or (MaterialScript.SORTEN[s]["quelle"] == rk and mat.beim_werk(s))))
	if sorten.is_empty():
		return res
	var preis := 0.0
	for s in sorten:
		preis += _mat_fehlpreis(t, s)
	var was: String = ", ".join(sorten.map(func(s): return "%d %s" % [mat.bau_rest(t, s), tr(mat.name_von(s))]))
	var tage: int = int(mat.TAGE_IMPORT if imp else mat.TAGE_WERK)
	res.append({"mat": true, "label": "🛒 %s bestellen · %s € · in %d Tagen da" % [was, projekte.punkte(preis), tage],
		"fenster": func(raum):
			if not _money_ok(preis):
				raum._say(GeldFehltScript.satz(preis, float(dash.player_capital)))
				return
			for s in sorten:
				mat.bestelle(s, mat.bau_rest(t, s), t, imp)
			_mat_wunsch = ""
			raum.angebote = raum.angebote.filter(func(a): return not a.get("mat", false))
			raum._main_menu()
			_rebuild_hand(true)
			raum._say("Abgemacht: %s. In %d Tagen ist alles da, dann kannst du bauen: %s." % [was, tage, NEW_BUILDINGS[t][0]])})
	return res

func _sperre_knopf(t: String) -> String:
	if t == "technikwerk" and not prod.hat_lager():
		return "🏗️ Erst Lagerhalle bauen"
	if _braucht_hof(t):
		return "🚜 Erst Bauernhof bauen" if _hof_im_bau().is_empty() else "🚜 Bauernhof ist im Bau"
	if _braucht_feld(t) != "":
		return "%s Erst: %s" % [BUILD_EMOJI[VORHER[t]], tr(TYPE_NAMES[VORHER[t]])]
	if not BAU_BRAUCHT.has(t):   # Mini-Recycling-Station
		return "💭 Erst nachdenken" if t == "minirecycling" and not ideen.frei("minirecycling") else "❓ Warum nicht?"
	if not (BAU_BRAUCHT[t] in researched):
		return "💡 Erst erfinden"
	return "🏭 Erst produzieren" if _nur_produktion(BAU_BRAUCHT[t]) else "🤝 Erst Abnehmer finden"

func _sperre_hilfe(t: String) -> void:
	if _braucht_feld(t) != "":
		var da_feld: Dictionary = _bau_objekt(VORHER[t])
		if not da_feld.is_empty():
			_katalog_zu()
			_ansehen(da_feld["id"])
			_show_toast("Dein Feld ist noch im Bau. Sobald es fertig ist, geht es weiter.")
			return
		_katalog_auf("bau", tr(TYPE_NAMES[VORHER[t]]))
		_show_toast("Leg zuerst dieses Feld an, dann kannst du bauen.")
		return
	var mfehlt: String = mat.bau_fehlt(t)
	if mfehlt != "":   # Material fehlt: gleich zum Werk fuehren
		_mat_kaufen(t, mfehlt)
		return
	if t == "technikwerk" and not prod.hat_lager():
		_shop_zeige(_decade(int(BUILD_YEAR["lagerhalle"])), _katalog)
		_show_toast("Such hier die Lagerhalle und bau sie zuerst.")
		return
	if _braucht_hof(t):
		if not _hof_im_bau().is_empty():
			_katalog_zu()
			_ansehen(_hof_im_bau()["id"])
			_show_toast("🚜 Dein Bauernhof ist noch im Bau. Sobald er fertig ist, kannst du Felder anlegen.")
			return
		_katalog_auf("bau", "Bauernhof")
		_show_toast("🚜 Bau zuerst einen Bauernhof, dann kannst du Felder anlegen.")
		return
	if not BAU_BRAUCHT.has(t):   # Mini-Recycling-Station: zum Nachdenken in die Bude
		_show_toast(_bau_sperre(t))
		if t == "minirecycling" and not ideen.frei("minirecycling"):
			_katalog_zu()
			_ansehen("altstadt_l")
		return
	var pid: String = BAU_BRAUCHT[t]
	if pid in researched:   # gleich zum passenden Abnehmer
		_show_toast(_bau_sperre(t))
		_katalog_zu()
		if _nur_produktion(pid) and not prod.werke_fuer(pid).is_empty():
			_ansehen(prod.werk_ziel(prod.werke_fuer(pid)[0]))
		else:
			_ansehen(prod.werk_ziel(_wk_ort(pid)) if FABRIK_NO.has(pid) else "fabrik")
		return
	_set_cat("erfinden")
	_shop_zeige.call_deferred(_decade(int(PRODUCT_YEAR[pid])), _katalog)
	_show_toast("💡 Erfinde zuerst: %s." % PRODUCTS[pid][0])

# Einfamilienhaus in drei Bauarten (Wunsch des Nutzers 23.12.2026): gleicher Preis und gleiche Wirkung, nur das Aussehen
const HAUS_LOOKS := [["", "🏡 Landhaus"], ["fachwerk", "🪵 Fachwerk"], ["bungalow", "☀️ Bungalow"]]
var _haus_look: String = ""

func _haus_look_reihe(karte: PanelContainer) -> void:
	var v: VBoxContainer = karte.get_child(0)
	var reihe := HBoxContainer.new()
	reihe.alignment = BoxContainer.ALIGNMENT_CENTER
	reihe.add_theme_constant_override("separation", 4)
	for lk in HAUS_LOOKS:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.text = ("✔ " if _haus_look == String(lk[0]) else "") + String(lk[1])
		b.set_meta("name", String(lk[1]))
		b.toggle_mode = true
		b.button_pressed = _haus_look == String(lk[0])
		b.add_theme_font_size_override("font_size", 11)
		var look: String = lk[0]
		b.pressed.connect(func():
			_haus_look = look
			for k in reihe.get_children():
				k.button_pressed = k == b
				k.text = ("✔ " if k == b else "") + String(k.get_meta("name"))
			var tex: Texture2D = _karten_bild("res://assets/gebaeude_klein/einfamilienhaus%s.png" % ("" if look == "" else "_" + look))
			for c in v.get_children():
				if c is TextureRect and tex != null:
					c.texture = tex
					break)
		reihe.add_child(b)
	v.add_child(reihe)
	v.move_child(reihe, v.get_child_count() - 2)   # ueber dem Bauen-Knopf

func _bau_karte(t: String, nochmal: bool = false) -> PanelContainer:
	var karte: PanelContainer = _bau_karte_roh(t, nochmal)
	if t == "einfamilienhaus" and karte.get_child_count() > 0 and karte.get_child(0) is VBoxContainer and karte.get_child(0).get_child_count() > 2:
		var v: VBoxContainer = karte.get_child(0)
		if v.get_child(v.get_child_count() - 1) is Button and not String(v.get_child(v.get_child_count() - 1).text).left(1) in ["✔", "🔒"] and not "ansehen" in String(v.get_child(v.get_child_count() - 1).text):
			_haus_look_reihe(karte)
			if _haus_look != "":
				var tex: Texture2D = _karten_bild("res://assets/gebaeude_klein/einfamilienhaus_%s.png" % _haus_look)
				for c in v.get_children():
					if c is TextureRect and tex != null:
						c.texture = tex
						break
	return karte

func _bau_bild(t: String) -> Texture2D:
	var bild: Texture2D = _karten_bild("res://assets/gebaeude_klein/%s.png" % t)   # siehe tools/vorschau_bilder.py
	if bild == null:
		bild = _karten_bild("res://assets/gebaeude/%s_1.png" % t)
	if bild == null and TileWorldScript.BILD_ERSATZ.has(t):
		bild = _karten_bild("res://assets/gebaeude_klein/%s.png" % TileWorldScript.BILD_ERSATZ[t])
	return bild

func _bau_karte_roh(t: String, nochmal: bool = false) -> PanelContainer:
	var d: Array = NEW_BUILDINGS[t]
	var bild: Texture2D = _bau_bild(t)
	var zeilen: Array = [[String(d[0]), 15], [String(BauKatalogScript.NUTZEN[t]), 12]]
	if bild == null:
		zeilen.push_front([String(BUILD_EMOJI[t]), 32])
	var da: Dictionary = _bau_objekt(t)
	if nochmal:
		zeilen.push_front(["➕ Noch eines bauen", 13])
	elif not da.is_empty():
		var oid: String = da["id"]
		return _katalog_karte(zeilen, "fertig", ("✔ %s · ansehen" % ("steht" if _owned_anzahl(t) == 1 else "%d× gebaut" % _owned_anzahl(t))) if String(da["type"]) == t else "⏳ im Bau · ansehen", true, _ansehen.bind(oid), bild)
	zeilen.append(["%sGröße %dx%d, Bauzeit %s" % ["CO2 -%d t, " % int(d[2]) if float(d[2]) > 0.0 else "", _bau_g(t), _bau_g(t), _tage_text(_neubau_tage(t))], 11])
	var mehr: String = klima.wirkung_text(t, klima.BAUWERK)
	if mehr != "":
		zeilen.append([mehr, 11])
	if mat.bau_text(t) != "":
		zeilen.append(["Zum Bauen: %s" % mat.bau_text(t), 11])
	if MaterialScript.FABRIKEN.has(t):
		zeilen.append(["Braucht Material: %s" % MaterialScript.text_fuer(t), 11])
	if MaterialScript.HERSTELLT.has(t):
		zeilen.append(["Stellt her: %s" % MaterialScript.HERSTELLT[t], 11])
	var plus: Array = ["💶 jeden Monat +%d €" % int(float(INCOME.get(t, 0.0)) * (MaterialScript.BONUS if MaterialScript.FABRIKEN.has(t) else 1.0) / 12.0)]
	if float(INCOME.get(t, 0.0)) <= 0.0:
		plus = []
	if t in PRIVAT:
		plus = ["🏡 Danach kannst du die Bude kündigen oder kaufen"]
	elif WOHNPLAETZE.has(t):
		plus.push_front("Wohnungen für %d Menschen" % WOHNPLAETZE[t])
	elif t != "forschungshalle":
		var ap: int = _arbeitsplaetze({"id": "", "type": t})
		plus.push_front("1 Arbeitsplatz" if ap == 1 else "%d Arbeitsplätze" % ap)
	if WOHNPLAETZE.has(t):
		zeilen.append(["😊 Zufriedenheit +%d" % int(WOHN_FREUDE), 13])
	if BauKatalogScript.FREUDE.has(t):
		zeilen.append(["😊 Zufriedenheit +%d" % ceili(float(BauKatalogScript.FREUDE[t]) * FREUDE_ANTEIL), 13])
	zeilen.append([", ".join(plus), 11])
	zeilen.append(["🚪 Max kann hinein" if _betretbar(t) or t in PRIVAT else "⚙️ läuft von allein", 11])
	if not _build_ok(t):
		return _katalog_karte(zeilen, "zu", "🔒 ab %d" % int(BUILD_YEAR[t]), false, Callable(), bild)
	var sperre: String = _bau_sperre(t)
	if t in BAU_GLEIS:
		zeilen.append(["🚆 Geht nur direkt am Gleis (oder an eigenen Schienen)", 11])
		if sperre == "" and _plaetze_fuer(t).is_empty():
			var frei: Array = objs.filter(func(o): return o["type"] == "leer" and o["forsale"] and o["owner"] != "player" and _am_gleis(o["kachel"], int(o["groesse"])))
			zeilen.append(["Baukosten: %s €%s" % [projekte.punkte(_bau_preis(t)), auftraege.holz_zeile(t)], 13])
			if not frei.is_empty():
				return _katalog_karte(zeilen, "zu", "🚆 Grund am Gleis ansehen", true, _ansehen.bind(String(frei[0]["id"])), bild)
	# Der Preis auf der Karte ist nur das Gebaeude; den Grund kauft Max immer vorher und extra
	if sperre != "":
		zeilen.append(["🔒 " + sperre, 11])
		zeilen.append(["Baukosten: %s €%s" % [projekte.punkte(_bau_preis(t)), auftraege.holz_zeile(t)], 13])
		if mat.bau_fehlt(t) != "" and _braucht_feld(t) == "":   # Material fehlt: je Sorte ein Kaufen-Knopf, dazu „Erst erfinden“, wenn das auch fehlt
			return _material_karte(t, zeilen, bild)
		return _katalog_karte(zeilen, "offen", _sperre_knopf(t), true, _sperre_hilfe.bind(t), bild)
	if _am_altbau(t):
		zeilen.append(["✔ Kein Neubau: Handwerker dämmen ein altes Haus in der Innenstadt.", 11])
		return _katalog_karte(zeilen, "offen", "🏠 Altes Haus wählen · %d €" % int(_bau_preis(t)), _money_ok(_bau_preis(t)), _mit_info(t, _altbau_fragen), bild)
	var plaetze: Array = _plaetze_fuer(t)
	var markiert: bool = _bau_wunsch != "" and not _find(_bau_wunsch).is_empty()
	if plaetze.is_empty() and (BAU_PLOT.has(t) or _zusammen_platz(_bau_g(t), t).is_empty()):
		var g: int = _bau_g(t)
		var frei: Array = [] if BAU_PLOT.has(t) else objs.filter(func(o): return _eigen_leer(o) and not _nur_fuer(o, t))
		if BAU_PLOT.has(t):
			zeilen.append(["Du hast noch keinen Bauplatz %s." % _platz_wo(t), 11])
		elif frei.is_empty():
			zeilen.append(["Du hast noch kein freies Grundstück %dx%d." % [g, g], 11])
			for o in objs:   # Max hat einen, aber der ist fuer etwas anderes
				if o["owner"] == "player" and o["type"] == "leer" and o["id"] != _bau_wunsch and _nur_fuer(o, t) and _nur_wofuer(o) != "" and mini(int(o["groesse"]), _tiefe(o)) >= g:
					zeilen.append(["⚠️ " + _nur_info(o), 12])
					break
		else:   # Max hat Grund, aber zu wenig: genau sagen, was er hat und was er braucht
			var namen: Array = frei.slice(0, 3).map(func(o): return "%s %dx%d" % [o["name"], int(o["groesse"]), _tiefe(o)])
			zeilen.append(["⚠️ Dein Grund ist zu klein: %s%s." % [", ".join(namen), " …" if frei.size() > 3 else ""], 12])
			zeilen.append(["Du brauchst %dx%d." % [g, g], 12])
		zeilen.append(["Baukosten: %s €%s" % [projekte.punkte(_bau_preis(t)), auftraege.holz_zeile(t)], 13])
		var dazu: Dictionary = {} if frei.is_empty() else _vergroessern(t)
		if not dazu.is_empty():
			return _katalog_karte(zeilen, "offen", "➕ Land dazukaufen · %d €" % int(dazu["kosten"]), _money_ok(float(dazu["kosten"])), _mit_info(t, _land_dazu.bind(t)), bild)
		return _katalog_karte(zeilen, "offen", "📍 Erst Bauplatz kaufen" if BAU_PLOT.has(t) else ("📍 Erst Grundstück kaufen" if frei.is_empty() else "📍 Größeren Grund kaufen"), true, _mit_info(t, _grundstueck_fuer_bau.bind(t)), bild)
	if markiert and not plaetze.is_empty() and not plaetze.any(func(o): return o["id"] == _bau_wunsch):   # markierter Grund zu klein: dort vergroessern statt woanders bauen
		var mehr_land: Dictionary = _vergroessern(t)
		if String(mehr_land.get("id", "")) == _bau_wunsch:
			zeilen.append(["„%s“ ist dafür zu klein. Du brauchst %dx%d." % [_find(_bau_wunsch)["name"], _bau_g(t), _bau_g(t)], 12])
			return _katalog_karte(zeilen, "offen", "➕ Land dazukaufen · %d €" % int(mehr_land["kosten"]), _money_ok(float(mehr_land["kosten"])), _land_dazu.bind(t), bild)
	var waehlen := false   # erst fragen, auf welchem Grundstueck
	if plaetze.is_empty():
		zeilen.append(["✔ Deine Grundstücke nebeneinander werden dafür zusammengelegt.", 11])
	elif markiert and plaetze.any(func(o): return o["id"] == _bau_wunsch):
		zeilen.append(["✔ Auf dem markierten Grundstück „%s“." % _find(_bau_wunsch)["name"], 11])
	elif plaetze.size() == 1 and not markiert:
		waehlen = not BAU_PLOT.has(t)   # auch dann erst der Platz, vielleicht will Max neues Bauland
		zeilen.append(["✔ Dein Grundstück „%s“ passt." % plaetze[0]["name"], 11])
	else:
		waehlen = true
		zeilen.append([(("Auf dem markierten Grundstück darf das nicht stehen. " if _nur_fuer(_find(_bau_wunsch), t) else "Das markierte Grundstück ist zu klein. ") if markiert else "") + "✔ %d %s. Den Platz wählst du gleich aus." % [plaetze.size(), "anderes passt" if plaetze.size() == 1 else "deiner Grundstücke passen"], 11])
	if markiert and _nur_fuer(_find(_bau_wunsch), t):
		waehlen = not BAU_PLOT.has(t)
	var los := func() -> void:
		_close_sel()
		if waehlen:
			_platz_waehlen(t)
		else:
			_bau_fragen(t)
	if _bau_voll():
		return _katalog_karte(zeilen, "offen", _bau_voll_knopf(), true, _mit_info(t, func(): _bau_voll_fragen(los)), bild)
	return _katalog_karte(zeilen, "offen", "Bauen · %d €" % int(_bau_preis(t)), _money_ok(_bau_preis(t)), _mit_info(t, los), bild)

# Altbau-Daemmung ist kein Neubau (Wunsch des Nutzers 1.1.2027): Handwerker daemmen ein altes Altstadt-Haus,
# das Haus bleibt stehen und sieht aus wie vorher. Staedte ohne Altstadt-Haeuser bauen wie bisher.
const AM_ALTBAU := "daemmung"

func _altbauten() -> Array:
	return objs.filter(func(o): return String(o["id"]).begins_with("altbau_") and o["type"] == "denkmal")

func _am_altbau(t: String) -> bool:
	return t == AM_ALTBAU and not _altbauten().is_empty()

func _ist_gedaemmt(o: Dictionary) -> bool:
	return String(o["id"]).begins_with("altbau_") and (o["type"] == AM_ALTBAU or String(o.get("bau_t", "")) == AM_ALTBAU)

# Knopf im Fenster eines alten Hauses: dort sucht man die Daemmung zuerst (Frage des Nutzers 1.1.2027)
func _altbau_knopf(o: Dictionary) -> void:
	var nr: int = _altbauten().find(o)
	if nr < 0:
		return
	if _year() < int(BUILD_YEAR[AM_ALTBAU]):
		_add_hinweis(tr("🧱 Dieses Haus kannst du ab %d dämmen lassen.") % int(BUILD_YEAR[AM_ALTBAU]))
		return
	_add_action("🧱 Haus dämmen", _bau_preis(AM_ALTBAU), func(): _altbau_fragen(nr))
	_add_hinweis("Ein gedämmtes Haus braucht nur noch halb so viel Wärme. Das spart CO2.")

func _altbau_fragen(nr: int = 0) -> void:
	var t: String = AM_ALTBAU
	var haeuser: Array = _altbauten()
	if not _build_ok(t) or _bau_sperre(t) != "" or haeuser.is_empty():
		_card_build(t)
		return
	if _bau_voll():
		_bau_voll_fragen(_altbau_fragen.bind(nr))
		return
	if not _money_ok(_bau_preis(t)):
		_geld_fehlt(_bau_preis(t))
		return
	var o: Dictionary = haeuser[posmod(nr, haeuser.size())]
	_close()
	_close_sel()
	var knoepfe: Array = []
	if haeuser.size() > 1:
		knoepfe.append(["🏠 Anderes Haus zeigen", func(): _altbau_fragen(nr + 1)])
	_confirm_buy("Handwerker dämmen „%s“. Danach braucht das Haus nur noch halb so viel Wärme.\nDauer: %s." % [o["name"], _tage_text(_neubau_tage(t))], "%d €" % int(_bau_preis(t)), func():
		_current = o
		_do_new(t)
		_rebuild_hand(), "🧱 Haus dämmen?", "Ja, dämmen", false, _katalog_auf.bind("bauen"), knoepfe, String(o["id"]))

# Eigene freie Grundstuecke, auf die das Gebaeude passt; das kleinste zuerst
func _plaetze_fuer(t: String) -> Array:
	var l: Array = objs.filter(func(o): return o["owner"] == "player" and o["type"] == "leer" and (_platz_passt(t, o) if BAU_PLOT.has(t) else (not _ist_wehr(String(o["id"])) and (mini(int(o["groesse"]), _tiefe(o)) >= _bau_g(t) or _berg_passt(t, o)))))
	if t in BAU_GLEIS:
		l = l.filter(func(o): return _am_gleis(o["kachel"], int(o["groesse"])))
	l = l.filter(func(o): return not _nur_fuer(o, t))
	l.sort_custom(func(a, b): return int(a["groesse"]) * _tiefe(a) + 1000 * int(_spart_auf(a, t)) < int(b["groesse"]) * _tiefe(b) + 1000 * int(_spart_auf(b, t)))
	return l

# Erst das Gebaeude, dann der Platz: Liste der passenden Grundstuecke, ein Klick zeigt die Stelle auf der Karte
func _platz_waehlen(t: String) -> void:
	_close()
	if _am_altbau(t):
		_altbau_fragen()
		return
	if not BAU_PLOT.has(t) and not _blaetter_liste(t).is_empty():   # gleich blaettern: eigene Plaetze, dann Bauland zum Kaufen (Wunsch des Nutzers 29.12.2026)
		_bau_wunsch = ""
		_blaettern_start(t)
		return
	if _confirm_layer != null:
		_confirm_layer.queue_free()
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var layer := Control.new()
	layer.z_index = 100
	layer.size = vp
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(dim)
	var pan := PanelContainer.new()
	pan.add_theme_stylebox_override("panel", projekte._kasten(Color(0.13, 0.17, 0.15, 0.98), 14, Color(0.55, 0.78, 0.45), 4))
	layer.add_child(pan)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	pan.add_child(v)
	v.add_child(projekte._text("📍 Wohin soll es: %s?" % NEW_BUILDINGS[t][0], 20))
	v.add_child(projekte._text("Braucht %dx%d Felder. Klick auf einen Platz, dann siehst du ihn auf der Karte." % [_bau_g(t), _bau_g(t)], 14))
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var plaetze: Array = _plaetze_fuer(t)
	var breit: float = minf(vp.x - 40.0, 560.0)
	sc.custom_minimum_size = Vector2(breit, minf(plaetze.size() * 52.0, vp.y * 0.45))
	v.add_child(sc)
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 8)
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(liste)
	var zu := func():
		layer.queue_free()
		if _confirm_layer == layer:
			_confirm_layer = null
	for o in plaetze:
		var oid: String = o["id"]
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 44)
		b.text = "🌾 %s · %dx%d · %s" % [o["name"], int(o["groesse"]), _tiefe(o), "passt genau" if int(o["groesse"]) == _bau_g(t) and _tiefe(o) == _bau_g(t) else "größer als nötig, der Rest bleibt frei"]
		b.pressed.connect(func():
			zu.call()
			_grund_fuer[oid] = t
			_ansehen(oid))
		liste.add_child(b)
	var ab := Button.new()
	ab.text = "Abbrechen"
	ab.focus_mode = Control.FOCUS_NONE
	ab.custom_minimum_size = Vector2(0, 40)
	ab.pressed.connect(zu)
	v.add_child(ab)
	_area.add_child(layer)
	_confirm_layer = layer
	pan.reset_size()
	pan.position = ((vp - pan.size) / 2.0 - Vector2(0, 30)).max(Vector2(10, 10))

func _shop_zeige(dek: int, panel = null) -> void:   # ohne Typ: das Fenster kann schon wieder zu sein
	var fenster = panel if panel != null else _shop_panel
	await get_tree().process_frame   # erst nach dem Aufbau stimmen die Positionen
	if not is_instance_valid(fenster):
		return
	var sc: ScrollContainer = fenster.find_child("ShopScroll", true, false)
	if sc != null and sc.has_meta("laeuft"):   # wird noch gefuellt: danach hinspringen
		sc.set_meta("ziel", dek)
		return
	var kopf: Control = fenster.find_child("Dek%d" % dek, true, false)
	if sc != null and kopf != null:
		sc.scroll_vertical = _hoehe_im_rollbereich(sc, kopf)

func _card_artikel(aid: String) -> void:
	var d: Array = laden_art.ARTIKEL[aid]
	if aid in laden_art.gekauft or int(d[3]) > _year():
		return
	if _erst_in_laden(aid, float(d[2])):
		return
	if not _money_ok(float(d[2])):
		_geld_fehlt(float(d[2]))
		return
	laden_art.gekauft.append(aid)
	if dash != null:
		dash.player_capital -= float(d[2])
		_cut_co2(float(d[4].get("co2", 0.0)))
	_show_toast("%s %s gekauft: %s." % [d[1], d[0], laden_art.wirkung_text(aid)])
	_shop_spruch("%s %s für %d €, gute Wahl! %s Das bringt Ihnen: %s." % [d[1], d[0], int(d[2]), d[5], laden_art.wirkung_text(aid)])
	_rebuild_hand()
	_fill_shop()

const LAB_EQUIP := [
	"",
	"Ein kleiner Klapptisch unter dem Dachfenster, ein Regal und genug Steckdosen in Max' Dachwohnung. Die richtige Werkbank kaufst du im Laden.",
	"Mehr Platz, ein stabiler Arbeitstisch und eine stärkere Stromleitung.",
	"Messtechnik, ein Abzug und ein eigener Starkstromanschluss.",
	"Reinluft, Spezialmessgeräte und Datenleitungen.",
	"Platz für Großgeräte und Spezialräume, das beste Labor der Stadt.",
]

# Erklaerung zur naechsten Labor-Stufe: wofuer, was reinkommt, welches Werkzeug/Skill noetig ist
func _lab_explain_text() -> String:
	var lv: int = lab_level + 1
	var lines: Array = []
	lines.append("Wofür? Ohne passende Labor-Stufe kann Max keine Erfindung der entsprechenden Zeit entwickeln. Stufe %d erlaubt Erfindungen ab etwa dem Jahr %d." % [lv, [0, 1980, 1990, 2000, 2010, 2020][lv]])
	lines.append("Was kommt rein: " + (String(LAB_EQUIP[lv]).replace(" Die richtige Werkbank kaufst du im Laden.", "") if "werkbank" in tools else String(LAB_EQUIP[lv])))
	var names: Array = []
	var tl: Array = []
	var sl: Array = []
	var all: Array = []
	for pid in SMALL_ORDER + PRODUCT_ORDER:
		if pid != "stahl" and not (pid in researched) and _lab_need(pid) == lv:
			all.append(pid)
	all.sort_custom(func(x, y): return int(PRODUCT_YEAR[x]) < int(PRODUCT_YEAR[y]))
	for pid in all:
		if names.size() < 6:
			names.append("%s (%d)" % [PRODUCTS[pid][0], int(PRODUCT_YEAR[pid])])
		var r: Array = REQ.get(pid, [[], []])
		for t in r[1]:
			if not (t in tools) and not (t in tl):
				tl.append(t)
		for sk in r[0]:
			if not (sk in skills) and not (sk in sl):
				sl.append(sk)
	if not names.is_empty():
		lines.append("Das kannst du dann erfinden: " + ", ".join(names) + (" ..." if all.size() > names.size() else ""))
	if not tl.is_empty():
		var tt: Array = []
		for t in tl:
			tt.append("%s (%d €, ab %d)" % [TOOLS[t][0], int(TOOLS[t][2]), int(TOOLS[t][3])])
		lines.append("Werkzeug, das du dafür kaufen musst (Shop): " + ", ".join(tt))
	else:
		lines.append("Werkzeug: das nötige hast du schon.")
	if not sl.is_empty():
		var st: Array = []
		for sk in sl:
			st.append(String(SKILLS[sk][0]))
		lines.append("Skills dafür: " + ", ".join(st) + (" (Uni oder Praktikum)." if _year() < 1990 else " (Uni)."))
	return "\n\n".join(lines)

# Labor 2 gibt es nur bei Frau Huber selbst: Max geht in den Wohnblock und verhandelt dort (Wunsch des Nutzers 30.12.2026)
func _zu_frau_huber() -> void:
	_close_sel()
	_walk_max_to("altstadt_r", func(): _open_room_now("altstadt_r"))

# Vermietet Frau Huber noch? Nur, solange Max das Labor 1 und kein eigenes Labor-Gebaeude hat
func _huber_frei() -> bool:
	return lab_level == 1 and _lab_left <= 0.0 and not lab_untermiete and not _eigenlabor()

# Was Max sagen kann: ein einziger Versuch, die Miete wird nie hoeher
const HUBER_SAETZE := {
	"luft": ["🤝 „Ich lüfte kurz und kräftig, das spart Ihnen Heizkosten.“", 1300.0, "Endlich einer, der das versteht! Gekippte Fenster kühlen die Wände aus. Für dich: %d Euro im Monat."],
	"glas": ["🤝 „Ich bringe Ihr Altglas und Altpapier zum Container.“", 1400.0, "Das ist lieb, die Flaschen sind mir schon zu schwer. Sagen wir %d Euro im Monat."],
	"teuer": ["🤝 „Das ist mir zu teuer!“", 1500.0, "Das sagt jeder, Bub. Es bleibt bei %d Euro im Monat."],
}

func _huber_liste() -> Array:
	if not _huber_frei():
		return []
	var l: Array = []
	if not _ki_gesagt.has("huber_wort"):
		for code in HUBER_SAETZE:
			l.append([code, HUBER_SAETZE[code][0], true])
		l.shuffle()
	l.append(["nehmen", "✅ Abgemacht, ich nehme es · %d € einmalig" % int(LAB_COSTS[1]), _money_ok(LAB_COSTS[1])])
	return l

func _huber_tat(code: String) -> String:
	if not _huber_frei():
		return "Das Zimmer gehört schon dir."
	if HUBER_SAETZE.has(code):
		_ki_gesagt["huber_wort"] = true
		huber_miete = minf(huber_miete, float(HUBER_SAETZE[code][1]))
		return HUBER_SAETZE[code][2] % int(huber_miete)
	_card_lab()
	if not lab_untermiete:
		return "Dafür fehlt dir noch Geld."
	_besuche.erase("altstadt_r")   # beim naechsten Mal begruesst sie ihn in seinem Labor
	if _im_raum("altstadt_r"):
		_raum_offen.angebote = _raum_offen.angebote.filter(func(a): return not a.get("huber", false))
	return "Abgemacht, Max! Die Handwerker richten alles ein, das dauert %s. Danach ist das Zimmer dein Labor." % _tage_text(_lab_left)

# Bis zum 30.12.2026 kam Labor 2 per Knopf, ohne dass Max bei Frau Huber war. Solange noch nichts damit fertig erfunden ist,
# geht es einmal auf Labor 1 zurueck, das Geld fuer das Einrichten kommt wieder.
func _huber_zurueck() -> void:
	if not lab_untermiete or _ki_gesagt.has("huber_v1") or _year() > 1991 or lab_level > 2 or researched.any(func(p): return _lab_need(p) >= 2):
		return
	lab_untermiete = false
	lab_level = 1
	_lab_left = 0.0
	_besuche.erase("altstadt_r")
	if dash != null:
		dash.player_capital += LAB_COSTS[1]
	_ki_sagt_huber.call_deferred()

func _ki_sagt_huber() -> void:
	_ki.wichtig("Labor 2 bekommst du jetzt direkt bei Frau Huber: Geh zu ihr in die Altstadt Ost und verhandle über das Zimmer. Deine %d € sind wieder da." % int(LAB_COSTS[1]), "🛏️ Zu Frau Huber", _zu_frau_huber)
	_ki.nur_solange(func(): return not lab_untermiete and _lab_left <= 0.0)
	_ki_oeffnen = true

func _lab_ask() -> void:
	if lab_level >= 5 or _lab_left > 0.0:
		return
	if lab_level == 1:
		_zu_frau_huber()
		return
	var lv: int = lab_level + 1
	_confirm_buy(_lab_explain_text() + "\n\nDas Einrichten dauert %s." % _tage_text(_lab_tage(lab_level)), "%d EUR" % int(LAB_COSTS[lab_level]), _card_lab, "%s: Stufe %d" % ["Labor einrichten" if lab_level == 0 else "Labor ausbauen", lv], "Ja, einrichten" if lab_level == 0 else "Ja, ausbauen")

var _lab_left := 0.0   # Tage, bis die naechste Laborstufe fertig ist

func _lab_tage(stufe: int) -> float:
	if stufe == 0:   # erstes Labor in der Dachwohnung (Wunsch des Nutzers 23.12.2026)
		return 2.0
	return maxf(3.0 / ARBEIT_TEMPO, _bau_tage(LAB_COSTS[stufe]) * 0.5) * laden_art.zeitfaktor()

func _card_lab() -> void:
	if lab_level >= 5 or _lab_left > 0.0 or (lab_level >= 2 and not _eigenlabor()):
		return
	var c: float = LAB_COSTS[lab_level]
	if dash != null and dash.player_capital < c:
		_geld_fehlt(c)
		return
	if dash != null:
		dash.player_capital -= c
		dash.update_dashboard_ui()
	_lab_left = _lab_tage(lab_level)
	if lab_level == 1:
		lab_untermiete = true
		_ki_gesagt["huber_v1"] = true
	_show_toast("Die Handwerker richten ein: %s. Das dauert %s." % [LAB_NAMES[lab_level + 1], _tage_text(_lab_left)])
	_rebuild_hand()

# Wofuer braucht Max dieses Werkzeug? Die naechsten Erfindungen, die es brauchen
func _tool_wofuer(tid: String) -> String:
	var l: Array = []
	for pid in REQ:
		if tid in REQ[pid][1] and PRODUCTS.has(pid) and not (pid in researched) and _aktiv(pid):
			l.append(pid)
	if l.is_empty():
		return "Damit arbeitet Ihr Labor besser."
	l.sort_custom(func(a, b): return int(PRODUCT_YEAR.get(a, 9999)) < int(PRODUCT_YEAR.get(b, 9999)))
	var jetzt: Array = l.filter(func(p): return _prod_ok(p))
	var namen: Array = (jetzt if not jetzt.is_empty() else l).slice(0, 3).map(func(p): return String(PRODUCTS[p][0]))
	var liste: String = namen[0] if namen.size() == 1 else ", ".join(namen.slice(0, namen.size() - 1)) + " und " + String(namen.back())
	if jetzt.is_empty():
		return "Das brauchen Sie später zum Erfinden, ab %d zum Beispiel für %s." % [int(PRODUCT_YEAR[l[0]]), liste]
	return "Damit können Sie erfinden: %s." % liste

func _card_tool(tid: String) -> void:
	var td: Array = TOOLS[tid]
	if tid in tools:
		return
	if tid == "windkanal" and _halle().is_empty():
		_show_toast("Der Windkanal braucht ein eigenes Gebäude: Bau zuerst die Forschungshalle (Bauen-Reiter).")
		return
	if _erst_in_laden(tid, float(td[2])):
		return
	if dash != null and dash.player_capital < float(td[2]):
		_geld_fehlt(float(td[2]))
		return
	if dash != null:
		dash.player_capital -= float(td[2])
		dash.update_dashboard_ui()
	tools.append(tid)
	_show_toast("%s gekauft. Es steht in deinem Labor." % td[0])
	# Verkaeufer sagt Produkt, Preis und wofuer Max es braucht (Wunsch des Nutzers 22.12.2026)
	_shop_spruch("%s %s für %d €, gute Wahl! %s Es steht jetzt in Ihrem Labor." % [td[1], td[0], int(td[2]), _tool_wofuer(tid)])
	_rebuild_hand()
	if tid in ["loetkolben", "werkbank"] and _fuehrung_werkzeug() == "" and researched.size() <= 1 and _shop_panel != null and _year() < 1990:
		_shop_panel.queue_free()   # die Fuehrung geht weiter: raus aus dem Laden, zurueck in die Bude
		_shop_panel = null
		if _im_raum("werkzeugladen"):
			_raum_offen._leave.call_deferred()
	else:
		_fill_shop()

func _learn_skill(sid: String, years: int, cost: float, hpd: float = 4.0) -> void:
	if sid in skills or _learning.has(sid):
		return
	if hpd > _free_hours():
		_show_popup("Dafür fehlt dir die Zeit: Du hast nur %d freie Stunden pro Tag." % int(_free_hours()))
		return
	if not _pay(cost):
		return
	_learning[sid] = float(years) * DAYS_PER_YEAR * ZEIT_FAKTOR / ARBEIT_TEMPO
	_learn_hpd[sid] = hpd
	if dash != null:
		dash.update_dashboard_ui()
	_show_popup("Du lernst %s: %d h pro Tag, %d Jahr(e). Siehe Tagesplan rechts." % [SKILLS[sid][0], int(hpd), years])

func _card_invent(pid: String) -> void:
	var miss: Array = _missing(pid)
	if not miss.is_empty():
		_show_toast("Dir fehlt noch: " + ", ".join(miss))
		return
	if not _prod_ok(pid):
		return
	var d: Array = PRODUCTS[pid]
	if pid in researched or pid in _pending:
		return
	if erftest.tage(pid) > 0:   # warten oder fuer AI-Coins gleich noch einmal
		var hier: bool = _labor_hier
		erftest.oeffne(pid, func():
			_labor_hier = hier
			_card_invent(pid)
			_labor_hier = false
			_erf_test_zu(pid))
		return
	var grund: String = _zeit_grund()
	if grund != "":
		_show_toast(grund)
		return
	if _hungrig():
		_show_toast("🍽️ " + _hunger_satz())
		_zum_greissler()
		return
	# Aus dem Menue: Max geht erst in sein Labor, dort steht die Erfindung ganz oben (Wunsch des Nutzers)
	var ort: Dictionary = _find(_erfind_ort())
	if not ort.is_empty() and not _ohne_umweg() and not _labor_hier and not _im_raum(_raum_key(ort)):
		if not _money_ok(_mat_preis(pid)):
			_geld_fehlt(_mat_preis(pid))
			return
		_erf_wunsch = pid
		_close_sel()
		_show_toast(("🔬 Max ruft in seinem Labor an (%s). Dort steht „%s“ ganz oben." if _nur_anruf() else "🔬 Max geht in sein Labor (%s). Dort steht „%s“ ganz oben.") % [String(ort["name"]), PRODUCTS[pid][0]])
		_current = ort
		_enter()
		return
	if not erftest.frei(pid):
		if not _money_ok(_mat_preis(pid)):
			_geld_fehlt(_mat_preis(pid))
			return
		erftest.oeffne(pid, func():
			_labor_hier = true
			_card_invent(pid)
			_labor_hier = false
			_erf_test_zu(pid))
		return
	if not _mat_zahlen(pid):
		return
	_erf_wunsch = ""
	_pending.append(pid)
	_inv_left[pid] = float(_inv_hours(pid))
	var tmsg: String = "Max erfindet: %s dauert etwa %s. Danach baut er jedes Jahr %d Stück." % [d[0], _tage_kurz(_inv_tage(pid)), int(_eigenbau(pid))]
	if _nur_produktion(pid):
		tmsg = tmsg.get_slice(" Danach baut er", 0) + " Danach: Material, Produktion, Verkauf."
	var qm2: String = _check_quests()
	if qm2 != "":
		tmsg += "\n" + qm2
	_show_toast(tmsg)
	_rebuild_hand(true)

func _card_research(pid: String) -> void:
	if not _prod_ok(pid) or pid in _pending or pid in researched:
		return
	var miss: Array = _missing(pid)
	if not miss.is_empty():
		_show_toast("Dir fehlt noch: " + ", ".join(miss))
		return
	var grund2: String = _zeit_grund()
	if grund2 != "":
		_show_toast(grund2)
		return
	_current = _find("uni")
	_do_research(pid)
	_rebuild_hand()

func _card_buy(oid: String) -> void:
	_current = _find(oid)
	_kauf_im_buero(oid)

func _raum_wechseln(raum, ziel_raum: String) -> void:
	raum._leave()
	_open_room_now.call_deferred(ziel_raum)

# Im Labor: alle Erfindungen, die gerade zur Auswahl stehen; zuerst die, die gleich gehen
# ---- Erst ins Gebaeude, dann handeln (Wunsch des Nutzers 22.12.2026) ----
var _erf_wunsch: String = ""   # diese Erfindung steht im Labor ganz oben

func _im_raum(rk: String) -> bool:
	return rk != "" and _raum_offen != null and is_instance_valid(_raum_offen) and String(_raum_offen._bid) == rk

# Wo Max gerade erfindet: Labor bei Frau Huber, Forschungshalle, sonst seine Bude ("" = nirgends)
func _erfind_ort() -> String:
	var f: String = _forsch_id()
	if f != "":
		return f
	return MAX_HOME if _heim_id() == MAX_HOME else ""

# Die Simulation kauft und erfindet ohne Laufwege
func _ohne_umweg() -> bool:
	return TileWorldScript.SIM or get_children().any(func(k): return k.get("im_spiel") == true)

# Eintrag ganz oben im Raum: deswegen ist Max hier
func _wunsch_eintraege(rk: String) -> Array:
	var res: Array = []
	var ort: Dictionary = _find(_erfind_ort())
	if PRODUCTS.has(_erf_wunsch) and not ort.is_empty() and _raum_key(ort) == rk and not (_erf_wunsch in researched) and not (_erf_wunsch in _pending):
		var w: String = _erf_wunsch
		var mk: float = _mat_preis(w)
		res.append({"wunsch": true, "label": "💡 %s erfinden · %s%s" % [PRODUCTS[w][0], _tage_kurz(_inv_tage(w)), " · Material %d €" % int(mk) if mk > 0.0 else ""],
			"fenster": func(raum):
				var t: String = _labor_start(w)
				raum.angebote = raum.angebote.filter(func(a): return not a.get("wunsch", false))
				raum._main_menu()
				raum._say(t)})
	return res

# Reihenfolge der Erfindungen ueberall gleich (Erfinden-Fenster, Bude, Labor): erst so, wie Max die Ideen
# einfallen, dann nach Jahr, frueheste zuerst (Wunsch des Nutzers 22.12.2026)
func _erf_reihenfolge(ids: Array) -> void:
	var reihe: Array = ideen.reihe()
	ids.sort_custom(func(a, b): return [reihe.find(a) if reihe.has(a) else 999, int(PRODUCT_YEAR.get(a, 1980)), String(a)] < [reihe.find(b) if reihe.has(b) else 999, int(PRODUCT_YEAR.get(b, 1980)), String(b)])

# Alles, was Max jetzt erfinden kann oder bald koennte: eine Liste fuer Bude und Labor, kleine und grosse Erfindungen
func _erf_offen() -> Array:
	var ids: Array = PRODUCTS.keys().filter(func(p): return p != "stahl" and _prod_ok(p) and _prod_visible(p) and not (p in researched) and not (p in _pending))
	_erf_reihenfolge(ids)
	return ids

func _labor_ideen() -> Array:
	var geht: Array = []
	var fehlt: Array = []
	for pid in _erf_offen():
		var miss: Array = _missing(pid)
		var mk: float = _mat_preis(pid)
		if erftest.tage(pid) > 0:
			fehlt.push_front([pid, "⏳ %s · Fragen wieder in %d Tagen" % [PRODUCTS[pid][0], erftest.tage(pid)], true])
		elif miss.is_empty():
			geht.append([pid, "💡 %s · %s%s" % [PRODUCTS[pid][0], _tage_kurz(_inv_tage(pid)), " · Material %d EUR" % int(mk) if mk > 0.0 else ""], _money_ok(mk)])
		else:
			fehlt.append([pid, "🔒 %s · fehlt: %s" % [PRODUCTS[pid][0], ", ".join(miss)], true])
	var gemerkt: Array = ideen.eingefallen()   # was Max eingefallen ist, steht immer dabei
	var l: Array = geht + fehlt.slice(0, 4) + fehlt.slice(4).filter(func(e): return e[0] in gemerkt)
	if "minirecycling" in ideen.offene():
		l.append(["info", "♻️ Mini-Recycling-Station: nicht erfinden, bauen („Bauen & Kaufen“, %d € einmalig)" % int(_bau_preis("minirecycling")), false])
	if l.is_empty():
		l.append(["info", "Gerade gibt es nichts Neues zu erfinden.", false])
	return l

var _labor_hier := false
var _raum_weiter: Array = []   # [Knopf-Text, Funktion]: was als Naechstes zu tun ist, einmal im Raum gezeigt

func _nimm_weiter() -> Array:
	var w: Array = _raum_weiter
	_raum_weiter = []
	return w

# Das Fragen-Fenster ist zu: Steht Max noch im Raum, sagt er, wie es weitergeht
func _erf_test_zu(pid: String = "") -> void:
	if not is_instance_valid(_raum_offen):
		_rebuild_hand(true)
		return
	_erfind_liste_setzen(_raum_offen)
	_raum_offen._main_menu()
	if pid in _pending:
		_raum_offen._say("Los geht's: %s ist in Arbeit. Du siehst es im Tagesplan." % PRODUCTS[pid][0])

func _labor_start(pid: String) -> String:
	if not PRODUCTS.has(pid):
		return ""
	if erftest.tage(pid) > 0 and not (pid in _pending or pid in researched):
		_labor_hier = true
		_card_invent(pid)
		_labor_hier = false
		return erftest.warte_satz(pid)
	if pid in researched:
		return "%s ist schon erfunden." % PRODUCTS[pid][0]
	if pid in _pending:
		return "An %s arbeitet ihr schon, %s. Du siehst es im Tagesplan." % [PRODUCTS[pid][0], _inv_rest_text(pid)]
	if not _missing(pid).is_empty():
		var schritt: Array = _erf_schritt(pid)
		if not schritt.is_empty():   # im Raum ein Knopf dorthin
			_raum_weiter = [schritt[0], schritt[1]]
		if _missing(pid).has("Forschungshalle"):
			return "Dafür brauchst du ein eigenes Labor: die Forschungshalle mit Windkanal. Bauen kannst du sie ab %d." % int(BUILD_YEAR["forschungshalle"])
		return "Dafür fehlt noch: %s. Kurse gibt es an der Uni, Werkzeug im Shop." % ", ".join(_missing(pid))
	if _zeit_grund() != "":
		return _zeit_grund()
	if _hungrig():
		return _hunger_satz()
	if not _prod_ok(pid):
		return "%s gibt es erst ab %d." % [PRODUCTS[pid][0], int(PRODUCT_YEAR.get(pid, 1980))]
	var mk: float = _mat_preis(pid)
	if not _money_ok(mk):   # immer sagen, warum es nicht geht (Wunsch des Nutzers)
		_geld_fehlt(mk)
		return "Das Material kostet %s € einmalig. %s" % [projekte.punkte(mk), GeldFehltScript.satz(mk, dash.player_capital)]
	_labor_hier = true   # Max steht schon in einem Labor: nicht erst hinlaufen
	_card_invent(pid)
	_labor_hier = false
	if not (pid in _pending) and not erftest.frei(pid):
		return "Zuerst die Fragen zu %s." % PRODUCTS[pid][0]
	return "Los geht's: %s ist in Arbeit. Du siehst es im Tagesplan." % PRODUCTS[pid][0] if pid in _pending else (_zeit_grund() if _zeit_grund() != "" else "Das Material für %s ließ sich nicht bezahlen. Schau ins Geld oben links." % PRODUCTS[pid][0])

# ---- Angebote im Raum: Laden, Uni-Kurse, Praktikum, Forschung (erst reden, dann auswaehlen) ----
func _raum_angebote(id: String) -> Array:
	var res: Array = []
	var geld: float = dash.player_capital if dash != null else 0.0
	# Beim Hineingehen ist id der Raum (= Gebaeude-Art), das Gebaeude selbst steht in _current
	if id == "greissler":
		res.append({"label": "🧺 Jause kaufen", "intro": "Was darf es sein? Alles frisch aus der Gegend.",
			"list_cb": func(): return _jause_liste(), "buy_cb": func(c): return _jause(String(c))})
		res.append({"label": "🍲 Mittagessen kaufen", "intro": "Heute warm gekocht. Das hält länger satt.",
			"list_cb": func(): return _jause_liste(MITTAG), "buy_cb": func(c): return _jause(String(c))})
	elif _hungrig() and id in ["altstadt_l", "altstadt_r", "wohnzimmer", "geheimlabor", "forschungshalle", "maxlabor"]:
		res.append({"label": "🍽️ Ich habe Hunger: zum Greißler", "fenster": func(raum):
			raum._leave.call_deferred()
			_zum_greissler.call_deferred()})
	var ort: Dictionary = _find(id)
	if ort.is_empty():
		ort = _current
	res.append_array(_wunsch_eintraege(id))   # deswegen ist Max hier: ganz oben
	res.append_array(_mat_eintraege(id))
	if id == "rathaus":
		res.append_array(turbine.eintraege())
	if id in ["forschungshalle", "maxlabor"] or id == String(_halle().get("id", "-")):
		res.append({"label": "📢 Mitarbeiter suchen oder einstellen",
			"intro": "Der Windkanal braucht Leute. Jeder kostet %d € jeden Monat." % int(MA_GEHALT),
			"list_cb": func(): return _personal_liste(),
			"buy_cb": func(code): return _personal_tat(String(code))})
		res.append({"label": "👥 Mein Team: wer arbeitet woran?",
			"intro": "Alle arbeiten zusammen an einer Erfindung. Wer das Fach kann, macht sie noch schneller.",
			"list_cb": func(): return _team_zeilen(),
			"buy_cb": func(_c): return ""})
	if id == "altstadt_r" and _huber_frei():
		res.append({"huber": true, "label": "🛏️ Über das Zimmer reden", "list_cb": func(): return _huber_liste(), "buy_cb": func(c): return _huber_tat(String(c)),
			"intro_cb": func(): return "Das Einrichten kostet %d Euro einmal, die Miete %d Euro jeden Monat. Einverstanden?" % [int(LAB_COSTS[1]), int(huber_miete)]})
	if (id == "altstadt_r" and lab_untermiete) or id == "geheimlabor" or String(ort.get("type", "")) in ["forschungshalle", "maxlabor"]:   # auch das Geheimlabor in Max' Villa ist ein richtiges Labor
		res.append({"label": "💡 Was erfinden wir?",
			"intro": "Hier wird aus einer Idee eine Erfindung. Was setzen wir um?",
			"weiter_cb": _nimm_weiter,
			"list_cb": func(): return _labor_ideen(),
			"buy_cb": func(pid): return _labor_start(String(pid))})
	var wart: String = String(ort.get("id", "")) if prod.WERKE.has(String(ort.get("id", ""))) else String(ort.get("type", ""))
	if _year() >= 1990 and String(ort.get("owner", "")) == "player" and prod.WERKE.has(wart) and prod.da(wart):   # alles, was Max gehoert und herstellt
		res.append({"label": "👷 Arbeiter einstellen oder entlassen",
			"intro": "Jeder Arbeiter kostet %d € jeden Monat. Dafür läuft hier ein Auftrag mehr gleichzeitig." % int(MA_GEHALT),
			"list_cb": func(): return _werk_ma_liste(wart),
			"buy_cb": func(code): return _werk_ma_tat(wart, String(code))})
	if id != "altstadt_l" and _raum_key(_find(_forsch_id())) == id and not _nur_anruf():   # im neuen Labor: hier denkt Max nach, und er kommt von hier nach Hause
		if ideen.darf_denken():
			res.append({"label": "💭 Nachdenken: Was fällt mir ein?",
				"intro": "Ruhe, ein Block und ein Stift. Was könnte ich für Smogville tun?",
				"list_cb": func(): return ideen.liste("bude").filter(func(e): return e[0] == "denk"),
				"buy_cb": func(code): return ideen.tat("bude", String(code))})
		res.append({"label": "🏠 Nach Hause gehen", "fenster": func(raum): _wechsle_haus(raum, _heim_id())})
	if id == "altstadt_l" and _labor_umgezogen() != "":   # altes Labor: gleich weiter ins neue
		res.append({"label": "🔬 Ins neue Labor gehen", "fenster": func(raum): _wechsle_haus(raum, _buero_id())})
	elif id == "altstadt_l":
		res.append({"label": "💭 Nachdenken: Was fällt mir ein?",
			"intro": "Ruhe, ein Block und ein Stift. Was könnte ich für Smogville tun?",
			"list_cb": func(): return ideen.liste("bude"),
			"buy_cb": func(code): return ideen.tat("bude", String(code))})
	if id in ["wohnzimmer", "geheimlabor"]:
		res.append({"label": "💡 Über eine neue Idee nachdenken" if id == "wohnzimmer" else "🧪 Am Geheimprojekt arbeiten",
			"intro": "Ruhe, ein Block und ein Stift. Was fällt mir ein?" if id == "wohnzimmer" else "Hier unten probiere ich ganz neue Dinge aus.",
			"list_cb": func(): return ideen.liste(id),
			"buy_cb": func(code): return ideen.tat(id, String(code))})
	if id == "wohnzimmer" and String(_find(_heim_id()).get("type", "")) == "maxvilla":
		res.append({"label": "⬇️ Ins Geheimlabor im Keller", "fenster": func(raum): _raum_wechseln(raum, "geheimlabor")})
	if id == "geheimlabor":
		res.append({"label": "⬆️ Zurück ins Wohnzimmer", "fenster": func(raum): _raum_wechseln(raum, "wohnzimmer")})
	if id == "werkzeugladen":
		var wd: Array = _laden_wunsch()
		if not wd.is_empty():   # deswegen ist Max hier: ganz oben
			res.append({"label": "🛒 %s %s · %d €" % [wd[1], wd[0], int(wd[2])], "fenster": _werkzeug_waehlen})
		res.append({"label": "🛒 Waren ansehen und kaufen", "fenster": _toggle_shop})   # dasselbe Fenster wie beim Reiter "Shop"
	var job_ort: String = id if id in FABRIKJOB_ORTE else (String(auftraege._saege().get("id", "")) if id == "saegewerk" else "")   # auch bei Sepp
	if job_ort != "" and String(_find(job_ort)["owner"]) != "player":
		res.append({"label": "👷 Hier arbeiten und Geld verdienen",
			"intro": "Arbeit gibt es hier genug: %d Stunden am Tag. Lohn gibt es jeden Monat und am Ende.%s Erfinden geht nebenher, nur langsamer. Wie lange?" % [int(FABRIKJOB_STUNDEN), " Dazu Holz: Damit baust du billiger." if id == "saegewerk" else ""],
			"list_cb": _job_liste.bind(job_ort), "buy_cb": func(k): return _job_start(job_ort, String(k))})
	if id == "uni":
		res.append({"label": "📚 Kurs belegen",
			"intro": "Ein Kurs kostet Geld und täglich ein paar Stunden Ihrer Zeit. Dafür bleibt das Wissen für immer. Was möchten Sie lernen?",
			"list_cb": func():
				var l: Array = []
				for sid in SKILLS.keys():
					var sd: Array = SKILLS[sid]
					if sid in skills or _learning.has(sid) or int(sd[2]) > _year():
						continue
					l.append([sid, "%s · %d EUR · 4 h/Tag, %s" % [sd[0], int(sd[3]), _tage_text(DAYS_PER_YEAR * ZEIT_FAKTOR / ARBEIT_TEMPO)], _money_ok(float(sd[3]))])
				return l,
			"buy_cb": func(sid):
				_learn_skill(String(sid), 1, float(SKILLS[sid][3]), 4.0)
				return "Eingeschrieben! Sie lernen jetzt %s. Das kostet Sie täglich 4 Stunden, ein Jahr lang." % SKILLS[sid][0] if _learning.has(sid) else "Das geht leider nicht. Entweder fehlen Geld oder freie Stunden am Tag."})
		if lehre.offen():
			res.append({"label": "🎓 Lehrauftrag: als Umwelt-Experte unterrichten",
				"intro": lehre.intro(),
				"list_cb": lehre.liste,
				"buy_cb": func(f): return lehre.start(String(f))})
		if true:
			res.append({"label": "🔬 Forschen",
				"intro": "Die Universität ist für Sie da, hier dürfen Sie forschen. Das Material besorgen wir, Sie bezahlen es beim Start. Was soll es sein?",
				"list_cb": func():
					var l: Array = []
					for pid in PRODUCT_ORDER:
						if pid in researched or pid in _pending or pid == "stahl" or not _prod_ok(pid) or not _prod_visible(pid) or not _missing(pid).is_empty():
							continue
						var mk: float = _mat_preis(pid)
						l.append([pid, "%s · %s%s" % [PRODUCTS[pid][0], _tage_kurz(_inv_tage(pid)), " · Material %d EUR" % int(mk) if mk > 0.0 else ""], _money_ok(mk)])
					return l,
				"buy_cb": func(pid):
					_do_research(String(pid))
					return "Das Forschungsprojekt läuft. Es steht im Tagesplan." if pid in _pending else erftest.warte_satz(pid) if erftest.tage(pid) > 0 else "Zuerst die Fragen zu %s." % PRODUCTS[pid][0] if erftest.stand.has(pid) else "Dafür ist heute keine Zeit mehr, oder es fehlt noch etwas."})
	if prod.WERKE.has(id) and (id != "lagerhalle" or prod.lager_baut()) and (id != "fabrik" or not prod.laufende(id).is_empty()):   # alte Auftraege noch zeigen
		# ein Fenster fuer alles: Kunde, Lager, Anteil-Vertrag und Filter (Wunsch des Nutzers 30.12.2026)
		res.append({"label": "🏗️ Erfindungen bauen", "fenster": func(raum): BauFenster.new().oeffne(self, raum, id)})
	if id == "werkhalle" and prod.WERKE.has(String(_current.get("type", ""))):   # eigene Fabrik, die auch Erfindungen baut
		var wk: String = _current["type"]
		res.append({"label": "🏗️ Erfindungen bauen", "fenster": func(raum): BauFenster.new().oeffne(self, raum, wk)})
	if filt.WERKE.has(id) and filt.staubt(id) and not brach.vor_start(id):   # umgebaut: hier raucht nichts mehr (Wunsch des Nutzers 29.12.2026)
		res.append({"label": "🧯 Filter anbieten", "fenster": func(raum): FilterFenster.new().oeffne(self, raum, id)})
	if id == "fabrik" and String(_find("fabrik")["owner"]) != "player":
		res.append({"label": "🧯 Brachvogel einen Filter anbieten", "fenster": func(raum): FilterFenster.new().oeffne(self, raum, "fabrik")})
	if id == "fabrik":   # in seine neuen Werke geht Max nicht hinein, er regelt alles hier (Wunsch des Nutzers 1.1.2027)
		for n in brach.NEUE:
			var wk: String = n["id"]
			if brach.bei_brachvogel(wk) and filt.staubt(wk) and not brach.vor_start(wk):
				res.append({"label": "🧯 Filter fürs %s anbieten" % ("Großkraftwerk" if wk == "grosskraftwerk" else "Chemiewerk"), "fenster": func(raum): FilterFenster.new().oeffne(self, raum, wk)})
	var sorten: Array = mat.kaufbar().filter(func(s): return MaterialScript.SORTEN[s]["quelle"] == id and mat.beim_werk(s))
	if not sorten.is_empty():
		res.append({"label": "📦 Material für deine Fabriken kaufen",
			"intro": "Material für deine Fabrik oder einen Neubau? Gern. Einmal oder jeden Monat?",
			"list_cb": func(): return mat.kauf_liste(sorten),
			"buy_cb": func(code): return mat.handeln(String(code))})
	if id == "werkhalle":
		res.append({"label": "📋 Läuft alles? Was brauchen wir?",
			"intro": "Hier ist der Stand der Dinge, Chef.",
			"list_cb": func(): return mat.uebersicht(),
			"buy_cb": func(_x): return ""})
		var eigen: Array = mat.kaufbar().filter(func(s): return not mat.beim_werk(s))
		if not eigen.is_empty():
			res.append({"label": "📦 Material bestellen",
				"intro": "Ich bestelle es. Aus deinen eigenen Werken ist es halb so teuer und ohne CO2.",
				"list_cb": func(): return mat.kauf_liste(eigen),
				"buy_cb": func(code): return mat.handeln(String(code))})
	if id == "handelsfirma":
		handel.wahl = {"import": "", "export": ""}
		var stoffe: Array = mat.kaufbar()
		if not stoffe.is_empty():
			res.append({"label": "📦 Material bestellen",
				"intro": "Ich besorge dir alles aus Recycling. Das dauert länger, macht aber nur halb so viel CO2.",
				"list_cb": func(): return mat.kauf_liste(stoffe, true),
				"buy_cb": func(code): return mat.handeln(String(code))})
		res.append({"label": "📥 Import: Ware einkaufen und weiterverkaufen",
			"intro": "Ich besorge die Ware und verkaufe sie hier. Du bezahlst den Einkauf, am Ende gehört dir der Verkauf. Was soll ich holen?",
			"list_cb": func(): return handel.liste("import"),
			"buy_cb": func(code): return handel.handeln("import", String(code))})
		res.append({"label": "📤 Export: deine Produkte im Ausland verkaufen",
			"intro": "Im Ausland verkaufe ich bis zu %d Stück auf einmal, dafür etwas billiger als zu Hause." % handel.EXPORT_MENGE,
			"intro_cb": func(): return "Im Lager liegen %d Stück, bestellt sind %d. Im Ausland verkaufe ich bis zu %d Stück auf einmal, etwas billiger als zu Hause. Verkaufen kann ich nur, was schon im Lager liegt." % [prod.stueck_summe(), prod.auftraege.filter(func(a): return a["art"] == "vorrat" and not filt.FILTER.has(a["pid"])).reduce(func(m, a): return m + int(a["n"]), 0), handel.EXPORT_MENGE],
			"list_cb": func(): return handel.liste("export"),
			"buy_cb": func(code): return handel.handeln("export", String(code))})
	if prod.LAGER.has(id):
		res.append({"label": prod.lager_kurz(id), "fenster": func(raum): LagerFenster.new().oeffne(self, raum, id)})   # Bilder wie beim Bauen (Wunsch des Nutzers 30.12.2026)
	if id == "verkaufsladen":
		res.append({"label": "🏪 Was verkaufen wir gerade?", "fenster": func(raum): LagerFenster.new().oeffne(self, raum, id)})   # dieselben Bilder wie im Lager
	if prod.LADEN.has(id):
		res.append({"label": "🚲 Unsere Fahrräder im Verkauf" if id == "radladen" else "🚗 Unsere Autos im Verkauf", "fenster": func(raum): LagerFenster.new().oeffne(self, raum, id)})
	if (id == "gewerbe" or id == "montage_klein" or id == "montagewerk") and _year() >= 1990:
		res.append({"label": "🏭 Wer baut meine Erfindungen?", "fenster": func(raum): WerFenster.new().oeffne(self, raum, "")})
	if id == "fabrik" and _year() < 1990:   # ab 1990 ist Max Unternehmer, kein Praktikant
		res.append({"label": "🛠️ Praktikum machen",
			"intro": "Ein Praktikum bei mir kostet Sie nichts, nur Zeit. Sie arbeiten, ich bringe Ihnen was bei.",
			"list_cb": func():
				var l: Array = []
				for sid in SKILLS.keys():
					var sd: Array = SKILLS[sid]
					if sid in skills or _learning.has(sid) or int(sd[2]) > _year() or int(sd[4]) <= 0:
						continue
					l.append([sid, "%s · 6 h/Tag, %d Jahre, gratis" % [sd[0], int(sd[4])], true])
				return l,
			"buy_cb": func(sid):
				_learn_skill(String(sid), int(SKILLS[sid][4]), 0.0, 6.0)
				return "Gut, Sie fangen an. Pünktlich sein, junger Mann!" if _learning.has(sid) else "Dafür haben Sie nicht genug freie Stunden am Tag."})
	return res

# ---- Kauf nur im Buero des Besitzers: Viktor (Alte Fabrik) oder Buergermeister Lindner (Rathaus) ----
var _kauf_fokus: String = ""
var _kauf_neu: String = ""   # gerade gekauft: wird nach dem Verlassen des Bueros gezeigt
var _kauf_preis: Dictionary = {}   # id -> ausgehandelter Preis

func _kauf_raum(o: Dictionary) -> String:
	return "glashuette" if String(o["owner"]) == "kristall" else "fabrik" if String(o["owner"]) == "korf" else "rathaus"

func _kauf_buero_name(o: Dictionary) -> String:
	if String(o["owner"]) == "kristall":
		return "Frau Kristall"
	return "Viktor Brachvogel" if String(o["owner"]) == "korf" else ("Frau Sommer" if buerger.aktiv() else "Bürgermeister Lindner")

# Gleich kaufen zum Preis, ohne Weg ins Buero (Wunsch des Nutzers 22.12.2026): in jedem Fenster eines
# Objekts, das zu verkaufen ist
func _gleich_kaufen_knopf(o: Dictionary) -> void:
	if o.is_empty() or String(o["owner"]) == "player" or not o["forsale"] or _unverkaeuflich(o):
		return
	var kid: String = String(o["id"])
	_add_action("💶 Gleich kaufen", float(_kauf_preis.get(kid, o["price"])), func(): _gleich_kaufen(kid))

func _gleich_kaufen(kid: String) -> void:
	_blaettern = {}
	var r: Dictionary = _kauf_handel(kid, "kaufen")
	if bool(r["fertig"]):
		_current = _find(kid)
		_show_popup("Gekauft! %s gehört jetzt dir." % String(_current.get("name", "")))
	else:
		_show_toast(String(r["text"]))

func _kauf_im_buero(oid: String) -> void:
	var o: Dictionary = _find(oid)
	if o.is_empty() or _walking or String(o["owner"]) == "player":
		return
	var raum: String = _kauf_raum(o)
	_popup.visible = false
	if _angebunden(raum) and not _nur_anruf():
		_show_toast("Max geht ins Büro von %s ..." % _kauf_buero_name(o))
	_kauf_fokus = oid
	_walk_max_to(raum, func(): _open_room_now(raum))

# Liste fuer den Raum: alles, was dem Besitzer dieses Raums gehoert und zu verkaufen ist
func _kauf_liste(raum: String) -> Array:
	var wer: String = {"fabrik": "korf", "glashuette": "kristall"}.get(raum, "city")
	var res: Array = []
	for o in objs:
		if String(o["owner"]) == wer and o["forsale"] and not _unverkaeuflich(o):
			res.append([String(o["id"]), String(o["name"]), float(_kauf_preis.get(o["id"], o["price"])), float(o["price"])])
	res.sort_custom(func(x, y): return float(x[3]) < float(y[3]))
	return res

# Brachvogels liebstes Werk gibt er nie her (Wunsch des Nutzers); erst wenn er 2020 pleite ist, kann Max es kaufen
const FABRIK_AB := 2020

func _unverkaeuflich(o: Dictionary) -> bool:
	if String(o["owner"]) == "korf" and brach.vor_start(String(o["id"])):   # bis 2000 gibt Brachvogel sie nicht her
		return true
	return String(o["id"]) == "fabrik" and String(o["owner"]) == "korf" and not buerger.aktiv()

# mode: "kaufen" oder "verhandeln". Antwort: {text, preis, fertig}
func _kauf_handel(id: String, mode: String) -> Dictionary:
	var o: Dictionary = _find(id)
	if o.is_empty() or String(o["owner"]) == "player":
		return {"text": "Das gehört Ihnen doch schon.", "preis": 0.0, "fertig": true}
	if brach.vor_start(id):
		return {"text": "Das Werk brauche ich noch. Kommen Sie nach dem Jahr 2000 wieder.", "preis": 0.0, "fertig": true}
	if _unverkaeuflich(o):
		return {"text": "Meine Alte Fabrik? Niemals! Und Ihren Filterkram können Sie behalten.", "preis": 0.0, "fertig": true}
	var p: float = float(_kauf_preis.get(id, o["price"]))
	var viktor: bool = String(o["owner"]) == "korf"
	if String(o["owner"]) == "kristall":
		return _kristall_handel(o, p, mode)
	if mode == "verhandeln":
		var w: float = randf()
		if w < 0.35:
			p = float(int(round(p * 0.85 / 10.0)) * 10)
			_kauf_preis[id] = p
			return {"text": ("Hmpf. Sie haben Mut, junger Mann. Na gut, %d Euro, aber nur, weil ich heute gute Laune habe." if viktor else "Nun gut, ich will nicht so sein. Sagen wir %d Euro, aber das bleibt unter uns.") % int(p), "preis": p, "fertig": false}
		return {"text": ("Keinen Cent weniger. %d Euro, oder Sie gehen." if viktor else ("Die Preise sind festgelegt, Herr Unternehmer. %d Euro." if _chef() else "Die Preise sind festgelegt, Herr Student. %d Euro.")) % int(p), "preis": p, "fertig": false}
	if dash != null and dash.player_capital < p:
		return {"text": ("Sie haben ja nicht einmal %d Euro. Kommen Sie wieder, wenn Sie Geld haben." if viktor else "Dafür brauchen Sie %d Euro. Kommen Sie wieder, wenn Sie das Geld haben.") % int(p), "preis": p, "fertig": false}
	if dash != null:
		dash.player_capital -= p
	o["owner"] = "player"
	_kauf_neu = id
	if o["type"] == "leer" and _bau_ziel != "" and not _grund_fuer.has(id):
		_grund_fuer[id] = _bau_ziel
	_sync_property(o)
	_kauf_preis.erase(id)
	_refresh_all()
	if dash != null:
		dash.update_dashboard_ui()
	_rebuild_hand()
	return {"text": ("Abgemacht. %s gehört Ihnen. Unterschreiben Sie hier, und verschwenden Sie nicht meine Zeit." if viktor else "Der Vertrag ist unterschrieben. %s ist Ihr Eigentum. Machen Sie etwas Vernünftiges daraus.") % String(o["name"]), "preis": p, "fertig": true}

# Frau Kristall verkauft Max ihre Glashuette und bleibt als Chefin im Ofenraum (Wunsch des Nutzers 29.12.2026)
func _kristall_handel(o: Dictionary, p: float, mode: String) -> Dictionary:
	if mode == "verhandeln":
		if randf() < 0.45:
			p = float(int(round(p * 0.88 / 10.0)) * 10)
			_kauf_preis[o["id"]] = p
			return {"text": "Weil du gut auf meinen Ofen aufpassen wirst: %d Euro." % int(p), "preis": p, "fertig": false}
		return {"text": "Darunter gehe ich nicht, Max. Da steckt mein Leben drin. %d Euro." % int(p), "preis": p, "fertig": false}
	if dash != null and dash.player_capital < p:
		return {"text": "Dafür brauchst du %d Euro. Komm wieder, wenn du das Geld hast." % int(p), "preis": p, "fertig": false}
	if dash != null:
		dash.player_capital -= p
	o["owner"] = "player"
	_kauf_neu = o["id"]
	_sync_property(o)
	_kauf_preis.erase(o["id"])
	_refresh_all()
	if dash != null:
		dash.update_dashboard_ui()
	_rebuild_hand()
	return {"text": "Abgemacht! Die Glashütte gehört jetzt dir. Ich bleibe hier und mache weiter Glas. Bau den Ofen auf grünen Strom um, dann raucht er nicht mehr.", "preis": p, "fertig": true}

func _place_popup() -> void:
	if _popup == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var bottom: float = _hand_height() + 8.0
	_popup.size = Vector2.ZERO
	var sz: Vector2 = _popup.get_combined_minimum_size()
	sz.y += _popup_innen.get_combined_minimum_size().y   # die Rolle selbst zaehlt nicht mit
	_popup.size = sz
	# Info-Leiste: rechts am Rand, unter dem Tagesplan, bis knapp ueber die Kartenleiste
	var oben: float = 350.0
	if _tasks_panel != null and _tasks_panel.is_inside_tree():
		oben = _tasks_panel.get_global_rect().end.y + 10.0
	var hoehe: float = minf(maxf(sz.y, vp.y - bottom - oben - 8.0), vp.y - bottom - 16.0)
	_popup.size = Vector2(maxf(sz.x, 380.0), hoehe)
	# Langer Text: nach oben ruecken statt unten aus dem Bild zu laufen
	_popup.position = Vector2(vp.x - _popup.size.x - 8.0, maxf(8.0, minf(oben, vp.y - bottom - hoehe)))
	if _popup.position.y < oben - 1.0 and _tasks_panel != null and _tasks_panel.visible:   # neben den Tagesplan
		var links: float = _tasks_panel.get_global_rect().position.x - _popup.size.x - 8.0
		if not _aus_liste or links > vp.x * 0.45:   # beim Aussuchen muss links Platz fuer das Grundstueck bleiben: dann ganz rechts
			_popup.position.x = links
	_zieh_popup.anwenden()

func _find(oid: String) -> Dictionary:
	for o in objs:
		if o["id"] == oid:
			return o
	return {}

func _draw_ring(ring: Control, oid: String) -> void:
	var o: Dictionary = _find(oid)
	if o.is_empty():
		return
	if not _angebunden(oid):
		ring.draw_polyline(_raute(ring, o), Color(1.0, 0.2, 0.15, 1.0 if Time.get_ticks_msec() % 1000 < 500 else 0.25), 4.0, true)   # blinkt rot
		_weg_warnung(ring, o)
	var angesehen: bool = _popup.visible and not _current.is_empty() and String(_current["id"]) == oid
	if oid == _vorschlag_id or (angesehen and o["type"] == "leer" and _grund_fuer.has(oid)):   # vorgeschlagener Bauplatz: kraeftig gruen
		ring.draw_colored_polygon(_raute(ring, o), Color(0.25, 1.0, 0.3, 0.28))
		ring.draw_polyline(_raute(ring, o), Color(0.25, 1.0, 0.3), 6.0, true)
		return
	if angesehen:   # wird gerade angesehen
		ring.draw_polyline(_raute(ring, o), Color(0.25, 1.0, 0.3), 5.0, true)
	if oid == _fertig_id:   # gerade fertig geworden: pulsierender gruener Rahmen
		var puls: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() / 130.0)
		ring.draw_colored_polygon(_raute(ring, o), Color(0.3, 1.0, 0.35, 0.12 + 0.18 * puls))
		var rand_pts := _raute(ring, o)
		ring.draw_polyline(rand_pts, Color(0.25, 1.0, 0.3), 4.0 + 3.0 * puls, true)
	var selected: bool = not _current.is_empty() and String(_current["id"]) == oid
	var max_here: bool = oid == _max_loc
	# Haeuser mit Eingang haben keinen Rahmen, dafuer den Eintritt-Knopf ueber dem Dach
	if (not selected and not max_here) or _raum_key(o) != "":
		return
	var hover: bool = false
	var fill := Color(1, 1, 1, 0.0)
	var border := Color(1, 1, 1, 0.45)
	var width := 2.0
	if o["owner"] == "player":   # gruen heisst immer: gehoert Max. Wo er nur zu Besuch ist, reicht der helle Rand.
		var pc: Color = PLAYERS[_cur_player]["color"]
		fill = Color(pc.r, pc.g, pc.b, 0.18)
		border = Color(pc.r, pc.g, pc.b, 0.95)
		width = 4.0 if oid == _max_loc else 3.0
	if selected and o["owner"] != "player":
		fill = Color(1, 1, 1, 0.16)
		border = Color(1, 1, 1, 0.95)
		width = 3.0
	var pts := _raute(ring, o)
	if fill.a > 0.0:
		ring.draw_colored_polygon(pts, fill)
	ring.draw_polyline(pts, border, width, true)

# Raute um das Grundstueck (unterer Teil des Umrisses)
func _raute(ring: Control, o: Dictionary) -> PackedVector2Array:
	var w: float = ring.size.x
	var gh: float = w / 2.0 # Grundstueck ist doppelt so breit wie hoch
	var yb: float = ring.size.y
	var f: float = float(o["groesse"]) / float(int(o["groesse"]) + _tiefe(o))   # Lage der untersten Ecke (0.5 = quadratisch)
	return PackedVector2Array([Vector2(0, yb - gh * f), Vector2(w * f, yb), Vector2(w, yb - gh * (1.0 - f)), Vector2(w * (1.0 - f), yb - gh), Vector2(0, yb - gh * f)])

# Gebaeude in der Kachel-Welt anzeigen: Bild je nach Typ und Stufe, Baustelle = blass
func _place_bau_img(o: Dictionary) -> void:
	if _welt == null:
		return
	if o["id"] == "bahnhof" or (o["id"] == "kohlelager" and not ResourceLoader.exists("res://assets/gebaeude/kohlelager_1.png")):   # zeichnen Bahn.gd und Kohle.gd
		return
	var t: String = String(o["type"])
	var bild: String = String(BILD.get(o["id"], ""))
	var wiese: bool = o["id"] == "kohlelager" and kohle.stufe >= 3 and ResourceLoader.exists("res://assets/gebaeude/kohlelager_neu_1.png")
	var stufe: int = 1
	var transparenz: float = 1.0
	var art: String = t
	if t == "baustelle":
		bild = String(o.get("bau_t", ""))
		if String(o.get("look", "")) != "":
			bild = "%s_%s" % [bild, o["look"]]
		transparenz = 1.0   # blass ist nur der Teil, der noch fehlt (TileWorld.setze_bau)
	elif t == "abriss":
		bild = String(BILD.get(o["id"], o.get("alt_t", "")))
		transparenz = 0.4
	elif t == "leer":
		bild = ""
	elif NEW_BUILDINGS.has(t):
		bild = t
		if String(o.get("look", "")) != "":   # Einfamilienhaus: Fachwerk oder Bungalow; Schule, Bank ...: Neubau 2000 oder 2020
			bild = "%s_%s" % [t, o["look"]]
		stufe = clampi(int(o["level"]), 1, 4)
	elif t == "umgebaut":
		stufe = 4 # sauber umgebaut: modernste Ansicht
	elif wiese:
		bild = "kohlelager_neu"
		stufe = 1
	elif o["id"] == "kohlelager":
		stufe = 4 if kohle.stufe >= 2 else 1   # mit Dach ein eigenes Bild
	else:
		stufe = clampi(int(o["level"]), 1, 3)
	if _ist_gedaemmt(o):   # das alte Haus bleibt, wie es ist
		bild = String(BILD[o["id"]])
		stufe = 1
	if bild in ["studentenbude", "maxhaus", "maxvilla"] and String(o["id"]) == _buero_id():
		bild += "_rot"   # hier hat Max sein Buero: gemalte rote Tuer
	var name_text: String = String(o["name"])
	if t == "baustelle" or t == "abriss":
		name_text = "Baustelle" if t == "baustelle" else "Abriss"
	if o["id"] in ["altstadt_l", "werkzeugladen"]:
		name_text = "" # haben schon ein eigenes Schild (Knopf-Text)
	var rauch: float = _rauch_staerke if float(o["emission"]) > 0.0 else 0.0
	# neue und umgebaute Fabriken rauchen gar nicht mehr (Wunsch des Nutzers 29.12.2026)
	var sauber: float = filt.rauch_weniger(String(o["id"]))   # jeder Filter im Werk: weniger und hellerer Rauch (Wunsch des Nutzers)
	if float(o["emission"]) > 0.0 and filt.staubt(String(o["id"])):   # ein altes Werk ohne Filter qualmt immer deutlich
		rauch = maxf(rauch, 0.6)
	if sauber > 0.0 and rauch > 0.0:
		rauch = maxf(0.08, rauch * (1.0 - sauber))
		if sauber >= 0.5:
			rauch = -rauch   # gereinigt: nur noch eine helle Fahne
	if o.has("fern_doppel"):
		_welt.fern_doppel[o["id"]] = true
	else:
		_welt.fern_doppel.erase(o["id"])
	_welt.zeige(String(o["id"]), o["kachel"], int(o["groesse"]), bild, stufe, art, name_text, transparenz, rauch, _tiefe(o))
	if t == "baustelle" and not _ist_gedaemmt(o):
		_welt.setze_bau(String(o["id"]), _bau_anteil(o))
	elif t == "baustelle":   # am alten Haus wird nur gearbeitet: Staub, das Haus bleibt da
		_welt.setze_umbau(String(o["id"]), true, true)
	elif _im_umbau(o) or filt.baut(o):
		_welt.setze_umbau(String(o["id"]), true, _mit_zaun(o))
	_welt.setze_verkauf(String(o["id"]), t == "leer" and String(o["owner"]) == "city" and bool(o.get("forsale", false)), _zweck(o))

# Wie weit ist der Bau? 0 = gerade begonnen, 1 = fertig
func _bau_anteil(o: Dictionary) -> float:
	var rest: float = float(o.get("bau_left", 0.0))
	if float(o.get("bau_ganz", 0.0)) <= 0.0:
		o["bau_ganz"] = maxf(rest, 1.0)
	return clampf(1.0 - rest / float(o["bau_ganz"]), 0.0, 1.0)

func _mit_zaun(o: Dictionary) -> bool:   # im Wasser kein Bauzaun
	return filt.baut(o) or String(o.get("modern", "")) == "extra" and o["type"] != "anlegestelle"

# Restzeit an Baustellen und Umbauten laufend zeigen
func _restzeiten() -> void:
	for o in objs:
		if o["type"] == "baustelle" and _welt != null and not _ist_gedaemmt(o):
			_welt.setze_bau(String(o["id"]), _bau_anteil(o))
		elif _welt != null and o["type"] != "leer":
			_welt.setze_umbau(String(o["id"]), _im_umbau(o) or filt.baut(o), _mit_zaun(o))
		var b: Button = _buttons[o["id"]]
		var neu: String = b.text
		if b.text.begins_with("🚧"):
			neu = "🚧 " + _tage_text(float(o.get("bau_left", 0.0)))
		elif b.text.begins_with("🔧"):
			neu = "🔧 " + _tage_text(float(o.get("modern_left", 0.0)))
		if neu != b.text:
			b.text = neu

func _refresh_all() -> void:
	var heim: Dictionary = _find(MAX_HOME)
	if not heim.is_empty():
		if _heim_id() == MAX_HOME and bude == "gekuendigt":   # ohne eigenes Haus mietet Max wieder
			bude = "miete"
		heim["name"] = "Max' alte Bude" if _heim_id() != MAX_HOME else ("Max' Bude" if _chef() else "Max' Studentenbude")
	if _max_sprite != null and ResourceLoader.exists(_max_bild()):
		_max_sprite.texture = load(_max_bild())
	_rebuild_hand()
	if _quest_label != null:
		var qm: String = _check_quests()
		if qm != "":
			_show_toast(qm)
	for o in objs:
		var b: Button = _buttons[o["id"]]
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		if o["id"] == MAX_HOME and _heim_id() != MAX_HOME and b.text == "🏠 Max":
			b.text = ""
		if o["id"] == _heim_id():
			b.text = "🏠 Max"
			b.add_theme_color_override("font_color", Color(0.7, 1.0, 0.7))
		if o["id"] == "werkzeugladen":
			b.text = ""   # kein Schriftzug auf der Karte (Wunsch des Nutzers 1.1.2027), der Türknopf reicht
			b.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
			b.add_theme_color_override("font_outline_color", Color(0, 0, 0))
			b.add_theme_constant_override("outline_size", 6)
			b.add_theme_color_override("font_hover_color", Color(0.7, 1.0, 0.7))
			b.add_theme_color_override("font_pressed_color", Color(0.7, 1.0, 0.7))
			b.add_theme_color_override("font_outline_color", Color(0, 0, 0))
			b.add_theme_constant_override("outline_size", 6)
			b.add_theme_font_size_override("font_size", 16)
		_place_bau_img(o)
		if o["type"] == "baustelle" or o["type"] == "abriss":
			b.text = "🚧 " + _tage_text(float(o.get("bau_left", 0)))
			b.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			b.add_theme_color_override("font_outline_color", Color(0, 0, 0))
			b.add_theme_constant_override("outline_size", 6)
			b.add_theme_font_size_override("font_size", 16)
		elif mat.steht.has(o["id"]) and MaterialScript.FABRIKEN.has(o["type"]):
			b.text = "⛔ %s fehlt" % mat.name_von(mat.steht[o["id"]])
			b.add_theme_color_override("font_color", Color(1.0, 0.7, 0.5))
			b.add_theme_color_override("font_outline_color", Color(0, 0, 0))
			b.add_theme_constant_override("outline_size", 6)
			b.add_theme_font_size_override("font_size", 16)
		elif _im_umbau(o):
			b.text = "🔧 " + _tage_text(float(o["modern_left"]))
			b.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
			b.add_theme_color_override("font_outline_color", Color(0, 0, 0))
			b.add_theme_constant_override("outline_size", 6)
			b.add_theme_font_size_override("font_size", 16)
		elif b.text.begins_with("🚧") or b.text.begins_with("⛔") or b.text.begins_with("🔧"):
			b.text = ""
		var rg: Control = _rings.get(o["id"])
		if rg != null:
			rg.queue_redraw()

# Werke mit Schornstein stossen auch sauber gebaut etwas aus (t CO2, Spielwerte)
const AUSSTOSS := {"mhkw": 5.0, "gaskombi": 8.0, "bhkw": 3.0, "biomasse": 1.0, "pellet": 1.0}

func _redraw_rings() -> void:
	for k in _rings:
		_rings[k].queue_redraw()

# Fertig geworden: hinfahren und das Gebaeude kurz gruen umranden
const FERTIG_MS := 4000
var _fertig_warte: Array = []   # Ids, die noch gezeigt werden
var _fertig_id := ""
var _fertig_bis := 0

func _zeige_fertig(oid: String) -> void:
	if not oid in _fertig_warte:
		_fertig_warte.append(oid)

# Erst zeigen, wenn kein Fenster die Karte verdeckt
func _karte_frei() -> bool:
	return _katalog == null and projekte.fenster == null and not _popup.visible and not _plan_mode and not _walking and not einfuehrung.offen() and not get_children().any(func(k): return k.get_script() == InteriorScript and not k.is_queued_for_deletion())

# Fertiges Projekt feiern (ProjektFest.gd): erst wenn kein Fenster und kein Spiel offen ist
var _feste: Array = []

func projekt_fest(kopf: String, satz: String, wirkung: String) -> void:
	if not _ohne_umweg():   # die Simulation feiert nicht
		_feste.append([kopf, satz, wirkung])

var _ki_oeffnen := false   # K.I. macht ihre Sprechblase selbst auf, sobald die Karte frei ist

func _fest_vor() -> void:
	if _ki_oeffnen and _ki != null and _confirm_layer == null and auftraege._spiel == "" and _karte_frei() and not _area.has_node("ProjektFest"):
		_ki_oeffnen = false
		if not _ki._wichtig.is_empty():
			_ki.aufmachen()
	if _feste.is_empty() or _confirm_layer != null or auftraege._spiel != "" or not _karte_frei() or _area.has_node("ProjektFest"):
		return
	var f = load("res://scripts/ProjektFest.gd").new()
	f.name = "ProjektFest"
	_area.add_child(f)
	f.zeige.callv([self] + _feste.pop_front())

func _fertig_vor() -> void:
	if _fertig_id != "":
		if _rings.has(_fertig_id):
			_rings[_fertig_id].queue_redraw()
		if Time.get_ticks_msec() >= _fertig_bis:
			_fertig_id = ""
		return
	if _fertig_warte.is_empty() or _area.has_node("ProjektFest") or not _karte_frei() or auftraege._spiel != "":   # nie vom Spielfeld wegfahren
		return
	var oid: String = _fertig_warte.pop_front()
	var o: Dictionary = _find(oid)
	if o.is_empty():
		return
	_fertig_id = oid
	_fertig_bis = Time.get_ticks_msec() + FERTIG_MS
	# kurze Info im Fenster, damit man weiss, warum die Karte faehrt (Wunsch des Nutzers 22.12.2026)
	var nm: String = String(NEW_BUILDINGS[o["type"]][0]) if NEW_BUILDINGS.has(o["type"]) else String(o["name"])
	_show_toast("✅ %s ist fertig.%s" % [nm, " Gleich zeige ich dir noch %d." % _fertig_warte.size() if not _fertig_warte.is_empty() else ""])
	var alt: Vector2 = _pan
	_center_on((o["rect"] as Rect2).get_center())
	var ziel_pan: Vector2 = _pan
	_pan = alt
	_layout()
	create_tween().tween_method(func(v: Vector2):
		_pan = v
		_layout(), alt, ziel_pan, 0.6).set_trans(Tween.TRANS_SINE)

var _aus_liste := false   # Objekt-Fenster wurde aus der Kaufen-Liste geoeffnet

# Vor dem Kauf ansehen: Liste zu, hinfahren, Objekt-Fenster mit allen Daten
func _ansehen(oid: String) -> void:
	if _walking:
		return
	suche.zu()
	_close_sel()
	_open(oid, true)
	_neben_fenster.call_deferred(oid)   # erst wenn das Info-Fenster seinen Platz hat

var _vorschlag_id := ""   # Grundstueck, das gerade zum Bauen vorgeschlagen wird (orange)

# Karte so schieben, dass das Grundstueck in der Mitte des freien Teils liegt
func _grund_zeigen(oid: String, frei: Vector2) -> void:
	var o: Dictionary = _find(oid)
	if o.is_empty():
		return
	_center_on((o["rect"] as Rect2).get_center())
	_pan += frei / 2.0 - get_viewport().get_visible_rect().size / 2.0
	_layout()
	_redraw_rings()

# Das angesehene Gebaeude in den freien Teil der Karte schieben, damit das Fenster es nicht verdeckt
func _neben_fenster(oid: String) -> void:
	var o: Dictionary = _find(oid)
	if o.is_empty():
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var frei := Rect2(0.0, 0.0, vp.x, vp.y - _hand_height())
	if _popup.visible:   # die groesste freie Seite neben dem Fenster, auch wenn Max es verschoben hat
		var p := Rect2(_popup.position, _popup.size)
		var seiten: Array = [Rect2(0.0, 0.0, p.position.x, frei.size.y), Rect2(p.end.x, 0.0, vp.x - p.end.x, frei.size.y), Rect2(0.0, 0.0, vp.x, p.position.y), Rect2(0.0, p.end.y, vp.x, frei.size.y - p.end.y)]
		seiten.sort_custom(func(a, b): return minf(a.size.x, a.size.y) > minf(b.size.x, b.size.y))
		frei = seiten[0]
	_center_on((o["rect"] as Rect2).get_center())
	_pan += frei.get_center() - vp / 2.0
	_layout()
	_redraw_rings()

func _open(oid: String, aus_liste: bool = false) -> void:
	if _popup_rolle != null:
		_popup_rolle.scroll_vertical = 0
	if _walking or _plan_mode:   # beim Planen und Verschieben wird nichts markiert
		return
	_aus_liste = aus_liste
	_current = _find(oid)
	_welt.setze_durchsicht(oid)
	_redraw_rings()
	_show_popup("")

func _close() -> void:
	_popup.visible = false
	_current = {}
	_welt.setze_durchsicht("")
	_redraw_rings()

func _owner_text(o: Dictionary) -> String:
	if o["id"] == MAX_HOME:
		return "Max" if bude == "gekauft" else ("Stadt (Max ist Mieter)" if bude == "miete" else "Stadt")
	match String(o["owner"]):
		"player": return String(PLAYERS[_cur_player]["name"])
		"korf": return "Viktor Brachvogel"
		"kristall": return "Frau Kristall"
		_: return "Stadt"

func _show_popup(message: String) -> void:
	if not _current.is_empty():
		_place_bau_img(_current)
	if _quest_label != null:
		var qm: String = _check_quests()
		if qm != "":
			message = (message + "\n" + qm).strip_edges()
	_rebuild_hand()
	if _current.is_empty():
		return
	var o: Dictionary = _current
	var neubau: bool = NEW_BUILDINGS.has(o["type"])
	_title.text = String(NEW_BUILDINGS[o["type"]][0]) if neubau else String(o["name"])
	var aus: float = float(AUSSTOSS.get(o["type"], 0.0))
	var art_zeile: String = "Grundstück: %s" % o["name"] if neubau else "Art: %s" % o.get("art_name", TYPE_NAMES.get(o["type"], "?"))
	var txt := "%s   |   Besitzer: %s\nStufe: %d" % [art_zeile, _owner_text(o), int(o["level"])]
	var hier: float = snappedf(float(o["emission"]) + aus, 0.1)
	if hier > 0.0:
		txt += "   |   CO2 hier: %s t" % str(hier)
	if aus > 0.0:
		txt += "\n💨 Die Abgase werden gereinigt, etwas CO2 bleibt. Es ist in der Ersparnis schon abgezogen."
	if WOHNPLAETZE.has(o["type"]):
		txt += "\n👥 Hier wohnen etwa %d Menschen." % int(_plaetze_in(o))
	var ap: int = _arbeitsplaetze(o)
	if ap > 0:
		txt += "\n👷 Hier arbeiten etwa %d Menschen." % ap
	if BEWOHNER_ANTEIL.has(String(o["id"])) and not WOHNPLAETZE.has(o["type"]):
		txt += "\n👥 Hier wohnen etwa %d Menschen." % _bewohner(String(o["id"]))
		if o["type"] in ["wohn", "umgebaut"]:
			txt += "\n💶 Miete: etwa %d € im Monat bleiben übrig.%s" % [int(_einnahme_jahr(o) * umsatz_faktor() / 12.0), " Nach dem Umbau doppelt so viel, weil das Haus weniger Heizung braucht." if o["type"] == "wohn" else ""]
	elif String(o["id"]) == _heim_id():
		txt += "\n👥 Hier wohnt Max (und seine Werkbank)." if _labor_umgezogen() == "" else "\n👥 Hier wohnt Max."
	txt += _bringt(o)
	if _ist_see(o) and o["type"] == "leer":   # auch bevor Max den Platz kauft
		txt += "\n\n🏊 Hier am Badesee darf nur eine Badeanstalt stehen: mit Umkleiden, Duschen und Rettungsschwimmern."
		if not _build_ok("badeanstalt"):
			txt += "\n" + tr("Die gibt es ab %d.") % int(BUILD_YEAR["badeanstalt"])
	txt += treff.text(o)
	if message != "":
		txt += "\n\n" + message
	_info.text = txt
	for c in _actions.get_children():
		_actions.remove_child(c)   # sonst zaehlt es noch zur Hoehe des Fensters
		c.queue_free()
	_build_actions(o)
	_popup.visible = true
	call_deferred("_place_popup")

# Was bringt das Objekt? Steht in jedem Gebaeude-Fenster (Wunsch des Nutzers 25.12.2026). Geld wie in der Uebersicht.
func _bringt(o: Dictionary) -> String:
	var t: String = o["type"]
	if t in ["leer", "baustelle", "abriss"]:
		return ""
	var l: Array = []
	if o["owner"] == "player" and o["id"] != MAX_HOME and not (BEWOHNER_ANTEIL.has(String(o["id"])) and t in ["wohn", "umgebaut"]):   # Miete steht schon da
		var g: Array = projekte.geld_monat(o)
		if int(g[0]) > 0:
			l.append("💶 %s € jeden Monat%s" % [projekte.punkte(g[0]), ", Material %s €" % projekte.punkte(g[1]) if float(g[1]) > 0.0 else ""])
	var co2: float = snappedf(projekte.co2_spart(o), 0.1)
	if co2 > 0.0:
		l.append("🌍 CO2 -%s t" % str(co2).replace(".0", "").replace(".", ","))
	var werte: String = klima.wirkung_text(t, klima.BAUWERK)
	if werte != "":
		l.append(werte)
	if BauKatalogScript.FREUDE.has(t):
		l.append("😊 mehr Zufriedenheit")
	if t == "weingarten":
		l.append("⛰️ am Hang: 20 % mehr Ertrag" if gelaende.am_hang(o) else "⛰️ neben einem Hügel 20 % mehr Ertrag")
	var satz: String = String(BauKatalogScript.NUTZEN.get(t, ""))
	var aus_t := ""
	if not l.is_empty():
		aus_t += "\n➕ " + " · ".join(l)
	if satz != "":
		aus_t += "\n🌱 " + satz
	return aus_t

# fragt = false: der Knopf fragt selbst nach (Bauen), sonst kaemen zwei Fragen hintereinander
# Was man antippen kann, sieht im Gebaeude-Fenster wie ein Knopf aus, so gross wie "Hineingehen";
# alles andere ist nur Text und Information (Wunsch des Nutzers 2.1.2027)
func _als_knopf(k: Node) -> void:
	if not (k is Button):
		for c in k.get_children():
			_als_knopf(c)
		return
	if k.has_theme_stylebox_override("normal"):   # hat schon ein eigenes Aussehen
		return
	k.custom_minimum_size.y = maxf(k.custom_minimum_size.y, 52.0)
	var gold := Color(0.85, 0.65, 0.28)
	for z in [["normal", Color(0.36, 0.27, 0.13), gold], ["hover", Color(0.46, 0.35, 0.17), Color(1.0, 0.86, 0.5)],
			["pressed", Color(0.54, 0.41, 0.2), Color(1.0, 0.9, 0.6)], ["disabled", Color(0.22, 0.2, 0.17), Color(0.45, 0.42, 0.36)]]:
		k.add_theme_stylebox_override(z[0], _leisten_kasten(z[1], z[2], 2))

func _add_action(label: String, cost: float, cb: Callable, fragt: bool = true) -> void:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = label if cost <= 0.0 else "%s  (%s EUR)" % [label, str(int(cost))]
	if cost > 0.0:
		var lbl: String = label
		var ctxt: String = "%d EUR" % int(cost)
		var fragen: Callable = (func(): _confirm_buy(lbl, ctxt, cb)) if fragt else cb
		if _money_ok(cost):
			b.pressed.connect(fragen)
		else:
			_zu_teuer(b, cost, fragen)
	else:
		b.pressed.connect(cb)
	_actions.add_child(b)

# Zimmer-Schluessel eines Objekts: die eigene Id (Wahrzeichen) oder der Gebaeude-Typ (Neubauten)
func _raum_key(o: Dictionary) -> String:
	var t: String = String(o.get("type", ""))   # leer = das Gebaeude gibt es (noch) nicht, etwa kein Labor
	if t in ["", "leer", "baustelle", "abriss"]:
		return ""
	if t in PRIVAT:   # nur dort, wo Max wohnt
		return "wohnzimmer" if String(o["id"]) == _heim_id() else ""
	if String(o["id"]) == MAX_HOME and _heim_id() != MAX_HOME:
		return ""
	if brach.bei_brachvogel(String(o["id"])):   # erst nach dem Kauf (Wunsch des Nutzers 1.1.2027)
		return ""
	if String(o["id"]) == "altstadt_r":   # hier mietet Max bei Frau Huber sein Labor
		return "altstadt_r" if lab_untermiete or _huber_frei() else ""
	if MaterialScript.FABRIKEN.has(t):
		return "werkhalle"
	if InteriorScript.has_room(t):
		return t
	if not NEW_BUILDINGS.has(t) and InteriorScript.has_room(String(o["id"])):
		return String(o["id"])
	return ""

# Kann Max in dieses Bauwerk hinein? Sonst laeuft es von allein.
static func _betretbar(t: String) -> bool:
	return MaterialScript.FABRIKEN.has(t) or InteriorScript.has_room(t)

# ---- Eintritt-Knopf ueber dem Dach ----
var _eintritt: Dictionary = {}   # id -> Button
var _eintritt_ebene: Control = null

func _eintritt_knopf(oid: String) -> Button:
	var b: Button = preload("res://scripts/TuerKnopf.gd").new()
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = "Hineingehen"
	b.add_theme_font_size_override("font_size", 16)
	b.custom_minimum_size = Vector2(34, 34)   # klein und rund, nur das Zeichen
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if oid in ["werkzeugladen", "greissler"]:   # die zwei Laeden zeigen ihr eigenes Zeichen
		b.set_meta("laden", true)
	_eintritt_farbe(b, "grau")
	b.draw.connect(_zeichne_eintritt.bind(b, oid))
	b.pressed.connect(func():
		var o: Dictionary = _find(oid)
		if not o.is_empty() and not _walking:
			_current = o
			_enter())
	_eintritt_ebene.add_child(b)
	return b


# art: "rot" (Max' Buero, nur eines), "gruen" (gehoert Max), "grau" (gehoert anderen)
func _eintritt_farbe(b: Button, art: String) -> void:
	var farben: Array = {"rot": [Color(0.78, 0.16, 0.12), Color(0.92, 0.28, 0.2), Color(0.58, 0.1, 0.08)],
		"gruen": [Color(0.2, 0.55, 0.28), Color(0.3, 0.72, 0.38), Color(0.14, 0.4, 0.2)],
		"grau": [Color(0.42, 0.44, 0.46), Color(0.55, 0.57, 0.6), Color(0.3, 0.31, 0.33)]}[art]
	if b.has_meta("laden") and art == "grau":   # hell, sonst sieht man den grauen Einkaufswagen nicht
		farben = [Color(0.96, 0.93, 0.85), Color(1.0, 0.98, 0.93), Color(0.82, 0.79, 0.7)]
	for i in 3:
		if not b.has_meta("laden"):   # alle aus einem Bild, dann zeichnet die Grafikkarte sie auf einmal (tools/tuerknopf.py)
			var sb := StyleBoxTexture.new()
			sb.texture = TUERKNOPF
			sb.region_rect = Rect2(13 + i * 128, 13 + ["rot", "gruen", "grau"].find(art) * 128, 102, 102)
			b.add_theme_stylebox_override(["normal", "hover", "pressed"][i], sb)
			continue
		var st := StyleBoxFlat.new()
		st.bg_color = farben[i]
		st.border_color = Color(1.0, 0.79, 0.23)
		st.set_border_width_all(2)
		st.set_corner_radius_all(17)
		b.add_theme_stylebox_override(["normal", "hover", "pressed"][i], st)
	b.set_meta("farbe", art)

# Eigenes Zeichen: weisser Pfeil, der in eine offene Tuer zeigt (beim Laden bleibt der Einkaufswagen)
func _zeichne_eintritt(b: Button, oid: String) -> void:
	if _walking and oid == _geht_zu:
		_zeichne_kreis(b)

const TUERKNOPF := preload("res://assets/items/_tuerknopf.png")

# Hier wird gerade gearbeitet: ein kleiner Kreis laeuft innen am Rand. Er wird einmal gezeichnet und nur gedreht.
func _arbeit_kreis(b: Button) -> Node2D:
	if b.has_meta("kreis"):
		return b.get_meta("kreis")
	var n := Node2D.new()
	n.draw.connect(func():
		var r: float = minf(b.size.x, b.size.y) / 2.0 - 5.5
		n.draw_arc(Vector2.ZERO, r, 0.0, 2.2, 18, Color(1.0, 1.0, 1.0, 0.85), 2.5, true)
		n.draw_circle(Vector2.from_angle(2.2) * r, 3.2, Color(1.0, 0.9, 0.3)))
	n.position = b.size / 2.0
	b.resized.connect(func():
		n.position = b.size / 2.0
		n.queue_redraw())
	b.add_child(n)
	b.set_meta("kreis", n)
	return n

# Laufender Kreis: drei Boegen drehen sich um den Knopf, solange Max kommt
func _zeichne_kreis(b: Button) -> void:
	var m: Vector2 = b.size / 2.0
	var zeit: float = Time.get_ticks_msec() / 1000.0
	var r: float = 25.0 + 2.0 * sin(zeit * 6.0)
	for i in 3:
		var von: float = zeit * 4.0 + i * TAU / 3.0
		b.draw_arc(m, r, von, von + 1.4, 16, Color(0.2, 0.13, 0.02), 7.0, true)
		b.draw_arc(m, r, von, von + 1.4, 16, Color(1.0, 0.85, 0.2), 4.0, true)

func _kreis_auffrischen() -> void:
	if not (_walking or _kreis_an):
		return
	_kreis_an = _walking   # nach der Ankunft noch einmal zeichnen, dann ist der Kreis weg
	if _eintritt.has(_geht_zu):
		(_eintritt[_geht_zu] as Button).queue_redraw()

# Welche Knoepfe es gibt und ihre Farbe viermal je Sekunde, dazwischen wandern sie nur mit der Karte mit
var _eintritt_an: Array = []   # [Haus, Knopf, wird dort gearbeitet?, Versatz nach oben]
var _eintritt_zeit := 0
const EINTRITT_MASS := 1.0    # Groesse des Knopfs je Zoom der Karte
const EINTRITT_KLEIN := 0.4
var _eintritt_stand := []

func _eintritt_auffrischen() -> void:
	var stand := [_plan_mode, _spiel_an(), objs.size()]
	if stand != _eintritt_stand or Time.get_ticks_msec() >= _eintritt_zeit:
		_eintritt_stand = stand
		_eintritt_zeit = Time.get_ticks_msec() + 250
		_eintritt_neu()
	var schirm: Rect2 = Rect2(Vector2.ZERO, _area.size).grow(60.0)
	# Weit herausgezoomt sind die Knoepfe klein, nah dran so gross wie frueher (Wunsch des Nutzers 1.1.2027).
	# Nur Max' Buero (rot) und das Ziel, zu dem er gerade geht, bleiben etwas groesser.
	var klein: float = clampf(_welt.scale.x * EINTRITT_MASS, EINTRITT_KLEIN, 1.0)
	for e in _eintritt_an:
		var b: Button = e[1]
		var p: Vector2 = _welt.dach_punkt(e[0]["id"])
		if p == Vector2.INF:   # Haus ohne Bild: ueber der Mitte des Grundstuecks
			var r: Rect2 = e[0]["rect"]
			p = _offset + (r.position + Vector2(r.size.x * 0.5, r.size.y * 0.25)) * _scale
		b.visible = schirm.has_point(p)
		if b.visible:
			var mass: float = maxf(klein, 0.6) if b.get_meta("farbe", "") == "rot" or (_walking and _geht_zu == e[0]["id"]) else klein
			b.pivot_offset = b.size / 2.0
			b.scale = Vector2.ONE * mass
			b.position = p - b.size / 2.0 - Vector2(0, b.size.y * (0.5 + 0.5 * mass) if e[3] else 0.0)
			if e[2]:
				(b.get_meta("kreis") as Node2D).rotation = Time.get_ticks_msec() / 1000.0 * 3.0   # der kleine Kreis dreht sich

func _eintritt_neu() -> void:
	_eintritt_an = []
	if _eintritt_ebene == null:
		_eintritt_ebene = Control.new()
		_eintritt_ebene.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_area.add_child(_eintritt_ebene)
		_area.move_child(_eintritt_ebene, _karten_ebene.get_index() + 1)   # ueber der Karte, unter den Menues
	var da: Dictionary = {}
	var erf: String = _erfind_ort()
	var heim: String = _heim_id()
	var buero: String = _buero_id()
	for o in objs:
		var oid: String = o["id"]
		var raum: String = _raum_key(o)
		if raum == "" or _plan_mode or _spiel_an() or not _angebunden(oid):
			continue
		if not _eintritt.has(oid):
			_eintritt[oid] = _eintritt_knopf(oid)
		var b: Button = _eintritt[oid]
		# Rot ist immer nur eine Tuer: Max' aktuelles Buero (Wunsch des Nutzers 25.12.2026), gruen alles andere,
		# was Max gehoert, grau alles, was anderen gehoert
		var art: String = "grau"
		if oid == buero:
			art = "rot"
		elif o["owner"] == "player" or oid == heim:
			art = "gruen"
		if b.get_meta("farbe", "") != art:
			_eintritt_farbe(b, art)
		var arbeit: bool = _arbeitet_hier(o, erf, heim)
		if bool(b.get_meta("arbeit", false)) != arbeit:
			b.set_meta("arbeit", arbeit)
			_arbeit_kreis(b).visible = arbeit
			b.queue_redraw()
		var zeichen: String = {"werkzeugladen": "🛒", "greissler": "🍎"}.get(raum, "")
		if b.text != zeichen:
			b.text = zeichen
			b.reset_size()
		_eintritt_an.append([o, b, arbeit, oid == heim or oid == "werkzeugladen"])   # die Schilder "Max" und "Werkzeug-Laden" bleiben frei
		da[oid] = true
	for oid in _eintritt:
		if not da.has(oid):
			(_eintritt[oid] as Button).visible = false

# Wird in diesem Gebaeude gerade etwas gebaut, umgebaut, hergestellt oder erfunden? (Wunsch des Nutzers 22.12.2026)
func _arbeitet_hier(o: Dictionary, erf: String, heim: String) -> bool:
	var oid: String = o["id"]
	if float(o.get("bau_left", 0.0)) > 0.0 or _im_umbau(o) or filt.baut(o):
		return true
	for a in prod.auftraege:
		if a["werk"] == oid or (o["owner"] == "player" and a["werk"] == o["type"]):
			return true
	if oid == erf and (not _pending.is_empty() or _lab_left > 0.0):
		return true
	if oid == heim and not ideen.laufend().is_empty():
		return true
	return false

# Warnzeichen: hierher fuehrt kein Weg
func _weg_warnung(ring: Control, o: Dictionary) -> void:
	var f: float = float(o["groesse"]) / float(int(o["groesse"]) + _tiefe(o))
	var h: float = clampf(ring.size.x * 0.25, 26.0, 48.0)   # groesser (Wunsch des Nutzers 24.12.2026)
	var m := Vector2(ring.size.x * f, ring.size.y - h * 0.75)
	var drei := PackedVector2Array([m + Vector2(0, -h * 0.55), m + Vector2(h * 0.6, h * 0.45), m + Vector2(-h * 0.6, h * 0.45)])
	ring.draw_colored_polygon(drei, Color(1.0, 0.82, 0.2))
	drei.append(drei[0])
	ring.draw_polyline(drei, Color(0.35, 0.2, 0.05), maxf(1.5, h * 0.08), true)
	ring.draw_line(m + Vector2(0, -h * 0.2), m + Vector2(0, h * 0.12), Color(0.35, 0.2, 0.05), h * 0.11)
	ring.draw_circle(m + Vector2(0, h * 0.28), h * 0.065, Color(0.35, 0.2, 0.05))

func _build_actions(o: Dictionary) -> void:
	_build_actions_roh(o)
	_aktion_verschieben()   # ganz unten: zuerst kommt das Bauen
	_aendern_block()

# "So entsteht der Strom" bei jedem Kraftwerk: Schritt fuer Schritt ins Fenster (Wunsch des Nutzers 2.1.2027)
func _strom_knopf(o: Dictionary) -> void:
	var k: String = StromErklaert.schluessel(String(o["type"]), String(o["id"]))
	if k == "":
		return
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.text = "⚡ So entsteht der Strom"
	b.pressed.connect(func():
		var t: Array = StromErklaert.text(k, preload("res://scripts/Sprache.gd").an)
		_info.text += "\n\n⚡ " + t[0] + "\n" + t[1]
		b.visible = false
		call_deferred("_place_popup"))
	_actions.add_child(b)

func _build_actions_roh(o: Dictionary) -> void:
	_welt._rechne_zufahrten()
	_zeige_tuer(o)
	_strom_knopf(o)
	if o["id"] == "altstadt_r" and _besuche.has("altstadt_r"):   # das fruehere Labor bei Frau Huber
		_umzug_hinweis(o)
	if not _angebunden(String(o["id"])):
		_info.text += "\n\n" + WEG_HINWEIS
		_add_action("🛣️ Straße bauen", 0.0, _plan_oeffne.bind("strasse"))
		_add_action("🥾 Weg zur Straße bauen (40 € je Kachel)", 0.0, func():
			var n: int = _weg_automatisch(o, 40.0)
			if n < 0:
				_show_toast("Zur nächsten Straße ist es zu weit oder etwas ist im Weg. Verschieb das Gebäude näher an eine Straße.")
			elif n > 0:
				_show_toast("Ein kleiner Weg (%d Kacheln) führt jetzt zur Straße." % n)
				_refresh_all())
		_add_action("🥾 Kleinen Weg selbst malen", 0.0, _plan_oeffne.bind("pfad"))
	if o["type"] == "forschungshalle" and o["owner"] == "player":
		_personal_aktionen()
	if o["type"] == steg.TYP and o["owner"] == "player":
		steg.aktionen()
	if o["type"] in turbine.WASSER and o["owner"] == "player":
		if turbine.preis_satz() != "":
			_info.text += "\n\n" + turbine.preis_satz()
		if turbine.kann_reden():
			_add_action(turbine.knopf()[0], 0.0, turbine.knopf()[1])
	if o["id"] == bahnstrom.ID:
		bahnstrom.aktionen()
		_gleich_kaufen_knopf(o)
		return
	if o["id"] == kohle.ID:
		kohle.aktionen()
		_gleich_kaufen_knopf(o)
		return
	for e in filt.einbau:
		if filt.werk_obj(e["werk"]).get("id", "") == o["id"]:
			_info.text += "\n\n👷 %s wird eingebaut, noch %s." % [filt._name(e["id"]), _tage_text(float(e["rest"]))]
	var werk_t: String = String(o["type"]) if MaterialScript.HERSTELLT.has(o["type"]) else String(o["id"])
	if MaterialScript.HERSTELLT.has(werk_t) and not o["type"] in ["leer", "baustelle", "abriss"]:
		_info.text += "\n\n🏭 Stellt her: %s." % ("Stahl aus Schrott und Kunststoff" if _current.get("name", "") == buerger.WERK_NAME else MaterialScript.HERSTELLT[werk_t])
		if prod.WERKE.has(werk_t) and werk_t != "fabrik":
			_info.text += " Hier kannst du auch deine Erfindungen bauen lassen."
	if o["owner"] != "player":
		if _unverkaeuflich(o):
			_info.text += "\n\n🚫 Unverkäuflich: Brachvogel gibt die Alte Fabrik nicht her. Für weniger CO2 kauf die Gewerbehalle oder andere Werke und bau sie sauber um."
		elif o["forsale"]:
			_gleich_kaufen_knopf(o)
			_add_action("🤝 Im Büro verhandeln: %s (%d EUR)" % [_kauf_buero_name(o), int(o["price"])], 0.0, func(): _kauf_im_buero(String(o["id"])))
		else:
			_info.text += "\n\n" + String(o["hint"])
			_altbau_knopf(o)
		if o["type"] == "leer" and _zweck(o) != "":
			_info.text += "\n\n" + _zweck_satz(o)
		if _aus_liste:
			_add_action("↩ Zurück zur Kaufen-Liste", 0.0, func():
				_close()
				_set_cat("kaufen"))
		return
	if o["type"] == "baustelle":
		if _ist_gedaemmt(o):
			_info.text += "\n\n🧱 Handwerker dämmen dieses Haus. Noch %s." % _tage_text(float(o["bau_left"]))
			return
		_info.text += "\n\n🚧 Hier entsteht: %s. Noch %s Bauzeit." % [String(NEW_BUILDINGS[o["bau_t"]][0]), _tage_text(float(o["bau_left"]))]
		return
	if o["type"] == "abriss":
		_info.text += "\n\n🚧 Wird abgerissen. Noch %s." % _tage_text(float(o["bau_left"]))
		return
	if NEW_BUILDINGS.has(o["type"]) and _raum_key(o) == "":
		_info.text += "\n⚙️ Läuft von allein, du musst hier nichts tun."
	elif MaterialScript.FABRIKEN.has(o["type"]):
		var fehlt: String = mat.steht.get(o["id"], "")
		_info.text += "\n\n" + ("⛔ Steht still: Uns fehlt %s. %s" % [mat.name_von(fehlt), mat.wo_text(fehlt)] if fehlt != "" else "✅ Läuft. Braucht jeden Monat %s." % MaterialScript.text_fuer(o["type"]))
		if fehlt != "" and mat.beim_werk(fehlt):   # gleich hinfuehren
			var quelle: Dictionary = _find(String(MaterialScript.SORTEN[fehlt]["quelle"]))
			_add_action("🛒 %s holen: zu %s" % [mat.name_von(fehlt), quelle["name"]], 0.0, func():
				_current = quelle
				_ansehen(quelle["id"]))
	if o["type"] == "leer" and _ist_see(o):
		if _build_ok("badeanstalt"):
			_add_action("🏗️ Badeanstalt bauen", _bau_preis("badeanstalt"), func():
				_bau_wunsch = o["id"]
				_bau_fragen("badeanstalt"), false)
		return
	if o["type"] == "leer" and o["id"] == steg.PLATZ:
		_info.text += "\n\n🚢 Hier kann ein Ausflugsschiff anlegen."
		if _build_ok(steg.TYP):
			_add_action("🏗️ Anlegestelle bauen", _bau_preis(steg.TYP), func():
				_bau_wunsch = o["id"]
				_bau_fragen(steg.TYP), false)
		else:
			_info.text += " Die Anlegestelle gibt es ab %d." % int(BUILD_YEAR[steg.TYP])
		return
	if o["type"] == "leer" and _ist_wehr(String(o["id"])):   # im Fluss: nur Wasserkraft
		_info.text += "\n\n🌊 Dieser Platz liegt mitten im Fluss. Hier darf nur ein Wasserkraftwerk gebaut werden."
		for wk in ["flusskraft", "kleinwasser"]:
			if _build_ok(wk):
				_add_action("🏗️ %s bauen" % NEW_BUILDINGS[wk][0], _bau_preis(wk), func():
					_bau_wunsch = o["id"]
					_bau_fragen(wk), false)
		if not _build_ok("kleinwasser"):
			_info.text += " Das gibt es ab %d." % int(BUILD_YEAR["kleinwasser"])
		return
	if o["type"] == "leer":
		var gt: String = _grund_fuer.get(o["id"], "")
		var gid2: String = o["id"]
		if _zweck(o) != "":
			_info.text += "\n\n" + _zweck_satz(o)
		if gt != "" and _nur_fuer(o, gt):
			gt = ""
		if gt != "" and (not _build_ok(gt) or (not _mehrmals(gt) and not _bau_objekt(gt).is_empty()) or _bau_sperre(gt) != ""):
			gt = ""
		var passt: bool = gt != "" and _plaetze_fuer(gt).any(func(x): return x["id"] == gid2)
		if passt:
			_add_action("🏗️ %s bauen" % NEW_BUILDINGS[gt][0], _bau_preis(gt), func():
				_bau_wunsch = o["id"]
				_bau_fragen(gt), false)
			if _plaetze_fuer(gt).size() > 1:
				_add_action("📍 Anderen Platz wählen", 0.0, _platz_waehlen.bind(gt))
		_add_action("🏗️ Hier bauen" if gt == "" else "🏗️ Etwas anderes bauen", 0.0, _start_new)
		var ziel: int = _bau_g(gt) if gt != "" and not passt else 0
		var gr: Dictionary = _groesser_platz(o, ziel)
		if gr.is_empty() and ziel > 0:
			ziel = 0
			gr = _groesser_platz(o)
		if not gr.is_empty():
			_info.text += "\n\nDas Grundstück ist %dx%d groß. Du kannst das Land daneben dazukaufen, dann passen größere Gebäude darauf." % [int(o["groesse"]), _tiefe(o)]
			_add_action("➕ Nebenan dazukaufen: dann %dx%d%s" % [gr["g"], gr["g"], " für: %s" % NEW_BUILDINGS[gt][0] if ziel > 0 else ""], float(gr["kosten"]), func(): _nebenan_kaufen(gid2, ziel))
		return
	if o["id"] == MAX_HOME:   # nur gemietet: nichts umbauen oder abreissen
		if _heim_id() == MAX_HOME:
			_info.text += "\n\n🏠 Max wohnt hier%s." % (" zur Miete. Er zahlt der Stadt %d € im Monat" % int(MIETE_MONAT) if bude == "miete" else " im eigenen Haus")
			_umzug_hinweis(o)
		elif bude == "gekauft":
			_info.text += "\n\n🔑 Die Bude gehört Max. Studenten wohnen hier und zahlen ihm Miete."
		else:
			if bude == "miete":
				_info.text += "\n\n🏡 Max wohnt jetzt in seinem grünen Haus, zahlt hier aber noch %d € Miete jeden Monat. Kündigen oder kaufen?" % int(MIETE_MONAT)
				_add_action("✂️ Mietvertrag kündigen: spart %d € jeden Monat" % int(MIETE_MONAT), 0.0, _bude_kuendigen)
			else:
				_info.text += "\n\n📄 Der Mietvertrag ist gekündigt. Die Bude gehört der Stadt."
			_add_action("🔑 Gebäude kaufen und an Studenten vermieten", BUDE_PREIS, _bude_kaufen)
		return
	if prod.LAGER.has(o["type"]) and o["owner"] == "player":   # ganz oben: was da liegt und was reserviert ist (Wunsch des Nutzers)
		_info.text = "".join(prod.lager_zeilen(o["type"]).map(func(z): return tr(z) + "\n")) + "\n" + _info.text
	if _im_umbau(o):
		_info.text += "\n\n🔧 %s Noch %s. Das Gebäude läuft solange weiter." % ["Wird auf Stufe %d modernisiert." % (int(o["level"]) + 1) if o["modern"] == "stufe" else "Ein modernes Gebäude entsteht." if String(o["modern"]).begins_with("neu_") else "Wird sauber umgebaut.", _tage_text(float(o["modern_left"]))]
		return
	if prod.AUSBAU.has(o["type"]):
		_info.text += "\n\n🔧 Gleichzeitig gehen %s." % prod.auftraege_text(prod.plaetze(o["type"]))
	if o["type"] in turbine.WASSER:
		_info.text += "\n\n⚡ Turbinen Stufe %d von %d. Jede größere Turbine holt mehr Strom aus demselben Fluss: mehr Geld, mehr sauberer Strom, weniger CO2. Die Fischtreppe bleibt, damit die Fische vorbeikommen." % [int(o["level"]), MAX_LEVEL]
	if o["type"] in ["forschungshalle", "maxlabor"] and o["owner"] == "player":   # Labor-Stufe und Mitarbeiter gleich hier (Wunsch des Nutzers)
		if _lab_left > 0.0:
			_info.text += "\n\n🔬 Labor Stufe %d wird eingerichtet, noch %s." % [lab_level + 1, _tage_text(_lab_left)]
		elif lab_level < 5:
			_add_action(("🛏️ Zimmer bei Frau Huber mieten (Labor 2) · %d €" % int(LAB_COSTS[1])) if lab_level == 1 else ("🔬 Labor Stufe %d einrichten · %d €" % [lab_level + 1, int(LAB_COSTS[lab_level])]), 0.0, _lab_ask)
		_add_action("📢 Mitarbeiter einstellen (%d von %d)" % [mitarbeiter, _halle_plaetze()], 0.0, func():
			_current = o
			_enter())
	treff.aktionen(o)
	if o["type"] == "eautowerk" and o["owner"] == "player" and not o.get("ewerk", false) and _year() >= E_WERK_AB and not _bau_voll():
		_add_action("🔌 Zum E-Auto-Werk umbauen, dauert %s" % _tage_text(_umbau_tage(o, "stufe")), _hauspreis(o) * 0.3, _do_ewerk)
		_add_hinweis("Danach baut das Werk auch E-Autos und E-Busse. Sie haben keinen Auspuff.")
	var nur_umbau: bool = o["type"] in ["industrie", "wohn"]   # Altes zuerst umbauen, erst danach modernisieren (Wunsch des Nutzers 30.12.2026)
	var baubar: bool = int(o["level"]) < _max_stufe(o["type"]) or o["type"] in ["industrie", "wohn"]
	if baubar and _bau_voll():   # steht gleich auf dem Knopf, ein Klick sagt, wann es weitergeht
		_add_action(_bau_voll_knopf(), 0.0, func():
			var oid: String = o["id"]
			_bau_voll_fragen(func(): _ansehen(oid)))
	if (_max_stufe(o["type"]) == 2 or prod.LAGER.has(o["type"])) and int(o["level"]) < _max_stufe(o["type"]) and not _bau_voll():
		_add_action(("🏗️ Dazubauen: %s, dauert %s" if prod.LAGER.has(o["type"]) else "🏗️ Erweitern: %s, dauert %s") % [prod.ausbau_text(o["type"]), _tage_text(_umbau_tage(o, "stufe"))], _hauspreis(o) * 0.3, _do_extend)
	elif int(o["level"]) < _max_stufe(o["type"]) and not nur_umbau and not _bau_voll():
		_add_action("%s (Stufe %d), dauert %s" % ["⚙️ Größere Turbine einbauen" if o["type"] in turbine.WASSER else "Modernisieren", int(o["level"]) + 1, _tage_text(_umbau_tage(o, "stufe"))], _hauspreis(o) * 0.3, _do_extend)
		_add_hinweis(_ausbau_satz(o, "stufe"))
	if (o["type"] == "industrie" or o["type"] == "wohn") and not _bau_voll():
		_add_action("Umbauen (sauber machen), dauert %s" % _tage_text(_umbau_tage(o, "umbau")), _altpreis(o) * 0.5, _do_convert)
		_add_hinweis(_ausbau_satz(o, "umbau"))
	if o["type"] != "denkmal":
		_add_action("🗑️ Abreißen", _hauspreis(o) * 0.1, _do_demolish)

# Altes Labor angetippt: sagen, wo das neue ist
func _umzug_hinweis(o: Dictionary) -> void:
	var satz: String = _labor_umgezogen(String(o["id"]))
	if satz == "" or _nur_anruf():
		return
	_info.text += "\n\n🔬 " + tr(satz.replace("Mein Labor", "Max' Labor"))
	_add_action("🔬 Ins neue Labor gehen", 0.0, func(): _wechsle_haus(null, _buero_id()))

# Kurze Erklaerung unter einem Knopf
func _add_hinweis(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 14)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_actions.add_child(l)

# Was Umbauen oder Modernisieren bei diesem Gebaeude bringt, mit den echten Zahlen (Wunsch des Nutzers 30.12.2026)
func _ausbau_satz(o: Dictionary, art: String) -> String:
	var neu: Dictionary = o.duplicate()
	var co2: float = modern_co2(o["type"])
	if art == "umbau":
		neu["type"] = "umgebaut"
		neu["emission"] = 0.0
		co2 = float(o["emission"]) * (1.0 - UMBAU_REST)
	else:
		neu["level"] = int(o["level"]) + 1
		if float(o["emission"]) > 0.0:
			co2 = minf(float(o["emission"]), maxf(5.0, float(o["emission"]) * 0.1))
	var l: Array = []
	if art == "umbau" and float(o["emission"]) > 0.0:
		l.append("💨 kein Rauch mehr")
	if co2 >= 0.5:
		l.append("🌍 CO2 -%d t" % int(round(co2)))
	var vorher: Array = projekte.geld_monat(o)
	var nachher: Array = projekte.geld_monat(neu)
	var mehr: int = int(round(float(nachher[0]) - float(nachher[1]) - float(vorher[0]) + float(vorher[1])))
	if mehr > 0:
		l.append("💶 +%s € jeden Monat" % projekte.punkte(mehr))
	if WOHNPLAETZE.has(o["type"]):
		l.append("👥 Platz für %d Menschen mehr" % int(_plaetze_in(neu) - _plaetze_in(o)))
	if BauKatalogScript.FREUDE.has(o["type"]):
		l.append("😊 mehr Zufriedenheit")
	var was: String = "Modernisieren: bessere Technik im selben Gebäude."
	if art == "umbau":
		was = "Umbauen: Das alte Haus bekommt Dämmung und eine saubere Heizung. Danach kannst du es modernisieren." if o["type"] == "wohn" else "Umbauen: Aus dem alten Werk wird ein sauberes. Danach kannst du es modernisieren."
	return was + "\n➕ " + " · ".join(l)

# Unten im Gebaeude-Fenster: "Aendern" mit Verschieben und Abreissen nebeneinander (Wunsch des Nutzers 2.1.2027)
func _aendern_block() -> void:
	var l: Array = _actions.get_children().filter(func(c): return c is Button and (c.text.begins_with("✋ Verschieben") or c.text.begins_with("🗑️ Abreißen")))
	if l.is_empty():
		return
	var kopf := Label.new()
	kopf.text = "Ändern"
	kopf.add_theme_color_override("font_color", Color(0.62, 0.86, 0.5))
	_actions.add_child(kopf)
	l.sort_custom(func(a, b): return a.text.begins_with("✋"))
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 6)
	for c in l:
		_actions.remove_child(c)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		reihe.add_child(c)
		if c.text.begins_with("🗑️"):
			_rot_knopf(c)
	_actions.add_child(reihe)

func _aktion_verschieben() -> void:
	if _berg_platz(_current) or _current["id"] == TileWorldScript.Seilbahn.PLATZ:   # liegt fest am Berg
		return
	if not antrag.genehmigt.has(_current["id"]) or _current["owner"] == "player":   # genehmigt ist genau diese Stelle
		if not _ist_gedaemmt(_current):
			_add_action("✋ Verschieben", 0.0, func(): _plan_oeffne("bewegen"); _show_toast("Zieh das Gebäude mit der Maus an die neue Stelle. Wenn du fertig bist, drück oben „Fertig“."))

# Aus dem Lager-Reiter: gleich ins Werk gehen; bei mehreren darf Max waehlen
func _hinein(ids: Array) -> void:
	var gut: Array = ids.filter(func(i): return not _find(String(i)).is_empty())
	if gut.is_empty() or _walking:
		return
	if gut.size() == 1:
		_hinein_eins(String(gut[0]))
		return
	var fenster := PanelContainer.new()
	fenster.z_index = 90
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.12, 0.09, 0.06, 0.98)
	st.border_color = Color(0.85, 0.62, 0.25)
	st.set_border_width_all(3)
	st.set_corner_radius_all(10)
	st.set_content_margin_all(12)
	fenster.add_theme_stylebox_override("panel", st)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	fenster.add_child(vb)
	var t := Label.new()
	t.text = "Wohin geht Max?"
	t.add_theme_font_size_override("font_size", 18)
	vb.add_child(t)
	for i in gut:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		var ob: Dictionary = _find(String(i))
		b.text = String(NEW_BUILDINGS[ob["type"]][0]) if NEW_BUILDINGS.has(ob["type"]) else String(ob["name"])
		var id: String = String(i)
		b.pressed.connect(func():
			fenster.queue_free()
			_hinein_eins(id))
		vb.add_child(b)
	var x := Button.new()
	x.text = "Abbrechen"
	x.focus_mode = Control.FOCUS_NONE
	x.pressed.connect(fenster.queue_free)
	vb.add_child(x)
	_area.add_child(fenster)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	fenster.position = Vector2(vp.x / 2.0 - 160.0, maxf(20.0, vp.y / 2.0 - 120.0))
	fenster.custom_minimum_size.x = 320.0
	fenster_rollbar(fenster, false)

func _hinein_eins(id: String) -> void:
	_close_sel()
	_current = _find(id)
	if _current.is_empty():
		return
	if _raum_key(_current) == "":   # kein Raum: nur hinschauen
		_ansehen(id)
		return
	_enter()

func _enter() -> void:
	if _current.is_empty() or _walking:
		return
	var id: String = String(_current["id"])
	var rk: String = _raum_key(_current)
	if rk == "":
		return
	_walk_max_to(id, func(): _open_room_now(rk))

var _raum_offen = null   # der Raum, in dem Max gerade ist

# Liste fuer 'Was erfinden wir?' in der Bude (auch nach dem Nachdenken neu, sonst fehlen die neuen Ideen)
func _erfind_liste_setzen(room) -> void:
	var il: Array = []
	var ids: Array = _erf_offen()
	# Nicht zu viel auf einmal: hoechstens 10 Ideen, machbare zuerst, dann die naechsten gesperrten
	var machbar: Array = []
	var gesperrt: Array = []
	for pid in ids:
		if _missing(pid).is_empty():
			machbar.append(pid)
		else:
			gesperrt.append(pid)
	var auswahl: Array = machbar + gesperrt
	var offen: Array = ideen.eingefallen()   # was Max eingefallen ist, steht immer dabei
	auswahl = auswahl.slice(0, MAX_IDEEN) + auswahl.slice(MAX_IDEEN).filter(func(p): return p in offen)
	for pid in auswahl:
		il.append([pid, PRODUCTS[pid][0], _inv_tage(pid), _mat_preis(pid), ", ".join(_missing(pid)), int(PRODUCT_YEAR[pid]), _missing_help(pid)])
	room.invent_list = il
	if not _pending.is_empty():
		room.invent_leer = "%s ist gerade in Arbeit. Danach denken wir über das Nächste nach." % PRODUCTS[String(_pending[0])][0]
	elif ideen.darf_denken():
		room.invent_leer = "Ich muss erst nachdenken. Das geht hier in der Bude: „💭 Nachdenken“."
	else:
		room.invent_leer = "Für dieses Jahr haben wir alles erfunden. Mit jedem Jahr kommen neue Möglichkeiten."
	room.invent_extra = []
	if "minirecycling" in ideen.offene():
		room.invent_extra.append(["♻️ Mini-Recycling-Station · bauen, %d € einmalig" % int(_bau_preis("minirecycling")), "Die Mini-Recycling-Station erfindet man nicht, man baut sie: Kaufe ein Grundstück und wähle unter „Bauen & Kaufen“ die Mini-Recycling-Station. Danach lohnen sich Container für Altglas und Altpapier."])

func _open_room_now(id: String) -> void:
	var room = InteriorScript.new()
	_raum_offen = room
	room.lab_level = lab_level
	room.umgezogen = _labor_umgezogen()
	room.chef = _chef()
	room.max_bild = _max_bild()
	room.max_lauf = _max_lauf_muster()
	room.jahr = _year()
	room.villa = String(_find(_heim_id()).get("type", "")) == "maxvilla"
	room.daheim_schirm = _nur_anruf()
	room.anruf = _nur_anruf() and not id in ["altstadt_l", "wohnzimmer", "geheimlabor"]
	room.heim_bild = "wohnzimmer_villa" if room.villa else "altstadt_l" if _heim_id() == MAX_HOME else "wohnzimmer"
	room.lab_title = LAB_NAMES[lab_level] if lab_level > 0 else ""
	var lt: Array = []
	for tid in tools:
		if TOOLS.has(tid):
			lt.append([tid, TOOLS[tid][0], TOOLS[tid][1]])
	room.lab_tools = lt
	room.angebote = _raum_angebote(id)
	room.huber_frei = _huber_frei()
	room.buergermeister = buerger.aktiv()
	room.pleite = buerger.aktiv() and String(_find("fabrik")["owner"]) == "korf"
	if id == "werkhalle" and mat.HERSTELLT.has(_current.get("type", "")):   # jedes Werk zeigt, was es herstellt
		var typ: String = _current["type"]
		room.werk_titel = "%s: %s" % [NEW_BUILDINGS[typ][0], mat.HERSTELLT[typ]]
		var braucht: String = " und ".join(mat.FABRIKEN[typ].map(func(x): return mat.name_von(x)))
		room.werk_satz = "\nHier entstehen %s, sie verkaufen sich von allein. Wir brauchen %s. %s" % [mat.HERSTELLT[typ], braucht, "Deine Solar-Erfindungen kannst du hier bestellen." if prod.WERKE.has(typ) else "Deine Erfindungen bestellst du in der Werkstatt, in den Werken oder in der Montagehalle."]
	if id == "fabrik" or id == "rathaus" or (id == "glashuette" and String(_find(id)["owner"]) == "kristall"):
		room.kauf_liste_cb = func(): return _kauf_liste(id)
		room.kauf_cb = func(pid, mode): return _kauf_handel(pid, mode)
		room.kauf_fokus = _kauf_fokus
		_kauf_fokus = ""
	if id == "rathaus":
		room.problem_cb = auftraege.stadt.problem
		room.entscheid_cb = auftraege.stadt.entscheide
		room.ausschreibung = auftraege.stadt
		room.grund_cb = antrag.eintraege
	if id == "fabrik":
		room.erf_fenster = func(raum): FabrikFenster.new().oeffne(self, raum, "fabrik")
		room.ctx = {"year": _year()}
	if id == "altstadt_l":
		var names_sk: Array = []
		for sid in skills:
			names_sk.append(SKILLS[sid][0])
		var names_ln: Array = []
		for sid in _learning.keys():
			names_ln.append(SKILLS[sid][0])
		var work := ""
		if not _pending.is_empty():
			var p0: String = String(_pending[0])
			work = "%s (%s)." % [PRODUCTS[p0][0], _inv_rest_text(p0)]
			for nr in range(1, mini(_pending.size(), _erf_plaetze())):
				work += " %s (%s)." % [PRODUCTS[String(_pending[nr])][0], _inv_rest_text(String(_pending[nr]))]
		room.ctx = {"year": _year(), "visits": _home_visits, "lab_seen": _home_lab_seen, "working": work, "skills": names_sk, "learning": names_ln}
		_home_visits += 1
		_home_lab_seen = lab_level
		_erfind_liste_setzen(room)
		room.invent_cb = func(pid) -> String:   # "" = Max hat angefangen, sonst der Grund (Max sagt ihn im Raum)
			if pid in _pending:
				return ""
			var miss: Array = _missing(pid)
			if not miss.is_empty():
				return "Uns fehlt noch: %s." % ", ".join(miss)
			var zg: String = _zeit_grund()
			if zg != "":
				return zg
			if _hungrig():
				return _hunger_satz()
			var labor: Dictionary = _find(_erfind_ort())
			if not labor.is_empty() and _raum_key(labor) != id:   # Max hat schon ein besseres Labor
				_erf_wunsch = pid
				return "Das erfinde ich in meinem Labor: %s. Geh dorthin, dort steht es ganz oben." % labor["name"]
			if not _money_ok(_mat_preis(pid)):
				return "Das Material kostet %s €. %s" % [projekte.punkte(_mat_preis(pid)), GeldFehltScript.satz(_mat_preis(pid), float(dash.player_capital) if dash != null else 0.0)]
			_card_invent(pid)
			_erfind_liste_setzen(room)   # damit Max gleich weiss, was in Arbeit ist
			if not (pid in _pending) and not erftest.frei(pid):
				return erftest.warte_satz(pid) if erftest.tage(pid) > 0 else "Zuerst die Fragen zu %s." % PRODUCTS[pid][0]
			return "" if pid in _pending else "Das klappt gerade nicht."
		room.zeit_cb = func(): return _zeit_grund()
	room.werk_z = _werk_zustand(id)
	room.erftest = erftest
	room.besuch = _besuch_merken(id)
	add_child(room)
	room.open_room(id, dash)
	room.closed.connect(_on_room_closed)

# Umgebaut, Filter, wem es gehoert, welches Jahr: danach richten sich die Texte im Raum (WerkTexte.gd)
func _werk_zustand(id: String) -> Dictionary:
	var o: Dictionary = _current if id == "werkhalle" or _find(id).is_empty() else _find(id)
	return {"umgebaut": String(o.get("type", "")) == "umgebaut", "mein": String(o.get("owner", "")) == "player", "jahr": _year(),
		"filter": filt._drin_rauch(id).size(), "plaetze": int(filt.WERKE[id]["plaetze"]) if filt.WERKE.has(id) else 0, "typ": String(o.get("type", "")),
		"sauber": not filt.WERKE.keys().any(func(w): return w != "saegewerk" and filt.staubt(w)) and not filt.staubt("fabrik")}

# Wie oft war Max schon hier, und was ist seitdem neu? (fuer die Begruessung)
func _besuch_merken(id: String) -> Dictionary:
	var stand := {"bau": 0, "land": 0, "erfindung": researched.size(), "werkzeug": tools.size()}
	for o in objs:
		if String(o["owner"]) == "player":
			stand["land"] += 1
			if String(o["type"]) != "leer":
				stand["bau"] += 1
	var alt: Dictionary = _besuche.get(id, {})
	var n: int = int(alt.get("n", 0))
	var neu := ""
	if n > 0:
		for art in ["bau", "land", "erfindung", "werkzeug"]:
			if int(stand[art]) > int(alt["stand"].get(art, 0)):
				neu = art
				break
	_besuche[id] = {"n": n + 1, "stand": stand}
	return {"n": n, "neu": neu}

# Max kommt aus einem Gebaeude: das Fenster des Gebaeudes ist zu, man sieht gleich die Karte
func _on_room_closed() -> void:
	_close()
	_refresh_all()
	if _kauf_neu != "":
		var o: Dictionary = _find(_kauf_neu)
		_kauf_neu = ""
		if not o.is_empty():
			_ansehen(o["id"])
			_show_toast("✅ „%s“ gehört jetzt dir." % o["name"])

func _do_research(pid: String) -> void:
	var d: Array = PRODUCTS[pid]
	var grund: String = _zeit_grund()
	if grund != "":
		_show_popup(grund)
		return
	if not _missing(pid).is_empty():
		return
	if not erftest.frei(pid):
		if _money_ok(_mat_preis(pid)):
			erftest.oeffne(pid, func():
				_do_research(pid)
				_erf_test_zu(pid))
		return
	if not _mat_zahlen(pid):
		return
	_pending.append(pid)
	_inv_left[pid] = float(_inv_hours(pid))
	if dash != null:
		dash.update_dashboard_ui()
	_show_popup("Max erfindet: %s dauert etwa %s. Siehe Tagesplan rechts oben." % [d[0], _tage_kurz(_inv_tage(pid))])

var _nur_wohnen := false   # Filter kam vom gefoerderten Grund

func _start_new() -> void:
	var wunsch: String = _current["id"]
	_close()
	_close_sel()
	_bau_wunsch = wunsch
	if _gefoerdert(_find(wunsch)):   # hier duerfen nur Wohnhaeuser stehen: gleich nur die zeigen
		_bau_filter = "wohnen"
		_nur_wohnen = true
	_hier_vor = true
	_katalog_auf("bauen")

func _pay(cost: float) -> bool:
	if dash == null:
		return true
	if dash.player_capital < cost:
		_geld_fehlt(cost)
		return false
	dash.player_capital -= cost
	return true

func _cut_co2(amount: float) -> void:
	if dash == null:
		return
	var cur: float = dash.current_co2
	if amount >= 0.0:   # Sparen: nie unter den Boden, aber der Boden hebt das CO2 auch nie an
		cur = minf(cur, maxf(_co2_boden(), cur - amount))
	else:
		cur -= amount
	if _year() >= 2030 and cur < CO2_REST_WEG:   # den allerletzten Rest gleichen die CO2-Anlagen aus
		cur = 0.0
	dash.current_co2 = cur
	dash.update_dashboard_ui()

# Weniger als das geht nicht: was Werke noch ausstossen, auch umgebaute (UMBAU_REST)
func _co2_boden() -> float:
	if ziel != null and ziel.aktiv:
		return 0.0
	var n := 0.0
	var senken := 0
	for o in objs:
		n += float(o["emission"])
		if o["type"] == "umgebaut":
			n += float(start_emission.get(o["id"], 0.0)) * UMBAU_REST
		if o["owner"] == "player" and o["type"] in ["co2filter", "co2speicher", "co2fabrik"]:
			senken += 1
	if _year() >= 2030:   # CO2-Anlagen holen den Rest aus der Luft: so kommt die Stadt auf null
		n = maxf(0.0, n * CO2_BODEN_ANTEIL - CO2_SENKE * senken)
		return n
	return n * CO2_BODEN_ANTEIL

func _sync_property(o: Dictionary) -> void:
	if PropertyManager.properties.has(o["id"]):
		PropertyManager.properties[o["id"]]["owner"] = o["owner"]
		PropertyManager.properties[o["id"]]["is_polluting"] = o["emission"] > 0.0

func _do_buy() -> void:
	var cost: float = _current["price"]
	if not _pay(cost):
		return
	_current["owner"] = "player"
	_sync_property(_current)
	_refresh_all()
	if dash != null:
		dash.update_dashboard_ui()
	_show_popup("Gekauft! Jetzt gehoert es dir.")

# Wert eines Grundstuecks samt Gebaeude; jede Ausbaustufe macht es wertvoller
func _wert(o: Dictionary) -> float:
	return float(o["price"]) + _hauspreis(o) * (1.0 + 0.3 * maxi(0, int(o["level"]) - 1)) if NEW_BUILDINGS.has(o["type"]) else float(o["price"])

# Wovon Modernisieren und Abreissen berechnet werden: Baukosten, bei alten Gebaeuden der Kaufpreis
func _hauspreis(o: Dictionary) -> float:
	return float(NEW_BUILDINGS[o["type"]][1]) * treff.wert_mal(o) if NEW_BUILDINGS.has(o["type"]) else _altpreis(o)

# Wohnbloecke sind zum Kaufen dreimal so teuer (WOHN_AUFSCHLAG), Arbeiten daran nicht
const WOHN_AUFSCHLAG := 3.0

func _altpreis(o: Dictionary) -> float:
	return float(o["price"]) / (WOHN_AUFSCHLAG if BEWOHNER_ANTEIL.has(o["id"]) else 1.0)

const MODERN_CO2 := 2.0   # t weniger je Ausbaustufe (saubere Gebaeude)
const MODERN_CO2_WASSER := 3.0   # groessere Turbinen ersetzen mehr Kohlestrom

func modern_co2(typ: String) -> float:
	return MODERN_CO2_WASSER if typ in ["kleinwasser", "flusskraft"] else MODERN_CO2

# Modernisieren und Umbauen brauchen Zeit. Das Gebaeude laeuft dabei weiter, der Vorteil kommt am Ende.
func _umbau_tage(o: Dictionary, art: String) -> float:
	if art == "ewerk":
		art = "stufe"
	if art.begins_with("neu_"):
		return _bau_tage(treff.neu_preis(o)) * filt.zeitfaktor() * laden_art.zeitfaktor()
	var tage: float = maxf(7.0 / ARBEIT_TEMPO, _bau_tage(_hauspreis(o)) * 0.5) if art == "stufe" else maxf(14.0 / ARBEIT_TEMPO, _bau_tage(float(o["price"])))
	return tage * filt.zeitfaktor() * laden_art.zeitfaktor()

func _im_umbau(o: Dictionary) -> bool:
	return float(o.get("modern_left", 0.0)) > 0.0

func _umbau_start(art: String, cost: float) -> void:
	if _im_umbau(_current):
		return
	if _bau_voll():
		_show_toast(_bau_voll_satz())
		return
	if not _pay(cost):
		return
	var tage: float = _umbau_tage(_current, art)
	_current["modern"] = art
	_current["modern_left"] = tage
	_current["modern_ganz"] = tage
	_refresh_all()
	_show_popup("%s Das dauert %s. Das Gebäude läuft solange normal weiter." % ["Die Handwerker sind da und modernisieren." if art == "stufe" else "Der Neubau hat begonnen." if art.begins_with("neu_") else "Der Umbau hat begonnen.", _tage_text(tage)])

# Hallen und Lager lassen sich nur einmal erweitern (Wunsch des Nutzers 29.12.2026), alles andere bis MAX_LEVEL
func _max_stufe(t: String) -> int:
	return 2 if prod.AUSBAU.has(t) else MAX_LEVEL   # Lager: dreimal dazubauen (Wunsch des Nutzers 30.12.2026)

# Halle oder Lager erweitern, direkt vom Gespraech in der Halle aus
func halle_preis(t: String) -> float:
	return _hauspreis(_owned_of_type(t)) * 0.3

func halle_erweitern(t: String) -> String:
	var o: Dictionary = _owned_of_type(t)
	if o.is_empty() or _im_umbau(o) or int(o["level"]) >= _max_stufe(t):
		return "Gerade lässt sich nichts erweitern, Chef."
	if _bau_voll():
		return _bau_voll_satz()
	var preis: float = halle_preis(t)
	if not _money_ok(preis):
		return "Zum Erweitern fehlen dir noch %d Euro." % int(ceil(preis - dash.player_capital))
	if not _pay(preis):
		return "Dafür reicht das Geld nicht."
	var tage: float = _umbau_tage(o, "stufe")
	o["modern"] = "stufe"
	o["modern_left"] = tage
	o["modern_ganz"] = tage
	_refresh_all()
	return "Die Handwerker kommen. Das dauert %s, dann ist die Halle größer." % _tage_text(tage)

func _do_extend() -> void:
	_umbau_start("stufe", _hauspreis(_current) * 0.3)

# Das Hybrid-Werk (ab 2000) wird spaeter zum E-Auto-Werk umgebaut (Wunsch des Nutzers 2.1.2027)
const E_WERK_AB := 2010

func _do_ewerk() -> void:
	_umbau_start("ewerk", _hauspreis(_current) * 0.3)

func _do_convert() -> void:
	_umbau_start("umbau", _altpreis(_current) * 0.5)

const CO2_SENKE := 25.0   # t Rest, die eine CO2-Anlage ab 2030 ausgleicht (Filter, Speicher, Baustoff-Fabrik)
const CO2_BODEN_ANTEIL := 0.75   # die Werke zaehlen 640 t, die Stadt startet bei 565: der Boden muss darunter liegen
const CO2_REST_WEG := 5.0       # ab 2030: unter 5 t gilt als null
const UMBAU_REST := 0.08   # so viel vom alten CO2 bleibt nach dem Umbau (Bau, Transport, Rest)

# Arbeiten an fremden Anlagen sind auch Baustellen mit Zeit, Bauzaun und Staub (Wunsch des Nutzers 27.12.2026):
# Kohlelager, Oberleitung, Solar-Schiff. Die Wirkung kommt erst am Ende: wer.umbau_fertig() macht sie und liefert den Satz.
const EXTRA := {"kohlelager": "kohle", "bahnhof": "bahnstrom", "anlegestelle": "steg"}

func _extra_tage(preis: float) -> float:
	return _bau_tage(preis) * filt.zeitfaktor() * laden_art.zeitfaktor()

func _extra_start(o: Dictionary, preis: float) -> void:
	if o.is_empty() or _im_umbau(o):
		return
	if o["owner"] == "player" and _bau_voll():
		_bau_voll_fragen(_extra_start.bind(o, preis))
		return
	if not _pay(preis):
		return
	o["modern"] = "extra"
	o["modern_left"] = _extra_tage(preis)
	o["modern_ganz"] = o["modern_left"]
	_refresh_all()
	_restzeiten()
	_save_game()
	_show_popup("👷 Die Bauarbeiten haben begonnen. Das dauert %s." % _tage_text(float(o["modern_left"])))

# Kohlelager und Bahnhof kommen erst nach dem Laden auf die Karte: ihre Baustelle geht dann weiter
var _objs_stand: Dictionary = {}

func _umbau_zurueck(o: Dictionary) -> void:
	var s: Dictionary = _objs_stand.get(o["id"], {})
	if String(s.get("modern", "")) == "extra":
		for was in ["modern", "modern_left", "modern_ganz"]:
			o[was] = s[was]
	_objs_stand.erase(o["id"])

func _umbau_fertig(o: Dictionary) -> void:
	if String(o.get("modern", "")) == "extra":
		o["modern"] = ""
		o["modern_left"] = 0.0
		_show_toast(get(EXTRA[o["type"] if o["type"] == "anlegestelle" else o["id"]]).umbau_fertig())
		_place_bau_img(o)
		_restzeiten()
		_zeige_fertig(String(o["id"]))
		if _popup.visible and not _current.is_empty() and _current["id"] == o["id"]:
			_show_popup("")
		return
	var nm: String = String(NEW_BUILDINGS[o["type"]][0]) if NEW_BUILDINGS.has(o["type"]) else String(o["name"])
	var e: float = o["emission"]
	var txt := ""
	if String(o.get("modern", "")) == "ewerk":
		o["ewerk"] = true
		o["name"] = "E-Auto-Werk"
		_sync_property(o)
		txt = "Fertig umgebaut: Aus dem Hybrid-Werk ist das E-Auto-Werk geworden! E-Autos haben keinen Auspuff."
	elif String(o.get("modern", "")).begins_with("neu_"):
		txt = treff.neu_fertig(o)
	elif String(o.get("modern", "stufe")) == "umbau":
		o["emission"] = 0.0
		o["type"] = "umgebaut"
		o["name"] = preload("res://scripts/WerkTexte.gd").NAMEN.get(o["id"], o["name"])
		_cut_co2(e * (1.0 - UMBAU_REST))   # auch ein sauberes Werk stoesst noch etwas CO2 aus
		_sync_property(o)
		var a1: String = _check_awards()
		txt = "%s ist fertig umgebaut! Hier entsteht kein Rauch mehr.%s" % [nm, "\n" + a1 if a1 != "" else ""]
	else:
		o["level"] = mini(MAX_LEVEL, int(o["level"]) + 1)
		var cut: float = modern_co2(o["type"])
		if e > 0.0:
			o["emission"] = maxf(0.0, e - maxf(5.0, e * 0.1))
			cut = e - float(o["emission"])
		_cut_co2(cut)
		txt = "%s ist fertig modernisiert: jetzt Stufe %d! CO2 -%d t." % [nm, int(o["level"]), int(round(cut))]
		if _ki != null:
			_ki.sage("modernisiert", {"gebaeude": nm, "n": int(o["level"])})
	o["modern"] = ""
	o["modern_left"] = 0.0
	buerger.tick()
	_show_toast(txt)
	_zeige_fertig(String(o["id"]))
	if _popup.visible and not _current.is_empty() and _current["id"] == o["id"]:
		_show_popup("")   # offenes Fenster: neue Stufe und Knoepfe zeigen

# So viele ziehen weg, wenn dieses Haus abgerissen wird
func _wohnen_hier(o: Dictionary) -> int:
	if WOHNPLAETZE.has(o["type"]):
		return int(_plaetze_in(o))
	return _bewohner(String(o["id"])) if String(o["type"]) in ["wohn", "umgebaut"] else 0

func _do_demolish() -> void:
	var cost: float = _hauspreis(_current) * 0.1
	if not _pay(cost):
		return
	var leute: int = _wohnen_hier(_current)
	if _current["type"] in PRIVAT and _max_loc == String(_current["id"]):
		_max_loc = MAX_HOME   # zurueck in die Mietwohnung
		for x in objs:   # oder ins andere eigene Haus
			if x["type"] in PRIVAT and x["owner"] == "player" and x["id"] != _current["id"]:
				_max_loc = String(x["id"])
	population = maxf(500.0, population - leute)
	var e: float = _current["emission"]
	var tage: float = _bau_tage(float(_current["price"])) * 0.1
	_current["emission"] = 0.0
	_current["alt_t"] = String(_current["type"])
	_current["type"] = "abriss"
	_current["bau_left"] = tage
	_cut_co2(e)
	_sync_property(_current)
	_refresh_all()
	_show_popup("Der Abriss hat begonnen und dauert %s. Danach ist die Fläche frei für einen Neubau.%s" % [_tage_text(tage), " %d Leute ziehen weg." % leute if leute > 0 else ""])

# Bauzeit in Spieltagen: je teurer, desto laenger. Kleine Kiste 4 Stunden, grosse Fabrik 1 Jahr.
# Abreissen dauert nur ein Zehntel davon. (1 Tag = 10 Arbeitsstunden)
# Baupreis samt Lindners Aufschlag
func _bau_preis(t: String) -> float:
	var aerger: float = 1.0 if t in ["recycling", "muelltrennung"] else filt.preisfaktor()   # Recyclinghof immer 10.000, die grosse Anlage 50.000 (Wunsch des Nutzers), ohne Lindners Aufschlag
	return roundf(_grund_bauwert(t) * aerger * laden_art.preisfaktor() * auftraege.holz_faktor(t))

# Bauen, Umbauen, Labor-Ausbau und Lernen gehen ARBEIT_TEMPO-mal schneller als frueher (Wunsch des Nutzers, 20.12.2026).
# Der Kalender laeuft gleich schnell weiter; Herstellen, Handel und Fabrikarbeit bleiben, wie sie sind.
const ARBEIT_TEMPO := 1.0   # 24.12.2026: wieder 5-mal schneller (Wunsch des Nutzers, vorher 0,4), Erfinden hat ERFIND_TEMPO

# Laengere Bauzeiten ausprobiert und wieder verworfen (Entscheidung des Nutzers 29.12.2026): meist 2 bis 20 Minuten, 1 Tag = 8 s
const BAU_TAGE_MAX := 146.0   # hoechstens ein Fuenftel Jahr (24.12.2026, vorher ein Jahr): grosse Werke und Umbauten sonst bis 2,5 Jahre, die CO2-Ziele kaemen zu spaet (Simulation 23.12.2026)

func _bau_tage(preis: float) -> float:
	return minf(clampf(preis / 250.0, 0.4, 365.0) / ARBEIT_TEMPO, BAU_TAGE_MAX)


# Neubau samt allen Zu- und Abschlaegen
func _neubau_tage(t: String) -> float:
	return _bau_tage(float(NEW_BUILDINGS[t][1])) * filt.zeitfaktor() * laden_art.zeitfaktor()

# Wie _tage_text, bei Monaten steht die Zahl der Tage dabei (fuer den Tagesplan)
func _tage_lang(d: float) -> String:
	if d >= 60.0 and d < 330.0:
		return "%s (%d Tage)" % [_tage_text(d), int(ceil(d))]
	return _tage_text(d)

func _tage_text(d: float) -> String:
	if d < 1.0:
		return "%d Std." % maxi(1, int(ceil(d * ARBEITSTAG)))
	if d <= 1.0:
		return "1 Tag"
	if d < 60.0:
		return "%d Tage" % int(ceil(d))
	if d < 330.0:
		return "%d Monate" % int(round(d / 30.4))
	return "1 Jahr"

# Baustellen und Abriss laufen mit der Zeit
func _baustellen_vor(tage: float) -> void:
	var mat_fertig: Array = []
	var fertig := false
	_job_vor(tage)
	filt.vor(tage)
	_labor_einzug()
	if _lab_left > 0.0:
		_lab_left -= tage
		if _lab_left <= 0.0:
			_lab_left = 0.0
			lab_level += 1
			fertig = true
			_show_toast("%s ist fertig! Jetzt brauchst du noch Skills und Werkzeug (Shop)." % LAB_NAMES[lab_level])
	for o in objs:
		if _im_umbau(o):
			o["modern_left"] = float(o["modern_left"]) - tage
			if not _im_umbau(o):
				_umbau_fertig(o)
				fertig = true
		var t: String = String(o["type"])
		if t != "baustelle" and t != "abriss":
			continue
		o["bau_left"] = float(o.get("bau_left", 1.0)) - tage
		if float(o["bau_left"]) > 0.0:
			continue
		fertig = true
		if t == "abriss":
			var war_bahn: bool = _welt.bahn != null and (o["kachel"].x in range(_welt.bahn.spalte - TileWorldScript.BAHNHOF_LINKS, _welt.bahn.spalte + 1) or o["kachel"].x == _welt.bahn.spalte + 1 and _gleis_doppel(o["kachel"].y, int(o["groesse"])) or _am_fern(o["kachel"]))
			o["type"] = "leer"
			o["level"] = 0
			o["bau_t"] = ""
			if war_bahn:   # der leere Grund liegt wieder neben dem Gleis
				var kb := Vector2i(_gleis_grund_x(o["kachel"].y, int(o["groesse"]), _am_fern(o["kachel"])), o["kachel"].y)
				for gb in [_gleis_g(), int(o["groesse"]), int(o["groesse"]) - 1]:
					if _gleis_frei(kb, gb, String(o["id"])):
						_setze_lage(o, kb, gb)
						_welt.speichern()
						break
			_sync_property(o)
			_show_toast("Abgerissen: %s. Die Fläche ist frei für einen Neubau." % String(o["name"]))
			continue
		var bt: String = String(o.get("bau_t", ""))
		if not NEW_BUILDINGS.has(bt):
			continue
		var d: Array = NEW_BUILDINGS[bt]
		o["type"] = bt
		o["level"] = 1
		o["emission"] = 0.0
		o["bau_t"] = ""
		if bt == "eautowerk":   # ab E_WERK_AB gleich fuer E-Autos gebaut
			o["ewerk"] = _year() >= E_WERK_AB
			o["name"] = "E-Auto-Werk" if o["ewerk"] else "Hybrid-Werk"
		_cut_co2(float(d[2]))
		_sync_property(o)
		if bt in PRIVAT and bude == "miete":
			if _ki != null:
				_ki.zeige("🏡 Max ist umgezogen! Die alte Bude kostet noch %d € jeden Monat. Klick sie an: Du kannst den Mietvertrag kündigen oder das Haus kaufen." % int(MIETE_MONAT))
				_ki.nur_solange(func(): return bude == "miete")
		if bt in PRIVAT and (_max_loc == MAX_HOME or _find(_max_loc).get("type", "") in PRIVAT):   # Max zieht um
			_max_loc = String(o["id"])
			_place_max()
		mat_fertig.append(o)
		_zeige_fertig(String(o["id"]))
		_wohn_arbeit_melden.call_deferred()
		if bt == "forschungszentrum":   # auch laufende Erfindungen gehen schneller
			for p in _inv_left:
				_inv_left[p] = float(_inv_left[p]) * FORSCHUNGSZENTRUM_FAKTOR
		if BauKatalogScript.FELDER.has(bt) and _ki != null and _ki._nachricht == "":
			_ki.zeige("🚜 %s Die Bauern pflegen damit auch die Landschaft: Boden, Hecken und Wiesen halten Wasser fest und geben Tieren ein Zuhause." % BauKatalogScript.NUTZEN[bt])
		var ein: int = _einziehen(o) if WOHNPLAETZE.has(bt) else 0
		_show_toast("%s ist fertig gebaut!%s%s" % [d[0], " CO2 -%d t." % int(d[2]) if float(d[2]) > 0.0 else "", " Platz für %d Menschen, %d ziehen gleich ein." % [WOHNPLAETZE[bt], ein] if WOHNPLAETZE.has(bt) else (" 😊 Die Leute freuen sich!" if BauKatalogScript.FREUDE.has(bt) else "")])
		if _ki != null:
			_ki.sage("gebaut", {"gebaeude": d[0]})
			if bt in ["minirecycling", "recycling"]:
				_ki_container()
			elif bt == "badeanstalt":
				_ki.zeige("🏊 Die Badeanstalt ist offen, jetzt kommen die Badegäste! Bitte nur am Strand und am Steg ins Wasser gehen: Im Schilf brüten Vögel.")
	# Aufsteller-Kisten: aufbauen dauert 4 Stunden
	for i in range(_box_bau.size() - 1, -1, -1):
		_box_bau[i][1] = float(_box_bau[i][1]) - tage
		if float(_box_bau[i][1]) <= 0.0:
			var bid: String = _box_bau[i][0]
			_box_bau.remove_at(i)
			_show_toast("%s: aufgebaut%s" % [_aufsteller_name(bid), " und spart jetzt CO2 und Restmüll." if CONTAINER.has(bid) else " und bringt jetzt Miete."])
	if fertig:
		_teilung_pruefen()
		for o in mat_fertig:
			mat.fabrik_fertig(o)
		_refresh_all()

func _do_new(t: String) -> void:
	var d: Array = NEW_BUILDINGS[t]
	var preis: float = _bau_preis(t)
	if _bau_voll():
		_show_toast(_bau_voll_satz())
		return
	if mat.bau_fehlt(t) != "":
		_mat_wunsch = t   # im Werk steht dann die Bestellung fuer diesen Bau
		if not _mat_vertrag_bestellen(t):
			_show_toast(mat.bau_meldung(t, mat.bau_fehlt(t)))
		return
	if _am_altbau(t) and not _current in _altbauten():   # nie als eigenes Haus auf einen Grund
		_current = _altbauten()[0]
	var altbau: bool = _am_altbau(t)
	if not _pay(preis):
		return
	mat.bau_verbrauchen(t)
	auftraege.holz_weg(t)
	var yrs: float = _neubau_tage(t)
	var rest: int = 0
	if altbau:
		_current["owner"] = "player"
	elif not _gleis_anlegen(_current, t):
		rest = _teile_grundstueck(_current, _bau_g(t))
	_current["type"] = "baustelle"
	_current["bau_t"] = t
	_current["look"] = _haus_look if t == "einfamilienhaus" else ""
	_current["bau_left"] = yrs
	_current["bau_ganz"] = yrs   # ganze Bauzeit: daran waechst das Haus von unten nach oben
	if _bau_ziel == t:
		_bau_ziel = ""
	_current["level"] = 0
	_current["emission"] = 0.0
	_sync_property(_current)
	_refresh_all()
	var folge: String = "danach steht das Gebäude" + (" und senkt das CO2 um %d t" % int(d[2]) if float(d[2]) > 0.0 else "")
	if rest > 0:
		folge += ". Auf dem Grundstück ist noch Platz für %s" % ("ein weiteres Gebäude" if rest == 1 else "weitere Gebäude")
	if altbau:
		_show_popup("👷 Die Handwerker dämmen jetzt das alte Haus. Bezahlt: %d EUR. Das dauert %s, danach sinkt das CO2 um %d t." % [int(preis), _tage_text(yrs), int(d[2])])
		return
	_show_popup("Baustelle eröffnet: %s. Bezahlt: %d EUR. Die Bauzeit beträgt %s, %s." % [d[0], int(preis), _tage_text(yrs), folge])

func _advance_construction() -> String:
	return ""   # Baustellen laufen jetzt in _baustellen_vor()

# Ab 2000 wird die Wiese schoener: 30 % ab den 2000ern, dann 50, 70 und 90 %. Wirklich kommt es erst bei sauberer Luft (Dunst und verdorrtes Gras gehen vor).
func _gruen_anteil() -> float:
	if _year() >= 2020:   # alle Wiesen gruen, der Fluss blau (Wunsch des Nutzers)
		return 1.0
	return clampf(0.3 + 0.2 * float((_year() - 2000) / 10), 0.0, 0.9) if _year() >= 2000 else 0.0

func _on_co2_changed(_co2: float) -> void:
	var smog: float = klima.smog()   # Dunst kommt vom Schmutz in der Luft, nicht vom unsichtbaren CO2
	var k: float = clampf(smog, 0.0, 1.0)
	_rauch_staerke = k
	_welt.setze_grenze(_year())
	_welt.setze_luft(smog)
	_welt.setze_gruen(_gruen_anteil())
	_welt.setze_randbaeume(_year())
	_welt.setze_radwege(_year(), _radweg_orte(), _rad_ab())
	_welt.setze_asphalt(auftraege.stadt.belag() if auftraege != null else 0.0)   # gleich beim Start, sonst zeichnet sich der ganze Boden spaeter noch einmal (ca. 0,5 s)
	_dunstschleier()
	if _ki != null:
		if k >= 0.9 and not _ki_smog_gemeldet:
			_ki_smog_gemeldet = true
			_ki.sage("smog_hoch")
		elif k < 0.8:
			_ki_smog_gemeldet = false
	for s in _welt.rauch_nodes:
		s.intensity = k * float(s.get_meta("faktor", 1.0))

func _konto_loeschen() -> void:
	if not await NetworkManager.konto_loeschen():
		_show_toast("Löschen hat nicht geklappt. Prüfe dein Internet und versuche es noch einmal.")
		return
	# Alles weg: auch der Stand auf diesem Geraet, danach zurueck zur Anmeldung (Wunsch des Nutzers 22.12.2026)
	_no_save = true
	for pfad in [SAVE_PATH, "user://karte.save"]:
		if FileAccess.file_exists(pfad):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(pfad))
	ResetManager.reset_alles()
	Stadt.setze(Stadt.STANDARD)
	get_tree().change_scene_to_file("res://scenes/MainScreen.tscn")
