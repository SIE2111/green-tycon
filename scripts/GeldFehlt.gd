# Wenn das Geld nicht reicht: Betrag rot blinken lassen und sagen, wie viel fehlt
extends RefCounted

static var _re: RegEx = null

static func _muster() -> RegEx:
	if _re == null:
		_re = RegEx.create_from_string("\\d[\\d.]* ?(EUR|€)")
	return _re

# Betrag aus einem Text wie "Kaufen  500 EUR"; 0, wenn keiner darin steht
static func betrag(text: String) -> float:
	var m: RegExMatch = _muster().search(text)
	return 0.0 if m == null else float(m.get_string().replace("EUR", "").replace("€", "").replace(".", "").strip_edges())

static func punkte(wert: float) -> String:
	var s: String = str(int(wert))
	var i: int = s.length() - 3
	while i > (1 if s.begins_with("-") else 0):
		s = s.insert(i, ".")
		i -= 3
	return s

static func satz(kosten: float, geld: float) -> String:
	return "Dafür reicht das Geld nicht! Es kostet %s €, da sind aber nur %s €. Es fehlen noch %s €." % [punkte(kosten), punkte(floorf(maxf(0.0, geld))), punkte(ceilf(kosten - floorf(maxf(0.0, geld))))]

# c = Button oder Label: der Text bleibt, nur der Betrag darin blinkt rot
static func blinke(c: Control, rot: Color = Color(1.0, 0.42, 0.36)) -> void:
	if not c.is_inside_tree():   # erst im Baum stimmen Schrift und Farben
		c.ready.connect(blinke.bind(c, rot), CONNECT_ONE_SHOT)
		return
	var farbe: Color = c.get_theme_color("font_color")
	var t: String = String(c.get("text")).replace("[", "[lb]")
	var aus := Color(rot, 0.3)
	t = _muster().sub(t, "[color=#%s][pulse freq=1.6 color=#%s ease=-2.0]$0[/pulse][/color]" % [rot.to_html(false), aus.to_html()], true)
	var r := RichTextLabel.new()
	r.name = "Blinkt"
	r.bbcode_enabled = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_OFF
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if c is Button else HORIZONTAL_ALIGNMENT_LEFT
	r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	r.add_theme_font_override("normal_font", c.get_theme_font("font"))
	r.add_theme_font_size_override("normal_font_size", c.get_theme_font_size("font_size"))
	r.add_theme_color_override("default_color", farbe)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.text = t
	c.add_child(r)
	for n in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_disabled_color", "font_focus_color"]:
		c.add_theme_color_override(n, Color(0, 0, 0, 0))
