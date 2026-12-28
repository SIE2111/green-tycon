extends RefCounted
# AI-Coins: beschleunigen Bauarbeiten und ueberspringen ein Jahr.
# Die Pakete sind in der Testphase gratis, es wird nirgends bezahlt.

const START := 20                 # Startguthaben
const SPRUNG := 40                # ein Jahr ueberspringen (Wunsch des Nutzers 28.12.2026, vorher 20)
const BAU_EXTRA := 10             # ein vierter Bau neben den drei anderen (Wunsch des Nutzers 28.12.2026)
const TAGE_JE_COIN := 5.0         # "sofort fertig": 1 Coin je angefangene 5 Tage Restzeit (Wunsch des Nutzers 28.12.2026: mehr Verbrauch; vorher 60, dann 10)
const PAKETE := [20, 60, 150]
# Fabrikarbeit (Wunsch des Nutzers 28.12.2026): Der Lohn ist schon Geld, darum billiger als sonst, sonst kaeme
# dasselbe heraus wie beim Tauschen. Dafuer nur einmal im Spieljahr, sonst gaebe es beliebig viel Geld.
const JOB := "👷 Fabrikarbeit"
const JOB_TAGE_JE_COIN := 15.0
# AI-Coins in Geld tauschen (Wunsch des Nutzers): [Coins, Euro in den 1980ern]; spaeter mehr, weil alles teurer wird
const TAUSCH := [[5, 1500], [10, 3000], [20, 7000], [50, 20000]]

var m                             # die Spielkarte (BuildingMap)
var coins := START
var knopf: Button = null
var _fenster: Control = null

func _init(karte) -> void:
	m = karte

func kosten(rest_tage: float) -> int:
	return maxi(1, ceili(rest_tage / TAGE_JE_COIN))

# Preis, um diese Arbeit sofort fertig zu machen
func preis_fuer(name_: String, rest_tage: float) -> int:
	return maxi(1, ceili(rest_tage / JOB_TAGE_JE_COIN)) if name_ == JOB else kosten(rest_tage)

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

func _fertig(name_: String, tu: Callable, preis: int) -> void:
	if _mache(name_, tu, preis):
		oeffne()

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
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(460, 0)
	v.add_theme_constant_override("separation", 8)
	feld.add_child(v)
	_text(v, "⚡ Du hast %d AI-Coins" % coins, 22)
	_text(v, "Sofort fertig: 1 AI-Coin für je %d Tage, die noch fehlen." % int(TAGE_JE_COIN), 14)
	var liste: Array = _arbeiten()
	if liste.is_empty():
		_text(v, "Gerade ist nichts in Arbeit.", 14)
	var rollen := ScrollContainer.new()
	rollen.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rollen.custom_minimum_size = Vector2(0, mini(liste.size(), 5 if vp.y > 640.0 else 3) * 46)
	v.add_child(rollen)
	var zeilen := VBoxContainer.new()
	zeilen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rollen.add_child(zeilen)
	for a in liste:
		var name_: String = a[0]
		var preis: int = preis_fuer(name_, a[1])
		var tu: Callable = a[2]
		var ende: String = "⚡ %d" % preis if sperre(name_) == "" else "erst nächstes Jahr"
		_knopf(zeilen, "%s (noch %s) · %s" % [name_, m._tage_text(a[1]), ende], func(): _fertig(name_, tu, preis))
	_text(v, "Jahr überspringen %d · Vierter Bau %d · Fragen sofort %d · Joker %d" % [SPRUNG, BAU_EXTRA, m.erftest.NOCHMAL_COINS, m.erftest.JOKER_COINS], 14)
	_text(v, "💶 AI-Coins in Geld tauschen", 16)
	var tausch := HBoxContainer.new()
	v.add_child(tausch)
	for t in TAUSCH:
		var c: int = t[0]
		var euro: int = geld_fuer(c)
		var tb: Button = _knopf(tausch, "⚡ %d → %s €" % [c, m.projekte.punkte(euro)], func(): tauschen(c))
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.disabled = coins < c or not tausch_frei()
	if not tausch_frei():
		_text(v, "Tauschen geht einmal im Monat, wieder in %s." % m._tage_text(30.0 - (m._days_done - float(m._ki_gesagt["coin_tausch"]))), 13)
	_text(v, "Neue AI-Coins (Testphase: gratis, es wird nichts bezahlt)", 16)
	var reihe := HBoxContainer.new()
	v.add_child(reihe)
	for n in PAKETE:
		var menge: int = n
		var b: Button = _knopf(reihe, "+%d" % menge, func():
			coins += menge
			auffrischen()
			oeffne())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_knopf(v, "Schließen", schliesse)
	m.add_child(_fenster)

# So viel Geld gibt es fuer c Coins: in jedem Jahrzehnt mehr (wie die Neubaupreise)
func geld_fuer(c: int) -> int:
	var euro: float = 0.0
	for t in TAUSCH:
		if int(t[0]) == c:
			euro = float(t[1])
	var dek: int = clampi(m._year() / 10 * 10, 1980, 2030)
	return int(roundf(euro * float(m.DEKADE_PREIS.get(dek, 1.0)) / 100.0) * 100.0)

# Einmal im Spielmonat (die Coins sind in der Testphase gratis, sonst waere Geld nie mehr knapp)
func tausch_frei() -> bool:
	return not m._ki_gesagt.has("coin_tausch") or m._days_done - float(m._ki_gesagt["coin_tausch"]) >= 30.0

func tauschen(c: int) -> void:
	if coins < c or m.dash == null or not tausch_frei():
		return
	m._ki_gesagt["coin_tausch"] = m._days_done
	var euro: int = geld_fuer(c)
	coins -= c
	m.dash.player_capital += euro
	m.dash.update_dashboard_ui()
	auffrischen()
	m._show_toast("💶 %d AI-Coins getauscht: %s € sind auf deinem Konto." % [c, m.projekte.punkte(euro)])
	oeffne()

func _text(eltern: Control, t: String, groesse: int) -> void:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", Color(1.0, 0.97, 0.86))
	eltern.add_child(l)

func _knopf(eltern: Control, t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 40)
	b.pressed.connect(cb)
	eltern.add_child(b)
	return b
