extends Node2D
# Tiere auf Wiese und im Wald und Voegel am Himmel (Wunsch des Nutzers 26.12.2026): je sauberer die Luft, desto mehr.
# Nur Schmuck. Bilder: assets/tiere/<id>_1.png und _2.png (docs/tiere_bogen.md), ohne Bild gezeichnet.

# id -> [fliegt, Groesse in Pixeln (Hoehe, Voegel: Spannweite), Kacheln je Sekunde, kommt ab Luft (1 = Smog, 0 = sauber), hoechstens, nur am Wald]
const ARTEN := {
	"hase": [false, 15.0, 0.9, 0.9, 7, false],
	"eichhoernchen": [false, 13.0, 0.8, 0.85, 6, true],
	"igel": [false, 9.0, 0.15, 0.8, 4, false],
	"reh": [false, 34.0, 0.45, 0.7, 7, true],
	"fuchs": [false, 19.0, 0.6, 0.6, 3, true],
	"spatz": [true, 13.0, 1.5, 1.2, 5, false],       # ein Schwarm, ein paar gibt es immer
	"schwalbe": [true, 17.0, 2.2, 0.8, 5, false],
	"bussard": [true, 34.0, 0.9, 0.6, 2, false],
	"storch": [true, 44.0, 1.0, 0.45, 2, false],
}
const PFAD := "res://assets/tiere/%s_%d.png"

var welt = null            # TileWorld
var _takt := 1.0
var _da: Dictionary = {}   # id -> Array von Tier

func _init() -> void:
	y_sort_enabled = true

static func zahl(id: String, luft: float) -> int:
	var a: Array = ARTEN[id]
	return int(round(int(a[4]) * clampf((float(a[3]) - luft) / float(a[3]), 0.0, 1.0)))

func _process(delta: float) -> void:
	_takt -= delta
	if _takt > 0.0 or welt == null or welt.boden.is_empty():
		return
	_takt = 2.5
	for id in ARTEN:   # hoechstens eines je Art und Takt: Sie kommen und gehen nach und nach
		var l: Array = _da.get_or_add(id, [])
		for t in l.duplicate():   # Hier wurde gebaut: das Tier zieht um
			if not ARTEN[id][0] and not frei(t.von):
				l.erase(t)
				t.queue_free()
		var soll: int = zahl(id, welt.luft)
		if l.size() > soll:
			l.pop_back().queue_free()
		elif l.size() < soll:
			var k = _ort(id)
			if k != null:
				var t := Tier.new()
				t.richte_ein(id, k, self)
				add_child(t)
				l.append(t)

func frei(k: Vector2i) -> bool:
	var w = welt
	if w.boden.get(k, "gras") != "gras" or w.strassen.has(k) or w.wege.has(k) or w.schienen.has(k) or w.radwege.has(k) or w.land_index_bei(k) >= 0:
		return false
	if w.bahn != null and k.x == w.bahn.spalte:
		return false
	return absi(k.x - w.N / 2) < w.N / 2 + w.RAND - 1 and absi(k.y - w.N / 2) < w.N / 2 + w.RAND - 1 and not (w.rand_belegt.is_valid() and w.rand_belegt.call(k))

func _am_wald(k: Vector2i) -> bool:
	for x in range(-2, 3):
		for y in range(-2, 3):
			var i: int = welt.land_index_bei(k + Vector2i(x, y))
			if i >= 0 and (str(welt.land[i][0]).begins_with("baum") or str(welt.land[i][0]) == "wald"):
				return true
	return false

func _ort(id: String):
	for i in 40:
		var k := Vector2i(randi_range(-welt.RAND + 2, welt.N + welt.RAND - 3), randi_range(-welt.RAND + 2, welt.N + welt.RAND - 3))
		if ARTEN[id][0] or (frei(k) and (not ARTEN[id][5] or _am_wald(k))):
			return k
	return null


class Tier extends Node2D:
	var id := ""
	var chef = null
	var art: Array = []
	var von := Vector2i.ZERO
	var nach := Vector2i.ZERO
	var anteil := 0.0
	var pause := 0.0
	var uhr := 0.0
	var links := false
	var hub := 0.0               # Zeichnung gegen den Sortierpunkt verschoben
	var mitte := Vector2.ZERO    # Voegel: Mittelpunkt des Kreises
	var ziel := Vector2.ZERO
	var weite := 2.0
	var schwarm: Array = [Vector2.ZERO]
	var bilder: Array = []

	func richte_ein(neu: String, k: Vector2i, c) -> void:
		id = neu
		chef = c
		art = c.ARTEN[id]
		von = k
		nach = k
		pause = randf_range(0.5, 3.0)
		uhr = randf() * 10.0
		mitte = Vector2(k)
		ziel = mitte
		weite = {"spatz": 1.6, "schwalbe": 3.0, "bussard": 3.5, "storch": 4.0}.get(id, 1.0)
		if id in ["spatz", "schwalbe"]:
			for i in 4:
				schwarm.append(Vector2(randf_range(-34, 34), randf_range(-20, 20)))
		for n in [1, 2]:
			if ResourceLoader.exists(c.PFAD % [id, n]):
				bilder.append(load(c.PFAD % [id, n]))
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

	func _process(d: float) -> void:
		uhr += d
		if art[0]:
			_flieg(d)
		else:
			_lauf(d)

	func _flieg(d: float) -> void:
		var w = chef.welt
		if mitte.distance_to(ziel) < 0.5:
			ziel = Vector2(randf_range(-w.RAND + 4, w.N + w.RAND - 4), randf_range(-w.RAND + 4, w.N + w.RAND - 4))
		mitte = mitte.move_toward(ziel, d * float(art[2]) * 0.35)
		var a: float = uhr * float(art[2]) / weite
		var ort: Vector2 = w.iso(mitte) + Vector2(cos(a), sin(a) * 0.5) * weite * 64.0
		links = -sin(a) < 0.0
		position = Vector2(ort.x, ort.y + 20000.0)   # Voegel sind ueber allen Haeusern
		hub = -20000.0
		queue_redraw()

	func _lauf(d: float) -> void:
		var w = chef.welt
		if pause > 0.0:
			pause -= d
			if pause > 0.0:
				return
			var wahl: Array = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].filter(func(s): return chef.frei(von + s))
			if wahl.is_empty():
				pause = 4.0
				return
			nach = von + wahl.pick_random()
			anteil = 0.0
		anteil += d * float(art[2])
		if anteil >= 1.0:
			von = nach
			anteil = 0.0
			pause = randf_range(1.0, 6.0) if randf() < 0.6 else 0.01
		var k: Vector2 = Vector2(von).lerp(Vector2(nach), anteil) + Vector2(0.5, 0.5)
		var ort: Vector2 = w.iso(k)
		if nach != von:
			links = w.iso(Vector2(nach)).x < w.iso(Vector2(von)).x
		var y: float = w.verkehr.vor_haeusern_y(k, ort.x, ort.y, w.verkehr._haeuser, 40.0)
		position = Vector2(ort.x, y)
		hub = ort.y - y
		queue_redraw()

	func _draw() -> void:
		var g: float = art[1]
		var spiegel: float = -1.0 if links else 1.0
		if art[0]:
			var hoch: float = {"spatz": 70.0, "schwalbe": 110.0, "bussard": 170.0, "storch": 140.0}[id]
			for i in schwarm.size():
				var o: Vector2 = schwarm[i] + Vector2(0, hub)
				draw_set_transform(o, 0.0, Vector2(1.0, 0.5))
				draw_circle(Vector2.ZERO, g * 0.22, Color(0, 0, 0, 0.12))
				var takt: float = uhr * {"spatz": 16.0, "schwalbe": 11.0, "bussard": 1.5, "storch": 4.0}[id] + i * 1.7
				o.y -= hoch + sin(uhr * 1.3 + i) * 5.0
				draw_set_transform(o, 0.0, Vector2(spiegel, 1.0))
				if bilder.size() == 2:
					var b: Texture2D = bilder[0] if sin(takt) > 0.0 else bilder[1]
					var h: float = g * b.get_height() / b.get_width()
					draw_texture_rect(b, Rect2(-g / 2.0, -h / 2.0, g, h), false)
				else:
					_vogel(g, sin(takt) * (0.25 if id == "bussard" else 0.7))
			return
		draw_set_transform(Vector2(0, hub), 0.0, Vector2(1.0, 0.5))
		draw_circle(Vector2.ZERO, g * 0.42, Color(0, 0, 0, 0.22))
		var geht: bool = pause <= 0.0
		var huepf: float = absf(sin(uhr * 9.0)) * g * 0.25 if geht and id in ["hase", "eichhoernchen"] else 0.0
		draw_set_transform(Vector2(0, hub - huepf), 0.0, Vector2(spiegel, 1.0))
		if bilder.size() == 2:
			var b: Texture2D = bilder[1 if geht else 0]
			var br: float = g * b.get_width() / b.get_height()
			draw_texture_rect(b, Rect2(-br / 2.0, -g + 1.0, br, g), false)
		else:
			_vierbeiner(g, sin(uhr * 9.0) if geht else 0.0)

	func _oval(m: Vector2, r: Vector2, c: Color, dreh := 0.0) -> void:
		var p := PackedVector2Array()
		for i in 14:
			p.append(m + (Vector2(cos(TAU * i / 14.0), sin(TAU * i / 14.0)) * r).rotated(dreh))
		draw_colored_polygon(p, c)
		p.append(p[0])
		draw_polyline(p, Color(0.16, 0.11, 0.08), 0.8, true)

	func _vogel(g: float, f: float) -> void:
		var c: Color = {"spatz": Color(0.55, 0.4, 0.28), "schwalbe": Color(0.14, 0.18, 0.34), "bussard": Color(0.45, 0.3, 0.18), "storch": Color(0.97, 0.97, 0.95)}[id]
		var spitze: Color = Color(0.12, 0.12, 0.13) if id == "storch" else c.darkened(0.25)
		for s in [-1.0, 1.0]:
			var ende := Vector2(-g * 0.12 + s * g * 0.1, 0) + Vector2(s * g * 0.4, -(f + 0.4) * g * 0.35)
			draw_colored_polygon(PackedVector2Array([Vector2(g * 0.14, 0), ende, Vector2(-g * 0.16, g * 0.02)]), spitze)
		_oval(Vector2.ZERO, Vector2(g * 0.24, g * 0.08), c)
		if id == "storch":
			draw_line(Vector2(g * 0.2, 0), Vector2(g * 0.46, -g * 0.02), Color(0.88, 0.35, 0.15), 2.0)
			draw_line(Vector2(-g * 0.2, 0), Vector2(-g * 0.46, g * 0.05), Color(0.88, 0.35, 0.15), 1.5)
		elif id == "schwalbe":
			draw_line(Vector2(-g * 0.2, 0), Vector2(-g * 0.45, -g * 0.08), c, 1.2)
			draw_line(Vector2(-g * 0.2, 0), Vector2(-g * 0.45, g * 0.08), c, 1.2)

	func _vierbeiner(g: float, s: float) -> void:
		var c: Color = {"hase": Color(0.6, 0.47, 0.33), "eichhoernchen": Color(0.72, 0.34, 0.14), "igel": Color(0.36, 0.27, 0.2), "reh": Color(0.68, 0.43, 0.24), "fuchs": Color(0.85, 0.42, 0.14)}[id]
		if id == "igel":
			_oval(Vector2(0, -g * 0.45), Vector2(g * 0.75, g * 0.5), c)
			_oval(Vector2(g * 0.7, -g * 0.3), Vector2(g * 0.3, g * 0.2), c.lightened(0.45))
			draw_circle(Vector2(g * 0.98, -g * 0.32), 1.0, Color.BLACK)
			return
		var bein: float = {"hase": 0.2, "eichhoernchen": 0.2, "reh": 0.45, "fuchs": 0.32}[id] * g
		var lang: float = {"hase": 0.42, "eichhoernchen": 0.38, "reh": 0.36, "fuchs": 0.55}[id] * g
		var dick: float = {"hase": 0.25, "eichhoernchen": 0.2, "reh": 0.17, "fuchs": 0.2}[id] * g
		for x in [-0.75, -0.55, 0.55, 0.75]:
			draw_line(Vector2(lang * x, -bein - dick * 0.4), Vector2(lang * x + s * bein * (0.3 if x in [-0.75, 0.55] else -0.3), 0), c.darkened(0.3), maxf(1.2, g * 0.055))
		if id == "fuchs":
			_oval(Vector2(-lang * 1.55, -bein - dick * 0.5), Vector2(lang * 0.65, dick * 0.65), c, 0.25)
			draw_circle(Vector2(-lang * 2.05, -bein - dick * 0.95), dick * 0.4, Color(0.97, 0.95, 0.9))
		elif id == "eichhoernchen":
			_oval(Vector2(-lang * 1.1, -g * 0.55), Vector2(g * 0.2, g * 0.42), c.darkened(0.1), -0.25)
		_oval(Vector2(0, -bein - dick), Vector2(lang, dick), c)
		if id in ["reh", "hase"]:
			draw_circle(Vector2(-lang * 0.95, -bein - dick * 1.1), g * 0.07, Color(0.97, 0.95, 0.9))
		var kopf := Vector2(lang * 1.1, -bein - dick * (3.0 if id == "reh" else 2.1))
		draw_line(Vector2(lang * 0.75, -bein - dick), kopf, c, dick * (0.75 if id == "reh" else 1.1))
		if id == "hase":
			for o in [-0.08, 0.05]:
				_oval(kopf + Vector2(o * g - g * 0.06, -g * 0.27), Vector2(g * 0.05, g * 0.2), c, -0.25)
		else:
			for o in [-0.1, 0.02]:
				draw_colored_polygon(PackedVector2Array([kopf + Vector2(o * g - 0.05 * g, -g * 0.05), kopf + Vector2(o * g - 0.02 * g, -g * 0.2), kopf + Vector2(o * g + 0.07 * g, -g * 0.05)]), c.darkened(0.2))
		_oval(kopf + Vector2(g * 0.04, 0), Vector2(g * 0.14, g * 0.09), c, 0.2)
		draw_circle(kopf + Vector2(g * 0.18, g * 0.03), maxf(0.8, g * 0.025), Color(0.1, 0.07, 0.06))
