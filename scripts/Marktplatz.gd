extends Node2D
# Brunnenplatz vor dem Rathaus (Wunsch des Nutzers 27.12.2026): Hier sind immer Leute, und ab 1990 ist jeden Tag von 9 bis 12 Uhr Markt
# (28.12.2026; Uhrzeit wie bei Schule und Laeden, Treffpunkte.uhr, zu sehen am Pfeil im Tagesplan). Nur Schmuck.
# Bilder: assets/markt/stand_<1..6>.png, ab 2000 stand_<1..6>_2000.png (docs/markt_bogen.md), ohne Bild gezeichnet.

const Teilnehmer := preload("res://scripts/VerkehrTeil.gd")
const AB := 1990       # davor gibt es keinen Markt (Wunsch des Nutzers 28.12.2026)
const VON := 9.0
const BIS := 12.0
const LEUTE_TAG := 11
const LEUTE_MARKT := 14
const LEUTE_NACHT := 2
const WER := ["mensch_einkauf", "mensch_opa", "mensch_buero", "mensch_studentin", "mensch_kinderwagen", "mensch_hund", "mensch_eiskind", "mensch_eisfrau", "mensch_maedchen", "mensch_junge"]
# Mitte jedes Stands, gemessen von der Mitte des Brunnens; true = er schaut nach rechts vorne
const STAENDE := [[Vector2(-0.5, -1.72), false], [Vector2(0.5, -1.72), false], [Vector2(1.5, -1.72), false],
	[Vector2(1.56, -0.5), true], [Vector2(1.56, 0.5), true], [Vector2(-0.5, 1.6), false]]
const BILD := "res://assets/markt/stand_%d%s.png"

var map
var _leute: Array = []      # {t, a, r, za, zr, warten, geht, alpha}
var _kunden: Array = []     # {t, s, ort, ziel, warten, alpha}
var _staende: Array = []    # {n, alpha}
var _mitte := Vector2(-99, -99)
var _takt := 0.0

func _init(karte = null) -> void:
	map = karte
	name = "Marktplatz"
	y_sort_enabled = true

func markt() -> bool:
	return map._year() >= AB and map.treff.uhr >= VON and map.treff.uhr < BIS

func _brunnen() -> Vector2:
	for l in map._welt.land:
		if str(l[0]) == "brunnen":
			return Vector2(l[1]) + Vector2.ONE * int(l[2]) / 2.0
	return Vector2(-99, -99)

func _frei(k: Vector2i) -> bool:
	var w = map._welt
	return map._obj_bei(k).is_empty() and w.land_index_bei(k) < 0 and not w.strassen.has(k) and not w.schienen.has(k) and w.boden.get(k, "gras") != "wasser"

func _process(delta: float) -> void:
	if map == null or map._welt == null or map._welt.verkehr == null:
		return
	_takt -= delta
	if _takt <= 0.0:
		_takt = 0.7
		_planen()
	for l in _leute.duplicate():
		_gehen(l, delta)
	for l in _kunden.duplicate():
		_kaufen(l, delta)
	for s in _staende.duplicate():
		s["alpha"] = clampf(s["alpha"] + (delta if markt() else -delta), 0.0, 1.0)
		s["n"].modulate.a = s["alpha"]
		if s["alpha"] <= 0.0 and not markt():
			s["n"].queue_free()
			_staende.erase(s)

func _planen() -> void:
	var m: Vector2 = _brunnen()
	if m != _mitte:   # Brunnen verschoben oder weg: alle fangen neu an
		for l in _leute + _kunden:
			l["t"].queue_free()
		for s in _staende:
			s["n"].queue_free()
		_leute = []
		_kunden = []
		_staende = []
		_mitte = m
	if m.x < -90.0:
		return
	var h: float = map.treff.uhr
	var soll: int = LEUTE_MARKT if markt() else LEUTE_TAG if h >= 7.0 and h < 21.0 else LEUTE_NACHT
	var da: Array = _leute.filter(func(l): return not l["geht"])
	if da.size() < soll:
		_dazu()
	elif da.size() > soll:
		da.pick_random()["geht"] = true
	if markt() and _staende.is_empty():
		for i in STAENDE.size():
			var ort: Vector2 = m + STAENDE[i][0]
			if _frei(Vector2i(ort.floor())):
				_aufstellen(i, ort)
		if not _staende.is_empty():
			_ki_sagt()
	if markt() and _kunden.size() < _staende.size() * 2:
		_kunde_dazu()

func _ki_sagt() -> void:
	if map._ki_gesagt.has("samstagsmarkt") or map._fuehrung_text() != "" or map._ki == null:
		return
	map._ki_gesagt["samstagsmarkt"] = true
	map._ki.zeige("🧺 Die Luft wird besser und die Stadt blüht wieder etwas auf! Neu ist der Markt am Brunnen vor dem Rathaus, jeden Vormittag von 9 bis 12 Uhr. Obst und Gemüse der Saison aus der Gegend sparen lange Fahrten und Verpackung.")

func _figur(id: String):
	var t = Teilnehmer.new()
	t.figur(id)
	t.modulate.a = 0.0
	add_child(t)
	return t

func _wahl(liste: Array) -> String:
	var da: Array = liste.map(func(l): return l["t"].figur_id)
	var frei: Array = WER.filter(func(f): return not f in da)
	return frei.pick_random() if not frei.is_empty() else WER.pick_random()

func _dazu() -> void:
	var a: float = randf() * TAU
	_leute.append({"t": _figur(_wahl(_leute)), "a": a, "r": 1.2, "za": a + randf_range(-2.0, 2.0), "zr": _radius(), "warten": 0.0, "geht": false, "alpha": 0.0})

func _radius() -> float:
	return randf_range(0.98, 1.2)

# Rund um den Brunnen spazieren, stehen bleiben, weitergehen
func _gehen(l: Dictionary, delta: float) -> void:
	var t = l["t"]
	var weg: float = l["za"] - l["a"]
	if l["geht"]:
		l["alpha"] -= delta
		if l["alpha"] <= 0.0:
			t.queue_free()
			_leute.erase(l)
			return
	else:
		l["alpha"] = minf(1.0, l["alpha"] + delta)
	if l["warten"] > 0.0:
		l["warten"] -= delta
	elif absf(weg) < 0.03:
		l["za"] = l["a"] + randf_range(0.5, 2.4) * (1.0 if randf() < 0.5 else -1.0)
		l["zr"] = _radius()
		l["warten"] = randf_range(2.0, 9.0)
	else:
		l["a"] += signf(weg) * minf(absf(weg), t.tempo * delta / l["r"])
		l["r"] = move_toward(l["r"], l["zr"], delta * 0.04)
		t.schritt += delta
		var tang: Vector2 = Vector2(-sin(l["a"]), cos(l["a"])) * signf(weg)
		t.richtung = Vector2(signf(tang.x), 0) if absf(tang.x) > absf(tang.y) else Vector2(0, signf(tang.y))
	_hinstellen(t, _mitte + Vector2(cos(l["a"]), sin(l["a"])) * l["r"], l["alpha"])

func _hinstellen(t, kachel: Vector2, alpha: float) -> void:
	var ort: Vector2 = map._welt.iso(kachel)
	var sortier: float = map._welt.verkehr._vor_haeusern(kachel, ort.x, ort.y)
	t.position = Vector2(ort.x, sortier)
	t.hoehe = ort.y - sortier
	t.modulate.a = alpha
	t.queue_redraw()

func _kunde_dazu() -> void:
	var s: Dictionary = _staende.pick_random()
	if _kunden.filter(func(k): return k["stand"] == s["nr"]).size() >= 2:
		return
	_kunden.append({"t": _figur(_wahl(_kunden)), "stand": s["nr"], "s": randf_range(-0.32, 0.32), "ziel": randf_range(-0.32, 0.32), "warten": 0.0, "bleibt": randf_range(9.0, 22.0), "alpha": 0.0})

# Vor dem Stand schauen, ein Stueck weitergehen, einkaufen und wieder gehen
func _kaufen(l: Dictionary, delta: float) -> void:
	var t = l["t"]
	var rechts: bool = STAENDE[l["stand"]][1]
	l["bleibt"] -= delta
	l["alpha"] = clampf(l["alpha"] + (delta if l["bleibt"] > 0.0 and markt() else -delta), 0.0, 1.0)
	if l["alpha"] <= 0.0 and (l["bleibt"] <= 0.0 or not markt()):
		t.queue_free()
		_kunden.erase(l)
		return
	var weg: float = l["ziel"] - l["s"]
	if l["warten"] > 0.0:
		l["warten"] -= delta
		t.richtung = Vector2(-1, 0) if rechts else Vector2(0, -1)   # schaut zum Stand
	elif absf(weg) < 0.02:
		l["ziel"] = randf_range(-0.32, 0.32)
		l["warten"] = randf_range(3.0, 8.0)
	else:
		l["s"] += signf(weg) * minf(absf(weg), t.tempo * 0.7 * delta)
		t.schritt += delta
		t.richtung = Vector2(0, signf(weg)) if rechts else Vector2(signf(weg), 0)
	var vor := 0.3
	_hinstellen(t, _mitte + STAENDE[l["stand"]][0] + (Vector2(vor, l["s"]) if rechts else Vector2(l["s"], vor)), l["alpha"])

func _aufstellen(i: int, ort: Vector2) -> void:
	var n := Stand.new()
	n.nr = i
	n.rechts = STAENDE[i][1]
	n.welt = map._welt
	n.modulate.a = 0.0
	var p: Vector2 = map._welt.iso(ort)
	n.position = Vector2(p.x, map._welt.verkehr._vor_haeusern(ort, p.x, p.y))
	n.versatz = p.y - n.position.y
	for datei in ([BILD % [i + 1, "_2000"]] if map._year() >= 2000 else []) + [BILD % [i + 1, ""]]:
		if n.bild == null and ResourceLoader.exists(datei):
			n.bild = load(datei)
	add_child(n)
	_staende.append({"n": n, "alpha": 0.0, "nr": i})

# Ein Marktstand: gestreiftes Dach, Tisch mit Ware, dahinter der Haendler
class Stand extends Node2D:
	const DACH := [Color(0.75, 0.22, 0.18), Color(0.25, 0.5, 0.3), Color(0.85, 0.6, 0.2), Color(0.25, 0.42, 0.62), Color(0.62, 0.35, 0.5), Color(0.45, 0.55, 0.25)]
	const WARE := [[Color(0.85, 0.2, 0.15), Color(0.95, 0.7, 0.2)], [Color(0.4, 0.62, 0.25), Color(0.9, 0.5, 0.15)], [Color(0.8, 0.58, 0.32), Color(0.68, 0.44, 0.22)],
		[Color(0.97, 0.88, 0.5), Color(0.95, 0.93, 0.85)], [Color(0.9, 0.45, 0.6), Color(0.95, 0.85, 0.3)], [Color(0.85, 0.6, 0.15), Color(0.6, 0.35, 0.1)]]
	const HAENDLER := ["mensch_gaertner", "mensch_opa", "mensch_einkauf", "mensch_eisfrau", "mensch_studentin", "mensch_buero"]
	var nr := 0
	var rechts := false
	var versatz := 0.0
	var welt
	var bild: Texture2D
	var wer: Texture2D

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		var datei: String = "res://assets/verkehr/%s_v.png" % HAENDLER[nr]
		if bild == null and ResourceLoader.exists(datei):
			wer = load(datei)

	# Punkt am Stand: l entlang der Theke (-0.5 bis 0.5), v nach vorne, h nach oben in Pixeln
	func _p(l: float, v: float, h: float) -> Vector2:
		var k := Vector2(v, -l) if rechts else Vector2(l, v)
		return welt.iso(k) - welt.iso(Vector2.ZERO) + Vector2(0, versatz - h)

	func _draw() -> void:
		var breit: float = absf(welt.iso(Vector2(1, 0)).x - welt.iso(Vector2(0, 1)).x)
		if bild != null:
			var b: float = breit * 0.58   # der Haendler ist so gross wie die Leute davor
			var gr := Vector2(b, b * bild.get_height() / bild.get_width())
			draw_set_transform(Vector2(0, versatz), 0.0, Vector2(1.0 if rechts else -1.0, 1.0))
			draw_texture_rect(bild, Rect2(Vector2(-gr.x / 2.0, breit * 0.14 - gr.y), gr), false)
			return
		var holz := Color(0.45, 0.31, 0.2)
		var tinte := Color(0.16, 0.12, 0.1)
		draw_colored_polygon(PackedVector2Array([_p(-0.46, -0.2, 0), _p(0.46, -0.2, 0), _p(0.46, 0.24, 0), _p(-0.46, 0.24, 0)]), Color(0, 0, 0, 0.16))
		for l in [-0.42, 0.42]:
			draw_line(_p(l, -0.18, 0), _p(l, -0.18, 47), holz, 2.0, true)
		if wer != null:
			var hoch := 34.0
			var gr := Vector2(hoch * wer.get_width() / wer.get_height(), hoch)
			draw_texture_rect(wer, Rect2(_p(0.05, -0.08, 0) - Vector2(gr.x / 2.0, gr.y), gr), false)
		var vorn := PackedVector2Array([_p(-0.42, 0.18, 0), _p(0.42, 0.18, 0), _p(0.42, 0.18, 13), _p(-0.42, 0.18, 13)])
		draw_colored_polygon(vorn, holz.lightened(0.12))
		var platte := PackedVector2Array([_p(-0.42, -0.02, 17), _p(0.42, -0.02, 17), _p(0.42, 0.18, 13), _p(-0.42, 0.18, 13)])
		draw_colored_polygon(platte, holz.lightened(0.35))
		for l in [[_p(-0.42, 0.18, 0), _p(-0.42, 0.18, 13)], [_p(0.42, 0.18, 0), _p(0.42, 0.18, 13)], [_p(-0.42, 0.18, 13), _p(0.42, 0.18, 13)], [_p(-0.42, 0.18, 0), _p(0.42, 0.18, 0)]]:
			draw_line(l[0], l[1], tinte, 1.0, true)
		for i in 14:   # Obst, Gemuese, Brot und anderes in zwei Reihen
			var o: Vector2 = _p(-0.36 + 0.12 * (i % 7), 0.03 + 0.09 * (i / 7), 17.5 - 2.0 * (i / 7))
			draw_circle(o, 2.5, tinte, true, -1.0, true)
			draw_circle(o, 2.0, WARE[nr][0 if i % 7 < 4 else 1], true, -1.0, true)
		for l in [-0.42, 0.42]:
			draw_line(_p(l, 0.18, 13), _p(l, 0.18, 38), holz, 2.0, true)
		for i in 8:   # gestreiftes Dach
			var a: float = -0.5 + i * 0.125
			var f: Color = DACH[nr] if i % 2 == 0 else Color(0.95, 0.92, 0.84)
			draw_colored_polygon(PackedVector2Array([_p(a, -0.22, 50), _p(a + 0.125, -0.22, 50), _p(a + 0.125, 0.28, 39), _p(a, 0.28, 39)]), f)
			draw_colored_polygon(PackedVector2Array([_p(a, 0.28, 39), _p(a + 0.125, 0.28, 39), _p(a + 0.125, 0.28, 35), _p(a + 0.0625, 0.28, 33.5), _p(a, 0.28, 35)]), f.darkened(0.15))
		draw_polyline(PackedVector2Array([_p(-0.5, 0.28, 39), _p(-0.5, -0.22, 50), _p(0.5, -0.22, 50), _p(0.5, 0.28, 39), _p(-0.5, 0.28, 39)]), tinte, 1.0, true)
