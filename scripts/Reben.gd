extends Node2D
# Weingarten und Hopfenfeld (Wunsch des Nutzers 31.12.2026): Reihen, die austreiben, wachsen, Frucht tragen und geerntet
# werden; dazwischen arbeiten zwei Leute. Nur Schmuck. Haengt am Bild des Feldes (TileWorld.zeige) wie FeldFahrzeug.gd.
# Bilder: assets/felder/rebe_1..4 und hopfen_1..4 (junge Blaetter, gruen, mit Frucht, Herbst), assets/felder/winzer_1, _2,
# hopfenbauer_1, _2 (Bogen L1 in docs/reben_bogen.md). Ohne Bild gezeichnet.

const Strich = preload("res://scripts/Strich.gd")
const FeldFahrzeug = preload("res://scripts/FeldFahrzeug.gd")
const ARTEN := {
	"weingarten": {"reihe": 0.6, "abstand": 0.3, "hoch": 30.0, "pfahl": 0.9, "pflanze": "rebe", "mensch": "winzer", "boden": Color(0.43, 0.58, 0.27)},
	"hopfenfeld": {"reihe": 0.75, "abstand": 0.42, "hoch": 104.0, "pfahl": 1.26, "pflanze": "hopfen", "mensch": "hopfenbauer", "boden": Color(0.47, 0.55, 0.29)},
}
# Kreislauf wie auf den anderen Feldern (FeldFahrzeug.KREIS, 7 Minuten)
const GRUEN := 70.0       # bis dahin wachsen die Triebe
const FRUCHT := 130.0     # ab da sieht man Trauben oder Dolden
const ERNTE := 315.0      # Reihe fuer Reihe wird gepflueckt
const HERBST := 365.0     # dann faerben sich die Blaetter
const KAHL := 405.0
const MENSCH := 37.0      # so hoch wie die anderen Leute

var feld := "weingarten"
var groesse := 3
var _art: Dictionary
var _reihen: Array = []   # Knoten je Reihe, hinten zuerst; dazwischen die Gassen
var _gassen: Array = []
var _leute: Array = []
var _spaet := -1.0
var _takt := 99.0
var _wartet := true
var m := 0.0              # Stelle im Kreislauf
static var _bilder: Dictionary = {}

func _ready() -> void:
	_art = ARTEN[feld]
	var y := 0.35
	while y < groesse - 0.1:
		var r := Reihe.new()
		r.feld = self
		r.y = y
		add_child(r)
		_reihen.append(r)
		var g := Node2D.new()
		add_child(g)
		_gassen.append(g)
		y += _art["reihe"]
	for i in 2:
		var l := Mensch.new()
		l.feld = self
		l.nr = i
		l.gasse = i * (_gassen.size() / 2)
		_gassen[l.gasse].add_child(l)
		_leute.append(l)

# Kacheln ab der oberen Ecke -> Welt-Pixel ab der unteren Spitze (dort sitzt das Feldbild)
func punkt(k: Vector2) -> Vector2:
	var r: Vector2 = k - Vector2(groesse, groesse)
	return Vector2((r.x - r.y) * 64.0, (r.x + r.y) * 32.0)

static func bild(n: String) -> Texture2D:
	if not _bilder.has(n):
		var p: String = "res://assets/felder/%s.png" % n
		_bilder[n] = load(p) if ResourceLoader.exists(p) else null
	return _bilder[n]

func geerntet(reihe: int) -> bool:
	return m > ERNTE + (HERBST - ERNTE) * float(reihe) / _reihen.size()

func _process(d: float) -> void:
	if _wartet and get_parent().has_meta("bilder"):
		_wartet = false
		for spr in get_parent().get_meta("bilder", []):
			(spr as CanvasItem).self_modulate.a = 0.0
	if _spaet < 0.0:
		_spaet = float(posmod(hash(Vector2i(get_parent().position)), int(FeldFahrzeug.KREIS)))
	m = fposmod(FeldFahrzeug.uhr + _spaet, FeldFahrzeug.KREIS)
	if not get_viewport_rect().grow(300.0).has_point(get_global_transform_with_canvas().origin):
		return
	_takt += d
	if _takt > 2.5:   # wachsen sieht man nicht schneller
		_takt = 0.0
		for r in _reihen:
			r.queue_redraw()
	for l in _leute:
		l.weiter(d)

func _draw() -> void:
	var st = Strich.new()
	var rand := PackedVector2Array()
	var ecken := [Vector2(0.08, 0.08), Vector2(groesse - 0.08, 0.08), Vector2(groesse - 0.08, groesse - 0.08), Vector2(0.08, groesse - 0.08)]
	for e in 4:
		for s in 8:
			var k: Vector2 = (ecken[e] as Vector2).lerp(ecken[(e + 1) % 4], s / 8.0)
			rand.append(punkt(k) + Vector2(sin(e * 9.0 + s * 4.7) * 4.0, cos(e * 5.0 + s * 3.1) * 3.0))
	st.flaeche(rand, _art["boden"])
	for r in _reihen:   # offene Erde nur direkt unter den Reihen, dazwischen Gras und Klee
		st.linie(punkt(Vector2(0.15, r.y)), punkt(Vector2(groesse - 0.15, r.y)), Color(0.46, 0.34, 0.22), 9.0)
	var z := RandomNumberGenerator.new()
	z.seed = 7
	for i in groesse * groesse * 14:
		var p: Vector2 = punkt(Vector2(z.randf_range(0.15, groesse - 0.15), z.randf_range(0.15, groesse - 0.15)))
		st.linie(p, p + Vector2(z.randf_range(-1.5, 1.5), -4.0), (_art["boden"] as Color).lightened(0.18) if i % 5 else Color(0.95, 0.93, 0.85), 1.2)
	st.zeichne(self)

class Reihe extends Node2D:
	var feld
	var y := 0.0
	func _draw() -> void:
		var st = Strich.new()
		var a: Dictionary = feld._art
		var nr: int = feld._reihen.find(self)
		var hopfen: bool = a["pflanze"] == "hopfen"
		var hoch := Vector2(0, -float(a["hoch"]))
		var ende: float = feld.groesse - 0.2
		var holz := Color(0.5, 0.36, 0.22)
		var draht := Color(0.35, 0.35, 0.35, 0.8)
		var x := 0.2
		while x <= ende + 0.01:
			var p: Vector2 = feld.punkt(Vector2(x, y))
			st.linie(p, p + hoch, holz, 4.0 if hopfen else 2.6)
			st.linie(p + Vector2(-1, 0), p + hoch + Vector2(-1, 0), holz.lightened(0.25), 1.0)
			x += (ende - 0.2) / roundf((ende - 0.2) / float(a["pfahl"]))
		for h in ([1.0] if hopfen else [0.45, 0.72, 0.97]):
			st.linie(feld.punkt(Vector2(0.2, y)) + hoch * h, feld.punkt(Vector2(ende, y)) + hoch * h, draht, 1.0)
		var m: float = feld.m
		var weg: bool = feld.geerntet(nr)
		var kahl: bool = m > KAHL
		var stufe: int = 0 if kahl else (4 if m > HERBST else (1 if m < GRUEN * 0.5 else (3 if m > FRUCHT and not weg else 2)))
		var gemalt: Texture2D = feld.bild("%s_%d" % [a["pflanze"], stufe]) if stufe > 0 else null
		var i := 0
		x = 0.32
		var teile: Array = []
		while x < ende:
			var p: Vector2 = feld.punkt(Vector2(x, y))
			var wuchs: float = clampf(m / GRUEN + 0.06 * sin(i * 2.7 + nr), 0.1, 1.0)
			if hopfen:
				st.linie(p, p + hoch, Color(0.8, 0.78, 0.68, 0.8), 0.9)   # Schnur zum Hochklettern
				if weg or kahl:   # der ganze Trieb wird abgeschnitten, aus der Wurzel kommt er im Fruehling neu
					i += 1
					x += a["abstand"]
					continue
			if gemalt != null:
				teile.append([p, wuchs])
			elif hopfen:
				_hopfen(st, p, hoch, wuchs, m, i + nr * 7)
			else:
				_rebe(st, p, hoch, wuchs, kahl, m, weg, i + nr * 7)
			i += 1
			x += a["abstand"]
		st.zeichne(self)
		for t in teile:
			var b: float = 26.0 if hopfen else 34.0
			var g := Vector2(b, b * gemalt.get_height() / gemalt.get_width())
			if hopfen:   # klettert: nur so hoch, wie er schon gewachsen ist
				g = Vector2(b, -hoch.y * float(t[1]))
				var quelle := Rect2(0, gemalt.get_height() * (1.0 - float(t[1])), gemalt.get_width(), gemalt.get_height() * float(t[1]))
				draw_texture_rect_region(gemalt, Rect2(t[0] - Vector2(g.x / 2.0, g.y), g), quelle)
			else:
				draw_texture_rect(gemalt, Rect2(t[0] - Vector2(g.x / 2.0, g.y * 0.97), g), false)

	func _blatt(st, p: Vector2, r: float, farbe: Color) -> void:
		var e := PackedVector2Array()
		for i in 7:
			e.append(p + Vector2.from_angle(i * TAU / 7.0 + p.x) * r * (1.0 if i % 2 else 0.8) * Vector2(1.0, 0.85))
		st.flaeche(e, farbe)

	func _rebe(st, p: Vector2, hoch: Vector2, wuchs: float, kahl: bool, m: float, weg: bool, s: int) -> void:
		var stamm := Color(0.33, 0.22, 0.14)
		st.linie(p, p + Vector2(sin(s) * 2.0, -9), stamm, 2.6)
		st.linie(p + Vector2(sin(s) * 2.0, -9), p + hoch * 0.45 + Vector2(cos(s) * 3.0, 0), stamm, 2.0)
		if kahl:
			for k in 3:
				st.linie(p + hoch * 0.45, p + hoch * 0.9 + Vector2(k * 6 - 6, 0), stamm.lightened(0.15), 1.0)
			return
		var gruen := Color(0.36, 0.60, 0.2) if m > GRUEN else Color(0.55, 0.75, 0.3)
		if m > HERBST:   # buntes Laub
			gruen = [Color(0.85, 0.6, 0.15), Color(0.78, 0.32, 0.14), Color(0.68, 0.62, 0.2)][posmod(s, 3)]
		for k in 7:
			var o := Vector2(sin(s * 3.1 + k * 2.4) * 8.5, lerpf(-11.0, hoch.y, (k + 0.5) / 7.0 * wuchs))
			_blatt(st, p + o, lerpf(2.2, 5.6, wuchs), gruen.darkened(0.22 if k % 3 == 0 else 0.0).lightened(0.12 if k % 3 == 2 else 0.0))
		if m > FRUCHT and not weg:   # Trauben: erst gruen, dann blau
			var blau: Color = Color(0.6, 0.72, 0.3).lerp(Color(0.32, 0.16, 0.42), clampf((m - FRUCHT) / 70.0, 0.0, 1.0))
			for k in 2:
				var o: Vector2 = p + Vector2(sin(s * 1.7 + k * 3.0) * 7.0, -13.0 - k * 5.0)
				for b in [Vector2(-1.6, 0), Vector2(1.6, 0), Vector2(0, 0.6), Vector2(-0.8, 2.6), Vector2(0.9, 2.6), Vector2(0, 5.0)]:
					_blatt(st, o + b, 1.8, blau.lightened(0.18 if b.x < 0.0 else 0.0))

	func _hopfen(st, p: Vector2, hoch: Vector2, wuchs: float, m: float, s: int) -> void:
		var gruen := Color(0.33, 0.56, 0.2) if m > GRUEN * 0.6 else Color(0.5, 0.72, 0.28)
		var n: int = 15
		for k in n:
			var t: float = (k + 0.5) / n
			if t > wuchs:
				break
			var breit: float = 3.0 + 3.6 * sin(t * PI * 0.9)
			_blatt(st, p + hoch * t + Vector2(sin(s * 2.1 + k * 1.9) * breit, 0), lerpf(3.0, 4.6, wuchs), gruen.darkened(0.2 if k % 3 == 0 else 0.0).lightened(0.12 if k % 3 == 2 else 0.0))
			if m > FRUCHT and t > 0.3:   # Dolden
				_blatt(st, p + hoch * t + Vector2(-sin(s * 2.1 + k * 1.9) * (breit + 1.5), 2.5), 2.1, Color(0.80, 0.88, 0.45))

class Mensch extends Node2D:
	var feld
	var nr := 0
	var gasse := 0
	var x := 1.0
	var _dir := 1.0
	var _rest := 3.0
	var _uhr := 0.0
	var _takt := 0.0

	func _ready() -> void:
		x = 0.6 + nr * 1.1
		_rest = 2.0 + nr * 2.0

	func weiter(d: float) -> void:
		_uhr += d
		_takt += d
		if _rest > 0.0:
			_rest -= d
		else:
			var vor: float = x
			x += _dir * 0.45 * d
			if floorf(vor / 0.42) != floorf(x / 0.42) and randf() < 0.8:   # bei der naechsten Pflanze
				_rest = randf_range(2.5, 5.0)
			if x < 0.3 or x > feld.groesse - 0.3:   # am Ende in die naechste Gasse
				x = clampf(x, 0.3, feld.groesse - 0.3)
				_dir = -_dir
				gasse = (gasse + 1) % feld._gassen.size()
				reparent(feld._gassen[gasse], false)
		if _takt >= 0.1:
			_takt = 0.0
			position = feld.punkt(Vector2(x, minf(feld._reihen[gasse].y + feld._art["reihe"] * 0.45, feld.groesse - 0.05)))
			queue_redraw()

	func _draw() -> void:
		var geht: bool = _rest <= 0.0
		var links: bool = (_dir < 0.0) if geht else false   # bei der Arbeit schaut er zur Reihe hinter sich
		var t: Texture2D = feld.bild("%s_%d" % [feld._art["mensch"], 1 if geht else 2])
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.5, 0.75))
		draw_circle(Vector2.ZERO, 6.0, Color(0, 0, 0, 0.26))
		if t != null:
			var b: float = MENSCH / t.get_height()
			draw_set_transform(Vector2(0, -absf(sin(_uhr * (8.0 if geht else 3.0))) * 1.4), 0.0, Vector2(-b if links else b, b))
			draw_texture(t, Vector2(-t.get_width() / 2.0, -t.get_height()))
			return
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1.5 if links else 1.5, 1.5))
		var haut := Color(0.93, 0.75, 0.58) if nr == 0 else Color(0.62, 0.43, 0.3)
		var hemd := Color(0.75, 0.25, 0.22) if nr == 0 else Color(0.27, 0.45, 0.68)
		var s: float = sin(_uhr * 8.0) * 2.4 if geht else 0.0
		draw_line(Vector2(-1.4, -7.5), Vector2(-1.6 - s, -0.4), Color(0.25, 0.3, 0.42), 2.8)
		draw_line(Vector2(1.4, -7.5), Vector2(1.6 + s, -0.4), Color(0.25, 0.3, 0.42), 2.8)
		var ernte: bool = feld.m > ERNTE - 10.0 and feld.m < HERBST
		if ernte:   # Korb auf dem Ruecken
			draw_rect(Rect2(-7.4, -17.5, 5.0, 9.0), Color(0.68, 0.5, 0.27))
			draw_rect(Rect2(-7.4, -18.6, 5.0, 2.0), Color(0.32, 0.16, 0.42) if feld.feld == "weingarten" else Color(0.72, 0.8, 0.4))
		draw_rect(Rect2(-3.8, -17.0, 7.6, 10.4), hemd)
		draw_rect(Rect2(-2.6, -13.0, 5.2, 7.4), Color(0.36, 0.48, 0.3))   # Schuerze
		var hoch: float = 0.0 if geht else sin(_uhr * 3.2) * 2.0
		draw_line(Vector2(2.0, -15.0), Vector2(7.5, -14.0 + hoch) if not geht else Vector2(3.4, -8.5), haut, 2.2)
		if not geht:   # Rebschere
			draw_line(Vector2(7.5, -14.0 + hoch), Vector2(10.6, -15.6 + hoch), Color(0.55, 0.58, 0.62), 1.4)
			draw_line(Vector2(7.5, -14.0 + hoch), Vector2(10.6, -13.6 + hoch), Color(0.7, 0.2, 0.15), 1.4)
		draw_circle(Vector2(0.3, -20.4), 3.5, haut)
		draw_colored_polygon(PackedVector2Array([Vector2(-6.4, -21.6), Vector2(6.8, -21.6), Vector2(3.4, -23.0), Vector2(2.8, -26.0), Vector2(-2.4, -26.0), Vector2(-3.0, -23.0)]), Color(0.9, 0.78, 0.45))
