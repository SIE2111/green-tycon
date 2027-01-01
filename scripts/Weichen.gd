extends Node2D
# Die Weichen vom grossen Gleis auf Max' eigenes Gleis (Wunsch des Nutzers 29.12.2026): Die Schienen liegen so, wie die Weiche
# gestellt ist, und daneben zeigt eine kleine Tafel die Richtung. Antippen der Tafel stellt um (BuildingMap._weiche_umstellen).
# Liegt ueber dem grossen Gleis (Kind von Bahn.gd), Stellwerk.gd schaut regelmaessig nach.

const Strich := preload("res://scripts/Strich.gd")
const Kiesbett := preload("res://scripts/Kiesbett.gd")
const GRUEN := Color(0.35, 0.95, 0.45)
const GRAU := Color(0.55, 0.57, 0.6)
const HOCH := 58.0
const RUND := 21.0

var welt
var offen := false
var _alle: Array = []       # je Weiche {"k", "bogen", "spitze", "vor": Richtung in y auf dem grossen Gleis}
var _tafeln: Array = []

func _ready() -> void:
	Kiesbett.vorbereiten(self)

func setze(kacheln: Array, ist_offen: bool) -> void:
	if ist_offen == offen and kacheln == _alle.map(func(e): return e["k"]):
		return
	offen = ist_offen
	_alle.clear()
	for t in _tafeln:
		t.queue_free()
	_tafeln.clear()
	for k in kacheln:
		_dazu(k)
	queue_redraw()

func _exit_tree() -> void:
	for t in _tafeln:
		if is_instance_valid(t):
			t.queue_free()

func _dazu(k: Vector2i) -> void:
	for d in welt.schraeg_von("gleis", k):
		if (k + d).x != welt.bahn.spalte or welt.schienen.has(k + d):
			continue
		# derselbe Bogen wie in Schienen.gd
		var xh: float = welt.bahn.bahnhof.x + welt.bahn.GLEIS
		var ecke: Vector2 = Vector2(k) + Vector2(0.5, 0.5) + Vector2(d) * 0.5
		var dv := Vector2(d).normalized()
		var spitze: Vector2 = ecke + dv * absf((xh - ecke.x) / dv.x)
		var ziel := Vector2(xh, spitze.y + signf(dv.y) * 0.6)
		var bogen: Array = [Vector2(k) + Vector2(0.5, 0.5)]
		for i in 13:
			var t: float = i / 12.0
			bogen.append(ecke.lerp(spitze, t).lerp(spitze.lerp(ziel, t), t))
		_alle.append({"k": k, "bogen": bogen, "ziel": ziel, "vor": signf(dv.y)})
		var tafel := Node2D.new()
		# hinter dem grossen Gleis, damit der Zug davor vorbeifaehrt
		tafel.position = welt.iso(Vector2(xh - 0.75, ziel.y))
		tafel.draw.connect(_zeichne_tafel.bind(tafel, Vector2(0, -signf(dv.y)), -dv))
		welt._ebene.add_child(tafel)
		_tafeln.append(tafel)
		return

# Kachel der Weiche, deren Tafel an dieser Stelle der Karte steht
func unter(p: Vector2) -> bool:
	return _tafeln.any(func(t): return Rect2(t.position + Vector2(-26, -HOCH - 26), Vector2(52, HOCH + 34)).has_point(p))

func _iso(v: Vector2) -> Vector2:
	return welt.iso(v)

func _draw() -> void:
	if _alle.is_empty():
		return
	var st = Strich.new()
	for e in _alle:
		var ziel: Vector2 = e["ziel"]
		var xh: float = ziel.x
		var vor: float = e["vor"]
		var bogen: Array = e["bogen"]
		var von: float = ziel.y + vor * 0.25                # ein Stueck vor der Spitze
		var bis: float = (bogen[1] as Vector2).y - vor * 0.3
		var y0: float = minf(von, bis)
		var y1: float = maxf(von, bis)
		# Schotter und Schwellen frisch darueber, dann nur die Schienen, die gerade gelten
		st.zeichne(self)
		var kies := Kiesbett.new()
		kies.strecke(welt, [Vector2(xh, y0), Vector2(xh, y1)])
		kies.zeichne(self)
		var y: float = y0 + 0.1
		while y < y1:
			st.linie(_iso(Vector2(xh - 0.28, y)), _iso(Vector2(xh + 0.28, y)), Kiesbett.SCHWELLE_RAND, 5.4)
			st.linie(_iso(Vector2(xh - 0.28, y)), _iso(Vector2(xh + 0.28, y)), Kiesbett.SCHWELLE, 3.2)
			y += 0.27
		var luecke: float = 0.55   # die andere Richtung ist an der Weiche unterbrochen
		var gerade: Array = []
		var krumm: Array = []
		if offen:
			gerade = [[ziel.y + vor * 0.25, ziel.y], [ziel.y - vor * luecke, bis]]
			krumm = bogen
		else:
			gerade = [[von, bis]]
			for p in bogen:
				if absf(p.x - xh) > 0.5:
					krumm.append(p)
		for ab in [-0.17, 0.17]:
			for g in gerade:
				_schiene(st, PackedVector2Array([_iso(Vector2(xh + ab, g[0])), _iso(Vector2(xh + ab, g[1]))]))
			if krumm.size() > 1:
				_schiene(st, _versetzt(krumm, ab))
	st.zeichne(self)

func _schiene(st, p: PackedVector2Array) -> void:
	st.zug(p, Kiesbett.SCHIENE, 3.6)
	for i in p.size():
		p[i] += Vector2(0, -1.5)
	st.zug(p, Kiesbett.SCHIENE_GLANZ, 1.6)

func _versetzt(linie: Array, ab: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in linie.size():
		var r: Vector2 = ((linie[mini(i + 1, linie.size() - 1)] as Vector2) - linie[maxi(i - 1, 0)]).normalized()
		p.append(_iso(linie[i] + Vector2(-r.y, r.x) * ab))
	return p

# Runde Tafel: beide Wege so, wie sie auf der Karte liegen, der gestellte ist gruen mit Pfeil
func _zeichne_tafel(t: Node2D, gerade: Vector2, ab: Vector2) -> void:
	var m := Vector2(0, -HOCH)
	t.draw_line(Vector2.ZERO, m, Color(0.33, 0.35, 0.38), 4.0)
	t.draw_circle(m, RUND + 2.5, Color(0.95, 0.94, 0.9), true, -1.0, true)
	t.draw_circle(m, RUND, Color(0.1, 0.12, 0.14), true, -1.0, true)
	var a: Vector2 = (_iso(gerade) - _iso(Vector2.ZERO)).normalized()
	var b: Vector2 = (_iso(ab) - _iso(Vector2.ZERO)).normalized()
	var fuss: Vector2 = m - a * RUND * 0.75
	var knick: Vector2 = m - a * RUND * 0.15
	var wege: Array = [[a, not offen], [b, offen]]
	if not offen:
		wege.reverse()
	for w in wege:   # der gestellte Weg liegt oben
		var ende: Vector2 = knick + (w[0] as Vector2) * RUND * (0.72 if w[1] else 0.6)
		var farbe: Color = GRUEN if w[1] else GRAU
		t.draw_polyline(PackedVector2Array([fuss, knick, ende]) if w[1] else PackedVector2Array([knick, ende]), farbe, 5.0 if w[1] else 3.0, true)
		if w[1]:
			var q: Vector2 = (w[0] as Vector2).orthogonal() * 6.5
			t.draw_colored_polygon(PackedVector2Array([ende + (w[0] as Vector2) * 7.0, ende - (w[0] as Vector2) * 3.0 + q, ende - (w[0] as Vector2) * 3.0 - q]), farbe)
