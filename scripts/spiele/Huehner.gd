extends "res://scripts/spiele/KartenSpiel.gd"
# "Hühner im Obstgarten" (Wunsch des Nutzers 23.12.2026): Links ist der Waldrand, dort lauert der Fuchs. Max stellt Stall,
# Obstbaeume, Sandbad und Wasser so, dass die Huehner Schutz und Schatten haben. Am Ende: Was passiert am Abend?
# Fakten in docs/klimawissen.md.

# Schluessel: [Name, Anzahl, Bild, Breite]
var DINGE := {
	"stall": ["Stall", 1, "stall", 74.0],
	"baum": ["Obstbaum", 4, "apfelbaum", 70.0],
	"sandbad": ["Sandbad", 1, "sandbad", 50.0],
	"napf": ["Wasser", 1, "napf", 34.0],
}

var dinge: Dictionary = {}   # Kachel -> Schluessel
var fragt := false

func _init() -> void:
	breit = 7
	tief = 6

# Links neben dem Feld steht der Waldrand: Auch dort muss frei sein
func leer(k: Vector2i, b: int, t: int, zu: Dictionary) -> bool:
	return super(k - Vector2i(1, 0), b + 1, t, zu)

func start() -> void:
	dinge = {}
	drehen.leeren()
	fragt = false
	hand = "stall"
	if gross:   # groessere Wiese: ueberall Deckung, zwei Wasserstellen
		DINGE = DINGE.duplicate(true)
		DINGE["baum"][1] = 5
		DINGE["napf"][1] = 2
		sag("Links am Waldrand lauert der Fuchs, oben kreist der Habicht. Überall auf der Wiese muss ein Baum nah sein: höchstens 2 Felder weit weg. Du hast nur %d Bäume!" % DINGE["baum"][1])
		return
	sag("Links am Waldrand lauert der Fuchs. Stell alles so hin, dass die Hühner sicher sind.")

func anzahl(a: String) -> int:
	return dinge.values().count(a)

func vorbild() -> void:
	dinge = {Vector2i(4, 1): "stall", Vector2i(3, 2): "baum", Vector2i(5, 3): "baum", Vector2i(3, 4): "baum", Vector2i(1, 3): "baum", Vector2i(4, 3): "napf", Vector2i(6, 0): "sandbad"}

func _orte(a: String) -> Array:
	return dinge.keys().filter(func(k): return dinge[k] == a)

func wahl() -> Array:
	if fragt:
		return []
	return DINGE.keys().map(func(a): return [a, "%s %d/%d" % [DINGE[a][0], anzahl(a), DINGE[a][1]]])

func tippe(k: Vector2i) -> void:
	if fragt:
		return
	if drehen.tipp(self, k, dinge.has(k), DINGE[dinge[k]][2] if dinge.has(k) else "", func():
			dinge.erase(k)
			sag(text)):
		queue_redraw()
		return
	if anzahl(hand) >= int(DINGE[hand][1]):
		sag("Davon hast du genug: %s. Nochmal antippen nimmt etwas weg." % DINGE[hand][0])
		return
	else:
		dinge[k] = hand
	sag("Doppeltipp dreht ein Ding. Steht alles, drück „✔ Fertig“.")

func _nah(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))

# "" = alles passt
func mangel() -> String:
	for a in DINGE:
		if anzahl(a) < int(DINGE[a][1]):
			return "Es fehlt noch: %d × %s." % [int(DINGE[a][1]) - anzahl(a), DINGE[a][0]]
	var stall: Vector2i = _orte("stall")[0]
	var baeume: Array = _orte("baum")
	if stall.x < 3:
		return "Der Stall steht zu nah am Wald. Dort schleicht sich der Fuchs an."
	if baeume.any(func(b): return b.x == 0):
		return "Kein Baum direkt am Waldrand: Dahinter versteckt sich der Fuchs."
	if gross and felder().keys().any(func(k): return baeume.all(func(b): return _nah(b, k) > 2)):
		return "Nicht überall ist Deckung. Verteil die Bäume so, dass jedes Feld höchstens 2 Felder von einem Baum weg ist."
	if not gross and baeume.any(func(b): return baeume.all(func(c): return c == b or _nah(b, c) > 3)):
		return "Ein Baum steht ganz allein. Die Hühner brauchen Deckung von Baum zu Baum, sonst holt sie der Habicht."
	if not baeume.any(func(b): return _nah(b, stall) <= 2):
		return "Zwischen Stall und Bäumen ist kein Schutz. Ein Baum muss nah an den Stall."
	if _orte("napf").any(func(w): return not baeume.any(func(b): return _nah(b, w) == 1)):
		return "Das Wasser steht in der prallen Sonne. Stell es neben einen Baum."
	if baeume.any(func(b): return _nah(b, _orte("sandbad")[0]) <= 1):
		return "Das Sandbad braucht Sonne, damit der Sand trocken bleibt. Weg vom Baum!"
	return ""

func aktionen() -> Array:
	if fragt:
		return [
			["Stalltür zumachen", func():
				sag("Gute Nacht, Hühner!")
				geschafft(), false],
			["Licht im Hof anlassen", func(): falsch("Licht hält keinen hungrigen Fuchs auf. Versuch es noch einmal."), false],
			["Extra Körner streuen", func(): falsch("Körner locken über Nacht sogar Mäuse und den Fuchs an. Versuch es noch einmal."), false],
		]
	return [["Neu anfangen", start, false], ["✔ Fertig", func():
		var m: String = mangel()
		if m != "":
			falsch(m)
		else:
			fragt = true
			sag("Alles steht richtig! Die Hühner fressen Schnecken und Käfer. Es wird Abend: Was machst du?"), true]]

func kopf() -> String:
	return ""

func speichern() -> Dictionary:
	return {"k": [kachel.x, kachel.y], "d": dinge.keys().map(func(o): return [o.x, o.y, dinge[o]]), "r": drehen.speichern()}

func laden(d: Dictionary) -> void:
	super(d)
	dinge = {}
	for e in d["d"]:
		dinge[Vector2i(int(e[0]), int(e[1]))] = String(e[2])
	drehungen(d.get("r", []))

func _draw() -> void:
	wiese()
	gitter()
	var alle: Array = []
	if spiel:   # der Waldrand, dahinter der Fuchs
		for y in tief:
			var p: Vector2 = punkt(Vector2(-0.5, y + 0.5))
			alle.append([p.y, ding.bind("baum_nadel" if y % 2 == 0 else "baum_laub", p + Vector2(0, 12), 80.0)])
		var f: Vector2 = punkt(Vector2(-0.1, tief * 0.55))
		alle.append([f.y + 30.0, ding.bind("fuchs_1", f + Vector2(0, 10), 40.0)])
	for k in dinge:
		var d: Array = DINGE[dinge[k]]
		var p: Vector2 = punkt(Vector2(k) + Vector2(0.5, 0.5))
		alle.append([p.y, gedreht.bind(k, d[2], p + Vector2(0, 14), d[3])])
	if not spiel or fragt:
		var stall: Array = _orte("stall")
		var um: Vector2 = Vector2(stall[0]) if not stall.is_empty() else Vector2(3, 3)
		var wo := [Vector2(1.4, 0.8), Vector2(-0.3, 1.3), Vector2(0.9, -0.4), Vector2(-0.6, 0.2), Vector2(0.2, 1.8), Vector2(1.7, 1.6)]
		for i in wo.size():
			var p: Vector2 = punkt((um + wo[i]).clamp(Vector2(0.3, 0.3), Vector2(breit - 0.3, tief - 0.3)))
			if not spiel:
				var art: String = "hahn" if i == 0 else "huhn"
				alle.append([p.y, tier.bind(art, art, p + Vector2(0, 8), 26.0 if i == 0 else 22.0, i)])
				continue
			alle.append([p.y, ding.bind("hahn" if i == 0 else "huhn", p + Vector2(0, 8), 26.0 if i == 0 else 22.0, i % 2 == 1)])
	alle.sort_custom(func(a, b): return a[0] < b[0])
	for a in alle:
		a[1].call()
