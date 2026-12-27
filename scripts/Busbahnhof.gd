extends RefCounted
# Busse fahren durch den Busbahnhof (Wunsch des Nutzers 27.12.2026): auf der einen Seite hinein, am Bussteig halten,
# auf der anderen Seite wieder hinaus. Die Strasse zu beiden Seiten baut sich von selbst, nur Busse fahren darauf.
# Verkehr.gd bewegt die Busse, das Bild ohne den gemalten Bus macht tools/busbahnhof_spur.py.

const TYP := "busbahnhof"
const REIHE := 2         # die Fahrspur im Bild liegt in dieser Kachel-Reihe
const HALT := 1          # hier am Bussteig bleibt der Bus stehen
const WEG_MAX := 14      # laenger baut sich die Strasse nicht von selbst
const ALLE_MS := 2000

var map
var _naechste := 0

func _init(m) -> void:
	map = m

func tick() -> void:
	if Time.get_ticks_msec() < _naechste:
		return
	_naechste = Time.get_ticks_msec() + ALLE_MS
	var w = map._welt
	var orte: Array = []
	var nur := {}
	for o in map.objs:
		if o["type"] != TYP:
			continue
		var k: Vector2i = o["kachel"]
		var g: int = int(o["groesse"])
		var ein: Vector2i = k + Vector2i(-1, REIHE)
		var aus: Vector2i = k + Vector2i(g, REIHE)
		if not map._plan_mode and o.get("bus_ort", []) != [k.x, k.y]:   # je Platz einmal: wer die Strasse abreisst, will sie nicht wieder
			o["bus_ort"] = [k.x, k.y]
			_baue(o, [ein, aus])
		for e in o.get("bus_feld", []):
			var t := Vector2i(int(e[0]), int(e[1]))
			if w.strassen.has(t):
				nur[t] = true
		if w.strassen.has(ein) and w.strassen.has(aus) and w.netz.has(ein) and not w.verkehr._fahrt(aus, ein, true).is_empty():
			orte.append({"id": o["id"], "ein": ein, "aus": aus, "halt": k + Vector2i(HALT, REIHE), "spur": range(g).map(func(i): return k + Vector2i(i, REIHE))})
	w.verkehr.setze_busse(orte, nur)

# Strasse von beiden Enden der Fahrspur bis zur naechsten Strasse
func _baue(o: Dictionary, enden: Array) -> void:
	var w = map._welt
	var zu := {}
	var angebot := {}   # Felder der Grundstuecke, die noch zu kaufen sind: sie weichen, wenn es sonst keinen Weg gibt
	for x in map.objs:
		for i in int(x["groesse"]):
			for j in map._tiefe(x):
				var f: Vector2i = (x["kachel"] as Vector2i) + Vector2i(i, j)
				if x["owner"] == "city" and x["type"] == "leer" and (String(x["id"]).begins_with("start_") or String(x["id"]).begins_with("teil_")):
					angebot[f] = x
				else:
					zu[f] = true
	for l in w.land:   # nur Baeume und Felsen weichen
		if not (str(l[0]).begins_with("baum") or str(l[0]) == "felsen"):
			for i in int(l[2]):
				for j in int(l[2]):
					zu[(l[1] as Vector2i) + Vector2i(i, j)] = true
	w._rechne_netz()
	var wege: Array = []
	var schon := {}   # die Strasse fuer das eine Ende darf das andere mitbenutzen
	for t in enden:
		if w._an_strasse(t):
			continue
		var weg: Array = _suche(t, zu.merged(angebot), schon)
		if weg.is_empty() or weg.size() > WEG_MAX:
			weg = _suche(t, zu, schon)
		if weg.is_empty() or weg.size() > WEG_MAX:
			map._show_toast("🚌 In den Busbahnhof passt links oder rechts keine Straße. Verschieb ihn auf einen freieren Platz, dann fahren die Busse hinein.")
			return
		wege.append(weg)
		for f in weg:
			schon[f] = true
	var feld: Array = []
	for weg in wege:
		for f in weg:
			if angebot.has(f) and angebot[f] in map.objs:
				map._obj_entferne(angebot[f])
			w.strassen[f] = true
			w.wege.erase(f)
			var li: int = w.land_index_bei(f)
			if li >= 0:
				w.land.remove_at(li)
			feld.append([f.x, f.y])
	o["bus_feld"] = feld
	if not feld.is_empty():
		w._rechne_netz()
		w._rechne_zufahrten()
		w.baue_landschaft()
		w.queue_redraw()
		w.speichern()

# Kuerzester Weg von t bis zur naechsten Strasse der Stadt, auch ueber Sandboden, nur nicht am Fluss; [] = geht nicht
func _suche(t: Vector2i, zu: Dictionary, schon: Dictionary) -> Array:
	if not _frei(t, zu):
		return []
	var w = map._welt
	var vorher := {t: t}
	var schlange: Array = [t]
	var i := 0
	while i < schlange.size():
		var k: Vector2i = schlange[i]
		i += 1
		for d in [Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1)]:
			var u: Vector2i = k + d
			if schon.has(u) or w._an_strasse(u) and not w.ist_parkplatz(u):
				var weg: Array = [k]
				while vorher[k] != k:
					k = vorher[k]
					weg.append(k)
				return weg
			if not vorher.has(u) and _frei(u, zu):
				vorher[u] = k
				schlange.append(u)
	return []

func _frei(k: Vector2i, zu: Dictionary) -> bool:
	var w = map._welt
	if zu.has(k) or not w.kachel_gueltig(k) or w.strassen.has(k) or w.schienen.has(k) or w.reserviert.has(k) or w.boden.get(k, "gras") == "wasser" or w.zu_nah_am_wasser(k):
		return false
	return w.bahn == null or not (k.x == w.bahn.spalte or Rect2i(w.bahn.bahnhof, Vector2i(4, 4)).has_point(k))
