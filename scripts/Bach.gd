extends RefCounted
# Max' Bach (Wunsch des Nutzers 29.12.2026): In "Stadt planen" malt man ihn wie einen Weg. Er ist so breit wie der Auslauf am
# Pumpspeicher-Kraftwerk und schliesst dort und am Fluss an. Kommt eine Strasse, ein Weg oder ein Gleis darueber, liegt dort
# von selbst eine kleine Bruecke. Nur Schmuck, das Wasser faerbt sich wie der Fluss (WASSER_MARKE).
# Bilder nach docs/bach_bogen.md, ohne Bild gezeichnet: assets/boden/bachufer.png und steg.png (von oben),
# assets/verkehr/gelaender_<stein|stahl|holz>.png (von vorne, unter der Fahrbahn der offene Bogen).

const WASSER := 0.36       # halbe Breite des Wassers in Kacheln, wie im Bild pumpspeicher_1
const UFER := 0.45         # halbe Breite mit Ufer
const STEG := 0.3          # halbe Breite der Holzstege
const AUSLAUF := {"pumpspeicher": Vector2(1.85, 4.0)}   # Bild -> Mitte des Auslaufs, von der hinteren Ecke des Grundstuecks aus
const SEITEN := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const HOCH := {"stein": 13.0, "stahl": 15.0, "holz": 15.0}
const TIEF := 9.0          # so weit reicht die Bruecke vorne zum Wasser hinunter

var welt
var auslaeufe: Dictionary = {}   # Gebaeude -> Mitte des Auslaufs
var _gelaender: Array = []
var _stand: Array = []
var _bilder: Dictionary = {}

func _init(w) -> void:
	welt = w

func muendung(oid: String, kachel: Vector2i, groesse: int, bild_id: String) -> void:
	var neu = Vector2(kachel) + AUSLAUF[bild_id] if AUSLAUF.has(bild_id) and groesse == 4 else null
	if auslaeufe.get(oid) != neu:
		if neu == null:
			auslaeufe.erase(oid)
		else:
			auslaeufe[oid] = neu
		welt.queue_redraw()

func _bild(pfad: String) -> Texture2D:
	if not _bilder.has(pfad):
		_bilder[pfad] = load(pfad) if ResourceLoader.exists(pfad) else null
	return _bilder[pfad]

# --- Wasser und Ufer ---
# Nachbarn im Bach, wenn er hier einfach durchlaeuft (kein Ende, keine Muendung, keine Bruecke)
func _durch(k: Vector2i) -> Array:
	if welt.strassen.has(k) or welt.schienen.has(k) or welt.wege.has(k) or welt.radwege.has(k):
		return []
	var l: Array = SEITEN.filter(func(n): return welt.bach.has(k + n))
	return l if l.size() == 2 and not SEITEN.any(func(n): return welt.boden.get(k + n, "gras") == "wasser") else []

# Wo der Bach von einer Kachel in die naechste laeuft: der Mittelwert ueber ein paar Kacheln, so werden aus Ecken weiche Schlingen.
# Beide Kacheln rechnen denselben Punkt aus. [Punkt, Richtung hinaus]
func _uebergang(k: Vector2i, n: Vector2i) -> Array:
	var hier: Array = [k]
	var dort: Array = [k + n]
	for l in [hier, dort]:
		var vor: Vector2i = dort[0] if l == hier else k
		while l.size() < 3:
			var nb: Array = _durch(l[-1])
			if nb.is_empty():
				break
			var t: Vector2i = l[-1] + (nb[0] if l[-1] + nb[0] != vor else nb[1])
			vor = l[-1]
			l.append(t)
	var bis: int = mini(hier.size(), dort.size())
	if bis < 2:
		return [Vector2(k) + Vector2(0.5, 0.5) + Vector2(n) * 0.5, Vector2(n)]
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	var g := 0.0
	for i in bis:
		var w: float = [1.0, 0.75, 0.4][i]
		a += Vector2(hier[i]) * w
		b += Vector2(dort[i]) * w
		g += w
	return [((a + b) / (2.0 * g) + Vector2(0.5, 0.5)).snapped(Vector2(0.001, 0.001)), (b - a).normalized()]

# Enden des Bachs auf dieser Kachel: [Punkt am Rand, Richtung hinaus]
func _enden(k: Vector2i) -> Array:
	var m := Vector2(k) + Vector2(0.5, 0.5)
	var l: Array = []
	for n in SEITEN:
		if welt.bach.has(k + n):
			if not (welt.strassen.has(k) and welt.strassen.has(k + n) and welt.verbunden(k, n)):   # laengs unter der Strasse sieht man ihn nicht
				l.append(_uebergang(k, n))
		elif welt.boden.get(k + n, "gras") == "wasser":
			l.append([m + Vector2(n) * 0.72, Vector2(n)])
	for a in auslaeufe.values():
		if absf(a.x - m.x) < 0.9 and absf(a.y - (m.y - 0.5)) < 0.1 and not (absf(a.x - m.x) > 0.5 and welt.bach.has(k + Vector2i(signi(roundi((a.x - m.x) * 2.0)), 0))):
			l = l.filter(func(e): return e[1] != Vector2(0, -1))
			l.append([a - Vector2(0, 0.12), Vector2(0, -1)])
	return l

# Wo die Mitte des Bachs laeuft: Listen von Punkten
func _laeufe(k: Vector2i) -> Array:
	var m := Vector2(k) + Vector2(0.5, 0.5)
	var e: Array = _enden(k)
	if e.size() == 2:
		var l: Array = []
		var griff: float = (e[0][0] as Vector2).distance_to(e[1][0]) * 0.38
		for i in 17:
			l.append(e[0][0].bezier_interpolate(e[0][0] - e[0][1] * griff, e[1][0] - e[1][1] * griff, e[1][0], i / 16.0))
		return [l]
	return e.map(func(x):
		var l: Array = []
		for i in 9:
			l.append(m.lerp(x[0], i / 8.0))
		return l)

# Unruhiger Rand, fest je Stelle, damit benachbarte Kacheln zusammenpassen und nichts flackert
func _zack(p: Vector2, was: int) -> float:
	return float(posmod(hash(Vector3i(roundi(p.x * 80.0), roundi(p.y * 80.0), was)), 100)) / 100.0 - 0.5

# Mal breiter, mal schmaler
func _weite(p: Vector2) -> float:
	return 1.0 + 0.12 * sin(p.x * 1.9 + p.y * 1.1) + 0.08 * sin(p.y * 2.7 - p.x * 0.8)

# enden: Richtungen am Anfang und am Schluss, damit die Kacheln ohne Spalt aneinander passen
func _band(l: Array, enden: Array, halb: float, unruhe: float, was: int, farbe: Color, tex: Texture2D) -> void:
	var vor: Array = []
	for i in l.size():
		var r: Vector2 = (l[mini(i + 1, l.size() - 1)] - l[maxi(i - 1, 0)]).normalized()
		if i == 0 or i == l.size() - 1:
			r = enden[0 if i == 0 else 1]
		var q := Vector2(-r.y, r.x)
		if q.x + q.y < -0.001 or (q.x + q.y < 0.001 and q.x < 0.0):   # auf jeder Kachel dieselbe Seite, auch genau schraeg
			q = -q
		var hier: float = halb * _weite(l[i])
		var jetzt: Array = [l[i] + q * (hier + _zack(l[i], was) * unruhe), l[i] - q * (hier + _zack(l[i], was + 1) * unruhe)]
		if not vor.is_empty():
			_flaeche([vor[0], jetzt[0], jetzt[1], vor[1]], farbe, tex)
		vor = jetzt

func _flaeche(ecken: Array, farbe: Color, tex: Texture2D) -> void:
	var punkte := PackedVector2Array()
	var uvs := PackedVector2Array()
	for e in ecken:
		punkte.append(welt.iso(e))
		uvs.append(e / welt.TEXTUR_KACHELN)
	welt._form(punkte, farbe, uvs, tex)

func _runde(m: Vector2, halb: float, unruhe: float, was: int, farbe: Color, tex: Texture2D) -> void:
	var ecken: Array = []
	for i in 20:
		var r := Vector2.from_angle(TAU * i / 20.0)
		ecken.append(m + r * (halb + _zack(m + r, was) * unruhe))
	_flaeche(ecken, farbe, tex)

# In _draw der Karte: nach der Wiese, vor den Strassen
func zeichne() -> void:
	if welt.bach.is_empty():
		return
	var ufer: Texture2D = _bild("res://assets/boden/bachufer.png")
	var wasser: Texture2D = welt._texturen.get("wasser")
	var laeufe: Dictionary = {}
	for k in welt.bach:
		laeufe[k] = _laeufe(k)
	var richtung: Dictionary = {}
	for k in laeufe:
		var e: Array = _enden(k)
		richtung[k] = [[-e[0][1], e[1][1]]] if e.size() == 2 else e.map(func(x): return [x[1], x[1]])
	_verlauf = laeufe
	# Gras am Rand, Ufer, Sandbaenke, feuchter dunkler Saum, Wasser
	for s in [[UFER + 0.05, 0.10, 1, Color(0.30, 0.42, 0.20, 0.4), null], [UFER, 0.07, 3, Color.WHITE if ufer != null else Color(0.55, 0.47, 0.33), ufer],
			[WASSER + 0.035, 0.05, 5, Color(0.27, 0.24, 0.17, 0.65), null], [WASSER, 0.05, 5, welt.WASSER_MARKE if wasser != null else welt.BODEN_FARBE["wasser"], wasser]]:
		for k in laeufe:
			for i in laeufe[k].size():
				_band(laeufe[k][i], richtung[k][i], s[0], s[1], s[2], s[3], s[4])
			if laeufe[k].size() != 1 or _enden(k).size() == 1:   # Quelle, Ende oder Zusammenfluss
				_runde(Vector2(k) + Vector2(0.5, 0.5), s[0], s[1], s[2], s[3], s[4])
		if s[2] == 3:
			_sandbaenke(laeufe)
		welt._stapel_zeichnen()
	for k in laeufe:   # Steine und Schilf
		if not welt.strassen.has(k):
			for l in laeufe[k]:
				_schmuck(l)
	welt._stapel_zeichnen()

# Sand an der Innenseite der Schlingen, wie in der Natur, und hie und da an geraden Stellen
func _sandbaenke(laeufe: Dictionary) -> void:
	var tex: Texture2D = welt._texturen.get("sand")
	var baenke: Array = []
	for k in laeufe:
		if laeufe[k].size() != 1 or welt.strassen.has(k):
			continue
		var l: Array = laeufe[k][0]
		var a: Vector2 = (l[1] - l[0]).normalized()
		var bogen: float = a.cross((l[-1] - l[-2]).normalized())
		var mitte: Vector2 = l[l.size() / 2]
		if absf(bogen) < 0.3 and _zack(mitte, 31) < 0.22:
			continue
		var laengs: Vector2 = (l[-1] - l[0]).normalized()
		var seite: float = signf(bogen) if absf(bogen) >= 0.3 else (1.0 if _zack(mitte, 32) > 0.0 else -1.0)
		baenke.append([mitte + Vector2(-laengs.y, laengs.x) * seite * (0.33 + 0.08 * _zack(mitte, 33)), laengs])
	for ring in [[1.28, 0.3], [1.12, 0.5], [0.95, 1.0]]:   # weicher Rand
		for b in baenke:
			var ecken: Array = []
			for i in 18:
				var w := Vector2.from_angle(TAU * i / 18.0)
				ecken.append(b[0] + (b[1] * w.x * 0.62 + Vector2(-b[1].y, b[1].x) * w.y * 0.36) * (ring[0] + 0.22 * _zack(b[0] + w, 34)))
			_flaeche(ecken, Color(0.93, 0.84, 0.64, ring[1]) if tex == null else Color(1, 1, 1, ring[1]), tex)

# --- Gras und Blumen am Ufer ---
# Ein eigener Knoten mit der Farbe der Blumenbeete: am Anfang blass, mit sauberer Luft bunt. Wird nur neu gezeichnet, wenn sich etwas aendert.
var _verlauf: Dictionary = {}
var _pflanzen: Node2D = null
var _pflanzen_stand := 0

func _pflanzen_pruefen() -> void:
	var frei: Dictionary = {}
	var haus: Dictionary = {}
	for h in welt.haus_flaechen.values():
		for x in int(h[1]):
			for y in int(h[2]):
				haus[(h[0] as Vector2i) + Vector2i(x, y)] = true
	for k in welt.bach:
		for x in range(-1, 2):
			for y in range(-1, 2):
				var t: Vector2i = k + Vector2i(x, y)
				if not frei.has(t):
					frei[t] = welt.boden.get(t, "gras") == "gras" and not (welt.strassen.has(t) or welt.wege.has(t) or welt.radwege.has(t) or welt.schienen.has(t) or welt.orte_zu.has(t) or haus.has(t) or welt.neben_gleis(t, 1, 1) or welt._gleis_zu.has(t))
	var stand: int = hash([welt.bach.keys(), frei])
	if stand == _pflanzen_stand:
		return
	_pflanzen_stand = stand
	if _pflanzen == null:
		_pflanzen = Node2D.new()
		_pflanzen.material = welt._blumen_mat
		_pflanzen.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_pflanzen.draw.connect(_zeichne_pflanzen)
		welt._ebene.add_child(_pflanzen)
	_pflanzen.set_meta("frei", frei)
	_pflanzen.queue_redraw()

func _zeichne_pflanzen() -> void:
	var frei: Dictionary = _pflanzen.get_meta("frei")
	var orte: Array = []   # [Hoehe, Art, Punkt auf dem Schirm, Zufall]
	for k in _verlauf:
		for l in _verlauf[k]:
			for i in range(0, l.size(), 2):
				for s in [-1.0, 1.0]:
					var z: float = _zack(l[i], 41 + int(s)) + 0.5
					var r: Vector2 = (l[mini(i + 1, l.size() - 1)] - l[maxi(i - 1, 0)]).normalized()
					var p: Vector2 = l[i] + Vector2(-r.y, r.x) * s * (0.47 + 0.5 * z * z) + r * 0.06 * _zack(l[i], 47)
					if not frei.get(Vector2i(p.floor()), false) or _im_wasser(p):
						continue
					var wahl: float = _zack(l[i], 51 + int(s)) + 0.5
					# Blumen stehen in Gruppen, dazwischen nur Gras
					var gruppe: bool = sin(p.x * 1.1 + p.y * 0.6) + sin(p.y * 1.7 - p.x * 0.5) > 0.2
					orte.append([welt.iso(p).y, "bild" if gruppe and wahl > 0.86 else "blume" if gruppe and wahl > 0.35 else "gras", welt.iso(p), hash(p)])
	orte.sort_custom(func(a, b): return a[0] < b[0])
	var punkte := PackedVector2Array()
	var farben := PackedColorArray()
	var bild: Texture2D = _bild("res://assets/spiele/wildblumen.png")
	for o in orte:
		if o[1] == "bild" and bild != null:
			_pflanzen.draw_texture_rect(bild, Rect2(o[2] - Vector2(27, 26), Vector2(54, 34) * (0.8 + 0.4 * float(posmod(o[3], 10)) / 10.0)), false)
			continue
		var g: int = posmod(o[3], 1000)
		for h in 5:
			var x: float = (h - 2) * 2.0
			var spitze: Vector2 = o[2] + Vector2(x * 1.9 + (g % 5) - 2.0, -6.0 - posmod(g * (h + 3), 7))
			_dreieck(punkte, farben, o[2] + Vector2(x - 1.1, 0), o[2] + Vector2(x + 1.1, 0), spitze, Color(0.36, 0.55, 0.20) if (h + g) % 2 == 0 else Color(0.48, 0.66, 0.28))
		if o[1] == "blume":
			var farbe: Color = [Color(0.98, 0.85, 0.25), Color(0.99, 0.98, 0.95), Color(0.62, 0.45, 0.88), Color(0.92, 0.32, 0.27), Color(0.36, 0.52, 0.92)][int(o[2].x / 150.0 + o[2].y / 90.0 + g % 2) % 5]
			for b in 2 + g % 2:
				var m: Vector2 = o[2] + Vector2((b - 1) * 4.6 + g % 3, -8.5 - posmod(g / 7 + b * 5, 6))
				_dreieck(punkte, farben, m + Vector2(-0.5, 0), m + Vector2(0.5, 0), Vector2(o[2].x + b - 1.0, o[2].y), Color(0.34, 0.52, 0.2))
				for blatt in 5:
					var w: float = TAU * blatt / 5.0 + g
					_dreieck(punkte, farben, m, m + Vector2.from_angle(w - 0.55) * Vector2(3.4, 2.7), m + Vector2.from_angle(w + 0.55) * Vector2(3.4, 2.7), farbe)
				var kern := Color(0.95, 0.70, 0.15) if farbe.g < 0.8 or farbe.b > 0.9 else Color(0.62, 0.38, 0.12)
				_dreieck(punkte, farben, m + Vector2(-1.3, -0.8), m + Vector2(1.3, -0.8), m + Vector2(0, 1.3), kern)
	if not punkte.is_empty():
		RenderingServer.canvas_item_add_triangle_array(_pflanzen.get_canvas_item(), PackedInt32Array(range(punkte.size())), punkte, farben)

func _dreieck(punkte: PackedVector2Array, farben: PackedColorArray, a: Vector2, b: Vector2, c: Vector2, farbe: Color) -> void:
	punkte.append_array(PackedVector2Array([a, b, c]))
	farben.append_array(PackedColorArray([farbe, farbe, farbe]))

func _im_wasser(p: Vector2) -> bool:
	var k := Vector2i(p.floor())
	for x in range(-1, 2):
		for y in range(-1, 2):
			for l in _verlauf.get(k + Vector2i(x, y), []):
				for i in range(0, l.size(), 4):
					if p.distance_squared_to(l[i]) < 0.2:
						return true
	return false

func _schmuck(l: Array) -> void:
	for i in range(1, l.size() - 1, 2):
		var z: float = _zack(l[i], 9) + 0.5
		var r: Vector2 = (l[i + 1] - l[i - 1]).normalized()
		var s: float = 1.0 if _zack(l[i], 10) > 0.0 else -1.0
		var p: Vector2 = welt.iso(l[i] + Vector2(-r.y, r.x) * s * (WASSER + 0.03 + 0.05 * z))
		if z < 0.45:   # runder Stein
			var g: float = 3.0 + 6.0 * z
			var farbe := Color(0.60, 0.59, 0.55).darkened(0.25 * (_zack(l[i], 11) + 0.5))
			welt._form(_oval(p + Vector2(0, 1.4), g + 1.0), Color(0.16, 0.16, 0.14))
			welt._form(_oval(p, g), farbe)
			welt._form(_oval(p + Vector2(-g * 0.25, -g * 0.2), g * 0.45), farbe.lightened(0.22))
		elif z > 0.72:   # Halme
			for h in 5:
				var lehnt: float = (h - 2) * 1.7
				welt._linie(p + Vector2(h * 1.6 - 3.2, 0), p + Vector2(h * 1.6 - 3.2 + lehnt, -9.0 - 7.0 * (_zack(l[i], 12 + h) + 0.5)), Color(0.28, 0.46, 0.18) if h % 2 == 0 else Color(0.40, 0.56, 0.24), 1.5)

func _oval(m: Vector2, r: float) -> PackedVector2Array:
	var l := PackedVector2Array()
	for i in 10:
		l.append(m + Vector2.from_angle(TAU * i / 10.0) * Vector2(r, r * 0.62))
	return l

# --- Bruecken ---
# In _draw nach allen Wegen: Holzbohlen, wo ein Weg ueber den Bach geht, und die Gelaender dazu
func stege(wege: Dictionary) -> void:
	var neu: Array = []
	_linien_neu()
	for k in welt.bach:
		var m := Vector2(k) + Vector2(0.5, 0.5)
		var draussen: Array = _gleise_auf(k)   # grosses Gleis rundherum und das zweite daneben
		for g in draussen:
			var q := Vector2(-g[1].y, g[1].x)
			for s in [-1, 1]:
				neu.append(["stein", g[0] + q * s * 0.44, g[1], s])
		if not draussen.is_empty():
			continue
		if welt.strassen.has(k):
			var laengs := _achse(k, func(t, n): return welt.verbunden(t, n))
			var art: String = "stahl" if welt._modern(k) else "stein"
			var halb: float = 0.5 if welt._modern(k) else welt.STRASSE_BREITE / 2.0 + 0.05
			var quer := Vector2(laengs.y, laengs.x)
			for s in [-1, 1]:
				if not welt.strassen.has(k + Vector2i(quer) * s):   # daneben liegt die zweite Fahrbahn: kein Gelaender dazwischen
					neu.append([art, m + quer * s * halb, laengs, s])
		elif welt.schienen.has(k) or welt.bahn != null and k.x == welt.bahn.spalte:
			var laengs := Vector2(0, 1) if not welt.schienen.has(k) else _achse(k, func(t, n): return welt.schienen.has(t + n))
			for s in [-1, 1]:
				neu.append(["stein", m + Vector2(laengs.y, laengs.x) * s * 0.44, laengs, s])
		elif wege.has(k) or welt.radwege.has(k):
			var menge: Dictionary = wege if wege.has(k) else welt.radwege
			var laengs := _achse(k, func(t, n): return menge.has(t + n) or welt.strassen.has(t + n) or welt.zufahrten.has(t) and n in welt.zufahrten[t])
			_steg(m, laengs, neu)
	for st in welt.stiche:   # gerade Wege von der Mitte eines Hauses liegen manchmal zwischen zwei Kacheln
		var laengs := Vector2(0, 1) if is_equal_approx(st[0].x, st[1].x) else Vector2(1, 0)
		var a: float = minf(st[0].dot(laengs), st[1].dot(laengs))
		for i in range(floori(a), ceili(maxf(st[0].dot(laengs), st[1].dot(laengs)))):
			var m: Vector2 = laengs * (i + 0.5) + st[0] * Vector2(laengs.y, laengs.x)
			if welt.bach.has(Vector2i((m + Vector2(0.01, 0.01)).floor())) and not welt.strassen.has(Vector2i((m + Vector2(0.01, 0.01)).floor())):
				_steg(m, laengs, neu)
	welt._stapel_zeichnen()
	_pflanzen_pruefen.call_deferred()
	if neu != _stand:
		_stand = neu
		_gelaender_neu.call_deferred()

# Alle Linien der grossen Gleise und die Felder, durch die sie laufen: einmal je Zeichnen, neu nur, wenn sich das Gleis aendert
var _linien: Array = []
var _linien_zahl := 0
var _linien_feld: Dictionary = {}
func _linien_neu() -> void:
	var kr = welt.aussenring
	_linien = [] if kr == null else [kr._aussen] + kr._doppel_linien()
	var zahl: int = hash(_linien)
	if zahl == _linien_zahl:
		return
	_linien_zahl = zahl
	_linien_feld = {}
	for linie in _linien:
		for i in linie.size() - 1:
			var n: int = ceili((linie[i] as Vector2).distance_to(linie[i + 1]) / 0.05) + 1
			for j in n + 1:
				_linien_feld[Vector2i((linie[i] as Vector2).lerp(linie[i + 1], float(j) / n).floor())] = true

# Wo laeuft auf dieser Kachel ein grosses Gleis? Je Gleis [Punkt, Richtung]
func _gleise_auf(k: Vector2i) -> Array:
	var kr = welt.aussenring
	if kr == null or not _linien_feld.has(k) or welt.strassen.has(k):
		return []
	var m := Vector2(k) + Vector2(0.5, 0.5)
	var funde: Array = []
	for linie in _linien:
		var best: Array = []
		for i in linie.size() - 1:
			var a: Vector2 = linie[i]
			var ab: Vector2 = linie[i + 1] - a
			var p: Vector2 = a + ab * clampf((m - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
			if Vector2i(p.floor()) == k and (best.is_empty() or p.distance_squared_to(m) < (best[0] as Vector2).distance_squared_to(m)):
				best = [p.snapped(Vector2(0.001, 0.001)), ab.normalized()]
		if not best.is_empty() and not funde.any(func(f): return (f[0] as Vector2).distance_to(best[0]) < 0.5):
			funde.append(best)
	return funde

# In welche Richtung geht der Weg ueber den Bach? Quer zum Bach, wenn beides moeglich ist
func _achse(k: Vector2i, geht: Callable) -> Vector2:
	var x: bool = geht.call(k, Vector2i(1, 0)) or geht.call(k, Vector2i(-1, 0))
	var y: bool = geht.call(k, Vector2i(0, 1)) or geht.call(k, Vector2i(0, -1))
	if x != y:
		return Vector2(1, 0) if x else Vector2(0, 1)
	return Vector2(0, 1) if welt.bach.has(k + Vector2i(1, 0)) or welt.bach.has(k + Vector2i(-1, 0)) else Vector2(1, 0)

func _steg(m: Vector2, laengs: Vector2, neu: Array) -> void:
	var quer := Vector2(laengs.y, laengs.x)
	var tex: Texture2D = _bild("res://assets/boden/steg.png")
	for i in 10:
		var a: Vector2 = m + laengs * (i / 10.0 - 0.5) - quer * STEG
		var b: Vector2 = m + laengs * ((i + 0.9) / 10.0 - 0.5) + quer * STEG
		var holz := Color(0.60, 0.44, 0.27).darkened(0.16 * (_zack(a, 21) + 0.5))
		if tex == null:
			welt._form(PackedVector2Array([welt.iso(a), welt.iso(a + laengs * 0.1), welt.iso(a + laengs * 0.1 + quer * STEG * 2.0), welt.iso(a + quer * STEG * 2.0)]), Color(0.24, 0.17, 0.10))
			welt._form(PackedVector2Array([welt.iso(a), welt.iso(a + laengs * 0.088), welt.iso(b), welt.iso(a + quer * STEG * 2.0)]), holz)
		else:
			var c: Array = [Vector2(i / 20.0, 0), Vector2((i + 1) / 20.0, 0), Vector2((i + 1) / 20.0, 1), Vector2(i / 20.0, 1)]   # die Bohlen liegen quer zum Weg, sieben je Kachel
			welt._form(PackedVector2Array([welt.iso(a), welt.iso(a + laengs * 0.1), welt.iso(a + laengs * 0.1 + quer * STEG * 2.0), welt.iso(a + quer * STEG * 2.0)]), Color.WHITE, PackedVector2Array(c), tex)
	for s in [-1, 1]:
		neu.append(["holz", m + quer * s * STEG, laengs, s])

# Die Gelaender sind eigene Knoten: Wer ueber die Bruecke geht, ist hinter dem vorderen und vor dem hinteren
func _gelaender_neu() -> void:
	for g in _gelaender:
		if is_instance_valid(g):
			g.queue_free()
	_gelaender.clear()
	for b in _stand:
		var g := Node2D.new()
		g.position = welt.iso(b[1])
		g.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		var halb: Vector2 = welt.iso(b[1] + b[2] * 0.5) - welt.iso(b[1])
		if halb.x < 0.0:
			halb = -halb   # immer von links nach rechts
		g.draw.connect(_zeichne_gelaender.bind(g, b[0], halb, b[3] > 0))
		welt._ebene.add_child(g)
		_gelaender.append(g)

func _zeichne_gelaender(g: Node2D, art: String, halb: Vector2, vorne: bool) -> void:
	var hoch: float = HOCH[art]
	var tief: float = TIEF if vorne else 0.0
	var tex: Texture2D = _bild("res://assets/verkehr/gelaender_%s.png" % art)
	if tex != null:   # Bild: oberer Teil Gelaender, unterer Teil Bruecke mit offenem Bogen; hinten nur das Gelaender
		var v: float = 1.0 if vorne else hoch / (hoch + TIEF)
		g.draw_polygon(PackedVector2Array([-halb - Vector2(0, hoch), halb - Vector2(0, hoch), halb + Vector2(0, tief), -halb + Vector2(0, tief)]), PackedColorArray([Color.WHITE]), PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, v), Vector2(0, v)]), tex)
		return
	var dunkel := Color(0.17, 0.15, 0.13)
	var farbe: Color = {"stein": Color(0.62, 0.58, 0.51), "stahl": Color(0.66, 0.68, 0.70), "holz": Color(0.55, 0.39, 0.23)}[art]
	if vorne:   # Seite der Bruecke mit dem dunklen Durchlass
		var platte: float = 3.5
		_viereck(g, -halb, halb, 0.0, platte, farbe.darkened(0.25))
		_viereck(g, -halb * 0.74, halb * 0.74, platte, tief, Color(0.05, 0.09, 0.10, 0.55))
		for s in [-1.0, 1.0]:
			_viereck(g, halb * s * 0.74, halb * s, platte - 0.5, tief, farbe.darkened(0.3))
	if art == "stein":
		_viereck(g, -halb, halb, -hoch, 0.0, farbe if vorne else farbe.darkened(0.2))
		for reihe in 2:
			var y: float = -hoch * (0.33 + 0.33 * reihe)
			g.draw_line(-halb + Vector2(0, y), halb + Vector2(0, y), farbe.darkened(0.4), 0.8, true)
		for i in 9:
			var o: Vector2 = halb * (-0.9 + i * 0.225)
			var r: int = i % 3
			g.draw_line(o - Vector2(0, hoch * r * 0.33), o - Vector2(0, hoch * (r + 1) * 0.33), farbe.darkened(0.4), 0.8, true)
		_viereck(g, -halb * 1.03, halb * 1.03, -hoch - 3.0, -hoch, farbe.lightened(0.22))
		g.draw_polyline(PackedVector2Array([-halb * 1.03 - Vector2(0, hoch + 3.0), halb * 1.03 - Vector2(0, hoch + 3.0)]), dunkel, 1.0, true)
		return
	var pfosten: int = 7 if art == "stahl" else 4
	for i in pfosten:
		var o: Vector2 = halb * (-0.96 + 1.92 * i / (pfosten - 1.0))
		var dick: float = 1.6 if art == "stahl" else 3.4
		g.draw_line(o, o - Vector2(0, hoch), dunkel, dick + 1.4)
		g.draw_line(o, o - Vector2(0, hoch), farbe, dick)
	for h in [0.5, 1.0]:
		var a := Vector2(0, -hoch * h)
		g.draw_line(-halb + a, halb + a, dunkel, 4.0 if art == "holz" else 3.2, true)
		g.draw_line(-halb + a, halb + a, farbe.lightened(0.12), 2.6 if art == "holz" else 1.9, true)

func _viereck(g: Node2D, a: Vector2, b: Vector2, oben: float, unten: float, farbe: Color) -> void:
	if absf(unten - oben) > 0.1 and a.distance_to(b) > 0.1:
		g.draw_colored_polygon(PackedVector2Array([a + Vector2(0, oben), b + Vector2(0, oben), b + Vector2(0, unten), a + Vector2(0, unten)]), farbe)
