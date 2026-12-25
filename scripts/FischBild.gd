extends RefCounted
# Die acht Fische vom Fluss, von der Seite, Kopf nach rechts. Gibt es das gemalte Bild (assets/fluss/<id>.png,
# docs/fische_bogen.md), gilt das, sonst zeichnet der Code sie mit ihren echten Erkennungszeichen.

# id -> [Name, Woran man ihn erkennt, Mindestmass in cm (0 = keins, -1 = immer geschuetzt), kleinster, groesster cm]
const ARTEN := {
	"rotauge": ["Rotauge", "silbern, rotes Auge", 0, 16, 30],
	"barsch": ["Barsch", "dunkle Streifen", 0, 15, 35],
	"hecht": ["Hecht", "Maul wie ein Entenschnabel", 50, 32, 85],
	"aal": ["Aal", "lang wie eine Schlange", 50, 32, 75],
	"barbe": ["Barbe", "vier Bartfäden am Maul", 40, 24, 60],
	"forelle": ["Bachforelle", "rote Punkte mit hellem Rand", 26, 16, 42],
	"aesche": ["Äsche", "große, hohe Rückenflosse", 35, 20, 48],
	"lachs": ["Lachs", "groß, silbern, schwarze Tupfen", -1, 60, 95],
}
# halbe Hoehe des Koerpers, Ruecken, Seite, Bauch, Flossen (Laenge = 100)
const FORM := {
	"rotauge": [14.0, Color(0.36, 0.45, 0.45), Color(0.78, 0.83, 0.85), Color(0.96, 0.96, 0.93), Color(0.86, 0.42, 0.25)],
	"barsch": [14.5, Color(0.26, 0.36, 0.18), Color(0.62, 0.68, 0.32), Color(0.95, 0.92, 0.78), Color(0.93, 0.42, 0.14)],
	"hecht": [8.5, Color(0.23, 0.33, 0.16), Color(0.45, 0.54, 0.25), Color(0.93, 0.91, 0.74), Color(0.62, 0.45, 0.24)],
	"aal": [3.8, Color(0.19, 0.21, 0.14), Color(0.33, 0.34, 0.20), Color(0.86, 0.82, 0.60), Color(0.27, 0.28, 0.17)],
	"barbe": [9.5, Color(0.36, 0.32, 0.16), Color(0.68, 0.58, 0.30), Color(0.96, 0.92, 0.80), Color(0.82, 0.45, 0.24)],
	"forelle": [11.5, Color(0.33, 0.25, 0.12), Color(0.73, 0.55, 0.26), Color(0.96, 0.88, 0.66), Color(0.72, 0.50, 0.24)],
	"aesche": [11.0, Color(0.32, 0.37, 0.42), Color(0.68, 0.72, 0.76), Color(0.95, 0.95, 0.92), Color(0.55, 0.45, 0.52)],
	"lachs": [12.0, Color(0.23, 0.32, 0.42), Color(0.76, 0.80, 0.84), Color(0.98, 0.98, 0.97), Color(0.40, 0.46, 0.52)],
}
const LINIE := Color(0.13, 0.11, 0.09)

static var _bilder: Dictionary = {}

# "<id>_gerade" = derselbe Fisch flach ausgestreckt, zum Erkennen und Messen (tools/fische_gerade.py)
static func bild(id: String) -> Texture2D:
	if not _bilder.has(id):
		var p := "res://assets/fluss/%s.png" % id
		_bilder[id] = load(p) if ResourceLoader.exists(p) else null
	return _bilder[id]

static func _profil(id: String, t: float) -> float:   # t = 0 Maul, 1 Schwanzwurzel; Hoehe 0 bis 1
	match id:
		"aal":
			return minf(minf(1.0, 0.45 + t * 5.0), 0.18 + (1.0 - t) * 2.2)
		"hecht":   # langes, flaches Maul, dicker Leib, Flossen weit hinten
			return lerpf(0.26, 0.55, t / 0.14) if t < 0.14 else (lerpf(0.55, 1.0, smoothstep(0.14, 0.34, t)) if t < 0.7 else lerpf(1.0, 0.34, smoothstep(0.7, 1.0, t)))
	var vorn: float = {"barsch": 0.42, "rotauge": 0.42, "barbe": 0.3}.get(id, 0.36)
	return lerpf(0.16, 1.0, pow(sin(minf(t / vorn, 1.0) * PI / 2.0), 0.8)) if t < vorn else lerpf(1.0, 0.27, smoothstep(vorn, 1.0, t))

static func hoehe(id: String) -> float:   # Hoehe zur Laenge, ausgestreckt
	var t: Texture2D = bild(id + "_gerade")
	return float(t.get_height()) / t.get_width() if t != null else (0.5 if id in ["barsch", "aesche"] else 0.36)

# Fisch mittig auf p, lang = Laenge von Maul bis Schwanz
static func male(z: CanvasItem, id: String, p: Vector2, lang: float, gerade: bool = false) -> void:
	var tex: Texture2D = bild(id + "_gerade") if gerade else null
	if tex == null:
		tex = bild(id)
	if tex != null:
		var g: Vector2 = tex.get_size() * lang / tex.get_width()
		z.draw_texture_rect(tex, Rect2(p - g / 2.0, g), false)
		return
	var f: Array = FORM[id]
	var hoch: float = f[0]
	var s: float = lang / 100.0
	var strich: float = clampf(s * 0.9, 0.8, 2.2)
	var vorn := 50.0
	var hinten := -47.0 if id == "aal" else -34.0
	var o := func(x: float, y: float) -> Vector2:   # der Aal schlaengelt sich
		return p + Vector2(x, y + (sin(x * 0.075) * 6.0 if id == "aal" else 0.0)) * s
	var flaeche := func(punkte: Array, farbe: Color):
		var l := PackedVector2Array(punkte.map(func(q): return o.call(q[0], q[1])))
		z.draw_colored_polygon(l, farbe)
		l.append(l[0])
		z.draw_polyline(l, LINIE, strich * 0.8, true)
	var oben := func(t: float) -> float: return -hoch * _profil(id, t) * (0.95 if id != "barbe" else 1.0)
	var unten := func(t: float) -> float: return hoch * _profil(id, t) * (1.0 if id != "barbe" else 0.72)
	var bei := func(x: float) -> float: return (vorn - x) / (vorn - hinten)
	var fl: Color = f[4]
	# Schwanz und Flossen hinter dem Koerper
	if id == "aal":   # ein Saum von der Mitte bis zum Schwanz
		for seite in [-1.0, 1.0]:
			var kante := PackedVector2Array()
			for i in 13:
				kante.append(o.call(lerpf(14.0, -50.0, i / 12.0), seite * (3.0 + 2.6 * sin(i / 12.0 * PI)) * (1.0 - pow(i / 12.0, 6.0))))
			for i in 12:
				var x0: float = lerpf(14.0, -50.0, i / 12.0)
				var x1: float = lerpf(14.0, -50.0, (i + 1) / 12.0)
				z.draw_primitive(PackedVector2Array([kante[i], kante[i + 1], o.call(x1, 0.0), o.call(x0, 0.0)]), PackedColorArray([fl, fl, fl, fl]), PackedVector2Array())
			z.draw_polyline(kante, LINIE, strich * 0.8, true)
	else:
		var gabel: float = 6.0 if id in ["forelle", "lachs"] else 9.0
		flaeche.call([[hinten + 3, -hoch * 0.24], [-46, -13], [-50, -14], [-50 + gabel, 0], [-50, 14], [-46, 13], [hinten + 3, hoch * 0.24]], fl if id in ["barsch", "rotauge", "hecht", "forelle", "barbe"] else fl.lightened(0.15))
		match id:
			"aesche":   # die Fahne
				var fahne: Array = [[17, oben.call(bei.call(17.0)) + 1], [15, -26], [6, -30], [-6, -30], [-15, -25], [-13, oben.call(bei.call(-13.0)) + 1]]
				flaeche.call(fahne, Color(0.62, 0.42, 0.55))
				for r in 3:
					for i in 5:
						z.draw_circle(o.call(12.0 - i * 5.4, -15.0 - r * 5.0), 1.2 * s, [Color(0.85, 0.25, 0.3), Color(0.25, 0.35, 0.6), Color(0.95, 0.75, 0.45)][r])
			"hecht":
				flaeche.call([[-14, -7], [-18, -16], [-27, -15], [-29, -4]], fl)
				flaeche.call([[-15, 6], [-19, 15], [-27, 14], [-28, 4]], fl)
			"barsch":   # zwei Rueckenflossen, die vordere stachelig
				flaeche.call([[20, -12], [17, -24], [13, -21], [10, -26], [6, -22], [2, -25], [-1, -20], [-4, -20], [-7, -11]], Color(0.42, 0.46, 0.28))
				z.draw_circle(o.call(-3.0, -16.5), 1.8 * s, LINIE)
				flaeche.call([[-9, -10], [-11, -20], [-19, -16], [-23, -7]], Color(0.50, 0.52, 0.30))
			_:
				var mitte: float = 6.0 if id == "barbe" else 3.0
				flaeche.call([[mitte + 7, oben.call(bei.call(mitte + 7)) + 1], [mitte + 3, -hoch - 9], [mitte - 7, -hoch - 4], [mitte - 9, oben.call(bei.call(mitte - 9)) + 1]], fl if id == "forelle" else fl.lerp(f[1], 0.55))
		if id in ["forelle", "lachs", "aesche"]:   # Fettflosse der Lachsfische
			flaeche.call([[-23, -5], [-27, -11], [-30, -10], [-28, -4]], Color(0.85, 0.35, 0.2) if id == "forelle" else fl)
		if id != "hecht":
			flaeche.call([[-14, unten.call(bei.call(-14.0)) - 1], [-19, hoch * 0.6 + 8], [-25, hoch * 0.4 + 6], [-26, unten.call(bei.call(-26.0)) - 1]], fl)
		flaeche.call([[5, unten.call(bei.call(5.0)) - 1], [-1, hoch + 7], [-6, hoch + 6], [-4, unten.call(bei.call(-4.0)) - 1]], fl)
	# Koerper in Streifen: Ruecken dunkel, Bauch hell
	const N := 26
	var stufen: Array = [[0.0, f[1]], [0.22, f[1]], [0.5, f[2]], [0.74, f[2]], [1.0, f[3]]]
	for i in N:
		var t0: float = float(i) / N
		var t1: float = float(i + 1) / N
		var x0: float = lerpf(vorn, hinten, t0)
		var x1: float = lerpf(vorn, hinten, t1)
		for j in stufen.size() - 1:
			var a: float = stufen[j][0]
			var b: float = stufen[j + 1][0]
			z.draw_polygon(PackedVector2Array([o.call(x0, lerpf(oben.call(t0), unten.call(t0), a)), o.call(x1, lerpf(oben.call(t1), unten.call(t1), a)), o.call(x1, lerpf(oben.call(t1), unten.call(t1), b)), o.call(x0, lerpf(oben.call(t0), unten.call(t0), b))]),
				PackedColorArray([stufen[j][1], stufen[j][1], stufen[j + 1][1], stufen[j + 1][1]]))
	# Muster
	match id:
		"barsch":
			for x in [22.0, 12.0, 2.0, -8.0, -18.0, -27.0]:
				var ty: float = bei.call(x)
				var u: float = lerpf(oben.call(ty), unten.call(ty), 0.72)
				z.draw_colored_polygon(PackedVector2Array([o.call(x + 2.4, oben.call(ty) + 0.8), o.call(x - 2.4, oben.call(ty) + 0.8), o.call(x - 0.4, u)]), Color(0.14, 0.20, 0.10, 0.85))
		"hecht":
			for i in 24:
				var x: float = 26.0 - (i % 12) * 4.6
				var ty: float = bei.call(x)
				z.draw_circle(o.call(x, lerpf(oben.call(ty), unten.call(ty), 0.42 if i < 12 else 0.62)), 1.25 * s, Color(0.90, 0.88, 0.58))
		"forelle", "lachs":
			var tupfen: Array = [[24, -5], [18, -7], [11, -6], [4, -8], [-3, -6], [-10, -6], [-17, -4], [-24, -2], [14, -2.5], [0, -3], [-13, -2], [27, -1]]
			for i in tupfen.size():
				z.draw_circle(o.call(tupfen[i][0], tupfen[i][1]), (1.2 if id == "forelle" else 1.0) * s, Color(0.12, 0.10, 0.10))
			if id == "forelle":
				for q in [[20, 1.5], [10, 2.5], [1, 1.5], [-8, 2.0], [-17, 1.0], [-25, 0.8], [15, 5.5], [-3, 5.5]]:
					z.draw_circle(o.call(q[0], q[1]), 2.3 * s, Color(0.98, 0.93, 0.80))
					z.draw_circle(o.call(q[0], q[1]), 1.45 * s, Color(0.88, 0.16, 0.12))
		"rotauge", "barbe", "aesche":   # Schuppen
			for i in 33:
				var x: float = 24.0 - (i % 11) * 5.0 - (i / 11 % 2) * 2.5
				var ty: float = bei.call(x)
				z.draw_arc(o.call(x, lerpf(oben.call(ty), unten.call(ty), 0.34 + (i / 11) * 0.18)), 2.0 * s, PI * 0.6, PI * 1.4, 5, Color(LINIE, 0.28), maxf(0.6, s * 0.5), true)
	var rand := PackedVector2Array()
	for i in N + 1:
		rand.append(o.call(lerpf(vorn, hinten, float(i) / N), oben.call(float(i) / N)))
	for i in range(N, -1, -1):
		rand.append(o.call(lerpf(vorn, hinten, float(i) / N), unten.call(float(i) / N)))
	rand.append(rand[0])
	z.draw_polyline(rand, LINIE, strich, true)
	# Kopf: Kiemen, Brustflosse, Maul, Auge
	var kopf: float = {"hecht": 21.0, "aal": 37.0}.get(id, 28.0)
	var auge: float = {"hecht": 31.0, "aal": 45.0}.get(id, 39.0)
	var tk: float = bei.call(kopf)
	z.draw_arc(o.call(kopf + 5.0, 0.0), absf(oben.call(tk)) * 0.8, PI * 0.62, PI * 1.38, 9, Color(LINIE, 0.65), strich * 0.8, true)
	flaeche.call([[kopf - 2, hoch * 0.25], [kopf - 11, hoch * 0.62], [kopf - 10, hoch * 0.12]], fl)
	var ta: float = bei.call(auge)
	var r: float = 1.1 if id == "aal" else 2.2
	var pa: Vector2 = o.call(auge, oben.call(ta) * 0.35)
	z.draw_circle(pa, (r + 0.9) * s, Color(0.88, 0.14, 0.10) if id == "rotauge" else Color(0.95, 0.85, 0.45))
	z.draw_circle(pa, r * 0.62 * s, Color(0.05, 0.05, 0.05))
	z.draw_line(o.call(49.5, 1.0), o.call(36.0 if id == "hecht" else (47.0 if id == "aal" else 44.0), 2.0 if id == "hecht" else 2.6), LINIE, strich * 0.8, true)
	if id == "barbe":   # vier Bartfaeden: zwei vorn, zwei im Maulwinkel
		for q in [[49.0, 1.5, 51.0, 9.0], [48.0, 2.0, 47.5, 9.5], [44.5, 3.2, 44.0, 11.0], [43.0, 3.6, 40.0, 11.0]]:
			z.draw_line(o.call(q[0], q[1]), o.call(q[2], q[3]), Color(0.55, 0.32, 0.14), maxf(1.2, s * 1.0), true)
