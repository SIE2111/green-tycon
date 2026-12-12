extends Control
# K.I.-Gehilfe: Sprechblase mit Roboter, spricht bei Anlaessen von selbst und beantwortet Fragen.
# Ohne Server-Verbindung benutzt er die Texte unten (siehe docs/ki_gehilfe.md).

const ROBOTER_BILD := "res://assets/ki_roboter.png"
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
	"erfindung_fertig": "Du hast {produkt} erfunden, Max! Jetzt kannst du es nutzen oder verkaufen.",
	"geld_knapp": "Das Geld wird knapp, Max. Warte auf das Jahreseinkommen und gib bis dahin nichts aus.",
	"bau_jetzt": "Jetzt ist es Zeit, Max: {gebaeude} kannst du bauen! Die Erfindung hat einen Abnehmer. Karte „Bauen“. {platz}",
	"halle_bauen": "Max, für den Windkanal brauchst du mehr Platz als im Labor. Bau die Forschungshalle (Karte „Bauen“, Grundstück 4x4). Danach stellst du Mitarbeiter ein.",
	"halle_personal": "Die Forschungshalle steht! Der Windkanal läuft aber nur mit mindestens einem Mitarbeiter. Karte „Bauen“, dann Stellenanzeige.",
	"smog_hoch": "Puh, die Luft in Smogville ist richtig schlecht. Saubere Anlagen und Modernisieren helfen dagegen.",
	"jahr_neu": "",
	"leerlauf": "Tipp: {hinweis}",
}
# Die sieben Auftraege: Erklaerung, Hinweis, Lob
const AUFTRAEGE := [
	["Ein Erfinder braucht eine Werkstatt, Max. Das Labor ist deine, der Lötkolben dein erstes Werkzeug.", "Karte „Labor“ für 400 Euro, dann „Shop“ für den Lötkolben.", "Deine erste Erfindung leuchtet. Smogville bekommt Licht ohne Kohle!"],
	["Wer bauen will, braucht Land. Das Brachland am Ostufer ist günstig.", "Spare 8.000 Euro, dann Karte „Kaufen“.", "Das Land gehört dir. Jetzt kann etwas Gutes darauf wachsen."],
	["Ein Recyclinghof macht aus Müll neue Rohstoffe und spart CO2.", "Karte „Bauen“, dann Recyclinghof, er kostet 5.000 Euro.", "Der erste saubere Betrieb steht, Max!"],
	["In der Uni erfindest du große Dinge, nicht nur Kleinkram.", "7.000 Euro, dann auf das rote Backsteingebäude klicken.", "Die Uni gehört dir, jetzt wird groß geforscht."],
	["Große Produkte wie das Windrad brauchen die Uni und die richtigen Skills.", "Karte „Erfinden“ in der Uni öffnen, ab 1985 gibt es das Windrad.", "Das erste große Produkt ist fertig!"],
	["Die Fabrik pustet am meisten Dreck in die Luft. Wir bauen sie um.", "Erst kaufen, dann „Umbauen (sauber machen)“.", "Aus Schornsteinen werden Solardächer. Smogville atmet auf!"],
	["Das ist unser großes Ziel: eine Stadt ohne Klimagas.", "Bau saubere Anlagen und modernisiere alte Gebäude.", "Null CO2. Greenest City of the Century!"],
]
const PROMPTS := {
	"start": "Begrüße Max kurz und gib ihm den ersten Auftrag.",
	"auftrag_neu": "Gib Max den neuen Auftrag in eigenen Worten und erkläre den ersten Schritt.",
	"auftrag_fertig": "Lobe Max für den erfüllten Auftrag und sag, worauf er sich jetzt freuen kann.",
	"gebaut": "Max hat {gebaeude} gebaut. Erkläre in 2 Sätzen, was es für die Umwelt bringt.",
	"modernisiert": "Max hat {gebaeude} auf Stufe {n} modernisiert. Sag, was sich verbessert hat.",
	"erfindung_fertig": "Max hat {produkt} erfunden. Erkläre kurz, wofür man es braucht.",
	"geld_knapp": "Max hat kaum noch Geld. Gib einen Spartipp, der im Spiel geht.",
	"bau_jetzt": "Sag Max kurz, dass er {gebaeude} jetzt bauen soll und warum es sich lohnt.",
	"halle_bauen": "Sag Max, dass er die Forschungshalle bauen soll, weil der Windkanal ein eigenes Gebäude braucht.",
	"halle_personal": "Sag Max, dass er in der Forschungshalle Mitarbeiter einstellen muss.",
	"smog_hoch": "Die Luft ist sehr schlecht. Sag Max kurz, was er dagegen tun kann.",
	"jahr_neu": "Berichte in 2 Sätzen, was in {jahr} neu möglich ist.",
	"leerlauf": "Gib einen freundlichen kleinen Tipp, was Max als Nächstes tun könnte.",
}

signal hilfe_angefragt

var kontext_cb: Callable = Callable()
var _nachricht := ""
var _knopf: Button
var _blink: Tween   # liefert das Kontext-Dictionary
var _text: Label
var _box: PanelContainer
var _frage: LineEdit
var _leerlauf := 0.0
var _letzte_anfrage_ms := -100000
var _tw: Tween
var _auftrag_nr := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 57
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
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_box.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	if ResourceLoader.exists(ROBOTER_BILD):
		var tr := TextureRect.new()
		tr.texture = load(ROBOTER_BILD)
		tr.custom_minimum_size = Vector2(72, 72)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		h.add_child(tr)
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
	_frage = LineEdit.new()
	_frage.placeholder_text = "Deine Frage an die K.I. ..."
	_frage.visible = false
	_frage.text_submitted.connect(_on_frage)
	v.add_child(_frage)
	_box.visible = false
	_knopf = Button.new()
	_knopf.text = "🤖 Frag K.I."
	_knopf.focus_mode = Control.FOCUS_NONE
	_knopf.add_theme_font_size_override("font_size", 18)
	_knopf.custom_minimum_size = Vector2(150, 44)
	_knopf.pressed.connect(_knopf_klick)
	add_child(_knopf)
	set_process(true)

func platziere(unten_frei: float) -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_knopf.reset_size()
	_knopf.position = Vector2(16.0, maxf(8.0, vp.y - unten_frei - _knopf.size.y - 8.0))
	_box.reset_size()
	_box.position = Vector2(16.0, maxf(8.0, _knopf.position.y - _box.size.y - 6.0))

func aktiv() -> void:
	_leerlauf = 0.0

func _process(delta: float) -> void:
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
	w["hinweis"] = AUFTRAEGE[nr][1]
	if anlass == "auftrag_neu":
		zeige(AUFTRAEGE[nr][0] + " " + AUFTRAEGE[nr][1])
	else:
		var offline: String = _fuelle(String(TEXTE.get(anlass, "")), w)
		if offline != "":
			zeige(offline)
	_server(_fuelle(String(PROMPTS.get(anlass, "")), w), anlass != "start" and anlass != "auftrag_neu")

func _on_frage(t: String) -> void:
	t = t.strip_edges()
	if t == "":
		return
	_frage.text = ""
	_frage.visible = false
	var c := _ctx()
	var nr: int = clampi(int(c.get("auftrag", {}).get("nr", 1)) - 1, 0, AUFTRAEGE.size() - 1)
	_blase("Hmm, ich überlege ... Tipp bis dahin: " + AUFTRAEGE[nr][1])
	_server(t, true, true)

func _server(prompt: String, gedrosselt: bool, direkt: bool = false) -> void:
	if prompt == "" or NetworkManager.access_token == "":
		return
	var jetzt := Time.get_ticks_msec()
	if gedrosselt and jetzt - _letzte_anfrage_ms < SERVER_PAUSE_MS:
		return
	_letzte_anfrage_ms = jetzt
	KIManager.ask_ki(_ctx(), prompt, func(reply: String):
		if direkt:
			_blase(reply)
		else:
			zeige(reply))

# Nachricht der K.I.: wird nicht aufgedraengt, der Knopf blinkt, bis Max fragt
func zeige(t: String) -> void:
	_nachricht = t
	_knopf.text = "🤖 K.I. hat was! ❗"
	if _blink != null:
		_blink.kill()
	_blink = create_tween().set_loops()
	_blink.tween_property(_knopf, "modulate", Color(1.5, 1.4, 0.8), 0.5)
	_blink.tween_property(_knopf, "modulate", Color(1, 1, 1), 0.5)

func _knopf_klick() -> void:
	if _box.visible and _nachricht == "":
		_blase_zu()
		return
	var t := _nachricht
	if t == "":
		var c := _ctx()
		var nr: int = clampi(int(c.get("auftrag", {}).get("nr", 1)) - 1, 0, AUFTRAEGE.size() - 1)
		t = "Dein Auftrag: " + String(c.get("auftrag", {}).get("text", "")) + "\n\n" + AUFTRAEGE[nr][0] + " Tipp: " + AUFTRAEGE[nr][1]
		hilfe_angefragt.emit()
	_nachricht = ""
	if _blink != null:
		_blink.kill()
	_knopf.modulate = Color(1, 1, 1)
	_knopf.text = "🤖 Frag K.I."
	_blase(t)
	_frage.visible = true
	_frage.grab_focus()

func _blase_zu() -> void:
	_box.visible = false
	_frage.visible = false

func _blase(t: String) -> void:
	_text.text = t
	_box.visible = true
	_box.modulate.a = 1.0
	if _tw != null:
		_tw.kill()
	_tw = create_tween()
	_tw.tween_interval(ANZEIGE_SEKUNDEN + 10.0)
	_tw.tween_callback(_blase_zu)
	platziere(float(get_meta("unten_frei", 0.0)))
	call_deferred("platziere", float(get_meta("unten_frei", 0.0)))
