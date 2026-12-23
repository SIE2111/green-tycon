extends Node2D
# Auftrag "Bau deinen Lieblingsplatz" (Wunsch des Nutzers 23.12.2026): direkt auf der Karte, wie beim Weidezaun.
# Max stellt Baenke, Tisch, Baum, Blumen und Muelleimer auf die Kacheln einer freien Wiese. Passt alles, bleibt
# sein Platz stehen, etwas kleiner, damit er zu Haeusern und Menschen passt. Dieselbe Datei zeichnet beides.

const BREIT := 6             # Kacheln der Wiese
const TIEF := 5
const KLEIN := 0.55          # fertiger Platz im Massstab der Stadt
const GROESSE := 0.55        # ein Ding: Anteil der Kachelbreite
# Kennung: [Name, so viele braucht es, so viele gehen hoechstens, Bild (sobald da, docs/deko_bogen.md)]
const DINGE := {
	"bank": ["Bank", 2, 2, "bank"],
	"tisch": ["Tisch", 1, 1, "gartentisch"],
	"baum": ["Baum", 1, 3, "baum_laub"],
	"blume": ["Blumen", 2, 6, "beet_tulpen"],
	"eimer": ["Mülleimer", 1, 1, "muelleimer"],
}

var welt = null
var kachel := Vector2i.ZERO  # linke obere Kachel der Wiese
var spiel := true            # false: fertiger Platz, nur Schmuck
var fertig: Callable         # wenn der Platz passt
var fehler: Callable         # "Fertig" gedrueckt, aber es passt nicht (kostet Zeit)
var melde: Callable          # Satz in der Leiste
var teich: Dictionary = {}
var dinge: Dictionary = {}   # Kachel in der Wiese -> Kennung
var hand := "bank"

func neu() -> void:
	dinge = {}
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
	return {"k": [kachel.x, kachel.y], "d": dinge.keys().map(func(o): return [o.x, o.y, dinge[o]]), "t": [ecke.x, ecke.y]}

func leeren() -> void:
	dinge = {}
	queue_redraw()
	_sag("")

func anzahl(art: String) -> int:
	return dinge.values().count(art)

func _sag(t: String) -> void:
	if melde.is_valid():
		melde.call(t)

# Antippen stellt das Gewaehlte hin, nochmal Antippen nimmt es wieder weg
func tippe(k: Vector2i) -> void:
	var satz := ""
	if dinge.has(k):
		dinge.erase(k)
	elif teich.has(k):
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
	return ""

func pruefen() -> void:
	var m: String = mangel()
	if m != "":
		_sag(m)
		if fehler.is_valid():
			fehler.call()
		return
	if fertig.is_valid():
		fertig.call()

# Ein Ding mit dem Fusspunkt p, breit = Breite eines Feldes
static func ding(c: CanvasItem, art: String, p: Vector2, breit: float) -> void:
	var pfad := "res://assets/landschaft/%s.png" % DINGE[art][3]
	if ResourceLoader.exists(pfad):
		var t: Texture2D = load(pfad)
		var w: float = breit * (1.7 if art == "baum" else 1.0)
		var g := Vector2(w, w * t.get_height() / t.get_width())
		c.draw_texture_rect(t, Rect2(p - Vector2(g.x / 2.0, g.y), g), false)
		return
	var s: float = breit / 48.0
	c.draw_set_transform(p, 0.0, Vector2(s, s))
	var holz := Color(0.55, 0.36, 0.18)
	var dunkel := Color(0.3, 0.2, 0.1)
	match art:
		"bank":
			for x in [-17.0, 14.0]:
				c.draw_rect(Rect2(x, -14, 4, 14), dunkel)
			c.draw_rect(Rect2(-20, -28, 40, 6), holz)
			c.draw_rect(Rect2(-20, -20, 40, 4), holz.darkened(0.15))
			c.draw_rect(Rect2(-21, -15, 42, 7), holz.lightened(0.15))
		"tisch":
			c.draw_rect(Rect2(-3, -20, 6, 20), dunkel)
			c.draw_rect(Rect2(-18, -26, 36, 8), holz.lightened(0.2))
			c.draw_rect(Rect2(-18, -19, 36, 3), dunkel)
			c.draw_rect(Rect2(-5, -33, 8, 7), Color(0.95, 0.95, 0.9))
		"blume":
			c.draw_rect(Rect2(-18, -10, 36, 10), Color(0.4, 0.26, 0.14))
			for i in 5:
				var x: float = -14.0 + i * 7.0
				var h: float = -20.0 - (i % 2) * 5.0
				c.draw_line(Vector2(x, -8), Vector2(x, h), Color(0.25, 0.55, 0.2), 2.0)
				c.draw_circle(Vector2(x, h), 4.5, [Color(0.9, 0.25, 0.25), Color(1.0, 0.85, 0.2), Color(0.85, 0.45, 0.85)][i % 3])
		"eimer":
			c.draw_rect(Rect2(-9, -22, 18, 22), Color(0.36, 0.45, 0.4))
			c.draw_rect(Rect2(-11, -27, 22, 6), Color(0.25, 0.33, 0.3))
			c.draw_line(Vector2(-3, -18), Vector2(-3, -4), Color(0.6, 0.7, 0.64), 2.0)
			c.draw_line(Vector2(3, -18), Vector2(3, -4), Color(0.6, 0.7, 0.64), 2.0)
		"baum":
			c.draw_rect(Rect2(-4, -26, 8, 26), dunkel.lightened(0.1))
			for k in [[Vector2(-13, -36), 15.0], [Vector2(13, -36), 15.0], [Vector2(0, -50), 18.0], [Vector2(0, -34), 16.0]]:
				c.draw_circle(k[0], k[1], Color(0.27, 0.55, 0.24))
			c.draw_circle(Vector2(-5, -52), 8.0, Color(0.4, 0.68, 0.3))
	c.draw_set_transform(Vector2.ZERO)

func _punkt(p: Vector2) -> Vector2:
	return welt.iso(Vector2(kachel) + p) - position

func _flaeche(a: Vector2, b: Vector2) -> PackedVector2Array:
	return PackedVector2Array([_punkt(a), _punkt(Vector2(b.x, a.y)), _punkt(b), _punkt(Vector2(a.x, b.y))])

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	draw_colored_polygon(_flaeche(Vector2(0.1, 0.1), Vector2(BREIT - 0.1, TIEF - 0.1)), Color(0.42, 0.66, 0.28, 0.8))
	for k in teich:
		draw_colored_polygon(_flaeche(Vector2(k), Vector2(k) + Vector2.ONE), Color(0.35, 0.62, 0.8))
	if spiel:   # die Felder, auf die etwas passt
		for x in BREIT + 1:
			draw_line(_punkt(Vector2(x, 0)), _punkt(Vector2(x, TIEF)), Color(1, 1, 1, 0.4), 2.0)
		for y in TIEF + 1:
			draw_line(_punkt(Vector2(0, y)), _punkt(Vector2(BREIT, y)), Color(1, 1, 1, 0.4), 2.0)
	var alle: Array = dinge.keys().map(func(o): return [_punkt(Vector2(o) + Vector2(0.5, 0.5)), dinge[o]])
	alle.sort_custom(func(a, b): return a[0].y < b[0].y)   # von hinten nach vorn
	var breit: float = 128.0 * GROESSE
	for a in alle:
		ding(self, a[1], a[0] + Vector2(0, 10), breit)
