extends "res://scripts/spiele/KartenSpiel.gd"
# "Pferdekoppel" (Wunsch des Nutzers 23.12.2026): Erst die giftigen Pflanzen ausstechen, dann zwei Ecken der Koppel
# antippen (moegliche Gegenecken leuchten gruen) und Unterstand und Traenke hineinstellen. Pferde brauchen Platz zum Laufen. Fakten in docs/klimawissen.md.

const Zaun = preload("res://scripts/Weidezaun.gd")
var HOLZ := 26             # Stueck Zaun
var LANG := 7              # so lang muss eine Seite sein
var FLAECHE := 28
const GIFTIG := ["jakobskreuzkraut", "herbstzeitlose"]
const NAMEN := {"jakobskreuzkraut": "Jakobskreuzkraut", "herbstzeitlose": "Herbstzeitlose", "loewenzahn": "Löwenzahn", "gaensebluemchen": "Gänseblümchen", "wiesenklee": "Klee"}

var pflanzen: Dictionary = {}  # Kachel -> Art
var ecke := Vector2i(-1, -1)   # erste Ecke
var feld := Rect2i()           # fertiger Zaun (in Kacheln)
var stall := Vector2i(-1, -1)  # Unterstand
var traenke := Vector2i(-1, -1)
var hilfe := false             # nach einem falschen Tipp: Giftpflanzen gelb einkreisen

func _init() -> void:
	breit = 9
	tief = 7
	seitlich = true

func start() -> void:
	hilfe = false
	pflanzen = {}
	var arten := ["jakobskreuzkraut", "jakobskreuzkraut", "jakobskreuzkraut", "herbstzeitlose", "herbstzeitlose", "loewenzahn", "loewenzahn", "loewenzahn", "gaensebluemchen", "gaensebluemchen", "wiesenklee", "wiesenklee"]
	if gross:   # mehr Pflanzen, weniger Spielraum beim Zaun
		HOLZ = 30
		LANG = 9
		FLAECHE = 50
		arten = arten + arten + ["jakobskreuzkraut", "herbstzeitlose", "loewenzahn", "gaensebluemchen"]
	var orte: Array = felder().keys().filter(func(o): return o != Vector2i(0, tief - 1) and o != Vector2i(breit - 1, 0))   # die zwei Ecken am Rand bleiben frei
	orte.shuffle()
	for i in arten.size():
		pflanzen[orte[i]] = arten[i]
	_von_vorn()
	sag("Diese Pflanzen machen Pferde krank. Tipp sie an:\n• Jakobskreuzkraut: hoher Stängel, viele kleine gelbe Blüten\n• Herbstzeitlose: lila Blüte ohne Blätter\nSind alle weg, baust du den Zaun.")

func vorbild() -> void:
	pflanzen = {}
	feld = Rect2i(1, 1, 7, 5)
	stall = Vector2i(2, 2)
	traenke = Vector2i(6, 4)

# Fertig zaehlt nur der Zaun, nicht die Wiese rundherum: Wege duerfen bis an die Koppel (Wunsch des Nutzers 29.12.2026)
func _grund() -> Array:
	return super() if spiel or feld.size.x == 0 else super().filter(func(k): return feld.has_point(k - kachel))

const ZAUN_TEXT := "Jetzt der Zaun: Tipp auf das Feld, wo eine Ecke sein soll, am besten am Rand der Wiese."

# Welche Pflanze liegt am Finger? Hohe Blueten ragen ueber das Feld dahinter, darum zaehlt das Bild, nicht die Kachel.
func _pflanze_am_finger(k: Vector2i) -> Vector2i:
	var maus: Vector2 = get_local_mouse_position()
	if maus.distance_to(punkt(Vector2(k) + Vector2(0.5, 0.5))) > 60.0:   # keine Maus an dieser Stelle
		return k
	var nah := 38.0
	for o in pflanzen:
		var d: float = maus.distance_to(punkt(Vector2(o) + Vector2(0.5, 0.5)) + Vector2(0, -8))
		if d < nah:
			nah = d
			k = o
	return k

# Felder, die mit der ersten Ecke eine passende Koppel ergeben
func _gegenecken(e: Vector2i) -> Array:
	return felder().keys().filter(func(o):
		var g := Vector2i(absi(e.x - o.x) + 1, absi(e.y - o.y) + 1)
		return 2 * (g.x + g.y) <= HOLZ and maxi(g.x, g.y) >= LANG and g.x * g.y >= FLAECHE)

func blick() -> Vector2:   # etwas hoeher, sonst liegt die linke Ecke am Handy unter dem Fenster
	return mitte() + Vector2(1.7, 0.7)

func _von_vorn() -> void:
	drehen.leeren()
	ecke = Vector2i(-1, -1)
	feld = Rect2i()
	stall = Vector2i(-1, -1)
	traenke = Vector2i(-1, -1)

func _giftig_da() -> int:
	return pflanzen.values().filter(func(a): return a in GIFTIG).size()

func kopf() -> String:
	if _giftig_da() > 0:
		return "Schritt 1 von 3 · noch %d giftige Pflanzen" % _giftig_da()
	if feld.size.x == 0:
		return "Schritt 2 von 3 · Zaun bauen (%d Stück Holz)" % HOLZ
	return "Schritt 3 von 3 · Unterstand und Tränke"

func tippe(k: Vector2i) -> void:
	if _giftig_da() > 0:
		k = _pflanze_am_finger(k)
		if not pflanzen.has(k):
			hilfe = true
			sag("Dort wächst nichts Giftiges. Tipp auf die gelb eingekreisten Pflanzen! Erst wenn alle weg sind, kommt der Zaun.")
			return
		var art: String = pflanzen[k]
		if art in GIFTIG:
			pflanzen.erase(k)
			sag("✔ %s ist raus." % NAMEN[art] if _giftig_da() > 0 else "Alles sauber! " + ZAUN_TEXT)
		else:
			hilfe = true
			falsch("Das ist %s. Das dürfen Pferde fressen, lass es stehen." % NAMEN[art])
		return
	if feld.size.x == 0:
		if ecke.x < 0:
			if _gegenecken(k).is_empty():
				falsch("Von hier aus ist nicht genug Platz. Fang weiter am Rand der Wiese an.")
				return
			ecke = k
			if gross:
				sag("Wo ist die Ecke gegenüber? Pferde wollen traben: Eine Seite ist mindestens %d Felder lang, die Koppel hat mindestens %d Felder. Rechne zuerst!" % [LANG, FLAECHE])
				return
			sag("Tipp jetzt auf ein grünes Feld, dort ist die Ecke gegenüber. Pferde wollen traben: Darum ist eine Seite mindestens %d Felder lang." % LANG)
			return
		var r := Rect2i(Vector2i(mini(ecke.x, k.x), mini(ecke.y, k.y)), Vector2i(absi(ecke.x - k.x) + 1, absi(ecke.y - k.y) + 1))
		if k == ecke:   # noch einmal angetippt: andere Ecke waehlen
			ecke = Vector2i(-1, -1)
			sag(ZAUN_TEXT)
			return
		var holz: int = 2 * (r.size.x + r.size.y)
		if holz > HOLZ:
			falsch("Dafür bräuchtest du %d Stück Holz, du hast nur %d." % [holz, HOLZ])
		elif maxi(r.size.x, r.size.y) < LANG:
			falsch("Zu kurz zum Laufen. Pferde wollen traben: eine Seite muss %d Felder lang sein." % LANG)
		elif r.get_area() < FLAECHE:
			falsch("Zu klein: nur %d Felder. Die Pferde brauchen mindestens %d." % [r.get_area(), FLAECHE])
		else:
			feld = r
			ecke = Vector2i(-1, -1)
			sag("Gut gebaut! Tipp in die Koppel: erst der Unterstand, dann die Tränke.")
		return
	if not feld.has_point(k):
		sag("Das liegt außerhalb der Koppel.")
		return
	var da: bool = k == stall or k == traenke
	if drehen.tipp(self, k, da, "unterstand" if k == stall else "traenke", func():
			if k == stall:
				stall = Vector2i(-1, -1)
				hand = "unterstand"
			elif k == traenke:
				traenke = Vector2i(-1, -1)
				hand = "traenke"
			sag(text)):
		queue_redraw()
		return
	if hand == "unterstand":
		stall = k
		hand = "traenke"
	else:
		traenke = k
		hand = "unterstand"
	pflanzen.erase(k)
	if stall.x >= 0 and traenke.x >= 0:
		sag("Doppeltipp dreht ein Ding. Passt alles, drück „✔ Fertig“.")
		return
	sag("Noch die Tränke." if traenke.x < 0 else "Noch der Unterstand.")

func farben() -> Array:
	if _giftig_da() > 0:
		return [[Color(1.0, 0.85, 0.15), "Gelber Kreis (nach einem Fehler): giftig"]]
	if feld.size.x == 0 and gross:
		return [[Color(1.0, 0.86, 0.3), "Gelb: deine erste Ecke"]]
	if feld.size.x == 0:
		return [[Color(1.0, 0.86, 0.3), "Gelb: deine erste Ecke"], [Color(0.55, 1.0, 0.35), "Hellgrün: hier passt die zweite"]]
	return []

func wahl() -> Array:
	if feld.size.x == 0:
		return []
	if hand == "":
		hand = "unterstand"
	return [["unterstand", "Unterstand"], ["traenke", "Tränke"]]

func aktionen() -> Array:
	var l: Array = []
	if _giftig_da() == 0 and (feld.size.x > 0 or ecke.x >= 0):
		l.append(["Zaun neu bauen", func():
			_von_vorn()
			sag(ZAUN_TEXT), false])
	if stall.x >= 0 and traenke.x >= 0:
		l.append(["✔ Fertig", func():
			sag("🌳 Fertig, die Pferde kommen!")
			geschafft(), true])
	return l

func speichern() -> Dictionary:
	return {"k": [kachel.x, kachel.y], "f": [feld.position.x, feld.position.y, feld.size.x, feld.size.y], "u": [stall.x, stall.y], "t": [traenke.x, traenke.y], "r": drehen.speichern()}

func laden(d: Dictionary) -> void:
	super(d)
	feld = Rect2i(int(d["f"][0]), int(d["f"][1]), int(d["f"][2]), int(d["f"][3]))
	stall = Vector2i(int(d["u"][0]), int(d["u"][1]))
	traenke = Vector2i(int(d["t"][0]), int(d["t"][1]))
	pflanzen = {}
	drehungen(d.get("r", []))

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if spiel:
		wiese()
		gitter()
	if feld.size.x > 0:
		belag(self, raute(Vector2(feld.position), Vector2(feld.end)), false, Color.WHITE, 1.0 if spiel else KLEIN)
		for x in range(feld.position.x, feld.end.x):
			for y in range(feld.position.y, feld.end.y):
				halme(self, punkt(Vector2(x, y) + Vector2(0.5, 0.5)), hash(Vector2i(x, y) + kachel))
	if ecke.x >= 0:
		for o in ([] if gross else _gegenecken(ecke)):
			draw_colored_polygon(raute(Vector2(o) + Vector2(0.06, 0.06), Vector2(o) + Vector2(0.94, 0.94)), Color(0.55, 1.0, 0.35, 0.75))
		draw_colored_polygon(raute(Vector2(ecke), Vector2(ecke) + Vector2.ONE), Color(1.0, 0.86, 0.3, 0.9))
	var dinge: Array = []
	for k in pflanzen:
		if not feld.has_point(k) or pflanzen[k] != "":
			var p: Vector2 = punkt(Vector2(k) + Vector2(0.5, 0.5))
			dinge.append([p.y, ding.bind(pflanzen[k], p + Vector2(0, 8), 40.0)])
	if stall.x >= 0:
		var p: Vector2 = punkt(Vector2(stall) + Vector2(0.5, 0.5))
		dinge.append([p.y, gedreht.bind(stall, "unterstand", p + Vector2(0, 16), 96.0)])
	if traenke.x >= 0:
		var p: Vector2 = punkt(Vector2(traenke) + Vector2(0.5, 0.5))
		dinge.append([p.y, gedreht.bind(traenke, "traenke", p + Vector2(0, 10), 44.0)])
	if feld.size.x > 0:
		var a := feld.position
		var b := feld.end
		var rand: Array = []
		for x in range(a.x, b.x):
			rand.append([Vector2(x, a.y), Vector2(x + 1, a.y)])
			rand.append([Vector2(x, b.y), Vector2(x + 1, b.y)])
		for y in range(a.y, b.y):
			rand.append([Vector2(a.x, y), Vector2(a.x, y + 1)])
			rand.append([Vector2(b.x, y), Vector2(b.x, y + 1)])
		for s in rand:
			var von: Vector2 = punkt(s[0])
			var bis: Vector2 = punkt(s[1])
			dinge.append([(von.y + bis.y) / 2.0, _latte.bind(von, bis)])
	if not spiel or (stall.x >= 0 and traenke.x >= 0):
		for i in 3:
			var p: Vector2 = punkt(Vector2(feld.position) + Vector2(feld.size) * [Vector2(0.25, 0.6), Vector2(0.6, 0.3), Vector2(0.75, 0.7)][i])
			if not spiel:
				dinge.append([p.y, tier.bind("pferd", "pferd_grast", p + Vector2(0, 14), 62.0, i, Vector2(40, 12))])
				continue
			dinge.append([p.y, ding.bind("pferd_grast" if i == 1 else "pferd", p + Vector2(0, 14), 62.0, i == 2)])
	dinge.sort_custom(func(a, b): return a[0] < b[0])
	for d in dinge:
		d[1].call()
	if spiel and hilfe:
		for k in pflanzen:
			if pflanzen[k] in GIFTIG:
				draw_arc(punkt(Vector2(k) + Vector2(0.5, 0.5)) + Vector2(0, -8), 26.0, 0.0, TAU, 32, Color(1.0, 0.85, 0.15), 3.5, true)

func _latte(a: Vector2, b: Vector2) -> void:
	var links: Vector2 = a if a.x < b.x else b
	var rechts: Vector2 = b if a.x < b.x else a
	if rechts.y <= links.y:
		Zaun.stueck(self, "zaun_schraeg", Vector2(0.13, 1.0), Vector2(0.87, 0.625), links, rechts)
	else:
		Zaun.stueck(self, "zaun_schraeg", Vector2(0.13, 1.0), Vector2(0.87, 0.625), rechts, links)
