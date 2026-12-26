extends "res://scripts/spiele/KartenSpiel.gd"
# "Bienenweide" (Wunsch des Nutzers 23.12.2026): Von Maerz bis Oktober sollen in jedem Monat zwei verschiedene Pflanzen
# bluehen, sonst hungern die Bienen. Es gibt nur 8 Plaetze. Geranien und gefuellte Rosen helfen den Bienen kaum.
# Bluehzeiten in docs/klimawissen.md.

const PLAETZE := 8
const MONATE := {3: "Mär", 4: "Apr", 5: "Mai", 6: "Jun", 7: "Jul", 8: "Aug", 9: "Sep", 10: "Okt"}
# Schluessel: [Name, erster Monat, letzter Monat (0 = kein Futter), Breite]
const PFLANZEN := {
	"krokus": ["Krokus", 3, 3, 40.0],
	"salweide": ["Salweide", 3, 4, 70.0],
	"loewenzahn": ["Löwenzahn", 4, 5, 42.0],
	"apfelbaum": ["Apfelbaum", 4, 5, 70.0],
	"klee": ["Klee", 5, 9, 46.0],
	"lavendel": ["Lavendel", 6, 8, 46.0],
	"sonnenblume": ["Sonnenblume", 7, 9, 44.0],
	"fetthenne": ["Fetthenne", 8, 10, 46.0],
	"efeu": ["Efeu", 9, 10, 52.0],
	"geranie": ["Geranie", 0, 0, 46.0],
	"rose": ["Gefüllte Rose", 0, 0, 46.0],
}

var beete: Dictionary = {}   # Kachel -> Pflanze

func _init() -> void:
	breit = 6
	tief = 4
	seitlich = true

func start() -> void:
	beete = {}
	hand = "krokus"
	sag("Wähle eine Pflanze und tipp auf die Wiese. In jedem Monat sollen zwei Sorten blühen. Du hast %d Plätze." % PLAETZE)

func wahl() -> Array:
	return PFLANZEN.keys().map(func(a):
		var p: Array = PFLANZEN[a]
		var wann: String = "?" if int(p[1]) == 0 else (MONATE[p[1]] if p[1] == p[2] else "%s–%s" % [MONATE[p[1]], MONATE[p[2]]])
		return [a, "%s\n%s" % [p[0], wann]])

# Wie viele verschiedene Sorten bluehen im Monat m?
func sorten(m: int) -> int:
	var da: Dictionary = {}
	for a in beete.values():
		if m >= int(PFLANZEN[a][1]) and m <= int(PFLANZEN[a][2]):
			da[a] = true
	return da.size()

func tippe(k: Vector2i) -> void:
	var satz := ""
	if beete.has(k):
		beete.erase(k)
	elif beete.size() >= PLAETZE:
		satz = "Alle %d Plätze sind voll. Tipp auf eine Pflanze, um sie wegzunehmen." % PLAETZE
	else:
		beete[k] = hand
		if hand in ["geranie", "rose"]:
			satz = "Hübsch, aber davon werden Bienen nicht satt: %s." % PFLANZEN[hand][0]
	sag(satz)
	if MONATE.keys().all(func(m): return sorten(m) >= 2):
		sag("🐝 Von März bis Oktober blüht etwas. Die Bienen ziehen ein!")
		geschafft()

func kopf() -> String:
	var l: Array = MONATE.keys().map(func(m): return "%s %s" % [MONATE[m], ["○○", "●○", "●●"][mini(2, sorten(m))]])
	return "%s\n%s   (%d von %d Plätzen)" % ["   ".join(l.slice(0, 5)), "   ".join(l.slice(5)), beete.size(), PLAETZE]

func aktionen() -> Array:
	return [["Neu anfangen", start, false]]

func speichern() -> Dictionary:
	return {"k": [kachel.x, kachel.y], "d": beete.keys().map(func(o): return [o.x, o.y, beete[o]])}

func laden(d: Dictionary) -> void:
	super(d)
	beete = {}
	for e in d["d"]:
		beete[Vector2i(int(e[0]), int(e[1]))] = String(e[2])

func _draw() -> void:
	wiese()
	gitter()
	var alle: Array = []
	for k in beete:
		var p: Vector2 = punkt(Vector2(k) + Vector2(0.5, 0.5))
		var a: String = beete[k]
		alle.append([p.y, ding.bind(a, p + Vector2(0, 12), PFLANZEN[a][3])])
	if not spiel:   # fertig: eine echte Blumenwiese, dichte Wildblumen mit Luecken und Klee dazwischen (Wunsch des Nutzers 27.12.2026)
		for x in breit * 2 - 1:
			for y in tief * 2 - 1:
				var h: int = absi(hash(Vector3i(x, y, 5)))
				var o := Vector2(x, y) * 0.5 + Vector2(0.5, 0.5) + Vector2(h % 7 - 3, h / 7 % 7 - 3) * 0.05
				var p: Vector2 = punkt(o)
				if beete.keys().any(func(k): return o.distance_to(Vector2(k) + Vector2(0.5, 0.5)) < 0.62):
					continue   # Max' Pflanzen bleiben gut sichtbar
				match h / 49 % 6:
					0, 1, 2:
						alle.append([p.y, ding.bind("wildblumen", p + Vector2(0, 26), 104.0 + h % 24, h % 2 == 0)])
					3:
						alle.append([p.y, ding.bind("klee", p + Vector2(0, 8), 30.0, h % 2 == 0)])
					4:
						alle.append([p.y, ding.bind("loewenzahn", p + Vector2(0, 8), 26.0, h % 2 == 0)])
	if not spiel or MONATE.keys().all(func(m): return sorten(m) >= 2):
		for x in [1.2, 2.4]:
			var p: Vector2 = punkt(Vector2(x, -0.1))
			alle.append([p.y, ding.bind("bienenstock", p + Vector2(0, 10), 40.0)])
		for k in beete:   # Bienen ueber den Blueten
			var p: Vector2 = punkt(Vector2(k) + Vector2(0.7, 0.35)) + Vector2(0, -34)
			alle.append([1e9, _biene.bind(p)])
	alle.sort_custom(func(a, b): return a[0] < b[0])
	for a in alle:
		a[1].call()

func _biene(p: Vector2) -> void:
	oval(p + Vector2(-2, -5), Vector2(4, 3), Color(1, 1, 1, 0.8))
	oval(p + Vector2(3, -5), Vector2(4, 3), Color(1, 1, 1, 0.8))
	oval(p, Vector2(7, 5), Color(1.0, 0.76, 0.1))
	draw_line(p + Vector2(-1, -4), p + Vector2(-1, 4), Color(0.15, 0.1, 0.05), 2.0)
	draw_line(p + Vector2(3, -4), p + Vector2(3, 4), Color(0.15, 0.1, 0.05), 2.0)
