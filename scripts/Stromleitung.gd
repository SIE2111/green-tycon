extends Node
# Stromnetz (Wunsch des Nutzers 1.1.2027, Bogen ST1, tools/strom_schneiden.py): Alle fertigen Kraftwerke haengen an der
# Umspannstation, jedes ueber Holzmasten bis zum naechsten Punkt im Netz. Ist die Staumauer fertig, kommt die Hochspannung vom
# Krafthaus ueber Stahlmasten dazu. Die Draehte zeichnet das Spiel. Die Masten suchen sich freie Felder; baut Max dort etwas,
# ruecken sie von selbst zur Seite. Nur Schmuck.

const HausOrt := Vector2(838, 700)          # dort gehen die Draehte am Krafthaus ab (Punkt in schlucht.png)
const ZIEL := Vector2i(44, -7)              # hier etwa steht die Umspannstation
const STADT := Vector2i(34, 4)              # dorthin laufen die Holzmasten
const ABSTAND := 6.0                        # Kacheln von Mast zu Mast
const HOLZ_ABSTAND := 5.5
const KEIN := Vector2i(9999, 9999)          # kein freies Feld gefunden
# [Bild, Mass, Fuss im Bild, Haken im Bild]
const ARTEN := {
	"mast": ["strommast", 0.34, Vector2(200, 780), [Vector2(72, 300), Vector2(32, 475), Vector2(325, 180), Vector2(367, 305)]],
	"holz": ["holzmast", 0.18, Vector2(140, 688), [Vector2(42, 115), Vector2(95, 88), Vector2(238, 12)]],
	"station": ["umspannstation", 0.42, Vector2(345, 330), [Vector2(305, 45), Vector2(350, 15), Vector2(388, 37), Vector2(428, 60)]],
}

var welt = null
var haus_ort := Vector2.ZERO   # Kachelmitte vom Schalthaus neben der Station
var teile: Array = []      # [Art, Kachel, gespiegelt]
var leitungen: Array = []  # [Nummer in teile, Nummer in teile]
var anschluesse: Array = [] # [Nummer in teile, Kachelmitte Kraftwerk, Groesse]
var kraftwerke: Array = []  # [Kachel, Groesse] aller fertigen Kraftwerke (BuildingMap._strom_anschliessen)
var stationen: Array = []    # Kachel je Umspannstation, die erste ist die grosse
var wasser := false        # Staumauer fertig?
var _knoten: Array = []
var _draehte: Node2D = null
var _sig := 0
var _takt := 0.0

func setzen(neue: Array, mit_wasser: bool) -> void:
	if neue != kraftwerke or mit_wasser != wasser:
		kraftwerke = neue
		wasser = mit_wasser
		_takt = 0.0

func _process(delta: float) -> void:
	_takt -= delta
	if _takt > 0.0:
		return
	_takt = 3.0
	neu()

func neu() -> void:
	var sig: int = hash([welt.strassen.size(), welt.haus_flaechen.size(), welt.land.size(), welt.schienen.size(), welt.wege.size(), welt.bach.size(), welt.wanderwege.size(), kraftwerke, wasser, welt.stromnetz])
	if sig != _sig:
		_sig = sig
		_bauen()

# Umspannstation oder Schalthaus unter diesem Punkt der Karte?
func unter(p: Vector2) -> bool:
	return _knoten.any(func(n): return n is Sprite2D and n.has_meta("station") and (n as Sprite2D).get_rect().has_point((p - n.position) / n.scale))

# Welcher Mast oder welche Station liegt unter diesem Punkt? Nummer in teile, sonst -1
func teil_bei(p: Vector2) -> int:
	for i in teile.size():
		var d: Vector2 = p - welt.iso(teile[i][1])
		var r: Rect2 = {"station": Rect2(-95, -110, 190, 150), "holz": Rect2(-11, -120, 22, 128), "mast": Rect2(-22, -225, 44, 235)}[teile[i][0]]
		if r.has_point(d):
			return i
	return -1

# Ist k frei fuer ein Teil mit g mal g Feldern? ohne: dieses Teil zieht gerade um
func ist_frei(k: Vector2i, g: int, ohne: int = -1) -> bool:
	var zu: Dictionary = _besetzt()
	for i in teile.size():
		if i == ohne:
			continue
		var t: Vector2i = Vector2i((teile[i][1] as Vector2).floor())
		for x in range(-1, 2) if teile[i][0] == "station" else [0]:
			for y in range(-1, 2) if teile[i][0] == "station" else [0]:
				zu[t + Vector2i(x, y)] = true
	return _passt(k, g, zu)

func _passt(t: Vector2i, groesse: int, zu: Dictionary) -> bool:
	for x in groesse:
		for y in groesse:
			var f: Vector2i = t + Vector2i(x, y)
			if zu.has(f) or welt.boden.get(f, "gras") != "gras" or welt.draussen_zu(f) or welt.baum_zu_nah(f):
				return false
	return true

func _besetzt() -> Dictionary:
	var l: Dictionary = welt.land_felder()
	for d in [welt.strassen, welt.schienen, welt.wege, welt.bach, welt.wanderwege, welt.orte_zu]:
		l.merge(d)
	for h in welt.haus_flaechen.values():
		for x in int(h[1]):
			for y in int(h[1]):
				l[(h[0] as Vector2i) + Vector2i(x, y)] = true
	for b in welt.bahnhof_kies.values():   # lange Bahnsteige am Modernen Bahnhof
		for x in range(int(b[0]) - 1, int(b[1]) + 2):
			for y in range(int(b[2]) - 5, int(b[3]) + 6):
				l[Vector2i(x, y)] = true
	return l

# Naechstes freies Quadrat (groesse) um k
func _frei(k: Vector2i, groesse: int, zu: Dictionary) -> Vector2i:
	for r in 9:
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var t: Vector2i = k + Vector2i(dx, dy)
				if _passt(t, groesse, zu):
					return t
	return KEIN

func _bauen() -> void:
	_weg()
	teile = []
	leitungen = []
	anschluesse = []
	stationen = []
	var hand: Dictionary = welt.stromnetz
	var eigene = hand["stationen"]
	if not wasser and kraftwerke.is_empty() and hand["masten"].is_empty() and (eigene == null or eigene.is_empty()):
		return
	var zu: Dictionary = _besetzt()
	for k in hand["masten"]:   # dort kommt nichts anderes hin
		zu[k] = true
	if eigene != null and eigene.is_empty() or eigene == null and not wasser and kraftwerke.is_empty():   # keine Umspannstation: nur Max' Masten, untereinander verbunden
		_hand_masten([], zu)
		_zeigen_neu(Vector2.ZERO)
		return
	var station: Vector2i = ZIEL if eigene == null else eigene[0]
	station = _frei(station, 3, zu)
	if station == KEIN:
		station = ZIEL
	stationen.append(station if eigene == null else eigene[0])
	var bis := Vector2(station) + Vector2(1.5, 1.5)
	for x in 3:   # Station und Schalthaus: dort kommt kein Mast hin
		for y in 3:
			zu[station + Vector2i(x, y)] = true
	var haus: Vector2i = _frei(station + Vector2i(-1, 3), 2, zu)
	if haus == KEIN:
		haus = station + Vector2i(-1, 3)
	haus_ort = Vector2(haus) + Vector2(1.0, 1.0)
	for x in 2:
		for y in 2:
			zu[haus + Vector2i(x, y)] = true
	teile.append(["station", bis, false])
	var weitere: Array = []
	for s in [] if eigene == null else eigene.slice(1):   # Max' weitere Umspannstationen
		stationen.append(s)
		var so: Vector2i = _frei(s, 3, zu)
		if so == KEIN:
			continue
		for x in 3:
			for y in 3:
				zu[so + Vector2i(x, y)] = true
		weitere.append(teile.size())
		teile.append(["station", Vector2(so) + Vector2(1.5, 1.5), false])
	var start := Vector2.ZERO
	if wasser and welt.hochalm != null and welt.hochalm.schlucht != null:
		start = welt.hochalm.schlucht_ort(HausOrt)
		var d: Vector2 = start - welt.iso(welt.Hochalm.SCHLUCHT) + Vector2(0, 40)
		var von: Vector2 = welt.Hochalm.SCHLUCHT + Vector2(d.x / 64.0 + d.y / 32.0, d.y / 32.0 - d.x / 64.0)   # Kachel unter dem Krafthaus
		var n: int = maxi(1, int(von.distance_to(bis) / ABSTAND))
		var davor := -1
		for i in n:
			var nr: int = _mast("mast", von.lerp(bis, (i + 0.35) / n), zu, von if davor < 0 else teile[davor][1])
			if nr < 0:
				continue
			if davor >= 0:
				leitungen.append([davor, nr])
			davor = nr
		if davor >= 0:
			leitungen.append([davor, 0])
		else:
			start = Vector2.ZERO
	var netz: Array = [0]   # hier kann eine Holzleitung abzweigen
	for w in weitere:   # Hochspannung zur naechsten Station
		var nah: int = 0
		for o in [0] + weitere:
			if o < w and teile[o][1].distance_to(teile[w][1]) < teile[nah][1].distance_to(teile[w][1]):
				nah = o
		var a: Vector2 = teile[nah][1]
		var b: Vector2 = teile[w][1]
		var n: int = int(a.distance_to(b) / ABSTAND)
		var davor: int = nah
		for i in n:
			var nr: int = _mast("mast", a.lerp(b, (i + 1.0) / (n + 1.0)), zu, teile[davor][1])
			if nr >= 0:
				leitungen.append([davor, nr])
				davor = nr
		leitungen.append([davor, w])
		netz.append(w)
	_hand_masten(netz, zu)
	var m: int = maxi(1, int(bis.distance_to(Vector2(STADT)) / 4.5))
	var davor_stadt := 0
	for i in mini(m, 4):
		var nr: int = _mast("holz", bis.lerp(Vector2(STADT), (i + 1.0) / m), zu, teile[davor_stadt][1])
		if nr >= 0:
			leitungen.append([davor_stadt, nr])
			davor_stadt = nr
			netz.append(nr)
	var offen: Array = kraftwerke.map(func(k): return [Vector2(k[0]) + Vector2.ONE * float(k[1]) / 2.0, float(k[1])])
	offen.sort_custom(func(a, b): return a[0].distance_squared_to(bis) < b[0].distance_squared_to(bis))
	for k in offen:
		var mitte: Vector2 = k[0]
		var nah: int = netz[0]
		for i in netz:
			if teile[i][1].distance_to(mitte) < teile[nah][1].distance_to(mitte):
				nah = i
		var ziel: Vector2 = mitte + (teile[nah][1] - mitte).limit_length(k[1] / 2.0 + 0.8)   # Mast gleich neben dem Werk
		var weit: float = teile[nah][1].distance_to(ziel)
		var schritte: int = maxi(1, int(ceil(weit / HOLZ_ABSTAND)))
		var von_k: Vector2 = teile[nah][1]
		var letzt: int = nah
		for i in schritte:
			var nr: int = _mast("holz", von_k.lerp(ziel, (i + 1.0) / schritte), zu, teile[letzt][1])
			if nr >= 0:
				leitungen.append([letzt, nr])
				letzt = nr
				netz.append(nr)
		anschluesse.append([letzt, mitte, k[1]])
	_zeigen_neu(start)

# Masten, die Max aufgestellt hat: Jeder verbindet sich mit dem naechsten Mast oder der naechsten Station, hoechstens 9 Felder weit,
# und schliesst so auch zwei Leitungen zusammen
const HAND_WEIT := 9.0
func _hand_masten(netz: Array, zu: Dictionary) -> void:
	var gruppe: Dictionary = {}   # Nummer -> Gruppe, die schon verbunden ist
	for i in teile.size():
		gruppe[i] = 0
	for k in welt.stromnetz["masten"]:
		if not _passt(k, 1, _besetzt()):
			continue
		var nr: int = teile.size()
		var ort: Vector2 = Vector2(k) + Vector2(0.5, 0.5)
		var nah: Dictionary = {}   # Gruppe -> naechstes Teil
		for i in nr:
			var d: float = teile[i][1].distance_to(ort)
			if d <= HAND_WEIT and (not nah.has(gruppe[i]) or d < teile[nah[gruppe[i]]][1].distance_to(ort)):
				nah[gruppe[i]] = i
		var r: Vector2 = Vector2.RIGHT if nah.is_empty() else ort - teile[nah.values()[0]][1]
		teile.append([welt.stromnetz["masten"][k], ort, absf(r.y) > absf(r.x)])
		gruppe[nr] = nr + 1000
		for g in nah:
			leitungen.append([nah[g], nr])
			for i in gruppe.keys():
				if gruppe[i] == g:
					gruppe[i] = nr + 1000
	if not netz.is_empty():
		for i in gruppe:
			if gruppe[i] == gruppe[0] and not i in netz and teile[i][0] == "holz":
				netz.append(i)

# Mast auf dem naechsten freien Feld bei p; Querarme quer zur Leitung. Gibt die Nummer in teile zurueck (-1: kein Platz)
func _mast(art: String, p: Vector2, zu: Dictionary, davor: Vector2) -> int:
	var f: Vector2i = _frei(Vector2i(p.floor()), 1, zu)
	if f == KEIN:
		return -1
	zu[f] = true
	if welt.stromnetz["weg"].has(f):   # den hat Max entfernt: der Draht geht darueber hinweg
		return -1
	var k: Vector2 = Vector2(f) + Vector2(0.5, 0.5)
	var r: Vector2 = k - davor
	teile.append([art, k, absf(r.y) > absf(r.x)])
	return teile.size() - 1

func _haken(t: Array) -> Array:
	var a: Array = ARTEN[t[0]]
	var fuss: Vector2 = welt.iso(t[1])
	return a[3].map(func(h): return fuss + (h - a[2]) * Vector2(-1.0 if t[2] else 1.0, 1.0) * a[1])

func _zeigen_neu(start: Vector2) -> void:
	for t in teile:
		var a: Array = ARTEN[t[0]]
		var s := Sprite2D.new()
		s.texture = load("res://assets/landschaft/%s.png" % a[0])
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		s.centered = false
		s.flip_h = t[2]
		s.offset = Vector2(-(s.texture.get_width() - a[2].x), -a[2].y) if t[2] else -a[2]
		s.scale = Vector2.ONE * float(a[1])
		if t[0] == "mast":
			s.self_modulate = Color(0.72, 0.74, 0.8)   # dunkler, sonst verschwindet das feine Gitter in der Wiese
		if t[0] == "station":
			s.set_meta("station", true)
		s.position = welt.iso(t[1])
		welt._ebene.add_child(s)
		_knoten.append(s)
	if not stationen.is_empty():
		_haus()
	var seile: Array = []   # [von, bis, Durchhang]
	var haken: Array = teile.map(_haken)
	var geruest: Array = []
	if start != Vector2.ZERO:   # Hochspannung vom Wasserkraftwerk: Sie endet am Geruest
		var vorletzt: int = -1
		for l in leitungen:
			if l[1] == 0:
				vorletzt = l[0]
		geruest = _geruest(teile[0], (teile[0][1] - teile[vorletzt][1]).normalized())
		_spannen(seile, geruest, haken[0], 6.0)   # kurz hinunter zum Trafo
		var erste: int = 0
		while teile[erste][0] != "mast":
			erste += 1
		_spannen(seile, [start, start + Vector2(4, 3), start + Vector2(8, 6), start + Vector2(12, 9)], haken[erste], 14.0)
	for l in leitungen:
		var bei: Array = geruest if l[1] == 0 and not geruest.is_empty() else haken[l[1]]
		var ab: Array = geruest if l[0] == 0 and teile[l[1]][0] == "mast" and not geruest.is_empty() and teile[0][0] == "station" else haken[l[0]]
		_spannen(seile, ab, bei, 14.0)
	for a in anschluesse:   # vom letzten Mast hinunter ins Werk
		var ende: Vector2 = a[1] + (teile[a[0]][1] - a[1]).limit_length(float(a[2]) * 0.25)
		var p: Vector2 = welt.iso(ende) + Vector2(0, -40)
		_spannen(seile, haken[a[0]], [p + Vector2(-7, 0), p, p + Vector2(7, 0)], 8.0)
	_draehte = Node2D.new()
	_draehte.z_index = 3   # hoch oben, ueber Haeusern und Baeumen
	_draehte.draw.connect(func():
		for s in seile:
			var p := PackedVector2Array()
			var durch: float = minf(s[2], s[0].distance_to(s[1]) * 0.06)
			for i in 13:
				p.append((s[0] as Vector2).lerp(s[1], i / 12.0) + Vector2(0, durch * 4.0 * (i / 12.0) * (1.0 - i / 12.0)))
			_draehte.draw_polyline(p, Color(0.25, 0.26, 0.3, 0.75), 0.9, true))
	welt._ebene.add_child(_draehte)

# Schalthaus mit Kiesweg zur Station (Wunsch des Nutzers 1.1.2027), Bild aus tools/strom_schneiden.py
func _haus() -> void:
	var station: Vector2 = welt.iso(teile.filter(func(t): return t[0] == "station")[0][1])
	var tuer: Vector2 = welt.iso(haus_ort) + Vector2(-23, 15)
	var weg := Node2D.new()
	weg.position.y = minf(station.y, tuer.y) - 60.0   # liegt unter allem, was hier steht
	weg.draw.connect(func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		var von: Vector2 = tuer - weg.position
		var nach: Vector2 = station + Vector2(-40, 30) - weg.position
		for i in 60:
			var q: Vector2 = von.lerp(nach, i / 59.0) + Vector2(rng.randf_range(-7, 7), rng.randf_range(-4, 4) + sin(i / 59.0 * PI) * 22.0)
			weg.draw_circle(q, rng.randf_range(5, 10), Color(0.66, 0.62, 0.52, 0.55))
		for i in 70:
			var q: Vector2 = von.lerp(nach, rng.randf()) + Vector2(rng.randf_range(-8, 8), rng.randf_range(-4, 4))
			weg.draw_circle(q + Vector2(0, sin(clampf((q.x - von.x) / (nach.x - von.x), 0.0, 1.0) * PI) * 22.0), rng.randf_range(1, 2.2), Color(0.5, 0.47, 0.4, 0.8)))
	welt._ebene.add_child(weg)
	_knoten.append(weg)
	var s := Sprite2D.new()
	s.texture = load("res://assets/landschaft/umspann_haus.png")
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.centered = false
	s.offset = Vector2(-300, -470)
	s.scale = Vector2.ONE * 0.22   # Tuer so hoch wie bei den Nachbarn (Meldung des Nutzers 1.1.2027)
	s.set_meta("station", true)
	s.position = welt.iso(haus_ort)
	welt._ebene.add_child(s)
	_knoten.append(s)

# Jeder Draht zum passenden Haken: beide Seiten quer zur Leitung sortiert, so kreuzt sich nichts
func _spannen(seile: Array, von: Array, bis: Array, durch: float) -> void:
	var mitte := func(a: Array) -> Vector2: return a.reduce(func(s, q): return s + q, Vector2.ZERO) / a.size()
	var r: Vector2 = (mitte.call(bis) - mitte.call(von)).normalized()
	var quer := func(a: Vector2, b: Vector2) -> bool: return r.cross(a) < r.cross(b)
	var v: Array = von.duplicate()
	var z: Array = bis.duplicate()
	v.sort_custom(quer)
	z.sort_custom(quer)
	var n: int = mini(v.size(), z.size())
	for i in n:
		seile.append([v[i * v.size() / n], z[i * z.size() / n], durch])

# Stahlgeruest an der Umspannstation: dort endet die Hochspannung. Gibt die vier Punkte der Isolatoren zurueck
func _geruest(t: Array, r: Vector2) -> Array:
	var k: Vector2 = t[1] - r * 1.25
	var q := Vector2(-r.y, r.x) * 0.95
	var a: Vector2 = welt.iso(k - q)
	var b: Vector2 = welt.iso(k + q)
	var hoch := Vector2(0, -96)
	var n := Node2D.new()
	n.position = (a + b) / 2.0
	a -= n.position
	b -= n.position
	var punkte: Array = []
	for i in 4:
		punkte.append(a.lerp(b, 0.12 + i * 0.253) + hoch + Vector2(0, 11))
	n.draw.connect(func():
		var rand := Color(0.17, 0.18, 0.2)
		var stahl := Color(0.56, 0.58, 0.6)
		var stab := func(von: Vector2, bis: Vector2, dick: float):
			n.draw_line(von, bis, rand, dick + 1.6, true)
			n.draw_line(von, bis, stahl, dick, true)
		for fuss in [a, b]:
			n.draw_rect(Rect2(fuss + Vector2(-8, -3), Vector2(16, 7)), Color(0.72, 0.71, 0.66))
			n.draw_rect(Rect2(fuss + Vector2(-8, -3), Vector2(16, 7)), rand, false, 1.0)
			for s in [-5.0, 5.0]:
				stab.call(fuss + Vector2(s, 0), fuss + hoch + Vector2(s * 0.5, -6), 1.8)
			for i in 6:
				var y: float = i / 6.0
				var seite: float = 1.0 if i % 2 == 0 else -1.0
				stab.call(fuss + hoch * y + Vector2(-5.0 * seite * (1.0 - y * 0.5), 0), fuss + hoch * (y + 1.0 / 6.0) + Vector2(5.0 * seite * (1.0 - y * 0.5), 0), 1.0)
		stab.call(a + hoch, b + hoch, 2.2)
		stab.call(a + hoch + Vector2(0, -9), b + hoch + Vector2(0, -9), 1.6)
		for i in 9:
			stab.call(a.lerp(b, i / 9.0) + hoch + Vector2(0, -9.0 * (i % 2)), a.lerp(b, (i + 1) / 9.0) + hoch + Vector2(0, -9.0 * ((i + 1) % 2)), 1.0)
		for p in punkte:
			n.draw_line(p + Vector2(0, -11), p, rand, 1.5)
			for j in 3:
				n.draw_circle(p + Vector2(0, -8 + j * 3.5), 2.6, Color(0.45, 0.25, 0.17)))
	welt._ebene.add_child(n)
	_knoten.append(n)
	return punkte.map(func(p): return p + n.position)

func _weg() -> void:
	for n in _knoten:
		if is_instance_valid(n):
			n.queue_free()
	_knoten.clear()
	if _draehte != null and is_instance_valid(_draehte):
		_draehte.queue_free()
	_draehte = null

func _exit_tree() -> void:
	_weg()
