extends Node
# Ein Pendelzug auf den selbst gemalten Gleisen (Wunsch des Nutzers 22.12.2026):
# faehrt auf dem laengsten zusammenhaengenden Stueck (ohne Schienenkreis) hin und her.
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

# Gleicher Wert fuer dasselbe Gleisnetz, auch nach dem Laden
func signatur() -> int:
	var s := 0
	for k in welt.schienen:
		s = (s + hash("%d/%d/%d" % [k.x, k.y, int(welt.schienen[k])])) % 1000000007
	return s

func aufgestellt() -> bool:
	return int(map._ki_gesagt.get("zug_sig", -1)) == signatur()

# Die Weiche stellt Max von Hand: offen = sein Zug darf auf das grosse Gleis
func weiche_offen() -> bool:
	return bool(map._ki_gesagt.get("zug_weiche", false))

func hat_anschluss() -> bool:
	return welt.schienen.keys().any(func(k): return _weiche(k) != Vector2i.ZERO)

func zu_kurz() -> bool:
	return _strecke().size() < 4

func pruefen() -> void:
	_t = 0.0
	var sig: int = (signatur() * 2 + int(weiche_offen())) * 2 + int(_lang()) if aufgestellt() else -1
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
	if weiche_offen():
		_aufs_grosse_gleis(z, strecke)
	z.endlos = true
	z.anzahl = clampi(z.pfad.size() / 3, 1, 5 if _lang() else 4)   # bis zu vier Wagen, ab 2000 fuenf, so lang wie das Gleis es zulaesst
	z.elektrisch = strom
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

# Ueber die Weiche hinaus auf das grosse Gleis: derselbe Bogen, den Schienen.gd dort zeichnet, dann ein Stueck geradeaus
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
	z.gast_punkt = ecke
	for i in 9:
		var t: float = i / 8.0
		z.pfad.append(ecke.lerp(spitze, t).lerp(spitze.lerp(ziel, t), t))
	var ende: float = ziel.y + signf(dv.y) * 7.0
	for i in range(1, 8):
		z.pfad.append(Vector2(xh, ziel.y + signf(dv.y) * i))
	z.gast_bereich = Vector2(minf(spitze.y, ende), maxf(spitze.y, ende))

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

# Das laengste Stueck: von einem Ende zum anderen
func _strecke() -> Array:
	var ring := {}
	for s in map._awards.get("ring", {}).get("weg", []):
		ring[Vector2i(int(s[0]), int(s[1]))] = true
	var teile := {}
	for k in welt.schienen:
		if not ring.has(k):
			teile[k] = true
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
