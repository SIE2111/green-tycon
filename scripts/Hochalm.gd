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
# Wanderer gehen ueber die Haengebruecke (Wunsch des Nutzers 1.1.2027): Weg ueber die Bretter, Punkte in schlucht.png
const STEG := [Vector2(520, 275), Vector2(565, 288), Vector2(630, 320), Vector2(700, 358), Vector2(770, 385), Vector2(830, 400), Vector2(890, 412), Vector2(955, 435), Vector2(1030, 478), Vector2(1100, 505)]
var _steg: Node2D = null
var _wanderer: Array = []
var _strom: Node = null       # Stromleitung.gd, sobald das Kraftwerk fertig ist
var _wehr: Node2D = null     # kleines gemaltes Wehr, wo die Schlucht in den Bach uebergeht (tools/wehr_klein.py)
var _fluss: Node2D = null    # das gemalte Wasser der Schlucht fliesst (Wasserlauf.gd)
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
		_fluss = load("res://scripts/Wasserlauf.gd").neu("res://assets/landschaft/schlucht", Rect2((schlucht_ort(Vector2.ZERO) - schlucht.position) / SCHLUCHT_MASS, Vector2(1468, 795)))
		schlucht.add_child(_fluss)
		_wasserfall()
		_wehr_dazu()
		_wanderer_dazu()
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
		schlucht.move_child(_steg, -1)   # die Wanderer gehen vor der Mauer
	if damm != null:
		damm.visible = da > 0.0
		damm.setze(da)
	if _strom == null and da >= 1.0:
		_strom = preload("res://scripts/Stromleitung.gd").new()
		_strom.welt = welt
		welt.add_child(_strom)
	if _strom != null:
		_strom.zeigen(da >= 1.0)

func _wanderer_dazu() -> void:
	_steg = Node2D.new()
	schlucht.add_child(_steg)
	var null_punkt: Vector2 = (schlucht_ort(Vector2.ZERO) - schlucht.position) / SCHLUCHT_MASS
	var weg: Array = STEG.map(func(p): return null_punkt + p)
	for i in 3:
		var f = load("res://scripts/VerkehrTeil.gd").new()
		f.figur(["mensch_jogger", "mensch_opa", "mensch_maedchen"][i])
		f.scale = Vector2.ONE * 0.8 / SCHLUCHT_MASS   # so gross wie die Wanderer am Berg
		_steg.add_child(f)
		_wanderer.append({"t": f, "weg": weg, "i": i * 3, "zu": 1 if i != 1 else -1, "f": randf(), "warten": 0.0})
		f.position = weg[i * 3]

func _wandern(delta: float) -> void:
	for l in _wanderer:
		if l["warten"] > 0.0:   # kurz schauen
			l["warten"] -= delta
			continue
		var weg: Array = l["weg"]
		if l["i"] + l["zu"] < 0 or l["i"] + l["zu"] >= weg.size():
			l["zu"] = -l["zu"]
			l["warten"] = randf_range(2.0, 6.0)
			continue
		var a: Vector2 = weg[l["i"]]
		var b: Vector2 = weg[l["i"] + l["zu"]]
		var t = l["t"]
		l["f"] += delta * 24.0 / maxf(1.0, a.distance_to(b) * SCHLUCHT_MASS)
		t.schritt += delta
		if l["f"] >= 1.0:
			l["f"] = 0.0
			l["i"] += l["zu"]
			continue
		var r: Vector2 = b - a
		var k := Vector2(r.x / 64.0 + r.y / 32.0, r.y / 32.0 - r.x / 64.0)   # Richtung in Kacheln
		t.richtung = Vector2(signf(k.x), 0) if absf(k.x) > absf(k.y) else Vector2(0, signf(k.y))
		t.position = a.lerp(b, l["f"])
		t.queue_redraw()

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

# Zweites Wehr am Ausgang der Schlucht (Wunsch des Nutzers 1.1.2027): Dort faellt das Wasser noch eine Stufe in den Bach,
# so sieht man keine Kante mehr zwischen dem gemalten Fluss und dem Bach der Karte
const WEHR := Rect2(418, 714, 192, 107)   # Punkte in schlucht.png
func _wehr_dazu() -> void:
	var b := Sprite2D.new()
	b.texture = load("res://assets/landschaft/wehr_klein.png")
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.material = welt._berg_mat
	b.centered = false
	var null_punkt: Vector2 = (schlucht_ort(Vector2.ZERO) - schlucht.position) / SCHLUCHT_MASS
	b.position = null_punkt + WEHR.position
	b.scale = WEHR.size / b.texture.get_size()
	schlucht.add_child(b)
	_wehr = load("res://scripts/Wasserlauf.gd").neu("res://assets/landschaft/wehr_klein", Rect2(null_punkt + WEHR.position, WEHR.size))
	_wehr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	schlucht.add_child(_wehr)
	var rand := Node2D.new()   # Steine und Gras an beiden Enden, damit es nicht aufgesetzt wirkt
	rand.material = welt._berg_mat
	rand.position = null_punkt
	rand.draw.connect(func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 12
		for s in [[422, 772, 9], [432, 786, 7], [414, 783, 6], [576, 815, 9], [590, 806, 10], [604, 793, 8], [562, 822, 6], [601, 812, 6]]:
			_brocken(rand, Vector2(s[0], s[1]), s[2], rng)
		for i in 26:
			var g := Vector2(rng.randf_range(572, 618), 0)
			g.y = 832.0 - (g.x - 572.0) * 0.62 + rng.randf_range(-4, 5)
			if i % 4 == 0:
				g = Vector2(rng.randf_range(404, 428), rng.randf_range(780, 796))
			for h in 3:
				rand.draw_line(g, g + Vector2((h - 1) * 3.0, -rng.randf_range(6, 13)), Color(0.36, 0.46, 0.2) if h != 1 else Color(0.52, 0.62, 0.28), 1.8, true))
	schlucht.add_child(rand)

# Was liegt hier (Punkt auf der Karte)? "krafthaus", "mauer", "station" oder ""
func unter(p: Vector2) -> String:
	if damm == null or not damm.visible:
		return ""
	var q: Vector2 = (p - schlucht_ort(Vector2.ZERO)) / SCHLUCHT_MASS
	var art: String = damm.unter(q)
	if art == "" and _strom != null and _strom.unter(p):
		art = "station"
	return art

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
		if _fluss != null:
			_fluss.farbe(welt._berg_mat)
			if damm != null:
				damm.farbe(welt._berg_mat)
			_wehr.farbe(welt._berg_mat)
		var breit: bool = _doppelt_hier()
		welt.tunnel_breite("hochalm", breit, _bogen, welt.unten(ORT, GROESSE), TUNNEL_ECKE_BREIT if breit else TUNNEL_ECKE)
	if welt.verkehr == null:
		return
	if _steg != null and welt.verkehr.zu_sehen(welt.iso(SCHLUCHT)):
		_wandern(delta)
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
