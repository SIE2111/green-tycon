extends RefCounted
# Autos auf den Parkplaetzen (Wunsch des Nutzers 27.12.2026): Sie stehen lange, fahren dann hinaus in den Verkehr,
# und andere kommen von der Strasse herein. Nur Schmuck. Verkehr.gd ruft tick() auf.
# Eine Bucht ist Vector3i(x, y, 0 oder 1): zwei je Kachel, die Autos stehen in x-Richtung. Gefahren wird ueber freie
# Buchten; geparkt wird nur so, dass niemand eingesperrt ist.

const TEMPO := 0.55            # Kacheln je Sekunde
const DREHEN := 3.2            # Bogenmass je Sekunde
var steht: Array = [70.0, 320.0]   # Sekunden in der Bucht
var abstand: Array = [5.0, 14.0]   # Sekunden bis zum naechsten Auto
var voll := 0.6                # so viele Buchten sind hoechstens belegt
const SALDO := 4               # so viele Autos duerfen im Verkehr zu viel oder zu wenig sein

var verkehr
var plaetze: Array = []        # {k: {Kachel: true}, ein, dir, buchten, autos: {Bucht: Auto}, wer, takt}
var gesperrt: Dictionary = {}  # Strassenkachel, ueber die gerade ein Auto ein- oder ausfaehrt
var saldo := 0                 # hineingefahren minus hinausgefahren
var _stand := 0

func _init(v) -> void:
	verkehr = v

# Neu gemalte oder abgerissene Parkplaetze (alle 2 Sekunden)
func auffrischen() -> void:
	var w = verkehr.welt
	var alle: Array = w.strassen.keys().filter(func(k): return w.ist_parkplatz(k) and w.boden.get(k, "gras") != "wasser")
	alle.sort()
	var ein: Array = w._einfahrten()
	var stand: int = hash([alle, ein])
	if stand == _stand:
		return
	_stand = stand
	var alte := {}
	for p in plaetze:
		for b in p.autos:
			if p.autos[b] != p.wer:   # wer gerade faehrt, wird geloescht und darf nicht gemerkt bleiben: am iPhone stuerzte das Spiel ab (31.12.2026)
				alte[b] = p.autos[b]
		if p.wer != null:
			if p.wer.kommt:   # er zaehlt nicht mehr als geparkt: dafuer kommt wieder einer in den Verkehr
				saldo -= 1
			p.wer.queue_free()
	plaetze.clear()
	gesperrt.clear()
	var gesehen := {}
	for start in alle:
		if gesehen.has(start):
			continue
		var p := {"k": {start: true}, "ein": {}, "tor": null, "buchten": [], "autos": {}, "wer": null, "takt": randf_range(4.0, 25.0), "strasse": null, "zu": []}
		gesehen[start] = true
		var reihe: Array = [start]
		while not reihe.is_empty():
			var k: Vector2i = reihe.pop_back()
			for n in verkehr.SEITEN:
				if w.ist_parkplatz(k + n) and w.boden.get(k + n, "gras") != "wasser" and not gesehen.has(k + n):
					gesehen[k + n] = true
					p.k[k + n] = true
					reihe.append(k + n)
		for e in ein:
			if p.k.has(e[0]):
				p.ein[e[0]] = e[1]
				p.tor = e[0]
		_zufahrt(p)
		for k in p.k:
			if not p.ein.has(k):
				p.buchten.append(Vector3i(k.x, k.y, 0))
				p.buchten.append(Vector3i(k.x, k.y, 1))
		for b in p.buchten:   # wer schon da stand, bleibt
			if alte.has(b) and _geht_noch(p, b):
				p.autos[b] = alte[b]
				alte.erase(b)
		var mehr: Array = p.buchten.filter(func(b): return not p.autos.has(b))
		mehr.shuffle()
		for b in mehr:
			if p.autos.size() >= p.buchten.size() * voll * 0.85:
				break
			if _geht_noch(p, b):
				p.autos[b] = _auto(b)
		plaetze.append(p)
	for b in alte:
		alte[b].queue_free()

# Ein Sandparkplatz liegt auch an einem Sandweg (Wunsch des Nutzers 1.1.2027): Die Autos fahren ueber ihn zur Strasse.
# zu = Felder des Wegs von der Strasse bis zum Tor
func _zufahrt(p: Dictionary) -> void:
	if p.tor == null:
		return
	var w = verkehr.welt
	var start: Vector2i = p.tor + p.ein[p.tor]
	if w.strassen.has(start):
		p.strasse = start
		return
	var vor := {start: start}
	var reihe: Array = [start]
	while not reihe.is_empty() and vor.size() < 150:
		var k: Vector2i = reihe.pop_front()
		for n in verkehr.SEITEN:
			var u: Vector2i = k + n
			if vor.has(u) or p.k.has(u):
				continue
			if verkehr._ist_weg(u, true):
				p.strasse = u
				p.zu = [k]
				while vor[p.zu[-1]] != p.zu[-1]:
					p.zu.append(vor[p.zu[-1]])
				return
			if w.ist_sandweg(u) and not w.schienen.has(u) and (w.bahn == null or u.x != w.bahn.spalte):
				vor[u] = k
				reihe.append(u)

func _strasse(p: Dictionary) -> Vector2i:
	return p.strasse if p.get("strasse") != null else p.tor + p.ein[p.tor]

func _hin_zur_strasse(p: Dictionary) -> Vector2:   # Richtung vom letzten Feld davor auf die Strasse
	return Vector2(p.ein[p.tor]) if p.get("zu", []).is_empty() else Vector2(_strasse(p) - p.zu[0])

func _auto(b: Vector3i):
	var t = verkehr.Teilnehmer.new()
	_kleines(t)
	t.blick = Vector2(1 if randf() < 0.7 else -1, 0)
	t.parkt = true
	t.warten = randf_range(5.0, steht[1])
	verkehr.add_child(t)
	_setze(t, mitte(b))
	return t

func _kleines(t) -> void:   # kein Muell- oder Lieferwagen
	for i in 20:
		t.richte_ein("auto", verkehr._jahr)
		if passt(t):
			return

func passt(t) -> bool:
	return t.laenge() <= 0.69

func mitte(b: Vector3i) -> Vector2:
	return Vector2(b.x + 0.5, b.y + 0.265 + b.z * 0.47)

func _nachbarn(p: Dictionary, b: Vector3i) -> Array:
	return [Vector3i(b.x + 1, b.y, b.z), Vector3i(b.x - 1, b.y, b.z), Vector3i(b.x, b.y, 1 - b.z), Vector3i(b.x, b.y + (1 if b.z == 1 else -1), 1 - b.z)] \
		.filter(func(n): return p.k.has(Vector2i(n.x, n.y)))

# Alle freien Buchten, die man von der Einfahrt aus erreicht: Bucht -> Bucht davor
func _frei(p: Dictionary, zu: Dictionary) -> Dictionary:
	var vor := {}
	if p.tor == null:
		return vor
	var reihe: Array = []
	for z in [0, 1]:
		var b := Vector3i(p.tor.x, p.tor.y, z)
		vor[b] = b
		reihe.append(b)
	var i := 0
	while i < reihe.size():
		for n in _nachbarn(p, reihe[i]):
			if not vor.has(n) and not zu.has(n):
				vor[n] = reihe[i]
				reihe.append(n)
		i += 1
	return vor

# Kommen noch alle heraus, wenn hier auch einer steht?
func _geht_noch(p: Dictionary, b: Vector3i) -> bool:
	if p.tor == null:
		return true
	var zu: Dictionary = p.autos.duplicate()
	zu[b] = true
	var vor: Dictionary = _frei(p, zu)
	return zu.keys().all(func(c): return _nachbarn(p, c).any(func(n): return vor.has(n)))

# Weg zwischen Einfahrt und Bucht (ohne die Bucht selbst), von der Bucht aus gesehen; [] = geht nicht
func _weg(p: Dictionary, b: Vector3i) -> Array:
	var vor: Dictionary = _frei(p, p.autos)
	var best: Array = []
	for n in ([vor[b]] if vor.has(b) else _nachbarn(p, b).filter(func(x): return vor.has(x))):
		var l: Array = [n]
		while vor[l[-1]] != l[-1]:
			l.append(vor[l[-1]])
		while l.size() > 1 and l[-2].x == p.tor.x and l[-2].y == p.tor.y:   # auf der Einfahrt nicht noch die Spur wechseln
			l.pop_back()
		if best.is_empty() or l.size() < best.size():
			best = l
	return best

func tick(delta: float) -> void:
	for p in plaetze:
		for b in p.autos:
			p.autos[b].warten -= delta
		if p.wer != null:
			_fahren(p, delta)
			continue
		p.takt -= delta
		if p.takt > 0.0 or p.tor == null or p.has("strasse") and p.strasse == null:
			continue
		p.takt = randf_range(abstand[0], abstand[1])
		if p.autos.size() < p.buchten.size() * voll and saldo < SALDO and (saldo <= 0 or randf() < 0.5):
			_holen(p)
		var gehen: int = plaetze.filter(func(x): return x.wer != null and not x.wer.kommt).size()
		if saldo - gehen > -SALDO and p.autos.size() > p.buchten.size() * 0.25:
			_hinaus(p)

# Ein Auto aus der Naehe bekommt den Parkplatz als Ziel
func _holen(p: Dictionary) -> void:
	var s: Vector2i = _strasse(p)
	if verkehr._teile.any(func(t): return t.ziel_park == s):
		return
	var nah = null
	for t in verkehr._teile:
		if t.art == "auto" and t.fahrt.is_empty() and passt(t) and (nah == null or t.von.distance_squared_to(s) < nah.von.distance_squared_to(s)):
			nah = t
	if nah == null:
		return
	var f: Array = verkehr._fahrt(nah.nach, s)
	if f.is_empty() or f.size() > 60 or f[0] == nah.von:   # nicht auf der Strasse umdrehen
		return
	nah.fahrt = f
	nah.ziel_park = s

# Verkehr.gd: Das Auto ist auf einer neuen Kachel. true = es biegt jetzt auf den Parkplatz ab
func hinein(t) -> bool:
	if t.ziel_park != t.von or not plaetze.any(func(p): return p.tor != null and _strasse(p) == t.von):   # Parkplatz oder Ladepark?
		return false
	t.ziel_park = Vector2i(-9999, -9999)
	t.fahrt = []
	for p in plaetze:
		if p.tor == null or _strasse(p) != t.von or p.wer != null or p.autos.size() >= p.buchten.size() * voll:
			continue
		var vor: Dictionary = _frei(p, p.autos)
		var wahl: Array = p.buchten.filter(func(b): return vor.has(b) and _geht_noch(p, b))
		if wahl.is_empty():
			return false
		var b: Vector3i = wahl.pick_random()
		var weg: Array = _weg(p, b)
		weg.reverse()
		t.pfad_park = p.get("zu", []).map(func(k): return Vector2(k) + Vector2(0.5, 0.5))
		t.pfad_park.append(Vector2(p.tor) + Vector2(0.5, 0.5) + Vector2(p.ein[p.tor]) * 0.35)
		t.pfad_park.append_array(weg.map(mitte))
		t.pfad_park.append(mitte(b))
		t.ort_park = t.heck + t.blick * clampf(t.laenge() * 0.7, 0.25, 0.6) * 0.5 if t.heck != Vector2.INF else Vector2(t.von) + Vector2(0.5, 0.5)
		t.bucht = b
		t.kommt = true
		p.wer = t
		p.autos[b] = t
		t.warten = 9999.0
		gesperrt[t.von] = true
		saldo += 1
		return true
	return false

func _hinaus(p: Dictionary) -> void:
	var fertig: Array = p.autos.keys().filter(func(b): return p.autos[b].warten <= 0.0)
	if fertig.is_empty():
		return
	var b: Vector3i = fertig.pick_random()
	var t = p.autos[b]
	var weg: Array = _weg(p, b)
	if weg.is_empty():
		return
	var n := Vector2(p.ein[p.tor])
	var s := Vector2(_strasse(p)) + Vector2(0.5, 0.5)
	t.pfad_park = weg.map(mitte)
	t.pfad_park.append(Vector2(p.tor) + Vector2(0.5, 0.5) + n * 0.2)
	var zu: Array = p.get("zu", []).duplicate()
	zu.reverse()
	t.pfad_park.append_array(zu.map(func(k): return Vector2(k) + Vector2(0.5, 0.5)))
	n = _hin_zur_strasse(p)
	t.pfad_park.append(s - n * clampf(t.laenge() * 0.7, 0.25, 0.6) * 0.5)
	t.bucht = b
	t.kommt = false
	t.parkt = false
	p.wer = t

func _fahren(p: Dictionary, delta: float) -> void:
	var t = p.wer
	var ziel: Vector2 = t.pfad_park[0]
	var s: Vector2i = _strasse(p)
	if not t.kommt and t.pfad_park.size() == 1 and not gesperrt.has(s):   # erst schauen, ob die Strasse frei ist
		if verkehr._teile.any(func(a): return a.art in verkehr.Teilnehmer.FAHRZEUGE and (a.von == s or a.nach == s)):
			_setze(t, t.ort_park)
			return
		gesperrt[s] = true
	var weg: Vector2 = ziel - t.ort_park
	var d: Vector2 = weg.normalized() if weg.length() > 0.001 else t.blick
	if t.rueck == 0:   # aus der Bucht geht es rueckwaerts, wenn das Auto falsch herum steht
		t.rueck = 1 if not t.kommt and d.dot(t.blick) < -0.3 else -1
	var hin: Vector2 = t.blick if t.rueck == 1 else d
	if t.kommt and t.pfad_park.size() == 1 and weg.length() < 0.3:   # gerade in die Bucht stellen
		hin = Vector2(1.0 if t.blick.x >= 0.0 else -1.0, 0.0)
	t.blick = t.blick.rotated(clampf(t.blick.angle_to(hin), -DREHEN * delta, DREHEN * delta))
	t.ort_park = t.ort_park.move_toward(ziel, TEMPO * delta)
	t.schritt += delta
	_setze(t, t.ort_park)
	if t.ort_park.distance_to(ziel) > 0.001:
		return
	if t.kommt and t.pfad_park.size() == 1 and absf(t.blick.y) > 0.02:   # steht noch schief
		return
	t.pfad_park.pop_front()
	t.rueck = 0
	if t.kommt:
		gesperrt.erase(s)
	if not t.pfad_park.is_empty():
		return
	p.wer = null
	p.takt = randf_range(abstand[0], abstand[1])
	if t.kommt:
		t.parkt = true
		t.warten = randf_range(steht[0], steht[1])
		t.queue_redraw()
		return
	gesperrt.erase(s)
	p.autos.erase(t.bucht)
	saldo -= 1
	t.von = s   # weiter im Verkehr
	t.nach = verkehr._naechste(s, p.tor if p.get("zu", []).is_empty() else p.zu[0], true)
	t.anteil = 0.0
	t.richtung = t.blick
	t.heck = t.ort_park - t.blick * clampf(t.laenge() * 0.7, 0.25, 0.6) * 0.5
	t.spur = Vector2.ZERO
	verkehr._teile.append(t)

func _setze(t, k: Vector2) -> void:
	t.ort_park = k
	var ort: Vector2 = verkehr.welt.iso(k)
	var y: float = verkehr._vor_haeusern(k, ort.x, ort.y)
	t.position = Vector2(ort.x, y)
	t.hoehe = ort.y - y
	t.queue_redraw()

# Alte Autos weichen neuen Modellen
func erneuern() -> void:
	for p in plaetze:
		for b in p.autos:
			var t = p.autos[b]
			if t.parkt and t.veraltet(verkehr._jahr):
				_kleines(t)
