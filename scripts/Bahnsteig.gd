extends Node2D
# Moderner Bahnhof (Wunsch des Nutzers 1.1.2027): Beide Bahnsteige werden so lang wie ein Zug, soweit daneben frei ist, zwischen
# ihnen liegt ueberall grauer Schotter (Aussenring zeichnet ihn aus welt.bahnhof_kies), und eine Fussgaengerbruecke mit zwei
# Glastuermen (Stiege und Lift) fuehrt zum zweiten Bahnsteig. Alles gezeichnet, kein Bild noetig. Dieser Knoten liegt flach am
# Boden unter allem, Tuerme und Bruecke sind eigene Knoten und sortieren sich nach ihrer Tiefe.

const VORN := Vector2(2.40, 3.0)      # Bahnsteig beim Haus: von bis, in Kacheln ab der linken Ecke des Bilds sbahn_gleis_1
const HINTEN := Vector2(0.48, 1.41)  # der andere, im Bild sbahn_hinten_1
const ENDE := Vector2(0.1, 4.84)     # so weit reichen die gemalten Bahnsteige
const MEHR := 4.2                     # hoechstens so viel kommt an jedem Ende dazu: zusammen 13 Kacheln wie sechs Wagen
const BODEN_HOCH := 86.0              # Boden der Bruecke: Zug und Fahrdraht passen darunter
const WAND := 28.0
const RAND := Color(0.17, 0.18, 0.2)
const GRAU := Color(0.78, 0.76, 0.73)
const GELB := Color(0.90, 0.81, 0.55)
const STAHL := Color(0.36, 0.44, 0.49)
const GLAS := Color(0.66, 0.84, 0.88, 0.55)

var welt = null
var oid := ""
var k := Vector2i.ZERO
var g := 5
var x_vorn := 0.0
var x_hinten := 0.0
var _lang: Array = []      # [[oben, unten] hinterer, [oben, unten] vorderer Bahnsteig]: so viel kommt dazu
var _dinge: Array = []
var _leute: Array = []
var _takt := 0.0
var _weg: Array = []       # Bruecke von bis, Kacheln

func richte_ein(w, kennung: String, kachel: Vector2i, groesse: int, schub: float, zwei: float) -> void:
	welt = w
	oid = kennung
	k = kachel
	g = groesse
	x_vorn = kachel.x + schub
	x_hinten = x_vorn - zwei
	position.y = -100000.0   # liegt unter allem anderen
	tree_exiting.connect(func():
		_raeumen()
		welt.bahnhof_kies.erase(oid))
	_messen()

func _raeumen() -> void:
	for d in _dinge:
		if is_instance_valid(d):
			d.queue_free()
	_dinge.clear()
	_leute.clear()

func _process(delta: float) -> void:
	_takt -= delta
	if _takt <= 0.0:
		_takt = 2.0
		_messen()
	if welt.verkehr != null and not _weg.is_empty() and welt.verkehr.zu_sehen(welt.iso(_weg[0])):
		_gehen(delta)

func _belegt(t: Vector2i, land: Dictionary) -> bool:
	if land.has(t) or welt.boden.get(t, "gras") in ["wasser", "sand"]:
		return true
	for d in [welt.strassen, welt.wege, welt.radwege, welt.schienen, welt.bach, welt.orte_zu]:
		if d.has(t):
			return true
	for id in welt.haus_flaechen:
		var h: Array = welt.haus_flaechen[id]
		if id != oid and Rect2i(h[0], Vector2i(h[1], h[2])).has_point(t):
			return true
	return false

func _messen() -> void:
	var land: Dictionary = welt.land_felder()
	var neu: Array = []
	for streifen in [Vector2(x_hinten, x_hinten) + HINTEN, Vector2(x_vorn, x_vorn) + VORN]:
		var beide: Array = []
		for ende in [-1, 1]:
			var n := 0
			while n < 5:
				var y: int = k.y - 1 - n if ende < 0 else k.y + 5 + n
				var zu := false
				for x in range(floori(streifen.x + 0.1), floori(streifen.y - 0.1) + 1):
					zu = zu or _belegt(Vector2i(x, y), land)
				if zu:
					break
				n += 1
			beide.append(clampf(n, 0.0, MEHR))
		neu.append(beide)
	if neu == _lang:
		return
	_lang = neu
	var oben: float = maxf(_lang[0][0], _lang[1][0])
	var unten: float = maxf(_lang[0][1], _lang[1][1])
	welt.bahnhof_kies[oid] = [x_hinten + HINTEN.y, x_vorn + VORN.x, k.y + ENDE.x - oben, k.y + ENDE.y + unten]
	if welt.aussenring != null:
		welt.aussenring.queue_redraw()
	_bruecke_bauen()
	queue_redraw()

func _p(x: float, y: float, hoch: float = 0.0) -> Vector2:
	return welt.iso(Vector2(x, y)) - Vector2(0, hoch)

# ---- Bahnsteige ----
func _draw() -> void:
	for i in 2:
		var a: float = (x_hinten + HINTEN.x) if i == 0 else (x_vorn + VORN.x)
		var b: float = (x_hinten + HINTEN.y) if i == 0 else (x_vorn + VORN.y)
		if _lang[i][0] > 0.0:
			_platte(a, b, k.y + ENDE.x - _lang[i][0], k.y + ENDE.x + 0.25, i == 0, false)
		if _lang[i][1] > 0.0:
			_platte(a, b, k.y + ENDE.y - 0.25, k.y + ENDE.y + _lang[i][1], i == 0, true)

func _form(p: Array, farbe: Color, rand: bool = true) -> void:
	var v := PackedVector2Array(p.map(func(q): return q - position))
	draw_colored_polygon(v, farbe)
	if rand:
		v.append(v[0])
		draw_polyline(v, RAND, 1.2, true)

func _strich(a: Vector2, b: Vector2, farbe: Color, breite: float) -> void:
	draw_line(a - position, b - position, farbe, breite, true)

func _platte(a: float, b: float, y0: float, y1: float, gleis_rechts: bool, vorne: bool) -> void:
	if gleis_rechts:   # Kante zum Gleis, wie im Bild
		_form([_p(b - 0.1, y0), _p(b, y0), _p(b, y1), _p(b - 0.1, y1)], Color(0.45, 0.46, 0.48))
		b -= 0.1
	_form([_p(a, y0), _p(b, y0), _p(b, y1), _p(a, y1)], GRAU)
	if vorne:
		_form([_p(a, y1), _p(b, y1), _p(b, y1) + Vector2(0, 4), _p(a, y1) + Vector2(0, 4)], Color(0.5, 0.5, 0.52))
	var gelb: float = b - 0.09 if gleis_rechts else a + 0.07
	_strich(_p(gelb, y0), _p(gelb, y1), GELB, 3.5)
	var y: float = ceilf(y0)
	while y < y1 - 0.1:   # Fugen der Platten
		_strich(_p(a, y), _p(b, y), Color(0.6, 0.58, 0.56, 0.6), 1.0)
		y += 1.0
	var zaun: float = a + 0.03 if gleis_rechts else b - 0.03   # Gelaender an der Aussenseite
	var n: int = maxi(1, roundi((y1 - y0) / 0.45))
	for i in n:
		var v: float = lerpf(y0, y1, float(i) / n)
		var w: float = lerpf(y0, y1, float(i + 1) / n)
		_form([_p(zaun, v, 1), _p(zaun, w, 1), _p(zaun, w, 10), _p(zaun, v, 10)], Color(0.66, 0.67, 0.68))
		_strich(_p(zaun, w), _p(zaun, w, 12), RAND, 2.0)

# ---- Fussgaengerbruecke ----
func _bruecke_bauen() -> void:
	_raeumen()
	var y: float = k.y + 4.3   # neben beiden Enden ist etwas: noch auf dem gemalten Bahnsteig
	if minf(_lang[0][1], _lang[1][1]) >= 2.6:   # mit Abstand zum Signal am Ende des Bahnhofs
		y = k.y + ENDE.y + 1.95
	elif minf(_lang[0][0], _lang[1][0]) >= 2.6:
		y = k.y + ENDE.x - 1.95
	var h := Rect2(x_hinten + HINTEN.x + 0.12, y - 0.38, 0.56, 0.76)
	var v := Rect2(x_vorn + VORN.x + 0.06, y - 0.38, 0.5, 0.76)
	_weg = [Vector2(h.get_center().x, y), Vector2(v.get_center().x, y)]
	var turm := _knoten(h)
	turm.draw.connect(func(): _turm(turm, h))
	turm.queue_redraw()
	# die Bruecke liegt ueber den Zuegen, hinter dem vorderen Turm: Rueckwand, Leute, Glas und Dach
	var x0: float = h.end.x
	var x1: float = v.position.x
	var steg := _knoten(Rect2(x1 - 0.5, y - 0.3, 0.5, 0.6))
	var vorn := Node2D.new()
	steg.draw.connect(func():
		_wand(steg, [_p(x0, y - 0.25, BODEN_HOCH), _p(x1, y - 0.25, BODEN_HOCH), _p(x1, y - 0.25, BODEN_HOCH + WAND), _p(x0, y - 0.25, BODEN_HOCH + WAND)], Color(0.80, 0.90, 0.92, 0.9))
		_wand(steg, [_p(x0, y - 0.25, BODEN_HOCH), _p(x1, y - 0.25, BODEN_HOCH), _p(x1, y + 0.25, BODEN_HOCH), _p(x0, y + 0.25, BODEN_HOCH)], GRAU))
	for i in 3:
		var f = load("res://scripts/VerkehrTeil.gd").new()
		f.figur(["mensch_einkauf", "mensch_schulkind", "mensch_opa"][i])
		f.scale = Vector2(0.8, 0.8)
		steg.add_child(f)
		_leute.append({"t": f, "f": randf(), "zu": 1.0 if i != 1 else -1.0, "warten": 0.0, "y": [0.1, -0.1, 0.0][i], "von": steg.position})
	steg.add_child(vorn)
	vorn.draw.connect(func():
		vorn.draw_set_transform(-steg.position)
		_wand(vorn, [_pz(x0, y, -7), _pz(x1, y, -7), _pz(x1, y, 0), _pz(x0, y, 0)], STAHL)
		_wand(vorn, [_pz(x0, y, 0), _pz(x1, y, 0), _pz(x1, y, WAND), _pz(x0, y, WAND)], Color(0.66, 0.84, 0.88, 0.28))
		var n: int = maxi(2, roundi((x1 - x0) / 0.4))
		for i in n + 1:
			var x: float = lerpf(x0, x1, float(i) / n)
			vorn.draw_line(_pz(x, y, 0), _pz(x, y, WAND), STAHL, 2.0, true)
			if i < n:   # Lichtstreifen im Glas
				vorn.draw_line(_pz(x + 0.1, y, 6), _pz(x + 0.2, y, WAND - 5), Color(1, 1, 1, 0.35), 2.0, true)
		vorn.draw_line(_pz(x0, y, 12), _pz(x1, y, 12), STAHL, 1.6, true)
		_wand(vorn, [_p(x0, y - 0.32, BODEN_HOCH + WAND), _p(x1, y - 0.32, BODEN_HOCH + WAND), _p(x1, y + 0.32, BODEN_HOCH + WAND), _p(x0, y + 0.32, BODEN_HOCH + WAND)], Color(0.55, 0.63, 0.67))
		vorn.draw_line(_p(x0, y - 0.05, BODEN_HOCH + WAND), _p(x1, y - 0.05, BODEN_HOCH + WAND), Color(0.74, 0.81, 0.84), 5.0, true)
		_wand(vorn, [_p(x0, y + 0.32, BODEN_HOCH + WAND), _p(x1, y + 0.32, BODEN_HOCH + WAND), _p(x1, y + 0.32, BODEN_HOCH + WAND - 4), _p(x0, y + 0.32, BODEN_HOCH + WAND - 4)], STAHL.darkened(0.2)))
	var turm_v := _knoten(v)
	turm_v.draw.connect(func(): _turm(turm_v, v))

func _pz(x: float, y: float, hoch: float) -> Vector2:   # Vorderseite der Bruecke
	return _p(x, y + 0.25, BODEN_HOCH + hoch)

func _knoten(r: Rect2) -> Node2D:
	var n := Node2D.new()
	n.position = welt.iso(r.get_center())
	_dinge.append(n)
	welt._ebene.add_child.call_deferred(n)
	return n

# Flaeche mit Rand; p sind Punkte der Karte
func _wand(n: Node2D, p: Array, farbe: Color) -> void:
	if n.get_parent() == welt._ebene:
		n.draw_set_transform(-n.position)
	var v := PackedVector2Array(p)
	n.draw_colored_polygon(v, farbe)
	v.append(v[0])
	n.draw_polyline(v, RAND, 1.3, true)

# Glasturm mit Lift und Stiege
func _turm(n: Node2D, r: Rect2) -> void:
	var a: Vector2 = r.position
	var b: Vector2 = r.end
	var hoch: float = BODEN_HOCH + WAND + 6.0
	_wand(n, [_p(a.x, a.y), _p(b.x, a.y), _p(b.x, b.y), _p(a.x, b.y)], GRAU.darkened(0.12))
	_wand(n, [_p(a.x, a.y), _p(b.x, a.y), _p(b.x, a.y, hoch), _p(a.x, a.y, hoch)], Color(0.74, 0.84, 0.86))      # Rueckwaende
	_wand(n, [_p(a.x, a.y), _p(a.x, b.y), _p(a.x, b.y, hoch), _p(a.x, a.y, hoch)], Color(0.68, 0.79, 0.82))
	var lauf := 4
	for i in lauf:   # Stiege im Zickzack
		var z0: float = BODEN_HOCH * i / lauf
		var z1: float = BODEN_HOCH * (i + 1) / lauf
		var y0: float = (b.y - 0.08) if i % 2 == 0 else (a.y + 0.3)
		var y1: float = (a.y + 0.3) if i % 2 == 0 else (b.y - 0.08)
		var x: float = lerpf(a.x, b.x, 0.62)
		n.draw_line(_p(x, y0, z0), _p(x, y1, z1), RAND, 7.0, true)
		n.draw_line(_p(x, y0, z0 + 1), _p(x, y1, z1 + 1), Color(0.70, 0.70, 0.70), 4.5, true)
		for s in range(1, 6):
			n.draw_line(_p(x, lerpf(y0, y1, s / 6.0), lerpf(z0, z1, s / 6.0) - 2), _p(x, lerpf(y0, y1, s / 6.0), lerpf(z0, z1, s / 6.0) + 4), Color(0.4, 0.4, 0.42), 1.2, true)
		n.draw_line(_p(x, y0, z0 + 11), _p(x, y1, z1 + 11), Color(0.85, 0.55, 0.2), 1.8, true)
	_wand(n, [_p(a.x, b.y), _p(b.x, b.y), _p(b.x, b.y, hoch), _p(a.x, b.y, hoch)], GLAS.darkened(0.08))           # vorne links: Lifttuer
	_wand(n, [_p(b.x, a.y), _p(b.x, b.y), _p(b.x, b.y, hoch), _p(b.x, a.y, hoch)], Color(GLAS, 0.32))               # vorne rechts: Glas vor der Stiege
	for z in [0.0, 29.0, 58.0, BODEN_HOCH, hoch]:
		n.draw_line(_p(a.x, b.y, z), _p(b.x, b.y, z), STAHL, 2.4, true)
		n.draw_line(_p(b.x, b.y, z), _p(b.x, a.y, z), STAHL, 2.4, true)
	for e in [Vector2(a.x, b.y), b, Vector2(b.x, a.y)]:
		n.draw_line(_p(e.x, e.y), _p(e.x, e.y, hoch), STAHL, 3.0, true)
	var l0: float = lerpf(a.x, b.x, 0.22)
	var l1: float = lerpf(a.x, b.x, 0.78)
	_wand(n, [_p(l0, b.y, 0), _p(l1, b.y, 0), _p(l1, b.y, 25), _p(l0, b.y, 25)], Color(0.55, 0.60, 0.64))
	n.draw_line(_p((l0 + l1) / 2.0, b.y, 0), _p((l0 + l1) / 2.0, b.y, 25), RAND, 1.2, true)
	_wand(n, [_p(a.x - 0.06, a.y - 0.06, hoch), _p(b.x + 0.06, a.y - 0.06, hoch), _p(b.x + 0.06, b.y + 0.06, hoch), _p(a.x - 0.06, b.y + 0.06, hoch)], Color(0.55, 0.63, 0.67))
	_wand(n, [_p(a.x - 0.06, b.y + 0.06, hoch), _p(b.x + 0.06, b.y + 0.06, hoch), _p(b.x + 0.06, b.y + 0.06, hoch - 4), _p(a.x - 0.06, b.y + 0.06, hoch - 4)], STAHL)
	_wand(n, [_p(b.x + 0.06, b.y + 0.06, hoch), _p(b.x + 0.06, a.y - 0.06, hoch), _p(b.x + 0.06, a.y - 0.06, hoch - 4), _p(b.x + 0.06, b.y + 0.06, hoch - 4)], STAHL.darkened(0.15))

# Leute gehen oben hinueber und herueber, in den Tuermen sieht man sie nicht
func _gehen(delta: float) -> void:
	var von: Vector2 = _weg[0]
	var bis: Vector2 = _weg[1]
	for l in _leute:
		var t = l["t"]
		if l["warten"] > 0.0:
			l["warten"] -= delta
			continue
		l["f"] += l["zu"] * delta * 26.0 / maxf(1.0, welt.iso(von).distance_to(welt.iso(bis)))
		t.schritt += delta
		if l["f"] < 0.0 or l["f"] > 1.0:
			l["f"] = clampf(l["f"], 0.0, 1.0)
			l["zu"] = -l["zu"]
			l["warten"] = randf_range(3.0, 12.0)
			t.visible = false
			continue
		t.visible = l["f"] > 0.17 and l["f"] < 0.83
		t.richtung = Vector2(l["zu"], 0)
		t.position = _p(lerpf(von.x, bis.x, l["f"]), von.y + l["y"], BODEN_HOCH) - l["von"]
		t.queue_redraw()
