# Aendern auf der Karte (Wunsch des Nutzers 2.1.2027): Knopf oben mit Menue, waehrend des Aenderns ein Band und ein
# gelber Rahmen, dazu die Auswahl fuer eine Weiche mit kleinen Bildern und Vorschau auf der Karte.
extends RefCounted

const GELB := Color(1.0, 0.8, 0.27)
const GRUEN := Color(0.35, 0.92, 0.35)

var map
var _menue: PanelContainer = null
var _rahmen: Panel = null
var _vorschau: Line2D = null
var _versteckt: Array = []   # was waehrend des Aenderns ausgeblendet ist

func _init(m) -> void:
	map = m

# ---- Menue hinter dem Knopf oben ----
func menue() -> void:
	if menue_zu():
		return
	map._info_zu()
	map._close()
	_menue = PanelContainer.new()
	_menue.z_index = 95
	var k: StyleBoxFlat = map._leisten_kasten(Color(0.14, 0.11, 0.07, 0.98), GELB, 3)
	k.set_content_margin_all(14)
	_menue.add_theme_stylebox_override("panel", k)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_menue.add_child(v)
	var t := Label.new()
	t.text = "Was möchtest du ändern?"
	t.add_theme_font_size_override("font_size", 24)
	v.add_child(t)
	for spec in [["✋ Gebäude verschieben", "bewegen"], ["🗑️ Abreißen oder entfernen", "weg"], ["🛤️ Gleis ändern", "aendern_gleis"],
			["🛣️ Straße ändern", "aendern_strasse"], ["🗺️ Stadt planen (alles)", ""]]:
		var b := _knopf(String(spec[0]), Vector2(430, 58))
		var tool: String = spec[1]
		b.pressed.connect(func():
			menue_zu()
			if tool == "":
				map._stadt_planen()
			else:
				if map._plan_mode:
					map._set_plan_mode(false)
				map._plan_oeffne(tool))
		v.add_child(b)
	var zu := Button.new()
	zu.text = "Schließen"
	zu.focus_mode = Control.FOCUS_NONE
	zu.custom_minimum_size = Vector2(0, 46)
	zu.pressed.connect(menue_zu)
	v.add_child(zu)
	map._area.add_child(_menue)
	_menue.reset_size()
	var vp: Vector2 = map.get_viewport().get_visible_rect().size
	_menue.position = ((vp - _menue.size) / 2.0).max(Vector2(8, 8))

func menue_zu() -> bool:
	if _menue != null and is_instance_valid(_menue):
		_menue.queue_free()
		_menue = null
		return true
	return false

func _knopf(text: String, groesse: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = groesse
	b.add_theme_font_size_override("font_size", 19)
	map._als_knopf(b)
	return b

# ---- Band: was Max gerade tut ----
func band_text() -> String:
	var t: String = map._plan_tool
	if t == "bewegen":
		return tr("✋ Du verschiebst gerade") + "\n" + tr("Halte ein Gebäude kurz fest und zieh es.")
	if t == "weg":
		return tr("🗑️ Du reißt gerade ab") + "\n" + tr("Tippe an, was weg soll.")
	if t == "aendern_gleis":
		return tr("🛤️ Du änderst gerade das Gleis") + "\n" + tr("Tippe auf ein Gleisstück.")
	if t == "aendern_strasse":
		return tr("🛣️ Du änderst gerade die Straße") + "\n" + tr("Tippe auf ein Straßenstück.")
	if t == "hand":
		return tr("➕ Du baust gerade an") + "\n" + tr("Im Fenster wählst du, wie es weitergeht.")
	for spec in map.PLAN_TOOLS:
		if spec[0] == t:
			return tr("🗺️ Stadt planen") + "\n" + tr(String(spec[1]))
	return tr("🗺️ Stadt planen")

# Solange Max aendert, bleibt die Karte frei: Tagesplan, K.I., Uhr und die oberen Knoepfe sind weg
func schritt() -> void:
	var an: bool = map._plan_mode
	if an:
		for n in [map._tasks_panel, map._ki, map._clock, map._zoom_box, map._rund_box]:
			if n != null and is_instance_valid(n) and n.visible:
				n.visible = false
				_versteckt.append(n)
	elif not _versteckt.is_empty():
		for n in _versteckt:
			if is_instance_valid(n):
				n.visible = true
		_versteckt = []
	if _vorschau != null and (map._info_box == null or not is_instance_valid(map._info_box)):
		vorschau_weg()

func rahmen(an: bool) -> void:
	if not an:
		if _rahmen != null:
			_rahmen.visible = false
		return
	if _rahmen == null:
		_rahmen = Panel.new()
		_rahmen.z_index = 89
		_rahmen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var s := StyleBoxFlat.new()
		s.draw_center = false
		s.border_color = GELB
		s.set_border_width_all(6)
		_rahmen.add_theme_stylebox_override("panel", s)
		map._area.add_child(_rahmen)
	_rahmen.visible = true
	var vp: Vector2 = map.get_viewport().get_visible_rect().size
	_rahmen.position = Vector2.ZERO
	_rahmen.size = Vector2(vp.x, vp.y - map._hand_height())

# ---- Weiche einbauen: vier Bilder, Vorschau auf der Karte, dann bauen ----
func weiche_wahl(k: Vector2i, durch: Array, pos: Vector2) -> void:
	map._info_zeigen("🔁 Wohin soll die Weiche abzweigen?", "", [], pos, -1, true)
	var v: VBoxContainer = map._info_box.get_child(0).get_child(0)
	var gitter := GridContainer.new()
	gitter.columns = 2
	gitter.add_theme_constant_override("h_separation", 8)
	gitter.add_theme_constant_override("v_separation", 8)
	var wahl := {"d": Vector2i.ZERO, "seite": 0}
	var karten: Array = []
	var bauen := _knopf("Diese Weiche bauen", Vector2(0, 58))
	bauen.disabled = true
	for d in durch:
		var kopf := Label.new()
		kopf.text = tr("Zug fährt nach %s") % map._fahrtrichtung(d)
		kopf.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		kopf.add_theme_font_size_override("font_size", 16)
		gitter.add_child(kopf)
	for seite in [-1, 1]:
		for d in durch:
			var b := _knopf("", Vector2(250, 128))
			var bild := Control.new()
			bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bild.set_anchors_preset(Control.PRESET_FULL_RECT)
			var richtung: Vector2i = d
			var s: int = seite
			bild.draw.connect(func(): _zeichne_bild(bild, richtung, s))
			b.add_child(bild)
			var name_l := Label.new()
			name_l.text = "Abzweig rechts" if s > 0 else "Abzweig links"
			name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
			name_l.offset_top = -28
			name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(name_l)
			b.pressed.connect(func():
				wahl["d"] = richtung
				wahl["seite"] = s
				var felder: int = _felder(k, richtung, s).size()
				bauen.disabled = felder == 0
				bauen.text = "Hier ist etwas im Weg" if felder == 0 else ("Diese Weiche bauen" if felder == 3 else "Bauen, soweit Platz ist")
				for x in karten:
					x.modulate = Color(0.75, 0.75, 0.75) if x != b else Color(0.8, 1.35, 0.8)
				_zeige_vorschau(k, richtung, s, felder))
			karten.append(b)
			gitter.add_child(b)
	bauen.pressed.connect(func():
		var d: Vector2i = wahl["d"]
		var s: int = wahl["seite"]
		vorschau_weg()
		map._stueck_bauen(k, "gleis", d, ["🔁 Weiche", [[0, s * 0.5, s, s]]]))
	var zurueck := _knopf("‹ Zurück", Vector2(0, 46))
	zurueck.pressed.connect(func():
		vorschau_weg()
		map._objekt_info(k, pos))
	var pos_v: int = v.get_child_count() - 1   # vor "Schließen"
	for n in [gitter, bauen, zurueck]:
		v.add_child(n)
		v.move_child(n, pos_v)
		pos_v += 1
	map._info_anpassen(pos)

# Schritte der drei Felder des Abzweigs, genau wie sie dann gebaut werden: erst ein Roesselsprung, dann zweimal
# schraeg (45 Grad; seite 1 = rechts vom Zug aus gesehen)
func _schritte_von(d: Vector2i, seite: int) -> Array:
	var schraeg: Vector2i = map._dreh(d, seite)
	return [d + schraeg, schraeg, schraeg]

# So viele Felder davon haben Platz (gleiche Regeln wie BuildingMap._stueck_bauen)
func _felder(k: Vector2i, d: Vector2i, seite: int) -> Array:
	var felder: Array = []
	var t: Vector2i = k
	var quert := Vector2i.ZERO
	for r in _schritte_von(d, seite):
		var neu: Vector2i = t + r
		var auf_strasse: bool = map._welt.strassen.has(neu)
		if (quert != Vector2i.ZERO and r != quert) or (auf_strasse and not map._uebergang_passt(neu, r)) or not map._stueck_passt(neu, "gleis") or map._welt.schienen.has(neu):
			break
		felder.append(neu)
		quert = r if auf_strasse else Vector2i.ZERO
		t = neu
	return felder

# Weiche Linie durch die Feldmitten, in Kacheln, vom Weichenfeld aus
func _abzweig(d: Vector2i, seite: int) -> PackedVector2Array:
	var punkte: Array = [Vector2.ZERO]
	for r in _schritte_von(d, seite):
		punkte.append(punkte[-1] + Vector2(r))
	var c := Curve2D.new()
	for i in punkte.size():
		var t: Vector2 = Vector2(d).normalized() * 0.6 if i == 0 else (punkte[mini(i + 1, punkte.size() - 1)] - punkte[i - 1]).normalized() * 0.4
		c.add_point(punkte[i], -t, t)
	return c.tessellate(4, 3.0)

func _zeichne_bild(c: Control, d: Vector2i, seite: int) -> void:
	var welt = map._welt
	var null_p: Vector2 = welt.iso(Vector2.ZERO)
	var pts: Array = Array(_abzweig(d, seite)).map(func(p): return welt.iso(p) - null_p)
	var laengs: Vector2 = welt.iso(Vector2(d)) - null_p
	# so verkleinern, dass gerades Gleis und Abzweig zusammen hineinpassen
	var alle: Array = pts + [-laengs * 1.2, laengs * 2.6]
	var r := Rect2(alle[0], Vector2.ZERO)
	for p in alle:
		r = r.expand(p)
	var f: float = minf((c.size.x - 40.0) / maxf(1.0, r.size.x), (c.size.y - 46.0) / maxf(1.0, r.size.y))
	var o: Vector2 = Vector2(c.size.x / 2.0, (c.size.y - 26.0) / 2.0) - r.get_center() * f
	c.draw_line(o - laengs * 1.2 * f, o + laengs * 2.6 * f, Color(0.68, 0.63, 0.55), 7.0, true)
	var bild_pts := PackedVector2Array(pts.map(func(p): return o + p * f))
	c.draw_polyline(bild_pts, GRUEN, 7.0, true)
	var spitze: Vector2 = bild_pts[bild_pts.size() - 1]
	var e: Vector2 = (spitze - bild_pts[bild_pts.size() - 2]).normalized()
	var n := Vector2(-e.y, e.x)
	c.draw_colored_polygon(PackedVector2Array([spitze + e * 13.0, spitze + n * 9.0, spitze - n * 9.0]), GRUEN)
	c.draw_circle(o, 7.0, Color(1.0, 0.35, 0.27))

# Bildchen zu einem Stueck beim Anbauen: grau das Ende, das schon da ist, gruen mit Pfeil das neue (2.1.2027).
# Rechnet die Schritte genau wie BuildingMap._stueck_bauen
func stueck_bild(c: Control, f: Vector2i, straenge: Array) -> void:
	var welt = map._welt
	var null_p: Vector2 = welt.iso(Vector2.ZERO)
	var linien: Array = []
	var erster: Array = []
	var quer: Vector2 = Vector2(map._dreh(f, 2)).normalized()
	for strang in straenge:
		if strang[0] is String:   # das zweite Gleis daneben
			linien.append(linien[0].map(func(p): return p + quer * 0.9))
			continue
		var ab: int = int(strang[0])
		var t := Vector2i.ZERO if ab == 0 or erster.size() < ab else erster[ab - 1] as Vector2i
		var punkte: Array = [Vector2(t)]
		for i in range(1, strang.size()):
			var w: float = float(strang[i])
			var d: Vector2i = map._dreh(f, int(w)) if is_equal_approx(w, roundf(w)) else map._dreh(f, floori(w)) + map._dreh(f, ceili(w))
			t += d
			punkte.append(Vector2(t))
			if linien.is_empty():
				erster.append(t)
		linien.append(punkte)
	var alt: Array = [Vector2(f) * -1.6, Vector2.ZERO]
	var bild: Array = []
	var r := Rect2(welt.iso(alt[0]) - null_p, Vector2.ZERO).expand(Vector2.ZERO)
	for l in linien:
		var pts: Array = []
		for i in l.size():   # Knicke rund machen (Catmull-Rom)
			if i == l.size() - 1:
				pts.append(welt.iso(l[i]) - null_p)
				break
			var p1: Vector2 = l[i]
			var p2: Vector2 = l[i + 1]
			var p0: Vector2 = l[i - 1] if i > 0 else p1 - Vector2(f).normalized() * p1.distance_to(p2)
			var p3: Vector2 = l[i + 2] if i + 2 < l.size() else p2 + (p2 - p1)
			for j in 6:
				pts.append(welt.iso(p1.cubic_interpolate(p2, p0, p3, j / 6.0)) - null_p)
		for p in pts:
			r = r.expand(p)
		bild.append(pts)
	var m: float = minf((c.size.x - 50.0) / maxf(1.0, r.size.x), (c.size.y - 44.0) / maxf(1.0, r.size.y))
	var o: Vector2 = Vector2(c.size.x / 2.0, (c.size.y - 22.0) / 2.0) - r.get_center() * m
	c.draw_line(o + (welt.iso(alt[0]) - null_p) * m, o, Color(0.68, 0.63, 0.55), 7.0, true)
	for pts in bild:
		var linie := PackedVector2Array(pts.map(func(p): return o + p * m))
		c.draw_polyline(linie, GRUEN, 6.0, true)
		var spitze: Vector2 = linie[linie.size() - 1]
		var e: Vector2 = (spitze - linie[linie.size() - 2]).normalized()
		var n := Vector2(-e.y, e.x)
		c.draw_colored_polygon(PackedVector2Array([spitze + e * 11.0, spitze + n * 8.0, spitze - n * 8.0]), GRUEN)

# Auf der Karte: gruen, wo gebaut wird, rot, wo etwas im Weg ist
func _zeige_vorschau(k: Vector2i, d: Vector2i, seite: int, felder: int) -> void:
	vorschau_weg()
	var welt = map._welt
	_vorschau = Line2D.new()
	_vorschau.width = 14.0
	_vorschau.z_index = 30   # ueber den Haeusern, unter den Fenstern
	var mitte: Vector2 = Vector2(k) + Vector2(0.5, 0.5)
	var pts: PackedVector2Array = _abzweig(d, seite)
	for p in pts:
		_vorschau.add_point(welt.iso(mitte + p))
	var g := Gradient.new()
	if felder >= 3:
		g.colors = PackedColorArray([GRUEN, GRUEN])
	else:
		var teil: float = clampf(felder / 3.0, 0.02, 0.98)
		g.offsets = PackedFloat32Array([0.0, teil, teil + 0.01, 1.0])
		g.colors = PackedColorArray([GRUEN, GRUEN, Color(1.0, 0.3, 0.25), Color(1.0, 0.3, 0.25)])
	_vorschau.gradient = g
	welt.add_child(_vorschau)

func vorschau_weg() -> void:
	if _vorschau != null and is_instance_valid(_vorschau):
		_vorschau.queue_free()
	_vorschau = null
