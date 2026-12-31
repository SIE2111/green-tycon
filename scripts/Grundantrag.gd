extends RefCounted
# Grund beim Buergermeister beantragen (Wunsch des Nutzers 31.12.2026): Max nennt im Rathaus ein Gebaeude oder nur eine Groesse,
# tippt die Stelle auf der Karte an, der Buergermeister prueft fuenf Tage beides, Platz und Gebaeude.
# Bei Ja steht dort ein Jahr lang ein Grundstueck nur fuer Max (Kennung "start_<n>_antrag_<Gebaeude oder frei>"),
# gekauft wird es wie jedes andere. Ab 2020 ist Max selbst Buergermeister, dann entfaellt das Warten.

const TAGE := 5.0
const FRIST := 365.0
const GLEICHZEITIG := 3
const RABATT := 0.8        # mit genanntem Gebaeude 20 % billiger, dafuer nur dafuer
const RUHE_ABSTAND := 2    # Felder zwischen lauten Werken und Haeusern
const WIND := ["wind", "windpark", "riesenwindrad", "hoehenwind", "repowering", "hybridkraftwerk"]
const WIND_ABSTAND := 4
const FLUT_ABSTAND := 3    # so nah am Fluss wird kein Wohnhaus genehmigt
# Industrie und Energie, die niemanden stoert
const LEISE := ["solar", "solardach", "buergersolar", "solarthermie", "solarthermiegross", "solarturm", "agripv", "carport", "speicher", "waermespeicher",
	"smartgrid", "ledstrasse", "energieberatung", "maxlabor", "forschungshalle", "forschungszentrum", "erdwaerme", "handelsfirma", "minirecycling"]

var map
var antraege: Array = []        # {"typ", "g", "k": [x, y], "rest"}
var genehmigt: Dictionary = {}  # Kennung -> {"preis", "rest"}
var wunsch := ""                # Gebaeude aus dem Bauen-Fenster, dafuer will Max gleich ins Rathaus
var ort := Vector2i(-999, -999) # Stelle, die er vorher auf der Karte angetippt hat
var typ := ""                   # gerade wird dafuer (oder nur nach Groesse) eine Stelle gesucht
var g := 2
var _zu: Dictionary = {}
var _tipps: Array = []          # besonders gute Stellen: am Gleis oder neben dem gleichen Gebaeude
var _hell: Node2D = null

func _init(m) -> void:
	map = m

func speichern() -> Dictionary:
	return {"antraege": antraege, "genehmigt": genehmigt}

func laden(d: Dictionary) -> void:
	antraege = d.get("antraege", [])
	genehmigt = d.get("genehmigt", {})

# Fuer welches Gebaeude ist dieser genehmigte Grund? "" = fuer alles
static func fuer(oid: String) -> String:
	return oid.get_slice("_antrag_", 1).trim_prefix("frei") if "_antrag_" in oid else ""

func _name(t: String) -> String:
	return map.tr(String(map.NEW_BUILDINGS[t][0]))

# ---- Der Weg ins Rathaus ----
func hin(t: String, stelle := Vector2i(-999, -999)) -> void:
	wunsch = t
	ort = stelle
	map._katalog_zu()
	map._close_sel()
	map._hinein(["rathaus"])

# Was es im Rathaus dazu gibt
func eintraege(raum) -> Array:
	var l: Array = []
	if wunsch != "" and map.NEW_BUILDINGS.has(wunsch):
		var t: String = wunsch
		l.append(["🗺️ " + map.tr("Grund beantragen für: %s") % _name(t), func(): waehle(raum, t, map._bau_g(t))])
	l.append(["🗺️ Grundstück beantragen", func(): preload("res://scripts/GrundFenster.gd").new().oeffne(map, raum, "")])
	return l

func voll() -> bool:
	return antraege.size() >= GLEICHZEITIG

func voll_satz() -> String:
	return "Ich prüfe schon %d Anträge. Der nächste ist in %s fertig." % [antraege.size(), map.tr(map._tage_text(float(antraege[0]["rest"])))]

# Gebaeude oder Groesse steht fest: hinaus auf die Karte
func waehle(raum, t: String, gross: int) -> void:
	if voll():
		raum._say(voll_satz())
		return
	raum._leave()
	start.call_deferred(t, gross)

func start(t: String, gross: int) -> void:
	typ = t
	g = gross
	wunsch = ""
	_zu = map._belegte_kacheln(true)
	_tipps = _gute_stellen()
	if t in map.BAU_GLEIS and _tipps.is_empty() and ort.x < -900 and not map._blaetter_liste(t).is_empty():   # am Gleis hat die Stadt schon Bahngruende
		map._show_toast("🚆 Am Gleis ist Baugrund schon fertig. Such dir einen aus.")
		map._blaettern_start.call_deferred(t)
		return
	map._plan_oeffne("grund")
	_zeige_tipps()
	if ort.x > -900:   # Max hat die Stelle vorher angetippt
		var k: Vector2i = ecke(ort)
		ort = Vector2i(-999, -999)
		_hin(k)
		map._welt.markiere_flaeche(k, g, geht(k))
		if geht(k):
			tippen(k)
			return
	elif not _tipps.is_empty():
		_hin(_tipps[0])
	var wo: String = "Tippe auf eine freie Wiese. Gelb = geht, Rot = kein Platz. Draußen ist es am billigsten."
	if t in map.BAU_GLEIS:
		wo = "Tippe auf eine Stelle am Gleis, die grünen gehen." if not _tipps.is_empty() else "Tippe auf eine Stelle am großen Gleis oder an deinen Schienen."
	elif not _tipps.is_empty():
		wo = "Grün ist direkt neben deinem: %s. Du kannst auch jede andere freie Wiese antippen." % _name(t)
	map._show_toast("🗺️ %s%dx%d: %s" % [_name(t) + " · " if t != "" else "", g, g, map.tr(wo)])

func _hin(k: Vector2i) -> void:
	map._set_zoom(maxf(map._zoom, 3.0))
	map._center_on(map._welt.iso(Vector2(k) + Vector2(g, g) / 2.0))

# Das Auswaehlen ist vorbei (Fertig gedrueckt oder Antrag gestellt)
func ende() -> void:
	_tipps = []
	if _hell != null and is_instance_valid(_hell):
		_hell.queue_free()
	_hell = null

func _zeige_tipps() -> void:
	if _hell != null and is_instance_valid(_hell):
		_hell.queue_free()
	_hell = Node2D.new()
	_hell.z_index = 29
	map._welt.add_child(_hell)
	for k in _tipps:
		var p := Polygon2D.new()
		p.color = Color(0.3, 1.0, 0.35, 0.42)
		p.polygon = map._welt._flaeche(Vector2(k) + Vector2(0.06, 0.06), Vector2(k) + Vector2(g, g) - Vector2(0.06, 0.06))
		_hell.add_child(p)

# ---- Welche Stelle geht? ----
# Der Grund liegt mittig unter dem Finger; neben gruenen Stellen rastet er ein, Bahnhoefe immer am grossen Gleis
func ecke(k: Vector2i) -> Vector2i:
	var e: Vector2i = k - Vector2i((g - 1) / 2, (g - 1) / 2)
	for t in _tipps:
		if (t - e).length() <= 1.5 or (not typ in map.BAU_GLEIS and Rect2i(t, Vector2i(g, g)).has_point(k)):
			return t
	var fern: bool = map._welt.bahn != null and absi(k.x - map._welt.bahn.fern_spalte()) <= g + 2   # an der Geraden gegenueber
	if typ in map.BAU_GLEIS and map._welt.bahn != null and (fern or absi(k.x - map._welt.bahn.spalte) <= g) and map._welt.bahn.spalte > -900:
		for d in [0, 1, -1, 2, -2, 3, -3] + ([4, -4, 5, -5, 6, -6, 7, -7, 8, -8] if fern else []):   # nur knapp daneben? Dann ein Stueck am Gleis entlang
			var n := Vector2i(map._gleis_grund_x(e.y + d, g, fern), e.y + d)
			if geht(n):
				return n
		if not fern or map._welt.bahn.gleis_lage(true, e.y, g)[0] > -900:
			e.x = map._gleis_grund_x(e.y, g, fern)
	return e

# nach_bagger: Huegel und Steine zaehlen nicht, die laesst Max vorher planieren
func geht(k: Vector2i, nach_bagger := false) -> bool:
	var weg := {}
	if nach_bagger:
		for l in map.gelaende.im_feld(k, g):
			for i in int(l[2]) * int(l[2]):
				weg[(l[1] as Vector2i) + Vector2i(i % int(l[2]), i / int(l[2]))] = true
		if weg.is_empty():
			return false
	if typ in map.BAU_GLEIS:
		if map._am_haupt(k):
			var fern: bool = map._am_fern(k)
			return k.x == map._gleis_grund_x(k.y, g, fern) and map._gleis_frei(k, g) and map._bahnhof_frei(typ, k.y, g, "", fern)
		if not map._am_gleis(k, g):
			return false
	var w = map._welt
	for i in g * g:
		var t := k + Vector2i(i % g, i / g)
		if not w.kachel_gueltig(t) or (_zu.has(t) and not weg.has(t)) or w.radwege.has(t) or map.auftraege.orte.belegt(t):
			return false
	# eigene Schienen duerfen daneben liegen, ausser wo jemand Ruhe braucht
	if not w.flaeche_frei(k, g, g, typ != "" and not map._braucht_ruhe({"type": typ})):
		return false
	return w.vorgarten == null or not w.vorgarten.schulpark().intersects(Rect2i(k, Vector2i(g, g)))

func _gute_stellen() -> Array:
	var l: Array = []
	if typ == "":
		return l
	if typ in map.BAU_GLEIS:
		if map._welt.bahn == null:
			return l
		for k in map._gleis_orte(g):
			if geht(k) and not l.any(func(a): return absi(a.y - k.y) < g + 1):
				l.append(k)
			if l.size() >= 6:
				break
		var mehr := 0
		for k in map._fern_orte(g):   # auch drueben, wo der Kreis draussen vorbeilaeuft
			if mehr < 4 and geht(k) and not l.any(func(a): return a.x == k.x and absi(a.y - k.y) < g + 1):
				l.append(k)
				mehr += 1
		return l
	for o in map.objs:   # direkt neben dem gleichen Gebaeude, z. B. ein zweites Feld
		if o["owner"] != "player" or (o["type"] != typ and String(o.get("bau_t", "")) != typ):
			continue
		var k0: Vector2i = o["kachel"]
		for d in [Vector2i(int(o["groesse"]), 0), Vector2i(-g, 0), Vector2i(0, map._tiefe(o)), Vector2i(0, -g)]:
			if geht(k0 + d) and not l.has(k0 + d):
				l.append(k0 + d)
	return l

# ---- Was sagt der Buergermeister dazu? "" = Ja, sonst der Grund ----
func laut(t: String) -> bool:
	return t in WIND or (map._ist_industrie(t) and not t in LEISE)

# Der Bahnhof steht zwar unter Denkmalschutz, Ruhe braucht dort aber niemand
func _ruhig(o: Dictionary) -> bool:
	return o["id"] != "bahnhof" and map._braucht_ruhe(o)

func _haus_name(o: Dictionary) -> String:   # selbst gebaute heissen sonst wie ihr Grundstueck
	var t: String = String(o.get("bau_t", o["type"])) if o["type"] == "baustelle" else String(o["type"])
	return _name(t) if map.NEW_BUILDINGS.has(t) else map.tr(String(o["name"]))

func _nahe(k: Vector2i, abstand: int, passt: Callable) -> Dictionary:
	var feld := Rect2i(k, Vector2i(g, g)).grow(abstand)
	for o in map.objs:
		if o["type"] != "leer" and feld.intersects(Rect2i(o["kachel"], Vector2i(int(o["groesse"]), map._tiefe(o)))) and passt.call(o):
			return o
	return {}

func einwand(k: Vector2i) -> String:
	if typ == "":
		return ""
	if laut(typ):
		var o: Dictionary = _nahe(k, WIND_ABSTAND if typ in WIND else RUHE_ABSTAND, _ruhig)
		if not o.is_empty():
			return map.tr("Das ist zu nah an: %s. Dort brauchen die Leute Ruhe.") % _haus_name(o)
	if map._braucht_ruhe({"type": typ}):
		var o: Dictionary = _nahe(k, RUHE_ABSTAND, func(x): return x["type"] == "industrie" and float(x["emission"]) > 0.0 or laut(String(x.get("bau_t", x["type"]))))
		if not o.is_empty():
			return map.tr("Gleich daneben ist: %s. Dort ist es zum Wohnen und Lernen zu laut.") % _haus_name(o)
	if map.WOHNPLAETZE.has(typ):
		var nah := Rect2i(k, Vector2i(g, g)).grow(FLUT_ABSTAND)
		for x in range(nah.position.x, nah.end.x):
			for y in range(nah.position.y, nah.end.y):
				if map._welt.boden.get(Vector2i(x, y), "gras") == "wasser":
					return map.tr("Das ist zu nah am Fluss. Bei Hochwasser stünden die Wohnungen unter Wasser.")
	return ""

# Naechste Stelle, die der Buergermeister genehmigt
func _naechste(k: Vector2i) -> Vector2i:
	var alle: Array = []
	for x in range(-24, 25):
		for y in range(-24, 25):
			alle.append(Vector2i(x, y))
	if typ in map.BAU_GLEIS:
		alle = (map._gleis_orte(g) + map._fern_orte(g)).map(func(p): return p - k)
	alle.sort_custom(func(a, b): return a.length_squared() < b.length_squared())
	for d in alle:
		if geht(k + d) and einwand(k + d) == "":
			return k + d
	return Vector2i(-999, -999)

# ---- Antrag stellen ----
func preis(k: Vector2i) -> float:
	return float(map._plot_dict(_kennung(0), "", k, g, g)["price"])

func _kennung(n: int) -> String:
	return "start_%d_antrag_%s" % [n, typ if typ != "" else "frei"]

func tippen(k: Vector2i) -> void:
	if not geht(k) and geht(k, true) and map.gelaende.frage(k, g, 0, [typ, g, k.x, k.y]):
		return
	if not geht(k):
		map._show_toast("Hier ist am Gleis kein Platz: Straße, Wasser, Bahnhof oder ein Haus ist im Weg. Tippe ein Stück weiter auf das Gleis." if typ in map.BAU_GLEIS else "Hier ist kein Platz für %dx%d. Nimm eine Wiese ohne Straße, Wasser oder Haus." % [g, g])
		return
	var was: String = map.tr("Grund %dx%d") % [g, g] + (map.tr(" für: %s") % _name(typ) if typ != "" else "")
	var dazu: String = map.tr("Du darfst dort nur das bauen, dafür kostet der Grund 20 % weniger.") if typ != "" else map.tr("Du darfst dort bauen, was du willst.")
	var wie: String = map.tr("Du bist der Bürgermeister und entscheidest gleich.") if map.buerger.aktiv() else map.tr("Der Bürgermeister prüft den Antrag %d Tage. Sagt er Ja, kannst du den Grund kaufen.") % int(TAGE)
	map._confirm_buy("%s\n%s\n%s" % [was, dazu, wie], "%s €" % map.projekte.punkte(preis(k)), _stelle.bind(k), "Antrag stellen?", "📝 Ja, beantragen")

func _stelle(k: Vector2i) -> void:
	var a := {"typ": typ, "g": g, "k": [k.x, k.y], "rest": TAGE}
	map._set_plan_mode(false)
	if map.buerger.aktiv():
		_entscheide(a)
	else:
		antraege.append(a)
		map._show_toast("📝 Der Antrag ist gestellt. In %d Tagen weißt du Bescheid." % int(TAGE))
		map._update_tasks_panel()
	map._save_game()

func arbeiten() -> Array:   # fuer den Tagesplan
	return antraege.map(func(a): return ["🗺️ " + map.tr("Antrag") + ": " + (_name(a["typ"]) if a["typ"] != "" else map.tr("Grund %dx%d") % [a["g"], a["g"]]), float(a["rest"]), TAGE])

func vor(tage: float) -> void:
	for a in antraege.duplicate():
		a["rest"] = float(a["rest"]) - tage
		if float(a["rest"]) <= 0.0 and not map._plan_mode and not map._spiel_an():
			antraege.erase(a)
			_entscheide(a)
	for oid in genehmigt.keys():
		var o: Dictionary = map._find(oid)
		if o.is_empty() or o["owner"] == "player":
			genehmigt.erase(oid)
			continue
		var e: Dictionary = genehmigt[oid]
		e["rest"] = float(e["rest"]) - tage
		if float(e["rest"]) <= 0.0 and not map._plan_mode and String(map._current.get("id", "")) != oid:
			genehmigt.erase(oid)
			map._obj_entferne(o)
			map._refresh_all()
			map._show_toast("🗺️ Dein reservierter Grund ist abgelaufen. Im Rathaus kannst du ihn neu beantragen.")

func _entscheide(a: Dictionary) -> void:
	var such := [typ, g, _zu]   # vielleicht sucht Max gerade eine andere Stelle
	typ = String(a["typ"])
	g = int(a["g"])
	_zu = map._belegte_kacheln(true)
	var k := Vector2i(int(a["k"][0]), int(a["k"][1]))
	var nein: String = einwand(k)
	if nein == "" and not geht(k):
		nein = map.tr("Dort steht inzwischen etwas anderes.")
	var wer: String = map.tr("Frau Sommer hat geprüft:") if map.buerger.aktiv() else map.tr("Der Bürgermeister hat entschieden:")
	if nein == "":
		var oid: String = _genehmige(k)
		var o: Dictionary = map._find(oid)
		var satz: String = "✅ %s %s" % [wer, map.tr("Ja! %s, %d×%d, kostet %s €. Der Grund ist ein Jahr für dich reserviert.") % [_name(typ) if typ != "" else map.tr("Dein Grund"), g, g, map.projekte.punkte(float(o["price"]))]]
		if map.buerger.aktiv() or map._ki == null:
			map._ansehen(oid)
			map._show_toast(satz)
		else:
			map._ki.wichtig(satz, "📍 Zum Grundstück", map._ansehen.bind(oid))
	else:
		var neu: Vector2i = _naechste(k)
		var t: String = typ
		var gross: int = g
		if map._ki != null:
			if neu.x > -900:
				map._ki.wichtig("❌ %s %s %s" % [wer, map.tr("Nein."), nein + " " + map.tr("Ein Stück weiter wäre es erlaubt.")], "📍 Erlaubte Stelle ansehen", _angebot.bind(t, gross, neu))
			else:
				map._ki.wichtig("❌ %s %s %s" % [wer, map.tr("Nein."), nein], "🗺️ Andere Stelle suchen", start.bind(t, gross))
	typ = such[0]
	g = such[1]
	_zu = such[2]

# Die Stelle, die der Buergermeister selbst vorschlaegt, ist gleich genehmigt
func _angebot(t: String, gross: int, k: Vector2i) -> void:
	typ = t
	g = gross
	_zu = map._belegte_kacheln(true)
	if not geht(k) or einwand(k) != "":
		start(t, gross)
		return
	map._ansehen(_genehmige(k))
	map._save_game()

func _genehmige(k: Vector2i) -> String:
	var oid: String = _kennung(Time.get_ticks_usec())
	var links: int = mini(k.x, map._gleis_x(typ, k.y, map._am_fern(k)) - int(map._gleis_doppel(k.y, g, map._am_fern(k)))) if typ in map.BAU_GLEIS and map._am_haupt(k) else k.x
	map._gleis_raeumen(Vector2i(links, k.y), k.x + g - links, g)   # Tafeln "Zu verkaufen" weichen
	map._plot_anlegen(oid, map.tr("Grund für: %s") % _name(typ) if typ != "" else "Dein genehmigter Grund", k, g, g)
	genehmigt[oid] = {"preis": float(map._find(oid)["price"]), "rest": FRIST}
	if typ != "":
		map._grund_fuer[oid] = typ
	map._welt.baue_landschaft()
	map._welt.speichern()
	map._refresh_all()
	map._layout()
	return oid

# Nach dem Laden: der zugesagte Preis und das Gebaeude gelten weiter
func auffrischen() -> void:
	for o in map.objs:
		var oid: String = String(o["id"])
		if genehmigt.has(oid) and o["owner"] != "player":
			o["price"] = float(genehmigt[oid]["preis"])
		if o["type"] == "leer" and fuer(oid) != "":
			map._grund_fuer[oid] = fuer(oid)

func satz(oid: String) -> String:
	var t: String = fuer(oid)
	var s: String = map.tr("🏛️ Vom Bürgermeister genehmigt. Hier darf nur das stehen: %s.") % _name(t) if map.NEW_BUILDINGS.has(t) else map.tr("🏛️ Vom Bürgermeister genehmigt. Du darfst hier bauen, was du willst.")
	if genehmigt.has(oid):
		s += " " + map.tr("Noch %s für dich reserviert.") % map.tr(map._tage_text(float(genehmigt[oid]["rest"])))
	return s
