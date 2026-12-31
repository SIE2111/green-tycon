extends Node2D
# Bauarbeiter (Wunsch des Nutzers 31.12.2026): Wo gerade gebaut wird, arbeiten Leute mit Helm und Warnweste, an
# Baustellen von Gebaeuden und an der Stelle, an der das Stadt-Projekt gerade ist. Nur Schmuck.
# Dieser Knoten ist einer von ihnen; wer wo arbeitet, bestimmt Bautrupp.gd.
# Bilder: assets/verkehr/bau_<art>_1.png und _2.png (Bogen BA1 in docs/bauarbeiter_bogen.md), ohne Bild gezeichnet.

const ARTEN := ["schaufel", "hammer", "tragen", "bohrer", "plan"]
const GR := 1.5            # so gross wie die anderen Figuren (VerkehrTeil.GROESSE)
const TEMPO := 0.55        # Kacheln je Sekunde
const TAKT := 0.1          # so oft neu gezeichnet
const BILD := "res://assets/verkehr/bau_%s_%d.png"
const BILD_MASS := 24.6 * GR / 200.0   # im Bild ist der Mensch 200 Punkte hoch
const HAUT := [Color(0.95, 0.78, 0.62), Color(0.55, 0.37, 0.25), Color(0.86, 0.66, 0.48), Color(0.95, 0.8, 0.68)]
const HOSE := [Color(0.22, 0.27, 0.42), Color(0.3, 0.31, 0.34), Color(0.36, 0.29, 0.2)]
const HELM := [Color(0.98, 0.8, 0.12), Color(0.95, 0.95, 0.93), Color(0.9, 0.3, 0.15), Color(0.2, 0.45, 0.8)]

var welt = null
var art := "schaufel"
var plaetze: Array = []    # zwischen diesen Stellen (Kacheln) geht er hin und her
var nr := 0
var _ort := Vector2.ZERO
var _ziel := 0
var _rest := 0.0           # so lange arbeitet er hier noch
var _uhr := 0.0
var _takt := 0.0
var _links := false
var _vor := 0.0
static var _bilder: Dictionary = {}

func _ready() -> void:
	_ort = plaetze[nr % plaetze.size()]
	_ziel = nr % plaetze.size()
	_rest = randf_range(2.0, 8.0)
	_uhr = randf() * 5.0
	_links = nr % 2 == 1
	_setze()

func _process(d: float) -> void:
	_uhr += d
	_takt += d
	if _rest > 0.0:
		_rest -= d
		if _rest <= 0.0 and plaetze.size() > 1:
			_ziel = (_ziel + 1 + randi() % (plaetze.size() - 1)) % plaetze.size()
	else:
		var z: Vector2 = plaetze[_ziel]
		var weg: Vector2 = z - _ort
		if absf(weg.x - weg.y) > 0.02:
			_links = weg.x - weg.y < 0.0
		_ort = _ort.move_toward(z, TEMPO * d)
		if _ort == z:
			_rest = randf_range(1.0, 2.0) if art == "tragen" else randf_range(6.0, 13.0)
	if _takt >= TAKT:
		_takt = 0.0
		var p: Vector2 = get_global_transform_with_canvas().origin
		if get_viewport_rect().grow(60.0).has_point(p):
			_setze()

func _setze() -> void:
	var p: Vector2 = welt.iso(_ort)
	var y: float = p.y if welt.verkehr == null else welt.verkehr._vor_haeusern(_ort, p.x, p.y)
	_vor = y - p.y
	position = Vector2(p.x, y)
	queue_redraw()

static func _bild(a: String, i: int) -> Texture2D:
	var pfad: String = BILD % [a, i]
	if not _bilder.has(pfad):
		_bilder[pfad] = load(pfad) if ResourceLoader.exists(pfad) else null
	return _bilder[pfad]

func _draw() -> void:
	var geht: bool = _rest <= 0.0
	var takt: float = 3.2 if geht else (9.0 if art == "bohrer" else (0.6 if art == "plan" else 1.7))   # Bewegungen je Sekunde
	var phase: float = fmod(_uhr * takt, 1.0)
	draw_set_transform(Vector2(0, -_vor), 0.0, Vector2(GR, GR * 0.5))
	draw_circle(Vector2.ZERO, 6.0, Color(0, 0, 0, 0.28))
	var spiegel := -1.0 if _links else 1.0
	var t: Texture2D = _bild(art, 1 if phase < 0.5 else 2)
	if t != null:
		var hub: float = absf(sin(_uhr * 9.0)) * 1.5 if geht else 0.0
		draw_set_transform(Vector2(0, -_vor - hub), 0.0, Vector2(BILD_MASS * spiegel, BILD_MASS))
		draw_texture(t, Vector2(-t.get_width() / 2.0, -t.get_height()))
		return
	draw_set_transform(Vector2(0, -_vor), 0.0, Vector2(GR * spiegel, GR))
	var s: float = sin(_uhr * 9.0) * 2.4 if geht else 0.0
	var haut: Color = HAUT[nr % HAUT.size()]
	var hose: Color = HOSE[nr % HOSE.size()]
	var weste := Color(1.0, 0.45, 0.08) if nr % 3 != 1 else Color(0.85, 0.93, 0.15)
	var streif := Color(0.93, 0.95, 0.96)
	# Beine und Schuhe
	draw_line(Vector2(-1.4, -7.5), Vector2(-1.6 - s, -0.5), hose, 2.8)
	draw_line(Vector2(1.4, -7.5), Vector2(1.6 + s, -0.5), hose, 2.8)
	draw_rect(Rect2(-3.0 - s, -1.2, 3.4, 1.8), Color(0.25, 0.17, 0.1))
	draw_rect(Rect2(0.2 + s, -1.2, 3.4, 1.8), Color(0.25, 0.17, 0.1))
	# beugt sich bei der Arbeit nach vorn
	var hoch: float = 0.5 - 0.5 * cos(phase * TAU)   # 0 = unten, 1 = ausgeholt
	var beugt: float = 0.0 if geht or art in ["plan", "tragen"] else (0.22 if art == "bohrer" else lerpf(0.42, 0.05, hoch))
	draw_set_transform(Vector2(0, -_vor) + Vector2(0, -7.0) * GR, beugt * spiegel, Vector2(GR * spiegel, GR))
	draw_rect(Rect2(-4, -10, 8, 10.5), weste)
	draw_rect(Rect2(-4, -4.4, 8, 1.5), streif)
	draw_rect(Rect2(-2.9, -10, 1.3, 10.5), streif)
	draw_rect(Rect2(1.6, -10, 1.3, 10.5), streif)
	# Kopf mit Helm
	draw_circle(Vector2(0.3, -13.4), 3.5, haut)
	draw_circle(Vector2(1.9, -13.5), 0.5, Color(0.15, 0.1, 0.08))
	if nr % 4 == 1:   # lange Haare
		draw_rect(Rect2(-3.6, -14.0, 2.2, 5.0), Color(0.35, 0.2, 0.1))
	var helm: Color = HELM[nr % HELM.size()]
	draw_colored_polygon(PackedVector2Array([Vector2(-3.9, -14.6), Vector2(-3.4, -17.0), Vector2(-1.2, -18.6), Vector2(1.6, -18.6), Vector2(3.6, -17.0), Vector2(4.1, -14.6)]), helm)
	draw_line(Vector2(-4.0, -14.6), Vector2(5.8, -14.6), helm.darkened(0.15), 1.3)
	_geraet(geht, hoch, haut)

func _geraet(geht: bool, hoch: float, haut: Color) -> void:
	var holz := Color(0.62, 0.43, 0.22)
	var stahl := Color(0.6, 0.63, 0.67)
	var schulter := Vector2(1.5, -8.6)
	match art:
		"tragen":
			draw_line(Vector2(-13, -11.5), Vector2(13, -11.5), Color(0.8, 0.62, 0.36), 3.4)
			draw_line(Vector2(-13, -10.6), Vector2(13, -10.6), Color(0.6, 0.43, 0.22), 1.0)
			draw_line(schulter, Vector2(4.4, -11), haut, 2.2)
		"plan":
			draw_line(schulter, Vector2(6, -5.5), haut, 2.2)
			draw_rect(Rect2(3.6, -9.4, 7.4, 5.4), Color(0.72, 0.84, 0.95))
			for i in 3:
				draw_line(Vector2(4.6, -8.0 + i * 1.4), Vector2(10.0 - i, -8.0 + i * 1.4), Color(0.2, 0.4, 0.7), 0.6)
		"bohrer":
			if geht:
				draw_line(schulter, Vector2(3.5, -3), haut, 2.2)
				return
			var r: float = 0.7 if hoch > 0.5 else -0.3   # ruettelt
			draw_line(schulter, Vector2(7.5, -5.5 + r), haut, 2.2)
			draw_line(Vector2(5.5, -5.8 + r), Vector2(10.5, -4.8 + r), Color(0.2, 0.2, 0.22), 1.5)
			draw_line(Vector2(7.9, -5 + r), Vector2(6.9, 1.5 + r), Color(0.95, 0.72, 0.1), 3.4)
			draw_line(Vector2(6.9, 1.5 + r), Vector2(6.0, 6.6), stahl, 1.5)
			for i in 3:
				draw_circle(Vector2(5.0 + i * 2.6, 6.0 - absf(sin(_uhr * 7.0 + i)) * 2.0), 1.0, Color(0.7, 0.66, 0.6, 0.8))
		_:
			var w: float = -2.2 if geht else lerpf(0.75, -1.5 if art == "hammer" else -0.1, hoch)
			var v := Vector2(cos(w), sin(w))
			var hand: Vector2 = schulter + Vector2(3.6, 2.6) + v * 1.5
			var ende: Vector2 = hand + v * (8.5 if art == "hammer" else 9.5)
			draw_line(schulter, hand, haut, 2.2)
			draw_line(hand - v * 4.0, ende, holz, 1.6)
			var q := Vector2(-v.y, v.x)
			if art == "hammer":
				draw_line(ende - q * 2.6, ende + q * 2.6, stahl.darkened(0.2), 3.2)
			else:   # Schaufelblatt, voll mit Erde beim Heben
				draw_colored_polygon(PackedVector2Array([ende - q * 2.0, ende + q * 2.0, ende + q * 1.7 + v * 4.2, ende + v * 5.4, ende - q * 1.7 + v * 4.2]), stahl)
				if not geht and hoch > 0.35:
					draw_circle(ende + v * 2.2 - q * 1.0, 2.0, Color(0.42, 0.3, 0.19))
