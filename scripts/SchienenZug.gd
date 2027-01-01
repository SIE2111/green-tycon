extends Node
# Ein Pendelzug auf den selbst gemalten Gleisen (Wunsch des Nutzers 22.12.2026):
# steht auf dem laengsten zusammenhaengenden Stueck (ohne Schienenkreis) und wartet, bis Max ihn losschickt.
# Schaut alle paar Sekunden, ob sich die Gleise geaendert haben.

const RICHTUNGEN := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var welt
var map
var _sig := -1
var _t := 0.0
var _zug = null

func _process(delta: float) -> void:
	_t += delta
	if _t < 2.0 or welt == null:
		return
	pruefen()
	_wege_neu()
	_signal_tipp()

# ---- Der grosse Zug biegt ab, wenn die Weiche zu Max' Gleis zeigt (Wunsch des Nutzers 29.12.2026; gefahren wird in Bahn.gd) ----
# je Weiche {"y": Spitze auf dem grossen Gleis, "richtung": nur wer so faehrt, biegt ab, "weg", "summe", "laenge",
# "durch": das andere Ende fuehrt wieder aufs grosse Gleis, bei "y2", "teilt": Max' Zug steht auch darauf}
var wege: Array = []
var _wege_sig := ""
var _gleis_sig := -1

func _wege_neu() -> void:
	if welt.bahn == null:
		return
	welt.bahn.eigen = self
	var zug: bool = _zug != null and is_instance_valid(_zug)
	var sig := "%d/%s/%d/%.1f" % [signatur(), weiche_offen(), _zug.anzahl if zug else 0, welt.bahn.weiche]
	if sig == _wege_sig:
		return
	_wege_sig = sig
	wege = []
	if not weiche_offen():
		return
	var teile: Dictionary = _teile()
	var ab: Array = teile.keys().filter(func(k): return _weiche(k) != Vector2i.ZERO)
	var steht := {}   # hier wartet Max' Zug, ganz hinten auf seinem Gleis
	var seine := {}
	if zug:
		var s: Array = _strecke()
		var lang := 0.0
		for i in s.size():
			if i > 0:
				lang += Vector2(s[i]).distance_to(Vector2(s[i - 1]))
			seine[s[i]] = true
			if lang <= _zug._spanne + 0.6:
				steht[s[i]] = true
	for k in ab:
		var b: Dictionary = _bogen(k)
		var bfs: Dictionary = _bfs(k, teile)
		var r: int = -int(b["vor"])
		var ende: Vector2i = bfs["letzt"]
		var e := {"y": (b["ziel"] as Vector2).y, "richtung": r, "durch": false, "teilt": bfs["vor"].keys().any(func(t): return seine.has(t))}
		if not e["teilt"]:
			for k2 in ab:
				if k2 == k or not bfs["vor"].has(k2):
					continue
				var b2: Dictionary = _bogen(k2)
				var y2: float = (b2["ziel"] as Vector2).y
				var m: float = welt.bahn.weiche if welt.bahn.hat_weiche() else welt.bahn.bahnhof.y + 2.0
				# nur vorwaerts hinaus, und der Halt im Bahnhof darf nicht uebersprungen werden
				if int(b2["vor"]) == r and (y2 - e["y"]) * r > 0.0 and not (m > minf(y2, e["y"]) - 9.0 and m < maxf(y2, e["y"]) + 9.0):
					e["durch"] = true
					e["y2"] = y2
					ende = k2
		var liste: Array = [ende]
		while liste[-1] != k:
			liste.append(bfs["vor"][liste[-1]])
		liste.reverse()
		var p: Array = b["bogen"].duplicate()   # von der Kachel k zum grossen Gleis
		p.reverse()
		for t in liste:
			if steht.has(t):
				break
			p.append(Vector2(t) + Vector2(0.5, 0.5))
		if e["durch"]:
			p.append_array(_bogen(ende)["bogen"])
		for _i in 2:   # Ecken abrunden wie in PendelZug.gd
			var q: Array = [p[0]]
			for i in p.size() - 1:
				q.append((p[i] as Vector2).lerp(p[i + 1], 0.25))
				q.append((p[i] as Vector2).lerp(p[i + 1], 0.75))
			q.append(p[-1])
			p = q
		var summe: Array = [0.0]
		for i in p.size() - 1:
			summe.append(float(summe[i]) + (p[i] as Vector2).distance_to(p[i + 1]))
		e["weg"] = p
		e["summe"] = summe
		e["laenge"] = summe[-1]
		if e["laenge"] >= 2.5:
			wege.append(e)

# Der Bogen von der Mitte der Kachelkante bis auf das grosse Gleis, so wie ihn Schienen.gd und Weichen.gd zeichnen
func _bogen(k: Vector2i) -> Dictionary:
	var d: Vector2i = _weiche(k)
	var xh: float = welt.bahn.bahnhof.x + welt.bahn.GLEIS
	var ecke: Vector2 = Vector2(k) + Vector2(0.5, 0.5) + Vector2(d) * 0.5
	var dv := Vector2(d).normalized()
	var spitze: Vector2 = ecke + dv * absf((xh - ecke.x) / dv.x)
	var ziel := Vector2(xh, spitze.y + signf(dv.y) * 0.6)
	var l: Array = []
	for i in 9:
		var t: float = i / 8.0
		l.append(ecke.lerp(spitze, t).lerp(spitze.lerp(ziel, t), t))
	return {"bogen": l, "ziel": ziel, "vor": signf(dv.y)}

# Max' Zug soll ganz hinten warten; true, wenn er dort steht (oder keiner da ist)
func platz_machen(an: bool) -> bool:
	if _zug == null or not is_instance_valid(_zug):
		return true
	_zug.halten = an
	return _zug.steht_hinten()

# Gleicher Wert fuer dasselbe Gleisnetz, auch nach dem Laden
func signatur() -> int:
	var s := 0
	for k in welt.schienen:
		s = (s + hash("%d/%d/%d" % [k.x, k.y, int(welt.schienen[k])])) % 1000000007
	return s

func aufgestellt() -> bool:
	return int(map._ki_gesagt.get("zug_sig", -1)) == signatur()

func nostalgie() -> bool:
	return bool(map._ki_gesagt.get("zug_nostalgie", false))

# Die Weiche stellt Max von Hand: offen = sein Zug darf auf das grosse Gleis
func weiche_offen() -> bool:
	return bool(map._ki_gesagt.get("zug_weiche", false))

func hat_anschluss() -> bool:
	return welt.schienen.keys().any(func(k): return _weiche(k) != Vector2i.ZERO)

# Max' Zug ist gerade auf dem grossen Gleis
func unterwegs() -> bool:
	return _zug != null and is_instance_valid(_zug) and _zug.draussen

# ---- Das Signal vor der Weiche (Wunsch des Nutzers 30.12.2026) ----
const KEINS := Vector2i(-9999, -9999)
const SIGNAL_NAH := 9        # so viele Felder vor der Weiche gehoert ein Signal noch zu ihr
var signal_k := KEINS
var _signal_sig := 0
var _str: Array = []

func signal_suchen() -> void:
	var da: bool = _zug != null and is_instance_valid(_zug)
	var sig: int = hash([signatur(), welt.signale.keys(), _zug.get_instance_id() if da else 0])
	if sig == _signal_sig:
		return
	_signal_sig = sig
	signal_k = KEINS
	_str = _strecke() if hat_anschluss() else []
	if _str.is_empty() or _weiche(_str[-1]) == Vector2i.ZERO:
		_str = []
		return
	for i in range(_str.size() - 1, maxi(-1, _str.size() - 1 - SIGNAL_NAH), -1):
		if signal_k == KEINS and welt.signale.has(_str[i]):
			signal_k = _str[i]
	if da:
		_zug.stopp_s = -1.0
		if signal_k != KEINS:
			var s: float = _zug.stelle(Vector2(signal_k) + Vector2(0.5, 0.5)) - _zug.VOR_SIGNAL
			if s >= _zug._spanne:   # sonst passt der Zug nicht davor
				_zug.stopp_s = s

# Der beste Platz dafuer: gleich vor der Weiche
func signal_platz() -> Vector2i:
	for i in range(_str.size() - 2, maxi(-1, _str.size() - 2 - SIGNAL_NAH), -1):
		if map._stellwerk.sperre(_str[i]) == "":
			return _str[i]
	return KEINS

func signal_fehlt() -> bool:
	return signal_k == KEINS and aufgestellt() and signal_platz() != KEINS

# Max' Zug ist gerade auf der Weiche oder gleich dort
func auf_weiche() -> bool:
	return unterwegs() and (_zug.rueck or _zug._s - _zug._spanne < _zug._ziel_s)

func signal_frei() -> bool:
	return auf_weiche() or welt.bahn != null and welt.bahn.auf_eigenem_gleis()

func _signal_tipp() -> void:
	if map._ki == null or map._ki_gesagt.has("weichen_signal") or map._ki._nachricht != "" or welt.SIM or not signal_fehlt():
		return
	map._ki_gesagt["weichen_signal"] = true
	map._ki.wichtig("🔴 Max, vor deine Weiche gehört ein Signal! Kommt auf dem großen Gleis ein Zug, steht es auf Rot und dein Zug wartet davor. So stoßen auch echte Züge nicht zusammen.", "🔴 Signal setzen (%d €)" % int(map.PLAN_PREIS["signal"]), func():
		if signal_fehlt():
			map._signal_setzen(signal_platz()))
	map._ki_oeffnen = true

func will_hinaus() -> bool:
	return _zug != null and is_instance_valid(_zug) and _zug.will_hinaus

func zu_kurz() -> bool:
	return _strecke().size() < 4

func pruefen() -> void:
	_t = 0.0
	var sig: int = hash([signatur(), _lang(), welt.bahn.weiche if welt.bahn != null else 0.0, welt.bahn.wagen_zahl if welt.bahn != null else 0, nostalgie()]) if aufgestellt() else -1
	if sig != -1 and unterwegs() and signatur() == _gleis_sig:
		return   # erst, wenn er wieder daheim ist
	_gleis_sig = signatur()
	if sig == _sig and (sig == -1 or is_instance_valid(_zug)):
		return
	_sig = sig
	if _zug != null and is_instance_valid(_zug):
		_zug.queue_free()
	_zug = null
	if sig == -1:
		return
	var strecke: Array = _strecke()
	if strecke.size() < 4:
		return
	var z = load("res://scripts/PendelZug.gd").new()
	z.welt = welt
	var punkte: Array = []
	var strom := true
	for k in strecke:
		punkte.append(Vector2(k) + Vector2(0.5, 0.5))
		if int(welt.schienen.get(k, 1)) != 2:
			strom = false
	z.pfad = punkte
	for i in strecke.size() - 1:   # faehrt er durch einen Bahnhof, sieht man ihn dort auf dem hinteren Gleis
		if absi(strecke[i].y - strecke[i + 1].y) > 2:
			for id in welt.bahnhoefe:
				var h: Array = welt.bahnhoefe[id]
				if Rect2i(h[0], Vector2i(h[1], h[1])).has_point((strecke[i] + strecke[i + 1]) / 2):
					z.bahnhof = Rect2(Vector2(h[0]), Vector2(h[1], h[1]))
					z.bahnhof_id = id
	_aufs_grosse_gleis(z, strecke)
	z.endlos = true
	var hoechstens: int = 5 if _lang() else 4
	if hat_anschluss():   # vorne bleibt Platz, damit der grosse Zug hereinkann
		var lang := 0.0
		for i in strecke.size() - 1:
			lang += Vector2(strecke[i]).distance_to(Vector2(strecke[i + 1]))
		hoechstens = clampi(int((lang - 2.5) / 2.15), 1, hoechstens)
	z.anzahl = clampi(strecke.size() / 3, 1, hoechstens)   # bis zu vier Wagen, ab 2000 fuenf, so lang wie das Gleis es zulaesst
	z.nostalgie = nostalgie()
	z.elektrisch = strom and not z.nostalgie   # die Dampflok faehrt auch unter dem Fahrdraht mit Dampf
	welt.add_child(z)
	_zug = z

# Ab 2000 haben alle Zuege einen Wagen mehr (Wunsch des Nutzers 29.12.2026)
func _lang() -> bool:
	return welt.verkehr != null and welt.verkehr._jahr >= 2000

# Richtung der Weiche von dieser Kachel zum grossen Gleis (ZERO = keine)
func _weiche(k: Vector2i) -> Vector2i:
	if welt.bahn != null:
		for d in welt.schraeg_von("gleis", k):
			if (k + d).x == welt.bahn.spalte and not welt.schienen.has(k + d):
				return d
	return Vector2i.ZERO

# Ueber die Weiche hinaus auf das grosse Gleis: derselbe Bogen, den Schienen.gd dort zeichnet, dann einmal rundherum
func _aufs_grosse_gleis(z, strecke: Array) -> void:
	var k: Vector2i = strecke[strecke.size() - 1]
	var d: Vector2i = _weiche(k)
	if d == Vector2i.ZERO:
		return
	var xh: float = welt.bahn.bahnhof.x + welt.bahn.GLEIS
	var ecke: Vector2 = Vector2(k) + Vector2(0.5, 0.5) + Vector2(d) * 0.5
	var dv := Vector2(d).normalized()
	var spitze: Vector2 = ecke + dv * absf((xh - ecke.x) / dv.x)
	var ziel := Vector2(xh, spitze.y + signf(dv.y) * 0.6)
	z.gast_i = strecke.size()
	z.gast_y = ziel.y
	z.vor = int(signf(dv.y))
	z.weiche_offen = weiche_offen
	for i in 9:
		var t: float = i / 8.0
		z.pfad.append(ecke.lerp(spitze, t).lerp(spitze.lerp(ziel, t), t))
	var b = welt.bahn
	if b.kreis == null or not welt.ring_pfad.is_empty():   # kein Kreis: nur ein Stueck geradeaus
		for i in range(1, 22):
			z.pfad.append(Vector2(xh, ziel.y + z.vor * i))
		return
	var ganz: float = b.ganz()
	z.runde_n = int(ganz)
	for i in range(1, z.runde_n + 25):
		var y: float = b.kreis.anfang + fposmod(ziel.y + z.vor * i * ganz / z.runde_n - b.kreis.anfang, ganz)
		z.pfad.append(b.kreis.punkt(y) + Vector2(b.versatz(y) if z.vor < 0 else 0.0, 0.0))   # im Bahnhof auf dem Gleis dieser Richtung

func _nachbarn(k: Vector2i, teile: Dictionary) -> Array:
	var l: Array = []
	for d in RICHTUNGEN:
		var t: Vector2i = k + d
		if welt._schienen_bild != null and (welt._schienen_bild._quer_im_block(k, d) or welt._schienen_bild._fest(k) or welt._schienen_bild._fest(t)):
			continue   # Gleise nebeneinander sind keine Verbindung
		if teile.has(t) and welt.gleis_trenn.get(k, Vector2i(9999, 9999)) != t:
			l.append(t)
	for d in welt.schraeg_von("gleis", k):
		var t2: Vector2i = k + d
		if teile.has(t2):
			l.append(t2)
	for id in welt.bahnhoefe:   # durch den Bahnhof auf die andere Seite, auf dem freien Gleis im Bild
		var h: Array = welt.bahnhoefe[id]
		var ab: Vector2i = k - (h[0] as Vector2i)
		if ab.x == h[2][0] and ab.y in [-1, int(h[1])]:
			var drueben: Vector2i = k + Vector2i(0, (int(h[1]) + 1) * (1 if ab.y < 0 else -1))
			if teile.has(drueben):
				l.append(drueben)
	return l

func _bfs(start: Vector2i, teile: Dictionary) -> Dictionary:
	var vor := {start: start}
	var reihe: Array = [start]
	var i := 0
	var letzt: Vector2i = start
	while i < reihe.size():
		var k: Vector2i = reihe[i]
		i += 1
		letzt = k
		for t in _nachbarn(k, teile):
			if not vor.has(t):
				vor[t] = k
				reihe.append(t)
	return {"vor": vor, "letzt": letzt, "n": reihe.size()}

# Alle eigenen Gleise ohne den alten Schienenkreis
func _teile() -> Dictionary:
	var ring := {}
	for s in map._awards.get("ring", {}).get("weg", []):
		ring[Vector2i(int(s[0]), int(s[1]))] = true
	var teile := {}
	for k in welt.schienen:
		if not ring.has(k):
			teile[k] = true
	return teile

# Das laengste Stueck: von einem Ende zum anderen
func _strecke() -> Array:
	var teile: Dictionary = _teile()
	var gesehen := {}
	var beste: Array = []
	for k in teile:   # ein Stueck mit Weiche zum grossen Gleis geht vor, die Weiche kommt ans Ende
		if _weiche(k) == Vector2i.ZERO:
			continue
		var w: Dictionary = _bfs(k, teile)
		var liste: Array = [w["letzt"]]
		while liste[liste.size() - 1] != k:
			liste.append(w["vor"][liste[liste.size() - 1]])
		if liste.size() > beste.size():
			beste = liste
	if beste.size() >= 4:
		return beste
	for k in teile:
		if gesehen.has(k):
			continue
		var b1: Dictionary = _bfs(k, teile)
		for t in b1["vor"]:
			gesehen[t] = true
		if int(b1["n"]) < 4 or int(b1["n"]) <= beste.size():
			continue
		var a: Vector2i = b1["letzt"]
		var b2: Dictionary = _bfs(a, teile)
		var weg: Array = []
		var p: Vector2i = b2["letzt"]
		while true:
			weg.append(p)
			if p == a:
				break
			p = b2["vor"][p]
		if weg.size() > beste.size():
			beste = weg
	return beste
