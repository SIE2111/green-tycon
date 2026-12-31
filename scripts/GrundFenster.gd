extends "res://scripts/BauFenster.gd"
# „Grundstueck beantragen“ im Rathaus: ein Gebaeude antippen (dann stimmt die Groesse von selbst) oder nur eine Groesse

const Kat := preload("res://scripts/BauKatalog.gd")
var _art := "alle"

func _titel_text() -> String:
	return "🗺️ " + raum.tr("Wofür brauchst du den Grund?")

func _begruessung() -> String:
	return map.antrag.voll_satz() if map.antrag.voll() else "Sagen Sie mir, was Sie bauen wollen. Dann zeigen Sie mir die Stelle auf der Karte."

func _lager_voll() -> bool:
	return false

func _uhr() -> void:
	pass

func _uebersicht() -> void:
	if map.antrag.voll():
		_luft()
		_mittig(map.antrag.voll_satz(), 20)
		_luft()
		return
	var z := HFlowContainer.new()
	z.add_theme_constant_override("h_separation", 6)
	_v.add_child(z)
	_text(z, "📐 Nur Grund:", 16).custom_minimum_size.y = 40
	for g in range(map.BAU_STANDARD, map.BAU_MAX + 1):
		_knopf(z, "%dx%d · %s" % [g, g, raum.tr("ab %s €") % _pkt(map._grund_preis(g))], func(): map.antrag.waehle(raum, "", g), 15)
	var f := HFlowContainer.new()
	f.add_theme_constant_override("h_separation", 6)
	_v.add_child(f)
	var alle: Array = _gebaeude()
	for a in Kat.ARTEN:
		if a != "alle" and not alle.any(func(t): return Kat.art(t) == a):
			continue
		var b := _knopf(f, Kat.ARTEN[a], func():
			_art = a
			_gerollt = 0
			_rollt = null
			_neu(), 14)
		if a == _art:
			b.add_theme_stylebox_override("normal", _kasten(Color(0.2, 0.42, 0.2), GRUEN, 2, 8))
	_gitter(alle.filter(func(t): return _art == "alle" or Kat.art(t) == _art).map(func(t): return [t]))

# Alles, was Max in diesem Jahr bauen darf und das nicht schon steht oder einen festen Platz hat
func _gebaeude() -> Array:
	var l: Array = map.NEW_BUILDINGS.keys().filter(func(t): return map._build_ok(t) and int(map.BUILD_YEAR.get(t, 1980)) < 9000 and not map.BAU_PLOT.has(t) and (map._mehrmals(t) or map._bau_objekt(t).is_empty()))
	l.sort_custom(func(a, b): return [int(map.BUILD_YEAR.get(a, 1980)), float(map.NEW_BUILDINGS[a][1])] < [int(map.BUILD_YEAR.get(b, 1980)), float(map.NEW_BUILDINGS[b][1])])
	return l

func _kachel(e: Array) -> Button:
	var t: String = e[0]
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 142)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for n in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(n, _kasten(Color(0.2, 0.16, 0.11) if n == "normal" else Color(0.32, 0.24, 0.13), Color(0.85, 0.62, 0.25), 2, 10))
	b.pressed.connect(func(): map.antrag.waehle(raum, t, map._bau_g(t)))
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 6
	v.offset_right = -6
	v.offset_top = 6
	v.offset_bottom = -5
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var bild := TextureRect.new()
	bild.texture = map._bau_bild(t)
	bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bild.custom_minimum_size = Vector2(0, 66)
	bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(bild)
	var n_ := _text(v, String(map.NEW_BUILDINGS[t][0]), 15)
	n_.size_flags_vertical = Control.SIZE_EXPAND_FILL
	n_.max_lines_visible = 2
	var g: int = map._bau_g(t)
	var u := _text(v, "%dx%d · %s" % [g, g, raum.tr("ab %s €") % _pkt(map._grund_preis(g) * map.antrag.RABATT)], 14, GRUEN)
	for l in [n_, u]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return b
