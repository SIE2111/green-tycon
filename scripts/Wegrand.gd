extends RefCounted
# Laternen am Fussweg aus Asphalt und Verkehrstafeln wie in Oesterreich (Wuensche des Nutzers 1.1.2027), nur Schmuck.
# Alles stellt sich von selbst auf: Verkehr.gd ruft setze(), neu gerechnet wird nur, wenn sich am Wegenetz etwas aendert.
# Bilder: tools/weglampe.py, tools/schilder.py

const BILD := "res://assets/schilder/%s.png"
const LAMPE := preload("res://assets/landschaft/weglampe.png")
const LAMPE_FUSS := Vector2(80, 293)
const LAMPE_MASS := 0.2
const LAMPE_ALLE := 3                # jedes dritte Feld
const TAFEL := 17.0                  # so breit, Menschen sind 36 hoch
const MAST := 30.0
const HINTEN := {"vorrang": "hinten_vorrang", "einfahrt_verboten": "hinten_rund", "tempo30": "hinten_rund", "tempo50": "hinten_rund", "tempo100": "hinten_rund", "tempo130": "hinten_rund"}   # alle anderen: hinten_drei

class Tafel extends Node2D:
	var bild: Texture2D
	var hoehe := 0.0
	var links := false   # Pfeil der Einbahn zeigt nach links
	func _draw() -> void:
		draw_line(Vector2(0, hoehe), Vector2(0, hoehe - MAST), Color(0.24, 0.25, 0.27), 2.6)
		draw_line(Vector2(-0.3, hoehe), Vector2(-0.3, hoehe - MAST), Color(0.68, 0.70, 0.73), 1.4)
		if links:
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1, 1))
		draw_texture_rect(bild, Rect2(-TAFEL / 2.0, hoehe - MAST - TAFEL * 0.62, TAFEL, TAFEL), false)

var v                                 # Verkehr.gd
var w                                 # TileWorld.gd
var _stand := 0
var _da: Dictionary = {}              # Schluessel -> Knoten

func setze() -> void:
	w = v.welt
	var ueber: Dictionary = v._uebergaenge()
	var schulen: Array = w.haus_flaechen.keys().filter(func(id): return String(id).split("_")[0] in ["altschule", "schule", "kindergarten", "niedrigschule"])
	var baenke: Array = w.land.filter(func(l): return str(l[0]) == "bank" and w.wege.has(l[1])).map(func(l): return l[1])
	var stand: int = hash([baenke, w.strassen, w.wege, w.radwege, w.kurven.size(), w.grosse.size(), ueber.keys(), schulen.map(func(id): return w.haus_flaechen[id]), v._kreuzungen.keys(), v._jahr >= v.AMPEL_AB, w.kreuz_felder.size(), w.regeln])
	if stand == _stand:
		return
	_stand = stand
	var soll: Dictionary = {}        # Schluessel -> [Art, Ort in Kacheln]
	_lampen(soll, baenke)
	_wegtafeln(soll)
	_strassentafeln(soll, ueber)
	_schulen(soll, schulen)
	_regeltafeln(soll)
	for s in _da.keys():
		if not soll.has(s):
			_da[s].queue_free()
			_da.erase(s)
	for s in soll:
		if not _da.has(s):
			_da[s] = _stelle(soll[s][0], soll[s][1])

func _stelle(art: String, ort: Vector2) -> Node2D:
	var p: Vector2 = w.iso(ort)
	var n: Node2D
	var sortier: float = v._vor_haeusern(ort, p.x, p.y)
	if art == "lampe":
		n = Sprite2D.new()
		n.texture = LAMPE
		n.centered = false
		n.scale = Vector2.ONE * LAMPE_MASS
		n.offset = -LAMPE_FUSS + Vector2(0, (p.y - sortier) / LAMPE_MASS)
	else:
		n = Tafel.new()
		n.bild = load(BILD % art.trim_suffix("<"))
		n.links = art.ends_with("<")
		n.hoehe = p.y - sortier
	n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	n.position = Vector2(p.x, sortier)
	w._ebene.add_child(n)
	return n

static func mitte(k: Vector2i) -> Vector2:
	return Vector2(k) + Vector2(0.5, 0.5)

# rechts von jemandem, der in Richtung d unterwegs ist
static func rechts(d: Vector2i) -> Vector2:
	return Vector2(-d.y, d.x)

func _fussweg(k: Vector2i) -> bool:
	return w.wege.has(k) and typeof(w.wege[k]) == TYPE_STRING

func _lampen(soll: Dictionary, baenke: Array) -> void:
	for k in w.wege:
		if not _fussweg(k) or w.strassen.has(k) or w.bach.has(k) or w.schienen.has(k) or baenke.has(k) or posmod(k.x + k.y, LAMPE_ALLE) != 0:
			continue
		for d in [Vector2i(1, 0), Vector2i(0, 1)]:
			var vorn: bool = w.wege.has(k + d) or w.strassen.has(k + d)
			var hinten: bool = w.wege.has(k - d) or w.strassen.has(k - d)
			var q := Vector2i(d.y, d.x)
			if (vorn or hinten) and not (w.wege.has(k + q) or w.wege.has(k - q)):   # abwechselnd links und rechts
				var s: float = 1.0 if posmod(floori((k.x + k.y) / float(LAMPE_ALLE)), 2) == 0 else -1.0
				soll[["lampe", k, s, d]] = ["lampe", mitte(k) + Vector2(q) * s * 0.36]
				break

# Wo ein Fussweg oder Radweg von der Strasse weggeht, steht die runde blaue Tafel
func _wegtafeln(soll: Dictionary) -> void:
	for art in [["gehweg", w.wege], ["radweg", w.radwege]]:
		var schon: Array = []
		for k in art[1]:
			if art[0] == "gehweg" and not _fussweg(k) or w.strassen.has(k) or w.schienen.has(k) or w.bach.has(k):
				continue
			for d in SEITEN:
				if w.strassen.has(k - d) and art[1].has(k + d) and not art[1].has(k + Vector2i(d.y, d.x)) and not schon.any(func(o): return (o - k).length() < 4.0):
					schon.append(k)
					soll[[art[0], k, d]] = [art[0], mitte(k) - Vector2(d) * 0.3 - rechts(d) * 0.37]
					break

const SEITEN := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

func _strasse(k: Vector2i) -> bool:   # normales gerades Strassenstueck
	return w.strassen.has(k) and not w.ist_parkplatz(k) and not w._ist_autobahn(k) and not (k.y in [w.haupt_y(), w.haupt_y() + 1] and w.ist_doppelt(k.x)) and not w.kreuz_felder.has(k) and not v.nur_bus.has(k) and w.boden.get(k, "gras") != "wasser"

# Tafel fuer Fahrzeuge, die auf Feld k in Richtung d fahren: rechts am Rand. Faehrt man auf den Betrachter zu, sieht man die Rueckseite
func _tafel(soll: Dictionary, art: String, k: Vector2i, d: Vector2i, vor: float) -> void:
	var bild: String = art if d.x < 0 or d.y < 0 else HINTEN.get(art, "hinten_drei")
	var rand: float = 0.46 if w._modern(k) else w.STRASSE_BREITE / 2.0 + 0.1
	soll[[art, k, d]] = [bild, mitte(k) + Vector2(d) * vor + rechts(d) * rand]

func _strassentafeln(soll: Dictionary, ueber: Dictionary) -> void:
	for k in w.strassen:
		if not _strasse(k):
			continue
		var arme: Array = w.arme_von(k)
		if arme.size() == 3 and not v._kreuzungen.has(k):   # Vorrang geben: wer aus der Seitenstrasse kommt
			for n in arme:
				if not arme.has(-n) and _strasse(k + n) and w.arme_von(k + n).size() == 2:
					_tafel(soll, "vorrang", k + n, -n, 0.3)
	for k in w.kurven:                # scharfe Kurve: zwei Felder davor, in der Innenstadt faehrt man ohnehin langsam
		if w.grosse.has(k) or w.INNENSTADT.has_point(k) or not _strasse(k):
			continue
		for n in w.kurven[k]:
			var weiter: Vector2i = w.kurven[k][1] if n == w.kurven[k][0] else w.kurven[k][0]
			var t: Vector2i = k + n * 2
			if _strasse(k + n) and _strasse(t) and w.arme_von(t).size() == 2 and w.arme_von(t).has(n) and w.arme_von(k + n).size() == 2:
				_tafel(soll, "kurve_rechts" if rechts(-n).dot(Vector2(weiter)) > 0.0 else "kurve_links", t, -n, 0.0)
	for k in ueber:                   # Bahnuebergang: ab 1990 mit Schranken
		if w.kreuz_felder.has(k):
			continue
		var d := Vector2i(1, 0) if ueber[k][1] else Vector2i(0, 1)
		for n in [d, -d]:
			for weit in [3, 2]:
				var t: Vector2i = k + n * weit
				if _strasse(t) and range(1, weit).all(func(i): return w.strassen.has(k + n * i)) and not w._gleis_zu.has(t):
					_tafel(soll, "bahn_schranke" if v._jahr >= v.AMPEL_AB else "bahn", t, -n, 0.0)
					break

# Was Max selbst bestimmt (Verkehrsregeln.gd): Einbahn, Tempo, Schilder; Autobahnen haben von selbst 130
func _regeltafeln(soll: Dictionary) -> void:
	var ein: Dictionary = w.regeln["einbahn"]
	var tempo: Dictionary = w.regeln["tempo"]
	for k in ein:
		var d: Vector2i = ein[k]
		if w.arme_von(k).size() != 2:
			continue
		if not ein.has(k + d):   # Ende: von hier darf niemand hinein
			_tafel(soll, "einfahrt_verboten", k, -d, -0.35)
		if not ein.keys().any(func(a): return absi(a.x - k.x) + absi(a.y - k.y) == 1 and a + ein[a] == k):   # Anfang
			var ort: Vector2 = mitte(k) - Vector2(d) * 0.35 + rechts(d) * (0.46 if w._modern(k) else w.STRASSE_BREITE / 2.0 + 0.1)
			soll[["einbahn", k, d]] = ["einbahn" + ("<" if w.iso(Vector2(d)).x < w.iso(Vector2.ZERO).x else ""), ort]
	var felder: Dictionary = {}
	for k in w.strassen:
		if w._ist_autobahn(k):
			felder[k] = 130
	felder.merge(tempo, true)
	for k in felder:
		for d in w.arme_von(k):
			if felder.get(k - d, 0) == felder[k] and w.verbunden(k, -d) or ein.get(k, d) != d:
				continue   # nur am Anfang, und nicht fuer die verbotene Richtung
			var rand: float = 0.52 if w._ist_autobahn(k) else (0.46 if w._modern(k) else w.STRASSE_BREITE / 2.0 + 0.1)
			var art: String = "tempo%d" % felder[k]
			soll[[art, k, d]] = [art if d.x < 0 or d.y < 0 else "hinten_rund", mitte(k) + Vector2(d) * 0.1 + rechts(d) * rand]
	for k in w.regeln["schild"]:
		var arme: Array = w.arme_von(k) if w.strassen.has(k) else SEITEN.filter(func(n): return w.wege.has(k + n) or w.radwege.has(k + n) or w.strassen.has(k + n))
		var q := Vector2(0, 1) if arme.is_empty() or arme[0].x != 0 else Vector2(1, 0)
		soll[["hand", w.regeln["schild"][k], k]] = [w.regeln["schild"][k], mitte(k) + q * (0.46 if w._modern(k) or w.ist_parkplatz(k) else 0.38)]

# Achtung, Kinder: an der Strasse vor Schule und Kindergarten, aus beiden Richtungen
func _schulen(soll: Dictionary, schulen: Array) -> void:
	for id in schulen:
		var h: Array = w.haus_flaechen[id]
		var ecke: Vector2i = (h[0] as Vector2i) + Vector2i(int(h[1]), int(h[2]))
		for seite in [[Vector2i(ecke.x - int(h[1]) / 2 - 1, ecke.y), Vector2i(1, 0)], [Vector2i(ecke.x, ecke.y - int(h[2]) / 2 - 1), Vector2i(0, 1)]]:
			var k: Vector2i = seite[0]
			if not w.strassen.has(k):
				continue
			for d in [seite[1], -seite[1]]:
				for weit in [3, 2, 1]:
					var t: Vector2i = k - d * weit
					if _strasse(t) and w.arme_von(t).size() == 2 and w.arme_von(t).has(d):
						_tafel(soll, "kinder", t, d, 0.0)
						break
			break
