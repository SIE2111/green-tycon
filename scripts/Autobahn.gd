extends RefCounted
# Autobahn (Wunsch des Nutzers 2.1.2027): eigenes Bauwerk, immer vierspurig (zwei Spuren je Richtung), auf einer
# Boeschung erhoeht, mit Leitplanken an beiden Seiten und in der Mitte. Gebaut in Stuecken von 2 x 2 Feldern, Nachbarn
# haengen von selbst zusammen (auch in Kurven), am Ende wendet man. Auf- und Abfahrten (ein Feld) gehen zu normalen
# Strassen, quer darunter geht eine Strasse durch (Durchlass). Rechtsverkehr. Kein Bild noetig.

const HOCH := 24.0      # Hoehe der Fahrbahn in Welt-Pixeln
const RAND := 0.1       # so breit ist die Boeschung
const VIER := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const ASPHALT := Color(0.36, 0.37, 0.39)
const GRUEN := Color(0.37, 0.55, 0.24)
const GRUEN_HELL := Color(0.47, 0.66, 0.30)
const BETON := Color(0.70, 0.69, 0.65)
const WEISS := Color(0.93, 0.93, 0.90)
const PLANKE := Color(0.80, 0.82, 0.86)

var welt
var bloecke: Dictionary = {}    # linke obere Kachel eines 2x2-Stuecks -> true
var rampen: Dictionary = {}     # Kachel -> Richtung zur Autobahn
var durchlass: Dictionary = {}  # Kachel unter der Fahrbahn -> Achse der Strasse, (1,0) oder (0,1)

var _knoten: Array = []
var _stand: int = 0

func _init(w) -> void:
	welt = w

# ---- Daten ----
func daten() -> Dictionary:
	return {"bloecke": bloecke.duplicate(), "rampen": rampen.duplicate(), "durchlass": durchlass.duplicate()}

func setze(d: Dictionary) -> void:
	bloecke = d.get("bloecke", {}).duplicate()
	rampen = d.get("rampen", {}).duplicate()
	durchlass = d.get("durchlass", {}).duplicate()

static func anker(k: Vector2i) -> Vector2i:
	return Vector2i(floori(k.x / 2.0) * 2, floori(k.y / 2.0) * 2)

static func felder(a: Vector2i) -> Array:
	return [a, a + Vector2i(1, 0), a + Vector2i(0, 1), a + Vector2i(1, 1)]

func ist_block(k: Vector2i) -> bool:
	return bloecke.has(anker(k))

func arme(a: Vector2i) -> Array:
	return VIER.filter(func(d): return bloecke.has(a + d * 2))

# Laeuft das Stueck gerade? Dann die Achse der Autobahn, sonst (0,0) (Kurve oder Kreuz)
func achse(a: Vector2i) -> Vector2i:
	var l: Array = arme(a)
	if l.is_empty():
		return Vector2i(1, 0)
	var x: bool = l.any(func(d): return d.x != 0)
	var y: bool = l.any(func(d): return d.y != 0)
	return Vector2i.ZERO if x and y else (Vector2i(1, 0) if x else Vector2i(0, 1))

# Wohin darf man von diesem Feld der Fahrbahn weiter? Jedes Stueck ist ein Kreisel im Rechtsverkehr: gerade weiter,
# wo das naechste Stueck anschliesst, sonst im Stueck herum (Kurve, am Ende wenden)
func fluss(k: Vector2i) -> Array:
	var a: Vector2i = anker(k)
	var o: Vector2i = k - a
	var raus: Vector2i = {Vector2i(1, 1): Vector2i(1, 0), Vector2i(0, 0): Vector2i(-1, 0), Vector2i(0, 1): Vector2i(0, 1), Vector2i(1, 0): Vector2i(0, -1)}[o]
	var rund: Vector2i = {Vector2i(0, 1): Vector2i(1, 0), Vector2i(1, 1): Vector2i(0, -1), Vector2i(1, 0): Vector2i(-1, 0), Vector2i(0, 0): Vector2i(0, 1)}[o]
	var l: Array = []
	var weiter: bool = bloecke.has(a + raus * 2)
	if weiter:
		l.append(raus)
	if not weiter or arme(a).size() >= 3:
		l.append(rund)
	return l

# Darf ein Fahrzeug von k um s fahren? Nur wenn eines der beiden Felder zur Autobahn gehoert
func darf(k: Vector2i, s: Vector2i) -> bool:
	var t: Vector2i = k + s
	var quer := Vector2i(absi(s.x), absi(s.y))
	var kb: bool = ist_block(k)
	var tb: bool = ist_block(t)
	if kb and tb:
		return s in fluss(k) or durchlass.get(k) == quer and durchlass.get(t) == quer
	if kb:
		return rampen.get(t) == -s or durchlass.get(k) == quer and not rampen.has(t)
	if tb:
		return rampen.get(k) == s or durchlass.get(t) == quer and not rampen.has(k)
	if rampen.has(k):
		return rampen[k] == -s
	return rampen.get(t) == s

func betrifft(k: Vector2i) -> bool:
	return ist_block(k) or rampen.has(k)

# Unterwegs unter der Autobahn? Dann nur geradeaus weiter
func unter(k: Vector2i, rein: Vector2i) -> bool:
	return durchlass.get(k) == Vector2i(absi(rein.x), absi(rein.y))

# Nach der Einfahrt in k aus Richtung "rein": ist s dort moeglich?
func passt(k: Vector2i, rein: Vector2i, s: Vector2i) -> bool:
	if not durchlass.has(k) or rein == Vector2i.ZERO:
		return true
	if unter(k, rein):
		return s == rein
	return Vector2i(absi(s.x), absi(s.y)) != durchlass[k]

# Hoehe der Fahrbahn an dieser Stelle (Kachel-Koordinaten); 0 = nicht auf der Autobahn
func hub(ort: Vector2, richtung: Vector2) -> float:
	var k := Vector2i(ort.floor())
	if rampen.has(k):
		var d := Vector2(rampen[k])
		return HOCH * clampf((ort - Vector2(k) - Vector2(0.5, 0.5)).dot(d) + 0.5, 0.0, 1.0)
	if not ist_block(k) or unten(ort, richtung):
		return 0.0
	return HOCH

func unten(ort: Vector2, richtung: Vector2) -> bool:
	var k := Vector2i(ort.floor())
	return durchlass.has(k) and absf(richtung.dot(Vector2(durchlass[k]))) > 0.5

# ---- Bauen und Abreissen ----
# Eintragen und die Felder als Strasse merken
func lege(a: Vector2i, durch: Dictionary) -> void:
	bloecke[a] = true
	for k in felder(a):
		welt.strassen[k] = "autobahn"
		welt.eng.erase(k)
		welt.asphalt_neu.erase(k)
	durchlass.merge(durch, true)

func lege_rampe(k: Vector2i, d: Vector2i) -> void:
	rampen[k] = d
	welt.strassen[k] = "rampe"

# Nimmt weg, was an dieser Stelle zur Autobahn gehoert: Rampe, sonst das Stueck samt seinen Rampen
func weg(k: Vector2i) -> bool:
	if rampen.has(k):
		rampen.erase(k)
		welt.strassen.erase(k)
		return true
	if not ist_block(k):
		return false
	var a: Vector2i = anker(k)
	bloecke.erase(a)
	for t in felder(a):
		welt.strassen.erase(t)
		if durchlass.has(t):   # die Strasse darunter bleibt
			welt.strassen[t] = true
			durchlass.erase(t)
	for r in rampen.keys():
		if anker(r + rampen[r]) == a:
			rampen.erase(r)
			welt.strassen.erase(r)
	return true

# Alte Staende: die schmale Autobahn von frueher wird eine Landstrasse, damit keine Verbindung verloren geht
func alte_umbauen() -> void:
	for k in welt.strassen.keys():
		var v = welt.strassen[k]
		if v is String and (v == "autobahn" and not ist_block(k) or v == "rampe" and not rampen.has(k)):
			welt.strassen[k] = "land"

# ---- Zeichnen ----
func auffrischen() -> void:
	var stand: int = hash([bloecke.keys(), rampen, durchlass, welt.boden.size()])
	if stand == _stand and _knoten.all(func(n): return is_instance_valid(n)):
		return
	_stand = stand
	for n in _knoten:
		if is_instance_valid(n):
			n.queue_free()
	_knoten.clear()
	var alle: Array = rampen.keys()
	for a in bloecke:
		alle.append_array(felder(a))
	for k in alle:
		var n := Node2D.new()
		n.position = Vector2(0, welt.iso(Vector2(k)).y)
		n.draw.connect(_zeichne.bind(n, k))
		welt._ebene.add_child(n)
		_knoten.append(n)

# Punkt im Feld k: u, v in Kacheln, h = Hoehe ueber dem Boden
func _p(k: Vector2i, u: float, v: float, h: float) -> Vector2:
	return welt.iso(Vector2(k) + Vector2(u, v)) - Vector2(0, h)

# Punkt an der Kante in Richtung d, t laengs der Kante (0..1), "rein" so weit nach innen
func _kante(d: Vector2i, t: float, rein: float) -> Vector2:
	if d.x != 0:
		return Vector2(1.0 - rein if d.x > 0 else rein, t)
	return Vector2(t, 1.0 - rein if d.y > 0 else rein)

func _verbunden(k: Vector2i, d: Vector2i) -> bool:
	var t: Vector2i = k + d
	return betrifft(t) and (darf(k, d) or darf(t, -d))

func _zeichne(n: Node2D, k: Vector2i) -> void:
	n.draw_set_transform(-n.position)
	var rampe: bool = rampen.has(k)
	var wasser: bool = welt.boden.get(k, "gras") == "wasser"
	var hoehe := func(uv: Vector2) -> float:
		if not rampe:
			return HOCH
		return HOCH * clampf((uv - Vector2(0.5, 0.5)).dot(Vector2(rampen[k])) + 0.5, 0.0, 1.0)
	var oben := func(uv: Vector2, h: float = 0.0) -> Vector2:
		return _p(k, uv.x, uv.y, hoehe.call(uv) + h)
	# Aussenkanten: dort beginnt die Fahrbahn etwas weiter innen, darunter die Boeschung
	var aussen: Array = VIER.filter(func(d): return not _verbunden(k, d) and not betrifft(k + d))
	var a := Vector2(RAND if Vector2i(-1, 0) in aussen else 0.0, RAND if Vector2i(0, -1) in aussen else 0.0)
	var b := Vector2(1.0 - (RAND if Vector2i(1, 0) in aussen else 0.0), 1.0 - (RAND if Vector2i(0, 1) in aussen else 0.0))
	if wasser:   # ueber Wasser auf Pfeilern
		var m := Vector2(0.5, 0.5)
		n.draw_rect(Rect2(_p(k, m.x, m.y, HOCH - 2.0) - Vector2(7, 0), Vector2(14, HOCH)), BETON.darkened(0.15))
	for d in [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1)]:
		if not d in aussen:
			continue
		var t0: Vector2 = _kante(d, 0.0, RAND)
		var t1: Vector2 = _kante(d, 1.0, RAND)
		var farbe: Color = GRUEN_HELL if d.x != 0 else GRUEN
		var g0: Vector2 = _kante(d, 0.0, 0.0)
		var g1: Vector2 = _kante(d, 1.0, 0.0)
		var ecken := PackedVector2Array([oben.call(t0), oben.call(t1), _p(k, g1.x, g1.y, 0.0), _p(k, g0.x, g0.y, 0.0)])
		if wasser:
			ecken = PackedVector2Array([oben.call(t0), oben.call(t1), oben.call(t1, -7.0), oben.call(t0, -7.0)])
			farbe = BETON
		_vieleck(n, ecken, farbe)
	# Durchlass: gemauertes Tunnelportal in der vorderen Boeschung (Wunsch des Nutzers 2.1.2027)
	if durchlass.has(k):
		for d in [Vector2i(1, 0), Vector2i(0, 1)]:
			if d in aussen and Vector2i(absi(d.x), absi(d.y)) == durchlass[k]:
				_portal(n, k, d)
	_vieleck(n, PackedVector2Array([oben.call(a), oben.call(Vector2(b.x, a.y)), oben.call(b), oben.call(Vector2(a.x, b.y))]), ASPHALT)
	var m := Vector2(0.5, 0.5)
	# Spurlinie: zwei Spuren je Fahrbahn
	for d in VIER:
		if _verbunden(k, d):
			var rand: Vector2 = m + Vector2(d) * 0.5
			for teil in [[0.08, 0.38], [0.58, 0.88]]:
				n.draw_line(oben.call(m.lerp(rand, teil[0])), oben.call(m.lerp(rand, teil[1])), WEISS, 1.6)
	# Randstreifen und Leitplanken: aussen an beiden Seiten und in der Mitte zwischen den Richtungen
	for d in VIER:
		if _verbunden(k, d):
			continue
		var mitte: bool = betrifft(k + d)
		var rein: float = 0.05 if mitte else RAND + 0.05
		n.draw_line(oben.call(_kante(d, 0.0, rein)), oben.call(_kante(d, 1.0, rein)), WEISS, 1.6)
		if mitte and (d.x < 0 or d.y < 0):
			continue   # die Mittelleitplanke nur einmal
		var e: float = 0.0 if mitte else RAND + 0.01
		for i in 3:
			var p0: Vector2 = _kante(d, 0.17 + i * 0.33, e)
			n.draw_line(oben.call(p0), oben.call(p0, 7.0), PLANKE.darkened(0.35), 1.6)
		n.draw_line(oben.call(_kante(d, 0.0, e), 7.0), oben.call(_kante(d, 1.0, e), 7.0), PLANKE, 2.6)

# Portal an der Kante d: Steinwand mit Deckplatte, darin ein Bogen aus Keilsteinen und die dunkle Roehre
func _portal(n: Node2D, k: Vector2i, d: Vector2i) -> void:
	var pt := func(t: float, h: float) -> Vector2:
		var uv: Vector2 = _kante(d, t, 0.0)
		return _p(k, uv.x, uv.y, h)
	var bogen := func(halb: float, kaempfer: float, scheitel: float) -> PackedVector2Array:
		var l := PackedVector2Array([pt.call(0.5 - halb, 0.0)])
		for i in 11:
			var w: float = PI * i / 10.0
			l.append(pt.call(0.5 - halb * cos(w), kaempfer + (scheitel - kaempfer) * sin(w)))
		l.append(pt.call(0.5 + halb, 0.0))
		return l
	var wand: Color = BETON.darkened(0.06 if d.x != 0 else 0.16)
	_vieleck(n, PackedVector2Array([pt.call(0.0, 0.0), pt.call(0.0, HOCH + 3.0), pt.call(1.0, HOCH + 3.0), pt.call(1.0, 0.0)]), wand)
	var ring: PackedVector2Array = bogen.call(0.43, HOCH * 0.42, HOCH + 0.5)
	var loch: PackedVector2Array = bogen.call(0.34, HOCH * 0.42, HOCH - 4.0)
	_vieleck(n, ring, Color(0.80, 0.76, 0.66))
	for i in range(1, ring.size() - 1, 2):   # Fugen zwischen den Steinen
		n.draw_line(loch[i], ring[i], wand.darkened(0.35), 1.0)
	_vieleck(n, loch, Color(0.10, 0.09, 0.09))
	_vieleck(n, bogen.call(0.25, HOCH * 0.3, HOCH - 10.0), Color(0.03, 0.03, 0.04))
	_vieleck(n, PackedVector2Array([pt.call(0.0, HOCH + 3.0), pt.call(0.0, HOCH + 6.0), pt.call(1.0, HOCH + 6.0), pt.call(1.0, HOCH + 3.0)]), BETON.lightened(0.2))

# Flache Rampenfuesse ergeben Dreiecke mit doppelten Ecken: dann Dreieck fuer Dreieck
func _vieleck(n: Node2D, p: PackedVector2Array, farbe: Color) -> void:
	var l := PackedVector2Array()
	for q in p:
		if l.is_empty() or l[-1].distance_to(q) > 0.5:
			l.append(q)
	if l.size() > 1 and l[0].distance_to(l[-1]) <= 0.5:
		l.remove_at(l.size() - 1)
	if l.size() >= 3 and not Geometry2D.triangulate_polygon(l).is_empty():
		n.draw_colored_polygon(l, farbe)
