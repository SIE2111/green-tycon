extends Control
# „Erfindungen bauen“ in jedem Werk (Wunsch des Nutzers 30.12.2026): zuerst Bilder, jede Erfindung einmal, der beste Gewinn vorne;
# nach dem Antippen waehlt Max fuer einen Kunden, auf Lager oder einen Anteil-Vertrag. Oben steht, was gerade laeuft.
# Liegt im Raum (Interior.gd) ueber der Buehne und geht mit ihm zu. Gerechnet und bestellt wird in Produktion.gd und Filter.gd.

const GeldFehlt := preload("res://scripts/GeldFehlt.gd")
const Katalog := preload("res://scripts/ErfindungsKatalog.gd")
const GOLD := Color(1.0, 0.83, 0.35)
const GRUEN := Color(0.62, 0.95, 0.55)
const GRAU := Color(0.82, 0.8, 0.74)
const WARN := Color(1.0, 0.7, 0.45)
const ROT := Color(1.0, 0.42, 0.36)
const SPALTEN := 4

var map
var raum
var werk := ""
var _wahl := ""            # gewaehlte Erfindung, "" = Uebersicht mit den Bildern
var _meldung := ""         # Antwort nach dem Bestellen
var _weg := 0              # Nummer des Auftrags, den Max abbrechen will
var _v: VBoxContainer
var _pc: PanelContainer
var _laeuft: Array = []    # [Label, Auftrag]: die Tage zaehlen mit
var _rollt: ScrollContainer
var _gerollt := 0

func oeffne(m, r, w: String) -> void:
	map = m
	raum = r
	werk = w
	set_anchors_preset(Control.PRESET_FULL_RECT)
	z_index = 50   # auch ueber dem Sprechfeld
	raum.add_child(self)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	_pc = PanelContainer.new()
	var st := _kasten(Color(0.11, 0.09, 0.07), Color(0.85, 0.62, 0.25), 3, 12)
	st.set_content_margin_all(12)
	_pc.add_theme_stylebox_override("panel", st)
	add_child(_pc)
	_v = VBoxContainer.new()
	_v.add_theme_constant_override("separation", 7)
	_pc.add_child(_v)
	raum._say(_begruessung())
	get_viewport().size_changed.connect(_groesse)
	var uhr := Timer.new()
	uhr.wait_time = 1.0
	uhr.autostart = true
	uhr.timeout.connect(_uhr)
	add_child(uhr)
	_neu()

func _prod():
	return map.prod

func _begruessung() -> String:
	return "Was wollen wir bauen, Max?" if not _prod().voll(werk) else _prod().voll_satz(werk)

func _titel_text() -> String:
	return "🏗️ %s" % raum.tr(String(_prod().werk_name(werk))) if _wahl == "" else raum.tr("Filter bauen" if map.filt.FILTER.has(_wahl) else "Für wen bauen wir?")

func _groesse() -> void:
	var r: Rect2 = map.fenster_rahmen()
	_pc.position = r.position
	_pc.size = r.size

# Ein Auftrag ist fertig geworden: Liste neu; sonst nur die Tage
func _uhr() -> void:
	if _lager_voll() != _voll_vorher and _weg == 0:   # etwas ist verkauft oder gerade voll geworden
		_neu()
		return
	if _laeuft.size() != _prod().laufende(werk).size():
		if _weg > 0 and _prod()._mit_nummer(_weg).is_empty():
			_weg = 0
		_neu()
		return
	for z in _laeuft:
		if is_instance_valid(z[0]):
			z[0].text = _rest(z[1])

func _rest(a: Dictionary) -> String:
	return raum.tr("noch %s") % raum.tr(map._tage_text(float(a["rest"])))

func _neu() -> void:
	_voll_vorher = _lager_voll()
	if _rollt != null and _wahl == "" and _weg == 0:
		_gerollt = maxi(_gerollt, _rollt.scroll_vertical)
	for c in _v.get_children():
		_v.remove_child(c)
		c.queue_free()
	_laeuft.clear()
	_rollt = null
	_groesse()
	_kopf()
	if _weg > 0:
		_abbrechen_fragen()
	elif _wahl != "":
		_auswahl(_wahl)
	else:
		_uebersicht()

# ---- Kopfzeile und Stand ----
func _kopf() -> void:
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 8)
	_v.add_child(z)
	if _wahl != "" or _weg > 0:
		_knopf(z, "‹ Zurück", _zurueck)
	var l := _text(z, _titel_text(), 23, GOLD)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map.geld_schild(z)
	_knopf(z, "✖", queue_free).custom_minimum_size = Vector2(46, 40)

func _zurueck() -> void:
	_wahl = ""
	_weg = 0
	_meldung = ""
	_neu()

# Ist alles Lager voll, steht das schon bei den Bildern rot da (Wunsch des Nutzers 30.12.2026)
var _voll_vorher := false

func _lager_voll() -> bool:
	return _prod().hat_lager() and _prod().lager_belegt() >= _prod().lager_platz()

func _zum_lager() -> void:
	var l: Array = _prod().eigene_lager()
	if not l.is_empty():
		map.zum_werk(String(map._owned_of_type(l[0])["id"]))

func _lager_zeile() -> void:
	var p = _prod()
	if not p.hat_lager():
		return
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 8)
	if not _lager_voll():
		_v.add_child(z)
		_text(z, "📦 Im Lager sind %d von %d Plätzen frei." % [p.lager_platz() - p.lager_belegt(), p.lager_platz()], 15, GRAU)
		return
	var k := PanelContainer.new()
	var st := _kasten(Color(0.42, 0.09, 0.07), ROT, 2, 8)
	st.set_content_margin_all(6)
	k.add_theme_stylebox_override("panel", st)
	_v.add_child(k)
	k.add_child(z)
	_text(z, "⛔ Lager voll: %d von %d Plätzen belegt. Für Kunden bauen geht weiter." % [p.lager_belegt(), p.lager_platz()], 17).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_knopf(z, "📍 Zum Lager", _zum_lager, 15)

func _stand() -> void:
	_lager_zeile()
	var p = _prod()
	var l: Array = p.laufende(werk)
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 8)
	_v.add_child(z)
	var plaetze: int = p.plaetze(werk)
	var satz: String = "🔧 Gerade läuft nichts, %s gleichzeitig möglich." % p.auftraege_text(plaetze)
	if p.voll(werk):
		satz = "⛔ Ausgebucht: %d von %d Plätzen belegt." % [mini(p.belegt(werk), plaetze), plaetze]
	elif not l.is_empty():
		satz = "🔧 %d von %d Plätzen belegt." % [p.belegt(werk), plaetze]
	var reihen: Array = p.serien_in(werk)
	if not reihen.is_empty() and not p.voll(werk):
		satz = "🔧 %d von %d Plätzen belegt." % [p.belegt(werk), plaetze]
	elif p.voll(werk):
		satz = "⛔ Ausgebucht: %d von %d Plätzen belegt." % [mini(p.belegt(werk), plaetze), plaetze]
	_text(z, satz, 17, WARN if p.voll(werk) else Color.WHITE).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for a in p.ausbau_zeile(werk):
		if not a[2]:
			_text(z, a[1], 15, GRAU)
			continue
		var preis: float = map.halle_preis(werk)
		_geld_knopf(z, "🏗️ Halle erweitern · einmalig %s €" % _pkt(preis), preis, func():
			_melde(map.halle_erweitern(werk)))
	if not reihen.is_empty():
		var sf := HFlowContainer.new()
		sf.add_theme_constant_override("h_separation", 8)
		sf.add_theme_constant_override("v_separation", 6)
		_v.add_child(sf)
		for s in reihen:
			var pid: String = s["pid"]
			_knopf(sf, raum.tr("🔁 %d × %s im Monat · noch %d Monate · ✖ beenden") % [int(s["n"]), raum.tr(String(map.PRODUCTS[pid][0])), int(s["rest"])], func():
				_melde(p.serie_ende(pid)), 14)
	if l.is_empty():
		return
	var reihe := HFlowContainer.new()
	reihe.add_theme_constant_override("h_separation", 8)
	reihe.add_theme_constant_override("v_separation", 6)
	_v.add_child(reihe)
	for a in l:
		var k := PanelContainer.new()
		var st := _kasten(Color(0.2, 0.26, 0.32), Color(0.4, 0.62, 0.85), 2, 8)
		st.set_content_margin_all(5)
		k.add_theme_stylebox_override("panel", st)
		reihe.add_child(k)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		k.add_child(h)
		_bild(h, a["pid"], Vector2(38, 34))
		var t := VBoxContainer.new()
		t.add_theme_constant_override("separation", -2)
		h.add_child(t)
		_text(t, "%d × %s" % [int(a["n"]), map.PRODUCTS[a["pid"]][0]], 15)
		var u := HBoxContainer.new()
		t.add_child(u)
		_text(u, "📋 Kunde ·" if a["art"] == "auftrag" else "📦 Lager ·", 13, GRAU)
		_laeuft.append([_text(u, _rest(a), 13, GRUEN), a])
		var nr: int = p._nummer(a)
		_knopf(h, "✖ Abbrechen", func():
			_weg = nr
			_meldung = ""
			_neu(), 14)

func _laeuft_merken() -> void:   # damit _uhr merkt, wenn einer fertig wird
	for a in _prod().laufende(werk):
		_laeuft.append([null, a])

func _abbrechen_fragen() -> void:
	var a: Dictionary = _prod()._mit_nummer(_weg)
	if a.is_empty():
		_weg = 0
		_uebersicht()
		return
	_laeuft_merken()
	_luft()
	_bild(_v, a["pid"], Vector2(0, 110))
	_mittig("%d × %s" % [int(a["n"]), map.PRODUCTS[a["pid"]][0]], 22, GOLD)
	_mittig(_prod().weg_satz(a), 18)
	var z := HBoxContainer.new()
	z.alignment = BoxContainer.ALIGNMENT_CENTER
	z.add_theme_constant_override("separation", 14)
	_v.add_child(z)
	_knopf(z, "‹ Nein, weiterbauen", _zurueck)
	_knopf(z, "✖ Ja, abbrechen", func():
		var t: String = _prod().weg(_weg)
		_weg = 0
		_melde(t))
	_luft()

# ---- Seite 1: die Bilder ----
# Alles, was dieses Werk bauen kann: [Erfindung, Art, groesster Gewinn]
func _alles() -> Array:
	var p = _prod()
	var l: Array = []
	if werk == "gewerbe" or werk in p.filter_hallen():
		for id in map.filt.FILTER:
			if id in map.researched and map.filt.offen(id) > 0:   # nur, was ein Werk noch braucht
				l.append([id, "filter", 0.0])
	var ware: Array = []
	for pid in p.produkte(werk):
		ware.append([pid, "ware", maxf(p.gewinn(werk, pid) if p.kunde_da(pid) else 0.0, p.lager_gewinn(werk, pid))])
	ware.sort_custom(func(a, b): return a[2] > b[2])
	l.append_array(ware)
	for pid in map._wk_offen(werk):
		if not ware.any(func(e): return e[0] == pid):
			l.append([pid, "vertrag", 0.0])
	return l

func _uebersicht() -> void:
	if _meldung != "":
		_kasten_text("✔ " + raum.tr(_meldung) if not _meldung.begins_with("⚠") else _meldung)
	_stand()
	if _prod().voll(werk):   # keine lange Liste von Gesperrtem: ein Satz sagt, wann es weitergeht (Wunsch des Nutzers 29.12.2026)
		_luft()
		_mittig(_prod().voll_satz(werk), 20)
		_luft()
		return
	if not map._wk_offen(werk).is_empty():
		_verlaengern_zeile("werk")
	var alles := _alles()
	if alles.is_empty():
		_luft()
		_mittig("Hier gibt es gerade nichts zu bauen. Erfinde etwas Passendes!", 20)
		var m := HBoxContainer.new()
		m.alignment = BoxContainer.ALIGNMENT_CENTER
		_v.add_child(m)
		_knopf(m, "💡 Zum Erfinden", func():
			raum._leave.call_deferred()
			map._katalog_auf.call_deferred("erfinden"))
		_luft()
		return
	_text(_v, "Was wollen wir bauen? Tippe auf ein Bild.", 17, GRAU)
	_gitter(alles)

func _gitter(alles: Array) -> void:
	_rollt = ScrollContainer.new()
	_rollt.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rollt.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_v.add_child(_rollt)
	var g := GridContainer.new()
	g.columns = SPALTEN
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	_rollt.add_child(g)
	for e in alles:
		g.add_child(_kachel(e))
	var hin: int = _gerollt
	_gerollt = 0
	if hin > 0:   # nach „Zurueck“ dort weiter, wo Max war
		var s := _rollt
		await get_tree().process_frame
		if is_instance_valid(s):
			s.scroll_vertical = hin

func _kachel(e: Array) -> Button:
	var pid: String = e[0]
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 150)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rand := Color(0.4, 0.7, 0.9) if e[1] == "filter" else Color(0.85, 0.62, 0.25)
	for n in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(n, _kasten(Color(0.2, 0.16, 0.11) if n == "normal" else Color(0.32, 0.24, 0.13), rand, 2, 10))
	b.pressed.connect(func():
		_gerollt = _rollt.scroll_vertical if _rollt != null else 0
		_wahl = pid
		_meldung = ""
		_neu())
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 6
	v.offset_right = -6
	v.offset_top = 6
	v.offset_bottom = -5
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	_bild(v, pid, Vector2(0, 62))
	var n_ := _text(v, String(map.PRODUCTS[pid][0]), 15)
	n_.size_flags_vertical = Control.SIZE_EXPAND_FILL
	n_.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	n_.max_lines_visible = 2
	var u: Array = _kurz(e)
	var texte: Array = [n_, _text(v, u[0], 14, u[1])]
	var dazu: Array = _zusatz(e)
	if not dazu.is_empty():
		texte.append(_text(v, dazu[0], 13, dazu[1]))
	for l in texte:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return b

# Wie lange der Vertrag noch laeuft (Wunsch des Nutzers 31.12.2026); im letzten Monat orange
func _vertrag_rest(pid: String) -> Array:
	return [raum.tr("⏳ noch %s") % raum.tr(map._vertrag_text(pid)), WARN if float(map.vertrag_rest.get(pid, 99.0)) <= 31.0 else GRAU]

func _rest_satz(pid: String) -> String:
	return raum.tr("⏳ Der Vertrag läuft noch %s, bis %s. Danach kannst du verlängern.") % [raum.tr(map._vertrag_text(pid)), map._vertrag_bis(pid)]

# Zu Ende gegangene Vertraege mit einem Knopf alle verlaengern
func _verlaengern_zeile(wo: String) -> void:
	var l: Array = map.vertrag_offen(wo)
	if l.is_empty():
		return
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 8)
	_v.add_child(z)
	_text(z, "⏳ 1 Vertrag ist zu Ende. Verlängern?" if l.size() == 1 else "⏳ %d Verträge sind zu Ende. Verlängern?" % l.size(), 17, WARN).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_knopf(z, raum.tr("🤝 Ein Jahr verlängern · +%s € jeden Monat") % _pkt(l.reduce(func(g, pid): return g + map._vertrag_wert(pid), 0.0)), func():
		_melde(map.vertrag_verlaengern(wo)), 16)

func _zusatz(e: Array) -> Array:   # kleine Zeile ganz unten auf dem Bild
	if map.werkstatt.has(e[0]):
		return _vertrag_rest(e[0])
	if not _prod().serie_von(e[0]).is_empty():
		return ["🔁 Serie läuft", GRUEN]
	if e[1] != "ware":
		return []
	if _prod().nachfrage(e[0]) <= 0.0:
		return ["🤷 Kein Käufer", GRAU]
	if not _prod().fehlt_stoff(werk, e[0], _prod().mat_stueck(werk, e[0])).is_empty():
		return ["🧱 Material fehlt", WARN]
	return ["🔥 Sehr gefragt", GRUEN] if _prod().nachfrage(e[0]) > 1.0 else []

func _kurz(e: Array) -> Array:
	if e[1] == "filter":
		return ["🧯 Filter · %s €" % _pkt(_filter_preis(e[0])), Color(0.65, 0.88, 1.0)]
	if e[1] == "vertrag":
		return ["⏳ Vertrag zu Ende", WARN] if map.vertrag_aus.has(e[0]) else ["🤝 %s € im Monat" % _pkt(map._wk_monat(e[0])), GRUEN]
	return ["bis %s € Gewinn" % _pkt(e[2]), GRUEN] if e[2] > 0.0 else ["📋 dieses Jahr schon bestellt", GRAU]

func _filter_preis(id: String) -> float:
	return map.filt.fremd_preis(id) if werk == "gewerbe" else float(map.filt.FILTER[id]["material"])

# ---- Seite 2: Kunde oder Lager ----
func _auswahl(pid: String) -> void:
	_laeuft_merken()
	var z := HBoxContainer.new()
	z.size_flags_vertical = Control.SIZE_EXPAND_FILL
	z.add_theme_constant_override("separation", 16)
	_v.add_child(z)
	var links := VBoxContainer.new()
	links.custom_minimum_size = Vector2(270, 0)
	links.alignment = BoxContainer.ALIGNMENT_CENTER
	links.add_theme_constant_override("separation", 8)
	z.add_child(links)
	_bild(links, pid, Vector2(0, 130))
	for t in [[String(map.PRODUCTS[pid][0]), 21, GOLD], [String(Katalog.NUTZEN[pid][1]) if Katalog.NUTZEN.has(pid) else "", 15, Color.WHITE]]:
		if t[0] == "":
			continue
		var l := _text(links, t[0], t[1], t[2])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_knopf(links, "❓ Was ist das?", func(): map.erftest.zeigen(pid), 15).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var roll := ScrollContainer.new()
	roll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	z.add_child(roll)
	var r := VBoxContainer.new()
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_theme_constant_override("separation", 8)
	roll.add_child(r)
	if _meldung != "":
		_kasten_text(_meldung, r)
	_karten(r, pid)

func _karten(r: Control, pid: String) -> void:
	if map.filt.FILTER.has(pid):
		_filter_karte(r, pid)
		return
	if pid in _prod().produkte(werk):
		_material_karte(r, pid)
		_liste_karte(r, pid)
		_kunde_karte(r, pid)
		_serie_karte(r, pid)
		_lager_karte(r, pid)
	if pid in map._wk_offen(werk):
		_vertrag_karte(r, pid)

func _material_karte(r: Control, pid: String) -> void:
	var p = _prod()
	var f: Dictionary = p.fehlt_stoff(werk, pid, p.mat_stueck(werk, pid))
	if f.is_empty():
		return
	var teile: Array = f.keys().map(func(s): return "%s%s" % [map.mat.menge_text(s, f[s]), raum.tr(" (aus deinem Werk, halb so teuer)") if map.mat.hat_gruen(s) else ""])
	var k: float = p.stoff_kosten(f)
	var c := _karte(r, "🧱 Erst Material kaufen", [raum.tr("Es fehlen: %s") % " + ".join(teile)], WARN)
	_geld_knopf(c, "🛒 Material kaufen · %s €" % _pkt(k), k, func(): _tat(pid, "material", false))

# Stueckliste (Wunsch des Nutzers 2.1.2027): woraus ein Stueck besteht und was das kostet
func _liste_karte(r: Control, pid: String) -> void:
	var p = _prod()
	if not map._nur_produktion(pid):
		return
	var f: Dictionary = p.stoff_bedarf(werk, pid, 1)
	var zeilen: Array = f.keys().map(func(s): return "%s %s × %s € = %s €" % [map.mat.SORTEN[s]["emoji"], map.mat.menge_text(s, f[s]), str(float(map.mat.SORTEN[s]["preis"])).trim_suffix(".0").replace(".", ","), _pkt(roundf(f[s] * float(map.mat.SORTEN[s]["preis"])))])
	zeilen.append(raum.tr("Material für 1 Stück: %s €") % _pkt(p._stoff_liste(pid, 1)))
	_karte(r, "🧾 Stückliste für 1 Stück", zeilen, GRAU)

func _kunde_karte(r: Control, pid: String) -> void:
	var p = _prod()
	var n: int = p.kunden_stueck(werk, pid)
	if not p.kunde_da(pid):
		var warum: String = "Diesen Monat will das niemand kaufen. Nächsten Monat kann es anders sein."
		if not p.serie_von(pid).is_empty():
			warum = "Dafür läuft schon ein Serienvertrag."
		elif p.nachfrage(pid) > 0.0:
			warum = "Dieses Jahr hat schon ein Kunde bestellt. Der nächste kommt %d." % (map._year() + 1)
		_karte(r, "📋 Für einen Kunden", [warum], GRAU)
		return
	var lust: String = "Nachfrage diesen Monat: wenig." if p.nachfrage(pid) < 1.0 else ("Nachfrage diesen Monat: sehr groß!" if p.nachfrage(pid) > 1.0 else "Nachfrage diesen Monat: normal.")
	var c := _karte(r, "📋 Für einen Kunden", [lust, "%d Stück, Dauer: %s, wird direkt geliefert." % [n, map._tage_text(p.dauer(werk, n, pid))], _kunde_satz(pid, n)], GRUEN)
	if _gross_karte(c, pid):
		return
	if p.fehlt_stoff(werk, pid, n).is_empty():
		_knopf(c, "📋 Für Kunden bauen", func(): _tat(pid, "auftrag", true), 17)
	else:
		_text(c, "🔒 Erst Material kaufen", 15, GRAU)

# Grosses braucht 3 Plaetze und 3 Arbeiter: sagen, was fehlt, Arbeiter gleich hier einstellen. true = gesperrt
func _gross_karte(c: Control, pid: String) -> bool:
	var p = _prod()
	if not pid in p.GROSS:
		return false
	var warum: String = p.gross_sperre(werk, pid)
	if warum == "":
		_text(c, "Braucht 3 Plätze und 3 Arbeiter.", 15, GRAU)
		return false
	_text(c, "🔒 " + warum, 15, WARN).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if int(map.werk_ma.get(werk, 0)) < p.GROSS_LEUTE:
		_knopf(c, raum.tr("👷 Arbeiter einstellen · %d € jeden Monat") % int(map.MA_GEHALT), func(): _melde(map._werk_ma_tat(werk, "ein")), 16)
	return true

func _kunde_satz(pid: String, n: int) -> String:
	var p = _prod()
	if p.gross_wert(pid):
		return raum.tr("1 Stück kostet %s €. Nach Material, Teilen und Löhnen bleiben dir %s € je Stück, zusammen %s €.") % [_pkt(p.GROSS_WERT[pid][0]), _pkt(p.GROSS_WERT[pid][2]), _pkt(p.GROSS_WERT[pid][2] * n)]
	if p.stoff_preis(werk, pid, n) <= 0.0:
		return "Du verdienst %s €." % _pkt(p.gewinn(werk, pid))
	return raum.tr("Der Kunde zahlt %s €. Material kostet %s €, dir bleiben %s €.") % [_pkt(p.gewinn(werk, pid)), _pkt(p.stoff_preis(werk, pid, n)), _pkt(p.gewinn(werk, pid) - p.stoff_preis(werk, pid, n))]

func _serie_karte(r: Control, pid: String) -> void:
	var p = _prod()
	if not p.serie_geht(werk):
		return
	var s: Dictionary = p.serie_von(pid)
	if not s.is_empty():
		_karte(r, "🔁 Serienvertrag läuft", [raum.tr("%d Stück jeden Monat, noch %d Monate.") % [int(s["n"]), int(s["rest"])], raum.tr("Diesen Monat verkaufen sich %d.") % p.serie_verkauft(s)], GRUEN)
		return
	if not map._aktiv(pid):
		return
	var n: int = p.serie_stueck(werk, pid)
	var zeilen: Array = [raum.tr("Jeden Monat %d Stück, %d Jahre lang. Dann gibt es neuere Modelle.") % [n, p.serie_jahre(pid)],
		raum.tr("Dir bleiben etwa %s € im Monat, mal mehr, mal weniger. Das Material ist schon abgezogen.") % _pkt(p.serie_netto(werk, pid, n))]
	if p.gross_wert(pid):
		zeilen.insert(1, raum.tr("1 Stück kostet %s €, dir bleiben %s € je Stück.") % [_pkt(p.GROSS_WERT[pid][0]), _pkt(p.GROSS_WERT[pid][2])])
	var c := _karte(r, "🔁 Serienvertrag", zeilen, GRUEN)
	if _gross_karte(c, pid):
		return
	if p.voll(werk):
		_text(c, "🔒 Kein Platz frei", 15, GRAU)
	else:
		_knopf(c, "🔁 Serie starten", func():
			var t: String = p.serie_start(werk, pid)
			_wahl = ""
			_melde(t), 17)

func _lager_karte(r: Control, pid: String) -> void:
	var p = _prod()
	var titel := "📦 Auf Lager"
	if not p.hat_lager():
		var ohne := _karte(r, titel, ["Dafür brauchst du eine Lagerhalle."], GRAU)
		_knopf(ohne, "🏗️ Lagerhalle bauen", map.zum_bauen.bind("lagerhalle"), 16)
		return
	var n: int = p.vorrat_stueck(werk, pid)
	if n <= 0 and pid in p.GROSS and p.lager_platz() > p.lager_belegt():
		var ohne_platz := _karte(r, "⛔ Kein großes Lager", ["Große Dinge brauchen viel Platz und kommen nur in die große Lagerhalle oder ins Zentrallager."], ROT)
		_knopf(ohne_platz, "🏗️ Große Lagerhalle bauen", map.zum_bauen.bind("lager_gross"), 16)
		return
	if n <= 0:
		var belegt: String = "Kein Platz, er ist reserviert für %s." % p.bestellt_text() if p.lager_summe() < p.lager_platz() else "Dein Lager ist voll. Erweitere es, bau ein größeres oder warte, bis etwas verkauft ist."
		var zu := _karte(r, "⛔ Lager voll", [belegt], ROT)
		_knopf(zu, "📍 Zum Lager", _zum_lager, 16)
		return
	var k: float = p.kosten(werk, pid)
	# Klar der Reihe nach (Wunsch des Nutzers 2.1.2027): Bedarf, reservierter Platz, Lieferung auf einmal, dann Verkauf
	var plaetze: int = n * p.platz_je(pid)
	var geld: String = raum.tr("Du bezahlst jetzt %s € (Material %s € und Herstellung %s €).") % [_pkt(k + p.stoff_preis(werk, pid, n)), _pkt(p.stoff_preis(werk, pid, n)), _pkt(k)] if p.stoff_preis(werk, pid, n) > 0.0 else raum.tr("Du bezahlst jetzt %s €.") % _pkt(k)
	var c := _karte(r, titel, [raum.tr("Bedarf: etwa %d im Monat.") % p.absatz(pid),
		raum.tr("%d Stück, dafür werden %d Lagerplätze reserviert.") % [n, plaetze],
		raum.tr("Fertig in %s: Dann kommen alle auf einmal ins Lager und werden nach und nach verkauft, zusammen für %s €.") % [map._tage_text(p.dauer(werk, n)), _pkt(p.lager_erloes(werk, pid))],
		geld], GRUEN)
	if _gross_karte(c, pid):
		return
	if p.fehlt_stoff(werk, pid, n).is_empty():
		_geld_knopf(c, "📦 Auf Lager bauen · %s €" % _pkt(k), k, func(): _tat(pid, "vorrat", true))
	else:
		_text(c, "🔒 Erst Material kaufen", 15, GRAU)

func _vertrag_karte(r: Control, pid: String) -> void:
	var monat: float = map._wk_monat(pid)
	if map.werkstatt.has(pid):
		_karte(r, "🤝 Anteil-Vertrag läuft", ["Du bekommst %d %%, das sind %s € jeden Monat." % [roundi(float(map.werkstatt[pid]) * 100.0), _pkt(monat)], _rest_satz(pid)], GRUEN)
		return
	var c := _karte(r, "🤝 Anteil-Vertrag", ["Das Werk baut und verkauft selbst. Du bekommst %d %%, das sind %s € jeden Monat." % [roundi(map._anteil_basis(pid) * 100.0), _pkt(monat)], "⏳ Der Vertrag gilt ein Jahr."], GRUEN)
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 8)
	c.add_child(z)
	_knopf(z, "🤝 Abschließen", func(): _vertrag(pid, "ok"), 16)
	if not map._wk_gehandelt.has(pid) and map._anteil_basis(pid) < 0.55:
		_knopf(z, "Verhandeln (bis 55 %)", func(): _vertrag(pid, "verhandeln"), 16)

func _vertrag(pid: String, modus: String) -> void:
	var t: String = map._wk_abschluss("%s|%s" % [pid, modus])
	if map.werkstatt.has(pid):
		_wahl = ""
	_melde(t)

func _filter_karte(r: Control, id: String) -> void:
	var k: float = _filter_preis(id)
	var zeilen: Array = ["1 Stück, Dauer: %s, kommt in dein Lager." % map._tage_text(map.filt.dauer(id, werk)), map.filt.noch_platz(id)]
	if werk == "gewerbe":
		zeilen.append("In einer eigenen Montagehalle zahlst du nur die Hälfte.")
	var c := _karte(r, "🧯 Filter für ein Werk", zeilen, GRUEN)
	_geld_knopf(c, "🔧 Filter bauen · %s €" % _pkt(k), k, func():
		var t: String = map.filt.fremd_bauen(id) if werk == "gewerbe" else map.filt.bauen(id, werk)
		_wahl = ""
		_melde(t))

func _tat(pid: String, art: String, fertig: bool) -> void:
	var t: String = _prod().bestellen(werk, "%s|%s" % [pid, art])
	if fertig:
		_wahl = ""
	_melde(t)

func _melde(t: String) -> void:
	_meldung = t
	if is_instance_valid(raum) and t != "":
		raum._say(t)
	_neu()

# ---- Bausteine ----
func _pkt(x: float) -> String:
	return GeldFehlt.punkte(roundf(x))

func _kasten(grund: Color, rand: Color, dick: int, rund: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = grund
	st.border_color = rand
	st.set_border_width_all(dick)
	st.set_corner_radius_all(rund)
	st.content_margin_left = 12
	st.content_margin_right = 12
	st.content_margin_top = 5
	st.content_margin_bottom = 5
	return st

func _luft() -> void:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_v.add_child(c)

func _text(wo: Node, t: String, gross: int, farbe := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", gross)
	l.add_theme_color_override("font_color", farbe)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wo.add_child(l)
	return l

func _mittig(t: String, gross: int, farbe := Color.WHITE) -> void:
	var l := _text(_v, t, gross, farbe)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _kasten_text(t: String, wo: Node = null) -> void:
	var k := PanelContainer.new()
	k.add_theme_stylebox_override("panel", _kasten(Color(0.13, 0.27, 0.15), Color(0.45, 0.7, 0.35), 2, 8))
	(_v if wo == null else wo).add_child(k)
	_text(k, t, 16).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _karte(wo: Node, titel: String, zeilen: Array, farbe: Color) -> VBoxContainer:
	var k := PanelContainer.new()
	var st := _kasten(Color(0.2, 0.16, 0.11), farbe.darkened(0.25), 2, 10)
	st.content_margin_top = 8
	st.content_margin_bottom = 9
	k.add_theme_stylebox_override("panel", st)
	wo.add_child(k)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	k.add_child(v)
	_text(v, titel, 19, farbe)
	for z in zeilen:
		_text(v, z, 16).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return v

func _bild(wo: Node, pid: String, mass: Vector2) -> void:
	var pfad: String = "res://assets/items/%s.png" % pid
	if not ResourceLoader.exists(pfad):
		var l := _text(wo, String(Katalog.NUTZEN[pid][0]) if Katalog.NUTZEN.has(pid) else "📦", int(mass.y * 0.6))
		l.custom_minimum_size = mass
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return
	var b := TextureRect.new()
	b.texture = map._karten_bild(pfad)
	b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	b.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	b.custom_minimum_size = mass
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wo.add_child(b)

func _knopf(wo: Node, t: String, tun: Callable, gross := 17) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", gross)
	b.custom_minimum_size = Vector2(0, 40)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for n in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(n, _kasten(Color(0.36, 0.25, 0.1) if n == "normal" else Color(0.5, 0.35, 0.13), Color(0.95, 0.72, 0.32), 2, 8))
	b.pressed.connect(tun)
	wo.add_child(b)
	return b

# Reicht das Geld nicht, ist der Betrag rot und ein Klick sagt, wie viel fehlt
func _geld_knopf(wo: Node, t: String, preis: float, tun: Callable) -> void:
	var b := _knopf(wo, t, func():
		if map._money_ok(preis):
			tun.call()
		else:
			_melde("⚠ " + GeldFehlt.satz(preis, map.dash.player_capital)))
	if not map._money_ok(preis):
		GeldFehlt.faerbe(b)
