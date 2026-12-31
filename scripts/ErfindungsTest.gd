extends RefCounted
# Vor jeder Erfindung vier Fragen zum Thema, drei muessen stimmen (Wunsch des Nutzers 27.12.2026).
# Sonst kommen dieselben Fragen nach einem Monat noch einmal (fuer NOCHMAL_COINS geht es gleich ohne Fragen los); solange kann Max etwas anderes erfinden.
# Fragen: docs/erfindungsfragen/*.txt, daraus macht tools/erfindungsfragen.py scripts/ErfindungsFragen.gd

const Fragen = preload("res://scripts/ErfindungsFragen.gd")
const Sprache = preload("res://scripts/Sprache.gd")
const Katalog = preload("res://scripts/ErfindungsKatalog.gd")
const NOETIG := 3
const JOKER_COINS := 2   # Joker bei jeder Frage (Wunsch des Nutzers, seit 28.12.2026 2 statt 1): zwei falsche Antworten verschwinden
const JOKER := "⭐ Joker: zwei falsche Antworten weg (2 AI-Coins)"
const NOCHMAL_COINS := 5 # statt einen Monat zu warten (Wunsch des Nutzers 28.12.2026)
const NOCHMAL := "🔁 Gleich noch einmal versuchen (5 AI-Coins)"          # Ausschreibung im Rathaus: dieselben Fragen
const OHNE_FRAGEN := "⚡ Gleich erfinden, ohne Fragen (5 AI-Coins)"   # Erfindung: wer zahlt, muss nichts mehr beantworten (Wunsch des Nutzers 31.12.2026)

var map
var stand: Dictionary = {}      # Erfindung -> {"reihe", "nr", "gut"}, auch wenn Max das Fenster zwischendurch zumacht
var warten: Dictionary = {}     # Erfindung -> Tage bis zum naechsten Versuch
var bestanden: Dictionary = {}  # Erfindung -> true

func _init(m) -> void:
	map = m

func speichern() -> Dictionary:
	return {"stand": stand, "warten": warten, "bestanden": bestanden}

func laden(d: Dictionary) -> void:
	stand = d.get("stand", {})
	warten = d.get("warten", {})
	bestanden = d.get("bestanden", {})

func _liste(pid: String) -> Array:
	return (Fragen.EN if Sprache.an else Fragen.DE).get(pid, [])

# Darf Max gleich anfangen? Die Simulation braucht keine Fragen
func frei(pid: String) -> bool:
	return bestanden.has(pid) or map._ohne_umweg() or not Fragen.DE.has(pid)

func tage(pid: String) -> int:
	return 0 if map._ohne_umweg() else int(ceil(float(warten.get(pid, 0.0))))

func warte_satz(pid: String) -> String:
	var wann: String = "morgen" if tage(pid) <= 1 else "in %d Tagen" % tage(pid)
	return "⏳ Die Fragen zu %s kommen %s noch einmal. Solange kannst du etwas anderes erfinden." % [map.PRODUCTS[pid][0], wann]

# Zeit vergeht: Wer wieder darf, dem sagt es K.I.
func vor(t: float) -> void:
	for pid in warten.keys():
		warten[pid] = float(warten[pid]) - t
		if float(warten[pid]) <= 0.0:
			warten.erase(pid)
			if map._ki != null and not (pid in map.researched):
				map._ki.zeige("💡 Max, du kannst es bei %s noch einmal versuchen! Geh ins Labor, es kommen dieselben Fragen." % map.PRODUCTS[pid][0])

func _antwort(pid: String, gut: bool) -> void:
	stand[pid]["nr"] = int(stand[pid]["nr"]) + 1
	stand[pid].erase("joker")
	if gut:
		stand[pid]["gut"] = int(stand[pid]["gut"]) + 1

# "" = es kommen noch Fragen, sonst "gut" oder "schlecht"
func ergebnis(pid: String) -> String:
	if int(stand[pid]["nr"]) < _liste(pid).size():
		return ""
	var gut: bool = int(stand[pid]["gut"]) >= NOETIG
	stand.erase(pid)
	if gut:
		bestanden[pid] = true
		return "gut"
	warten[pid] = float(map.TAGE_MONAT)
	return "schlecht"

# ---- Fenster ----
func _anfang(pid: String) -> void:
	if not stand.has(pid):
		var r: Array = range(_liste(pid).size())
		r.shuffle()
		stand[pid] = {"reihe": r, "nr": 0, "gut": 0}

func oeffne(pid: String, danach: Callable) -> void:
	var f: Array = _fenster()
	var ebene: CanvasLayer = f[0]
	var pc: PanelContainer = f[1]
	var v: VBoxContainer = f[2]
	if tage(pid) > 0:
		_warten(pid, ebene, pc, v, danach)
		return
	_anfang(pid)
	if int(stand[pid]["nr"]) == 0 and Katalog.NUTZEN.has(pid):
		_erklaerung(pid, ebene, pc, v, danach)
	else:
		_frage(pid, ebene, pc, v, danach)

# ---- „Was ist das?“ (Wunsch des Nutzers 30.12.2026): Bild und Beschreibung jeder Erfindung, wo immer sie in einer Liste steht ----
func zeigen(pid: String) -> void:
	if not Katalog.NUTZEN.has(pid):
		return
	var f: Array = _fenster()
	var v: VBoxContainer = f[2]
	var pfad: String = "res://assets/items/%s.png" % pid
	var emoji: String = Katalog.NUTZEN[pid][0]
	if ResourceLoader.exists(pfad):
		var b := TextureRect.new()
		b.texture = load(pfad)
		b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		b.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		b.custom_minimum_size = Vector2(0, 110)
		v.add_child(b)
	_text(v, "%s %s" % [emoji, map.tr(map.PRODUCTS[pid][0])], 24, Color(0.85, 1.0, 0.7))
	_text(v, Katalog.NUTZEN[pid][1], 19)
	var wirkt: String = map.klima.wirkung_text(pid, map.klima.ERFINDUNG)
	if wirkt != "":
		_text(v, wirkt, 16, Color(0.7, 0.95, 0.6))
	if pid in map.researched:   # vorher waeren das die Loesungen der Fragen
		if not map.filt.FILTER.has(pid):
			_text(v, map._markt_satz(pid), 16, Color(1.0, 0.83, 0.35))
		for q in _liste(pid).slice(0, 2):
			_text(v, "💡 %s %s. %s" % [q[0], q[1], q[5]], 15, Color(0.85, 0.9, 0.8))
	_knopf(v, "Schließen", f[0].queue_free)
	_mitte.call_deferred(f[1])

# Welche Erfindung nennt dieser Text? Bei mehreren die mit dem laengsten Namen, "" = keine
func pid_in(text: String) -> String:
	var res := ""
	var lang := 0
	for pid in Katalog.NUTZEN:
		var n: String = String(map.PRODUCTS[pid][0]) if map.PRODUCTS.has(pid) else ""
		var i: int = text.find(n) if n.length() > lang else -1
		if i < 0 or i > 0 and _buchstabe(text[i - 1]) or i + n.length() < text.length() and _buchstabe(text[i + n.length()]):
			continue
		res = pid
		lang = n.length()
	return res

func _buchstabe(z: String) -> bool:
	return z == "-" or z.to_upper() != z.to_lower()

func _fenster() -> Array:
	var ebene := CanvasLayer.new()   # liegt ueber Raum und Karte
	ebene.layer = 60
	map.add_child(ebene)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	ebene.add_child(dim)
	var pc := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.1, 0.2, 0.13, 0.98)
	st.border_color = Color(0.45, 0.7, 0.35)
	st.set_border_width_all(4)
	st.set_corner_radius_all(10)
	st.set_content_margin_all(16)
	pc.add_theme_stylebox_override("panel", st)
	ebene.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.custom_minimum_size = Vector2(620, 0)
	pc.add_child(v)
	return [ebene, pc, v]

# Vor den Fragen kurz: Was kann die Erfindung, wofuer braucht man sie (Wunsch des Nutzers 28.12.2026)
func _erklaerung(pid: String, ebene: Node, pc: Control, v: VBoxContainer, danach: Callable) -> void:
	_leeren(pc, v)
	_text(v, "%s %s" % [Katalog.NUTZEN[pid][0], map.tr(map.PRODUCTS[pid][0])], 24, Color(0.85, 1.0, 0.7))
	_text(v, Katalog.NUTZEN[pid][1], 20)
	_text(v, "Kennst du dich damit aus? %d von %d Fragen musst du richtig haben, dann fängt Max an." % [NOETIG, _liste(pid).size()], 15, Color(0.85, 0.9, 0.8))
	_knopf(v, "▶ Zu den Fragen", func(): _frage(pid, ebene, pc, v, danach))
	_knopf(v, "Schließen", ebene.queue_free)

# Die Fragen haben nicht gereicht: warten oder fuer AI-Coins gleich erfinden
func _warten(pid: String, ebene: Node, pc: Control, v: VBoxContainer, danach: Callable) -> void:
	_leeren(pc, v)
	_text(v, "💡 %s" % map.PRODUCTS[pid][0], 22, Color(0.85, 1.0, 0.7))
	_text(v, warte_satz(pid), 17)
	_zahl_knopf(pid, ebene, v, danach)
	_knopf(v, "Schließen", ebene.queue_free)

func _zahl_knopf(pid: String, ebene: Node, v: VBoxContainer, danach: Callable) -> void:
	if map.aicoins.coins < NOCHMAL_COINS:
		_text(v, "⚡ Gleich erfinden, ohne Fragen, kostet %d AI-Coins. Dir fehlen %d." % [NOCHMAL_COINS, NOCHMAL_COINS - map.aicoins.coins], 15, Color(1.0, 0.6, 0.5))
		_knopf(v, "⚡ AI-Coins holen", func(): map.aicoins.hole(func(): _warten(pid, ebene, v.get_parent(), v, danach)))
		return
	_knopf(v, OHNE_FRAGEN, func():
		if map.aicoins.zahle(NOCHMAL_COINS):
			warten.erase(pid)
			bestanden[pid] = true
			ebene.queue_free()
			danach.call()).add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))

func _leeren(pc: Control, v: VBoxContainer) -> void:
	for c in v.get_children():
		v.remove_child(c)
		c.queue_free()
	_mitte.call_deferred(pc)

func _mitte(pc: Control) -> void:
	if not is_instance_valid(pc) or not pc.is_inside_tree():
		return
	await map.get_tree().process_frame   # umgebrochene Texte kennen ihre Hoehe erst jetzt
	if not is_instance_valid(pc):
		return
	pc.reset_size()
	pc.position = ((pc.get_viewport_rect().size - pc.size) / 2.0).max(Vector2(8, 8))

func _text(v: VBoxContainer, t: String, gross: int, farbe := Color.WHITE) -> void:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", gross)
	l.add_theme_color_override("font_color", farbe)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(620, 0)
	v.add_child(l)

func _knopf(v: Container, t: String, tun: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 46)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.pressed.connect(tun)
	v.add_child(b)
	return b

func _frage(pid: String, ebene: Node, pc: Control, v: VBoxContainer, danach: Callable) -> void:
	_leeren(pc, v)
	var s: Dictionary = stand[pid]
	var alle: Array = _liste(pid)
	var f: Array = alle[int(s["reihe"][int(s["nr"])])]
	var kopf := HBoxContainer.new()
	v.add_child(kopf)
	var t := Label.new()
	t.text = "💡 %s" % map.PRODUCTS[pid][0]
	t.add_theme_font_size_override("font_size", 22)
	t.add_theme_color_override("font_color", Color(0.85, 1.0, 0.7))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(t)
	var x := _knopf(kopf, "✖", ebene.queue_free)
	x.autowrap_mode = TextServer.AUTOWRAP_OFF
	x.custom_minimum_size = Vector2(48, 44)
	_text(v, map.tr("Frage %d von %d") % [int(s["nr"]) + 1, alle.size()] + "  ·  " + map.tr("%d richtig") % int(s["gut"]), 14, Color(0.85, 0.9, 0.8))
	_text(v, f[0], 20)
	var wahl: Array = range(2 if s.has("joker") else 4)   # mit Joker bleiben die richtige und eine falsche
	wahl.shuffle()
	for i in wahl:
		var gut: bool = i == 0
		_knopf(v, f[1 + i], func():
			_antwort(pid, gut)
			_loesung(pid, f, gut, ebene, pc, v, danach))
	if not s.has("joker"):
		var j := _knopf(v, JOKER, func():
			if map.aicoins.zahle(JOKER_COINS):
				s["joker"] = true
				_frage(pid, ebene, pc, v, danach))
		j.disabled = map.aicoins.coins < JOKER_COINS
		j.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))

func _loesung(pid: String, f: Array, gut: bool, ebene: Node, pc: Control, v: VBoxContainer, danach: Callable) -> void:
	_leeren(pc, v)
	_text(v, "Richtig!" if gut else map.tr("Falsch. Richtig ist: %s.") % String(f[1]).trim_suffix("."), 20, Color(0.7, 1.0, 0.6) if gut else Color(1.0, 0.75, 0.55))
	_text(v, f[5], 17)
	var n: int = int(stand[pid]["gut"])
	var von: int = _liste(pid).size()
	var e: String = ergebnis(pid)
	if e == "":
		_knopf(v, "▶ Nächste Frage", func(): _frage(pid, ebene, pc, v, danach))
	elif e == "gut":
		_text(v, "%d von %d richtig. Du kennst dich aus!" % [n, von], 17, Color(1.0, 0.9, 0.5))
		_knopf(v, "💡 Jetzt erfinden", func():
			ebene.queue_free()
			danach.call())
	else:
		_text(v, "%d von %d richtig, %d sind nötig. In einem Monat kommen dieselben Fragen noch einmal. Solange kannst du etwas anderes erfinden." % [n, von, NOETIG], 17, Color(1.0, 0.9, 0.5))
		_zahl_knopf(pid, ebene, v, danach)
		_knopf(v, "Schließen", func():
			ebene.queue_free()
			map._erf_test_zu())
