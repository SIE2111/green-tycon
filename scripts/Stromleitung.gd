extends Node
# Stromleitung vom Wasserkraftwerk in der Schlucht in die Stadt (Wunsch des Nutzers 1.1.2027, Bogen ST1, tools/strom_schneiden.py):
# Stahlmasten bis zur Umspannstation, dahinter Holzmasten. Die Draehte zeichnet das Spiel. Die Masten suchen sich freie Felder;
# baut Max dort etwas, ruecken sie von selbst zur Seite. Nur Schmuck.

const HausOrt := Vector2(838, 700)          # dort gehen die Draehte am Krafthaus ab (Punkt in schlucht.png)
const ZIEL := Vector2i(44, -7)              # hier etwa steht die Umspannstation
const STADT := Vector2i(34, 4)              # dorthin laufen die Holzmasten
const ABSTAND := 6.0                        # Kacheln von Mast zu Mast
# [Bild, Mass, Fuss im Bild, Haken im Bild]
const ARTEN := {
	"mast": ["strommast", 0.34, Vector2(200, 780), [Vector2(72, 300), Vector2(32, 475), Vector2(325, 180), Vector2(367, 305)]],
	"holz": ["holzmast", 0.18, Vector2(140, 688), [Vector2(42, 115), Vector2(95, 88), Vector2(238, 12)]],
	"station": ["umspannstation", 0.42, Vector2(345, 330), [Vector2(305, 45), Vector2(350, 15), Vector2(388, 37), Vector2(428, 60)]],
}

var welt = null
var haus_ort := Vector2.ZERO   # Kachelmitte vom Schalthaus neben der Station
var teile: Array = []      # [Art, Kachel, gespiegelt], vom Kraftwerk zur Stadt
var _knoten: Array = []
var _draehte: Node2D = null
var _sig := 0
var _takt := 0.0
var _da := true

func zeigen(an: bool) -> void:
	_da = an
	for n in _knoten:
		n.visible = an
	if _draehte != null:
		_draehte.visible = an

func _process(delta: float) -> void:
	_takt -= delta
	if _takt > 0.0:
		return
	_takt = 3.0
	var sig: int = hash([welt.strassen.size(), welt.haus_flaechen.size(), welt.land.size(), welt.schienen.size(), welt.wege.size(), welt.bach.size(), welt.wanderwege.size()])
	if sig != _sig:
		_sig = sig
		_bauen()

# Umspannstation oder Schalthaus unter diesem Punkt der Karte?
func unter(p: Vector2) -> bool:
	return _da and _knoten.any(func(n): return n is Sprite2D and n.has_meta("station") and (n as Sprite2D).get_rect().has_point((p - n.position) / n.scale))

func _besetzt() -> Dictionary:
	var l: Dictionary = welt.land_felder()
	for d in [welt.strassen, welt.schienen, welt.wege, welt.bach, welt.wanderwege, welt.orte_zu]:
		l.merge(d)
	for h in welt.haus_flaechen.values():
		for x in int(h[1]):
			for y in int(h[1]):
				l[(h[0] as Vector2i) + Vector2i(x, y)] = true
	return l

# Naechstes freies Quadrat (groesse) um k
func _frei(k: Vector2i, groesse: int, zu: Dictionary) -> Vector2i:
	for r in 9:
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var t: Vector2i = k + Vector2i(dx, dy)
				var ok := true
				for x in groesse:
					for y in groesse:
						var f: Vector2i = t + Vector2i(x, y)
						if zu.has(f) or welt.boden.get(f, "gras") != "gras" or welt.draussen_zu(f):
							ok = false
				if ok:
					return t
	return k

func _bauen() -> void:
	var zu: Dictionary = _besetzt()
	var start: Vector2 = welt.hochalm.schlucht_ort(HausOrt)
	var d: Vector2 = start - welt.iso(welt.Hochalm.SCHLUCHT) + Vector2(0, 40)
	var von: Vector2 = welt.Hochalm.SCHLUCHT + Vector2(d.x / 64.0 + d.y / 32.0, d.y / 32.0 - d.x / 64.0)   # Kachel unter dem Krafthaus
	var station: Vector2i = _frei(ZIEL, 3, zu)
	var neu: Array = []
	var bis := Vector2(station) + Vector2(1.5, 1.5)
	var n: int = maxi(1, int(von.distance_to(bis) / ABSTAND))
	for i in n:
		var p: Vector2 = von.lerp(bis, (i + 0.35) / n)
		neu.append(["mast", Vector2(_frei(Vector2i(p.floor()), 1, zu)) + Vector2(0.5, 0.5)])
	neu.append(["station", bis])
	for x in 3:   # das Schalthaus steht daneben, dort kommt kein Mast hin
		for y in 3:
			zu[station + Vector2i(x, y)] = true
	var haus: Vector2i = _frei(station + Vector2i(-1, 3), 2, zu)
	haus_ort = Vector2(haus) + Vector2(1.0, 1.0)
	for x in 2:
		for y in 2:
			zu[haus + Vector2i(x, y)] = true
	var m: int = maxi(1, int(bis.distance_to(Vector2(STADT)) / 4.5))
	for i in mini(m, 4):
		var p: Vector2 = bis.lerp(Vector2(STADT), (i + 1.0) / m)
		neu.append(["holz", Vector2(_frei(Vector2i(p.floor()), 1, zu)) + Vector2(0.5, 0.5)])
	var davor: Vector2 = von
	for t in neu:   # Querarme quer zur Leitung
		var r: Vector2 = t[1] - davor
		t.append(t[0] != "station" and absf(r.y) > absf(r.x))
		davor = t[1]
	teile = neu
	_zeigen_neu(start)

func _haken(t: Array) -> Array:
	var a: Array = ARTEN[t[0]]
	var fuss: Vector2 = welt.iso(t[1])
	return a[3].map(func(h): return fuss + (h - a[2]) * Vector2(-1.0 if t[2] else 1.0, 1.0) * a[1])

func _zeigen_neu(start: Vector2) -> void:
	_weg()
	for t in teile:
		var a: Array = ARTEN[t[0]]
		var s := Sprite2D.new()
		s.texture = load("res://assets/landschaft/%s.png" % a[0])
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		s.centered = false
		s.flip_h = t[2]
		s.offset = Vector2(-(s.texture.get_width() - a[2].x), -a[2].y) if t[2] else -a[2]
		s.scale = Vector2.ONE * float(a[1])
		if t[0] == "mast":
			s.self_modulate = Color(0.72, 0.74, 0.8)   # dunkler, sonst verschwindet das feine Gitter in der Wiese
		if t[0] == "station":
			s.set_meta("station", true)
		s.position = welt.iso(t[1])
		s.visible = _da
		welt._ebene.add_child(s)
		_knoten.append(s)
	_haus()
	var seile: Array = []   # [von, bis, Durchhang]
	var davor: Array = [start, start + Vector2(4, 3), start + Vector2(8, 6), start + Vector2(12, 9)]
	var davor_k := Vector2.ZERO
	for i in teile.size():
		var t: Array = teile[i]
		var h: Array = _haken(t)
		if t[0] == "station":
			var g: Array = _geruest(t, (t[1] - davor_k).normalized())
			_spannen(seile, davor, g, 14.0)
			_spannen(seile, g, h, 6.0)   # kurz hinunter zum Trafo
		else:
			_spannen(seile, davor, h, 14.0)
		davor = h
		davor_k = t[1]
	_draehte = Node2D.new()
	_draehte.z_index = 3   # hoch oben, ueber Haeusern und Baeumen
	_draehte.visible = _da
	_draehte.draw.connect(func():
		for s in seile:
			var p := PackedVector2Array()
			var durch: float = minf(s[2], s[0].distance_to(s[1]) * 0.06)
			for i in 13:
				p.append((s[0] as Vector2).lerp(s[1], i / 12.0) + Vector2(0, durch * 4.0 * (i / 12.0) * (1.0 - i / 12.0)))
			_draehte.draw_polyline(p, Color(0.25, 0.26, 0.3, 0.75), 0.9, true))
	welt._ebene.add_child(_draehte)

# Schalthaus mit Kiesweg zur Station (Wunsch des Nutzers 1.1.2027), Bild aus tools/strom_schneiden.py
func _haus() -> void:
	var station: Vector2 = welt.iso(teile.filter(func(t): return t[0] == "station")[0][1])
	var tuer: Vector2 = welt.iso(haus_ort) + Vector2(-34, 22)
	var weg := Node2D.new()
	weg.position.y = minf(station.y, tuer.y) - 60.0   # liegt unter allem, was hier steht
	weg.visible = _da
	weg.draw.connect(func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		var von: Vector2 = tuer - weg.position
		var nach: Vector2 = station + Vector2(-40, 30) - weg.position
		for i in 60:
			var q: Vector2 = von.lerp(nach, i / 59.0) + Vector2(rng.randf_range(-7, 7), rng.randf_range(-4, 4) + sin(i / 59.0 * PI) * 22.0)
			weg.draw_circle(q, rng.randf_range(5, 10), Color(0.66, 0.62, 0.52, 0.55))
		for i in 70:
			var q: Vector2 = von.lerp(nach, rng.randf()) + Vector2(rng.randf_range(-8, 8), rng.randf_range(-4, 4))
			weg.draw_circle(q + Vector2(0, sin(clampf((q.x - von.x) / (nach.x - von.x), 0.0, 1.0) * PI) * 22.0), rng.randf_range(1, 2.2), Color(0.5, 0.47, 0.4, 0.8)))
	welt._ebene.add_child(weg)
	_knoten.append(weg)
	var s := Sprite2D.new()
	s.texture = load("res://assets/landschaft/umspann_haus.png")
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.centered = false
	s.offset = Vector2(-300, -470)
	s.scale = Vector2.ONE * 0.32
	s.set_meta("station", true)
	s.position = welt.iso(haus_ort)
	s.visible = _da
	welt._ebene.add_child(s)
	_knoten.append(s)

# Jeder Draht zum passenden Haken: beide Seiten quer zur Leitung sortiert, so kreuzt sich nichts
func _spannen(seile: Array, von: Array, bis: Array, durch: float) -> void:
	var mitte := func(a: Array) -> Vector2: return a.reduce(func(s, q): return s + q, Vector2.ZERO) / a.size()
	var r: Vector2 = (mitte.call(bis) - mitte.call(von)).normalized()
	var quer := func(a: Vector2, b: Vector2) -> bool: return r.cross(a) < r.cross(b)
	var v: Array = von.duplicate()
	var z: Array = bis.duplicate()
	v.sort_custom(quer)
	z.sort_custom(quer)
	var n: int = mini(v.size(), z.size())
	for i in n:
		seile.append([v[i * v.size() / n], z[i * z.size() / n], durch])

# Stahlgeruest an der Umspannstation: dort endet die Hochspannung. Gibt die vier Punkte der Isolatoren zurueck
func _geruest(t: Array, r: Vector2) -> Array:
	var k: Vector2 = t[1] - r * 1.25
	var q := Vector2(-r.y, r.x) * 0.95
	var a: Vector2 = welt.iso(k - q)
	var b: Vector2 = welt.iso(k + q)
	var hoch := Vector2(0, -96)
	var n := Node2D.new()
	n.position = (a + b) / 2.0
	n.visible = _da
	a -= n.position
	b -= n.position
	var punkte: Array = []
	for i in 4:
		punkte.append(a.lerp(b, 0.12 + i * 0.253) + hoch + Vector2(0, 11))
	n.draw.connect(func():
		var rand := Color(0.17, 0.18, 0.2)
		var stahl := Color(0.56, 0.58, 0.6)
		var stab := func(von: Vector2, bis: Vector2, dick: float):
			n.draw_line(von, bis, rand, dick + 1.6, true)
			n.draw_line(von, bis, stahl, dick, true)
		for fuss in [a, b]:
			n.draw_rect(Rect2(fuss + Vector2(-8, -3), Vector2(16, 7)), Color(0.72, 0.71, 0.66))
			n.draw_rect(Rect2(fuss + Vector2(-8, -3), Vector2(16, 7)), rand, false, 1.0)
			for s in [-5.0, 5.0]:
				stab.call(fuss + Vector2(s, 0), fuss + hoch + Vector2(s * 0.5, -6), 1.8)
			for i in 6:
				var y: float = i / 6.0
				var seite: float = 1.0 if i % 2 == 0 else -1.0
				stab.call(fuss + hoch * y + Vector2(-5.0 * seite * (1.0 - y * 0.5), 0), fuss + hoch * (y + 1.0 / 6.0) + Vector2(5.0 * seite * (1.0 - y * 0.5), 0), 1.0)
		stab.call(a + hoch, b + hoch, 2.2)
		stab.call(a + hoch + Vector2(0, -9), b + hoch + Vector2(0, -9), 1.6)
		for i in 9:
			stab.call(a.lerp(b, i / 9.0) + hoch + Vector2(0, -9.0 * (i % 2)), a.lerp(b, (i + 1) / 9.0) + hoch + Vector2(0, -9.0 * ((i + 1) % 2)), 1.0)
		for p in punkte:
			n.draw_line(p + Vector2(0, -11), p, rand, 1.5)
			for j in 3:
				n.draw_circle(p + Vector2(0, -8 + j * 3.5), 2.6, Color(0.45, 0.25, 0.17)))
	welt._ebene.add_child(n)
	_knoten.append(n)
	return punkte.map(func(p): return p + n.position)

func _weg() -> void:
	for n in _knoten:
		if is_instance_valid(n):
			n.queue_free()
	_knoten.clear()
	if _draehte != null and is_instance_valid(_draehte):
		_draehte.queue_free()
	_draehte = null

func _exit_tree() -> void:
	_weg()
