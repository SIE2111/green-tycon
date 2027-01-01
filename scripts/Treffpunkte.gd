extends Node2D
# Kindergarten, Schule, Bank, Supermarkt, Feuerwehr, Rettung, Krankenhaus, Arzt und Polizei (Wunsch des Nutzers 27.12.2026): Sie stehen von Anfang an in der Stadt,
# gehoeren ihr und sind zu kaufen und zu modernisieren wie das Saegewerk. Davor stehen Leute auf dem Gehsteig:
# Kinder von 8 bis 13 Uhr (jede Stunde andere), bis 17 Uhr spielen noch zwei, drei (Wunsch des Nutzers 28.12.2026), Kunden von 8 bis 18 Uhr.
# Die Uhrzeit gibt es nur hier: Ein Spieltag dauert 8 Sekunden, darin koennte niemand herumstehen.

const Teilnehmer := preload("res://scripts/VerkehrTeil.gd")
const HAEUSER := ["altschule", "apotheke", "bankhaus", "kindergarten", "feuerwehr", "krankenhaus", "schule", "supermarkt", "polizei", "arzt", "rettung"]   # sucht in dieser Reihe seinen Platz, die grossen eher zuerst
const PARK_ORT := Vector2i(-7, 11)     # Unipark 7x5 (wo etwas steht, 4x5), ohne Strasse dazwischen gleich vor der Universitaet (Wunsch des Nutzers 27.12.2026)
const PARK_KERN := Vector2i(-7, 12)    # die 4x4 Kacheln ohne die fruehere Strasse
const PLAETZE := ["unipark", "friedhof"] + HAEUSER   # der Friedhof zuerst: nah am Dom, gehoert immer der Stadt (Wunsch des Nutzers 27.12.2026)
const AM_DOM := Vector2(4, 3)
const IMMER := ["feuerwehr", "rettung", "polizei", "krankenhaus"]   # Tag und Nacht im Einsatz
# Alle nah am Zentrum (Wunsch des Nutzers): Sie bekommt den Platz eines Altbaus, der nur Schmuck war
const STATT := {"altschule": "altbau_5", "apotheke": "altbau_1"}   # Apotheke zwischen die Altstadt-Haeuser am Dom (Wunsch des Nutzers 28.12.2026)
#   # auf dem von altbau_6 liegt der See im Unipark
const MITTE := Vector2(3, 9)          # Innenstadt: moeglichst nah dabei
const STUNDE := 10.0                  # so viele Sekunden dauert eine Stunde am Tag
const NACHTSTUNDE := 2.0              # von 18 bis 8 Uhr geht es schneller
const KINDER := {8: 6, 9: 4, 10: 6, 11: 4, 12: 5, 13: 6, 14: 3, 15: 3, 16: 2}   # Schulweg, Pause, Heimweg: da sind es mehr
const KUNDEN := {8: 2, 9: 3, 10: 4, 11: 3, 12: 4, 13: 2, 14: 3, 15: 3, 16: 4, 17: 4}
const LEUTE := ["mensch_einkauf", "mensch_opa", "mensch_buero", "mensch_studentin", "mensch_kinderwagen"]
const SCHULKINDER := ["mensch_schulkind", "mensch_maedchen", "mensch_junge"]
const KITAKINDER := ["mensch_kitakind_1", "mensch_kitakind_2"]
const SCHULEN := ["altschule", "schule", "kindergarten", "niedrigschule"]
const WAGEN := preload("res://assets/verkehr/einkaufswagen.png")   # tools/einkaufswagen.py
const WAGEN_HOCH := 15.0
const RAND_AB := 0.17                 # so weit vor dem Grundstueck: am Gehsteig
# Schulhof, Spielplatz, Vorplatz (Wunsch des Nutzers 28.12.2026: die Leute gehen auch aufs Grundstueck). In Kacheln
# von der Mitte aus, an den Bildern der alten Haeuser abgelesen; neue Bauten nutzen die vordere Ecke (_hof)
const HOF := {"schule": Rect2(0.6, -0.8, 0.4, 2.0), "kindergarten": Rect2(0.4, -0.5, 0.5, 1.2), "supermarkt": Rect2(0.5, -0.5, 0.4, 1.4),
	"apotheke": Rect2(0.5, 0.2, 0.3, 0.6), "bankhaus": Rect2(0.5, -0.2, 0.4, 1.0), "krankenhaus": Rect2(0.4, 0.0, 0.7, 0.3)}

var map                               # BuildingMap
var uhr := 7.8
var _leute: Array = []                # {t, id, s, ziel, warten, geht, alpha}
var _orte: Dictionary = {}            # id -> {k, g, tief, von, bis, tuer, art}
var _takt := 0.0
var _gesucht := false

func _init(karte = null) -> void:
	map = karte
	y_sort_enabled = true

# ---- Platz in der Stadt ----
# Neue Stadt: gleich beim Aufbau, bevor die Grundstuecke zum Kaufen verteilt werden
func setzen() -> void:
	if not map._welt.hat_karte():   # neue Stadt: gleich mit dem dichteren Strassennetz
		_netz_dichter()
	for id in PLAETZE:
		var o: Dictionary = map._find(id)
		if not o.is_empty() and not map._welt.objekt_pos.has(id):
			var k: Vector2i = _platz(o)
			if k.x < -90:
				map.objs.erase(o)
			else:
				_angebote_weg(k, int(o["groesse"]), map._tiefe(o))
				_hinstellen(o, k)
	map._welt.baue_landschaft()
	map._welt.speichern()

# Nach "Stadt neu wuerfeln": alle suchen sich noch einmal ihren Platz
func neu_setzen() -> void:
	var da: Array = PLAETZE.map(func(id): return map._find(id)).filter(func(o): return not o.is_empty())
	for o in da:
		map._welt.objekt_pos.erase(o["id"])
		o["kachel"] = Vector2i(-90, -90)
	for o in da:
		var k: Vector2i = _platz(o)
		if k.x < -90:
			continue
		_angebote_weg(k, int(o["groesse"]), map._tiefe(o))
		_hinstellen(o, k)
		o["rect"] = map._welt.flaeche_rect(k, int(o["groesse"]), map._tiefe(o))
		map._place_bau_img(o)
	map._welt.baue_landschaft()
	map._welt.speichern()

# Der Platz des Altbaus, sonst der naechste freie
func _platz(o: Dictionary) -> Vector2i:
	if o["id"] == "unipark":
		var alt6: Dictionary = map._find("altbau_6")
		if not alt6.is_empty() and Rect2i(PARK_ORT, Vector2i(7, 5)).intersects(Rect2i(_ort(alt6), Vector2i(3, 3))):
			_weg(alt6)
			map._welt.objekt_pos.erase("altbau_6")
		for breit in [7, 4]:
			if map._welt.flaeche_frei(PARK_KERN, breit, 4) and _im_weg(PARK_ORT, breit, 5).is_empty():
				map._welt.park_boden(breit == 7)
				o["groesse"] = breit
				o["tiefe"] = 5
				return PARK_ORT
		o["groesse"] = 4
		o["tiefe"] = 4
		return _suche(4, Vector2(PARK_ORT) + Vector2(2, 0))
	if STATT.has(o["id"]):
		var alt: Dictionary = map._find(STATT[o["id"]])
		if not alt.is_empty() and alt["type"] == "denkmal":
			var k: Vector2i = map._welt.objekt_pos.get(alt["id"], alt["kachel"])
			_weg(alt)
			map._welt.objekt_pos.erase(alt["id"])
			return k
		var fest: Vector2i = map.StadtGenerator.FEST[STATT[o["id"]]]
		if not map.objs.any(func(x): return Rect2i(_ort(x), Vector2i(int(x["groesse"]), map._tiefe(x))).intersects(Rect2i(fest, Vector2i(3, 3)))) and map._welt.flaeche_frei(fest, 3):
			return fest
	if o["id"] == "friedhof":
		return _suche(3, AM_DOM)
	var k: Vector2i = _suche(int(o["groesse"]))
	if o["type"] in KLEIN and int(o["groesse"]) == 3 and _note > 12.0:   # volle Stadt: lieber kleiner und dafuer zentral
		var weit: float = _note
		var eng: Vector2i = _suche(2)
		if _note < weit - 3.0:
			o["groesse"] = 2
			return eng
	return k

const KLEIN := ["bankhaus", "arzt", "apotheke", "polizei", "rettung"]
const VOR_PARK = preload("res://scripts/StadtGenerator.gd").VOR_PARK
const NAH := 8.0              # zentral, aber mit etwas Abstand zur Mitte (Wunsch des Nutzers 27.12.2026)
const HOCH := ["schule", "krankenhaus", "altschule"]
var _note := INF              # wie gut der zuletzt gefundene Platz ist, klein = gut

func _ist_fabrik(o: Dictionary) -> bool:
	return o["type"] == "industrie" or o["type"] in map.BETRIEBE or map.MaterialScript.FABRIKEN.has(o["type"]) or o["id"] in ["fabrik", "giesserei", "zementwerk", "glashuette", "kraftwerk", "gewerbe", "kohlelager", "grosskraftwerk", "chemiewerk"]

func _ist_hoch(o: Dictionary) -> bool:
	return o["type"] == "denkmal" and not o["id"] in ["friedhof", "unipark"] or o["type"] in HOCH or o["id"] in ["uni", "altstadt_w", "altstadt_r"] or String(o["id"]).begins_with("wohnblock") or map.WOHNPLAETZE.has(o["type"]) and int(o["groesse"]) >= 3

# Nie hinter einer Fabrik und moeglichst nicht hinter einem hohen Haus (Wunsch des Nutzers 27.12.2026).
# "Dahinter" heisst: Auf dem Bildschirm steht es darunter und ragt davor hoch. 0 = frei zu sehen.
func _verdeckt(k: Vector2i, g: int, ausser: String = "") -> float:
	var strafe := 0.0
	if ausser != "unipark" and not map._find("unipark").is_empty() and VOR_PARK.intersects(Rect2i(k, Vector2i.ONE * g)):
		strafe += 14.0   # die Sicht auf den Unipark bleibt frei
	for o in map.objs:
		var fabrik: bool = _ist_fabrik(o)
		if o["id"] == ausser or _weicht(o) or not fabrik and not _ist_hoch(o):
			continue
		var a: Vector2i = _ort(o)
		var b: int = int(o["groesse"])
		var t: int = map._tiefe(o)
		var breit: int = mini(k.x + g - k.y, a.x + b - a.y) - maxi(k.x - k.y - g, a.x - a.y - t)   # so weit liegen sie am Bildschirm uebereinander
		if breit <= 1 or a.x + a.y + b + t <= k.x + k.y + 2 * g or a.x + b <= k.x or a.y + t <= k.y:
			continue
		if a.x + a.y - (k.x + k.y + 2 * g) < b * (1.3 if fabrik else 0.6):
			strafe += 200.0 if fabrik else 12.0
	return strafe

# Was steht hier, das nicht einfach weicht?
func _im_weg(k: Vector2i, g: int, tief: int = 0) -> Array:
	return map.objs.filter(func(x): return not _weicht(x) and not (x["id"] == "gewerbegrund_1" and not map._buttons.has(x["id"])) and Rect2i(_ort(x), Vector2i(int(x["groesse"]), map._tiefe(x))).intersects(Rect2i(k, Vector2i(g, tief if tief > 0 else g))))

# Wo eine Weiche oder das zweite Gleis hinsoll, ruecken unverkaufte Gruende zur Seite (Wunsch des Nutzers 31.12.2026)
func _gruende_vom_gleis(b) -> void:
	var frei: Array = map.objs.filter(func(x): return x["type"] == "leer" and x["owner"] == "city" and (_weicht(x) or String(x["id"]).begins_with("gleis_")))
	var zu := {}
	for r in b.grund_im_weg(frei.map(func(x): return x["id"])):
		for y in int(r[1]):
			zu[Vector2i(b.spalte + 1, int(r[0]) + y)] = true
	if b.kreis != null and b.kreis.doppel_teil > 0.0:
		zu.merge(b.kreis.wunsch_felder())
	var bewegt := false
	for o in (frei if not zu.is_empty() else []):
		var k: Vector2i = o["kachel"]
		var g: int = int(o["groesse"])
		var tief: int = map._tiefe(o)
		if not range(g * tief).any(func(i): return zu.has(k + Vector2i(i % g, i / g))):
			continue
		var best := Vector2i(-999, 0)
		var weit := INF
		for i in 81:
			var d := Vector2i(i % 9 - 4, i / 9 - 4)
			if d != Vector2i.ZERO and Vector2(d).length() < weit and _platz_frei(k + d, g, tief, String(o["id"]), zu):
				weit = Vector2(d).length()
				best = k + d
		bewegt = true
		if best.x < -900:
			_weg(o)   # kein Platz: er verschwindet, die Stadt bietet spaeter wieder einen an
		else:
			for i in range(map._welt.land.size() - 1, -1, -1):
				if Rect2i(best, Vector2i(g, tief)).has_point(map._welt.land[i][1]):
					map._welt.land.remove_at(i)
			map._setze_lage(o, best, g, tief)
	if bewegt:
		_fertig()

# Steht ein Gebaeude dort, wo das zweite Gleis hinsoll, zieht es um; abgerissen wird nichts (Wunsch des Nutzers 1.1.2027).
# Immer nur eines auf einmal; ohne freien Platz bleibt es stehen und es wird naechstes Jahr wieder versucht.
var _haus_nicht := {}
func _haeuser_vom_gleis(b) -> void:
	if b.kreis == null or b.kreis.doppel_teil <= 0.0:
		return
	var zu: Dictionary = b.kreis.wunsch_felder()
	var w = map._welt
	for o in map.objs:
		var id: String = o["id"]
		if o["type"] == "leer" or o["type"] in ["sbahn", "parkride", "anlegestelle", "unipark", "friedhof", "denkmal"] or id == map.kohle.ID \
				or map._ist_wehr(id) or map._berg_platz(o) or _haus_nicht.get(id) == map._year():
			continue
		var k: Vector2i = o["kachel"]
		var g: int = int(o["groesse"])
		var tief: int = map._tiefe(o)
		if not range(g * tief).any(func(i):
				var t: Vector2i = k + Vector2i(i % g, i / g)
				return zu.has(t) and not w.gleis_unter_bahnhof(t)):
			continue
		var orte: Array = []
		for i in 625:
			orte.append(Vector2i(i % 25 - 12, i / 25 - 12))
		orte.sort_custom(func(a, c): return a.length_squared() < c.length_squared())
		var best := Vector2i(-999, 0)
		for d in orte:
			var ziel: Vector2i = k + d
			if d == Vector2i.ZERO or not w.flaeche_frei(ziel, g, tief) or not _platz_frei(ziel, g, tief, id, zu) \
					or range(g * tief).any(func(i): return w._gleis_zu.has(ziel + Vector2i(i % g, i / g))):
				continue
			if best.x < -900:
				best = ziel   # der naechste freie Platz
			if Vector2(ziel - best).length() > 4.0:
				break
			if _an_strasse(ziel, g, tief):
				best = ziel   # lieber gleich an einer Strasse
				break
		if best.x < -900:
			_haus_nicht[id] = map._year()
			return
		for i in range(w.land.size() - 1, -1, -1):
			if Rect2i(best, Vector2i(g, tief)).has_point(w.land[i][1]):
				w.land.remove_at(i)
		map._setze_lage(o, best, g, tief)
		w.baue_landschaft()
		w._rechne_zufahrten()
		if w.ohne_weg.has(id):
			map._weg_automatisch(o, 0.0, true)
		_fertig()
		map._show_toast("🛤️ %s ist dem zweiten Gleis ausgewichen." % String(o["name"]))
		return

func _an_strasse(k: Vector2i, g: int, tief: int) -> bool:
	var w = map._welt
	for x in range(-1, g + 1):
		for y in range(-1, tief + 1):
			if w.strassen.has(k + Vector2i(x, y)):
				return true
	return false

# Ein fertiger Bahnhof bekommt an beiden Enden ein Signal, einmal je Bahnhof (Wunsch des Nutzers 1.1.2027)
func _bahnhof_signale(b) -> void:
	var w = map._welt
	for id in w.gleis_halte:
		var h: Array = w.gleis_halte[id]
		if not h[2] or map._ki_gesagt.has("signal2_" + String(id)):
			continue
		var sp: int = b.fern_spalte() if h[4] else b.spalte
		if sp < -900:
			continue
		map._ki_gesagt["signal2_" + String(id)] = true
		for ende in [[h[0] - 1, -1], [h[0] + h[1], 1]]:
			var k := Vector2i(sp, ende[0])
			for i in 3:   # nicht mitten auf der Strasse
				if w.strassen.has(k):
					k.y += ende[1]
			if not w.strassen.has(k) and not w.signale.has(k):
				w.signale[k] = true
		map._stellwerk.zeigen()
		w.speichern()

func _platz_frei(k: Vector2i, g: int, tief: int, ausser: String, zu: Dictionary) -> bool:
	var w = map._welt
	for i in g * tief:
		var t: Vector2i = k + Vector2i(i % g, i / g)
		if zu.has(t) or not w.kachel_gueltig(t) or w.strassen.has(t) or w.wege.has(t) or w.radwege.has(t) or w.schienen.has(t) or w.bach.has(t) or w.orte_zu.has(t):
			return false
		if t.x == w.bahn.spalte or w.bahn.im_weg(t) or w.boden.get(t, "gras") != "gras" or not map._obj_bei(t, ausser).is_empty():
			return false
		var li: int = w.land_index_bei(t)
		if li >= 0 and (w.land_fest(li) or int(w.land[li][2]) > 1 or str(w.land[li][0]).begins_with("box_")):
			return false
	return true

func _weg(o: Dictionary) -> void:
	if map._buttons.has(o["id"]):
		map._obj_entferne(o)
	else:   # die Stadt wird gerade erst aufgebaut
		map.objs.erase(o)
		map._welt.entfernt.append(o["id"])

func _ort(o: Dictionary) -> Vector2i:   # beim Aufbau stehen die Plaetze erst in objekt_pos, danach gilt kachel
	return o["kachel"] if map._buttons.has(o["id"]) else map._welt.objekt_pos.get(o["id"], o["kachel"])

func _weicht(o: Dictionary) -> bool:   # leere Angebote der Stadt machen Platz
	return map._stadt_angebot(o) or o["owner"] == "city" and o["type"] == "leer" and o["id"] in ["bauplatz_sued", "bauplatz_nord", "bauplatz_fluss", "plot_old_quarry"]

# Aelterer Spielstand: erst wenn Bahn und Kohlelager stehen, damit nichts uebereinander liegt
var fehlen: Array = []
func nachholen() -> void:
	_nachholen()
	_abstaende()
	_greissler_weg()
	_hauptstrasse_breiter()
	_park_groesser()
	_naeher_zum_dom()
	_huette_raus()
	_apotheke_altstadt()
	if not map._ki_gesagt.has("gassen2"):
		map._ki_gesagt["gassen2"] = true
		_gassen_nachholen()
	allee_schieben(1)
	if not map._ki_gesagt.has("treff_lage2"):
		map._ki_gesagt["treff_lage2"] = true
		_umzug()
	if not map._ki_gesagt.has("wohnviertel"):
		map._ki_gesagt["wohnviertel"] = true
		wohnviertel()   # in neuen Staedten zum zweiten Mal: jetzt liegen alle Strassen, der Rest kommt dazu
		_fertig()

# Stadt mit dem frueheren Park (4x4): Die Strasse vor der Universitaet kommt weg, der Park wird groesser
func _park_groesser() -> void:
	var o: Dictionary = map._find("unipark")
	if o.is_empty() or not o["kachel"] in [PARK_KERN, PARK_ORT] or int(o["groesse"]) == 7 or map._welt.haupt_y() == 6:
		return
	for breit in [7, 4]:
		if breit == 4 and o["kachel"] == PARK_ORT:
			return
		var da: Array = _im_weg(PARK_ORT, breit, 5).filter(func(x): return x["id"] != "unipark")
		if not da.all(func(x): return x["type"] in HAEUSER and x["owner"] == "city" and not map._im_umbau(x)) or not map._welt.flaeche_frei(PARK_KERN, breit, 4):
			continue
		map._welt.park_boden(breit == 7)
		o["groesse"] = breit
		o["tiefe"] = 5
		_stelle_um(o, PARK_ORT)
		for x in da:   # der Kindergarten macht dem See Platz
			x["kachel"] = Vector2i(-90, -90)
			_stelle_um(x, _suche(int(x["groesse"])))
		_fertig()
		return

# Aeltere Stadt: Max' Bude und die Alte Schule ruecken ein Feld zurueck, fuer Abstand zum Laden und zur Strasse
func _abstaende() -> void:
	if map._welt.haupt_y() == 6:   # dort steht schon alles ein Feld weiter vorne
		return
	for z in [["altstadt_l", Vector2i(5, 12), 2], ["altschule", Vector2i(0, 13), 3]]:
		var o: Dictionary = map._find(z[0])
		if o.is_empty() or o["kachel"] != z[1] or int(o["groesse"]) != z[2] or map._im_umbau(o):
			continue
		var neu: Vector2i = z[1] + Vector2i(0, -1)
		var frei: bool = _im_weg(neu, z[2]).all(func(x): return x["id"] == z[0])
		for i in z[2]:
			var t: Vector2i = neu + Vector2i(i, 0)
			frei = frei and not map._welt.strassen.has(t) and not map._welt.schienen.has(t) and map._welt.boden.get(t, "gras") in ["gras", "platz"]
		if not frei:
			continue
		for i in z[2]:
			map._welt.boden.erase(neu + Vector2i(i, 0))
			map._welt.wege.erase(neu + Vector2i(i, 0))
		_stelle_um(o, neu)
		_fertig()

# Mehr Strassen (Wunsch des Nutzers 27.12.2026): Querstrassen hinter dem Dom und im Sueden. Jedes Stueck nur, wenn dort nichts steht;
# sonst wird der naechste Platz daneben probiert. [von, bis, Richtung zum Ausweichen]
const NETZ := [[Vector2i(-7, -1), Vector2i(6, -1), Vector2i(0, -1)], [Vector2i(7, -7), Vector2i(7, -1), Vector2i.ZERO], [Vector2i(0, -7), Vector2i(0, -2), Vector2i(-1, 0)],
	[Vector2i(7, -13), Vector2i(7, -9), Vector2i.ZERO], [Vector2i(0, -13), Vector2i(0, -9), Vector2i.ZERO], [Vector2i(-8, -13), Vector2i(-8, -9), Vector2i.ZERO],
	[Vector2i(-8, -14), Vector2i(7, -14), Vector2i.ZERO], [Vector2i(-7, 22), Vector2i(6, 22), Vector2i(0, 1)], [Vector2i(0, 18), Vector2i(0, 26), Vector2i(-1, 0)]]

func _netz_dichter() -> void:
	if map._ki_gesagt.has("netz_dichter"):
		return
	map._ki_gesagt["netz_dichter"] = true
	_strassen_legen(NETZ)

# Wohnviertel hinter dem Dom (Wunsch des Nutzers 28.12.2026): gefoerderter Baugrund, nur fuer Wohnhaeuser, zum Preis von 30 %.
# [Kachel, Groesse]; was besetzt ist, faellt weg. Vier 3x3 liegen nah beieinander, damit auch grosse Bauten Platz finden.
const VIERTEL_STRASSEN := [[Vector2i(0, -21), Vector2i(0, -15), Vector2i.ZERO], [Vector2i(7, -21), Vector2i(7, -15), Vector2i.ZERO]]
const VIERTEL := [[Vector2i(1, -17), 3], [Vector2i(4, -17), 3], [Vector2i(1, -21), 3], [Vector2i(4, -21), 3], [Vector2i(-7, -21), 3], [Vector2i(-3, -21), 3],
	[Vector2i(-7, -16), 2], [Vector2i(-4, -16), 2], [Vector2i(-2, -16), 2]]

func wohnviertel() -> void:
	var w = map._welt
	_strassen_legen(VIERTEL_STRASSEN)
	for v in VIERTEL:
		for i in range(w.land.size() - 1, -1, -1):
			if not w.land_fest(i) and Rect2i(v[0], Vector2i.ONE * int(v[1])).intersects(Rect2i(w.land[i][1], Vector2i.ONE * int(w.land[i][2]))):
				w.land.remove_at(i)
		if _im_weg(v[0], v[1]).is_empty():
			_angebote_weg(v[0], v[1])
	var zu: Dictionary = map._belegte_kacheln()
	var nr: int = map.objs.filter(map._gefoerdert).size()
	for v in VIERTEL:
		var k: Vector2i = v[0]
		var g: int = v[1]
		var am_weg: bool = range(g).any(func(i): return w.strassen.has(k + Vector2i(i, -1)) or w.strassen.has(k + Vector2i(i, g)) or w.strassen.has(k + Vector2i(-1, i)) or w.strassen.has(k + Vector2i(g, i)))
		if not am_weg or not map._startplot_frei(k, g, g, zu):
			continue
		nr += 1
		map._plot_anlegen("start_%d_wohnbau_%d" % [Time.get_ticks_usec(), nr], "Wohnbaugrund %d" % nr, k, g, g)

func _strassen_legen(liste: Array) -> void:
	var w = map._welt
	for z in liste:
		for versuch in [0, 1, -1, 2, -2]:
			var von: Vector2i = z[0] + z[2] * versuch
			var bis: Vector2i = z[1] + z[2] * versuch
			var feld := Rect2i(von, bis - von + Vector2i.ONE)
			if versuch != 0 and z[2] == Vector2i.ZERO:
				break
			if not _im_weg(feld.position, feld.size.x, feld.size.y).is_empty():
				continue
			var frei := true
			for x in range(feld.position.x, feld.end.x):
				for y in range(feld.position.y, feld.end.y):
					var t := Vector2i(x, y)
					var quer: Vector2i = Vector2i(0, 1) if feld.size.x > 1 else Vector2i(1, 0)
					frei = frei and (w.strassen.has(t) or w.flaeche_frei(t, 1) and w.boden.get(t, "gras") == "gras" and not w.zu_nah_am_wasser(t) and not (w.strassen.has(t + quer) and w.strassen.has(t + quer * 2) == false and w.strassen.has(t + quer + Vector2i(quer.y, quer.x))))
			for i in w.land.size():
				frei = frei and not (w.land_fest(i) and feld.intersects(Rect2i(w.land[i][1], Vector2i.ONE * int(w.land[i][2]))))
			if not frei:
				continue
			_angebote_weg(feld.position, feld.size.x, feld.size.y)
			for i in range(w.land.size() - 1, -1, -1):
				if feld.intersects(Rect2i(w.land[i][1], Vector2i.ONE * int(w.land[i][2]))):
					w.land.remove_at(i)
			for x in range(feld.position.x, feld.end.x):
				for y in range(feld.position.y, feld.end.y):
					w.strassen[Vector2i(x, y)] = true
					w.wege.erase(Vector2i(x, y))
			break

# Aeltere Stadt: staedtische Haeuser weit draussen ziehen an die neuen Strassen rechts und hinter dem Dom
func _naeher_zum_dom() -> void:
	if map._ki_gesagt.has("netz_dichter"):
		return
	_netz_dichter()
	_fertig()
	for id in HAEUSER + ["friedhof"]:
		var o: Dictionary = map._find(id)
		if o.is_empty() or o["owner"] != "city" or map._im_umbau(o) or STATT.has(id):
			continue
		var alt: Vector2i = o["kachel"]
		var weit: float = (Vector2(alt) + Vector2.ONE * int(o["groesse"]) / 2.0).distance_to(MITTE)
		if id != "friedhof":
			weit += _vorne_fehlt(alt, int(o["groesse"]))
		if weit < 15.0:
			continue
		o["kachel"] = Vector2i(-90, -90)
		var k: Vector2i = _suche(int(o["groesse"]))
		if k.x < -90 or _note > weit - 2.0:
			o["kachel"] = alt
			continue
		_stelle_um(o, k)
	_fertig()

# Aeltere Stadt: Der Greissler steht vor dem Eingang der Alten Schule. Er zieht um, damit dort der kleine Park Platz hat.
func _greissler_weg() -> void:
	if map._ki_gesagt.has("greissler_platz"):
		return
	map._ki_gesagt["greissler_platz"] = true
	var g: Dictionary = map._find("greissler")
	var o: Dictionary = map._find("altschule")
	if g.is_empty() or o.is_empty() or g["owner"] != "city" or map._im_umbau(g) or map._max_loc == "greissler" \
			or not Rect2i(o["kachel"] + Vector2i(int(o["groesse"]), 0), Vector2i(2, 3)).intersects(Rect2i(g["kachel"], Vector2i.ONE * int(g["groesse"]))):
		return
	var alt: Vector2i = g["kachel"]
	map._welt.objekt_pos.erase("greissler")
	g["kachel"] = Vector2i(-90, -90)
	map._greissler_setzen()
	var neu: Vector2i = map._welt.objekt_pos.get("greissler", alt)
	if map._find("greissler").is_empty():
		map.objs.append(g)
	_stelle_um(g, neu)
	_fertig()

# Die Glashuette gehoert nicht in die Innenstadt: Sie zieht zu den anderen Werken am Ostufer, die Apotheke rueckt naeher
# ans Zentrum (Wunsch des Nutzers 27.12.2026). Einmal je Stadt.
# Aeltere Stadt: Die Apotheke zieht einmal auf den Platz eines Altstadt-Hauses
func _apotheke_altstadt() -> void:
	if map._ki_gesagt.has("apotheke_altstadt"):
		return
	map._ki_gesagt["apotheke_altstadt"] = true
	var o: Dictionary = map._find("apotheke")
	if o.is_empty() or o["owner"] != "city" or map._im_umbau(o):
		return
	for id in ["altbau_1", "altbau_2", "altbau_4", "altbau_3"]:
		var alt: Dictionary = map._find(id)
		if alt.is_empty():
			if map.StadtGenerator.FEST[id] == o["kachel"]:   # neue Stadt: steht schon dort
				return
			continue
		var k: Vector2i = alt["kachel"]
		_weg(alt)
		map._welt.objekt_pos.erase(id)
		o["groesse"] = 3
		_stelle_um(o, k)
		_fertig()
		return

func _huette_raus() -> void:
	if map._ki_gesagt.has("huette_raus"):
		return
	map._ki_gesagt["huette_raus"] = true
	var w = map._welt
	var o: Dictionary = map._find("glashuette")
	if not o.is_empty() and o["owner"] != "player" and not map._im_umbau(o) and map._max_loc != "glashuette" and o["kachel"].x < 12 and Vector2(o["kachel"]).distance_to(MITTE) < 34.0:
		var g: int = int(o["groesse"])
		var werk: Dictionary = map._find("giesserei")
		var ziel: Vector2 = Vector2(werk["kachel"]) if not werk.is_empty() else Vector2(26, 15)
		var alt: Vector2i = o["kachel"]
		var neu := Vector2i(-99, -99)
		var note := INF
		for x in range(20, 48):
			for y in range(-20, 48):
				var k := Vector2i(x, y)
				var weit: float = Vector2(k).distance_to(ziel)
				if weit >= note or Vector2(k).distance_to(MITTE) < 20.0 or not w.kachel_gueltig(k + Vector2i(g, g)) or not w.flaeche_frei(k, g):
					continue
				if not range(g).any(func(i): return w.strassen.has(k + Vector2i(g, i))) or not _im_weg(k, g).is_empty():
					continue
				var frei := true
				for i in g * g:
					var t := k + Vector2i(i % g, i / g)
					var li: int = w.land_index_bei(t)
					frei = frei and w.boden.get(t, "gras") == "gras" and not w.wege.has(t) and not w.radwege.has(t) and (li < 0 or not w.land_fest(li))
				if frei:
					note = weit
					neu = k
		if neu.x > -90:
			var tor: Array = map._tore(o)
			_stelle_um(o, neu)
			for t in tor:   # das kurze Strassenstueck zum alten Tor
				for i in 12:
					var nachbarn: Array = w.VIER.filter(func(d): return w.strassen.has(t + d))
					if not w.strassen.has(t) or nachbarn.size() > 1:
						break
					w.strassen.erase(t)
					if nachbarn.is_empty():
						break
					t += nachbarn[0]
			for x in range(alt.x - 1, alt.x + g + 1):   # der Sandplatz wird wieder Wiese
				for y in range(alt.y - 1, alt.y + g + 1):
					if w.boden.get(Vector2i(x, y), "gras") == "sand" and _im_weg(Vector2i(x, y), 1).is_empty():
						w.boden.erase(Vector2i(x, y))
	# Apotheke und Stadtbank zuerst: Sie bekommen die Plaetze, die dem Zentrum am naechsten sind
	var ziehen: Array = ["bankhaus", "polizei", "arzt", "rettung"].map(func(id): return map._find(id)).filter(func(h): return not h.is_empty() and h["owner"] == "city" and not map._im_umbau(h))
	var alt_platz: Array = ziehen.map(func(h): return [h["kachel"], int(h["groesse"])])
	for h in ziehen:
		h["kachel"] = Vector2i(-90, -90)
		w.objekt_pos.erase(h["id"])
	for i in ziehen.size():
		var k: Vector2i = _suche(3)
		var weit: float = _note if k.x > -90 else INF
		var eng: Vector2i = _suche(2)
		var g := 3
		if eng.x > -90 and _note < weit - 2.0:
			k = eng
			g = 2
		if k.x < -90:
			k = alt_platz[i][0]
			g = alt_platz[i][1]
		ziehen[i]["groesse"] = g
		_stelle_um(ziehen[i], k)
	_fertig()

# Aeltere Stadt: zweite Fahrbahn fuer die Hauptstrasse. Was dort steht, rueckt ein paar Felder nach unten, wenn Platz ist.
func _hauptstrasse_breiter() -> void:
	var w = map._welt
	if map._ki_gesagt.has("hauptstrasse"):
		return
	map._ki_gesagt["hauptstrasse"] = true
	if w.haupt_y() == 6:
		return
	var y := 17
	var von: int = w.HAUPT_VON + 1
	var breit: int = w.HAUPT_BIS - von
	for x in range(von, von + breit):
		var t := Vector2i(x, y)
		if not w.strassen.has(t - Vector2i(0, 1)) or w.strassen.has(t) or w.schienen.has(t) or w.reserviert.has(t) or not w.boden.get(t, "gras") in ["gras", "sand"]:
			return
	var ziele: Array = []
	for o in _im_weg(Vector2i(von, y), breit, 1):
		var g: int = int(o["groesse"])
		var neu := Vector2i(-99, -99)
		for d in range(1, 5):
			var k: Vector2i = o["kachel"] + Vector2i(0, d)
			if k.y > y and _im_weg(k, g, map._tiefe(o)).all(func(x): return x["id"] == o["id"]) and w.flaeche_frei(k, g, map._tiefe(o)) \
					and not ziele.any(func(z): return Rect2i(z[1], Vector2i(int(z[0]["groesse"]), map._tiefe(z[0]))).intersects(Rect2i(k, Vector2i(g, map._tiefe(o))))):
				neu = k
				break
		if neu.x < -90 or map._im_umbau(o) or o["type"] == "baustelle":
			return
		ziele.append([o, neu])
	_angebote_weg(Vector2i(von, y), breit, 1)
	for z in ziele:
		_stelle_um(z[0], z[1])
	for x in range(von, von + breit):
		var t := Vector2i(x, y)
		w.boden.erase(t)
		w.wege.erase(t)
		w.radwege.erase(t)
	for i in range(w.land.size() - 1, -1, -1):
		if Rect2i(von, y, breit, 1).intersects(Rect2i(w.land[i][1], Vector2i.ONE * int(w.land[i][2]))):
			w.land.remove_at(i)
	w.hauptstrasse()
	_fertig()

# Die Allee mit zwei Fahrbahnen liegt zwischen Dom, Rathaus und Universitaet (Entscheidung des Nutzers 28.12.2026): Alles zwischen der
# Domstrasse (y 6) und der Strasse vor dem Unipark rueckt ein Feld nach vorne, dort bleibt eine normale Strasse. d = -1 macht es rueckgaengig.
const ALLEE_FELD := Rect2i(-7, 7, 14, 9)

# Steht dort ein fertiger Ort aus einem Spiel (Lieblingsplatz, Weide ...)?
func _ort_im_feld(feld: Rect2i) -> bool:
	var a = map.auftraege
	if a == null:
		return false
	for d in [a.platz] + a.weiden + a.bauten.values():
		if d is Dictionary and d.values().any(func(v): return v is Vector2i and feld.has_point(v)):
			return true
	return false

func allee_schieben(d: int) -> void:
	var w = map._welt
	if w.haupt_y() == (6 if d > 0 else 16) or map._walking:
		return
	var von := Rect2i(ALLEE_FELD.position + Vector2i(0, 0 if d > 0 else 1), ALLEE_FELD.size)
	var alles := Rect2i(von.position + Vector2i(0, mini(d, 0)), von.size + Vector2i(0, 1))
	var mit: Array = []
	for o in map.objs:
		var r := Rect2i(o["kachel"], Vector2i(int(o["groesse"]), map._tiefe(o)))
		if r.intersects(alles):
			if not von.encloses(r) or map._im_umbau(o) or o["type"] == "baustelle":
				return
			mit.append(o)
	for x in range(von.position.x, von.end.x):
		if d > 0 and not (w.strassen.has(Vector2i(x, 6)) and w.strassen.has(Vector2i(x, 16)) and w.strassen.has(Vector2i(x, 17))):
			return
		for y in range(alles.position.y, alles.end.y):
			var t := Vector2i(x, y)
			if w.schienen.has(t) or w.reserviert.has(t) or w.schraeg.values().any(func(s): return s.has(t)):
				return
	if d > 0 and _ort_im_feld(alles):
		return
	var frei: int = 16 if d > 0 else 7       # diese Strasse verschwindet
	var neu: int = 7 if d > 0 else 16        # hier entsteht eine
	for v in [w.strassen, w.boden, w.wege, w.radwege, w.sperren, w.autofrei]:
		var alt := {}
		for x in range(von.position.x, von.end.x):
			v.erase(Vector2i(x, frei))
			for y in range(von.position.y, von.end.y):
				var t := Vector2i(x, y)
				if v.has(t):
					alt[t] = v[t]
					v.erase(t)
		for t in alt:
			v[t + Vector2i(0, d)] = alt[t]
	for x in range(von.position.x, von.end.x):
		w.strassen[Vector2i(x, neu)] = w.strassen.get(Vector2i(x, 6 if d > 0 else 17), true)
	for l in w.land:
		if von.has_point(l[1]):
			l[1] = (l[1] as Vector2i) + Vector2i(0, d)
	for o in mit:
		var k: Vector2i = (o["kachel"] as Vector2i) + Vector2i(0, d)
		for m in ["schulpark", "markt_parkplatz"]:
			if map._ki_gesagt.get(m) is Vector2i and map._ki_gesagt[m] == o["kachel"]:
				map._ki_gesagt[m] = k
		w.objekt_pos[o["id"]] = k
		w.objekt_groesse[o["id"]] = int(o["groesse"])
		o["kachel"] = k
		o["rect"] = w.flaeche_rect(k, int(o["groesse"]), map._tiefe(o))
	for o in mit:
		map._place_bau_img(o)
	_fertig()

# Wo der kleine Park vor der Alten Schule hinkommt, stehen keine anderen Baeume; Angebote der Stadt weichen
func _schulpark_raeumen() -> void:
	var w = map._welt
	var o: Dictionary = map._find("altschule")
	if o.is_empty():
		return
	var platz := Rect2i(o["kachel"] + Vector2i(int(o["groesse"]), 0), Vector2i(2, map._tiefe(o)))
	# auch spaeter wieder, falls dort ein Grundstueck zum Kaufen angelegt wurde (28.12.2026: dann fehlten Park und Kinder)
	if map._ki_gesagt.get("schulpark", Vector2i(-99, -99)) == o["kachel"] and not map.objs.any(func(x): return _weicht(x) and platz.intersects(Rect2i(_ort(x), Vector2i(int(x["groesse"]), map._tiefe(x))))):
		return
	map._ki_gesagt["schulpark"] = o["kachel"]
	_angebote_weg(o["kachel"] + Vector2i(int(o["groesse"]), 0), 2, map._tiefe(o))
	var p: Rect2i = w.vorgarten.schulpark(true)
	if p.size.y == 0:
		return
	for i in range(w.land.size() - 1, -1, -1):
		if p.intersects(Rect2i(w.land[i][1], Vector2i.ONE * int(w.land[i][2]))):
			w.land.remove_at(i)
	_fertig()

# Parkplatz beim Supermarkt (Wunsch des Nutzers 27.12.2026): 2 x 3 Kacheln daneben, mit Einfahrt von der Strasse
func _markt_parkplatz() -> void:
	var w = map._welt
	var o: Dictionary = map._find("supermarkt")
	if o.is_empty() or not map._buttons.has("supermarkt") or map._ki_gesagt.get("markt_parkplatz", Vector2i(-99, -99)) == o["kachel"]:
		return
	map._ki_gesagt["markt_parkplatz"] = o["kachel"]
	var k: Vector2i = o["kachel"]
	var g: int = int(o["groesse"])
	var beste := Rect2i()
	var note := 0
	for f in [Rect2i(k.x - 2, k.y, 2, g), Rect2i(k.x + g, k.y, 2, g), Rect2i(k.x, k.y - 2, g, 2), Rect2i(k.x, k.y + g, g, 2),
			Rect2i(k.x - 3, k.y, 2, g), Rect2i(k.x + g + 1, k.y, 2, g), Rect2i(k.x, k.y - 3, g, 2), Rect2i(k.x, k.y + g + 1, g, 2)]:
		if not w.flaeche_frei(f.position, f.size.x, f.size.y) or not _im_weg(f.position, f.size.x, f.size.y).is_empty():
			continue
		var frei := true
		var strasse := 0
		for x in range(f.position.x, f.end.x):
			for y in range(f.position.y, f.end.y):
				var t := Vector2i(x, y)
				frei = frei and w.kachel_gueltig(t) and w.boden.get(t, "gras") == "gras" and not w.wege.has(t) and not w.zufahrten.has(t)
				for d in w.VIER:
					strasse += int(w._fahrbar(t + d))
		if frei and strasse > note:
			note = strasse
			beste = f
	if note == 0:
		return
	_angebote_weg(beste.position, beste.size.x, beste.size.y)
	for i in range(w.land.size() - 1, -1, -1):
		if beste.intersects(Rect2i(w.land[i][1], Vector2i.ONE * int(w.land[i][2]))):
			if w.land_fest(i):
				return
			w.land.remove_at(i)
	for x in range(beste.position.x, beste.end.x):
		for y in range(beste.position.y, beste.end.y):
			w.strassen[Vector2i(x, y)] = "parkplatz"
	_fertig()

# Vor dem Tor des alten Bahnhofs (im Bild links vorne) liegt eine Strasse bis zur naechsten Strasse, am liebsten ueber das
# Gleis zur Stadt, und davor ein Parkplatz (Wunsch des Nutzers 28.12.2026). Je Platz des Bahnhofs nur einmal.
# Neuer Wunsch vom selben Tag: Die Strasse kommt von hinten, auf der Seite des Bahnhofs und nicht ueber das Gleis. Nur wenn das
# nicht geht, bleibt es beim Bahnuebergang.
const BAHN_WEIT := 16

func _bau_frei(t: Vector2i, gleis: bool = false) -> bool:
	var w = map._welt
	if w.strassen.has(t):
		return not w.ist_parkplatz(t)
	var li: int = w.land_index_bei(t)
	return w.kachel_gueltig(t) and w.boden.get(t, "gras") in ["gras", "feld", "pfad"] and not w.schienen.has(t) and (gleis or t.x != w.bahn.spalte and not w.bahn.im_weg(t)) \
			and (li < 0 or not w.land_fest(li) and not str(w.land[li][0]).begins_with("box_")) and _im_weg(t, 1).is_empty()

# Kuerzester Weg vom Vorplatz zur naechsten Strasse, ohne das Gleis zu queren; [] = keiner
func _weg_hinten(vorne: Array) -> Array:
	var w = map._welt
	var haus := Rect2i(w.bahn.bahnhof, Vector2i(4, 4))
	var vorher: Dictionary = {}
	for t in vorne:
		vorher[t] = t
	var schlange: Array = vorne.duplicate()
	var i := 0
	while i < schlange.size() and i < 1500:
		var t: Vector2i = schlange[i]
		i += 1
		for d in w.VIER:
			var u: Vector2i = t + d
			if vorher.has(u) or u.x >= w.bahn.spalte or haus.has_point(u) or not _bau_frei(u) or w.zu_nah_am_wasser(u):
				continue
			vorher[u] = t
			if w.strassen.has(u):
				var weg: Array = []
				while not t in vorne:
					weg.append(t)
					t = vorher[t]
				return weg if not weg.is_empty() else [u]
			schlange.append(u)
	return []

# Aeltere Stadt: Die Strasse ueber das Gleis kommt weg, eine von hinten dazu
func _bahnhof_umlegen() -> void:
	var w = map._welt
	if w.bahn == null or map._plan_mode or map._buttons.is_empty() or map._ki_gesagt.get("bahnhof_hinten", Vector2i(-99, -99)) == w.bahn.bahnhof:
		return
	var b: Vector2i = w.bahn.bahnhof
	map._ki_gesagt["bahnhof_hinten"] = b
	var vorne: Array = range(3).map(func(i): return b + Vector2i(i, 4))
	var k := Vector2i(w.bahn.spalte, b.y + 4)
	if not w.strassen.has(k) or not vorne.all(func(t): return w.strassen.has(t) and not w.ist_parkplatz(t)):
		return
	var weg: Array = _weg_hinten(vorne)
	if weg.is_empty():
		return
	for t in weg:
		_strasse_hin(t)
	while w.strassen.has(k) and not [Vector2i(0, 1), Vector2i(0, -1)].any(func(d): return w.strassen.has(k + d) or w.wege.has(k + d) or not _im_weg(k + d, 1).is_empty()):
		w.strassen.erase(k)
		k.x += 1
	_fertig()

func _strasse_hin(t: Vector2i, art = true) -> void:
	var w = map._welt
	_angebote_weg(t, 1)
	var li: int = w.land_index_bei(t)
	if li >= 0:
		w.land.remove_at(li)
	if not w.strassen.has(t):
		w.strassen[t] = art
	w.boden.erase(t)
	w.wege.erase(t)

func _bahnhof_vorplatz() -> void:
	var w = map._welt
	if w.bahn == null or map._plan_mode or map._buttons.is_empty() or map._ki_gesagt.get("bahnhof_platz", Vector2i(-99, -99)) == w.bahn.bahnhof:
		return
	var b: Vector2i = w.bahn.bahnhof
	map._ki_gesagt["bahnhof_platz"] = b
	var vorne: Array = range(3).map(func(i): return b + Vector2i(i, 4))
	if not vorne.all(func(t): return _bau_frei(t)):
		return
	map._ki_gesagt["bahnhof_hinten"] = b
	var weg: Array = _weg_hinten(vorne)
	for seite in ([1, -1] if weg.is_empty() else []):   # rechts liegt meist die Stadt
		var t: Vector2i = b + Vector2i(3 if seite > 0 else -1, 4)
		var stueck: Array = []
		while stueck.size() < BAHN_WEIT and _bau_frei(t, true) and not w.strassen.has(t):
			stueck.append(t)
			t.x += seite
		if w.strassen.has(t) and not w.ist_parkplatz(t) and (weg.is_empty() or stueck.size() < weg.size() - 8):
			weg = stueck
	if weg.is_empty() and not vorne.any(func(t): return w._an_strasse(t)):   # nicht geradeaus: aussen herum
		var zu: Dictionary = {}
		for x in map.objs:
			for i in int(x["groesse"]) * map._tiefe(x):
				zu[(x["kachel"] as Vector2i) + Vector2i(i % int(x["groesse"]), i / int(x["groesse"]))] = true
		for i in 16:
			zu[b + Vector2i(i % 4, i / 4)] = true
		w._rechne_netz()
		weg = map._strasse_suchen(vorne, zu)
		if weg.is_empty():
			return
	var park: Array = []
	for f in [Rect2i(b + Vector2i(0, 5), Vector2i(3, 2)), Rect2i(b + Vector2i(-1, 5), Vector2i(3, 2)), Rect2i(b + Vector2i(-3, 5), Vector2i(3, 2)), Rect2i(b + Vector2i(0, 5), Vector2i(3, 1))]:
		var felder: Array = range(f.size.x * f.size.y).map(func(i): return f.position + Vector2i(i % f.size.x, i / f.size.x))
		if felder.all(func(t): return _bau_frei(t) and not w.strassen.has(t) and not t in weg):
			park = felder
			break
	for t in vorne + weg + park:
		_strasse_hin(t, "parkplatz" if t in park else true)
	_fertig()

# Aeltere Stadt: Die Wohnbloecke am Fluss ruecken auseinander, wenn dahinter Platz ist
func _gassen_nachholen() -> void:
	var w = map._welt
	var a3: Dictionary = map._find("altbau_3")
	var a4: Dictionary = map._find("altbau_4")
	if a3.is_empty() or a4.is_empty() or a3["kachel"] != Vector2i(8, 13) or a4["kachel"] != Vector2i(8, 10):
		return
	var feld := Rect2i(8, 16, 3, 6)
	for x in range(8, 11):
		for y in range(16, 22):
			var t := Vector2i(x, y)
			if w.strassen.has(t) or w.schienen.has(t) or w.reserviert.has(t) or not w.boden.get(t, "gras") in ["gras", "sand"]:
				return
	var da: Array = map.objs.filter(func(x): return not _weicht(x) and feld.intersects(Rect2i(x["kachel"], Vector2i(int(x["groesse"]), map._tiefe(x)))))
	if not da.all(func(x): return x["id"] == "gewerbe" and int(x["groesse"]) == 3 or x["type"] in HAEUSER and x["owner"] == "city" and not map._im_umbau(x)):
		return
	_angebote_weg(feld.position, 3, 6)
	var ziehen: Array = da.filter(func(x): return x["id"] != "gewerbe")
	for x in ziehen:
		x["kachel"] = Vector2i(-90, -90)
	for x in da:
		if x["id"] == "gewerbe":
			_stelle_um(x, Vector2i(8, 19))
	_stelle_um(a3, Vector2i(8, 15))
	_stelle_um(a4, Vector2i(8, 11))
	w.gassen()
	for x in ziehen:
		_stelle_um(x, _suche(int(x["groesse"])))
	_fertig()

func _fertig() -> void:
	map._welt.baue_landschaft()
	map._welt.speichern()
	map._refresh_all()
	map._layout()

# Einmal je Stadt: Was hinter einer Fabrik oder einem hohen Haus steht und noch der Stadt gehoert, zieht um
func _umzug() -> void:
	var neu := false
	for id in HAEUSER:
		var o: Dictionary = map._find(id)
		if o.is_empty() or STATT.has(id) or o["owner"] != "city" or map._im_umbau(o):
			continue
		var alt: Vector2i = o["kachel"]
		var strafe: float = _verdeckt(alt, int(o["groesse"]), id) + _vorne_fehlt(alt, int(o["groesse"]))
		if strafe <= 0.0:
			continue
		o["kachel"] = Vector2i(-90, -90)
		var k: Vector2i = _suche(int(o["groesse"]))
		if k.x < -90 or _note >= (Vector2(alt) + Vector2.ONE * int(o["groesse"]) / 2.0).distance_to(MITTE) + strafe:
			o["kachel"] = alt
			continue
		_stelle_um(o, k)
		neu = true
	if neu:
		map._welt.baue_landschaft()
		map._welt.speichern()
		map._refresh_all()
		map._layout()

func _stelle_um(o: Dictionary, k: Vector2i) -> void:
	_angebote_weg(k, int(o["groesse"]), map._tiefe(o))
	_hinstellen(o, k)
	o["rect"] = map._welt.flaeche_rect(k, int(o["groesse"]), map._tiefe(o))
	map._place_bau_img(o)

func _nachholen() -> void:
	if _gesucht or fehlen.is_empty():
		return
	_gesucht = true
	fehlen.sort_custom(func(a, b): return PLAETZE.find(a["id"]) < PLAETZE.find(b["id"]))
	var ziehen: Array = []   # aeltere Stadt: staedtische Haeuser machen dem Unipark Platz und ziehen um
	if fehlen[0]["id"] == "unipark" and map._welt.flaeche_frei(PARK_KERN, 4):
		var da: Array = _im_weg(PARK_KERN, 4)
		if da.all(func(x): return x["type"] in HAEUSER and x["owner"] == "city" and not map._im_umbau(x)):
			for x in da:
				ziehen.append([x, x["kachel"]])
				map._welt.objekt_pos.erase(x["id"])
				x["kachel"] = Vector2i(-90, -90)
	for o in fehlen:
		var k: Vector2i = _platz(o)
		if k.x < -90:
			continue
		_angebote_weg(k, int(o["groesse"]), map._tiefe(o))
		_hinstellen(o, k)
		o["kachel"] = k
		o["rect"] = map._welt.flaeche_rect(k, int(o["groesse"]), map._tiefe(o))
		map.objs.append(o)
		map._objekt_ui(o)
		map._place_bau_img(o)
		for z in ziehen if o["id"] == "unipark" else []:
			var x: Dictionary = z[0]
			var neu: Vector2i = _platz(x)
			if neu.x < -90:   # nirgends Platz: dann bleibt es am Rand der Stadt, wo noch etwas frei ist
				neu = _suche(int(x["groesse"]), Vector2(z[1]))
			_stelle_um(x, neu)
	fehlen = []
	map._welt.baue_landschaft()
	map._welt.speichern()
	map._refresh_all()
	map._layout()

func _hinstellen(o: Dictionary, k: Vector2i) -> void:
	var g: int = int(o["groesse"])
	map._welt.objekt_pos[o["id"]] = k
	map._welt.objekt_groesse[o["id"]] = g
	o["kachel"] = k
	var feld := Rect2i(k, Vector2i(g, map._tiefe(o)))
	for i in range(map._welt.land.size() - 1, -1, -1):
		if not map._welt.land_fest(i) and feld.intersects(Rect2i(map._welt.land[i][1], Vector2i.ONE * int(map._welt.land[i][2]))):
			map._welt.land.remove_at(i)

func _angebote_weg(k: Vector2i, g: int, tief: int = 0) -> void:
	for x in map.objs.duplicate():
		if _weicht(x) and Rect2i(k, Vector2i(g, tief if tief > 0 else g)).intersects(Rect2i(_ort(x), Vector2i(int(x["groesse"]), map._tiefe(x)))):
			_weg(x)

# Der naechste freie Platz an der Innenstadt, bei dem eine der beiden vorderen Seiten an der Strasse liegt
# Die Einfahrten und Eingaenge sind in allen Bildern rechts vorne: Dort muss auf ganzer Breite die Strasse liegen
# (Wunsch des Nutzers 27.12.2026)
const OHNE_STRASSE := 25.0
func _vorne_fehlt(k: Vector2i, g: int) -> float:
	return 0.0 if range(g).all(func(i): return map._welt._fahrbar(k + Vector2i(g, i))) else OHNE_STRASSE

func _suche(g: int, mitte: Vector2 = MITTE) -> Vector2i:
	var w = map._welt
	var zu: Dictionary = {}
	for o in map.objs:
		if _weicht(o) or o["id"] == "gewerbegrund_1" and not map._buttons.has(o["id"]):   # das Saegewerk zieht gleich in den Wald
			continue
		var a: Vector2i = _ort(o)
		for x in int(o["groesse"]):
			for y in map._tiefe(o):
				zu[a + Vector2i(x, y)] = true
	for i in w.land.size():
		if w.land_fest(i) or str(w.land[i][0]) == "brunnen" or str(w.land[i][0]).begins_with("box_"):
			for x in int(w.land[i][2]):
				for y in int(w.land[i][2]):
					zu[(w.land[i][1] as Vector2i) + Vector2i(x, y)] = true
	for t in w.boden:   # der Brunnenplatz bleibt frei
		if w.boden[t] == "platz":
			zu[t] = true
	for t in w.wege.keys() + w.radwege.keys() + w.zufahrten.keys():
		zu[t] = true
	var bester := Vector2i(-99, -99)
	var note := INF
	for x in range(-24, 34):
		for y in range(-16, 36):
			var k := Vector2i(x, y)
			var weit: float = (Vector2(k) + Vector2.ONE * g / 2.0).distance_to(mitte)
			if mitte == MITTE and weit < NAH:
				weit = NAH + (NAH - weit) * 0.5
			if mitte == MITTE and x >= 1 and y < 0:   # gern auch rechts und hinter dem Dom (Wunsch des Nutzers 27.12.2026)
				weit -= 4.0
			if weit >= note:
				continue
			var vorne := 0
			for i in g:
				vorne += int(w.strassen.has(k + Vector2i(i, g))) + int(w.strassen.has(k + Vector2i(g, i)))
			if vorne < 2 or not w.flaeche_frei(k, g):
				continue
			if mitte == MITTE:
				weit += _vorne_fehlt(k, g)
			elif mitte == AM_DOM and _vorne_fehlt(k, g) == 0.0:
				weit += 6.0   # diese Plaetze brauchen Feuerwehr, Schule und die anderen
			if weit >= note:
				continue
			if range(g * g).any(func(i): return zu.has(k + Vector2i(i % g, i / g))):
				continue
			if range(g).any(func(i): return zu.has(k + Vector2i(i, g)) or zu.has(k + Vector2i(g, i))):
				weit += 8.0   # direkt davor steht etwas: nur, wenn sonst nichts frei ist
				if weit >= note:
					continue
			if mitte != Vector2(PARK_ORT) + Vector2(2, 0):
				weit += _verdeckt(k, g)
				if weit >= note:
					continue
			note = weit
			bester = k
	_note = note
	return bester

# ---- Moderne Gebaeude ab 2000 und ab 2020 (Wunsch des Nutzers 27.12.2026): am Anfang stehen Haeuser der 1960er ----
const NEUBAU := {2000: 3.0, 2020: 5.0}      # Preis: so oft der Kaufpreis von 1980
const WERT_MAL := {"": 1.0, "2000": 3.0, "2020": 5.0}   # Einnahmen, Wartung und Modernisieren wachsen mit
const CO2_NEU := {"": 0.0, "2000": 6.0, "2020": 10.0}   # t weniger als das Haus der 1960er (Spielwert)

func wert_mal(o: Dictionary) -> float:
	return float(WERT_MAL.get(String(o.get("look", "")), 1.0)) if o["type"] in HAEUSER else 1.0

func co2_neubau(o: Dictionary) -> float:
	return float(CO2_NEU.get(String(o.get("look", "")), 0.0)) if o["type"] in HAEUSER else 0.0

# Welches moderne Gebaeude gibt es gerade, das noch nicht steht? 0 = keines
func _neu_jahr(o: Dictionary) -> int:
	if not o["type"] in HAEUSER:
		return 0
	var j: int = 2020 if map._year() >= 2020 else 2000 if map._year() >= 2000 else 0
	return j if j > int(String(o.get("look", ""))) else 0

func neu_preis(o: Dictionary) -> float:
	return float(map.NEW_BUILDINGS[o["type"]][1]) * float(NEUBAU.get(_neu_jahr(o), 3.0))

func co2_dazu(o: Dictionary) -> float:
	return float(CO2_NEU.get(String(o.get("modern", "")).trim_prefix("neu_"), 0.0)) - co2_neubau(o)

func aktionen(o: Dictionary) -> void:
	var j: int = _neu_jahr(o)
	if j == 0 or o["owner"] != "player" or map._bau_voll():
		return
	var spart: int = int(float(CO2_NEU[str(j)]) - co2_neubau(o))
	map._info.text += "\n\n✨ Neu: ein modernes Gebäude, gut gedämmt und mit Solardach. Es spart %d t CO2 und bringt mehr Geld im Monat." % spart
	map._add_action("✨ Modernes Gebäude bauen, dauert %s" % map._tage_text(map._umbau_tage(o, "neu_%d" % j)), neu_preis(o), func(): map._umbau_start("neu_%d" % j, neu_preis(o)))

func neu_fertig(o: Dictionary) -> String:
	var spart: float = co2_dazu(o)
	o["look"] = String(o["modern"]).trim_prefix("neu_")
	map._cut_co2(spart)
	map._place_bau_img(o)
	return "%s ist jetzt ein modernes Gebäude! CO2 -%d t." % [map.NEW_BUILDINGS[o["type"]][0], int(spart)]

# K.I. sagt es 2000 und 2020 je einmal
func ki_hinweis() -> bool:
	var j: int = 2020 if map._year() >= 2020 else 2000 if map._year() >= 2000 else 0
	if j == 0 or map._ki_gesagt.has("neubau_%d" % j) or map._find("schule").is_empty():
		return false
	map._ki_gesagt["neubau_%d" % j] = true
	map._ki.zeige("🏫 Schule, Krankenhaus, Feuerwehr, Supermarkt und die anderen gibt es jetzt als moderne Gebäude: gut gedämmt und mit Solardach. Gehört dir eines, tippe es an und wähle „Modernes Gebäude bauen“. Sonst kauf es zuerst.")
	return true

# ---- Uhrzeit ----
func offen(id_typ: String) -> bool:
	return uhr >= 8.0 and uhr < (17.0 if id_typ in SCHULEN else 18.0)

func text(o: Dictionary) -> String:
	var typ: String = o["type"]
	if not (typ in HAEUSER or typ in SCHULEN):
		return ""
	if typ in IMMER:
		return "\n⏱ Tag und Nacht im Einsatz."
	var zeit: String = "⏱ %d Uhr" % int(uhr)
	if typ in SCHULEN:
		return "\n" + zeit + ((": Die Kinder sind da." if uhr < 14.0 else ": Die Schule ist aus, ein paar Kinder spielen noch.") if offen(typ) else ": Die Kinder sind zu Hause. Sie kommen um 8 Uhr.")
	return "\n" + zeit + (": offen bis 18 Uhr." if offen(typ) else ": geschlossen. Ab 8 Uhr ist wieder offen.")

func _soll(art: String) -> int:
	if not offen(art):
		return 0
	var n: int = int((KINDER if art in SCHULEN else KUNDEN).get(int(uhr), 0))
	if art in ["feuerwehr", "rettung", "polizei"]:   # nur ein, zwei Leute mit einem Anliegen
		return mini(2, n - 1)
	if art == "supermarkt":   # hier ist immer viel los, die meisten schieben einen Einkaufswagen
		return n * 2 + 1
	return maxi(2, n - 1) if art in ["kindergarten", "bankhaus", "arzt", "apotheke"] else n

# ---- Leute vor dem Haus ----
# Die beiden vorderen Seiten sind eine Linie: s = 0 links unten, g an der vorderen Ecke, g + tief rechts oben
func _punkt(o: Dictionary, s: float) -> Vector2:
	var g: float = o["g"]
	var k := Vector2(o["k"])
	if s <= g:
		return k + Vector2(s, float(o["tief"]) + RAND_AB)
	return k + Vector2(g + float(o.get("ab", RAND_AB)), float(o["tief"]) - (s - g))

func _feld(o: Dictionary, i: int) -> Vector2i:   # Kachel vor dem i-ten Stueck der Linie
	var g: int = o["g"]
	return o["k"] + (Vector2i(i, int(o["tief"])) if i < g else Vector2i(g, int(o["tief"]) - 1 - (i - g)))

func _orte_suchen() -> void:
	var w = map._welt
	var voll: Dictionary = w.land_felder()
	var neu: Dictionary = {}
	for x in map.objs:
		var typ: String = x["type"]
		if not (typ in HAEUSER or typ in SCHULEN) or not map._angebunden(String(x["id"])):
			continue
		var o := {"k": x["kachel"], "g": int(x["groesse"]), "tief": map._tiefe(x), "art": typ}
		if HOF.has(typ) and not w.umbau_orte.has(String(x["id"])):   # beim Umbau bleiben alle draussen am Gehsteig
			o["hof"] = _hof(typ, x, int(o["g"]), int(o["tief"]))
		if typ == "altschule":   # vor dem Eingang liegt der Schulpark: die Kinder sind dort auf dem Weg (ohne Park gleich vor der Tuer)
			var park: bool = w.vorgarten.schulpark().size.y > 0
			o["ab"] = 0.6 if park else RAND_AB
			o["tuer"] = float(o["g"]) + float(o["tief"]) * 0.5
			o["von"] = o["tuer"] - 0.5
			o["bis"] = float(o["g"]) + float(o["tief"]) - 0.1
			neu[x["id"]] = o
			continue
		var n: int = int(o["g"]) + int(o["tief"])
		var frei: Array = range(n).map(func(i):
			var f: Vector2i = _feld(o, i)
			return map._obj_bei(f).is_empty() and w.boden.get(f, "gras") != "wasser" and not w.schienen.has(f) and not voll.has(f))
		var mitte := -1   # Eingang: das Strassenfeld, das der Mitte einer Seite am naechsten liegt
		var weit := 99.0
		for i in n:
			var f: Vector2i = _feld(o, i)
			var quer: float = absf(i + 0.5 - int(o["g"]) / 2.0) if i < int(o["g"]) else absf(i + 0.5 - int(o["g"]) - int(o["tief"]) / 2.0)
			if frei[i] and (w.strassen.has(f) or w.wege.has(f) or w.zufahrten.has(f)) and quer < weit:
				weit = quer
				mitte = i
		if mitte < 0:
			continue
		var von := mitte
		var bis := mitte
		while von > 0 and frei[von - 1]:
			von -= 1
		while bis < n - 1 and frei[bis + 1]:
			bis += 1
		o["tuer"] = mitte + 0.5
		o["von"] = von + 0.2
		o["bis"] = bis + 0.8
		neu[x["id"]] = o
	for l in _leute.duplicate():
		if not neu.has(l["id"]) or neu[l["id"]]["k"] != _orte[l["id"]]["k"]:   # verschoben oder abgerissen
			l["t"].queue_free()
			_leute.erase(l)
	_orte = neu

func _hof(typ: String, x: Dictionary, g: int, tief: int) -> Rect2:
	var mitte := Vector2(g, tief) / 2.0
	if String(x.get("look", "")) == "":
		return Rect2(mitte + HOF[typ].position, HOF[typ].size)
	var ecke: float = 0.28 * float(map._welt.MASSSTAB.get(typ + "_" + String(x["look"]), map._welt.MASSSTAB.get(typ, g)))
	return Rect2(mitte + Vector2(ecke, ecke) - Vector2(0.2, 0.2), Vector2(0.35, 0.35))

func _zufall(r: Rect2) -> Vector2:
	return r.position + Vector2(randf() * r.size.x, randf() * r.size.y)

# Wo am Gehsteig geht es auf den Hof? [Stelle auf der Linie, Punkt auf dem Hof gleich dahinter]
func _einstieg(o: Dictionary) -> Array:
	var r: Rect2 = o["hof"]
	var m: Vector2 = r.get_center()
	var g: float = o["g"]
	if float(o["bis"]) > g:   # rechts liegt die Strasse
		var s: float = clampf(g + float(o["tief"]) - m.y, float(o["von"]), float(o["bis"]))
		return [s, Vector2(r.end.x, m.y)]
	return [clampf(m.x, float(o["von"]), float(o["bis"])), Vector2(m.x, r.end.y)]

# Ab auf den Hof: Kinder laufen dort eine Weile herum, Erwachsene schauen kurz vorbei
func _auf_den_hof(l: Dictionary, o: Dictionary) -> void:
	var ein: Array = _einstieg(o)
	var ziele: Array = [ein[1]]
	for i in (randi_range(3, 6) if o["art"] in SCHULEN else randi_range(1, 2)):
		ziele.append(_zufall(o["hof"]))
	l["s"] = ein[0]
	l["hof"] = {"p": _punkt(o, ein[0]) - Vector2(o["k"]), "ziele": ziele, "zurueck": ein[1], "raus": false}

# Ein Schritt auf dem Hof; am Schluss zurueck auf den Gehsteig
func _hof_schritt(l: Dictionary, o: Dictionary, delta: float) -> void:
	var h: Dictionary = l["hof"]
	var t = l["t"]
	if l["geht"] and not h["raus"]:
		h["ziele"] = []
		l["warten"] = 0.0
	if l["warten"] > 0.0:
		l["warten"] -= delta
		return
	if h["ziele"].is_empty() and not h["raus"]:
		h["raus"] = true
		h["ziele"] = [h["zurueck"], _punkt(o, l["s"]) - Vector2(o["k"])]
	if h["ziele"].is_empty():
		l.erase("hof")
		l["ziel"] = float(o["tuer"]) if l["geht"] else _stelle(o)
		return
	var weg: Vector2 = h["ziele"][0] - h["p"]
	if weg.length() < 0.03:
		h["ziele"].pop_front()
		if not h["raus"]:
			l["warten"] = randf_range(0.2, 1.5) if o["art"] in SCHULEN else randf_range(0.8, 2.5)
		return
	h["p"] += weg.limit_length(t.tempo * delta)
	t.schritt += delta
	t.richtung = Vector2(signf(weg.x), 0) if absf(weg.x) > absf(weg.y) else Vector2(0, signf(weg.y))

func _stelle(o: Dictionary) -> float:
	var um: float = 5.0 if o["art"] == "supermarkt" else 2.0   # hier ist mehr los: die Leute verteilen sich
	return randf_range(maxf(o["von"], o["tuer"] - um), minf(o["bis"], o["tuer"] + um))

func _dazu(id: String, art: String, gleich: bool) -> void:
	var t = Teilnehmer.new()
	var kind: bool = art in SCHULEN
	var schon: Array = _leute.filter(func(l): return l["id"] == id and not l["geht"])
	if kind and art == "kindergarten" and schon.is_empty():   # eine Erwachsene ist immer dabei
		t.figur("mensch_kinderwagen")
	elif kind:
		t.figur((KITAKINDER if art == "kindergarten" else SCHULKINDER).pick_random())
	else:
		var da: Array = schon.map(func(l): return l["wer"])
		var wahl: Array = LEUTE.filter(func(f): return not f in da)
		t.figur(wahl.pick_random() if not wahl.is_empty() else LEUTE.pick_random())
	add_child(t)
	var wagen: Sprite2D = null
	if art == "supermarkt" and t.figur_id != "mensch_kinderwagen" and randf() < 0.75:
		wagen = Sprite2D.new()
		wagen.texture = WAGEN
		wagen.scale = Vector2.ONE * WAGEN_HOCH / WAGEN.get_height()
		t.add_child(wagen)
	var o: Dictionary = _orte[id]
	var l := {"t": t, "id": id, "s": _stelle(o) if gleich else float(o["tuer"]), "ziel": 0.0, "warten": 0.0, "geht": false, "alpha": 1.0 if gleich else 0.0, "wer": t.figur_id, "wagen": wagen, "quer": randf_range(-0.3, 0.3) if o.get("ab", 0.0) > 0.5 else 0.0}
	l["ziel"] = _stelle(o)
	if gleich and o.has("hof") and randf() < 0.6:
		_auf_den_hof(l, o)
		var p: Vector2 = _zufall(o["hof"])
		l["hof"]["p"] = p
	_leute.append(l)

var _runde := 0

func _process(delta: float) -> void:
	if map == null or map._welt == null:
		return
	uhr = fposmod(uhr + delta * maxf(1.0, map.zeit_faktor) / (STUNDE if uhr >= 8.0 and uhr < 18.0 else NACHTSTUNDE), 24.0)
	_takt -= delta
	if _takt <= 0.0:
		_takt = 1.0
		_markt_parkplatz()
		_bahnhof_vorplatz()
		_bahnhof_umlegen()
		if map._welt.bahn != null and not map._plan_mode and not map._buttons.is_empty():
			var b = map._welt.bahn
			b.weiche_setzen()
			_gruende_vom_gleis(b)
			_haeuser_vom_gleis(b)
			_bahnhof_signale(b)
		_runde = (_runde + 1) % 3   # abwechselnd: Zusammen dauert es zu lange fuer ein Bild (29.12.2026)
		if _runde == 2:
			_schulpark_raeumen()
		elif _runde == 1:
			_orte_suchen()
		for id in _orte:
			var da: Array = _leute.filter(func(l): return l["id"] == id and not l["geht"])
			var soll: int = _soll(_orte[id]["art"])
			if da.size() < soll:   # einer nach dem anderen kommt an
				_dazu(id, _orte[id]["art"], false)
			elif da.size() > soll:
				var l: Dictionary = da.pick_random()
				l["geht"] = true
				l["ziel"] = float(_orte[id]["tuer"])
				l["warten"] = 0.0
	for l in _leute.duplicate():
		_schritt(l, delta)

func _schritt(l: Dictionary, delta: float) -> void:
	var t = l["t"]
	var o: Dictionary = _orte[l["id"]]
	var weg: float = l["ziel"] - l["s"]
	if l.has("hof"):
		_hof_schritt(l, o, delta)
	elif l["warten"] > 0.0:
		l["warten"] -= delta
	elif absf(weg) < 0.03:
		if l["geht"]:   # an der Tuer: hinein
			l["alpha"] -= delta * 1.5
			if l["alpha"] <= 0.0:
				_leute.erase(l)
				t.queue_free()
				return
		elif l.get("will_hof", false):
			l["will_hof"] = false
			_auf_den_hof(l, o)
		elif o.has("hof") and randf() < (0.7 if o["art"] in SCHULEN else 0.5):
			l["will_hof"] = true
			l["ziel"] = _einstieg(o)[0]
		else:
			l["ziel"] = _stelle(o)
			l["warten"] = randf_range(0.8, 3.0)
	else:
		l["s"] += signf(weg) * minf(absf(weg), t.tempo * delta)
		t.schritt += delta
		var vor: float = signf(weg)
		t.richtung = Vector2(vor, 0) if l["s"] < float(o["g"]) else Vector2(0, -vor)
	if not l["geht"]:
		l["alpha"] = minf(1.0, l["alpha"] + delta * 1.5)
	t.modulate.a = l["alpha"]
	var w = map._welt
	if not w.verkehr.dran(t, t.hoehe):   # nicht im Bild: nur ab und zu versetzen
		return
	var kachel: Vector2 = Vector2(o["k"]) + l["hof"]["p"] if l.has("hof") else _punkt(o, l["s"]) + Vector2(l["quer"], 0)   # im Schulpark nicht alle in einer Reihe
	var ort: Vector2 = w.iso(kachel)
	var sortier: float = w.verkehr._vor_haeusern(kachel, ort.x, ort.y)
	if l.has("hof") and kachel.x < o["k"].x + float(o["g"]) and kachel.y < o["k"].y + float(o["tief"]):   # auf dem Grund: vor dem Haus zeichnen
		sortier = maxf(sortier, w.mitte_y(Vector2(o["k"]), o["g"], o["tief"]) + 1.0 + ort.y * 0.0001)
	t.position = Vector2(ort.x, sortier)
	t.hoehe = ort.y - sortier
	if l.get("wagen") != null:   # der Einkaufswagen rollt vor den Fuessen her
		var vorn: Vector2 = w.iso(kachel + t.richtung * 0.17) - ort
		l["wagen"].position = Vector2(vorn.x, t.hoehe + vorn.y - WAGEN_HOCH * 0.42)
		l["wagen"].flip_h = vorn.x < 0.0
		l["wagen"].show_behind_parent = vorn.y < 0.0
	t.queue_redraw()
