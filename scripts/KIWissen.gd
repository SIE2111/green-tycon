extends RefCounted
# Spielwissen der K.I.: beantwortet Max' Fragen ohne Server, mit den echten Werten aus dem Spiel.
# Reihenfolge: 1. Eigennamen (Gebaeude, Erfindung, Werkzeug, Kurs, Artikel), 2. Themen, 3. ehrlich "weiss ich nicht".

const Bau := preload("res://scripts/BauKatalog.gd")
const Erf := preload("res://scripts/ErfindungsKatalog.gd")
const Artikel := preload("res://scripts/ShopArtikel.gd")
const Mat := preload("res://scripts/Material.gd")

# Thema -> Wortteile (klein, ae/oe/ue). Das Thema mit den laengsten Treffern gewinnt.
const THEMEN := {
	"brett": ["auftraege", "auftragsbrett", "stadtprojekt", "projekt starten", "projekt start", "ein projekt", "grosses projekt", "flussprojekt", "stadt-projekt", "projekte", "problem beim projekt", "leuten helfen"],
	"naechstes": ["was soll ich", "was muss ich", "was jetzt", "als naechstes", "was tun", "was mache ich", "auftrag", "aufgabe", "hilfe", "hilf mir", "weiss nicht weiter", "wie geht es weiter", "wie gehts weiter", "wie fange ich an", "tipp"],
	"dekade": ["umweltziel", "jahrzehnt", "verlaengerung", "dekade"],
	"feinstaub": ["feinstaub", "mikrogramm"],
	"geld": ["geld", "verdien", "reich", "einnahm", "pleite", "gewinn", "euro", "kapital", "einkommen"],
	"verlust": ["verlust", "minus", "ausgaben", "lebenshaltung", "weniger geld"],
	"co2": ["co2", "klimagas", "ausstoss", "emission"],
	"klima": ["klima", "klimawandel", "treibhaus", "erderwaermung", "erwaermung"],
	"nachhaltig": ["nachhaltig"],
	"ozon": ["ozon", "fckw"],
	"regen": ["saurer regen", "saure regen", "sauren regen", "waldsterben", "schwefel"],
	"werte": ["werte", "sauberes wasser", "sauberer strom", "sauberen strom"],
	"smog": ["smog", "luft", "dreck", "rauch", "grau", "schmutz", "verschmutz"],
	"zufrieden": ["zufrieden", "gluecklich", "unzufrieden", "freizeit", "spass", "stimmung"],
	"einwohner": ["einwohner", "leute", "bewohner", "menschen", "zuzug", "wegzug", "ziehen weg", "bevoelkerung", "zuzieh", "zieht niemand", "ziehen keine", "kommt niemand", "kommen keine", "zieht keiner"],
	"arbeit": ["arbeitslos", "ohne arbeit", "arbeitsplaetze", "jobs", "nebenjob", "job", "arbeiten gehen", "fabrikarbeit", "in der fabrik arbeiten"],
	"grund": ["grundstueck", "bauplatz", "land kaufen", "platz", "flaeche", "kaufen"],
	"bauen": ["bauen", "gebaeude gibt", "bau ", "baue"],
	"weg": ["strasse", "weg ", "wege", "anbindung", "warnzeichen", "komme nicht", "nicht hinein"],
	"filter": ["filter", "fremdfertig"],
	"planen": ["stadt planen", "planen", "verschieb", "abreiss", "loesch", "entfern", "umstellen"],
	"felder": ["felder", "acker", "bauern", "bauer ", "landwirt", "landschaft", "hecke", "traktor", "drescher", "getreide", "kartoffel"],
	"erfinden": ["erfind", "forsch", "produkt", "patent", "lizenz"],
	"labor": ["labor"],
	"lernen": ["lern", "skill", "kurs", "praktikum", "studier", "uni", "schule"],
	"shop": ["shop", "laden", "werkzeug", "einkauf"],
	"modern": ["modernis", "ausbau", "stufe", "verbessern", "erweitern"],
	"umbau": ["umbau", "sauber machen", "umruest"],
	"miete": ["miete", "mieter", "wohnblock", "wohnung", "studentenbude", "bude"],
	"material": ["material", "stahl", "glas", "kunststoff", "elektronik", "liefer", "stillstand", "rohstoff"],
	"zeit": ["zeit", "schneller", "langsam", "jahr ueberspringen", "wie lange", "uhr", "vorspulen", "naechstes jahr"],
	"neu": ["was ist neu", "was gibt es neu", "neues", "kann ich jetzt bauen", "was kann ich bauen", "was kann ich erfinden", "was gibt es"],
	"speichern": ["speicher", "spielstand", "neu anfangen", "von vorne", "neustart"],
	"ziel": ["ziel", "gewinnen", "gewinne ich", "2040", "ende des spiels", "geht es hier", "worum geht"],
	"brachvogel": ["brachvogel", "tycoon", "kohlebaron", "viktor", "gegner", "boese"],
	"lindner": ["lindner", "buergermeister", "korrupt", "rathaus"],
	"anna": ["anna", "weber", "fusion"],
	"ki": ["wer bist du", "wie heisst du", "bist du", "roboter", "wie alt bist"],
	"max": ["wer bin ich", "wie heisse ich"],
	"stadt": ["smogville"],
	"bruecke": ["bruecke", "ueber den fluss"],
	"gruss": ["hallo", "guten tag", "guten morgen", "servus", "moin"],
	"gefuehl": ["wie geht es dir", "wie gehts dir", "wie geht s"],
	"danke": ["danke", "super", "toll", "gut gemacht", "cool"],
	"witz": ["witz", "lustig", "langweilig"],
	"energie": ["erneuerbar", "energie", "strom", "sonne", "kohle", "solaranlage", "solarzelle", "windkraft"],
	"recycl": ["restmuell", "recycling", "recyceln", "muell", "abfall"],
}
# Gebaeude ohne Umwelt-Text im BauKatalog
const EIGENE := {
	"technikwerk": "Dein eigenes Werk: Hier baust du Motoren, Kessel, Recycler und Fahrzeuge selbst und behältst mehr vom Gewinn.",
}
const WITZE := [
	"Warum hat das Windrad so viele Freunde? Weil es sich immer um andere dreht!",
	"Was macht eine Solarzelle im Urlaub? Sie sonnt sich und verdient dabei noch Strom.",
	"Ich wollte mal joggen, aber ich habe nur Rädchen. Jetzt rolle ich eben für die Umwelt!",
	"Treffen sich zwei Planeten. Sagt der eine: „Ich habe Menschen.“ Sagt der andere: „Keine Sorge, deiner lernt gerade Recycling!“",
]
const FRAGEN := ["Wie verdiene ich Geld?", "Was bringt ein Windrad?", "Wie werden die Leute zufriedener?", "Was kann ich jetzt bauen?", "Was brauche ich für die Solar-Taschenlampe?", "Wie senke ich den CO2-Wert?", "Was kostet die Alte Fabrik?", "Wer ist Brachvogel?", "Wo lerne ich Chemie?"]
# Solche Woerter allein meinen kein bestimmtes Ding
const ALLGEMEIN := ["gebaeude", "anlage", "stadt", "grosse", "grosser", "grosses", "kleine", "kleines", "alter", "altes", "werkzeug", "labor", "energie", "strom", "fabrik", "muell", "wasser", "papier", "fenster", "recycling", "bauen", "programm", "gruene", "gruenes", "solar", "material", "bauplatz", "acker", "wiese", "kohle", "grundstueck", "sammelstelle"]

# Englisch gestellt: englische Fragewoerter auf die deutschen Stichwoerter abbilden
const ENGLISCH := [["bridge", "bruecke"], ["what should i", "was soll ich"], ["what do i do", "was tun"], ["what now", "was jetzt"], ["what next", "als naechstes"], ["help", "hilfe"], ["job board", "auftragsbrett"],
	["how much", "wie viel"], ["when can", "ab wann"], ["where can i", "wo kann ich"], ["where do i", "wo kann ich"], ["where", "wo"], ["how do i use", "was mache ich mit"],
	["cost", "kostet"], ["expensive", "teuer"], ["price", "kostet"], ["buy", "kaufe"], ["build", "bauen"], ["invent", "erfinden"], ["research", "forschen"], ["need", "brauche"],
	["earn", "verdien"], ["money", "geld"], ["income", "einkommen"], ["profit", "gewinn"], ["bankrupt", "pleite"], ["loss", "verlust"], ["spending", "ausgaben"],
	["fine dust", "feinstaub"], ["climate change", "klimawandel"], ["climate", "klima"], ["greenhouse", "treibhaus"], ["emission", "emission"], ["sustainab", "nachhaltig"],
	["ozone", "ozon"], ["cfc", "fckw"], ["acid rain", "saurer regen"], ["sulphur", "schwefel"], ["sulfur", "schwefel"], ["clean water", "sauberes wasser"], ["clean power", "sauberer strom"],
	["waste", "muell"], ["rubbish", "muell"], ["recycl", "recycling"], ["environment goal", "umweltziel"], ["decade", "jahrzehnt"], ["happy", "zufrieden"], ["happi", "zufrieden"],
	["jobs", "arbeitsplaetze"], ["work", "arbeiten"], ["plot", "grundstueck"], ["land", "grundstueck"], ["road", "strasse"], ["street", "strasse"], ["upgrade", "modernisier"], ["convert", "umbau"],
	["filter", "filter"], ["tool", "werkzeug"], ["skill", "skill"], ["course", "kurs"], ["university", "uni"], ["lab", "labor"], ["material", "material"], ["shop", "shop"],
	["rent", "miete"], ["field", "felder"], ["farm", "bauernhof"], ["save", "speichern"], ["next year", "naechstes jahr"], ["what is new", "was ist neu"],
	["who are you", "wer bist du"], ["who am i", "wer bin ich"], ["how are you", "wie geht es dir"], ["hello", "hallo"], ["hi", "hallo"], ["thank", "danke"], ["joke", "witz"],
	["mayor", "buergermeister"], ["goal", "ziel"], ["win", "gewinne ich"]]

static func auf_deutsch(q: String) -> String:
	for p in ENGLISCH:
		var ab: int = q.find(" " + p[0])
		if ab >= 0:
			q = q.substr(0, ab + 1) + String(p[1]) + q.substr(ab + 1 + String(p[0]).length())
	return q

var map                   # BuildingMap
var _n := 0               # zaehlt mit, damit sich Witze und Vorschlaege abwechseln
var _letztes: Array = []  # worueber zuletzt gesprochen wurde ("Und was kostet das?")

func _init(karte = null) -> void:
	map = karte

static func klein(t: String) -> String:
	t = t.to_lower()
	for p in [["ä", "ae"], ["ö", "oe"], ["ü", "ue"], ["ß", "ss"], ["₂", "2"]]:
		t = t.replace(p[0], p[1])
	for z in "?!.,;:-/()„“\"'’":
		t = t.replace(z, " ")
	while t.contains("  "):
		t = t.replace("  ", " ")
	return " " + t.strip_edges() + " "

func _eur(n: float) -> String:
	return "%s €" % map.projekte.punkte(n)

func antwort(frage: String) -> String:
	_n += 1
	var q := klein(frage)
	var ding_en: Array = []
	if Sprache.an:   # erst den englischen Namen suchen, dann die Stichwoerter uebertragen
		ding_en = _finde_ding(q)
		q = auf_deutsch(q)
	if _will_dunst_aus(q):
		return DUNST_AUS if map._welt.dunst_an else DUNST_AN
	if q.contains("filter ") and (q.contains(" bau") or q.contains("halle") or q.contains("fertig")) and not _fragt_wo(q):
		return _thema_text("filter")
	if q.contains("feinstaub") and not q.contains("sensor"):
		return _thema_text("feinstaub")
	var ding := ding_en if not ding_en.is_empty() else _finde_ding(q)
	if _fragt_wo(q):   # "Wo kann ich den Zyklonfilter bauen?", "wo denn", "an wem"
		if ding.is_empty() and not _letztes.is_empty() and q.strip_edges() in ["wo", "wo denn", "an wem", "wo genau", "wohin", "wo geht das", "wo geht es", "wo kann ich das bauen", "wo kann ich es bauen", "wo kann ich das machen", "wo kann ich das herstellen", "wo gibt es das", "wo kann ich das kaufen"]:
			ding = _letztes
		if not ding.is_empty():
			_letztes = ding
			return _wo_text(ding[0], ding[1])
		if q.contains("werkzeug") or q.contains("shop") or q.contains("kaufe") or q.contains("artikel"):
			return "Werkzeug und Artikel kaufst du im Reiter „Shop“ (unten). Grundstücke kaufst du im Fenster „Bauen & Kaufen“ mit dem Filter „Kaufen“."
		if q.contains("bau") or q.contains("herstell") or q.contains("fertig"):
			return "Gebäude baust du im Fenster „Bauen & Kaufen“ unten: erst ein Grundstück kaufen, dann das Gebäude wählen. Was jetzt geht, steht dort ganz oben. Sag mir ein Gebäude oder eine Erfindung, dann sage ich dir genau, wo es geht."
	if ding.is_empty() and _ist_nachfrage(q):   # "Wie nutze ich es?" meint das zuletzt Besprochene
		if _letztes.is_empty() and not map.researched.is_empty():
			_letztes = ["erf", String(map.researched.back())]
		if not _letztes.is_empty():
			return _weiter(_letztes[0], _letztes[1])
	if ding.is_empty() and _steht_in(q, "uni") and (q.contains("kost") or q.contains("kauf")):
		ding = ["ort", "uni"]
	if ding.is_empty() and not _letztes.is_empty() and _thema(q) in ["", "geld"]:
		for w in [" das ", " es ", " davon ", " dafuer ", " er ", " sie "]:
			if q.contains(w) and (q.contains("kost") or q.contains("teuer") or q.contains("bringt") or q.contains("brauch") or q.contains("ab wann")):
				ding = _letztes
				break
	if not ding.is_empty():
		_letztes = ding
		if _will_nutzen(q):
			return _weiter(ding[0], ding[1])
		return _ding_text(ding[0], ding[1])
	var t := _thema(q)
	if t != "":
		return _thema_text(t)
	return "Das weiß ich leider nicht, Max. Ich kenne mich nur mit Smogville und der Umwelt aus. Frag mich zum Beispiel: „%s“ oder „%s“" % [FRAGEN[_n * 2 % FRAGEN.size()], FRAGEN[(_n * 2 + 1) % FRAGEN.size()]]

# "wo", "wohin" oder "an wem" (Nachfrage) in der Frage
# "Wie schalte ich den Rauch ab?" (Wunsch des Nutzers 28.12.2026)
const DUNST_AUS := "Tipp oben links auf „☁ aus“, dann siehst du die Stadt ohne Dunst und Wolken. Das ändert nur das Bild: Die Luft wird erst mit Filtern und sauberen Werken besser."
const DUNST_AN := "Dunst und Wolken sind schon ausgeschaltet. Mit „☁ an“ oben links kommen sie wieder. Was noch raucht, sind die Schornsteine: Dagegen helfen Filter und saubere Werke."

func _will_dunst_aus(q: String) -> bool:
	var was: Array = ["rauch", "smog", "smok", "dunst", "wolke", "nebel", "qualm", "haze"] + (["cloud"] if Sprache.an else [])
	return was.any(func(w): return q.contains(w)) and (["abschalt", "ausschalt", "abstell", "ausstell", "ausmach", "wegmach", "ausblend", "turn off", "switch off", "hide", "disable"].any(func(w): return q.contains(w)) \
			or [" aus ", " ab ", " weg ", " off "].any(func(w): return q.ends_with(w)))

func _fragt_wo(q: String) -> bool:
	return q.contains(" wo ") or q.contains(" wohin ") or q.contains(" an wem ") or q.contains(" wo kann") or q.contains(" wo geht") or q.contains(" wo gibt")

func _hat(t: String) -> bool:
	return not map._owned_of_type(t).is_empty()

# Wo geht das? Mit dem Ort, dem naechsten Schritt und dem, was jetzt noch fehlt
func _wo_text(art: String, id: String) -> String:
	match art:
		"bau":
			var d: Array = map.NEW_BUILDINGS[id]
			var g: int = map._bau_g(id)
			var t: String = "%s baust du im Fenster „Bauen & Kaufen“ (Knopf unten). Du brauchst ein freies Grundstück, mindestens %d x %d Kacheln." % [d[0], g, g]
			var ab := _ab(int(map.BUILD_YEAR.get(id, 1980)))
			if ab != "":
				return t + ab
			var sperre: String = map._bau_sperre(id)
			return t + (" Jetzt geht es noch nicht: %s" % sperre if sperre != "" else " Jetzt geht es, wenn das Geld reicht: %s." % _eur(map._bau_preis(id)))
		"erf":
			var name_: String = String(map.PRODUCTS[id][0])
			var s: Array = []
			if not (id in map.researched):
				s.append("Erst erfinden, im Labor oder mit dem Knopf „Erfinden“ unten.%s" % _ab(int(map.PRODUCT_YEAR.get(id, 1980))))
			if map.filt.FILTER.has(id):
				if not map.prod.filter_hallen().is_empty():
					s.append("Bauen: in deiner Montagehalle, dort „Erfindungen bauen“.")
				else:
					s.append("Bauen: dafür brauchst du eine Montagehalle (unter „Bauen & Kaufen“, ab 3.000 €). Oder lass ihn in der Gewerbehalle bauen: „Erfindungen bauen“. Das kostet mehr.")
				s.append("Einbauen und Geld verdienen: in einem Werk mit Rauch (Kraftwerk, Stahlwerk, Zementwerk, Glashütte, Gewerbehalle) „Filter anbieten“.")
			elif map._nur_produktion(id) or map.prod.werke_fuer(id).size() > 0:
				s.append("Bauen lassen: in %s, dort „Erfindungen bauen“." % map.prod.werk_text(id))
			else:
				s.append("Das baut Herr Brachvogel in der Alten Fabrik, oder du verkaufst die Idee dort.")
			return "%s, so geht es:\n%s" % [name_, _nummern(s)]
		"werkzeug", "artikel":
			return "Das kaufst du im Reiter „Shop“ (Knopf unten).%s" % ("\n" + _ding_text(art, id))
		"kurs":
			return _ding_text(art, id)
		"ort":
			return _ding_text(art, id) + " Auf der Karte findest du es mit dem Knopf „Suchen“ oben links."
	return _ding_text(art, id)

const NUTZEN_WOERTER := ["nutz", "verwend", "benutz", "anwend", "einsetz", "damit", "verkauf", "was mache ich mit", "wie geht das", "und dann", "was dann", "wie weiter"]

func _will_nutzen(q: String) -> bool:
	return NUTZEN_WOERTER.any(func(w): return q.contains(w))

# Kurze Rueckfrage ohne Namen: "wie?", "wie nutze ich es", "und dann?", "wo denn?"
func _ist_nachfrage(q: String) -> bool:
	var s := q.strip_edges()
	if s in ["wie", "wie denn", "wo", "wo denn", "an wem", "wo genau", "wohin", "und dann", "was dann", "und jetzt", "wozu", "wie geht das"]:
		return true
	if not _will_nutzen(q):
		return false
	return s.split(" ", false).size() <= 3 or [" es ", " das ", " ihn ", " sie ", " damit ", " den "].any(func(w): return q.contains(w))

# Immer zwei Schritte voraus: was man jetzt damit macht und was danach kommt
func _weiter(art: String, id: String) -> String:
	if art != "erf":
		var t: String = _ding_text(art, id)
		if art == "bau":
			t += "\nSo geht es: 1. Grundstück kaufen. 2. Unter „Bauen & Kaufen“ das Gebäude wählen. Danach kannst du es modernisieren, dann bringt es mehr."
		elif art == "werkzeug":
			t += "\nDanach: unter „Erfinden“ nachsehen, was damit jetzt möglich ist."
		return t
	var name_: String = String(map.PRODUCTS[id][0])
	var s: Array = []
	if not (id in map.researched):
		s.append("Zuerst erfinden: Knopf „Erfinden“ unten.")
	if map.filt.FILTER.has(id):
		if int(map.prod.lager.get(id, 0)) <= 0:   # erst bauen, und wo genau
			s.append(map.filt.wo_bauen(id))
		s.append(map.filt.wo_verkaufen(id) + " Das bringt Geld und saubere Luft.")
		return "%s, so geht es:\n%s" % [name_, _nummern(s)]
	if id in map.researched and not map._aktiv(id):
		s.append("Damit verdienst du nichts mehr, die Zeit dafür ist vorbei. Erfinde etwas Neueres.")
	elif map._nur_produktion(id):
		s.append("Geh in ein Werk (%s): erst Material besorgen, dann „Erfindungen bauen“. Verkaufen tust du selbst." % map.prod.werk_text(id))
	elif not map.FABRIK_NO.has(id):
		s.append("Geh in die Alte Fabrik zu Herrn Brachvogel: Er zahlt dir einen Anteil vom Umsatz (jeden Monat) oder einmalig einen Preis. In deiner Bude steht das unter „Wem verkaufen wir das?“.")
	elif id in map.WERKSTATT_OK:
		s.append("Brachvogel baut das nicht. Geh %s und wähle „Erfindungen bauen“: Du bekommst jeden Monat einen Anteil." % ("ins Sägewerk zu Sepp" if map._wk_ort(id) == "saegewerk" else "in die Gewerbehalle"))
	else:
		s.append("Brachvogel baut das nicht.")
	var alt: bool = id in map.researched and not map._aktiv(id)
	if id in map.SMALL_ORDER and not alt and not map._nur_produktion(id):
		s.append("Nebenbei baut Max selbst kleine Stückzahlen. Das Geld kommt jeden Monat von allein.")
	if id in map.WERKSTATT_OK:
		s.append("Du kannst die Sachen auch in der Stadt aufstellen und jeden Monat Miete bekommen: Fenster „Bauen & Kaufen“, bei „Überall aufstellen“.")
	var werke: Array = []
	for w in map.prod.WERKE:
		if _baut(w, id):
			werke.append("Gewerbehalle" if w == "gewerbe" else String(map.prod.WERKE[w]["name"]))
	if not werke.is_empty() and not alt and not map._nur_produktion(id):
		s.append("Mehr Stück: in ein Werk gehen (%s) und „Erfindungen bauen“ wählen." % ", ".join(werke))
	for b in map.BAU_BRAUCHT:
		if map.BAU_BRAUCHT[b] == id and map.NEW_BUILDINGS.has(b):
			s.append(("Bauen darfst du jetzt auch so: %s." if alt else "Danach darfst du auch bauen: %s.") % map.NEW_BUILDINGS[b][0])
			break
	return "%s, so geht es:\n%s" % [name_, _nummern(s)]

func _baut(werk: String, pid: String) -> bool:
	return map.prod.kann(werk, pid)

func _nummern(s: Array) -> String:
	var l: Array = []
	for i in s.size():
		l.append("%d. %s" % [i + 1, s[i]])
	return "\n".join(l)

func merke_erfindung(pid: String) -> void:
	_letztes = ["erf", pid]

func _thema(q: String) -> String:
	var best := ""
	var laenge := 0
	for t in THEMEN:
		for w in THEMEN[t]:
			if String(w).length() > laenge and _steht_in(q, w):
				best = t
				laenge = String(w).length()
	return best

# Kurze Woerter nur am Wortanfang, sonst steckt "uni" auch in "Juni"
func _steht_in(q: String, w: String) -> bool:
	return q.contains(w) if w.length() >= 6 else q.contains(" " + w)

# Sucht den Eigennamen in der Frage, der am besten passt: [Art, Id]
func _finde_ding(q: String) -> Array:
	var namen: Array = []
	for o in map.objs:
		if not (String(o["type"]) in ["leer", "baustelle", "abriss"]) and map.BILD.has(o["id"]):
			namen.append(["ort", String(o["id"]), String(o["name"])])
	for id in map.NEW_BUILDINGS:
		var name_ := String(map.NEW_BUILDINGS[id][0])
		if int(map.BUILD_YEAR.get(id, 1980)) < 9999:
			namen.append(["bau", id, name_])
			continue
		# nicht (mehr) zu bauen: steht es in der Stadt, dann davon erzaehlen; das eigene Labor ist die Forschungshalle
		var da: Array = map.objs.filter(func(o): return o["type"] == id)
		if not da.is_empty():
			namen.append(["ort", String(da[0]["id"]), name_.split(" mit ")[0]])   # „Sägewerk“ reicht
		elif id == "maxlabor":
			namen.append(["bau", "forschungshalle", name_])
	for id in map.PRODUCTS:
		if id != "stahl":
			namen.append(["erf", id, String(map.PRODUCTS[id][0])])
	for id in map.TOOLS:
		namen.append(["werkzeug", id, String(map.TOOLS[id][0])])
	for id in map.SKILLS:
		namen.append(["kurs", id, String(map.SKILLS[id][0])])
	for id in Artikel.ARTIKEL:
		namen.append(["artikel", id, String(Artikel.ARTIKEL[id][0])])
	if Sprache.an:   # dieselben Dinge auch unter dem englischen Namen
		for n in namen.duplicate():
			namen.append([n[0], n[1], Sprache.englisch(n[2])])
	var best: Array = []
	var punkte := 0.0
	var worte := q.strip_edges().split(" ", false)
	for n in namen:
		var treffer := 0
		var lang := 0
		var gesamt := 0
		for w in klein(n[2]).strip_edges().split(" ", false):
			if w.length() < 4:
				continue
			gesamt += w.length()
			var stamm: String = _stamm(w)
			if stamm.length() >= 4 and q.contains(" " + stamm):
				treffer += w.length()
				if not (w in ALLGEMEIN):
					lang = maxi(lang, w.length())
			else:   # "fahrrad" meint auch das Stadtfahrrad
				for f in worte:
					if f.length() >= 6 and w.ends_with(f) and not (f in ALLGEMEIN):
						treffer += f.length()
						lang = maxi(lang, f.length())
						break
		var kompakt: String = klein(n[2]).replace(" ", "")   # "Fahrradanhaenger" meint den Fahrrad-Anhaenger
		if kompakt.length() >= 8 and q.replace(" ", "").contains(kompakt):
			treffer = gesamt
			lang = maxi(lang, 8)
		if gesamt == 0 or lang < 4 or treffer * 2 <= gesamt:
			continue
		var p: float = float(treffer) / gesamt * 100.0 + treffer
		if q.contains(klein(n[2])):   # ganz genau genannt
			p += 30.0
		# "erfinden", "bauen" oder "kaufen" in der Frage entscheidet bei gleichen Namen
		if n[0] == "erf" and (q.contains("erfind") or q.contains("forsch")) or n[0] == "bau" and q.contains(" bau"):
			p += 15.0
		if p > punkte:
			punkte = p
			best = [n[0], n[1]]
	return best

func _stamm(w: String) -> String:
	for e in ["en", "er", "n", "e", "s"]:
		if w.ends_with(e) and w.length() - e.length() >= 5:
			return w.substr(0, w.length() - e.length())
	return w

func _ab(jahr: int) -> String:
	return "" if jahr <= map._year() else " Das gibt es aber erst ab %d." % jahr

func _ding_text(art: String, id: String) -> String:
	match art:
		"ort":
			var o: Dictionary = map._find(id)
			var t: String = "%s: " % o["name"]
			if float(o["emission"]) > 0.0:
				t += "macht %d t CO2. " % int(o["emission"])
			if o["owner"] == "player":
				return t + ("Das gehört dir, Max! Klick es auf der Karte an, dort kannst du es %s." % ("sauber umbauen und danach modernisieren" if o["type"] in ["industrie", "wohn"] else "modernisieren"))
			if id == "uni":
				return t + "Hier lernst du in Kursen neue Skills. Kaufen kannst du sie für %s, dann erfindest du auch große Produkte." % _eur(o["price"])
			if not bool(o["forsale"]):
				return t + (String(o["hint"]) if String(o["hint"]) != "" else "Das steht nicht zum Verkauf.")
			t += "Kostet %s. " % _eur(o["price"])
			if o["type"] == "industrie":
				t += "Der Umbau zum sauberen Betrieb kostet danach noch %s. Dann raucht hier nichts mehr!" % _eur(float(o["price"]) * 0.5)
			return t + _geld_fehlt(float(o["price"]))
		"bau":
			var d: Array = map.NEW_BUILDINGS[id]
			var t: String = "%s: %s" % [d[0], Bau.NUTZEN.get(id, EIGENE.get(id, "Ein Gebäude für Smogville."))]
			t += " Kostet %s" % _eur(map._bau_preis(id))
			t += " und spart %s t CO2." % String.num(float(d[2]), 1).trim_suffix(".0").replace(".", ",") if float(d[2]) > 0.0 else "."
			if Bau.FREUDE.has(id):
				t += " Macht die Leute zufriedener (+%d)." % int(Bau.FREUDE[id])
			if Mat.FABRIKEN.has(id):
				t += " Braucht %s." % Mat.text_fuer(id)
			var ab := _ab(int(map.BUILD_YEAR.get(id, 1980)))
			return t + (ab if ab != "" else _geld_fehlt(map._bau_preis(id)))
		"erf":
			var t: String = "%s: %s" % [map.PRODUCTS[id][0], Erf.NUTZEN[id][1] if Erf.NUTZEN.has(id) else "Eine Erfindung für dein Labor."]
			if id in map.researched:
				return t + " Das hast du schon erfunden, Max!\n" + _weiter("erf", id)
			if id in map._pending:
				return t + " Daran arbeitest du gerade."
			var ab := _ab(int(map.PRODUCT_YEAR.get(id, 1980)))
			if ab != "":
				return t + ab
			var fehlt: String = map._missing_help(id)
			return t + ("\nDafür fehlt dir noch:\n" + fehlt if fehlt != "" else " Du hast alles dafür! Öffne „Erfinden“ und leg los.")
		"werkzeug":
			var d: Array = map.TOOLS[id]
			if id in map.tools:
				return "%s hast du schon, Max." % d[0]
			var wofuer: Array = []
			for p in map.REQ:
				if id in map.REQ[p][1] and wofuer.size() < 3 and map.PRODUCTS.has(p):
					wofuer.append(String(map.PRODUCTS[p][0]))
			return "%s gibt es im Shop für %s.%s%s" % [d[0], _eur(d[2]), " Du brauchst es zum Beispiel für: %s." % ", ".join(wofuer) if not wofuer.is_empty() else "", _ab(int(d[3]))]
		"kurs":
			var d: Array = map.SKILLS[id]
			if id in map.skills:
				return "%s kannst du schon, Max. Stark!" % d[0]
			if map._learning.has(id):
				return "%s lernst du gerade, noch %d Tage." % [d[0], int(ceil(float(map._learning[id])))]
			var t: String = "%s lernst du an der Universität: anklicken, dann „Uni-Kurs“ (%s, 3 Monate)." % [d[0], _eur(d[3])]
			if int(d[4]) > 0 and map._year() < 1990:
				t += " Oder gratis als Praktikum in der Alten Fabrik (%d Monate)." % (int(d[4]) * 3)
			return t + _ab(int(d[2]))
		"artikel":
			var d: Array = Artikel.ARTIKEL[id]
			if id in map.laden_art.gekauft:
				return "%s hast du schon. %s" % [d[0], d[5]]
			return "%s: %s Im Shop für %s (%s).%s" % [d[0], d[5], _eur(d[2]), map.laden_art.wirkung_text(id), _ab(int(d[3]))]
	return ""

func _geld_fehlt(preis: float) -> String:
	var hat: float = map.dash.player_capital if map.dash != null else 0.0
	return " Dein Geld reicht dafür!" if hat >= preis else " Dir fehlen noch %s." % _eur(preis - hat)

func _monat() -> float:
	return map.projekte.summe(map.projekte.einnahmen()) - map.projekte.summe(map.projekte.ausgaben())

# Was im Moment gebaut oder erfunden werden kann, das Neueste zuerst
func _moeglich(ids: Array, jahre: Dictionary, weg: Array) -> Array:
	var l: Array = ids.filter(func(i): return int(jahre.get(i, 1980)) <= map._year() and not (i in weg))
	l.sort_custom(func(a, b): return int(jahre.get(a, 1980)) > int(jahre.get(b, 1980)))
	return l.slice(0, 3)

func _thema_text(t: String) -> String:
	var co2: int = int(map.dash.current_co2) if map.dash != null else 0
	var ziel: int = int(map._plan_target()) if map.dash != null else 0
	match t:
		"naechstes":
			return "Dein Auftrag: " + String(map.QUESTS[mini(map._quest_i, map.QUESTS.size() - 1)]["text"]) + (" Außerdem brauchen die Leute Hilfe: Tipp auf das Auftragsbrett 📋 oben rechts." if not map.auftraege.angebot.is_empty() else "")
		"brett":
			return map.auftraege.antwort()
		"geld":
			var anfang: String = map._ki_anfang()
			if map._year() < 1990:
				return "Du hast %s. %s" % [_eur(map.dash.player_capital), map._geld_tipp()]
			if anfang != "":
				return "Du hast %s. " % _eur(map.dash.player_capital) + anfang
			return "Du hast %s, im Monat kommen %s dazu. Mehr verdienst du mit Erfindungen (verkaufen oder selbst bauen), mit eigenen Betrieben und mit Miete aus Wohnhäusern. Brauchst du schnell Geld, geh in einer Fabrik arbeiten." % [_eur(map.dash.player_capital), _eur(_monat())] if _monat() >= 0.0 else _thema_text("verlust")
		"verlust":
			return "Im Monat bleiben dir %s. Öffne „Übersicht“: Dort siehst du alle Einnahmen und Ausgaben. Neue Erfindungen und eigene Betriebe bringen Plus." % _eur(_monat())
		"co2":
			return "CO2 ist das Gas, das die Erde aufheizt. Man sieht und riecht es nicht, und Staubfilter halten es nicht auf. Smogville macht gerade %d t, der Plan für dieses Jahr sind %d t. Am meisten hilft es, alte Werke zu kaufen und umzubauen. Auch saubere Neubauten senken den Wert." % [co2, ziel]
		"dekade":
			return map.ziel.ki_antwort()
		"feinstaub":
			return "In Smogville sind gerade %s Feinstaub (Mikrogramm) in jedem Kubikmeter Luft. " % map.klima.menge_text("staub") + map.klima.HAUPT["staub"]["text"]
		"smog":
			return "In jedem Kubikmeter Luft sind gerade %s Feinstaub. " % map.klima.menge_text("staub") + "Der Dreck (Staub, Ruß, giftige Gase) kommt aus den Schornsteinen der alten Werke, am meisten vom Kohlekraftwerk. Filter einbauen, alte Werke umbauen und saubere Anlagen bauen hilft. Dann werden auch die Bäume wieder grün!"
		"klima":
			return "Beim Verbrennen von Kohle, Öl und Gas entsteht CO2. Es liegt wie eine Decke um die Erde und hält die Wärme fest. So gibt es mehr Hitze, Dürre und Starkregen. Was hilft: weniger verbrauchen, Strom aus Sonne und Wind, Wälder und Moore schützen. Schau unten auf „Klima“!"
		"nachhaltig":
			return "Nachhaltig heißt: heute so leben, dass auch die Kinder von morgen gut leben können. Also nur so viel nehmen, wie nachwächst, und Dinge lange nutzen, reparieren und recyceln."
		"ozon":
			return "Die Ozonschicht schützt uns vor gefährlicher Sonnenstrahlung. FCKW-Gase haben sie beschädigt. 1987 hat die Welt beschlossen, sie abzuschaffen, und es klappt: Die Schicht erholt sich. Gemeinsamer Umweltschutz wirkt!"
		"regen":
			return "Im Rauch von Kohle steckt Schwefel. Mit Wasser in den Wolken wird daraus saurer Regen, der Bäume und Seen krank macht. Nasswäscher und Entschwefelung holen ihn aus dem Rauch."
		"werte":
			return "Drei Dinge müssen runter: CO2 %s, Feinstaub %s und Restmüll %s je Einwohner. Zwei müssen rauf: sauberes Wasser %d %% und sauberer Strom %d %%. Unten auf „Klima“ siehst du, was hilft." % [map.klima.menge_text("co2"), map.klima.menge_text("staub"), map.klima.menge_text("muell"), int(map.klima.wert("wasser")), int(map.klima.wert("strom"))]
		"zufrieden":
			return "Die Leute sind zu %d %% zufrieden. Sie wollen saubere Luft, sauberes Wasser, Arbeit und Freizeit. Bau zum Beispiel: %s." % [int(map._zufrieden()), _namen(_moeglich(Bau.FREUDE.keys(), map.BUILD_YEAR, []))]
		"einwohner":
			return map._zuzug_erklaerung()
		"arbeit":
			return "Max kann arbeiten gehen: im Sägewerk, Stahlwerk, Zementwerk, in der Glashütte oder im Kraftwerk für 2.000 € im Monat, in der Alten Fabrik für 1.500 €.\n%s Leute haben gerade keine Arbeit. Neue Fabriken und Betriebe schaffen Arbeitsplätze, das macht die Stadt auch zufriedener." % map.projekte.punkte(float(map._leute()["ohne"]))
		"grund":
			return "Öffne „Bauen & Kaufen“ und wähle „Kaufen“. Dort siehst du alle freien Grundstücke mit Preis." + (" Du kannst auch selbst eine Stelle auf der Karte aussuchen." if map._year() >= map.GRUND_WAHL_AB else " Eigene Plätze nebeneinander zählen zusammen.") + (" Für Wohnhäuser gibt es im Norden geförderten Baugrund, der kostet nur 30 %." if map.objs.any(func(o): return map._gefoerdert(o) and map._stadt_angebot(o)) else "")
		"bauen", "neu":
			var b := _moeglich(map.NEW_BUILDINGS.keys(), map.BUILD_YEAR, [])
			var e := _moeglich(map.PRODUCT_ORDER, map.PRODUCT_YEAR, map.researched + map._pending + ["stahl"])
			var s := "Das Neueste zum Bauen im Jahr %d: %s." % [map._year(), _namen(b)]
			if not e.is_empty():
				s += " Erfinden kannst du zum Beispiel: %s." % ", ".join(e.map(func(i): return String(map.PRODUCTS[i][0])))
			return s + " Du brauchst ein eigenes Grundstück, dann öffne „Bauen & Kaufen“."
		"weg":
			return "Jedes Gebäude braucht einen Weg zur Stadt. Bis 4 Kacheln baut er sich von selbst. Ist es weiter weg, siehst du ein Warnzeichen: Öffne „Einstellungen“, dann „Stadt planen“, und male eine Straße."
		"filter":
			return "Filter holen Staub und giftige Gase aus dem Rauch, aber kein CO2. Jeder passt in jede Fabrik: Der Zyklonfilter holt groben Staub heraus, der Gewebefilter auch feinen, der Elektrofilter fängt Staub mit Strom, der Nasswäscher wäscht auch giftige Gase aus, der Katalysator (ab 1988) zerlegt Stickoxide. Erst der CO2-Wäscher (ab 2014) fängt CO2 ein. Erfinde sie zuerst. Dann baust du sie in deiner eigenen Lagerhalle (%s, 3x3-Grundstück) oder lässt sie von Meister Hans in der Gewerbehalle bauen. Dort kostet es doppelt so viel, der Zyklonfilter zum Beispiel %s. Danach bietest du sie den Werken an: Stahlwerk, Zementwerk, Glashütte oder Kohlekraftwerk. Ins Kraftwerk passen 4 Stück, in die anderen je 2. Sind alle Plätze voll, tauschst du schwache Filter gegen bessere." % [_eur(map._bau_preis("lagerhalle")), _eur(map.filt.fremd_preis("russfilter"))]
		"planen":
			return "Öffne „Einstellungen“ und dann „Stadt planen“. Dort ziehst du Gebäude an einen neuen Platz, reißt eigene Gebäude ab und malst Straßen. Zum Schluss klickst du links auf „Fertig“."
		"erfinden":
			var e := _moeglich(map.PRODUCT_ORDER, map.PRODUCT_YEAR, map.researched + map._pending + ["stahl"])
			return "Öffne „Erfinden“ und such dir etwas aus. Auf der Karte steht, welches Labor, welchen Skill und welches Werkzeug du brauchst. Werkzeug gibt es im Shop, das Material bezahlst du beim Start automatisch mit." + (" Neu ist zum Beispiel: %s." % String(map.PRODUCTS[e[0]][0]) if not e.is_empty() else "")
		"labor":
			var s: String = "Du hast: %s." % map.LAB_NAMES[clampi(map.lab_level, 0, map.LAB_NAMES.size() - 1)]
			return s + (" Die nächste Stufe kostet %s, Knopf „Labor“ unten." % _eur(map.LAB_COSTS[map.lab_level]) if map.lab_level < map.LAB_COSTS.size() else " Das ist schon das beste!")
		"lernen":
			var offen: Array = map.SKILLS.keys().filter(func(i): return not (i in map.skills) and int(map.SKILLS[i][2]) <= map._year())
			return "Skills lernst du in der Universität mit „Uni-Kurs“, " + ("manche auch gratis als Praktikum in der Alten Fabrik." if map._year() < 1990 else "dort gibt es alles.") + (" Noch offen: %s." % ", ".join(offen.map(func(i): return String(map.SKILLS[i][0]))) if not offen.is_empty() else " Du kannst schon alles, was es gerade gibt!")
		"bruecke":
			return "Eigene Brücken kannst du ab 1990 bauen. Bis dahin führt nur die alte Steinbrücke über den Fluss." if map._year() < map.BRUECKE_AB else "Tippe doppelt auf den Fluss, dann kannst du dort eine Brücke bauen. Kürzere Wege sparen Sprit und CO2."
		"felder":
			return "Felder und Bauern sind wichtig für die Umwelt: Sie machen unser Essen und pflegen die Landschaft. Guter Boden hält Wasser fest, Klee spart Dünger, Hecken und Blühwiesen helfen Tieren. Bau zuerst einen Bauernhof, dann findest du die Felder unter „Bauen“."
		"shop":
			return "Im Shop gibt es Werkzeug für Erfindungen und praktische Dinge, die Geld oder CO2 sparen oder das Bauen schneller machen. Klick unten auf „Shop“."
		"modern":
			return "Klick ein eigenes Gebäude an und wähle „Modernisieren“. Jede Stufe bringt bessere Technik, mehr Geld und etwas weniger CO2. Alte Werke und Wohnblöcke baust du zuerst um. Die Handwerker brauchen dafür etwas Zeit, das Gebäude läuft solange weiter."
		"umbau":
			return "Alte Werke kaufst du zuerst, dann klickst du auf „Umbauen (sauber machen)“. Das kostet die Hälfte vom Kaufpreis und braucht etwas Zeit. Danach raucht dort nichts mehr, und du kannst das Werk modernisieren."
		"miete":
			if map._heim_id() != map.MAX_HOME:
				return "Du wohnst im eigenen grünen Haus und zahlst keine Miete mehr. Wohnhäuser, die dir gehören, bringen dir Miete."
			return "Deine Bude gehört der Stadt, du zahlst %d € Miete im Monat. Kaufst du selbst ein Wohnhaus, zahlen die Bewohner dir Miete. Umgebaut bringt es doppelt so viel." % int(map.MIETE_MONAT)
		"material":
			return "Für Erfindungen bezahlst du das Material automatisch, wenn du anfängst. Fabriken brauchen auch Material: Stahl, Glas, Kunststoff, Holz oder Elektronik. Bestell es im Werk oder schließ einen Liefervertrag ab, sonst steht die Fabrik still. Auch für Neubauten bestellst du es im Werk, nach etwa 10 Tagen ist es da. Aus eigenen grünen Werken ist es halb so teuer!"
		"zeit":
			return "Die Zeit läuft langsam, solange du nichts tust, und beim Bauen und Herstellen auch. Tipp auf die Uhr oben rechts, dann kannst du ein Jahr überspringen."
		"speichern":
			return "Das Spiel speichert von selbst. Unter „Einstellungen“ findest du alles Weitere, auch den Neustart."
		"ziel":
			return "Bis 2040 soll Smogville kein CO2 mehr machen. Jetzt sind es %d t und wir haben %d. Dann sind wir die grünste Stadt des Jahrhunderts!" % [co2, map._year()]
		"brachvogel":
			return "Viktor Brachvogel ist der Kohlebaron. Ihm gehören die alten Werke, und saubere Luft ist ihm egal. Kauf ihm ein Werk nach dem anderen ab und bau es um!"
		"lindner":
			return "Thomas Lindner ist der Bürgermeister und ein Freund von Brachvogel. Er macht dir gern das Bauen teurer. Aber eines Tages sitzt du im Rathaus, Max!"
		"anna":
			return "Dr. Anna Weber ist Forscherin. 2034 gelingt mit ihr der Durchbruch bei der Fusion: Strom wie aus einer kleinen Sonne, ganz ohne Kohle."
		"ki":
			return "Ich bin K.I., dein Roboter aus den 80ern! Ich kenne Smogville, alle Gebäude und Erfindungen. Frag mich, was etwas kostet oder bringt."
		"max":
			return "Du bist Max, %s und Erfinder in Smogville. Und bald der Held der sauberen Luft!" % ("junger Unternehmer" if map._chef() else "Student")
		"stadt":
			return "Smogville ist unsere Stadt: %s Einwohner, viele Schornsteine und %d t CO2. Zusammen machen wir sie grün!" % [map.projekte.punkte(map.population), co2]
		"gruss":
			return "Hallo Max! Schön, dass du fragst. Was möchtest du wissen?"
		"gefuehl":
			return "Mir geht es prima, meine Schrauben sitzen fest! Nur der Ruß kitzelt in der Antenne. Und dir, Max?"
		"danke":
			return "Gern geschehen, Max! Wir zwei sind ein gutes Team."
		"witz":
			return WITZE[_n % WITZE.size()]
		"energie":
			return "Strom aus Sonne, Wind und Wasser geht nie aus und macht keinen Dreck. Kohle macht am meisten CO2. Darum lohnen sich Solaranlagen und Windräder."
		"recycl":
			return "Jeder in Smogville macht %s Restmüll im Jahr. Beim Recycling werden aus Müll wieder neue Dinge, das spart Rohstoffe. Noch besser: reparieren und Mehrweg. Fang klein an: Die Mini-Recycling-Station kostet %s, der Recyclinghof (ab 1981) %s." % [map.klima.menge_text("muell"), _eur(map._bau_preis("minirecycling")), _eur(map._bau_preis("recycling"))]
	return ""

func _namen(ids: Array) -> String:
	return ", ".join(ids.map(func(i): return "%s (%s)" % [map.NEW_BUILDINGS[i][0], _eur(map._bau_preis(i))]))
