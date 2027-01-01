extends RefCounted
# Feuerwehr, Polizei und Rettung fahren von ihrer Station los und wieder heim, im Einsatz mit Blaulicht (Wunsch des
# Nutzers 27.12.2026). Etwa alle zwei Jahre brennt ein Einfamilienhaus oder ein Stueck Wald: K.I. meldet Rauch, Max sucht
# den Brand auf der Karte und tippt ihn an, erst dann faehrt die Feuerwehr los (Wunsch des Nutzers 28.12.2026) und loescht;
# K.I. erklaert, was man daraus lernt. Niemand wird verletzt. Das Haus wird von selbst
# repariert, den verbrannten Wald raeumt Max und pflanzt ihn neu (Knopf auf der Karte, kostet nichts, nur Zeit).
# Bilder: docs/brand_bogen.md (Bogen B1) und Bogen V17/V18 in docs/verkehrsbogen.md; V18 fehlt noch, bis dahin gezeichnete Wagen ab 2000.

const STATION := {"feuer": "feuerwehr", "tank": "feuerwehr", "polizei": "polizei", "rettung": "rettung"}
const PAUSE := {"feuer": Vector2(480, 900), "polizei": Vector2(40, 80), "rettung": Vector2(240, 480)}   # Sekunden daheim; seltener (Wunsch des Nutzers 27.12.2026), nie zwei zugleich; Polizei oefter (1.1.2027)
const ABSTAND := Vector2(1.8, 2.2)   # Jahre zwischen zwei Braenden
const LOESCHEN := 14.0
const HOECHSTENS := 120.0            # kommt die Feuerwehr nicht durch, geht das Feuer von selbst aus
const TIPP_NACH := 40.0              # Sekunden Suche, dann sagt K.I. die Richtung
const ZEIGEN_NACH := 80.0            # dann bietet sie an, hinzuschauen
const NACHBARIN_NACH := 200.0        # dann ruft jemand anderer an
const SUCHEN := "🔍 Ich suche"
const ZEIGEN := "🔍 Zeig mir den Brand"
const RICHTUNG := ["rechts", "rechts unten", "unten", "links unten", "links", "links oben", "oben", "rechts oben"]
const RUSS := Color(0.36, 0.33, 0.31)
const TEXT := {
	"suche": "🔥 Max, ich rieche Rauch, irgendwo brennt es! Such den Brand auf der Karte und tippe auf die Flammen. Dann rufe ich die Feuerwehr.",
	"nachbarin": "🧯 Eine Nachbarin hat den Brand gesehen und 112 gerufen. Die Feuerwehr fährt los.",
	"haus": ["🧯 Gut gefunden, Max! Die Feuerwehr ist schon unterwegs. Merk dir den Notruf 112 und sag zuerst, wo es brennt.",
		"🧯 Das Feuer ist aus, und alle sind gesund. Ein Rauchmelder hat sie geweckt. Er gehört in jedes Schlafzimmer, denn der Rauch ist gefährlicher als die Flammen."],
	"wald": ["🧯 Gut gefunden, Max! Die Feuerwehr ist schon unterwegs. Es war lange trocken, da reicht eine weggeworfene Zigarette.",
		"🧯 Der Waldbrand ist gelöscht. Kennt man die Ursache, war es fast immer ein Mensch und selten ein Blitz. Der Klimawandel bringt mehr heiße, trockene Tage. Jetzt bist du dran: Tippe auf „Wald räumen“, dann pflanzen wir ihn neu!"],
}

var map                      # BuildingMap
var naechster := 0.0         # Zeitpunkt des naechsten Brandes in Jahren, z. B. 1981.4
var schaden: Array = []      # [["obj", id] oder ["land", x, y], bis]: verrusst, bis es repariert oder nachgewachsen ist
var wald: Array = []         # verbrannte Waldstuecke: {orte: [[x, y]], stufe, bis}
const STUFEN := ["🔨 Wald räumen", "🔨 wird geräumt", "🌱 Neu pflanzen", "🌱 wird gepflanzt", ""]   # 0 verkohlt, 2 leer, 4 waechst
const ARBEIT_TAGE := 6.0
const WACHSEN := 1.5         # Jahre, bis die jungen Baeume gross sind
var _schilder: Array = []    # Knoepfe auf der Karte, je Waldstueck einer
var brand: Dictionary = {}   # laufendes Feuer, wird nicht gespeichert
var _daheim := {}            # Dienst -> Sekunden bis zur naechsten Fahrt
var _takt := 0.0
var _dunkel: Array = []      # Knoten, die gerade verrusst sind

func _init(karte = null) -> void:
	map = karte

func speichern() -> Dictionary:
	return {"naechster": naechster, "schaden": schaden, "wald": wald}

func laden(d: Dictionary) -> void:
	naechster = float(d.get("naechster", 0.0))
	schaden = (d.get("schaden", []) as Array).duplicate(true)
	wald = (d.get("wald", []) as Array).duplicate(true)
	_brand_weg()

func jetzt() -> float:
	return map._year() + map._year_progress()

func tick(delta: float) -> void:
	var w = map._welt
	if w == null or w.verkehr == null or w._ebene == null or w.strassen.is_empty() or map._ohne_umweg():
		return
	w.verkehr.einsatz = self
	if naechster <= 0.0:
		naechster = jetzt() + randf_range(0.6, 1.4)
	_brand_schritt(delta)
	_schilder_lage()
	_takt -= delta
	if _takt > 0.0:
		return
	_takt = 1.0
	_wald_schritt()
	_russ()
	_streifen()
	if brand.is_empty() and jetzt() >= naechster and map._karte_frei() and map.auftraege._spiel == "" and map._fuehrung_text() == "" and not map._area.has_node("ProjektFest"):
		brennt()

# ---- Fahrten ----
func _teile(dienste: Array) -> Array:
	return map._welt.verkehr._teile.filter(func(t): return t.art == "einsatz" and t.dienst in dienste and not t.fertig)

func _streifen() -> void:
	for d in PAUSE:
		if not _teile([d]).is_empty():
			_daheim[d] = randf_range(PAUSE[d].x, PAUSE[d].y)
			continue
		_daheim[d] = float(_daheim.get(d, randf_range(PAUSE[d].x * 0.15, PAUSE[d].x))) - 1.0
		if _daheim[d] > 0.0 or not brand.is_empty() or not _teile(["feuer", "tank", "polizei", "rettung"]).is_empty():
			continue
		_daheim[d] = randf_range(PAUSE[d].x, PAUSE[d].y)
		var v = map._welt.verkehr
		match d:
			"polizei":   # Streife durch die Stadt, manchmal eilig
				var orte: Array = v._startplaetze(true).filter(func(k): return map._welt.im_kern(k))
				if orte.size() > 1:
					_los(d, [[orte.pick_random(), 4.0, randf() < 0.7], [orte.pick_random(), 3.0, false]])
			"feuer":     # Uebungsfahrt ohne Blaulicht
				var orte: Array = v._startplaetze(true).filter(func(k): return map._welt.im_kern(k))
				if not orte.is_empty():
					_los(d, [[orte.pick_random(), 6.0, false]])
			"rettung":   # einen Kranken holen und ins Krankenhaus bringen
				var haeuser: Array = map.objs.filter(func(o): return o.has("kachel") and (map.WOHNPLAETZE.has(o["type"]) or String(o["id"]).begins_with("altbau_")))
				var spital: Dictionary = map._find("krankenhaus")
				if not haeuser.is_empty() and spital.has("kachel"):
					var h: Dictionary = haeuser.pick_random()
					_los(d, [[v._tor([h["kachel"], int(h["groesse"])]), 6.0, true], [v._tor([spital["kachel"], int(spital["groesse"])]), 5.0, true]])

# halte: [Strassenkachel, Sekunden dort, mit Blaulicht]
func _los(dienst: String, halte: Array):
	var v = map._welt.verkehr
	var o: Dictionary = map._find(STATION[dienst])
	if not o.has("kachel"):
		return null
	var start: Vector2i = v._tor([o["kachel"], int(o["groesse"])])
	if start.x == -99 or v._fahrt(start, halte[0][0]).is_empty() and start != halte[0][0]:
		return null
	var t = v.Teilnehmer.new()
	t.dienst = dienst
	t.richte_ein("einsatz", map._year())
	t.von = start
	t.nach = start
	t.halte = halte + [[start, 0.0, false]]
	v.add_child(t)
	v._teile.append(t)
	naechster_halt(t)
	return t

func naechster_halt(t) -> void:
	if t.halte.is_empty():
		t.fertig = true   # wieder in der Station
		return
	t.halt_ort = t.halte.pop_front()
	t.fahrt = map._welt.verkehr._fahrt(t.von, t.halt_ort[0])
	t.blaulicht = t.halt_ort[2]
	t.tempo = 1.7 if t.blaulicht else 1.1
	if t.fahrt.is_empty():
		if t.von == t.halt_ort[0]:
			_angekommen(t)
		else:
			naechster_halt(t)   # dorthin fuehrt keine Strasse mehr
	else:
		t.nach = t.fahrt.pop_front()

func weiter(t) -> void:
	if not t.fahrt.is_empty():
		t.nach = t.fahrt.pop_front()
	else:
		_angekommen(t)

func _angekommen(t) -> void:
	t.nach = t.von
	t.pause = maxf(0.05, float(t.halt_ort[1]))
	if not brand.is_empty() and brand["wagen"] == t:
		t.pause = 999.0   # bis das Feuer aus ist
		_mannschaft(t)

# ---- Brand ----
func brennt(art: String = "") -> bool:
	var w = map._welt
	var sommer: bool = map._year_progress() > 0.25 and map._year_progress() < 0.75
	var arten: Array = [art] if art != "" else (["wald", "haus"] if sommer and randf() < 0.6 else (["haus", "wald"] if sommer else ["haus"]))
	for a in arten:
		var ort: Dictionary = _waldstueck() if a == "wald" else _haus()
		if ort.is_empty():
			continue
		naechster = jetzt() + randf_range(ABSTAND.x, ABSTAND.y)
		brand = {"art": a, "ziele": ort["ziele"], "mitte": ort["mitte"], "stark": 0.15, "zeit": 0.0, "loescht": false, "knoten": [], "wagen": null, "gemeldet": false, "suche": 0.0, "hilfe": 0, "tor": ort["tor"]}
		for z in ort["ziele"]:
			var f := Feuer.new()
			f.haus = a == "haus"
			f.position = w.iso(z["ecke"]) + Vector2(0, 3)
			f.weg = w.iso(z["mitte"]) - f.position
			w._ebene.add_child(f)
			brand["knoten"].append(f)
		_sagen(TEXT["suche"], SUCHEN, func(): pass)
		return true
	return false

# Wichtige Meldung mit Knopf, K.I. macht sie von selbst auf
func _sagen(text: String, knopf: String, tat: Callable) -> void:
	if map._ki != null:
		map._ki.wichtig(text, knopf, tat)
		map._ki_oeffnen = true

# Max hat den Brand gefunden (oder nach langer Zeit die Nachbarin): Jetzt faehrt die Feuerwehr los
func melden(satz: String = "") -> void:
	if brand.is_empty() or brand["gemeldet"]:
		return
	brand["gemeldet"] = true
	brand["zeit"] = 0.0
	map._druck = {}
	var w = map._welt
	var a: String = brand["art"]
	var tor: Vector2i = brand["tor"]
	brand["wagen"] = _los("tank" if a == "wald" else "feuer", [[tor, 1.0, true]])
	if a == "haus":   # zur Sicherheit kommt auch die Rettung, sie haelt dahinter
		var o: Dictionary = map._find("rettung")
		if o.has("kachel"):
			var pfad: Array = w.verkehr._fahrt(w.verkehr._tor([o["kachel"], int(o["groesse"])]), tor)
			if pfad.size() > 2:
				_los("rettung", [[pfad[-2], 16.0, true]])
	_hinschauen(w.iso(brand["mitte"]))
	if map._ki != null:
		map._ki_oeffnen = false
		if not map._ki._wichtig.is_empty() and map._ki._wichtig[0] in [SUCHEN, ZEIGEN]:   # die Suche ist vorbei
			map._ki._wichtig = []
		var text: String = satz if satz != "" else TEXT[a][0]
		if satz != "":
			map._ki.zeige(text)
		elif map._ki._wichtig.is_empty():   # Max hat auf die Flammen gedrueckt: das Textfenster geht gleich auf (29.12.2026, Wunsch des Nutzers)
			map._ki.zeige(text)
			map._ki.aufmachen()
		else:   # eine andere wichtige Meldung wartet noch: dann als Meldung oben
			map._show_toast(text)

# Solange Max sucht: nach und nach mehr Hilfe, in Menues und Spielen steht die Suche still
func _suche(delta: float) -> void:
	if not map._karte_frei() or map.auftraege._spiel != "":
		return
	brand["suche"] += delta
	if brand["suche"] > NACHBARIN_NACH:
		melden(TEXT["nachbarin"])
	elif brand["suche"] > ZEIGEN_NACH and brand["hilfe"] < 2:
		brand["hilfe"] = 2
		_sagen("🔥 Es brennt noch immer. Soll ich dir zeigen, wo? Tippe dann auf die Flammen.", ZEIGEN, func():
			if not brand.is_empty():
				_hinschauen(map._welt.iso(brand["mitte"])))
	elif brand["suche"] > TIPP_NACH and brand["hilfe"] < 1:
		brand["hilfe"] = 1
		var flaeche := Rect2(Vector2.ZERO, map._area.size)
		var ort: Vector2 = _am_schirm()
		if flaeche.grow(-60.0).has_point(ort):
			_sagen("🔥 Tipp: Der Brand ist schon auf deinem Bildschirm. Achte auf den dunklen Rauch!", SUCHEN, func(): pass)
		else:
			var r: int = posmod(roundi((ort - flaeche.get_center()).angle() / (PI / 4.0)), 8)
			_sagen("🔥 Tipp: Der Rauch kommt von %s. Schieb die Karte dorthin!" % RICHTUNG[r], SUCHEN, func(): pass)

func _am_schirm() -> Vector2:
	return map._offset + map._welt.iso(brand["mitte"]) * map._scale

# Unsichtbare Klickflaeche ueber den Flammen, fuer den Finger immer gross genug
var _treffer: Button = null
func _treffer_lage() -> void:
	var an: bool = not brand.is_empty() and not brand["gemeldet"] and not map._plan_mode and map.auftraege._spiel == ""
	if _treffer == null or not is_instance_valid(_treffer):
		if not an:
			return
		_treffer = Button.new()
		_treffer.flat = true
		_treffer.focus_mode = Control.FOCUS_NONE
		_treffer.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_treffer.pressed.connect(func(): melden())
		map._karten_ebene.add_child(_treffer)
	_treffer.visible = an
	if an:
		if _treffer.get_index() != map._karten_ebene.get_child_count() - 1:   # vor den Haeusern
			_treffer.move_to_front()
		_treffer.size = Vector2.ONE * maxf(90.0, (150.0 if brand["art"] == "haus" else 210.0) * map._scale)
		_treffer.position = _am_schirm() - Vector2(0, 30.0 * map._scale) - _treffer.size / 2.0

# Ein Einfamilienhaus von Max oder eines aus dem Dorf, zu dem eine Strasse fuehrt
func _haus() -> Dictionary:
	var w = map._welt
	var wahl: Array = []
	for o in map.objs:
		if o["type"] == "einfamilienhaus" and o.has("kachel") and not map._im_umbau(o):
			wahl.append([["obj", o["id"]], o["kachel"], int(o["groesse"])])
	for l in w.land:
		if str(l[0]).begins_with("dorf_haus"):
			wahl.append([["land", l[1].x, l[1].y], l[1], int(l[2])])
	wahl.shuffle()
	for h in wahl:
		var tor: Vector2i = w.verkehr._tor([h[1], h[2]])
		if tor.x == -99 or _verrusst(h[0]) or _knoten(h[0]) == null:
			continue
		var g: float = h[2]
		return {"ziele": [{"wer": h[0], "ecke": Vector2(h[1]) + Vector2(g, g), "mitte": Vector2(h[1]) + Vector2(g, g) * 0.5}], "mitte": Vector2(h[1]) + Vector2(g, g) * 0.5, "tor": tor}
	return {}

# Baeume, die dicht beisammen stehen, nah an einer Strasse
func _waldstueck() -> Dictionary:
	var w = map._welt
	var baeume: Array = w.land.filter(func(l): return str(l[0]) in ["baum_laub", "baum_nadel"] and int(l[2]) == 1)
	var versuch: Array = baeume.duplicate()
	versuch.shuffle()
	for b in versuch.slice(0, 60):
		var nah: Array = baeume.filter(func(l): return Vector2(l[1]).distance_to(Vector2(b[1])) < 2.3)
		if nah.size() < 4:
			continue
		var tor: Vector2i = w.verkehr._tor([b[1], 1])
		if tor.x == -99:
			continue
		nah.sort_custom(func(x, y): return Vector2(x[1]).distance_to(Vector2(b[1])) < Vector2(y[1]).distance_to(Vector2(b[1])))
		var ziele: Array = []
		for l in nah.slice(0, 5):
			var wer: Array = ["land", l[1].x, l[1].y]
			if not _verrusst(wer) and _knoten(wer) != null:
				ziele.append({"wer": wer, "ecke": Vector2(l[1]) + Vector2.ONE, "mitte": Vector2(l[1]) + Vector2(0.5, 0.5)})
		if ziele.size() >= 3:
			return {"ziele": ziele, "mitte": Vector2(b[1]) + Vector2(0.5, 0.5), "tor": tor}
	return {}

func _brand_schritt(delta: float) -> void:
	_treffer_lage()
	if brand.is_empty():
		return
	if not brand["gemeldet"]:
		_suche(delta)
	brand["zeit"] += delta
	var wagen_da: bool = brand["wagen"] != null and is_instance_valid(brand["wagen"]) and not brand["wagen"].fertig
	if brand["gemeldet"] and (brand["loescht"] or not wagen_da and brand["zeit"] > 25.0 or brand["zeit"] > HOECHSTENS):
		brand["stark"] -= delta / LOESCHEN
	else:
		brand["stark"] = minf(1.0, brand["stark"] + delta / 8.0)
	for f in brand["knoten"]:
		if is_instance_valid(f) and f is Feuer:
			f.stark = brand["stark"]
			f.hoch = move_toward(f.hoch, 1.0 if brand["gemeldet"] else 2.2, delta * 0.15)
	if brand["stark"] > 0.0:
		return
	var a: String = brand["art"]
	if a == "haus":   # in drei Monaten repariert
		schaden.append([brand["ziele"][0]["wer"], jetzt() + 0.25])
	else:
		wald.append({"orte": brand["ziele"].map(func(z): return [z["wer"][1], z["wer"][2]]), "stufe": 0, "bis": 0.0})
	if wagen_da:
		brand["wagen"].pause = 1.5
	_brand_weg()
	_russ()
	if map._ki != null:
		map._ki.zeige(TEXT[a][1])

func _brand_weg() -> void:
	for f in brand.get("knoten", []):
		if is_instance_valid(f):
			f.queue_free()
	brand = {}

# Zwei Feuerwehrleute mit Schlauch zwischen Wagen und Feuer
func _mannschaft(t) -> void:
	brand["loescht"] = true
	var w = map._welt
	var vom: Vector2 = Vector2(t.von) + Vector2(0.5, 0.5)
	var hin: Vector2 = brand["mitte"]
	var weit: float = maxf(0.1, vom.distance_to(hin))
	for i in 3:   # zwei loeschen, eine funkt
		var ziel: Dictionary = brand["ziele"][i % brand["ziele"].size()]
		var quer: Vector2 = (hin - vom).normalized().orthogonal() * [0.4, -0.4, 0.95][i]
		var ort: Vector2 = vom + (hin - vom).normalized() * (0.8 if i == 2 else maxf(0.8, weit - 1.6)) + quer
		var l := Loescher.new()
		l.position = w.iso(ort)
		l.wagen = w.iso(vom) - l.position
		l.ziel = w.iso(ziel["mitte"]) - l.position + Vector2(0, -38 if brand["art"] == "haus" else -26)
		l.z_index = 0 if vom.x + vom.y > hin.x + hin.y else 1   # steht der Wagen vorne, dann hinter ihm
		l.funkt = i == 2
		w._ebene.add_child(l)
		brand["knoten"].append(l)

func _hinschauen(punkt: Vector2) -> void:
	var alt: Vector2 = map._pan
	map._center_on(punkt)
	var neu: Vector2 = map._pan
	map._pan = alt
	map._layout()
	map.create_tween().tween_method(func(v: Vector2):
		map._pan = v
		map._layout(), alt, neu, 0.8).set_trans(Tween.TRANS_SINE)

# ---- Verbrannter Wald: Max raeumt ihn und pflanzt neu (Wunsch des Nutzers 27.12.2026) ----
func arbeitet() -> bool:
	return wald.any(func(s): return int(s["stufe"]) in [1, 3])

func _wald_tippen(s: Dictionary) -> void:
	if not int(s["stufe"]) in [0, 2]:
		return
	s["stufe"] = int(s["stufe"]) + 1
	s["bis"] = jetzt() + ARBEIT_TAGE / float(map.DAYS_PER_YEAR)
	_takt = 0.0

func _wald_schritt() -> void:
	for s in wald.duplicate():
		if not int(s["stufe"]) in [1, 3, 4] or jetzt() < float(s["bis"]):
			continue
		s["stufe"] = int(s["stufe"]) + 1
		match int(s["stufe"]):
			2:
				map._ki.zeige("🌱 Der Platz ist frei, die Asche düngt den Boden. Pflanz jetzt verschiedene Bäume: Ein Mischwald hält Hitze und Trockenheit besser aus als lauter Fichten.")
			4:
				s["bis"] = jetzt() + WACHSEN
				map._show_toast("🌳 Der Wald ist neu gepflanzt. In eineinhalb Jahren sind die Bäume wieder groß.")
			5:
				wald.erase(s)

func _schilder_lage() -> void:
	while _schilder.size() > wald.size():
		_schilder.pop_back().queue_free()
	while _schilder.size() < wald.size():
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 17)
		for art in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(art, map.projekte._kasten(Color(0.99, 0.95, 0.82, 0.96), 12, Color(0.85, 0.45, 0.1), 3))
		for art in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
			b.add_theme_color_override(art, Color(0.25, 0.15, 0.05))
		b.pressed.connect(func():
			if _schilder.find(b) in range(wald.size()):
				_wald_tippen(wald[_schilder.find(b)]))
		map._karten_ebene.add_child(b)
		_schilder.append(b)
	for i in wald.size():
		var b: Button = _schilder[i]
		var stufe: int = int(wald[i]["stufe"])
		b.visible = stufe < 4 and not map._plan_mode and map.auftraege._spiel == ""
		if not b.visible:
			continue
		var text: String = STUFEN[stufe]
		if stufe in [1, 3]:
			text += " (%s)" % map._tage_text(maxf(2.0, (float(wald[i]["bis"]) - jetzt()) * float(map.DAYS_PER_YEAR)))
		if b.text != text:
			b.text = text
			b.disabled = stufe in [1, 3]
			b.reset_size()
		var mitte := Vector2.ZERO
		for o in wald[i]["orte"]:
			mitte += Vector2(float(o[0]) + 0.5, float(o[1]) + 0.5) / wald[i]["orte"].size()
		b.position = map._offset + (map._welt.iso(mitte) - Vector2(0, 95)) * map._scale - b.size / 2.0

# ---- Verrusst ----
func _verrusst(wer: Array) -> bool:
	return schaden.any(func(s): return s[0] == wer) or wer[0] == "land" and wald.any(func(s): return s["orte"].any(func(o): return Vector2i(int(o[0]), int(o[1])) == Vector2i(int(wer[1]), int(wer[2]))))

func _knoten(wer: Array):
	var w = map._welt
	var n = null
	if wer[0] == "obj":
		n = w._knoten.get(wer[1])
	else:
		for i in w.land.size():
			if w.land[i][1] == Vector2i(int(wer[1]), int(wer[2])) and i < w._land_knoten.size():
				n = w._land_knoten[i]
				break
	return n if is_instance_valid(n) else null

func _russ() -> void:
	schaden = schaden.filter(func(s): return float(s[1]) > jetzt())
	var neu: Array = []
	for s in schaden:
		var n = _knoten(s[0])
		if n != null:
			n.modulate = RUSS.lerp(Color.WHITE, clampf(1.0 - (float(s[1]) - jetzt()) / 0.25, 0.0, 1.0) * 0.6)
			neu.append(n)
	for s in wald:
		var stufe: int = int(s["stufe"])
		for o in s["orte"]:
			var n = _knoten(["land", o[0], o[1]])
			if n == null or not n is Sprite2D or not _was(["land", o[0], o[1]]).begins_with("baum"):   # inzwischen im Planen weggeraeumt
				continue
			_baum_bild(n, "baum_verkohlt" if stufe < 2 else "baum_jung", 1.0 if stufe < 4 else lerpf(1.7, 1.0, clampf((float(s["bis"]) - jetzt()) / WACHSEN, 0.0, 1.0)))
			n.self_modulate.a = 0.0 if stufe in [2, 3] else 1.0
			neu.append(n)
	for n in _dunkel:
		if is_instance_valid(n) and not n in neu:
			n.modulate = Color.WHITE
			n.self_modulate.a = 1.0
			if n.has_meta("vorher"):
				var v: Array = n.get_meta("vorher")
				n.texture = v[0]
				n.offset = v[1]
				n.scale = v[2]
				n.remove_meta("vorher")
	_dunkel = neu

func _was(wer: Array) -> String:
	for l in map._welt.land:
		if l[1] == Vector2i(int(wer[1]), int(wer[2])):
			return str(l[0])
	return ""

func _baum_bild(n: Sprite2D, id: String, gross: float = 1.0) -> void:
	var pfad: String = "res://assets/brand/%s.png" % id
	if not n.has_meta("vorher"):
		n.set_meta("vorher", [n.texture, n.offset, n.scale])
	if n.texture.resource_path != pfad:
		n.texture = load(pfad)
	var mass: float = (74.0 if id == "baum_verkohlt" else 44.0) * gross / n.texture.get_height()
	n.scale = Vector2.ONE * mass
	var v: Array = n.get_meta("vorher")
	var fuss: float = (v[1].y - float(n.get_meta("off_orig", v[1].y))) * v[2].y
	n.offset = Vector2(-n.texture.get_width() / 2.0, -n.texture.get_height() + (fuss - 12.0) / mass)   # Stamm in der Mitte der Kachel

# Flammen und Rauch an einem Haus oder Baum
class Feuer extends Node2D:
	const PFAD := "res://assets/brand/flamme_%d.png"
	var haus := false
	var hoch := 2.2   # Rauchsaeule: gross, solange Max sucht
	var stark := 0.1
	var weg := Vector2.ZERO
	var _t := randf() * 5.0
	var _bilder: Array = []

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		for i in range(1, 5):
			if ResourceLoader.exists(PFAD % i):
				_bilder.append(load(PFAD % i))

	func _process(d: float) -> void:
		_t += d
		queue_redraw()

	func _draw() -> void:
		var s: float = clampf(stark, 0.0, 1.0)
		for i in 14:   # Rauch
			var p: float = fmod(_t * 0.2 + i / 14.0, 1.0)
			draw_circle(weg + Vector2(sin(i * 2.3 + _t) * 9.0 + p * 46.0 * hoch, -50.0 - p * 130.0 * hoch), 9.0 + p * 24.0 * hoch, Color(0.13, 0.12, 0.12, (0.3 + 0.13 * hoch) * (1.0 - p) * (0.35 + 0.65 * s)))
		var orte: Array = [Vector2(-24, -30), Vector2(20, -34), Vector2(0, -52), Vector2(-4, -16)] if haus else [Vector2(-9, -12), Vector2(10, -20), Vector2(0, -38)]
		for i in orte.size():
			var h: float = (50.0 if haus else 44.0) * s * (0.85 + 0.2 * sin(_t * 9.0 + i * 2.1))
			if h < 3.0:
				continue
			var b: Texture2D = _bilder[int(_t * 9.0 + i * 1.7) % _bilder.size()]
			var br: float = h * b.get_width() / b.get_height()
			draw_texture_rect(b, Rect2(weg + orte[i] - Vector2(br / 2.0, h), Vector2(br, h)), false)

# Feuerwehrmann mit Schlauch und Wasserstrahl
class Loescher extends Node2D:
	const BILD := "res://assets/brand/feuerwehrmann_spritze.png"
	const FUNK := "res://assets/brand/feuerwehrfrau_funk.png"
	var funkt := false
	var wagen := Vector2.ZERO
	var ziel := Vector2.ZERO
	var _t := randf() * 3.0
	var _bild: Texture2D = null

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_bild = load(FUNK if funkt else BILD)

	func _process(d: float) -> void:
		_t += d
		queue_redraw()

	func _draw() -> void:
		var r: float = 1.0 if ziel.x >= 0.0 else -1.0
		if funkt:
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
			draw_circle(Vector2.ZERO, 9.0, Color(0, 0, 0, 0.28))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(r, 1.0))
			draw_texture_rect(_bild, Rect2(-42.0 * _bild.get_width() / _bild.get_height() / 2.0, -42.0, 42.0 * _bild.get_width() / _bild.get_height(), 42.0), false)
			return
		var schlauch := PackedVector2Array()
		for i in 13:
			var p: float = i / 12.0
			schlauch.append(wagen.lerp(Vector2.ZERO, p) + Vector2(sin(p * 9.0) * 5.0 * (1.0 - p), sin(p * PI) * 6.0))
		draw_polyline(schlauch, Color(0.55, 0.12, 0.1), 3.0, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
		draw_circle(Vector2.ZERO, 10.0, Color(0, 0, 0, 0.28))
		draw_set_transform(Vector2.ZERO)
		var h := 42.0
		var b: float = h * _bild.get_width() / _bild.get_height()
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(r, 1.0))
		draw_texture_rect(_bild, Rect2(-b / 2.0, -h, b, h), false)
		draw_set_transform(Vector2.ZERO)
		var duese := Vector2(r * b * 0.47, -h * 0.68)
		var strahl := PackedVector2Array()
		var hoch: float = 26.0 + absf(ziel.x) * 0.14
		for i in 15:
			var p: float = i / 14.0
			strahl.append(duese.lerp(ziel, p) - Vector2(0, sin(p * PI) * hoch))
		draw_polyline(strahl, Color(0.55, 0.78, 0.95, 0.75), 5.0, true)
		draw_polyline(strahl, Color(0.9, 0.97, 1.0, 0.85), 2.0, true)
		for i in 7:   # Spritzer am Ziel
			var p: float = fmod(_t * 1.8 + i / 7.0, 1.0)
			draw_circle(ziel + Vector2(cos(i * 2.4) * p * 22.0, -sin(p * PI) * 13.0 + p * 9.0), 3.0 * (1.0 - p) + 1.0, Color(0.8, 0.92, 1.0, 0.8 * (1.0 - p)))
