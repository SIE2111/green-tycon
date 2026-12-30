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
# Weidetiere gibt es nur draussen rund um das Spielfeld (Bilder assets/weide): id -> [Bild im Gehen, Bild beim Fressen]
const WEIDE := {"schaf": ["schaf", "schaf_grast"], "kuh": ["kuh_schwarz", "kuh_schwarz_grast"], "pferd": ["pferd", "pferd_grast"], "ziege": ["ziege", "ziege_grast"]}
const WEIDE_ART := {
	"schaf": [false, 19.0, 0.3, 1.0, 0, false],
	"kuh": [false, 38.0, 0.25, 1.0, 0, false],
	"pferd": [false, 44.0, 0.5, 1.0, 0, false],
	"ziege": [false, 25.0, 0.4, 1.0, 0, false],
}
# So viele leben draussen ausserhalb der Karte (Wunsch des Nutzers 27.12.2026), bei Smog die Haelfte
const DRAUSSEN := {"schaf": 10, "kuh": 6, "pferd": 5, "ziege": 5, "hase": 6, "reh": 7, "fuchs": 3, "igel": 2, "spatz": 3, "schwalbe": 3, "bussard": 2, "storch": 2}
const PFAD := "res://assets/tiere/%s_%d.png"

var welt = null            # TileWorld
var _takt := 1.0
var _haus: Dictionary = {}
var _da: Dictionary = {}   # id -> Array von Tier
var _da_draussen: Dictionary = {}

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
	_haus = welt.haus_felder()
	_draussen_fuellen()
	for id in ARTEN:   # hoechstens eines je Art und Takt: Sie kommen und gehen nach und nach
		var l: Array = _da.get_or_add(id, [])
		for t in l.duplicate():   # Hier wurde gebaut: das Tier zieht um
			if t.garten != "":
				if not welt.garten_offen(t.garten):
					l.erase(t)
					t.queue_free()
			elif not ARTEN[id][0] and not frei(t.von):
				l.erase(t)
				t.queue_free()
		var soll: int = zahl(id, welt.luft)
		if l.size() > soll:
			l.pop_back().queue_free()
		elif l.size() < soll:
			var k = Vector2i(baum_ort()) if ARTEN[id][0] else _ort(id)
			var garten := _garten_fuer(id)
			if garten != "":
				k = Vector2i(welt.Gartenwege.punkte(welt, garten)[0].floor())
			if k != null:
				var t := Tier.new()
				t.richte_ein(id, k, self)
				t.garten = garten
				add_child(t)
				l.append(t)

func _draussen_fuellen() -> void:
	for id in DRAUSSEN:
		var l: Array = _da_draussen.get_or_add(id, [])
		var soll: int = ceili(int(DRAUSSEN[id]) * clampf(1.2 - 0.7 * welt.luft, 0.5, 1.0))
		if l.size() > soll:
			l.pop_back().queue_free()
		elif l.size() < soll:
			var k = ort_draussen(l)
			if k != null:
				var t := Tier.new()
				t.draussen = true
				t.richte_ein(id, k, self)
				add_child(t)
				l.append(t)

# Ein Platz ausserhalb; Tiere einer Art stehen gern beisammen
func ort_draussen(herde: Array = []):
	for i in 60:
		var k := Vector2i(randi_range(-welt.RAND - 40, welt.N + welt.RAND + 40), randi_range(-welt.RAND - 40, welt.N + welt.RAND + 40))
		if not herde.is_empty() and randf() < 0.6:
			k = herde.pick_random().von + Vector2i(randi_range(-3, 3), randi_range(-3, 3))
		if aussen(k):
			return k
	return null

# Wiese hinter dem Gleis rund um die Karte: im Bild, nicht im Fluss und nicht auf dem grossen Gleis
func aussen(k: Vector2i) -> bool:
	var w = welt
	var letzte: int = w.N + w.RAND - 1
	var weit: int = maxi(maxi(-w.RAND - k.x, k.x - letzte), maxi(-w.RAND - k.y, k.y - letzte))
	if weit < 4 or not Rect2(Vector2.ZERO, w.welt_groesse()).grow(-70.0).has_point(w.iso(Vector2(k) + Vector2(0.5, 0.5))):
		return false
	if _haus.has(k) or w.strassen.has(k) or w.orte_zu.has(k):   # auch draussen darf Max bauen
		return false
	if w.bahn != null and absi(k.x - w.bahn.spalte) <= 1 or w.aussenring != null and w.aussenring.nah(k):
		return false
	return w.boden.get(Vector2i(k.x, clampi(k.y, -w.RAND, letzte)), "gras") in ["gras", "feld"] or (k.y >= -w.RAND and k.y <= letzte)

# Kleine Tiere kommen auch in Gaerten, Hase, Reh und Fuchs auf die Felder, ueberall hoechstens zwei
func _garten_fuer(id: String) -> String:
	if ARTEN[id][0] or randf() < 0.45:
		return ""
	var orte: Array = welt.gaerten.keys().filter(func(o):
		var feld: bool = welt.gaerten[o] in welt.Gartenwege.FELDER
		if not id in (["hase", "reh", "fuchs"] if feld else ["hase", "igel", "eichhoernchen"]):
			return false
		return welt.garten_offen(o) and welt.haus_flaechen.has(o) and _da.values().reduce(func(n, l): return n + l.filter(func(t): return t.garten == o).size(), 0) < 2)
	return orte.pick_random() if not orte.is_empty() else ""

func frei(k: Vector2i) -> bool:
	var w = welt
	if not w.boden.get(k, "gras") in ["gras", "feld"] or w.strassen.has(k) or w.wege.has(k) or w.schienen.has(k) or w.radwege.has(k) or w.bach.has(k):
		return false
	var i: int = w.land_index_bei(k)   # zwischen Baeumen und im Wald geht es, durch Teich, Bank oder Beet nicht
	if i >= 0 and not (str(w.land[i][0]).begins_with("baum") or w.land[i][0] == "wald"):
		return false
	if w.bahn != null and k.x == w.bahn.spalte:
		return false
	return absi(k.x - w.N / 2) < w.N / 2 + w.RAND - 1 and absi(k.y - w.N / 2) < w.N / 2 + w.RAND - 1 and not _haus.has(k)

# Irgendein Baum: dort kreisen die Voegel (Wunsch des Nutzers). Am liebsten nicht weit weg von der Stadt
func baum_ort() -> Vector2:
	var l: Array = welt.land.filter(func(e): return str(e[0]).begins_with("baum") or e[0] == "wald")
	if l.is_empty():
		return Vector2(randf_range(0, welt.N), randf_range(0, welt.N))
	var e: Array = l.pick_random()
	return Vector2(e[1]) + Vector2.ONE * int(e[2]) / 2.0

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
	const Schatten = preload("res://scripts/Schatten.gd")
	const Gang = preload("res://scripts/TierGang.gd")
	var id := ""
	var gang := ""               # Name der Schritt-Bilder (TierGang.gd), "" = huepft oder fliegt
	var schritt := 0.0
	var _ort_alt := Vector2.INF
	var chef = null
	var art: Array = []
	var von := Vector2i.ZERO
	var nach := Vector2i.ZERO
	var anteil := 0.0
	var pause := 0.0
	var uhr := 0.0
	var links := false
	var draussen := false        # lebt ausserhalb der Karte
	var garten := ""             # id des Gartens, in dem es lebt
	var ziel_nr := 1
	var hub_garten := 0.0
	var hub := 0.0               # Zeichnung gegen den Sortierpunkt verschoben
	var mitte := Vector2.ZERO    # Voegel: Mittelpunkt des Kreises
	var ziel := Vector2.ZERO
	var weite := 2.0
	var schwarm: Array = [Vector2.ZERO]
	var bilder: Array = []

	func richte_ein(neu: String, k: Vector2i, c) -> void:
		id = neu
		chef = c
		art = c.WEIDE_ART.get(id, c.ARTEN.get(id))
		von = k
		nach = k
		position = c.welt.iso(Vector2(k) + Vector2(0.5, 0.5))   # gleich am richtigen Ort, nicht erst beim ersten Schritt
		pause = randf_range(0.5, 3.0)
		uhr = randf() * 10.0
		mitte = Vector2(k)
		ziel = mitte
		weite = {"spatz": 1.2, "schwalbe": 1.8, "bussard": 2.2, "storch": 2.6}.get(id, 1.0)
		if id in ["spatz", "schwalbe"]:
			for i in 4:
				schwarm.append(Vector2(randf_range(-34, 34), randf_range(-20, 20)))
		for n in c.WEIDE.get(id, []):
			bilder.push_front(load("res://assets/weide/%s.png" % n))   # [frisst, geht]
		for n in ([1, 2] if bilder.is_empty() else []):
			if ResourceLoader.exists(c.PFAD % [id, n]):
				bilder.append(load(c.PFAD % [id, n]))
		gang = c.WEIDE[id][0] if c.WEIDE.has(id) else id + "_2"
		if not Gang.kann(gang) or bilder.size() < 2:
			gang = ""
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

	func _process(d: float) -> void:
		uhr += d
		if art[0]:
			_flieg(d)
		else:
			_lauf(d)
			if gang != "":   # der Schritt richtet sich nach dem Weg, damit die Fuesse nicht rutschen
				var hier := position + Vector2(0, hub)
				if _ort_alt.is_finite():
					var b: Texture2D = bilder[1]
					schritt += minf(Gang.schritte(gang, hier.distance_to(_ort_alt), float(art[1]) * b.get_width() / b.get_height()), Gang.HOECHSTENS * d)
				_ort_alt = hier

	func _flieg(d: float) -> void:
		var w = chef.welt
		if mitte.distance_to(ziel) < 0.3:   # eine Weile ueber den Baeumen kreisen, dann weiter zum naechsten Baum
			pause -= d
			if pause <= 0.0:
				var neu = chef.ort_draussen() if draussen else null
				ziel = Vector2(neu) if neu != null else (mitte if draussen else chef.baum_ort())
				pause = randf_range(12.0, 30.0)
		else:
			mitte = mitte.move_toward(ziel, d * float(art[2]) * 0.35)
		var a: float = uhr * float(art[2]) / weite
		var ort: Vector2 = w.iso(mitte) + Vector2(cos(a), sin(a) * 0.5) * weite * 64.0
		links = -sin(a) < 0.0
		position = Vector2(ort.x, ort.y + 20000.0)   # Voegel sind ueber allen Haeusern
		hub = -20000.0
		_zeichnen()

	# Im Garten auf den Wegen hin und her
	func _im_garten(d: float) -> void:
		var p: Array = chef.welt.Gartenwege.punkte(chef.welt, garten)
		if p.is_empty():
			return
		if pause > 0.0:
			pause -= d
			if pause <= 0.0:
				ziel_nr = randi() % p.size()
				if mitte.distance_to(p[0]) > 12.0 or mitte == Vector2(von):
					mitte = p[0]
			_zeichnen()
			return
		links = chef.welt.iso(p[ziel_nr]).x < chef.welt.iso(mitte).x
		mitte = mitte.move_toward(p[ziel_nr], d * float(art[2]) * 0.6)
		if mitte.distance_to(p[ziel_nr]) < 0.02:
			pause = randf_range(0.6, 2.2)
		chef.welt.verkehr.setze_auf_garten(self, mitte, garten)
		hub = hub_garten
		_zeichnen()

	func _lauf(d: float) -> void:
		var w = chef.welt
		if garten != "":
			_im_garten(d)
			return
		if pause > 0.0:
			pause -= d
			if pause > 0.0:
				if chef.welt.verkehr.dran(self, hub):
					queue_redraw()
				return
			var wahl: Array = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].filter(func(s): return chef.aussen(von + s) if draussen else chef.frei(von + s))
			if wahl.is_empty():
				pause = 1.5
				return
			nach = von + wahl.pick_random()
			anteil = 0.0
		anteil += d * float(art[2])
		if anteil >= 1.0:
			von = nach
			anteil = 0.0
			pause = randf_range(0.8, 2.5) if randf() < 0.45 else 0.01   # nie lange stehen (Wunsch des Nutzers 29.12.2026)
		var k: Vector2 = Vector2(von).lerp(Vector2(nach), anteil) + Vector2(0.5, 0.5)
		var ort: Vector2 = w.iso(k)
		if nach != von:
			links = w.iso(Vector2(nach)).x < w.iso(Vector2(von)).x
		var y: float = ort.y if draussen else w.verkehr.vor_haeusern_y(k, ort.x, ort.y, w.verkehr.haeuser_bei(ort.x), 40.0)
		position = Vector2(ort.x, y)
		hub = ort.y - y
		_zeichnen()

	# Wer steht, wird noch einmal richtig gezeichnet; wer ausserhalb des Bildschirms laeuft, nur ab und zu
	func _zeichnen() -> void:
		if pause > 0.0 and not art[0] or chef.welt.verkehr.dran(self, hub):
			queue_redraw()

	func _draw() -> void:
		var g: float = art[1]
		var spiegel: float = -1.0 if links else 1.0
		if art[0]:
			var hoch: float = {"spatz": 75.0, "schwalbe": 95.0, "bussard": 125.0, "storch": 115.0}[id]
			for i in schwarm.size():
				var o: Vector2 = schwarm[i] + Vector2(0, hub)
				if bilder.size() == 2:
					Schatten.rund(self, bilder[0], o, g * 0.22, 0.12)
				else:
					draw_set_transform(o, 0.0, Vector2(1.0, 0.5))
					draw_circle(Vector2.ZERO, g * 0.22, Color(0, 0, 0, 0.12))
				var takt: float = uhr * {"spatz": 16.0, "schwalbe": 13.0, "bussard": 6.0, "storch": 6.0}[id] + i * 1.7
				if fmod(uhr + i * 0.9, 6.0) > {"spatz": 3.0, "schwalbe": 2.0, "bussard": 1.0, "storch": 1.4}[id]:
					takt = PI / 2.0   # gleiten: die Fluegel bleiben ausgebreitet
				o.y -= hoch + sin(uhr * 1.3 + i) * 5.0
				draw_set_transform(o, 0.0, Vector2(spiegel, 1.0))
				if bilder.size() == 2:
					var b: Texture2D = bilder[0] if sin(takt) > 0.0 else bilder[1]
					var h: float = g * b.get_height() / b.get_width()
					draw_texture_rect(b, Rect2(-g / 2.0, -h / 2.0, g, h), false)
				else:
					_vogel(g, sin(takt) * (0.25 if id == "bussard" else 0.7))
			return
		var geht: bool = pause <= 0.0
		if bilder.size() == 2:
			Schatten.rund(self, bilder[1 if geht else 0], Vector2(0, hub), g * 0.42, 0.22)
		else:
			draw_set_transform(Vector2(0, hub), 0.0, Vector2(1.0, 0.5))
			draw_circle(Vector2.ZERO, g * 0.42, Color(0, 0, 0, 0.22))
		var huepf: float = absf(sin(uhr * 9.0)) * g * 0.25 if geht and id in ["hase", "eichhoernchen"] else 0.0
		# Wer frisst, nickt dabei und wiegt sich ein wenig
		var neigt := 0.0
		if huepf > 0.0 or geht and id in ["hase", "eichhoernchen"]:   # beim Abspringen hoch, beim Landen hinunter
			neigt = -spiegel * cos(fmod(uhr * 9.0, PI)) * 0.28
		draw_set_transform(Vector2(0, hub - huepf), neigt if geht else sin(uhr * 2.8) * 0.045, Vector2(spiegel, 1.0 if geht else 1.0 + sin(uhr * 4.3) * 0.03))
		if bilder.size() == 2:
			var b: Texture2D = bilder[1 if geht else 0]
			var m: Vector2 = b.get_size() * g / float(bilder[1].get_height())   # beide Bilder im selben Massstab
			if geht and gang != "":
				Gang.zeichne(self, gang, Rect2(-m.x / 2.0, -m.y + 1.0, m.x, m.y), schritt)
			else:
				draw_texture_rect(b, Rect2(-m.x / 2.0, -m.y + 1.0, m.x, m.y), false)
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
