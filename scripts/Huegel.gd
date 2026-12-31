extends Node2D
# Sanfter Huegel oder Steingruppe auf der Wiese (Wunsch des Nutzers 31.12.2026). Der Huegel ist dieselbe Wiese wie rundherum,
# nur gewoelbt und schattiert, darum gibt es keinen Rand. Gemalte Bilder nach docs/huegel_bogen.md haben Vorrang:
# assets/landschaft/huegel_2.png bis huegel_4.png und steine_1.png (dann zeigt TileWorld ein gewoehnliches Bild).
# Nullpunkt ist die vordere Ecke des Grundes, wie bei allen Landschaftsbildern.

const HOCH := {2: 26.0, 3: 40.0, 4: 54.0}
const TEILE := 7           # Vierecke je Kachel
const FELS := preload("res://assets/landschaft/felsen.png")
const BAUM := preload("res://assets/landschaft/baum_laub.png")
const BLUMEN := [Color(0.98, 0.96, 0.9), Color(0.98, 0.84, 0.3), Color(0.82, 0.55, 0.78)]

var welt
var kachel := Vector2i.ZERO
var g := 2
var steine := false
var rest := 1.0            # 1 = unberuehrt, 0 = eingeebnet
var natur: Node2D          # Steine, Baum und Blumen: eigener Knoten mit dem Material der Baeume

func _init(w, k: Vector2i, gross: int, nur_steine: bool) -> void:
	welt = w
	kachel = k
	g = gross
	steine = nur_steine
	natur = Node2D.new()
	natur.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	natur.draw.connect(_natur)
	add_child(natur)

func setze_rest(r: float) -> void:
	if absf(r - rest) > 0.02:
		rest = r
		queue_redraw()
		natur.queue_redraw()

func _rng() -> RandomNumberGenerator:
	var z := RandomNumberGenerator.new()
	z.seed = kachel.x * 7919 + kachel.y * 104729 + g
	return z

# u, v in Kacheln ab der hinteren Ecke
func _hoehe(u: float, v: float) -> float:
	if steine:
		return 0.0
	var p := Vector2(u, v) / g * 2.0 - Vector2.ONE
	var w: float = p.angle()
	var phase: float = float(absi(kachel.x * 31 + kachel.y * 17) % 60) / 10.0
	var r: float = p.length() / (0.93 + 0.06 * sin(w * 3.0 + phase))   # kein perfekter Kreis
	if r >= 1.0:
		return 0.0
	return float(HOCH[g]) * rest * pow(cos(r * PI / 2.0), 1.7)

func _ort(u: float, v: float) -> Vector2:
	return welt.iso(Vector2(u, v)) - welt.iso(Vector2(g, g)) - Vector2(0, _hoehe(u, v))

func _draw() -> void:
	if steine:
		return
	var tex: Texture2D = welt._texturen.get("gras")
	var n: int = g * TEILE
	var p := PackedVector2Array()
	var f := PackedColorArray()
	var uv := PackedVector2Array()
	var da := {}
	for i in n + 1:
		for j in n + 1:
			var u: float = float(i) / TEILE
			var v: float = float(j) / TEILE
			var h: float = _hoehe(u, v)
			if h > 0.0:
				da[Vector2i(i, j)] = true
			var du: float = _hoehe(u + 0.05, v) - _hoehe(u - 0.05, v)
			var dv: float = _hoehe(u, v + 0.05) - _hoehe(u, v - 0.05)
			# Licht von links oben: Die Seite nach links hinten ist hell, die nach rechts vorne im Schatten
			var hell: float = clampf(1.0 + du * 0.075 + dv * 0.02, 0.68, 1.22)
			var c := Color(0.82, 1.18, 0.78)
			var erde := Color(0.98, 0.72, 0.5)   # wo der Bagger schon war, sieht man die Erde
			c = c.lerp(erde, clampf((1.0 - rest) * 2.5, 0.0, 0.85) * clampf(h / 3.0, 0.0, 1.0))
			p.append(_ort(u, v))
			f.append(Color(c.r * hell, c.g * hell, c.b * hell))
			uv.append((Vector2(kachel) + Vector2(u, v)) / 2.0)
	var ix := PackedInt32Array()
	for s in 2 * n - 1:   # von hinten nach vorne
		for i in range(maxi(0, s - n + 1), mini(s, n - 1) + 1):
			var j: int = s - i
			if da.has(Vector2i(i, j)) or da.has(Vector2i(i + 1, j)) or da.has(Vector2i(i, j + 1)) or da.has(Vector2i(i + 1, j + 1)):
				var a: int = i * (n + 1) + j
				ix.append_array([a, a + n + 1, a + n + 2, a, a + n + 2, a + 1])
	if not ix.is_empty():
		RenderingServer.canvas_item_set_custom_rect(get_canvas_item(), true, Rect2(-g * 64.0, -g * 64.0 - 70.0, g * 128.0, g * 64.0 + 70.0))
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), ix, p, f, uv, PackedInt32Array(), PackedFloat32Array(), tex.get_rid() if tex != null else RID())

func _fels(u: float, v: float, b: float, links: bool) -> void:
	var gr: Vector2 = FELS.get_size() * b / FELS.get_width()
	natur.draw_set_transform(_ort(u, v), 0.0, Vector2(-1.0 if links else 1.0, 1.0))
	natur.draw_texture_rect(FELS, Rect2(Vector2(-gr.x / 2.0, -gr.y * 0.62), gr), false)
	natur.draw_set_transform(Vector2.ZERO)

func _natur() -> void:
	var z := _rng()
	if steine:
		if rest < 0.05:
			return
		var orte := [Vector3(0.36, 0.34, 78), Vector3(0.7, 0.42, 52), Vector3(0.42, 0.74, 44), Vector3(0.76, 0.78, 34)]
		for i in ceili((2 + z.randi() % 3) * rest):
			var o: Vector3 = orte[i]
			_fels(o.x + z.randf_range(-0.06, 0.06), o.y + z.randf_range(-0.06, 0.06), o.z * z.randf_range(0.85, 1.12), z.randf() < 0.5)
		return
	if rest < 0.9:   # Bewuchs kommt zuerst weg
		return
	for i in g * g * 3:   # Blumen und Grasbueschel
		var u: float = z.randf_range(0.2, 0.8) * g
		var v: float = z.randf_range(0.2, 0.8) * g
		var o: Vector2 = _ort(u, v)
		var farbe: Color = BLUMEN[z.randi() % 3]
		if i % 3 == 0:
			for d in 3:
				natur.draw_circle(o + Vector2(d * 4 - 4, (d % 2) * 2.5), 1.6, farbe)
		else:
			for d in [-2.5, 0.0, 2.5]:
				natur.draw_line(o + Vector2(d * 0.4, 0), o + Vector2(d, -5.5 + absf(d) * 0.4), Color(0.24, 0.43, 0.16, 0.75), 1.1)
	_fels(z.randf_range(0.25, 0.4) * g, z.randf_range(0.6, 0.75) * g, 38.0 + g * 5.0, z.randf() < 0.5)
	if g >= 3:
		var b: float = 62.0 + g * 6.0
		var gr: Vector2 = BAUM.get_size() * b / BAUM.get_width()
		natur.draw_texture_rect(BAUM, Rect2(_ort(z.randf_range(0.42, 0.55) * g, z.randf_range(0.36, 0.5) * g) - Vector2(gr.x / 2.0, gr.y * 0.9), gr), false)
