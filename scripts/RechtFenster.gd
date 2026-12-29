extends CanvasLayer
# Datenschutz und Nutzungsbedingungen zum Lesen (Wunsch des Nutzers 29.12.2026), aus Anmeldung und Einstellungen.
# Texte: docs/recht/*.txt, danach `python tools/recht.py`.

const Texte = preload("res://scripts/RechtTexte.gd")
const Sprache = preload("res://scripts/Sprache.gd")

static func zeige(bei: Node, art: String) -> void:
	var f = load("res://scripts/RechtFenster.gd").new()
	f.art = art
	bei.add_child(f)

var art := "datenschutz"

func _ready() -> void:
	layer = 60
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var dunkel := ColorRect.new()
	dunkel.color = Color(0, 0, 0, 0.6)
	dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dunkel)
	var pc := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.98, 0.96, 0.86)
	st.border_color = Color(0.18, 0.5, 0.28)
	st.set_border_width_all(4)
	st.set_corner_radius_all(16)
	st.set_content_margin_all(16)
	pc.add_theme_stylebox_override("panel", st)
	pc.size = Vector2(minf(820.0, vp.x - 24.0), vp.y - 24.0)
	pc.position = (vp - pc.size) / 2.0
	add_child(pc)
	var aussen := VBoxContainer.new()
	pc.add_child(aussen)
	var zeilen: PackedStringArray = String(Texte.T["%s_%s" % [art, "en" if Sprache.an else "de"]]).split("\n")
	var kopf := HBoxContainer.new()
	aussen.add_child(kopf)
	var titel := _zeile(zeilen[0].substr(2), 24, true)
	titel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(titel)
	var x := Button.new()
	x.text = "Schließen"
	x.focus_mode = Control.FOCUS_NONE
	x.custom_minimum_size = Vector2(120, 46)
	x.add_theme_font_size_override("font_size", 18)
	for f in ["font_color", "font_hover_color", "font_pressed_color"]:
		x.add_theme_color_override(f, Color.WHITE)
	for f in ["normal", "hover", "pressed"]:
		var k := StyleBoxFlat.new()
		k.bg_color = Color(0.18, 0.5, 0.28)
		k.set_corner_radius_all(10)
		k.set_content_margin_all(8)
		x.add_theme_stylebox_override(f, k)
	x.pressed.connect(queue_free)
	kopf.add_child(x)
	var rolle := ScrollContainer.new()
	rolle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	aussen.add_child(rolle)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 7)
	rolle.add_child(v)
	for i in range(1, zeilen.size()):
		v.add_child(_zeile(zeilen[i].trim_prefix("## "), 20 if zeilen[i].begins_with("## ") else 17, zeilen[i].begins_with("## ")))

func _zeile(text: String, groesse: int, gruen: bool) -> Label:
	var l := Label.new()
	l.text = text
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", Color(0.1, 0.4, 0.2) if gruen else Color(0.15, 0.2, 0.1))
	return l
