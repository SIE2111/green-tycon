extends Node2D
# Gemeinsame Grundlage der Karten-Spiele (Wunsch des Nutzers 23.12.2026): Jedes Spiel liegt auf freien Kacheln der Karte,
# Max tippt die Kacheln an, unten stehen ein Satz, die Auswahl und Knoepfe. Dieselbe Datei zeichnet danach den fertigen
# Ort als Schmuck (spiel = false). Die Verbindung zum Auftragsbrett steht in Auftraege.gd (SPIELE).

var welt = null
var kachel := Vector2i.ZERO  # linke obere Kachel
var breit := 6
var tief := 5
var spiel := true            # false: fertig, nur Schmuck
var text := ""               # Satz in der Leiste
var hand := ""               # Auswahl (wahl)
var gross := false          # im grossen Fenster: mehr Kaestchen, schwerer (Wunsch des Nutzers 29.12.2026)
var seitlich := false        # Fenster schmal links neben dem Spielfeld statt darunter (viele Knoepfe)
var melde: Callable          # Leiste neu zeigen
var fehler: Callable         # falsch gemacht
var fertig: Callable         # geschafft

const KLEIN := 0.55          # fertige Orte im Massstab der Stadt
const Orte = preload("res://scripts/OrteSchieben.gd")
const Regung = preload("res://scripts/Regung.gd")
const Gang = preload("res://scripts/TierGang.gd")
const Drehen = preload("res://scripts/spiele/Drehen.gd")
var drehen = Drehen.new()     # Doppeltipp dreht ein Ding

# --- von den Spielen ueberschrieben ---
# Kacheln, die frei bleiben muessen (Gebaeude daneben vertreiben den Schmuck)
func kacheln() -> Array:
	return _grund() if spiel or not klein() else Orte.schrumpf(_grund(), mitte(), KLEIN)

# Kacheln, die der Ort vor dem Schrumpfen belegt
func _grund() -> Array:
	var l: Array = []
	for x in breit:
		for y in tief:
			l.append(kachel + Vector2i(x, y))
	return l

# Fertiger kleiner Ort auf der Karte, wenn im grossen Fenster gespielt wurde
func vorbild() -> void:
	pass

# Fertigen Ort im Planen verschieben: geht es ab Kachel k? Nur Orte an Fluss oder Strasse (OrteSchieben.FEST)
func umziehen(_k: Vector2i, _zu: Dictionary) -> bool:
	return false

# Kacheln zum Antippen: Schluessel -> Kachel der Karte
func felder() -> Dictionary:
	var f := {}
	for x in breit:
		for y in tief:
			f[Vector2i(x, y)] = kachel + Vector2i(x, y)
	return f

func start() -> void:
	pass

func tippe(_k: Vector2i) -> void:
	pass

# Auswahl in der Leiste: [Schluessel, Beschriftung]
func wahl() -> Array:
	return []

func waehle(a: String) -> void:
	hand = a
	sag(text)

# Knoepfe in der Leiste: [Beschriftung, Callable, gruen]
func aktionen() -> Array:
	return []

func speichern() -> Dictionary:
	return {"k": [kachel.x, kachel.y]}

func laden(d: Dictionary) -> void:
	kachel = Vector2i(int(d["k"][0]), int(d["k"][1]))

# Wird das fertige Bild verkleinert? Orte an Strasse oder Fluss bleiben so gross, sonst passen sie nicht mehr.
func klein() -> bool:
	return true

# --- Gemeinsames ---
# Liegt das Feld ausserhalb der letzten Strasse? Dann ist in einer Richtung bis zum Kartenrand keine Strasse mehr.
# Wunsch des Nutzers 23.12.2026: Die Spiele liegen draussen zum Rand hin, nicht mitten in der Stadt.
static func aussen(w, k: Vector2i, b: int, t: int) -> bool:
	var links := true
	var rechts := true
	var oben := true
	var unten := true
	for s in w.strassen:
		var x := int(s.x)
		var y := int(s.y)
		if y >= k.y and y < k.y + t:
			links = links and x >= k.x
			rechts = rechts and x < k.x + b
		if x >= k.x and x < k.x + b:
			oben = oben and y >= k.y
			unten = unten and y < k.y + t
	return links or rechts or oben or unten

# Erst draussen suchen, nur wenn dort nichts passt auch in der Stadt
func suche(zu: Dictionary) -> bool:
	return _suche(zu, true) or _suche(zu, false)

func _suche(zu: Dictionary, draussen: bool) -> bool:
	var mitte := Vector2(welt.N - breit, welt.N - tief) / 2.0
	var weit := 1e9
	var gefunden := false
	var f: Rect2i = welt.SPIELFELD
	for x in range(f.position.x, f.end.x - breit + 1):
		for y in range(f.position.y, f.end.y - tief + 1):
			var k := Vector2i(x, y)
			var d: float = Vector2(k).distance_to(mitte)
			if d < weit and leer(k, breit, tief, zu) and (not draussen or aussen(welt, k, breit, tief)):
				kachel = k
				weit = d
				gefunden = true
	return gefunden

func leer(k: Vector2i, b: int, t: int, zu: Dictionary) -> bool:
	for x in b:
		for y in t:
			if zu.has(k + Vector2i(x, y)):
				return false
	return welt.flaeche_frei(k, b, t)

func oeffnen() -> void:   # vor dem Spielen
	position = welt.iso(mitte())
	start()

func zeige(d: Dictionary) -> void:
	spiel = false
	laden(d)
	position = welt.iso(mitte())
	if klein():
		scale = Vector2(KLEIN, KLEIN)
	Regung.dazu(self, welt)

# Tier, das herumgeht (nur am fertigen Ort): im Gehen und beim Fressen je ein Bild
func tier(geht: String, frisst: String, p: Vector2, b: float, i: int, weit: Vector2 = Vector2(26, 9)) -> void:
	var s: Array = Regung.streift(i, weit)
	if s[2] and Gang.kann(geht) and textur(geht) != null:   # setzt die Beine
		var g: Vector2 = textur(geht).get_size() * b / textur(geht).get_width()
		draw_set_transform(p + s[0], 0.0, Vector2(-1.0 if s[1] else 1.0, 1.0))
		Gang.zeichne(self, geht, Rect2(Vector2(-g.x / 2.0, -g.y), g), Gang.schritte(geht, s[3], b))
		draw_set_transform(Vector2.ZERO)
		return
	ding(geht if s[2] else frisst, p + s[0] + Vector2(0, -absf(sin(Time.get_ticks_msec() * 0.008 + i)) * 1.2 if s[2] else 0.0), b, s[1])

func mitte() -> Vector2:
	return Vector2(kachel) + Vector2(breit, tief) / 2.0

# Diese Stelle kommt in die Mitte des freien Teils der Karte
func blick() -> Vector2:
	return mitte()

# Was die Farben bedeuten: [[Farbe, Satz]], steht vom Anfang an im Fenster (Wunsch des Nutzers 25.12.2026)
func farben() -> Array:
	return []

func sag(t: String) -> void:
	text = t
	queue_redraw()
	if melde.is_valid():
		melde.call()

func falsch(t: String) -> void:
	if fehler.is_valid():
		fehler.call()
	sag(t)

func geschafft() -> void:
	if fertig.is_valid():
		fertig.call()

# --- Zeichnen ---
func punkt(p: Vector2) -> Vector2:   # p zaehlt in Kacheln ab der linken oberen Ecke
	return welt.iso(Vector2(kachel) + p) - position

# Umgekehrt: Kachel des Spiels unter einem Punkt
func kachel_bei(p: Vector2) -> Vector2i:
	var q: Vector2 = p - punkt(Vector2.ZERO)
	var x: float = q.x / 128.0 + q.y / 64.0
	return Vector2i(floori(x), floori(q.y / 32.0 - x))

func raute(a: Vector2, b: Vector2) -> PackedVector2Array:
	return PackedVector2Array([punkt(a), punkt(Vector2(b.x, a.y)), punkt(b), punkt(Vector2(a.x, b.y))])

func wiese(rand: float = 0.05) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	gruen(raute(Vector2(rand, rand), Vector2(breit - rand, tief - rand)), Color(0.42, 0.66, 0.28, 0.75))

# Wiesenstueck mit unregelmaessigem, weichem Rand und Grasbuescheln statt gerader Kante (Wunsch des Nutzers 25.12.2026)
const GRAS := preload("res://assets/boden/gras.png")
const WASSER := preload("res://assets/boden/wasser.png")

# Gemaltes Gras oder Wasser statt einer glatten Farbe (Wunsch des Nutzers 29.12.2026). mass = Groesse des Musters
static func belag(n: Node2D, ecken_l: PackedVector2Array, wasser: bool = false, ton: Color = Color.WHITE, mass: float = 1.0) -> void:
	var uvs := PackedVector2Array()
	for p in ecken_l:
		uvs.append((p + n.position) / Vector2(420.0, 300.0) / mass)
	n.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	n.draw_colored_polygon(ecken_l, (Color(0.55, 1.1, 1.75) if wasser else Color(0.86, 1.2, 0.95)) * ton, uvs, WASSER if wasser else GRAS)

# Grasbueschel und ein paar Gaensebluemchen auf einer Kachel; mitte und halbe Kachel in Bildpunkten
static func halme(n: Node2D, mitte_k: Vector2, zufall: int, blumen: bool = true) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = zufall
	for i in rng.randi_range(2, 4):
		var a := rng.randf_range(-0.42, 0.42)
		var b := rng.randf_range(-0.42, 0.42)
		var p: Vector2 = mitte_k + Vector2((a - b) * 64.0, (a + b) * 32.0)
		var gruen_t := Color(0.24, 0.42, 0.15, 0.75).lerp(Color(0.45, 0.6, 0.25, 0.75), rng.randf())
		for x in [-4.0, -1.5, 1.0, 3.5]:
			n.draw_line(p + Vector2(x * 0.4, 0), p + Vector2(x * 1.3, -7.0 + absf(x)), gruen_t, 1.6)
		if blumen and rng.randf() < 0.22:
			n.draw_circle(p + Vector2(6, -3), 2.6, Color(0.97, 0.97, 0.92))
			n.draw_circle(p + Vector2(6, -3), 1.1, Color(0.95, 0.78, 0.2))

func gruen(ecken_l: PackedVector2Array, farbe: Color) -> void:
	var innen := PackedVector2Array()
	var halme: Array = []
	var m := Vector2.ZERO
	for e in ecken_l:
		m += e / ecken_l.size()
	for i in ecken_l.size():
		var a: Vector2 = ecken_l[i]
		var b: Vector2 = ecken_l[(i + 1) % ecken_l.size()]
		var stuecke: int = maxi(2, int(a.distance_to(b) / 9.0))
		var aus: Vector2 = (b - a).orthogonal().normalized()
		if aus.dot((a + b) / 2.0 - m) < 0.0:
			aus = -aus
		for j in stuecke:
			var h: int = absi(hash(Vector3i(i, j, 77)))
			var p: Vector2 = a.lerp(b, float(j) / stuecke) + aus * (float(h % 100) / 100.0 * 9.0 - 3.0)
			innen.append(p)
			if h % 3 == 0:
				halme.append(p)
	# gemaltes Gras statt einer glatten Farbe, der Rand laeuft weich aus (Wunsch des Nutzers 27.12.2026)
	var ton := Color(minf(1.0, farbe.r * 1.95), minf(1.0, farbe.g * 1.4), minf(1.0, farbe.b * 2.3), minf(1.0, farbe.a))
	var uv := func(p: Vector2) -> Vector2: return (p + position) / Vector2(420.0, 300.0)
	var uvs := PackedVector2Array()
	for p in innen:
		uvs.append(uv.call(p))
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	draw_colored_polygon(innen, ton, uvs, GRAS)
	for i in innen.size():
		var a: Vector2 = innen[i]
		var b: Vector2 = innen[(i + 1) % innen.size()]
		var c: Vector2 = b + (b - m).normalized() * 16.0
		var d: Vector2 = a + (a - m).normalized() * 16.0
		draw_polygon(PackedVector2Array([a, b, c, d]), PackedColorArray([ton, ton, Color(ton, 0.0), Color(ton, 0.0)]), PackedVector2Array([uv.call(a), uv.call(b), uv.call(c), uv.call(d)]), GRAS)
	for p in halme:
		for x in [-3.0, 0.0, 3.0]:
			draw_line(p + Vector2(x * 0.5, 2), p + Vector2(x * 1.6, -6.0 - absf(3.0 - absf(x))), Color(farbe.darkened(0.25), 0.9), 1.6)

func gitter() -> void:
	if not spiel:
		return
	for x in breit + 1:
		draw_line(punkt(Vector2(x, 0)), punkt(Vector2(x, tief)), Color(1, 1, 1, 0.35), 2.0)
	for y in tief + 1:
		draw_line(punkt(Vector2(0, y)), punkt(Vector2(breit, y)), Color(1, 1, 1, 0.35), 2.0)

# Geladene Bilder merken: Wird ein Bild nur in _draw geladen, vergisst Godot es gleich wieder (weisse Flaeche).
static var _bilder: Dictionary = {}

# Gemaltes Bild, falls es eines gibt (assets/spiele, weide, landschaft), sonst null
static func textur(id: String) -> Texture2D:
	if not _bilder.has(id):
		var t: Texture2D = null
		for ordner in ["spiele", "weide", "landschaft", "fluss", "tiere"]:
			var p := "res://assets/%s/%s.png" % [ordner, id]
			if ResourceLoader.exists(p):
				t = load(p)
				break
		_bilder[id] = t
	return _bilder[id]

# Ding auf Kachel k so, wie Max es gedreht hat
func gedreht(k, id: String, p: Vector2, b: float) -> void:
	var n: int = int(drehen.lage.get(k, 0))
	if n >= 2 and Drehen.hinten(id) != "":
		id += "_hinten"
	ding(id, p, b, n % 2 == 1)

# Drehungen aus dem Spielstand
func drehungen(l: Array) -> void:
	drehen.lage = {}
	for e in l:
		drehen.lage[Vector2i(int(e[0]), int(e[1]))] = int(e[2])

# Ding mit der Unterkante mittig auf p; ohne Bild zeichnet der Code eine einfache Form
func ding(id: String, p: Vector2, b: float, spiegeln: bool = false) -> void:
	var t: Texture2D = textur(id)
	if t == null:
		_form(id, p, b / 40.0)
		return
	var g := Vector2(b, b * t.get_height() / t.get_width())
	draw_set_transform(p, 0.0, Vector2(-1.0 if spiegeln else 1.0, 1.0))
	draw_texture_rect(t, Rect2(Vector2(-g.x / 2.0, -g.y), g), false)
	draw_set_transform(Vector2.ZERO)

func oval(p: Vector2, r: Vector2, f: Color) -> void:
	var l := PackedVector2Array()
	for i in 14:
		var w: float = TAU * i / 14.0
		l.append(p + Vector2(cos(w) * r.x, sin(w) * r.y))
	draw_colored_polygon(l, f)

func _halm(p: Vector2, h: float, s: float) -> void:
	draw_line(p, p + Vector2(0, -h) * s, Color(0.2, 0.45, 0.15), 2.0 * s)

# Ersatzformen, bis die Bilder aus docs/spiele_bogen.md da sind (s = Groesse, 1 = 40 Pixel breit)
func _form(id: String, p: Vector2, s: float) -> void:
	var v := func(x: float, y: float): return p + Vector2(x, y) * s
	var viel := func(farbe: Color, hoch: float, r: float):   # Bueschel aus Blueten
		oval(v.call(0, -4), Vector2(14, 7) * s, Color(0.24, 0.5, 0.18))
		for o in [Vector2(-10, 0), Vector2(-4, -5), Vector2(3, 1), Vector2(9, -4), Vector2(0, -9), Vector2(-7, -10), Vector2(7, -11)]:
			draw_circle(v.call(o.x, o.y - hoch), r * s, farbe)
	match id:
		"kroete":
			oval(v.call(0, -6), Vector2(11, 8) * s, Color(0.45, 0.36, 0.18))
			for x in [-9.0, 9.0]:
				oval(v.call(x, -3), Vector2(5, 4) * s, Color(0.36, 0.28, 0.13))
			for x in [-5.0, 5.0]:
				draw_circle(v.call(x, -13), 3.2 * s, Color(1.0, 0.82, 0.25))
				draw_circle(v.call(x, -13), 1.4 * s, Color.BLACK)
		"eimer":
			draw_colored_polygon(PackedVector2Array([v.call(-11, -18), v.call(11, -18), v.call(8, 0), v.call(-8, 0)]), Color(0.2, 0.45, 0.75))
			oval(v.call(0, -18), Vector2(11, 5) * s, Color(0.1, 0.2, 0.3))
		"stall":
			draw_colored_polygon(PackedVector2Array([v.call(-26, -26), v.call(26, -26), v.call(26, 0), v.call(-26, 0)]), Color(0.66, 0.45, 0.25))
			draw_colored_polygon(PackedVector2Array([v.call(-31, -25), v.call(0, -48), v.call(31, -25)]), Color(0.6, 0.18, 0.14))
			draw_rect(Rect2(v.call(-7, -17), Vector2(14, 17) * s), Color(0.25, 0.14, 0.07))
		"unterstand":
			for x in [-34.0, -12.0, 12.0, 34.0]:
				draw_line(v.call(x, 0), v.call(x, -34), Color(0.4, 0.26, 0.13), 4.0 * s)
			draw_colored_polygon(PackedVector2Array([v.call(-42, -32), v.call(42, -32), v.call(32, -52), v.call(-32, -52)]), Color(0.55, 0.3, 0.15))
		"loch":
			oval(v.call(0, -6), Vector2(18, 8) * s, Color(0.5, 0.35, 0.2))
			oval(v.call(0, -6), Vector2(12, 5) * s, Color(0.27, 0.17, 0.09))
		"truhe":
			oval(v.call(0, -3), Vector2(24, 9) * s, Color(0.4, 0.27, 0.14))
			draw_colored_polygon(PackedVector2Array([v.call(-17, -18), v.call(17, -18), v.call(19, -34), v.call(-19, -34)]), Color(0.48, 0.28, 0.12))
			draw_rect(Rect2(v.call(-17, -18), Vector2(34, 16) * s), Color(0.62, 0.38, 0.17))
			for x in [-17.0, 13.0]:
				draw_rect(Rect2(v.call(x, -18), Vector2(4, 16) * s), Color(0.95, 0.75, 0.25))
			draw_rect(Rect2(v.call(-3, -18), Vector2(6, 7) * s), Color(0.95, 0.75, 0.25))
			for i in 3:   # Samentueten
				draw_rect(Rect2(v.call(-12 + i * 9, -28), Vector2(7, 10) * s), [Color(0.95, 0.9, 0.75), Color(0.6, 0.8, 0.4), Color(0.95, 0.6, 0.35)][i])
		"sandbad":
			oval(v.call(0, -6), Vector2(22, 10) * s, Color(0.78, 0.66, 0.42))
			oval(v.call(0, -6), Vector2(15, 6) * s, Color(0.88, 0.78, 0.55))
		"napf":
			oval(v.call(0, -5), Vector2(14, 7) * s, Color(0.45, 0.45, 0.5))
			oval(v.call(0, -7), Vector2(11, 5) * s, Color(0.35, 0.65, 0.9))
		"bienenstock":
			for i in 3:
				draw_rect(Rect2(v.call(-14, -14 - i * 12), Vector2(28, 11) * s), [Color(0.95, 0.75, 0.2), Color(0.35, 0.6, 0.85), Color(0.95, 0.9, 0.8)][i])
			draw_rect(Rect2(v.call(-17, -44), Vector2(34, 5) * s), Color(0.45, 0.3, 0.18))
			draw_rect(Rect2(v.call(-7, -6), Vector2(14, 3) * s), Color(0.2, 0.12, 0.05))
		"fuchs":
			oval(v.call(0, -10), Vector2(16, 9) * s, Color(0.85, 0.42, 0.1))
			draw_circle(v.call(15, -16), 7.0 * s, Color(0.85, 0.42, 0.1))
			for x in [11.0, 19.0]:
				draw_colored_polygon(PackedVector2Array([v.call(x - 3, -21), v.call(x, -29), v.call(x + 3, -21)]), Color(0.5, 0.22, 0.05))
			oval(v.call(-19, -12), Vector2(9, 5) * s, Color(0.95, 0.9, 0.85))
		"jakobskreuzkraut":   # hoher Stengel, viele kleine gelbe Blueten
			_halm(p, 30, s)
			for o in [Vector2(-10, -30), Vector2(-3, -36), Vector2(5, -33), Vector2(11, -29), Vector2(1, -29), Vector2(-6, -27), Vector2(8, -38)]:
				draw_circle(v.call(o.x, o.y), 3.4 * s, Color(1.0, 0.83, 0.05))
		"herbstzeitlose":     # lila Kelch ohne Blaetter
			for x in [-8.0, 6.0]:
				draw_line(v.call(x, 0), v.call(x, -12), Color(0.92, 0.88, 0.95), 3.0 * s)
				draw_colored_polygon(PackedVector2Array([v.call(x - 7, -25), v.call(x - 2, -19), v.call(x, -27), v.call(x + 2, -19), v.call(x + 7, -25), v.call(x + 4, -12), v.call(x - 4, -12)]), Color(0.72, 0.45, 0.85))
		"loewenzahn":         # eine dicke gelbe Bluete ueber gezackten Blaettern
			for x in [-13.0, -5.0, 5.0, 13.0]:
				draw_colored_polygon(PackedVector2Array([p, v.call(x - 3, -8), v.call(x, -10), v.call(x + 3, -7)]), Color(0.22, 0.5, 0.16))
			_halm(p, 16, s)
			draw_circle(v.call(0, -19), 7.5 * s, Color(1.0, 0.78, 0.0))
		"gaensebluemchen":
			for x in [-8.0, 7.0]:
				_halm(v.call(x, 0), 9, s)
				draw_circle(v.call(x, -11), 5.0 * s, Color(1, 1, 1))
				draw_circle(v.call(x, -11), 2.0 * s, Color(1.0, 0.8, 0.1))
		"wiesenklee":
			for o in [Vector2(-8, -6), Vector2(0, -9), Vector2(8, -5), Vector2(-3, -2), Vector2(5, -1)]:
				draw_circle(v.call(o.x, o.y), 4.5 * s, Color(0.2, 0.55, 0.2))
		"salweide":
			draw_line(p, v.call(0, -26), Color(0.4, 0.28, 0.16), 5.0 * s)
			oval(v.call(0, -34), Vector2(17, 13) * s, Color(0.55, 0.68, 0.35))
			for o in [Vector2(-9, -38), Vector2(3, -42), Vector2(9, -32), Vector2(-4, -30), Vector2(0, -36), Vector2(-12, -30)]:
				oval(v.call(o.x, o.y), Vector2(2.5, 4) * s, Color(1.0, 0.93, 0.5))
		"apfelbaum":
			draw_line(p, v.call(0, -22), Color(0.4, 0.26, 0.14), 5.0 * s)
			oval(v.call(0, -32), Vector2(18, 15) * s, Color(0.24, 0.52, 0.2))
			for o in [Vector2(-9, -34), Vector2(4, -40), Vector2(9, -28), Vector2(-3, -25)]:
				draw_circle(v.call(o.x, o.y), 3.0 * s, Color(0.9, 0.2, 0.16))
		"krokus":
			for x in [-9.0, 0.0, 9.0]:
				_halm(v.call(x, 0), 8, s)
				oval(v.call(x, -12), Vector2(3.5, 6) * s, Color(0.6, 0.4, 0.9) if x != 0.0 else Color(1.0, 0.8, 0.2))
		"klee":
			viel.call(Color(0.95, 0.95, 0.9), 0.0, 3.2)
		"lavendel":
			for x in [-9.0, -3.0, 3.0, 9.0]:
				_halm(v.call(x, 0), 18, s)
				oval(v.call(x * 1.15, -23), Vector2(2.5, 8) * s, Color(0.55, 0.42, 0.85))
		"sonnenblume":
			_halm(p, 30, s)
			draw_circle(v.call(0, -34), 10.0 * s, Color(1.0, 0.8, 0.05))
			draw_circle(v.call(0, -34), 4.5 * s, Color(0.35, 0.2, 0.05))
		"fetthenne":
			viel.call(Color(0.88, 0.45, 0.55), 4.0, 4.0)
		"efeu":
			draw_line(p, v.call(0, -30), Color(0.4, 0.28, 0.16), 4.0 * s)
			for o in [Vector2(-7, -8), Vector2(7, -13), Vector2(-6, -19), Vector2(6, -25), Vector2(-3, -31), Vector2(3, -5)]:
				oval(v.call(o.x, o.y), Vector2(7, 5) * s, Color(0.12, 0.38, 0.15))
			for o in [Vector2(-9, -28), Vector2(10, -20), Vector2(8, -33)]:
				draw_circle(v.call(o.x, o.y), 3.0 * s, Color(0.82, 0.86, 0.45))
		"geranie":
			viel.call(Color(0.92, 0.12, 0.1), 3.0, 4.2)
		"rose":
			oval(v.call(0, -8), Vector2(13, 9) * s, Color(0.18, 0.42, 0.16))
			for x in [-7.0, 7.0]:
				draw_circle(v.call(x, -16), 6.0 * s, Color(0.95, 0.45, 0.65))
				draw_circle(v.call(x, -16), 3.0 * s, Color(0.98, 0.65, 0.8))
