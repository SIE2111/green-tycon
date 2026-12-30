extends Node2D
# Das grosse Gleis als Kreis (Wunsch des Nutzers 28.12.2026): vier Geraden und vier Kurven zu 90 Grad. Eine Gerade ist die Strecke
# am alten Bahnhof quer ueber die Karte (Bahn.gd), die anderen drei liegen draussen auf der Wiese. Keine Kreuzung, Weichen nur am Bahnhof (zweites Gleis, Bahn.versatz).
# Ueber den Fluss gehen zwei Bruecken. Darauf faehrt der grosse Zug immer im Kreis.

const ABSTAND := 1.2      # so weit neben der Karte liegt die Gerade gegenueber vom Bahnhof (in Kacheln)
const RADIUS := 8.0       # so weich sind die Ecken
const LUFT := 0.6         # erst so weit hinter dem Kartenrand beginnt die Kurve
const HOCH := Vector2(0, -105)

var welt
var elektrisch := false
var draht := 0.0          # so weit ist die Oberleitung waehrend des Stadt-Projekts
var anfang := 0.0         # y der Geraden am Bahnhof: von ...
var ende := 0.0           # ... bis; dazwischen faehrt der Zug auf der Karte
var laenge := 0.0         # so lang ist der Rest des Kreises
var aussen := 1.0         # so liegt das Ausweichgleis gegenueber: +1 rechts, -1 links, immer weg von der Karte
var fern_d := -1.0        # Mitte dieses Gleises, gemessen vom Anfang der Geraden aussen herum; -1 = keines
var _fern_x := 0.0
var _fern_y := 0.0
var _aussen: Array = []   # Punkte vom Anfang der Geraden aussen herum bis zu ihrem Ende
var _summe: Array = []    # Laenge bis zum Punkt i
var _linie: Array = []    # der ganze Kreis, geschlossen
var _fluss: Array = []    # [x von, x bis] des Wassers am oberen und am unteren Rand, [] = keins
var _oben := 0.0
var _unten := 0.0
var _strassen: Array = []  # Felder, auf denen eine Strasse das Gleis kreuzt

func starte(w) -> void:
	welt = w
	Kiesbett.vorbereiten(self)
	welt.draw.connect(_strassen_neu)   # eine neue Strasse ueber das Gleis braucht Bretter
	var xh: float = w.bahn.bahnhof.x + w.bahn.GLEIS
	anfang = -w.RAND - LUFT
	ende = w.N + w.RAND + LUFT
	_oben = anfang - RADIUS
	_unten = ende + RADIUS
	# rundherum auf der groesseren Seite, dort liegt die Stadt
	var fern: float = w.N + w.RAND + ABSTAND if xh < w.N / 2.0 else -w.RAND - ABSTAND
	_fern_x = fern
	aussen = signf(fern - xh)
	var p := [Vector2(xh, anfang), Vector2(xh, _oben), Vector2(fern, _oben), Vector2(fern, _unten), Vector2(xh, _unten), Vector2(xh, ende)]
	_aussen = [p[0]]
	for i in range(1, 5):
		var rein: Vector2 = ((p[i] as Vector2) - p[i - 1]).normalized()
		var raus: Vector2 = ((p[i + 1] as Vector2) - p[i]).normalized()
		var m: Vector2 = p[i] - rein * RADIUS + raus * RADIUS
		_gerade(m - raus * RADIUS)
		for s in range(1, 25):   # Viertelkreis
			var t: float = s / 24.0 * PI / 2.0
			_aussen.append(m - raus * RADIUS * cos(t) + rein * RADIUS * sin(t))
	_gerade(p[5])
	_summe = [0.0]
	for i in _aussen.size() - 1:
		_summe.append(float(_summe[i]) + (_aussen[i] as Vector2).distance_to(_aussen[i + 1]))
	laenge = _summe[-1]
	_linie = _aussen.duplicate()
	var stuecke: int = int(ende - anfang)
	for i in range(1, stuecke):
		_linie.append(Vector2(xh, lerpf(ende, anfang, float(i) / stuecke)))
	for y in [-w.RAND, w.N + w.RAND - 1]:
		var xs: Array = range(-w.RAND, w.N + w.RAND).filter(func(x): return w.boden.get(Vector2i(x, y), "gras") == "wasser")
		_fluss.append([xs.min(), xs.max() + 1] if not xs.is_empty() else [])
	queue_redraw()

# ---- Ausweichgleis gegenueber vom Bahnhof (Wunsch des Nutzers 30.12.2026) ----
func hat_fern() -> bool:
	return fern_d >= 0.0

# Genau auf halbem Weg, damit beide Zuege gleich lang brauchen; steht dort etwas, ein Stueck daneben. true = hat sich geaendert
func fern_setzen() -> bool:
	var b = welt.bahn
	var neu := -1.0
	if b != null and b.hat_weiche():
		var halb: float = b.stand() + b.WEICHE + 0.5
		var mitte: float = anfang + ende - b.weiche
		var d := 0.0
		while d < 24.0 and neu < 0.0:
			for s in [d, -d]:
				var y: float = clampf(mitte + s, anfang + halb, ende - halb)
				if neu < 0.0 and _fern_frei(y - halb, y + halb):
					_fern_y = y
					neu = (anfang - _oben) + absf(_fern_x - _ecke_x()) + (y - _oben) - 4.0 * (RADIUS - PI * RADIUS / 4.0)
			d += 1.0
	if absf(neu - fern_d) < 0.01:
		return false
	fern_d = neu
	return true

func _ecke_x() -> float:
	return welt.bahn.bahnhof.x + welt.bahn.GLEIS

func _fern_frei(von: float, bis: float) -> bool:
	for y in range(floori(von), ceili(bis)):
		for dx in [0.7, 1.4]:
			var k := Vector2i(floori(_fern_x + aussen * dx), y)
			if welt.strassen.has(k) or welt.wege.has(k) or welt.radwege.has(k) or welt.schienen.has(k) or welt.bach.has(k) or welt.boden.get(k, "gras") == "wasser":
				return false
			for h in welt.haus_flaechen.values():
				if Rect2i(h[0], Vector2i(h[1], h[2])).has_point(k):
					return false
	return true

# So weit liegt das Ausweichgleis an der Stelle y neben dem grossen Gleis (y wie in punkt())
func fern_versatz(y: float) -> float:
	if not hat_fern() or y >= anfang and y <= ende:
		return 0.0
	var d: float = anfang - y if y < anfang else laenge - (y - ende)
	var b = welt.bahn
	return aussen * b.NEBEN * smoothstep(0.0, 1.0, (b.stand() + b.WEICHE - absf(d - fern_d)) / b.WEICHE)

# Liegt diese Stelle des grossen Gleises neben dem Ausweichgleis?
func _bei_fern(p: Vector2) -> bool:
	return hat_fern() and absf(p.x - _fern_x) < 0.5 and absf(p.y - _fern_y) < welt.bahn.stand() + welt.bahn.WEICHE

# Auf welchen Feldern des Gleises liegt eine Strasse?
func _uebergaenge() -> Array:
	var l: Array = []
	for i in _linie.size():
		for t in [0.0, 0.5]:
			var p: Vector2 = (_linie[i] as Vector2).lerp(_linie[(i + 1) % _linie.size()], t)
			if Kiesbett.uebergang(welt, p) and not l.has(Vector2i(p.floor())):
				l.append(Vector2i(p.floor()))
	return l

func _strassen_neu() -> void:
	var l := _uebergaenge()
	if l != _strassen:
		_strassen = l
		queue_redraw.call_deferred()

func _gerade(bis: Vector2) -> void:   # etwa ein Punkt je Kachel
	var von: Vector2 = _aussen[-1]
	var n: int = int(von.distance_to(bis))
	for i in range(1, n):
		_aussen.append(von.lerp(bis, float(i) / n))
	if n > 0:
		_aussen.append(bis)

# Ort auf dem Kreis: zwischen anfang und ende liegt y auf der Geraden am Bahnhof, darueber hinaus geht es aussen herum weiter
func punkt(y: float) -> Vector2:
	if y >= anfang and y <= ende:
		return Vector2(welt.bahn.bahnhof.x + welt.bahn.GLEIS, y)
	var d: float = clampf(anfang - y if y < anfang else laenge - (y - ende), 0.0, laenge)
	var i: int = clampi(_summe.bsearch(d, false) - 1, 0, _aussen.size() - 2)
	return (_aussen[i] as Vector2).lerp(_aussen[i + 1], (d - float(_summe[i])) / maxf(0.001, float(_summe[i + 1]) - float(_summe[i])))

# Alle Kacheln, auf denen das Gleis draussen liegt (samt Schotter und Platz fuer das Ausweichgleis gegenueber)
func felder() -> Dictionary:
	var l := {}
	for i in _aussen.size() - 1:
		for s in 3:
			var p: Vector2 = (_aussen[i] as Vector2).lerp(_aussen[i + 1], s / 3.0)
			for q in [Vector2(-0.6, 0), Vector2(0.6, 0), Vector2(0, -0.6), Vector2(0, 0.6), Vector2.ZERO]:
				l[Vector2i((p + q).floor())] = true
			if absf(p.x - _fern_x) < 0.1:
				for q in [0.7, 1.7]:
					l[Vector2i((p + Vector2(aussen * q, 0)).floor())] = true
	return l

# Liegt das Gleis draussen dicht an dieser Kachel? (Tiere.gd)
func nah(k: Vector2i) -> bool:
	var m := Vector2(k) + Vector2(0.5, 0.5)
	return _linie.any(func(p): return p.distance_squared_to(m) < 2.3)

func _process(_d: float) -> void:
	if welt != null and welt.bahn != null and (welt.bahn.elektrisch != elektrisch or welt.bahn.draht != draht):
		elektrisch = welt.bahn.elektrisch
		draht = welt.bahn.draht
		queue_redraw()

func _versetzt(ab: float, linie: Array = _linie, rund: bool = true) -> PackedVector2Array:
	var p := PackedVector2Array()
	var n: int = linie.size()
	for i in (n + 1 if rund else n):
		var vor: Vector2 = linie[(i + n - 1) % n] if rund else linie[maxi(i - 1, 0)]
		var nach: Vector2 = linie[(i + 1) % n] if rund else linie[mini(i + 1, n - 1)]
		p.append(welt.iso(linie[i % n] + (nach - vor).normalized().orthogonal() * ab))
	return p

# Das zweite Gleis am Bahnhof, von Weiche zu Weiche; in derselben Richtung wie _linie (y wird kleiner)
func _neben_linie() -> Array:
	var b = welt.bahn
	if b == null or not b.hat_weiche():
		return []
	var l: Array = []
	var halb: float = b.stand() + b.WEICHE
	var n: int = int(halb * 6.0)
	for i in n + 1:
		var y: float = b.weiche + halb - 2.0 * halb * i / n
		l.append(Vector2(b.bahnhof.x + b.GLEIS + b.versatz(y), y))
	return l

# Dasselbe gegenueber; so herum, dass die Masten aussen stehen
func _fern_linie() -> Array:
	if not hat_fern():
		return []
	var b = welt.bahn
	var l: Array = []
	var halb: float = b.stand() + b.WEICHE
	var n: int = int(halb * 6.0)
	for i in n + 1:
		var y: float = _fern_y + aussen * (halb - 2.0 * halb * i / n)
		l.append(Vector2(_fern_x + aussen * b.NEBEN * smoothstep(0.0, 1.0, (halb - absf(y - _fern_y)) / b.WEICHE), y))
	return l

const Strich := preload("res://scripts/Strich.gd")
const Kiesbett := preload("res://scripts/Kiesbett.gd")
var _st := Strich.new()   # alle Striche auf einmal

func _draw() -> void:
	if _linie.is_empty():
		return
	_alles()
	_st.zeichne(self)

func _alles() -> void:
	for i in 2:
		if not _fluss[i].is_empty():
			_bruecke(float(_fluss[i][0]) - 0.7, float(_fluss[i][1]) + 0.7, _oben if i == 0 else _unten)
	var gleise: Array = [[_linie, true]]
	var neben := _neben_linie()
	if not neben.is_empty():
		gleise.append([neben, false])
	var fern := _fern_linie()
	if not fern.is_empty():
		gleise.append([fern, false])
	_st.zeichne(self)   # erst die Bruecken, dann der Kies
	var kies := Kiesbett.new()
	for g in gleise:
		kies.strecke(welt, g[0], g[1], _ueber_fluss)
	kies.zeichne(self)
	for g in gleise:
		_schwellen(g[0], g[1])
	for g in gleise:
		for ab in [-0.17, 0.17]:
			var s := _versetzt(ab, g[0], g[1])
			_st.zug(s, Color(0.24, 0.24, 0.26), 4.0)
			for i in s.size():
				s[i] += Vector2(0, -1.5)
			_st.zug(s, Color(0.72, 0.73, 0.76), 1.5)
	if not elektrisch and draht <= 0.0:
		return
	if not elektrisch:   # im Bau: vom Bahnhof aus rundherum, das zweite Gleis kommt zum Schluss
		gleise = [[_teilstueck(draht), false, true]]
	for g in gleise:
		var linie: Array = g[0]
		var am_neben: bool = not g[1] and g.size() < 3
		var draht := _versetzt(0.0, linie, g[1])
		for i in draht.size():
			draht[i] += HOCH
		_st.zug(draht, Color(0.15, 0.15, 0.17), 2.0)
		var mast := _versetzt(-0.5 if am_neben else 0.55, linie, g[1])   # am zweiten Gleis stehen die Masten rechts
		var innen: PackedVector2Array = PackedVector2Array() if am_neben or aussen < 0.0 else _versetzt(-0.55, linie, g[1])   # nicht zwischen den Gleisen
		for i in range(21 if am_neben else 0, linie.size() - (20 if am_neben else 0), 17 if am_neben else 3):
			if not _ueber_fluss(linie[i]):
				var fuss: Vector2 = innen[i] if not innen.is_empty() and _bei_fern(linie[i]) else mast[i]
				_st.linie(fuss, fuss + HOCH + Vector2(0, -8), Color(0.35, 0.37, 0.4), 4.0)
				_st.linie(fuss + HOCH, draht[i], Color(0.35, 0.37, 0.4), 2.0)

# Das Stueck des Kreises, das beim Bahnhof beginnt
func _teilstueck(teil: float) -> Array:
	var b := Vector2(welt.bahn.bahnhof.x + welt.bahn.GLEIS, welt.bahn.bahnhof.y + 6.0)
	var n: int = _linie.size()
	var start := 0
	for i in n:
		if b.distance_squared_to(_linie[i]) < b.distance_squared_to(_linie[start]):
			start = i
	return range(maxi(2, int(n * teil))).map(func(i): return _linie[(start + i) % n])

func _schwellen(linie: Array, rund: bool) -> void:
	var schwellen := PackedVector2Array()
	var rest := 0.13
	var n: int = linie.size()
	for i in (n if rund else n - 1):
		var von: Vector2 = linie[i]
		var bis: Vector2 = linie[(i + 1) % n]
		var lang: float = von.distance_to(bis)
		var quer: Vector2 = (bis - von).normalized().orthogonal() * 0.28
		while rest < lang:
			var p: Vector2 = von.lerp(bis, rest / lang)
			rest += 0.27
			if Kiesbett.uebergang(welt, p):   # unter den Brettern
				continue
			schwellen.append(welt.iso(p - quer))
			schwellen.append(welt.iso(p + quer))
		rest -= lang
	_st.viele(schwellen, Color(0.36, 0.25, 0.17), 5.0)

func _ueber_fluss(p: Vector2) -> bool:
	var f: Array = _fluss[0 if p.y < 0.0 else 1]
	return not f.is_empty() and p.x > float(f[0]) - 0.7 and p.x < float(f[1]) + 0.7 and (p.y < -welt.RAND or p.y > welt.N + welt.RAND)

# Eiserne Bahnbruecke: Pfeiler im Wasser, Traeger an der Seite, Fahrbahn
func _bruecke(x0: float, x1: float, y: float) -> void:
	var unter := Vector2(0, 15)
	for i in 4:
		var x: float = lerpf(x0 + 0.5, x1 - 0.5, i / 3.0)
		for q in [-0.4, 0.45]:
			var fuss: Vector2 = welt.iso(Vector2(x, y + q)) + Vector2(0, 34)
			var rund := PackedVector2Array()
			for e in 14:
				rund.append(fuss + Vector2.from_angle(TAU * e / 14.0) * Vector2(13.0, 6.5))
			_st.flaeche(rund, Color(0.0, 0.05, 0.1, 0.25))
			_st.linie(fuss, fuss - Vector2(0, 34), Color(0.52, 0.5, 0.47), 13.0, false)
	var v0: Vector2 = welt.iso(Vector2(x0, y + 0.55))
	var v1: Vector2 = welt.iso(Vector2(x1, y + 0.55))
	_st.flaeche(PackedVector2Array([v0, v1, v1 + unter, v0 + unter]), Color(0.29, 0.33, 0.36))
	_st.linie(v0 + unter, v1 + unter, Color(0.16, 0.18, 0.2), 2.5)
	var naht := PackedVector2Array()
	for i in 13:
		var o: Vector2 = v0.lerp(v1, i / 12.0)
		naht.append_array([o, o + unter])
	_st.viele(naht, Color(0.2, 0.23, 0.26), 2.0)
	_st.flaeche(PackedVector2Array([welt.iso(Vector2(x0, y - 0.55)), welt.iso(Vector2(x1, y - 0.55)), v1, v0]), Color(0.45, 0.47, 0.48))
	for q in [-0.55, 0.55]:
		_st.linie(welt.iso(Vector2(x0, y + q)), welt.iso(Vector2(x1, y + q)), Color(0.36, 0.4, 0.43), 5.0)
