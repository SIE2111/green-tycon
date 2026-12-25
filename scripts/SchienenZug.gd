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
	_t = 0.0
	var sig: int = hash([welt.schienen.size(), welt.bahnhoefe]) % 100003
	for k in welt.schienen:
		sig = sig * 31 + (k.x * 7 + k.y * 13 + int(welt.schienen[k])) % 100003
	if sig == _sig and (_zug == null or is_instance_valid(_zug)):
		return
	_sig = sig
	if _zug != null and is_instance_valid(_zug):
		_zug.queue_free()
	_zug = null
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
	z.endlos = true
	z.anzahl = 2 if strecke.size() >= 6 else 1
	z.elektrisch = strom
	welt.add_child(z)
	_zug = z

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
