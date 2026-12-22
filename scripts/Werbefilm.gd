extends Node
# Kurzer Werbefilm (ca. 32 s): Kamerafahrt ueber den Spielstand, von grau zu gruen, mit Texttafeln.
# Aufnehmen: godot --path . --resolution 1280x720 --fixed-fps 30 --write-movie film.avi res://scenes/Werbefilm.tscn
# Danach in MP4 umwandeln (ffmpeg). Liest den Spielstand nur, speichert nichts.

const FPS := 30.0
# [Sekunde, Ziel-Gebaeude, Zoom, Smog 0..1, Text]
const SZENEN := [
	[0.0, "fabrik", 3.2, 1.0, "Smogville, 1980.\nGrau, laut und verraucht."],
	[5.0, "kraftwerk", 3.0, 1.0, "Du bist Max,\nStudent mit großen Ideen."],
	[10.0, "uni", 3.4, 0.7, "Erfinde Filter, Windräder\nund Elektroautos."],
	[15.5, "dom", 2.6, 0.3, "Bau um, pflanze Bäume\nund leg dich mit dem Kohlebaron an."],
	[21.5, "dom", 1.3, 0.0, "Jedes Jahrzehnt ein Stück grüner."],
	[27.0, "", 1.3, 0.0, ""],
]
const ENDE := 32.0

var bm
var t := 0.0
var text: Label
var titel: Control
var _pan_ziel := Vector2.ZERO

func _ready() -> void:
	var m = load("res://scenes/MainMap.tscn").instantiate()
	add_child(m)
	for i in 8:
		await get_tree().process_frame
	for n in m.find_children("*", "", true, false):
		if n.get("_buttons") != null:
			bm = n
	bm._no_save = true
	# alle Menues weg, nur die Karte
	for n in m.find_children("*", "CanvasLayer", true, false):
		if n != bm:
			n.visible = false
	for n in m.get_children():
		if n is CanvasItem:
			n.visible = false
	for n in bm.get_children():
		if n is CanvasItem and n != bm._area:
			n.visible = false
	_menues_weg()
	var ebene := CanvasLayer.new()
	ebene.layer = 120
	add_child(ebene)
	text = Label.new()
	text.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	text.offset_top = -190
	text.offset_bottom = -40
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.add_theme_font_size_override("font_size", 46)
	text.add_theme_color_override("font_color", Color(1, 0.98, 0.9))
	text.add_theme_color_override("font_outline_color", Color(0.1, 0.08, 0.05))
	text.add_theme_constant_override("outline_size", 14)
	ebene.add_child(text)
	titel = _titelbild()
	ebene.add_child(titel)
	titel.modulate.a = 0.0

# Auch spaeter auftauchende Meldungen und Fenster ausblenden
func _menues_weg() -> void:
	var bleibt: Array = [bm._welt, bm.get("_haze")]
	for n in bm._area.get_children():
		if n is CanvasItem and not (n in bleibt) and not (n is ColorRect and n.get_index() == 0):
			n.visible = false
	for n in bm.get_children():
		if n is CanvasItem and n != bm._area:
			n.visible = false

func _titelbild() -> Control:
	var r := ColorRect.new()
	r.color = Color(0.1, 0.28, 0.16)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_child(v)
	for z in [["🌱", 110], ["GREEN TYCOON", 96], ["Mach aus Smogville eine grüne Stadt.", 38], ["Ein Öko-Spiel ab 12 · iPhone, iPad und Browser", 28]]:
		var l := Label.new()
		l.text = z[0]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", z[1])
		l.add_theme_color_override("font_color", Color(1, 0.96, 0.8))
		v.add_child(l)
	return r

func _szene(sek: float) -> int:
	var i := 0
	for k in SZENEN.size():
		if sek >= float(SZENEN[k][0]):
			i = k
	return i

func _mitte(id: String) -> Vector2:
	var o: Dictionary = bm._find(id)
	if o.is_empty():
		return bm._welt.iso(Vector2(36, 36))
	return bm._welt.iso(Vector2(o["kachel"]) + Vector2(float(o["groesse"]), float(bm._tiefe(o))) / 2.0)

func _process(_d: float) -> void:
	if bm == null:
		return
	t += 1.0 / FPS
	_menues_weg()
	var i := _szene(t)
	var s: Array = SZENEN[i]
	var n: Array = SZENEN[mini(i + 1, SZENEN.size() - 1)]
	var dauer: float = maxf(0.1, float(n[0]) - float(s[0]))
	var f: float = clampf((t - float(s[0])) / dauer, 0.0, 1.0)
	# Zoom und Smog gleiten zur naechsten Szene, die Kamera schwebt zum Ziel
	var z: float = lerpf(float(s[2]), float(n[2]), smoothstep(0.55, 1.0, f))
	if absf(z - bm._zoom) > 0.001:
		bm._pan *= z / bm._zoom
		bm._zoom = z
	var smog: float = lerpf(float(s[3]), float(n[3]), smoothstep(0.4, 1.0, f))
	bm._welt.setze_luft(smog)
	if bm.get("_haze") != null:
		bm._haze.color.a = 0.28 * smog
	bm._welt.setze_gruen(1.0 - smog)
	bm._layout()
	var ziel: String = String(s[1]) if f < 0.6 or String(n[1]) == "" else String(n[1])
	if ziel != "":
		var vp: Vector2 = get_viewport().get_visible_rect().size
		var bild: Vector2 = _mitte(ziel) * bm._scale + bm._offset
		bm._pan -= (bild - vp / 2.0) * 0.06   # weich nachziehen
		bm._pan += Vector2(-0.6, 0.25)          # leichtes Gleiten
		bm._layout()
	# Text ein- und ausblenden
	text.text = String(s[4])
	text.modulate.a = clampf(minf((t - float(s[0])) * 2.5, (float(n[0]) - t) * 2.5), 0.0, 1.0) if i < SZENEN.size() - 1 else 0.0
	titel.modulate.a = clampf((t - float(SZENEN[-1][0])) * 1.5, 0.0, 1.0)
	if t >= ENDE:
		get_tree().quit()
