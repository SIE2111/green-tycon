extends CanvasLayer
# Grosse Sanduhr mitten im Bild, solange nach dem Anmelden der Spielstand geladen wird (Wunsch des Nutzers 1.1.2027).
# Haengt an der Wurzel und bleibt ueber den Szenenwechsel stehen, bis die Karte gezeichnet ist.

const HOCH := 130.0                        # halbe Hoehe der Uhr
const DAUER := 2.6                         # so lange rieselt der Sand, dann dreht sie sich um
const SZENE_FERTIG := 6                    # Bilder der neuen Szene, bevor die Uhr verschwindet

var _flaeche := Control.new()
var _uhr := Node2D.new()
var _text := Label.new()
var _t := 0.0
var _wechselt := false
var _bilder := 0

static func zeige(knoten: Node, satz: String = "Spielstand wird geladen ..."):
	for n in knoten.get_tree().root.get_children():   # schon da (vom Anmelden): nur der Satz wechselt
		if n.has_method("wechsle") and not n.is_queued_for_deletion():
			n._text.text = satz
			return n
	var l = load("res://scripts/Ladeschirm.gd").new()
	knoten.get_tree().root.add_child(l)
	l._text.text = satz
	return l

static func schliesse(knoten: Node) -> void:
	for n in knoten.get_tree().root.get_children():
		if n.has_method("wechsle"):
			n.weg()

func _ready() -> void:
	layer = 120
	_flaeche.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flaeche.mouse_filter = Control.MOUSE_FILTER_STOP
	_flaeche.draw.connect(func(): _flaeche.draw_rect(Rect2(Vector2.ZERO, _flaeche.size), Color(0.07, 0.17, 0.11, 0.86)))
	add_child(_flaeche)
	_flaeche.add_child(_uhr)
	_uhr.draw.connect(_zeichne)
	_text.text = "Spielstand wird geladen ..."
	_text.add_theme_font_size_override("font_size", 30)
	_text.add_theme_color_override("font_color", Color(0.98, 0.96, 0.86))
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_flaeche.add_child(_text)
	_stelle()

func _stelle() -> void:
	var g: Vector2 = _flaeche.get_viewport_rect().size
	_uhr.position = g / 2.0 - Vector2(0, 25)
	_text.size = Vector2(g.x, 44)
	_text.position = Vector2(0, g.y / 2.0 + HOCH + 5.0)

func weg() -> void:
	queue_free()

# Szene laden, ohne dass die Sanduhr stehen bleibt (im Web ohne Threads laedt es am Stueck)
func wechsle(pfad: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var szene: PackedScene = null
	if ResourceLoader.load_threaded_request(pfad) == OK:
		while ResourceLoader.load_threaded_get_status(pfad) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await get_tree().process_frame
		szene = ResourceLoader.load_threaded_get(pfad)
	if szene == null or get_tree().change_scene_to_packed(szene) != OK:
		get_tree().change_scene_to_file(pfad)
	_wechselt = true

func _process(delta: float) -> void:
	_t += minf(delta, 0.05)
	_stelle()
	_uhr.queue_redraw()
	if _wechselt and get_tree().current_scene != null:
		_bilder += 1
		if _bilder == SZENE_FERTIG:
			_flaeche.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var w := create_tween()
			w.tween_property(_flaeche, "modulate:a", 0.0, 0.35)
			w.tween_callback(queue_free)

# halbe Breite des Glases in der Hoehe y (-1 oben bis 1 unten)
static func _breit(y: float) -> float:
	return lerpf(5.0, 62.0, pow(smoothstep(0.0, 0.75, absf(y)), 0.8))

# Sand oder Glas zwischen zwei Hoehen als Vieleck
static func _koerper(von: float, bis: float, rand: float) -> PackedVector2Array:
	var l := PackedVector2Array()
	var r := PackedVector2Array()
	for i in 25:
		var y: float = lerpf(von, bis, i / 24.0)
		var b: float = maxf(1.5, _breit(y) - rand)
		l.append(Vector2(-b, y * (HOCH - 16.0)))
		r.append(Vector2(b, y * (HOCH - 16.0)))
	r.reverse()
	l.append_array(r)
	return l

func _zeichne() -> void:
	var runde: float = fmod(_t, DAUER + 0.6)
	var f: float = clampf(runde / DAUER, 0.0, 1.0)
	_uhr.rotation = smoothstep(DAUER, DAUER + 0.6, runde) * PI   # umdrehen; danach sieht sie gleich aus wie am Anfang
	var sand := Color(0.95, 0.76, 0.33)
	_uhr.draw_colored_polygon(_koerper(-1.0, 1.0, 0.0), Color(0.80, 0.92, 0.94, 0.34))
	if f < 0.99:
		var g: float = smoothstep(0.0, 0.3, runde)   # gleich nach dem Umdrehen rutscht der Sand herunter
		_uhr.draw_colored_polygon(_koerper(lerpf(-1.0, lerpf(-0.72, -0.03, sqrt(f)), g), lerpf(-0.28, 0.0, g), 6.0), sand)
		_uhr.draw_line(Vector2(0, -4), Vector2(0, HOCH - 18.0), sand, 4.0)
	if f > 0.01:
		_uhr.draw_colored_polygon(_koerper(1.0 - 0.72 * (1.0 - sqrt(1.0 - f)) - 0.02, 1.0, 6.0), sand)
	var umriss := _koerper(-1.0, 1.0, 0.0)
	umriss.append(umriss[0])
	_uhr.draw_polyline(umriss, Color(0.93, 0.98, 0.98), 4.0, true)
	for s in [-1.0, 1.0]:
		_uhr.draw_line(Vector2(s * 76, -HOCH + 8), Vector2(s * 76, HOCH - 8), Color(0.36, 0.22, 0.11), 12.0)
		_uhr.draw_line(Vector2(s * 76, -HOCH + 8), Vector2(s * 76, HOCH - 8), Color(0.66, 0.44, 0.23), 7.0)
		var r := Rect2(-92, s * (HOCH - 6.0) - 12.0, 184, 24)
		_uhr.draw_rect(r, Color(0.36, 0.22, 0.11))
		_uhr.draw_rect(r.grow(-3), Color(0.72, 0.49, 0.26))
		_uhr.draw_rect(Rect2(r.position + Vector2(3, 3), Vector2(178, 5)), Color(0.86, 0.64, 0.38))
