extends Node2D
# Menschen, Raeder, Autos und Busse auf Strassen und Wegen. Bilder aus assets/verkehr (siehe VerkehrTeil).
# Die Anzahl haengt von Einwohnern und Jahr ab.

const Teilnehmer := preload("res://scripts/VerkehrTeil.gd")
const SEITEN := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var welt: Control = null      # TileWorld
var _teile: Array = []
var _soll := {"mensch": 0, "rad": 0, "auto": 0, "bus": 0}
var _jahr := 1980
var _takt := 0.0

func _init() -> void:
	y_sort_enabled = true

# Autos je 1000 Einwohner: erst immer mehr, ab 2010 wieder weniger (Rad, Bus und Bahn)
func _autos_je_1000(jahr: int) -> float:
	var punkte := [[1980, 2.6], [1995, 4.0], [2010, 4.4], [2025, 3.0], [2040, 1.6]]
	for i in punkte.size() - 1:
		if jahr <= punkte[i + 1][0]:
			return lerpf(punkte[i][1], punkte[i + 1][1], clampf((jahr - punkte[i][0]) / float(punkte[i + 1][0] - punkte[i][0]), 0.0, 1.0))
	return punkte[-1][1]

func setze(einwohner: float, jahr: int) -> void:
	_jahr = jahr
	var fuss: int = clampi(int(einwohner / 170.0), 6, 90)
	var rad_anteil: float = lerpf(0.08, 0.40, clampf((jahr - 1985) / 50.0, 0.0, 1.0))
	_soll["rad"] = int(fuss * rad_anteil)
	_soll["mensch"] = fuss - int(_soll["rad"])
	_soll["auto"] = clampi(int(einwohner * _autos_je_1000(jahr) / 1000.0), 3, 45)
	_soll["bus"] = clampi(int(einwohner / 4000.0) + (1 if jahr >= 2000 else 0), 1, 5)
	if _teile.is_empty():
		_takt = 0.0   # zu Spielbeginn gleich losfahren

func _ist_weg(k: Vector2i, fahrzeug: bool) -> bool:
	if welt.strassen.has(k):
		return true
	return not fahrzeug and welt.wege.has(k)

# Kacheln, auf denen neue Teilnehmer starten koennen (nur dort, wo es weitergeht)
func _startplaetze(fahrzeug: bool) -> Array:
	var l: Array = welt.strassen.keys()
	if not fahrzeug:
		l += welt.wege.keys()
	return l.filter(func(k): return SEITEN.any(func(s): return _ist_weg(k + s, fahrzeug)))

func _naechste(k: Vector2i, vorher: Vector2i, fahrzeug: bool) -> Vector2i:
	var wahl: Array = []
	for s in SEITEN:
		if _ist_weg(k + s, fahrzeug) and k + s != vorher:
			wahl.append(k + s)
	if wahl.is_empty():
		return vorher if _ist_weg(vorher, fahrzeug) else k
	# meistens geradeaus
	var gerade: Vector2i = k + (k - vorher)
	if gerade in wahl and randf() < 0.7:
		return gerade
	return wahl[randi() % wahl.size()]

func _neu(art: String, plaetze: Array) -> void:
	if plaetze.is_empty():
		return
	var t = Teilnehmer.new()
	var k: Vector2i = plaetze[randi() % plaetze.size()]
	t.richte_ein(art, _jahr)
	t.von = k
	t.nach = _naechste(k, k, art in ["auto", "bus"])
	t.anteil = randf()
	add_child(t)
	_teile.append(t)

# Anzahl langsam an das Soll angleichen
func _angleichen() -> void:
	for art in _soll.keys():
		var da: Array = _teile.filter(func(t): return t.art == art)
		var fehlt: int = int(_soll[art]) - da.size()
		if fehlt > 0:
			var plaetze := _startplaetze(art in ["auto", "bus"])
			for i in mini(fehlt, 20):
				_neu(art, plaetze)
		for i in -fehlt:
			_teile.erase(da[i])
			da[i].queue_free()
	# Alte Autos gehen mit der Zeit in den Ruhestand, neue Modelle kommen nach
	for t in _teile:
		if t.art in ["auto", "bus"] and _jahr - int(t.baujahr) > 14:
			t.richte_ein(t.art, _jahr)

func _process(delta: float) -> void:
	if welt == null:
		return
	_takt -= delta
	if _takt <= 0.0:
		_takt = 2.0
		_angleichen()
	var ab: Dictionary = {}   # Kachel -> Fahrzeuge, die von dort losgefahren sind
	for t in _teile:
		if t.art in ["auto", "bus"]:
			if not ab.has(t.von):
				ab[t.von] = []
			ab[t.von].append(t)
	for t in _teile:
		var fahrzeug: bool = t.art in ["auto", "bus"]
		if not (fahrzeug and _zu_nah(t, ab)):
			t.anteil += delta * t.tempo
		while t.anteil >= 1.0:
			t.anteil -= 1.0
			var vorher: Vector2i = t.von
			t.von = t.nach
			t.nach = _naechste(t.von, vorher, fahrzeug)
		if not _ist_weg(t.nach, fahrzeug):   # Strasse wurde entfernt
			var plaetze := _startplaetze(fahrzeug)
			if plaetze.is_empty():
				t.visible = false
				continue
			t.von = plaetze[randi() % plaetze.size()]
			t.nach = _naechste(t.von, t.von, fahrzeug)
		t.visible = true
		_setze_ort(t, delta)

# Faehrt dicht davor ein anderes Fahrzeug in meine Richtung? Dann warten.
func _zu_nah(t, ab: Dictionary) -> bool:
	for a in ab.get(t.von, []):
		if a != t and a.nach == t.nach and a.anteil > t.anteil and a.anteil - t.anteil < (a.laenge() + t.laenge()) / 2.0 + 0.1:
			return true
	if t.nach != t.von:
		for a in ab.get(t.nach, []):
			if a != t and a.nach != t.von and a.nach != a.von and 1.0 + a.anteil - t.anteil < (a.laenge() + t.laenge()) / 2.0 + 0.1:
				return true
	return false

func _setze_ort(t, delta: float) -> void:
	var richtung := Vector2(t.nach - t.von)
	if richtung != Vector2.ZERO:
		t.richtung = richtung
	var rechts := Vector2(-t.richtung.y, t.richtung.x)   # Rechtsverkehr
	var seite: float = 0.13
	if t.art == "rad":
		seite = 0.22
	elif t.art == "mensch":
		seite = 0.33 if welt.strassen.has(t.von) else 0.09
	var ziel: Vector2 = rechts * seite
	t.spur = t.spur.lerp(ziel, minf(1.0, delta * 6.0)) if t.spur != Vector2.INF else ziel
	var kachel: Vector2 = Vector2(t.von) + Vector2(0.5, 0.5) + richtung * t.anteil + t.spur
	var ort: Vector2 = welt.iso(kachel)
	# Auf der Bruecke muss alles vor dem Brueckenbild gezeichnet werden
	var sortier: float = ort.y
	for b in welt.BRUECKEN:
		if Rect2(b.x - 0.6, b.y - 0.3, 3.2, 2.6).has_point(kachel):
			sortier = maxf(sortier, welt.iso(b + Vector2(2, 2)).y + 1.0 + ort.y * 0.001)
	t.position = Vector2(ort.x, sortier)
	t.hoehe = ort.y - sortier
	t.schritt += delta
	t.queue_redraw()
