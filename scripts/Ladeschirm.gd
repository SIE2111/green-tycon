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
	_flaeche.draw.connect(func(): _flaeche.draw_rect(Rect2(Vector2.ZERO, _flaeche.size), Color(0.06, 0.15, 0.10, 0.97)))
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

# halbe Breite des Glases in der Hoehe y (-1 oben bis 1 unten): schmale Taille, runde Bauchung
static func _breit(y: float) -> float:
	var t: float = absf(y)
	return 5.0 + 57.0 * smoothstep(0.02, 0.66, t) - 13.0 * pow(smoothstep(0.66, 1.0, t), 2.0)

const H := HOCH - 20.0   # halbe Hoehe des Glases

static func _seite(von: float, bis: float, rand: float, s: float) -> PackedVector2Array:
	var l := PackedVector2Array()
	for i in 31:
		var y: float = lerpf(von, bis, i / 30.0)
		l.append(Vector2(s * maxf(1.5, _breit(y) - rand), y * H))
	return l

func _fuelle(punkte: PackedVector2Array, oben: Color, unten: Color) -> void:
	var von := INF
	var bis := -INF
	for p in punkte:
		von = minf(von, p.y)
		bis = maxf(bis, p.y)
	var farben := PackedColorArray()
	for p in punkte:
		farben.append(oben.lerp(unten, (p.y - von) / maxf(1.0, bis - von)))
	_uhr.draw_polygon(punkte, farben)

# Sand: Oberflaeche ist in der Mitte eine Mulde (oben) oder ein Haeufchen (unten)
func _sand(von: float, bis: float, welle: float) -> void:
	var l := _seite(von, bis, 6.0, -1.0)
	var r := _seite(bis, von, 6.0, 1.0)
	var b: float = maxf(1.5, _breit(von) - 6.0)
	var punkte := PackedVector2Array()
	punkte.append_array(l)
	punkte.append_array(r)
	for i in range(1, 16):
		var x: float = lerpf(b, -b, i / 16.0)
		punkte.append(Vector2(x, von * H + welle * (0.5 + 0.5 * cos(x / b * PI))))
	_fuelle(punkte, Color(1.0, 0.86, 0.45), Color(0.87, 0.60, 0.20))

func _kasten(r: Rect2, farbe: Color, rand: Color, rund: int) -> void:
	var st := StyleBoxFlat.new()
	st.bg_color = farbe
	st.border_color = rand
	st.set_border_width_all(3)
	st.set_corner_radius_all(rund)
	st.anti_aliasing = true
	st.draw(_uhr.get_canvas_item(), r)

func _zeichne() -> void:
	var runde: float = fmod(_t, DAUER + 0.6)
	var f: float = clampf(runde / DAUER, 0.0, 1.0)
	_uhr.rotation = smoothstep(DAUER, DAUER + 0.6, runde) * PI   # umdrehen; danach sieht sie gleich aus wie am Anfang
	for i in 6:   # weicher Lichtschein
		_uhr.draw_circle(Vector2.ZERO, 190.0 - i * 24.0, Color(0.75, 0.95, 0.55, 0.028))
	var holz := Color(0.70, 0.45, 0.24)
	var dunkel := Color(0.33, 0.19, 0.09)
	var messing := Color(0.95, 0.78, 0.36)
	# gedrechselte Saeulen hinter dem Glas
	for s in [-1.0, 1.0]:
		var x: float = s * 74.0
		_uhr.draw_line(Vector2(x, -H), Vector2(x, H), dunkel, 11.0, true)
		_uhr.draw_line(Vector2(x - 1.5, -H), Vector2(x - 1.5, H), holz, 6.0, true)
		for k in [[-0.68, 8.0], [0.0, 10.5], [0.68, 8.0]]:
			_uhr.draw_circle(Vector2(x, float(k[0]) * H), float(k[1]), dunkel)
			_uhr.draw_circle(Vector2(x - 1.0, float(k[0]) * H - 1.0), float(k[1]) - 3.0, holz)
			_uhr.draw_circle(Vector2(x - 3.0, float(k[0]) * H - 3.0), 2.0, Color(1.0, 0.86, 0.62, 0.8))
	var glas := _seite(-1.0, 1.0, 0.0, -1.0)
	glas.append_array(_seite(1.0, -1.0, 0.0, 1.0))
	_fuelle(glas, Color(0.70, 0.90, 0.95, 0.30), Color(0.55, 0.80, 0.88, 0.22))
	var g: float = smoothstep(0.0, 0.3, runde)   # gleich nach dem Umdrehen rutscht der Sand herunter
	var oben: float = lerpf(-1.0, lerpf(-0.74, -0.04, f * f * 0.5 + f * 0.5), g)
	var ende: float = lerpf(-0.30, -0.02, g)
	if oben < ende - 0.06:
		_sand(oben, ende, minf(12.0, (ende - oben) * H * 0.5) * g)
	var hoch: float = 1.0 - 0.60 * sqrt(f)
	if hoch < 0.96:
		_sand(hoch, 0.99, -17.0 * minf(1.0, f * 3.0))
	if f < 0.99 and g > 0.2:   # Strahl mit einzelnen Koernern
		var ziel: float = minf(H - 6.0, hoch * H - 14.0 * minf(1.0, f * 3.0))
		_uhr.draw_line(Vector2(0, -6), Vector2(0, ziel), Color(0.98, 0.80, 0.36), 3.0, true)
		for i in 9:
			var w: float = fmod(_t * 1.7 + i / 9.0, 1.0)
			_uhr.draw_circle(Vector2(sin(i * 7.3 + _t * 9.0) * 2.6 * w, lerpf(0.0, ziel, w * w)), 2.0, Color(1.0, 0.90, 0.55))
	# Rand und Glanz
	var umriss := glas.duplicate()
	umriss.append(glas[0])
	_uhr.draw_polyline(umriss, Color(0.90, 0.98, 1.0, 0.95), 3.5, true)
	for teil in [[-0.86, -0.36], [0.36, 0.86]]:
		_uhr.draw_polyline(_seite(teil[0], teil[1], 10.0, -1.0), Color(1, 1, 1, 0.55), 5.0, true)
		_uhr.draw_polyline(_seite(teil[0] + 0.12, teil[1] - 0.12, 9.0, 1.0), Color(1, 1, 1, 0.22), 3.0, true)
	# Deckel und Boden mit Messingring
	for s in [-1.0, 1.0]:
		var m: float = s * (HOCH - 7.0)
		_kasten(Rect2(-56, s * (H + 3.0) - 6.0, 112, 12), messing, Color(0.55, 0.38, 0.12), 5)
		_kasten(Rect2(-92, m - 11.0, 184, 22), holz, dunkel, 10)
		_uhr.draw_line(Vector2(-80, m - 5.0), Vector2(80, m - 5.0), Color(0.93, 0.72, 0.46), 3.0, true)
		for x in [-74.0, 74.0]:
			_uhr.draw_circle(Vector2(x, m), 4.5, messing)
			_uhr.draw_circle(Vector2(x - 1.0, m - 1.0), 1.6, Color(1, 0.97, 0.8))
