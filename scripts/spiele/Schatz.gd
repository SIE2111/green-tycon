extends "res://scripts/spiele/KartenSpiel.gd"
# "Schatzsuche" (Wunsch des Nutzers 24.12.2026): Unter einem der Baeume ist ein Schatz vergraben. Max graebt, der
# Metallsucher piept lauter, je naeher der Schatz liegt. Im Boden findet er dabei, was dort lebt. Danach waechst an der
# Stelle ein Beet aus den alten Samen. Fakten in docs/klimawissen.md.

const DICHTE := 0.37          # Anteil der Kacheln mit Baum
const ARTEN := ["baum_laub", "baum_nadel", "apfelbaum", "baum_laub", "salweide"]
# Signal 1 bis 3: [Satz, Farbe]; so viele Punkte stehen auch am Baum
const SIGNAL := {
	1: ["Piep. Der Schatz ist weit weg.", Color(0.25, 0.5, 0.85)],
	2: ["Piep, piep! Höchstens 3 Felder entfernt.", Color(0.95, 0.6, 0.1)],
	3: ["Piep, piep, piep! Er liegt gleich nebenan.", Color(0.85, 0.18, 0.15)],
}
const FUNDE := [
	"Ein Regenwurm! Er frisst altes Laub und macht daraus gute Erde.",
	"Feine Pilzfäden! Sie helfen dem Baum, Wasser aus dem Boden zu holen.",
	"Asseln! Sie zerkleinern altes Laub, daraus wird neue Erde.",
	"Dunkler Humus! Er speichert Wasser wie ein Schwamm.",
	"Eine alte Blechdose! Die nimmt Max mit zum Altmetall.",
	"Nur Wurzeln. Max gräbt vorsichtig und macht das Loch wieder zu.",
]

var baeume: Dictionary = {}  # Kachel -> Bild
var gegraben: Dictionary = {}  # Kachel -> Signal
var schatz = null            # Kachel, steht erst nach dem ersten Graben fest: Der erste Versuch trifft nie
var gefunden := false
var _funde: Array = []

func _init() -> void:
	breit = 7
	tief = 6

func start() -> void:
	baeume = {}
	gegraben = {}
	schatz = null
	gefunden = false
	_funde = FUNDE.duplicate()
	_funde.shuffle()
	_baeume_setzen()
	sag("Unter einem Baum liegt ein Schatz! Tipp auf einen Baum, dann gräbt Max dort.")

func _baeume_setzen() -> void:
	baeume = {}
	var orte: Array = felder().keys()
	orte.shuffle()
	for k in orte:
		# Kein Baum genau vor einem anderen, sonst verdeckt er ihn
		if baeume.size() < roundi(breit * tief * DICHTE) and not baeume.has(k + Vector2i.ONE) and not baeume.has(k - Vector2i.ONE):
			baeume[k] = ARTEN.pick_random()

func vorbild() -> void:
	_baeume_setzen()
	schatz = baeume.keys().pick_random()

static func nah(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))

func farben() -> Array:
	return [[SIGNAL[1][1], "Blau: weit weg"], [SIGNAL[2][1], "Orange: höchstens 3 Felder"], [SIGNAL[3][1], "Rot: gleich nebenan"]]

func tippe(k: Vector2i) -> void:
	if gefunden:
		return
	if not baeume.has(k) and baeume.has(k + Vector2i.ONE):   # auf die Krone getippt: der Baum steht ein Feld weiter vorn
		k += Vector2i.ONE
	if not baeume.has(k):
		sag("Dort ist nur Wiese. Der Schatz liegt unter einem Baum.")
		return
	if gegraben.has(k):
		sag("Hier hat Max schon gegraben. " + String(SIGNAL[gegraben[k]][0]))
		return
	if schatz == null:
		var weit: Array = baeume.keys().filter(func(b): return nah(b, k) >= 3)
		schatz = (weit if not weit.is_empty() else baeume.keys().filter(func(b): return b != k)).pick_random()
	if k == schatz:
		gefunden = true
		sag("🗝 Gefunden! In der Truhe sind Samen von alten Gemüsesorten.")
		geschafft()
		return
	var d: int = nah(k, schatz)
	gegraben[k] = 3 if d <= 1 else (2 if d <= 3 else 1)
	if _funde.is_empty():
		_funde = FUNDE.duplicate()
		_funde.shuffle()
	falsch("%s\n🔍 %s" % [_funde.pop_back(), SIGNAL[gegraben[k]][0]])

func kopf() -> String:
	return "⛏ Gegraben: %d" % gegraben.size() if not gegraben.is_empty() else ""

func speichern() -> Dictionary:
	return {"k": [kachel.x, kachel.y], "d": baeume.keys().map(func(o): return [o.x, o.y, baeume[o]]), "s": [schatz.x, schatz.y]}

func laden(d: Dictionary) -> void:
	super(d)
	baeume = {}
	for e in d["d"]:
		baeume[Vector2i(int(e[0]), int(e[1]))] = String(e[2])
	schatz = Vector2i(int(d["s"][0]), int(d["s"][1]))

func _draw() -> void:
	wiese()
	gitter()
	var orte: Array = baeume.keys()
	orte.sort_custom(func(a, b): return a.x + a.y < b.x + b.y)
	for k in orte:
		var p: Vector2 = punkt(Vector2(k) + Vector2(0.5, 0.5))
		ding(baeume[k], p + Vector2(0, 10), 74.0)
		if gegraben.has(k):
			ding("loch", p + Vector2(0, 24), 40.0)
		if schatz == k and not spiel:
			ding("beet", p + Vector2(0, 34), 56.0)
	for k in gegraben:   # Zeichen vor allen Baeumen
		_zeichen(punkt(Vector2(k) + Vector2(0.5, 0.5)) + Vector2(0, -34), int(gegraben[k]))
	if spiel and gefunden:
		ding("truhe", punkt(Vector2(schatz) + Vector2(0.5, 0.5)) + Vector2(0, 32), 60.0)

func _zeichen(p: Vector2, n: int) -> void:
	draw_circle(p, 17.0, Color.WHITE)
	draw_circle(p, 15.0, SIGNAL[n][1])
	for i in n:
		draw_circle(p + Vector2((i - (n - 1) / 2.0) * 8.5, 0), 3.2, Color.WHITE)
