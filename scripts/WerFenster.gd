extends "res://scripts/BauFenster.gd"
# „Wer baut meine Erfindungen?“ mit Bildern (Wunsch des Nutzers 30.12.2026): nach dem Antippen steht jedes Werk da, das sie bauen kann,
# mit Knopf dorthin.

func _titel_text() -> String:
	return "🏭 Wer baut meine Erfindungen?" if _wahl == "" else "Wo willst du bauen?"

func _begruessung() -> String:
	return "Jede Erfindung hat ihr Werk."

func _laeuft_merken() -> void:
	pass

func _uhr() -> void:
	for z in _laeuft:
		if not _prod().auftraege.has(z[1]):   # fertig geworden
			_neu()
			return
		if is_instance_valid(z[0]):
			z[0].text = _rest(z[1])

func _baut(pid: String) -> Array:
	return _prod().auftraege.filter(func(a): return a["pid"] == pid)

func _fehlt(pid: String) -> Array:   # eigene Werke, die Max dafuer noch bauen kann
	return _prod().EIGENE.filter(func(w): return _prod().kann(w, pid) and map.NEW_BUILDINGS.has(w))

func _alles() -> Array:
	var p = _prod()
	var l: Array = []
	for pid in map.researched:
		if pid == "stahl" or map.filt.FILTER.has(pid) or map.sold.has(pid) or not map._aktiv(pid) or not map._nur_produktion(pid):
			continue
		var w: Array = p.werke_fuer(pid)
		if w.is_empty() and _fehlt(pid).is_empty():
			continue
		l.append([pid, "ware", w.reduce(func(m, x): return maxf(m, p.gewinn(x, pid)), 0.0)])
	l.sort_custom(func(a, b): return a[2] > b[2])
	return l

func _uebersicht() -> void:
	var alles := _alles()
	if alles.is_empty():
		_luft()
		_mittig("Noch keine Erfindung zum Herstellen.", 20)
		var m := HBoxContainer.new()
		m.alignment = BoxContainer.ALIGNMENT_CENTER
		_v.add_child(m)
		_knopf(m, "💡 Zum Erfinden", func():
			raum._leave.call_deferred()
			map._katalog_auf.call_deferred("erfinden"))
		_luft()
		return
	_text(_v, "Tippe auf ein Bild.", 17, GRAU)
	_gitter(alles)

func _kurz(e: Array) -> Array:
	var w: Array = _prod().werke_fuer(e[0])
	if w.is_empty():
		return ["🔒 Werk fehlt noch", WARN]
	return ["📍 1 Ort" if w.size() == 1 else raum.tr("📍 %d Orte") % w.size(), GRUEN]

func _zusatz(e: Array) -> Array:
	return ["⏳ wird gerade gebaut", Color(0.6, 0.8, 1.0)] if not _baut(e[0]).is_empty() else []

func _karten(r: Control, pid: String) -> void:
	var p = _prod()
	for a in _baut(pid):
		var k := _karte(r, raum.tr("⏳ %s baut gerade %d Stück") % [raum.tr(p.ort_name(a["werk"])), int(a["n"])], [], Color(0.6, 0.8, 1.0))
		_laeuft.append([_text(k, _rest(a), 16, GRUEN), a])
	var werke: Array = p.werke_fuer(pid)
	for w in werke:
		var voll: bool = p.voll(w)
		var c := _karte(r, "🏭 %s" % raum.tr(p.ort_name(w)), [], GRAU if voll else GRUEN)
		if voll:
			_text(c, raum.tr("⛔ Ausgebucht: %d von %d Plätzen belegt.") % [p.laufende(w).size(), p.plaetze(w)], 16, WARN)
		else:
			_text(c, raum.tr("Für einen Kunden: %d Stück, du verdienst %s €.") % [p.kunden_stueck(w, pid), _pkt(p.gewinn(w, pid))] if p.kunde_da(pid) else ("Diesen Monat gibt es keinen Kunden, es geht nur auf Lager." if p.nachfrage(pid) <= 0.0 else "Dieses Jahr geht nur auf Lager, ein Kunde hat schon bestellt."), 16).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_knopf(c, "📍 Hingehen", map.zum_werk.bind(p.werk_ziel(w)), 15).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	if werke.is_empty():
		var w: String = _fehlt(pid)[0]
		var c := _karte(r, raum.tr("🔒 %s fehlt noch") % raum.tr(p.werk_name(w)), ["Nur dort lässt sich das bauen."], WARN)
		_knopf(c, "🏗️ Werk bauen", map.zum_bauen.bind(w), 15).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
