extends RefCounted
# Max plant ab 1990 den Strom fuer die Bahn: Oberleitung statt Diesellok. Klick auf den alten Bahnhof.
# Ein E-Zug hat keinen Auspuff. Wie viel CO2 er spart, haengt davon ab, wie sauber der Strom ist.

const ID := "bahnhof"
const AB := 1990
const PREIS := 40000.0       # einmalig
const MIETE := 400.0         # so viel zahlt die Bahn jeden Monat fuer den Strom
const CO2_MIN := 6.0         # t CO2 im Jahr mit Kohlestrom
const CO2_MEHR := 14.0       # dazu bei ganz sauberem Strom
const HINWEIS := "Der alte Bahnhof. Hier halten die Züge."

var map                      # BuildingMap
var elektrisch: bool = false

func _init(karte = null) -> void:
	map = karte

func co2_spart() -> float:
	return CO2_MIN + CO2_MEHR * float(map.klima.wert("strom")) / 100.0 if elektrisch else 0.0

func geld_monat() -> float:
	return MIETE if elektrisch else 0.0

func anlegen() -> void:
	if not map._find(ID).is_empty() or map._welt.bahn == null:
		return
	var k: Vector2i = map._welt.bahn.bahnhof
	var o := {"id": ID, "name": "Alter Bahnhof", "kachel": k, "groesse": 4, "rect": Rect2(), "owner": "city", "type": "denkmal", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": HINWEIS, "art_name": "Bahnhof"}
	map.objs.append(o)
	map._objekt_ui(o)   # nur anklickbar, das Bild zeichnet Bahn.gd
	for st in ["normal", "hover", "pressed", "focus"]:   # sonst grauer Kasten ueber dem Bild
		map._buttons[ID].add_theme_stylebox_override(st, StyleBoxEmpty.new())
	map._layout()
	map._umbau_zurueck(o)

func aktionen() -> void:
	var zahl := func(n: float) -> String: return String.num(n, 0)
	map._info.text += "\n\n" + HINWEIS
	if elektrisch:
		map._info.text += "\n\n⚡ Elektrisch! Die Bahn zahlt dir jeden Monat %d €.\n🌍 Gespart: %s t CO2 im Jahr. Mit mehr sauberem Strom wird es noch mehr." % [int(MIETE), zahl.call(co2_spart())]
		return
	if map._im_umbau(map._find(ID)):
		map._info.text += "\n\n👷 Die Oberleitung wird gebaut. Noch %s, solange fährt die Diesellok." % map._tage_text(float(map._find(ID)["modern_left"]))
		return
	map._info.text += "\n\n🛢️ Hier fährt noch die Diesellok: Ruß und CO2 aus dem Auspuff."
	if map._year() < AB:
		map._info.text += "\n\n🔒 Ab %d kannst du den Strom für die Bahn planen." % AB
		return
	var preis: float = roundf(PREIS * map.filt.preisfaktor())
	var jetzt: float = CO2_MIN + CO2_MEHR * float(map.klima.wert("strom")) / 100.0
	map._info.text += "\n\n📋 Plan: Oberleitung bauen\n💶 Kosten: einmalig %d €\n💰 Nutzen: jeden Monat %d € von der Bahn, nach gut %d Jahren ist alles bezahlt\n🌍 Jetzt %s t CO2 weniger im Jahr, mit sauberem Strom bis %s t" % [int(preis), int(MIETE), int(floor(preis / MIETE / 12.0)), zahl.call(jetzt), zahl.call(CO2_MIN + CO2_MEHR)]
	map._add_action("%s, dauert %s" % ["⚡ Oberleitung bauen", map._tage_text(map._extra_tage(preis))], preis, _bauen)

func _bauen() -> void:
	if not elektrisch and map._year() >= AB:
		map._extra_start(map._find(ID), roundf(PREIS * map.filt.preisfaktor()))

func umbau_fertig() -> String:
	elektrisch = true
	if map._welt.bahn != null:
		map._welt.bahn.elektrifiziert()
	map._save_game.call_deferred()
	return "⚡ Ab jetzt fährt hier der E-Zug."
