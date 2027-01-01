extends Node2D
# Der grosse Berg draussen hinter der Ringstrasse (Wunsch des Nutzers 29.12.2026): Die Strasse laeuft durch einen Tunnel,
# oben steht eine Burg mit Weg und Besuchern, auf der Alm ist Platz fuer Huetten, auf den Kuppen fuer Windraeder.
# Der Bach fliesst durch die Rinne herunter. Bild und Bogen: tools/berg_schneiden.py.
# Alles auf dem Berg liegt in `oben`: Das wird gleich nach dem Berg gezeichnet und in sich nach Tiefe sortiert.

const ORT := Vector2i(30, -38)          # weiter weg vom Fluss (Wunsch des Nutzers 29.12.2026, vorher 22)
static var ort := ORT                     # wo er in dieser Stadt steht (TileWorld setzt es beim Laden)
const GROESSE := 18
const STRASSE := -22                       # diese Reihe (die aeussere Ringstrasse) laeuft im Tunnel
const PORTAL := 11.0                       # so weit rechts von ort.x kommt sie heraus
const TUNNEL_ECKE := Vector2(423 - 1152, 1228 - 1721)        # linke obere Ecke des Bogens, von der vordersten Ecke aus
const TUNNEL_ECKE_BREIT := Vector2(289 - 1152, 1200 - 1721)  # mit Autobahn
var _bogen: Sprite2D = null
# Bauplatz -> Mitte im Bild (Kacheln ab ORT, siehe punkt() in tools/berg_schneiden.py)
const PLAETZE := {
	"burg": Vector2(1.6, 0.7), "bauplatz_berg": Vector2(6.07, -2.13), "bauplatz_berg2": Vector2(-1.95, 7.26),
	"bauplatz_alm": Vector2(6.9, 5.54), "bauplatz_alm2": Vector2(10.5, 7.9), "bauplatz_alm3": Vector2(5.9, 13.3), "bauplatz_alm4": Vector2(2.35, 6.2),
}
# Weg von der Alm hinauf zum Burgtor, danach die Wiese darunter (alles Punkte im 1400er Bild, nicht gespiegelt)
const WEG := [Vector2(700, 585), Vector2(760, 578), Vector2(825, 586), Vector2(864, 612), Vector2(862, 640), Vector2(790, 672), Vector2(757, 695), Vector2(764, 718),
	Vector2(830, 742), Vector2(915, 757), Vector2(948, 780), Vector2(935, 808), Vector2(850, 838)]
# Der Wanderweg vom Gipfel bis zur Strasse im Tal (Wunsch des Nutzers 1.1.2027): oben im Zickzack bis zum Burgweg,
# nach der Alm ueber den Bach (kleine Holzbruecke), durch die Tannen und hinten hinunter, wo man ihn nicht mehr sieht
const GIPFEL := [Vector2(712, 182), Vector2(726, 212), Vector2(721, 246), Vector2(741, 280), Vector2(776, 310), Vector2(770, 352), Vector2(786, 392), Vector2(826, 420),
	Vector2(828, 456), Vector2(818, 494), Vector2(806, 528), Vector2(826, 560), Vector2(864, 612)]
const TAL := [Vector2(850, 838), Vector2(800, 850), Vector2(745, 843), Vector2(692, 833), Vector2(640, 826), Vector2(590, 822), Vector2(540, 830), Vector2(488, 774), Vector2(471, 786), Vector2(449, 794),
	Vector2(427, 811), Vector2(402, 822), Vector2(375, 820), Vector2(351, 806), Vector2(331, 787), Vector2(316, 768), Vector2(314, 750), Vector2(320, 736), Vector2(309, 726), Vector2(284, 727),
	Vector2(262, 731), Vector2(238, 723), Vector2(211, 715), Vector2(190, 708), Vector2(181, 707)]
const BRUECKE := 6                         # von TAL[6] bis TAL[7] geht es ueber den Bach
const WIESE := [Vector2(800, 845), Vector2(860, 850), Vector2(760, 835), Vector2(710, 820), Vector2(880, 880)]
const RINNE := [Vector2(577, 640), Vector2(590, 672), Vector2(616, 692), Vector2(602, 728), Vector2(582, 757), Vector2(545, 780), Vector2(505, 806), Vector2(470, 832), Vector2(440, 852), Vector2(428, 872),
	Vector2(422, 905), Vector2(414, 940), Vector2(400, 975), Vector2(388, 1005), Vector2(372, 1030), Vector2(336, 1051), Vector2(312, 1064)]
const BREIT := [10.0, 11.0, 13.0, 13.0, 14.0, 15.0, 16.0, 17.0, 17.0, 16.0, 17.0, 19.0, 22.0, 26.0, 31.0, 33.0, 33.0]
const WER := ["mensch_opa", "mensch_jogger", "mensch_schulkind", "mensch_maedchen", "mensch_junge", "mensch_einkauf", "mensch_jute"]

const WASSER := "shader_type canvas_item;
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
uniform float trueb = 0.0;
varying float steil;
varying float ende;
void vertex() { steil = COLOR.a; ende = COLOR.r; COLOR = vec4(1.0); }
void fragment() {
	float l = UV.y - TIME * mix(0.35, 0.9, steil);
	float a = texture(rausch, vec2(UV.x * 0.55, l * 0.5)).r;
	float b = texture(rausch, vec2(UV.x * 0.9 + 0.4, l * 0.8 + 0.3)).r;
	float schaum = smoothstep(mix(0.60, 0.42, steil), mix(0.80, 0.70, steil), a * 0.6 + b * 0.4);
	vec3 f = mix(vec3(0.28, 0.50, 0.60), vec3(0.48, 0.68, 0.75), b);
	float rand = min(UV.x, 1.0 - UV.x);
	f = mix(f, vec3(0.95, 0.98, 1.0), max(schaum * 0.85, 0.5 * (1.0 - smoothstep(0.0, 0.16, rand))));
	COLOR = vec4(mix(f, f * vec3(0.72, 0.76, 0.72), trueb), smoothstep(0.0, 0.14, rand + (a - 0.5) * 0.16) * smoothstep(0.0, 0.25, UV.y) * ende * 0.95);
}"

var welt = null
var oben := Node2D.new()
var wasser := ShaderMaterial.new()
static var eingang := false   # steht der gemauerte Eingang auf der hinteren Seite (tools/tunnel_hinten.py)? Nicht, solange der alte Weg dort liegt
var _hinten: Sprite2D = null
var _leute: Array = []        # {t, i, zu, warten, alpha, pfad}
var _weide: Node2D = null
var _takt := 0.0

static func platz(oid: String) -> bool:
	return PLAETZE.has(oid)

static func kachel_von(oid: String, g: int) -> Vector2i:
	return Vector2i((Vector2(ort) + PLAETZE[oid] - Vector2.ONE * g / 2.0).round())

# Punkt im 1400er Bild -> Kachel auf der Karte (wie punkt() in tools/berg_schneiden.py)
static func kachel(p: Vector2) -> Vector2:
	var dx: float = -(p.x - 691.0) / 672.0
	var dy: float = (p.y - 878.0) / 366.0
	return Vector2(ort) + Vector2(dx + dy + 1.0, 1.0 + dy - dx) * GROESSE / 2.0

static func im_tunnel(k: Vector2) -> bool:
	return floori(k.y) == STRASSE and k.x > ort.x + 0.7 and k.x < ort.x + PORTAL - 1.3

# Durch den Tunnel fahren nur Autos, Leute und Raeder nehmen den Weg aussen herum (Wunsch des Nutzers 29.12.2026, BuildingMap._bergweg)
static func nur_autos(k: Vector2i) -> bool:
	return k.y == STRASSE and k.x >= ort.x - (2 if eingang else 0) and k.x < ort.x + GROESSE

func richte_ein(w) -> void:
	welt = w
	position.y = w.mitte_y(Vector2(ort), GROESSE, GROESSE) + 1.0
	oben.position = -position
	oben.y_sort_enabled = true
	_wasser()
	_steig()
	add_child(oben)
	var bogen := Sprite2D.new()   # eigener Knoten vor den Autos
	bogen.texture = load("res://assets/landschaft/gebirge_tunnel.png")
	bogen.centered = false
	bogen.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	bogen.position = w.iso(Vector2(ort.x + PORTAL, STRASSE + 0.5))
	bogen.offset = w.unten(ort, GROESSE) + TUNNEL_ECKE - bogen.position
	bogen.material = w._berg_mat
	w._ebene.add_child(bogen)
	_bogen = bogen
	_hinten = Sprite2D.new()   # vor den Autos, aber hinter den Tannen des Bergs
	_hinten.texture = load("res://assets/landschaft/gebirge_tunnel_hinten.png")
	_hinten.centered = false
	_hinten.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_hinten.position = w.iso(Vector2(ort.x - 0.2, STRASSE + 0.5))
	_hinten.offset = w.iso(Vector2(ort.x, STRASSE + 1)) - Vector2(180, 250) - _hinten.position
	_hinten.material = w._berg_mat
	w._ebene.add_child(_hinten)
	_eingang_pruefen()

func _tunnel_pruefen() -> void:
	var autobahn: bool = range(ort.x - 2, ort.x + GROESSE + 2).any(func(x): return welt._ist_autobahn(Vector2i(x, STRASSE)))
	welt.tunnel_breite("gebirge", autobahn, _bogen, welt.unten(ort, GROESSE), TUNNEL_ECKE_BREIT if autobahn else TUNNEL_ECKE)

func _eingang_pruefen() -> void:
	eingang = welt.strassen.has(Vector2i(ort.x - 2, STRASSE)) and not welt.wege.has(Vector2i(ort.x - 1, STRASSE + 1))
	_hinten.visible = eingang

func _wasser() -> void:
	var m: ShaderMaterial = wasser
	m.shader = Shader.new()
	m.shader.code = WASSER
	var r := FastNoiseLite.new()
	r.frequency = 0.02
	r.fractal_octaves = 3
	var tex := NoiseTexture2D.new()
	tex.width = 128
	tex.height = 128
	tex.seamless = true
	tex.generate_mipmaps = true
	tex.noise = r
	m.set_shader_parameter("rausch", tex)
	_rinne(RINNE.size())

var _bach: Node2D = null

# Der Bach in der Rinne, nur die ersten `bis` Punkte: Mit der Schlucht biegt er vorher zum Wasserfall ab (Hochalm.gd)
func _rinne(bis: int) -> void:
	if _bach != null:
		_bach.queue_free()
	_bach = Node2D.new()
	var n := _bach
	n.material = wasser
	band(n, RINNE.slice(0, bis).map(func(p): return welt.iso(kachel(p)) - position), BREIT.slice(0, bis))
	add_child(n)
	move_child(n, 0)   # unter dem Wanderweg und seiner Bruecke

# Fliessendes Wasser entlang der Punkte `ort` (das Material kommt vom Knoten n); auch fuer den Wasserfall in die Schlucht (Hochalm.gd)
static func band(n: Node2D, ort: Array, breit: Array) -> void:
	var links := PackedVector2Array()
	var rechts := PackedVector2Array()
	var lang := PackedFloat32Array([0.0])
	var fein: Array = []
	for i in ort.size() - 1:
		for j in 4:
			fein.append([ort[i].cubic_interpolate(ort[i + 1], ort[maxi(0, i - 1)], ort[mini(ort.size() - 1, i + 2)], j / 4.0), lerpf(breit[i], breit[i + 1], j / 4.0)])
	fein.append([ort.back(), breit.back()])
	var farbe := PackedColorArray()
	for i in fein.size():
		var tang: Vector2 = (fein[mini(i + 1, fein.size() - 1)][0] - fein[maxi(0, i - 1)][0]).normalized()
		var quer: Vector2 = Vector2(-tang.y, tang.x * 0.6) * fein[i][1]
		links.append(fein[i][0] + quer)
		rechts.append(fein[i][0] - quer)
		farbe.append(Color(clampf((fein.size() - 1 - i) / 4.0, 0.0, 1.0), 1, 1, clampf((tang.y - 0.55) * 2.5, 0.0, 1.0)))
		if i > 0:
			lang.append(lang[i - 1] + fein[i][0].distance_to(fein[i - 1][0]) / 60.0)
	n.draw.connect(func():
		var p := PackedVector2Array()
		var u := PackedVector2Array()
		var c := PackedColorArray()
		var idx := PackedInt32Array()
		for i in links.size():
			p.append_array([links[i], rechts[i]])
			u.append_array([Vector2(0, lang[i]), Vector2(1, lang[i])])
			c.append_array([farbe[i], farbe[i]])
			if i > 0:
				idx.append_array([i * 2 - 2, i * 2 - 1, i * 2, i * 2 - 1, i * 2 + 1, i * 2])
		RenderingServer.canvas_item_add_triangle_array(n.get_canvas_item(), idx, p, c, u)
		var kasten := Rect2(p[0], Vector2.ZERO)
		for q in p:
			kasten = kasten.expand(q)
		RenderingServer.canvas_item_set_custom_rect(n.get_canvas_item(), true, kasten.grow(20)))

func _steig() -> void:
	var n := Node2D.new()
	n.position = -position
	n.draw.connect(func():
		for weg in [GIPFEL, TAL]:
			var o: Array = weg.map(func(p): return welt.iso(kachel(p)))
			var rng := RandomNumberGenerator.new()   # ausgetreten: mal breiter, mal schmaler, nie ganz gerade
			rng.seed = 21
			var p := PackedVector2Array()
			var steg: Array = []   # dort liegt die Holzbruecke statt des Wegs
			for i in o.size() - 1:
				if weg == TAL and i == BRUECKE:
					steg = [p.size(), p.size() + 7]
				for j in 8:
					var q: Vector2 = o[i].cubic_interpolate(o[i + 1], o[maxi(0, i - 1)], o[mini(o.size() - 1, i + 2)], j / 8.0)
					p.append(q + Vector2(rng.randf_range(-1.8, 1.8), rng.randf_range(-1.2, 1.2)))
			p.append(o.back())
			var breit: Array = []
			var w := 9.0
			for i in p.size():
				w = clampf(w + rng.randf_range(-1.4, 1.4), 6.5, 12.0)
				breit.append(w)
			for stil in [[7.0, Color(0.42, 0.40, 0.24, 0.28)], [2.0, Color(0.48, 0.40, 0.27, 0.55)], [-1.0, Color(0.70, 0.61, 0.45)]]:
				for i in p.size() - 1:
					if not steg.is_empty() and i >= steg[0] and i <= steg[1]:
						continue
					var d: float = breit[i] + stil[0]
					if stil[1].a < 1.0:   # durchsichtiger Rand: nur Striche, sonst wird es fleckig
						n.draw_line(p[i], p[i + 1], stil[1], d)
						continue
					n.draw_line(p[i], p[i + 1], stil[1], d)
					n.draw_circle(p[i], d / 2.0, stil[1])
			for i in p.size() - 1:   # Steinchen auf dem Weg und Gras am Rand
				if not steg.is_empty() and i >= steg[0] and i <= steg[1]:
					continue
				var quer: Vector2 = (p[i + 1] - p[i]).orthogonal().normalized()
				if rng.randf() < 0.4:
					n.draw_circle(p[i] + quer * rng.randf_range(-3.0, 3.0), rng.randf_range(0.8, 1.8), Color(0.54, 0.48, 0.37) if rng.randf() < 0.6 else Color(0.84, 0.77, 0.62))
				if rng.randf() < 0.45:
					var g: Vector2 = p[i] + quer * (breit[i] * 0.5 + rng.randf_range(0.0, 2.5)) * (1.0 if rng.randf() < 0.5 else -1.0)
					for h in 3:
						n.draw_line(g, g + Vector2((h - 1) * 2.5, -rng.randf_range(3.0, 6.0)), Color(0.38, 0.46, 0.24) if h != 1 else Color(0.52, 0.58, 0.30), 1.3)
			for i in range(5, p.size() - 8, 17):   # rot-weiss-rote Markierung wie bei Wanderweg.gd
				if not steg.is_empty() and i >= steg[0] - 2 and i <= steg[1] + 2:
					continue
				var q: Vector2 = p[i] + Vector2(13, -12)
				n.draw_rect(Rect2(q - Vector2(7, 6), Vector2(14, 12)), Color(0.32, 0.22, 0.14))
				for s in 3:
					n.draw_rect(Rect2(q + Vector2(-6, -5 + s * 3.3), Vector2(12, 3.4)), Color(0.97, 0.97, 0.94) if s == 1 else Color(0.82, 0.14, 0.12)))
	add_child(n)
	_holzsteg()

# Kleine Holzbruecke des Wanderwegs ueber den Bach: Bretter und hinteres Gelaender unter den Leuten, das vordere davor
func _holzsteg() -> void:
	var a: Vector2 = welt.iso(kachel(TAL[BRUECKE]))
	var b: Vector2 = welt.iso(kachel(TAL[BRUECKE + 1]))
	var laengs: Vector2 = (b - a).normalized()
	a -= laengs * 6.0
	b += laengs * 6.0
	var quer := Vector2(9, 5.5)
	var dunkel := Color(0.17, 0.12, 0.08)
	var brett := Node2D.new()
	brett.position = -position
	brett.draw.connect(func():
		for e in [a, b]:   # Auflager aus Stein
			for j in 5:
				var m: Vector2 = e + quer * (j - 2) * 0.55 + Vector2(0, 5)
				brett.draw_circle(m, 5.2, dunkel)
				brett.draw_circle(m, 4.1, Color(0.55, 0.56, 0.54).lightened(0.05 * (j % 3)))
		brett.draw_colored_polygon(PackedVector2Array([a - quer + Vector2(0, 12), a + quer + Vector2(0, 12), b + quer + Vector2(0, 12), b - quer + Vector2(0, 12)]), Color(0.1, 0.16, 0.18, 0.3))
		brett.draw_line(a + quer + Vector2(0, 4), b + quer + Vector2(0, 4), dunkel, 8.0)
		brett.draw_line(a + quer + Vector2(0, 3), b + quer + Vector2(0, 3), Color(0.40, 0.28, 0.17), 5.0)
		var n: int = int(a.distance_to(b) / 7.0)
		for i in n:
			var p: Vector2 = a.lerp(b, (i + 0.06) / n)
			var q: Vector2 = a.lerp(b, (i + 0.9) / n)
			var h: float = 0.09 * ((i * 7) % 4)
			brett.draw_colored_polygon(PackedVector2Array([p - quer * 1.14, p + quer * 1.14, q + quer * 1.14, q - quer * 1.14]), dunkel)
			brett.draw_colored_polygon(PackedVector2Array([p - quer, p + quer, q + quer, q - quer]), Color(0.68, 0.51, 0.32).darkened(h))
		for i in 4:
			_gelaender(brett, a.lerp(b, i / 4.0) - quer, a.lerp(b, (i + 1) / 4.0) - quer, i == 3))
	add_child(brett)
	for i in 4:
		var von: Vector2 = a.lerp(b, i / 4.0) + quer
		var bis: Vector2 = a.lerp(b, (i + 1) / 4.0) + quer
		var g := Node2D.new()
		g.position = Vector2(von.x, maxf(von.y, bis.y) + 2.0)   # sortiert sich vor die Leute auf der Bruecke
		var ab: Vector2 = g.position
		g.draw.connect(func(): _gelaender(g, von - ab, bis - ab, i == 3))
		oben.add_child(g)

static func _gelaender(n: Node2D, von: Vector2, bis: Vector2, letzter: bool) -> void:
	var dunkel := Color(0.17, 0.12, 0.08)
	var hell := Color(0.58, 0.42, 0.26)
	for h in [7.0, 14.0]:
		n.draw_line(von + Vector2(0, -h), bis + Vector2(0, -h), dunkel, 3.4)
		n.draw_line(von + Vector2(0, -h - 0.4), bis + Vector2(0, -h - 0.4), hell, 2.0)
	for p in ([von, bis] if letzter else [von]):
		n.draw_line(p + Vector2(0, 3), p + Vector2(0, -18), dunkel, 4.6)
		n.draw_line(p + Vector2(0, 2), p + Vector2(0, -17), hell.lightened(0.08), 2.8)

func _process(delta: float) -> void:
	_takt -= delta
	if _takt <= 0.0:
		_takt = 1.0
		_eingang_pruefen()
		_tunnel_pruefen()
		_kuehe()
		while _leute.size() < 12:
			_dazu()
	if welt.verkehr == null or not welt.verkehr.zu_sehen(welt.iso(Vector2(ort) + Vector2(7, 7))):
		return
	for l in _leute:
		_gehen(l, delta)

func _dazu() -> void:
	var t = load("res://scripts/VerkehrTeil.gd").new()
	t.figur(WER[_leute.size() % WER.size()])
	t.scale = Vector2(0.8, 0.8)   # der Berg ist weit weg
	oben.add_child(t)
	var weg: Array = WEG.duplicate()
	weg.append(WIESE[_leute.size() % WIESE.size()])
	var wandert: bool = _leute.size() >= 7   # die uebrigen gehen den ganzen Wanderweg vom Gipfel bis ins Tal
	if wandert:
		weg = GIPFEL + WEG.slice(4) + TAL.slice(1)
	var i: int = randi_range(1, weg.size() - 2)
	_leute.append({"t": t, "weg": weg, "i": i, "zu": 1 if randf() < 0.5 else -1, "f": randf(), "warten": 0.0, "seite": randf_range(-2.0, 2.0) if wandert else randf_range(-5.0, 5.0), "wandert": wandert})

# Hinauf zur Burg, kurz hinein, wieder hinunter auf die Alm, dort stehen bleiben und zurueck
func _gehen(l: Dictionary, delta: float) -> void:
	var t = l["t"]
	if l["warten"] > 0.0:
		l["warten"] -= delta
		t.visible = l["wandert"] or l["i"] > 0 or l["warten"] <= 0.0   # in der Burg sieht man sie nicht
		return
	var weg: Array = l["weg"]
	var a: Vector2 = welt.iso(kachel(weg[l["i"]]))
	var b: Vector2 = welt.iso(kachel(weg[l["i"] + l["zu"]]))
	l["f"] += delta * 26.0 / maxf(1.0, a.distance_to(b))
	t.schritt += delta
	if l["f"] >= 1.0:
		l["f"] = 0.0
		l["i"] += l["zu"]
		if l["i"] == 0 or l["i"] == weg.size() - 1:
			l["zu"] = -l["zu"]
			l["warten"] = randf_range(3.0, 9.0)
		return
	var p: Vector2 = a.lerp(b, l["f"]) + Vector2(l["seite"], l["seite"] * 0.3)
	var r: Vector2 = b - a
	var k := Vector2(r.x / 64.0 + r.y / 32.0, r.y / 32.0 - r.x / 64.0)   # Richtung in Kacheln
	t.richtung = Vector2(signf(k.x), 0) if absf(k.x) > absf(k.y) else Vector2(0, signf(k.y))
	t.position = p
	if l["wandert"]:   # hinten am Abhang verschwinden sie langsam
		t.modulate.a = clampf(p.distance_to(welt.iso(kachel(TAL.back()))) / 40.0, 0.0, 1.0)
	t.queue_redraw()

# Weidezaun und Kuehe, sobald der Almstall steht
func _kuehe() -> void:
	var da: bool = welt._knoten.keys().any(func(oid): return platz(String(oid)) and is_instance_valid(welt._knoten[oid]) and String(welt._knoten[oid].get_meta("sig", "")).begins_with("almstall|") and not String(welt._knoten[oid].get_meta("sig", "")).contains("|baustelle|"))
	if da == (_weide != null):
		return
	if not da:
		_weide.queue_free()
		_weide = null
		return
	_weide = load("res://scripts/Almweide.gd").new()
	_weide.welt = welt
	_weide.position = welt.iso(kachel(Vector2(752, 936)))
	oben.add_child(_weide)
