extends "res://scripts/RingZug.gd"
# Zug auf einer offenen Strecke aus Kachelpunkten (Wunsch des Nutzers 22.12.2026):
# - als Ausflug des grossen Zugs: vom Hauptgleis in den Schienenkreis, dort halten, zurueck (Bahn.gd)
# - als Pendelzug auf selbst gemalten Gleisen: faehrt hin und her (SchienenZug.gd)
# Die Wagenbilder setzt RingZug._zeichne.

signal fertig

const SCHRITT := 2.15      # Abstand von Wagen zu Wagen, wie beim grossen Zug (Bahn.ABSTAND)
const WLAENGE := 1.9
const HALT_ZEIT := 6.0
const VOR_SIGNAL := 0.7    # so weit vor einem Signal auf Halt bleibt er stehen

var pfad: Array = []       # Eckpunkte der Strecke (Kachel-Koordinaten)
var anzahl := 3
var endlos := false        # true: hin und her ohne Ende
var halt_idx := -1         # Index in pfad, bei dem der Zug haelt (Bahnhof)
var anlauf := 0.0          # wo die Spitze beim Start steht (Strecke ab Anfang)
var pause_ende := 4.0
var gast_punkt := Vector2.INF       # ab hier faehrt er auf dem grossen Gleis (SchienenZug.gd)
var gast_bereich := Vector2.ZERO    # y-Bereich, den er dort braucht
var _gast_s := -1.0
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
	if gast_punkt.is_finite():
		var nah := 1e9
		for i in weg.size():
			var ab: float = (weg[i] as Vector2).distance_to(gast_punkt)
			if ab < nah:
				nah = ab
				_gast_s = float(_abschnitte[i])
	if halt_idx >= 0:
		var best := 1e9
		for i in weg.size():
			var d: float = (weg[i] as Vector2).distance_to(halt_p)
			if d < best:
				best = d
				_halt_s = float(_abschnitte[i])

func _punkt(s: float) -> Vector2:
	s = clampf(s, 0.0, _laenge)
	var i := 0
	while i < weg.size() - 2 and _abschnitte[i + 1] < s:
		i += 1
	var a: Vector2 = weg[i]
	var b: Vector2 = weg[i + 1]
	var t: float = (s - float(_abschnitte[i])) / maxf(0.001, a.distance_to(b))
	return a.lerp(b, clampf(t, 0.0, 1.0))

# Vor der Weiche warten, solange auf dem grossen Gleis ein Zug ist; danach haelt der grosse Zug Abstand (Bahn.gast)
func _darf_weiter(delta: float) -> bool:
	if _gast_s < 0.0 or welt.bahn == null:
		return true
	var vorn: float = _s if _dir > 0 else _s + _spanne
	if _dir > 0 and vorn <= _gast_s and vorn + tempo * delta > _gast_s:
		if not welt.bahn.frei(gast_bereich):
			return false
		welt.bahn.gast = gast_bereich
	elif _dir < 0 and vorn < _gast_s:
		welt.bahn.gast = Vector2.ZERO
	return true

func _exit_tree() -> void:
	super()
	if _gast_s >= 0.0 and welt != null and welt.bahn != null and is_instance_valid(welt.bahn):
		welt.bahn.gast = Vector2.ZERO

# Steht gleich voraus ein eigenes Signal auf Halt? Wer schon daran vorbei ist, faehrt weiter.
func _rot_voraus(delta: float) -> bool:
	for k in welt.signale:
		if welt.signale[k]:
			continue
		var m := Vector2(k) + Vector2(0.5, 0.5)
		var nah := 0.8
		var s := -1.0
		for i in weg.size():
			var d: float = (weg[i] as Vector2).distance_to(m)
			if d < nah:
				nah = d
				s = float(_abschnitte[i])
		var weit: float = _dir * (s - _s) - VOR_SIGNAL
		if s >= 0.0 and weit >= 0.0 and weit <= tempo * delta:
			return true
	return false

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
	return _dir > 0 and _s <= _spanne + 0.01

func _process(delta: float) -> void:
	if _wagen.is_empty() or _aus:
		return
	if halten and endlos and _dir > 0 and not steht_hinten():   # gleich zurueck nach hinten
		_s -= _spanne
		_dir = -1
		_wartet = 0.0
	if halten and steht_hinten():
		pass
	elif _wartet > 0.0:
		_wartet -= delta
	elif not _rot_voraus(delta) and _darf_weiter(delta):
		_s += _dir * tempo * delta
		if endlos:
			if _dir > 0 and _s >= _laenge:
				_s = _laenge - _spanne   # die Spitze wechselt ans andere Ende
				_dir = -1
				_wartet = pause_ende
			elif _dir < 0 and _s <= 0.0:
				_s = _spanne
				_dir = 1
				_wartet = pause_ende
		else:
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
		n.position = welt.iso(mitte)
		n.z_index = 1 if bahnhof.has_point(mitte) and welt.haus_flaechen.has(bahnhof_id) and not welt.leere_plaetze.has(bahnhof_id) else 0
		n.set_meta("vorn", _punkt(vorn))
		n.set_meta("hinten", _punkt(hinten))
		n.queue_redraw()
