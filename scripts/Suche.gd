extends RefCounted
# Suche nach Gebaeuden (Wunsch des Nutzers): auf der Karte (Knopf "Suchen" oben links)
# und im Bauen-Fenster. Gefunden wird ueber den Namen und ueber andere Woerter dafuer.

const WOERTER := {
	"kraftwerk": "kohlekraftwerk kohle strom energiepark", "grosskraftwerk": "kohlekraftwerk kohle strom speicherpark",
	"unipark": "park café cafe pavillon eis bank bäume", "altschule": "schule kinder alt lernen",
	"feuerwehr": "feuer löschen brand", "rettung": "krankenwagen notarzt sanitäter", "krankenhaus": "spital klinik arzt krank", "apotheke": "medikamente medizin tabletten arznei krank", "arzt": "doktor ordination praxis krank", "polizei": "wache polizist",
	"kindergarten": "kinder kiga kita spielen", "schule": "kinder lernen lehrer klasse", "bankhaus": "bank geld sparkasse", "supermarkt": "einkaufen lebensmittel laden geschäft",
	"muelltrennung": "mülltrennanlage sortieranlage müll trennen recycling",
	"talstation": "seilbahn gondel berg lift alm wandern",
	"badeanstalt": "baden badesee see schwimmen strand sommer", "bauernhof": "bauer hof kuh kühe milch landwirt traktor stall", "weingarten": "wein trauben reben winzer feld acker", "hopfenfeld": "hopfen bier brauerei feld acker", "weingut": "wein trauben saft winzer keller presse", "brauerei": "bier hopfen limonade pfand flasche brauen", "punkthochhaus": "hochhaus wohnung turm", "terrassenhaus": "hochhaus wohnung terrasse balkon", "ziegelhochhaus": "hochhaus wohnung backstein", "solarhochhaus": "hochhaus wohnung solar photovoltaik", "passivhochhaus": "hochhaus wohnung passivhaus dämmung", "zwillingsturm": "hochhaus wohnung garten brücke", "sendeturm": "fernsehturm funkturm aussicht plattform antenne turm", "musikcafe": "bar café musik jugend saft lokal", "tanzlokal": "bar disco disko tanzen party jugend musik lokal", "oekoclub": "bar disco disko club tanzen party jugend strom musik", "biohof": "bauer hof kuh kühe milch landwirt bio",
	"getreidefeld": "getreide weizen korn acker feld bauer brot", "kartoffelacker": "kartoffel erdapfel acker feld bauer", "kleefeld": "klee acker feld dünger bienen", "bluehwiese": "blumen wiese bienen insekten blühen", "sonnenblumen": "sonnenblume öl acker feld", "heckenacker": "hecke acker feld erosion vögel", "sender": "sender radio antenne funk warnung smog wetter berg mast",
	"almhuette": "alm berg hütte urlaub wandern", "almstall": "alm berg kuh kühe weide stall", "almjause": "alm berg jause käse milch essen", "almsolar": "alm berg hütte solar sonne", "burg": "berg schloss ritter", "bauplatz_berg": "berg wind kuppe", "bauplatz_alm": "berg alm wiese",
	"anlegestelle": "boot boote schiff steg hafen fähre fluss ausflug solarschiff", "fischzucht": "fische teich karpfen forelle angeln", "dachgartenblock": "wohnung wohnen wohnblock dachgarten gründach garten miete", "radwerkstatt": "rad fahrrad reparieren reparatur", "schrebergarten": "garten kleingarten gemüse schreber", "baeckerei": "brot bäcker bäckerei einkaufen", "milchhof": "milch pfand flasche mehrweg", "flohmarkt": "gebraucht trödel tauschen second hand", "zisterne": "regen wasser zisterne speicher", "busbahnhof": "bus verkehr haltestelle busse", "froschteich": "teich frosch natur tiere biotop", "luftmess": "luft messen smog feinstaub messstation", "energieberatung": "heizen sparen dämmen beratung energie",
	"forschungshalle": "labor forschung windkanal erfinden mitarbeiter", "maxlabor": "labor forschung erfinden",
	"altstadt_r": "labor frau huber", "uni": "studium universität kurse lernen",
	"maxhaus": "haus wohnzimmer zuhause", "maxvilla": "haus villa geheimlabor zuhause", "bude": "haus zimmer zuhause",
	"gewerbe": "werkstatt meister hans", "fabrik": "brachvogel produzieren", "rathaus": "bürgermeister lindner",
	"saegewerk": "holz säge brett holzplatz sepp", "giesserei": "stahl metall", "glashuette": "glas", "zementwerk": "zement beton",
	"verkaufsladen": "laden geschäft verkaufen lager", "radladen": "fahrrad rad geschäft laden e-bike händler", "autohaus": "auto autos händler geschäft salon hybrid e-auto", "eautowerk": "hybrid e-auto fabrik werk bus fahrzeug", "handelsfirma": "marco import export handel", "montagewerk": "produzieren montagewerk elektro filter bauen", "technikwerk": "produzieren mechanik kunststoff motor", "lagerhalle": "lager vorrat", "lager_gross": "lager vorrat", "zentrallager": "lager vorrat roboter hochregal", "montage_klein": "produzieren montage filter bauen",
	"kleinwasser": "fluss wasserkraft turbine strom", "flusskraft": "fluss wasserkraft turbine strom",
	"laden": "shop einkaufen", "bahnhof": "zug bahn strom",
}
const MAX_TREFFER := 8

var map                          # BuildingMap
var fenster: Control = null      # das kleine Suchfenster auf der Karte

func _init(karte = null) -> void:
	map = karte

static func passt(wort: String, texte: Array) -> bool:
	var w: String = wort.strip_edges().to_lower()
	return w != "" and texte.any(func(t): return w in String(t).to_lower() or Sprache.an and w in Sprache.englisch(String(t)).to_lower())

func _woerter(typ: String, id: String = "") -> String:
	var s: String = String(WOERTER.get(typ, "")) + " " + String(WOERTER.get(id, ""))
	if map.WOHNPLAETZE.has(typ):
		s += " wohnen wohnung wohnhaus wohnblock"
	if Sprache.an:
		for t in [WOERTER.get(typ, ""), WOERTER.get(id, ""), " wohnen wohnung wohnhaus wohnblock" if map.WOHNPLAETZE.has(typ) else ""]:
			s += " " + Sprache.englisch(String(t))
	return s

# Gebaeude-Arten, die man bis zum jetzigen Jahrzehnt bauen kann und die zum Wort passen
func typen(wort: String) -> Array:
	var jetzt: int = map._decade(map._year())
	var l: Array = map.BauKatalogScript.NUTZEN.keys().filter(func(t):
		return map.NEW_BUILDINGS.has(t) and map._decade(int(map.BUILD_YEAR.get(t, 1980))) <= jetzt and passt(wort, [map.NEW_BUILDINGS[t][0], _woerter(t)]))
	l.sort_custom(func(a, b): return String(map.NEW_BUILDINGS[a][0]) < String(map.NEW_BUILDINGS[b][0]))
	return l

# Gebaeude, die schon auf der Karte stehen; Max' eigene zuerst, je Art nur eines mit Anzahl: [id, Name]
func orte(wort: String) -> Array:
	var je: Dictionary = {}
	for o in map.objs:
		var t: String = String(o["type"])
		if t in ["leer", "abriss"]:
			continue
		var typ: String = String(o.get("bau_t", t)) if t == "baustelle" else t
		var nm: String = String(map.NEW_BUILDINGS[typ][0]) if map.NEW_BUILDINGS.has(typ) else String(o["name"])
		if not passt(wort, [nm, o["name"], _woerter(typ, String(o["id"]))]):
			continue
		if not je.has(nm):
			je[nm] = {"id": o["id"], "n": 0, "mein": o["owner"] == "player"}
		je[nm]["n"] += 1
	var namen: Array = je.keys()
	namen.sort_custom(func(a, b): return int(je[a]["mein"]) > int(je[b]["mein"]))
	return namen.map(func(nm): return [je[nm]["id"], nm if je[nm]["n"] == 1 else "%s (%d×)" % [nm, je[nm]["n"]]])

func zu() -> void:
	if fenster != null:
		fenster.queue_free()
		fenster = null

# Fenster auf der Karte: tippen, dann antippen
func auf() -> void:
	if fenster != null:
		zu()
		return
	map._close()
	map._katalog_zu()
	var p := PanelContainer.new()
	p.z_index = 75
	p.add_theme_stylebox_override("panel", map.projekte._kasten(Color(0.13, 0.17, 0.15, 0.98), 12, Color(0.55, 0.78, 0.45), 3))
	p.position = Vector2(16, 72)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.custom_minimum_size = Vector2(420, 0)
	p.add_child(v)
	var kopf := HBoxContainer.new()
	v.add_child(kopf)
	var feld := LineEdit.new()
	feld.placeholder_text = "Was suchst du? z. B. Labor"
	feld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	feld.custom_minimum_size = Vector2(0, 44)
	kopf.add_child(feld)
	var x := _knopf("✖")
	x.pressed.connect(zu)
	kopf.add_child(x)
	var liste := VBoxContainer.new()
	liste.name = "Treffer"
	var rolle := ScrollContainer.new()   # viele Treffer am Handy: die Liste rollt (Wunsch des Nutzers)
	rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolle.add_child(liste)
	v.add_child(rolle)
	feld.text_changed.connect(func(w: String): _zeige(liste, w, p))
	map._area.add_child(p)
	fenster = p
	feld.grab_focus.call_deferred()

func _knopf(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(44, 44)
	return b

func _zeige(liste: VBoxContainer, wort: String, p: PanelContainer) -> void:
	for k in liste.get_children():
		liste.remove_child(k)
		k.queue_free()
	var da: Array = orte(wort)
	var zeilen: Array = []   # [Text, Aktion]
	for e in da:
		var id: String = e[0]
		zeilen.append(["📍 %s · zeigen" % e[1], func():
			zu()
			map._ansehen(id)])
	for ort in map.auftraege.orte.alle():   # Orte aus den Spielen (29.12.2026)
		var oname: String = map.auftraege.orte.name_von(ort)
		if passt(wort, [oname]):
			zeilen.append(["📍 %s · zeigen" % oname, func():
				zu()
				map.auftraege.orte.zeig(ort)])
	if passt(wort, ["Überführung", "Unterführung", "Bahnübergang Schranke Brücke Tunnel"]):
		zeilen.append(["🛤️ Überführung oder Unterführung · bauen", func():
			zu()
			map._kreuz_zeigen()])
	for t in typen(wort):
		if map._bau_objekt(t).is_empty() or map._mehrmals(t):
			var nm: String = String(map.NEW_BUILDINGS[t][0])
			zeilen.append(["🏗️ %s · bauen" % nm, func():
				zu()
				map._katalog_auf("bauen", nm)])
	for z in zeilen.slice(0, MAX_TREFFER):
		var b := _knopf(z[0])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(z[1])
		liste.add_child(b)
	if zeilen.is_empty() and wort.strip_edges() != "":
		var l := Label.new()
		l.text = "Nichts gefunden."
		liste.add_child(l)
	var rolle: ScrollContainer = liste.get_parent()
	rolle.custom_minimum_size.y = 0.0
	var rest: float = p.get_combined_minimum_size().y - rolle.get_combined_minimum_size().y
	var platz: float = map.get_viewport().get_visible_rect().size.y - 8.0 - p.position.y - rest
	rolle.custom_minimum_size.y = minf(liste.get_combined_minimum_size().y, maxf(90.0, platz))
	p.reset_size()
