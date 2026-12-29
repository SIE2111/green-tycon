extends Control
# Das grosse Finale 2040: Feuerwerk ueber der Stadt und das Siegerbild (Wunsch des Nutzers 22.12.2026)

var map
var _funken: Array = []   # [Position, Geschwindigkeit, Farbe, Leben, Gesamtleben]
var _zeit := 0.0
var _naechste := 0.0
var _raketen: Array = []   # [Position, Ziel-Y, Farbe]
const FARBEN := [Color(1, 0.85, 0.3), Color(0.5, 1, 0.55), Color(0.4, 0.8, 1), Color(1, 0.5, 0.6), Color(1, 1, 1), Color(0.8, 0.6, 1)]

func start(m) -> void:
	map = m
	z_index = 120
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_preset(Control.PRESET_FULL_RECT)
	position = Vector2.ZERO
	size = get_viewport_rect().size
	_text_bauen()
	randomize()
	for i in 4:
		_rakete()

func _rakete() -> void:
	var gr: Vector2 = get_viewport_rect().size
	_raketen.append([Vector2(randf_range(0.1, 0.9) * gr.x, gr.y), randf_range(0.08, 0.5) * gr.y, FARBEN[randi() % FARBEN.size()]])

func _knall(p: Vector2, farbe: Color) -> void:
	var n := 70
	for i in n:
		var w: float = TAU * float(i) / n + randf() * 0.1
		var tempo: float = randf_range(60.0, 260.0)
		var f: Color = farbe if randf() < 0.75 else FARBEN[randi() % FARBEN.size()]
		var leben: float = randf_range(0.9, 1.7)
		_funken.append([p, Vector2(cos(w), sin(w)) * tempo, f, leben, leben])

func _process(delta: float) -> void:
	_zeit += delta
	_naechste -= delta
	if _naechste <= 0.0:
		_naechste = randf_range(0.25, 0.7)
		_rakete()
	for r in _raketen.duplicate():
		r[0] += Vector2(0, -420.0 * delta)
		if r[0].y <= r[1]:
			_knall(r[0], r[2])
			_raketen.erase(r)
	for f in _funken.duplicate():
		f[1] += Vector2(0, 160.0 * delta)
		f[1] *= 1.0 - 0.9 * delta
		f[0] += f[1] * delta
		f[3] -= delta
		if f[3] <= 0.0:
			_funken.erase(f)
	if _funken.size() > 1500:
		_funken = _funken.slice(_funken.size() - 1500)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.05, 0.12, 0.62))
	for r in _raketen:
		draw_line(r[0], r[0] + Vector2(0, 14), r[2], 3.0)
	for f in _funken:
		var a: float = clampf(float(f[3]) / float(f[4]), 0.0, 1.0)
		var c: Color = f[2]
		c.a = a
		draw_circle(f[0], 2.0 + 2.0 * a, c)

func _text_bauen() -> void:
	var p = map.projekte
	var rahmen := PanelContainer.new()
	rahmen.add_theme_stylebox_override("panel", p._kasten(Color(0.97, 0.94, 0.83, 0.96), 22, Color(0.95, 0.75, 0.2), 6))
	add_child(rahmen)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	rahmen.add_child(v)
	var geschafft: bool = map.dash.current_co2 <= map.ZIEL_REST
	var dunkel := Color(0.15, 0.2, 0.1)
	var zeile := func(s: String, g: int, farbe: Color = dunkel) -> void:
		var l: Label = p._text(map.Stadt.t(s), g, farbe)
		l.custom_minimum_size.x = 560.0
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	zeile.call("✨ 2040: Das große Finale ✨", 30, Color(0.7, 0.45, 0.0))
	if geschafft:
		zeile.call("🌍 Smogville ist die Greenest City of the Century!", 24, Color(0.1, 0.45, 0.2))
		zeile.call("⭐⭐⭐", 34)
		zeile.call("Aus der verrauchten Industriestadt von 1980 ist eine saubere Öko-Metropole geworden. Danke, Max, und danke, Bürgermeister!", 17)
	else:
		zeile.call("Smogville ist grün geworden, aber nicht ganz am Ziel.", 22, Color(0.1, 0.45, 0.2))
		zeile.call("⭐⭐", 34)
		zeile.call("Noch %d t CO2 sind übrig. Der Weg war richtig, probier es noch einmal." % int(map.dash.current_co2), 17)
	v.add_child(HSeparator.new())
	zeile.call("😷 Feinstaub: %s   🗑️ Restmüll: %s   🌍 CO2: %s" % [map.klima.menge_text("staub"), map.klima.menge_text("muell"), map.klima.menge_text("co2")], 18)
	zeile.call("⚡ Sauberer Strom: %d %%   💧 Wasser: %d %%" % [int(map.klima.wert("strom")), int(map.klima.wert("wasser"))], 18)
	zeile.call("👥 %s Einwohner (1980: 5.000)   😊 Zufriedenheit: %d %%" % [p.punkte(map.population), int(map._zufrieden())], 18)
	zeile.call("🏗️ Bauwerke: %d   💡 Erfindungen: %d" % [int(map.ziel.stand("bauwerke")), int(map.ziel.stand("ideen"))], 18)
	zeile.call("💶 Geld am Ende: %s €" % p.punkte(map.dash.player_capital), 18)
	var b := Button.new()
	b.text = "🏆 Zum Gesamtranking"
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(func():   # zum Schluss die Rangliste ueber alle Jahrzehnte (Wunsch des Nutzers 29.12.2026)
		queue_free()
		map.ziel.RanglisteScript.oeffne(map, 2030, true))
	v.add_child(b)
	var mitte := func() -> void:
		if not is_instance_valid(rahmen):
			return
		rahmen.reset_size()
		rahmen.position = ((get_viewport_rect().size - rahmen.size) / 2.0).max(Vector2(8, 8))
	mitte.call()
	get_tree().process_frame.connect(mitte, CONNECT_ONE_SHOT)
	resized.connect(mitte)
