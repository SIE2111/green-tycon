extends RefCounted
# Oberleitung statt Diesellok: seit 30.12.2026 das Stadt-Projekt "bahn" ab 1995 (Ja des Nutzers; StadtProjekte.gd). Vorher
# kaufte Max sie ab 1990 selbst am Bahnhof: Solche Staende behalten sie samt dem Geld der Bahn (selbst()).
# Ein E-Zug hat keinen Auspuff. Wie viel CO2 er spart, haengt davon ab, wie sauber der Strom ist.

const ID := "bahnhof"
const MIETE := 400.0         # so viel zahlt die Bahn jeden Monat fuer den Strom, wenn Max selbst gebaut hat
const CO2_MIN := 6.0         # t CO2 im Jahr mit Kohlestrom
const CO2_MEHR := 14.0       # dazu bei ganz sauberem Strom
const HINWEIS := "Der alte Bahnhof. Hier halten die Züge."

var map                      # BuildingMap
var elektrisch: bool = false

func _init(karte = null) -> void:
	map = karte

# Hat Max sie selbst bezahlt (oder baut sie gerade)? Nur in Staenden von vor dem 30.12.2026
func selbst() -> bool:
	return (elektrisch or map._im_umbau(map._find(ID))) and not map.auftraege.stadt.stand.has("bahn")

func co2_spart() -> float:
	return (CO2_MIN + CO2_MEHR * float(map.klima.wert("strom")) / 100.0) * map.auftraege.stadt.anteil("bahn") if elektrisch else 0.0

func geld_monat() -> float:
	return MIETE if elektrisch and selbst() else 0.0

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
		map._info.text += ("\n\n⚡ Elektrisch! Die Bahn zahlt dir jeden Monat %d €." % int(MIETE) if selbst() else "\n\n⚡ Elektrisch! Hier fahren jetzt E-Züge.") + "\n🌍 Gespart: %s t CO2 im Jahr. Mit mehr sauberem Strom wird es noch mehr." % zahl.call(co2_spart())
		return
	if map._im_umbau(map._find(ID)):
		map._info.text += "\n\n👷 Die Oberleitung wird gebaut. Noch %s, solange fährt die Diesellok." % map._tage_text(float(map._find(ID)["modern_left"]))
		return
	map._info.text += "\n\n🛢️ Hier fährt noch die Diesellok: Ruß und CO2 aus dem Auspuff."
	var stadt = map.auftraege.stadt
	var p: Dictionary = stadt.eintrag("bahn")
	if stadt.aktiv == "bahn" or stadt.fremd == "bahn":
		map._info.text += "\n\n👷 Stadt-Projekt: Die Oberleitung wächst am Gleis entlang, Monat %d von %d." % [int(stadt.stand.get("bahn", 0)), stadt.MONATE]
		return
	if map._year() < int(p["ab"]):
		map._info.text += "\n\n📋 Ab %d wird daraus ein Stadt-Projekt: Oberleitung bauen. Du zahlst nichts und bekommst ein Jahr lang %s € jeden Monat." % [int(p["ab"]), map.projekte.punkte(p["geld"])]
		return
	map._info.text += "\n\n📋 Stadt-Projekt: Oberleitung bauen. Du zahlst nichts und bekommst ein Jahr lang %s € jeden Monat." % map.projekte.punkte(p["geld"])
	if String(stadt.naechstes().get("id", "")) != "bahn":   # immer nur ein Projekt zur Zeit
		map._info.text += "\n\n⏳ Vorher ist noch dran: %s." % map.tr(stadt.naechstes()["name"])
	map._add_action("📋 Zum Auftragsbrett", 0.0, map.auftraege.oeffne)

func umbau_fertig() -> String:
	if elektrisch:
		return ""
	elektrisch = true
	if map._welt.bahn != null:
		map._welt.bahn.elektrifiziert()
	map._save_game.call_deferred()
	return "⚡ Ab jetzt fährt hier der E-Zug."
