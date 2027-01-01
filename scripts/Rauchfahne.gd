extends Node2D
# Dunkle Rauchfahne fuer Diesellok und Kohlekahn (Wunsch des Nutzers 24.12.2026). Die Wolken bleiben ueber der Karte
# stehen, waehrend das Fahrzeug weiterfaehrt, auch wenn man die Karte schiebt oder zoomt. Nur Schmuck.

const TAKT := 0.15           # Sekunden von Wolke zu Wolke
const LEBEN := 2.4

var welt = null
var gross := 1.0             # 1 = grosse Lok
var dampf := false           # Dampflok: heller Dampf statt Dieselruss
var _wolken: Array = []      # [Ort auf der Karte, Tempo, Alter, Breite]
var _uhr := 0.0
static var _bild: Texture2D = null   # einmal erzeugen und festhalten, sonst erscheinen leere Kaestchen

func _process(d: float) -> void:
	if not is_visible_in_tree():
		_wolken.clear()
		return
	for w in _wolken:
		w[0] += w[1] * d
		w[1] += Vector2(14, -10) * gross * d
		w[2] += d
	_wolken = _wolken.filter(func(w): return w[2] < LEBEN)
	_uhr += d
	if _uhr >= TAKT:
		_uhr = fmod(_uhr, TAKT)
		var ort: Vector2 = welt._ebene.get_global_transform().affine_inverse() * global_position
		_wolken.append([ort, Vector2(0, -randf_range(25.0, 48.0) * gross).rotated(randf_range(-0.25, 0.25)), 0.0, randf_range(46.0, 70.0) * gross])
	queue_redraw()

func _draw() -> void:
	draw_set_transform_matrix(get_global_transform().affine_inverse() * welt._ebene.get_global_transform())
	if _bild == null:
		_bild = welt._wolken_textur()
	var t: Texture2D = _bild
	for w in _wolken:
		var alt: float = w[2] / LEBEN
		var g := Vector2(w[3], w[3] * t.get_height() / t.get_width()) * lerpf(0.35, 1.0, alt)
		draw_texture_rect(t, Rect2(w[0] - g / 2.0, g), false, (Color(0.78, 0.77, 0.76).lerp(Color(0.95, 0.95, 0.95), alt) if dampf else Color(0.25, 0.24, 0.23).lerp(Color(0.45, 0.44, 0.43), alt)) * Color(1, 1, 1, 0.75 * (1.0 - alt)))
