extends RefCounted
# Uebersicht: alle Gebaeude und Erfindungen von Max mit Wert, Gewinn im Monat, CO2 und Zufriedenheit.
# map = BuildingMap (dort liegen die Spielwerte)

const SORTEN := [["gewinn", "💶 Gewinn"], ["co2", "🌍 CO2"], ["staub", "😷 Feinstaub"], ["muell", "🗑️ Restmüll"], ["freude", "😊 Zufriedenheit"], ["wert", "🏷️ Wert"]]
const GRUEN := Color(0.42, 0.78, 0.36)
const ROT := Color(0.88, 0.38, 0.28)
const GELB := Color(1.0, 0.78, 0.25)
const BLAU := Color(0.42, 0.68, 0.95)
const BREITEN := {"wert": 92.0, "geld": 112.0, "umwelt": 84.0, "freude": 74.0, "arbeit": 60.0}
const ABSTAND := 12.0   # zwischen den Spalten
# Alles rechts neben den beiden Geld-Spalten (Wert, Euro im Monat), damit Betraege in allen Abschnitten untereinander stehen
const REST := 84.0 * 3 + 74.0 + 60.0 + ABSTAND * 4
const REST_VERKAUFT := 74.0 + 60.0 + ABSTAND   # neben den drei Umwelt-Spalten

var map
var fenster: PanelContainer = null
var sorte := "gewinn"
var _stand := 0

func _init(karte = null) -> void:
	map = karte

# ---- Verkaufsbuch: was Max verkauft hat und was es gebracht hat ----
var verkauft: Dictionary = {}      # Ware -> {"n" Stueck, "geld" Einnahmen, "gewinn", "co2" gesparte Tonnen}
var lagerkosten: Dictionary = {}   # Erfindung -> was die Stuecke im Lager und in Arbeit gekostet haben

func buche(id: String, n: float, geld: float, gewinn: float, co2: float = 0.0) -> void:
	if n == 0.0 and geld == 0.0:
		return
	var v: Dictionary = verkauft.get_or_add(id, {"n": 0, "geld": 0.0, "gewinn": 0.0, "co2": 0.0})
	v["n"] += n
	v["geld"] += geld
	v["gewinn"] += gewinn
	v["co2"] += co2

func hergestellt(pid: String, kosten: float) -> void:
	lagerkosten[pid] = float(lagerkosten.get(pid, 0.0)) + kosten

func _vorrat(pid: String) -> int:
	var n: int = int(map.prod.lager.get(pid, 0))
	for a in map.prod.auftraege:
		if a["pid"] == pid and a["art"] == "vorrat":
			n += int(a["n"])
	return n

# n Stueck gehen aus dem Lager (vor dem Abziehen rufen): ihr Anteil an den Kosten
func entnommen(pid: String, n: int) -> float:
	var k: float = float(lagerkosten.get(pid, 0.0)) * n / maxf(1.0, _vorrat(pid))
	lagerkosten[pid] = maxf(0.0, float(lagerkosten.get(pid, 0.0)) - k)
	return k

func _kosten_stueck(pid: String) -> float:
	return float(map.filt.FILTER[pid]["material"]) if map.filt.FILTER.has(pid) else float(map.PRODUCTS[pid][1]) * 0.5

# Alte Spielstaende haben noch kein Verkaufsbuch: schon eingebaute Filter und das Lager werden geschaetzt
func laden(d: Dictionary) -> void:
	verkauft = d.get("verkauft", {})
	lagerkosten = d.get("lagerkosten", {})
	if d.has("verkauft"):
		return
	for pid in map.filt.FILTER:
		var n: int = map.filt.anzahl(pid)
		if n > 0:
			var preis: float = float(map.PRODUCTS[pid][1])
			buche(pid, n, n * preis, n * (preis - _kosten_stueck(pid)))
	for pid in map.lic_earned:
		buche(pid, 0, float(map.lic_earned[pid]), float(map.lic_earned[pid]))
	for pid in map.sold:
		buche(pid, 0, float(map.sold[pid]), float(map.sold[pid]))
	for pid in map.PRODUCTS:
		if _vorrat(pid) > 0:
			lagerkosten[pid] = _vorrat(pid) * _kosten_stueck(pid)

# ---- Werte ----

static func punkte(n: float) -> String:
	var s := str(absi(int(round(n))))
	var t := ""
	while s.length() > 3:
		t = "." + s.right(3) + t
		s = s.left(s.length() - 3)
	return ("-" if round(n) < 0.0 else "") + s + t

# Geld im Monat: [Einnahmen, Ausgaben]. Fabriken bezahlen ihr Material, sonst kostet der Betrieb nichts.
func geld_monat(o: Dictionary) -> Array:
	if o["id"] == map.MAX_HOME:   # gehoert der Stadt, Max zahlt Miete
		return [map._einnahme_jahr(o) * map.umsatz_faktor() / 12.0, map._miete_monat()]
	var t: String = o["type"]
	if map.mat.FABRIKEN.has(t):
		if map.mat.steht.has(o["id"]):
			return [0.0, 0.0]
		var k := 0.0
		for s in map.mat.FABRIKEN[t]:
			k += map.mat.MENGE * map.mat.je(s) * maxi(1, int(o["level"])) * map.mat.preis(s)
		return [map.mat.umsatz(o), k]
	var ware: Array = map._ware(o)   # alte und umgebaute Werke verkaufen auch, was sie herstellen
	return [(map._einnahme_jahr(o) * map.umsatz_faktor() + (ware[1] * float(map.PRODUCTS[ware[0]][1]) * map.gewinn_faktor() if not ware.is_empty() else 0.0)) / 12.0, 0.0]

# Alles, was im Monat hereinkommt: [Name, Euro]
func einnahmen() -> Array:
	var haus := 0.0
	var werk := 0.0
	for o in map.objs:
		if o["owner"] == "player":
			if map.mat.FABRIKEN.has(o["type"]):
				werk += geld_monat(o)[0]
			else:
				haus += geld_monat(o)[0]
	return _ohne_null([["👔 Aus Max' Firma" if map._chef() else "🧑‍🔧 Max' Nebenjob", map._lohn_monat()], ["🚆 Strom für die Bahn", map.bahnstrom.geld_monat()], ["⚡ Strom vom Wasserkraftwerk", map.turbine.geld_monat()], ["💭 Max' Ideen", map.ideen.geld_monat()], ["🎓 Lehrauftrag an der Uni", map.lehre.geld_monat()], ["🏙️ Stadt-Projekt", map.auftraege.stadt.geld_monat()], ["🏠 Gebäude", haus], ["🏭 Fabriken", werk],
		["💡 Lizenzen und Werkstatt", map._license_income()[0] / 12.0], ["🔧 Eigenbau", map._own_sales() / 12.0], ["📦 Verkauf aus dem Lager", map.prod.verkauf_monat()], ["🔁 Serienverträge", map.prod.serien_monat()], ["🧰 Aufsteller (Miete)", map._aufsteller_miete_summe()]])

# Alles, was im Monat bezahlt wird: [Name, Euro]
func ausgaben() -> Array:
	var material := 0.0
	for o in map.objs:
		if o["owner"] == "player" and o["id"] != map.MAX_HOME:
			material += geld_monat(o)[1]
	return _ohne_null([["🏠 Miete für die Bude" if map._chef() else "🏠 Miete für die Studentenbude", map._miete_monat()], ["🍞 Essen und Kleinkram", map._leben_monat() - map._miete_monat()], ["📦 Material für Fabriken", material],
		["👷 Gehalt der Mitarbeiter", map.MA_GEHALT * (map.mitarbeiter + map._werk_ma_summe())], ["🏛️ Gebühren der Stadt", map.filt.gebuehr_monat()], ["🔬 Labor-Miete bei Frau Huber", map._labor_miete()], ["🔧 Wartung der Gebäude", map._wartung_monat()]])

static func _ohne_null(l: Array) -> Array:
	return l.filter(func(z): return z[1] > 0.0)

static func summe(l: Array) -> float:
	var n := 0.0
	for z in l:
		n += z[1]
	return n

# Gesparte Tonnen; negativ = das Gebaeude stoesst noch CO2 aus
func co2_spart(o: Dictionary) -> float:
	if float(o["emission"]) > 0.0:
		return -float(o["emission"])
	var t: String = o["type"]
	if t == "umgebaut":
		return float(map.start_emission.get(o["id"], 0.0)) * (1.0 - map.UMBAU_REST) + map.modern_co2(t) * maxi(0, int(o["level"]) - 1)
	if map.NEW_BUILDINGS.has(t):
		return float(map.NEW_BUILDINGS[t][2]) + map.treff.co2_neubau(o) + map.modern_co2(t) * maxi(0, int(o["level"]) - 1)
	return 0.0

# Anteil an der Zufriedenheit in Punkten: Freizeit, Luft, Wasser, Recycling und Arbeitsplaetze
func freude(o: Dictionary) -> float:
	var p := 0.0
	if map.BauKatalogScript.FREUDE.has(o["type"]):
		p += float(map.BauKatalogScript.FREUDE[o["type"]]) * map.FREUDE_ANTEIL * (1.0 + 0.25 * maxf(0.0, float(o["level"]) - 1.0)) * minf(1.0, map.START_POP / maxf(1.0, map.population))
	p += map.klima.freude(o)
	p += float(map._arbeitsplaetze(o)) / maxf(1.0, map.population * map.ERWERB_ANTEIL) * 45.0
	return p

func zeilen() -> Array:
	var l: Array = []
	for o in map.objs:
		if o["owner"] != "player" or o["type"] in ["leer", "baustelle", "abriss"] or o["type"] in ["laden", "denkmal"]:
			continue
		if o["id"] == map.MAX_HOME and map.bude == "gekuendigt":
			continue
		var t: String = o["type"]
		var lage := "✅ läuft"
		if not map._angebunden(o["id"]):
			lage = "⚠️ keine Straße"
		elif o["id"] == map.MAX_HOME and map.bude == "miete":
			lage = "🏠 von der Stadt gemietet"
		elif map.mat.steht.has(o["id"]):
			lage = "⛔ es fehlt %s" % map.mat.name_von(map.mat.steht[o["id"]])
		elif float(o["emission"]) > 0.0:
			lage = "💨 noch schmutzig"
		var drin: Array = map.filt.drin(String(o["id"]))
		if not drin.is_empty():   # eingebaute Filter zeigen, was schon gemacht ist
			lage += " · 🧯 " + ", ".join(drin.map(func(f): return map.filt._name(f)))
		var g: Array = geld_monat(o)
		l.append({"o": o, "name": map.NEW_BUILDINGS[t][0] if map.NEW_BUILDINGS.has(t) else o["name"], "lage": lage,
			"wert": map._wert(o), "gewinn": g[0] - g[1], "co2": co2_spart(o), "staub": map.klima.punkte_von(o, "luft") * map.klima.STAUB_JE_PUNKT, "muell": map.klima.punkte_von(o, "recycling") * map.klima.MUELL_JE_PUNKT, "freude": freude(o), "arbeit": map._arbeitsplaetze(o)})
	l.sort_custom(func(a, b): return float(a[sorte]) > float(b[sorte]))
	return l

# Erfindungen: [Name, Gewinn im Monat, Text]
func erfindungen() -> Array:
	var l: Array = []
	for pid in map.researched:
		if pid == "stahl":
			continue
		var g := 0.0
		var t := ""
		if map.sold.has(pid):
			t = "einmalig verkauft für %s €" % punkte(float(map.sold[pid]))
		elif not map._aktiv(pid):
			t = "verkauft sich nicht mehr: " + map._veraltet_grund(pid)
		else:
			if map.licenses.has(pid):
				g += map._lic_einnahme(pid) / 12.0
				t = "Fabrik-Lizenz %d %%" % int(float(map.licenses[pid]) * 100.0)
			elif map.werkstatt.has(pid):
				g += map._wk_einnahme(pid) / 12.0
				t = "Werkstatt-Vertrag"
			elif map.filt.FILTER.has(pid):
				t = "Filter: %d-mal eingebaut" % map.filt.anzahl(pid) if map.filt.anzahl(pid) > 0 else "Filter: bauen und verkaufen"
			if pid in map.SMALL_ORDER:
				g += map._eigenbau(pid) * float(map.PRODUCTS[pid][1]) / 12.0
				t = (t + " + " if t != "" else "") + "Eigenbau"
		l.append([map.PRODUCTS[pid][0], g, t])
	l.sort_custom(func(a, b): return a[1] > b[1])
	return l

# Gefertigte Produkte: {emoji, name, stueck (-1 = keine Zahl), text, wert, anteil (-1 = kein Balken), gut}
func produkte() -> Array:
	var l: Array = []
	var prod = map.prod
	# 1. Wird gerade gebaut
	for a in prod.auftraege:
		var pid: String = a["pid"]
		var ganz: float = prod.dauer(a["werk"], int(a["n"]), a["pid"] if a.get("art", "") == "auftrag" and a.has("v") else "") if prod.WERKE.has(a["werk"]) and not map.filt.FILTER.has(a["pid"]) else float(a["rest"])
		if map.filt.FILTER.has(pid):
			ganz = map.filt.dauer(pid, a["werk"])
		var wo: String = "in deiner Lagerhalle" if a["werk"] == "lagerhalle" else ("in der Gewerbehalle" if a["werk"] == "gewerbe" else "Werk: " + prod.werk_name(a["werk"]))
		# Was am Ende dafuer kommt (Wunsch des Nutzers 2.1.2027): Kunde zahlt einmal, Lagerware verkauft sich nach und nach
		var dann: String = ""
		if a["art"] == "auftrag" and a.has("v"):
			dann = map.tr(", dann +%s € einmalig") % punkte(prod.auftrag_gewinn(a["werk"], pid, int(a["n"])))
		elif a["art"] == "vorrat" and not map.filt.FILTER.has(pid):
			dann = map.tr(", Verkauf zusammen %s €") % punkte(int(a["n"]) * prod.lager_wert(pid))
		l.append(_produkt(pid, int(a["n"]), map.tr("⏳ %s, noch %s%s") % [map.tr(wo), map._tage_text(float(a["rest"])), dann],
			-1.0, clampf(1.0 - float(a["rest"]) / maxf(0.1, ganz), 0.0, 1.0)))
		if prod.WERKE.has(a["werk"]) and prod.werk_ziel(a["werk"]) != "":
			l[l.size() - 1]["ziele"] = [prod.werk_ziel(a["werk"])]
	for s in prod.serien:
		var ruht: bool = prod.pausiert(s)
		var voll: float = prod.serie_netto(s["werk"], s["pid"], int(s["n"]))
		var z_s := _produkt(s["pid"], int(s["n"]), map.tr("🔁 Serie: jeden Monat, noch %d Monate") % int(s["rest"]) + (map.tr(" · ruht, Lager voll") if ruht else ""), voll * int(s["rest"]), -1.0)
		z_s["geld"] = 0.0 if ruht or not map._aktiv(s["pid"]) else roundf(voll / int(s["n"]) * prod.serie_verkauft(s))
		l.append(z_s)
	for h in map.handel.reisen:
		l.append({"emoji": map.handel.emoji_von(h["art"], h["ware"]), "name": map.handel.name_von(h["art"], h["ware"]), "stueck": int(h["n"]), "wert": -1.0,
			"text": "🚢 Marco verkauft es, noch %s, dann +%s €" % [map._tage_text(float(h["rest"])), punkte(h["erloes"])], "anteil": clampf(1.0 - float(h["rest"]) / float(h["ganz"]), 0.0, 1.0)})
	# 2. Liegt fertig da
	for pid in prod.lager:
		var n: int = int(prod.lager[pid])
		if n <= 0:
			continue
		var t := ""
		if map.filt.FILTER.has(pid):
			t = "✔ fertig, biete ihn einer Fabrik an"
		elif not map._aktiv(pid):
			t = "⚠️ veraltet, will keiner mehr"
		elif not prod.hat_lager():
			t = "⚠️ ohne Lager kein Verkauf"
		else:
			t = "📦 im Lager, diesen Monat verkaufen sich %d" % prod.verkauft_stueck(pid)
		var verkauf: bool = not map.filt.FILTER.has(pid) and map._aktiv(pid) and prod.hat_lager()
		var z_l := _produkt(pid, n, t, n * prod.lager_wert(pid) if verkauf else n * float(map.PRODUCTS[pid][1]))
		if verkauf:
			z_l["geld"] = prod.verkauft_stueck(pid) * prod.lager_wert(pid)
		l.append(z_l)
	# 3. Erfunden, aber noch nie hergestellt: sagen, wo das geht
	for pid in map.researched:
		if prod.gefertigt.has(pid) or prod.lager.has(pid) or map.sold.has(pid) or not map._aktiv(pid) or prod.werke_fuer(pid).is_empty():
			continue
		if prod.auftraege.any(func(a): return a["pid"] == pid):
			continue
		var z := _produkt(pid, 0, "🏭 noch herstellen: %s" % prod.werk_text(pid), -1.0)
		z["ziele"] = prod.werke_fuer(pid).map(func(w): return prod.werk_ziel(w)).filter(func(i): return i != "")
		l.append(z)
	return l

# Container und Boxen in der Stadt: je Sorte eine Zeile mit der Summe aller Stuecke
func aufgestellt() -> Array:
	var l: Array = []
	for pid in map.CONTAINER.keys() + map.WERKSTATT_OK:
		var n: int = map._aufsteller_anzahl(pid)
		if n == 0:   # was er aufstellen darf, steht auch hier, mit Knopf
			if map.CONTAINER.has(pid) or map._aufsteller_frei(pid):
				l.append({"emoji": map.CONTAINER[pid][1] if map.CONTAINER.has(pid) else map.AUFSTELLER_EMOJI.get(pid, "📦"), "name": map._aufsteller_name(pid), "stueck": 0, "wert": -1.0, "anteil": -1.0, "co2": 0.0, "geld": 0.0, "text": "", "aufstellen": pid})
			continue
		var fertig: int = map._aufsteller_fertig(pid)
		var t: Array = []
		var z := {"emoji": map.AUFSTELLER_EMOJI.get(pid, "📦"), "name": map._aufsteller_name(pid), "stueck": n, "wert": n * map._aufsteller_preis(pid), "anteil": -1.0, "co2": 0.0, "geld": 0.0}
		if map.CONTAINER.has(pid):
			z["emoji"] = map.CONTAINER[pid][1]
			z["co2"] = fertig * float(map.CONTAINER[pid][3])
			t.append("🌍 CO2 -%s t im Jahr" % String.num(z["co2"], 1).trim_suffix(".0").replace(".", ","))
			t.append("🗑️ Restmüll -%s kg" % String.num(fertig * float(map.CONTAINER[pid][4]) * map.klima.MUELL_JE_PUNKT, 0))
		else:
			z["geld"] = fertig * map._aufsteller_miete(pid)
			t.append("🏙️ bringt jeden Monat Miete" if map._aktiv(pid) else "⚠️ veraltet, bringt keine Miete mehr")
		if fertig < n:
			t.append("⏳ %d noch im Aufbau" % (n - fertig))
		z["text"] = "   ".join(t)
		l.append(z)
	return l

func _container(liste: VBoxContainer) -> void:
	var l: Array = aufgestellt()
	if l.is_empty():
		return
	_titel(liste, "♻️ Container und Boxen in der Stadt", "bezahlt", "jeden Monat", "was sie bringen")
	for z in l:
		_produkt_zeile(liste, z, Color(0.78, 0.86, 0.76))

func _produkt(pid: String, n: int, t: String, wert: float, anteil: float = -1.0) -> Dictionary:
	var k: Dictionary = map.KatalogScript.NUTZEN
	return {"emoji": String(k[pid][0]) if k.has(pid) else "📦", "name": String(map.PRODUCTS[pid][0]), "stueck": n, "text": t, "wert": wert, "anteil": anteil}

# ---- Fenster ----

var lager_modus: bool = false   # true: Reiter "Lager" zeigt nur Vorrat und Verkäufe

func auf() -> void:
	zu()
	var vp: Vector2 = map.get_viewport().get_visible_rect().size
	var root := PanelContainer.new()
	root.z_index = 70
	var fr: Rect2 = map.fenster_rahmen()   # gleiche Groesse wie Bauen und Shop
	root.size = fr.size
	root.position = fr.position
	root.add_theme_stylebox_override("panel", _kasten(Color(0.13, 0.17, 0.15, 0.98), 14, Color(0.55, 0.78, 0.45), 4))
	map._area.add_child(root)
	map.fenster_mitte(root)
	fenster = root
	_fuellen()

func zu() -> void:
	map.ziel_tipp.zu()
	if fenster != null:
		fenster.queue_free()
		fenster = null

# Wird laufend gerufen: nur neu aufbauen, wenn sich etwas geaendert hat
func auffrischen() -> void:
	if fenster != null and _hash() != _stand:
		_fuellen()

func _hash() -> int:
	var l: Array = [sorte, str(verkauft), map.ziel.aktiv, map.klima.WERTE.keys().map(func(k): return int(map.klima.wert(k))), int(map.population / 50.0), map.researched.size(), map.licenses.size(), map.laden_art.gekauft.size(), map.werkstatt.size(), map.sold.size(), map.mat.steht, map._year(), int(map.dash.current_co2), map.mitarbeiter, ceilf(map._lab_left), map.lab_level, map.prod.lager, map.mat.bestand, str(map.filt.eingebaut), str(map.filt.einbau.map(func(e): return [e["werk"], e["id"], ceilf(e["rest"])])), map._welt.land.size(), map._box_bau.size(), map.prod.hat_lager(), int(summe(einnahmen())), int(summe(ausgaben())), map._pending.size(), map.ideen.fertig.size(), map.objs.filter(func(o): return o["type"] == "baustelle" or map._im_umbau(o)).size(), map.bahnstrom.elektrisch, map.handel.fair.size(), int(map.population)]
	for h in map.handel.reisen:
		l.append(ceilf(h["rest"]))
	for a in map.prod.auftraege:
		l.append([a["pid"], ceilf(float(a["rest"]))])
	for p in map._pending:
		l.append([p, int(float(map._inv_left.get(p, 0.0)) / 5.0)])
	for o in map.objs:
		if o["owner"] == "player":
			l.append([o["id"], o["type"], o["level"], int(float(o.get("bau_left", 0.0)) / 5.0), ceilf(float(o.get("modern_left", 0.0))), map._angebunden(o["id"])])
	return hash(l)

# Nie ueber den Rand (Wunsch des Nutzers): ist der Inhalt breiter als der Bildschirm, wird das Fenster kleiner gezeichnet
func _passen() -> void:
	if fenster == null or not is_instance_valid(fenster):
		return
	var vp: Vector2 = map.get_viewport().get_visible_rect().size
	var breit: float = maxf(fenster.size.x, fenster.get_combined_minimum_size().x)
	var links: float = map.fenster_links()
	var f: float = minf(1.0, (vp.x - links - 10.0) / maxf(1.0, breit))
	fenster.scale = Vector2(f, f)
	fenster.size.y = (vp.y - 12.0) / f   # auch kleiner gezeichnet reicht es bis ganz hinunter
	fenster.position = Vector2(maxf(links, (vp.x - breit * f) / 2.0), 6.0)

func _fuellen() -> void:
	_passen.call_deferred()
	_stand = _hash()
	var weite := 0
	var alt = fenster.find_child("ProjektScroll", true, false)
	if alt != null:
		weite = alt.scroll_vertical
	for c in fenster.get_children():
		fenster.remove_child(c)
		c.queue_free()
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	fenster.add_child(vb)
	var daten: Array = zeilen()
	var erf: Array = erfindungen()
	var kopf := HBoxContainer.new()
	vb.add_child(kopf)
	var t := _text("📦 Mein Lager" if lager_modus else "📋 Max' Projekte", 22)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(t)
	var x := Button.new()
	x.text = "✖"
	x.focus_mode = Control.FOCUS_NONE
	x.custom_minimum_size = Vector2(64, 48)
	x.pressed.connect(map._close_sel)
	map.geld_schild(kopf)
	kopf.add_child(x)
	if not lager_modus:
		_summen(vb, daten)
	var sc := ScrollContainer.new()
	sc.name = "ProjektScroll"
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 5)
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(liste)
	if lager_modus:
		_produkte(liste)
		_verkauftes(liste)
		sc.set_deferred("scroll_vertical", weite)
		return
	_reiter_leiste(vb, sc)
	match reiter:
		"ziel":
			map.ziel.karte(liste)
			_hilft(liste)
		"jahr":
			map.ziel.uebersicht(liste)
		"leute":
			_menschen(liste)
		"waren":
			_baustellen(liste)
			_container(liste)
			_produkte(liste)
			_verkauftes(liste)
		"haus":
			_gebaeude(liste, daten)
		"erf":
			_erfindungen(liste, erf)
		"shop":
			_einkaeufe(liste)
	if liste.get_child_count() == 0:
		liste.add_child(_text("Hier ist noch nichts.", 14))
	sc.set_deferred("scroll_vertical", weite)

# Die Menschen der Stadt (Wunsch des Nutzers 27.12.2026, vorher ein eigenes Fenster)
func _menschen(liste: VBoxContainer) -> void:
	var l: Dictionary = map._leute()
	var ziele := {}
	for z in map.ziel.stadtziele():
		ziele[z[0]] = float(z[1])
	var menschen: float = map.population
	var frei: float = maxf(0.0, map._wohnraum() - menschen)
	var froh: float = map._zufrieden()
	var ohne: int = int(l["ohne"])
	for z in [
		["👥", "Einwohner", punkte(menschen), "Ziel: %s" % punkte(ziele["einwohner"]), menschen / maxf(1.0, ziele["einwohner"]), menschen >= ziele["einwohner"]],
		["😊", "Zufriedenheit", "%d %%" % int(froh), "Ziel: %d %%" % int(ziele["zufrieden"]), froh / 100.0, froh >= ziele["zufrieden"]],
		["🏘️", "Freie Wohnplätze", punkte(frei), "Neue Wohnhäuser bringen neue Leute.", -1.0, frei > 0.0],
		["👷", "Arbeit", "%s arbeiten" % punkte(l["arbeit"]), "%d suchen eine Stelle. Neue Betriebe bringen Arbeitsplätze." % ohne, float(l["arbeit"]) / maxf(1.0, float(l["erwerb"])), ohne == 0],
		["🧒", "Kinder", punkte(l["kinder"]), "", -1.0, true],
		["👴", "Rentner und Studenten", punkte(l["rentner"]), "", -1.0, true],
		["🚚", "Letztes Jahr", "+%d / -%d" % [map._zuzug, map._wegzug], "So viele sind zugezogen und weggezogen.", -1.0, map._zuzug >= map._wegzug]]:
		var r := _zeile(liste)
		r.custom_minimum_size.y = 34.0
		r.add_child(_fest(z[0], 34.0, 20))
		r.add_child(_links(z[1], 200.0, Color(0.97, 0.96, 0.9), 16))
		r.add_child(_links(z[2], 130.0, GRUEN if z[5] else GELB, 16))
		if z[4] >= 0.0:
			var b := _balken(clampf(z[4], 0.0, 1.0), GRUEN if z[5] else GELB, 12.0)
			b.custom_minimum_size.x = 180.0
			r.add_child(b)
		else:
			r.add_child(_fest("", 180.0, 13))
		var t := _text(z[3], 14, Color(0.78, 0.86, 0.76))
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r.add_child(t)

# Ein Reiter je Gruppe, ueber der Liste
const REITER := [["ziel", "🎯 Ziele"], ["jahr", "📊 Jahrzehnte"], ["leute", "👥 Einwohner"], ["waren", "📦 Waren"], ["haus", "🏠 Gebäude"], ["erf", "💡 Erfindungen"], ["shop", "🛒 Einkäufe"]]
var reiter: String = "ziel"

func _reiter_leiste(vb: VBoxContainer, sc: ScrollContainer) -> void:
	var r := HFlowContainer.new()
	r.add_theme_constant_override("h_separation", 6)
	for x in REITER:
		var b := Button.new()
		b.text = x[1]
		b.toggle_mode = true
		b.button_pressed = reiter == x[0]
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 40)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 16)
		b.add_theme_color_override("font_pressed_color", GELB)
		b.add_theme_stylebox_override("normal", _kasten(Color(0.2, 0.26, 0.22), 8))
		b.add_theme_stylebox_override("pressed", _kasten(Color(0.25, 0.42, 0.27), 8, GELB, 2))
		var id: String = x[0]
		b.pressed.connect(func():
			reiter = id
			sc.scroll_vertical = 0   # der neue Reiter faengt oben an
			_fuellen.call_deferred())
		r.add_child(b)
	vb.add_child(r)
	vb.move_child(r, sc.get_index())

# Felder oben: alles zusammen
# Was in diesem Jahrzehnt hoechstens erlaubt ist
func _soll(k: String) -> float:
	for z in map.ziel.umweltziele():
		if z[0] == k:
			return float(z[1])
	return 0.0

func _summen(vb: VBoxContainer, daten: Array) -> void:
	var wert := 0.0
	var spart := 0.0
	for z in daten:
		wert += z["wert"]
		spart += maxf(0.0, z["co2"])
	spart += map.laden_art.co2_gespart()   # Einkaeufe im Shop zaehlen mit
	for z in aufgestellt():
		spart += z["co2"]
	var ein: float = summe(einnahmen())
	var aus: float = summe(ausgaben())
	var plus: bool = ein >= aus
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 8)
	vb.add_child(reihe)
	var co2: float = map.dash.current_co2
	var soll: float = map._plan_target()
	for f in [
		["💶 Plus im Monat" if plus else "💶 Minus im Monat", ("+" if plus else "") + punkte(ein - aus) + " €", "Ein %s · Aus %s" % [punkte(ein), punkte(aus)], -1.0, GRUEN if plus else ROT],
		["🏷️ Wert", punkte(wert) + " €", "%d Gebäude" % daten.filter(func(z): return z["o"]["id"] != map.MAX_HOME).size(), -1.0, GELB],
		["🌍 CO2", map.klima.menge_text("co2"), "Soll %d · du sparst %d" % [int(soll), int(spart)], clampf(co2 / 600.0, 0.0, 1.0), GRUEN if co2 <= soll else ROT],
		["😷 Feinstaub", map.klima.menge_text("staub"), "Soll %d · du sparst %d" % [int(_soll("staub")), int(round(map.klima.staub_gespart()))], clampf(map.klima.feinstaub() / 100.0, 0.0, 1.0), GRUEN if map.klima.menge("staub") <= _soll("staub") else ROT],
		["🗑️ Restmüll", map.klima.menge_text("muell"), "Soll %d · du sparst %d" % [int(_soll("muell")), maxi(0, int(round(map.klima.MUELL_START - map.klima.restmuell())))], clampf(map.klima.restmuell() / 240.0, 0.0, 1.0), GRUEN if map.klima.menge("muell") <= _soll("muell") else ROT],
		["😊 Zufriedenheit", "%d %%" % int(map._zufrieden()), "%s Einwohner" % punkte(map.population), map._zufrieden() / 100.0, GRUEN if map._zufrieden() >= 50.0 else ROT]]:
		var p := PanelContainer.new()
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.add_theme_stylebox_override("panel", _kasten(Color(0.2, 0.26, 0.22), 8))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 2)
		p.add_child(v)
		v.add_child(_text(f[0], 13, Color(0.78, 0.86, 0.76)))
		v.add_child(_text(f[1], 21, f[4]))
		if f[3] >= 0.0:
			v.add_child(_balken(f[3], f[4], 8.0))
		v.add_child(_text(f[2], 12, Color(0.78, 0.86, 0.76)))
		reihe.add_child(p)

func _baustellen(liste: VBoxContainer) -> void:
	var l: Array = []
	for o in map.objs:
		if o["owner"] == "player" and o["type"] == "baustelle" and map.NEW_BUILDINGS.has(o["bau_t"]):
			var d: Array = map.NEW_BUILDINGS[o["bau_t"]]
			var ganz: float = maxf(0.1, map._neubau_tage(o["bau_t"]))
			l.append(["🚧 " + String(d[0]), 1.0 - float(o["bau_left"]) / ganz, "noch " + map._tage_text(float(o["bau_left"]))])
	for o in map.objs:
		if map._im_umbau(o):
			l.append(["🔧 %s (%s)" % [map.NEW_BUILDINGS[o["type"]][0] if map.NEW_BUILDINGS.has(o["type"]) else o["name"], "wird Stufe %d" % (int(o["level"]) + 1) if o["modern"] == "stufe" else "modernes Gebäude" if String(o["modern"]).begins_with("neu_") else "wird sauber umgebaut"],
				1.0 - float(o["modern_left"]) / maxf(0.1, float(o["modern_ganz"])), "noch " + map._tage_text(float(o["modern_left"]))])
	for e in map.filt.arbeiten():
		l.append([e[0], 1.0 - float(e[1]) / float(e[2]), "noch " + map._tage_text(float(e[1]))])
	if not map._job.is_empty():
		l.append(["👷 Fabrikarbeit: " + String(map._find(map._job["ort"])["name"]), 1.0 - float(map._job["rest"]) / float(map._job["ganz"]), "noch " + map._tage_text(float(map._job["rest"]))])
	for f in map.auftraege.arbeiten():
		l.append([f[0], 1.0 - float(f[1]) / float(f[2]), "noch " + map._tage_text(float(f[1]))])
	if map._lab_left > 0.0:
		l.append(["🔬 " + String(map.LAB_NAMES[map.lab_level + 1]), 1.0 - map._lab_left / maxf(0.1, map._lab_tage(map.lab_level)), "noch " + map._tage_text(map._lab_left)])
	for p in map._pending:
		var h: float = map._inv_hours(p)
		l.append(["💡 " + String(map.PRODUCTS[p][0]), 1.0 - float(map._inv_left.get(p, h)) / h, map._inv_rest_text(p)])
	if l.is_empty():
		return
	liste.add_child(_text("⏳ Gerade in Arbeit", 17, GELB))
	for z in l:
		var r := _zeile(liste)
		var n := _text(z[0], 15)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(n)
		var b := _balken(clampf(z[1], 0.0, 1.0), BLAU, 12.0)
		b.custom_minimum_size.x = 260.0
		r.add_child(b)
		r.add_child(_fest(z[2], 130.0, 13))

func _produkte(liste: VBoxContainer) -> void:
	var l: Array = produkte()
	var leise := Color(0.78, 0.86, 0.76)
	_titel(liste, "📦 Meine Produkte", "gesamt", "im Monat", "Lager: %s von %s Plätzen belegt" % [punkte(map.prod.lager_summe()), punkte(map.prod.lager_platz())] if map.prod.hat_lager() else "")
	if lager_modus:
		liste.add_child(_text("👆 Bild antippen: Was ist das? Doppelklick auf eine Zeile mit Werk geht gleich hinein.", 13, Color(0.78, 0.86, 0.76)))
	var material: Array = map.mat.bestand.keys().filter(func(s): return int(map.mat.bestand[s]) > 0)
	if map.auftraege.holz > 0:   # Holzvorrat gehoert ins Lager (Wunsch des Nutzers 26.12.2026)
		var h := _text(map.auftraege.holz_vorrat(), 14, Color(1.0, 0.86, 0.6))
		h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_zeile(liste).add_child(h)
		h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if l.is_empty() and material.is_empty():
		liste.add_child(_text("Noch nichts gefertigt. Erfinde etwas und lass es in einem Werk bauen!", 14))
		return
	for z in l:
		_produkt_zeile(liste, z, leise)
	for s in material:   # Material fuer die eigenen Fabriken
		var d: Dictionary = map.mat.SORTEN[s]
		var n: int = int(map.mat.bestand[s])
		var b: int = map.mat.bedarf(s)
		_produkt_zeile(liste, {"emoji": d["emoji"], "name": "%s (Material)" % d["name"], "stueck": n, "menge": map.mat.menge_text(s, n), "wert": n * float(d["preis"]), "anteil": -1.0,
			"text": "🏭 für deine Fabriken, %s im Monat" % map.mat.menge_text(s, b) if b > 0 else "wird gerade nicht gebraucht"}, leise)

# Kleines Bild der Erfindung mit goldenem Rand: antippen zeigt, was sie ist (Wunsch des Nutzers 30.12.2026)
func _erf_bild(pid: String) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(38, 30)
	b.tooltip_text = "Was ist das?"
	for n in ["normal", "hover", "pressed"]:
		var st := StyleBoxFlat.new()
		st.bg_color = Color(1, 1, 1, 0.12 if n == "normal" else 0.3)
		st.border_color = Color(0.85, 0.62, 0.25)
		st.set_border_width_all(1)
		st.set_corner_radius_all(6)
		st.set_content_margin_all(2)
		b.add_theme_stylebox_override(n, st)
	var pfad: String = "res://assets/items/%s.png" % pid
	if ResourceLoader.exists(pfad):
		b.icon = map._karten_bild(pfad)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		b.text = map.KatalogScript.NUTZEN[pid][0]
	b.pressed.connect(func(): map.erftest.zeigen(pid))
	return b

func _bild_oder_emoji(emoji: String, name_: String, gross: int = 20) -> Control:
	var pid: String = map.erftest.pid_in(name_)
	if pid != "" and not name_.ends_with("(Material)"):
		return _erf_bild(pid)
	var e := _text(emoji, gross)
	e.custom_minimum_size.x = 38.0
	e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return e

func _produkt_zeile(liste: VBoxContainer, z: Dictionary, leise: Color) -> void:
	var r := _zeile(liste)
	if z.has("ziele") and not (z["ziele"] as Array).is_empty():   # Doppelklick: ins Werk gehen
		var pc: PanelContainer = r.get_parent()
		pc.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var ziele: Array = z["ziele"]
		pc.gui_input.connect(func(ev):
			if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed and ev.double_click:
				map._hinein.call_deferred(ziele))
	r.add_child(_bild_oder_emoji(z["emoji"], z["name"]))
	var n := _text(z["name"], 15)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	n.clip_text = true
	r.add_child(n)
	r.add_child(_fest(z["menge"] if z.has("menge") else ("%s Stück" % punkte(z["stueck"]) if z["stueck"] > 0 else ""), 90.0, 14))
	if z["anteil"] >= 0.0:   # noch im Bau, bringt noch kein Geld: Balken an der Stelle der Betraege
		var b := _balken(z["anteil"], BLAU, 12.0)
		b.custom_minimum_size.x = BREITEN["wert"] + BREITEN["geld"] + ABSTAND
		r.add_child(b)
	else:
		_geld_spalten(r, punkte(z["wert"]) + " €" if z["wert"] >= 0.0 else "", float(z.get("geld", 0.0)))
	if not z.has("aufstellen"):
		r.add_child(_links(z["text"], REST, GELB if String(z["text"]).begins_with("⚠️") else leise))
	else:   # noch keine aufgestellt: Knopf an der Stelle des Textes
		var k := Button.new()
		k.text = "➕ Aufstellen (%s € je Stück%s)" % [punkte(map._aufsteller_preis(z["aufstellen"])), ", keine Miete mehr" if map.WERKSTATT_OK.has(z["aufstellen"]) and not map._aktiv(z["aufstellen"]) else ""]
		k.custom_minimum_size.x = REST
		k.focus_mode = Control.FOCUS_NONE
		var pid: String = z["aufstellen"]
		k.pressed.connect(func():
			map._close_sel()
			zu()
			map._aufsteller_starten(pid))
		r.add_child(k)

# Was Max verkauft hat: Stueck, Einnahmen, Gewinn und was es der Umwelt bringt
func _verkauftes(liste: VBoxContainer) -> void:
	if verkauft.is_empty():
		return
	var kopf := _zeile(liste, Color(0, 0, 0, 0))
	(kopf.get_parent() as PanelContainer).get_theme_stylebox("panel").content_margin_left = 0
	var t := _text("💰 Schon verkauft", 17, GELB)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(t)
	for k in [["Einnahmen", "wert"], ["Gewinn bisher", "geld"], ["CO2", "umwelt"], ["Feinstaub", "umwelt"], ["Restmüll", "umwelt"]]:
		kopf.add_child(_fest(k[0], BREITEN[k[1]], 12, Color(0.78, 0.86, 0.76)))
	kopf.add_child(_links("Geld kommt", REST_VERKAUFT, Color(0.78, 0.86, 0.76), 12))
	var ids: Array = verkauft.keys()
	ids.sort_custom(func(a, b): return float(verkauft[a]["gewinn"]) > float(verkauft[b]["gewinn"]))
	var s := {"n": 0, "geld": 0.0, "gewinn": 0.0, "co2": 0.0}
	var alle := {"staub": 0.0, "muell": 0.0}
	var gruppen: Dictionary = _nach_dek(ids, _produkt_dek)
	var reihenfolge: Array = [map.ziel.dek()] + range(1980, map.ziel.dek(), 10)
	var sortiert: Array = []
	for d in reihenfolge:
		sortiert.append_array(gruppen.get(d, []))
	var offen := true
	var letzte: int = map.ziel.dek()
	for id in sortiert:
		var d: int = mini(_produkt_dek(id), map.ziel.dek())
		if d != letzte:   # Kopfzeile des frueheren Jahrzehnts
			letzte = d
			var geld := 0.0
			for x in gruppen[d]:
				geld += 0.0 if String(x).begins_with("import|") else _laufend(String(x))
			offen = _alt_zeile(liste, "verk%d" % d, "%der: %d Produkte" % [d, gruppen[d].size()], geld)
		var v: Dictionary = verkauft[id]
		for k in s:
			s[k] += v[k]
		var import: bool = String(id).begins_with("import|")
		var ware: String = String(id).trim_prefix("import|")
		var art: String = "import" if import else "export"
		var filter: bool = map.filt.FILTER.has(ware)
		var erf: Dictionary = map.klima.ERFINDUNG
		var u := {"co2": float(v["co2"]), "staub": (map.filt.luft_von(id) + float(erf["luft"].get(id, 0.0))) * map.klima.STAUB_JE_PUNKT, "muell": float(erf["recycling"].get(id, 0.0)) * map.klima.MUELL_JE_PUNKT}
		for k in alle:
			alle[k] += u[k]
		if not offen:
			continue
		var im_monat: float = 0.0 if import else _laufend(ware)
		var mehr: Array = ["📅 jeden Monat +%s €" % punkte(im_monat) if im_monat >= 0.5 else "1️⃣ einmalig"]
		for k in ["wasser", "strom"]:
			if erf[k].has(id):
				mehr.append("%s +%d %%" % [map.klima.WERTE[k]["emoji"] + " " + map.klima.WERTE[k]["kurz"].trim_prefix("Sauberer "), int(erf[k][id])])
		_verkauft_zeile(liste, map.handel.emoji_von(art, ware), map.handel.name_von(art, ware), v, u, "\n".join(mehr), Color(1, 1, 1, 0.07), "Rechte" if map.sold.has(id) else "Lizenz", filter)
	alle["co2"] = s["co2"]
	_verkauft_zeile(liste, "💚", "Zusammen", s, alle, "", Color(0.55, 0.78, 0.45, 0.22))

# Was eine Erfindung jeden Monat bringt: Provision, Werkstatt-Vertrag und Eigenbau
func _laufend(pid: String) -> float:
	var g := 0.0
	if not map.PRODUCTS.has(pid) or map.sold.has(pid) or not map._aktiv(pid):
		return g
	if map.licenses.has(pid):
		g += map._lic_einnahme(pid) / 12.0
	if map.werkstatt.has(pid):
		g += map._wk_einnahme(pid) / 12.0
	if pid in map.SMALL_ORDER and pid in map.researched:
		g += map._eigenbau(pid) * float(map.PRODUCTS[pid][1]) / 12.0
	for o in map.objs:
		if o["owner"] == "player" and map._ware(o).has(pid):
			g += map._ware(o)[1] * float(map.PRODUCTS[pid][1]) / 12.0
	return g

# "-5 µg" = so viel weniger, "+4 t" = so viel mehr. Kleine Mengen mit einer Stelle hinter dem Komma
func _weniger(k: String, n: float) -> String:
	if absf(n) < 0.05:
		return "0 " + map.klima.HAUPT[k]["einheit"]
	var z: String = String.num(absf(n), 1 if absf(n) < 10.0 else 0).trim_suffix(".0").replace(".", ",")
	return "%s%s %s" % ["-" if n > 0.0 else "+", z, map.klima.HAUPT[k]["einheit"]]

func _verkauft_zeile(liste: VBoxContainer, emoji: String, name_: String, v: Dictionary, umwelt: Dictionary, mehr: String, farbe: Color = Color(1, 1, 1, 0.07), art_text: String = "", filter: bool = false) -> void:
	var r := _zeile(liste, farbe)
	r.add_child(_bild_oder_emoji(emoji, name_))
	var n := _text(name_, 15)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	n.clip_text = true
	r.add_child(n)
	r.add_child(_fest("%s Stück" % punkte(ceilf(v["n"])) if v["n"] > 0 else art_text, 90.0, 14))
	r.add_child(_fest(punkte(v["geld"]) + " €", BREITEN["wert"], 14))
	var g: float = v["gewinn"]
	r.add_child(_fest(("+" if g >= 0.5 else "") + punkte(g) + " €", BREITEN["geld"], 14, GRUEN if g >= 0.0 else ROT))
	for k in map.klima.HAUPT:
		var w: float = umwelt[k]
		var gleich: bool = absf(w) < 0.05
		# Filter halten Staub fest, aber kein CO2: das soll man hier sehen
		r.add_child(_fest("bleibt gleich" if gleich and filter and k == "co2" else _weniger(k, w), BREITEN["umwelt"], 13, Color(0.6, 0.66, 0.6) if gleich else (GRUEN if w > 0.0 else ROT)))
	r.add_child(_links(mehr, REST_VERKAUFT, Color(0.78, 0.86, 0.76)))

# Ueberschrift eines Abschnitts mit den Namen der Geld-Spalten
func _titel(liste: VBoxContainer, titel: String, wert: String, geld: String, rest: String = "") -> void:
	var r := _zeile(liste, Color(0, 0, 0, 0))
	(r.get_parent() as PanelContainer).get_theme_stylebox("panel").content_margin_left = 0
	var leise := Color(0.78, 0.86, 0.76)
	var t := _text(titel, 17, GELB)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(t)
	r.add_child(_fest(wert, BREITEN["wert"], 12, leise))
	r.add_child(_fest(geld, BREITEN["geld"], 12, leise))
	r.add_child(_links(rest, REST, leise, 12))

# Wert und Euro im Monat, immer an derselben Stelle
func _geld_spalten(r: HBoxContainer, wert: String, geld: float) -> void:
	r.add_child(_fest(wert, BREITEN["wert"], 14))
	r.add_child(_fest("+%s €" % punkte(geld) if geld >= 0.5 else "", BREITEN["geld"], 14, GRUEN))

var zugeklappt_offen: Dictionary = {}   # welche frueheren Jahrzehnte aufgeklappt sind, z. B. "bau1980"

# Teilt eine Liste nach Jahrzehnten: {1980: [...], 1990: [...]}
func _nach_dek(liste: Array, dek_von: Callable) -> Dictionary:
	var d := {}
	for x in liste:
		d.get_or_add(mini(int(dek_von.call(x)), map.ziel.dek()), []).append(x)
	return d

# Zugeklappte Summenzeile eines frueheren Jahrzehnts. true = aufgeklappt
func _alt_zeile(liste: VBoxContainer, key: String, text: String, im_monat: float) -> bool:
	var offen: bool = zugeklappt_offen.has(key)
	var r := _zeile(liste, Color(1, 0.9, 0.5, 0.14))
	var n := _text("%s %s" % ["⬇" if offen else "▶", text], 15, GELB)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	n.custom_minimum_size.y = 34.0
	r.add_child(n)
	r.add_child(_text("jeden Monat +%s €" % punkte(im_monat), 14, GRUEN if im_monat >= 0.5 else Color(0.8, 0.8, 0.78)))
	var pc: PanelContainer = r.get_parent()
	pc.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pc.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed and not Wischen.gewischt:
			if not zugeklappt_offen.erase(key):
				zugeklappt_offen[key] = true
			_fuellen.call_deferred())
	return offen

# ---- Was hilft beim Ziel? Alles Gebaute, Erfundene, Umgebaute und Gekaufte, je Wert ----
const HILFT := [["co2", "🌍", "CO2", "t"], ["staub", "😷", "Feinstaub", "µg"], ["muell", "🗑️", "Restmüll", "kg"], ["wasser", "💧", "Sauberes Wasser", "%"], ["strom", "⚡", "Sauberer Strom", "%"], ["zufrieden", "😊", "Zufriedenheit", "%"]]
var hilft_zu: Dictionary = {}   # vom Nutzer umgeklappte Gruppen (Ziele sind sonst offen)

func _dazu(l: Dictionary, emoji: String, name_: String, wert: float, bald: bool = false) -> void:
	if wert < 0.05:
		return
	var e: Dictionary = l.get_or_add("%s|%s|%s" % [emoji, name_, bald], {"emoji": emoji, "name": name_, "wert": 0.0, "n": 0, "bald": bald})
	e["wert"] += wert
	e["n"] += 1

# Punkte eines Bauwerks-Typs in Feinstaub-, Muell- oder Prozent-Werte umrechnen
func _umrechnen(k: String, punkte_: float) -> float:
	if k == "staub":
		return punkte_ * map.klima.STAUB_JE_PUNKT
	if k == "muell":
		return punkte_ * map.klima.MUELL_JE_PUNKT
	return punkte_

func beitraege(k: String) -> Array:
	var l: Dictionary = {}
	var roh: String = String(map.klima.ROH.get(k, k))   # Feinstaub kommt aus "luft", Restmuell aus "recycling"
	var stadt: float = sqrt(minf(1.0, map.START_POP / maxf(1.0, map.population)))
	for o in map.objs:
		var t: String = o["type"]
		var mein: bool = o["owner"] == "player"
		var nm: String = String(map.NEW_BUILDINGS[t][0]) if map.NEW_BUILDINGS.has(t) else String(o["name"])
		if t == "baustelle":   # kommt erst noch
			var bt: String = String(o.get("bau_t", ""))
			if map.NEW_BUILDINGS.has(bt):
				var w := 0.0
				if k == "co2":
					w = float(map.NEW_BUILDINGS[bt][2])
				elif k == "zufrieden":
					w = float(map.BauKatalogScript.FREUDE.get(bt, 0.0)) * map.FREUDE_ANTEIL
				else:
					w = _umrechnen(k, float(map.klima.BAUWERK[roh].get(bt, 0.0)) * stadt)
				_dazu(l, "🚧", "Baustelle: %s" % map.NEW_BUILDINGS[bt][0], w, true)
			continue
		if map._im_umbau(o) and o["modern"] == "extra":
			if t == "anlegestelle" and k == "co2":
				_dazu(l, "👷", "Umbau: Schiff auf Solar", map.steg.CO2, true)
			elif o["id"] == "bahnhof" and k == "co2":
				_dazu(l, "👷", "Baustelle: Oberleitung für die Bahn", map.bahnstrom.CO2_MIN, true)
			elif o["id"] == "kohlelager" and k == "wasser":
				_dazu(l, "👷", "Baustelle: Kohlelager", float(map.kohle.MINUS[map.kohle.stufe] - map.kohle.MINUS[mini(3, map.kohle.stufe + 1)]), true)
		elif mein and map._im_umbau(o):
			var w := 0.0
			var umbau: bool = String(o.get("modern", "")) == "umbau"
			var neubau: bool = String(o.get("modern", "")).begins_with("neu_")
			if neubau:
				w = map.treff.co2_dazu(o) if k == "co2" else 0.0
			elif k == "co2":
				w = float(o["emission"]) + 10.0 if umbau else map.modern_co2(t)
			elif not umbau and k != "zufrieden":
				w = _umrechnen(k, float(map.klima.BAUWERK[roh].get(t, 0.0)) * 0.25 * stadt)
			_dazu(l, "🏗️", "%s: %s" % ["Umbau" if umbau else "Neubau" if neubau else "Modernisieren", nm], w, true)
		var umgebaut: bool = t == "umgebaut"
		var zeichen: String = "♻️" if umgebaut else "🏗️"
		if umgebaut:
			nm = "Umgebaut: %s" % o["name"]
		elif int(o.get("level", 1)) > 1:
			nm += " (Stufe %d)" % int(o["level"])
		if k == "co2":
			if mein and float(o["emission"]) <= 0.0:
				_dazu(l, zeichen, nm, co2_spart(o))
		elif k == "zufrieden":
			if mein and not t in ["leer", "abriss"]:
				_dazu(l, zeichen, nm, freude(o))
		elif map.klima.SCHMUTZ.has(o["id"]):
			if k == "staub" and float(o["emission"]) <= 0.0:
				_dazu(l, "♻️", "Sauberes Werk: %s" % o["name"], _umrechnen(k, map.klima.punkte_von(o, "luft")))
			elif k == "staub":
				_dazu(l, "🧯", "Filter in: %s" % o["name"], _umrechnen(k, float(map.klima.SCHMUTZ[o["id"]]) / 100.0 * map.klima.SMOG * map.filt.reinigung(o["id"])))
		elif mein:
			_dazu(l, zeichen, nm, _umrechnen(k, map.klima.punkte_von(o, roh)))
	if k == "staub":
		for e in map.filt.einbau:
			_dazu(l, "👷", "Filter-Einbau: %s" % map.filt.werk_obj(e["werk"]).get("name", ""), _umrechnen(k, map.filt._luft_plus(e["werk"], e["id"], e["alt"])), true)
		for w in map.klima.ABSAUGUNG:
			if map.filt.reinigung(w) > 0.0:
				_dazu(l, "🧯", "Filter in: %s" % map.filt.werk_obj(w)["name"], _umrechnen(k, float(map.klima.ABSAUGUNG[w]) * map.filt.reinigung(w)))
	# Erfindungen wirken von selbst, sobald sie fertig sind
	if map.klima.ERFINDUNG.has(roh):
		for pid in map.klima.ERFINDUNG[roh]:
			var w: float = _umrechnen(k, float(map.klima.ERFINDUNG[roh][pid]))
			if pid in map.researched:
				_dazu(l, "💡", "Erfindung: %s" % map.PRODUCTS[pid][0], w)
			elif pid in map._pending:
				_dazu(l, "⏳", "Wird erfunden: %s" % map.PRODUCTS[pid][0], w, true)
	var ideen: Dictionary = map.ideen.alle()
	for id in map.ideen.fertig:
		_dazu(l, "💭", "Max' Idee: %s" % ideen[id][0], _umrechnen(k, float(ideen[id][5].get(roh, 0.0))))
	# Container und Boxen in der Stadt
	for cid in map.CONTAINER:
		var n: int = map._aufsteller_fertig(cid)
		if n > 0 and k == "co2":
			_dazu(l, map.CONTAINER[cid][1], "%d × %s (jedes Jahr)" % [n, map._aufsteller_name(cid)], n * float(map.CONTAINER[cid][3]))
		elif n > 0 and k == "muell":
			_dazu(l, map.CONTAINER[cid][1], "%d × %s" % [n, map._aufsteller_name(cid)], _umrechnen(k, n * float(map.CONTAINER[cid][4]) * stadt))
	if k in ["co2", "strom"]:
		_dazu(l, "⚡", "Wasserkraftwerk ausgebaut", map.turbine.co2() if k == "co2" else map.turbine.strom())
		if map.turbine.rest() > 0.0:
			_dazu(l, "👷", "Wasserkraftwerk ausbauen", float(map.turbine.STUFEN[map.turbine.stufe()][k]), true)
	if k == "zufrieden" and map.gelaende.freude() > 0.0:
		_dazu(l, "⛰️", "Hügel in der Landschaft", map.gelaende.freude())
	if k == "wasser":
		_dazu(l, "🌊️", "Der Fluss lebt wieder (%d von 4)" % map.auftraege.schritt, map.auftraege.wasser())
		if map.auftraege.laeuft:
			_dazu(l, "🌊️", "Am Fluss: %s" % map.auftraege.FLUSS[map.auftraege.schritt][0], float(map.auftraege.FLUSS[map.auftraege.schritt][6]), true)
	for sp in map.auftraege.stadt.LISTE:
		if map.auftraege.stadt.stand.has(sp["id"]):
			var roh_k: String = String(map.klima.ROH.get(k, k))
			var w_sp: float = float(sp["werte"].get(roh_k, 0.0)) * map.auftraege.stadt.anteil(sp["id"])
			_dazu(l, sp["emoji"], sp["name"], w_sp if k in ["co2", roh_k] else _umrechnen(k, w_sp), not map.auftraege.stadt.fertig(sp["id"]))
	if k == "zufrieden":
		_dazu(l, "🌊️", "Der Fluss lebt wieder", map.auftraege.FLUSS_FREUDE * map.auftraege.schritt)
		for w in map.handel.fair:
			_dazu(l, map.handel.emoji_von("import", w), "%s (noch %s)" % [map.handel.name_von("import", w), map._tage_text(float(map.handel.fair[w]))], map.handel.FAIR_FREUDE)
	if k == "co2":
		_dazu(l, "🚢", "Ausflugsschiff mit Solar statt Diesel", map.steg.co2_spart())
		_dazu(l, "⚡", "E-Zug statt Diesellok (jedes Jahr)", map.bahnstrom.co2_spart())
		if map.auftraege.stadt.stand.has("bahn") and not map.bahnstrom.elektrisch:
			_dazu(l, "👷", "Baustelle: Oberleitung für die Bahn", map.bahnstrom.CO2_MIN * map.auftraege.stadt.anteil("bahn"), true)
		_dazu(l, "🌳", "Bäume und Natur (jedes Jahr)", map._natur_co2() - map.bahnstrom.co2_spart() - _container_co2())
		_dazu(l, "🛒", "Einkäufe aus dem Shop", map.laden_art.co2_gespart())
		for id in verkauft:
			var ware: String = String(id).trim_prefix("import|")
			_dazu(l, "💰", "Verkauft: %s" % map.handel.name_von("import" if String(id).begins_with("import|") else "export", ware), float(verkauft[id]["co2"]))
	var res: Array = l.values()
	res.sort_custom(func(a, b): return a["wert"] > b["wert"] if a["bald"] == b["bald"] else not a["bald"])
	return res

func _container_co2() -> float:
	var sum := 0.0
	for cid in map.CONTAINER:
		sum += map._aufsteller_fertig(cid) * float(map.CONTAINER[cid][3])
	return sum

func _zahl(n: float) -> String:
	return String.num(n, 1 if n < 10.0 else 0).trim_suffix(".0").replace(".", ",")

# Einwohner: wie viele Plaetze es gibt, was zum Ziel fehlt und was den Zuzug bremst
func _einwohner(liste: VBoxContainer) -> void:
	var ziel := 0
	if map.ziel.aktiv:
		for z in map.ziel.stadtziele():
			if z[0] == "einwohner":
				ziel = int(z[1])
	var da: int = int(map.population)
	var platz: int = int(map._wohnraum())
	var frei: int = maxi(0, platz - da)
	var r: Array = map._zuzug_rechnung()
	var offen: bool = (ziel > da) != hilft_zu.has("einwohner")
	var kopf := _zeile(liste, Color(0.55, 0.78, 0.45, 0.22) if ziel > 0 else Color(1, 1, 1, 0.1))
	var n := _text("%s 👥 Einwohner: %s%s · Platz für %s" % ["⬇" if offen else "▶", punkte(da), " von %s 🎯" % punkte(ziel) if ziel > 0 else "", punkte(platz)], 15, GELB)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	n.custom_minimum_size.y = 30.0
	kopf.add_child(n)
	var pc: PanelContainer = kopf.get_parent()
	pc.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pc.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed and not Wischen.gewischt:
			if not hilft_zu.erase("einwohner"):
				hilft_zu["einwohner"] = true
			_fuellen.call_deferred())
	if not offen:
		return
	var zeilen: Array = []
	if ziel > platz:
		zeilen.append(["⛔", "Es fehlen Wohnungen für mindestens %s Menschen. Bau Wohnblöcke, sonst ist das Ziel nicht zu schaffen." % punkte(ziel - platz), ROT])
	zeilen.append(["🏠", "Freie Plätze zum Wohnen: %s" % punkte(frei), GRUEN if frei > 0 else ROT])
	zeilen.append(["🚚", "Jeden Monat: etwa +%s ziehen zu, %s ziehen weg" % [punkte(float(r[0]) / 12.0), punkte(float(r[1]) / 12.0)], GRUEN if r[0] > r[1] else ROT])
	if map._luft_not() > 0.05:
		zeilen.append(["😷", "Feinstaub bremst den Zuzug. Sauberere Luft bringt mehr Leute.", ROT])
	for o in map.objs:   # alle neuen Wohnhaeuser
		if o["owner"] == "player" and map.WOHNPLAETZE.has(o["type"]):
			zeilen.append(["🏢", "%s: +%s Plätze" % [map.NEW_BUILDINGS[o["type"]][0], punkte(map._plaetze_in(o))], GRUEN])
		elif o["type"] == "baustelle" and map.WOHNPLAETZE.has(String(o.get("bau_t", ""))):
			zeilen.append(["🚧", "%s: bald +%s Plätze" % [map.NEW_BUILDINGS[o["bau_t"]][0], punkte(float(map.WOHNPLAETZE[o["bau_t"]]))], BLAU])
	for e in zeilen:
		var z := _zeile(liste)
		var em := _text(e[0], 16)
		em.custom_minimum_size.x = 34.0
		z.add_child(em)
		var t := _text(e[1], 14, e[2])
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		z.add_child(t)

func _hilft(liste: VBoxContainer) -> void:
	var t := _text("🧾 Was hilft beim Ziel? Alles Gebaute, Erfundene und Umgebaute", 17, GELB)
	liste.add_child(t)
	var ziele: Array = map.ziel.umweltziele().map(func(z): return z[0]) if map.ziel.aktiv else []
	_einwohner(liste)
	for h in HILFT:
		var k: String = h[0]
		var l: Array = beitraege(k)
		var weniger: bool = k in ["co2", "staub", "muell"]
		var vz: String = "-" if weniger else "+"
		var offen: bool = (k in ziele) != hilft_zu.has(k)
		var r := _zeile(liste, Color(0.55, 0.78, 0.45, 0.22) if k in ziele else Color(1, 1, 1, 0.1))
		var n := _text("%s %s %s: %d Dinge helfen%s" % ["⬇" if offen else "▶", h[1], h[2], l.filter(func(e): return not e["bald"]).size(), "   🎯 Ziel" if k in ziele else ""], 15, GELB)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n.custom_minimum_size.y = 30.0
		r.add_child(n)
		var pc: PanelContainer = r.get_parent()
		pc.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		pc.gui_input.connect(func(ev):
			if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed and not Wischen.gewischt:
				if not hilft_zu.erase(k):
					hilft_zu[k] = true
				_fuellen.call_deferred())
		if not offen:
			continue
		if l.is_empty():
			liste.add_child(_text("      Noch nichts. Tipp oben auf den Balken: Da siehst du, was hilft.", 13))
		for e in l:
			var z := _zeile(liste)
			z.add_child(_bild_oder_emoji(e["emoji"], e["name"], 16))
			var name_ := _text(("%d × %s" % [e["n"], e["name"]]) if e["n"] > 1 else e["name"], 14)
			name_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			name_.clip_text = true
			z.add_child(name_)
			z.add_child(_fest("%s%s%s %s" % ["bald " if e["bald"] else "", vz, _zahl(e["wert"]), h[3]], 130.0, 14, BLAU if e["bald"] else GRUEN))

func _produkt_dek(id: String) -> int:
	var ware: String = id.trim_prefix("import|")
	var jahr: int = int(map.handel.WAREN[ware]["ab"]) if id.begins_with("import|") and map.handel.WAREN.has(ware) else int(map.PRODUCT_YEAR.get(ware, 1980))
	return jahr / 10 * 10

func _links(s: String, breite: float, farbe: Color, groesse: int = 13) -> Label:
	var l := _fest(s, breite, groesse, farbe)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return l

func _gebaeude(liste: VBoxContainer, daten: Array) -> void:
	var kopf := HBoxContainer.new()
	kopf.add_theme_constant_override("separation", 6)
	liste.add_child(kopf)
	var t := _text("🏠 Gebäude", 17, GELB)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(t)
	if daten.is_empty():
		liste.add_child(_text("Noch kein eigenes Gebäude. Kauf ein Grundstück und bau etwas!", 14))
		return
	kopf.add_child(_text("Sortieren:", 13))
	for s in SORTEN:
		var b := Button.new()
		b.text = s[1]
		b.toggle_mode = true
		b.button_pressed = sorte == s[0]
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 13)
		b.pressed.connect(func():
			sorte = s[0]
			_fuellen.call_deferred())
		kopf.add_child(b)
	var gross := {"co2": 1.0, "staub": 1.0, "muell": 1.0, "freude": 0.1}   # laengster Balken je Spalte
	for z in daten:
		for s in gross:
			gross[s] = maxf(gross[s], absf(z[s]))
	var k := _zeile(liste, Color(0, 0, 0, 0))
	var platz := _text("", 12)
	platz.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.add_child(platz)
	for s in [["Wert", "wert"], ["jeden Monat", "geld"], ["CO2", "umwelt"], ["Feinstaub", "umwelt"], ["Restmüll", "umwelt"], ["zufrieden", "freude"], ["Arbeit", "arbeit"]]:
		k.add_child(_fest(s[0], BREITEN[s[1]], 12, Color(0.78, 0.86, 0.76)))
	var gruppen: Dictionary = _nach_dek(daten, func(z): return map.ziel.gebaut_dek(z["o"]))
	for z in gruppen.get(map.ziel.dek(), []):
		_gebaeude_zeile(liste, z, gross)
	for d in range(1980, map.ziel.dek(), 10):
		if not gruppen.has(d):
			continue
		var geld := 0.0
		for z in gruppen[d]:
			geld += float(z["gewinn"])
		if _alt_zeile(liste, "bau%d" % d, "%der: %d Gebäude" % [d, gruppen[d].size()], geld):
			for z in gruppen[d]:
				_gebaeude_zeile(liste, z, gross)

func _gebaeude_zeile(liste: VBoxContainer, z: Dictionary, gross: Dictionary) -> void:
	var o: Dictionary = z["o"]
	var r := _zeile(liste)
	var bild := TextureRect.new()
	bild.custom_minimum_size = Vector2(62, 44)
	bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var bid: String = o["type"] if map.NEW_BUILDINGS.has(o["type"]) else String(map.BILD.get(o["id"], ""))
	bild.texture = map._welt.gebaeude_bild(bid, 1) if bid != "" else null
	if bild.texture == null:
		var e := _text(String(map.BUILD_EMOJI.get(o["type"], "🏠")), 26)
		e.custom_minimum_size = Vector2(62, 44)
		e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		r.add_child(e)
	else:
		r.add_child(bild)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var n := _text(z["name"], 15)
	n.clip_text = true
	v.add_child(n)
	var warn: bool = not String(z["lage"]).begins_with("✅") and not String(z["lage"]).begins_with("🏠")
	v.add_child(_text("Stufe %d · %s" % [int(o["level"]), z["lage"]], 12, GELB if warn else Color(0.75, 0.82, 0.74)))
	r.add_child(v)
	r.add_child(_fest("gemietet" if o["id"] == map.MAX_HOME and map.bude == "miete" else punkte(z["wert"]) + " €", BREITEN["wert"], 14))
	var grau := Color(0.8, 0.8, 0.78)
	r.add_child(_fest(("+" if z["gewinn"] >= 0.5 else "") + punkte(z["gewinn"]) + " €", BREITEN["geld"], 14, GRUEN if z["gewinn"] >= 0.5 else (ROT if z["gewinn"] <= -0.5 else grau)))
	for k in map.klima.HAUPT:
		r.add_child(_balken_text(absf(z[k]) / gross[k], GRUEN if z[k] >= 0.0 else ROT, _weniger(k, z[k]), BREITEN["umwelt"]))
	var f: float = z["freude"]
	r.add_child(_balken_text(absf(f) / gross["freude"], GELB if f >= 0.0 else ROT, ("+" if f >= 0.0 else "") + ("%.1f" % f).replace(".", ","), BREITEN["freude"]))
	r.add_child(_fest("👷 %d" % int(z["arbeit"]), BREITEN["arbeit"], 13))
	# Klick auf die Zeile: hinfahren und Fenster des Gebaeudes oeffnen
	var pc: PanelContainer = r.get_parent()
	pc.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pc.tooltip_text = "Klick: ansehen, modernisieren, hineingehen"
	var oid: String = o["id"]
	pc.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed and not Wischen.gewischt:
			map._ansehen(oid))

func _erfindungen(liste: VBoxContainer, erf: Array) -> void:
	if erf.is_empty():
		return
	_titel(liste, "💡 Erfindungen", "", "im Monat")
	var gruppen: Dictionary = _nach_dek(erf, func(e): return _dek_von_name(e[0]))
	for e in gruppen.get(map.ziel.dek(), []):
		_erf_zeile(liste, e)
	for d in range(1980, map.ziel.dek(), 10):
		if not gruppen.has(d):
			continue
		var geld := 0.0
		for e in gruppen[d]:
			geld += float(e[1])
		if _alt_zeile(liste, "erf%d" % d, "%der: %d Erfindungen" % [d, gruppen[d].size()], geld):
			for e in gruppen[d]:
				_erf_zeile(liste, e)

func _dek_von_name(nm: String) -> int:
	for pid in map.researched:
		if map.PRODUCTS[pid][0] == nm:
			return _produkt_dek(pid)
	return 1980

func _erf_zeile(liste: VBoxContainer, e: Array) -> void:
	var r := _zeile(liste)
	var pid: String = map.erftest.pid_in(e[0])
	if pid != "":
		r.add_child(_erf_bild(pid))
	var n := _text(e[0], 15)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(n)
	_geld_spalten(r, "", e[1])
	r.add_child(_links(e[2], REST, Color(0.78, 0.86, 0.76)))

# Was Max im Shop gekauft hat und was es bringt
func _einkaeufe(liste: VBoxContainer) -> void:
	var a = map.laden_art
	var ids: Array = a.gekauft.filter(func(id): return a.ARTIKEL.has(id))
	if ids.is_empty():
		return
	ids.sort_custom(func(x, y): return float(a.ARTIKEL[x][4].get("leben", 0)) > float(a.ARTIKEL[y][4].get("leben", 0)))
	_titel(liste, "🛒 Einkäufe, die sich lohnen", "", "spart im Monat")
	var gruppen: Dictionary = _nach_dek(ids, func(id): return int(a.ARTIKEL[id][3]) / 10 * 10)
	for id in gruppen.get(map.ziel.dek(), []):
		_artikel_zeile(liste, id)
	for dk in range(1980, map.ziel.dek(), 10):
		if not gruppen.has(dk):
			continue
		var spart := 0.0
		for id in gruppen[dk]:
			spart += float(a.ARTIKEL[id][4].get("leben", 0.0))
		if _alt_zeile(liste, "shop%d" % dk, "%der: %d Einkäufe" % [dk, gruppen[dk].size()], spart):
			for id in gruppen[dk]:
				_artikel_zeile(liste, id)
	var b: int = roundi((1.0 - a.preisfaktor()) * 100.0)
	var s: int = roundi((1.0 - a.zeitfaktor()) * 100.0)
	var zusammen: Array = []
	if b > 0:
		zusammen.append("Bauen %d %% billiger" % b)
	if s > 0:
		zusammen.append("Bauen %d %% schneller" % s)
	_einkauf_zeile(liste, "", "Zusammen", ", ".join(zusammen), a.co2_gespart(), a.ersparnis_monat())

func _artikel_zeile(liste: VBoxContainer, id: String) -> void:
	var d: Array = map.laden_art.ARTIKEL[id]
	var bau: Array = []
	if d[4].has("bau"):
		bau.append("Bauen %d %% billiger" % int(d[4]["bau"]))
	if d[4].has("tempo"):
		bau.append("Bauen %d %% schneller" % int(d[4]["tempo"]))
	_einkauf_zeile(liste, id, String(d[0]), ", ".join(bau), float(d[4].get("co2", 0.0)), float(d[4].get("leben", 0.0)))

func _einkauf_zeile(liste: VBoxContainer, id: String, name_: String, bau: String, co2: float, geld: float) -> void:
	var r := _zeile(liste, Color(1, 1, 1, 0.07) if id != "" else Color(0.55, 0.78, 0.45, 0.22))
	var pfad: String = "res://assets/items/%s.png" % id
	if id != "" and ResourceLoader.exists(pfad):
		var tr := TextureRect.new()
		tr.texture = map._karten_bild(pfad)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(34, 30)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.add_child(tr)
	else:
		var e := _text(String(map.laden_art.ARTIKEL[id][1]) if id != "" else "💚", 20)
		e.custom_minimum_size.x = 34.0
		e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		r.add_child(e)
	var n := _text(name_, 15)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	n.clip_text = true
	r.add_child(n)
	_geld_spalten(r, "", geld)
	var t: Array = []
	if co2 > 0.0:
		t.append("🌍 CO2 -%s t" % String.num(co2, 1).trim_suffix(".0").replace(".", ","))
	if bau != "":
		t.append("🏗️ " + bau)
	r.add_child(_links("   ".join(t), REST, Color(0.78, 0.86, 0.76)))

# ---- Bausteine ----

static func _kasten(farbe: Color, rand: int, linie: Color = Color(0, 0, 0, 0), dicke: int = 0) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = farbe
	st.set_corner_radius_all(8)
	st.set_content_margin_all(rand)
	if dicke > 0:
		st.border_color = linie
		st.set_border_width_all(dicke)
	return st

static func _text(s: String, groesse: int, farbe: Color = Color(0.97, 0.96, 0.9)) -> Label:
	var l := Label.new()
	l.text = s
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	return l

func _fest(s: String, breite: float, groesse: int, farbe: Color = Color(0.97, 0.96, 0.9)) -> Label:
	var l := _text(s, groesse, farbe)
	l.custom_minimum_size.x = breite
	l.clip_text = true
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return l

func _zeile(liste: VBoxContainer, farbe: Color = Color(1, 1, 1, 0.07)) -> HBoxContainer:
	var pc := PanelContainer.new()
	pc.mouse_filter = Control.MOUSE_FILTER_PASS
	var st := _kasten(farbe, 3)
	st.content_margin_left = 8
	st.content_margin_right = 10
	pc.add_theme_stylebox_override("panel", st)
	var r := HBoxContainer.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_constant_override("separation", int(ABSTAND))
	pc.add_child(r)
	liste.add_child(pc)
	return r

func _balken(anteil: float, farbe: Color, hoehe: float) -> Control:
	var b := ProgressBar.new()
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.show_percentage = false
	b.max_value = 1.0
	b.step = 0.001
	b.value = clampf(anteil, 0.0, 1.0)
	b.custom_minimum_size.y = hoehe
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_stylebox_override("background", _kasten(Color(0, 0, 0, 0.4), 0))
	b.add_theme_stylebox_override("fill", _kasten(farbe, 0))
	return b

# Balken mit Wert darunter
func _balken_text(anteil: float, farbe: Color, s: String, breite: float) -> Control:
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 1)
	v.custom_minimum_size.x = breite
	v.add_child(_balken(anteil, farbe, 11.0))
	v.add_child(_fest(s, breite, 12))
	return v
