extends RefCounted
# Um jedes staedtische Haus liegt ein gepflegter Gruenstreifen mit Hecke, Blumen und Baeumen, bei Arzt und Bank
# Pflaster mit Blumenkuebeln. Vor der Universitaet liegt der Unipark mit Baenken, Baeumen, Blumen, Pavillon, Kiosk und
# Stadtcafe (Wunsch des Nutzers 27.12.2026). Nur gezeichnet: Der Boden kommt in TileWorld._draw, alles andere sind Knoten.

const GRUEN := ["altschule", "kindergarten", "schule", "krankenhaus", "feuerwehr", "polizei", "rettung", "supermarkt"]
const PFLASTER := ["arzt", "bankhaus"]
const PARK := "unipark"
const AUSSEN := 0.42          # so weit reicht der Streifen ueber das Grundstueck hinaus, wo Platz ist
const SEITEN := [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]
const BLATT := [Color(0.24, 0.4, 0.2), Color(0.31, 0.49, 0.25), Color(0.4, 0.58, 0.31)]

# Unipark, 4x4 Kacheln, Masse ab der hinteren Ecke. Die Wege kreuzen sich bei 2.5/2.5.
const WEG := 2.5
const CAFE := [Vector2(0.88, 0.88), 1.65]
const PAVILLON := [Vector2(3.4, 0.95), 1.1]
const KIOSK := [Vector2(3.4, 3.3), 0.95]
const BAENKE := [Vector2i(1, 3), Vector2i(3, 2), Vector2i(1, 2)]
const DINGE := [["gartentisch", Vector2(0.4, 1.98), 0.9], ["gartentisch", Vector2(1.25, 1.98), 0.9], ["gartentisch", Vector2(1.98, 0.7), 0.9],
	["beet_rosen", Vector2(0.75, 3.1), 0.6], ["beet_wildblumen", Vector2(3.35, 1.98), 0.6], ["beet_tulpen", Vector2(2.0, 3.75), 0.45],
	["baum_laub", Vector2(0.4, 3.6), 0.75], ["baum_laub", Vector2(3.75, 0.25), 0.8], ["baum_laub", Vector2(2.0, 0.2), 0.7],
	["laterne", Vector2(1.95, 3.05), 0.45], ["laterne", Vector2(3.05, 1.95), 0.45]]

var w                         # TileWorld
var baenke: Array = []        # [Kachel, Knoten]: darauf setzen sich Leute (Verkehr._baenke_suchen)
var _knoten: Array = []
var _stand := 0
var _grenzen: Array = []      # Stadtcafe und Pavillon fuer die Zeichenreihenfolge

func _init(welt = null) -> void:
	w = welt

func _voll(k: Vector2i, haeuser: Dictionary) -> bool:
	return haeuser.has(k) or w.strassen.has(k) or w.wege.has(k) or w.radwege.has(k) or w.schienen.has(k) or w.land_index_bei(k) >= 0 \
		or w.boden.get(k, "gras") != "gras" or w.bahn != null and k.x == w.bahn.spalte

# Alle Haeuser mit Streifen: [id, hintere Ecke, vordere Ecke, Rand bis zum gezeichneten Haus]
func _flaechen() -> Array:
	var haeuser := {}
	for oid in w.haus_flaechen:
		var h: Array = w.haus_flaechen[oid]
		for x in int(h[1]):
			for y in int(h[2]):
				haeuser[h[0] + Vector2i(x, y)] = true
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
			w._fuelle(a + Vector2.ONE * 0.04, e - Vector2.ONE * 0.04, "platz")
			continue
		w._fuelle(a, e, "hecke_rand")
		_rasen(a + Vector2.ONE * 0.03, e - Vector2.ONE * 0.03)
		w._stapel_zeichnen()
		if f[0] == PARK:
			_wege(a)
			w._stapel_zeichnen()
			for y in [[0.05, WEG - 0.4], [WEG + 0.4, 3.95]]:   # offen an den vier Eingaengen
				_hecke(a + Vector2(0.08, y[0]), a + Vector2(0.08, y[1]))
				_hecke(a + Vector2(3.92, y[0]), a + Vector2(3.92, y[1]))
				_hecke(a + Vector2(y[0], 0.08), a + Vector2(y[1], 0.08))
				_hecke(a + Vector2(y[0], 3.92), a + Vector2(y[1], 3.92))
		else:
			var i: Vector2 = a + Vector2.ONE * 0.08
			var j: Vector2 = e - Vector2.ONE * 0.08
			_hecke(i, Vector2(j.x, i.y))
			_hecke(i, Vector2(i.x, j.y))
			if f[0] in ["feuerwehr", "rettung", "polizei"]:   # vorne frei: dort fahren die Wagen hinaus
				w._stapel_zeichnen()
				continue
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

func _wege(a: Vector2) -> void:
	for art in [["pfad_rand", 0.03], ["pfad", 0.0]]:
		var r: float = 0.22 + art[1]
		w._fuelle(a + Vector2(WEG - r, 0), a + Vector2(WEG + r, 4), art[0])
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

# ---- Baeume, Blumen, Baenke, Cafe ----
func auffrischen() -> void:
	var f: Array = _flaechen()
	var jahr: int = w.verkehr._jahr if w.verkehr != null else 1980
	var stufe: String = "_2020" if jahr >= 2020 else "_2000" if jahr >= 2000 else ""
	var stand: int = hash([f, w.stiche, stufe, f.map(func(x): return w._knoten[x[0]].get_instance_id())])
	if stand == _stand:
		return
	_stand = stand
	for n in _knoten:
		if is_instance_valid(n):
			n.queue_free()
	_knoten = []
	baenke = []
	_grenzen = []
	for x in f:
		if x[0] == PARK:
			_park(Vector2i(x[1]), stufe)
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

func _park(k: Vector2i, stufe: String) -> void:
	_haus(["stadtcafe" + stufe, "stadtcafe", "eiscafe"], CAFE, k)
	if not _haus(["pavillon"], PAVILLON, k):   # bis das Bild da ist: die Pergola
		var n: Node2D = _ding("pergola", Vector2(k) + PAVILLON[0], PAVILLON[1])
		_grenze(Vector2(k) + PAVILLON[0], PAVILLON[1], n.position.y)
	_haus(["kiosk" if stufe == "" else "kiosk_2000", "kiosk", "wuerstelbude"], KIOSK, k)
	for d in DINGE:
		_ding(d[0], Vector2(k) + d[1], d[2])
	for b in BAENKE:
		baenke.append([k + b, _ding("bank", Vector2(k + b) + Vector2(0.5, 0.5), 1.0)])
