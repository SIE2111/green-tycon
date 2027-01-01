extends Node2D
# Die Hochalm hinter dem grossen Berg (Wunsch des Nutzers 31.12.2026): Der grosse Eisenbahnkreis laeuft durch einen Tunnel,
# oben sind vier Plaetze fuer Windraeder, ab 1990 klettern Leute an der Felswand.
# Bild und Bogen: tools/hochalm_schneiden.py (Bogen B5). Alles auf der Alm liegt in `oben`, gleich nach dem Bergbild.

const ORT := Vector2i(50, -48)     # davor bleibt Platz fuer den Bach vom grossen Berg
const GROESSE := 18
const TUNNEL := Vector2(8.75, 16.2)           # Mitte der Oeffnung (Kacheln ab ORT)
const TUNNEL_ECKE := Vector2(-580, -618)     # linke obere Ecke von hochalm_tunnel.png, von der vordersten Ecke aus
const TUNNEL_ECKE_BREIT := Vector2(-719, -685)   # mit Doppelgleis
var _bogen: Sprite2D = null
var _takt := 0.0
# Bauplatz -> Mitte im Bild (Kacheln ab ORT, druckt tools/hochalm_schneiden.py)
const PLAETZE := {
	"bauplatz_hochalm": Vector2(3.12, -1.6), "bauplatz_hochalm2": Vector2(-1.05, 2.58),
	"bauplatz_hochalm3": Vector2(7.18, 2.46), "bauplatz_hochalm4": Vector2(3.26, 6.38),
}
const KLETTERN_AB := 1990
# Die Schlucht zwischen den beiden Bergen (Wunsch des Nutzers 1.1.2027, nur Schmuck): Mitte in Kacheln, Massstab, Feld, das frei bleibt
const SCHLUCHT := Vector2(49.75, -34.35)
const SCHLUCHT_MASS := 0.68
const SCHLUCHT_FELD := Rect2i(46, -37, 6, 10)   # dort baut niemand
var schlucht: Sprite2D = null
var damm: Node2D = null              # Staumauer.gd
# Der Bach vom grossen Berg laeuft ueber die Wiese und faellt als Wasserfall in den Fluss der Schlucht (Punkte in schlucht.png, Breite)
const FALL := [[Vector2(-22, 425), 20.0], [Vector2(30, 462), 18.0], [Vector2(110, 482), 16.0], [Vector2(200, 482), 15.0], [Vector2(260, 486), 15.0], [Vector2(292, 500), 15.0], [Vector2(306, 545), 14.0], [Vector2(312, 600), 16.0],
	[Vector2(335, 645), 18.0], [Vector2(400, 690), 20.0], [Vector2(470, 715), 22.0]]
# Kletterrouten: unten, oben, Platz der Sicherung (Punkte im 1400er Bild)
const ROUTEN := [[Vector2(905, 770), Vector2(880, 588), Vector2(925, 790)], [Vector2(1052, 690), Vector2(1068, 520), Vector2(1030, 712)], [Vector2(830, 730), Vector2(812, 590), Vector2(850, 806)],
	[Vector2(570, 707), Vector2(590, 560), Vector2(552, 738)], [Vector2(956, 668), Vector2(939, 543), Vector2(985, 700)], [Vector2(322, 668), Vector2(342, 520), Vector2(300, 700)]]
const BILD := "res://assets/verkehr/%s.png"
const FARBEN := [[Color(0.85, 0.2, 0.18), Color(0.2, 0.68, 0.68), Color(0.45, 0.45, 0.48)], [Color(0.95, 0.8, 0.2), Color(0.95, 0.52, 0.18), Color(0.2, 0.26, 0.45)],
	[Color(0.2, 0.4, 0.8), Color(0.6, 0.8, 0.5), Color(0.45, 0.32, 0.22)], [Color(0.95, 0.5, 0.15), Color(0.5, 0.35, 0.65), Color(0.15, 0.15, 0.18)]]
const MENSCH := 46.0   # groesser als in der Stadt, sonst sieht man sie an der grossen Wand kaum (31.12.2026)

var welt = null
var oben := Node2D.new()
var _wand := Node2D.new()
var _wer: Array = []        # je Route: {f = 0 unten bis 1 oben, warten, t}
var _bilder := {}

static func platz(oid: String) -> bool:
	return PLAETZE.has(oid)

# Im Berg: dort sieht man die Waggons nicht
static func im_tunnel(p: Vector2) -> bool:
	return p.x > ORT.x + 0.8 and p.x < ORT.x + 11.0 and p.y > ORT.y + 5.0 and p.y < ORT.y + TUNNEL.y - 0.9

# Punkt im 1400er Bild -> Bildschirm der Karte
func _ort(p: Vector2) -> Vector2:
	return welt.unten(ORT, GROESSE) + Vector2((p.x - 700.0) * 2304.0 / 1400.0, p.y * 2304.0 / 1400.0 - 1612.0)

func richte_ein(w) -> void:
	welt = w
	position.y = w.mitte_y(Vector2(ORT), GROESSE, GROESSE) + 1.0
	_wand.position = -position
	_wand.draw.connect(_zeichne)
	_wand.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_wand)
	oben.position = -position
	oben.y_sort_enabled = true
	add_child(oben)
	var bogen := Sprite2D.new()   # Mauer und Fels vor den Waggons
	bogen.texture = load("res://assets/landschaft/hochalm_tunnel.png")
	bogen.centered = false
	bogen.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	bogen.position = w.iso(Vector2(ORT) + TUNNEL + Vector2(0, 0.3))
	bogen.offset = w.unten(ORT, GROESSE) + TUNNEL_ECKE - bogen.position
	bogen.material = w._berg_mat
	w._ebene.add_child(bogen)
	_bogen = bogen
	if w.land.any(func(l): return l[0] == "gebirge"):
		schlucht = Sprite2D.new()
		schlucht.texture = load("res://assets/landschaft/schlucht_fels.png")   # mit Felswaenden bis zum Boden (tools/schlucht_waende.py)
		schlucht.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		schlucht.scale = Vector2.ONE * SCHLUCHT_MASS
		schlucht.position = Vector2(w.iso(SCHLUCHT).x, position.y + 2.0)   # ueber dem Rand beider Berge
		schlucht.offset = Vector2(0, (w.iso(SCHLUCHT).y - schlucht.position.y) / SCHLUCHT_MASS + (schlucht.texture.get_height() - 795) / 2.0)
		schlucht.material = w._berg_mat
		w._ebene.add_child(schlucht)
		_wasserfall()
		_wehr()
	for i in ROUTEN.size():
		_wer.append({"f": randf(), "warten": 0.0, "t": randf()})
	for n in ["kletter_1", "kletter_2", "kletter_3", "sichern"]:
		for i in [1, 2]:
			var pfad: String = BILD % ("%s_%d" % [n, i])
			if ResourceLoader.exists(pfad):
				_bilder["%s_%d" % [n, i]] = load(pfad)

# Punkt in schlucht.png -> Bildschirm der Karte
func schlucht_ort(p: Vector2) -> Vector2:
	return welt.iso(SCHLUCHT) + (p - Vector2(734, 397.5)) * SCHLUCHT_MASS

# Stadt-Projekt „Staumauer und Wasserkraftwerk“ (StadtProjekte.gd): 0 = nicht da, bis 1 = fertig
func setze_damm(da: float) -> void:
	if schlucht == null:
		return
	if damm == null and da > 0.0:
		damm = preload("res://scripts/Staumauer.gd").new()
		damm.position = (schlucht_ort(Vector2.ZERO) - schlucht.position) / SCHLUCHT_MASS
		damm.material = welt._berg_mat
		schlucht.add_child(damm)
	if damm != null:
		damm.visible = da > 0.0
		damm.setze(da)

func _wasserfall() -> void:
	var bett := Node2D.new()     # Steine am Rand, damit der Bach nicht einfach auf der Wiese liegt
	var ort: Array = FALL.map(func(f): return schlucht_ort(f[0]) - schlucht.position)
	bett.scale = Vector2.ONE / SCHLUCHT_MASS
	bett.material = welt._berg_mat
	bett.draw.connect(func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		for i in ort.size() - 1:
			if FALL[i][0].y > 480 and FALL[i][0].y < 600:   # an der Wand haengt nichts
				continue
			for j in 5:
				var p: Vector2 = ort[i].lerp(ort[i + 1], j / 5.0)
				for seite in [-1.0, 1.0]:
					var r: float = rng.randf_range(4.0, 8.0)
					var g: float = rng.randf_range(0.5, 0.68)
					var m: Vector2 = p + Vector2(0, seite * FALL[i][1] * 0.62) + Vector2(rng.randf_range(-3, 3), 0)
					bett.draw_set_transform(m, rng.randf_range(-0.3, 0.3), Vector2(1.0, 0.65))
					bett.draw_circle(Vector2.ZERO, r + 1.5, Color(0.2, 0.2, 0.2))
					bett.draw_circle(Vector2.ZERO, r, Color(g, g, g * 0.97))
					bett.draw_circle(Vector2(-r * 0.2, -r * 0.3), r * 0.55, Color(g + 0.12, g + 0.12, g + 0.1)))
	schlucht.add_child(bett)
	var n := Node2D.new()
	n.scale = bett.scale
	welt.berg_oben()
	welt.berg._rinne(14)
	n.material = welt.berg.wasser
	load("res://scripts/Berg.gd").band(n, ort, FALL.map(func(f): return f[1]))
	schlucht.add_child(n)

# Kleines Wehr aus Feldsteinen, wo der Fluss der Schlucht in den Bach uebergeht (Wunsch des Nutzers 1.1.2027). Punkte in schlucht.png
const WEHR := [Vector2(338, 716), Vector2(372, 744), Vector2(412, 766), Vector2(456, 783), Vector2(508, 796)]
func _wehr() -> void:
	var ab: Vector2 = (schlucht_ort(Vector2.ZERO) - schlucht.position) / SCHLUCHT_MASS
	var mauer := Node2D.new()
	mauer.position = ab
	mauer.material = welt._berg_mat
	mauer.draw.connect(func():
		# Becken unter dem Wehr, laeuft weich in den Bach aus
		var n := 12
		for i in n:
			var a: float = i / float(n)
			var b: float = (i + 1) / float(n)
			var l := func(t: float) -> Vector2: return Vector2(352, 742).bezier_interpolate(Vector2(362, 800), Vector2(404, 800), Vector2(418, 866), t)
			var r := func(t: float) -> Vector2: return Vector2(512, 806).bezier_interpolate(Vector2(534, 818), Vector2(528, 838), Vector2(520, 866), t)
			var fa := Color(0.55, 0.72, 0.76, 1.0 - a * a)
			var fb := Color(0.55, 0.72, 0.76, 1.0 - b * b)
			mauer.draw_polygon([l.call(a), r.call(a), r.call(b), l.call(b)], [fa, fa, fb, fb]))
	schlucht.add_child(mauer)
	var steine := Node2D.new()
	steine.position = ab
	steine.material = welt._berg_mat
	steine.draw.connect(func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		for reihe in 2:   # unten die vordere, oben die hintere Reihe
			for i in 13:
				var t: float = (i + 0.5 * reihe) / 12.5 * (WEHR.size() - 1)
				var k: int = mini(int(t), WEHR.size() - 2)
				var p: Vector2 = (WEHR[k] as Vector2).lerp(WEHR[k + 1], t - k) + Vector2(0, 12.0 - 13.0 * reihe)
				_brocken(steine, p, rng.randf_range(10, 13), rng)
		for p in [Vector2(330, 722), Vector2(346, 752), Vector2(360, 784), Vector2(384, 806), Vector2(520, 800), Vector2(540, 822), Vector2(533, 846), Vector2(402, 834)]:
			_brocken(steine, p, rng.randf_range(12, 19), rng)
		for p in [Vector2(330, 760), Vector2(372, 824), Vector2(556, 838), Vector2(390, 856), Vector2(544, 864)]:   # Gras am Ufer
			for j in 7:
				steine.draw_line(p, p + Vector2((j - 3) * 4.0, -rng.randf_range(14, 26)), Color(0.36, 0.48, 0.22) if j % 2 == 0 else Color(0.5, 0.6, 0.28), 2.5))
	schlucht.add_child(steine)
	for f in [[Vector2(390, 742), 26.0], [Vector2(432, 759), 28.0], [Vector2(476, 775), 25.0]]:   # drei Ueberlaeufe zwischen den Steinen
		var n := Node2D.new()
		n.position = ab
		n.material = welt.berg.wasser
		n.modulate = Color(1.5, 1.22, 1.12)   # hell wie der Fluss im Bild
		var o: Vector2 = f[0]
		load("res://scripts/Berg.gd").band(n, [o + Vector2(10, -10), o, o + Vector2(-3, 12), o + Vector2(-4, 30), o + Vector2(0, 44)], [f[1] * 0.8, f[1], f[1], f[1] * 1.1, f[1] * 1.3])
		schlucht.add_child(n)
	var schaum := Node2D.new()
	schaum.position = ab
	schaum.draw.connect(func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 4
		for i in 60:
			var t: float = rng.randf()
			var p: Vector2 = Vector2(380, 782).lerp(Vector2(486, 818), t) + Vector2(rng.randf_range(-8, 8), rng.randf_range(-4, 16))
			schaum.draw_set_transform(p, 0.0, Vector2(1.7, 0.7))
			schaum.draw_circle(Vector2.ZERO, rng.randf_range(2.0, 5.0), Color(0.9, 0.95, 0.96, rng.randf_range(0.35, 0.7))))
	schaum.material = welt._berg_mat
	schlucht.add_child(schaum)

static func _brocken(n: Node2D, p: Vector2, m: float, rng: RandomNumberGenerator) -> void:
	var g: float = rng.randf_range(0.48, 0.64)
	var ecken: Array = []
	for j in 9:
		ecken.append(Vector2.from_angle(j * TAU / 9.0 + rng.randf_range(-0.2, 0.2)) * m * rng.randf_range(0.86, 1.1) * Vector2(1.15, 0.78))
	var aussen := PackedVector2Array()
	var innen := PackedVector2Array()
	var hell := PackedVector2Array()
	for e in ecken:
		aussen.append(p + e * 1.14)
		innen.append(p + e)
		hell.append(p + e * 0.6 + Vector2(-m * 0.15, -m * 0.2))
	n.draw_colored_polygon(aussen, Color(0.17, 0.18, 0.18))
	n.draw_colored_polygon(innen, Color(g, g, g * 0.97))
	n.draw_colored_polygon(hell, Color(g + 0.12, g + 0.12, g + 0.1))

# Liegt das zweite Gleis bis zum Tunnel?
func _doppelt_hier() -> bool:
	if welt.aussenring == null:
		return false
	var mund: Vector2 = Vector2(ORT) + TUNNEL
	return welt.aussenring._doppel_linien().any(func(l): return l.any(func(p): return p.distance_to(mund) < 3.0))

func _process(delta: float) -> void:
	_takt -= delta
	if _takt <= 0.0:
		_takt = 1.0
		var breit: bool = _doppelt_hier()
		welt.tunnel_breite("hochalm", breit, _bogen, welt.unten(ORT, GROESSE), TUNNEL_ECKE_BREIT if breit else TUNNEL_ECKE)
	if welt.verkehr == null:
		return
	_wand.visible = welt.verkehr._jahr >= KLETTERN_AB
	if not _wand.visible or not welt.verkehr.zu_sehen(_ort(Vector2(900, 700))):
		return
	for l in _wer:
		l["t"] += delta
		if l["warten"] > 0.0:
			l["warten"] -= delta
			if l["warten"] <= 0.0:
				l["f"] = 0.0
			continue
		l["f"] += delta * (0.018 if fmod(l["t"], 1.6) < 1.0 else 0.004)   # greifen, hochziehen
		if l["f"] >= 1.0:   # oben angekommen: geht ueber die Alm weg
			l["warten"] = randf_range(6.0, 14.0)
	_wand.queue_redraw()

func _zeichne() -> void:
	for i in ROUTEN.size():
		var a: Vector2 = _ort(ROUTEN[i][0])
		var b: Vector2 = _ort(ROUTEN[i][1])
		var unten: Vector2 = _ort(ROUTEN[i][2])
		var l: Dictionary = _wer[i]
		var zieht: bool = fmod(l["t"], 3.2) < 1.6
		var hand: Vector2 = unten + Vector2(0, -MENSCH * 0.55)
		if l["warten"] > 0.0:
			_mensch("sichern", 1, unten, 3, false)
			continue
		var p: Vector2 = a.lerp(b, l["f"]) + Vector2(sin(l["f"] * 19.0) * 7.0, 0)
		_wand.draw_line(b, p + Vector2(0, -MENSCH * 0.5), Color(0.9, 0.85, 0.7, 0.9), 2.2)   # Seil: oben umgelenkt, unten gesichert
		_wand.draw_line(b, hand, Color(0.9, 0.85, 0.7, 0.75), 2.2)
		_mensch("sichern", 1 if zieht else 2, unten, 3, false)
		_mensch("kletter_%d" % (i % 3 + 1), 1 if zieht else 2, p, i % 3, true)

func _mensch(wer: String, pose: int, fuss: Vector2, farbe: int, klettert: bool) -> void:
	var tex: Texture2D = _bilder.get("%s_%d" % [wer, pose])
	if tex != null:   # alle Bilder haben denselben Massstab: 200 Punkte = aufrecht
		var g: Vector2 = tex.get_size() * MENSCH / 200.0
		_wand.draw_texture_rect(tex, Rect2(fuss - Vector2(g.x / 2.0, g.y), g), false)
		return
	var f: Array = FARBEN[farbe]
	var s: float = 1.0 if pose == 1 else -1.0
	var haut := Color(0.9, 0.72, 0.58)
	var huefte: Vector2 = fuss + Vector2(0, -12)
	var schulter: Vector2 = fuss + Vector2(0, -21)
	if klettert:
		_wand.draw_line(huefte, fuss + Vector2(-3 * s, 0), f[2], 3.5)
		_wand.draw_line(huefte, huefte + Vector2(6 * s, 2), f[2], 3.5)
		_wand.draw_line(huefte + Vector2(6 * s, 2), huefte + Vector2(4 * s, 7), f[2], 3.0)
		_wand.draw_line(schulter, schulter + Vector2(-5 * s, -11), haut, 2.6)
		_wand.draw_line(schulter, schulter + Vector2(7 * s, -3), haut, 2.6)
	else:
		_wand.draw_line(huefte, fuss + Vector2(-3, 0), f[2], 3.5)
		_wand.draw_line(huefte, fuss + Vector2(3, 0), f[2], 3.5)
		_wand.draw_line(schulter, schulter + Vector2(5, 4 + s), haut, 2.6)
	_wand.draw_line(huefte, schulter, f[1], 8.0)
	_wand.draw_circle(schulter + Vector2(0, -6), 4.2, haut)
	_wand.draw_circle(schulter + Vector2(0, -7.5), 4.4, f[0])
