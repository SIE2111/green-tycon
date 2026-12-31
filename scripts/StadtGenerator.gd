extends RefCounted
# Innenstadt fest um den Dom (FEST), Fabrik und Kraftwerk jenseits
# des Flusses, Universitaet im Westen. Der Dom braucht 6x6, die Fabrik (zwei Hallen) 6x3, das Rathaus 4x4 Kacheln.
# Wuerfelt die Stadt zu Spielbeginn schoen zusammen: Strassen und Fluss bleiben,
# Gebaeude/Bauplaetze werden an die Strassen gesetzt, dazu Alleen, Parks und Teiche.
# Rueckgabe: {"pos": {id: Vector2i}, "land": [[id, Vector2i, groesse], ...]}

const N := 20
const FELD := Rect2i(-7, 0, 32, 20)   # hier duerfen Gebaeude stehen: auch westlich der alten Stadt

# Bereiche (Kachel-Rechtecke), in denen ein Objekt bevorzugt landen darf
const ZONEN := {
	"dom": Rect2i(0, 0, 7, 6), "rathaus": Rect2i(0, 12, 4, 4), "fabrik": Rect2i(19, 7, 6, 6),
	"kraftwerk": Rect2i(19, 0, 5, 6), "uni": Rect2i(-7, 7, 7, 4), "gewerbe": Rect2i(8, 17, 3, 3),
	"altstadt_w": Rect2i(0, 7, 7, 3), "altstadt_r": Rect2i(0, 7, 7, 3), "wohnblock_nord": Rect2i(7, 0, 5, 6),
	"werkzeugladen": Rect2i(4, 12, 3, 4), "altstadt_l": Rect2i(4, 12, 3, 4),
	"wohnblock_sued": Rect2i(0, 17, 12, 3), "wohnblock_industrie": Rect2i(19, 14, 5, 6),
	"plot_old_quarry": Rect2i(-7, 0, 7, 6), "bauplatz_nord": Rect2i(-7, 0, 7, 6),
	"plot_coal_yard": Rect2i(19, 0, 6, 6), "plot_empty_field": Rect2i(19, 14, 5, 6), "bauplatz_ost": Rect2i(19, 14, 5, 6),
	"bauplatz_fluss": Rect2i(7, 10, 5, 10), "bauplatz_sued": Rect2i(0, 17, 12, 3),
}
# Eingangsseite im Bild: "y" = untere linke Kante, "x" = untere rechte Kante, "xy" = beide (Ecke/offen)
const EINGANG := {
	"dom": "y", "rathaus": "y", "fabrik": "y", "kraftwerk": "xy", "uni": "xy", "gewerbe": "alle",
	"altstadt_w": "xy", "altstadt_r": "xy", "wohnblock_nord": "xy", "wohnblock_sued": "xy", "wohnblock_industrie": "alle", "werkzeugladen": "xy", "altstadt_l": "xy",
	"plot_old_quarry": "alle", "plot_coal_yard": "alle", "plot_empty_field": "alle", "bauplatz_nord": "alle", "bauplatz_fluss": "alle", "bauplatz_ost": "alle", "bauplatz_sued": "alle",
}
# Innenstadt (Wunsch des Nutzers 24.12.2026): Altbauten Reihe an Reihe rund um den Dom, Rathaus und Brunnenplatz in der Mitte
const FEST := {
	"dom": Vector2i(1, 0), "rathaus": Vector2i(0, 7), "uni": Vector2i(-7, 7),   # davor der Unipark
	"altstadt_w": Vector2i(-2, 3), "altbau_1": Vector2i(-5, 3), "wohnblock_nord": Vector2i(8, 3), "altbau_2": Vector2i(8, 0),
	"altstadt_r": Vector2i(-3, 8), "wohnblock_sued": Vector2i(8, 7), "altbau_4": Vector2i(8, 11), "altbau_3": Vector2i(8, 15), "gewerbe": Vector2i(8, 19),   # dazwischen Gassen (TileWorld.gassen)
	"altbau_5": Vector2i(0, 12), "altbau_6": Vector2i(-3, 13),
	"altstadt_l": Vector2i(5, 11), "werkzeugladen": Vector2i(5, 14),   # Max und der Laden gleich am Platz
}
const VOR_PARK := Rect2i(-9, 16, 9, 6)
const GREISSLER := Vector2i(5, 18)   # gegenueber vom Werkzeugladen, an der Hauptstrasse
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
	for kid in ["altstadt_l", "werkzeugladen"]:
		for o in reihe.duplicate():
			if o["id"] == kid:
				reihe.erase(o)
				reihe.append(o)
	for o in reihe:   # zuerst die festen Plaetze der Innenstadt
		if FEST.has(o["id"]):
			pos[o["id"]] = FEST[o["id"]]
			for x in int(o["groesse"]):
				for y in int(o.get("tiefe", o["groesse"])):
					belegt[(FEST[o["id"]] as Vector2i) + Vector2i(x, y)] = true
	for id in load("res://scripts/Treffpunkte.gd").STATT.values():   # dort stehen Alte Schule und Kindergarten
		for x in 3:
			for y in 3:
				belegt[(FEST[id] as Vector2i) + Vector2i(x, y)] = true
	for x in 7:   # der Unipark vor der Universitaet
		for y in 5:
			belegt[load("res://scripts/Treffpunkte.gd").PARK_ORT + Vector2i(x, y)] = true
	for i in 4:
		belegt[GREISSLER + Vector2i(i % 2, i / 2)] = true
	var geschuetzt: Array = []   # schon gesetzte kleine Haeuser, die nichts mehr verdecken darf
	for o in reihe:
		var g: int = int(o["groesse"])
		var tief: int = int(o.get("tiefe", g))
		var id: String = o["id"]
		if FEST.has(id) or id == "greissler" or id in load("res://scripts/Treffpunkte.gd").PLAETZE:   # der Greissler kommt danach neben den Laden (BuildingMap._greissler_setzen)
			continue
		if id.begins_with("bauplatz_wehr") or id == "bauplatz_steg" or welt.Berg.platz(id) or welt.Hochalm.platz(id):   # Plaetze im Fluss und am Berg liegen fest
			pos[id] = o["kachel"]
			for x in g:
				for y in g:
					belegt[(o["kachel"] as Vector2i) + Vector2i(x, y)] = true
			continue
		var k := _waehle(welt, belegt, id, g, rng, geschuetzt, tief)
		if k == Vector2i(-99, -99):
			k = o["kachel"]   # notfalls bleibt es, wo es war
		pos[id] = k
		if id in VORNE:
			geschuetzt.append([k, g])
		for x in g:
			for y in tief:
				belegt[k + Vector2i(x, y)] = true
	# Landschaft: Aussenbereich und Sonderobjekte behalten, Rest neu verteilen
	var land: Array = []
	for l in land_standard:
		var a: Vector2i = l[1]
		var innen: bool = a.x >= 0 and a.y >= 0 and a.x < N and a.y < N
		if not innen or (l[0] in ["berg", "gebirge", "felsen", "brunnen"] or str(l[0]).begins_with("dorf_haus")):
			if not l[0] in ["berg", "gebirge"] and range(int(l[2]) * int(l[2])).any(func(i): return belegt.has(a + Vector2i(i % int(l[2]), i / int(l[2])))):
				continue   # dort steht jetzt ein Gebaeude
			land.append([l[0], a, l[2]])
			for x in int(l[2]):
				for y in int(l[2]):
					belegt[a + Vector2i(x, y)] = true
	_baeume(welt, belegt, land, rng)
	return {"pos": pos, "land": land}

static func _frei(welt, belegt: Dictionary, k: Vector2i, g: int, tief: int = 0) -> bool:
	if tief <= 0:
		tief = g
	if not FELD.encloses(Rect2i(k, Vector2i(g, tief))):
		return false
	for x in g:
		for y in tief:
			var t := k + Vector2i(x, y)
			if belegt.has(t) or welt.strassen.has(t) or welt.boden.get(t, "gras") in ["wasser", "platz", "sand"]:
				return false
	return true

static func _ist_weg(welt, t: Vector2i) -> bool:
	return welt.strassen.has(t) or welt.boden.get(t, "gras") == "platz"

# Liegt vor einer Eingangsseite eine Strasse oder der Platz? Rueckgabe: Anzahl Zufahrts-Kacheln
static func zufahrt(welt, k: Vector2i, g: int, seiten: String, tiefe: int = 0) -> int:
	var n := 0
	if tiefe <= 0:
		tiefe = g
	if seiten == "alle":
		seiten = "xy"
		for i in tiefe:
			if _ist_weg(welt, k + Vector2i(-1, i)):
				n += 1
		for i in g:
			if _ist_weg(welt, k + Vector2i(i, -1)):
				n += 1
	for i in g:
		if seiten.contains("y") and _ist_weg(welt, k + Vector2i(i, tiefe)):
			n += 1
	for i in tiefe:
		if seiten.contains("x") and _ist_weg(welt, k + Vector2i(g, i)):
			n += 1
	return n

# Wie gut liegt eine Flaeche? Strasse nebenan und Nachbarn sind gut (dichte Stadt)
static func _wert(welt, belegt: Dictionary, k: Vector2i, g: int, tief: int) -> float:
	var w := 0.0
	var rand: Array = []
	for i in tief:
		rand.append_array([Vector2i(-1, i), Vector2i(g, i)])
	for i in g:
		rand.append_array([Vector2i(i, -1), Vector2i(i, tief)])
	for d in rand:
		var t: Vector2i = k + d
		if _ist_weg(welt, t):
			w += 1.5
		elif belegt.has(t):
			w += 0.6
	return w

static func _waehle(welt, belegt: Dictionary, id: String, g: int, rng: RandomNumberGenerator, geschuetzt: Array = [], tief: int = 0) -> Vector2i:
	if tief <= 0:
		tief = g
	var bester := Vector2i(-99, -99)
	var beste_note := -1.0
	var zone: Rect2i = ZONEN.get(id, FELD)
	for durchgang in 3:
		for x in range(FELD.position.x, FELD.end.x - g + 1):
			for y in range(FELD.position.y, FELD.end.y - tief + 1):
				var k := Vector2i(x, y)
				if durchgang == 0 and not _in_zone(k, g, zone, tief):
					continue
				if not _frei(welt, belegt, k, g, tief):
					continue
				var w := _wert(welt, belegt, k, g, tief)
				if w < 1.4:
					continue    # muss an einer Strasse oder am Platz liegen
				if durchgang < 2 and id in VORNE and _verdeckt(belegt, k, g):
					continue
				if id in ["fabrik", "gewerbe", "kraftwerk"] and VOR_PARK.intersects(Rect2i(k, Vector2i(g, tief))):
					continue    # keine Fabrik vor dem Unipark (Wunsch des Nutzers 27.12.2026)
				if durchgang < 2 and _verdeckt_schon(k, g, geschuetzt):
					continue
				var zu := zufahrt(welt, k, g, String(EINGANG.get(id, "xy")), tief)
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

static func _in_zone(k: Vector2i, g: int, zone: Rect2i, tief: int) -> bool:
	return k.x >= zone.position.x and k.y >= zone.position.y and k.x + g <= zone.end.x and k.y + tief <= zone.end.y

static func _baeume(welt, belegt: Dictionary, land: Array, rng: RandomNumberGenerator) -> void:
	var arten := ["baum_laub", "baum_laub", "baum_nadel"]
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
