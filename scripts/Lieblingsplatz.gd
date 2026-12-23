extends Node2D
# Auftrag "Bau deinen Lieblingsplatz" (Wunsch des Nutzers 23.12.2026): direkt auf der Karte, wie beim Weidezaun.
# Max stellt Baenke, Tisch, Baum, Blumen und Muelleimer auf die Kacheln einer freien Wiese. Passt alles, bleibt
# sein Platz stehen, etwas kleiner, damit er zu Haeusern und Menschen passt. Dieselbe Datei zeichnet beides.

const Spiel = preload("res://scripts/spiele/KartenSpiel.gd")
const BREIT := 6             # Kacheln der Wiese
const TIEF := 5
const KLEIN := 0.55          # fertiger Platz im Massstab der Stadt
const BEETE := ["beet_tulpen", "beet_rosen", "beet_wildblumen", "beet_sonnenblumen"]
# Kennung: [Name, so viele braucht es, so viele gehen hoechstens, Bild, billigster und teuerster Preis]
const DINGE := {
	"bank": ["Bank", 2, 2, "bank", 30, 45],
	"tisch": ["Tisch", 1, 1, "gartentisch", 40, 60],
	"baum": ["Baum", 1, 3, "baum_laub", 25, 40],
	"blume": ["Blumen", 2, 6, "beet_tulpen", 10, 20],
	"eimer": ["Mülleimer", 1, 1, "muelleimer", 15, 25],
}

var welt = null
var kachel := Vector2i.ZERO  # linke obere Kachel der Wiese
var spiel := true            # false: fertiger Platz, nur Schmuck
var fehler: Callable         # "Fertig" gedrueckt, aber es passt nicht (kostet Zeit)
var melde: Callable          # Satz in der Leiste
var teich: Dictionary = {}
var dinge: Dictionary = {}   # Kachel in der Wiese -> Kennung
var hand := "bank"
# Rechenaufgabe (Wunsch des Nutzers 23.12.2026): Die Stadt gibt ein Budget, jedes Mal andere Preise.
var preis: Dictionary = {}   # Kennung -> Euro
var geld := 0
var frage: Callable          # alles passt: jetzt fragt K.I., wie viel Geld uebrig bleibt
var rechnet := false         # solange laesst sich nichts mehr umstellen
const Drehen = preload("res://scripts/spiele/Drehen.gd")
var drehen = Drehen.new()     # Doppeltipp dreht ein Ding

func neu() -> void:
	dinge = {}
	drehen.leeren()
	for art in DINGE:
		preis[art] = randi_range(int(DINGE[art][4]) / 5, int(DINGE[art][5]) / 5) * 5
	# Reicht fuer alles, was man braucht, und noch etwas mehr. Der Rest ist kleiner als ein Beet, es geht also immer auf.
	geld = randi_range(0, 1) * int(preis["baum"]) + randi_range(1, 3) * int(preis["blume"]) + randi_range(0, int(preis["blume"]) / 5 - 1) * 5
	for art in DINGE:
		geld += int(DINGE[art][1]) * int(preis[art])
	teich = {}
	var k := Vector2i([0, BREIT - 2].pick_random(), [0, TIEF - 2].pick_random())
	for x in 2:
		for y in 2:
			teich[k + Vector2i(x, y)] = true
	position = welt.iso(Vector2(kachel) + Vector2(BREIT, TIEF) / 2.0)
	queue_redraw()
	_sag("")

# Fertiger Platz aus dem Spielstand: {"k": Kachel, "d": [[x, y, Kennung]], "t": Teich-Ecke}
func zeige(d: Dictionary) -> void:
	spiel = false
	kachel = Vector2i(int(d["k"][0]), int(d["k"][1]))
	var alt: bool = not d.has("t")   # alter Stand: Spielfeld 10 x 6 auf 5 x 4 Kacheln
	dinge = {}
	for e in d["d"]:
		var o := Vector2(e[0], e[1])
		if alt:
			o = (o + Vector2(0.5, 0.5)) * Vector2(0.5, 4.0 / 6.0) - Vector2(0.5, 0.5)
		dinge[o] = String(e[2])
	for e in d.get("r", []):
		drehen.lage[Vector2i(int(e[0]), int(e[1]))] = int(e[2])
	teich = {}
	if not alt:
		for x in 2:
			for y in 2:
				teich[Vector2i(int(d["t"][0]) + x, int(d["t"][1]) + y)] = true
	position = welt.iso(Vector2(kachel) + Vector2(BREIT, TIEF) / 2.0)
	scale = Vector2(KLEIN, KLEIN)

func speichern() -> Dictionary:
	var ecke := Vector2i(BREIT, TIEF)
	for k in teich:
		ecke = Vector2i(mini(ecke.x, k.x), mini(ecke.y, k.y))
	return {"k": [kachel.x, kachel.y], "d": dinge.keys().map(func(o): return [o.x, o.y, dinge[o]]), "t": [ecke.x, ecke.y], "r": drehen.speichern()}

func leeren() -> void:
	dinge = {}
	drehen.leeren()
	queue_redraw()
	_sag("")

func anzahl(art: String) -> int:
	return dinge.values().count(art)

func _sag(t: String) -> void:
	if melde.is_valid():
		melde.call(t)

func kosten() -> int:
	var s := 0
	for art in dinge.values():
		s += int(preis[art])
	return s

# Antippen stellt das Gewaehlte hin, nochmal Antippen nimmt es wieder weg, Doppeltipp dreht es
func tippe(k: Vector2i) -> void:
	if rechnet:
		return
	var satz := ""
	if drehen.tipp(self, k, dinge.has(k), bild_von(dinge[k], Vector2(k)) if dinge.has(k) else "", func():
			dinge.erase(k)
			queue_redraw()
			_sag("")):
		queue_redraw()
		return
	if teich.has(k):
		satz = "Im Teich geht das nicht."
	elif anzahl(hand) >= int(DINGE[hand][2]):
		satz = "Davon hast du genug: %s." % DINGE[hand][0]
	else:
		dinge[k] = hand
	queue_redraw()
	_sag(satz)

func _orte(art: String) -> Array:
	return dinge.keys().filter(func(k): return dinge[k] == art)

func _nah(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))

# "" = alles passt, sonst was noch fehlt
func mangel() -> String:
	for art in DINGE:
		var fehlt: int = int(DINGE[art][1]) - anzahl(art)
		if fehlt > 0:
			return "Es fehlt noch: %d × %s." % [fehlt, DINGE[art][0]]
	var t: Vector2i = _orte("tisch")[0]
	if _orte("bank").any(func(b): return absi(b.x - t.x) + absi(b.y - t.y) != 1):
		return "Beide Bänke gehören direkt an den Tisch."
	if not _orte("baum").any(func(b): return _nah(b, t) <= 2):
		return "Am Tisch ist es heiß. Stell einen Baum nah dazu, er gibt Schatten."
	if _nah(_orte("eimer")[0], t) < 2:
		return "Der Mülleimer steht zu nah am Tisch, da kommen die Wespen."
	if _orte("blume").any(func(b): return _orte("baum").any(func(a): return absi(a.x - b.x) + absi(a.y - b.y) == 1)):
		return "Blumen brauchen Sonne. Stell sie nicht direkt neben einen Baum."
	if kosten() > geld:
		return "Das ist zu teuer, du hast nur %d €. Rechne nach und nimm etwas weg." % geld
	if geld - kosten() >= int(preis["blume"]) and anzahl("blume") < int(DINGE["blume"][2]):
		return "Dein Geld reicht noch für ein Blumenbeet. Die Bienen freuen sich!"
	return ""

func pruefen() -> void:
	var m: String = mangel()
	if m != "":
		_sag(m)
		if fehler.is_valid():
			fehler.call()
		return
	rechnet = true
	frage.call()

# Geladene Bilder merken: Wird ein Bild nur in _draw geladen, vergisst Godot es gleich wieder (weisse Flaeche).
static var _bilder: Dictionary = {}

# Bild auf einer Flaeche von g x g Kacheln: Die Raute im Bild ist so breit wie die Flaeche
func _bild(id: String, unten: Vector2, g: float, lage: int = 0) -> void:
	if lage >= 2 and Drehen.hinten(id) != "":
		id += "_hinten"
		if not _bilder.has(id):
			_bilder[id] = load(Drehen.hinten(id.trim_suffix("_hinten")))
	if not _bilder.has(id):
		_bilder[id] = load("res://assets/landschaft/%s.png" % id)
	var t: Texture2D = _bilder[id]
	var b: float = 128.0 * g
	var gr := Vector2(b, b * t.get_height() / t.get_width())
	draw_set_transform(unten, 0.0, Vector2(-1.0 if lage % 2 == 1 else 1.0, 1.0))
	draw_texture_rect(t, Rect2(Vector2(-gr.x / 2.0, -gr.y), gr), false)
	draw_set_transform(Vector2.ZERO)

static func bild_von(art: String, k: Vector2) -> String:
	return BEETE[posmod(int(k.x) * 3 + int(k.y), BEETE.size())] if art == "blume" else String(DINGE[art][3])

func _punkt(p: Vector2) -> Vector2:
	return welt.iso(Vector2(kachel) + p) - position

func _flaeche(a: Vector2, b: Vector2) -> PackedVector2Array:
	return PackedVector2Array([_punkt(a), _punkt(Vector2(b.x, a.y)), _punkt(b), _punkt(Vector2(a.x, b.y))])

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	draw_colored_polygon(_flaeche(Vector2(0.1, 0.1), Vector2(BREIT - 0.1, TIEF - 0.1)), Color(0.42, 0.66, 0.28, 0.8))
	if spiel:   # die Felder, auf die etwas passt
		for x in BREIT + 1:
			draw_line(_punkt(Vector2(x, 0)), _punkt(Vector2(x, TIEF)), Color(1, 1, 1, 0.4), 2.0)
		for y in TIEF + 1:
			draw_line(_punkt(Vector2(0, y)), _punkt(Vector2(BREIT, y)), Color(1, 1, 1, 0.4), 2.0)
	var alle: Array = dinge.keys().map(func(o): return [_punkt(Vector2(o) + Vector2.ONE), bild_von(dinge[o], Vector2(o)), 1.0, int(drehen.lage.get(o, 0))])
	if not teich.is_empty():
		var ecke := Vector2(BREIT, TIEF)
		for k in teich:
			ecke = Vector2(minf(ecke.x, k.x), minf(ecke.y, k.y))
		alle.append([_punkt(ecke + Vector2(2, 2)), "teich", 2.0, 0])
	alle.sort_custom(func(a, b): return a[0].y - 64.0 * (a[2] - 1.0) < b[0].y - 64.0 * (b[2] - 1.0))   # von hinten nach vorn
	for a in alle:
		_bild(a[1], a[0], a[2], a[3])
