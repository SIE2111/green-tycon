extends Node
# Admin-Simulation: Ein Roboter-Spieler spielt die Jahrzehnte mit den echten Spielfunktionen durch
# (1980er, mit "-- dek=1990" danach auch die 1990er)
# und schreibt einen Bericht (Zeit, Ziele, Geld).
# Zwei Arten: (1) im laufenden Spiel (im_spiel = true, Knopf in den Einstellungen): der Roboter spielt auf dem
# echten Stand weiter, vorher wird der Stand gesichert, danach spielt Max von dort aus weiter.
# (2) Eigener Prozess mit leerer Stadt (Szene Simulation.tscn, auch ohne Fenster): liest und schreibt keinen Spielstand (TileWorld.SIM).

const TileWorldScript = preload("res://scripts/TileWorld.gd")
const BERICHT := "user://simulation_bericht.txt"
const SCHRITT := 5.0              # Spieltage je Schritt
const RESERVE := 2000.0           # so viel Geld behaelt der Spieler fuer Miete und Essen
const MAX_VERLAENGERUNG := 6      # Jahre, dann bricht die Simulation ab
const ZEITRAFFER_SEK := 110.0     # so lange dauert das Zuschauen (120 Monate)

var c                             # BuildingMap
var bg: ColorRect
var stand: Label                  # Ziele unter der Ueberschrift
var _zeigen := false              # mit Fenster: Karte im Zeitraffer zeigen
var kopf: Label
var minuten := 0.0                # echte Spielzeit am Bildschirm
var min_modus := {"Leerlauf": 0.0, "Bauen/Produzieren": 0.0, "Lernen/Erfinden": 0.0}
var zeilen: Array = []            # eine Zeile je Jahr
var erreicht: Dictionary = {}     # Ziel -> Jahr, in dem es zum ersten Mal geschafft war
var min_geld := INF
var monate := 0
var monate_geldnot := 0           # Monate, in denen etwas am Geld scheiterte
var gebaut: Array = []
var erfunden_am: Dictionary = {}
var _geldnot := false
var _sparen := 0.0                # soviel legt der Spieler fuer den naechsten Umbau zurueck
var umgebaut: Array = []
var start_erfuellt: Array = []    # Ziele, die man ohne etwas zu tun schon hat
var _stellen: Dictionary = {}     # Groesse -> Stellen nach Preis
var letzte := 1980                # bis zu diesem Jahrzehnt wird gespielt
var dek := 1980                   # das laufende
var soll: Array = []              # seine Umweltziele, so wie sie wirklich gelten
var minuten_davor := 0.0          # Spielzeit bis zum Beginn des Jahrzehnts
var verlaengert := 0               # Jahre Verlaengerung im laufenden Jahrzehnt
var berichte: Array = []          # fertige Berichte frueherer Jahrzehnte
var im_spiel := false             # laeuft im echten Spiel (c ist dann schon gesetzt)
var _abbruch := false

func _ready() -> void:
	if im_spiel:
		_start_im_spiel()
		return
	seed(7)   # gleiche Stadt bei jedem Lauf, damit man Aenderungen vergleichen kann
	for a in OS.get_cmdline_user_args():
		if a.begins_with("seed="):   # andere Stadt und anderer Zufall: mehrere Laeufe vergleichen
			seed(int(a.substr(5)))
	TileWorldScript.SIM = true
	var spiel = load("res://scenes/MainMap.tscn").instantiate()
	add_child(spiel)
	for k in spiel.get_children():
		if k.has_method("_raum_key"):
			c = k
	for a in OS.get_cmdline_user_args():
		if a.begins_with("dek="):
			letzte = clampi(int(a.substr(4)), 1980, 2030)
	c._ki_gesagt["einfuehrung"] = true
	c.set_process(false)          # die Zeit treibt nur die Simulation
	_zeigen = DisplayServer.get_name() != "headless"
	c.visible = _zeigen
	_fenster()
	await get_tree().process_frame
	await get_tree().process_frame
	# was im Spiel sonst nebenbei passiert: Bahn, Kohlelager, Gruende am Gleis
	if c._welt.bahn == null:
		c._bahn_anlegen()
	c.kohle.anlegen()
	c._gleis_gruende()
	c.bahnstrom.anlegen()
	await _spielen()
	_fertig()

# Im laufenden Spiel: auf dem echten Stand weiterspielen. Vorher Kopie von Spielstand und Karte.
func _process(_delta: float) -> void:
	# Die Leiste ist so hoch wie ihr Text; die Meldungen der Karte ruecken darunter
	if _zeigen and is_instance_valid(bg) and is_instance_valid(c) and bg.anchor_bottom == 0.0:
		var v: Control = kopf.get_parent()
		bg.offset_bottom = maxf(96.0, v.get_combined_minimum_size().y + 32.0)
		c.sim_leiste = bg.offset_bottom
	if im_spiel and is_instance_valid(c) and not c.is_processing():
		c._eintritt_auffrischen()   # die Tuerknoepfe wandern mit der Karte mit

func _start_im_spiel() -> void:
	_zeigen = true
	dek = c.ziel.dek()
	letzte = maxi(letzte, dek)
	c._save_game()
	for pfad in [c.SAVE_PATH, TileWorldScript.KARTE_SPEICHER]:
		if FileAccess.file_exists(pfad):
			DirAccess.copy_absolute(pfad, String(pfad) + ".vor_simulation")
	c.set_process(false)          # die Zeit treibt nur die Simulation
	_fenster()
	await get_tree().process_frame
	await get_tree().process_frame
	await _spielen()
	_fertig()

func _fenster() -> void:
	var ebene := CanvasLayer.new()
	ebene.layer = 100
	add_child(ebene)
	bg = ColorRect.new()
	bg.color = Color(0.12, 0.09, 0.06)
	bg.set_anchors_preset(Control.PRESET_TOP_WIDE if _zeigen else Control.PRESET_FULL_RECT)
	bg.offset_bottom = 96.0 if _zeigen else 0.0
	ebene.add_child(bg)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 24
	v.offset_top = 16
	v.offset_right = -24
	v.offset_bottom = -16
	ebene.add_child(v)
	kopf = Label.new()
	kopf.text = "🧪 Simulation läuft ..."
	kopf.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kopf.add_theme_font_size_override("font_size", 24)
	if im_spiel:
		kopf.custom_minimum_size = Vector2(0, 44)   # so hoch wie der Knopf rechts, die Werte stehen darunter
	v.add_child(kopf)
	stand = Label.new()
	stand.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stand.add_theme_font_size_override("font_size", 16)
	v.add_child(stand)
	if im_spiel:
		var stopp := Button.new()
		stopp.text = "⏹ Abbrechen und weiterspielen"
		stopp.focus_mode = Control.FOCUS_NONE
		stopp.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		stopp.grow_horizontal = Control.GROW_DIRECTION_BEGIN   # waechst nie ueber den Rand
		stopp.offset_left = -300.0
		stopp.offset_right = -24.0
		stopp.offset_top = 12.0
		stopp.offset_bottom = 56.0
		stopp.pressed.connect(func(): _abbruch = true)
		ebene.add_child(stopp)

func _spielen() -> void:
	while true:
		await _jahrzehnt()
		if _abbruch:
			return
		if dek >= letzte or c.ziel.dek() <= dek:
			return
		berichte.append(_bericht())
		_speichern("\n\n\n".join(berichte))   # Zwischenstand, falls der Lauf abbricht
		print(berichte.back())
		# neues Jahrzehnt: neu zaehlen (Geld, Haeuser und Erfindungen bleiben)
		dek = c.ziel.dek()
		minuten_davor = minuten
		for k in min_modus:
			min_modus[k] = 0.0
		zeilen = []
		verlaengert = 0
		erreicht = {}
		min_geld = INF
		monate = 0
		monate_geldnot = 0
		gebaut = []
		erfunden_am = {}
		umgebaut = []
		start_erfuellt = []

func _jahrzehnt() -> void:
	var tage_monat := 0.0
	var zeigen: bool = _zeigen and dek == letzte   # fruehere Jahrzehnte laufen ohne Zuschauen durch
	soll = c.ziel.ziele().duplicate(true)
	for z in c.ziel.ziele():
		if c.ziel.geschafft(z):
			start_erfuellt.append(z[0])
	_zug()
	while c.ziel.dek() == dek and c.ziel.jahre <= MAX_VERLAENGERUNG and monate < 250 and not _abbruch and not c._ended:   # 2040 ist das Spiel zu Ende
		var bauen: bool = c._wird_gebaut() or not c.prod.auftraege.is_empty()
		var tempo: float = c.ARBEITS_UHR if bauen or c._etwas_laeuft() else c.LEERLAUF
		var m: float = SCHRITT * c.YEAR_SECONDS / c.DAYS_PER_YEAR / tempo / 60.0
		minuten += m
		min_modus["Bauen/Produzieren" if bauen else ("Lernen/Erfinden" if c._etwas_laeuft() else "Leerlauf")] += m   # LEERLAUF ist jetzt auch 1.0
		if c._days_done + SCHRITT >= c.DAYS_PER_YEAR:
			_merke_jahr()
			c._next_year()
			print("Jahr ", c._year())
		else:
			c._days_done += SCHRITT
			c._advance_days(SCHRITT)
		if c.ziel.pruefen() and c.ziel.dek() == dek:   # frueher fertig: gleich ins naechste Jahrzehnt, wie im Spiel
			_merke_ziele()
			_merke_jahr()
			c._next_year(true)
		tage_monat += SCHRITT
		_merke_ziele()
		if c.ziel.dek() == dek:
			verlaengert = maxi(verlaengert, int(c.ziel.jahre))
		if tage_monat >= c.TAGE_MONAT:
			tage_monat -= c.TAGE_MONAT
			monate += 1
			if c.ziel.dek() > dek:
				break
			_zug()
			min_geld = minf(min_geld, float(c.dash.player_capital))
			if _geldnot and not c._wird_gebaut() and c._pending.is_empty():   # nichts geht, weil Geld fehlt
				monate_geldnot += 1
			kopf.text = "⏩ Jahr %d · %s € · Spielzeit %s" % [c._year(), c.projekte.punkte(_geld()), _dauer(minuten)]
			if _zeigen:
				_auffrischen()
				await get_tree().create_timer(ZEITRAFFER_SEK / 120.0).timeout
			elif monate % 12 == 0:   # ohne Fenster: nur einmal im Jahr auf ein Bild warten, das geht viel schneller
				await get_tree().process_frame

# Karte und Leiste nachziehen, Fenster wegraeumen, die sonst auf einen Klick warten
func _auffrischen() -> void:
	c._popup.visible = false
	if c._confirm_layer != null:   # Preise und Zeugnisse warten sonst auf "Super!"
		c._confirm_layer.queue_free()
		c._confirm_layer = null
	c._update_info_bar()
	c._update_tasks_panel()
	if c._clock != null:
		c._clock.queue_redraw()
	stand.text = "   ".join(c.ziel.ziele().map(func(z): return "%s %s%s" % [c.ziel.name_von(z[0]), c.ziel.wert_jetzt(z[0]), " ✔" if c.ziel.geschafft(z) else ""]))

# ---- Was der Spieler in einem Monat tut ----
func _geld() -> float:
	return float(c.dash.player_capital)

func _leisten(preis: float, reserve: float = RESERVE) -> bool:
	if _geld() >= preis + reserve + _sparen:
		return true
	_geldnot = true
	return false

func _zug() -> void:
	_geldnot = false
	if _geld() < 1500.0 and c._job.is_empty():
		c._job_start("fabrik", "monat")
	_sparen = 0.0
	for a in OS.get_cmdline_user_args():   # "-- hilfe=8": so viele kleine Auftraege im Monat, sonst 2 wie ein gemuetlicher Spieler
		if a.begins_with("hilfe="):
			hilfe = int(a.substr(6))
	helfen += c.auftraege.roboter(hilfe)
	_projekt()
	_personal()
	if c.auftraege.fluss_offen() and _leisten(float(c.auftraege.FLUSS[c.auftraege.schritt][1]), 3000.0) and c.auftraege.schritt_start():
		print("FLUSS ", c._year(), " ", c.auftraege.FLUSS[c.auftraege.schritt][0])
	_umbauen()
	_erfinden()
	_coins()
	_verkaufen()
	_bauen()
	_container()
	if dek >= 2000 and _geld() > 60000.0:
		c.steg.umruesten()
	_bruecke()
	_wege()
	c._grund_pruefung = -100000   # im Spiel alle 8 s, der Roboter rechnet schneller
	c._grund_nachschub()
	for s in c.mat.gebraucht():
		if not c.mat.vertrag.has(s):
			c.mat.handeln(String(s) + "|vertrag")

# Container stellt ein Spieler auch auf, sobald der Recyclinghof steht: einen je Zug, abwechselnd die Sorten
func _container() -> void:
	if not c._recyclinghof_fertig():
		return
	var sorten: Array = c.CONTAINER.keys()
	sorten.sort_custom(func(a, b): return c._aufsteller_anzahl(a) < c._aufsteller_anzahl(b))
	var bpid: String = sorten[0]
	if c._aufsteller_anzahl(bpid) >= c.MAX_AUFSTELLER or not _leisten(c._aufsteller_preis(bpid)):
		return
	for i in 400:
		var k := Vector2i(randi_range(-20, 20), randi_range(-20, 20))
		if c._box_hindernis(k, "box_" + bpid) == "" and c._pay(c._aufsteller_preis(bpid)):
			c._welt.land_neu("box_" + bpid, k, 1)
			c._box_bau.append([bpid, 0.4 / c.ARBEIT_TEMPO])
			return

# Stadt-Projekte macht der Roboter mit (Wunsch des Nutzers 26.12.2026); drei von vier Fragen beantwortet er richtig
func _projekt() -> void:
	var st = c.auftraege.stadt
	if st.offen != 0:
		st.entscheide(randf() < 0.75)
	var p: Dictionary = st.naechstes()
	if st.laeuft() or p.is_empty() or c._year() < int(p["ab"]) or c._free_hours() < st.STUNDEN:
		return
	st.roboter("verlieren" in OS.get_cmdline_user_args())   # "-- verlieren": alle Ausschreibungen gehen an Brachvogel
	if st.bereit != "":
		st.start()
	if st.laeuft():
		gebaut.append("%d Projekt %s" % [c._year(), p["name"]])
	elif st.verloren.has(p["id"]):
		gebaut.append("%d Projekt verloren: %s" % [c._year(), p["name"]])

# Jedes Gebaeude bekommt Strasse oder Weg: kurze Wege wie im Spiel, weite als Strasse (Wunsch des Nutzers 22.12.2026)
var wege_gebaut := 0
var hilfe := 2
var helfen := 0

func _wege() -> void:
	c._welt._rechne_zufahrten()
	for o in c.objs.duplicate():
		if o["type"] == "leer" or not c._welt.ohne_weg.has(o["id"]):
			continue
		var n: int = c._weg_automatisch(o, 0.0)
		if n < 0:
			n = c._weg_automatisch(o, 0.0, true)
		if n > 0:
			wege_gebaut += 1

# Ab 1990 baut der Roboter wie ein Spieler Bruecken ueber den Fluss: hoechstens eine je Jahr, nie zwei dicht beieinander
const BRUECKEN_MAX := 4
var _bruecke_jahr := 0
var bruecken := 0

func _bruecke() -> void:
	if c._year() < c.BRUECKE_AB or bruecken >= BRUECKEN_MAX or _bruecke_jahr == c._year():
		return
	var beste: Array = []
	for k in c._welt.boden:
		if c._welt.boden[k] != "wasser":
			continue
		var nah := false
		for t in c._welt.strassen:   # schon eine Bruecke in der Naehe?
			if typeof(c._welt.strassen[t]) == TYPE_STRING and c._welt.strassen[t] == "bruecke" and Vector2(t).distance_to(Vector2(k)) < 8.0:
				nah = true
				break
		if nah:
			continue
		var reihe: Array = c._bruecke_reihe(k)
		if reihe.is_empty():
			continue
		if beste.is_empty() or reihe.size() < beste.size() or (reihe.size() == beste.size() and Vector2(k).distance_to(Vector2(c._welt.N, c._welt.N) / 2.0) < Vector2(beste[0]).distance_to(Vector2(c._welt.N, c._welt.N) / 2.0)):
			beste = reihe
	if beste.is_empty():
		return
	var preis: float = c.BRUECKE_PREIS * beste.size()
	if not _leisten(preis, RESERVE + 100000.0) or not c._pay(preis):
		return
	c._bruecke_setzen(beste)
	bruecken += 1
	_bruecke_jahr = c._year()
	gebaut.append("%d Brücke (%d Felder)" % [c._year(), beste.size()])

# Forschungshalle: Stelle ausschreiben und einstellen (der Windkanal braucht Mitarbeiter)
func _personal() -> void:
	if c._halle().is_empty() or c.mitarbeiter >= 2:
		return
	if c._bewerber != "":
		c._einstellen()
	elif _leisten(c.MA_ANZEIGE):
		c._stelle_ausschreiben()

func _wunschliste() -> Array:
	var noetig: Array = c.BAU_BRAUCHT.values()
	var l: Array = c.PRODUCTS.keys().filter(func(p): return int(c.PRODUCT_YEAR.get(p, 1980)) < dek + 10 and p != "stahl" and not (p in c.researched) and not (p in c._pending) and c._prod_ok(p))
	var rang := func(p): return (0 if c.filt.FILTER.has(p) else (1 if p in noetig else 2)) * 10000 + int(c.PRODUCT_YEAR.get(p, 1980))
	l.sort_custom(func(a, b): return rang.call(a) < rang.call(b))
	return l

# "-- coins=35": so viele AI-Coins bekommt der Spieler im Jahr und macht damit Erfindungen, dann Baustellen fertig
var _coins_jahr := -1.0
var _coins_weg := 0
var _topf := 20.0   # nur dieses Guthaben zaehlt, nicht was der Roboter bei den Auftraegen bekommt

func _coins() -> void:
	if _coins_jahr < 0.0:
		_coins_jahr = 0.0
		for a in OS.get_cmdline_user_args():
			if a.begins_with("coins="):
				_coins_jahr = float(a.substr(6))
	if _coins_jahr <= 0.0:
		return
	_topf += _coins_jahr / 12.0
	for zeichen in ["💡", "🚧"]:
		for a in c.aicoins._arbeiten():
			var preis: int = c.aicoins.kosten(a[1])
			if String(a[0]).begins_with(zeichen) and preis <= int(_topf):
				_topf -= preis
				_coins_weg += preis
				a[2].call()

func _erfinden() -> void:
	if not c._pending.is_empty():
		return
	for pid in _wunschliste():
		if c.lab_level < c._lab_need(pid):
			if c._lab_left <= 0.0 and (c.lab_level < 2 or c._eigenlabor()) and _leisten(c.LAB_COSTS[c.lab_level]):
				c._card_lab()
			return
		var r: Array = c.REQ.get(pid, [[], []])
		for s in r[0]:
			if not (s in c.skills):
				if not c._learning.has(s) and int(c.SKILLS[s][2]) <= c._year() and _leisten(float(c.SKILLS[s][3])):
					c._learn_skill(String(s), 1, float(c.SKILLS[s][3]), 4.0)
		for t in r[1]:
			if not (t in c.tools) and _leisten(float(c.TOOLS[t][2])):
				c._card_tool(String(t))
		if c._missing(pid).is_empty():
			c._card_invent(pid)
			if pid in c._pending:
				erfunden_am[pid] = c._year()
				return
			_geldnot = true

func _verkaufen() -> void:
	for id in c.filt.FILTER.keys():
		if not (id in c.researched):
			continue
		if int(c.prod.lager.get(id, 0)) > 0:
			for w in c.filt.WERKE.keys():
				if int(c.prod.lager.get(id, 0)) > 0 and c.filt.platz(w, id) > 0:
					c.filt.verkaufen(w, id)
		elif c.filt.offen(id) > 0 and not c.prod.auftraege.any(func(a): return a["pid"] == id):
			if not c.prod.filter_hallen().is_empty():
				if _leisten(float(c.filt.FILTER[id]["material"])):
					c.filt.bauen(id, c.prod.filter_hallen()[0])
			elif _leisten(c.filt.fremd_preis(id)):
				c.filt.fremd_bauen(id)
	for pid in c.researched:
		if not c.filt.FILTER.has(pid) and pid != "stahl" and not c.FABRIK_NO.has(pid) and not c.licenses.has(pid) and c._aktiv(pid):
			c._license_deal(pid, "annehmen")
	if "serien" in OS.get_cmdline_user_args():   # "-- serien": Serienvertraege in Max' eigenen Werken zuerst, das beste zuerst
		for w in c.prod.WERKE.keys():
			if not c.prod.serie_geht(w) or c.prod.voll(w):
				continue
			var beste: Array = c.prod.produkte(w).filter(func(p): return p in c.researched and c.prod.serie_von(p).is_empty() and c._aktiv(p) and c._nur_produktion(p))
			beste.sort_custom(func(x, y): return c.prod.serie_netto(w, x, c.prod.serie_stueck(w, x)) > c.prod.serie_netto(w, y, c.prod.serie_stueck(w, y)))
			if not beste.is_empty():
				c.prod.serie_start(w, beste[0])
	for w in c.prod.WERKE.keys():
		if not c.prod.da(w) or c.prod.voll(w):
			continue
		var liste: Array = c.prod.produkte(w)
		# zuerst, was ein Bauwerk noch braucht
		var noetig := func(p): return p in c.BAU_BRAUCHT.values() and not c._hat_abnehmer(p)
		liste.sort_custom(func(x, y): return noetig.call(x) and not noetig.call(y))
		for pid in liste:
			var f: Dictionary = c.prod.fehlt_stoff(w, pid, c.prod.mat_stueck(w, pid))
			if not f.is_empty() and pid in c.researched and int(c.prod.auftrag_jahr.get(pid, 0)) != c._year() and _leisten(c.prod.stoff_kosten(f)):
				c.prod.bestellen(w, String(pid) + "|material")
			if not c.prod.voll(w) and pid in c.researched and int(c.prod.auftrag_jahr.get(pid, 0)) != c._year():
				c.prod.bestellen(w, String(pid) + "|auftrag")

func _anzahl(t: String) -> int:
	return c.objs.filter(func(o): return o["owner"] == "player" and (o["type"] == t or (o["type"] == "baustelle" and o.get("bau_t", "") == t))).size()

# Offene Ziele zuerst: Gebaeude, die beim Muell, Strom, Wasser oder Feinstaub helfen
func _hilft(t: String) -> bool:
	for z in c.ziel.ziele():
		var art: String = {"muell": "recycling", "staub": "luft"}.get(z[0], z[0])
		if not c.ziel.geschafft(z) and c.klima.BAUWERK.get(art, {}).has(t):
			return true
	return false

func _bauen() -> void:
	if c._bau_voll():
		return
	var los := 0
	var typen: Array = c.NEW_BUILDINGS.keys().filter(func(t): return c._build_ok(t) and int(c.BUILD_YEAR.get(t, 1980)) < dek + 10 and not (t in c.PRIVAT) and t != "maxlabor" and _anzahl(t) == 0)
	typen.sort_custom(func(a, b): return float(c.NEW_BUILDINGS[a][1]) - (1000000.0 if _hilft(a) else 0.0) < float(c.NEW_BUILDINGS[b][1]) - (1000000.0 if _hilft(b) else 0.0))
	if dek >= 1990 and _anzahl("forschungshalle") == 0:   # ohne eigenes Labor keine neuen Erfindungen
		typen.erase("forschungshalle")
		typen.push_front("forschungshalle")
	# Zu wenig Wohnungen: zuerst noch ein Wohnhaus, das mit den meisten Plaetzen je Euro
	if c._wohnraum() - c.population < 150.0 and c.objs.filter(func(o): return o["type"] == "baustelle" and c.WOHNPLAETZE.has(String(o.get("bau_t", "")))).size() < (2 if typen.is_empty() or _geld() > 60000.0 else 1):
		var wohnen: Array = c.WOHNPLAETZE.keys().filter(func(t): return c._build_ok(t) and c._bau_sperre(t) == "")
		wohnen.sort_custom(func(a, b): return c._bau_preis(a) / float(c.WOHNPLAETZE[a]) < c._bau_preis(b) / float(c.WOHNPLAETZE[b]))
		if _geld() > 60000.0 and not wohnen.is_empty():   # genug Geld: das groesste Haus, aber keines, das je Bewohner viel mehr kostet
			var guenstig: float = c._bau_preis(wohnen[0]) / float(c.WOHNPLAETZE[wohnen[0]])
			# Hochhaeuser nur, wenn danach noch die Haelfte vom Geld fuer die Umwelt bleibt (31.12.2026)
			var billigstes: String = wohnen[0]
			wohnen = wohnen.filter(func(t): return c._bau_preis(t) / float(c.WOHNPLAETZE[t]) < guenstig * 3.0 and c._bau_preis(t) <= _geld() * 0.5)
			if wohnen.is_empty():
				wohnen = [billigstes]
			wohnen.sort_custom(func(a, b): return int(c.WOHNPLAETZE[a]) > int(c.WOHNPLAETZE[b]))
		if not wohnen.is_empty():
			typen.push_front(wohnen[0])
	for t in typen:
		if los >= 2 or c._bau_voll():
			return
		if not _leisten(c._bau_preis(t) + c.mat.bau_kosten(t)):
			continue
		c.mat.bau_einkaufen(t)   # Material zum Bauen zuerst besorgen
		if c._bau_sperre(t) != "":
			continue
		if not _platz_holen(t):
			continue
		var vorher: int = _anzahl(t)
		c._card_build(t)
		if _anzahl(t) > vorher:
			los += 1
			gebaut.append("%d %s" % [c._year(), c.NEW_BUILDINGS[t][0]])

# Passenden Grund haben oder kaufen
func _platz_holen(t: String) -> bool:
	var g: int = c._bau_g(t)
	if not c._plot_fuer(t).is_empty():
		return true
	if c.BAU_PLOT.has(t) or t in c.BAU_GLEIS:
		for o in c.objs:
			var id: String = String(o["id"])
			if o["type"] == "leer" and o["owner"] != "player" and o["forsale"] and (c._platz_passt(t, o) if c.BAU_PLOT.has(t) else id.begins_with("gleis_")):
				if _leisten(float(o["price"]) + c._bau_preis(t)):
					c._kauf_handel(id, "kaufen")
				break
		return not c._plot_fuer(t).is_empty()
	if not c._zusammen_platz(g, t).is_empty():
		return true
	var a: Dictionary = c._bestes_angebot(g, t)
	if a.is_empty() and c._year() >= c.GRUND_WAHL_AB:
		return _grund_suchen(t, g)
	if a.is_empty() or not _leisten(float(a["kosten"]) + c._bau_preis(t)):
		return false
	var oid: String = String(a["o"]["id"])
	c._kauf_handel(oid, "kaufen")
	if int(a["wiese"]) > 0:
		c._nebenan_kaufen(oid, g)
	return not c._plot_fuer(t).is_empty() or not c._zusammen_platz(g, t).is_empty()

# Ab 1990: die billigste freie Stelle auf der Karte kaufen
func _grund_suchen(t: String, g: int) -> bool:
	c._grund_g = g
	c._grund_typ = ""
	c._grund_zu = c._belegte_kacheln(true)
	if not _stellen.has(g):   # einmal nach Preis sortieren, der Preis haengt nur vom Ort ab
		var alle: Array = []
		for x in range(-12, 52):
			for y in range(-12, 52):
				alle.append([c._grund_preis(g, Vector2i(x, y)), Vector2i(x, y)])
		alle.sort_custom(func(a, b): return a[0] < b[0])
		_stellen[g] = alle
	var ort := Vector2i(999, 999)
	var preis := INF
	for e in _stellen[g]:
		if float(e[0]) + c._bau_preis(t) + RESERVE + _sparen > _geld():
			_geldnot = true
			break
		if c._grund_frei(e[1]):
			preis = e[0]
			ort = e[1]
			break
	if preis == INF or not _leisten(preis + c._bau_preis(t)):
		return false
	c._grund_nehmen(ort, preis)
	return not c._plot_fuer(t).is_empty()

# Ist das CO2-Ziel noch offen: den Umbau nehmen, der je Tonne am wenigsten kostet, und dafuer sparen
func _umbauen() -> void:
	# Hoechstens drei Bauwerke gleichzeitig, wie im Spiel: einen Platz fuer Umbauten, die anderen fuer Neues
	if c._bau_voll() or c.objs.any(func(o): return c._im_umbau(o)):
		return
	for z in c.ziel.ziele():
		if z[0] == "co2" and c.ziel.geschafft(z):
			return
	var best: Dictionary = {}
	var best_kosten := 0.0
	for o in c.objs:
		if (o["type"] != "industrie" and o["type"] != "wohn") or float(o["emission"]) <= 0.0 or c._unverkaeuflich(o) or c._im_umbau(o):
			continue
		var kosten: float = c._altpreis(o) * 0.5 + (float(o["price"]) if o["owner"] != "player" else 0.0)
		# Bauplaetze sind knapp: von allem, was Max bezahlen kann, das mit dem meisten CO2; sonst das guenstigste je Tonne
		var geht: bool = _geld() >= kosten + RESERVE
		var best_geht: bool = not best.is_empty() and _geld() >= best_kosten + RESERVE
		if best.is_empty() or (geht and not best_geht) or (geht and float(o["emission"]) > float(best["emission"])) or (not geht and not best_geht and kosten / (float(o["emission"]) + 10.0) < best_kosten / (float(best["emission"]) + 10.0)):
			best = o
			best_kosten = kosten
	if best.is_empty():
		return
	if _geld() < best_kosten + RESERVE:
		# erst verdienen lassen, dann sparen; in den 2030ern gleich, wenn genug Bauwerke stehen und nur noch das CO2 fehlt
		if c._year() >= dek + 6 or dek >= 2030 and c.ziel.ziele().all(func(z): return z[0] != "bauwerke" or c.ziel.geschafft(z)):
			_sparen = best_kosten
		return
	if best["owner"] != "player":
		c._kauf_handel(String(best["id"]), "kaufen")
	if best["owner"] == "player":
		c._current = best
		c._do_convert()
		umgebaut.append("%d %s" % [c._year(), best["name"]])

# ---- Bericht ----
func _merke_ziele() -> void:
	for z in c.ziel.ziele():
		if not erreicht.has(z[0]) and c.ziel.geschafft(z):
			erreicht[z[0]] = c._year()

func _merke_jahr() -> void:
	var plus: float = c.projekte.summe(c.projekte.einnahmen()) - c.projekte.summe(c.projekte.ausgaben())
	var werte: Array = c.ziel.ziele().map(func(z): return "%s %s%s" % [c.ziel.name_von(z[0]), c.ziel.wert_jetzt(z[0]), " ✔" if c.ziel.geschafft(z) else ""])
	zeilen.append("%d%s | Geld %s € | Monat %+d € | %s | nach %s Spielzeit" % [c._year(), " (Verlängerung)" if c.ziel.aktiv else "", c.projekte.punkte(_geld()), int(plus), " | ".join(werte), _dauer(minuten)])

func _dauer(m: float) -> String:
	return "%d h %02d min" % [int(m) / 60, int(m) % 60]

func _bericht() -> String:
	var geschafft: bool = c.ziel.dek() > dek or c.ziel.alle()   # nach den 2030ern kommt kein Jahrzehnt mehr
	var t: Array = []
	t.append("SIMULATION %d. JAHRZEHNT (%der)" % [(dek - 1970) / 10, dek])
	t.append("")
	t.append("Ergebnis: %s" % ("GESCHAFFT, weiter ins Jahr %d" % c._year() if geschafft else "NICHT geschafft, auch nach %d Jahren Verlängerung" % verlaengert))
	t.append("Jahre Verlängerung: %d" % verlaengert)
	t.append("Punkte (Tage früher als geplant): %s, AI-Coins ausgegeben: %d" % [str(c.ziel.punkte.get(str(dek), "–")), _coins_weg])
	t.append("Wege und Straßen zu Gebäuden gebaut: %d, Gebäude noch ohne Weg: %d, Brücken: %d" % [wege_gebaut, c._welt.ohne_weg.keys().filter(func(id): return not c._find(id).is_empty() and c._find(id)["type"] != "leer").size(), bruecken])
	t.append("")
	t.append("ZEIT (ohne Lesen und Klicken)")
	t.append("Gesamt: %s" % _dauer(minuten - minuten_davor))
	for k in min_modus:
		t.append("  %s: %s" % [k, _dauer(min_modus[k])])
	t.append("")
	t.append("ZIELE (erstes Jahr, in dem sie erfüllt waren)")
	var umwelt: Array = soll.map(func(z): return z[0]).filter(func(k): return c.ziel.ZIELE[dek][1].any(func(z): return z[0] == k))
	for k in umwelt + ["einwohner", "zufrieden", "bauwerke", "ideen"]:
		var ziel: Array = [k, soll.filter(func(z): return z[0] == k)[0][1] if k in umwelt else c.ziel.STADT_ZIELE[dek][k]]
		t.append("  %s (Ziel %d): %s" % [c.ziel.name_von(k), int(ziel[1]), str(erreicht[k]) if erreicht.has(k) else "nie"])
	t.append("")
	t.append("GELD")
	t.append("Am Ende: %s €, am knappsten: %s €" % [c.projekte.punkte(_geld()), c.projekte.punkte(min_geld)])
	t.append("Monate, in denen wegen Geld gar nichts voranging: %d von %d" % [monate_geldnot, monate])
	t.append("Laufende Serien am Ende: %d, Serien im Monat: %s €" % [c.prod.serien.size(), c.projekte.punkte(c.prod.serien_monat())])
	t.append("Gewinn aus Aufträgen für Erfindungen: %s €" % c.projekte.punkte(c.prod.verdient))
	c.prod.verdient = 0.0
	var quellen: Array = []   # die groessten Einnahmen einzelner Gebaeude, damit man sieht, woher das Geld kommt
	for o in c.objs:
		if o["owner"] == "player":
			quellen.append([String(o["name"]) + " (" + String(o["type"]) + ", Stufe " + str(o["level"]) + ")", c._einnahme_jahr(o) * c.umsatz_faktor() / 12.0])
	quellen.sort_custom(func(x, y): return x[1] > y[1])
	t.append("Größte Einnahmen je Monat: " + ", ".join(quellen.slice(0, 10).map(func(q): return "%s %s €" % [q[0], c.projekte.punkte(q[1])])))
	for art in [["Einnahmen", c.projekte.einnahmen()], ["Ausgaben", c.projekte.ausgaben()]]:
		var teile: Array = art[1].duplicate()
		teile.sort_custom(func(x, y): return x[1] > y[1])
		t.append("%s je Monat am Ende: %s" % [art[0], ", ".join(teile.map(func(z): return "%s %s €" % [z[0], c.projekte.punkte(float(z[1]))]))])
	t.append("")
	var sofort: Array = start_erfuellt.map(func(k): return c.ziel.name_von(k))
	t.append("SCHON ZU BEGINN ERFÜLLT: %s" % (", ".join(sofort) if not sofort.is_empty() else "nichts"))
	t.append("")
	t.append("JAHR FÜR JAHR")
	t.append_array(zeilen)
	t.append("")
	t.append("UMGEBAUT (%d): %s" % [umgebaut.size(), ", ".join(umgebaut)])
	t.append("")
	t.append("GEBAUT (%d): %s" % [gebaut.size(), ", ".join(gebaut)])
	t.append("")
	t.append("ERFUNDEN (%d): %s" % [erfunden_am.size(), ", ".join(erfunden_am.keys().map(func(p): return "%d %s" % [erfunden_am[p], c.PRODUCTS[p][0]]))])
	var rest: Array = []
	for typ in c.NEW_BUILDINGS:
		if int(c.BUILD_YEAR.get(typ, 1980)) < dek + 10 and _anzahl(typ) == 0 and not (typ in c.PRIVAT) and typ != "maxlabor":
			var warum: String = c._bau_sperre(typ)
			rest.append("%s (%s)" % [c.NEW_BUILDINGS[typ][0], warum if warum != "" else "Geld oder Grund"])
	t.append("")
	t.append("NIE GEBAUT (%d): %s" % [rest.size(), ", ".join(rest)])
	var offen: Array = _wunschliste().map(func(p): return "%s (%s)" % [c.PRODUCTS[p][0], ", ".join(c._missing(p))])
	t.append("")
	t.append("NIE ERFUNDEN (%d): %s" % [offen.size(), ", ".join(offen)])
	return "\n".join(t)

func _speichern(text: String) -> void:
	var f := FileAccess.open(BERICHT, FileAccess.WRITE)
	f.store_string(text)
	f.close()

func _fertig() -> void:
	berichte.append(_bericht())
	var text: String = "\n\n\n".join(berichte)
	_speichern(text)
	print(text)
	if not im_spiel and DisplayServer.get_name() == "headless":
		get_tree().quit()
		return
	kopf.text = "🧪 Simulation abgebrochen" if _abbruch else "🧪 Simulation fertig"
	stand.text = ""
	if not im_spiel:
		c.visible = false
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.offset_bottom = 0.0
	var v: VBoxContainer = kopf.get_parent()
	var feld := TextEdit.new()
	feld.text = text
	feld.editable = false
	feld.add_theme_color_override("font_readonly_color", Color(0.96, 0.92, 0.82))
	feld.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	feld.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(feld)
	var zu := Button.new()
	zu.text = "Weiterspielen" if im_spiel else "Schließen"
	zu.custom_minimum_size = Vector2(0, 44)
	zu.pressed.connect(_weiterspielen if im_spiel else func(): get_tree().quit())
	v.add_child(zu)

# Zurueck zum Spiel: Zeit laeuft wieder, der Stand aus der Simulation ist jetzt Max' Stand
func _weiterspielen() -> void:
	c.set_process(true)
	c.sim_leiste = 0.0
	c._popup.visible = false
	c._save_game()
	c._refresh_all()
	c._show_toast("Weiter geht's! Der Stand vorher liegt als spielstand.save.vor_simulation im Ordner user://.")
	queue_free()
