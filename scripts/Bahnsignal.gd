extends Node2D
# Ein Signal am Gleis, auch die eigenen von Max (Stellwerk.gd) (Wunsch des Nutzers 29.12.2026): bis 1989 ein altes Formsignal mit Fluegel (waagrecht = Halt,
# schraeg nach oben = Fahrt), ab 1990 ein Lichtsignal (Rot oder Gruen). Bahn.gd stellt es (_signale_stellen).
# Bilder nach docs/signale_bogen.md: assets/verkehr/signal_<alt|neu>_<halt|fahrt>.png; ohne Bild gezeichnet.

const HOCH := 116.0        # so hoch ist das Signal auf der Karte
const BILD_HOCH := 130.0   # das Bild ist hoeher, weil der Fluegel oben hinausragt (tools/signale_schneiden.py)
const BILD := "res://assets/verkehr/signal_%s_%s.png"
const ROH := 92.0          # Masse der gezeichneten Fassung
const WEISS := Color(0.95, 0.94, 0.9)
const ROT := Color(0.82, 0.13, 0.1)
const MAST := Color(0.33, 0.35, 0.38)

var modern := false
var fahrt := false
var _arm := 0.0            # 0 = waagrecht, 1 = oben
var _bilder: Array = [null, null, null]
var _blick := Vector2(1, 0)   # dorthin schaut das Signal (Kacheln): dem Zug entgegen (Wunsch des Nutzers 29.12.2026)
var _spiegeln := false        # die Bilder schauen nach rechts unten (+x), gespiegelt nach links unten (+y)
var _hinten := false          # es schaut von uns weg: Rueckseite

func setze(neu: bool, frei: bool, blick: Vector2 = Vector2(1, 0)) -> void:
	if blick != _blick:
		_blick = blick
		_hinten = blick.x + blick.y < -0.01
		_spiegeln = (blick.x - blick.y < 0.0) != _hinten
		queue_redraw()
	if neu != modern or not has_meta("da"):
		set_meta("da", true)
		modern = neu
		for i in 2:
			var pfad: String = BILD % ["neu" if modern else "alt", ["halt", "fahrt"][i]]
			_bilder[i] = load(pfad) if ResourceLoader.exists(pfad) else null
		var rueck: String = BILD % ["neu", "hinten"]   # das alte Signal zeigt den Fluegel nach beiden Seiten
		_bilder[2] = load(rueck) if modern and ResourceLoader.exists(rueck) else null
		queue_redraw()
	if frei != fahrt:
		fahrt = frei
		queue_redraw()

func _process(delta: float) -> void:
	var ziel: float = 1.0 if fahrt else 0.0
	if _arm != ziel:
		_arm = move_toward(_arm, ziel, delta * 1.6)
		queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, 8.0, Color(0, 0, 0, 0.22))
	draw_set_transform(Vector2.ZERO)
	var bild: Texture2D = _bilder[2] if _hinten and _bilder[2] != null else _bilder[1 if fahrt else 0]
	var seite := Vector2(-1.0 if _spiegeln else 1.0, 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, seite)
	if bild != null:
		var g: Vector2 = bild.get_size() * BILD_HOCH / bild.get_height()
		draw_texture_rect(bild, Rect2(-g.x / 2.0, -g.y + 7.0, g.x, g.y), false)
	else:
		draw_set_transform(Vector2.ZERO, 0.0, seite * HOCH / ROH)
		if modern:
			_licht()
		else:
			_form()

func _licht() -> void:
	draw_rect(Rect2(-4, -5, 8, 6), Color(0.6, 0.6, 0.58))
	draw_line(Vector2(0, -3), Vector2(0, -ROH + 26), MAST, 3.6, true)
	for i in 3:   # Mastschild weiss-rot-weiss
		draw_rect(Rect2(-3, -44 + i * 6, 6, 6), ROT if i == 1 else WEISS)
	var kasten := Rect2(-9, -ROH, 18, 32)
	draw_rect(kasten.grow(1.6), WEISS)
	draw_rect(kasten, Color(0.09, 0.1, 0.11))
	for i in 2:
		var an: bool = fahrt == (i == 1)
		var farbe: Color = [Color(1.0, 0.18, 0.12), Color(0.25, 1.0, 0.4)][i]
		var ort := Vector2(0, -ROH + 8.5 + i * 15.0)
		if an:
			draw_circle(ort, 9.5, Color(farbe, 0.28))
		draw_circle(ort, 5.2, farbe if an else farbe.darkened(0.78), true, -1.0, true)

func _form() -> void:
	draw_rect(Rect2(-6, -6, 12, 7), Color(0.55, 0.53, 0.5))
	for x in [-3.0, 3.0]:   # Gittermast
		draw_line(Vector2(x, -5), Vector2(x * 0.7, -ROH + 4), MAST, 1.8, true)
	for i in 9:
		var y: float = -8.0 - i * 9.0
		var s: float = 1.0 if i % 2 == 0 else -1.0
		draw_line(Vector2(-2.8 * s, y), Vector2(2.6 * s, y - 9.0), MAST, 1.2, true)
	var dreh := Vector2(0, -ROH + 9)
	var richtung := Vector2.from_angle(-_arm * PI / 4.0)
	var quer: Vector2 = richtung.orthogonal()
	var a: Vector2 = dreh - richtung * 7.0
	var b: Vector2 = dreh + richtung * 30.0
	draw_line(a, b, ROT, 9.5, true)
	draw_line(a + richtung * 2.0, b, WEISS, 5.0, true)
	draw_circle(b, 7.6, ROT, true, -1.0, true)
	draw_circle(b, 4.6, WEISS, true, -1.0, true)
	draw_line(dreh + quer * 2.0, dreh - quer * 2.0, MAST, 2.0, true)
	draw_circle(dreh, 2.6, MAST, true, -1.0, true)
	var laterne := Vector2(-6.5, -ROH + 24)   # die Laterne zeigt nachts dasselbe als Licht
	draw_rect(Rect2(laterne - Vector2(3.5, 4.5), Vector2(7, 9)), Color(0.14, 0.14, 0.15))
	draw_circle(laterne, 2.6, Color(0.3, 1.0, 0.4) if fahrt else Color(1.0, 0.25, 0.15), true, -1.0, true)
