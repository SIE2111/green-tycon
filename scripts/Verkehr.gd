extends Node2D
# Menschen, Raeder, Autos, Busse und Lastwagen auf Strassen und Wegen. Bilder aus assets/verkehr (siehe VerkehrTeil).
# Die Anzahl haengt von Einwohnern und Jahr ab.

const Teilnehmer := preload("res://scripts/VerkehrTeil.gd")
const SEITEN := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var welt: Control = null      # TileWorld
var _teile: Array = []
var _soll := {"mensch": 0, "rad": 0, "auto": 0, "bus": 0, "eis": 0}
var _jahr := 1980
var _takt := 0.0
var fabriken: Array = []      # [Kachel, Groesse] der Werke, die Ware bekommen oder abholen lassen
var demo_orte: Array = []     # [Kachel, Groesse] der Werke, vor denen Demonstranten marschieren (ab 2000)
var saege_orte: Array = []    # [Kachel, Groesse] der Saegewerke: dort arbeiten zwei Holzfaeller (Holzfaeller.gd)
var _holz: Array = []
var einsatz = null           # Einsatz.gd: Feuerwehr, Polizei und Rettung
var parken = preload("res://scripts/Parken.gd").new(self)
var laden = preload("res://scripts/Ladepark.gd").new(self)   # E-Autos im Ladepark
var _holz_stand: Array = []

func _holz_angleichen() -> void:
	if saege_orte == _holz_stand:
		return
	_holz_stand = saege_orte.duplicate()
	for h in _holz:
		for st in h.stuempfe:
			if is_instance_valid(st[2]):
				st[2].queue_free()
			if st[0] < welt._land_knoten.size() and is_instance_valid(welt._land_knoten[st[0]]):
				welt._land_knoten[st[0]].visible = true
		h.queue_free()
	_holz.clear()
	for o in saege_orte:
		for i in 2:
			var h = load("res://scripts/Holzfaeller.gd").new()
			h.welt = welt
			h.saege = o
			h.nummer = i
			add_child(h)
			_holz.append(h)

func _init() -> void:
	y_sort_enabled = true

# Autos je 1000 Einwohner: erst immer mehr, ab 2000 wieder weniger (Rad, Bus und Bahn; Wunsch des Nutzers 29.12.2026)
func _autos_je_1000(jahr: int) -> float:
	var punkte := [[1980, 2.6], [1995, 4.0], [2000, 3.8], [2010, 2.4], [2020, 1.5], [2040, 1.0]]
	for i in punkte.size() - 1:
		if jahr <= punkte[i + 1][0]:
			return lerpf(punkte[i][1], punkte[i + 1][1], clampf((jahr - punkte[i][0]) / float(punkte[i + 1][0] - punkte[i][0]), 0.0, 1.0))
	return punkte[-1][1]

func setze(einwohner: float, jahr: int) -> void:
	_jahr = jahr
	# Ab 1990 sind viel mehr Leute unterwegs, auch am Ufer (Wunsch des Nutzers 31.12.2026)
	var fuss: int = clampi(int(einwohner / 170.0), 6, 90) if jahr < 1990 else clampi(int(einwohner / 105.0), 30, 130)
	# Ab 2000 jedes Jahr mehr Fahrraeder, 2010 schon fast jeder Zweite (Wunsch des Nutzers 29.12.2026)
	var rad_anteil: float = lerpf(0.12, 0.24, clampf((jahr - 1980) / 15.0, 0.0, 1.0)) if jahr < 2000 else lerpf(0.26, 0.45, clampf((jahr - 2000) / 10.0, 0.0, 1.0)) + lerpf(0.0, 0.15, clampf((jahr - 2010) / 20.0, 0.0, 1.0))
	_soll["rad"] = int(fuss * rad_anteil)
	_soll["mensch"] = fuss - int(_soll["rad"] * 0.7)
	_soll["auto"] = clampi(int(einwohner * _autos_je_1000(jahr) / 1000.0), 3, 45)
	_soll["bus"] = clampi(int(einwohner / 4000.0) + (1 if jahr >= 2000 else 0), 1, 5) + mini(2 * bus_orte.size(), 3)
	_soll["eis"] = 1 if jahr >= 1990 else 0   # wie der Markt erst ab 1990 (Wunsch des Nutzers 28.12.2026)
	if _teile.is_empty():
		_takt = 0.0   # zu Spielbeginn gleich losfahren

func _ist_weg(k: Vector2i, fahrzeug: bool) -> bool:
	if welt.strassen.has(k):
		if not fahrzeug and welt.berg != null and welt.Berg.nur_autos(k):
			return false
		if not fahrzeug and welt.autobahn.betrifft(k) and not welt.autobahn.durchlass.has(k):
			return false
		return not fahrzeug or not welt.ist_parkplatz(k) and not welt.sperren.has(k) and not welt.autofrei.has(k)   # auf Parkplaetzen faehrt der Verkehr nicht durch
	return not fahrzeug and welt.wege.has(k)

# Kacheln, auf denen neue Teilnehmer starten koennen (nur dort, wo es weitergeht)
func _startplaetze(fahrzeug: bool) -> Array:
	var stand := [welt.strassen.size(), welt.wege.size(), welt.sperren.size(), nur_bus.size(), Time.get_ticks_msec() / 15000]
	if _start_merk.has(fahrzeug) and _start_merk[fahrzeug][0] == stand:   # alle Strassen durchsehen dauert, das reicht alle 15 s
		return _start_merk[fahrzeug][1]
	var l: Array = welt.strassen.keys()
	if not fahrzeug:
		l += welt.wege.keys()
	l = l.filter(func(k): return _ist_weg(k, fahrzeug) and not (fahrzeug and nur_bus.has(k)) and SEITEN.any(func(s): return _geht(k, s, fahrzeug)))
	_start_merk[fahrzeug] = [stand, l]
	return l

var _start_merk: Dictionary = {}

# Von einer Strasse nicht quer auf die Strasse daneben wechseln
func _geht(k: Vector2i, s: Vector2i, fahrzeug: bool) -> bool:
	if not _ist_weg(k + s, fahrzeug) or fahrzeug and welt.gegen_einbahn(k, s):
		return false
	if welt.autobahn.betrifft(k) or welt.autobahn.betrifft(k + s):
		return welt.autobahn.darf(k, s)
	return not welt._fahrbar(k) or not welt._fahrbar(k + s) or absi(s.x) + absi(s.y) != 1 or welt.verbunden(k, s)


# Der Eisverkaeufer faehrt nur in der Allee und beim Unipark (Wunsch des Nutzers 28.12.2026)
func _eis_ort(k: Vector2i) -> bool:
	var vg = welt.vorgarten
	var y: int = welt.haupt_y()
	if (k.y == y or k.y == y + 1) and k.x >= vg.ALLEE_X[0] - 1 and k.x <= vg.ALLEE_X[1]:
		return true
	var h: Array = welt.haus_flaechen.get(vg.PARK, [])
	if not h.is_empty() and k.x == vg.ALLEE_X[0] - 1 and k.y > y and k.y <= h[0].y:   # an der Universitaet vorbei zum Park
		return true
	return not h.is_empty() and Rect2i(h[0], Vector2i(h[1], h[2])).grow(1).has_point(k)

func _eis_mitte() -> Vector2:
	var h: Array = welt.haus_flaechen.get("unipark", [Vector2i(-5, 12), 4, 4])
	return Vector2(h[0]) + Vector2(h[1], h[2]) / 2.0

func _naechste(k: Vector2i, vorher: Vector2i, fahrzeug: bool, eis: bool = false) -> Vector2i:
	var wahl: Array = []
	var schraeg: Array = welt.schraeg_von("strasse", k) + ([] if fahrzeug else welt.schraeg_von("pfad", k))
	for s in SEITEN + schraeg:
		if fahrzeug and nur_bus.has(k + s) and not nur_bus.has(k):   # dort nur mit Ziel Busbahnhof
			continue
		if _geht(k, s, fahrzeug) and k + s != vorher and welt.autobahn.passt(k, k - vorher, s):
			wahl.append(k + s)
	if wahl.is_empty():
		return vorher if _ist_weg(vorher, fahrzeug) else k
	# meistens geradeaus
	if eis:
		var park: Vector2 = _eis_mitte()
		var nah: Array = wahl.filter(func(x): return _eis_ort(x) or not _eis_ort(k) and Vector2(x).distance_to(park) < Vector2(k).distance_to(park))
		if nah.is_empty() and vorher != k and _eis_ort(vorher) and _ist_weg(vorher, false):   # am Ende umdrehen
			return vorher
		if not nah.is_empty():
			wahl = nah
	var gerade: Vector2i = k + (k - vorher)
	if gerade in wahl and randf() < 0.7:
		return gerade
	return wahl[randi() % wahl.size()]

# Demonstranten gehen vor dem Werk auf und ab, nie weiter als 3 Kacheln vom Tor weg
func _naechste_demo(k: Vector2i, vorher: Vector2i, tor: Vector2i) -> Vector2i:
	var wahl: Array = []
	for s in SEITEN:
		var u: Vector2i = k + s
		if _ist_weg(u, false) and u != vorher and maxi(absi(u.x - tor.x), absi(u.y - tor.y)) <= 3:
			wahl.append(u)
	if wahl.is_empty():
		return vorher if _ist_weg(vorher, false) else k
	return wahl[randi() % wahl.size()]

func _demo_zahl(werk: Array) -> int:
	var tor: Vector2i = _tor(werk)
	return _teile.filter(func(t): return t.art == "demo" and t.tor == tor).size()

func _demo_angleichen() -> void:
	var da: Array = _teile.filter(func(t): return t.art == "demo")
	var soll: int = mini(9, demo_orte.size() * 3)
	for i in maxi(0, da.size() - soll):
		_teile.erase(da[i])
		da[i].queue_free()
	for i in maxi(0, soll - da.size()):
		var reihe: Array = demo_orte.duplicate()   # das Werk mit den wenigsten Demonstranten zuerst
		reihe.sort_custom(func(a, b): return _demo_zahl(a) < _demo_zahl(b))
		var tor: Vector2i = _tor(reihe[0])
		if tor.x < -90:
			continue
		var t = Teilnehmer.new()
		t.richte_ein("demo", _jahr)
		t.tor = tor
		t.von = tor
		t.nach = _naechste_demo(tor, tor, tor)
		t.anteil = randf()
		add_child(t)
		_teile.append(t)

func _kurier_angleichen() -> void:
	for dienst in ["kurierrad", "thermobox", "paketrad"]:
		var da: Array = _teile.filter(func(t): return t.kurier == dienst)
		var soll: int = JE_DIENST if dienst in kuriere else 0
		if da.size() < soll:
			var plaetze := _startplaetze(false)
			for i in soll - da.size():
				_neu("rad", plaetze, dienst)
		for i in da.size() - soll:
			_teile.erase(da[i])
			da[i].queue_free()

func _neu(art: String, plaetze: Array, kurier := "") -> void:
	if plaetze.is_empty():
		return
	var t = Teilnehmer.new()
	var k: Vector2i = plaetze[randi() % plaetze.size()]
	t.kurier = kurier
	t.richte_ein(art, _jahr)
	if art == "eis":   # beginnt gleich beim Park
		var park: Vector2 = _eis_mitte()
		for p in plaetze:
			if Vector2(p).distance_to(park) < Vector2(k).distance_to(park):
				k = p
	t.von = k
	t.nach = _naechste(k, k, art in Teilnehmer.FAHRZEUGE, art == "eis")
	t.anteil = randf()
	add_child(t)
	_teile.append(t)

# ---- Busse fahren in den Busbahnhof, halten am Bussteig und fahren wieder hinaus (Busbahnhof.gd) ----
const HALTEZEIT := 7.0
const BUS_RUNDE := Vector2(12.0, 35.0)   # Sekunden in der Stadt bis zur naechsten Fahrt in den Busbahnhof
var bus_orte: Array = []       # [{id, ein, aus, halt, spur}]
var nur_bus: Dictionary = {}   # Strassenfelder, auf denen nur Busse fahren
var _bus_spur: Dictionary = {} # Kachel im Busbahnhof -> Kennung des Gebaeudes

func setze_busse(orte: Array, nur: Dictionary) -> void:
	bus_orte = orte
	nur_bus = nur
	_bus_spur = {}
	for o in orte:
		for k in o["spur"]:
			_bus_spur[k] = o["id"]

func _bus_schritt(t, vorher: Vector2i) -> bool:
	if t.fahrt.is_empty():
		if t.takt > 0.0 or bus_orte.is_empty() or not welt.strassen.has(t.von):
			return false
		var o: Dictionary = bus_orte.pick_random()
		var weg: Array = _fahrt(t.von, o["ein"], true)
		if (weg.is_empty() and t.von != o["ein"]) or (not weg.is_empty() and weg[0] == vorher):   # nicht mitten auf der Strasse wenden
			return false
		t.fahrt = weg + o["spur"] + [o["aus"]]
		t.halt = o["halt"]
		t.takt = randf_range(BUS_RUNDE.x, BUS_RUNDE.y)
	if t.von == t.halt:
		t.pause = HALTEZEIT
		t.anteil = 0.0
	t.nach = t.fahrt.pop_front()
	return true

# ---- Lastwagen: kommen vom Kartenrand, halten an einem Werk und fahren wieder hinaus ----
const LADEZEIT := 5.0   # Sekunden am Werk

var liefer_orte: Array = []   # [Art, Fabrik, Geschaeft]: Max' Transporter
var lieferungen: Dictionary = {}   # Art -> so viele Fahrten stehen an (nur wenn Ware fertig wurde)
var kuriere: Array = []       # erfundene Dienste auf dem Rad: "kurierrad", "thermobox", "paketrad"
const JE_DIENST := 3

func _neuer_liefer(l: Array) -> void:
	var start: Vector2i = _tor(l[1])
	var ziel: Vector2i = _tor(l[2])
	if start == Vector2i(-99, -99) or ziel == Vector2i(-99, -99):
		return
	var hin: Array = _fahrt(start, ziel)
	var zurueck: Array = _fahrt(ziel, start)
	if hin.is_empty() or zurueck.is_empty():
		return
	var t = Teilnehmer.new()
	t.lieferung = l[0]
	t.richte_ein("laster", _jahr)
	t.von = start
	t.nach = start
	t.fahrt = hin
	t.rueckfahrt = zurueck
	t.pause = randf_range(3.0, 8.0)   # erst wird geladen
	add_child(t)
	_teile.append(t)
	lieferungen[l[0]] = int(lieferungen[l[0]]) - 1

func _laster_soll() -> int:
	return 0 if fabriken.is_empty() else clampi(ceili(fabriken.size() * 0.6), 2, 10)

# Naechste Strassenkachel am Werk
func _tor(fabrik: Array) -> Vector2i:
	var mitte: Vector2 = Vector2(fabrik[0]) + Vector2.ONE * (int(fabrik[1]) - 1) / 2.0
	var best := Vector2i(-99, -99)
	var note := INF
	for k in welt.strassen:
		if nur_bus.has(k) or welt.ist_parkplatz(k) or welt.sperren.has(k) or welt.autofrei.has(k) or welt.autobahn.betrifft(k):
			continue
		var d: float = Vector2(k).distance_to(mitte) - (0.6 if k.x >= fabrik[0].x + int(fabrik[1]) or k.y >= fabrik[0].y + int(fabrik[1]) else 0.0)   # vorne sind die Tore
		if d < note:
			note = d
			best = k
	return best if note < int(fabrik[1]) / 2.0 + 5.0 else Vector2i(-99, -99)

func _kartenrand() -> Array:
	var lo: int = -welt.RAND
	var hi: int = welt.N + welt.RAND - 1
	return welt.strassen.keys().filter(func(k): return (k.x == lo or k.y == lo or k.x == hi or k.y == hi) and not welt.ist_parkplatz(k))

# Kuerzeste Fahrt ueber Strassen, ohne die Startkachel; [] = keine Verbindung
# Wie schnell hier gefahren wird (Verkehrsregeln.gd): ohne Schild 50, auf der Autobahn 130. Gebremst und beschleunigt wird weich
func _tempo(t, delta: float) -> float:
	var hier: int = 130 if welt._ist_autobahn(t.nach) and welt._ist_autobahn(t.von) else 50
	hier = mini(int(welt.regeln["tempo"].get(t.nach, hier)), int(welt.regeln["tempo"].get(t.von, 130)))
	var soll: float = 1.3 if t.blaulicht else {30: 0.6, 50: 1.0, 100: 1.6, 130: 2.0}.get(hier, 1.0)
	if welt.kurven.has(t.nach) or welt.kurven.has(t.von) or _rot(t):
		soll = minf(soll, 1.0)
	t.gang = move_toward(t.gang, soll, delta * 0.8)
	return t.gang

func regeln_setzen() -> void:
	welt.Regeln.aufraeumen(welt)
	_ampeln_setzen()
	_wegrand_setzen()

# Kommt man sonst nicht hin (Feuerwehr, Laster), gilt die Einbahn nicht
func _fahrt(a: Vector2i, b: Vector2i, bus: bool = false) -> Array:
	var weg: Array = _fahrt_suchen(a, b, bus)
	if weg.is_empty() and a != b and not welt.regeln["einbahn"].is_empty():
		var merk: Dictionary = welt.regeln["einbahn"]
		welt.regeln["einbahn"] = {}
		weg = _fahrt_suchen(a, b, bus)
		welt.regeln["einbahn"] = merk
	return weg

func _fahrt_suchen(a: Vector2i, b: Vector2i, bus: bool) -> Array:
	var vorher := {a: a}
	var schlange: Array = [a]
	var i := 0
	while i < schlange.size() and not vorher.has(b):
		for s in SEITEN + welt.schraeg_von("strasse", schlange[i]):   # auch schraege 45-Grad-Stuecke
			var u: Vector2i = schlange[i] + s
			if _geht(schlange[i], s, true) and not vorher.has(u) and (bus or not nur_bus.has(u)) and welt.autobahn.passt(schlange[i], schlange[i] - vorher[schlange[i]], s):
				vorher[u] = schlange[i]
				schlange.append(u)
		i += 1
	var weg: Array = []
	if vorher.has(b):
		while b != a:
			weg.push_front(b)
			b = vorher[b]
	return weg

func _neuer_laster() -> void:
	var rand: Array = _kartenrand()
	if rand.is_empty():
		return
	var tor: Vector2i = _tor(fabriken[randi() % fabriken.size()])
	var start: Vector2i = rand[randi() % rand.size()]
	var hin: Array = _fahrt(start, tor)
	var weg: Array = _fahrt(tor, rand[randi() % rand.size()])
	if hin.is_empty() or weg.is_empty():
		return
	var t = Teilnehmer.new()
	t.richte_ein("laster", _jahr)
	t.bringt = randf() < 0.5
	t.von = start
	t.nach = hin.pop_front()
	t.fahrt = hin
	t.rueckfahrt = weg
	add_child(t)
	_teile.append(t)

func _laster_weiter(t) -> void:
	if t.fahrt.is_empty() and not t.rueckfahrt.is_empty():   # am Werk: laden oder abladen
		t.fahrt = t.rueckfahrt
		t.rueckfahrt = []
		t.pause = LADEZEIT
		t.nach = t.von
		if t.lieferung != "":   # abgeladen: leer zurueck
			t.leer_faehrt()
	elif t.fahrt.is_empty():
		t.fertig = true
	else:
		t.nach = t.fahrt.pop_front()

# Anzahl langsam an das Soll angleichen
func _angleichen() -> void:
	for art in _soll.keys():
		var da: Array = _teile.filter(func(t): return t.art == art and t.kurier == "")
		var fehlt: int = int(_soll[art]) - da.size() - (parken.saldo + laden.saldo if art == "auto" else 0)
		if fehlt > 0:
			var plaetze := _startplaetze(art in Teilnehmer.FAHRZEUGE)
			for i in mini(fehlt, 20):
				_neu(art, plaetze)
		for i in -fehlt:
			_teile.erase(da[i])
			da[i].queue_free()
	if _teile.filter(func(t): return t.art == "laster" and t.lieferung == "").size() < _laster_soll():
		_neuer_laster()
	for l in liefer_orte:
		if int(lieferungen.get(l[0], 0)) > 0 and not _teile.any(func(t): return t.art == "laster" and t.lieferung == l[0]):
			_neuer_liefer(l)
	_kurier_angleichen()
	_demo_angleichen()
	_holz_angleichen()
	_park_leute()
	_ufer_leute()
	_ufer_sitzen()
	# Alte Autos gehen mit der Zeit in den Ruhestand, neue Modelle kommen nach
	for t in _teile:
		if t.art in Teilnehmer.FAHRZEUGE and t.art != "einsatz" and t.veraltet(_jahr):
			t.richte_ein(t.art, _jahr)
		elif t.art == "eis" and _jahr >= 2000 and t.baujahr < 2000:   # ab 2000 mit E-Lastenrad
			t.richte_ein("eis", _jahr)

# ---- Auf der Bank ausruhen (Wunsch des Nutzers 26.12.2026): hingehen, eine Weile sitzen, weitergehen ----
const BANK_WEIT := 8     # hoechstens so viele Kacheln vom Weg bis zur Bank
var _baenke: Array = []  # {k, bild = Knoten der Bank, weg = Kacheln vom Weg bis zur Bank, wer}
var _bank_takt := 0.0

func _baenke_suchen() -> void:
	var alt := {}
	for b in _baenke:
		alt[b.k] = b
	_baenke = []
	var orte: Array = []
	for i in welt.land.size():
		if welt.land[i][0] in ["bank", "liege"] and i < welt._land_knoten.size():
			orte.append([welt.land[i][1], welt._land_knoten[i], welt.land[i][0] == "liege"])
	for i in welt._gruen_stand.size():
		if welt._gruen_stand[i][0] == "bank":
			orte.append([welt._gruen_stand[i][1], welt._gruen_knoten[i]])
	orte.append_array(welt.vorgarten.baenke)   # im Unipark
	var zu := {}
	for e in welt._gruen_stand:
		zu[e[1]] = true
	zu.merge(welt.haus_felder())
	for o in orte:
		var weg: Array = _bank_weg(o[0], zu)
		if weg.is_empty():
			continue
		var b: Dictionary = alt.get(o[0], {"k": o[0], "wer": null})
		b.bild = o[1]
		b.weg = weg
		b.liege = o.size() > 2 and o[2] is bool and o[2]
		_baenke.append(b)

# Kuerzester Weg ueber freie Wiese vom naechsten Weg oder Gehsteig, [Weg, ..., Bank]
func _bank_weg(bank: Vector2i, zu: Dictionary) -> Array:
	var vorher := {bank: bank}
	var rand: Array = [bank]
	for schritt in BANK_WEIT:
		var neu: Array = []
		for k in rand:
			for s in SEITEN:
				var u: Vector2i = k + s
				if vorher.has(u):
					continue
				vorher[u] = k
				if _ist_weg(u, false):
					var l: Array = [u]
					while l.back() != bank:
						l.append(vorher[l.back()])
					return l
				if zu.has(u) or welt.boden.get(u, "gras") == "wasser" or welt.schienen.has(u) or (welt.bahn != null and u.x == welt.bahn.spalte) or welt.land_index_bei(u) >= 0:
					continue
				neu.append(u)
		rand = neu
	return []

# Angekommen auf t.von. true = er ist auf dem Weg zur Bank, sitzt oder geht zurueck
func _bank_schritt(t) -> bool:
	if t.bank == null:
		if t.sitz_bild == null and t.lieg_bild == null or randf() > 0.5:
			return false
		for b in _baenke:
			if b.weg[0] == t.von and not is_instance_valid(b.wer) and (t.lieg_bild if b.liege else t.sitz_bild) != null:
				t.bank = b
				b.wer = t
				t.bank_weg = b.weg.slice(1)
				break
		if t.bank == null:
			return false
	if t.von == t.bank.k and t.sitzt <= 0.0 and t.bank_weg.is_empty():
		t.liegt = t.bank.liege   # auf der Liege ruht man laenger (Wunsch des Nutzers 31.12.2026)
		t.sitzt = randf_range(30.0, 70.0) if t.liegt else randf_range(15.0, 40.0)
		t.bank_weg = t.bank.weg.duplicate()
		t.bank_weg.reverse()
		t.bank_weg.pop_front()
		t.nach = t.von
		t.anteil = 0.0
		return true
	if t.bank_weg.is_empty():   # wieder auf dem Weg
		t.bank.wer = null
		t.bank = null
		return false
	t.nach = t.bank_weg.pop_front()
	return true

# ---- Spaziergang durch Gaerten und Parks auf den gemalten Wegen (Gartenwege.gd) ----
const GARTEN_LEUTE := 3      # hoechstens so viele Besucher zugleich
const PARK_LEUTE := 14       # im Unipark ist immer etwas los (Wunsch des Nutzers 27.12.2026)

# Wer gerade weit weg spaziert, kommt stattdessen aus der Universitaet und geht durch den Park
func _park_leute() -> void:
	var oid: String = welt.vorgarten.PARK
	if not welt.garten_offen(oid):
		return
	var da: int = _teile.filter(func(x): return x.garten == oid).size()
	var p: Array = welt.Gartenwege.punkte(welt, oid)
	if da >= PARK_LEUTE or p.is_empty():
		return
	var ende = _weg_bei(p.back(), oid)
	if ende == null:
		return
	var mitte: Vector2 = _eis_mitte()
	var frei: Array = _teile.filter(func(x): return x.art == "mensch" and x.bild_v != null and x.garten == "" and x.bank == null and x.pfad.is_empty() and x.sitzt <= 0.0 and Vector2(x.von).distance_to(mitte) > 10.0)
	frei.shuffle()
	for t in frei.slice(0, 5 if da == 0 else 1):
		t.garten = oid
		t.pfad = p.slice(randi_range(1, 9) if da == 0 else 3) + [Vector2(ende) + Vector2(0.5, 0.5)]
		t.nach = ende
		t.anteil = 0.0
		t.warten = 0.0

var _eingaenge: Dictionary = {}   # Strassenkachel -> [id des Gartens, Kachel am Ausgang]

func _gaerten_suchen() -> void:
	_eingaenge = {}
	for oid in welt.gaerten:
		var p: Array = welt.Gartenwege.punkte(welt, oid)
		if p.is_empty() or welt.gaerten[oid] in welt.Gartenwege.NUR_TIERE:
			continue
		var rein = _weg_bei(p[0], oid)
		var raus = _weg_bei(p.back(), oid)
		if rein == null and raus == null:
			continue
		if rein != null:
			_eingaenge[rein] = [oid, raus, false]
		if raus != null and not _eingaenge.has(raus):
			_eingaenge[raus] = [oid, rein, true]   # andersherum

# Naechste Kachel mit Weg oder Strasse am Eingang, ohne durch ein anderes Haus zu gehen
func _weg_bei(p: Vector2, oid: String):
	var best = null
	var nah := 2.6
	var h: Array = welt.haus_flaechen[oid]
	var eigen := Rect2i(h[0], Vector2i(h[1], h[2]))
	var felder: Dictionary = welt.haus_felder()
	for x in range(-3, 4):
		for y in range(-3, 4):
			var k: Vector2i = Vector2i(p.floor()) + Vector2i(x, y)
			var m: Vector2 = Vector2(k) + Vector2(0.5, 0.5)
			if eigen.has_point(k) or not _ist_weg(k, false) or m.distance_to(p) >= nah:
				continue
			var ok := true
			for i in range(1, 8):
				var z := Vector2i(p.lerp(m, i / 8.0).floor())
				ok = ok and (eigen.has_point(z) or not felder.has(z)) and welt.boden.get(z, "gras") != "wasser"
			if ok:
				best = k
				nah = m.distance_to(p)
	return best

func _garten_beginn(t) -> bool:
	if not _eingaenge.has(t.von) or t.bild_v == null:
		return false
	var e: Array = _eingaenge[t.von]
	var park: bool = e[0] == welt.vorgarten.PARK
	if randf() > (0.9 if park else 0.5):
		return false
	if _teile.filter(func(x): return x.garten == e[0]).size() >= (PARK_LEUTE + 3 if park else GARTEN_LEUTE):
		return false
	var p: Array = welt.Gartenwege.punkte(welt, e[0])
	if p.is_empty():
		return false
	if e[2]:
		p.reverse()
	var ende: Vector2i = e[1] if e[1] != null else t.von
	if e[1] == null:   # nur ein Eingang: denselben Weg zurueck
		var zurueck: Array = p.duplicate()
		zurueck.reverse()
		p += zurueck.slice(1)
	t.garten = e[0]
	t.pfad = [Vector2(t.von) + Vector2(0.5, 0.5)] + p + [Vector2(ende) + Vector2(0.5, 0.5)]
	t.nach = ende
	t.anteil = 0.0
	t.warten = 0.0
	return true

# ---- Spaziergang am Ufer, ab 1990 (Wunsch des Nutzers 31.12.2026): von der Strasse zum Gruenstreifen am Fluss, ein Stueck
# am Wasser entlang, unterwegs auf eine Bank, an einer anderen Stelle wieder zur Strasse ----
const UFER_AB := 1990
const UFER_LEUTE := 16
var _ufer: Dictionary = {}       # Strassenkachel -> [Abschnitt, Zeile, Weg bis zum Ufer]
var _ufer_wege: Array = []       # je Abschnitt: alle Zugaenge

func _ufer_suchen() -> void:
	_ufer = {}
	_ufer_wege = []
	if _jahr < UFER_AB:
		return
	var zu := {}
	for e in welt._gruen_stand:
		zu[e[1]] = true
	var haus: Dictionary = welt.haus_felder()
	zu.merge(haus)
	# x, auf dem man geht: neben Baeumen und Baenken vorbei; drueben ist der Streifen zwei Kacheln breit
	for s in [[welt.GRUENSTREIFEN, 11.88], [welt.GRUEN_OST, 17.0]]:
		var r: Rect2i = s[0]
		var offen := false
		for y in range(r.position.y, r.end.y):
			var frei := true
			for x in range(r.position.x, r.end.x):
				var k := Vector2i(x, y)
				frei = frei and welt._im_gruenstreifen(k) and not haus.has(k) and not welt.strassen.has(k) and not welt.schienen.has(k) and not welt.bagger_felder.has(k)
			if not frei:
				offen = false
				continue
			if not offen:
				_ufer_wege.append([])
				offen = true
			var weg: Array = []
			for x in range(r.position.x, r.end.x):
				var k := Vector2i(x, y)
				if not zu.has(k):
					var w: Array = _bank_weg(k, zu)
					if not w.is_empty() and w.size() <= 6 and (weg.is_empty() or w.size() < weg.size()):
						weg = w
			if weg.is_empty():
				continue
			var z: Array = [_ufer_wege.size() - 1, y, weg, float(s[1])]
			_ufer_wege.back().append(z)
			if not _ufer.has(weg[0]):
				_ufer[weg[0]] = z

# Sind wenige am Ufer, kommt dort jemand dazu, der gerade ohnehin nicht zu sehen ist
func _ufer_leute() -> void:
	if _ufer.is_empty() or _teile.filter(func(x): return x.garten == "ufer").size() >= UFER_LEUTE * 2 / 3:
		return
	var orte: Array = _ufer.keys().filter(func(k): return _anfang or not zu_sehen(welt.iso(Vector2(k))))
	var frei: Array = _teile.filter(func(x): return x.art == "mensch" and x.garten == "" and x.bank == null and x.pfad.is_empty() and x.sitzt <= 0.0 and x.bild_v != null and (_anfang or not zu_sehen(x.position)))
	frei.shuffle()
	for t in frei.slice(0, 10 if _anfang else 1):
		if orte.is_empty():
			return
		t.von = orte[randi() % orte.size()]
		t.nach = t.von
		_ufer_beginn(t, true)

func _ufer_beginn(t, sicher: bool = false) -> bool:
	if not _ufer.has(t.von) or t.bild_v == null or (not sicher and randf() > 0.6) or _teile.filter(func(x): return x.garten == "ufer").size() >= UFER_LEUTE:
		return false
	var a: Array = _ufer[t.von]
	var ziele: Array = _ufer_wege[a[0]].filter(func(z): return absi(z[1] - a[1]) >= 4)
	if ziele.is_empty():
		return false
	var b: Array = ziele[randi() % ziele.size()]
	var p: Array = a[2].map(func(k): return Vector2(k) + Vector2(0.5, 0.5))
	var schritt: int = signi(b[1] - a[1])
	for y in range(a[1], b[1] + schritt, schritt):
		p.append(Vector2(a[3], y + 0.5))
	var hinaus: Array = b[2].map(func(k): return Vector2(k) + Vector2(0.5, 0.5))
	hinaus.reverse()
	t.garten = "ufer"
	t.pfad = p + hinaus
	t.nach = b[2][0]
	t.anteil = 0.0
	t.warten = 0.0
	return true

# Kommt er am Ufer an einer freien Bank vorbei, setzt er sich gern hin
func _ufer_bank(t, k: Vector2) -> void:
	if t.sitz_bild == null or randf() > 0.9:
		return
	for b in _baenke:
		if not b.liege and not is_instance_valid(b.wer) and is_instance_valid(b.bild) and (Vector2(b.k) + Vector2(0.5, 0.5)).distance_to(k) < 0.8:
			t.bank = b
			b.wer = t
			t.sitzt = randf_range(30.0, 80.0)
			return

# Am Fluss sitzt immer jemand (Wunsch des Nutzers 1.1.2027): Auf leere Baenke, die gerade nicht im Bild sind, setzt sich einer,
# der auch nicht zu sehen ist; beim Laden gleich
func _ufer_sitzen() -> void:
	var am_fluss: Array = _baenke.filter(func(b): return not b.liege and is_instance_valid(b.bild) and (welt.GRUENSTREIFEN.grow(1).has_point(b.k) or welt.GRUEN_OST.grow(1).has_point(b.k)))
	var leer: Array = am_fluss.filter(func(b): return not is_instance_valid(b.wer) and (_anfang or not zu_sehen(b.bild.position)))
	var fehlen: int = ceili(am_fluss.size() * 0.7) - am_fluss.filter(func(b): return is_instance_valid(b.wer)).size()
	if fehlen <= 0 or leer.is_empty():
		return
	var frei: Array = _teile.filter(func(x): return x.art == "mensch" and x.sitz_bild != null and x.garten == "" and x.bank == null and x.pfad.is_empty() and x.sitzt <= 0.0 and (_anfang or not zu_sehen(x.position)))
	leer.shuffle()
	frei.shuffle()
	for i in mini(mini(fehlen, leer.size()), mini(frei.size(), 6 if _anfang else 1)):
		var t = frei[i]
		var b: Dictionary = leer[i]
		t.bank = b
		b.wer = t
		t.liegt = false
		t.von = b.k
		t.nach = b.k
		t.anteil = 0.0
		t.warten = 0.0
		t.sitzt = randf_range(20.0, 90.0)
		t.bank_weg = b.weg.duplicate()
		t.bank_weg.reverse()
		t.bank_weg.pop_front()

func _spazieren(t, delta: float) -> void:
	var ufer: bool = t.garten == "ufer"
	if ufer and t.sitzt > 0.0 and t.bank != null:
		_sitzen(t, delta)
		return
	if not (ufer or welt.garten_offen(t.garten)) or t.pfad.size() < 2:   # fertig (oder der Garten ist weg): wieder auf dem Weg
		t.pfad = []
		t.garten = ""
		t.von = t.nach
		t.nach = _naechste(t.von, t.von, false, t.art == "eis")
		t.anteil = 0.0
		return
	var a: Vector2 = t.pfad[0]
	var b: Vector2 = t.pfad[1]
	if t.warten > 0.0:
		t.warten -= delta
	else:
		t.anteil += delta * t.tempo / maxf(0.05, a.distance_to(b))
		t.schritt += delta
	if a.distance_to(b) > 0.01:
		t.richtung = (b - a).normalized()
	var k: Vector2 = a.lerp(b, minf(1.0, t.anteil))
	if t.anteil >= 1.0:
		t.pfad.pop_front()
		t.anteil = 0.0
		if ufer:
			_ufer_bank(t, k)
			if t.bank != null:
				return
		if t.pfad.size() > 2 and randf() < (0.15 if ufer else 0.6):   # stehen bleiben und schauen
			t.warten = randf_range(0.8, 3.0)
	if ufer:
		if dran(t, t.hoehe):
			var ort: Vector2 = welt.iso(k)
			t.position = Vector2(ort.x, _vor_haeusern(k, ort.x, ort.y))
			t.hoehe = ort.y - t.position.y
			t.queue_redraw()
		return
	if dran(t, t.hoehe):
		setze_auf_garten(t, k, t.garten)
		t.hoehe = t.hub_garten
		t.queue_redraw()

# Vor das Bild des Gartens, aber hinter allem, was davor steht
func setze_auf_garten(n: Node2D, k: Vector2, oid: String) -> void:
	var ort: Vector2 = welt.iso(k)
	var h: Array = welt.haus_flaechen[oid]
	var y: float = _vor_haeusern(k, ort.x, ort.y)
	if oid != welt.vorgarten.PARK and Rect2(h[0], Vector2(h[1], h[2])).grow(0.01).has_point(k):   # im Unipark steht alles einzeln
		var haus = welt._knoten.get(oid)
		y = maxf(ort.y, (welt.tiefe_von(haus) if haus != null else ort.y) + 1.0 + ort.y * 0.0001)
	n.position = Vector2(ort.x, y)
	n.hub_garten = ort.y - y

# Steht die Bank noch? Sonst zurueck auf die Strasse
func _bank_pruefen(t) -> void:
	if not is_instance_valid(t.bank.bild):
		_bank_takt = 0.0
	if not t.bank in _baenke:
		t.von = t.bank.weg[0]
		t.nach = _naechste(t.von, t.von, false)
		t.anteil = 0.0
		t.sitzt = 0.0
		t.bank_weg = []
		t.bank = null

func _sitzen(t, delta: float) -> void:
	t.sitzt -= delta
	if t.sitzt <= 0.0:
		t.liegt = false
		if t.pfad.is_empty():
			t.nach = t.bank_weg.pop_front()
		else:   # am Ufer: von der Bank aus weiter
			t.bank.wer = null
			t.bank = null
		return
	var b = t.bank.bild
	if is_instance_valid(b):
		var s: Vector2 = LIEG if t.liegt else SITZ
		t.position = b.position + Vector2(0, 1.0)
		t.position.x += s.x * b.scale.x
		t.hoehe = (s.y + welt.fuss_tief(b)) * b.scale.y
		t.lieg_mass = LIEG_MASS * b.scale.y
	if dran(t):
		t.queue_redraw()

const LIEG := Vector2(-7.0, -64.0)    # auf der Liege: unterer Rand des liegenden Menschen
const LIEG_MASS := 170.0
const SITZ := Vector2(42.0, -78.0)   # die Fuesse im Bild der Bank, von ihrem unteren Punkt aus (Bildpunkte)

var _arbeiten: Array = []    # was noch nachzusehen ist
var _erstes_mal := true
var _anfang := false          # gerade geladen: da darf jeder ueberall stehen
var _bild_nr := 0
var _sicht := Rect2()        # der Teil der Karte, der gerade zu sehen ist
var _winzig := false
const FERN := 6              # wer nicht zu sehen ist, wird nur jedes sechste Bild versetzt

func _parken_pruefen() -> void:
	parken.auffrischen()
	parken.erneuern()
	laden.gesperrt = parken.gesperrt
	laden.auffrischen()

func _haeuser_pruefen() -> void:
	_haeuser = welt.haus_grenzen()
	welt.land_sortieren(_haeuser)

# Ist dieser Punkt der Karte gerade zu sehen?
func zu_sehen(ort: Vector2) -> bool:
	return _sicht.size.x <= 0.0 or _sicht.has_point(ort)

# Muss diese Figur jetzt neu gezeichnet werden? Draussen nur ab und zu
# und weit herausgezoomt, wo alles winzig ist, nur jedes zweite Bild
func dran(n: Node2D, hub: float = 0.0) -> bool:
	if _winzig and (_bild_nr + n.get_index()) % 2 == 1:
		return false
	return zu_sehen(n.position + Vector2(0, hub)) or (_bild_nr + n.get_index()) % FERN == 0

func _process(delta: float) -> void:
	if welt == null:
		return
	_bank_takt -= delta
	if _bank_takt <= 0.0:
		_bank_takt = 20.0
		_arbeiten.append_array([_baenke_suchen, _gaerten_suchen, _ufer_suchen])
	_takt -= delta
	if _takt <= 0.0:
		_takt = 2.0
		_arbeiten.append_array([_angleichen, welt.vorgarten.auffrischen, _parken_pruefen, _haeuser_pruefen, _ampeln_setzen, _schranken_setzen, sperren_setzen, regeln_setzen])
		if _erstes_mal:   # beim Laden gleich alles
			_erstes_mal = false
			_anfang = true
			for a in _arbeiten:
				a.call()
			_anfang = false
			_arbeiten = []
	if not _arbeiten.is_empty():   # sonst je Bild nur eine Arbeit, damit nichts ruckelt (29.12.2026)
		(_arbeiten.pop_front() as Callable).call()
	_bild_nr += 1
	_winzig = get_global_transform_with_canvas().get_scale().x < 0.4
	_sicht = (get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()).grow(260.0)
	_ampeln_schalten(delta)
	_schranken_schalten()
	parken.tick(delta)
	laden.tick(delta)
	var ab: Dictionary = {}   # Kachel -> Fahrzeuge, die von dort losgefahren sind
	for t in _teile:
		if t.art in Teilnehmer.FAHRZEUGE:
			if not ab.has(t.von):
				ab[t.von] = []
			ab[t.von].append(t)
	for t in _teile:
		var fahrzeug: bool = t.art in Teilnehmer.FAHRZEUGE
		if t.bank != null:
			_bank_pruefen(t)
		if t.takt > 0.0 and t.fahrt.is_empty():
			t.takt -= delta
		if not t.pfad.is_empty():
			_spazieren(t, delta)
			continue
		if t.sitzt > 0.0:
			_sitzen(t, delta)
			continue
		if t.pause > 0.0:
			t.pause -= delta
			if t.pause <= 0.0 and t.art == "laster":
				_laster_weiter(t)
			elif t.pause <= 0.0 and t.art == "einsatz":
				einsatz.naechster_halt(t)
		elif not (fahrzeug and _zu_nah(t, ab)):
			var weiter: float = t.anteil + delta * t.tempo * (_tempo(t, delta) if fahrzeug else 1.0)
			var ampel: bool = fahrzeug and not t.blaulicht and _rot(t)   # vor der Kreuzung an der Haltelinie warten
			if ampel or (fahrzeug and not t.blaulicht and t.draengt <= 0.0 and _kreuzung_belegt(t, ab)):
				weiter = maxf(t.anteil, minf(weiter, _haltelinie(t)))
			if weiter > t.anteil + 0.0001 or ampel:
				t.steht = 0.0
				t.draengt -= delta
			else:
				_stau(t, delta)
			t.anteil = weiter
		else:
			_stau(t, delta)
		while t.anteil >= 1.0:
			t.anteil -= 1.0
			var vorher: Vector2i = t.von
			t.von = t.nach
			if t.art == "auto" and (parken.hinein(t) or laden.hinein(t)):
				break
			if t.art == "laster":
				_laster_weiter(t)
				if t.pause > 0.0:
					t.anteil = 0.0
			elif t.art == "einsatz":
				einsatz.weiter(t)
				if t.pause > 0.0:
					t.anteil = 0.0
			elif t.art == "bus" and _bus_schritt(t, vorher):
				if t.pause > 0.0:
					break
			elif t.art == "auto" and not t.fahrt.is_empty():   # unterwegs zum Parkplatz
				t.nach = t.fahrt.pop_front()
			elif t.art == "demo":
				t.nach = _naechste_demo(t.von, vorher, t.tor)
			elif t.art == "mensch" and _bank_schritt(t):
				pass
			elif t.art == "mensch" and (_garten_beginn(t) or _ufer_beginn(t)):
				break
			elif t.art == "eis" and _eingaenge.has(t.von) and _eingaenge[t.von][0] == welt.vorgarten.PARK and _garten_beginn(t):   # mitten durch den Park
				break
			else:
				t.nach = _naechste(t.von, vorher, fahrzeug, t.art == "eis")
				if t.art == "eis" and randf() < 0.16:   # stehen bleiben und Eis verkaufen
					t.pause = randf_range(8.0, 15.0)
					t.anteil = 0.0
					break
		if not t.pfad.is_empty() or not t.pfad_park.is_empty():
			continue
		if t.bank == null and not _ist_weg(t.nach, fahrzeug) and not (t.art == "bus" and _bus_spur.has(t.nach)):   # Strasse wurde entfernt
			if t.art == "demo":
				t.fertig = true
				continue
			if t.art in ["laster", "einsatz"]:
				t.fertig = true
				continue
			t.fahrt = []
			t.ziel_park = Vector2i(-9999, -9999)
			t.pause = 0.0
			var plaetze := _startplaetze(fahrzeug)
			if plaetze.is_empty():
				t.visible = false
				continue
			t.von = plaetze[randi() % plaetze.size()]
			t.nach = _naechste(t.von, t.von, fahrzeug, t.art == "eis")
		t.visible = not welt.Berg.im_tunnel(Vector2(t.von).lerp(Vector2(t.nach), t.anteil) + Vector2(0.5, 0.5)) or welt.berg == null
		if dran(t, t.hoehe):
			_setze_ort(t, delta)
	_teile = _teile.filter(func(x): return x.pfad_park.is_empty())   # auf den Parkplatz abgebogen: faehrt jetzt Parken.gd
	for t in _teile.filter(func(x): return x.fertig):
		_teile.erase(t)
		t.queue_free()

# Damit sich nie alle gegenseitig blockieren: wer lange steht, darf kurz durch
const GEDULD := 9.0
func _stau(t, delta: float) -> void:
	t.steht += delta
	if t.steht > GEDULD:
		t.steht = 0.0
		t.draengt = 2.5

# Immer nur ein Fahrzeug auf der Kreuzung, die anderen warten an der Haltelinie (Wunsch des Nutzers 2.1.2027: Sicherheit)
func _kreuzung_belegt(t, ab: Dictionary) -> bool:
	var k: Vector2i = t.nach
	if k == t.von or t.anteil > _haltelinie(t) or strassen_arme(k).size() < 3:
		return false
	for a in ab.get(k, []):   # faehrt gerade hinaus
		if a != t and a.von != a.nach and a.anteil < (a.laenge() + t.laenge()) / 2.0:
			return true
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if k + d == t.von:
			continue
		for a in ab.get(k + d, []):   # aus einer anderen Richtung schon ueber der Haltelinie
			if a != t and a.nach == k and a.anteil > _haltelinie(a) + 0.01:
				return true
	return false

# Faehrt dicht davor ein anderes Fahrzeug in meine Richtung? Dann warten.
func _abstand(a, t) -> float:   # Sicherheitsabstand: halbe Laengen (im Bild etwas laenger als gerechnet) und eine Luecke
	return (a.laenge() + t.laenge()) * 0.62 + 0.3

func _zu_nah(t, ab: Dictionary) -> bool:
	if is_instance_valid(welt.strassenbahn) and welt.strassenbahn.im_weg(t):
		return true
	if t.nach != t.von and parken.gesperrt.has(t.nach):   # dort faehrt gerade eines auf den oder vom Parkplatz
		return true
	for a in ab.get(t.von, []):
		if a != t and a.nach == t.nach and a.anteil > t.anteil and a.anteil - t.anteil < _abstand(a, t):
			return true
	if t.nach != t.von:
		for a in ab.get(t.nach, []):
			if a != t and a.nach != t.von and a.nach != a.von and 1.0 + a.anteil - t.anteil < _abstand(a, t):
				return true
	return false

var _haeuser: Array = []   # [Kachel, Ende, links, rechts, Sortierhoehe] je Gebaeude, je Bild neu

# Wer vor einer Seite eines Hauses geht oder faehrt, muss davor gezeichnet werden. Haeuser zaehlen mit ihrer Mitte
# (TileWorld.mitte_y), darum braucht es das fast nur noch bei laenglichen Grundstuecken.
func _vor_haeusern(kachel: Vector2, x: float, sortier: float) -> float:
	return vor_haeusern_y(kachel, x, sortier, haeuser_bei(x), 48.0)

# Nur die Haeuser, die auf der Karte in demselben senkrechten Streifen liegen: Jede Figur mit jedem Haus der Stadt
# zu vergleichen, war im Browser das Langsamste ueberhaupt (29.12.2026)
const STREIFEN := 256.0
var _streifen: Dictionary = {}
var _streifen_von: Array = []

func haeuser_bei(x: float) -> Array:
	if not is_same(_streifen_von, _haeuser):
		_streifen_von = _haeuser
		_streifen = {}
		for h in _haeuser:
			for i in range(floori((h[2] - 50.0) / STREIFEN), floori((h[3] + 50.0) / STREIFEN) + 1):
				if not _streifen.has(i):
					_streifen[i] = []
				_streifen[i].append(h)
	return _streifen.get(floori(x / STREIFEN), [])

func vor_haeusern_y(kachel: Vector2, x: float, sortier: float, haeuser: Array, rand: float) -> float:
	var vorne := sortier
	var hinten := INF   # Haeuser, hinter denen er wirklich ist, bleiben davor
	for h in haeuser:
		if x < h[2] - rand or x > h[3] + rand:
			continue
		if kachel.x >= h[1].x or kachel.y >= h[1].y:
			vorne = maxf(vorne, h[4] + 1.0 + sortier * 0.0001)
		elif kachel.x < h[0].x or kachel.y < h[0].y:
			hinten = minf(hinten, h[4] - 1.0)
	return maxf(sortier, minf(vorne, hinten))

# ---- Ampeln an den Kreuzungen, ab dem zweiten Jahrzehnt ----
const AMPEL_AB := 1990
const AMPEL_ABSTAND := 12   # Kacheln zwischen zwei Ampel-Kreuzungen
var _wegrand = null   # Laternen am Fussweg und Verkehrstafeln (Wegrand.gd)
func _wegrand_setzen() -> void:
	if _wegrand == null:
		_wegrand = load("res://scripts/Wegrand.gd").new()
		_wegrand.v = self
	_wegrand.setze()

const AmpelScript = preload("res://scripts/Ampel.gd")
var _kreuzungen: Dictionary = {}   # Kachel -> [Ampel Achse 0, Ampel Achse 1]
var _ampel_uhr := 0.0
# Seite, von der ein Fahrzeug kommt -> Platz des Masts (rechts von ihm, in Kacheln ab der Kreuzung)
const AMPEL_ORTE := {Vector2i(-1, 0): Vector2(-0.12, 0.95), Vector2i(1, 0): Vector2(1.12, 0.05), Vector2i(0, -1): Vector2(0.05, -0.12), Vector2i(0, 1): Vector2(0.95, 1.12)}

var _ampel_stand := 0

func _ampeln_setzen() -> void:
	var stand: int = hash([welt.strassen, _haeuser, _jahr >= AMPEL_AB, welt.wege, welt.radwege, welt.asphalt, welt.asphalt_weite, welt.asphalt_neu, welt.bahn_pflaster, welt.regeln["ampel"]])
	if stand == _ampel_stand:   # nichts gebaut, nichts verschoben
		return
	_ampel_stand = stand
	var soll: Dictionary = {}
	if _jahr >= AMPEL_AB:
		for k in welt.strassen:
			var nachbarn := 0
			for s in SEITEN:
				if welt.verbunden(k, s):
					nachbarn += 1
			if nachbarn >= 3:
				soll[k] = nachbarn
		# Nicht jede Kreuzung bekommt eine Ampel: erst die grossen, mit Abstand dazwischen
		var alle: Array = soll.keys()
		alle.sort_custom(func(x, y): return soll[x] > soll[y] or (soll[x] == soll[y] and (x.x < y.x or (x.x == y.x and x.y < y.y))))
		soll = {}
		for k in alle:
			if not soll.keys().any(func(o): return absi(o.x - k.x) + absi(o.y - k.y) < AMPEL_ABSTAND):
				soll[k] = true
	for k in welt.regeln["ampel"]:   # Max entscheidet selbst (Verkehrsregeln.gd)
		if welt.regeln["ampel"][k] == "aus":
			soll.erase(k)
		elif welt.arme_von(k).size() >= 3:
			soll[k] = true
	for k in _kreuzungen.keys():
		if not soll.has(k):
			for a in _kreuzungen[k]:
				a.queue_free()
			_kreuzungen.erase(k)
	for k in soll:
		# Jede Zufahrt hat ihre eigene Ampel, rechts neben der Spur, kurz vor der Kreuzung
		var zufahrten: Array = AMPEL_ORTE.keys().filter(func(s): return welt.verbunden(k, s))
		if _kreuzungen.has(k) and _kreuzungen[k].size() != zufahrten.size():
			for a in _kreuzungen[k]:
				a.queue_free()
			_kreuzungen.erase(k)
		if not _kreuzungen.has(k):
			var neue: Array = []
			for s in zufahrten:
				var a = AmpelScript.new()
				a.achse = 0 if s.x != 0 else 1
				get_parent().add_child(a)
				neue.append(a)
			_kreuzungen[k] = neue
		for i in zufahrten.size():
			var a = _kreuzungen[k][i]
			var ecke: Vector2 = Vector2(k) + AMPEL_ORTE[zufahrten[i]]
			var ort: Vector2 = welt.iso(ecke)
			var sortier: float = _vor_haeusern(ecke, ort.x, ort.y)
			a.position = Vector2(ort.x, sortier)
			a.hoehe = ort.y - sortier
			a.farbe = _ampel_farbe(a.achse)
			a.gehen = _ampel_gehen(a.achse)
			a.fuss = _ampel_fuss(k, zufahrten[i])
			a.queue_redraw()

# Die kleine Ampel fuer Fussgaenger und Raeder steht nur, wo es Gehsteig, Weg oder Radweg gibt (Wunsch des Nutzers
# 30.12.2026): an der neuen Strasse, oder wenn an der Kreuzung ein Weg oder Radweg ankommt
func _ampel_fuss(k: Vector2i, seite: Vector2i) -> bool:
	if welt.regeln["ampel"].has(k):
		return welt.regeln["ampel"][k] == "voll"
	return welt._modern(k) or welt._modern(k + seite) or SEITEN.any(func(s): return not welt.strassen.has(k + s) and (welt.wege.has(k + s) or welt.radwege.has(k + s)))

# ---- Bahnschranken (ab 1990): wo eine Strasse ein Gleis kreuzt, auf beiden Seiten des Gleises ----
# Sie gehen zu, wenn ein Zug kommt, auch auf Max' eigenem Gleis (seit 30.12.2026).
const SCHRANKE_AB := 1990
const SchrankeScript = preload("res://scripts/Schranke.gd")
var _schranken: Dictionary = {}   # Kreuzungs-Kachel -> [Schranke, Schranke]

# Strassen ueber das grosse Gleis draussen (Wunsch des Nutzers 31.12.2026): jede Kachel im Gleis -> Kachel in der Mitte
var _aussen_zone: Dictionary = {}

func _aussen_uebergaenge() -> Dictionary:
	_aussen_zone.clear()
	var l: Dictionary = {}
	if welt.aussenring == null:
		return l
	for k in welt.strassen:
		if not welt._gleis_zu.has(k) or welt.aussenring.laeuft_hier(k) == Vector2i.ZERO:
			continue
		var m: Vector2i = welt.aussenring.auf_mitte(k)
		if welt.kreuz_felder.has(m):
			continue
		_aussen_zone[k] = m
		if k != m:
			continue
		var y: float = welt.aussenring.y_bei(Vector2(k) + Vector2(0.5, 0.5))
		var in_x: bool = welt.aussenring.laeuft_hier(k).x == 0
		var q: Vector2 = welt.aussenring.quer(y) * (welt.bahn.NEBEN if welt.aussenring.doppel_fertig() and welt.aussenring.doppelt(y) > 0.3 else 0.0)
		var weit: float = q.x if in_x else q.y   # auf dieser Seite liegt noch ein Gleis
		var p: Vector2 = welt.aussenring.punkt(y)
		l[k] = [p.x if in_x else p.y, in_x, maxf(0.0, weit), maxf(0.0, -weit), y]
	return l

# Alle Bahnuebergaenge: Kachel -> [Mitte des Gleises quer zur Strasse (Kacheln), Strasse laeuft in x-Richtung?]
func _uebergaenge() -> Dictionary:
	var l: Dictionary = _aussen_uebergaenge()
	if _jahr < SCHRANKE_AB:
		return {}
	for k in welt.strassen:
		var quer_x: bool = welt.strassen.has(k + Vector2i(1, 0)) or welt.strassen.has(k + Vector2i(-1, 0))
		var quer_y: bool = welt.strassen.has(k + Vector2i(0, 1)) or welt.strassen.has(k + Vector2i(0, -1))
		if welt.bahn != null and k.x == welt.bahn.spalte and quer_x:
			l[k] = [welt.bahn.bahnhof.x + welt.bahn.GLEIS, true, welt.bahn.breit(k.y + 0.5)]   # am Ende: so weit rechts liegt dort noch ein Gleis
		elif welt.schienen.has(k):
			var gleis_y: bool = welt.schienen.has(k + Vector2i(0, 1)) or welt.schienen.has(k + Vector2i(0, -1))
			if gleis_y and quer_x:
				l[k] = [k.x + 0.5, true]
			elif not gleis_y and quer_y:
				l[k] = [k.y + 0.5, false]
	return l

func _schranken_setzen() -> void:
	var soll: Dictionary = _uebergaenge()
	for k in welt.kreuz_felder:
		soll.erase(k)
	for k in _schranken.keys():
		if not soll.has(k) or _schranken[k][0].get_meta("lage") != soll[k]:
			for sch in _schranken[k]:
				sch.queue_free()
			_schranken.erase(k)
	for k in soll:
		if _schranken.has(k):
			continue
		var gleis: float = soll[k][0]
		var in_x: bool = soll[k][1]
		var neue: Array = []
		# Rechtsverkehr: jede Schranke steht rechts von den Autos, die auf das Gleis zufahren, der Arm geht quer ueber die Strasse
		for seite in [-1, 1]:
			var weiter: float = 0.0 if soll[k].size() < 3 else (float(soll[k][2]) if seite > 0 else (-float(soll[k][3]) if soll[k].size() > 3 else 0.0))
			var pfosten: Vector2
			var ende: Vector2
			if in_x:
				pfosten = Vector2(gleis + seite * 0.66 + weiter, k.y + (0.92 if seite < 0 else 0.08))
				ende = Vector2(pfosten.x, k.y + (0.12 if seite < 0 else 0.88))
			else:
				pfosten = Vector2(k.x + (0.08 if seite < 0 else 0.92), gleis + seite * 0.66 + weiter)
				ende = Vector2(k.x + (0.88 if seite < 0 else 0.12), pfosten.y)
			var sch = SchrankeScript.new()
			sch.set_meta("lage", soll[k])
			var ort: Vector2 = welt.iso(pfosten)
			var sortier: float = _vor_haeusern(pfosten, ort.x, ort.y)
			sch.position = Vector2(ort.x, sortier)
			sch.hoehe = ort.y - sortier
			sch.arm = welt.iso(ende) - ort
			sch.spiegeln = seite > 0
			get_parent().add_child(sch)
			neue.append(sch)
		_schranken[k] = neue

const SperreScript = preload("res://scripts/Strassensperre.gd")
var _sperren_bild := {}   # Kachel -> Knoten

# Richtungen, in die die Strasse hier weitergeht
func strassen_arme(k: Vector2i) -> Array:
	return SEITEN.filter(func(s): return welt.strassen.has(k + s) and not welt.ist_parkplatz(k + s) and _geht(k, s, false))

func sperren_setzen() -> void:
	for k in welt.sperren.keys():
		if not welt.strassen.has(k):   # Strasse ist weg, dann auch die Sperre
			welt.sperren.erase(k)
	for k in _sperren_bild.keys():
		if not welt.sperren.has(k):
			_sperren_bild[k].queue_free()
			_sperren_bild.erase(k)
	for k in welt.sperren:
		var arme: Array = strassen_arme(k)
		var in_x: bool = not arme.is_empty() and arme[0].x != 0
		if not _sperren_bild.has(k):
			_sperren_bild[k] = SperreScript.new()
			get_parent().add_child(_sperren_bild[k])
		var bild = _sperren_bild[k]
		var mitte: Vector2 = Vector2(k) + Vector2(0.5, 0.5)
		var ab: Vector2 = Vector2(0, 0.27) if in_x else Vector2(0.27, 0)
		var ort: Vector2 = welt.iso(mitte)
		var sortier: float = _vor_haeusern(mitte, ort.x, ort.y)
		bild.position = Vector2(ort.x, sortier)
		bild.hoehe = ort.y - sortier
		bild.quer = welt.iso(mitte + ab) - welt.iso(mitte - ab)
		bild.queue_redraw()

func _schranken_schalten() -> void:
	for k in _schranken:
		var lage: Array = _schranken[k][0].get_meta("lage")
		var zu: bool = welt.bahn != null and (welt.bahn.nah_bei(lage[4]) if lage.size() > 4 else welt.bahn.eigen_nah(k) if welt.schienen.has(k) else k.x == welt.bahn.spalte and welt.bahn.zug_nah(k.y))
		for sch in _schranken[k]:
			sch.zu = zu

# Wie in Oesterreich (Wunsch des Nutzers 29.12.2026, StVO § 38): Rot, Rot und Orange zusammen, Gruen, Gruen blinkt viermal
# (je eine halbe Sekunde an und aus), Orange, Rot. Eine Runde dauert 18 Sekunden, die Achsen sind um die Haelfte versetzt.
const AMPEL_RUNDE := 18.0
func _ampel_farbe(achse: int) -> int:   # 0 rot, 1 orange, 2 gruen (auch blinkend), 3 rot und orange
	var p: float = fmod(_ampel_uhr + achse * AMPEL_RUNDE / 2.0, AMPEL_RUNDE)
	if p < 7.0:
		return 2
	return 1 if p < 8.5 else (3 if p > AMPEL_RUNDE - 1.5 else 0)

func _ampel_dunkel(achse: int) -> bool:   # gerade in der dunklen Haelfte vom Gruenblinken
	var p: float = fmod(_ampel_uhr + achse * AMPEL_RUNDE / 2.0, AMPEL_RUNDE)
	return p > 3.0 and p < 7.0 and fmod(p, 1.0) < 0.5

# Fussgaenger und Raeder: Gruen, solange die Autos hier Rot haben, mit etwas Zeit zum Raeumen davor und danach
func _ampel_gehen(achse: int) -> bool:
	var p: float = fmod(_ampel_uhr + achse * AMPEL_RUNDE / 2.0, AMPEL_RUNDE)
	return p > 9.0 and p < 15.0

func _ampel_gehen_dunkel(achse: int) -> bool:
	var p: float = fmod(_ampel_uhr + achse * AMPEL_RUNDE / 2.0, AMPEL_RUNDE)
	return p > 11.0 and p < 15.0 and fmod(p, 1.0) < 0.5

func _ampeln_schalten(delta: float) -> void:
	var alt: Array = [_ampel_farbe(0), _ampel_farbe(1)]
	_ampel_uhr += delta
	for k in _kreuzungen:
		for a in _kreuzungen[k]:
			var f: int = _ampel_farbe(a.achse)
			var g: bool = _ampel_gehen(a.achse)
			var d: bool = _ampel_dunkel(a.achse)
			var gd: bool = _ampel_gehen_dunkel(a.achse)
			if f != a.farbe or f != alt[a.achse] or g != a.gehen or d != a.dunkel or gd != a.gehen_dunkel:
				a.farbe = f
				a.gehen = g
				a.dunkel = d
				a.gehen_dunkel = gd
				a.queue_redraw()

func _haltelinie(t) -> float:
	return clampf(0.45 - t.laenge() / 2.0, 0.05, 0.3)

# Faehrt t auf eine Ampel zu, die nicht gruen ist, und kann noch halten?
func _rot(t) -> bool:
	if welt.kreuz_felder.has(t.nach) or welt.kreuz_felder.has(t.von):   # Ueber- oder Unterfuehrung: nie warten
		return false
	# Bahnuebergang: warten, wenn ein Zug kommt
	if welt.bahn != null and absi(t.nach.x - welt.bahn.spalte) <= 1 and t.anteil <= _haltelinie(t):
		if welt.bahn.auf_gleis(t.von, t.nach):
			if welt.bahn.zug_nah(t.nach.y):
				return true
			var auf := Vector2i(welt.bahn.spalte, t.nach.y)
			return _schranken.has(auf) and not _schranken[auf].all(func(sch): return sch.ist_frei())
		if t.nach.x == welt.bahn.spalte and t.von.x != t.nach.x:   # steht schon auf dem zweiten Gleis: weiterfahren
			return false
	if _aussen_zone.has(t.nach) and welt.bahn != null:   # draussen ueber das grosse Gleis
		if _aussen_zone.has(t.von) or t.anteil > _haltelinie(t):
			return false
		var mitte: Vector2i = _aussen_zone[t.nach]
		return welt.bahn.nah_bei(welt.aussenring.y_bei(Vector2(mitte) + Vector2(0.5, 0.5))) or _schranken.has(mitte) and not _schranken[mitte].all(func(sch): return sch.ist_frei())
	# Schranke noch nicht ganz oben: weiter warten
	if _schranken.has(t.nach) and not _schranken.has(t.von) and t.anteil <= _haltelinie(t) and not _schranken[t.nach].all(func(sch): return sch.ist_frei()):
		return true
	if welt.schienen.has(t.nach) and not welt.schienen.has(t.von) and welt.bahn != null and t.anteil <= _haltelinie(t) and welt.bahn.eigen_nah(t.nach):   # vor 1990 ohne Schranke
		return true
	if not _kreuzungen.has(t.nach) or _kreuzungen.has(t.von) or t.anteil > _haltelinie(t):
		return false
	return _ampel_farbe(0 if t.nach.x != t.von.x else 1) != 2

# Das Heck laeuft dem Bug nach, wie bei einem echten Auto: Es dreht sich nach und nach und zeigt immer in Fahrtrichtung
func _nachlauf(t, bug: Vector2) -> Vector2:
	var l: float = clampf(t.laenge() * 0.7, 0.25, 0.6)
	if t.heck == Vector2.INF or t.heck.distance_to(bug) > l + 0.8:   # neu auf der Karte oder versetzt
		t.heck = bug - Vector2(t.richtung).normalized() * l
	var zug: Vector2 = bug - t.heck
	if zug.length() > 0.01:
		t.blick = zug.normalized()
	t.heck = bug - t.blick * l
	return bug - t.blick * l * 0.5

func _setze_ort(t, delta: float) -> void:
	var richtung := Vector2(t.nach - t.von)
	if richtung != Vector2.ZERO:
		t.richtung = richtung
	var rechts := Vector2(-t.richtung.y, t.richtung.x)   # Rechtsverkehr
	var seite: float = 0.13 if t.pause <= 0.0 else 0.3   # zum Laden rechts an den Rand
	var im_busbahnhof = null   # auf der gemalten Spur: Kennung des Gebaeudes
	if t.art == "bus":
		im_busbahnhof = _bus_spur.get(t.nach, _bus_spur.get(t.von))
	if im_busbahnhof != null:
		seite = 0.0
	elif t.art in ["rad", "eis"]:
		seite = 0.22
	elif t.art == "mensch":
		seite = 0.33 if welt.strassen.has(t.von) else 0.09
	if t.art in Teilnehmer.FAHRZEUGE and welt.autobahn.ist_block(t.nach):   # zwei Spuren je Richtung
		seite = 0.22 if t.get_index() % 2 == 0 else -0.22
	var ziel: Vector2 = rechts * seite
	t.spur = t.spur.lerp(ziel, minf(1.0, delta * 6.0)) if t.spur != Vector2.INF else ziel
	var kachel: Vector2 = Vector2(t.von) + Vector2(0.5, 0.5) + richtung * t.anteil + t.spur
	kachel = welt.kurven_ort(kachel)
	if t.art in Teilnehmer.FAHRZEUGE:   # weiche Kurven statt Knick (Wunsch des Nutzers 26.12.2026)
		kachel = _nachlauf(t, kachel)
	# Auf der alten Bruecke: oben auf der gewoelbten Fahrbahn, zwischen den Mauern und vor dem Brueckenbild
	var hub: float = welt.bruecken_hub(kachel)
	if hub > 0.0:
		var mitte: float = floorf(kachel.y) + 0.5
		var eng: float = minf(1.0, hub / 5.0)   # die Mauern lassen weniger Platz, vorne am wenigsten
		kachel.y = clampf(kachel.y, mitte - lerpf(0.4, 0.2, eng), mitte + lerpf(0.4, -0.01, eng))
	var ort: Vector2 = welt.iso(kachel) - Vector2(0, hub)
	var sortier: float = ort.y
	ort.y -= welt.neue_bruecke_hub(kachel)   # oben auf der modernen Bruecke
	if hub > 0.0 or welt.bruecken_hub(kachel + richtung * 0.4) > 0.0 or welt.bruecken_hub(kachel - richtung * 0.4) > 0.0:   # auch halb darauf
		sortier = maxf(sortier, welt.bruecken_tiefe + 1.0 + ort.y * 0.001)
	for b in welt.BRUECKEN:   # auf der Strasse am rechten Ende: vor Pfosten und Mauer
		if hub <= 0.0 and Rect2(b.x + 3.0, b.y - 1.0, 1.5, 3.0).has_point(kachel):
			sortier = maxf(sortier, welt.bruecken_tiefe + 7.0 + ort.y * 0.001)
	sortier = _vor_haeusern(kachel, ort.x, sortier)
	var hoch: float = welt.autobahn.hub(kachel, richtung)
	if hoch > 0.0:   # oben auf der Autobahn: nach den Feldern davor zeichnen
		ort.y -= hoch
		sortier = maxf(sortier, welt.iso(kachel.floor()).y + welt.KACHEL_H + 2.0)
	for r in welt._neue_reihen:   # oben auf der Ueberfuehrung: vor ihrem Bild
		if r.size() > 5 and r[5] == "ueber" and welt.neue_bruecke_hub(kachel) > 1.0:
			var s: float = (kachel - Vector2(r[0])).dot(Vector2(r[1]))
			if s >= -float(r[3]) and s <= float(int(r[2]) + int(r[4])):
				sortier = maxf(sortier, welt.deck_sortier(r) + 1.0 + ort.y * 0.001)
	t.self_modulate.a = 0.0 if welt.unter_deckel(kachel) or welt.autobahn.unten(kachel, richtung) else 1.0
	if im_busbahnhof != null and welt._knoten.has(im_busbahnhof):   # vor dem Bussteig, hinter Baum und Schild
		sortier = welt.tiefe_von(welt._knoten[im_busbahnhof]) + 0.5
	if t.bank != null and is_instance_valid(t.bank.bild) and (t.von == t.bank.k or t.nach == t.bank.k):   # vor der Bank, nicht dahinter
		sortier = maxf(sortier, t.bank.bild.position.y + 1.0)
	t.position = Vector2(ort.x, sortier)
	t.hoehe = ort.y - sortier
	t.schritt += delta
	# Neu zeichnen nur, wenn sich das Bild aendert; Fussgaenger wippen, das reicht jedes zweite Mal (29.12.2026)
	var stand: Vector4 = Vector4(snappedf(t.hoehe, 0.2), signf(t.pause), snappedf(t.blick.angle(), 0.02), t.richtung.angle())
	if stand != t.gemalt or t.blaulicht or t.art == "eis" or ((not t.art in Teilnehmer.FAHRZEUGE or t.raucht()) and (_bild_nr + t.get_index()) % 2 == 0):
		t.gemalt = stand
		t.queue_redraw()
