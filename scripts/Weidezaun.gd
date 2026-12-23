extends Control
# Auftrag "Weidezaun bauen" (Wunsch des Nutzers 23.12.2026): Max setzt Pfosten auf einer Wiese, dazwischen waechst der Zaun.
# Ist er zu und gross genug, laufen 20 Kuehe hinein. Traenke hinein, Bach draussen, und das Holz ist knapp:
# Wer moeglichst quadratisch baut, bekommt mit gleich viel Zaun die groesste Weide.

const KUEHE := 20
const SPALTEN := 14
const REIHEN := 7
const STEINE := 8

var fertig: Callable         # wenn alle Kuehe drin sind
var fehler: Callable         # Zaun zu, aber er passt nicht (kostet Zeit)
var melde: Callable          # Satz unter der Wiese
var feld := 44.0
var bach: Dictionary = {}
var steine: Dictionary = {}
var traenke := Vector2i.ZERO
var holz := 0
var punkte: Array = []       # alle Ecken entlang des Zauns, eine je Feldkante
var stuecke: Array = []      # Laenge jedes gebauten Stuecks (fuer "Zurueck")
var zu := false
var _kuehe: Array = []       # [Ziel, Verspaetung, Zufall]
var _uhr := 0.0
var _gemeldet := false

# knapp: genau so viel Holz wie noetig, sonst zwei Stueck mehr
func neu(knapp: bool) -> void:
	var noetig := 999
	while noetig > 26:
		bach = {}
		steine = {}
		var x: int = [3, 10].pick_random()
		for y in REIHEN:
			bach[Vector2i(x, y)] = true
			var x2: int = clampi(x + randi_range(-1, 1), 2, SPALTEN - 3)
			bach[Vector2i(x2, y)] = true
			x = x2
		while steine.size() < STEINE:
			var k := Vector2i(randi() % SPALTEN, randi() % REIHEN)
			if not bach.has(k):
				steine[k] = true
		traenke = Vector2i(randi() % SPALTEN, randi() % REIHEN)
		if not bach.has(traenke) and not steine.has(traenke):
			noetig = _kuerzester()
	holz = noetig + (0 if knapp else 2)
	von_vorn()

# Kuerzester rechteckiger Zaun, der alles erfuellt
func _kuerzester() -> int:
	var best := 999
	for x0 in SPALTEN:
		for x1 in range(x0 + 1, SPALTEN + 1):
			for y0 in REIHEN:
				for y1 in range(y0 + 1, REIHEN + 1):
					var r := Rect2i(x0, y0, x1 - x0, y1 - y0)
					var lang: int = 2 * (r.size.x + r.size.y)
					if lang < best and r.get_area() >= KUEHE and r.has_point(traenke) and not bach.keys().any(r.has_point):
						if r.get_area() - 1 - steine.keys().filter(r.has_point).size() >= KUEHE:
							best = lang
	return best

func von_vorn() -> void:
	punkte = []
	stuecke = []
	zu = false
	queue_redraw()
	_sag("")

func zurueck() -> void:
	if zu:
		return
	if stuecke.is_empty():
		punkte = []
	else:
		punkte = punkte.slice(0, punkte.size() - int(stuecke.pop_back()))
	queue_redraw()
	_sag("")

func holz_rest() -> int:
	return holz - maxi(0, punkte.size() - 1)

func _sag(t: String) -> void:
	if melde.is_valid():
		melde.call(t)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		tippe(Vector2i((e.position / feld).round()).clamp(Vector2i.ZERO, Vector2i(SPALTEN, REIHEN)))

func tippe(ecke: Vector2i) -> void:
	if zu:
		return
	if punkte.is_empty():
		punkte = [ecke]
		queue_redraw()
		_sag("")
		return
	if ecke == punkte.back():
		return
	var weg: Array = _weg(punkte.back(), ecke, true)
	if weg.is_empty():
		weg = _weg(punkte.back(), ecke, false)
	if weg.is_empty():
		_sag("Da steht schon ein Zaun.")
		return
	if weg.size() > holz_rest():
		_sag("Dafür reicht das Holz nicht, %d Stück fehlen." % (weg.size() - holz_rest()))
		return
	punkte.append_array(weg)
	stuecke.append(weg.size())
	queue_redraw()
	if ecke == punkte[0]:
		_pruefe()
	else:
		_sag("")

# Weg entlang der Felder, erst waagerecht oder erst senkrecht; leer, wenn schon Zaun im Weg steht
func _weg(a: Vector2i, b: Vector2i, waagerecht: bool) -> Array:
	var weg: Array = []
	var p := a
	for achse in ([0, 1] if waagerecht else [1, 0]):
		while p[achse] != b[achse]:
			p[achse] += signi(b[achse] - p[achse])
			if punkte.has(p) and not (p == punkte[0] and p == b and punkte.size() + weg.size() > 3):
				return []
			weg.append(p)
	return weg

func innen() -> Array:
	var rand := PackedVector2Array(punkte.slice(0, punkte.size() - 1).map(func(p): return Vector2(p)))
	var l: Array = []
	for x in SPALTEN:
		for y in REIHEN:
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), rand):
				l.append(Vector2i(x, y))
	return l

func _pruefe() -> void:
	var drin: Array = innen()
	var gras: Array = drin.filter(func(k): return not bach.has(k) and not steine.has(k) and k != traenke)
	var satz := ""
	if drin.any(func(k): return bach.has(k)):
		satz = "Der Bach muss draußen bleiben. Kühe zertreten das Ufer, und Mist macht das Wasser schmutzig."
	elif not traenke in drin:
		satz = "Die Tränke fehlt! Kühe brauchen Wasser."
	elif gras.size() < KUEHE:
		satz = "Zu klein, nur Platz für %d Kühe. Bau größer!" % gras.size()
	if satz != "":
		zurueck()
		_sag(satz)
		if fehler.is_valid():
			fehler.call()
		return
	zu = true
	gras.sort_custom(func(a, b): return Vector2(a).distance_to(punkte[0]) > Vector2(b).distance_to(punkte[0]))
	_kuehe = []
	for i in KUEHE:
		_kuehe.append([Vector2(gras[i]) + Vector2(0.5, 0.55), i * 0.12, randi() % 1000])
	_uhr = 0.0
	_sag("🐄 Groß genug, die Kühe kommen!")

func _process(d: float) -> void:
	if not zu:
		return
	_uhr += d
	queue_redraw()
	if _uhr > KUEHE * 0.12 + 2.2 and not _gemeldet:
		_gemeldet = true
		if fertig.is_valid():
			fertig.call()

func _draw() -> void:
	var g := Vector2(SPALTEN, REIHEN) * feld
	draw_rect(Rect2(Vector2.ZERO, g), Color(0.45, 0.66, 0.32))
	for x in SPALTEN:
		for y in REIHEN:
			var k := Vector2i(x, y)
			var r := Rect2(Vector2(k) * feld, Vector2(feld, feld))
			if bach.has(k):
				draw_rect(r, Color(0.35, 0.62, 0.8))
				draw_line(r.position + Vector2(feld * 0.2, feld * 0.4), r.position + Vector2(feld * 0.7, feld * 0.4), Color(0.75, 0.9, 0.97), 2.0)
				continue
			if (x + y) % 2 == 0:
				draw_rect(r, Color(0.49, 0.7, 0.35))
			var m: Vector2 = r.get_center()
			if steine.has(k):
				draw_circle(m + Vector2(-5, 3), feld * 0.24, Color(0.55, 0.55, 0.53))
				draw_circle(m + Vector2(6, 5), feld * 0.17, Color(0.65, 0.65, 0.62))
			elif k == traenke:
				draw_rect(Rect2(m - Vector2(feld * 0.4, feld * 0.22), Vector2(feld * 0.8, feld * 0.44)), Color(0.42, 0.28, 0.15))
				draw_rect(Rect2(m - Vector2(feld * 0.32, feld * 0.14), Vector2(feld * 0.64, feld * 0.28)), Color(0.45, 0.75, 0.95))
			elif hash(k) % 3 == 0:
				draw_circle(m + Vector2(hash(k) % 9 - 4, 6), 2.5, [Color(1, 0.9, 0.3), Color(0.95, 0.95, 1), Color(0.85, 0.5, 0.8)][absi(hash(k)) / 7 % 3])
	for k in _kuehe:
		var t: float = clampf((_uhr - float(k[1])) / 1.6, 0.0, 1.0)
		if t > 0.0:
			var p: Vector2 = (Vector2(punkte[0]).lerp(k[0], t)) * feld
			if t < 1.0:
				p.y -= absf(sin(t * 25.0)) * 3.0
			kuh(self, p, feld / 44.0, int(k[2]))
	if not zu:
		for x in SPALTEN + 1:
			for y in REIHEN + 1:
				draw_circle(Vector2(x, y) * feld, 2.5, Color(1, 1, 1, 0.55))
	for i in punkte.size():
		var p: Vector2 = Vector2(punkte[i]) * feld
		if i > 0:
			var q: Vector2 = Vector2(punkte[i - 1]) * feld
			for h in [-9.0, -3.0]:
				draw_line(q + Vector2(0, h), p + Vector2(0, h), Color(0.62, 0.42, 0.22), 3.5)
	for i in punkte.size():
		var p: Vector2 = Vector2(punkte[i]) * feld
		draw_line(p + Vector2(0, 3), p + Vector2(0, -14), Color(0.4, 0.26, 0.13), 6.0)
	if not punkte.is_empty() and not zu:
		draw_arc(Vector2(punkte[0]) * feld, 15.0, 0.0, TAU, 24, Color(1, 0.86, 0.3), 3.0)
		draw_arc(Vector2(punkte.back()) * feld, 9.0, 0.0, TAU, 24, Color(1, 1, 1), 3.0)

# Eine kleine Kuh von der Seite, auch fuer die Weide auf der Karte
static func kuh(c: CanvasItem, p: Vector2, s: float, zufall: int) -> void:
	var rechts: float = 1.0 if zufall % 2 == 0 else -1.0
	var fell: Color = [Color(0.97, 0.96, 0.92), Color(0.62, 0.38, 0.2)][int(zufall % 5 == 1)]
	var fleck: Color = Color(0.2, 0.17, 0.15) if zufall % 5 != 1 else Color(0.93, 0.88, 0.8)
	c.draw_set_transform(p, 0.0, Vector2(rechts * s, s))
	for x in [-8.0, -4.0, 5.0, 9.0]:
		c.draw_line(Vector2(x, 3), Vector2(x, 12), fell.darkened(0.25), 2.6)
	c.draw_line(Vector2(-11, -5), Vector2(-14, 4), fell.darkened(0.3), 1.6)
	c.draw_rect(Rect2(-11, -7, 22, 12), fell)
	c.draw_circle(Vector2(-11, -1), 5.5, fell)
	c.draw_circle(Vector2(10, -1), 5.5, fell)
	c.draw_circle(Vector2(-5, -3), 4.0, fleck)
	c.draw_circle(Vector2(5, 0), 3.4, fleck)
	c.draw_circle(Vector2(15, -7), 5.0, fell)
	c.draw_circle(Vector2(18.5, -5), 3.0, Color(0.93, 0.7, 0.66))
	c.draw_line(Vector2(12, -11), Vector2(10, -13), fleck, 2.2)
	c.draw_circle(Vector2(15.5, -8.5), 1.1, Color(0.1, 0.1, 0.1))
	c.draw_set_transform(Vector2.ZERO)
