extends RefCounted
# Fertige Orte aus den Spielen (Lieblingsplatz, Weide, Koppel, Bienenweide, Deich ...) in "Stadt planen" verschieben
# (Wunsch des Nutzers 27.12.2026). Deich und Angler bleiben am Fluss, der Kroetenzaun an einer Strasse.
# Ein Ort hat eine Kennung: "platz", "weide:<nr>" oder den Namen des Spiels.

const NAMEN := {"platz": "Dein Lieblingsplatz", "weide": "Kuhweide", "deich": "Schafe am Deich", "koppel": "Pferdekoppel",
	"huehner": "Hühner im Obstgarten", "bienen": "Bienenweide", "kroeten": "Krötenzaun", "schatz": "Schatzwiese", "angeln": "Angelplatz"}
const FEST := {"deich": "Der Deich gehört an den Fluss: Zieh ihn am Ufer entlang.", "angeln": "Der Angler braucht das Ufer: Zieh ihn am Fluss entlang.", "kroeten": "Der Krötenzaun gehört an ein gerades Stück Straße mit Wiese daneben."}
const SUCHE := 3   # Deich, Angler und Kroetenzaun rasten so viele Kacheln rundherum ein

var auf              # Auftraege.gd
var zieht := ""      # diesen Ort zieht Max gerade
var _zu: Dictionary = {}
var _letzt := Vector2i(-9999, -9999)
var _neu: Dictionary = {}   # neuer Spielstand des Orts, leer = dort geht es nicht

func _init(a) -> void:
	auf = a

# Kacheln, die ein fertiger, auf 55 % geschrumpfter Ort wirklich bedeckt
static func schrumpf(l: Array, mitte: Vector2, mass: float) -> Array:
	var f := {}
	for k in l:
		var a: Vector2 = mitte + (Vector2(k) - mitte) * mass + Vector2(0.05, 0.05)
		var b: Vector2 = mitte + (Vector2(k) + Vector2.ONE - mitte) * mass - Vector2(0.05, 0.05)
		for x in range(floori(a.x), floori(b.x) + 1):
			for y in range(floori(a.y), floori(b.y) + 1):
				f[Vector2i(x, y)] = true
	return f.keys()

# Kacheln, deren Mitte wirklich im geschrumpften Ort liegt: Nur dort geht kein Weg, davor reicht er bis an den Zaun
static func mitten(l: Array, mitte: Vector2, mass: float) -> Array:
	return schrumpf(l, mitte, mass).filter(func(k): return l.has(Vector2i((mitte + (Vector2(k) + Vector2(0.5, 0.5) - mitte) / mass).floor())))

static func weide_kacheln(w: Dictionary) -> Array:
	var a := Vector2(1e9, 1e9)
	var b := -a
	for p in w["p"]:
		a = a.min(Vector2(p[0], p[1]))
		b = b.max(Vector2(p[0], p[1]))
	return schrumpf(w["g"].map(func(k): return Vector2i(int(k[0]), int(k[1]))), (a + b) / 2.0, auf_mass())

static func auf_mass() -> float:
	return 0.55   # wie KLEIN in Weidezaun.gd, Lieblingsplatz.gd und KartenSpiel.gd

static func platz_kacheln(k: Vector2i, breit: int, tief: int) -> Array:
	var l: Array = []
	for x in breit:
		for y in tief:
			l.append(k + Vector2i(x, y))
	return schrumpf(l, Vector2(k) + Vector2(breit, tief) / 2.0, auf_mass())

func alle() -> Array:
	var l: Array = []
	if auf.platz.has("k") and auf._platz_bild != null and is_instance_valid(auf._platz_bild):
		l.append("platz")
	for i in mini(auf.weiden.size(), auf._weiden_bild.size()):
		if is_instance_valid(auf._weiden_bild[i]):
			l.append("weide:%d" % i)
	for id in auf.bauten:
		if auf._bauten_bild.has(id) and is_instance_valid(auf._bauten_bild[id]):
			l.append(id)
	return l

func bild(ort: String) -> Node2D:
	if ort == "platz":
		return auf._platz_bild
	if ort.begins_with("weide:"):
		return auf._weiden_bild[int(ort.get_slice(":", 1))]
	return auf._bauten_bild[ort]

func daten(ort: String) -> Dictionary:
	if ort == "platz":
		return auf.platz
	if ort.begins_with("weide:"):
		return auf.weiden[int(ort.get_slice(":", 1))]
	return auf.bauten[ort]

func _setze_daten(ort: String, d: Dictionary) -> void:
	if ort == "platz":
		auf.platz = d
	elif ort.begins_with("weide:"):
		auf.weiden[int(ort.get_slice(":", 1))] = d
	else:
		auf.bauten[ort] = d

func name_von(ort: String) -> String:
	return NAMEN[ort.get_slice(":", 0)]

func zeichen(ort: String) -> String:
	return auf.KLEIN["zaun" if ort.begins_with("weide:") else ort][1]

func kacheln(ort: String) -> Array:
	var d: Dictionary = daten(ort)
	if ort == "platz":
		return platz_kacheln(Vector2i(int(d["k"][0]), int(d["k"][1])), auf.KartePlatz.BREIT, auf.KartePlatz.TIEF)
	if ort.begins_with("weide:"):
		return weide_kacheln(d)
	return bild(ort).kacheln()

# Wo auch Wege und Radwege nicht hin duerfen: Kachel -> true, wenn der Weg daneben bis unter den Ort laufen soll
func kern() -> Dictionary:
	var f := {}
	for ort in alle():
		var d: Dictionary = daten(ort)
		var l: Array = []
		var m := Vector2.ZERO
		if ort == "platz":
			var k := Vector2i(int(d["k"][0]), int(d["k"][1]))
			for x in auf.KartePlatz.BREIT:
				for y in auf.KartePlatz.TIEF:
					l.append(k + Vector2i(x, y))
			m = Vector2(k) + Vector2(auf.KartePlatz.BREIT, auf.KartePlatz.TIEF) / 2.0
		elif ort.begins_with("weide:"):
			var a := Vector2(1e9, 1e9)
			var b := -a
			for p in d["p"]:
				a = a.min(Vector2(p[0], p[1]))
				b = b.max(Vector2(p[0], p[1]))
			l = d["g"].map(func(k): return Vector2i(int(k[0]), int(k[1])))
			m = (a + b) / 2.0
		elif bild(ort).klein():
			l = bild(ort)._grund()
			m = bild(ort).mitte()
		else:
			for k in kacheln(ort):
				f[k] = false
			continue
		for k in mitten(l, m, auf_mass()):
			f[k] = true
	return f

# Welcher Ort liegt unter dieser Kachel? "" = keiner. Baeume und Tiere sind hoch, darum zaehlt auch die Kachel davor.
func unter(k: Vector2i) -> String:
	for d in [Vector2i.ZERO, Vector2i(1, 1)]:
		for ort in alle():
			if kacheln(ort).has(k + d):
				return ort
	return ""

func flaeche(ort: String, weg: Vector2i = Vector2i.ZERO) -> Rect2i:
	var l: Array = kacheln(ort)
	var r := Rect2i(l[0], Vector2i.ONE)
	for k in l:
		r = r.merge(Rect2i(k, Vector2i.ONE))
	return Rect2i(r.position + weg, r.size)

# --- Ziehen ---
func greife(ort: String) -> void:
	zieht = ort
	_letzt = Vector2i(-9999, -9999)
	_neu = {}
	_sperren(ort)

func _sperren(ort: String) -> void:
	_zu = auf.map._belegte_kacheln()
	for o in alle():
		if o != ort:
			for k in kacheln(o):
				_zu[k] = true

# Es liegt jetzt etwas auf dem Ort: Er zieht auf den naechsten freien Platz, verloren geht er nie
# (Wunsch des Nutzers 28.12.2026). false = nirgends Platz, dann bleibt er, wo er ist
func ausweichen(ort: String) -> bool:
	_sperren(ort)
	var neu: Dictionary = {}
	if FEST.has(ort):
		var z = auf.SPIELE[ort].new()
		z.welt = auf.map._welt
		z.laden(daten(ort))
		if z.suche(_zu):
			neu = z.speichern()
		z.free()
	else:
		for r in range(1, 26):
			for x in range(-r, r + 1):
				for y in range(-r, r + 1):
					if neu.is_empty() and maxi(absi(x), absi(y)) == r:
						neu = _pruefe(ort, Vector2i(x, y))
			if not neu.is_empty():
				break
	if neu.is_empty():
		return false
	_setze_daten(ort, neu)
	bild(ort).zeige(neu)
	bild(ort).queue_redraw()
	auf._orte_zeit = 0
	if auf.map._ki != null:   # nie still verschwinden (Wunsch des Nutzers 29.12.2026)
		auf.map._ki.wichtig("Umgezogen: %s. Dort wurde etwas gebaut, darum steht der Ort jetzt ein Stück weiter." % name_von(ort), "📍 Zeig mir den Ort", zeig.bind(ort))
	return true

# Karte zu diesem Ort schieben
func zeig(ort: String) -> void:
	if ort in alle():
		auf.map._center_on(bild(ort).position)
		auf.map._layout()

# Liegt genau diese Kachel auf einem fertigen Ort?
func belegt(k: Vector2i) -> bool:
	return alle().any(func(o): return kacheln(o).has(k))

func _verschoben(d: Dictionary, weg: Vector2i) -> Dictionary:
	var n: Dictionary = d.duplicate(true)
	var um := func(p): return [int(p[0]) + weg.x, int(p[1]) + weg.y]
	if n.has("g") and n.has("p"):   # Weide: alles zaehlt in Kacheln der Karte
		for teil in ["g", "p", "s"]:
			n[teil] = (n.get(teil, []) as Array).map(um)
		n["t"] = um.call(n["t"])
	else:
		n["k"] = um.call(n["k"])
	return n

func _pruefe(ort: String, weg: Vector2i) -> Dictionary:
	var welt = auf.map._welt
	if not FEST.has(ort):
		for k in kacheln(ort):
			var t: Vector2i = k + weg
			if _zu.has(t) or not welt.kachel_gueltig(t) or not welt.flaeche_frei(t, 1):
				return {}
		var d: Dictionary = _verschoben(daten(ort), weg)
		return d
	var z = auf.SPIELE[ort].new()
	z.welt = welt
	z.laden(daten(ort))
	var von: Vector2i = z.kachel + weg
	var orte: Array = []
	for x in range(-SUCHE, SUCHE + 1):
		for y in range(-SUCHE, SUCHE + 1):
			orte.append(Vector2i(x, y))
	orte.sort_custom(func(a, b): return a.length_squared() < b.length_squared())
	var neu: Dictionary = {}
	for o in orte:
		if z.umziehen(von + o, _zu):
			neu = z.speichern()
			break
	z.free()
	return neu

# Der Ort folgt dem Finger, rot = dort geht es nicht
func folge(weg: Vector2i) -> bool:
	if weg == _letzt:
		return not _neu.is_empty()
	_letzt = weg
	var b: Node2D = bild(zieht)
	_neu = daten(zieht) if weg == Vector2i.ZERO else _pruefe(zieht, weg)
	b.zeige(_neu if not _neu.is_empty() else daten(zieht))
	if _neu.is_empty():
		b.position += auf.map._welt.iso(Vector2(weg)) - auf.map._welt.iso(Vector2.ZERO)
	b.modulate = Color(1, 1, 1, 0.7) if not _neu.is_empty() else Color(1, 0.45, 0.4, 0.6)
	b.queue_redraw()
	return not _neu.is_empty()

# Losgelassen: Satz fuer Max
func setze(weg: Vector2i) -> String:
	var ok: bool = folge(weg)
	var ort: String = zieht
	if ok:
		_setze_daten(ort, _neu.duplicate(true))
	zieht = ""
	var b: Node2D = bild(ort)
	b.modulate = Color.WHITE
	b.zeige(daten(ort))
	b.queue_redraw()
	if ok:
		return "" if weg == Vector2i.ZERO else "%s steht jetzt hier. Zum Speichern unten „Fertig“." % name_von(ort)
	return FEST.get(ort, "Dort ist kein Platz.")

# Max nimmt einen fertigen Ort ganz weg (Wunsch des Nutzers 29.12.2026)
func entferne(ort: String) -> void:
	if not ort in alle():
		return
	var s: Dictionary = stand()
	if ort == "platz":
		s["platz"] = {}
	elif ort.begins_with("weide:"):
		s["weiden"].remove_at(int(ort.get_slice(":", 1)))
		s["entfernt"]["zaun"] = maxi(0, int(auf.runden.get("zaun", 0)) - s["weiden"].size())
	else:
		s["bauten"].erase(ort)
		s["entfernt"][ort] = 1
	stelle(s)

# --- Fuer "Zurueck" im Planen ---
func stand() -> Dictionary:
	return {"platz": auf.platz.duplicate(true), "weiden": auf.weiden.duplicate(true), "bauten": auf.bauten.duplicate(true), "entfernt": auf.entfernt.duplicate()}

func stelle(s: Dictionary) -> void:
	if s == stand():
		return
	auf.platz = s["platz"].duplicate(true)
	auf.weiden = s["weiden"].duplicate(true)
	auf.bauten = s["bauten"].duplicate(true)
	auf.entfernt = s["entfernt"].duplicate()
	if auf._platz_bild != null and is_instance_valid(auf._platz_bild):
		auf._platz_bild.queue_free()
	auf._platz_bild = null
	for id in auf._bauten_bild.keys():
		auf._weg_mit_bild(id)
	auf._weiden_neu()
	auf._platz_zeit = 0
	auf._bauten_zeit = 0
	auf._orte_zeit = 0
	auf._orte_merken()   # die uebrigen Orte gleich wieder zeigen, sonst sind sie kurz weg
