extends Node2D
# Das grosse Gleis als Kreis (Wunsch des Nutzers 28.12.2026): vier Geraden und vier Kurven zu 90 Grad. Eine Gerade ist die Strecke
# am alten Bahnhof quer ueber die Karte (Bahn.gd), die anderen drei liegen draussen auf der Wiese. Keine Kreuzung, Weichen nur am Bahnhof (zweites Gleis, Bahn.versatz).
# Ueber den Fluss gehen zwei Bruecken. Darauf faehrt der grosse Zug immer im Kreis.

const ABSTAND := 1.2      # so weit neben der Karte liegt die Gerade gegenueber vom Bahnhof (in Kacheln)
const RADIUS := 8.0       # so weich sind die Ecken
const LUFT := 0.6         # erst so weit hinter dem Kartenrand beginnt die Kurve
const HOCH := preload("res://scripts/Schienen.gd").HOCH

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
	if not welt.draw.is_connected(_strassen_neu):
		welt.draw.connect(_strassen_neu)   # eine neue Strasse ueber das Gleis braucht Bretter
	var xh: float = w.bahn.bahnhof.x + w.bahn.GLEIS
	anfang = -w.RAND - LUFT
	ende = w.N + w.RAND + LUFT
	_unten = ende + RADIUS
	# rundherum auf der groesseren Seite, dort liegt die Stadt
	var fern: float = w.N + w.RAND + ABSTAND if xh < w.N / 2.0 else -w.RAND - ABSTAND
	_fern_x = fern
	aussen = signf(fern - xh)
	_oben = HINTEN if _hinten_frei(floori(xh)) else anfang - RADIUS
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
	_fluss = []
	_wunsch = {}
	_dsig = 0
	var stuecke: int = int(ende - anfang)
	for i in range(1, stuecke):
		_linie.append(Vector2(xh, lerpf(ende, anfang, float(i) / stuecke)))
	for y in [-w.RAND, w.N + w.RAND - 1]:
		var xs: Array = range(-w.RAND, w.N + w.RAND).filter(func(x): return w.boden.get(Vector2i(x, y), "gras") == "wasser")
		_fluss.append([xs.min(), xs.max() + 1] if not xs.is_empty() else [])
	queue_redraw()

# Schleife hinter den Bergen (Wunsch des Nutzers 1.1.2027): Der Zug faehrt unter der Hochalm durch, kommt hinten heraus und
# faehrt durch Huegel und Steinfeld (Hinterland.gd) zurueck. Steht in einer alten Stadt etwas auf der Strecke, biegt das
# Gleis wie frueher schon im Berg ab.
const HINTEN := -58.0
# Nach dem Laden, oder wenn die Hochalm gerade erst dazugekommen ist (BuildingMap._arbeit_gleise): true = das Gleis liegt jetzt anders
func hinten_pruefen() -> bool:
	if _oben == HINTEN or not _hinten_frei(floori(_ecke_x())):
		return false
	starte(welt)
	welt._gleis_zu.merge(felder())
	fern_d = -1.0   # das Ausweichgleis gegenueber liegt an derselben Stelle, aber weiter weg vom Bahnhof
	return true

func _hinten_frei(x: int) -> bool:
	if aussen < 0.0 or not welt.land.any(func(l): return str(l[0]) == "hochalm"):
		return false
	var streifen := Rect2i(x - 1, floori(HINTEN) - 2, 4, floori(anfang) - floori(HINTEN) + 2)
	for m in [welt.strassen, welt.wege, welt.radwege, welt.schienen, welt.bach, welt.orte_zu]:
		for k in m:
			if streifen.has_point(k):
				return false
	for h in welt.haus_flaechen.values():
		if streifen.intersects(Rect2i(h[0], Vector2i(int(h[1]), int(h[2])))):
			return false
	return not welt.objekt_pos.values().any(func(k): return streifen.grow_individual(6, 6, 0, 0).has_point(k))

# ---- Ausweichgleis gegenueber vom Bahnhof (Wunsch des Nutzers 30.12.2026) ----
func hat_fern() -> bool:
	return fern_d >= 0.0

# ---- Zweites Gleis rundherum (Stadt-Projekt "gleis2", Ja des Nutzers 31.12.2026) ----
# Es liegt in Richtung _aussen gesehen immer rechts. Wo daneben etwas steht, bleibt es bei einem Gleis (engen).
# lage = Kacheln vom Anfang der Geraden aussen herum, 0 bis ganz()
const SCHRITT := 0.5

# ---- Bahnhoefe an der Geraden gegenueber (Wunsch des Nutzers 31.12.2026) ----
var fern_merk := -999.0   # aus dem Spielstand: dort lag das Ausweichgleis

# y wie in punkt() zu einer Zeile der Karte auf der Geraden gegenueber
func fern_zu_y(zeile: float) -> float:
	return anfang - ((anfang - _oben) + absf(_fern_x - _ecke_x()) + (zeile - _oben) - 4.0 * (RADIUS - PI * RADIUS / 4.0))

# Steht am Ausweichgleis gegenueber ein Bahnhof fuer beide Gleise? Dann bleibt es, wo es ist
func _fern_halt() -> bool:
	return hat_fern() and welt.gleis_halte.values().any(func(h): return h[3] and h[4] and h[5] == floori(_fern_x) and absf(h[0] + h[1] / 2.0 - _fern_y) < welt.bahn.stand())

var doppel_teil := 0.0           # so weit ist der Bau, 0 bis 1
var doppel_felder: Dictionary = {}   # hier liegt es: dort wird nichts gebaut
var engen: Array = []            # [lage, Laenge]: hier ist nur ein Gleis (samt den Boegen der Weichen)
var _doppelt := PackedFloat32Array()
var _dsig := 0

func doppel_fertig() -> bool:
	return doppel_teil >= 1.0 and not _doppelt.is_empty()

func ganz() -> float:
	return laenge + ende - anfang

func lage(y: float) -> float:
	return fposmod(anfang - y, ganz())

# y (wie in punkt()) zu einer lage
func zu_y(u: float) -> float:
	u = fposmod(u, ganz())
	return anfang - u if u <= laenge else anfang - u + ganz()

# Nach rechts, quer zum Gleis
func quer(y: float) -> Vector2:
	if y >= anfang and y <= ende:
		return Vector2(1, 0)
	var u: float = lage(y)
	var t: Vector2 = (punkt(zu_y(u + 0.25)) - punkt(zu_y(u - 0.25))).normalized()
	return Vector2(-t.y, t.x)

# 0 = nur ein Gleis, 1 = das zweite liegt ganz daneben, dazwischen in den Weichen
func doppelt(y: float) -> float:
	var n: int = _doppelt.size()
	if n == 0:
		return 0.0
	var i: float = lage(y) / ganz() * n
	return lerpf(_doppelt[int(i) % n], _doppelt[(int(i) + 1) % n], i - floorf(i))

# Neu messen, wenn sich etwas geaendert hat; true = es liegt jetzt anders
# Passt zwischen zwei einzelne Stuecke kein ganzer Zug, sind sie eines: Wer dazwischen wartet, ragt sonst noch ins
# vorige hinein und alle Zuege bleiben fuer immer stehen (Meldung 1.1.2027)
func _engen_zusammen(platz: float) -> void:
	var i := 0
	while engen.size() > 1 and i < engen.size():
		var a: Array = engen[i]
		var b: Array = engen[(i + 1) % engen.size()]
		var luecke: float = fposmod(float(b[0]) - float(a[0]) - float(a[1]), ganz())
		# am Bahnhof liegen immer zwei Gleise: Die Stuecke davor und danach nie zusammenzaehlen, sonst haelt ein wartender
		# Zug den Gegenzug fuer immer auf (Meldung 1.1.2027)
		var bahnhof: bool = fposmod(lage(welt.bahn.weiche) - float(a[0]) - float(a[1]), ganz()) < luecke
		if (luecke < platz and not bahnhof) or luecke > ganz() - 1.0:
			engen[i] = [a[0], maxf(float(a[1]), fposmod(float(b[0]) - float(a[0]), ganz()) + float(b[1]))]
			engen.remove_at((i + 1) % engen.size())
			i = 0
		else:
			i += 1

func doppel_messen() -> bool:
	var b = welt.bahn
	if doppel_teil <= 0.0 or b == null or not b.hat_weiche():
		var weg: bool = not _doppelt.is_empty()
		_doppelt = PackedFloat32Array()
		engen = []
		doppel_felder = {}
		_dsig = 0
		return weg
	var fern_halt: bool = _fern_halt()
	var sig: int = hash([welt.haus_flaechen.hash(), welt.gleis_halte.hash(), fern_halt, welt.strassen.size(), welt.wege.size(), welt.radwege.size(), welt.schienen.hash(), welt.bach.size(), welt.orte_zu.size(), b.weiche, b.wagen_zahl, ohne])
	if sig == _dsig:
		return false
	_dsig = sig
	var haus := {}
	for id in welt.haus_flaechen:
		if welt.Hochalm.platz(id):   # oben auf der Alm, die Gleise laufen darunter im Tunnel
			continue
		var h: Array = welt.haus_flaechen[id]
		for x in int(h[1]):
			for y in int(h[2]):
				if not welt.gleis_unter_bahnhof((h[0] as Vector2i) + Vector2i(x, y)):
					haus[(h[0] as Vector2i) + Vector2i(x, y)] = true
	var fest := {}   # Berg, See, Container
	for i in welt.land.size():
		var g: int = int(welt.land[i][2])
		if welt.land[i][0] == "hochalm":   # die Gleise laufen im Tunnel hindurch
			continue
		if welt.land[i][0] == "gebirge":   # der Kreis streift nur seine hinterste Reihe, dort verdeckt ihn der Berg
			for j in range(g, g * g):
				fest[(welt.land[i][1] as Vector2i) + Vector2i(j % g, j / g)] = true
			for x in g:
				haus.erase((welt.land[i][1] as Vector2i) + Vector2i(x, 0))   # die Burg belegt den ganzen Berg
			continue
		if welt.land_fest(i) or str(welt.land[i][0]).begins_with("box_") or g > 1:
			for j in g * g:
				fest[(welt.land[i][1] as Vector2i) + Vector2i(j % g, j / g)] = true
	var n: int = ceili(ganz() / SCHRITT)
	var schritt: float = ganz() / n
	var weit: Array = []   # Kacheln bis zur naechsten Stelle ohne Platz
	weit.resize(n)
	var zu := false
	for i in n:
		var y: float = zu_y(i * schritt)
		var am_bhf: bool = y >= anfang and y <= ende and absf(y - b.weiche) < b.weiche_ende(y > b.weiche)
		weit[i] = 9999.0 if am_bhf or _rechts_frei(y, haus, fest) else 0.0
		if fern_halt and _bei_fern(punkt(y)):   # dort liegt schon das Ausweichgleis im Bahnhof
			weit[i] = 0.0
		zu = zu or weit[i] == 0.0
	for k in ohne:   # hier hat Max das zweite Gleis weggenommen: nach beiden Seiten ein Stueck
		var m: int = roundi(u_bei(k) / schritt)
		for v in [1, -1]:
			for j in range(0 if v > 0 else 1, n):
				var i: int = posmod(m + v * j, n)
				if weit[i] == 0.0 or _am_bahnhof(zu_y(i * schritt)) or j * schritt > OHNE_WEIT:
					break
				weit[i] = 0.0
				zu = true
	if zu:   # keine Weiche auf einem Bahnuebergang: dann faengt das zweite Gleis erst dahinter an
		for v in [1, -1]:
			var weg := 99.0   # so weit ist die letzte Stelle ohne Platz her
			for j in 2 * n:
				var i: int = posmod(v * j, n)
				weg = 0.0 if weit[i] == 0.0 else weg + schritt
				var y: float = zu_y(i * schritt)
				if weg > 0.0 and weg < b.WEICHE + 0.4 and welt.strassen.has(Vector2i(punkt(y).floor())) and not (y >= anfang and y <= ende and absf(y - b.weiche) < b.weiche_ende(y > b.weiche)):
					for q in int(weg / schritt) + 1:
						weit[posmod(i - v * q, n)] = 0.0
					weg = 0.0
	for r in 2:   # hin und zurueck, zweimal herum
		for i in 2 * n:
			weit[i % n] = minf(weit[i % n], weit[(i - 1 + n) % n] + schritt)
		for i in range(2 * n - 1, -1, -1):
			weit[i % n] = minf(weit[i % n], weit[(i + 1) % n] + schritt)
	if zu:   # hoert das zweite Gleis gleich hinter dem Bahnhof wieder auf, dann schon an der Weiche dort: nicht zwei hintereinander
		for s in 2:
			var rand: int = roundi(lage(b.weiche + (b.weiche_ende(true) if s == 1 else -b.weiche_ende(false))) / schritt)
			var v: int = -1 if s == 1 else 1   # lage waechst nach oben
			if weit[posmod(rand + v, n)] < 2.0 * b.WEICHE + 2.0 * b.stand():
				var q := 0
				while weit[posmod(rand + v * q, n)] > 0.0 and q < n:
					weit[posmod(rand + v * q, n)] = 0.0
					q += 1
				for j in range(1, ceili(b.WEICHE / schritt) + 1):   # die Weiche selbst
					weit[posmod(rand - v * j, n)] = minf(weit[posmod(rand - v * j, n)], j * schritt)
	var neu := PackedFloat32Array()
	for i in n:
		neu.append(smoothstep(0.0, 1.0, float(weit[i]) / b.WEICHE) if zu else 1.0)
	engen = []
	if zu:
		var start: int = weit.find(0.0)
		var i := 0
		while i < n:   # zu kurze Stuecke lohnen sich nicht: ein ganzer Zug muss darauf warten koennen
			var j := i
			while j < n and neu[(start + j) % n] > 0.0:
				j += 1
			if j > i:
				var voll: int = range(i, j).filter(func(q): return neu[(start + q) % n] > 0.999).size()
				if voll * schritt < 2.0 * b.stand() - 0.6:
					for q in range(i, j):
						neu[(start + q) % n] = 0.0
			i = j + 1
		i = 0
		while i < n:
			var j := i
			while j < n and neu[(start + j) % n] <= 0.999:
				j += 1
			if j > i:
				engen.append([fposmod((start + i) * schritt, ganz()), (j - i) * schritt])
			i = j + 1
		if engen.size() > 1:   # die erste und die letzte gehoeren zusammen, dazwischen liegt nur der Anfang der Messung
			var l: Array = engen[-1]
			if absf(fposmod(float(l[0]) + float(l[1]) - float(engen[0][0]) + 1.0, ganz()) - 1.0) < schritt * 0.6:
				engen[0] = [l[0], float(l[1]) + float(engen[0][1])]
				engen.pop_back()
	_engen_zusammen(welt.bahn.ABSTAND * welt.bahn.WAGEN_MAX + welt.bahn.DAVOR + 3.7)
	# Die zwei Zuege, die im Bahnhof warten, ragen mit ihren Enden bis an die Weichen: Dort zaehlt noch nichts als einzelnes Gleis
	var bhf: float = lage(b.weiche)
	var halb: float = b.stand() + 1.6
	for e in engen:
		var vor: float = fposmod(bhf - float(e[0]), ganz())   # so weit nach seinem Beginn liegt der Bahnhof
		var nach: float = fposmod(float(e[0]) - bhf, ganz())
		if vor > float(e[1]) and vor - float(e[1]) < halb or vor <= float(e[1]) and vor < ganz() / 2.0:
			e[1] = maxf(1.0, vor - halb)
		elif nach < halb:
			e[0] = fposmod(bhf + halb, ganz())
			e[1] = maxf(1.0, float(e[1]) - (halb - nach))
	var anders: bool = neu != _doppelt
	_doppelt = neu
	if anders:
		doppel_felder = {}
		for i in n:
			if neu[i] > 0.0:
				for q in _rechts_felder(zu_y(i * schritt)):
					doppel_felder[q] = true
					if q.x < -welt.RAND or q.y < -welt.RAND or q.x >= welt.N + welt.RAND or q.y >= welt.N + welt.RAND:
						welt._gleis_zu[q] = true
		for i in range(welt.land.size() - 1, -1, -1):   # Baeume weichen
			if int(welt.land[i][2]) == 1 and not welt.land_fest(i) and (doppel_felder.has(welt.land[i][1]) or str(welt.land[i][0]).begins_with("baum") and welt.baum_zu_nah(welt.land[i][1])):
				welt.land_loesche(i)
		if not (welt._rand_stand.is_empty() and welt._rand_reihen.is_empty()):
			welt.setze_randbaeume(welt._rand_jahr)
		if not welt.bach.is_empty():   # Bruecken unter dem zweiten Gleis neu setzen
			welt.queue_redraw()
	return anders

# Alle Felder, die das zweite Gleis gern haette (Treffpunkte.gd raeumt dort unverkaufte Gruende weg)
var _wunsch := {}
func wunsch_felder() -> Dictionary:
	if _wunsch.is_empty():
		var n: int = ceili(ganz() / SCHRITT)
		for i in n:
			for k in _rechts_felder(zu_y(i * ganz() / n)):
				_wunsch[k] = true
	return _wunsch

func _rechts_felder(y: float) -> Array:
	var r: Vector2 = quer(y)
	var p: Vector2 = punkt(y)
	var l: Array = []
	for q in [welt.bahn.NEBEN - 0.2, welt.bahn.NEBEN + 0.35]:
		var k := Vector2i((p + r * q).floor())
		if not l.has(k):
			l.append(k)
	return l

func _rechts_frei(y: float, haus: Dictionary, fest: Dictionary) -> bool:
	var p: Vector2 = punkt(y)
	var g := Vector2i(p.floor())
	var q: Vector2 = quer(y)
	var laengs := Vector2i(roundi(q.y), roundi(q.x))   # Richtung des Gleises, in den Boegen schraeg
	var gerade: bool = absf(q.x) > 0.98 or absf(q.y) > 0.98
	for k in _rechts_felder(y):
		if haus.has(k) or fest.has(k) or welt.orte_zu.has(k) or welt.schienen.has(k):
			return false
		for m in [welt.strassen, welt.wege, welt.radwege]:   # quer darueber geht, der Laenge nach nicht; der Bach fliesst immer darunter durch (1.1.2027)
			# ein Strassenende, das nur von der Seite heranreicht, stoert nicht: sonst zwei Weichen hintereinander (Meldung 1.1.2027)
			if m.has(k) and not m.has(g) and (not gerade or m.has(k + laengs) or m.has(k - laengs)):
				return false
		if welt.boden.get(k, "gras") == "wasser" and not _ueber_fluss(Vector2(k) + Vector2(0.5, 0.5)):
			return false
	return true

# ---- Zweites Gleis stueckweise wegnehmen (Wunsch des Nutzers 1.1.2027) ----
const OHNE_WEIT := 9.0   # Kacheln nach jeder Seite
var ohne: Array = []   # je Stueck eine Kachel, gespeichert in BuildingMap._ki_gesagt["gleis2_ohne"]

func _am_bahnhof(y: float) -> bool:
	var b = welt.bahn
	return y >= anfang and y <= ende and absf(y - b.weiche) < b.weiche_ende(y > b.weiche)

func u_bei(k: Vector2i) -> float:
	var m := Vector2(k) + Vector2(0.5, 0.5)
	if absf(m.x - welt.bahn.bahnhof.x - welt.bahn.GLEIS) < 2.5 and m.y >= anfang and m.y <= ende:
		return lage(m.y)
	return lage(y_bei(m))

# Was liegt an dieser Kachel? "weg" = hier laesst sich das zweite Gleis wegnehmen, "neu" = wieder legen,
# "weiche" = zwischen zwei Weichen, weil etwas im Weg ist, "" = Bahnhof oder gar kein zweites Gleis
func stelle(k: Vector2i) -> String:
	if not doppel_fertig():
		return ""
	var u: float = u_bei(k)
	for e in engen:
		if fposmod(u - float(e[0]), ganz()) < float(e[1]):
			return "neu" if not _ohne_in(e).is_empty() else "weiche"
	return "" if _am_bahnhof(zu_y(u)) else "weg"

func _ohne_in(e: Array) -> Array:
	return ohne.filter(func(q): return fposmod(u_bei(q) - float(e[0]), ganz()) < float(e[1]))

func nimm_weg(k: Vector2i) -> void:
	ohne.append(k)

func leg_wieder(k: Vector2i) -> void:
	for e in engen:
		if fposmod(u_bei(k) - float(e[0]), ganz()) < float(e[1]):
			for q in _ohne_in(e):
				ohne.erase(q)

# Was dem zweiten Gleis auf diesem einzelnen Stueck im Weg ist: {"haus": [Ids], "wege": {Kachel: true}, "gleis": bool, "ort": Id}
func im_weg_hier(k: Vector2i) -> Dictionary:
	var f := {"haus": [], "wege": {}, "gleis": false, "ort": "", "land": false}
	for e in engen:
		if fposmod(u_bei(k) - float(e[0]), ganz()) >= float(e[1]):
			continue
		for i in int(float(e[1]) / SCHRITT) + 1:
			var y: float = zu_y(float(e[0]) + i * SCHRITT)
			if _am_bahnhof(y):
				continue
			for q in _rechts_felder(y):
				for oid in welt.haus_flaechen:
					var h: Array = welt.haus_flaechen[oid]
					if Rect2i(h[0], Vector2i(int(h[1]), int(h[2]))).has_point(q) and oid != "burg" and not welt.gleis_unter_bahnhof(q) and not f["haus"].has(oid):
						f["haus"].append(oid)
				if welt.schienen.has(q):
					f["gleis"] = true
				var li: int = welt.land_index_bei(q)
				if li >= 0 and (welt.land_fest(li) or str(welt.land[li][0]).begins_with("box_") or int(welt.land[li][2]) > 1):
					f["land"] = true
				if welt.orte_zu.has(q):
					f["ort"] = str(welt.orte_zu[q])
				if not _rechts_frei(y, {}, {}) and (welt.strassen.has(q) or welt.wege.has(q) or welt.radwege.has(q)) and not welt.orte_zu.has(q):
					f["wege"][q] = true
	return f

# Waehrend des Baus waechst es vom Bahnhof aus rundherum
func _gebaut(u: float) -> bool:
	return doppel_teil >= 1.0 or fposmod(u - lage(welt.bahn.weiche), ganz()) <= doppel_teil * ganz()

# Die Stuecke des zweiten Gleises; das am Bahnhof zeichnet _neben_linie samt den Weichen
func _doppel_linien() -> Array:
	var alle: Array = []
	var n: int = _doppelt.size()
	if n == 0:
		return alle
	var b = welt.bahn
	var schritt: float = ganz() / n
	var start: int = int(lage(b.weiche) / schritt)
	var l: Array = []
	for j in n + 1:
		var i: int = (start + j) % n
		var y: float = zu_y(i * schritt)
		var am_bhf: bool = y >= anfang and y <= ende and absf(y - b.weiche) < b.weiche_ende(y > b.weiche) + 0.3 and absf(_doppelt[i] - b.versatz(y) / b.NEBEN) < 0.12
		if j == n or am_bhf or not _gebaut(i * schritt) or _doppelt[i] <= 0.0 and _doppelt[(i + 1) % n] <= 0.0 and _doppelt[(i + n - 1) % n] <= 0.0:
			if l.size() > 1:
				alle.append(l)
			l = []
			continue
		l.append(punkt(y) + quer(y) * b.NEBEN * _doppelt[i])
	return alle

# Genau auf halbem Weg, damit beide Zuege gleich lang brauchen; steht dort etwas, ein Stueck daneben. true = hat sich geaendert
func fern_setzen() -> bool:
	var b = welt.bahn
	var neu := -1.0
	if b != null and b.hat_weiche() and (fern_merk > -900.0 or _fern_halt()):
		if fern_merk > -900.0:
			_fern_y = fern_merk
			fern_merk = -999.0
		neu = anfang - fern_zu_y(_fern_y)
	elif b != null and b.hat_weiche() and not doppel_fertig():
		var halb: float = b.stand() + b.WEICHE + 0.5
		var mitte: float = anfang + ende - b.weiche
		var d := 0.0
		while d < 24.0 and neu < 0.0:
			for s in [d, -d]:
				var y: float = clampf(mitte + s, anfang + halb, ende - halb)
				if neu < 0.0 and _fern_frei(y - halb, y + halb):
					_fern_y = y
					neu = anfang - fern_zu_y(y)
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

# Bis hierher sind Oberleitung oder zweites Gleis gerade gebaut (StadtProjekte.arbeitsort)
func baustelle(id: String, teil: float) -> Vector2:
	if id == "bahn":
		var l: Array = _teilstueck(maxf(teil, 0.01))
		return l[-1]
	var y: float = zu_y(lage(welt.bahn.weiche) + teil * ganz())
	return punkt(y) + quer(y) * welt.bahn.NEBEN

# In welche Richtung laeuft das Gleis an dieser Kachel? ZERO = in der Kurve, dort geht keine Strasse darueber
func laeuft_hier(k: Vector2i) -> Vector2i:
	var m := Vector2(k) + Vector2(0.5, 0.5)
	if welt.hochalm != null and Rect2i(welt.Hochalm.ORT, Vector2i.ONE * welt.Hochalm.GROESSE).has_point(k):
		return Vector2i.ZERO
	var xh: float = _ecke_x()
	if minf(absf(m.y - _oben), absf(m.y - _unten)) < 2.0:
		return Vector2i(1, 0) if m.x > minf(xh, _fern_x) + RADIUS + 1.0 and m.x < maxf(xh, _fern_x) - RADIUS - 1.0 else Vector2i.ZERO
	return Vector2i(0, 1) if absf(m.x - _fern_x) < 2.0 and m.y > _oben + RADIUS + 1.0 and m.y < _unten - RADIUS - 1.0 else Vector2i.ZERO

# Die Kachel mit dem Gleis selbst, zu einer Kachel direkt daneben
func auf_mitte(k: Vector2i) -> Vector2i:
	if laeuft_hier(k).x != 0:
		return Vector2i(k.x, floori(_oben if absf(k.y - _oben) < absf(k.y - _unten) else _unten))
	return Vector2i(floori(_fern_x), k.y)

# y (wie in punkt()) der naechsten Stelle des Gleises
func y_bei(p: Vector2) -> float:
	var nah := 0
	for i in _aussen.size():
		if p.distance_squared_to(_aussen[i]) < p.distance_squared_to(_aussen[nah]):
			nah = i
	var t: Vector2 = ((_aussen[mini(nah + 1, _aussen.size() - 1)] as Vector2) - _aussen[maxi(nah - 1, 0)]).normalized()
	return zu_y(float(_summe[nah]) + (p - (_aussen[nah] as Vector2)).dot(t))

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
	var unten: float = b.weiche_ende(true)
	var halb: float = (unten + b.weiche_ende(false)) / 2.0
	var n: int = int(halb * 6.0)
	for i in n + 1:
		var y: float = b.weiche + unten - 2.0 * halb * i / n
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
	_vorn = []
	_alles()
	_st.zeichne(self)
	_boegen_vorn.call_deferred(_vorn)

func _alles() -> void:
	for i in 2:
		if not _fluss[i].is_empty():
			var y: float = _oben if i == 0 else _unten
			var u := 0.0   # liegt hier auch das zweite Gleis?
			var seite: float = aussen if i == 0 else -aussen
			if not _doppelt.is_empty():
				var mitte := Vector2((float(_fluss[i][0]) + float(_fluss[i][1])) / 2.0, y)
				var nah := 0
				for j in _aussen.size():
					if mitte.distance_squared_to(_aussen[j]) < mitte.distance_squared_to(_aussen[nah]):
						nah = j
				u = welt.bahn.NEBEN if _gebaut(_summe[nah]) and _doppelt[int(float(_summe[nah]) / ganz() * _doppelt.size())] > 0.0 else 0.0
			var b: Array = [float(_fluss[i][0]) - 0.7, float(_fluss[i][1]) + 0.7, y, -0.55 - (u if seite < 0.0 else 0.0), 0.55 + (u if seite > 0.0 else 0.0)]
			_bruecke(b[0], b[1], b[2], b[3], b[4])
			_vorn.append(b)
	var gleise: Array = [[_linie, true]]
	var neben := _neben_linie()
	if not neben.is_empty():
		gleise.append([neben, false])
	for l in _doppel_linien():
		gleise.append([l, false, "zwei"])
	var fern := _fern_linie()
	if not fern.is_empty():
		gleise.append([fern, false])
	_st.zeichne(self)   # erst die Bruecken, dann der Kies
	var kies := Kiesbett.new()
	for h in welt.bahnhof_kies.values():   # im Modernen Bahnhof alles grau zwischen den Bahnsteigen
		var x: float = h[0] + 0.3
		while x < h[1] - 0.1:
			kies.strecke(welt, [Vector2(x, h[2]), Vector2(x, h[3])])
			x += 0.4
	for g in gleise:
		kies.strecke(welt, g[0], g[1], _ueber_fluss)
	kies.zeichne(self)
	for g in gleise:
		_schwellen(g[0], g[1])
	for g in gleise:
		for ab in [-0.17, 0.17]:
			var s := _versetzt(ab, g[0], g[1])
			_st.zug(s, Kiesbett.SCHIENE, 3.6)
			for i in s.size():
				s[i] += Vector2(0, -1.5)
			_st.zug(s, Kiesbett.SCHIENE_GLANZ, 1.6)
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
		var zwei: bool = g.size() > 2 and g[2] is String
		var mast := _versetzt(-0.5 if am_neben or zwei else 0.55, linie, g[1])   # am zweiten Gleis stehen die Masten rechts
		var innen: PackedVector2Array = PackedVector2Array() if am_neben or zwei or aussen < 0.0 else _versetzt(-0.55, linie, g[1])   # nicht zwischen den Gleisen
		for i in range(21 if am_neben else 0, linie.size() - (20 if am_neben else 0), 17 if am_neben else (6 if zwei else 3)):
			if not _ueber_fluss(linie[i]) and not Kiesbett.uebergang(welt, linie[i]):   # kein Mast auf der Strasse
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
	_st.viele(schwellen, Kiesbett.SCHWELLE_RAND, 5.4)
	_st.viele(schwellen, Kiesbett.SCHWELLE, 3.2)

func _ueber_fluss(p: Vector2) -> bool:
	var f: Array = _fluss[0 if p.y < 0.0 else 1]
	return not f.is_empty() and p.x > float(f[0]) - 0.7 and p.x < float(f[1]) + 0.7 and (p.y < -welt.RAND or p.y > welt.N + welt.RAND)

# Alte Eisenbahnbruecke aus gruenem Stahl (Wunsch des Nutzers 1.1.2027): Steinpfeiler, Fahrbahn und auf jeder Seite ein Fachwerkbogen.
# Der hintere Bogen liegt am Boden unter dem Zug, der vordere steht in Stuecken davor, damit der Zug dahinter faehrt.
# Gemalter Bogen von der Seite (docs/seilbahn_staumauer_bogen.md, BR2): assets/landschaft/bahnbruecke_bogen.png, ohne Bild gezeichnet
const BOGEN_BILD := "res://assets/landschaft/bahnbruecke_bogen.png"
const BOGEN_FELDER := 10
var _bogen_tex: Texture2D = null
const BOGEN_PROFIL := [0.0, 0.121, 0.188, 0.23, 0.254, 0.263, 0.254, 0.23, 0.188, 0.121, 0.0]   # Hoehe im gemalten Bild je Feld, mal Laenge
const BOGEN_HOCH := 112.0
const GRUEN := [Color(0.27, 0.44, 0.34), Color(0.40, 0.60, 0.47), Color(0.10, 0.17, 0.14), Color(0.20, 0.33, 0.26)]   # Flaeche, Licht, Umriss, dunkel
const TRAEGER := Vector2(0, 15)
var _bogen_knoten: Array = []
var _vorn: Array = []
var _bogen_stand: Array = []

func _bruecke(x0: float, x1: float, y: float, q0: float = -0.55, q1: float = 0.55) -> void:
	_st.zeichne(self)   # Gleise darunter zuerst
	_ufersteine(x0 + 0.5, y, q0, q1)
	_ufersteine(x1 - 0.5, y, q0, q1)
	_bogen(_st, x0, x1, y + q0, 0, BOGEN_FELDER, self)
	var v0: Vector2 = welt.iso(Vector2(x0, y + q1))
	var v1: Vector2 = welt.iso(Vector2(x1, y + q1))
	_st.flaeche(PackedVector2Array([v0, v1, v1 + TRAEGER * 1.6, v0 + TRAEGER * 1.6]), Color(0.05, 0.08, 0.08, 0.35))   # Schatten unter der Fahrbahn
	_st.flaeche(PackedVector2Array([welt.iso(Vector2(x0, y + q0)), welt.iso(Vector2(x1, y + q0)), v1, v0]), Color(0.38, 0.35, 0.31))
	var bohlen := PackedVector2Array()
	for i in range(1, 27):   # Holzbohlen zwischen den Traegern
		var x: float = lerpf(x0, x1, i / 27.0)
		bohlen.append_array([welt.iso(Vector2(x, y + q0)), welt.iso(Vector2(x, y + q1))])
	_st.viele(bohlen, Color(0.27, 0.24, 0.21), 1.6)

# Die Bruecke liegt an beiden Enden auf einem Haufen Natursteine mit Gras (1.1.2027, die eckigen Sockel sahen nicht natuerlich aus)
func _ufersteine(x: float, y: float, q0: float, q1: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(x * 100.0) + int(y * 10.0)
	var brocken = load("res://scripts/Hochalm.gd")
	for q in [q0 - 0.3, q1 + 0.3]:
		var orte: Array = []
		for i in 11:
			var ab := Vector2(rng.randf_range(-0.42, 0.42), rng.randf_range(-0.16, 0.16))
			orte.append([welt.iso(Vector2(x, y + q) + ab), lerpf(13.0, 5.0, absf(ab.x) / 0.42) * rng.randf_range(0.7, 1.25)])
		orte.sort_custom(func(u, v): return u[0].y < v[0].y)   # hintere zuerst
		for o in orte:
			brocken._brocken(self, o[0], o[1], rng)
		for i in 6:   # Gras zwischen den Steinen
			var g: Vector2 = welt.iso(Vector2(x + rng.randf_range(-0.55, 0.55), y + q + rng.randf_range(-0.05, 0.25)))
			for h in 4:
				_st.linie(g, g + Vector2((h - 1.5) * 3.0, -rng.randf_range(5.0, 11.0)), Color(0.38, 0.46, 0.24) if h % 2 == 0 else Color(0.52, 0.58, 0.30), 1.5)

# Stellt die vorderen Boegen auf; erst nach dem Zeichnen, denn dabei darf man keine Knoten anlegen
func _boegen_vorn(neu: Array) -> void:
	if neu == _bogen_stand:
		return
	_bogen_stand = neu
	for n in _bogen_knoten:
		if is_instance_valid(n):
			n.queue_free()
	_bogen_knoten.clear()
	for b in neu:   # [x0, x1, y, q0, q1]
		for i in BOGEN_FELDER:
			var n := Node2D.new()
			n.position.y = welt.iso(Vector2(lerpf(b[0], b[1], (i + 0.5) / BOGEN_FELDER), b[2] + b[4])).y + 10.0
			n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			n.draw.connect(func():
				n.draw_set_transform(-n.position)
				var st := Strich.new()
				if i in [3, 4, 5, 6, 7]:   # Querstreben oben zwischen den zwei Boegen
					var f: float = float(i) / BOGEN_FELDER
					var x: float = lerpf(b[0], b[1], f)
					var auf: Vector2 = _bogen_oben(f)
					if ResourceLoader.exists(BOGEN_BILD):
						auf = TRAEGER - Vector2(0, (BOGEN_PROFIL[i] - 0.012) * (welt.iso(Vector2(b[1], 0)) - welt.iso(Vector2(b[0], 0))).length())
					var vorn: Vector2 = welt.iso(Vector2(x, b[2] + b[4])) + auf
					var hinten: Vector2 = welt.iso(Vector2(x, b[2] + b[3])) + auf
					st.linie(vorn, hinten, GRUEN[2], 7.0)
					st.linie(vorn, hinten, GRUEN[0], 4.2)
				_bogen(st, b[0], b[1], b[2] + b[4], i, i + 1, n)
				st.zeichne(n))
			welt._ebene.add_child(n)
			_bogen_knoten.append(n)

func _bogen_oben(f: float) -> Vector2:
	return Vector2(0, -12.0 - BOGEN_HOCH * 4.0 * f * (1.0 - f))

# Ein Fachwerkbogen von Feld von bis Feld bis, y = Kachelreihe seiner Ebene
func _bogen(st, x0: float, x1: float, y: float, von: int, bis: int, ziel: CanvasItem) -> void:
	var unten := func(f: float) -> Vector2: return welt.iso(Vector2(lerpf(x0, x1, f), y))
	if ResourceLoader.exists(BOGEN_BILD):
		st.zeichne(ziel)
		if _bogen_tex == null:   # festhalten, sonst bleibt nur eine weisse Flaeche
			_bogen_tex = load(BOGEN_BILD)
		var tex: Texture2D = _bogen_tex
		var hoch := Vector2(0, -(welt.iso(Vector2(x1, y)) - welt.iso(Vector2(x0, y))).length() * tex.get_height() / tex.get_width())
		var a: float = float(von) / BOGEN_FELDER
		var b: float = float(bis) / BOGEN_FELDER
		var ua: Vector2 = unten.call(a) + TRAEGER
		var ub: Vector2 = unten.call(b) + TRAEGER
		ziel.draw_colored_polygon(PackedVector2Array([ua, ub, ub + hoch, ua + hoch]), Color.WHITE, PackedVector2Array([Vector2(a, 1), Vector2(b, 1), Vector2(b, 0), Vector2(a, 0)]), tex)
		return
	for lage in [[3.0, GRUEN[2]], [0.0, GRUEN[0]]]:   # erst der dunkle Umriss, dann die Farbe
		for i in range(von, bis):
			var f0: float = float(i) / BOGEN_FELDER
			var f1: float = float(i + 1) / BOGEN_FELDER
			var u0: Vector2 = unten.call(f0)
			var u1: Vector2 = unten.call(f1)
			var o0: Vector2 = u0 + _bogen_oben(f0)
			var o1: Vector2 = u1 + _bogen_oben(f1)
			var d: float = lage[0]
			var farbe: Color = lage[1]
			var schmal: Color = farbe if d > 0.0 else GRUEN[3]
			if i < BOGEN_FELDER / 2:   # Streben, zur Mitte hin geneigt
				st.linie(o0, u1, schmal, 2.6 + d * 0.7)
			else:
				st.linie(u0, o1, schmal, 2.6 + d * 0.7)
			st.linie(u0, o0, farbe, 4.2 + d * 0.8)
			if i == BOGEN_FELDER - 1:
				st.linie(u1, o1, farbe, 4.2 + d * 0.8)
			var mitte: Vector2 = unten.call((f0 + f1) / 2.0) + _bogen_oben((f0 + f1) / 2.0)   # der Bogen selbst, rund
			st.zug(PackedVector2Array([o0, mitte, o1]), farbe, 8.0 + d)
			var rand := Vector2(0, d / 2.0)
			st.flaeche(PackedVector2Array([u0 - rand, u1 - rand, u1 + TRAEGER + rand, u0 + TRAEGER + rand]), farbe)
	for i in range(von, bis):   # Licht und Nieten
		var f0: float = float(i) / BOGEN_FELDER
		var f1: float = float(i + 1) / BOGEN_FELDER
		var u0: Vector2 = unten.call(f0)
		var u1: Vector2 = unten.call(f1)
		var licht := Vector2(0, -2.5)
		st.zug(PackedVector2Array([u0 + _bogen_oben(f0) + licht, unten.call((f0 + f1) / 2.0) + _bogen_oben((f0 + f1) / 2.0) + licht, u1 + _bogen_oben(f1) + licht]), GRUEN[1], 1.8)
		st.linie(u0 + Vector2(0, 1.5), u1 + Vector2(0, 1.5), GRUEN[1], 1.6)
		for k in 5:
			st.kreis(u0.lerp(u1, (k + 0.5) / 5.0) + Vector2(0, 10), 1.0, GRUEN[2])
		if i > 0:
			st.kreis(u0 + _bogen_oben(f0), 2.2, GRUEN[1])