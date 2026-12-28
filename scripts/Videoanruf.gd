extends Control
# Videoanruf (28.12.2026, Wunsch des Nutzers): Liegt das Glasfaserkabel (Stadt-Projekt "glasfaser"), bleibt Max zu Hause.
# In jedem Raum steht ein grosser Flachbildschirm auf Rollen, darauf sitzt Max daheim am Tisch. An der Wand (an_wand) ist es
# der eigene Bildschirm zu Hause (gezeichnet).

var max_tex: Texture2D
var zimmer: Texture2D
var fertig: Texture2D   # gemaltes Bild von Max vor der Kamera (assets/anruf_<rolle>.png, docs/glasfaser_bogen.md); fehlt es, wird gezeichnet
var an_wand: bool = false
# Gemalter Bildschirm (tools/glasfaser_schneiden.py), 1000 Punkte breit: hier ist das Bild im Rahmen, dort beginnen Rahmen, Stangen und Fuss
const TV := preload("res://assets/flachbildschirm.png")
const TV_BILD := Rect2(20, 94, 960, 547)
const TV_RAHMEN := 75.0
const TV_UNTEN := 662.0
const TV_STANGEN := 818.0
const TV_FUSS := 1020.0
var _zeit: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func _process(delta: float) -> void:
	_zeit += delta
	queue_redraw()

# Der Schirm liegt oben im Feld (16:9), darunter ist der Staender bis zum Boden
func schirm() -> Rect2:
	return Rect2(Vector2.ZERO, Vector2(size.x, size.x * 9.0 / 16.0))

func _kasten(r: Rect2, farbe: Color, rund: float) -> void:
	var st := StyleBoxFlat.new()
	st.bg_color = farbe
	st.set_corner_radius_all(int(rund))
	draw_style_box(st, r)

func _draw() -> void:
	var a: Rect2 = schirm()
	var rand: float = maxf(4.0, a.size.x * 0.022)
	if not an_wand:
		_anruf()
		return
	if an_wand:   # Holztafel hinter dem Schirm, dort hingen vorher Bilder
		var h := Rect2(-a.size.x * 0.03, -a.size.y * 0.42, a.size.x * 1.04, a.size.y * 1.88)
		_kasten(h, Color(0.4, 0.27, 0.16), 4.0)
		for n in 5:
			draw_rect(Rect2(h.position + Vector2(3.0, 3.0 + n * (h.size.y - 3.0) / 5.0), Vector2(h.size.x - 6.0, (h.size.y - 3.0) / 5.0 - 3.0)), Color(0.66, 0.48, 0.3) if n % 2 == 0 else Color(0.62, 0.44, 0.27))
	_kasten(a, Color(0.08, 0.09, 0.1), rand * 1.4)
	var i: Rect2 = a.grow(-rand)
	_hintergrund(i)
	draw_rect(i, Color(0.05, 0.16, 0.12, 0.82))
	var f: Font = get_theme_default_font()
	var gr: int = maxi(9, int(i.size.y * 0.2))
	draw_string(f, i.position + Vector2(0, i.size.y * 0.6), tr("Bereit"), HORIZONTAL_ALIGNMENT_CENTER, i.size.x, gr, Color(0.7, 0.95, 0.75))
	draw_circle(Vector2(i.end.x - gr * 0.6, i.position.y + gr * 0.6), gr * 0.2, Color(0.4, 0.95, 0.5))

# Sein Zimmer, ein Ausschnitt davon
func _hintergrund(i: Rect2) -> void:
	if zimmer == null:
		draw_rect(i, Color(0.85, 0.78, 0.66))
		return
	var g: Vector2 = zimmer.get_size()
	var h: float = minf(g.y * 0.72, g.x * 0.72 * i.size.y / i.size.x)
	var b: float = h * i.size.x / i.size.y
	draw_texture_rect_region(zimmer, i, Rect2(g.x * 0.36 - b * 0.4, g.y * 0.04, b, h))

func _anruf() -> void:
	var m: float = size.x / TV.get_width()
	var oben := -TV_RAHMEN * m   # die Kamera ragt ueber das Feld hinaus
	draw_set_transform(Vector2(size.x / 2.0, size.y - 6.0), 0.0, Vector2(1.0, 0.14))
	draw_circle(Vector2.ZERO, size.x * 0.36, Color(0.08, 0.04, 0.0, 0.28))
	draw_set_transform(Vector2.ZERO)
	# Fuss am Boden, Stangen je nach Hoehe des Raums, oben Schirm mit Ablage (ist es niedrig, ohne Ablage)
	var fuss: float = size.y - (TV.get_height() - TV_FUSS) * m
	var teil: float = TV_STANGEN if fuss >= oben + TV_STANGEN * m else TV_UNTEN
	_stueck(TV_STANGEN, TV_FUSS, oben + teil * m, maxf(fuss, oben + teil * m), m)
	_stueck(TV_FUSS, TV.get_height(), fuss, size.y, m)
	var i := Rect2(TV_BILD.position * m + Vector2(0, oben), TV_BILD.size * m)
	if fertig != null:
		draw_texture_rect(fertig, i, false)
	else:
		_hintergrund(i)
		_stuhl(i)
		_max(i)
		_tisch(i)
	draw_colored_polygon(PackedVector2Array([i.position, i.position + Vector2(i.size.x * 0.2, 0), i.position + Vector2(i.size.x * 0.06, i.size.y), i.position + Vector2(0, i.size.y)]), Color(1, 1, 1, 0.07))   # Spiegelung im Glas
	_stueck(0.0, teil, oben, oben + teil * m, m)
	draw_circle(Vector2(462.0 * m, oben + 29.0 * m), 5.0 * m, Color(0.35, 0.95, 0.45, 0.65 + 0.35 * sin(_zeit * 3.0)))   # Laempchen an der Kamera: die Verbindung steht

# Waagrechter Streifen des Bildes von..bis, gezeichnet zwischen y0 und y1
func _stueck(von: float, bis: float, y0: float, y1: float, m: float) -> void:
	if y1 > y0:
		draw_texture_rect_region(TV, Rect2(0, y0, TV.get_width() * m, y1 - y0), Rect2(0, von, TV.get_width(), bis - von))

func _stuhl(i: Rect2) -> void:
	var b: float = i.size.x * 0.4
	_kasten(Rect2(i.get_center().x - b / 2.0, i.position.y + i.size.y * 0.4, b, i.size.y * 0.6), Color(0.35, 0.24, 0.16), i.size.y * 0.12)
	_kasten(Rect2(i.get_center().x - b * 0.44, i.position.y + i.size.y * 0.44, b * 0.88, i.size.y * 0.56), Color(0.5, 0.35, 0.23), i.size.y * 0.1)

# Kopf und Oberkoerper; er atmet und nickt ein wenig
func _max(i: Rect2) -> void:
	if max_tex == null:
		return
	var g: Vector2 = max_tex.get_size()
	var teil: float = 0.5   # so viel vom Bild sieht man
	var h: float = i.size.y * 0.93
	var b: float = h * g.x / (g.y * teil)
	var hub: float = sin(_zeit * 1.7) * i.size.y * 0.004
	draw_texture_rect_region(max_tex, Rect2(i.get_center().x - b / 2.0, i.end.y - h + hub, b, h - hub), Rect2(0, 0, g.x, g.y * teil))

func _tisch(i: Rect2) -> void:
	var y: float = i.position.y + i.size.y * 0.84
	draw_rect(Rect2(i.position.x, y, i.size.x, i.end.y - y), Color(0.62, 0.42, 0.25))
	draw_rect(Rect2(i.position.x, y, i.size.x, i.size.y * 0.035), Color(0.76, 0.55, 0.34))
	draw_line(Vector2(i.position.x, y), Vector2(i.end.x, y), Color(0.28, 0.17, 0.1), 1.5)
	# Tasse
	var t := Vector2(i.position.x + i.size.x * 0.8, y - i.size.y * 0.07)
	var k: float = i.size.y * 0.1
	draw_arc(t + Vector2(k * 0.95, k * 0.5), k * 0.28, -PI / 2.0, PI / 2.0, 10, Color(0.2, 0.42, 0.3), 2.5)
	_kasten(Rect2(t, Vector2(k * 0.95, k * 1.05)), Color(0.3, 0.6, 0.42), 3.0)
