extends "res://scripts/RingZug.gd"
# Zug auf einer offenen Strecke aus Kachelpunkten (Wunsch des Nutzers 22.12.2026):
# - als Ausflug des grossen Zugs: vom Hauptgleis in den Schienenkreis, dort halten, zurueck (Bahn.gd)
# - als Max' eigener Zug auf selbst gemalten Gleisen (SchienenZug.gd)
# Die Wagenbilder setzt RingZug._zeichne.

signal fertig

const SCHRITT := 2.15      # Abstand von Wagen zu Wagen, wie beim grossen Zug (Bahn.ABSTAND)
const WLAENGE := 1.9
const HALT_ZEIT := 6.0
const NACH_RUNDE := 10.0   # so lange steht er danach daheim, bevor er wieder hinaus will
const VOR_SIGNAL := 0.7    # so weit vor einem Signal auf Halt bleibt er stehen

var pfad: Array = []       # Eckpunkte der Strecke (Kachel-Koordinaten)
var anzahl := 3
var endlos := false        # true: Max' eigener Zug auf seinem Gleis
var halt_idx := -1         # Index in pfad, bei dem der Zug haelt (Bahnhof)
var anlauf := 0.0          # wo die Spitze beim Start steht (Strecke ab Anfang)
var rueck := false          # schiebt rueckwaerts: die Lok bleibt vorne
# Max' Zug auf dem grossen Gleis (SchienenZug.gd, Wunsch des Nutzers 30.12.2026): ueber die Weiche hinaus, einmal rundherum, zurueck
var gast_i := -1            # Index in pfad, bei dem die Weiche beginnt (-1 = keine)
var runde_n := 0            # so viele Punkte hat eine ganze Runde (0 = keine Runde moeglich)
var gast_y := 0.0           # hier (y) kommt er auf das grosse Gleis ...
var vor := 1                # ... und faehrt in dieser Richtung weiter
var weiche_offen: Callable
var draussen := false       # gerade ueber die Weiche hinaus
var will_hinaus := false    # steht an der offenen Weiche und wartet auf freie Fahrt
var steht := false          # muss gerade warten
var stopp_s := -1.0         # hier haelt er vor dem Signal an der Weiche (SchienenZug.signal_suchen)
var _gast_s := -1.0
var _ziel_s := 0.0
var _runde := 0.0           # Laenge einer Runde
var _bis_s := 0.0           # dort kehrt er draussen um
var _mit_runde := false
var _signal_s := {}
var _huellen: Array = []
var halten := false         # hinten am Gleisende warten, der grosse Zug will herein (Bahn.gd)
var tempo := 2.4
var _s := 0.0              # Lage der Spitze auf der Strecke
var _dir := 1
var _spanne := 0.0
var _wartet := 0.0
var _halt_s := -1.0
var _schon_gehalten := false
var _aus := false

func _ready() -> void:
	if pfad.size() < 2:
		queue_free()
		return
	bild_breite = 165.0   # so gross wie der grosse Zug (Bahn.WAGEN_BREITE)
	_weich()
	_spanne = (anzahl - 1) * SCHRITT + WLAENGE
	_s = anlauf if anlauf > 0.0 else _spanne
	if endlos:   # auf schraegen Gleisen ist der Zug laenger (in Kacheln)
		_spanne *= _mass()
		_s = _spanne
	for i in anzahl:
		var n := Node2D.new()
		n.draw.connect(_zeichne.bind(n, i))
		if endlos:   # in einer Huelle: sie bestimmt, was davor und dahinter liegt
			var h := Node2D.new()
			h.add_child(n)
			welt._ebene.add_child(h)
			_huellen.append(h)
		else:
			welt._ebene.add_child(n)
		_wagen.append(n)

# Ecken abrunden, damit der Zug um die Kurve faehrt statt abzuknicken
func _weich() -> void:
	var halt_p := Vector2.ZERO
	if halt_idx >= 0 and halt_idx < pfad.size():
		halt_p = pfad[halt_idx]
	var p: Array = pfad.duplicate()
	for _i in 2:
		var q: Array = [p[0]]
		for i in p.size() - 1:
			var a: Vector2 = p[i]
			var b: Vector2 = p[i + 1]
			q.append(a.lerp(b, 0.25))
			q.append(a.lerp(b, 0.75))
		q.append(p[p.size() - 1])
		p = q
	weg = p
	_abschnitte = [0.0]
	_laenge = 0.0
	for i in weg.size() - 1:
		_laenge += (weg[i] as Vector2).distance_to(weg[i + 1])
		_abschnitte.append(_laenge)
	if gast_i >= 0:   # nach zweimal Abrunden liegt Punkt i bei 3 + 4 * i
		_gast_s = float(_abschnitte[3 + 4 * (gast_i - 1)])
		_ziel_s = float(_abschnitte[3 + 4 * (gast_i + 8)])
		if runde_n > 0:
			_runde = float(_abschnitte[3 + 4 * (gast_i + 10 + runde_n)]) - float(_abschnitte[3 + 4 * (gast_i + 10)])
	if halt_idx >= 0:
		var best := 1e9
		for i in weg.size():
			var d: float = (weg[i] as Vector2).distance_to(halt_p)
			if d < best:
				best = d
				_halt_s = float(_abschnitte[i])

func _punkt(s: float) -> Vector2:
	s = clampf(s, 0.0, _laenge)
	var i: int = clampi(_abschnitte.bsearch(s) - 1, 0, weg.size() - 2)
	var a: Vector2 = weg[i]
	var b: Vector2 = weg[i + 1]
	var t: float = (s - float(_abschnitte[i])) / maxf(0.001, a.distance_to(b))
	return a.lerp(b, clampf(t, 0.0, 1.0))

# Darf er ueber die Weiche hinaus? Bahn.gd laesst ihn hinter oder vor dem grossen Zug mitfahren, der in dieselbe Richtung faehrt
func _hinaus() -> bool:
	if welt.bahn == null or not weiche_offen.call() or halten:
		return false
	var wie: int = welt.bahn.gast_start(self, _runde > 0.0)
	if wie == 0:
		return false
	_mit_runde = wie == 2
	_bis_s = minf(_laenge, _ziel_s + _spanne + 0.8 + (_runde if _mit_runde else 0.0))
	draussen = true
	welt.bahn.gast = self
	welt.bahn._nach_runde = true
	return true

# [hinten, vorne] auf dem grossen Gleis, als y in Fahrtrichtung vor weitergezaehlt (Bahn.gd rechnet im Kreis)
func auf_gleis() -> Array:
	var v: float = _s if _dir > 0 else _s + _spanne
	var f: float = welt.bahn.ganz() / _runde if _runde > 0.0 else 1.0
	return [gast_y + vor * maxf(0.0, v - _spanne - _ziel_s) * f, gast_y + vor * maxf(0.0, v - _ziel_s) * f]

func _drinnen() -> void:
	draussen = false
	steht = false
	if welt != null and welt.bahn != null and is_instance_valid(welt.bahn) and is_same(welt.bahn.gast, self):
		welt.bahn.gast = null

# Die Lok kommt ans andere Ende, es geht in die Gegenrichtung
func umdrehen() -> void:
	rueck = false
	_s += _spanne * -_dir
	_dir = -_dir
	_wartet = 0.6

# Stelle der Strecke, die diesem Punkt vor der Weiche am naechsten ist
func stelle(p: Vector2) -> float:
	var nah := INF
	var s := 0.0
	for i in weg.size():
		if _abschnitte[i] > _gast_s:
			break
		var d: float = (weg[i] as Vector2).distance_to(p)
		if d < nah:
			nah = d
			s = _abschnitte[i]
	return s

# Zur Weiche schicken
func losschicken() -> void:
	if _dir < 0 and not draussen:
		umdrehen()

func _exit_tree() -> void:
	super()
	for h in _huellen:
		if is_instance_valid(h):
			h.queue_free()
	_drinnen()

# Steht gleich voraus ein eigenes Signal auf Halt? Wer schon daran vorbei ist, faehrt weiter.
func _rot_voraus(delta: float) -> bool:
	var eigen = welt.bahn.eigen if welt.bahn != null else null
	var werk = eigen.map._stellwerk if eigen != null and is_instance_valid(eigen) else null
	for k in welt.signale:
		if welt.signale[k]:
			continue
		if not _signal_s.has(k):   # alle Stellen der Strecke, an denen es steht
			var m := Vector2(k) + Vector2(0.5, 0.5)
			var stellen: Array = []
			var nah := 0.8
			for i in weg.size():
				var d: float = (weg[i] as Vector2).distance_to(m)
				if d >= 0.8:
					nah = 0.8
				elif d < nah:
					if nah < 0.8:
						stellen.pop_back()
					nah = d
					stellen.append(float(_abschnitte[i]))
			_signal_s[k] = stellen
		for s in _signal_s[k]:
			if werk != null and werk.steige.has(k):   # am Bahnhof hat jede Richtung ihr eigenes Signal
				var i: int = clampi(_abschnitte.bsearch(s), 1, weg.size() - 2)
				if not werk.gilt(k, signi(roundi((weg[i + 1].y - weg[i - 1].y) * _dir * 10.0))):
					continue
			var weit: float = _dir * (s - _s) - VOR_SIGNAL
			if weit >= 0.0 and weit <= tempo * delta:
				return true
	return false

# ---- Bahnuebergaenge auf Max' Gleis (30.12.2026): die Schranken gehen auch fuer seinen Zug zu ----
var _faehrt := false
var _kreuz_s := {}   # Kachel -> Stelle der Strecke, -1 = liegt nicht darauf

func _kreuz(k: Vector2i) -> float:
	if not _kreuz_s.has(k):
		var m := Vector2(k) + Vector2(0.5, 0.5)
		var nah := 0.7
		_kreuz_s[k] = -1.0
		for i in weg.size() - 1:
			var p: Vector2 = Geometry2D.get_closest_point_to_segment(m, weg[i], weg[i + 1])
			if p.distance_to(m) < nah:
				nah = p.distance_to(m)
				_kreuz_s[k] = float(_abschnitte[i]) + (weg[i] as Vector2).distance_to(p)
	return _kreuz_s[k]

func kreuz_nah(k: Vector2i) -> bool:
	var s: float = _kreuz(k)
	if s < 0.0:
		return false
	var unten: float = _s - _spanne if _dir > 0 else _s
	var rand: float = 1.2 if _faehrt else 0.55   # steht er knapp daneben, bleibt die Strasse frei
	if s > unten - rand and s < unten + _spanne + rand:   # steht oder faehrt gerade darueber
		return true
	var weit: float = unten - s if rueck or _dir < 0 else s - unten - _spanne
	if weit < 0.0 or halten and not draussen and not rueck:
		return false
	if rueck:   # so weit schiebt er zurueck, dann bleibt er stehen
		var bis: float = _spanne if halten else (stopp_s if stopp_s >= 0.0 else _gast_s)
		if s < bis - _spanne:
			return false
	elif _rot_voraus(weit / tempo):
		return false
	elif _dir > 0 and not draussen:
		for g in [stopp_s, _gast_s]:
			if g >= _s - 0.01 and g < s:   # davor wartet er noch auf freie Fahrt
				return false
	return maxf(_wartet, 0.0) + weit / (welt.bahn.TEMPO if draussen else tempo) < welt.bahn.VORLAUF_ZEIT

func _uebergang_voraus(hinten: bool = false) -> bool:   # hinten: er schiebt gleich zurueck
	var ab: float = _s - _spanne - 9.0 if hinten else _s
	return welt.schienen.keys().any(func(k): return welt.strassen.has(k) and _kreuz(k) > ab and _kreuz(k) < ab + 9.0)

# Wie lang eine Kachel Gleis hier auf dem Schirm ist, verglichen mit dem geraden Gleis: damit die Wagen nicht auseinanderklaffen
func _mass() -> float:
	if not elektrisch:   # diese Wagen drehen sich wirklich mit (ZugBild.gd) und sind immer gleich lang
		return 1.0
	var d: Vector2 = _punkt(_s - _dir * 0.2) - _punkt(_s - _dir * 1.2)
	if d.length() < 0.01:
		return 1.0
	var hier: float = (welt.iso(d.normalized()) - welt.iso(Vector2.ZERO)).length()
	return clampf((welt.iso(Vector2(1, 0)) - welt.iso(Vector2.ZERO)).length() / maxf(1.0, hier), 0.75, 1.5)

func steht_hinten() -> bool:
	return not draussen and (_s <= _spanne + 0.01 if _dir > 0 else _s <= 0.01)

func _process(delta: float) -> void:
	if _wagen.is_empty() or _aus:
		return
	if endlos:
		var vorher: float = _s
		_pendeln(delta)
		_faehrt = _s != vorher
	elif _wartet > 0.0:
		_wartet -= delta
	elif not _rot_voraus(delta):
		_s += tempo * delta
		if _halt_s >= 0.0 and not _schon_gehalten and _s - _spanne / 2.0 >= _halt_s:
			_schon_gehalten = true
			_wartet = HALT_ZEIT
		if _s >= _laenge:
			_aus = true
			fertig.emit()
			queue_free()
			return
	var mass: float = _mass()
	for i in anzahl:
		var vorn: float = _s - _dir * i * SCHRITT * mass
		var hinten: float = vorn - _dir * WLAENGE * mass
		var mitte: Vector2 = _punkt((vorn + hinten) / 2.0)   # genau auf dem Gleis, auch in Kurven
		var n: Node2D = _wagen[i]
		if draussen or not n.visible:
			n.visible = not (draussen and welt.bahn.im_berg(mitte))
		if _huellen.is_empty():
			n.position = welt.iso(mitte)
		else:
			var ort: Vector2 = welt.iso(mitte)
			var h: Node2D = _huellen[i]
			h.position = Vector2(ort.x, welt.bahn.sortier(mitte, ort) if draussen else ort.y)
			n.position = ort - h.position
		n.z_index = 1 if bahnhof.has_point(mitte) and welt.haus_flaechen.has(bahnhof_id) and not welt.leere_plaetze.has(bahnhof_id) else 0
		n.set_meta("vorn", _punkt(vorn))
		n.set_meta("hinten", _punkt(hinten))
		n.queue_redraw()

# Max' Zug dreht nie von selbst um und faehrt nicht hin und her (Wunsch des Nutzers 30.12.2026): Er wartet vor der Weiche,
# bis Max sie stellt, faehrt eine Runde und schiebt rueckwaerts auf sein Gleis zurueck. Umdrehen kann ihn nur Max (Knopf).
func _pendeln(delta: float) -> void:
	will_hinaus = false
	if halten and not draussen:
		if steht_hinten():
			rueck = false
			_wartet = 3.0 if _uebergang_voraus() else 0.0   # danach erst losfahren, wenn die Schranken zu sind
			return
		if _dir > 0 and not rueck:   # Platz machen: gleich rueckwaerts nach hinten
			rueck = true
			_wartet = 3.0 if _uebergang_voraus(true) else 0.0
	if _wartet > 0.0:
		_wartet -= delta
		return
	var weit: float = (welt.bahn.TEMPO if draussen else tempo) * delta
	if rueck:
		_schiebe_heim(weit * (0.6 if draussen else 1.0))
		return
	if _rot_voraus(delta):
		steht = true
		return
	if draussen and not welt.bahn.gast_frei(self):   # der grosse Zug ist gleich voraus
		steht = true
		if not _mit_runde and _s - _spanne > _ziel_s:
			rueck = true
		return
	steht = false
	if _dir < 0:   # von Max umgedreht: bis ans andere Ende, dort warten
		_s = maxf(0.0, _s - weit)
		return
	for g in [stopp_s, _gast_s]:
		if g < 0.0 or draussen or _s > g or _s + weit < g:
			continue
		if weiche_offen.call():
			will_hinaus = true
			if _hinaus():
				if _uebergang_voraus():
					_wartet = 4.0   # erst muessen die Schranken zu sein
				elif stopp_s >= 0.0:
					_wartet = 1.0   # erst geht das Signal auf Fahrt
			_s = maxf(_s, g - weit)
		else:
			_s = g
		return
	_s += weit
	if not draussen:
		_s = minf(_s, _laenge)
	elif _s >= _bis_s:
		_s = _bis_s
		rueck = true
		_wartet = 1.5
		if _mit_runde:   # nach der Runde ist er wieder dort, wo er hinausgefahren ist
			_s -= _runde

# Rueckwaerts: zurueck bis vor die Weiche oder, wenn der grosse Zug herein will, ganz nach hinten
func _schiebe_heim(weit: float) -> void:
	steht = false
	_s -= weit
	if draussen and _s <= _gast_s:
		_drinnen()
	if draussen:
		return
	if halten:
		_s = maxf(_s, _spanne)
	elif _s <= (stopp_s if stopp_s >= 0.0 else _gast_s):
		rueck = false
		_wartet = NACH_RUNDE
