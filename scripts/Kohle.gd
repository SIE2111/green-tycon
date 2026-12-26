extends RefCounted
# Brachvogels Kohlelagerplatz nahe der Alten Fabrik und immer auf ihrer Flussseite, mit Sandweg zur Strasse. Die Kohle liegt unter freiem Himmel: Regen spuelt saure Bruehe mit
# Metallen ins Wasser (Quelle: docs/klimawissen.md). Max kann das in zwei Schritten stoppen.

const ID := "kohlelager"
const MINUS := [6, 2, 0, 0]   # so viele Prozent sauberes Wasser kostet der Platz: offen / mit Becken / mit Dach
# Stufe -> [Knopf, Preis, was passiert]
const SCHRITTE := [
	["🧱 Dichten Boden und Auffangbecken bauen", 4000.0, "Das Regenwasser läuft nicht mehr in den Boden. Es sammelt sich im Becken und wird gereinigt."],
	["🏠 Dach über die Kohle bauen", 9000.0, "Kein Regen mehr auf der Kohle und kein Kohlestaub im Wind. Der Fluss kann sich erholen."],
]
const ARBEIT := ["Der Boden wird abgedichtet und das Auffangbecken gebaut.", "Das Dach über der Kohle wird gebaut.", "", ""]
const HINWEIS := "Hier liegt die Kohle für das Kraftwerk unter freiem Himmel. Der Regen wäscht saure Brühe mit Eisen und anderen Metallen heraus, und die läuft in den Fluss."

var map                      # BuildingMap
var ort: Array = []          # [x, y] der Ecke, steht im Spielstand
var stufe: int = 0
var _haufen: Node2D = null   # gezeichnet, solange es kein Bild gibt
var _geprueft: Array = []    # [Fabrik, Kohleplatz] beim letzten Blick, sonst wuerde jedes Mal neu gesucht
const NAH := 12.0            # so weit darf die Mitte hoechstens von der Mitte der Fabrik liegen
const FLUSS_MITTE := 14      # der Fluss liegt auf x 12 bis 15

func _init(karte = null) -> void:
	map = karte

func speichern() -> Dictionary:
	return {"ort": ort, "stufe": stufe}

func laden(d: Dictionary) -> void:
	ort = d.get("ort", [])
	stufe = int(d.get("stufe", 0))

# Ohne Kohlekraftwerk braucht niemand mehr Kohle
func in_betrieb() -> bool:
	return float(map._find("kraftwerk").get("emission", 0.0)) > 0.0

func wasser_minus() -> float:
	return float(MINUS[stufe]) if in_betrieb() and not map._find(ID).is_empty() else 0.0

# ---- Platz suchen: frei und moeglichst nah bei Brachvogels Alter Fabrik ----
func _passt(k: Vector2i) -> bool:
	var w = map._welt
	if not _gleiches_ufer(k) or not w.flaeche_frei(k, 4):
		return false
	for x in 4:
		for y in 4:
			var t := k + Vector2i(x, y)
			var dort: Dictionary = map._obj_bei(t) if w.kachel_gueltig(t) else {}
			if not w.kachel_gueltig(t) or not (dort.is_empty() or _weicht(dort)):
				return false
			var li: int = w.land_index_bei(t)
			if li >= 0 and (w.land_fest(li) or str(w.land[li][0]).begins_with("box_")):
				return false
	return true

func _gleiches_ufer(k: Vector2i) -> bool:
	var f: Dictionary = map._find("fabrik")
	if f.is_empty():
		return true
	return (k.x >= FLUSS_MITTE) == (int(f["kachel"].x) >= FLUSS_MITTE)

# Nur kleine leere Angebote weichen: die grossen braucht Max fuer seine Bauwerke
func _weicht(o: Dictionary) -> bool:
	return map._stadt_angebot(o) and int(o["groesse"]) * map._tiefe(o) <= 6

func _angebote_weg(k: Vector2i) -> void:
	var feld := Rect2i(k, Vector2i(4, 4))
	for x in map.objs.duplicate():
		if _weicht(x) and feld.intersects(Rect2i(x["kachel"], Vector2i(int(x["groesse"]), map._tiefe(x)))):
			map._obj_entferne(x)

# Liegt der Platz drueben am anderen Ufer oder weit weg, zieht er zur Fabrik (auch in alten Staenden)
func nah_halten() -> void:
	var f: Dictionary = map._find("fabrik")
	var o: Dictionary = map._find(ID)
	if f.is_empty() or o.is_empty():
		return
	var jetzt: Array = [f["kachel"], o["kachel"]]
	if jetzt == _geprueft:
		return
	_geprueft = jetzt
	var weit: float = (Vector2(o["kachel"]) + Vector2(2, 2)).distance_to(Vector2(f["kachel"]) + Vector2(2.5, 2.5))
	if _gleiches_ufer(o["kachel"]) and weit <= NAH:
		return
	var neu: Array = suche()
	if neu.size() != 2:
		return
	var k := Vector2i(int(neu[0]), int(neu[1]))
	var neu_weit: float = (Vector2(k) + Vector2(2, 2)).distance_to(Vector2(f["kachel"]) + Vector2(2.5, 2.5))
	if k == o["kachel"] or (_gleiches_ufer(o["kachel"]) and neu_weit > weit - 2.0):   # sonst zoege er nach jedem Laden
		return
	for x in range(-1, 5):   # sein Werksand bleibt sonst liegen und sperrt den Platz (am Fluss x 9 bis 16 gehoert er zum Ufer)
		for y in range(-1, 5):
			var t: Vector2i = o["kachel"] + Vector2i(x, y)
			if (t.x >= map._welt.ufer_ende() or t.x <= 8) and map._welt.boden.get(t, "gras") == "sand":
				map._welt.boden[t] = "gras"
	ort = neu
	_geprueft = [f["kachel"], k]
	_angebote_weg(k)
	map._land_raeumen(Rect2i(k, Vector2i(4, 4)))
	map._setze_lage(o, k, 4)
	auffrischen()
	map._weg_automatisch(o, 0.0)   # Sandweg zur naechsten Strasse
	map._welt.baue_landschaft()
	map._welt.speichern()
	map._refresh_all()
	map._layout()
	map._save_game.call_deferred()

# Fuehrt von hier ein Weg ueber freie Wiese (hoechstens 30 Kacheln) zur naechsten Strasse?
func _erreichbar(k: Vector2i) -> bool:
	var w = map._welt
	if w.netz.is_empty():
		return true
	var voll: Dictionary = {}
	var schlange: Array = []
	for x in 4:
		for y in 4:
			voll[k + Vector2i(x, y)] = true
	for i in 4:
		schlange.append_array([k + Vector2i(i, -1), k + Vector2i(i, 4), k + Vector2i(-1, i), k + Vector2i(4, i)])
	var weit: Dictionary = {}
	for t in schlange:
		weit[t] = 1
	var i := 0
	while i < schlange.size():
		var t: Vector2i = schlange[i]
		i += 1
		if w.netz.has(t):
			return true
		if weit[t] > 30 or not map._weg_tauglich(t, voll):
			continue
		for n in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]:
			if not weit.has(t + n) and not voll.has(t + n):
				weit[t + n] = weit[t] + 1
				schlange.append(t + n)
	return false

func suche() -> Array:
	var w = map._welt
	var alle: Array = []
	for x in range(-w.RAND, w.N + w.RAND - 4):
		for y in range(-w.RAND, w.N + w.RAND - 4):
			alle.append(Vector2i(x, y))
	var werk := Vector2(map._find("fabrik").get("kachel", Vector2i.ZERO)) + Vector2(0.5, 0.5)   # Ecke, deren 4x4 mittig zur Fabrik (5x5) liegt
	alle.sort_custom(func(a, b): return Vector2(a).distance_squared_to(werk) < Vector2(b).distance_squared_to(werk))
	var ohne: Array = []
	for k in alle:
		if _passt(k):
			if _erreichbar(k):   # sonst kommt kein Laster hin
				return [k.x, k.y]
			if ohne.is_empty():
				ohne = [k.x, k.y]
	return ohne

func auffrischen() -> void:
	_zeichne()

func anlegen() -> void:
	if not map._find(ID).is_empty():
		return
	if ort.size() != 2:
		ort = suche()
	if ort.size() != 2:
		return
	var k := Vector2i(int(ort[0]), int(ort[1]))
	var w = map._welt
	_angebote_weg(k)
	var f := Rect2i(k, Vector2i(4, 4))
	for i in range(w.land.size() - 1, -1, -1):   # Baeume weichen dem Platz
		if f.intersects(Rect2i(w.land[i][1], Vector2i.ONE * int(w.land[i][2]))) and not w.land_fest(i):
			w.land_loesche(i)
	var o := {"id": ID, "name": "Kohlelager Brachvogel", "kachel": k, "groesse": 4, "rect": Rect2(), "owner": "korf", "type": "industrie", "level": 1, "emission": 0.0, "price": 0.0, "forsale": false, "hint": HINWEIS}
	map.objs.append(o)
	map._objekt_ui(o)
	map._place_bau_img(o)
	for st in ["normal", "hover", "pressed", "focus"]:   # sonst grauer Kasten ueber dem Bild
		map._buttons[ID].add_theme_stylebox_override(st, StyleBoxEmpty.new())
	_zeichne()
	map._layout()
	map._umbau_zurueck(o)

# Ersatz, bis das Bild da ist: Kohlehaufen, Becken und Dach
func _zeichne() -> void:
	var w = map._welt
	if ResourceLoader.exists("res://assets/gebaeude/kohlelager_1.png"):
		return
	if _haufen == null:
		_haufen = Node2D.new()
		w._ebene.add_child(_haufen)
		_haufen.draw.connect(_male)
	var k := Vector2i(int(ort[0]), int(ort[1]))
	_haufen.position = w.unten(k, 4)
	_haufen.queue_redraw()

func _p(x: float, y: float, hoch: float = 0.0) -> Vector2:
	var w = map._welt
	return w.iso(Vector2(float(ort[0]) + x, float(ort[1]) + y)) - _haufen.position - Vector2(0, hoch)

func _male() -> void:
	var boden := Color(0.45, 0.45, 0.47) if stufe >= 1 else Color(0.33, 0.29, 0.24)
	_haufen.draw_colored_polygon(PackedVector2Array([_p(0.1, 0.1), _p(3.9, 0.1), _p(3.9, 3.9), _p(0.1, 3.9)]), boden)
	if stufe >= 1:   # Auffangbecken
		_haufen.draw_colored_polygon(PackedVector2Array([_p(3.0, 2.6), _p(3.8, 2.6), _p(3.8, 3.8), _p(3.0, 3.8)]), Color(0.3, 0.55, 0.72))
	else:            # schwarze Pfuetzen
		for q in [Vector2(3.3, 3.2), Vector2(2.6, 3.6), Vector2(3.6, 2.2)]:
			_haufen.draw_circle(_p(q.x, q.y), 9.0, Color(0.12, 0.11, 0.13, 0.85))
	for h in [[1.0, 1.0, 1.0], [2.5, 1.2, 0.85], [1.2, 2.6, 0.9]]:
		var x: float = h[0]
		var y: float = h[1]
		var r: float = h[2]
		var spitze := _p(x, y, 70.0 * r)
		_haufen.draw_colored_polygon(PackedVector2Array([_p(x - r, y), _p(x, y + r), spitze]), Color(0.17, 0.17, 0.19))
		_haufen.draw_colored_polygon(PackedVector2Array([_p(x, y + r), _p(x + r, y), spitze]), Color(0.08, 0.08, 0.1))
		_haufen.draw_colored_polygon(PackedVector2Array([_p(x - r, y), spitze, _p(x, y - r)]), Color(0.25, 0.25, 0.28))
		_haufen.draw_colored_polygon(PackedVector2Array([_p(x, y - r), spitze, _p(x + r, y)]), Color(0.14, 0.14, 0.16))
	if stufe >= 2:   # Dach auf Stuetzen
		for q in [Vector2(0.2, 0.2), Vector2(3.0, 0.2), Vector2(0.2, 3.8), Vector2(3.0, 3.8)]:
			_haufen.draw_line(_p(q.x, q.y), _p(q.x, q.y, 100.0), Color(0.3, 0.3, 0.32), 5.0)
		_haufen.draw_colored_polygon(PackedVector2Array([_p(0.1, 0.1, 100), _p(3.1, 0.1, 100), _p(3.1, 3.9, 100), _p(0.1, 3.9, 100)]), Color(0.68, 0.42, 0.3, 0.94))

# ---- Knoepfe im Fenster ----
func aktionen() -> void:
	if map._im_umbau(map._find(ID)):
		map._info.text += "\n\n👷 %s Noch %s." % [ARBEIT[stufe], map._tage_text(float(map._find(ID)["modern_left"]))]
		return
	if stufe < SCHRITTE.size():
		map._info.text += "\n\n" + HINWEIS
	if not in_betrieb():
		map._info.text += "\n\n✅ Das Kraftwerk braucht keine Kohle mehr. Der Platz schadet dem Fluss nicht mehr."
		return
	if wasser_minus() > 0.0:
		map._info.text += "\n💧 Das kostet die Stadt gerade %d %% sauberes Wasser." % int(wasser_minus())
	else:
		map._info.text += "\n\n✅ Geschafft: Boden dicht, Dach drauf. Kein Dreck läuft mehr in den Fluss."
	if stufe < SCHRITTE.size():
		var s: Array = SCHRITTE[stufe]
		map._info.text += "\n\nBrachvogel zahlt keinen Cent. Wenn du es machst: %s" % s[2]
		map._add_action("%s, dauert %s" % [s[0], map._tage_text(map._extra_tage(roundf(float(s[1]) * map.filt.preisfaktor())))], roundf(float(s[1]) * map.filt.preisfaktor()), _bauen)

func _bauen() -> void:
	if stufe < SCHRITTE.size():
		map._extra_start(map._find(ID), roundf(float(SCHRITTE[stufe][1]) * map.filt.preisfaktor()))

# Die Bauarbeiter sind fertig (BuildingMap._umbau_fertig)
func umbau_fertig() -> String:
	if stufe >= SCHRITTE.size():
		return "👷 Die Bauarbeiten sind fertig."
	var text: String = SCHRITTE[stufe][2]
	stufe += 1
	_zeichne()
	map._save_game.call_deferred()
	return "💧 " + text
