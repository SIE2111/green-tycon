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
const HINTEN_ECKE := Vector2(200, -820)   # stausee_hinten.png in den Punkten von schlucht.png (tools/stausee_hinten.py)
const SCHLUCHT_FELD := Rect2i(46, -37, 6, 10)   # dort baut niemand
const HINTEN_GRUND := [Vector2(180, -780), Vector2(1700, -780), Vector2(1330, 40), Vector2(700, 60)]   # dort liegt das neue Gelaende
var schlucht: Sprite2D = null
var damm: Node2D = null              # Staumauer.gd
# Wanderer gehen ueber die Haengebruecke (Wunsch des Nutzers 1.1.2027): Weg ueber die Bretter, Punkte in schlucht.png
const STEG := [Vector2(520, 275), Vector2(565, 288), Vector2(630, 320), Vector2(700, 358), Vector2(770, 385), Vector2(830, 400), Vector2(890, 412), Vector2(955, 435), Vector2(1030, 478), Vector2(1100, 505)]
var _steg: Node2D = null
var _wanderer: Array = []
var _wehr: Node2D = null     # kleines gemaltes Wehr, wo die Schlucht in den Bach uebergeht (tools/wehr_klein.py)
var _fluss: Node2D = null    # das gemalte Wasser der Schlucht fliesst (Wasserlauf.gd)
# Der Bach vom grossen Berg laeuft ueber die Wiese und faellt als Wasserfall in den Fluss der Schlucht (Punkte in schlucht.png, Breite)
const FALL := [[Vector2(-22, 425), 20.0], [Vector2(30, 462), 18.0], [Vector2(110, 482), 16.0], [Vector2(200, 482), 15.0], [Vector2(260, 486), 15.0], [Vector2(292, 500), 15.0], [Vector2(306, 545), 14.0], [Vector2(312, 600), 16.0],
	[Vector2(335, 645), 18.0], [Vector2(400, 690), 20.0], [Vector2(470, 715), 22.0]]
# Kletterrouten: unten, oben, Platz der Sicherung (Punkte im 1400er Bild)
const ROUTEN := [[Vector2(905, 770), Vector2(880, 588), Vector2(925, 790)], [Vector2(1052, 690), Vector2(1068, 520), Vector2(1030, 712)], [Vector2(830, 730), Vector2(812, 590), Vector2(850, 806)],
	[Vector2(570, 707), Vector2(590, 560), Vector2(552, 738)], [Vector2(956, 668), Vector2(939, 543), Vector2(985, 700)], [Vector2(322, 668), Vector2(342, 520), Vector2(300, 700)]]

var welt = null
var oben := Node2D.new()
var _wand := preload("res://scripts/Kletterer.gd").new([])

static func platz(oid: String) -> bool:
	return PLAETZE.has(oid)

# Im Berg: dort sieht man die Waggons nicht
static func im_tunnel(p: Vector2) -> bool:
	return p.x > ORT.x + 0.8 and p.x < ORT.x + 11.0 and p.y > ORT.y + 5.0 and p.y < ORT.y + TUNNEL.y - 0.9

# Bergbach vom Gletscher zum Stausee (Wunsch des Nutzers 1.1.2027), Punkte im 1400er Bild mit halber Breite in Kartenpunkten.
# Steht die Mauer noch nicht, faellt er am Ende ueber die Felskante in die Schlucht
const BERGBACH := [[Vector2(690, 128), 2.0], [Vector2(682, 158), 3.5], [Vector2(688, 196), 5.0], [Vector2(668, 218), 6.0], [Vector2(632, 222), 6.5], [Vector2(600, 237), 7.0], [Vector2(560, 238), 7.5], [Vector2(516, 254), 8.0],
	[Vector2(486, 276), 8.5], [Vector2(440, 282), 9.0], [Vector2(412, 304), 9.5], [Vector2(418, 332), 10.0], [Vector2(396, 352), 11.0], [Vector2(388, 372), 12.0], [Vector2(372, 380), 13.0]]
const BERGFALL := [[Vector2(372, 380), 11.0], [Vector2(360, 398), 11.0], [Vector2(354, 430), 12.0], [Vector2(350, 480), 13.0], [Vector2(330, 540), 14.0]]
var _bergfall: Node2D = null
func _bergbach() -> void:
	if not welt.land.any(func(l): return l[0] == "gebirge"):
		return
	welt.berg_oben()
	var bett := Node2D.new()
	bett.position = -position
	bett.material = welt._berg_mat
	var ort: Array = BERGBACH.map(func(f): return _ort(f[0]))
	bett.draw.connect(func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 21
		for i in range(2, ort.size() - 3):   # Steine und Gras am Ufer, an der Muendung in den Stausee keine
			for j in 4:
				var p: Vector2 = ort[i].lerp(ort[i + 1], j / 4.0)
				var quer: Vector2 = (ort[i + 1] - ort[i]).normalized().orthogonal() * Vector2(1.0, 0.6)
				for seite in [-1.0, 1.0]:
					var q: Vector2 = p + quer * seite * (BERGBACH[i][1] + rng.randf_range(1.0, 3.0))
					if rng.randf() < 0.55:
						_brocken(bett, q, rng.randf_range(2.2, 4.6), rng)
					else:
						for h in 3:
							bett.draw_line(q, q + Vector2((h - 1) * 2.0, -rng.randf_range(4, 8)), Color(0.40, 0.52, 0.22) if h != 1 else Color(0.55, 0.66, 0.30), 1.2))
	add_child(bett)
	for l in [BERGBACH, BERGFALL]:
		var n := Node2D.new()
		n.position = -position
		n.material = welt.berg.wasser
		load("res://scripts/Berg.gd").band(n, l.map(func(f): return _ort(f[0])), l.map(func(f): return f[1]))
		add_child(n)
		_bergfall = n

# Punkt im 1400er Bild -> Bildschirm der Karte
func _ort(p: Vector2) -> Vector2:
	return welt.unten(ORT, GROESSE) + Vector2((p.x - 700.0) * 2304.0 / 1400.0, p.y * 2304.0 / 1400.0 - 1612.0)

func richte_ein(w) -> void:
	welt = w
	position.y = w.mitte_y(Vector2(ORT), GROESSE, GROESSE) + 1.0
	_wand.position = -position
	_wand.setze(ROUTEN.map(func(r): return r.map(_ort)))
	add_child(_wand)
	_bergbach()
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
		var hinten := Sprite2D.new()   # Felswand um den Stausee und Berge dahinter (1.1.2027), hinter allem der Schlucht
		hinten.texture = load("res://assets/landschaft/stausee_hinten.png")
		hinten.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		hinten.centered = false
		hinten.scale = Vector2.ONE * SCHLUCHT_MASS
		hinten.position = Vector2(schlucht_ort(HINTEN_ECKE).x, mini(position.y, w.unten(Vector2i(30, -38), 18).y) - 4.0)   # hinter beide Berge einsortiert
		hinten.offset = Vector2(0, (schlucht_ort(HINTEN_ECKE).y - hinten.position.y) / SCHLUCHT_MASS)
		hinten.material = w._berg_mat
		w._ebene.add_child(hinten)
		_fluss = load("res://scripts/Wasserlauf.gd").neu("res://assets/landschaft/schlucht", Rect2((schlucht_ort(Vector2.ZERO) - schlucht.position) / SCHLUCHT_MASS, Vector2(1468, 795)))
		schlucht.add_child(_fluss)
		_wasserfall()
		_wehr_dazu()
		_wanderer_dazu()

# Liegt diese Kachel in den Bergen hinter dem Stausee? Dort baut niemand.
func im_gelaende(k: Vector2i) -> bool:
	var p: Vector2 = (welt.iso(Vector2(k) + Vector2(0.5, 0.5)) - welt.iso(SCHLUCHT)) / SCHLUCHT_MASS + Vector2(734, 397.5)
	return Geometry2D.is_point_in_polygon(p, PackedVector2Array(HINTEN_GRUND))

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
	if _bergfall != null:
		_bergfall.visible = da < 1.0
	if damm != null:
		damm.visible = da > 0.0
		damm.setze(da)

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
	if art == "" and welt.strom != null and welt.strom.unter(p):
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
	_wand.lauf(delta)
