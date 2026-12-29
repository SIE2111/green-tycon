extends RefCounted
# AI-Coins: beschleunigen Bauarbeiten und ueberspringen ein Jahr.
# Die Pakete sind in der Testphase gratis, es wird nirgends bezahlt.

const START := 20                 # Startguthaben
const SPRUNG := 40                # ein Jahr ueberspringen (Wunsch des Nutzers 28.12.2026, vorher 20)
const BAU_EXTRA := 10             # ein vierter Bau neben den drei anderen (Wunsch des Nutzers 28.12.2026)
const TAGE_JE_COIN := 5.0         # "sofort fertig": 1 Coin je angefangene 5 Tage Restzeit (Wunsch des Nutzers 28.12.2026: mehr Verbrauch; vorher 60, dann 10)
# [Coins, Euro]: Preise nur zur Ansicht, in der Testphase gratis (Wunsch des Nutzers 29.12.2026, Vergleich mit SimCity BuildIt)
const PAKETE := [[20, "1,99"], [70, "5,99"], [150, "9,99"], [400, "19,99"]]
# In der Testphase gibt es ueber die Pakete hoechstens so viele gratis je Spiel (Wunsch des Nutzers 29.12.2026)
const GRATIS_MAX := 150
# Fabrikarbeit: seit 29.12.2026 gleich teuer wie alles andere (Wunsch des Nutzers), damit ein Coin hier etwa so viel
# Geld bringt wie beim Tauschen. Weiter nur einmal im Spieljahr, sonst gaebe es beliebig viel Geld.
const JOB := "👷 Fabrikarbeit"
# AI-Coins in Geld tauschen (Wunsch des Nutzers): [Coins, Euro in den 1980ern]; spaeter mehr, weil alles teurer wird
const TAUSCH := [[5, 1500], [10, 3000], [20, 7000], [50, 20000]]

var m                             # die Spielkarte (BuildingMap)
var coins := START
var knopf: Button = null
var _fenster: Control = null
var _paket := 0                   # gewaehltes Paket im Fenster

func _init(karte) -> void:
	m = karte

func kosten(rest_tage: float) -> int:
	return maxi(1, ceili(rest_tage / TAGE_JE_COIN))

# Preis, um diese Arbeit sofort fertig zu machen
func preis_fuer(_name: String, rest_tage: float) -> int:
	return kosten(rest_tage)

# "" = geht, sonst warum nicht
func sperre(name_: String) -> String:
	if name_ == JOB and int(m._ki_gesagt.get("coin_job", 0)) == m._year():
		return "Arbeit sofort fertig geht nur einmal im Jahr, wieder ab %d." % (m._year() + 1)
	return ""

func zahle(n: int) -> bool:
	if coins < n:
		m._show_toast("Dir fehlen %d AI-Coins. Hol dir neue beim Knopf „AI-Coins“." % (n - coins))
		return false
	coins -= n
	auffrischen()
	return true

# Belohnung fuer Auftraege und Quiz (Wunsch des Nutzers 23.12.2026: AI-Coins statt Geld)
func dazu(n: int) -> void:
	coins += n
	auffrischen()

func text(n: int) -> String:
	return "1 AI-Coin ⚡" if n == 1 else "%d AI-Coins ⚡" % n

func auffrischen() -> void:
	if knopf != null:
		knopf.text = "⚡\n%d" % coins

# Der Knopf unter "Naechstes Jahr"
func baue_knopf(eltern: Control, groesse: Vector2) -> void:
	knopf = Button.new()
	knopf.tooltip_text = "AI-Coins: beschleunigen und neue holen"
	knopf.focus_mode = Control.FOCUS_NONE
	knopf.custom_minimum_size = groesse
	knopf.size = groesse
	knopf.z_index = 0   # Ebene kommt von der Knopfreihe oben (55)
	knopf.add_theme_font_size_override("font_size", 11)
	knopf.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	knopf.add_theme_constant_override("line_spacing", -4)
	var rand_f := Color(0.93, 0.87, 0.70)
	knopf.add_theme_stylebox_override("normal", m._rund_kasten(Color(0.55, 0.40, 0.05), rand_f))
	knopf.add_theme_stylebox_override("hover", m._rund_kasten(Color(0.68, 0.50, 0.08), rand_f))
	knopf.add_theme_stylebox_override("pressed", m._rund_kasten(Color(0.42, 0.30, 0.04), rand_f))
	knopf.pressed.connect(oeffne)
	eltern.add_child(knopf)
	auffrischen()

# Alles, was man sofort fertig machen kann: [Name, Rest-Tage, Callable zum Fertigmachen]
# Kurse, Erfindungen, Baustellen, Umbau, Labor, Werke, Lieferungen, Aufbau, Arbeit, Anzeige
func _arbeiten() -> Array:
	var l: Array = []
	for sid in m._learning.keys():
		var kurs: String = sid
		l.append(["🎓 " + String(m.SKILLS[kurs][0]), float(m._learning[kurs]), func(): m._learning[kurs] = 0.0005])
	for pid in m._pending:
		var p: String = pid
		var stunden: float = float(m._inv_left.get(p, float(m._inv_hours(p))))
		l.append(["💡 " + String(m.PRODUCTS[p][0]), stunden / maxf(1.0, m._research_hours()), func():
			m._pending.erase(p)
			m._pending.push_front(p)
			m._inv_left[p] = 0.0])
	for o in m.objs:
		var obj: Dictionary = o
		if obj["type"] == "baustelle" and m.NEW_BUILDINGS.has(obj["bau_t"]):
			l.append(["🚧 " + String(m.NEW_BUILDINGS[obj["bau_t"]][0]), float(obj["bau_left"]), func(): obj["bau_left"] = 0.0005])
		elif obj["type"] == "abriss":
			l.append(["🔨 Abriss " + String(obj["name"]), float(obj["bau_left"]), func(): obj["bau_left"] = 0.0005])
		if m._im_umbau(obj):
			l.append(["🔧 Umbau " + String(obj["name"]), float(obj["modern_left"]), func(): obj["modern_left"] = 0.0005])
	if m._lab_left > 0.0:
		l.append(["🔬 Labor-Ausbau", float(m._lab_left), func(): m._lab_left = 0.0005])
	for a in m.prod.auftraege:
		var auftrag: Dictionary = a
		l.append(["🏭 %d × %s" % [int(auftrag["n"]), m.PRODUCTS[auftrag["pid"]][0]], float(auftrag["rest"]), func(): auftrag["rest"] = 0.0005])
	for h in m.handel.reisen:
		var reise: Dictionary = h
		l.append(["🚢 " + m.handel.name_von(reise["art"], reise["ware"]), float(reise["rest"]), func(): reise["rest"] = 0.0005])
	for b in m._box_bau:
		var kiste: Array = b
		l.append(["📦 Aufbau " + m._aufsteller_name(String(kiste[0])), float(kiste[1]), func(): kiste[1] = 0.0005])
	for e in m.filt.arbeiten():
		var stueck: Dictionary = e[3]
		l.append([e[0], float(e[1]), func(): stueck["rest"] = 0.0005])
	if not m._job.is_empty():
		l.append([JOB, float(m._job["rest"]), func(): m._job["rest"] = 0.0005])
	for f in m.auftraege.arbeiten():
		l.append([f[0], float(f[1]), func(): m.auftraege.rest = 0.0005])
	if m._anzeige_tage > 0.0:
		l.append(["📢 Stellenanzeige", float(m._anzeige_tage), func(): m._anzeige_tage = 0.0005])
	l.sort_custom(func(x, y): return float(x[1]) < float(y[1]))
	return l

# Die Arbeit mit diesem Namen sofort fertig machen (kleiner Knopf im Tagesplan)
func sofort(name_: String) -> bool:
	for a in _arbeiten():
		if a[0] == name_:
			return _mache(name_, a[2], preis_fuer(name_, a[1]))
	return false

func _mache(name_: String, tu: Callable, preis: int) -> bool:
	if sperre(name_) != "":
		m._show_toast(sperre(name_))
		return false
	if not zahle(preis):
		return false
	if name_ == JOB:
		m._ki_gesagt["coin_job"] = m._year()
	tu.call()
	m._advance_days(0.001)
	m._rebuild_hand(true)
	m._update_tasks_panel()
	return true

# Hier kommt spaeter das echte Bezahlen hinein (am iPhone ueber Apple)
func _bezahlen() -> void:
	var menge: int = mini(PAKETE[_paket][0], gratis_rest())   # im kleinsten Paket steckt der letzte Rest
	if menge <= 0:
		return
	m._ki_gesagt["coins_gratis"] = GRATIS_MAX - gratis_rest() + menge
	coins += menge
	auffrischen()
	m._show_toast("⚡ +%d AI-Coins. Testphase: Es wurde nichts bezahlt." % menge)
	oeffne()

func gratis_rest() -> int:
	return maxi(0, GRATIS_MAX - int(m._ki_gesagt.get("coins_gratis", 0)))

func _geht(paket: int) -> bool:
	return int(PAKETE[paket][0]) <= gratis_rest() or (paket == 0 and gratis_rest() > 0)

func schliesse() -> void:
	if _fenster != null:
		_fenster.queue_free()
		_fenster = null

func oeffne() -> void:
	schliesse()
	var vp: Vector2 = m.get_viewport().get_visible_rect().size
	_fenster = Control.new()
	_fenster.size = vp
	_fenster.z_index = 100
	_fenster.mouse_filter = Control.MOUSE_FILTER_STOP
	var dunkel := ColorRect.new()
	dunkel.color = Color(0, 0, 0, 0.55)
	dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fenster.add_child(dunkel)
	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fenster.add_child(mitte)
	var feld := PanelContainer.new()
	feld.add_theme_stylebox_override("panel", m._leisten_kasten(Color(0.11, 0.2, 0.17), Color(1.0, 0.79, 0.23), 3))
	mitte.add_child(feld)
	# Zwei Spalten (Wunsch des Nutzers 29.12.2026: uebersichtlicher und doch mehr Erklaerung): links wofuer, rechts kaufen und tauschen
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(minf(960.0, vp.x - 60.0), 0)
	v.add_theme_constant_override("separation", 10)
	feld.add_child(v)
	var kopf := HBoxContainer.new()
	v.add_child(kopf)
	var links := Control.new()   # gleich breit wie das x, damit die Zahl in der Mitte steht
	links.custom_minimum_size = Vector2(44, 0)
	kopf.add_child(links)
	_text(kopf, "⚡ %d AI-Coins" % coins, 27).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_knopf(kopf, "✖", schliesse).custom_minimum_size = Vector2(44, 44)
	var spalten := HBoxContainer.new()
	spalten.add_theme_constant_override("separation", 14)
	v.add_child(spalten)

	var info: VBoxContainer = _spalte(spalten, "Wofür sind AI-Coins gut?", 0.62)
	_zeile(info, "⚡", "Sofort fertig", "1 Coin für je %d Tage, die noch fehlen" % int(TAGE_JE_COIN), "ab 1")
	_zeile(info, "⏩", "Jahr überspringen", "Tipp auf die Uhr", str(SPRUNG))
	_zeile(info, "⭐", "Joker bei Fragen", "Zwei falsche Antworten verschwinden", str(load("res://scripts/ErfindungsTest.gd").JOKER_COINS))
	_zeile(info, "🚧", "Vierter Bau", "Sonst gehen nur drei gleichzeitig", str(BAU_EXTRA))
	info.add_child(HSeparator.new())
	_links(info, "So verdienst du welche", 17, HELL)
	_links(info, "Spiele am Auftragsbrett und Quizfragen von K.I.", 14, MATT)

	var tun := VBoxContainer.new()
	tun.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tun.add_theme_constant_override("separation", 10)
	spalten.add_child(tun)
	var kauf: VBoxContainer = _spalte(tun, "1. AI-Coins kaufen", 1.0)
	var rest: int = gratis_rest()
	while _paket > 0 and not _geht(_paket):
		_paket -= 1
	var geht: bool = _geht(_paket)
	_links(kauf, "Testphase: Du bekommst höchstens %d AI-Coins gratis." % GRATIS_MAX, 14, MATT)
	_links(kauf, "Noch %d übrig." % rest if geht else "Alle gratis AI-Coins sind verbraucht. Neue verdienst du mit Spielen und Quizfragen.", 14, HELL)
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 8)
	kauf.add_child(reihe)
	for i in PAKETE.size():
		var nr: int = i
		_karte(reihe, "⚡ %d" % PAKETE[i][0], "%s €" % PAKETE[i][1], Color(0.62, 0.45, 0.06) if i == _paket and geht else Color(0.27, 0.22, 0.10), _geht(i), func():
			_paket = nr
			oeffne(), i == _paket and geht)
	# Zahlknopf (Wunsch des Nutzers 29.12.2026); in der Testphase wird nichts bezahlt
	var zahl := _knopf(kauf, "Bezahlen · %s €" % PAKETE[_paket][1], _bezahlen)
	zahl.custom_minimum_size = Vector2(0, 46)
	zahl.disabled = not geht
	zahl.modulate.a = 1.0 if geht else 0.4
	zahl.add_theme_font_size_override("font_size", 19)
	for art in ["normal", "hover", "pressed"]:
		var gruen := Color(0.16, 0.55, 0.25)
		zahl.add_theme_stylebox_override(art, m._leisten_kasten(gruen.lightened(0.12) if art == "hover" else (gruen.darkened(0.2) if art == "pressed" else gruen), Color(0.93, 0.87, 0.70), 2))
	# Spielgeld, kein echtes Geld (Wunsch des Nutzers); Warten muss man nicht mehr
	var tauschen_: VBoxContainer = _spalte(tun, "2. In Spielgeld tauschen", 1.0)
	_links(tauschen_, "Spielgeld gibt es nur im Spiel. Damit baust und kaufst du. Es kommt sofort auf dein Konto.", 14, MATT)
	var tausch := HBoxContainer.new()
	tausch.add_theme_constant_override("separation", 8)
	tauschen_.add_child(tausch)
	for t in TAUSCH:
		var c: int = t[0]
		_karte(tausch, "%s €" % m.projekte.punkte(geld_fuer(c)), "⚡ %d" % c, Color(0.12, 0.38, 0.32), coins >= c, func(): tauschen(c))
	m.add_child(_fenster)

# So viel Geld gibt es fuer c Coins: in jedem Jahrzehnt mehr (wie die Neubaupreise)
func geld_fuer(c: int) -> int:
	var euro: float = 0.0
	for t in TAUSCH:
		if int(t[0]) == c:
			euro = float(t[1])
	var dek: int = clampi(m._year() / 10 * 10, 1980, 2030)
	return int(roundf(euro * float(m.DEKADE_PREIS.get(dek, 1.0)) / 100.0) * 100.0)

func tauschen(c: int) -> void:
	if coins < c or m.dash == null:
		return
	var euro: int = geld_fuer(c)
	coins -= c
	m.dash.player_capital += euro
	m.dash.update_dashboard_ui()
	auffrischen()
	m._show_toast("💶 %d AI-Coins getauscht: %s € Spielgeld sind auf deinem Konto." % [c, m.projekte.punkte(euro)])
	oeffne()

# Eine Karte: gross, was man bekommt, darunter, was es kostet
func _karte(eltern: Control, gross: String, klein: String, farbe: Color, an: bool, cb: Callable, gewaehlt := false) -> void:
	var b := _knopf(eltern, "", cb)
	b.custom_minimum_size = Vector2(0, 66)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.disabled = not an
	for art in ["normal", "hover", "pressed", "disabled"]:
		var f: Color = farbe.lightened(0.12) if art == "hover" else (farbe.darkened(0.2) if art == "pressed" else farbe)
		b.add_theme_stylebox_override(art, m._leisten_kasten(f, Color(1.0, 0.79, 0.23) if gewaehlt else Color(0.93, 0.87, 0.70, 0.6), 4 if gewaehlt else 2))
	if not an:
		b.modulate = Color(1, 1, 1, 0.4)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	_text(v, gross, 21)
	_text(v, klein, 15)

const HELL := Color(1.0, 0.97, 0.86)
const MATT := Color(0.80, 0.86, 0.80)

# Dunkleres Feld mit Ueberschrift
func _spalte(eltern: Control, titel: String, anteil: float) -> VBoxContainer:
	var k := PanelContainer.new()
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.size_flags_stretch_ratio = anteil
	k.add_theme_stylebox_override("panel", m._leisten_kasten(Color(0.07, 0.14, 0.12), Color(0.30, 0.45, 0.38), 1))
	eltern.add_child(k)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	k.add_child(v)
	_links(v, titel, 18, Color(1.0, 0.82, 0.35))
	return v

func _links(eltern: Control, t: String, groesse: int, farbe: Color) -> void:
	var l := _text(eltern, t, groesse)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.add_theme_color_override("font_color", farbe)

# Zeichen, Name mit kurzer Erklaerung, rechts der Preis
func _zeile(eltern: Control, zeichen: String, titel: String, satz: String, preis: String) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	eltern.add_child(h)
	_text(h, zeichen, 20).custom_minimum_size = Vector2(28, 0)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", -2)
	h.add_child(v)
	_links(v, titel, 16, HELL)
	_links(v, satz, 13, MATT)
	_text(h, "⚡ " + m.tr(preis), 16).custom_minimum_size = Vector2(84, 0)

func _text(eltern: Control, t: String, groesse: int) -> Label:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", Color(1.0, 0.97, 0.86))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eltern.add_child(l)
	return l

func _knopf(eltern: Control, t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 40)
	b.pressed.connect(cb)
	eltern.add_child(b)
	return b
