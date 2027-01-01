extends RefCounted
# Verkehrsregeln von Hand (Wunsch des Nutzers 1.1.2027): je Kreuzung Ampel ja oder nein und welche, Einbahnstrassen,
# Tempo 30, 50, 100 (Autobahn 130) und Schilder zum Aufstellen. Gespeichert in welt.regeln (karte.save).
# Eine Regel gilt immer fuer ein ganzes Strassenstueck von Kreuzung zu Kreuzung. Autos halten sich daran (Verkehr.gd),
# die Tafeln stellt Wegrand.gd auf.

const LEER := {"ampel": {}, "einbahn": {}, "tempo": {}, "schild": {}}
const PREIS := {"ampel": 300, "einbahn": 200, "tempo": 100, "schild": 50}
# [Bild, Name]
const SCHILDER := [["gehweg", "🚶 Fußweg"], ["radweg", "🚲 Radweg"], ["schutzweg", "🚸 Zebrastreifen"], ["kinder", "🚸 Achtung, Kinder"], ["parken", "🅿️ Parken"]]
const TEMPO := {
	30: "Tempo 30: Autos sind leiser und bleiben viel schneller stehen. Das schützt Kinder.",
	50: "Tempo 50: So schnell fährt man in der Stadt, auch ohne Schild.",
	100: "Tempo 100: Bei hohem Tempo drückt die Luft stark gegen das Auto. Es braucht mehr Sprit oder Strom.",
	130: "Tempo 130 gilt auf der Autobahn. Wer nur 100 fährt, spart Sprit und CO2."}

var map

func _init(m) -> void:
	map = m

func _r(art: String) -> Dictionary:
	return map._welt.regeln[art]

# Das Strassenstueck rund um k, von Kreuzung zu Kreuzung, der Reihe nach. Leer auf einer Kreuzung
static func stueck(w, k: Vector2i) -> Array:
	var arme: Array = _arme(w, k)
	if arme.is_empty() or arme.size() > 2:
		return []
	var l: Array = [k]
	for s in arme.size():
		var vor: Vector2i = k
		var t: Vector2i = k + arme[s]
		while not l.has(t) and w._ist_autobahn(t) == w._ist_autobahn(k) and not w.ist_parkplatz(t):
			var a: Array = _arme(w, t)
			if a.size() > 2:
				break
			if s == 0:
				l.append(t)
			else:
				l.push_front(t)
			var weiter: Array = a.filter(func(n): return t + n != vor)
			vor = t
			if weiter.is_empty():
				break
			t += weiter[0]
	return l

static func _arme(w, k: Vector2i) -> Array:
	return w.arme_von(k) + w.schraeg_von("strasse", k)

static func ist_kreuzung(w, k: Vector2i) -> bool:
	return w.strassen.has(k) and not w.ist_parkplatz(k) and not w._ist_autobahn(k) and w.arme_von(k).size() >= 3

func _fertig(art: String, satz: String) -> void:
	if map._plan_mode:
		map._plan_bezahlen(float(PREIS[art]))
	else:
		map._pay(float(PREIS[art]))
	_nach(satz)

func _nach(satz: String) -> void:
	map._info_zu()
	map._welt.regeln_neu()
	map._welt.speichern()
	map._show_toast(satz)

# Vor jeder Aenderung: im Planen ein eigener Schritt, damit „Zurück“ geht
func _vor(art: String) -> bool:
	if art != "" and not map._money_ok(float(PREIS[art])):
		map._geld_fehlt(float(PREIS[art]))
		return false
	if map._plan_mode:
		map._schritt_merken()
		map._schritt_getan = true
	return true

# Knoepfe im Fenster einer Strasse oder Kreuzung
func knoepfe(k: Vector2i, l: Array, pos: Vector2) -> void:
	var w = map._welt
	if ist_kreuzung(w, k):
		l.append(["🔴 Ampel an dieser Kreuzung", func(): ampel_fenster(k, pos)])
	elif w.strassen.has(k) and not w.ist_parkplatz(k):
		l.append(["🚸 Verkehrszeichen", func(): zeichen_fenster(k, pos)])
	elif w.wege.has(k) or w.radwege.has(k) or w.ist_parkplatz(k):
		l.append(["🚸 Schild aufstellen", func(): schild_fenster(k, pos)])

func ampel_fenster(k: Vector2i, pos: Vector2) -> void:
	var jetzt: String = _r("ampel").get(k, "")
	var preis: String = " (%s €)" % map.projekte.punkte(PREIS["ampel"])
	var l: Array = []
	for z in [["auto", "Ampel nur für Autos"], ["voll", "Ampel für Autos, Fußgänger und Räder"], ["aus", "Keine Ampel"], ["", "Die Stadt entscheidet"]]:
		if z[0] != jetzt:
			l.append([map.tr(z[1]) + (preis if z[0] in ["auto", "voll"] else ""), ampel_setzen.bind(k, z[0])])
	l.append(["‹ Zurück", func(): map._objekt_info(k, pos)])
	var satz: String = {"auto": "Jetzt steht hier eine Ampel nur für Autos.", "voll": "Jetzt steht hier eine Ampel für alle.", "aus": "Jetzt steht hier keine Ampel, weil du es so willst.", "": "Jetzt entscheidet die Stadt: Ab 1990 bekommen große Kreuzungen eine Ampel."}[jetzt]
	map._info_zeigen("🔴 Ampel an dieser Kreuzung", satz, l, pos)
	map._welt.markiere(k)

func ampel_setzen(k: Vector2i, art: String) -> void:
	var kostet: bool = art in ["auto", "voll"]
	if not _vor("ampel" if kostet else ""):
		return
	if art == "":
		_r("ampel").erase(k)
	else:
		_r("ampel")[k] = art
	if kostet:
		_fertig("ampel", "Die Ampel steht.")
	else:
		_nach("Hier steht jetzt keine Ampel mehr." if art == "aus" else "Hier entscheidet wieder die Stadt.")

func zeichen_fenster(k: Vector2i, pos: Vector2) -> void:
	var w = map._welt
	var auto: bool = w._ist_autobahn(k)
	var l: Array = []
	if not auto:
		if _r("einbahn").has(k):
			l.append(["🔄 Einbahn umdrehen", einbahn_drehen.bind(k)])
			l.append(["🗑️ Einbahn aufheben", einbahn_weg.bind(k)])
		else:
			l.append([map.tr("🚫 Einbahnstraße") + " (%d €)" % PREIS["einbahn"], einbahn_setzen.bind(k)])
	var jetzt: int = int(_r("tempo").get(k, 0))
	for t in [100, 130] if auto else [30, 50, 100]:
		if t != jetzt:
			l.append([map.tr("🚗 Tempo %d") % t + " (%d €)" % PREIS["tempo"], tempo_setzen.bind(k, t)])
	if jetzt > 0:
		l.append([map.tr("🗑️ Tempo %d aufheben") % jetzt, tempo_weg.bind(k)])
	if not auto:
		l.append(["🚸 Schild aufstellen", func(): schild_fenster(k, pos)])
	l.append(["‹ Zurück", func(): map._objekt_info(k, pos)])
	map._info_zeigen("🚸 Verkehrszeichen", map.tr(TEMPO[jetzt if jetzt > 0 else (130 if auto else 50)]) + "\n" + map.tr("Es gilt von Kreuzung zu Kreuzung."), l, pos)
	map._welt.markiere(k)

func schild_fenster(k: Vector2i, pos: Vector2) -> void:
	var l: Array = []
	var jetzt: String = _r("schild").get(k, "")
	for s in SCHILDER:
		if s[0] == jetzt or s[0] == "schutzweg" and not _gerade(k):
			continue
		l.append([map.tr(s[1]) + " (%d €)" % PREIS["schild"], schild_setzen.bind(k, s[0])])
	if jetzt != "":
		l.append(["🗑️ Schild wegnehmen", func():
			if _vor(""):
				_r("schild").erase(k)
				_nach("Das Schild ist weg.")])
	l.append(["‹ Zurück", func(): map._objekt_info(k, pos)])
	map._info_zeigen("🚸 Schild aufstellen", "Welches Schild soll hier stehen?", l, pos)
	map._welt.markiere(k)

func _gerade(k: Vector2i) -> bool:   # Zebrastreifen nur auf einem geraden Stueck
	var w = map._welt
	var a: Array = w.arme_von(k)
	return w.strassen.has(k) and not w.ist_parkplatz(k) and not w._ist_autobahn(k) and a.size() == 2 and a[0] == -(a[1] as Vector2i) and not w.schienen.has(k) and not w.kreuz_felder.has(k)

func schild_setzen(k: Vector2i, art: String) -> void:
	if not _vor("schild"):
		return
	_r("schild")[k] = art
	_fertig("schild", "Das Schild steht.")

func tempo_setzen(k: Vector2i, t: int) -> void:
	var l: Array = stueck(map._welt, k)
	if l.is_empty():
		map._show_toast("Auf einer Kreuzung geht das nicht. Tipp die Straße daneben an.")
		return
	if not _vor("tempo"):
		return
	for f in l:
		_r("tempo")[f] = t
	_fertig("tempo", TEMPO[t])

func tempo_weg(k: Vector2i) -> void:
	_vor("")
	for f in stueck(map._welt, k) + [k]:
		_r("tempo").erase(f)
	_nach("Das Schild ist weg.")

func einbahn_setzen(k: Vector2i) -> void:
	var w = map._welt
	var l: Array = stueck(w, k)
	if l.size() < 2:
		map._show_toast("Dieses Stück Straße ist zu kurz für eine Einbahn.")
		return
	if w.ist_doppelt(k.x) and k.y in [w.haupt_y(), w.haupt_y() + 1]:
		map._show_toast("Auf der Allee fährt jede Seite schon nur in eine Richtung.")
		return
	for e in [l[0], l[-1]]:   # Sackgasse oder zum Parkplatz: man kaeme nicht mehr heraus
		if _arme(w, e).size() < 2:
			map._show_toast("Das ist eine Sackgasse: Wer hineinfährt, käme nicht mehr heraus.")
			return
	if l.any(func(f): return w.bahn_pflaster.has(f) or map._welt.verkehr.nur_bus.has(f)):
		map._show_toast("Hier fahren Straßenbahn oder Busse in beide Richtungen. Eine Einbahn geht hier nicht.")
		return
	if not _vor("einbahn"):
		return
	_lege(l)
	_fertig("einbahn", "Jetzt fahren Autos hier nur in eine Richtung. Am anderen Ende steht „Einfahrt verboten“.")

# l der Reihe nach: jedes Feld merkt sich, wohin es weitergeht
func _lege(l: Array) -> void:
	var w = map._welt
	for i in l.size():
		if i + 1 < l.size():
			_r("einbahn")[l[i]] = l[i + 1] - l[i]
		else:
			var raus: Array = _arme(w, l[i]).filter(func(n): return i == 0 or l[i] + n != l[i - 1])
			_r("einbahn")[l[i]] = raus[0]

func einbahn_drehen(k: Vector2i) -> void:
	var l: Array = stueck(map._welt, k)
	if l.size() < 2:
		return
	_vor("")
	if _r("einbahn").get(l[0]) == l[1] - l[0]:
		l.reverse()
	_lege(l)
	_nach("Die Autos fahren jetzt in die andere Richtung.")

func einbahn_weg(k: Vector2i) -> void:
	_vor("")
	for f in stueck(map._welt, k) + [k]:
		_r("einbahn").erase(f)
	_nach("Hier fahren Autos wieder in beide Richtungen.")

# Strasse weg, neue Kreuzung mittendrin: Regeln, die nicht mehr passen, fallen weg
static func aufraeumen(w) -> void:
	var r: Dictionary = w.regeln
	for k in r["einbahn"].keys():
		if not w.strassen.has(k) or _arme(w, k).size() != 2 or not _arme(w, k).has(r["einbahn"][k]):
			r["einbahn"].erase(k)
	for k in r["tempo"].keys():
		if not w.strassen.has(k) or _arme(w, k).size() > 2:
			r["tempo"].erase(k)
	for k in r["ampel"].keys():
		if not ist_kreuzung(w, k):
			r["ampel"].erase(k)
	for k in r["schild"].keys():
		if not w.strassen.has(k) and not w.wege.has(k) and not w.radwege.has(k):
			r["schild"].erase(k)
