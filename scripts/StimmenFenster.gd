extends RefCounted
# Stimme fuer K.I. und Erzaehler selbst waehlen und anhoeren (Wunsch des Nutzers 26.12.2026)

const Stimme = preload("res://scripts/Stimme.gd")
const PROBE := "Hallo Max, ich bin K.I.! Gemeinsam machen wir die Stadt wieder grün."

static func oeffne(map: Node) -> void:
	rahmen(map, "🔊 Stimme von K.I.", _fuellen, Stimme.stopp)

# Fenster mit Titel, ✖ und rollender Liste (auch MusikFenster.gd)
static func rahmen(map: Node, titel: String, fuellen: Callable, beim_zu: Callable) -> void:
	var layer := Control.new()
	layer.z_index = 110
	layer.size = map.get_viewport().get_visible_rect().size
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	var zu := func():
		beim_zu.call()
		layer.queue_free()
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed:
			zu.call())
	layer.add_child(dim)
	var pc := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.16, 0.11, 0.07, 0.98)
	st.border_color = Color(0.55, 0.38, 0.18)
	st.set_border_width_all(4)
	st.set_corner_radius_all(10)
	st.set_content_margin_all(18)
	pc.add_theme_stylebox_override("panel", st)
	layer.add_child(pc)
	var aussen := VBoxContainer.new()
	aussen.add_theme_constant_override("separation", 10)
	pc.add_child(aussen)
	var kopf := HBoxContainer.new()
	aussen.add_child(kopf)
	var t := Label.new()
	t.text = titel
	t.add_theme_font_size_override("font_size", 24)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(t)
	var x := _knopf("✖", zu)
	x.custom_minimum_size = Vector2(48, 44)
	kopf.add_child(x)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.custom_minimum_size = Vector2(440, 0)
	aussen.add_child(v)
	fuellen.call(v)
	map.add_child(layer)
	pc.reset_size()
	pc.position = ((layer.size - pc.get_combined_minimum_size()) / 2.0).max(Vector2(8, 8))
	map.fenster_rollbar(pc, true, v)

static func _knopf(text: String, tun: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 44)
	b.pressed.connect(tun)
	return b

static func _fuellen(v: VBoxContainer) -> void:
	for c in v.get_children():
		v.remove_child(c)
		c.queue_free()
	if Stimme.nur_einfach():
		var tipp := Label.new()
		tipp.text = Stimme.TIPP
		tipp.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tipp.custom_minimum_size = Vector2(440, 0)
		v.add_child(tipp)
	var wahl: String = Stimme.gewaehlt()
	var alle: Array = [["", "Automatisch (die beste)"]] + Stimme.liste()
	for s in alle:
		var id: String = s[0]
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 8)
		v.add_child(r)
		var b := _knopf(("✔ " if id == wahl else "") + String(s[1]), func():
			Stimme.waehle_fest(id)
			Stimme.sprich(PROBE, "K.I.")
			_fuellen.call_deferred(v))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(b)
		r.add_child(_knopf("▶ Anhören", func(): Stimme.probe(id, PROBE)))
	if Stimme.liste().is_empty():
		var leer := Label.new()
		leer.text = "Dieses Gerät meldet keine Stimmen zum Auswählen."
		leer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		leer.custom_minimum_size = Vector2(440, 0)
		v.add_child(leer)
