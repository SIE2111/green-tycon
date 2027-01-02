extends Node2D
# Ein Ampelmast an einer Kreuzung. achse 0 = fuer die eine Fahrtrichtung, 1 = quer dazu.
# Daneben steht die kleine Ampel fuer Fussgaenger und Raeder (Wunsch des Nutzers 29.12.2026): nur Rot und Gruen;
# sie ist gruen, solange die Autos an dieser Zufahrt Rot haben.
# Reihenfolge und Blinken wie in Oesterreich: Verkehr._ampel_farbe.
# Bilder nach docs/ampel_bogen.md, ohne Bild gezeichnet.

const BILD := "res://assets/verkehr/%s.png"
const NAMEN := ["ampel_rot", "ampel_orange", "ampel_gruen", "ampel_rotorange", "ampel_aus", "fussampel_rot", "fussampel_gruen", "fussampel_aus"]
const HOCH := 60.0
const HOCH_FUSS := 32.0
const NEBEN := Vector2(16, 3)        # die kleine Ampel steht rechts neben der grossen
const ROT := Color(1.0, 0.2, 0.15)
const ORANGE := Color(1.0, 0.6, 0.1)
const GRUEN := Color(0.25, 1.0, 0.35)
static var _bilder: Array = []

var achse := 0
var farbe := 0       # 0 rot, 1 orange, 2 gruen, 3 rot und orange zusammen
var dunkel := false        # Gruen blinkt und ist gerade aus
var gehen_dunkel := false
var fuss := false    # steht hier die kleine Ampel fuer Fussgaenger und Raeder? (Verkehr._ampel_fuss)
var gehen := false   # Fussgaenger und Raeder haben Gruen
var hoehe := 0.0     # Verschiebung nach oben, wenn der Mast weiter vorne einsortiert ist

func _draw() -> void:
	if _bilder.is_empty():
		for n in NAMEN:
			_bilder.append(load(BILD % n) if ResourceLoader.exists(BILD % n) else null)
		_zusammen()
	var f := Vector2(0, hoehe)
	if not _mit_bild(_bilder[4 if dunkel else farbe], f, HOCH):
		draw_line(f, f + Vector2(0, -22), Color(0.2, 0.2, 0.22), 2.5)
		draw_rect(Rect2(f + Vector2(-4.5, -44), Vector2(9, 23)), Color(0.12, 0.12, 0.14))
		var an := [ROT, ORANGE, GRUEN]
		for i in 3:
			draw_circle(f + Vector2(0, -39 + i * 7), 2.8, an[i] if not dunkel and (i == farbe or farbe == 3 and i < 2) else (an[i] as Color).darkened(0.75))
	if not fuss:
		return
	f += NEBEN
	if not _mit_bild(_bilder[7 if gehen_dunkel else (6 if gehen else 5)], f, HOCH_FUSS):
		draw_line(f, f + Vector2(0, -18), Color(0.2, 0.2, 0.22), 2.0)
		draw_rect(Rect2(f + Vector2(-6.5, -32), Vector2(13, 14)), Color(0.12, 0.12, 0.14))
		for x in [-3.2, 3.2]:   # links Fussgaenger, rechts Rad
			draw_circle(f + Vector2(x, -28.5), 2.2, ROT if not gehen else ROT.darkened(0.75))
			draw_circle(f + Vector2(x, -21.8), 2.2, GRUEN if gehen and not gehen_dunkel else GRUEN.darkened(0.75))

# Alle Ampelbilder nebeneinander in ein Bild, dann ist eine Ampel nur ein Auftrag an die Grafikkarte (29.12.2026)
static func _zusammen() -> void:
	if _bilder.has(null):
		return
	var b: Array = []
	var gr := Vector2i.ZERO
	for t in _bilder:
		var i: Image = t.get_image()
		if i == null or i.is_empty():
			return
		if i.is_compressed():
			i.decompress()
		i.clear_mipmaps()
		i.convert(Image.FORMAT_RGBA8)
		b.append(i)
		gr = Vector2i(gr.x + i.get_width() + 8, maxi(gr.y, i.get_height()))
	var ganz := Image.create(gr.x, gr.y, false, Image.FORMAT_RGBA8)
	var x := 0
	var orte: Array = []
	for i in b:
		ganz.blit_rect(i, Rect2i(Vector2i.ZERO, i.get_size()), Vector2i(x, 0))
		orte.append(Rect2(x, 0, i.get_width(), i.get_height()))
		x += i.get_width() + 8
	ganz.generate_mipmaps()
	var tex := ImageTexture.create_from_image(ganz)
	for i in orte.size():
		var a := AtlasTexture.new()
		a.atlas = tex
		a.region = orte[i]
		_bilder[i] = a

func _mit_bild(bild: Texture2D, fuss: Vector2, hoch: float) -> bool:
	if bild == null:
		return false
	var g: Vector2 = bild.get_size() * hoch / bild.get_height()
	draw_texture_rect(bild, Rect2(fuss + Vector2(-g.x / 2.0, -g.y + 3.0), g), false)
	return true
