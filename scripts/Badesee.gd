extends Node2D
# Der grosse Badesee ausserhalb der Stadt (Wunsch des Nutzers 31.12.2026): von Anfang an da, ab 1990 baut Max daneben die
# Badeanstalt. Ohne sie baden nur ein, zwei Leute, danach viele. Nur Schmuck, Platz und Meldungen: BuildingMap._badesee_anlegen.
# Bilder: docs/badesee_bogen.md, tools/badesee_schneiden.py. Nach einem neuen Bild die Punkte neu ablesen (Bild 1800 x 971).

const Strich = preload("res://scripts/Strich.gd")
const GROESSE := 12
const PLATZ := "bauplatz_see"
const PLATZ_G := 4
const PLATZ_AB := Vector2i(GROESSE, 1)   # rechts neben dem See, am Ende vom Strand
const MASS := GROESSE * 128.0 / 1800.0
const MENSCH := 34.0
const OHNE := 2          # so viele kommen ohne Badeanstalt
const MIT := 15
const TEMPO := 22.0      # Bildpunkte je Sekunde beim Gehen
const SCHWIMM := 13.0
const EINGANG := [Vector2(1500, 640), Vector2(1370, 625), Vector2(1300, 655)]
# Weg am Strand entlang, von der Badeanstalt weg; daneben, wo man von dort ins Wasser geht
const STRAND := [Vector2(1262, 660), Vector2(1200, 700), Vector2(1110, 735), Vector2(1010, 762), Vector2(900, 778), Vector2(810, 772)]
const UFER := [Vector2(1150, 610), Vector2(1100, 640), Vector2(1020, 670), Vector2(940, 690), Vector2(870, 700), Vector2(810, 700)]
const LIEGEN := [[0, Vector2(1290, 610)], [0, Vector2(1330, 650)], [1, Vector2(1255, 700)], [1, Vector2(1205, 745)], [2, Vector2(1140, 760)], [2, Vector2(1080, 785)],
	[3, Vector2(1010, 800)], [4, Vector2(940, 805)], [4, Vector2(870, 800)], [0, Vector2(1410, 580)], [0, Vector2(1470, 545)], [0, Vector2(1520, 590)], [5, Vector2(790, 800)]]
# Schwimmen: rechts vom Steg geht jede gerade Strecke; links davon (x < 850) nur oberhalb vom Steg
const WASSER := [Vector2(870, 330), Vector2(960, 300), Vector2(1060, 370), Vector2(900, 440), Vector2(1030, 470), Vector2(1180, 450), Vector2(1310, 460),
	Vector2(930, 560), Vector2(1050, 570), Vector2(1150, 530), Vector2(890, 640), Vector2(990, 640), Vector2(720, 400), Vector2(620, 440), Vector2(560, 470)]

static var _tex := {}

# Max' aufgestellte Liegen beim See (Meldung 1.1.2027: "Warum niemand auf Liege"): Auch dorthin legen sich Badegaeste
const LIEGT := ["jute", "studentin", "opa", "einkauf", "jogger", "buero"]
const UM_DEN_SEE := 8    # so viele Felder um den See zaehlen noch dazu

var welt = null
var ort := Vector2i.ZERO
var offen := false       # steht die Badeanstalt?
var gaeste: Array = []   # {wer, p, ziele: [Vector2], art: geht/liegt/schwimmt, zeit, platz, runden, links, uhr}
var _neu := 1.0

func richte_ein(w, k: Vector2i) -> void:
	welt = w
	ort = k
	position.y = w.mitte_y(Vector2(k), GROESSE, GROESSE) + 1.0
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

# Punkt im Bild -> Karte
func _auf_karte(p: Vector2) -> Vector2:
	return welt.unten(ort, GROESSE) + Vector2(p.x - 900.0, p.y - 971.0) * MASS

func setze_offen(ja: bool) -> void:
	offen = ja

func _process(delta: float) -> void:
	if welt.verkehr == null or not welt.verkehr.zu_sehen(_auf_karte(Vector2(1000, 600))):
		return
	_neu -= delta
	if _neu <= 0.0:
		_kommt()
		_neu = randf_range(1.0, 4.0) if offen else randf_range(12.0, 40.0)
	for g in gaeste.duplicate():
		_schritt(g, delta)
	queue_redraw()

func _liegen_da() -> Array:
	var r := Rect2i(ort, Vector2i(GROESSE, GROESSE)).grow(UM_DEN_SEE)
	var l: Array = []
	var belegt: Array = welt.verkehr._baenke.filter(func(b): return is_instance_valid(b.wer)).map(func(b): return b.k)
	for i in welt.land.size():
		var k: Vector2i = welt.land[i][1]
		if welt.land[i][0] == "liege" and r.has_point(k) and i < welt._land_knoten.size() and not k in belegt and gaeste.all(func(g): return g.get("stuhl", null) != k):
			l.append([k, welt._land_knoten[i]])
	return l

# Karte -> Punkt im Bild
func _im_bild(p: Vector2) -> Vector2:
	return (p - welt.unten(ort, GROESSE)) / MASS + Vector2(900.0, 971.0)

func _wer_neu() -> int:   # wer am seltensten da ist
	var wer: Array = range(1, 5)
	wer.shuffle()
	wer.sort_custom(func(a, b): return gaeste.filter(func(x): return x["wer"] == a).size() < gaeste.filter(func(x): return x["wer"] == b).size())
	return wer[0]

func _auf_die_liege(g: Dictionary) -> void:
	var b = g["knoten"]
	var s := Sprite2D.new()
	var tex: Texture2D = load("res://assets/verkehr/mensch_%s_liegt.png" % LIEGT.pick_random())
	var lang: float = welt.verkehr.LIEG_MASS * b.scale.y
	var k: float = lang / tex.get_height()
	s.texture = tex
	s.centered = false
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.scale = Vector2(k, k)
	s.offset = Vector2(-tex.get_width() / 2.0, (welt.verkehr.LIEG.y + welt.fuss_tief(b)) * b.scale.y / k - tex.get_height())
	s.position = b.position + Vector2(welt.verkehr.LIEG.x * b.scale.x, 1.0)
	welt._ebene.add_child(s)
	g["bild"] = s

func _stehe_auf(g: Dictionary) -> void:
	var s = g.get("bild", null)
	if s != null and is_instance_valid(s):
		s.queue_free()
	g.erase("bild")

func _kommt() -> void:
	var stuehle: Array = _liegen_da() if offen else []
	if not stuehle.is_empty():
		var st: Array = stuehle.pick_random()
		var ziel: Vector2 = _im_bild((st[1] as Node2D).position)
		gaeste.append({"wer": _wer_neu(), "p": EINGANG[0], "ziele": [ziel], "art": "geht", "danach": "liegt", "zeit": 0.0, "platz": -1, "runden": 0, "links": false, "uhr": randf() * 9.0, "stuhl": st[0], "knoten": st[1]})
		return
	if gaeste.filter(func(g): return g["platz"] >= 0).size() >= (MIT if offen else OHNE):
		return
	var frei: Array = range(LIEGEN.size()).filter(func(i): return gaeste.all(func(g): return g["platz"] != i))
	if frei.is_empty():
		return
	var i: int = frei.pick_random()
	var g := {"wer": _wer_neu(), "p": EINGANG[0], "ziele": [], "art": "geht", "danach": "liegt", "zeit": 0.0, "platz": i, "runden": randi_range(1, 3), "links": false, "uhr": randf() * 9.0}
	g["ziele"] = _zum_platz(i)
	gaeste.append(g)

func _zum_platz(i: int) -> Array:
	return EINGANG.slice(1) + STRAND.slice(0, int(LIEGEN[i][0]) + 1) + [LIEGEN[i][1]] if LIEGEN[i][1].x < 1380 else [LIEGEN[i][1]]

func _schritt(g: Dictionary, delta: float) -> void:
	g["uhr"] += delta
	if g.has("stuhl") and not is_instance_valid(g["knoten"]):   # die Liege ist weg
		_stehe_auf(g)
		gaeste.erase(g)
		return
	if g.has("stuhl") and g["art"] == "liegt":
		g["zeit"] -= delta
		if g["zeit"] <= 0.0:
			_stehe_auf(g)
			g["art"] = "geht"
			g["danach"] = "weg"
			g["ziele"] = [EINGANG[0]]
		return
	if g["art"] == "liegt":
		g["zeit"] -= delta
		if g["zeit"] > 0.0:
			return
		g["art"] = "geht"
		var i: int = g["platz"]
		var n: int = LIEGEN[i][0]
		if g["runden"] > 0:   # schwimmen gehen
			g["runden"] -= 1
			g["danach"] = "schwimmt"
			g["ziele"] = ([EINGANG[1], EINGANG[2]] if LIEGEN[i][1].x > 1380 else []) + [STRAND[n], UFER[n]]
		else:
			g["danach"] = "weg"
			var hin: Array = _zum_platz(i)
			hin.pop_back()
			hin.reverse()
			g["ziele"] = hin + [EINGANG[0]]
		return
	var ziele: Array = g["ziele"]
	if ziele.is_empty():
		match g["danach"]:
			"liegt":
				g["art"] = "liegt"
				g["zeit"] = randf_range(25.0, 60.0)
				if g.has("stuhl"):
					_auf_die_liege(g)
			"schwimmt":
				g["art"] = "schwimmt"
				g["danach"] = "raus"
				_schwimmweg(g)
			"raus":
				g["art"] = "geht"
				g["danach"] = "liegt"
				var i: int = g["platz"]
				g["ziele"] = [STRAND[LIEGEN[i][0]]] + ([EINGANG[2], EINGANG[1]] if LIEGEN[i][1].x > 1380 else []) + [LIEGEN[i][1]]
			_:
				gaeste.erase(g)
		return
	var ab: Vector2 = (ziele[0] as Vector2) - g["p"]
	var weit: float = delta * (SCHWIMM if g["art"] == "schwimmt" else TEMPO) / MASS
	if absf(ab.x) > 2.0:
		g["links"] = ab.x < 0.0
	if ab.length() <= weit:
		g["p"] = ziele.pop_front()
	else:
		g["p"] += ab.normalized() * weit

func _schwimmweg(g: Dictionary) -> void:
	var l: Array = []
	var p: Vector2 = g["p"]
	for i in randi_range(2, 4):
		var von: Vector2 = p
		p = WASSER.filter(func(q): return q != von and not (q.x < 850.0 and von.y > 460.0) and not (von.x < 850.0 and q.y > 460.0 and q.x > 850.0) and not von.is_equal_approx(q)).pick_random()
		l.append(p)
	if p.x < 850.0:
		l.append(WASSER[3])
	var n: int = LIEGEN[g["platz"]][0]
	l.append(WASSER[7 if n > 2 else 8])
	l.append(UFER[n])
	g["ziele"] = l

func _bild(wer: int, art: String) -> Texture2D:
	var id := "bad_%d_%s" % [wer, art]
	if not _tex.has(id):
		_tex[id] = load("res://assets/verkehr/%s.png" % id)
	return _tex[id]

func _draw() -> void:
	var l: Array = gaeste.duplicate()
	l.sort_custom(func(a, b): return a["p"].y < b["p"].y)
	var wellen = Strich.new()
	var schatten = Strich.new()
	for g in l:
		var p: Vector2 = _auf_karte(g["p"]) - position
		if g["art"] == "schwimmt":   # zwei kleine Wellen hinter dem Schwimmer
			var hin: float = -1.0 if g["links"] else 1.0
			for i in 2:
				var w: float = fmod(g["uhr"] * 0.6 + i * 0.5, 1.0)
				var a: Vector2 = p + Vector2(-hin * (9.0 + w * 9.0), 1.0)
				for q in [-1.0, 1.0]:
					wellen.linie(a, a + Vector2(-hin * 5.0, 2.6 * q * (0.5 + w)), Color(1, 1, 1, 0.6 * (1.0 - w)), 1.0)
		elif g["art"] == "geht":
			var ecken := PackedVector2Array()
			for i in 10:
				ecken.append(p + Vector2(cos(i * TAU / 10.0) * 8.0, sin(i * TAU / 10.0) * 3.0))
			schatten.flaeche(ecken, Color(0, 0, 0, 0.16))
	schatten.zeichne(self)
	wellen.zeichne(self)
	for g in l:
		if g.has("bild"):   # liegt auf einer Liege, eigenes Bild
			continue
		var p: Vector2 = _auf_karte(g["p"]) - position
		var t: Texture2D = _bild(g["wer"], g["art"])
		var gr: Vector2 = t.get_size() * MENSCH / 200.0
		var hin: float = -1.0 if g["links"] and g["art"] != "liegt" else 1.0
		var dreh := 0.0
		var hub := 0.0
		if g["art"] == "geht":
			dreh = sin(g["uhr"] * 7.0) * 0.05
			hub = absf(sin(g["uhr"] * 7.0)) * -1.2
		elif g["art"] == "schwimmt":
			hub = sin(g["uhr"] * 2.4) * 0.9
			gr.x *= 1.0 + sin(g["uhr"] * 2.4) * 0.05
		draw_set_transform(p + Vector2(0, hub), dreh, Vector2(hin, 1))
		var y: float = -gr.y * (0.5 if g["art"] == "liegt" else 0.72 if g["art"] == "schwimmt" else 1.0)
		draw_texture_rect(t, Rect2(-gr.x / 2.0, y, gr.x, gr.y), false)
	draw_set_transform(Vector2.ZERO)
