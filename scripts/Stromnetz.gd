extends RefCounted
# Stromnetz von Hand (Wunsch des Nutzers 1.1.2027): weitere Umspannstationen, Holzmasten und Hochspannungsmasten aufstellen,
# verschieben und entfernen. Gezeichnet und verbunden wird in Stromleitung.gd, gespeichert in welt.stromnetz (karte.save):
# "stationen": null (die Stadt sucht den Platz) oder Liste von Kacheln, die erste ist die grosse; "masten": Kachel -> Art;
# "weg": Kacheln, auf denen Max einen Mast der Stadt entfernt hat. Nur Schmuck.

const LEER := {"stationen": null, "masten": {}, "weg": {}}
const PREIS := {"station": 5000, "holz": 100, "mast": 500}
const WERKZEUG := {"umspann": "station", "holzmast": "holz", "strommast": "mast"}
const NAME := {"station": "🔌 Umspannstation", "holz": "⚡ Strommast aus Holz", "mast": "⚡ Hochspannungsmast"}
const TEXT := {
	"station": "Hier wird die hohe Spannung der Kraftwerke kleiner gemacht, damit der Strom in die Häuser passt.",
	"holz": "Über die Holzmasten kommt der Strom mit kleinerer Spannung zu den Häusern.",
	"mast": "Hochspannung bringt viel Strom weit weg. Je höher die Spannung, desto weniger geht unterwegs als Wärme verloren."}

var map

func _init(m) -> void:
	map = m

func _d() -> Dictionary:
	return map._welt.stromnetz

func _vor(preis: float) -> bool:
	if preis > 0.0 and not map._money_ok(preis):
		map._geld_fehlt(preis)
		map._plan_painting = false
		return false
	if map._plan_mode:
		map._schritt_merken()
		map._schritt_getan = true
	return true

func _nach(preis: float, satz: String) -> void:
	map._info_zu()
	if preis > 0.0:
		if map._plan_mode:
			map._plan_bezahlen(preis)
		else:
			map._pay(preis)
	map._strom_anschliessen()
	if map._welt.strom != null:
		map._welt.strom.neu()
	map._welt.speichern()
	map._show_toast(satz)

# Die Stationen, wie sie jetzt stehen; ab der ersten Aenderung merkt sie sich Max' Karte
func _stationen() -> Array:
	if _d()["stationen"] == null:
		var s = map._welt.strom
		_d()["stationen"] = [] if s == null else s.stationen.duplicate()
	return _d()["stationen"]

func setzen(werkzeug: String, k: Vector2i) -> void:
	var art: String = WERKZEUG[werkzeug]
	if not _platz(art, k, -1):
		return
	var preis: float = PREIS[art]
	if not _vor(preis):
		return
	if art == "station":
		_stationen().append(k)
		_nach(preis, "🔌 Die Umspannstation steht und hängt am Netz.")
	else:
		_d()["masten"][k] = art
		_d()["weg"].erase(k)
		_nach(preis, "⚡ Der Mast steht. Er verbindet sich mit dem nächsten, wenn er höchstens 9 Felder entfernt ist.")

func _platz(art: String, k: Vector2i, ohne: int) -> bool:
	var g: int = 3 if art == "station" else 1
	var s = map._welt.strom
	if s == null:
		s = map._strom_neu()
	if s.ist_frei(k, g, ohne):
		return true
	map._show_toast("Hier ist kein Platz. Such eine freie Wiese." if g == 1 else "Die Umspannstation braucht 3 mal 3 Felder freie Wiese.")
	map._plan_painting = false
	return false

func fenster(i: int, pos: Vector2) -> void:
	var t: Array = map._welt.strom.teile[i]
	map._info_zeigen(NAME[t[0]], TEXT[t[0]], knoepfe(i), pos)

func knoepfe(i: int) -> Array:
	var art: String = map._welt.strom.teile[i][0]
	var l: Array = []
	for w in ["holzmast", "strommast", "umspann"]:
		if WERKZEUG[w] == art:
			l.append([map.tr({"station": "➕ Noch eine Umspannstation", "holz": "➕ Mast aufstellen", "mast": "➕ Mast aufstellen"}[art]) + " (%s €)" % map.projekte.punkte(PREIS[art]), func(): map._info_zu(); map._plan_oeffne(w); map._show_toast("Tipp auf eine freie Wiese.")])
	l.append(["✋ Verschieben", func(): map._info_zu(); map._plan_oeffne("bewegen"); map._show_toast("Zieh es mit der Maus an die neue Stelle. Wenn du fertig bist, drück „Fertig“.")])
	l.append(["🗑️ Entfernen", func(): entfernen(i)])
	return l

func entfernen(i: int) -> void:
	var t: Array = map._welt.strom.teile[i]
	if not _vor(0.0):
		return
	var k: Vector2i = _kachel(t)
	if t[0] == "station":
		_stationen().erase(k)
		_nach(0.0, "Die Umspannstation ist weg." if not _stationen().is_empty() else "Ohne Umspannstation gibt es keine Leitungen. Du kannst jederzeit eine neue bauen.")
		return
	if not _d()["masten"].erase(k):
		_d()["weg"][k] = true
	_nach(0.0, "Der Mast ist weg.")

static func _kachel(t: Array) -> Vector2i:
	return Vector2i((t[1] as Vector2).floor()) - (Vector2i.ONE if t[0] == "station" else Vector2i.ZERO)

# Im Planen gezogen und losgelassen
func verschiebe(i: int, k: Vector2i) -> void:
	var t: Array = map._welt.strom.teile[i]
	var alt: Vector2i = _kachel(t)
	if t[0] == "station":
		k -= Vector2i.ONE   # man fasst sie in der Mitte an
	if k == alt or not _platz(t[0], k, i) or not _vor(0.0):
		return
	if t[0] == "station":
		var l: Array = _stationen()
		l[l.find(alt)] = k
	else:
		if not _d()["masten"].erase(alt):
			_d()["weg"][alt] = true
		_d()["masten"][k] = t[0]
	_nach(0.0, "Steht jetzt hier. Die Leitungen ziehen mit.")
