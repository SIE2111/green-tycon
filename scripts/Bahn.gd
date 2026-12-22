extends Node2D
# Die Eisenbahn: ein gerades Gleis quer ueber die ganze Karte, der alte Bahnhof und fahrende Zuege.
# Das Gleis laeuft in y-Richtung (auf dem Bild von links unten nach rechts oben).

const GLEIS := 3.12        # so weit rechts im Bahnhofsbild liegt das Gleis (in Kacheln)
const BILD := "res://assets/verkehr/%s.png"
const WAGEN_BREITE := 165.0
const ABSTAND := 2.15      # Kacheln von Wagen zu Wagen
const TEMPO := 3.0         # Kacheln pro Sekunde
const HALT := 6.0          # Sekunden am Bahnhof
const PAUSE := 9.0         # Sekunden bis zum naechsten Zug

var welt
var bahnhof := Vector2i.ZERO   # Ecke des 4x4-Grundstuecks
var spalte := 0                # Kachel-Spalte, durch die das Gleis laeuft
var _haus: Sprite2D = null
var _wagen: Array = []         # [Sprite2D, Bildname, rueckwaerts]
var _ort := 0.0                # y-Lage des ersten Wagens
var _richtung := -1
var _warten := 3.0
var _halt := 0.0
var _gehalten := false
var _zug_nr := 0
var elektrisch := false   # mit Oberleitung (Bahnstrom.gd)
var _ausflug := false     # der Zug ist gerade im Schienenkreis (PendelZug.gd)
var _aus_y := 0.0
var _aus_richtung := 1

func elektrifiziert() -> void:
	elektrisch = true
	for w in _wagen:
		w[0].queue_free()
	_wagen.clear()
	_warten = 1.0
	queue_redraw()

func starte(w, k: Vector2i) -> void:
	welt = w
	bahnhof = k
	spalte = int(floor(k.x + GLEIS))
	_haus = welt._sprite(load("res://assets/gebaeude/alterbahnhof_1.png"), 4)
	_haus.position = welt.unten(k, 4)
	welt._ebene.add_child(_haus)
	queue_redraw()

func _punkt(x: float, y: float) -> Vector2:
	return welt.iso(Vector2(x, y))

func _draw() -> void:
	if welt == null:
		return
	var x: float = bahnhof.x + GLEIS
	var von: float = -welt.RAND
	var bis: float = welt.N + welt.RAND
	draw_colored_polygon(PackedVector2Array([_punkt(x - 0.36, von), _punkt(x + 0.36, von), _punkt(x + 0.36, bis), _punkt(x - 0.36, bis)]), Color(0.56, 0.52, 0.47))
	var y: float = von + 0.1
	while y < bis:   # Schwellen
		draw_line(_punkt(x - 0.28, y), _punkt(x + 0.28, y), Color(0.36, 0.25, 0.17), 5.0)
		y += 0.27
	for s in [-0.17, 0.17]:   # Schienen
		draw_line(_punkt(x + s, von), _punkt(x + s, bis), Color(0.24, 0.24, 0.26), 4.0, true)
		draw_line(_punkt(x + s, von) + Vector2(0, -1.5), _punkt(x + s, bis) + Vector2(0, -1.5), Color(0.72, 0.73, 0.76), 1.5, true)
	if elektrisch:   # Masten und Fahrdraht
		var hoch := Vector2(0, -105)
		draw_line(_punkt(x, von) + hoch, _punkt(x, bis) + hoch, Color(0.15, 0.15, 0.17), 2.0, true)
		y = von + 1.0
		while y < bis:
			var fuss := _punkt(x - 0.55, y)
			draw_line(fuss, fuss + hoch + Vector2(0, -8), Color(0.35, 0.37, 0.4), 4.0, true)
			draw_line(fuss + hoch, _punkt(x, y) + hoch, Color(0.35, 0.37, 0.4), 2.0, true)
			y += 3.0

# Alte Zuege mit Diesellok, mit Oberleitung der E-Triebwagen
func _neuer_zug(_jahr: int) -> void:
	for w in _wagen:
		w[0].queue_free()
	_wagen.clear()
	_zug_nr += 1
	_richtung = -1 if _zug_nr % 2 == 1 else 1
	var folge: Array = ["zug_diesellok", "zug_wagen_alt", "zug_wagen_alt"]
	if elektrisch:
		folge = ["tw_kopf", "tw_ende"]   # kleine Triebwagen-Garnitur (Bogen V9): vorne und hinten ein Fuehrerstand, tw_mitte nur fuer spaeter
	elif _zug_nr % 3 == 0:
		folge = ["zug_diesellok", "zug_gueter", "zug_gueter", "zug_gueter"]
	for i in folge.size():
		var s := Sprite2D.new()
		s.centered = false
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		welt._ebene.add_child(s)
		if folge[i] == "zug_diesellok":
			s.add_child(_rauch())
		# der hintere Triebkopf schaut zurueck
		_wagen.append([s, folge[i], folge[i] == "zug_elektro" and i == folge.size() - 1])
	_ort = welt.N + welt.RAND + 1.0 if _richtung < 0 else -welt.RAND - 1.0
	_gehalten = false

# Der Zug biegt in den Schienenkreis ab. Dort fahren gezeichnete Wagen (sie koennen jede Richtung), danach geht es weiter.
func _ausflug_start(reihe: float) -> void:
	var rp: Dictionary = welt.ring_pfad
	var n: int = _wagen.size()
	var pad: float = ABSTAND * (n - 1) + 1.9 + 4.0
	var xh: float = bahnhof.x + GLEIS
	var davor := Vector2(xh, reihe - _richtung * pad)
	var pfad: Array = [davor, Vector2(xh, reihe)]
	var abz: Array = rp["abz"]
	pfad.append_array(abz)
	var kreis: Array = rp["schleife"]
	var halt_idx: int = pfad.size() + int(rp["halt"])
	pfad.append_array(kreis)
	# nach der Runde bis zur zweiten Weiche, dort zurueck aufs grosse Gleis, weiter in derselben Fahrtrichtung
	for i in range(0, int(rp["rueck_i"]) + 1):
		pfad.append(kreis[i])
	var rueck: Array = rp["rueck"]
	pfad.append_array(rueck)
	var reihe2: float = (rueck[rueck.size() - 1] as Vector2).y
	var hinaus := Vector2(xh, reihe2 + _richtung * pad)
	pfad.append(Vector2(xh, reihe2))
	pfad.append(hinaus)
	var z = load("res://scripts/PendelZug.gd").new()
	z.welt = welt
	z.pfad = pfad
	z.anzahl = n
	z.elektrisch = elektrisch
	z.halt_idx = halt_idx
	z.anlauf = pad
	z.tempo = TEMPO * 0.55
	z.bahnhof = rp["bahnhof"]
	z.bahnhof_id = rp["id"]
	welt.add_child(z)
	welt.ring_zug.pause = true
	_ausflug = true
	_aus_y = hinaus.y
	_aus_richtung = _richtung
	for w in _wagen:
		w[0].visible = false
	z.fertig.connect(_ausflug_ende)

func _ausflug_ende() -> void:
	_ausflug = false
	if welt.ring_zug != null and is_instance_valid(welt.ring_zug):
		welt.ring_zug.pause = false
	if _wagen.is_empty():
		_warten = PAUSE
		return
	_ort = _aus_y   # weiter in derselben Fahrtrichtung
	var ziel: float = bahnhof.y + 2.0 + _richtung * ABSTAND * (_wagen.size() - 1) / 2.0
	_gehalten = (ziel - _ort) * _richtung <= 0.0   # der alte Bahnhof liegt noch voraus: dort halten

# Dunkle Rauchfahne der Diesellok; sie bleibt in der Luft stehen, waehrend die Lok weiterfaehrt
func _rauch() -> CPUParticles2D:
	var r := CPUParticles2D.new()
	r.name = "Rauch"
	r.texture = welt._wolken_textur()
	r.local_coords = false
	r.amount = 16
	r.lifetime = 2.4
	r.direction = Vector2(0, -1)
	r.spread = 14.0
	r.gravity = Vector2(14, -10)
	r.initial_velocity_min = 60.0
	r.initial_velocity_max = 110.0
	var k := Curve.new()
	k.add_point(Vector2(0.0, 0.35))
	k.add_point(Vector2(1.0, 1.0))
	r.scale_amount_curve = k
	var breite: float = r.texture.get_width()
	r.scale_amount_min = 110.0 / breite
	r.scale_amount_max = 170.0 / breite
	var farben := Gradient.new()
	farben.set_color(0, Color(0.25, 0.24, 0.23, 0.55))
	farben.set_color(1, Color(0.45, 0.44, 0.43, 0.0))
	r.color_ramp = farben
	return r

# Kommt gerade ein Zug an diese Kachel-Zeile? Dann warten die Fahrzeuge am Bahnuebergang
func zug_nah(zeile: int) -> bool:
	if _wagen.is_empty() or _ausflug:
		return false
	var ende: float = _ort - _richtung * ABSTAND * (_wagen.size() - 1)
	return zeile + 0.5 > minf(_ort, ende) - 2.5 and zeile + 0.5 < maxf(_ort, ende) + 2.5

func _process(delta: float) -> void:
	if welt == null or welt.verkehr == null:
		return
	if _wagen.is_empty():
		_warten -= delta
		if _warten <= 0.0:
			_neuer_zug(welt.verkehr._jahr)
		return
	var vorher: float = _ort
	if _ausflug:
		return
	if _halt > 0.0:
		_halt -= delta
	else:
		_ort += _richtung * TEMPO * delta
		# in der Mitte des Zugs am Bahnhof halten
		var ziel: float = bahnhof.y + 2.0 + _richtung * ABSTAND * (_wagen.size() - 1) / 2.0
		if not _gehalten and (vorher - ziel) * (_ort - ziel) <= 0.0:
			_ort = ziel
			_halt = HALT
			_gehalten = true
	# jeder zweite Zug biegt am Abzweig in den Schienenkreis ab, faehrt eine Runde und kommt zurueck
	if _halt <= 0.0 and not welt.ring_pfad.is_empty() and _richtung == int(welt.ring_pfad["richtung"]) and welt.ring_zug != null and is_instance_valid(welt.ring_zug):
		var reihe: float = float(welt.ring_pfad["row"])
		if vorher != _ort and (vorher - reihe) * (_ort - reihe) <= 0.0:
			_ausflug_start(reihe)
			return
	var grenzen: Array = welt.haus_grenzen()
	var sichtbar := false
	for i in _wagen.size():
		var y: float = _ort - _richtung * ABSTAND * i
		var s: Sprite2D = _wagen[i][0]
		s.visible = y > -welt.RAND + 0.8 and y < welt.N + welt.RAND - 0.8
		sichtbar = sichtbar or s.visible
		var blick: int = -_richtung if _wagen[i][2] else _richtung
		s.texture = load(BILD % (String(_wagen[i][1]) + ("_h" if blick < 0 else "_v")))
		s.flip_h = blick > 0
		var f: float = WAGEN_BREITE / s.texture.get_width()
		s.scale = Vector2(f, f)
		var kachel := Vector2(bahnhof.x + GLEIS, y)
		var ort: Vector2 = welt.iso(kachel)
		var sortier: float = ort.y
		if y > bahnhof.y - 1.5 and y < bahnhof.y + 5.5:   # vor dem Bahnhof gezeichnet
			sortier = maxf(sortier, _haus.position.y + 1.0 + ort.y * 0.0001)
		welt.verkehr._haeuser = grenzen
		sortier = welt.verkehr._vor_haeusern(kachel, ort.x, sortier)
		s.position = Vector2(ort.x, sortier)
		var tex: Vector2 = s.texture.get_size()
		s.offset = Vector2(-tex.x / 2.0, -tex.y + tex.x / 4.0 + (ort.y - sortier) / f)
		var rauch: CPUParticles2D = s.get_node_or_null("Rauch")
		if rauch != null:   # ueber dem Dach der Lok
			rauch.position = s.offset + Vector2(tex.x * 0.5, tex.y * 0.28)
	var weg: bool = _ort < -welt.RAND - ABSTAND * 5 if _richtung < 0 else _ort > welt.N + welt.RAND + ABSTAND * 5
	if weg and not sichtbar:
		for w in _wagen:
			w[0].queue_free()
		_wagen.clear()
		_warten = PAUSE
