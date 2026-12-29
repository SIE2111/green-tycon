extends RefCounted

const Stadt = preload("res://scripts/Stadt.gd")# K.I. erklaert beim ersten Start, worum es geht: die drei Kennzahlen, Wasser und Strom, die Jahrzehnt-Ziele, der erste Schritt.
# Solange das Fenster offen ist, steht die Zeit. Spaeter wieder zu sehen ueber die Einstellungen.

const Stimme = preload("res://scripts/Stimme.gd")
const DUNKEL := Color(0.15, 0.2, 0.1)
const GRUEN := Color(0.1, 0.4, 0.2)
const BREIT := 700.0

var map
var ebene: CanvasLayer = null
var seite := 0
var _fertig := Callable()   # danach, z. B. der erste Auftrag

func _init(karte = null) -> void:
	map = karte

func offen() -> bool:
	return ebene != null

func zeige(danach: Callable = Callable()) -> void:
	if offen():
		return
	_fertig = danach
	seite = 0
	ebene = CanvasLayer.new()
	ebene.layer = 60
	map.add_child(ebene)
	_bauen()

func zu() -> void:
	if not offen():
		return
	Stimme.stopp()
	ebene.queue_free()
	ebene = null
	map._ki_gesagt["einfuehrung"] = true
	if _fertig.is_valid():
		_fertig.call()

func _seiten() -> Array:
	var k = map.klima
	return [
		["Hallo Max, ich bin K.I.!", "Willkommen in Smogville! Hier rauchen die Schornsteine, und der Fluss ist schmutzig. Wir beide machen daraus eine grüne Stadt. Unser großes Ziel: Im Jahr 2040 macht die Stadt kein CO2 mehr.", []],
		["Drei Dinge müssen runter", "Diese drei Zahlen siehst du immer unten in der Leiste.", [
			["🌍", "CO2", k.menge_text("co2"), "Ein Gas, das die Erde aufheizt. Es entsteht, wenn Kohle, Öl und Gas verbrennen."],
			["😷", "Feinstaub", k.menge_text("staub"), "Winzige Körnchen aus Rauch und Abgasen. Sie machen die Lunge krank."],
			["🗑️", "Restmüll", k.menge_text("muell"), "Müll, den niemand wiederverwertet. So viel macht jeder Einwohner im Jahr."]]],
		["Gut zu wissen", "Ein Filter im Schornstein hält den Feinstaub fest. Das CO2 geht aber hindurch! Dagegen hilft: alte Werke umbauen und Strom aus Sonne und Wind machen.\n\nUnd zwei Dinge müssen rauf:", [
			["💧", "Sauberes Wasser", "%d %%" % int(k.wert("wasser")), "Eine Kläranlage macht das Abwasser wieder sauber."],
			["⚡", "Sauberer Strom", "%d %%" % int(k.wert("strom")), "Strom aus Sonne, Wind und Wasser statt aus Kohle."]]],
		["Jedes Jahrzehnt hat ein Ziel", "Das nächste Jahrzehnt beginnt erst, wenn du alle Ziele geschafft hast. Bei schmutziger Luft ziehen Leute weg, also handle gleich. Die Stadt muss auch wachsen: mehr Einwohner, Zufriedenheit, Bauwerke und Erfindungen (siehe Übersicht). Jeder Tag, den du schneller bist als zehn Jahre, bringt einen Punkt, jeder Tag länger kostet einen. Deine Umweltziele für die %der:" % map.ziel.dek(),
			map.ziel.umweltziele().map(func(z): return [map.ziel.name_von(z[0]).get_slice(" ", 0), map.ziel.name_von(z[0]).get_slice(" ", 1) if z[0] != "strom" else "Sauberer Strom", map.ziel.ziel_text(z), "✔ geschafft" if map.ziel.geschafft(z) else "Jetzt: " + map.ziel.wert_jetzt(z[0])])],
		["AI-Coins ⚡", "Mit AI-Coins geht alles schneller. Du startest mit %d Stück. Wie viele du hast, zeigt der runde Knopf ⚡ oben rechts. Tipp darauf, um sie zu benutzen. Sie kosten kein echtes Geld." % map.aicoins.START, [
			["🏆", "Verdienen", "+%d bis +3" % map.klima.QUIZ_COINS, "Quizfrage gleich richtig: %d. Auftrag vom Brett 📋: bis zu 3." % map.klima.QUIZ_COINS],
			["🚧", "Sofort fertig", "ab 1 Coin", "Bauen, Lernen, Erfinden: 1 Coin für je %d Tage, die noch fehlen." % int(map.aicoins.TAGE_JE_COIN)],
			["⏩", "Jahr überspringen", "%d Coins" % map.aicoins.SPRUNG, "Tipp auf die Uhr oben rechts."],
			["💶", "In Spielgeld tauschen", "%d Coins = %s €" % [map.aicoins.TAUSCH[1][0], map.projekte.punkte(map.aicoins.geld_fuer(map.aicoins.TAUSCH[1][0]))], "Damit baust und kaufst du im Spiel."]]],
		["Am Handy und im Web", "Du kannst Green Tycoon in der App am Handy spielen und auch im Web, also im Browser am Computer.\n\nDen Link zum Spiel kannst du dir direkt an deine E-Mail-Adresse schicken: Öffne die Einstellungen, gib deine Adresse ein und tippe auf „Link schicken“.", [
			["📱", "App", "Green Tycoon", "Für unterwegs am Handy."],
			["💻", "Web", map.SPIEL_LINK.trim_prefix("https://").trim_suffix("/"), "Im Browser, ohne etwas zu installieren."]]],
		["So geht es los", "Erfinde etwas, verkauf es und bau damit die Stadt um. Ich sage dir immer, was als Nächstes dran ist.", [
			["📋", "Übersicht", "", "Hier siehst du deine Ziele. Ein Klick darauf zeigt dir, was hilft."],
			["💡", "Erfinden", "", "Saubere Technik entwickeln und damit Geld verdienen."],
			["🤖", "K.I.", "", "Ich sitze oben rechts. Frag mich, wenn du etwas nicht verstehst!"]]],
	]

func _bauen() -> void:
	for c in ebene.get_children():
		c.queue_free()
	var p = map.projekte
	var alle: Array = _seiten()
	var s: Array = alle[seite]
	var vorlesen: String = "%s. %s" % [map.tr(s[0]), map.tr(s[1])]
	for k in s[2]:   # die Kaertchen mit ihrer Erklaerung
		vorlesen += " %s: %s" % [map.tr(k[1]), map.tr(k[3])]
	Stimme.sprich(vorlesen)
	var dunkler := ColorRect.new()   # faengt auch alle Klicks auf die Karte ab
	dunkler.color = Color(0, 0, 0, 0.55)
	dunkler.set_anchors_preset(Control.PRESET_FULL_RECT)
	ebene.add_child(dunkler)
	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	mitte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ebene.add_child(mitte)
	var kasten := PanelContainer.new()
	kasten.add_theme_stylebox_override("panel", p._kasten(Color(0.97, 0.94, 0.83), 20, Color(0.3, 0.55, 0.25), 5))
	mitte.add_child(kasten)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.custom_minimum_size = Vector2(BREIT, 440)   # immer gleich hoch, damit die Knoepfe nicht springen
	kasten.add_child(v)

	var oben := HBoxContainer.new()
	oben.add_theme_constant_override("separation", 18)
	v.add_child(oben)
	var bild := TextureRect.new()
	bild.texture = load("res://assets/ki_roboter_freut.png" if seite in [0, alle.size() - 1] else "res://assets/ki_roboter.png")
	bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bild.custom_minimum_size = Vector2(250, 300) if seite == 0 else Vector2(110, 110)
	oben.add_child(bild)
	var tx := VBoxContainer.new()
	tx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tx.alignment = BoxContainer.ALIGNMENT_CENTER
	oben.add_child(tx)
	tx.add_child(_absatz(s[0], 26, GRUEN))
	tx.add_child(_absatz(s[1], 21 if seite == 0 else 18, DUNKEL))
	if seite == 0:
		tx.add_child(_absatz("Wie soll deine Stadt heißen?", 18, GRUEN))
		var feld := LineEdit.new()
		feld.text = Stadt.name_der_stadt()
		feld.max_length = 20
		feld.custom_minimum_size = Vector2(0, 44)
		feld.add_theme_font_size_override("font_size", 20)
		feld.focus_entered.connect(feld.select_all, CONNECT_DEFERRED)
		feld.text_changed.connect(Stadt.setze)
		tx.add_child(feld)
		var sprache := _knopf("🌐 English" if not Sprache.an else "🌐 Deutsch", func():
			Sprache.waehle(not Sprache.an)
			_bauen())
		tx.add_child(sprache)

	if not s[2].is_empty():
		var reihe := HBoxContainer.new()
		reihe.add_theme_constant_override("separation", 10)
		v.add_child(reihe)
		for k in s[2]:
			reihe.add_child(_kaertchen(k))

	var luft := Control.new()
	luft.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(luft)
	var unten := HBoxContainer.new()
	unten.add_theme_constant_override("separation", 10)
	v.add_child(unten)
	if seite > 0:
		unten.add_child(_knopf("Zurück", func(): _blaettern(-1)))
	else:
		unten.add_child(_knopf("Überspringen", zu))
	var zahl: Label = p._text("%d von %d" % [seite + 1, alle.size()], 16, DUNKEL.lightened(0.25))
	zahl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	zahl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	unten.add_child(zahl)
	if seite < alle.size() - 1:
		unten.add_child(_knopf("Weiter", func(): _blaettern(1)))
	else:
		unten.add_child(_knopf("Los geht's!", zu))

func _blaettern(n: int) -> void:
	seite += n
	_bauen()

func _absatz(text: String, groesse: int, farbe: Color) -> Label:
	text = Stadt.t(text)
	var l: Label = map.projekte._text(text, groesse, farbe)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

# [Emoji, Name, Wert, Erklaerung]
func _kaertchen(k: Array) -> Control:
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.size_flags_stretch_ratio = 1.0
	pc.add_theme_stylebox_override("panel", map.projekte._kasten(Color(1, 1, 1, 0.75), 12, Color(0.3, 0.55, 0.25, 0.5), 2))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	pc.add_child(v)
	for t in [[k[0], 34, DUNKEL], [k[1], 18, DUNKEL], [k[2], 20, GRUEN], [k[3], 15, DUNKEL]]:
		if t[0] != "":
			var l := _absatz(t[0], t[1], t[2])
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			v.add_child(l)
	return pc

func _knopf(text: String, tut: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(150, 46)
	b.add_theme_font_size_override("font_size", 18)
	var vor: bool = text in ["Weiter", "Los geht's!"]
	for art in ["normal", "hover", "pressed"]:
		var f: Color = Color(0.2, 0.55, 0.28) if vor else Color(0.86, 0.82, 0.68)
		b.add_theme_stylebox_override(art, map.projekte._kasten(f.lightened(0.12) if art == "hover" else f, 8))
	for art in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(art, Color.WHITE if vor else DUNKEL)
	b.pressed.connect(tut)
	return b
