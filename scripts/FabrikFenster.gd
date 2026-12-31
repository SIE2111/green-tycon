extends "res://scripts/BauFenster.gd"
# Alte Fabrik: Brachvogel baut Max' Erfindungen von vor 1990 gegen einen Anteil oder kauft die Rechte. Gleich aufgebaut wie
# „Erfindungen bauen“ (Wunsch des Nutzers 30.12.2026). Gerechnet wird in BuildingMap (_license_list, _license_deal, _sale_offer).

var _preise := {}     # Erfindung -> Preis, den Max fuer die Rechte nennt
var _gegen := {}      # Erfindung -> Gegenangebot von Brachvogel

func _titel_text() -> String:
	return "🏭 Alte Fabrik" if _wahl == "" else "Was machen wir damit?"

func _begruessung() -> String:
	return "Zeigen Sie her. Ich baue nur, was in meine Hallen passt." if not _liste().is_empty() else "Kommen Sie wieder, wenn Sie etwas in der Hand haben. Ich kaufe keine Ideen, nur fertige Dinge."

func _uhr() -> void:   # hier laeuft keine Zeit mit
	pass

func _laeuft_merken() -> void:
	pass

# [Kennung, Name, Preis, Anteil, gesperrt bis, Umsatz im Jahr, verkauft fuer, fairer Preis, Grund fuer Nein]
func _liste() -> Array:
	return map._license_list()

func _eintrag(pid: String) -> Array:
	for e in _liste():
		if e[0] == pid:
			return e
	return []

func _monat(e: Array, anteil: float) -> float:
	return float(e[5]) * anteil / 12.0

func _art(e: Array) -> String:
	if float(e[6]) > 0.0:
		return "verkauft"
	if String(e[8]) != "":
		return "nein"
	return "vertrag" if float(e[3]) > 0.0 else "offen"

# Zuerst, was Max noch anbieten kann, dann die Vertraege, dann der Rest
func _alles() -> Array:
	var l: Array = _liste().map(func(e): return [e[0], _art(e), _monat(e, float(e[3]) if float(e[3]) > 0.0 else map._anteil_basis(e[0])), e])
	var folge := ["offen", "vertrag", "verkauft", "nein"]
	l.sort_custom(func(a, b): return folge.find(a[1]) < folge.find(b[1]) if a[1] != b[1] else a[2] > b[2])
	return l

func _uebersicht() -> void:
	if _meldung != "":
		_kasten_text("✔ " + raum.tr(_meldung))
	var alles := _alles()
	var laufen: Array = alles.filter(func(e): return e[1] == "vertrag")
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 8)
	_v.add_child(z)
	var satz := "🤝 Noch kein Vertrag."
	if not laufen.is_empty():
		var summe: float = laufen.reduce(func(s, e): return s + e[2], 0.0)
		satz = raum.tr("🤝 1 Vertrag bringt dir %s € jeden Monat.") % _pkt(summe) if laufen.size() == 1 else raum.tr("🤝 %d Verträge bringen dir zusammen %s € jeden Monat.") % [laufen.size(), _pkt(summe)]
	_text(z, satz, 17, GRUEN if not laufen.is_empty() else Color.WHITE).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if map._year() >= 1990:   # neue Erfindungen baut Max selbst
		_knopf(z, "🏭 Wer baut meine neuen Erfindungen?", func():
			var r = raum
			queue_free()
			map.WerFenster.new().oeffne(map, r, ""), 15)
	_verlaengern_zeile("fabrik")
	if alles.is_empty():
		_luft()
		_mittig("Du hast noch nichts, das die Fabrik bauen kann. Erfinde zuerst etwas!", 20)
		var m := HBoxContainer.new()
		m.alignment = BoxContainer.ALIGNMENT_CENTER
		_v.add_child(m)
		_knopf(m, "💡 Zum Erfinden", func():
			raum._leave.call_deferred()
			map._katalog_auf.call_deferred("erfinden"))
		_luft()
		return
	_text(_v, "Was willst du anbieten? Tippe auf ein Bild." if alles[0][1] == "offen" else "Tippe auf ein Bild.", 17, GRAU)
	_gitter(alles)

func _kurz(e: Array) -> Array:
	match String(e[1]):
		"vertrag":
			return ["🤝 %d %% · %s € jeden Monat" % [roundi(float(e[3][3]) * 100.0), _pkt(e[2])], GRUEN]
		"verkauft":
			return ["✔ Rechte verkauft", GRAU]
		"nein":
			return ["✖ baut er nicht" if map.FABRIK_NO.has(e[0]) else "veraltet", GRAU]
	return ["⏳ Vertrag zu Ende", WARN] if map.vertrag_anteil.has(e[0]) else ["💡 noch kein Vertrag", GOLD]

func _zusatz(e: Array) -> Array:
	if e[1] == "vertrag":
		return _vertrag_rest(e[0])
	if e[1] == "offen":
		return [raum.tr("%s € jeden Monat") % _pkt(e[2]), GRAU]
	return []

# ---- Seite 2: Anteil oder Rechte ----
func _karten(r: Control, pid: String) -> void:
	var e: Array = _eintrag(pid)
	if e.is_empty():
		return
	match _art(e):
		"verkauft":
			_karte(r, "✔ Rechte verkauft", [raum.tr("Brachvogel hat dir dafür einmalig %s € bezahlt.") % _pkt(float(e[6]))], GRAU)
			return
		"nein":
			_karte(r, "✖ Das baut er nicht", [String(e[8])], GRAU)
			return
		"vertrag":
			_karte(r, "🤝 Vertrag läuft", ["Die Fabrik baut und verkauft selbst. Du bekommst %d %%, das sind %s € jeden Monat." % [roundi(float(e[3]) * 100.0), _pkt(_monat(e, float(e[3])))], _rest_satz(pid)], GRUEN)
			return
	if int(e[4]) > map._year():
		_karte(r, "⏳ Gerade nicht", [raum.tr("Brachvogel redet erst %d wieder darüber.") % int(e[4])], GRAU)
		return
	var basis: float = map._anteil_basis(pid)
	var c := _karte(r, "🤝 Anteil vom Umsatz", ["Die Fabrik baut und verkauft selbst. Du bekommst %d %%, das sind %s € jeden Monat." % [roundi(basis * 100.0), _pkt(_monat(e, basis))], "⏳ Der Vertrag gilt ein Jahr."], GRUEN)
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 8)
	c.add_child(z)
	_knopf(z, "🤝 Abschließen", func(): _handel(pid, "annehmen"), 16)
	if basis < 0.15:   # besser geht es nicht mehr
		_knopf(z, "Verhandeln (bis 15 %)", func(): _handel(pid, "verhandeln"), 16)
	_rechte_karte(r, pid, float(e[7]))

func _handel(pid: String, modus: String) -> void:
	var t: String = map._license_deal(pid, modus)
	_wahl = ""
	_melde(t)

func _rechte_karte(r: Control, pid: String, fair: float) -> void:
	if _gegen.has(pid):
		var g: float = _gegen[pid]
		var k := _karte(r, "💰 Rechte ganz verkaufen", [raum.tr("Zu teuer, sagt Brachvogel. Er bietet dir einmalig %s €.") % _pkt(g)], GOLD)
		var y := HBoxContainer.new()
		y.add_theme_constant_override("separation", 8)
		k.add_child(y)
		_knopf(y, raum.tr("✔ Verkaufen · %s €") % _pkt(g), func(): _verkauft(pid, g), 16)
		_knopf(y, "Nein, danke", func():
			_gegen.erase(pid)
			_meldung = ""
			_neu(), 16)
		return
	var c := _karte(r, "💰 Rechte ganz verkaufen", ["Du bekommst einmal Geld, danach nichts mehr. Welchen Preis willst du?"], GOLD)
	if not _preise.has(pid):
		_preise[pid] = roundf(fair * 1.2 / 100.0) * 100.0
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 6)
	c.add_child(z)
	var zahl: Label
	var schritte: Array = [-1000, -100, 0, 100, 1000]
	for s in schritte:
		if s == 0:
			zahl = _text(z, _pkt(_preise[pid]) + " €", 20, GOLD)
			zahl.custom_minimum_size = Vector2(110, 0)
			zahl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			continue
		_knopf(z, ("+" if s > 0 else "−") + _pkt(absf(s)), func():
			_preise[pid] = maxf(100.0, float(_preise[pid]) + s)
			(z.get_child(2) as Label).text = _pkt(_preise[pid]) + " €", 15)
	_knopf(c, "💰 Anbieten", func():
		var a: Array = map._sale_offer(pid, float(_preise[pid]))
		if String(a[0]) == "ok":
			_verkauft(pid, float(a[1]))
			return
		_gegen[pid] = float(a[1])
		raum._say(raum.tr("%s Euro? Viel zu viel. Ich biete Ihnen %s Euro.") % [_pkt(_preise[pid]), _pkt(a[1])])
		_meldung = ""
		_neu(), 16).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN

func _verkauft(pid: String, preis: float) -> void:
	_wahl = ""
	_melde(map._sale_done(pid, preis))
