extends Node2D
# Strassenbahn der Stadt (Projekt "tram", Wunsch des Nutzers 27.12.2026): Rundfahrt durch die Innenstadt mit weichen
# Kurven, Schienen, Oberleitung mit Masten und Haltestellen, an denen Leute warten. Gibt es keinen passenden Kreis aus
# Strassen, faehrt sie auf einer geraden Strasse hin und her. Alles nur Schmuck, der Platz wird gesucht (suche).

const SPUR := 0.13           # rechte Fahrspur, wie bei den Autos
const BOGEN := 0.5           # Halbmesser der Kurve in der Strassenmitte
const SCHIENE := 0.062       # Abstand jeder Schiene von der Gleismitte
const DRAHT := 69.0          # so hoch haengt der Fahrdraht (Pixel), genau am Stromabnehmer
const MASS := 150.0 / 384.0
const TEMPO := 1.0           # Kacheln in der Sekunde
const HALT := 4.0            # Sekunden an der Haltestelle
const VORN := 1.27           # Kacheln vom Gelenk bis zur Spitze und bis zum Ende
const HINTEN := 1.05
# Je Bild: Spalte des Gelenks, Spitze, Ende, Hoehe der Gleismitte am Gelenk, Steigung der Gleismitte
const BILD_V := [169.0, 384.0, 0.0, 166.0, 0.5]
const BILD_H := [204.0, 384.0, 0.0, 212.0, -0.5]
const V := preload("res://assets/verkehr/strassenbahn_v.png")
const H := preload("res://assets/verkehr/strassenbahn_h.png")
const LEUTE := {"mensch_einkauf": 35.0, "mensch_opa": 34.0, "mensch_schulkind": 28.0, "mensch_studentin": 35.0, "mensch_buero": 36.0}

# Ein Stueck, das selbst sagt, wie es gezeichnet wird; eigene Knoten, damit Haeuser davor und dahinter stimmen
class Stueck extends Node2D:
	var mal: Callable
	var hoehe := 0.0
	var st = preload("res://scripts/Strich.gd").new()   # alle Striche auf einmal
	func _draw() -> void:
		draw_set_transform(Vector2(0, hoehe))
		mal.call(self)
		st.zeichne(self)

var welt
var ring := false            # Rundfahrt oder hin und her
var kacheln: Array = []      # Strassenfelder der Strecke
var kurve := Curve2D.new()   # Gleismitte in Kacheln
var lang := 0.0
var halte: Array = []        # {ort, aus, s, leute, knoten}
var _teil := -1.0
var _haeuser: Array = []
var _fest: Array = []
var _wagen: Array = []       # Stuecke der vorderen, dann der hinteren Haelfte
var _s := 3.0                # wo das Gelenk ist
var _dir := 1.0
var _steht := 0.0
var _wartet := 0.0
var _naechster := 0
var _nachschub := 0.0

func _init(w = null) -> void:
	welt = w
	y_sort_enabled = true

# ---- Strecke suchen ----

static func fahrbar(w, k: Vector2i, durch_sperre: bool = false) -> bool:
	return w.strassen.has(k) and str(w.strassen[k]) in ["true", "pflaster"] and (durch_sperre or not w.sperren.has(k)) and w.boden.get(k, "gras") != "wasser" and (w.bahn == null or k.x != w.bahn.spalte)

func _lauf(k: Vector2i, d: Vector2i) -> int:   # so viele Felder geht es geradeaus weiter
	var n := 0
	while n < 24 and fahrbar(welt, k + d) and welt.verbunden(k, d):
		k += d
		n += 1
	return n

func passt_noch() -> bool:
	return not kacheln.is_empty() and kacheln.all(func(k): return fahrbar(welt, k, _durch))

# Der innere Ring (Wunsch des Nutzers 29.12.2026): die kuerzeste Runde, die Rathaus, Universitaet und Unipark
# umschliesst, auch um Ecken. Geht das nicht, bleibt der Park draussen. Gibt es eine Gasse zwischen Rathaus und
# Alter Schule, faehrt sie dort durch und die Schule bleibt ausserhalb. Jedes Mal, wenn der Weg oestlich eines der beiden seine Reihe kreuzt, wechselt dessen Seite; umschlossen ist
# es, wenn das am Ende ungerade oft war. Geht es nur durch eine Strassensperre, darf die Bahn dort durch.
const RICHTUNG := [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 0)]
const ECKE_KOSTET := 3
const UMWEG := 12            # so viel teurer darf die Runde durch die Gasse sein
const LAENGSTE := 110         # laenger soll keine Runde sein
var _durch := false           # die Bahn faehrt durch eine Strassensperre

func _runde(um: Array, aus: Array) -> Array:
	if um.size() < 2:
		return []
	for durch in [false, true]:
		var kurz: Array = _beste_runde(um, [], durch)
		if not kurz.is_empty():
			var schoen: Array = _beste_runde(um, aus, durch) if not aus.is_empty() else []
			_durch = durch
			return schoen[1] if not schoen.is_empty() and schoen[0] <= kurz[0] + UMWEG else kurz[1]
	return _runde(um.slice(0, -1), aus)

func _beste_runde(um: Array, aus: Array, durch: bool) -> Array:   # [Preis, Felder]
	var beste: Array = []
	for x in range(int(um[0].x) + 1, int(um[0].x) + 20):   # hinauf geht es rechts vom Rathaus, so passt es zur Einbahn der Allee
		var start := Vector2i(x, int(um[0].y) + 1)
		if fahrbar(welt, start, durch) and fahrbar(welt, start + RICHTUNG[0], durch):
			var e: Array = _kuerzeste(start, um + aus, um.size(), durch, beste[0] if not beste.is_empty() else LAENGSTE)
			if not e.is_empty():
				beste = e
	return beste

# Um die ersten "drin" Punkte geht es herum, die uebrigen bleiben draussen
func _kuerzeste(start: Vector2i, um: Array, drin: int, durch: bool, hoechstens: int) -> Array:   # [Preis, Felder]
	var voll: int = (1 << drin) - 1
	var anfang := [start, 0, 0]
	var preis := {anfang: 0}
	var her := {}
	var eimer: Array = [[anfang]]   # nach Preis
	var geht := {}
	var n := 0
	while n < eimer.size() and n < hoechstens:
		for z in eimer[n]:
			if int(preis[z]) != n:
				continue
			if n > 0 and z[0] == start and z[2] == voll and z[1] == 0:
				var l: Array = []
				var v = her[z]
				while v != null:
					l.push_front(v[0])
					v = her.get(v)
				var einmal := {}
				for k in l:
					einmal[k] = true
				return [n, l] if einmal.size() == l.size() else []
			for r in 4:
				if n == 0 and r != 0 or absi(r - int(z[1])) == 2:   # nicht umdrehen
					continue
				var d: Vector2i = RICHTUNG[r]
				var k: Vector2i = z[0] + d
				if Vector2(k).distance_to(um[0]) > 26.0:
					continue
				var kante := [z[0], r]
				if not geht.has(kante):
					geht[kante] = fahrbar(welt, k, durch) and welt.verbunden(z[0], d) and not welt.gegen_einbahn(z[0], d)
				if not geht[kante]:
					continue
				var seite: int = z[2]
				if d.x == 0:
					for i in um.size():
						if k.x > um[i].x and mini(k.y, z[0].y) == int(um[i].y):
							seite ^= 1 << i
				var neu := [k, r, seite]
				var p: int = n + 1 + (0 if r == int(z[1]) else ECKE_KOSTET)
				if p < int(preis.get(neu, 1 << 20)):
					preis[neu] = p
					her[neu] = z
					while eimer.size() <= p:
						eimer.append([])
					eimer[p].append(neu)
		n += 1
	return []

# Gleis in der rechten Spur rund um die Felder der Runde
func _runde_legen() -> void:
	var n: int = kacheln.size()
	for i in n:
		var hin: Vector2 = Vector2(kacheln[i] - kacheln[(i - 1 + n) % n])
		var weg: Vector2 = Vector2(kacheln[(i + 1) % n] - kacheln[i])
		if hin == weg:
			continue
		var m: Vector2 = Vector2(kacheln[i]) + Vector2(0.5, 0.5) - hin * BOGEN + weg * BOGEN   # Mitte des Bogens
		for j in 13:
			var w: float = PI / 2.0 * j / 12.0
			kurve.add_point(m + (hin * sin(w) - weg * cos(w)) * (BOGEN - SPUR * signf(hin.cross(weg))))   # nach links aussen herum
	kurve.add_point(kurve.get_point_position(0))

# mitte = Rathaus, um = Mitten von Rathaus, Universitaet und Unipark
func suche(mitte: Vector2, um: Array = [], aus: Array = []) -> void:
	_durch = false
	kurve = Curve2D.new()
	kurve.bake_interval = 0.05
	kacheln = _runde(um, aus)
	ring = not kacheln.is_empty()
	if ring:
		_runde_legen()
	else:
		_suche_sonst(mitte)
	lang = kurve.get_baked_length()
	_teil = -1.0
	_s = 3.0
	_dir = 1.0

# Kein solcher Ring: irgendein Rechteck aus Strassen nah am Rathaus, sonst gerade hin und her
func _suche_sonst(mitte: Vector2) -> void:
	var r := {}
	var u := {}
	for k in welt.strassen:
		if Vector2(k).distance_to(mitte) < 26.0 and fahrbar(welt, k):   # nur rund um die Innenstadt
			r[k] = _lauf(k, Vector2i(1, 0))
			u[k] = _lauf(k, Vector2i(0, 1))
	var wert := -1e9
	var ecke := Rect2i()
	for a in r:
		for b in range(5, int(r[a]) + 1):
			for h in range(5, mini(int(u[a]), int(u.get(a + Vector2i(b, 0), 0))) + 1):
				if welt.gegen_einbahn(a + Vector2i(0, h), Vector2i(1, 0)) or welt.gegen_einbahn(a + Vector2i(b, 0), Vector2i(-1, 0)):   # nie gegen die Einbahn der Hauptstrasse
					continue
				if int(r.get(a + Vector2i(0, h), 0)) < b or 2 * (b + h) > 64:
					continue
				var v: float = -absf(2.0 * (b + h) - 42.0) * 0.35 - (Vector2(a) + Vector2(b, h) / 2.0).distance_to(mitte)
				if v > wert:
					wert = v
					ecke = Rect2i(a, Vector2i(b, h))
	ring = wert > -1e8
	if ring:
		var e: Array = [ecke.position, ecke.position + Vector2i(0, ecke.size.y), ecke.end, ecke.position + Vector2i(ecke.size.x, 0)]
		for i in 4:
			var d: Vector2i = (Vector2i(e[(i + 1) % 4]) - Vector2i(e[i])).sign()
			var k: Vector2i = e[i]
			while k != e[(i + 1) % 4]:
				kacheln.append(k)
				k += d
		_runde_legen()
	else:
		var beste: Array = []
		for dir in [Vector2i(1, 0), Vector2i(0, 1)]:
			for k in r:
				var n: int = mini(17, int(r[k] if dir.x == 1 else u[k]))
				var v: float = n * 2.0 - (Vector2(k) + Vector2(dir) * n / 2.0).distance_to(mitte)
				if n >= 4 and v > wert:
					wert = v
					beste = range(n + 1).map(func(i): return k + dir * i)
		kacheln = beste
		if not kacheln.is_empty():
			kurve.add_point(Vector2(kacheln[0]) + Vector2(0.5, 0.5))
			kurve.add_point(Vector2(kacheln[-1]) + Vector2(0.5, 0.5))

# ---- Bauen: zuerst wachsen die Schienen, dann Masten und Fahrdraht, dann die Haltestellen; am Ende faehrt die Bahn ----

func setze(teil: float, belegt: Dictionary) -> void:
	for n in _fest + _wagen:
		n.queue_free()
	_fest = []
	_wagen = []
	halte = []
	_teil = teil
	if kacheln.is_empty():
		return
	_haeuser = welt.haus_grenzen()
	_schienen(lang * minf(1.0, teil / 0.7))
	_leitung(lang * clampf((teil - 0.4) / 0.5, 0.0, 1.0))
	if teil >= 0.8:
		_haltestellen(belegt)
	if teil >= 1.0:
		for i in 2 * STUECKE:
			var w := _stueck(Vector2.ZERO, func(c): _zeichne_wagen(c, i))
			_fest.erase(w)
			_wagen.append(w)
		_naechster = _halt_nach(_s)
		_stelle_wagen()

func _stueck(kachel: Vector2, mal: Callable, am_boden: bool = false) -> Stueck:
	var n := Stueck.new()
	n.mal = mal
	n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if not am_boden:
		_ort(n, kachel)
	add_child(n)
	_fest.append(n)
	return n

func _ort(n: Stueck, kachel: Vector2) -> void:
	var o: Vector2 = welt.iso(kachel)
	var y: float = welt.verkehr.vor_haeusern_y(kachel, o.x, o.y, _haeuser, 48.0) if welt.verkehr != null else o.y
	n.position = Vector2(o.x, y)
	n.hoehe = o.y - y
	n.queue_redraw()

func punkt(s: float) -> Vector2:
	return kurve.sample_baked(fposmod(s, lang) if ring else clampf(s, 0.0, lang))

func _rechts(s: float) -> Vector2:
	var d: Vector2 = (punkt(s + 0.05) - punkt(s - 0.05)).normalized()
	return Vector2(-d.y, d.x)

func _schienen(bis: float) -> void:
	var links := PackedVector2Array()
	var rechts := PackedVector2Array()
	var bett := PackedVector2Array()
	var rand := PackedVector2Array()
	var n: int = maxi(2, int(bis / 0.12))
	for i in n + 1:
		var s: float = minf(bis * i / n, lang - 0.001 if ring and i < n else lang)
		if ring and i == n and bis >= lang:
			s = 0.0
		var p: Vector2 = punkt(s)
		var q: Vector2 = _rechts(s if ring else clampf(s, 0.06, lang - 0.06))
		links.append(welt.iso(p - q * SCHIENE))
		rechts.append(welt.iso(p + q * SCHIENE))
		bett.append(welt.iso(p - q * SCHIENE * 1.7))
		rand.append(welt.iso(p + q * SCHIENE * 1.7))
	_stueck(Vector2.ZERO, func(c):
		for i in bett.size() - 1:   # helles Pflaster zwischen den Schienen
			c.st.flaeche(PackedVector2Array([bett[i], bett[i + 1], rand[i + 1], rand[i]]), Color(0.62, 0.58, 0.51))
		for l in [links, rechts]:
			c.st.zug(l, Color(0.2, 0.19, 0.19), 4.0, true)
			c.st.zug(l, Color(0.84, 0.86, 0.9), 1.8, true)
	, true)

func _leitung(bis: float) -> void:
	if bis <= 0.0:
		return
	var n: int = maxi(1, int(ceil(bis)))
	var letzter := -9
	for i in n:
		var a: float = bis * i / n
		var b: float = bis * (i + 1) / n
		var mitte: Vector2 = punkt((a + b) / 2.0)
		var o: Vector2 = welt.iso(mitte)
		var draht := PackedVector2Array()
		for j in 7:
			draht.append(welt.iso(punkt(lerpf(a, b, j / 6.0) if ring else lerpf(a, b, j / 6.0))) - o - Vector2(0, DRAHT))
		_stueck(mitte, func(c): c.st.zug(draht, Color(0.13, 0.13, 0.15), 1.6, true))
		if i - letzter < 3 or _kreuzung(Vector2i(punkt(a).floor())):
			continue
		letzter = i
		var q: Vector2 = _rechts(a if ring else clampf(a, 0.06, lang - 0.06))
		var p: Vector2 = punkt(a)
		var fuss: Vector2 = p + q * (0.44 - (SPUR if ring else 0.0))
		var arm: Vector2 = welt.iso(p) - welt.iso(fuss) - Vector2(0, DRAHT)
		_stueck(fuss, func(c):
			c.st.kreis(Vector2.ZERO, 3.4, Color(0.2, 0.22, 0.22))
			c.st.linie(Vector2.ZERO, Vector2(0, -DRAHT - 9), Color(0.2, 0.28, 0.25), 3.0, true)
			c.st.linie(Vector2(0, -DRAHT - 1), arm + arm.direction_to(Vector2(0, -DRAHT)) * -4.0, Color(0.2, 0.28, 0.25), 2.0, true)
			c.st.linie(Vector2(0, -DRAHT - 9), arm, Color(0.2, 0.28, 0.25), 1.2, true)
			c.st.kreis(arm, 1.8, Color(0.75, 0.4, 0.2)))

func _kreuzung(k: Vector2i) -> bool:
	return welt.verkehr != null and welt.verkehr.strassen_arme(k).size() != 2

# ---- Haltestellen: auf jeder Seite eine, wo man sie gut sieht ----

func _haltestellen(belegt: Dictionary) -> void:
	for seite in (4 if ring else 3):
		var bester := -1.0
		var note := INF
		for i in kacheln.size():
			var s: float = kurve.get_closest_offset(Vector2(kacheln[i]) + Vector2(0.5, 0.5))
			var q: Vector2 = _rechts(s) if s > 0.1 and s < lang - 0.1 else Vector2.ZERO
			var aus := Vector2i(q.round())
			var k: Vector2i = kacheln[i]
			if q == Vector2.ZERO or absf(absf(q.x) + absf(q.y) - 1.0) > 0.02 or _kreuzung(k) or welt.strassen.has(k + aus) or halte.any(func(x): return absf(x.s - s) < 4.0):
				continue
			if ring and seite != [Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1)].find(aus):
				continue
			var soll: float = lang * (seite + 0.5) / 3.0
			var v: float = absf(s - soll) if not ring else 0.0
			if ring:   # moeglichst weit weg von den Ecken
				var frei := INF
				for j in 4:
					var ab: float = absf(s - kurve.get_closest_offset(kurve.get_point_position(j * 13 + 6)))
					frei = minf(frei, minf(ab, lang - ab))
				if frei < 1.8:
					continue
				v = -frei * 0.5
			if welt.wege.has(k + aus):
				v += 6.0
			if welt.land.any(func(l): return l[1] == k + aus or l[1] == k + aus + Vector2i(1, 0) or l[1] == k + aus + Vector2i(0, 1)):   # Baum davor
				v += 3.0
			for j in range(1, 4):   # ein Haus davor wuerde sie verdecken
				if belegt.has(k + aus + Vector2i(j, j)) or belegt.has(k + Vector2i(j, j)):
					v += 8.0 / j
			if v < note:
				note = v
				bester = s
		if bester < 0.0:
			continue
		var q: Vector2 = _rechts(bester)
		var d := Vector2(q.y, -q.x)
		var h := {"s": bester, "leute": [], "aus": q, "d": d}
		var ort: Vector2 = punkt(bester) + q * (0.42 - (SPUR if ring else 0.0))
		h["knoten"] = _stueck(ort, func(c): _zeichne_halt(c, h))
		var schub: float = 26.0 * signf(q.x + q.y)   # hinter der Bahn ganz dahinter, davor ganz davor, auch mit den langen Enden
		h["knoten"].position.y += schub
		h["knoten"].hoehe -= schub
		halte.append(h)
		for i in randi_range(1, 3):
			_neuer_gast(h)
	halte.sort_custom(func(a, b): return a.s < b.s)

func _neuer_gast(h: Dictionary) -> void:
	var frei: Array = [-0.3, -0.05, 0.22].filter(func(x): return not h.leute.any(func(l): return l[1] == x))
	if not frei.is_empty():
		h.leute.append([LEUTE.keys().pick_random(), frei.pick_random(), randf() < 0.5, 0.0])

func _zeichne_halt(c: Stueck, h: Dictionary) -> void:
	var iso := func(laengs: float, quer: float, hoch: float = 0.0) -> Vector2:
		var v: Vector2 = h.d * laengs + h.aus * quer
		return Vector2((v.x - v.y) * 64.0, (v.x + v.y) * 32.0 - hoch)
	# Bahnsteig
	var kante := PackedVector2Array([iso.call(-0.62, -0.09), iso.call(0.62, -0.09), iso.call(0.62, 0.1), iso.call(-0.62, 0.1)])
	c.st.flaeche(kante, Color(0.45, 0.44, 0.42))
	var oben := PackedVector2Array()
	for p in kante:
		oben.append(p - Vector2(0, 3))
	c.st.flaeche(oben, Color(0.76, 0.74, 0.69))
	c.st.linie(iso.call(-0.62, -0.075, 3.0), iso.call(0.62, -0.075, 3.0), Color(0.97, 0.95, 0.9), 1.6)
	var hinten: bool = h.aus.x + h.aus.y < 0.0   # das Wartehaus steht hinter den Leuten, sonst davor und durchsichtig
	if hinten:
		_wartehaus(c, iso)
	var reihe: Array = h.leute.duplicate()
	reihe.sort_custom(func(a, b): return iso.call(a[1], 0.0).y < iso.call(b[1], 0.0).y)
	c.st.zeichne(c)
	for l in reihe:
		var t: Texture2D = load("res://assets/verkehr/%s_%s.png" % [l[0], "h" if h.aus.x + h.aus.y > 0.0 else "v"])
		var g: Vector2 = t.get_size() * float(LEUTE[l[0]]) / t.get_height()
		var p: Vector2 = iso.call(l[1], 0.0, 1.0)
		c.draw_set_transform(p + Vector2(0, c.hoehe), 0.0, Vector2(-1.0 if l[2] else 1.0, 1.0))
		c.draw_texture_rect(t, Rect2(-g.x / 2.0, -g.y, g.x, g.y), false, Color(1, 1, 1, l[3]))
		c.draw_set_transform(Vector2(0, c.hoehe))
	if not hinten:
		_wartehaus(c, iso)
	# Schild mit H
	var f: Vector2 = iso.call(0.55, 0.0, 3.0)
	c.st.linie(f, f - Vector2(0, 40), Color(0.3, 0.32, 0.33), 2.0)
	c.st.kreis(f - Vector2(0, 45), 8.0, Color(0.1, 0.48, 0.24))
	c.st.kreis(f - Vector2(0, 45), 6.4, Color(1.0, 0.85, 0.2))
	for x in [-2.4, 2.4]:
		c.st.linie(f + Vector2(x, -49), f + Vector2(x, -41), Color(0.1, 0.42, 0.2), 1.8)
	c.st.linie(f + Vector2(-2.4, -45), f + Vector2(2.4, -45), Color(0.1, 0.42, 0.2), 1.8)

func _wartehaus(c: Stueck, iso: Callable) -> void:
	var a := -0.42
	var b := 0.36
	c.st.flaeche(PackedVector2Array([iso.call(a, 0.09, 5.0), iso.call(b, 0.09, 5.0), iso.call(b, 0.09, 42.0), iso.call(a, 0.09, 42.0)]), Color(0.75, 0.9, 0.95, 0.28))
	for x in [a, (a + b) / 2.0, b]:
		c.st.linie(iso.call(x, 0.09, 2.0), iso.call(x, 0.09, 43.0), Color(0.2, 0.36, 0.3), 1.8)
	c.st.flaeche(PackedVector2Array([iso.call(a - 0.04, -0.06, 45.0), iso.call(b + 0.04, -0.06, 45.0), iso.call(b + 0.04, 0.11, 43.0), iso.call(a - 0.04, 0.11, 43.0)]), Color(0.26, 0.5, 0.38, 0.92))
	c.st.linie(iso.call(a - 0.04, -0.06, 45.0), iso.call(b + 0.04, -0.06, 45.0), Color(0.16, 0.33, 0.25), 1.6)

# ---- Fahren ----

func _halt_nach(s: float) -> int:
	if halte.is_empty():
		return -1
	if _dir > 0.0:
		for i in halte.size():
			if halte[i].s > s + 0.05:
				return i
		return 0 if ring else -1
	for i in range(halte.size() - 1, -1, -1):
		if halte[i].s < s - 0.05:
			return i
	return -1

func _process(delta: float) -> void:
	if _wagen.is_empty():
		return
	_gaeste(delta)
	if _steht > 0.0:
		_steht -= delta
		return
	if _besetzt() and _wartet < 6.0:   # ein Auto steht davor; nach ein paar Sekunden faehrt sie doch weiter
		_wartet += delta
		return
	if not _besetzt():
		_wartet = 0.0
	var weiter: float = delta * TEMPO
	if _naechster >= 0:
		var rest: float = (float(halte[_naechster].s) - _s) * _dir
		if ring and rest < -0.5:
			rest += lang
		weiter *= clampf(rest / 0.8, 0.25, 1.0)   # vor der Haltestelle langsamer
		if rest <= weiter:
			_s = halte[_naechster].s
			_steht = HALT
			for l in halte[_naechster].leute:
				l.append(true)   # steigt ein
			_naechster = _halt_nach(_s)
			_stelle_wagen()
			return
	_s += weiter * _dir
	if ring:
		_s = fposmod(_s, lang)
	elif (_dir > 0.0 and _s + VORN >= lang) or (_dir < 0.0 and _s - VORN <= 0.0):
		_s += _dir * (VORN - HINTEN)   # Ende der Strecke: der Fahrer wechselt die Seite
		_dir = -_dir
		_steht = HALT / 2.0
		_naechster = _halt_nach(_s)
	_stelle_wagen()

func _gaeste(delta: float) -> void:
	_nachschub -= delta
	if _nachschub <= 0.0:
		_nachschub = randf_range(4.0, 9.0)
		var h: Dictionary = halte.pick_random() if not halte.is_empty() else {}
		if not h.is_empty():
			_neuer_gast(h)
	for h in halte:
		var neu := false
		for l in h.leute.duplicate():
			var ziel: float = 0.0 if l.size() > 4 else 1.0
			if l[3] != ziel:
				l[3] = move_toward(l[3], ziel, delta * 0.8)
				neu = true
			elif ziel == 0.0:
				h.leute.erase(l)
		if neu:
			h.knoten.queue_redraw()

func _stelle_wagen() -> void:
	for n in _wagen.size():
		_ort(_wagen[n], punkt(_mitte(n)))

# Kurze Stuecke, jedes fuer sich einsortiert: sonst schauen Bahnsteig und Baeume neben der langen Bahn durch (29.12.2026)
const STUECKE := 3   # je Wagenhaelfte
func _mitte(n: int) -> float:
	var weit: float = (n % STUECKE + 0.5) / STUECKE
	return _s + _dir * (VORN * weit if n < STUECKE else -HINTEN * weit)

# Jede Haelfte liegt fuer sich auf dem Gleis, das Gelenk dazwischen: so biegt sich die Bahn in der Kurve
func _zeichne_wagen(c: Stueck, n: int) -> void:
	var i: int = n / STUECKE   # 0 = vordere Haelfte, 1 = hintere
	var a0: float = float(n % STUECKE) / STUECKE   # Anteil ab dem Gelenk
	var a1: float = a0 + 1.0 / STUECKE
	var l: float = VORN if i == 0 else HINTEN
	var gelenk: Vector2 = welt.iso(punkt(_s))
	var ende: Vector2 = welt.iso(punkt(_s + _dir * (l if i == 0 else -l)))
	var v: Vector2 = (ende - gelenk) if i == 0 else (gelenk - ende)   # Fahrtrichtung auf dem Schirm
	var o: Vector2 = welt.iso(punkt(_mitte(n)))
	var j: Vector2 = gelenk - o
	var vorne: bool = v.y > 0.0
	var b: Array = BILD_V if vorne else BILD_H
	var px: float = absf(float(b[1 + i]) - float(b[0]))
	var breit: float = v.x / px
	breit = (-1.0 if breit < 0.0 else 1.0) * maxf(absf(breit), MASS * 0.42)   # genau von vorn nie duenner als der Wagen
	var hinab: float = clampf(v.y / px, -MASS * 0.62, MASS * 0.62)
	c.draw_line(j.lerp(ende - o, a0), j.lerp(ende - o, a1), Color(0, 0, 0, 0.28), 17.0)
	var basis := Transform2D(Vector2(breit, hinab - float(b[4]) * MASS), Vector2(0, MASS), Vector2.ZERO)
	basis.origin = j - basis * Vector2(b[0], b[3])
	c.draw_set_transform_matrix(Transform2D(0.0, Vector2(0, c.hoehe)) * basis)
	var t: Texture2D = V if vorne else H
	var aussen: float = float(t.get_width()) if i == 0 else 0.0
	var x0: float = roundf(lerpf(float(b[0]), aussen, a0))
	var x1: float = roundf(lerpf(float(b[0]), aussen, a1))
	var von: float = maxf(0.0, minf(x0, x1) - (2.0 if n % STUECKE == 0 and i == 0 else 0.0))
	var bis: float = maxf(x0, x1) + (2.0 if n % STUECKE == 0 and i == 1 else 0.0)
	var r := Rect2(von, 0, bis - von, t.get_height())
	c.draw_texture_rect_region(t, r, r)

# ---- Autos und Bahn nehmen Ruecksicht ----

func _punkt_auto(t) -> Vector2:
	var d := Vector2(t.nach - t.von)
	return Vector2(t.von) + Vector2(0.5, 0.5) + d * t.anteil + Vector2(-d.y, d.x) * SPUR

# Steht oder faehrt die Bahn gleich vor diesem Auto?
func im_weg(t) -> bool:
	if _wagen.is_empty():
		return false
	var p: Vector2 = _punkt_auto(t)
	if p.distance_squared_to(punkt(_s)) > 9.0:
		return false
	var d := Vector2(t.nach - t.von).normalized()
	var weit: float = t.laenge() / 2.0 + 0.25
	var x: float = -HINTEN
	while x <= VORN:
		var rel: Vector2 = punkt(_s + _dir * x) - p
		var vor: float = rel.dot(d)
		if vor > 0.05 and vor < weit and absf(rel.dot(Vector2(-d.y, d.x))) < 0.18:
			return true
		x += 0.25
	return false

func _besetzt() -> bool:
	if welt.verkehr == null:
		return false
	var p: Vector2 = punkt(_s + _dir * VORN)
	var d: Vector2 = (p - punkt(_s + _dir * (VORN - 0.2))).normalized()
	for t in welt.verkehr._teile:
		if t.art in t.FAHRZEUGE and t.visible:
			var rel: Vector2 = _punkt_auto(t) - p
			var vor: float = rel.dot(d)
			if vor > 0.0 and vor < t.laenge() / 2.0 + 0.25 and absf(rel.dot(Vector2(-d.y, d.x))) < 0.18:
				return true
	return false
