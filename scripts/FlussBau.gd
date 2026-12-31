extends Node2D
# Baustelle am Fluss, solange beim Projekt "Der Fluss lebt wieder" gearbeitet wird (Wunsch des Nutzers 27.12.2026):
# Ein Bagger holt Schrott oder Beton heraus oder schuettet Kies hinein, beim letzten Schritt kommen die Fische.
# Nur Schmuck. Nullpunkt ist die Mitte der Uferkachel, auf der der Bagger steht.
# Der Bagger besteht aus gemalten Teilen (Bogen S7, tools/bagger_teile.py), damit sich Arm und Schaufel bewegen.
# Die Punkte im Bild (Drehkranz, Gelenke) stehen unten: nach einem neuen Bild neu ablesen.

const FischBild = preload("res://scripts/FischBild.gd")
const RUNDE := 9.0            # Sekunden: baggern, schwenken, abladen, zurueck
const TINTE := Color(0.16, 0.12, 0.1)
const KETTE = preload("res://assets/spiele/bagger_kette.png")
const HAUS_HINTEN = preload("res://assets/spiele/bagger_haus_hinten.png")
const HAUS_VORN = preload("res://assets/spiele/bagger_haus_vorn.png")
const ARM = preload("res://assets/spiele/bagger_arm.png")
const STIEL = preload("res://assets/spiele/bagger_stiel.png")
const SCHAUFEL = preload("res://assets/spiele/bagger_schaufel.png")
const SCHROTT = preload("res://assets/spiele/schrott.png")
const BRUCH = preload("res://assets/spiele/betonbruch.png")
const TAUCHER = preload("res://assets/spiele/taucher.png")
const MASS := 0.39            # Groesse der Ketten, die anderen Teile passend dazu
const KRANZ := 17.0           # so hoch liegt der Drehkranz ueber dem Boden
const EINHEIT := 71.0         # Punkte je Kachel entlang des Arms
const FUSS := Vector2(28, 32) # hier sitzt der Arm am Haus: nach vorn, nach oben
const L_ARM := 86.0
const L_STIEL := 67.0

var schritt := 0
var seite := 1                # 1 = Ostufer, -1 = Westufer: dort steht der Bagger
var fertig := 0.0             # wie weit die Arbeit ist, 0 bis 1
var uhr := 0.0
var zufall := 0
var steine := false            # beim Planieren (Schritt 4, Gelaende.gd): Steine statt Erde
var laster: Texture2D = null
var fisch := "forelle"

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	uhr = randf() * RUNDE
	laster = load("res://assets/verkehr/laster_pritsche_v.png")

func _process(d: float) -> void:
	if not is_visible_in_tree():
		return
	var vorher := fmod(uhr, 3.0)
	uhr += d
	if fmod(uhr, 3.0) < vorher:
		fisch = FischBild.ARTEN.keys().pick_random()
	queue_redraw()

# u, v in Kacheln vom Bagger aus, z in Punkten nach oben
func _p(u: float, v: float, z: float = 0.0) -> Vector2:
	return Vector2((u - v) * 64.0, (u + v) * 32.0 - z)

func _flaeche(punkte: Array, farbe: Color) -> void:
	var pp := PackedVector2Array(punkte)
	draw_colored_polygon(pp, farbe)
	pp.append(pp[0])
	draw_polyline(pp, TINTE, 1.3, true)

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))   # aufgewuehlte Erde
	for e in [Vector3(0, 0, 58), Vector3(-34, 40, 46), Vector3(-92, 92, 56), Vector3(26, -44, 40)]:
		draw_circle(Vector2(e.x, e.y), e.z, Color(0.50, 0.39, 0.27, 0.55))
	draw_set_transform(Vector2.ZERO)
	_huetchen(Vector2(0.42 * seite, -0.5))
	if schritt == 3:
		_lkw(Vector2(0.05, 0.0))
		_faesser(Vector2(-0.12 * seite, 0.95))
		_fischsprung()
	else:
		if schritt == 0:
			_taucher(Vector2(-1.45 * seite, -1.75))
		_bagger()
	_huetchen(Vector2(0.42 * seite, 0.55))
	_huetchen(Vector2(0.4 * seite, 2.1))

# ---- Bagger ----
func _bagger() -> void:
	var t: float = fmod(uhr, RUNDE) / RUNDE
	var wasser: float = PI if seite > 0 else 0.0
	var hang: float = PI / 2.0
	var hinein: bool = schritt == 2            # Kies kommt vom Haufen in den Fluss, sonst umgekehrt
	var von: float = hang if hinein else wasser
	var nach: float = wasser if hinein else hang
	# Schwenk und Hoehe der Schaufel
	var dreh: float = smoothstep(0.34, 0.52, t) - smoothstep(0.66, 0.84, t)
	var w: float = lerpf(von, nach, dreh)
	var tief: float = smoothstep(0.0, 0.1, t) - smoothstep(0.2, 0.34, t)
	var ab: float = smoothstep(0.52, 0.57, t) - smoothstep(0.6, 0.66, t)
	var im_wasser: bool = (dreh < 0.5) != hinein and schritt != 4
	var z: float = lerpf(44.0, -7.0 if im_wasser else 12.0, tief)
	z = lerpf(z, 30.0, ab)
	var voll: bool = t > 0.15 and t < 0.57
	if not hinein or fertig < 0.97:
		_haufen(Vector2(0.0, 1.62))
	draw_texture_rect(KETTE, Rect2(Vector2(-127, -50) * MASS - Vector2(0, KRANZ), KETTE.get_size() * MASS), false)
	var r := Vector2.from_angle(w)
	var hinten: bool = r.x + r.y < 0.0         # der Arm zeigt vom Betrachter weg
	if hinten:
		_arm(r, z, voll, ab, im_wasser, tief)
	_haus(r, hinten)
	if not hinten:
		_arm(r, z, voll, ab, im_wasser, tief)

func _haus(r: Vector2, hinten: bool) -> void:
	var tex: Texture2D = HAUS_HINTEN if hinten else HAUS_VORN
	var mitte := Vector2(133, 124) if hinten else Vector2(131, 125)
	var f: float = -1.0 if r.x > r.y else 1.0  # nach rechts: gespiegelt
	draw_set_transform(Vector2(0, -KRANZ), 0.0, Vector2(f, 1.0) * MASS * 0.88)
	draw_texture(tex, -mitte)
	draw_set_transform(Vector2.ZERO)

# Bild so legen, dass die Gelenke p und q auf a und b liegen; f = -1: gespiegelt
func _zwischen(p: Vector2, q: Vector2, a: Vector2, b: Vector2, dick: float, f: float) -> Transform2D:
	var e: Vector2 = (q - p).normalized()
	var d: Vector2 = (b - a).normalized()
	var laengs: Vector2 = d * a.distance_to(b) / p.distance_to(q)
	var quer: Vector2 = Vector2(-d.y, d.x) * dick * f
	var t := Transform2D(laengs * e.x - quer * e.y, laengs * e.y + quer * e.x, Vector2.ZERO)
	t.origin = a - t * p
	return t

func _arm(r: Vector2, z: float, voll: bool, ab: float, im_wasser: bool, tief: float) -> void:
	# Ellbogen in der Ebene des Arms ausrechnen (nach vorn, nach oben), dann schraeg von oben zeigen
	var ziel := Vector2(1.65 * EINHEIT, z + 22.0)
	var weg: Vector2 = ziel - FUSS
	var d: float = clampf(weg.length(), 25.0, L_ARM + L_STIEL - 2.0)
	var winkel: float = weg.angle() + acos(clampf((L_ARM * L_ARM + d * d - L_STIEL * L_STIEL) / (2.0 * L_ARM * d), -1.0, 1.0))
	var ellbogen: Vector2 = FUSS + Vector2.from_angle(winkel) * L_ARM
	# beim Schwenken bleibt der Arm vorn am gemalten Haus sitzen
	var rueck := Vector2.ZERO
	if r.x + r.y >= 0.0:
		rueck = Vector2(26.0 if r.x > r.y else -26.0, -19.0) - _p(r.x * FUSS.x / EINHEIT, r.y * FUSS.x / EINHEIT, FUSS.y)
	var o := func(e: Vector2) -> Vector2: return _p(r.x * e.x / EINHEIT, r.y * e.x / EINHEIT, e.y) + rueck
	var fuss: Vector2 = o.call(FUSS)
	var knie: Vector2 = o.call(ellbogen)
	var hand: Vector2 = o.call(ziel)
	var f: float = 1.0 if r.x > r.y else -1.0
	# Schaufel: beim Tragen eingerollt, beim Abladen offen
	var t: float = fmod(uhr, RUNDE) / RUNDE
	var rolle: float = lerpf(-0.25, 0.75, smoothstep(0.08, 0.2, t)) - 1.45 * smoothstep(0.52, 0.57, t) + 0.45 * smoothstep(0.62, 0.9, t)
	var ts := Transform2D(Vector2(f, 0), Vector2(0, 1), hand) * Transform2D(rolle, Vector2.ZERO).scaled_local(Vector2.ONE * 0.16)
	if voll and ab < 0.5:
		var last: Vector2 = ts * Vector2(-70, 95)
		match schritt:
			0:
				_stueck(SCHROTT, Vector2(68, 113), Vector2(36, 37), last, 0.4)
			1:
				_stueck(BRUCH, Vector2(158, 138), Vector2(27, 18), last, 0.55)
			2:
				for i in 7:
					draw_circle(last + Vector2(i * 3 - 9, absf(i - 3.0) * 1.6 - 4), 3.6, Color(0.7, 0.67, 0.6).darkened(0.07 * (i % 3)))
			4:
				for i in 7:
					draw_circle(last + Vector2(i * 3 - 9, absf(i - 3.0) * 1.6 - 4), 3.8, (Color(0.62, 0.61, 0.58) if steine else Color(0.48, 0.34, 0.22)).darkened(0.08 * (i % 3)))
	draw_set_transform_matrix(ts)
	draw_texture(SCHAUFEL, Vector2(-140, -20))
	var t2: Transform2D = _zwischen(Vector2(54, 52), Vector2(245, 42), knie, hand, 0.35, f)
	draw_set_transform_matrix(t2)
	draw_texture(STIEL, Vector2.ZERO)
	var t1: Transform2D = _zwischen(Vector2(7.5, 93), Vector2(228, 40), fuss, knie, 0.38, f)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_line(t1 * Vector2(192, 7), t2 * Vector2(8, 27), TINTE, 3.4, true)      # Kolbenstange
	draw_line(t1 * Vector2(192, 7), t2 * Vector2(8, 27), Color(0.78, 0.8, 0.82), 1.8, true)
	draw_set_transform_matrix(t1)
	draw_texture(ARM, Vector2.ZERO)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var unten: Vector2 = ts * Vector2(-60, 190)
	if im_wasser and tief > 0.5:               # Ringe und Spritzer
		var m: Vector2 = _p(r.x * 1.6, r.y * 1.6)
		for i in 3:
			var a: float = fmod(uhr * 0.9 + i / 3.0, 1.0)
			draw_set_transform(m, 0.0, Vector2(1.0, 0.5))
			draw_arc(Vector2.ZERO, 10.0 + a * 26.0, 0.0, TAU, 22, Color(1, 1, 1, 0.75 * (1.0 - a)), 2.4, true)
			draw_set_transform(Vector2.ZERO)
	elif voll and schritt < 2 and ab < 0.5 and im_wasser:   # es tropft
		for i in 4:
			var a: float = fmod(uhr * 1.8 + i * 0.27, 1.0)
			draw_circle(unten + Vector2(i * 5 - 8, a * 34.0), 1.8, Color(0.75, 0.88, 0.95, 0.9 * (1.0 - a)))
	if im_wasser and schritt == 2 and ab > 0.1:   # Kies rieselt hinein
		for i in 9:
			var a: float = fmod(uhr * 2.0 + i * 0.13, 1.0)
			draw_circle(ts * Vector2(-90, 130) + Vector2((i % 3) * 5 - 5, a * 26.0), 2.6, Color(0.7, 0.67, 0.6))

# Rundes Stueck aus einem Haufen-Bild: das haengt in der Schaufel
func _stueck(tex: Texture2D, mitte: Vector2, halb: Vector2, ort: Vector2, g: float) -> void:
	var pp := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in 20:
		var a: Vector2 = Vector2.from_angle(TAU * i / 20.0) * halb
		pp.append(ort + a * g)
		uv.append((mitte + a) / tex.get_size())
	draw_colored_polygon(pp, Color.WHITE, uv, tex)

# ---- Was daneben liegt ----
func _fass(m: Vector2, farbe: Color) -> void:
	draw_rect(Rect2(m.x - 8.2, m.y - 20, 16.4, 20), TINTE)
	draw_rect(Rect2(m.x - 7, m.y - 20, 14, 20), farbe)
	draw_rect(Rect2(m.x + 2, m.y - 20, 5, 20), farbe.darkened(0.2))
	for h in [-14.0, -7.0]:
		draw_line(m + Vector2(-7, h), m + Vector2(7, h), farbe.darkened(0.35), 1.4)
	for e in [[0.0, farbe.darkened(0.2)], [-20.0, farbe.lightened(0.2)]]:
		draw_set_transform(m + Vector2(0, e[0]), 0.0, Vector2(1.0, 0.45))
		if e[0] < 0.0:
			draw_circle(Vector2.ZERO, 8.2, TINTE)
		draw_circle(Vector2.ZERO, 7.0, e[1])
		draw_set_transform(Vector2.ZERO)

# Der Haufen waechst mit der Arbeit, der Kies wird weniger
func _haufen(k: Vector2) -> void:
	var m: Vector2 = _p(k.x, k.y)
	var voll: float = 1.0 - fertig if schritt == 2 else fertig
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 + zufall
	if schritt < 2:
		var tex: Texture2D = SCHROTT if schritt == 0 else BRUCH
		var gr: Vector2 = tex.get_size() * lerpf(0.26, 0.44, sqrt(voll))
		draw_texture_rect(tex, Rect2(m - gr * Vector2(0.5, 0.62), gr), false)
	match schritt:
		2, 4:
			var g: float = lerpf(0.45, 1.0, voll)
			var erdig: bool = schritt == 4 and not steine
			var berg: Array = []
			for i in 17:
				var a: float = PI * i / 16.0
				berg.append(m + Vector2(-cos(a) * 44.0, -pow(sin(a), 1.4) * 34.0) * 1.0 * Vector2(1, 1) if g >= 1.0 else m + Vector2(-cos(a) * 44.0 * g, -pow(sin(a), 1.4) * 34.0 * g))
			for i in range(1, 12):
				var a: float = PI * i / 12.0
				berg.append(m + Vector2(cos(a) * 44.0, sin(a) * 15.0) * g)
			_flaeche(berg, Color(0.47, 0.34, 0.22) if erdig else Color(0.68, 0.65, 0.58))
			for i in 46:
				var a: float = rng.randf_range(-0.92, 0.92)
				var hoch: float = rng.randf_range(-0.35, 0.95) * sqrt(1.0 - a * a)
				var f: float = rng.randf_range(0.5, 0.82)
				draw_circle(m + Vector2(a * 40.0, -hoch * 27.0) * g, rng.randf_range(1.8, 3.6), Color(f * 0.75, f * 0.54, f * 0.35) if erdig else Color(f, f * 0.97, f * 0.89))

func _huetchen(k: Vector2) -> void:
	var m: Vector2 = _p(k.x, k.y)
	draw_set_transform(m, 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, 7.0, TINTE)
	draw_circle(Vector2.ZERO, 6.0, Color(0.9, 0.4, 0.1))
	draw_set_transform(Vector2.ZERO)
	_flaeche([m + Vector2(-4.5, 0), m + Vector2(4.5, 0), m + Vector2(1.2, -16), m + Vector2(-1.2, -16)], Color(0.95, 0.45, 0.12))
	draw_colored_polygon(PackedVector2Array([m + Vector2(-3.2, -5), m + Vector2(3.2, -5), m + Vector2(2.2, -10), m + Vector2(-2.2, -10)]), Color(0.97, 0.96, 0.93))

# Der Taucher schaut heraus, taucht ab und kommt wieder; Luftblasen zeigen, wo er ist
func _taucher(k: Vector2) -> void:
	var m: Vector2 = _p(k.x, k.y)
	var hoch: float = clampf(sin(uhr * 0.7) * 2.5, -1.0, 1.0)
	for i in 3:
		var a: float = fmod(uhr * 0.6 + i / 3.0, 1.0)
		draw_set_transform(m, 0.0, Vector2(1.0, 0.5))
		draw_arc(Vector2.ZERO, 8.0 + a * 16.0, 0.0, TAU, 20, Color(1, 1, 1, 0.6 * (1.0 - a)), 1.8, true)
		draw_set_transform(Vector2.ZERO)
	if hoch > -0.4:
		var teil: float = TAUCHER.get_height() * lerpf(0.35, 0.92, (hoch + 0.4) / 1.4)   # nur was aus dem Wasser schaut
		draw_texture_rect_region(TAUCHER, Rect2(m + Vector2(-18, -teil * 0.14), Vector2(256, teil) * 0.14), Rect2(0, 0, 256, teil))
		draw_set_transform(m + Vector2(2, 1), 0.0, Vector2(1.0, 0.3))
		draw_arc(Vector2.ZERO, 15.0, 0.0, TAU, 24, Color(0.85, 0.94, 0.98, 0.85), 3.0, true)
		draw_set_transform(Vector2.ZERO)
	else:
		for i in 5:
			var a: float = fmod(uhr * 1.3 + i * 0.21, 1.0)
			draw_arc(m + Vector2(sin(i * 2.4) * 7.0, -a * 9.0), 1.6 + a * 1.6, 0.0, TAU, 10, Color(1, 1, 1, 0.9 * (1.0 - a)), 1.3, true)

# ---- Letzter Schritt: Fische einsetzen ----
func _lkw(k: Vector2) -> void:
	var m: Vector2 = _p(k.x, k.y)
	var b := 104.0
	var h: float = b * laster.get_height() / laster.get_width()
	draw_set_transform(m, 0.0, Vector2(-1.0, 1.0))
	draw_texture_rect(laster, Rect2(-b / 2.0, b * 0.25 - h, b, h), false)
	draw_set_transform(Vector2.ZERO)

func _faesser(k: Vector2) -> void:
	for o in [Vector2(12, -9), Vector2(-10, -4), Vector2(6, 5)]:
		_fass(_p(k.x, k.y) + o * 1.2, Color(0.2, 0.5, 0.72))

func _fischsprung() -> void:
	var t: float = fmod(uhr, 3.0) / 1.3
	var a: Vector2 = _p(-0.2 * seite, 0.95, 24.0)
	var b: Vector2 = _p(-1.3 * seite, 0.95)
	if t < 1.0:
		var o: Vector2 = a.lerp(b, t) + Vector2(0, -46.0 * 4.0 * t * (1.0 - t))
		var v: Vector2 = (b - a) + Vector2(0, -46.0 * 4.0 * (1.0 - 2.0 * t))
		draw_set_transform(o, v.angle())
		FischBild.male(self, fisch, Vector2.ZERO, 34.0)
		draw_set_transform(Vector2.ZERO)
	elif t < 1.7:
		var r: float = (t - 1.0) / 0.7
		draw_set_transform(b, 0.0, Vector2(1.0, 0.5))
		draw_arc(Vector2.ZERO, 6.0 + r * 20.0, 0.0, TAU, 20, Color(1, 1, 1, 0.75 * (1.0 - r)), 2.5, true)
		draw_set_transform(Vector2.ZERO)
