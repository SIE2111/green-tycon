extends RefCounted
# Schickt Bauarbeiter (Bauarbeiter.gd) dorthin, wo gerade gebaut wird (Wunsch des Nutzers 31.12.2026)

const Arbeiter = preload("res://scripts/Bauarbeiter.gd")
const PROJEKT_ARTEN := {   # wer beim Stadt-Projekt arbeitet
	"bahn": ["hammer", "tragen", "plan", "schaufel"], "gleis2": ["hammer", "schaufel", "tragen", "plan"],
	"seilbahn": ["schaufel", "tragen", "hammer", "plan"],
	"staudamm": ["schaufel", "bohrer", "tragen", "plan"],
	"belag": ["bohrer", "schaufel", "schaufel", "plan"], "glasfaser": ["schaufel", "bohrer", "plan"],
	"erde": ["schaufel", "plan"],
	"fenster": ["tragen", "plan", "hammer"], "solar": ["tragen", "hammer", "plan"],
}
const SONST := ["schaufel", "hammer", "tragen", "plan"]

var map
var _trupps: Dictionary = {}   # Ort als Text -> [Knoten]

func _init(karte) -> void:
	map = karte

func auffrischen() -> void:
	var w = map._welt
	if w == null or w._ebene == null or w.SIM:
		return
	var soll := {}
	for o in map.objs:
		if o.has("kachel") and (o["type"] == "baustelle" or w.umbau_orte.has(String(o["id"]))):
			soll["%s/%s" % [o["id"], o["kachel"]]] = o
	for a in map.gelaende.arbeiten:
		var ort := Vector2(float(a["k"][0]) + float(a["g"]) * 0.5, float(a["k"][1]) + float(a["g"]) + 0.3)
		soll["erde/%s" % ort] = {"id": "erde", "ort": ort}
	if map.turbine.rest() > 0.0 and map.turbine.ort() != Vector2.ZERO:
		soll["turbine"] = {"id": "staudamm", "ort": map.turbine.ort()}
	var p: Dictionary = map.auftraege.stadt.arbeitsort() if map.auftraege != null else {}
	if not p.is_empty():
		soll["projekt/%s/%s" % [p["id"], (p["ort"] as Vector2).snappedf(0.5)]] = p
	for k in _trupps.keys():
		if not soll.has(k):
			for n in _trupps[k]:
				if is_instance_valid(n):
					n.queue_free()
			_trupps.erase(k)
	for k in soll:
		if not _trupps.has(k):
			_trupps[k] = _projekt(w, soll[k]) if soll[k].has("ort") else _haus(w, soll[k])

func _neu(w, art: String, plaetze: Array, nr: int) -> Node2D:
	var n := Arbeiter.new()
	n.welt = w
	n.art = art
	n.plaetze = plaetze
	n.nr = nr
	w._ebene.add_child(n)
	return n

func _frei(w, p: Vector2) -> bool:
	var k := Vector2i(p.floor())
	return w.boden.get(k, "gras") != "wasser" and (map._obj_bei(k).is_empty() or map._obj_bei(k)["id"] in ["unipark", "friedhof"]) and (w.bahn == null or k.x != w.bahn.spalte and not w.bahn.im_weg(k))

# Steht vorne kein Haus davor? Sonst arbeitet er unsichtbar
func _sichtbar(p: Vector2, tief := 3) -> bool:
	for i in range(1, tief + 1):
		var o: Dictionary = map._obj_bei(Vector2i((p + Vector2(i, i)).floor()))
		if not o.is_empty() and o["type"] != "leer" and not map._ist_flach(o):
			return false
	return true

# Vor den beiden Seiten, die man sieht
func _haus(w, o: Dictionary, arten: Array = SONST) -> Array:
	var k := Vector2(o["kachel"])
	var g: float = float(o["groesse"])
	var t: float = float(map._tiefe(o))
	var orte: Array = []
	for i in int(g * 2.0):
		orte.append(k + Vector2(0.3 + i * 0.5, t + 0.2))
	for i in int(t * 2.0):
		orte.append(k + Vector2(g + 0.2, t - 0.3 - i * 0.5))
	orte = orte.filter(func(p): return _frei(w, p))
	for tief in [3, 2, 1]:   # in engen Gassen reicht es, wenn man sie halb sieht
		var gut: Array = orte.filter(func(p): return _sichtbar(p, tief))
		if gut.size() >= 3 or tief == 1:
			return _verteile(w, gut, arten, clampi(int(g), 2, 4), hash(o["id"]))
	return []

func _projekt(w, p: Dictionary) -> Array:
	if p.has("haus"):
		return _haus(w, map._find(p["haus"]), PROJEKT_ARTEN.get(p["id"], SONST))
	var m: Vector2 = p["ort"]
	var orte: Array = []
	for r in [0.45, 0.8, 1.2, 1.7, 2.4, 3.2, 4.0, 5.0, 6.0]:
		for i in 8:
			var q: Vector2 = m + Vector2.from_angle(i * TAU / 8.0 + r) * r
			if orte.size() < 12 and _frei(w, q) and _sichtbar(q) and not w.bahn_nah(q):
				orte.append(q)
	return _verteile(w, orte, PROJEKT_ARTEN.get(p["id"], SONST), 4, hash(p["id"]))

# Jeder bekommt ein paar Stellen nebeneinander, damit sich niemand durch den anderen schiebt
func _verteile(w, orte: Array, arten: Array, zahl: int, nr: int) -> Array:
	var l: Array = []
	zahl = mini(zahl, orte.size())
	for i in zahl:
		var a: int = orte.size() * i / zahl
		var b: int = orte.size() * (i + 1) / zahl
		l.append(_neu(w, arten[i % arten.size()], orte.slice(a, mini(b, a + 4)), absi(nr) % 97 + i))
		if arten[i % arten.size()] in ["schaufel", "bohrer"]:   # wer graebt, hat einen Erdhaufen neben sich
			var h: Node2D = preload("res://scripts/Erdhaufen.gd").new()
			h.nr = absi(nr) % 97 + i
			var ort: Vector2 = orte[a] + Vector2(0.2, -0.22)
			var pos: Vector2 = w.iso(ort)
			h.position = pos if w.verkehr == null else Vector2(pos.x, w.verkehr._vor_haeusern(ort, pos.x, pos.y))
			w._ebene.add_child(h)
			l.append(h)
	return l
