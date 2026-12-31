extends RefCounted
# Huegel und Steine (Wunsch des Nutzers 31.12.2026): Sie liegen von Anfang an auf freien Wiesen. Will Max dort bauen,
# ebnet ein Bagger sie zuerst ein ("planieren"), das kostet Geld und dauert ein paar Tage. Die Erde bleibt und wird
# fuer den naechsten Huegel genommen. Wer Huegel stehen laesst, macht die Leute etwas froher; ein Weingarten am Hang traegt mehr.
# In "Stadt planen" setzt, verschiebt und entfernt man sie. Zeichnen: Huegel.gd, Bagger: FlussBau.gd (schritt 4).

const IDS := ["huegel", "steine"]
const TAGE := {"huegel": 5.0, "steine": 2.0}
const PLANIEREN := {"huegel": 300.0, "steine": 100.0}   # je Kachel
const SETZEN := 200.0       # neuer Huegel je Kachel, vorhandene Erde zaehlt mit
const STEINE_WEG := 50.0    # Steine verschieben
const FREUDE_JE := 0.25     # Zufriedenheit je Huegel
const FREUDE_MAX := 2.0
const HANG := 1.2           # Weingarten neben einem Huegel
const HUEGEL := [4, 3, 2, 3, 2, 4, 3, 2, 2, 3]
const NAH := 5              # so viele davon nah an der Stadt
const STEINGRUPPEN := 14

var map
var arbeiten: Array = []    # {"id", "k": [x, y], "g", "rest", "danach": [Gebaeude, Groesse, x, y] oder []}
var erde := 0               # Kacheln Erde vom Planieren, noch nicht verbraucht
var _bilder: Dictionary = {}   # Kachel -> Bagger

func _init(m) -> void:
	map = m

func speichern() -> Dictionary:
	return {"arbeiten": arbeiten, "erde": erde}

func laden(d: Dictionary) -> void:
	arbeiten = d.get("arbeiten", [])
	erde = int(d.get("erde", 0))

func name_von(id: String) -> String:
	return map.tr("Hügel") if id == "huegel" else map.tr("Steine")

# ---- Von Anfang an verteilen ----
func anlegen() -> void:
	var w = map._welt
	if w.SIM or map._ki_gesagt.has("gelaende") or map._plan_mode or map._spiel_an() or w.badesee == null and not map._ki_gesagt.has("badesee"):
		return   # erst der Badesee, der braucht viel Platz
	map._ki_gesagt["gelaende"] = 1
	var zu: Dictionary = map._belegte_kacheln()
	var z := RandomNumberGenerator.new()
	z.randomize()
	var f: Rect2i = w.SPIELFELD
	var felder: Array = []
	for x in range(f.position.x + 1, f.end.x - 5):
		for y in range(f.position.y + 1, f.end.y - 5):
			felder.append(Vector2i(x, y))
	for i in range(felder.size() - 1, 0, -1):   # mischen
		var j: int = z.randi() % (i + 1)
		var t = felder[i]
		felder[i] = felder[j]
		felder[j] = t
	var gesetzt: Array = []
	var nr := 0
	var nah := Rect2i(w.N / 2 - 34, w.N / 2 - 34, 68, 68)   # die ersten sieht man gleich von der Stadt aus
	for k in felder.filter(func(a): return nah.has_point(a)) + felder:   # nicht zu dicht beisammen, sonst bleibt keine Wiese zum Bauen
		if nr >= HUEGEL.size():
			break
		if nr >= NAH and nah.has_point(k):
			continue
		if gesetzt.all(func(a): return (a - k).length() >= 11.0) and _leer(k, HUEGEL[nr], zu, 1):
			w.land.append(["huegel", k, HUEGEL[nr]])
			gesetzt.append(k)
			nr += 1
	nr = 0
	gesetzt = []
	for k in felder:
		if nr >= STEINGRUPPEN:
			break
		if gesetzt.all(func(a): return (a - k).length() >= 7.0) and _leer(k, 1, zu, 0):
			w.land.append(["steine", k, 1])
			gesetzt.append(k)
			nr += 1
	w.baue_landschaft()
	w.setze_randbaeume(map._year())
	w.speichern()

func _leer(k: Vector2i, g: int, zu: Dictionary, rand: int) -> bool:
	var w = map._welt
	for x in range(-rand, g + rand):
		for y in range(-rand, g + rand):
			var t := k + Vector2i(x, y)
			if zu.has(t) or w.orte_zu.has(t) or w.radwege.has(t) or w.bach.has(t) or w._gleis_zu.has(t) or w.reserviert.has(t) or w.am_bergfuss(t) or w.land_index_bei(t) >= 0 or w.zu_nah_am_wasser(t) or not w.flaeche_frei(t, 1):
				return false
	return w.flaeche_frei(k, g)

# ---- Was bringt es? ----
func freude() -> float:
	return minf(FREUDE_MAX, FREUDE_JE * map._welt.land.filter(func(l): return str(l[0]) == "huegel").size())

func am_hang(o: Dictionary) -> bool:
	if o["type"] != "weingarten" or not o.has("kachel"):
		return false
	var feld := Rect2i(o["kachel"], Vector2i(int(o["groesse"]), map._tiefe(o))).grow(1)
	return map._welt.land.any(func(l): return str(l[0]) == "huegel" and feld.intersects(Rect2i(l[1], Vector2i.ONE * int(l[2]))))

# ---- Planieren ----
func _index(k: Vector2i) -> int:
	for i in map._welt.land.size():
		var l: Array = map._welt.land[i]
		if str(l[0]) in IDS and l[1] == k:
			return i
	return -1

func laeuft_bei(k: Vector2i) -> bool:
	return arbeiten.any(func(a): return Vector2i(int(a["k"][0]), int(a["k"][1])) == k)

# Huegel und Steine in dieser Flaeche: [Art, Kachel, Groesse]
func im_feld(k: Vector2i, b: int, t: int = 0) -> Array:
	var feld := Rect2i(k, Vector2i(b, t if t > 0 else b))
	return map._welt.land.filter(func(l): return str(l[0]) in IDS and feld.intersects(Rect2i(l[1], Vector2i.ONE * int(l[2]))))

func kosten(l: Array) -> float:
	return float(PLANIEREN[str(l[0])]) * int(l[2]) * int(l[2])

# Liegt hier etwas im Weg? Dann gleich fragen, ob der Bagger kommen soll. false = hier ist nichts
func frage(k: Vector2i, b: int, t: int = 0, danach: Array = []) -> bool:
	var da: Array = im_feld(k, b, t)
	if da.is_empty():
		return false
	map._plan_painting = false
	var offen: Array = da.filter(func(l): return not laeuft_bei(l[1]))
	if offen.is_empty():
		map._show_toast("🚜 Hier arbeitet schon der Bagger. Noch %s." % map._tage_text(_laengste(da)))
		return true
	var preis: float = 0.0
	var tage: float = 0.0
	for l in offen:
		preis += kosten(l)
		tage = maxf(tage, TAGE[str(l[0])])
	var was: String = map.tr("Hier ist ein Hügel.") if offen.any(func(l): return str(l[0]) == "huegel") else map.tr("Hier liegen Steine.")
	if not map._money_ok(preis):
		map._show_toast(was + " " + map.tr("Der Bagger kostet %s €.") % map.projekte.punkte(preis))
		map._geld_fehlt(preis)
		return true
	var text: String = was + " " + map.tr("Ein Bagger macht den Boden eben, das heißt planieren. Es dauert %d Tage. Die gute Erde wird aufgehoben.") % int(tage)
	map._confirm_buy(text, "%s €" % map.projekte.punkte(preis), func():
		if not map._pay(preis):
			return
		for l in offen:
			arbeiten.append({"id": str(l[0]), "k": [l[1].x, l[1].y], "g": int(l[2]), "rest": float(TAGE[str(l[0])]), "danach": danach if l == offen[-1] else []})
		map._show_toast("🚜 Der Bagger ist unterwegs.")
		auffrischen()
		map._update_tasks_panel()
		if map.dash != null:
			map.dash.update_dashboard_ui()
		map._save_game(), "Planieren?", "🚜 Ja, planieren")
	return true

func _laengste(da: Array) -> float:
	var t := 0.0
	for a in arbeiten:
		if da.any(func(l): return l[1] == Vector2i(int(a["k"][0]), int(a["k"][1]))):
			t = maxf(t, float(a["rest"]))
	return t

func titel(a: Dictionary) -> String:
	return "🚜 " + map.tr("Planieren") + ": " + name_von(a["id"])

func vor(tage: float) -> void:
	for a in arbeiten.duplicate():
		a["rest"] = float(a["rest"]) - tage
		if float(a["rest"]) > 0.0 or map._plan_mode or map._spiel_an():
			continue
		arbeiten.erase(a)
		var i: int = _index(Vector2i(int(a["k"][0]), int(a["k"][1])))
		if i >= 0:
			map._welt.land_loesche(i)
			if a["id"] == "huegel":
				erde += int(a["g"]) * int(a["g"])
		_fertig(a)

func _fertig(a: Dictionary) -> void:
	auffrischen()
	var satz: String = "🚜 " + map.tr("Fertig planiert: %s. Hier kannst du jetzt bauen.") % name_von(a["id"])
	if a["id"] == "huegel":
		satz += " " + map.tr("Die Erde liegt bereit, dein nächster Hügel wird billiger.")
	var d: Array = a["danach"]
	if d.is_empty() or map._ki == null:
		map._show_toast(satz)
		return
	map._ki.wichtig(satz, "📝 Grund beantragen", func():
		if map.antrag.voll():
			map._show_toast(map.antrag.voll_satz())
			return
		var g: int = int(d[1])
		map.antrag.ort = Vector2i(int(d[2]), int(d[3])) + Vector2i((g - 1) / 2, (g - 1) / 2)
		map.antrag.start(String(d[0]), g))

# Bagger zeigen, der Huegel wird dabei flacher
func auffrischen() -> void:
	var w = map._welt
	if w == null or w._ebene == null or w.SIM:
		return
	var soll := {}
	for a in arbeiten:
		soll[Vector2i(int(a["k"][0]), int(a["k"][1]))] = true
	if soll != w.planiert:
		w.planiert = soll.duplicate()
		w.baue_landschaft()
	for a in arbeiten:
		var k := Vector2i(int(a["k"][0]), int(a["k"][1]))
		var g: int = int(a["g"])
		var fertig: float = clampf(1.0 - float(a["rest"]) / float(TAGE[a["id"]]), 0.0, 1.0)
		soll[k] = true
		if not _bilder.has(k) or not is_instance_valid(_bilder[k]):
			var n: Node2D = load("res://scripts/FlussBau.gd").new()
			n.schritt = 4
			n.steine = a["id"] == "steine"
			n.scale = Vector2(0.8, 0.8)
			n.position = w.iso(Vector2(k) + Vector2(g + 0.35, g * 0.5 - 0.1))
			w._ebene.add_child(n)
			_bilder[k] = n
		_bilder[k].fertig = fertig
		var i: int = _index(k)
		if i >= 0 and i < w._land_knoten.size() and is_instance_valid(w._land_knoten[i]):
			var h = w._land_knoten[i]
			if not h is Sprite2D:
				h.get_child(0).setze_rest(1.0 - fertig * 0.95)
	for k in _bilder.keys():
		if not soll.has(k):
			if is_instance_valid(_bilder[k]):
				_bilder[k].queue_free()
			_bilder.erase(k)

# ---- In "Stadt planen" ----
func setz_preis(id: String, g: int) -> float:
	return SETZEN * maxi(0, g * g - erde) if id == "huegel" else SETZEN / 2.0

func gesetzt(id: String, g: int) -> void:
	if id == "huegel":
		erde = maxi(0, erde - g * g)

func schieb_preis(id: String, g: int) -> float:
	return float(PLANIEREN["huegel"]) * g * g if id == "huegel" else STEINE_WEG
