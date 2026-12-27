extends "res://scripts/Finale.gd"
# Ein Projekt ist fertig (Wunsch des Nutzers 27.12.2026): kurzes Feuerwerk ueber der Karte und eine Tafel, die sagt,
# was es bringt. Die Karte bleibt zu sehen, nur die Tafel selbst nimmt Klicks an.

const FEUER := 5.0     # Sekunden mit neuen Raketen
const TAFEL := 14.0    # danach geht die Tafel von selbst zu

var _tafel: PanelContainer

func zeige(m, kopf: String, satz: String, wirkung: String) -> void:
	map = m
	z_index = 95
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = get_viewport_rect().size
	_tafel = PanelContainer.new()
	_tafel.add_theme_stylebox_override("panel", map.projekte._kasten(Color(0.97, 0.94, 0.83, 0.97), 16, Color(0.95, 0.75, 0.2), 5))
	add_child(_tafel)
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 14)
	_tafel.add_child(reihe)
	var ki := TextureRect.new()
	ki.texture = load("res://assets/ki_roboter_freut.png")
	ki.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ki.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ki.custom_minimum_size = Vector2(96, 96)
	reihe.add_child(ki)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	reihe.add_child(v)
	for z in [["🎉 Projekt geschafft!", 18, Color(0.7, 0.45, 0.0)], [kopf, 24, Color(0.1, 0.45, 0.2)], [satz, 16, Color(0.15, 0.2, 0.1)], [wirkung, 17, Color(0.1, 0.4, 0.2)]]:
		if z[0] == "":
			continue
		var l: Label = map.projekte._text(map.Stadt.t(z[0]), z[1], z[2])
		l.custom_minimum_size.x = 430.0
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
	var b := Button.new()
	b.text = "Super!"
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(160, 44)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.pressed.connect(_tafel.hide)
	v.add_child(b)
	_mitte()
	_mitte.call_deferred()
	for i in 5:
		_rakete()
	load("res://scripts/Stimme.gd").sprich("Projekt geschafft! %s. %s" % [kopf.substr(kopf.find(" ") + 1), satz])

func _mitte() -> void:
	_tafel.reset_size()
	_tafel.position = Vector2((size.x - _tafel.size.x) / 2.0, maxf(8.0, (size.y - map._hand_height() - _tafel.size.y) / 2.0))

func _process(delta: float) -> void:
	if _zeit > FEUER:
		_naechste = 9.0
	else:
		_naechste = minf(_naechste, 0.3)   # dicht, weil es nur kurz dauert
	if _zeit > TAFEL:
		_tafel.hide()
	super(delta)
	if not _tafel.visible and _zeit > FEUER and _funken.is_empty() and _raketen.is_empty():
		queue_free()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.05, 0.12, 0.4 * clampf(FEUER + 1.0 - _zeit, 0.0, 1.0) * minf(1.0, _zeit * 3.0)))
	for r in _raketen:
		draw_line(r[0], r[0] + Vector2(0, 14), r[2], 3.0)
	for f in _funken:
		var a: float = clampf(float(f[3]) / float(f[4]), 0.0, 1.0)
		draw_circle(f[0], 2.5 + 2.5 * a, Color(f[2], a))
