extends Node2D
# Vor Musikcafe, Tanzlokal und Oeko-Tanzclub tanzen junge Leute, Lampen, Fenster und Tanzboden wechseln weich die Farbe
# (Wunsch des Nutzers 31.12.2026; nie hektisch blinken, das vertraegt nicht jeder). Nur Schmuck. Haengt am Bild des
# Gebaeudes, alle Punkte sind Bildpunkte darin: nach einem neuen Bild neu ablesen. Bilder: docs/leute_bogen.md, Bogen M13.

const BILD := "res://assets/verkehr/tanz_%d_%d.png"
const MENSCH := 36.0      # so hoch wie die Leute auf der Strasse
const TAKT := 0.55        # Sekunden je Tanzschritt

# leute: Fuesse; lampen: Lichterkette; fenster: Flaechen, die die Farbe wechseln; kugel: Discokugel
const DATEN := {
	"tanzlokal": {
		"leute": [Vector2(372, 532), Vector2(432, 508), Vector2(492, 484), Vector2(556, 462), Vector2(616, 430)],
		"lampen": [Vector2(423, 331), Vector2(541, 278)],
		"fenster": [[Vector2(113, 236), Vector2(130, 234), Vector2(149, 252), Vector2(149, 341), Vector2(113, 322)], [Vector2(186, 274), Vector2(203, 271), Vector2(223, 290), Vector2(223, 378), Vector2(186, 358)],
			[Vector2(262, 310), Vector2(278, 306), Vector2(298, 325), Vector2(298, 415), Vector2(262, 398)], [Vector2(358, 330), Vector2(380, 306), Vector2(395, 314), Vector2(395, 385), Vector2(358, 398)],
			[Vector2(443, 193), Vector2(475, 165), Vector2(515, 160), Vector2(515, 198), Vector2(443, 234)], [Vector2(560, 250), Vector2(575, 215), Vector2(593, 210), Vector2(593, 292), Vector2(560, 300)]],
		"kugel": Vector2(515, 302),
	},
	"oekoclub": {
		"leute": [Vector2(240, 503), Vector2(300, 535), Vector2(372, 485), Vector2(570, 470), Vector2(425, 455)],
		"lampen": [Vector2(512, 95), Vector2(531, 109), Vector2(551, 119), Vector2(573, 127), Vector2(596, 135), Vector2(620, 140), Vector2(641, 141), Vector2(647, 152), Vector2(631, 164), Vector2(616, 174), Vector2(602, 180),
			Vector2(579, 191), Vector2(558, 196), Vector2(524, 198), Vector2(503, 195), Vector2(485, 188), Vector2(464, 180), Vector2(439, 167), Vector2(420, 153), Vector2(400, 138)],
		"fenster": [[Vector2(292, 380), Vector2(330, 363), Vector2(347, 376), Vector2(292, 402)], [Vector2(292, 412), Vector2(347, 386), Vector2(347, 440), Vector2(292, 474)],
			[Vector2(352, 384), Vector2(374, 392), Vector2(405, 410), Vector2(376, 428), Vector2(352, 440)], [Vector2(229, 410), Vector2(252, 402), Vector2(278, 415), Vector2(278, 465), Vector2(229, 440)]],
	},
	"musikcafe": {
		"leute": [Vector2(306, 505), Vector2(400, 490), Vector2(468, 478), Vector2(536, 525)],
		"lampen": [Vector2(64, 322), Vector2(90, 318), Vector2(116, 309), Vector2(138, 302), Vector2(162, 287), Vector2(184, 271), Vector2(204, 256), Vector2(58, 338), Vector2(78, 355), Vector2(98, 370), Vector2(118, 383),
			Vector2(139, 393), Vector2(162, 404), Vector2(186, 411), Vector2(214, 418), Vector2(564, 247), Vector2(585, 264), Vector2(609, 277), Vector2(633, 290), Vector2(657, 299), Vector2(682, 305), Vector2(708, 310),
			Vector2(714, 327), Vector2(692, 342), Vector2(670, 354), Vector2(646, 364), Vector2(621, 371)],
	},
}
const FARBEN := [Color(1.0, 0.35, 0.7), Color(0.35, 0.65, 1.0), Color(1.0, 0.85, 0.3), Color(0.4, 0.95, 0.65), Color(0.75, 0.45, 1.0)]

static var _bilder: Array = []
static var _schein: Texture2D = null
var id := ""
var _zeit := 0.0
var _takt := 0.0
var _licht := Node2D.new()   # leuchtet (addiert), darunter die Leute
var _leute := Node2D.new()
var _masse := 1.0            # Bildpunkte fuer einen Kartenpunkt
var _folge: Array = []       # wer steht wo

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if _bilder.is_empty():
		for i in range(1, 6):
			if ResourceLoader.exists(BILD % [i, 1]) and ResourceLoader.exists(BILD % [i, 2]):
				_bilder.append([load(BILD % [i, 1]), load(BILD % [i, 2])])
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.28), Color(1, 1, 1, 0)])
		g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 64
		t.height = 64
		_schein = t
	_masse = 1.0 / absf((get_parent() as Node2D).scale.x)
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_licht.material = m
	add_child(_licht)
	add_child(_leute)
	_licht.draw.connect(_zeichne_licht)
	_leute.draw.connect(_zeichne_leute)
	_folge = range(_bilder.size())
	_folge.shuffle()
	_zeit = randf() * 10.0

func _process(delta: float) -> void:
	_zeit += delta
	_takt -= delta
	if _takt > 0.0 or not is_visible_in_tree():
		return
	_takt = 0.05
	var r: Rect2 = get_viewport_rect().grow(150.0)
	if not r.has_point(get_global_transform_with_canvas() * Vector2(384, 400)):
		_takt = 0.5
		return
	_licht.queue_redraw()
	_leute.queue_redraw()

func _scheine(p: Vector2, r: float, c: Color) -> void:
	_licht.draw_texture_rect(_schein, Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, c)

func _zeichne_licht() -> void:
	var d: Dictionary = DATEN[id]
	var lampen: Array = d["lampen"]
	for i in lampen.size():   # die Kette leuchtet abwechselnd auf
		var hell: float = 0.5 + 0.5 * sin(_zeit * 2.6 + i * PI * 2.0 / 3.0)
		_scheine(lampen[i], 15.0 + 9.0 * hell, Color(1.0, 0.82, 0.45, 0.25 + 0.6 * hell))
	var fenster: Array = d.get("fenster", [])
	for i in fenster.size():
		var t: float = _zeit * 0.9 + i * 1.7
		var c: Color = (FARBEN[int(t) % FARBEN.size()] as Color).lerp(FARBEN[(int(t) + 1) % FARBEN.size()], smoothstep(0.55, 1.0, fmod(t, 1.0)))
		_licht.draw_colored_polygon(PackedVector2Array(fenster[i]), Color(c.r, c.g, c.b, 0.34 + 0.12 * sin(_zeit * 3.0 + i)))
	if d.has("kugel"):
		var k: Vector2 = d["kugel"]
		_scheine(k, 44.0 + 6.0 * sin(_zeit * 2.0), Color(0.9, 0.95, 1.0, 0.55))
		for i in 7:   # Lichtflecken wandern ueber den Vorplatz
			var f: float = fmod(_zeit * 0.09 + i / 7.0, 1.0)
			var p: Vector2 = Vector2(330, 535).lerp(Vector2(640, 400), f) + Vector2(0, 26.0 * sin(i * 2.4 + _zeit * 0.6))
			_licht.draw_set_transform(p, 0.0, Vector2(1.0, 0.5))
			var c: Color = FARBEN[i % FARBEN.size()]
			_scheine(Vector2.ZERO, 26.0, Color(c.r, c.g, c.b, 0.5 * sin(f * PI)))
		_licht.draw_set_transform(Vector2.ZERO)

func _zeichne_leute() -> void:
	if _bilder.is_empty():
		return
	var orte: Array = DATEN[id]["leute"]
	var reihe: Array = range(orte.size())
	reihe.sort_custom(func(a, b): return orte[a].y < orte[b].y)
	var f: float = MENSCH / 200.0 * _masse
	for i in reihe:
		var t: float = _zeit / TAKT + i * 0.35
		var schritt: int = int(t)
		var tex: Texture2D = _bilder[_folge[i % _folge.size()]][schritt % 2]
		var hupf: float = 0.0 if _folge[i % _folge.size()] == 4 else 5.0 * sin(fmod(t, 1.0) * PI)   # der Rollstuhl huepft nicht
		var p: Vector2 = orte[i] + Vector2(12.0 * sin(_zeit * 0.5 + i * 2.0), 0)
		var g: Vector2 = tex.get_size() * f
		_leute.draw_set_transform(p, 0.0, Vector2(1.0, 0.35))
		_leute.draw_circle(Vector2.ZERO, 26.0 * f * 2.2, Color(0, 0, 0, 0.2))
		_leute.draw_set_transform(p - Vector2(0, hupf), 0.0, Vector2(-1.0 if (schritt / 8 + i) % 2 == 1 else 1.0, 1.0))   # nach acht Schritten andersherum
		_leute.draw_texture_rect(tex, Rect2(-g.x / 2.0, -g.y, g.x, g.y), false)
	_leute.draw_set_transform(Vector2.ZERO)
