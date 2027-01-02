extends "res://scripts/BauFenster.gd"
# Das Lager als Fenster mit Bildern, gleich aufgebaut wie „Erfindungen bauen“ (Wunsch des Nutzers 30.12.2026): je Ware ein Bild
# mit Stueckzahl, auch was noch unterwegs ist. Jedes Lager zeigt nur, was in ihm liegt (Produktion.verteilt), Knoepfe fuehren
# zu den anderen Lagern; der Verkaufsladen zeigt alles. Nach dem Antippen steht dort, wie sie sich verkauft oder wohin damit.

var _stand_vorher := ""

func _titel_text() -> String:
	return ("🏪 %s" if werk == "verkaufsladen" or map.prod.LADEN.has(werk) else "📦 %s") % raum.tr(String(map.NEW_BUILDINGS[werk][0])) if _wahl == "" else raum.tr(String(map.PRODUCTS[_wahl][0]))

func _begruessung() -> String:
	if werk == "verkaufsladen":
		return "Alles aus deinem Lager steht hier in den Regalen."
	if map.prod.LADEN.has(werk):
		return "Das steht bei uns zum Verkauf, Max."
	var h: Dictionary = _halle_hier()
	return "Das ist unser Lager, Max." if int(h["belegt"]) < int(h["platz"]) else "Unser Lager ist voll belegt, Max."

# Dieses Lager: platz, summe, belegt, da, kommt; im Verkaufsladen alle zusammen
func _halle_hier() -> Dictionary:
	var p = _prod()
	var h: Dictionary = p.verteilt()
	if h.has(werk):
		return h[werk]
	var alle := {"platz": p.lager_platz(), "summe": p.lager_summe(), "belegt": p.lager_belegt(), "da": p.lager, "kommt": {}}
	for a in _kommt():
		alle["kommt"][a["pid"]] = int(alle["kommt"].get(a["pid"], 0)) + int(a["n"])
	return alle

# Was unterwegs ist: Bestellungen auf Vorrat, auch Filter
func _kommt(pid: String = "") -> Array:
	return _prod().auftraege.filter(func(a): return a["art"] != "auftrag" and (pid == "" or a["pid"] == pid))

func _da(pid: String) -> int:
	return int(_prod().lager.get(pid, 0))

func _merkmal() -> String:
	return "%s %s %d %d" % [werk, _prod().lager, _kommt().size(), _prod().lager_platz()]

func _uhr() -> void:   # etwas verkauft oder fertig: neu; sonst nur die Tage
	if _merkmal() != _stand_vorher:
		if _weg > 0 and _prod()._mit_nummer(_weg).is_empty():
			_weg = 0
		_neu()
		return
	for z in _laeuft:
		if is_instance_valid(z[0]):
			z[0].text = _rest(z[1])

func _neu() -> void:
	_stand_vorher = _merkmal()
	if _wahl != "" and _da(_wahl) <= 0 and _kommt(_wahl).is_empty():   # verkauft oder abgebrochen
		_wahl = ""
	super()

func _stand() -> void:
	var p = _prod()
	var h: Dictionary = _halle_hier()
	var platz: int = h["platz"]
	var frei: int = maxi(0, platz - int(h["belegt"]))
	var andere: Array = p.eigene_lager()
	if andere.size() > 1 and werk in andere:   # die anderen Lager: antippen zeigt, was dort liegt
		var alle: Dictionary = p.verteilt()
		var a := HFlowContainer.new()
		a.add_theme_constant_override("h_separation", 8)
		a.add_theme_constant_override("v_separation", 6)
		_v.add_child(a)
		andere.reverse()
		for t in andere:
			var satz: String = "%s: %d von %d" % [raum.tr(String(map.NEW_BUILDINGS[t][0])), int(alle[t]["belegt"]), int(alle[t]["platz"])]
			if t == werk:
				_text(a, "👉 " + satz, 16, GRUEN).autowrap_mode = TextServer.AUTOWRAP_OFF
			else:
				_knopf(a, "📦 " + satz, func():
					werk = t
					_meldung = ""
					_neu(), 15)
		_text(a, raum.tr("zusammen %d Plätze") % p.lager_platz(), 15, GRAU).autowrap_mode = TextServer.AUTOWRAP_OFF
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 8)
	_v.add_child(z)
	_text(z, "Noch frei: %d von %d Plätzen." % [frei, platz], 17, ROT if frei == 0 else Color.WHITE).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not p.LADEN.has(werk) and map._owned_of_type("verkaufsladen").is_empty() and map._year() >= int(map.BUILD_YEAR["verkaufsladen"]):
		_knopf(z, "🏪 Verkaufsladen bauen: 3-mal so viel verkaufen", map.zum_bauen.bind("verkaufsladen"), 15)
	if p.LAGER.has(werk):
		for a in p.ausbau_zeile(werk):
			if not a[2]:
				_text(z, a[1], 15, GRAU)
				continue
			var preis: float = map.halle_preis(werk)
			_geld_knopf(z, "🏗️ Dazubauen: %s · einmalig %s €" % [raum.tr(p.ausbau_text(werk)), _pkt(preis)], preis, func():
				_melde(map.halle_erweitern(werk)))
	# Balken: liegt da, kommt noch, frei
	var b := HBoxContainer.new()
	b.custom_minimum_size = Vector2(0, 12)
	b.add_theme_constant_override("separation", 0)
	_v.add_child(b)
	for t in [[h["summe"], ROT if frei == 0 else GRUEN], [int(h["belegt"]) - int(h["summe"]), Color(0.45, 0.7, 0.95)], [frei, Color(0.32, 0.29, 0.25)]]:
		if int(t[0]) <= 0:
			continue
		var c := ColorRect.new()
		c.color = t[1]
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.size_flags_stretch_ratio = float(t[0])
		b.add_child(c)
	var u := HBoxContainer.new()
	u.add_theme_constant_override("separation", 18)
	_v.add_child(u)
	_text(u, "📦 Im Lager: %d" % int(h["summe"]), 15, GRUEN)
	_text(u, "🔒 Kommt noch: %d" % (int(h["belegt"]) - int(h["summe"])), 15, Color(0.6, 0.8, 1.0))
	_text(u, "Im Schnitt verkaufen sich etwa %d Stück je Ware, jeden Monat anders." % p.absatz(p.LADEN[werk][0] if p.LADEN.has(werk) else ""), 15, GRAU)

func _alles() -> Array:
	var h: Dictionary = _halle_hier()
	var l: Array = h["da"].keys().filter(func(pid): return int(h["da"][pid]) > 0)
	l.sort_custom(func(a, b): return int(h["da"][a]) > int(h["da"][b]))
	for pid in h["kommt"]:
		if not pid in l:
			l.append(pid)
	if _prod().LADEN.has(werk):   # im Fachgeschaeft nur Raeder oder nur Autos
		l = l.filter(func(pid): return pid in _prod().LADEN[werk])
	return l.map(func(pid): return [pid, "filter" if map.filt.FILTER.has(pid) else "ware", 0.0])

func _uebersicht() -> void:
	if _meldung != "":
		_kasten_text("✔ " + raum.tr(_meldung) if not _meldung.begins_with("⚠") else _meldung)
	_stand()
	var alles := _alles()
	if alles.is_empty() and _prod().lager_belegt() > 0:
		_luft()
		_mittig("Dieses Lager ist noch leer. Zuerst wird das größte gefüllt.", 20)
		_luft()
		return
	if alles.is_empty():
		_luft()
		_mittig("Noch nichts da. Bau in einer Halle etwas auf Lager, dann kommt es hierher.", 20)
		var m := HBoxContainer.new()
		m.alignment = BoxContainer.ALIGNMENT_CENTER
		_v.add_child(m)
		_knopf(m, "🏗️ Dorthin gehen", func(): map.zum_werk(_halle()))
		_luft()
		return
	_text(_v, "Tippe auf ein Bild.", 17, GRAU)
	_gitter(alles)

func _halle() -> String:
	for t in ["montagewerk", "montage_klein"]:
		if not map._owned_of_type(t).is_empty():
			return String(map._owned_of_type(t)["id"])
	return "gewerbe"

func _kurz(e: Array) -> Array:
	var n: int = int(_halle_hier()["da"].get(e[0], 0))
	if n <= 0:
		return ["🔒 kommt noch", Color(0.6, 0.8, 1.0)]
	return ["%d Stück" % n, GRUEN if map._aktiv(e[0]) or e[1] == "filter" else WARN]

func _zusatz(e: Array) -> Array:
	var l: Array = _kommt(e[0])
	if l.is_empty():
		return ["veraltet", WARN] if e[1] == "ware" and not map._aktiv(e[0]) else []
	var n: int = int(_halle_hier()["kommt"].get(e[0], 0))
	if n <= 0:
		return []
	var frueh: float = INF
	for a in l:
		frueh = minf(frueh, float(a["rest"]))
	return ["+%d, noch %s" % [n, raum.tr(map._tage_text(frueh))], Color(0.6, 0.8, 1.0)]

# ---- Seite 2: eine Ware ----
func _karten(r: Control, pid: String) -> void:
	var p = _prod()
	var n: int = _da(pid)
	var hier: int = int(_halle_hier()["da"].get(pid, 0))
	if hier < n:
		_text(r, raum.tr("Davon in diesem Lager: %d") % hier, 16, GRAU)
	if n > 0 and map.filt.FILTER.has(pid):
		var orte: Array = map.filt.WERKE.keys().filter(func(w): return map.filt.platz(w, pid) > 0)
		var c := _karte(r, "🧯 %d Stück im Lager" % n, ["Biete ihn einem Werk an. Dort wählst du „Filter anbieten“."] if not orte.is_empty() else ["Gerade hat kein Werk Platz dafür. Marco von der Import-Export-Firma kann ihn ins Ausland verkaufen."], GRUEN)
		var f := HFlowContainer.new()
		f.add_theme_constant_override("h_separation", 8)
		f.add_theme_constant_override("v_separation", 6)
		c.add_child(f)
		for w in orte:
			var o: Dictionary = map.filt.werk_obj(w)
			_knopf(f, "📍 %s" % raum.tr(String(o["name"])), map.zum_werk.bind(String(o["id"])), 15)
	elif n > 0 and not map._aktiv(pid):
		var alt := _karte(r, "📦 %d Stück im Lager" % n, ["Veraltet: Hier will das keiner mehr. Marco von der Import-Export-Firma verkauft es ins Ausland."], WARN)
		var firma: Dictionary = map._owned_of_type("handelsfirma")
		if not firma.is_empty():
			_knopf(alt, "📍 Zu Marco", map.zum_werk.bind(String(firma["id"])), 16)
	elif n > 0:
		var m: int = p.verkauft_stueck(pid)
		_karte(r, "📦 %d Stück im Lager" % n, ["Diesen Monat verkaufen sich %d. Jeden Monat ist es anders." % m, "Das bringt diesen Monat %s €." % _pkt(m * p._preis(pid) * map.gewinn_faktor())], GRUEN)
	for a in _kommt(pid):
		var c := _karte(r, "🔒 %d Stück kommen noch" % int(a["n"]), [], Color(0.6, 0.8, 1.0))
		_text(c, raum.tr("Aus: %s") % raum.tr(p.ort_name(a["werk"])), 16)
		_laeuft.append([_text(c, _rest(a), 16, GRUEN), a])
		var z := HBoxContainer.new()
		z.add_theme_constant_override("separation", 8)
		c.add_child(z)
		var ziel: String = p.werk_ziel(a["werk"])
		if ziel != "":
			_knopf(z, "📍 Zum Werk", map.zum_werk.bind(ziel), 15)
		var nr: int = p._nummer(a)
		_knopf(z, "✖ Abbrechen", func():
			_weg = nr
			_meldung = ""
			_neu(), 15)

func _laeuft_merken() -> void:   # hier sagt _merkmal, was sich geaendert hat
	pass
