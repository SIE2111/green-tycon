extends RefCounted
# Um jedes staedtische Haus liegt ein gepflegter Gruenstreifen mit Hecke, Blumen und Baeumen, bei Arzt und Bank
# Pflaster mit Blumenkuebeln. Vor der Universitaet liegt der Unipark mit Baenken, Baeumen, Blumen, Pavillon, Kiosk und
# Stadtcafe (Wunsch des Nutzers 27.12.2026). Nur gezeichnet: Der Boden kommt in TileWorld._draw, alles andere sind Knoten.

const GRUEN := ["altschule", "kindergarten", "schule", "krankenhaus", "feuerwehr", "polizei", "rettung", "supermarkt"]
const PFLASTER := ["arzt", "apotheke", "bankhaus"]
const PARK := "unipark"
const AUSSEN := 0.42          # so weit reicht der Streifen ueber das Grundstueck hinaus, wo Platz ist
const SEITEN := [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]
const BLATT := [Color(0.24, 0.4, 0.2), Color(0.31, 0.49, 0.25), Color(0.4, 0.58, 0.31)]

# Unipark, 7x5 Kacheln: links wie unten beschrieben, rechts ein kleiner See mit Rundweg. Links: hinten 1 Kachel Vorplatz der Universitaet, davor 4x4, Masse ab deren hinterer Ecke.
# Die Wege kreuzen sich bei 2.5/2.5. Wo der feste Platz schon belegt war, ist er nur 4x4.
const WEG := 2.5
const CAFE := [Vector2(0.88, 0.88), 1.65]
const PAVILLON := [Vector2(3.4, 0.95), 1.1]
const KIOSK := [Vector2(3.4, 3.3), 0.95]
const BAENKE := [Vector2i(1, 3)]   # keine auf dem Querweg am Cafe: dort gingen die Leute durch die Bank (Wunsch des Nutzers 28.12.2026)
const DINGE := [["gartentisch", Vector2(0.4, 1.98), 0.9], ["gartentisch", Vector2(1.25, 1.98), 0.9], ["gartentisch", Vector2(1.98, 0.7), 0.9],
	["beet_rosen", Vector2(0.75, 3.1), 0.6], ["beet_wildblumen", Vector2(3.35, 1.98), 0.6], ["beet_tulpen", Vector2(2.0, 3.75), 0.45],
	["baum_laub", Vector2(0.4, 3.6), 0.75], ["baum_laub", Vector2(3.75, 0.25), 0.8], ["baum_laub", Vector2(2.0, 0.2), 0.7],
	["laterne", Vector2(1.95, 3.05), 0.45], ["laterne", Vector2(3.05, 1.95), 0.45]]

# auf dem Vorplatz, Masse ab der hinteren Ecke des ganzen Parks
const VORPLATZ := [["beet_wildblumen", Vector2(1.45, 0.72), 0.55], ["beet_rosen", Vector2(3.0, 0.8), 0.45], ["laterne", Vector2(2.02, 0.62), 0.45], ["laterne", Vector2(3.9, 0.62), 0.45]]
const VORBAENKE := [Vector2i(0, 0), Vector2i(3, 0)]
const SEE := Vector2(5.45, 3.2)      # Mitte des Sees ab der hinteren Ecke des ganzen Parks
const SEE_DINGE := [["baum_laub", Vector2(4.25, 0.75), 0.75], ["baum_laub", Vector2(6.75, 1.45), 0.8], ["baum_laub", Vector2(6.8, 4.8), 0.7], ["baum_laub", Vector2(3.95, 4.7), 0.65],
	["beet_tulpen", Vector2(5.45, 0.8), 0.5], ["beet_rosen", Vector2(6.3, 0.8), 0.45], ["laterne", Vector2(4.1, 2.3), 0.45], ["laterne", Vector2(6.8, 4.15), 0.45]]
const SEE_BAENKE := [Vector2i(4, 1), Vector2i(4, 4), Vector2i(6, 4), Vector2i(5, 1)]

# Kleiner Park vor dem Eingang der Alten Schule, 2 Kacheln breit (Wunsch des Nutzers 27.12.2026). Masse ab seiner hinteren Ecke,
# y zaehlt ab dem hinteren Rand, bei [.., true] ab dem vorderen.
const SCHULE := "altschule"
const SCHULPARK := [["baum_laub", Vector2(0.45, 0.3), 0.62, false], ["baum_laub", Vector2(1.68, 0.42), 0.68, false], ["baum_laub", Vector2(1.7, -0.3), 0.66, true],
	["baum_laub", Vector2(0.45, -0.22), 0.55, true], ["beet_tulpen", Vector2(1.62, 1.02), 0.42, false], ["laterne", Vector2(1.32, 0.2), 0.42, false]]

var w                         # TileWorld
var baenke: Array = []        # [Kachel, Knoten]: darauf setzen sich Leute (Verkehr._baenke_suchen)
var _knoten: Array = []
var _stand := 0
var _grenzen: Array = []      # Stadtcafe und Pavillon fuer die Zeichenreihenfolge

func _init(welt = null) -> void:
	w = welt

func _voll(k: Vector2i, haeuser: Dictionary) -> bool:
	return haeuser.has(k) or w.strassen.has(k) or w.wege.has(k) or w.radwege.has(k) or w.schienen.has(k) or haeuser["land"].has(k) \
		or w.boden.get(k, "gras") != "gras" or w.bahn != null and (k.x == w.bahn.spalte or w.bahn.im_weg(k))

# Wo der kleine Schulpark liegt (leer = kein Platz). alles = auch Baeume und Beete duerfen dort noch stehen
func schulpark(alles: bool = false) -> Rect2i:
	if not w.haus_flaechen.has(SCHULE) or w.leere_plaetze.has(SCHULE):
		return Rect2i()
	var haeuser := {}
	for oid in w.haus_flaechen:
		var x: Array = w.haus_flaechen[oid]
		for i in int(x[1]) * int(x[2]):
			haeuser[x[0] + Vector2i(i % int(x[1]), i / int(x[1]))] = true
	haeuser["land"] = w.land_felder()
	var h: Array = w.haus_flaechen[SCHULE]
	var ecke: Vector2i = h[0] + Vector2i(int(h[1]), 0)
	var tief := 0
	while tief < int(h[2]):
		for x in 2:
			var t: Vector2i = ecke + Vector2i(x, tief)
			var land: int = w.land_index_bei(t)
			if _voll(t, haeuser) and not (alles and land >= 0 and not w.land_fest(land) and not (haeuser.has(t) or w.strassen.has(t) or w.wege.has(t) or w.radwege.has(t) or w.schienen.has(t)) and w.boden.get(t, "gras") == "gras"):
				return Rect2i(ecke, Vector2i(2, tief)) if tief >= 2 else Rect2i()
		tief += 1
	return Rect2i(ecke, Vector2i(2, tief))

func _schulpark_boden() -> void:
	var p: Rect2i = schulpark()
	if p.size.y == 0:
		return
	var a := Vector2(p.position)
	var e := Vector2(p.end)
	var h: Array = w.haus_flaechen[SCHULE]
	w._fuelle(a, e, "hecke_rand")
	_rasen(a + Vector2(0, 0.03), e - Vector2.ONE * 0.03)
	var tor: float = h[0].y + h[2] * 0.5
	for art in [["pfad_rand", 0.03], ["pfad", 0.0]]:   # von der Schultuer in den Park und nach hinten zur Strasse
		var r: float = 0.2 + art[1]
		w._fuelle(Vector2(a.x + 1.0 - r, a.y - 0.05), Vector2(a.x + 1.0 + r, tor + r), art[0])
		w._fuelle(Vector2(a.x - float(w.haus_einzug.get(SCHULE, 0.0)) - 0.05, tor - r), Vector2(a.x + 1.0 + r, tor + r), art[0])
	w._stapel_zeichnen()
	_hecke(Vector2(e.x - 0.08, a.y + 0.08), Vector2(e.x - 0.08, e.y - 0.08))
	_hecke(Vector2(a.x + 0.1, e.y - 0.08), Vector2(e.x - 0.08, e.y - 0.08))
	w._stapel_zeichnen()

func _schulpark_dinge() -> void:
	var p: Rect2i = schulpark()
	if p.size.y == 0:
		return
	for d in SCHULPARK:
		_ding(d[0], Vector2(p.position) + Vector2(d[1].x, d[1].y + (p.size.y if d[3] else 0)), d[2])
	for b in [Vector2i(1, p.size.y - 1), Vector2i(0, 0)]:
		baenke.append([p.position + b, _ding("bank", Vector2(p.position + b) + (Vector2(0.55, 0.35) if b.x == 1 else Vector2(0.4, 0.82)), 1.0)])

# Alle Haeuser mit Streifen: [id, hintere Ecke, vordere Ecke, Rand bis zum gezeichneten Haus]
func _flaechen() -> Array:
	var haeuser := {}
	for oid in w.haus_flaechen:
		var h: Array = w.haus_flaechen[oid]
		for x in int(h[1]):
			for y in int(h[2]):
				haeuser[h[0] + Vector2i(x, y)] = true
	haeuser["land"] = w.land_felder()
	var l: Array = []
	for oid in GRUEN + PFLASTER + [PARK]:
		if not w.haus_flaechen.has(oid) or w.leere_plaetze.has(oid) or not w._knoten.has(oid):
			continue
		var h: Array = w.haus_flaechen[oid]
		var k: Vector2i = h[0]
		var a := Vector2(k)
		var e: Vector2 = a + Vector2(h[1], h[2])
		if oid != PARK:
			for d in SEITEN:
				var frei := true
				for i in int(h[2] if d.x != 0 else h[1]):
					var t: Vector2i = k + (Vector2i(int(h[1]) if d.x > 0 else -1, i) if d.x != 0 else Vector2i(i, int(h[2]) if d.y > 0 else -1))
					frei = frei and not _voll(t, haeuser)
				if d.x > 0 and oid == SCHULE and schulpark().size.y > 0:
					continue
				if frei and d.x + d.y > 0:
					e += Vector2(d) * AUSSEN
				elif frei:
					a += Vector2(d) * AUSSEN
		l.append([oid, a, e, float(w.haus_einzug.get(oid, 0.0))])
	return l

# ---- Boden (aus TileWorld._draw, vor den Wegen: so bleibt in der Hecke von selbst eine Luecke fuer den Eingang) ----
func zeichne_boden() -> void:
	for f in _flaechen():
		var a: Vector2 = f[1]
		var e: Vector2 = f[2]
		if f[0] in PFLASTER:
			w._fuelle(a, e, "bordstein")
			w._fuelle(a + Vector2.ONE * 0.04, e - Vector2.ONE * 0.04, "platz", 1.45)   # heller als die Strasse
			continue
		w._fuelle(a, e, "hecke_rand")
		_rasen(a + Vector2.ONE * 0.03, e - Vector2.ONE * 0.03)
		w._stapel_zeichnen()
		if f[0] == PARK:
			var s: float = e.y - a.y - 4.0   # 1 = mit Vorplatz
			_wege(a, s, e.x - a.x)
			w._stapel_zeichnen()
			for y in [[0.05 if s < 0.5 else -0.5, WEG - 0.4], [WEG + 0.4, 3.95]]:   # offen an den Eingaengen und zur Universitaet
				_hecke(a + Vector2(0.08, y[0] + s), a + Vector2(0.08, y[1] + s))
				if e.x - a.x < 5.0:
					_hecke(a + Vector2(3.92, y[0] + s), a + Vector2(3.92, y[1] + s))
				if s < 0.5:
					_hecke(a + Vector2(y[0], 0.08), a + Vector2(y[1], 0.08))
				_hecke(a + Vector2(maxf(0.05, y[0]), 3.92 + s), a + Vector2(y[1], 3.92 + s))
			if e.x - a.x > 5.0:   # mit See
				_hecke(a + Vector2(3.95, 4.92), a + Vector2(6.92, 4.92))
				_hecke(a + Vector2(6.92, 0.5), a + Vector2(6.92, 4.92))
		else:
			var i: Vector2 = a + Vector2.ONE * 0.08
			var j: Vector2 = e - Vector2.ONE * 0.08
			_hecke(i, Vector2(j.x, i.y))
			_hecke(i, Vector2(i.x, j.y))
			if f[0] in ["feuerwehr", "rettung", "polizei", "krankenhaus"]:   # vorne frei und gepflastert: dort fahren die Wagen hinaus
				var h: Array = w.haus_flaechen[f[0]]
				var x: float = h[0].x + h[1]
				if w.strassen.has(Vector2i(int(x), h[0].y + int(h[2]) / 2)):
					var bis: float = x + (0.02 if w._modern(Vector2i(int(x), h[0].y + int(h[2]) / 2)) else 0.24)
					w._fuelle(Vector2(x - f[3] - 0.1, h[0].y + f[3] + 0.04), Vector2(bis, h[0].y + int(h[2]) - f[3] - 0.04), "platz")
				w._stapel_zeichnen()
				continue
			if f[0] == SCHULE and schulpark().size.y > 0:
				w._stapel_zeichnen()
				_schulpark_boden()
			else:
				_hecke(Vector2(j.x, i.y), j)
			_hecke(Vector2(i.x, j.y), j)
		w._stapel_zeichnen()

# Gemaehter Rasen: heller als die Wiese, mit Streifen
func _rasen(a: Vector2, e: Vector2) -> void:
	var x: float = a.x
	var i := 0
	while x < e.x - 0.001:
		var bis: float = minf(e.x, x + 0.25)
		w._fuelle(Vector2(x, a.y), Vector2(bis, e.y), "gras_schoen", 1.28 if i % 2 == 0 else 1.16)
		x = bis
		i += 1

func _wege(ecke: Vector2, s: float, breit: float) -> void:
	var a: Vector2 = ecke + Vector2(0, s)
	for art in [["pfad_rand", 0.03], ["pfad", 0.0]]:
		var r: float = 0.22 + art[1]
		w._fuelle(ecke + Vector2(WEG - r, 0), a + Vector2(WEG + r, 4), art[0])
		if s > 0.5:
			w._fuelle(ecke, ecke + Vector2(breit, 0.42 + art[1]), art[0])
		if breit > 5.0:   # Rundweg um den See
			var ring := PackedVector2Array()
			for i in 40:
				ring.append(w.iso(ecke + SEE + Vector2.from_angle(TAU * i / 40.0) * (1.42 + art[1])))
			w._form(ring, w.BODEN_FARBE[art[0]])
		w._fuelle(a + Vector2(0, WEG - r), a + Vector2(4, WEG + r), art[0])
		var rund := PackedVector2Array()   # kleiner runder Platz in der Mitte
		for i in 24:
			rund.append(w.iso(a + Vector2(WEG, WEG) + Vector2.from_angle(TAU * i / 24.0) * (0.55 + art[1])))
		w._form(rund, w.BODEN_FARBE[art[0]])
		w._fuelle(a + Vector2(0.05, 1.6), a + Vector2(1.7, 2.3), art[0])   # Terrasse vor dem Cafe
		w._fuelle(a + Vector2(1.6, 0.25), a + Vector2(2.3, 2.3), art[0])

# Niedrige Hecke aus runden Blattbueschen
func _hecke(a: Vector2, b: Vector2) -> void:
	var n: int = maxi(2, int(a.distance_to(b) / 0.085))
	for lage in 3:
		for i in n + 1:
			var p: Vector2 = w.iso(a.lerp(b, float(i) / n))
			var h: int = absi(hash(Vector2i(roundi(p.x), roundi(p.y)) + Vector2i(lage, 0)))
			var r: float = [6.0, 5.0, 3.0][lage] + float(h % 5) * 0.35
			var m: Vector2 = p + Vector2(float(h % 7) - 3.0, [-2.0, -5.0, -8.0][lage] + float(h % 3)) * Vector2(0.6, 1.0)
			var punkte := PackedVector2Array()
			for j in 8:
				punkte.append(m + Vector2.from_angle(TAU * j / 8.0) * Vector2(r, r * 0.8))
			w._form(punkte, BLATT[lage])

# Allee (Wunsch des Nutzers): Baeume zu beiden Seiten der doppelten Strasse (TileWorld.haupt_y).
# Sie stehen am Strassenrand und nehmen keinen Baugrund weg.
const ALLEE_X := [-7, 7]      # von, bis (Kacheln)

func _allee() -> Array:
	var orte: Array = []
	var x: float = ALLEE_X[0] + 0.25
	while x < ALLEE_X[1]:
		for seite in [[0.02, -1], [0.98, 1]]:
			var unten: int = 1 if int(seite[1]) > 0 and w.ist_doppelt(int(floor(x))) else 0
			var k := Vector2i(int(floor(x)), w.haupt_y() + unten)
			var p := Vector2(x, k.y + float(seite[0]))
			var n: Vector2i = k + Vector2i(0, int(seite[1]))
			if w.strassen.has(k) and not (w.strassen.has(n) or w.wege.has(n) or w.radwege.has(n) or w.schienen.has(k)) and _platz(p, 0.2):
				orte.append(p)
		x += 1.25
	return orte + _dom_allee()

# Allee zwischen Rathaus und Dom (Wunsch des Nutzers 28.12.2026): zu beiden Seiten der Strasse dazwischen
func _dom_allee() -> Array:
	var orte: Array = []
	if not w.haus_flaechen.has("rathaus") or not w.haus_flaechen.has("dom"):
		return orte
	var r: Array = w.haus_flaechen["rathaus"]
	var d: Array = w.haus_flaechen["dom"]
	var y: int = int(r[0].y) - 1
	if int(d[0].y) + int(d[2]) != y:   # die beiden stehen nicht an derselben Strasse
		return orte
	var von: int = mini(int(r[0].x), int(d[0].x))
	if w.haus_flaechen.has("uni") and int(w.haus_flaechen["uni"][0].y) - 1 == y:   # weiter bis zur Universitaet (Wunsch des Nutzers 28.12.2026)
		von = mini(von, int(w.haus_flaechen["uni"][0].x))
	var x: float = von + 0.25
	while x < maxi(int(r[0].x) + int(r[1]), int(d[0].x) + int(d[1])):
		for seite in [[0.02, -1], [0.98, 1]]:
			var k := Vector2i(int(floor(x)), y)
			var n: Vector2i = k + Vector2i(0, int(seite[1]))
			var p := Vector2(x, y + float(seite[0]))
			if w.strassen.has(k) and not (w.strassen.has(n) or w.wege.has(n) or w.radwege.has(n) or w.schienen.has(k)) and _platz(p, 0.2):
				orte.append(p)
		x += 1.25
	return orte

# ---- Baeume, Blumen, Baenke, Cafe ----
func auffrischen() -> void:
	var f: Array = _flaechen()
	var jahr: int = w.verkehr._jahr if w.verkehr != null else 1980
	var stufe: String = "_2020" if jahr >= 2020 else "_2000" if jahr >= 2000 else ""
	var allee: Array = _allee()
	var stand: int = hash([f, allee, w.land.filter(func(l): return str(l[0]).begins_with("dorf_haus")), schulpark(), w.stiche, stufe, f.map(func(x): return w._knoten[x[0]].get_instance_id())])
	if stand == _stand:
		return
	_stand = stand
	for n in _knoten:
		if is_instance_valid(n):
			n.queue_free()
	_knoten = []
	baenke = []
	_grenzen = []
	for p in allee:
		_ding("baum_laub", p, 0.6)
	_schulpark_dinge()
	for x in f:
		if x[0] == PARK:
			_park(Vector2i(x[1]), stufe, int(x[2].y - x[1].y) - 4, x[2].x - x[1].x > 5.0)
		else:
			_schmuck(x)
	if w.verkehr != null:
		w.verkehr._bank_takt = 0.0   # die neuen Baenke gleich suchen

func grenzen() -> Array:
	return _grenzen

func _schmuck(f: Array) -> void:
	var a: Vector2 = f[1]
	var e: Vector2 = f[2]
	var h: Array = w.haus_flaechen[f[0]]
	var haus_a: Vector2 = Vector2(h[0]) + Vector2.ONE * float(f[3])
	var haus_e: Vector2 = Vector2(h[0]) + Vector2(h[1], h[2]) - Vector2.ONE * float(f[3])
	var links: float = e.y - haus_e.y      # Breite des Streifens vorne links und vorne rechts
	var rechts: float = e.x - haus_e.x
	var kuebel: bool = f[0] in PFLASTER
	var frei: bool = f[0] in ["feuerwehr", "rettung", "polizei"]
	var orte: Array = []
	for i in [0.08, 0.3, 0.72, 0.94]:
		orte.append([Vector2(lerpf(a.x, e.x, i), haus_e.y + links * 0.45), links])
		orte.append([Vector2(haus_e.x + rechts * 0.45, lerpf(a.y, e.y, i)), rechts])
	var nr := 0
	for o in orte:
		nr += 1
		var p: Vector2 = o[0]
		var ecke: bool = p.x < haus_a.x or p.y < haus_a.y   # neben dem Haus: dort ist Platz fuer einen Baum
		if float(o[1]) < 0.2 or not _platz(p, 0.34) or frei and not ecke or p.x > haus_e.x and p.y > haus_e.y and nr % 2 == 0:
			continue
		if kuebel:
			_ding("blumenkuebel", p, 0.3, haus_e, f[0])
		elif ecke:
			_ding("baum_laub", p, 0.62, haus_e, f[0])
		else:
			_ding(["beet_tulpen", "beet_rosen", "beet_wildblumen"][nr % 3], p, minf(0.5, float(o[1]) * 0.95), haus_e, f[0])

# Nicht auf dem Weg zur Tuer
func _platz(p: Vector2, weit: float) -> bool:
	for l in w.land:   # Siedlungshaeuser sind breiter als ihre Kachel: kein Baum und kein Beet vor ihrer Wand
		if str(l[0]).begins_with("dorf_haus"):
			var ab: Vector2 = (p - Vector2(l[1]) - Vector2(0.5, 0.5)).abs()
			if maxf(ab.x, ab.y) < 1.6:
				return false
	for s in w.stiche:
		if Geometry2D.get_closest_point_to_segment(p, s[0], s[1]).distance_to(p) < weit + 0.1:
			return false
	return not w.zufahrten.has(Vector2i(p.floor()))

# Ein Ding mitten auf dem Punkt p; mass = Breite in Kacheln
func _ding(id: String, p: Vector2, mass: float, haus_e := Vector2.INF, oid: String = "") -> Node2D:
	var n: Node2D = w._zeige_landschaft(id, Vector2i.ZERO, 1)
	if n.has_meta("y0"):
		n.remove_meta("y0")
	if id in ["laterne", "pergola"]:   # auch ihr Rasenfleck wird bei Smog grau
		w._als_baum(n, w._baum_mat)
	n.scale *= mass
	var ganz: float = mass * float(w.MOEBEL_MASS.get(id, 1.0))
	n.position = w.iso(p) + Vector2(0, w.KACHEL_H / 2.0 * ganz)
	if haus_e != Vector2.INF:   # vor einer Seite des Hauses: auch davor gezeichnet
		var y: float = n.position.y
		if p.x > haus_e.x or p.y > haus_e.y:
			y = maxf(y, w._knoten[oid].position.y + 0.5 + y * 0.0001)
		if n is Sprite2D:
			n.offset.y -= (y - n.position.y) / n.scale.y
			n.position.y = y
	_knoten.append(n)
	return n

func _haus(bilder: Array, ort: Array, k: Vector2i) -> bool:
	for id in bilder:
		if not ResourceLoader.exists(w.GEBAEUDE_PFAD % [id, 1]):
			continue
		var g: float = ort[1]
		var mitte: Vector2 = Vector2(k) + ort[0]
		var s: Sprite2D = w._sprite(load(w.GEBAEUDE_PFAD % [id, 1]), 1)
		s.scale *= g
		s.position = w.iso(mitte + Vector2.ONE * g / 2.0)
		w._ebene.add_child(s)
		_knoten.append(s)
		_grenze(mitte, g, s.position.y)
		return true
	return false

func _grenze(mitte: Vector2, g: float, y: float) -> void:
	var a: Vector2 = mitte - Vector2.ONE * g / 2.0
	var e: Vector2 = mitte + Vector2.ONE * g / 2.0
	_grenzen.append([a, e, w.iso(Vector2(a.x, e.y)).x, w.iso(Vector2(e.x, a.y)).x, y])

func _park(ecke: Vector2i, stufe: String, s: int, see: bool) -> void:
	var k: Vector2i = ecke + Vector2i(0, s)
	if s > 0:
		for d in VORPLATZ:
			_ding(d[0], Vector2(ecke) + d[1], d[2])
		for b in VORBAENKE:
			baenke.append([ecke + b, _ding("bank", Vector2(ecke + b) + Vector2(0.5, 0.62), 1.0)])
	if see:
		var n: Node2D = _ding("teich", Vector2(ecke) + SEE, 2.3)
		if n is Sprite2D:   # liegt flach: alle Leute gehen davor
			n.offset.y += 150.0 / n.scale.y
			n.position.y -= 150.0
		for d in SEE_DINGE:
			_ding(d[0], Vector2(ecke) + d[1], d[2])
		for b in SEE_BAENKE:
			baenke.append([ecke + b, _ding("bank", Vector2(ecke + b) + (Vector2(0.5, 0.45) if b.y < 3 else Vector2(0.5, 0.75)), 1.0)])
	_haus(["stadtcafe" + stufe, "stadtcafe", "eiscafe"], CAFE, k)
	if not _haus(["pavillon"], PAVILLON, k):   # bis das Bild da ist: die Pergola
		var n: Node2D = _ding("pergola", Vector2(k) + PAVILLON[0], PAVILLON[1])
		_grenze(Vector2(k) + PAVILLON[0], PAVILLON[1], n.position.y)
	_haus(["kiosk" if stufe == "" else "kiosk_2000", "kiosk", "wuerstelbude"], KIOSK, k)
	for d in DINGE:
		_ding(d[0], Vector2(k) + d[1], d[2])
	for b in BAENKE:
		baenke.append([k + b, _ding("bank", Vector2(k + b) + Vector2(0.5, 0.5), 1.0)])
