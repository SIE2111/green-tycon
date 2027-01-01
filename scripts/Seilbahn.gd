extends Node2D
# Stadt-Projekt „Seilbahn auf den Berg“ (Wunsch des Nutzers 1.1.2027, ab 1990; StadtProjekte.gd): Talstation an der Strasse,
# Bergstation auf der Alm, dazwischen zwei Stuetzen und fahrende Gondeln. Ohne Bilder gezeichnet; gemalte Teile
# (docs/seilbahn_staumauer_bogen.md): assets/landschaft/seilbahn_tal.png, _berg.png, _stuetze.png und _gondel.png.
const PLATZ := "talstation"   # Kennung des Gebaeudes
const ALM := Vector2(672, 826)                                # Bergstation (Punkte im 1400er Bergbild, Berg.kachel)
const STUETZEN := [Vector2(520, 1136), Vector2(616, 938)]     # von unten nach oben
const HOCH := 104.0        # Seil ueber dem Boden an den Stuetzen
const STATION_HOCH := 62.0
const SPUR := 19.0         # halber Abstand der zwei Seile
const TEMPO := 85.0        # Punkte je Sekunde
const GONDELN := 10
const RAD_TAL := Vector2(-51, -62)   # gelbes Umlenkrad in den gemalten Stationen, ab der Mitte am Boden; die Talstation steht gespiegelt
const RAD_BERG := Vector2(26, -48)   # die Tore zeigen zum Seil
const RAND := Color(0.16, 0.17, 0.18)
const FARBEN := [Color(0.84, 0.22, 0.18), Color(0.95, 0.76, 0.2), Color(0.22, 0.5, 0.78)]
const BILD := "res://assets/landschaft/seilbahn_%s.png"

var welt = null
var fertig := false
var teil := 0.0            # so weit ist der Bau: Talstation, Stuetzen, Bergstation, Seil, am Ende die Gondeln
var ort := Vector2i.ZERO
var _weg := PackedVector2Array()
var _laenge := 0.0
var _t := 0.0
var _fest := Node2D.new()
var _tal := Node2D.new()
var _tal_ort := Vector2.ZERO
var _bilder := {}

func richte_ein(w, kachel: Vector2i, g: int) -> void:
	welt = w
	ort = kachel
	var berg = load("res://scripts/Berg.gd")
	_tal_ort = w.iso(Vector2(kachel) + Vector2.ONE * g / 2.0)
	for n in ["tal", "berg", "stuetze", "gondel"]:
		if ResourceLoader.exists(BILD % n):
			_bilder[n] = load(BILD % n)
	var punkte: Array = [_tal_ort + (RAD_TAL if _bilder.has("tal") else Vector2(0, -STATION_HOCH))]
	for s in STUETZEN:
		punkte.append(w.iso(berg.kachel(s)) + Vector2(0, -HOCH))
	punkte.append(w.iso(berg.kachel(ALM)) + (RAD_BERG if _bilder.has("berg") else Vector2(0, -STATION_HOCH)))
	for i in punkte.size() - 1:   # zwischen den Stuetzen haengt das Seil durch
		for j in 16:
			var f: float = j / 16.0
			_weg.append((punkte[i] as Vector2).lerp(punkte[i + 1], f) + Vector2(0, 4.0 * f * (1.0 - f) * (punkte[i] as Vector2).distance_to(punkte[i + 1]) * 0.05))
	_weg.append(punkte.back())
	for i in _weg.size() - 1:
		_laenge += _weg[i].distance_to(_weg[i + 1])
	position.y = w.mitte_y(Vector2(kachel), g, g) + 2.0
	_fest.position.y = w.berg.position.y + 1.5
	_fest.draw.connect(_zeichne_fest)
	_tal.position.y = position.y - 1.0
	_tal.draw.connect(func():
		if teil > 0.0:
			_station(_tal, _tal_ort - _tal.position, 1.25))
	for n in [_fest, _tal]:
		n.material = w._berg_mat
		n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		w._ebene.add_child(n)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_fest.texture_filter = texture_filter

func setze(t: float) -> void:
	if is_equal_approx(t, teil):
		return
	teil = t
	fertig = t >= 1.0
	_tal.modulate.a = clampf(0.35 + t * 2.6, 0.0, 1.0)
	for n in [self, _fest, _tal]:
		n.queue_redraw()

func weg() -> void:
	for n in [_fest, _tal, self]:
		n.queue_free()

func _process(delta: float) -> void:
	if not fertig or welt.verkehr == null:
		return
	_t = fposmod(_t + delta * TEMPO, 2.0 * _laenge)
	for i in range(0, _weg.size(), 6):   # auch wenn nur ein Stueck im Bild ist
		if welt.verkehr.zu_sehen(_weg[i]):
			queue_redraw()
			return

func _ort(s: float) -> Vector2:
	for i in _weg.size() - 1:
		var d: float = _weg[i].distance_to(_weg[i + 1])
		if s <= d:
			return _weg[i].lerp(_weg[i + 1], s / d)
		s -= d
	return _weg[-1]

func _draw() -> void:
	if teil < 0.85:
		return
	for seite in [-1.0, 1.0]:
		var p := PackedVector2Array()
		for q in _weg:
			p.append(q - position + Vector2(seite * SPUR, 0))
		draw_polyline(p, Color(0.15, 0.15, 0.17), 2.6)
	if not fertig:
		return
	for i in GONDELN:
		var s: float = fposmod(_t + i * 2.0 * _laenge / GONDELN, 2.0 * _laenge)
		var hinauf: bool = s < _laenge
		if not hinauf:
			s = 2.0 * _laenge - s
		var da: float = clampf((minf(s, _laenge - s) - 12.0) / 34.0, 0.0, 1.0)   # in der Station verschwindet sie
		if da > 0.0:
			_gondel(_ort(s) - position + Vector2(-SPUR if hinauf else SPUR, 0), FARBEN[i % FARBEN.size()], da)

func _gondel(o: Vector2, f: Color, da: float) -> void:
	if _bilder.has("gondel"):
		var tex: Texture2D = _bilder["gondel"]
		var g: Vector2 = tex.get_size() * 62.0 / tex.get_height()
		draw_texture_rect(tex, Rect2(o - Vector2(g.x * 0.55, 5), g), false, Color(1, 1, 1, da))
		return
	var rand := Color(RAND, da)
	draw_line(o, o + Vector2(0, 17), rand, 3.0)
	draw_rect(Rect2(o + Vector2(-6, -3), Vector2(12, 5)), rand)
	draw_rect(Rect2(o + Vector2(-17, 15), Vector2(34, 33)), rand)
	draw_rect(Rect2(o + Vector2(-15, 17), Vector2(30, 29)), Color(f, da))
	draw_rect(Rect2(o + Vector2(-13, 20), Vector2(12, 13)), Color(0.72, 0.88, 0.94, da))
	draw_rect(Rect2(o + Vector2(1, 20), Vector2(12, 13)), Color(0.72, 0.88, 0.94, da))
	draw_circle(o + Vector2(-7, 30), 3.6, Color(0.9, 0.72, 0.58, da))   # Fahrgast
	draw_rect(Rect2(o + Vector2(-15, 37), Vector2(30, 3)), Color(1, 1, 1, 0.8 * da))

func _zeichne_fest() -> void:
	var berg = load("res://scripts/Berg.gd")
	var ab: Vector2 = _fest.position
	if teil > 0.65:
		_station(_fest, welt.iso(berg.kachel(ALM)) - ab, 1.0)
	for i in STUETZEN.size():
		if teil < 0.3 + 0.2 * i:
			break
		var s: Vector2 = STUETZEN[i]
		var o: Vector2 = welt.iso(berg.kachel(s)) - ab
		if _bilder.has("stuetze"):
			var g: Vector2 = _bilder["stuetze"].get_size() * HOCH / 0.69 / _bilder["stuetze"].get_height()   # die Rollen liegen auf Seilhoehe
			_fest.draw_texture_rect(_bilder["stuetze"], Rect2(o - Vector2(g.x / 2.0, g.y * 0.91), g), false)
			continue
		_fest.draw_rect(Rect2(o + Vector2(-15, -5), Vector2(30, 11)), RAND)
		_fest.draw_rect(Rect2(o + Vector2(-13, -4), Vector2(26, 8)), Color(0.68, 0.68, 0.65))
		var kopf: Vector2 = o + Vector2(0, -HOCH)
		for st in [[5.0, RAND], [2.6, Color(0.66, 0.70, 0.72)]]:
			_fest.draw_line(o + Vector2(-9, -3), kopf + Vector2(-4, 0), st[1], st[0])
			_fest.draw_line(o + Vector2(9, -3), kopf + Vector2(4, 0), st[1], st[0])
			for j in 4:   # Streben
				var f: float = 0.12 + j * 0.21
				var b: float = lerpf(9.0, 4.0, f) * (1.0 if j % 2 == 0 else -1.0)
				_fest.draw_line(o + Vector2(-b, -HOCH * f), o + Vector2(b * 0.8, -HOCH * (f + 0.21)), st[1], st[0] * 0.6)
			_fest.draw_line(kopf + Vector2(-SPUR - 5, 0), kopf + Vector2(SPUR + 5, 0), st[1], st[0] * 1.5)

# Holzhaus mit offenem Tor fuer die Gondeln, o = Mitte der Grundflaeche
func _station(n: Node2D, o: Vector2, m: float) -> void:
	var bild: String = "berg" if n == _fest else "tal"
	if _bilder.has(bild):
		var g: Vector2 = _bilder[bild].get_size() * 190.0 * m / _bilder[bild].get_width()
		n.draw_set_transform(o, 0.0, Vector2(-1.0 if bild == "tal" else 1.0, 1.0))
		n.draw_texture_rect(_bilder[bild], Rect2(Vector2(-g.x / 2.0, 42.0 - g.y), g), false)
		n.draw_set_transform(Vector2.ZERO)
		return
	var r := Vector2(64, -32) * m
	var l := Vector2(-64, -32) * m
	var h := Vector2(0, -58) * m
	var v: Vector2 = o - (r + l) / 2.0
	var platte: Vector2 = o
	_f(n, [platte + Vector2(0, 42) * m, platte + Vector2(84, 0) * m, platte + Vector2(0, -42) * m, platte + Vector2(-84, 0) * m], Color(0.7, 0.68, 0.62))
	_f(n, [v, v + r, v + r + h, v + h], Color(0.80, 0.60, 0.38))
	_f(n, [v, v + l, v + l + h, v + h], Color(0.62, 0.44, 0.27))
	for i in range(1, 5):   # Holzbretter
		n.draw_line(v + h * i / 5.0, v + r + h * i / 5.0, Color(0.5, 0.34, 0.2, 0.6), 1.5)
		n.draw_line(v + h * i / 5.0, v + l + h * i / 5.0, Color(0.38, 0.25, 0.15, 0.6), 1.5)
	_f(n, [v + r * 0.16, v + r * 0.84, v + r * 0.84 + h * 0.86, v + r * 0.16 + h * 0.86], Color(0.17, 0.18, 0.2))   # Tor
	n.draw_set_transform(v + r * 0.5 + h * 0.62, 0.0, Vector2(1.0, 0.55))   # Umlenkrad
	n.draw_circle(Vector2.ZERO, 20.0 * m, Color(0.85, 0.65, 0.15))
	n.draw_circle(Vector2.ZERO, 14.0 * m, Color(0.17, 0.18, 0.2))
	n.draw_circle(Vector2.ZERO, 4.0 * m, Color(0.85, 0.65, 0.15))
	n.draw_set_transform(Vector2.ZERO)
	_f(n, [v + l * 0.16, v + l * 0.38, v + l * 0.38 + h * 0.62, v + l * 0.16 + h * 0.62], Color(0.36, 0.22, 0.13), 1.5)
	_f(n, [v + l * 0.52 + h * 0.3, v + l * 0.86 + h * 0.3, v + l * 0.86 + h * 0.68, v + l * 0.52 + h * 0.68], Color(0.58, 0.79, 0.87), 1.5)
	var k := func(p: Vector2) -> Vector2: return o + (p - o) * 1.16 + h
	var first := Vector2(0, -34) * m
	var f1: Vector2 = k.call(v + r / 2.0) + first
	var f2: Vector2 = k.call(v + r / 2.0 + l) + first
	_f(n, [k.call(v + r), k.call(v + r + l), f2, f1], Color(0.25, 0.34, 0.30))
	_f(n, [k.call(v), k.call(v + l), f2, f1], Color(0.36, 0.47, 0.41))
	_f(n, [k.call(v), k.call(v + r), f1], Color(0.80, 0.60, 0.38))

func _f(n: Node2D, p: Array, farbe: Color, dick: float = 2.5) -> void:
	n.draw_colored_polygon(PackedVector2Array(p), farbe)
	n.draw_polyline(PackedVector2Array(p + [p[0]]), RAND, dick)
