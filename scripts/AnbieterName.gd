extends "res://scripts/PasswortNeu.gd"
# Neu mit Apple oder Google: nur noch Spielername und Regeln (Anbieter.gd). Wird vom LoginScreen geoeffnet.

var gutschein := {}   # Code und Geheimnis

func _schritt_name() -> void:
	_leeren("🌱 Willkommen!", "Such dir einen Spielernamen aus. Nimm nicht deinen echten Namen.")
	var feld := _feld("Spielername")
	feld.max_length = 20
	var regeln: CheckBox = null
	if schirm._regeln != null:
		regeln = schirm._regeln.duplicate(0)
		regeln.text = "Ich habe die Regeln gelesen. Unter 14 sind meine Eltern einverstanden."
		regeln.button_pressed = false
		_v.add_child(regeln)
		var reihe := HBoxContainer.new()
		reihe.alignment = BoxContainer.ALIGNMENT_CENTER
		reihe.add_theme_constant_override("separation", 24)
		for r in [["Regeln (AGB)", "agb"], ["Datenschutz", "datenschutz"]]:
			var b := LinkButton.new()
			b.text = r[0]
			b.add_theme_font_size_override("font_size", 18)
			for f in ["font_color", "font_hover_color", "font_pressed_color"]:
				b.add_theme_color_override(f, GRUEN)
			b.pressed.connect(func(): schirm.Recht.zeige(self, r[1]))
			reihe.add_child(b)
		_v.add_child(reihe)
	var los := func(_x = null):
		if feld.text.strip_edges() == "":
			_fehler("Bitte gib einen Spielernamen ein.")
			return
		if regeln != null and not regeln.button_pressed:
			_fehler("Lies bitte die Regeln und den Datenschutz und hake das Kästchen an.")
			return
		_satz.text = "Einen Moment ..."
		var a: Dictionary = await Anbieter.hole(gutschein, feld.text.strip_edges(), schirm.city_input.text.strip_edges())
		if not is_inside_tree():
			return
		if a.get("ok", false):
			NetworkManager._angemeldet(a)
			queue_free()
		elif a.get("fehler", "") == "vergeben":
			_fehler("Diesen Spielernamen gibt es schon. Nimm einen anderen.")
		else:
			_fehler(NetworkManager._deutsch(String(a.get("fehler", ""))))
	feld.text_submitted.connect(los)
	_knoepfe("Los geht's", los)
