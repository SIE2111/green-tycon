extends Node2D
# Huegel, Steinfeld und einzelne Baeume hinter den beiden Bergen, ausserhalb vom Bauland (Wunsch des Nutzers 1.1.2027).
# Nur Schmuck: alles in einem Knoten, einmal gezeichnet, liegt hinter allem anderen.

const PFAD := "res://assets/landschaft/%s.png"
const Hochalm = preload("res://scripts/Hochalm.gd")
# Felder (x, y, Breite, Tiefe): links hinter dem grossen Berg vor allem Huegel, rechts hinter der Hochalm das Steinfeld
const HUEGEL := Rect2(18, -80, 33, 28)
const STEINE := Rect2(51, -80, 31, 28)

const GLEIS := Vector2(59.7, -57.5)

var welt = null
var _bilder: Dictionary = {}
var _dinge: Array = []     # [Tiefe, Bild, Mitte vorne, Breite, gespiegelt]
var _flecken: Array = []   # [Mitte, Groesse]
var _kiesel: Array = []    # [Ort, Groesse]

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for n in ["huegel_3", "huegel_4", "huegel_2", "steine_1", "felsen", "baum_nadel", "baum_laub"]:
		_bilder[n] = load(PFAD % n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var belegt: Array = []   # [Mitte, Halbmesser]
	var streue := func(feld: Rect2, zahl: int, von: float, bis: float, namen: Array, dicht: float) -> void:
		for i in zahl * 12:
			if zahl <= 0:
				return
			var g: float = rng.randf_range(von, bis)
			var p: Vector2 = feld.position + Vector2(rng.randf(), rng.randf()) * feld.size
			if absf(p.y - GLEIS.y) < g * (1.1 if p.y > GLEIS.y else 0.55) + 2.4 or absf(p.x - GLEIS.x) < g * 0.7 + 2.4 and p.y > GLEIS.y:
				continue   # hier faehrt der Zug (Aussenring.HINTEN)
			if belegt.any(func(b): return b[0].distance_to(p) < (b[1] + g / 2.0) * dicht):
				continue
			belegt.append([p, g / 2.0])
			_dinge.append([p.x + p.y + g, namen[rng.randi() % namen.size()], p, g, rng.randf() < 0.5])
			zahl -= 1
	streue.call(HUEGEL, 10, 7.0, 11.0, ["huegel_3", "huegel_4", "huegel_4"], 0.85)
	streue.call(HUEGEL, 10, 3.0, 5.0, ["huegel_2", "huegel_3", "steine_1"], 0.9)
	for i in 6:   # Geroell unter den Felsen
		_flecken.append([STEINE.position + Vector2(rng.randf_range(0.12, 0.88), rng.randf_range(0.12, 0.88)) * STEINE.size, rng.randf_range(6.0, 10.0)])
	streue.call(STEINE, 11, 4.5, 7.0, ["felsen"], 0.85)
	streue.call(STEINE, 34, 2.0, 4.0, ["steine_1", "felsen", "steine_1"], 0.9)
	streue.call(STEINE, 3, 6.0, 8.0, ["huegel_4"], 0.9)
	streue.call(HUEGEL.merge(STEINE).grow(3.0), 46, 1.5, 2.1, ["baum_nadel", "baum_nadel", "baum_laub"], 1.0)
	_dinge.sort_custom(func(a, b): return a[0] < b[0])
	for i in 200:
		var f: Array = _flecken[rng.randi() % _flecken.size()]
		_kiesel.append([f[0] + Vector2.from_angle(rng.randf() * TAU) * f[1] * 0.5 * sqrt(rng.randf()), rng.randf_range(5.0, 13.0)])
	_kiesel.sort_custom(func(a, b): return a[0].x + a[0].y < b[0].x + b[0].y)

func _draw() -> void:
	if welt == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for f in _flecken:   # Boden aus Erde und Kies, zum Rand hin weich
		var punkte := PackedVector2Array([welt.iso(f[0])])
		var farben := PackedColorArray([Color(0.56, 0.55, 0.47, 0.6)])
		var reihen := PackedInt32Array()
		for ring in 2:
			for i in 28:
				var w: float = TAU * i / 28.0
				var r: float = f[1] * 0.5 * (0.7 if ring == 0 else 1.05 + 0.16 * sin(w * 3.0 + f[0].x) + 0.1 * sin(w * 7.0 + f[0].y))
				punkte.append(welt.iso(f[0] + Vector2.from_angle(w) * r))
				farben.append(Color(0.56, 0.56, 0.47, 0.5 if ring == 0 else 0.0))
		for i in 28:
			var j: int = (i + 1) % 28
			reihen.append_array([0, 1 + i, 1 + j, 1 + i, 29 + i, 29 + j, 1 + i, 29 + j, 1 + j])
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), reihen, punkte, farben)
	for k in _kiesel:
		Hochalm._brocken(self, welt.iso(k[0]), k[1], rng)
	for d in _dinge:
		var t: Texture2D = _bilder[d[1]]
		var breit: float = d[3] * welt.KACHEL_B
		var g := Vector2(breit, breit * t.get_height() / t.get_width())
		var ort: Vector2 = welt.iso(d[2]) + Vector2(-g.x / 2.0, breit / 4.0 - g.y)
		draw_texture_rect(t, Rect2(ort + Vector2(g.x if d[4] else 0.0, 0), Vector2(-g.x if d[4] else g.x, g.y)), false)
