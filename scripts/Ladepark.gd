extends "res://scripts/Parken.gd"
# E-Autos fahren in den Ladepark, laden an einer Saeule und fahren wieder hinaus (Wunsch des Nutzers 30.12.2026).
# Faehrt wie auf den Parkplaetzen (Parken.gd), nur mit festen Plaetzen aus dem gemalten Bild. Die Strasse vor der Einfahrt
# baut Busbahnhof.gd, das Bild ohne Symbole und den vorderen Teil macht tools/ladepark_spur.py. Nur Schmuck.

const TYP := "ladepark"
const LADEN := [28.0, 75.0]    # Sekunden an der Saeule
# Punkte im Bild ladepark_1.png: bei einem neuen Bild neu ablesen
const PLATZ := [Vector2(205, 298), Vector2(251, 272), Vector2(298, 246), Vector2(345, 221), Vector2(391, 196),   # unter dem Dach
	Vector2(296, 339), Vector2(345, 315), Vector2(391, 290)]   # an der Insel
const SPUR := [Vector2(245, 335), Vector2(420, 234)]   # Fahrspur in der Mitte, von der Einfahrt nach hinten
const TOR := Vector2(205, 371)                          # Mitte der Einfahrt

var orte: Array = []           # [Kennung, Kachel], setzt Busbahnhof.gd
var _punkt: Dictionary = {}    # Bucht -> Stelle auf der Karte; z ab 100 = Fahrspur vor dem Platz, 200 = Einfahrt
var _haus: Dictionary = {}     # Kachel -> Kennung
var _uhr := 0.0

func _init(v) -> void:
	super(v)
	steht = LADEN
	voll = 0.8
	abstand = [2.0, 6.0]

# Strassenkachel vor der Einfahrt, sie liegt vorne links
static func einfahrt(k: Vector2i, g: int) -> Vector2i:
	return k + Vector2i(1, g)

func auffrischen() -> void:
	var w = verkehr.welt
	var da: Array = orte.filter(func(o): return w._knoten.has(o[0]) and not w.umbau_orte.has(o[0]) and w._knoten[o[0]].has_meta("bilder"))
	var stand: int = hash(da)
	if stand == _stand:
		return
	_stand = stand
	for p in plaetze:
		if p.wer != null:
			gesperrt.erase(p.tor + p.ein[p.tor])
			if not p.autos.values().has(p.wer):
				p.wer.queue_free()
		for b in p.autos:
			p.autos[b].queue_free()
	plaetze.clear()
	_punkt.clear()
	_haus.clear()
	for o in da:
		var k: Vector2i = o[1]
		var ein: Vector2i = einfahrt(k, 3)
		var p := {"k": {}, "ein": {ein + Vector2i(0, -1): Vector2i(0, 1)}, "tor": ein + Vector2i(0, -1), "buchten": [], "autos": {}, "wer": null, "takt": randf_range(3.0, 8.0)}
		_haus[k] = o[0]
		var a: Vector2 = _karte(o[0], SPUR[0])
		var b: Vector2 = _karte(o[0], SPUR[1])
		_punkt[Vector3i(k.x, k.y, 200)] = Vector2(a.x, _karte(o[0], TOR).y - 0.25)
		for i in PLATZ.size():
			var ort: Vector2 = _karte(o[0], PLATZ[i])
			p.buchten.append(Vector3i(k.x, k.y, i))
			_punkt[Vector3i(k.x, k.y, i)] = ort
			_punkt[Vector3i(k.x, k.y, 100 + i)] = Vector2((a.x + b.x) / 2.0, ort.y)
		for i in [0, 3, 6]:   # ein paar laden schon
			var t = _auto(Vector3i(k.x, k.y, i))
			t.blick = Vector2(-1 if i < 5 else 1, 0)
			t.warten = randf_range(8.0, LADEN[1])
			t.bucht = Vector3i(k.x, k.y, i)
			_setze(t, mitte(t.bucht))
			p.autos[t.bucht] = t
		plaetze.append(p)

func _karte(id: String, p: Vector2) -> Vector2:
	var w = verkehr.welt
	var kn: Node2D = w._knoten[id]
	var spr: Sprite2D = kn.get_meta("bilder")[0]
	return w.kachel_von((kn.get_parent() as Node2D).position + kn.position + (spr.position + (spr.offset + p) * spr.scale) * kn.scale)

func passt(t) -> bool:   # nur kleine E-Autos, die Plaetze sind schmal
	return t.elektro and t.laenge() <= 0.6

func mitte(b: Vector3i) -> Vector2:
	return _punkt[b]

func _frei(p: Dictionary, zu: Dictionary) -> Dictionary:
	var vor := {}
	for b in p.buchten:
		if not zu.has(b):
			vor[b] = b
	return vor

func _geht_noch(_p: Dictionary, _b: Vector3i) -> bool:
	return true

func _weg(_p: Dictionary, b: Vector3i) -> Array:
	return [Vector3i(b.x, b.y, 100 + b.z), Vector3i(b.x, b.y, 200)]

func tick(delta: float) -> void:
	super(delta)
	_uhr -= delta
	if _uhr > 0.0:
		return
	_uhr = 1.0
	for p in plaetze:
		for b in p.autos:
			var t = p.autos[b]
			var z = t.get_node_or_null("Laden")
			if t.parkt and z == null:
				z = preload("res://scripts/LadeZeichen.gd").new()
				z.name = "Laden"
				z.auto = t
				z.ganz = maxf(t.warten, LADEN[0])
				t.add_child(z)
			if z != null:
				z.queue_redraw()
		if p.wer != null and not p.wer.parkt and not p.wer.kommt and p.wer.has_node("Laden"):
			var z = p.wer.get_node("Laden")
			p.wer.remove_child(z)
			z.queue_free()

# Auf dem Platz liegen die Autos vor dem Boden des Bildes und hinter Saeulen, Insel und Zaun (TileWorld._spur_frei)
func _setze(t, k: Vector2) -> void:
	var haus: Vector2i = Vector2i(t.bucht.x, t.bucht.y)
	if not _haus.has(haus):   # gerade erst angelegt
		haus = Vector2i(floori(k.x), floori(k.y))
		for h in _haus:
			if Rect2i(h, Vector2i(3, 3)).has_point(Vector2i(floori(k.x), floori(k.y))):
				haus = h
	var kn = verkehr.welt._knoten.get(_haus.get(haus, ""))
	if kn == null or k.y >= haus.y + 3.0:
		super(t, k)
		return
	t.ort_park = k
	var ort: Vector2 = verkehr.welt.iso(k)
	var y: float = verkehr.welt.tiefe_von(kn) + 0.1 + 0.1 * (k.x + k.y - haus.x - haus.y)
	t.position = Vector2(ort.x, y)
	t.hoehe = ort.y - y
	t.queue_redraw()
