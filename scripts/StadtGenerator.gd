extends RefCounted
# Aufbau wie auf dem alten Foto (smogville_1980): Dom links oben und Rathaus am Platz, Fabrik und
# Kraftwerk jenseits des Flusses im Norden, Universitaet im Osten, dichte Altstadt im Sueden.
# Wuerfelt die Stadt zu Spielbeginn schoen zusammen: Strassen und Fluss bleiben,
# Gebaeude/Bauplaetze werden an die Strassen gesetzt, dazu Alleen, Parks und Teiche.
# Rueckgabe: {"pos": {id: Vector2i}, "land": [[id, Vector2i, groesse], ...]}

const N := 20

# Bereiche (Kachel-Rechtecke), in denen ein Objekt bevorzugt landen darf
const ZONEN := {
	"kraftwerk": Rect2i(15, 0, 5, 10), "uni": Rect2i(15, 0, 5, 13),
	"fabrik": Rect2i(7, 0, 5, 6), "gewerbe": Rect2i(15, 14, 5, 6),
	"altstadt_w": Rect2i(0, 12, 9, 5), "altstadt_r": Rect2i(0, 12, 9, 5),
	"werkzeugladen": Rect2i(0, 12, 9, 5), "altstadt_l": Rect2i(0, 12, 9, 5),
	"wohnblock_nord": Rect2i(0, 0, 12, 10), "wohnblock_sued": Rect2i(0, 12, 12, 8), "wohnblock_industrie": Rect2i(15, 0, 5, 20),
	"plot_old_quarry": Rect2i(0, 0, 7, 10), "bauplatz_nord": Rect2i(0, 0, 7, 10),
	"plot_coal_yard": Rect2i(15, 0, 5, 20), "plot_empty_field": Rect2i(15, 11, 5, 9), "bauplatz_ost": Rect2i(15, 11, 5, 9),
	"bauplatz_fluss": Rect2i(7, 10, 5, 10), "bauplatz_sued": Rect2i(0, 12, 12, 8),
}
# Eingangsseite im Bild: "y" = untere linke Kante, "x" = untere rechte Kante, "xy" = beide (Ecke/offen)
const EINGANG := {
	"dom": "y", "rathaus": "y", "fabrik": "y", "kraftwerk": "xy", "uni": "xy", "gewerbe": "alle",
	"altstadt_w": "xy", "altstadt_r": "xy", "wohnblock_nord": "xy", "wohnblock_sued": "xy", "wohnblock_industrie": "alle", "werkzeugladen": "xy", "altstadt_l": "xy",
	"plot_old_quarry": "alle", "plot_coal_yard": "alle", "plot_empty_field": "alle", "bauplatz_nord": "alle", "bauplatz_fluss": "alle", "bauplatz_ost": "alle", "bauplatz_sued": "alle",
}
const VORNE := ["altstadt_l", "werkzeugladen"]   # kleine Haeuser: immer vorne an der Strasse, nie verdeckt
const REIHENFOLGE := ["dom", "rathaus", "kraftwerk", "uni", "fabrik", "gewerbe", "altstadt_w", "altstadt_r", "wohnblock_nord", "wohnblock_sued", "wohnblock_industrie"]

static func wuerfeln(welt, objs: Array, land_standard: Array, rng: RandomNumberGenerator) -> Dictionary:
	var belegt: Dictionary = {}   # Kachel -> true
	var pos: Dictionary = {}
	var reihe: Array = []
	for id in REIHENFOLGE:
		for o in objs:
			if o["id"] == id:
				reihe.append(o)
	var rest: Array = []
	for o in objs:
		if not reihe.has(o):
			rest.append(o)
	rest.sort_custom(func(a, b): return int(a["groesse"]) > int(b["groesse"]))
	reihe.append_array(rest)
	# Kleine Haeuser zuletzt setzen, damit sie vorne an der Strasse stehen und nicht verdeckt werden
	for kid in ["werkzeugladen", "altstadt_l"]:
		for o in reihe.duplicate():
			if o["id"] == kid:
				reihe.erase(o)
				reihe.append(o)
	var geschuetzt: Array = []   # schon gesetzte kleine Haeuser, die nichts mehr verdecken darf
	for o in reihe:
		var g: int = int(o["groesse"])
		var id: String = o["id"]
		if id == "bauplatz_wehr":   # liegt fest im Fluss
			pos[id] = o["kachel"]
			for x in g:
				for y in g:
					belegt[(o["kachel"] as Vector2i) + Vector2i(x, y)] = true
			continue
		var k := _waehle(welt, belegt, id, g, rng, geschuetzt)
		if k == Vector2i(-99, -99):
			k = o["kachel"]   # notfalls bleibt es, wo es war
		pos[id] = k
		if id in VORNE:
			geschuetzt.append([k, g])
		for x in g:
			for y in g:
				belegt[k + Vector2i(x, y)] = true
	# Landschaft: Aussenbereich und Sonderobjekte behalten, Rest neu verteilen
	var land: Array = []
	for l in land_standard:
		var a: Vector2i = l[1]
		var innen: bool = a.x >= 0 and a.y >= 0 and a.x < N and a.y < N
		if not innen or (l[0] in ["berg", "felsen", "brunnen"] or str(l[0]).begins_with("dorf_haus")):
			land.append([l[0], a, l[2]])
			for x in int(l[2]):
				for y in int(l[2]):
					belegt[a + Vector2i(x, y)] = true
	_baeume(welt, belegt, land, rng)
	return {"pos": pos, "land": land}

static func _frei(welt, belegt: Dictionary, k: Vector2i, g: int) -> bool:
	if k.x < 0 or k.y < 0 or k.x + g > N or k.y + g > N:
		return false
	for x in g:
		for y in g:
			var t := k + Vector2i(x, y)
			if belegt.has(t) or welt.strassen.has(t) or welt.boden.get(t, "gras") in ["wasser", "platz", "sand"]:
				return false
	return true

static func _ist_weg(welt, t: Vector2i) -> bool:
	return welt.strassen.has(t) or welt.boden.get(t, "gras") == "platz"

# Liegt vor einer Eingangsseite eine Strasse oder der Platz? Rueckgabe: Anzahl Zufahrts-Kacheln
static func zufahrt(welt, k: Vector2i, g: int, seiten: String) -> int:
	var n := 0
	if seiten == "alle":
		seiten = "xy"
		for i in g:
			if _ist_weg(welt, k + Vector2i(-1, i)):
				n += 1
			if _ist_weg(welt, k + Vector2i(i, -1)):
				n += 1
	for i in g:
		if seiten.contains("y") and _ist_weg(welt, k + Vector2i(i, g)):
			n += 1
		if seiten.contains("x") and _ist_weg(welt, k + Vector2i(g, i)):
			n += 1
	return n

# Wie gut liegt eine Flaeche? Strasse nebenan und Nachbarn sind gut (dichte Stadt)
static func _wert(welt, belegt: Dictionary, k: Vector2i, g: int) -> float:
	var w := 0.0
	for i in g:
		for rand in [Vector2i(-1, i), Vector2i(g, i), Vector2i(i, -1), Vector2i(i, g)]:
			var t: Vector2i = k + rand
			if _ist_weg(welt, t):
				w += 1.5
			elif belegt.has(t):
				w += 0.6
	return w

static func _waehle(welt, belegt: Dictionary, id: String, g: int, rng: RandomNumberGenerator, geschuetzt: Array = []) -> Vector2i:
	var bester := Vector2i(-99, -99)
	var beste_note := -1.0
	var zone: Rect2i = ZONEN.get(id, Rect2i(0, 0, N, N))
	for durchgang in 3:
		for x in range(0, N - g + 1):
			for y in range(0, N - g + 1):
				var k := Vector2i(x, y)
				if durchgang == 0 and not _in_zone(k, g, zone, id):
					continue
				if durchgang == 1 and id in ["dom", "rathaus"]:
					pass
				if not _frei(welt, belegt, k, g):
					continue
				var w := _wert(welt, belegt, k, g)
				if w < 1.4:
					continue    # muss an einer Strasse oder am Platz liegen
				if durchgang < 2 and id in VORNE and _verdeckt(belegt, k, g):
					continue
				if durchgang < 2 and _verdeckt_schon(k, g, geschuetzt):
					continue
				var zu := zufahrt(welt, k, g, String(EINGANG.get(id, "xy")))
				if durchgang < 2 and zu == 0:
					continue    # Zufahrt muss dort sein, wo der Eingang im Bild zu sehen ist
				var note := w + zu * 2.0 + rng.randf() * 3.0
				# Wohnblocks und Laden dicht an Dom und Platz, Fabriken und Kraftwerk eher aussen
				var abstand: float = Vector2(k).distance_to(Vector2(3, 10))
				if id in ["altstadt_w", "altstadt_r", "wohnblock_nord", "wohnblock_sued", "werkzeugladen", "altstadt_l", "rathaus"]:
					note -= abstand * 0.6
				elif id in ["fabrik", "gewerbe", "kraftwerk"]:
					note += abstand * 0.4
				if note > beste_note:
					beste_note = note
					bester = k
		if bester != Vector2i(-99, -99):
			return bester
	return bester

# Steht etwas davor (Richtung Bildschirmunterkante), das das Haus verdecken wuerde?
static func _verdeckt(belegt: Dictionary, k: Vector2i, g: int) -> bool:
	for a in range(0, g + 2):
		for b in range(0, g + 2):
			if a < g and b < g:
				continue
			if belegt.has(k + Vector2i(a, b)):
				return true
	return false

# Wuerde dieses neue Haus (k, g) ein schon gesetztes kleines Haus verdecken?
static func _verdeckt_schon(k: Vector2i, g: int, geschuetzt: Array) -> bool:
	var neu: Dictionary = {}
	for x in g:
		for y in g:
			neu[k + Vector2i(x, y)] = true
	for e in geschuetzt:
		if _verdeckt(neu, e[0], int(e[1])):
			return true
	return false

static func _in_zone(k: Vector2i, g: int, zone: Rect2i, id: String) -> bool:
	if id == "dom" or id == "rathaus":
		# an der Nordseite des Platzes (Platz liegt bei y 10..11, x 0..6)
		return k.y + g == 10 and k.x <= 6 and k.x + g - 1 >= 0
	return k.x >= zone.position.x and k.y >= zone.position.y and k.x + g <= zone.end.x and k.y + g <= zone.end.y

static func _baeume(welt, belegt: Dictionary, land: Array, rng: RandomNumberGenerator) -> void:
	var arten := ["baum_laub", "baum_laub", "baum_nadel"]
	# 1) Parks: ein paar freie 2x2-Flaechen mit Teich oder Baumgruppe
	var parks := 0
	var versuche := 0
	while parks < 4 and versuche < 200:
		versuche += 1
		var k := Vector2i(rng.randi_range(0, N - 2), rng.randi_range(0, N - 2))
		if not _frei(welt, belegt, k, 2) or _wert(welt, belegt, k, 2) < 1.0:
			continue
		parks += 1
		for x in 2:
			for y in 2:
				belegt[k + Vector2i(x, y)] = true
		if parks == 1 and rng.randf() < 0.8:
			land.append(["teich", k, 2])
			continue
		for x in 2:
			for y in 2:
				if rng.randf() < 0.8:
					land.append([arten[rng.randi() % 3], k + Vector2i(x, y), 1])
	# 2) Allee: Baeume neben Strassen, mit Luecken
	for t in welt.strassen.keys():
		if t.x < 0 or t.y < 0 or t.x >= N or t.y >= N:
			continue
		for n in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
			var b: Vector2i = t + n
			if rng.randf() < 0.22 and _frei(welt, belegt, b, 1):
				belegt[b] = true
				land.append(["baum_laub" if rng.randf() < 0.75 else "baum_nadel", b, 1])
	# 3) ein paar Einzelbaeume auf freien Flaechen
	for i in 24:
		var b := Vector2i(rng.randi_range(0, N - 1), rng.randi_range(0, N - 1))
		if _frei(welt, belegt, b, 1):
			belegt[b] = true
			land.append([arten[rng.randi() % 3], b, 1])
