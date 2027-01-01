extends Control
const Stadt = preload("res://scripts/Stadt.gd")
# K.I.-Gehilfe: Sprechblase mit Roboter, spricht bei Anlaessen von selbst und beantwortet Fragen.
# Ohne Server-Verbindung benutzt er die Texte unten (siehe docs/ki_gehilfe.md).

const ROBOTER_BILD := "res://assets/ki_roboter.png"
const ROBOTER_NEU := "res://assets/ki_roboter_neu.png"   # grosse Augen: er hat eine Nachricht
const ROBOTER_DENKT := "res://assets/ki_roboter_denkt.png"   # wartet auf die Antwort vom Server
const ROBOTER_FREUT := "res://assets/ki_roboter_freut.png"   # Auftrag geschafft
const ANZEIGE_SEKUNDEN := 14.0
const LEERLAUF_SEKUNDEN := 90.0
const SERVER_PAUSE_MS := 6000

# Offline-Texte je Anlass ({platzhalter} werden ersetzt). Leer = nur sprechen, wenn der Server antwortet.
const TEXTE := {
	"start": "Hallo Max! Ich bin K.I., dein Roboter. Ich sage dir, was als Nächstes zu tun ist, und erkläre dir alles. Frag mich einfach!",
	"auftrag_neu": "",
	"auftrag_fertig": "Super, Max! Auftrag erledigt. {lob}",
	"gebaut": "{gebaeude} steht! Saubere Anlagen sparen CO2, die Luft wird besser.",
	"modernisiert": "{gebaeude} ist jetzt auf Stufe {n}. Bessere Technik, weniger Dreck, gut gemacht!",
	"erfindung_fertig": "Du hast {produkt} erfunden, Max! So verdienst du damit Geld:\n{verkauf}",
	"geld_knapp": "Das Geld wird knapp, Max. Jeden Monat kommt neues Geld, warte kurz mit dem Ausgeben.",
	"bau_jetzt": "Jetzt ist es Zeit, Max: {gebaeude} kannst du bauen! Die Erfindung hat einen Abnehmer. Karte „Bauen“. {platz}",
	"handel_bauen": "Tipp für die 90er, Max: Bau eine Import-Export-Firma! Einkäufer Marco besorgt Ware aus aller Welt und verkauft sie weiter. Die Preise kannst du verhandeln. Sie kostet {preis} Euro und braucht ein Grundstück 3x3 (Bauen, dann „Fabriken und Gewerbe“).",
	"halle_bauen": "Max, für den Windkanal brauchst du mehr Platz als im Labor. Bau die Forschungshalle (Karte „Bauen“, Grundstück 4x4). Danach stellst du Mitarbeiter ein.",
	"halle_personal": "Die Forschungshalle steht! Der Windkanal läuft aber nur mit mindestens einem Mitarbeiter. Klick auf die Halle, dann Stellenanzeige.",
	"smog_hoch": "Puh, die Luft in Smogville ist richtig schlecht. Saubere Anlagen und Modernisieren helfen dagegen.",
	"jahr_neu": "",
	"leerlauf": "Tipp: {hinweis}",
}
# Die sieben Auftraege: Erklaerung, Hinweis, Lob
const AUFTRAEGE := [
	["Ein Erfinder braucht eine Werkstatt, Max. Das Labor ist deine, der Lötkolben dein erstes Werkzeug.", "Karte „Labor“ für 400 Euro, dann „Shop“ für den Lötkolben.", "Deine erste Erfindung leuchtet. Smogville bekommt Licht ohne Kohle!"],
	["Wer bauen will, braucht Land. Das Brachland am Ostufer ist günstig.", "Spare 8.000 Euro, dann „Bauen“ und dort „Kaufen“.", "Das Land gehört dir. Jetzt kann etwas Gutes darauf wachsen."],
	["Eine Recycling-Station macht aus Müll neue Rohstoffe und spart CO2.", "Karte „Bauen“, dann Mini-Recycling-Station für 2.500 Euro. Ab 1981 geht auch der Recyclinghof.", "Der erste saubere Betrieb steht, Max!"],
	["In der Uni erfindest du große Dinge, nicht nur Kleinkram.", "Klick auf das rote Backsteingebäude und belege einen Kurs.", "Dort darfst du forschen, jetzt wird groß geforscht."],
	["Große Produkte wie das Windrad brauchen die Uni und die richtigen Skills.", "Karte „Erfinden“ in der Uni öffnen, ab 1985 gibt es das Windrad.", "Das erste große Produkt ist fertig!"],
	["Die Alte Fabrik hat vier Schornsteine und keinen einzigen Filter. Wir bauen sie um.", "Brachvogel verkauft sie nicht. Erst wenn er pleite ist (ab 2020), kaufen und „Umbauen (sauber machen)“.", "Aus Schornsteinen werden Solardächer. Smogville atmet auf!"],
	["Das ist unser großes Ziel: eine Stadt ohne Klimagas.", "Bau saubere Anlagen und bau alte Werke um.", "Null CO2. Greenest City of the Century!"],
]
const PROMPTS := {
	"start": "Begrüße Max kurz und gib ihm den ersten Auftrag.",
	"auftrag_neu": "Gib Max den neuen Auftrag in eigenen Worten und erkläre den ersten Schritt.",
	"auftrag_fertig": "Lobe Max für den erfüllten Auftrag und sag, worauf er sich jetzt freuen kann.",
	"gebaut": "Max hat {gebaeude} gebaut. Erkläre in 2 Sätzen, was es für die Umwelt bringt.",
	"modernisiert": "Max hat {gebaeude} auf Stufe {n} modernisiert. Sag, was sich verbessert hat.",
	"erfindung_fertig": "Max hat {produkt} erfunden. Erkläre kurz, wofür man es braucht, und sag ihm genau, wo er es verkauft: {verkauf}",
	"geld_knapp": "Max hat kaum noch Geld. Gib einen Spartipp, der im Spiel geht.",
	"bau_jetzt": "Sag Max kurz, dass er {gebaeude} jetzt bauen soll und warum es sich lohnt.",
	"handel_bauen": "Gib Max den Tipp, jetzt in den 1990ern eine Import-Export-Firma zu bauen (3x3, {preis} Euro): Einkäufer Marco besorgt Ware und verkauft sie weiter, die Preise kann Max verhandeln. Schiff und Bahn sind sauberer als das Flugzeug.",
	"halle_bauen": "Sag Max, dass er die Forschungshalle bauen soll, weil der Windkanal ein eigenes Gebäude braucht.",
	"halle_personal": "Sag Max, dass er in der Forschungshalle Mitarbeiter einstellen muss.",
	"smog_hoch": "Die Luft ist sehr schlecht. Sag Max kurz, was er dagegen tun kann.",
	"jahr_neu": "Berichte in 2 Sätzen, was in {jahr} neu möglich ist.",
	"leerlauf": "Gib einen freundlichen kleinen Tipp, was Max als Nächstes tun könnte.",
}

signal hilfe_angefragt
signal blase_auf   # die Sprechblase geht auf

var kontext_cb: Callable = Callable()
var wissen = null              # KIWissen: Antworten ohne Server
var _frage_nr := 0             # nur die Antwort auf die letzte Frage zaehlt
var _nachricht := ""
var quiz_cb: Callable = Callable()   # (Jahr, richtig) -> Antwort-Text
var _quiz: Array = []                # Frage zur wartenden Nachricht: [Jahr, Frage, [[Antwort, richtig], ...]]
var _antworten: VBoxContainer
var _gesicht := ROBOTER_BILD   # Gesicht zur wartenden Nachricht
var _lob := ""                 # Lob fuer den letzten Auftrag, kommt vor dem neuen Auftrag
var _blase_bild: TextureRect = null
const KNOPF := 78.0
var _knopf: Button
var _schild: Button
var _rechts_frei := 170.0
var _blink: Tween   # liefert das Kontext-Dictionary
var _text: Label
var _box: PanelContainer
var _frage: LineEdit
var _leerlauf := 0.0
var _letzte_anfrage_ms := -100000
var _tw: Tween
var _auftrag_nr := 0

const Stimme = preload("res://scripts/Stimme.gd")
var _zieh   # Fenster verschieben (Ziehen.gd)

var _rolle: ScrollContainer
var _inhalt: VBoxContainer

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 67   # ueber dem Tagesplan
	_box = PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.96, 0.92, 0.8, 0.96)
	st.border_color = Color(0.45, 0.3, 0.12)
	st.set_border_width_all(3)
	st.set_corner_radius_all(14)
	st.content_margin_left = 10
	st.content_margin_right = 12
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	_box.add_theme_stylebox_override("panel", st)
	_box.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_box)
	_zieh = preload("res://scripts/Ziehen.gd").new(_box, "ki")
	_zieh.tipp = _antippen   # antippen: K.I.-Text ist gleich weg (Wunsch des Nutzers)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_rolle = ScrollContainer.new()   # lange Antworten und Quizfragen rollen am Handy (Wunsch des Nutzers)
	_rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rolle.mouse_filter = Control.MOUSE_FILTER_PASS
	_box.add_child(_rolle)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rolle.add_child(v)
	_inhalt = v
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	if ResourceLoader.exists(ROBOTER_BILD):
		var tr := TextureRect.new()
		tr.texture = load(ROBOTER_BILD)
		tr.custom_minimum_size = Vector2(96, 96)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_PASS
		h.add_child(tr)
		_blase_bild = tr
	else:
		var ic := Label.new()
		ic.text = "🤖"
		ic.add_theme_font_size_override("font_size", 44)
		h.add_child(ic)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(340, 0)
	_text.add_theme_font_size_override("font_size", 16)
	_text.add_theme_color_override("font_color", Color(0.18, 0.1, 0.04))
	h.add_child(_text)
	_antworten = VBoxContainer.new()
	_antworten.visible = false
	v.add_child(_antworten)
	_frage = LineEdit.new()
	_frage.placeholder_text = "Deine Frage an die K.I. ..."
	_frage.visible = false
	_frage.text_submitted.connect(_on_frage)
	v.add_child(_frage)
	_box.visible = false
	# Runder Knopf mit dem Roboter, darunter ein kleines Schild
	_knopf = Button.new()
	_knopf.focus_mode = Control.FOCUS_NONE
	_knopf.size = Vector2(KNOPF, KNOPF)
	_knopf.pivot_offset = Vector2(KNOPF, KNOPF) / 2.0
	if ResourceLoader.exists(ROBOTER_BILD):
		_knopf.icon = load(ROBOTER_BILD)
		_knopf.expand_icon = true
		_knopf.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		_knopf.text = "🤖"
		_knopf.add_theme_font_size_override("font_size", 40)
	_knopf.pressed.connect(_knopf_klick)
	add_child(_knopf)
	_schild = Button.new()
	_schild.focus_mode = Control.FOCUS_NONE
	_schild.add_theme_font_size_override("font_size", 15)
	_schild.pressed.connect(_knopf_klick)
	add_child(_schild)
	_aussehen(false)
	set_process(true)

# Rechts oben, neben der Uhr; rechts_frei = Platz fuer die Uhr
func platziere(rechts_frei: float = -1.0) -> void:
	if rechts_frei >= 0.0:
		_rechts_frei = rechts_frei
	var rechts: float = get_viewport().get_visible_rect().size.x - _rechts_frei
	_knopf.position = Vector2(rechts - KNOPF, 16.0)
	_schild.reset_size()
	_schild.position = Vector2(rechts - _schild.size.x, 16.0 + KNOPF + 6.0)
	var oben: float = _schild.position.y + _schild.size.y + 6.0
	var platz: float = get_viewport().get_visible_rect().size.y - 8.0 - oben - 16.0
	_rolle.custom_minimum_size = Vector2(_inhalt.get_combined_minimum_size().x, minf(_inhalt.get_combined_minimum_size().y, maxf(120.0, platz)))
	_box.reset_size()
	_box.position = Vector2(rechts - _box.size.x, oben)
	_zieh.anwenden()

func _kasten(farbe: Color, rand: Color, radius: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = farbe
	st.border_color = rand
	st.set_border_width_all(3)
	st.set_corner_radius_all(radius)
	st.set_content_margin_all(6)
	if radius == 10:   # Schild
		st.content_margin_left = 12
		st.content_margin_right = 12
	st.shadow_color = Color(0, 0, 0, 0.4)
	st.shadow_size = 5
	return st

# neu = K.I. hat eine Nachricht: goldener Knopf, Schild und Wackeln
func _aussehen(neu: bool) -> void:
	var farbe := Color(1.0, 0.78, 0.25) if neu else Color(0.96, 0.92, 0.8)
	var rand := Color(0.8, 0.3, 0.1) if neu else Color(0.45, 0.3, 0.12)
	for n in ["normal", "hover", "pressed"]:
		_knopf.add_theme_stylebox_override(n, _kasten(farbe.lightened(0.2) if n == "hover" else farbe, rand, int(KNOPF / 2.0)))
		_schild.add_theme_stylebox_override(n, _kasten(farbe.lightened(0.2) if n == "hover" else farbe, rand, 10))
	for n in ["font_color", "font_hover_color", "font_pressed_color"]:
		_schild.add_theme_color_override(n, Color(0.2, 0.1, 0.03))
	_schild.text = "❗ Max, ich hab was!" if neu else "Frag K.I."
	_knopf.icon = _kopf(_gesicht if neu else ROBOTER_BILD)
	if _blink != null:
		_blink.kill()
		_blink = null
	_knopf.scale = Vector2.ONE
	_knopf.rotation = 0.0
	if neu:   # zweimal huepfen und wackeln, dann kurz Pause
		_blink = create_tween().set_loops()
		for i in 2:
			_blink.tween_property(_knopf, "scale", Vector2(1.18, 1.18), 0.15)
			_blink.parallel().tween_property(_knopf, "rotation", 0.16, 0.15)
			_blink.tween_property(_knopf, "rotation", -0.16, 0.2)
			_blink.tween_property(_knopf, "scale", Vector2.ONE, 0.15)
			_blink.parallel().tween_property(_knopf, "rotation", 0.0, 0.15)
		_blink.tween_interval(1.6)
	if is_inside_tree():
		platziere()

func _bild(pfad: String) -> Texture2D:
	for p in [pfad, ROBOTER_BILD]:
		if ResourceLoader.exists(p):
			return load(p)
	return null

# Nur der Kopf mit Antenne, damit das Gesicht im runden Knopf gross genug ist
func _kopf(pfad: String) -> Texture2D:
	var t := _bild(pfad)
	if t == null:
		return null
	var a := AtlasTexture.new()
	a.atlas = t
	a.region = Rect2(t.get_width() * 0.14, t.get_height() * 0.02, t.get_width() * 0.72, t.get_height() * 0.72)
	return a

func aktiv() -> void:
	_leerlauf = 0.0

var _pruef := 0.0

func _process(delta: float) -> void:
	_pruef += delta
	if _pruef >= 1.0:
		_pruef = 0.0
		_veraltetes_weg()
	_leerlauf += delta
	if _leerlauf >= LEERLAUF_SEKUNDEN:
		_leerlauf = 0.0
		if _nachricht == "":
			sage("leerlauf")

func _ctx() -> Dictionary:
	if kontext_cb.is_valid():
		var c = kontext_cb.call()
		if c is Dictionary:
			return c
	return {}

func _fuelle(t: String, werte: Dictionary) -> String:
	for k in werte.keys():
		t = t.replace("{%s}" % k, str(werte[k]))
	return t

# Anlass melden. Offline-Text erscheint sofort, die Server-Antwort ersetzt ihn, wenn sie kommt.
func sage(anlass: String, werte: Dictionary = {}) -> void:
	var c := _ctx()
	var nr: int = clampi(int(c.get("auftrag", {}).get("nr", 1)) - 1, 0, AUFTRAEGE.size() - 1)
	if anlass == "auftrag_fertig":
		nr = clampi(int(werte.get("nr", nr + 1)) - 1, 0, AUFTRAEGE.size() - 1)
	var w := werte.duplicate()
	w["lob"] = AUFTRAEGE[nr][2]
	w["hinweis"] = String(c.get("plan", "")) if String(c.get("plan", "")) != "" else AUFTRAEGE[nr][1]
	if anlass == "auftrag_neu":
		var neu: String = AUFTRAEGE[nr][0] + " " + AUFTRAEGE[nr][1]
		if String(c.get("plan", "")) != "":   # spaeter fuehrt der Spielplan, nicht der alte Auftrag
			neu = String(c["plan"])
		if _lob != "":   # Auftrag gerade geschafft: erst jubeln, dann der naechste
			zeige(_lob + "\n\nWeiter geht es: " + neu, ROBOTER_FREUT)
			_lob = ""
		else:
			zeige(neu)
	else:
		var offline: String = _fuelle(String(TEXTE.get(anlass, "")), w)
		if offline != "":
			zeige(offline, ROBOTER_FREUT if anlass in ["auftrag_fertig", "erfindung_fertig"] else ROBOTER_NEU)
		if anlass == "auftrag_fertig":
			_lob = offline
	_server(_fuelle(String(PROMPTS.get(anlass, "")), w), anlass != "start" and anlass != "auftrag_neu")

func _on_frage(t: String) -> void:
	t = t.strip_edges()
	if t == "":
		return
	_frage.text = ""
	_frage_nr += 1
	_leerlauf = 0.0
	# Antwort aus dem Spielwissen kommt sofort; die vom Server ersetzt sie, wenn sie da ist
	var offline: String = Stadt.t(wissen.antwort(t)) if wissen != null else "Das weiß ich leider nicht, Max."
	_blase("„%s“\n\n%s" % [t, offline], ROBOTER_DENKT if NetworkManager.access_token != "" else ROBOTER_BILD)
	_server(t, true, true, offline)
	_frage.grab_focus.call_deferred()   # gleich weiterfragen

func _server(prompt: String, gedrosselt: bool, direkt: bool = false, spielwissen: String = "") -> void:
	if prompt == "" or NetworkManager.access_token == "":
		return
	var jetzt := Time.get_ticks_msec()
	if gedrosselt and jetzt - _letzte_anfrage_ms < SERVER_PAUSE_MS:
		return
	_letzte_anfrage_ms = jetzt
	var nr := _frage_nr
	var c := _ctx()
	if spielwissen != "":
		c["spielwissen"] = spielwissen
	KIManager.ask_ki(c, prompt, func(reply: String):
		if direkt:
			if nr == _frage_nr and _box.visible:
				_blase(reply)
		else:
			zeige(reply, _gesicht if _nachricht != "" else ROBOTER_NEU))

# Nachricht der K.I.: wird nicht aufgedraengt, der Roboter wackelt, bis Max fragt
# Wichtige Meldung mit Knopf: Sie bleibt, bis Max sie liest, neue Meldungen warten dahinter
var _wichtig: Array = []   # [Text auf dem Knopf, was er tut]
var _danach: Array = []    # die letzte Meldung, die warten musste
var _tat_knopf := false
var _gilt := Callable()     # sagt, ob die wartende Meldung noch stimmt

# Nach zeige() oder wichtig(): Die Meldung verschwindet von selbst, sobald die Bedingung nicht mehr stimmt
# (Meldung des Nutzers 1.1.2027: K.I. meldete Probleme, die schon geloest waren)
func nur_solange(bedingung: Callable) -> void:
	if not _danach.is_empty() and _danach[3] == null:
		_danach[3] = bedingung
	else:
		_gilt = bedingung

func _veraltetes_weg() -> void:
	if not _danach.is_empty() and _danach[3] is Callable and (_danach[3] as Callable).is_valid() and not (_danach[3] as Callable).call():
		_danach = []
	if _nachricht != "" and _gilt.is_valid() and not _gilt.call():
		_gilt = Callable()
		_loesche()

func _loesche() -> void:
	_nachricht = ""
	_wichtig = []
	_quiz = []
	_aussehen(false)
	_naechste()

func _naechste() -> void:
	if _danach.is_empty():
		return
	var d: Array = _danach
	_danach = []
	zeige(d[0], d[1], d[2])
	if d[3] is Callable:
		_gilt = d[3]

func wichtig(t: String, knopf: String, tat: Callable) -> void:
	_wichtig = []
	zeige(t)
	_wichtig = [knopf, tat]

# Die gerade gezeigte Meldung bekommt einen Knopf
func knopf_dazu(knopf: String, tat: Callable) -> void:
	if _nachricht != "" and _wichtig.is_empty():
		_wichtig = [knopf, tat]

# Eine Meldung, die nicht mehr stimmt, verschwindet ungelesen
func vergiss(teil: String) -> void:
	if not _danach.is_empty() and teil in str(_danach[0]):
		_danach = []
	if teil in _nachricht and not _box.visible:
		_loesche()

func aufmachen() -> void:
	if _nachricht != "":
		_knopf_klick()

func _tat_zeigen(w: Array) -> void:
	var b := Button.new()
	b.text = w[0]
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 16)
	for n in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(n, _kasten(Color(0.16, 0.45, 0.34) if n == "hover" else Color(0.11, 0.37, 0.31), Color(0.07, 0.25, 0.2), 8))
	b.pressed.connect(func():
		Stimme.stopp()
		_tat_knopf = false
		_blase_zu()
		(w[1] as Callable).call())
	_antworten.add_child(b)
	_antworten.visible = true
	_tat_knopf = true
	platziere.call_deferred()

func zeige(t: String, gesicht: String = ROBOTER_NEU, quiz: Array = []) -> void:
	if not _wichtig.is_empty() and _nachricht != "":
		_danach = [t, gesicht, quiz, null]
		return
	_gilt = Callable()
	_nachricht = Stadt.t(t)
	_quiz = quiz
	_gesicht = gesicht
	_aussehen(true)

func _knopf_klick() -> void:
	if _box.visible and _nachricht == "":
		Stimme.stopp()
		_frage.text = ""
		_blase_zu()
		return
	_veraltetes_weg()
	var t := _nachricht
	var hatte_nachricht: bool = t != ""   # gelbe Meldung: nur lesen; fragen geht, wenn keine Meldung wartet (Wunsch des Nutzers)
	var gesicht: String = _gesicht if t != "" else ROBOTER_BILD
	if t == "":
		var c := _ctx()
		var nr: int = clampi(int(c.get("auftrag", {}).get("nr", 1)) - 1, 0, AUFTRAEGE.size() - 1)
		t = "Dein Auftrag: " + String(c.get("auftrag", {}).get("text", "")) + "\n\n" + AUFTRAEGE[nr][0] + " Tipp: " + AUFTRAEGE[nr][1]
		if String(c.get("plan", "")) != "":
			t = String(c["plan"])
		hilfe_angefragt.emit()
	_nachricht = ""
	_aussehen(false)
	if not _quiz.is_empty():
		var q := _quiz
		_quiz = []
		frag_quiz(q, t, gesicht)
		return
	_blase(t, gesicht)
	if not _wichtig.is_empty():
		var w: Array = _wichtig
		_wichtig = []
		_tat_zeigen(w)
		_naechste()
	_frage.visible = not hatte_nachricht
	if _frage.visible:
		_frage.grab_focus()

# Quizfrage mit Antwort-Knoepfen. Die Blase bleibt offen, bis Max antwortet oder sie schliesst.
func frag_quiz(q: Array, davor: String = "", gesicht: String = ROBOTER_NEU) -> void:
	_frage_nr += 1   # eine spaete Server-Antwort soll die Frage nicht ersetzen
	_frage.text = ""
	_frage.visible = false
	_blase((davor + "\n\n" if davor != "" else "") + "❓ " + String(q[1]), gesicht)
	if _tw != null:
		_tw.kill()
	for a in q[2]:
		var b := Button.new()
		b.text = a[0]
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 16)
		for n in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(n, _kasten(Color(0.16, 0.45, 0.34) if n == "hover" else Color(0.11, 0.37, 0.31), Color(0.07, 0.25, 0.2), 8))
		b.pressed.connect(_quiz_klick.bind(q, a, b))
		_antworten.add_child(b)
	_antworten.visible = true
	platziere.call_deferred()

func _quiz_klick(q: Array, a: Array, b: Button) -> void:
	_leerlauf = 0.0
	var t: String = quiz_cb.call(int(q[0]), bool(a[1]))
	if a[1]:
		_blase(t, ROBOTER_FREUT)
	else:
		b.disabled = true
		_text.text = "%s\n\n❓ %s" % [t, q[1]]
		Stimme.sprich(t)
		platziere.call_deferred()

func _antippen() -> void:
	if _antworten.visible and not _tat_knopf:   # offene Quizfrage nicht wegtippen
		return
	Stimme.stopp()
	_blase_zu()

func _blase_zu() -> void:
	if _frage.visible and _frage.text != "":   # Max tippt gerade
		_blase_zeit()
		return
	_box.visible = false
	_frage.visible = false

func _blase(t: String, gesicht: String = ROBOTER_BILD) -> void:
	for c in _antworten.get_children():
		_antworten.remove_child(c)
		c.queue_free()
	_antworten.visible = false
	_tat_knopf = false
	_text.text = t
	Stimme.sprich(t)
	if _blase_bild != null:
		_blase_bild.texture = _bild(gesicht)
	_box.visible = true
	blase_auf.emit()
	_box.modulate.a = 1.0
	_blase_zeit()
	platziere()
	platziere.call_deferred()

func _blase_zeit() -> void:
	if _tw != null:
		_tw.kill()
	_tw = create_tween()
	_tw.tween_interval(ANZEIGE_SEKUNDEN + 10.0)
	_tw.tween_callback(_blase_zu)
