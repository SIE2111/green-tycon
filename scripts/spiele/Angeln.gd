extends "res://scripts/spiele/KartenSpiel.gd"
# "Der grosse Fang" (Wunsch des Nutzers 25.12.2026): Max hilft dem Angler am echten Fluss. Auswerfen, warten bis der
# Schwimmer untertaucht, die Schnur im gruenen Bereich halten, den Fisch erkennen, messen und entscheiden: mitnehmen oder
# zuruecksetzen. Je sauberer der Fluss, desto mehr Arten beissen an. Danach bleibt der Angler am Ufer stehen (Schmuck).
# Fakten (Masse, nasse Haende) in docs/klimawissen.md.

const FischBild = preload("res://scripts/FischBild.gd")
const ZIEL := 5              # so viele Fische richtig entschieden
const BISS_ZEIT := 1.6       # so lange ist der Schwimmer unter Wasser
const GRUEN := [0.32, 0.74]  # Spannung der Schnur
const BREITE := 392.0
# Gemalte Angler (Bogen F2): Fuesse (Anteil der Breite), Spitze der Rute (Anteil), Groesse zum stehenden Mann
const FIGUR := {
	"angler_steht": [0.29, Vector2(0.98, 0.20), 1.0], "angler_wurf": [0.73, Vector2(0.01, 0.01), 1.06],
	"angler_drill": [0.38, Vector2(0.99, 0.06), 1.02], "angler_freut": [0.40, Vector2(0.9, 0.3), 1.0],
	"anglerin_kescher": [0.40, Vector2.ZERO, 0.96], "anglerin_misst": [0.40, Vector2.ZERO, 0.86], "anglerin_frei": [0.35, Vector2.ZERO, 0.72],
}

var klar := 100.0            # Wasser in Prozent (Auftraege.gd)
var projekt := 4             # fertige Schritte am Fluss

var phase := "bereit"        # bereit, warten, drill, art, messen, frei, ende
var fisch := ""
var laenge := 0              # cm
var gut := 0
var frei_gelassen := 0
var arten: Array = []        # schon gefangen
var _antworten: Array = []
var _uhr := 0.0
var _beisst := 3.0           # Sekunden bis zum Biss
var _zupft := 0.0
var _spannung := 0.45
var _nah := 0.0              # 1 = Fisch ist am Ufer
var _locker := 0.0
var _kurbelt := false
var _flucht := 0.0           # so lange zieht der Fisch gerade
var _ruhe := 1.5
var _nass := false           # weiss Max schon, wie man einen Fisch anfasst?
var _balken: Control = null
var _wort: Label = null
var _kurbel: Button = null
var _dreh := -0.7             # Stellung der Kurbel

func _init() -> void:
	seitlich = true
	breit = 4
	tief = 3

func kopf() -> String:
	return "🐟 Richtig entschieden: %d von %d" % [gut, ZIEL]

func mitte() -> Vector2:   # kachel ist das Feld, auf dem der Angler steht; der Fluss liegt rechts davon
	return Vector2(kachel) + (Vector2(1.7, 0.5) if spiel else Vector2(0.5, 0.5))

func kacheln() -> Array:
	return [kachel]

func felder() -> Dictionary:
	var f := {}
	for x in 4:
		for y in [-1, 0, 1]:
			f[Vector2i(x, y)] = kachel + Vector2i(x, y)
	return f

func klein() -> bool:
	return false

func _suche(zu: Dictionary, draussen: bool) -> bool:
	var weit := 1e9
	for y in range(-welt.RAND + 4, welt.N + welt.RAND - 4):
		for x in range(4, 20):
			var k := Vector2i(x, y)
			var d: float = absf(y - welt.N * 0.6)
			if d < weit and not zu.has(k) and _ufer(k, zu) and (not draussen or aussen(welt, k, 1, 1)):
				kachel = k
				weit = d
	return weit < 1e9

func umziehen(k: Vector2i, zu: Dictionary) -> bool:
	if zu.has(k) or not _ufer(k, zu):
		return false
	kachel = k
	return true

func _ufer(k: Vector2i, zu: Dictionary) -> bool:
	if welt.boden.get(k, "gras") == "wasser" or welt.strassen.has(k) or welt.wege.has(k) or welt.schienen.has(k):
		return false
	for x in [1, 2, 3]:
		for y in [-1, 0, 1]:
			var t := k + Vector2i(x, y)
			if welt.boden.get(t, "gras") != "wasser" or welt.strassen.has(t) or welt.schienen.has(t) or zu.has(t):
				return false
	return true

func laden(d: Dictionary) -> void:
	super(d)
	arten = d.get("arten", [])

func speichern() -> Dictionary:
	return {"k": [kachel.x, kachel.y], "arten": arten}

# --- Ablauf ---
static func moegliche(wasser: float, schritte: int) -> Array:
	var l: Array = ["rotauge", "barsch", "hecht", "aal"]
	if wasser >= 55.0 or schritte >= 2:
		l.append("barbe")
	if wasser >= 65.0 or schritte >= 3:
		l.append_array(["forelle", "aesche"])
	if schritte >= 4:   # der Lachs kommt erst, wenn der Fluss wieder lebt
		l.append("lachs")
	return l

func start() -> void:
	phase = "bereit"
	gut = 0
	frei_gelassen = 0
	arten = []
	_nass = false
	sag("Wirf die Angel aus. Taucht der rote Schwimmer unter, zieh schnell an!")

func _neuer_fisch() -> void:
	var l: Array = moegliche(klar, projekt)
	var neu: Array = l.filter(func(a): return not a in arten)
	fisch = (neu if not neu.is_empty() else l).pick_random()
	# Von fuenf Fischen muessen zwei zurueck, damit das Messen zaehlt
	if gut - frei_gelassen >= ZIEL - 2:
		var mass: Array = (neu if neu.any(func(a): return FischBild.ARTEN[a][2] != 0) else l).filter(func(a): return FischBild.ARTEN[a][2] != 0)
		fisch = mass.pick_random()
	var d: Array = FischBild.ARTEN[fisch]
	var klein_genug: bool = d[2] > 0 and (gut - frei_gelassen >= ZIEL - 2 or randf() < 0.5)
	if d[2] <= 0:
		laenge = randi_range(d[3], d[4])
	else:   # immer mindestens 3 cm vom Mass entfernt, das laesst sich ablesen
		laenge = randi_range(d[3], d[2] - 3) if klein_genug else randi_range(d[2] + 3, d[4])

func _auswerfen() -> void:
	_neuer_fisch()
	phase = "warten"
	_uhr = 0.0
	_beisst = randf_range(2.5, 6.0)
	_zupft = randf_range(0.8, _beisst - 0.9)
	sag("Warte … Wackelt der Schwimmer nur, ist es noch zu früh.")

func _anziehen() -> void:
	if phase != "warten":
		return
	if _uhr < _beisst:
		phase = "bereit"
		sag("Zu früh! Der Fisch hat sich erschreckt. Warte, bis der Schwimmer ganz unter Wasser ist.")
		return
	phase = "drill"
	_spannung = 0.45
	_nah = 0.0
	_locker = 0.0
	_flucht = 0.0
	_ruhe = 1.4
	_kurbelt = false
	sag("Er hängt! Halte den grünen Knopf, um zu kurbeln. Lass los, wenn die Schnur zu straff wird.")

func _verloren(t: String) -> void:
	phase = "bereit"
	_kurbelt = false
	sag(t + " Wirf noch einmal aus.")

func _process(d: float) -> void:
	if not spiel:
		return
	_uhr += d
	if phase == "warten" and _uhr > _beisst + BISS_ZEIT:
		_verloren("Zu spät, der Fisch ist weg.")
	elif phase == "drill":
		_drill(minf(d, 0.1))
	queue_redraw()

func _drill(d: float) -> void:
	if _flucht > 0.0:
		_flucht -= d
	else:
		_ruhe -= d
		if _ruhe <= 0.0:   # grosse Fische ziehen laenger
			_flucht = randf_range(0.7, 1.1) + laenge / 130.0
			_ruhe = randf_range(1.3, 2.4)
	var zug: float = (0.38 if _kurbelt else -0.46) + (0.24 if _flucht > 0.0 else 0.0)
	_spannung += zug * d * (0.6 if zug > 0.0 and _spannung > GRUEN[1] else 1.0)   # im roten Bereich bleibt noch Zeit zum Loslassen
	_spannung = maxf(_spannung, 0.0)
	var gruen: bool = _spannung >= GRUEN[0] and _spannung <= GRUEN[1]
	_nah = maxf(0.0, _nah + (d / (5.0 + laenge / 25.0) if gruen else -d / 25.0))
	_locker = _locker + d if _spannung < 0.08 else 0.0
	if _spannung >= 1.0:
		_verloren("Zack, die Schnur ist gerissen! Lass früher los.")
		return
	if _locker > 1.5:
		_verloren("Die Schnur war zu locker, der Fisch hat sich befreit.")
		return
	if _nah >= 1.0:
		_kurbelt = false
		phase = "art"
		_antworten = [fisch]
		var andere: Array = FischBild.ARTEN.keys().filter(func(a): return a != fisch)
		andere.shuffle()
		_antworten.append_array(andere.slice(0, 2))
		_antworten.shuffle()
		sag("Geschafft! Schau genau hin: Was ist das für ein Fisch?")
		return
	if is_instance_valid(_balken):
		_balken.queue_redraw()
	if _kurbelt and is_instance_valid(_kurbel):
		_dreh += d * 9.0
		_kurbel.queue_redraw()
	if is_instance_valid(_wort):
		_wort.text = "Zu straff, loslassen!" if _spannung > GRUEN[1] else ("Zu locker, kurbeln!" if _spannung < GRUEN[0] else ("Er zieht! Vorsichtig." if _flucht > 0.0 else "Gut so!"))

func _art(a: String) -> void:
	if a != fisch:
		falsch("Nicht ganz: %s, %s. Schau noch einmal hin." % [FischBild.ARTEN[a][0], FischBild.ARTEN[a][1]])
		return
	phase = "messen"
	if not fisch in arten:
		arten.append(fisch)
	sag("Richtig, %s! %s" % [FischBild.ARTEN[fisch][0], _regel()])

func _regel() -> String:
	var m: int = FischBild.ARTEN[fisch][2]
	if m < 0:
		return "Er ist das ganze Jahr geschützt. Was machst du?"
	return "Für ihn gilt kein Mindestmaß. Was machst du?" if m == 0 else "Erst ab %d cm darf er mit. Lies das Maßband ab!" % m

func _entscheide(mit: bool) -> void:
	var m: int = FischBild.ARTEN[fisch][2]
	var darf: bool = m == 0 or (m > 0 and laenge >= m)
	if mit != darf:
		if m < 0:
			falsch("Halt! Der Lachs war in vielen Flüssen ausgestorben. Er muss zurück ins Wasser.")
		elif mit:
			falsch("Halt! %d cm sind weniger als %d cm. So junge Fische hatten noch keinen Nachwuchs." % [laenge, m])
		else:
			falsch("Lies noch einmal ab: %s" % ("%d cm sind genug, er darf mit." % laenge if m > 0 else "Für ihn gilt kein Mindestmaß, er darf mit."))
		return
	if mit:
		_gezaehlt("%d cm, der Angler nimmt ihn mit." % laenge)
	elif _nass:
		_losgelassen("Mit nassen Händen ins Wasser gleiten lassen. Und weg ist er!")
	else:
		phase = "frei"
		sag("Richtig, er muss zurück. Womit fasst du ihn an?")

func _anfassen(nass: bool) -> void:
	if not nass:
		falsch("Das Tuch reibt den Schleim ab, der seine Haut vor Krankheiten schützt.")
		return
	_nass = true
	_losgelassen("Nasse Hände schonen seine Schleimhaut. Und weg ist er!")

func _losgelassen(t: String) -> void:
	frei_gelassen += 1
	_gezaehlt(t)

func _gezaehlt(t: String) -> void:
	gut += 1
	if gut >= ZIEL:
		phase = "ende"
		sag("%s Petri Heil, das waren %d!" % [t, ZIEL])
		geschafft()
		return
	phase = "bereit"
	sag(t)

func tippe(_k: Vector2i) -> void:   # antippen geht auch direkt am Wasser
	if phase == "bereit":
		_auswerfen()
	else:
		_anziehen()

func farben() -> Array:
	if phase in ["bereit", "warten", "drill"]:   # schon vor dem Biss, damit man den Balken kennt
		return [[Color(0.35, 0.55, 0.75), "Blau: zu locker, halten"], [Color(0.30, 0.68, 0.32), "Grün: gut so"], [Color(0.85, 0.25, 0.18), "Rot: zu straff, loslassen"]]
	if phase == "messen" and int(FischBild.ARTEN[fisch][2]) > 0:
		return [[Color(0.85, 0.1, 0.1), "Roter Strich: Mindestmaß"]]
	return []

func aktionen() -> Array:
	match phase:
		"bereit":
			return [["🐟 Auswerfen", _auswerfen, true]]
		"warten":
			return [["❗ Anziehen", _anziehen, true]]
		"messen":
			return [["✔ Darf mit", func(): _entscheide(true), false], ["💧 Zurück ins Wasser", func(): _entscheide(false), false]]
		"frei":
			return [["💧 Nasse Hände", func(): _anfassen(true), false], ["Trockenes Tuch", func(): _anfassen(false), false]]
	return []

# --- eigene Teile im Fenster (Auftraege._spiel_zeigen) ---
func bau_leiste(v: VBoxContainer, knopf: Callable) -> void:
	_balken = null
	_wort = null
	if phase == "drill":
		_wort = Label.new()
		_wort.add_theme_font_size_override("font_size", 16)
		v.add_child(_wort)
		_balken = _feld(v, 62.0, _male_spannung)
		var b: Button = knopf.call(v, "      Gedrückt halten = kurbeln", func(): pass)
		b.custom_minimum_size = Vector2(BREITE, 66)
		for st in [["normal", Color(0.22, 0.52, 0.28)], ["hover", Color(0.27, 0.6, 0.33)], ["pressed", Color(0.15, 0.38, 0.2)]]:
			var kasten := StyleBoxFlat.new()
			kasten.bg_color = st[1]
			kasten.border_color = Color(1.0, 0.86, 0.45)
			kasten.set_border_width_all(3)
			kasten.set_corner_radius_all(10)
			b.add_theme_stylebox_override(st[0], kasten)
		b.draw.connect(_male_kurbel.bind(b))
		_kurbel = b
		b.button_down.connect(func(): _kurbelt = true)
		b.button_up.connect(func(): _kurbelt = false)
	elif phase in ["art", "messen", "frei"]:
		_feld(v, 150.0 if phase != "messen" else 176.0, _male_fisch)
		if phase == "art":
			for a in _antworten:
				var wahl_art: String = a
				var b: Button = knopf.call(v, "%s: %s" % [FischBild.ARTEN[a][0], FischBild.ARTEN[a][1]], func(): _art(wahl_art))
				b.custom_minimum_size = Vector2(BREITE, 40)
				b.add_theme_font_size_override("font_size", 14)

func _feld(v: VBoxContainer, hoch: float, male: Callable) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(BREITE, hoch)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func(): male.call(c))
	v.add_child(c)
	return c

func _male_spannung(c: Control) -> void:
	var w := BREITE
	for t in [[0.0, GRUEN[0], Color(0.35, 0.55, 0.75)], [GRUEN[0], GRUEN[1], Color(0.30, 0.68, 0.32)], [GRUEN[1], 1.0, Color(0.85, 0.25, 0.18)]]:
		c.draw_rect(Rect2(w * t[0], 6, w * (t[1] - t[0]), 24), t[2])
	c.draw_rect(Rect2(0, 6, w, 24), Color(0.95, 0.9, 0.75), false, 2.0)
	var x: float = w * clampf(_spannung, 0.0, 1.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(x - 9, 0), Vector2(x + 9, 0), Vector2(x, 13)]), Color.WHITE)
	c.draw_line(Vector2(x, 6), Vector2(x, 32), Color.WHITE, 3.0)
	# wie nah der Fisch schon am Ufer ist
	c.draw_line(Vector2(0, 50), Vector2(w, 50), Color(0.3, 0.42, 0.5), 8.0)
	c.draw_line(Vector2(0, 50), Vector2(w * _nah, 50), Color(0.45, 0.8, 0.95), 8.0)
	FischBild.male(c, fisch, Vector2(clampf(w * _nah, 22.0, w - 22.0), 50), 40.0, true)

# Rolle mit Kurbel auf dem Knopf, dreht sich beim Halten
func _male_kurbel(b: Button) -> void:
	var m := Vector2(42.0, b.size.y / 2.0)
	var griff: Vector2 = m + Vector2.from_angle(_dreh) * 23.0
	b.draw_circle(m, 13.0, Color(0.78, 0.8, 0.84))
	b.draw_arc(m, 13.0, 0.0, TAU, 32, Color(0.2, 0.22, 0.26), 2.5, true)
	b.draw_line(m, griff, Color(0.2, 0.22, 0.26), 5.0, true)
	b.draw_circle(m, 4.0, Color(0.2, 0.22, 0.26))
	b.draw_circle(griff, 7.0, Color(1.0, 0.86, 0.45))

func _male_fisch(c: Control) -> void:
	var h: float = c.size.y
	c.draw_rect(Rect2(0, 0, BREITE, h), Color(0.80, 0.90, 0.93))
	if phase != "messen":
		FischBild.male(c, fisch, Vector2(BREITE / 2.0, h / 2.0), minf(340.0, (h - 10.0) / FischBild.hoehe(fisch)), true)
		return
	# Massband: der Fisch liegt mit dem Schwanz an der Null
	var ganz := 100
	for g in [60, 40]:   # so gross wie moeglich, aber der Fisch muss ins Feld passen
		if laenge <= g - 4 and laenge * (BREITE - 24.0) / g * FischBild.hoehe(fisch) <= h - 40.0:
			ganz = g
	var je: float = (BREITE - 24.0) / ganz
	FischBild.male(c, fisch, Vector2(12.0 + laenge * je / 2.0, (h - 34.0) / 2.0), laenge * je, true)
	c.draw_rect(Rect2(4, h - 34, BREITE - 8, 32), Color(0.98, 0.86, 0.35))
	c.draw_rect(Rect2(4, h - 34, BREITE - 8, 32), Color(0.3, 0.2, 0.05), false, 1.5)
	var schrift: Font = c.get_theme_default_font()
	for cm in ganz + 1:
		if cm % 5 != 0 and ganz == 100:
			continue
		var x: float = 12.0 + cm * je
		var tief_strich: float = 14.0 if cm % 10 == 0 else (10.0 if cm % 5 == 0 else 5.0)
		c.draw_line(Vector2(x, h - 34), Vector2(x, h - 34 + tief_strich), Color(0.15, 0.1, 0.05), 1.6 if cm % 5 == 0 else 1.0)
		if cm % 10 == 0:
			c.draw_string(schrift, Vector2(x - 12, h - 6), str(cm), HORIZONTAL_ALIGNMENT_CENTER, 24, 12, Color(0.15, 0.1, 0.05))
	var m: int = FischBild.ARTEN[fisch][2]
	if m > 0:   # rote Marke beim Mindestmass
		c.draw_line(Vector2(12.0 + m * je, 4), Vector2(12.0 + m * je, h - 20), Color(0.85, 0.1, 0.1), 2.5)
	c.draw_dashed_line(Vector2(12.0 + laenge * je, 10), Vector2(12.0 + laenge * je, h - 34), Color(0.15, 0.1, 0.05), 1.6, 5.0)

# --- auf der Karte ---
func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var fuss: Vector2 = punkt(Vector2(0.62, 0.5))
	var s: float = 1.45 if spiel else 0.8     # beim Spielen groesser, danach so gross wie die Menschen der Stadt
	var pose := "steht"
	if spiel:
		pose = {"drill": "drill", "art": "freut", "messen": "freut", "frei": "freut", "ende": "freut"}.get(phase, "steht")
		if phase == "warten" and _uhr < 0.45 and textur("angler_wurf") != null:
			pose = "wurf"
		var sie: String = {"drill": "kescher" if _nah > 0.6 else "", "messen": "misst", "frei": "frei"}.get(phase, "")
		if sie != "":   # die Anglerin hilft mit Kescher und Massband
			_figur("anglerin_" + sie, punkt(Vector2(0.75, 1.35)), s)
	var spitze: Vector2 = _angler(fuss, s, pose)
	if pose in ["freut", "wurf"]:
		return
	var t: float = Time.get_ticks_msec() / 1000.0
	var wo: Vector2 = punkt(Vector2(1.9 if spiel else 1.35, 0.55))
	if spiel and phase == "bereit":   # Schnur haengt noch an der Rute
		draw_line(spitze, spitze + Vector2(0, 26), Color(1, 1, 1, 0.8), 1.2, true)
		_schwimmer(spitze + Vector2(0, 30), 1.0)
		return
	if phase == "drill" and spiel:
		wo = punkt(Vector2(lerpf(2.6, 1.15, _nah) + sin(t * 2.1) * 0.12, 0.55 + sin(t * 1.3) * 0.35))
		for i in 3:   # es spritzt
			var a: float = fmod(t * 1.6 + i / 3.0, 1.0)
			_ring(wo, 6.0 + a * 24.0, 0.8 * (1.0 - a))
			draw_circle(wo + Vector2(cos(i * 2.4 + t * 3.0) * 16.0, -a * 20.0 + a * a * 18.0), 2.4, Color(0.9, 0.97, 1.0, 1.0 - a))
		if _flucht > 0.0:
			FischBild.male(self, fisch, wo + Vector2(0, -8), 52.0)
		draw_line(spitze, wo, Color(1, 0.55, 0.5) if _spannung > GRUEN[1] else Color(1, 1, 1, 0.9), 1.5, true)
		return
	var tiefe := 0.0
	if spiel and phase == "warten":
		if _uhr >= _beisst:
			tiefe = 1.0
		elif absf(_uhr - _zupft) < 0.35:
			tiefe = absf(sin(_uhr * 22.0)) * 0.35
	var bogen := PackedVector2Array()   # die Schnur haengt durch
	for i in 13:
		var a: float = i / 12.0
		bogen.append(spitze.lerp(wo, a) + Vector2(0, sin(a * PI) * 12.0 * s))
	draw_polyline(bogen, Color(1, 1, 1, 0.8), 1.2, true)
	for i in 2:
		var a: float = fmod(t * (1.8 if tiefe == 1.0 else 0.45) + i / 2.0, 1.0)
		_ring(wo, 4.0 + a * (26.0 if tiefe == 1.0 else 11.0), (0.95 if tiefe == 1.0 else 0.5) * (1.0 - a))
	if tiefe < 1.0:
		_schwimmer(wo + Vector2(0, sin(t * 2.0) * 1.2 + tiefe * 9.0), s / 1.2)
	elif spiel:   # ganz unter Wasser: jetzt!
		draw_circle(wo + Vector2(0, -34), 15.0, Color(0.85, 0.16, 0.12))
		draw_line(wo + Vector2(0, -42), wo + Vector2(0, -32), Color.WHITE, 4.0)
		draw_circle(wo + Vector2(0, -26), 2.4, Color.WHITE)

func _ring(p: Vector2, r: float, a: float) -> void:
	draw_set_transform(p, 0.0, Vector2(1.0, 0.5))
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 24, Color(1, 1, 1, a), 2.4, true)
	draw_set_transform(Vector2.ZERO)

func _schwimmer(p: Vector2, s: float) -> void:
	draw_line(p + Vector2(0, -13) * s, p, Color(0.2, 0.2, 0.2), 1.6 * s)
	draw_circle(p, 5.5 * s, Color(0.98, 0.98, 0.95))
	draw_circle(p + Vector2(0, -3) * s, 4.8 * s, Color(0.90, 0.14, 0.10))

# Der Angler schaut nach rechts unten zum Wasser; gibt die Spitze der Rute zurueck. Bilder: Bogen F2 (angler_<pose>)
# Verlauf der Rute im Bild (Anteile): so klein verschwindet die gemalte, deshalb wird sie nachgezogen
const RUTE := {
	"angler_steht": [Vector2(0.43, 0.47), Vector2(0.72, 0.325), Vector2(0.98, 0.20)],
	"angler_wurf": [Vector2(0.40, 0.28), Vector2(0.245, 0.14), Vector2(0.01, 0.01)],
	"angler_drill": [Vector2(0.52, 0.295), Vector2(0.63, 0.14), Vector2(0.76, 0.03), Vector2(0.875, 0.01), Vector2(0.99, 0.06)],
}

# Gemalte Figur, Fuesse auf p; gibt die Spitze der Rute zurueck
func _figur(name_: String, p: Vector2, s: float) -> Vector2:
	var tex: Texture2D = textur(name_)
	if tex == null:
		return p
	var f: Array = FIGUR[name_]
	var hoch: float = 70.0 * s * float(f[2])
	var g := Vector2(hoch * tex.get_width() / tex.get_height(), hoch)
	oval(p, Vector2(15, 5) * s, Color(0, 0, 0, 0.22))
	draw_texture_rect(tex, Rect2(p - Vector2(g.x * float(f[0]), g.y - 2.0 * s), g), false)
	if RUTE.has(name_):
		var l := PackedVector2Array()
		for q in RUTE[name_]:
			l.append(p + Vector2((q.x - float(f[0])) * g.x, (q.y - 1.0) * g.y + 2.0 * s))
		draw_polyline(l, Color(0.33, 0.19, 0.09), 1.5 * s, true)
	return p + Vector2((f[1].x - float(f[0])) * g.x, (f[1].y - 1.0) * g.y + 2.0 * s)

func _angler(p: Vector2, s: float, pose: String) -> Vector2:
	var tex: Texture2D = textur("angler_" + pose)
	if tex != null:
		return _figur("angler_" + pose, p, s)
	var o := func(x: float, y: float) -> Vector2: return p + Vector2(x, y) * s
	var weste := Color(0.42, 0.47, 0.25)
	var hemd := Color(0.27, 0.45, 0.70)
	var haut := Color(0.95, 0.78, 0.62)
	oval(o.call(0, 0), Vector2(13, 5) * s, Color(0, 0, 0, 0.22))
	for x in [-4.5, 4.5]:   # Stiefel und Hose
		draw_line(o.call(x, -20), o.call(x, -8), Color(0.33, 0.30, 0.26), 7.0 * s)
		draw_line(o.call(x, -9), o.call(x, -2), Color(0.42, 0.25, 0.13), 7.5 * s)
		oval(o.call(x + 2, -1.5), Vector2(5.5, 2.8) * s, Color(0.36, 0.21, 0.11))
	var neige: float = -4.0 if pose == "drill" else 0.0   # lehnt sich zurueck
	draw_colored_polygon(PackedVector2Array([o.call(-9, -18), o.call(9, -18), o.call(9 + neige, -40), o.call(-9 + neige, -40)]), weste)
	draw_line(o.call(1, -19), o.call(1 + neige, -39), Color(0.25, 0.28, 0.14), 1.4 * s)
	for x in [-5.0, 5.0]:
		draw_rect(Rect2(o.call(x - 2.5, -28), Vector2(5, 5) * s), Color(0.33, 0.37, 0.19))
	var k: Vector2 = o.call(neige * 1.2, -49)   # Kopf
	draw_circle(k, 9.0 * s, haut)
	oval(k + Vector2(3, 3.4) * s, Vector2(5.0, 2.1) * s, Color(0.72, 0.72, 0.72))
	for x in [0.5, 6.0]:
		draw_circle(k + Vector2(x, -1.2) * s, 1.1 * s, Color(0.1, 0.1, 0.1))
	oval(k + Vector2(0, -5) * s, Vector2(13, 4) * s, Color(0.20, 0.36, 0.18))
	draw_colored_polygon(PackedVector2Array([k + Vector2(-8, -5) * s, k + Vector2(8, -5) * s, k + Vector2(5.5, -14) * s, k + Vector2(-5.5, -14) * s]), Color(0.25, 0.43, 0.22))
	if pose == "freut":   # haelt den Fisch hoch
		for x in [-1.0, 1.0]:
			draw_line(o.call(8 * x, -37), o.call(15 * x, -52), hemd, 5.5 * s)
			draw_circle(o.call(15 * x, -54), 3.2 * s, haut)
		FischBild.male(self, fisch if fisch != "" else "rotauge", o.call(0, -70), (30.0 + laenge * 0.32) * s)
		return p
	var hand_ort: Vector2 = o.call(15, -31)
	var spitze: Vector2 = o.call(46, -66) if pose == "steht" else o.call(48, -44)
	draw_line(o.call(-6 + neige, -36), o.call(10, -27), hemd.darkened(0.15), 5.0 * s)
	var rute := PackedVector2Array()
	for i in 11:   # beim Drill biegt sie sich
		var a: float = i / 10.0
		var q: Vector2 = (o.call(6, -24) as Vector2).lerp(spitze, a)
		rute.append(q + (Vector2(0, -20.0 * sin(a * PI)) * s if pose == "drill" else Vector2.ZERO))
	draw_polyline(rute, Color(0.35, 0.20, 0.08), 2.4 * s, true)
	draw_line(o.call(8 + neige, -37), hand_ort, hemd, 5.5 * s)
	draw_circle(hand_ort, 3.2 * s, haut)
	return spitze
