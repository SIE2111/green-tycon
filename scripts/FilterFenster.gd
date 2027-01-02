extends "res://scripts/BauFenster.gd"
# „Filter anbieten“ mit Bildern, in jedem Werk gleich aufgebaut wie „Erfindungen bauen“ (Wunsch des Nutzers 31.12.2026).
# Gerechnet und eingebaut wird in Filter.gd. In der Alten Fabrik sagt Brachvogel immer Nein, dafuer steht dort, wer ihn nimmt.

func _nie() -> bool:
	return werk == "fabrik" or map.brach.sperrt_filter(werk)

func _titel_text() -> String:
	return "🧯 Filter anbieten" if _wahl == "" else "Filter einbauen"

func _begruessung() -> String:
	if _nie():
		return "Was willst du schon wieder?"
	return "Beim Sägen staubt es ordentlich. Eine Absaugung mit Filter schützt unsere Lungen. Was hast du?" if werk == "saegewerk" else "Ein Filter? Lass hören. Was hast du dabei?"

func _laeuft_merken() -> void:
	pass

func _uhr() -> void:   # die Tage vom Einbau zaehlen mit, danach ist wieder ein Platz frei
	if _einbau_alt != map.filt.einbau.size():
		_neu()
		return
	for z in _laeuft:
		if is_instance_valid(z[0]):
			z[0].text = _rest(z[1])

var _einbau_alt := 0

func _neu() -> void:
	_einbau_alt = map.filt.einbau.size()
	super()

func _vorrat(id: String) -> int:
	return int(_prod().lager.get(id, 0))

func _in_arbeit(id: String) -> bool:
	return _prod().auftraege.any(func(a): return a["pid"] == id)

# bereit: liegt im Lager und passt; fehlt: passt, muss erst gebaut werden; zuerst: braucht vorher einen anderen Filter;
# drin: schon eingebaut; idee: noch nicht erfunden
func _art(id: String) -> String:
	var f = map.filt
	if _nie():
		return "nie" if id in map.researched else ""
	if f.WERKE[werk].has("nur") and not id in f.WERKE[werk]["nur"]:
		return ""
	if f._ist_co2(id) and not werk in f.FILTER[id]["nur"]:
		return ""
	var passt: bool = f.platz(werk, id) > 0
	if not id in map.researched:
		return "idee" if map._prod_visible(id) and (passt or f._ist_co2(id)) else ""
	if passt:
		return "bereit" if _vorrat(id) > 0 else "fehlt"
	if id in f.geplant(werk):
		return "drin"
	return "zuerst" if f._ist_co2(id) else ""

func _alles() -> Array:
	var l: Array = []
	for id in map.filt.FILTER:
		var a: String = _art(id)
		if a != "":
			l.append([id, a, map.filt._wirkung(id)])
	var folge := ["bereit", "fehlt", "zuerst", "idee", "drin", "nie"]
	l.sort_custom(func(a, b): return folge.find(a[1]) < folge.find(b[1]) if a[1] != b[1] else a[2] > b[2])
	return l

func _uebersicht() -> void:
	if _meldung != "":
		_kasten_text("✔ " + raum.tr(_meldung) if not _nie() else raum.tr(_meldung))
	if map.brach.sperrt_filter(werk) or (werk == "fabrik" and not map.brach.lindner and map._year() >= map.brach.AB):
		_text(_v, "✖ Brachvogel will keine Filter. Erst wenn der Druck der Demonstranten auf den Bürgermeister zu groß wird, muss er nachgeben.", 17, WARN).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	elif _nie():
		_text(_v, "✖ Brachvogel will keine Filter. Andere Werke schon.", 17, WARN)
	else:
		_stand()
	var alles := _alles()
	if alles.is_empty():
		_luft()
		_mittig("Du hast noch keinen Filter, der hier passt. Erfinde zuerst einen!", 20)
		var m := HBoxContainer.new()
		m.alignment = BoxContainer.ALIGNMENT_CENTER
		_v.add_child(m)
		_knopf(m, "💡 Zum Erfinden", func():
			raum._leave.call_deferred()
			map._katalog_auf.call_deferred("erfinden"))
		_luft()
		return
	_text(_v, "Was willst du anbieten? Tippe auf ein Bild." if alles[0][1] == "bereit" else "Tippe auf ein Bild.", 17, GRAU)
	_gitter(alles)

func _stand() -> void:
	var f = map.filt
	var hier: Array = f.drin(werk).filter(func(x): return not f._ist_co2(x))
	var voll: bool = f._frei(werk) <= 0
	var satz: String = raum.tr("🧯 Eingebaut: %d von %d Filtern.") % [hier.size(), int(f.WERKE[werk]["plaetze"])]
	_text(_v, satz, 17, GRUEN if voll else Color.WHITE)
	for e in f.einbau:
		if e["werk"] != werk:
			continue
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		_v.add_child(h)
		_bild(h, e["id"], Vector2(38, 34))
		_text(h, raum.tr("👷 %s wird eingebaut:") % raum.tr(f._name(e["id"])), 16)
		_laeuft.append([_text(h, _rest(e), 16, GRUEN), e])
	var warten: String = f.warte_satz()
	if warten != "" and not f.einbau.any(func(e): return e["werk"] == werk):
		var w := _text(_v, "⛔ " + raum.tr(warten), 16, WARN)
		w.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _alt(id: String) -> String:
	return map.filt._ersetzt(werk, id)

func _kurz(e: Array) -> Array:
	var f = map.filt
	match String(e[1]):
		"bereit":
			return [raum.tr("💶 %s € für dich") % _pkt(f._preis(e[0], _alt(e[0]))), GRUEN]
		"fehlt":
			return ["🔧 wird gerade gebaut", GOLD] if _in_arbeit(e[0]) else ["📦 keiner im Lager", WARN]
		"zuerst":
			return ["🔒 erst ein anderer Filter", GRAU]
		"idee":
			return ["💡 noch nicht erfunden", GRAU]
		"drin":
			return [raum.tr("✔ %d-mal eingebaut") % f.geplant(werk).count(e[0]), GRUEN]
	return ["✖ will er nicht", GRAU]

func _zusatz(e: Array) -> Array:
	return [map.filt._nutzen(werk, e[0], _alt(e[0])), GRAU] if e[1] in ["bereit", "fehlt"] else []

# ---- Seite 2 ----
func _karten(r: Control, id: String) -> void:
	var f = map.filt
	match _art(id):
		"bereit":
			_einbau_karte(r, id)
		"fehlt":
			if _in_arbeit(id):
				_karte(r, "🔧 Wird gerade gebaut", [raum.tr("Er passt hier hinein: %s.") % raum.tr(f._nutzen(werk, id, _alt(id))), "Sobald er im Lager liegt, kannst du ihn hier einbauen."], GOLD)
				return
			var c := _karte(r, "📦 Keiner im Lager", [raum.tr("Er passt hier hinein: %s.") % raum.tr(f._nutzen(werk, id, _alt(id))), "Lass ihn zuerst bauen."], WARN)
			_wege(c, _hallen(), "🏭 Bauen lassen: %s")
		"zuerst":
			_karte(r, "🔒 Zuerst ein anderer Filter", ["Er braucht Rauch, der schon vom Staub gereinigt ist. Bau zuerst einen Staubfilter ein."], GRAU)
		"idee":
			var c := _karte(r, "💡 Noch nicht erfunden", ["Er würde hier passen. Erfinde ihn zuerst."], WARN)
			_knopf(c, "💡 Zum Erfinden", func(): map.zum_erfinden(id), 16)
		"drin":
			_karte(r, "✔ Schon eingebaut", ["Mehr passen hier nicht hinein.", f.noch_platz(id)], GRUEN)
		"nie":
			var c := _karte(r, "✖ Brachvogel", ["„In meiner Fabrik raucht es, so lange ich will!“"], ROT)
			_knopf(c, "🧯 Trotzdem anbieten", func():
				_wahl = ""
				_melde(f.anbieten_brachvogel()), 16)
			var orte: Array = f.WERKE.keys().filter(func(w): return f.platz(w, id) > 0)
			if orte.is_empty():
				_karte(r, "📍 Wer nimmt ihn?", ["Gerade hat kein Werk Platz dafür."], GRAU)
				return
			var d := _karte(r, "📍 Wer nimmt ihn?", ["In diesen Werken ist noch Platz:"], GRUEN)
			_wege(d, orte.map(func(w): return f.werk_obj(w)), "📍 %s")

func _hallen() -> Array:   # wo Max den Filter bauen kann, die eigenen Hallen zuerst
	var l: Array = _prod().filter_hallen().map(func(w): return map._owned_of_type(w))
	l.append(map._find("gewerbe"))
	return l.filter(func(o): return not o.is_empty())

func _wege(c: Control, orte: Array, text: String) -> void:
	var z := HFlowContainer.new()
	z.add_theme_constant_override("h_separation", 8)
	z.add_theme_constant_override("v_separation", 6)
	c.add_child(z)
	for o in orte:
		_knopf(z, raum.tr(text) % raum.tr(String(map.NEW_BUILDINGS[o["type"]][0]) if o.get("type", "") in _prod().filter_hallen() else String(o["name"])), func(): map.zum_werk(String(o["id"])), 16)

func _einbau_karte(r: Control, id: String) -> void:
	var f = map.filt
	var alt: String = _alt(id)
	var zeilen: Array = [raum.tr("Das bringt: %s.") % raum.tr(f._nutzen(werk, id, alt))]
	if alt != "":
		zeilen.append(raum.tr("Er ersetzt den alten %s, dafür zahlt das Werk nur die Hälfte.") % raum.tr(f._name(alt)))
	zeilen.append("Dauer: 5 Tage, jeden Tag arbeitest du 8 Stunden daran.")
	var geld: float = f._preis(id, alt)
	var c := _karte(r, raum.tr("🧯 Du bekommst einmalig %s €") % _pkt(geld), zeilen, GRUEN)
	var warten: String = f.warte_satz()
	if warten != "":
		_text(c, "⛔ " + raum.tr(warten), 15, WARN).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		return
	_knopf(c, "🧯 Verkaufen und einbauen", func():
		_wahl = ""
		_melde(f.verkaufen(werk, id)), 17)
