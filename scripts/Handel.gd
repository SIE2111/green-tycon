extends RefCounted
# Import-Export-Firma: Einkaeufer Marco besorgt Ware und verkauft sie weiter. Max verhandelt beide Preise.
#  Import: Max zahlt die Ware, nach der Reise kommt das Geld vom Verkauf
#  Export: Ware aus der eigenen Lagerhalle auf einen Schlag ins Ausland, etwas billiger als zu Hause
# Schiff und Bahn sind langsam und sauber, das Flugzeug ist schnell, teurer und macht CO2.

const WAREN := {   # Einkaufspreis, ab Jahr
	"kaffee": {"name": "Fairer Kaffee aus Peru", "emoji": "☕", "preis": 2000.0, "ab": 1990},
	"spielzeug": {"name": "Holzspielzeug aus Schweden", "emoji": "🧸", "preis": 3000.0, "ab": 1990},
	"baumwolle": {"name": "Bio-Baumwolle aus Indien", "emoji": "👕", "preis": 4500.0, "ab": 1991},
	"olivenoel": {"name": "Bio-Olivenöl aus Griechenland", "emoji": "🫒", "preis": 6000.0, "ab": 1993},
	"solarzellen": {"name": "Solarzellen aus Japan", "emoji": "☀️", "preis": 9000.0, "ab": 1995},
	"led": {"name": "LED-Lampen aus Südkorea", "emoji": "💡", "preis": 14000.0, "ab": 2003},
	"akkus": {"name": "Akkus aus Finnland", "emoji": "🔋", "preis": 22000.0, "ab": 2013},
	"stahl": {"name": "Grüner Stahl aus Schweden", "emoji": "🔩", "preis": 35000.0, "ab": 2026},
}
const AUFSCHLAG := 1.15          # normaler Verkaufspreis beim Import
const EXPORT := 0.85             # normaler Preis im Ausland
const EXPORT_MENGE := 300
const GLEICHZEITIG := 5          # so viele Geschaefte erledigt Marco nebeneinander, Import und Export zusammen (Wunsch des Nutzers 30.12.2026)
const WEGE := {"schiff": {"text": "🚢 Schiff und Bahn", "tage": 90.0, "kosten": 0.0, "co2": 0.0},
	"flug": {"text": "✈️ Flugzeug", "tage": 30.0, "kosten": 0.05, "co2": 1.0}}

var map
var reisen: Array = []           # {art, ware, n, rest, ganz, erloes, gewinn}
var preise: Dictionary = {}      # ausgehandelt: "ek|kaffee" -> Faktor, gilt bis zum naechsten Geschaeft mit dieser Ware
var immer: Array = []            # Dauerauftraege: diese Waren kauft Marco von selbst nach
var pause := false               # Max ist weg: nichts Neues bestellen, nur Laufendes zu Ende
# Faire und Bio-Ware in den Laeden macht die Leute zufriedener, ein Jahr lang nach jeder Lieferung
const FAIR := ["kaffee", "baumwolle", "olivenoel"]
const FAIR_TAGE := 365.0
const FAIR_FREUDE := 1.0         # Prozent Zufriedenheit je Sorte
var fair: Dictionary = {}        # Ware -> Tage, die sie noch zaehlt
var wahl := {"import": "", "export": ""}   # ueber diese Ware wird gerade gesprochen

func _init(karte = null) -> void:
	map = karte

func speichern() -> Dictionary:
	return {"reisen": reisen, "preise": preise, "immer": immer, "fair": fair}

func laden(d: Dictionary) -> void:
	reisen = d.get("reisen", [])
	preise = d.get("preise", {})
	var im = d.get("immer", [])      # frueher nur eine Ware als Text
	immer = im if im is Array else ([] if String(im) == "" else [String(im)])
	fair = d.get("fair", {})

func freude() -> float:
	return FAIR_FREUDE * fair.size()

func voll() -> bool:
	return reisen.size() >= GLEICHZEITIG

func name_von(art: String, ware: String) -> String:
	return String(WAREN[ware]["name"]) if art == "import" else String(map.PRODUCTS[ware][0])

func emoji_von(art: String, ware: String) -> String:
	if art == "import":
		return String(WAREN[ware]["emoji"])
	var k: Dictionary = map.KatalogScript.NUTZEN
	return String(k[ware][0]) if k.has(ware) else "📦"

func _eur(n: float) -> String:
	return map.projekte.punkte(n) + " €"

func einkauf(ware: String) -> float:
	return roundf(float(WAREN[ware]["preis"]) * float(preise.get("ek|" + ware, 1.0)))

func menge(pid: String) -> int:
	return mini(EXPORT_MENGE, int(map.prod.lager.get(pid, 0)))

func verkauf(art: String, ware: String) -> float:
	var f: float = float(preise.get("vk|" + ware, 1.0))
	if art == "import":
		var preis: float = float(WAREN[ware]["preis"])   # der Aufschlag waechst mit den Jahrzehnten
		return roundf(preis + (preis * AUFSCHLAG * f - preis) * map.gewinn_faktor())
	var filter_f: float = map.filt.VERKAUF_FAKTOR if map.filt.FILTER.has(ware) else 1.0   # Filter bringen auch im Ausland das Doppelte
	return roundf(menge(ware) * (float(map.PRODUCTS[ware][1]) if map.filt.FILTER.has(ware) else map.prod.lager_wert(ware) / map.gewinn_faktor()) * filter_f * EXPORT * f * map.gewinn_faktor())

func fracht(art: String, ware: String, weg: String) -> float:
	return roundf(float(WEGE[weg]["kosten"]) * (float(WAREN[ware]["preis"]) if art == "import" else verkauf(art, ware)))

# Was Max vorher bezahlt
func kosten(art: String, ware: String, weg: String) -> float:
	return fracht(art, ware, weg) + (einkauf(ware) if art == "import" else 0.0)

func waren(art: String) -> Array:
	if art == "import":
		return WAREN.keys().filter(func(w): return int(WAREN[w]["ab"]) <= map._year())
	# alles aus dem Lager, auch Filter und Erfindungen, die zu Hause keiner mehr will: im Ausland sind sie noch gefragt
	return map.prod.lager.keys().filter(func(p): return int(map.prod.lager[p]) > 0 and map.PRODUCTS.has(p))

# ---- Gespraech mit Marco: [id, Text, waehlbar] ----

func _werk_name(w: String) -> String:
	var o: Dictionary = map._find(w)
	if o.is_empty():
		o = map._owned_of_type(w)
	return String(o.get("name", w))

func liste(art: String) -> Array:
	var los: Array = _unterwegs(art)
	if voll():
		wahl[art] = ""
		return [["info", "Ich habe schon %d Geschäfte laufen. Sobald eines fertig ist, geht das nächste." % reisen.size(), false]] + los
	var w: String = wahl[art]
	if w == "" or not (w in waren(art)):
		wahl[art] = ""
		var l: Array = []
		for x in waren(art):
			if art == "import":
				l.append(["w|" + x, "%s %s · Einkauf %s, Verkauf %s%s" % [emoji_von(art, x), name_von(art, x), _eur(einkauf(x)), _eur(verkauf(art, x)), " · 😊 +%d %%" % int(FAIR_FREUDE) if x in FAIR else ""], true])
			else:
				l.append(["w|" + x, "%s %d × %s · für %s" % [emoji_von(art, x), menge(x), name_von(art, x), _eur(verkauf(art, x))], true])
		if art == "export":   # bestellt, aber noch im Werk: zaehlt beim Lagerplatz schon mit (Wunsch des Nutzers: sonst wirkt das Lager voll und leer zugleich)
			for a in map.prod.auftraege:
				if a["art"] == "vorrat" and map.PRODUCTS.has(a["pid"]):
					l.append(["info", "⏳ %d × %s kommt noch ins Lager, in %s (%s)" % [int(a["n"]), map.PRODUCTS[a["pid"]][0], map._tage_text(float(a["rest"])), _werk_name(String(a["werk"]))], false])
		if l.is_empty() and los.is_empty() and art == "export":
			l.append(["info", "Du hast nichts im Lager. Bestell in einem Werk etwas auf Vorrat, dann verkaufe ich es im Ausland.", false])
		return l + los
	var l: Array = []
	for weg in WEGE:
		var k: float = kosten(art, w, weg)
		var d: Dictionary = WEGE[weg]
		var wie: String = "%s, %s, %s" % [d["text"], map._tage_text(float(d["tage"])), "sauber" if d["co2"] <= 0.0 else "%d t CO2" % int(d["co2"])]
		if art == "import":
			l.append(["los|" + weg, "%s · kostet %s · Gewinn %s Euro" % [wie, _eur(k), map.projekte.punkte(verkauf(art, w) - k)], map._money_ok(k)])
		else:
			l.append(["los|" + weg, "%s%s · du bekommst %s Euro" % [wie, " · Fracht kostet " + _eur(k) if k > 0.0 else "", map.projekte.punkte(verkauf(art, w))], map._money_ok(k)])
	if art == "import" and not preise.has("ek|" + w):
		l.append(["ek", "🤝 Billiger einkaufen: verhandeln", true])
	if not preise.has("vk|" + w):
		l.append(["vk", "🤝 Teurer verkaufen: verhandeln", true])
	l.append(["andere", "📋 Andere Ware ansehen", true])
	return l

# Was gerade unterwegs ist, beim Import mit dem Knopf fuers Nachkaufen
func _unterwegs(art: String) -> Array:
	var l: Array = []
	var knopf: Array = []   # je Ware nur ein Knopf, auch wenn sie mehrmals unterwegs ist
	for r in reisen:
		if r["art"] != art:
			continue
		l.append(["info", "⏳ Unterwegs: %s, noch %s. Dann bekommst du %s." % [name_von(art, r["ware"]), map._tage_text(float(r["rest"])), _eur(r["erloes"])], false])
		if art == "import" and not r["ware"] in knopf:
			knopf.append(r["ware"])
			l.append(["ende|" + r["ware"], "⏹️ %s: nicht mehr von selbst nachkaufen" % name_von(art, r["ware"]), true] if r["ware"] in immer else ["immer|" + r["ware"], "🔁 %s: danach von selbst nachkaufen" % name_von(art, r["ware"]), true])
	return l

func handeln(art: String, code: String) -> String:
	var t: PackedStringArray = code.split("|")
	var w: String = wahl[art]
	match t[0]:
		"w":
			wahl[art] = t[1]
			return "%s, gute Wahl! Über den Preis können wir mit den Händlern noch reden. Aber Vorsicht: Wer zu viel will, zahlt manchmal drauf." % name_von(art, t[1])
		"andere":
			wahl[art] = ""
			return "Gern. Was soll ich besorgen?" if art == "import" else "Gern. Was soll ich verkaufen?"
		"immer":
			if not t[1] in immer:
				immer.append(t[1])
			return "Mache ich! Ist die Ware verkauft, hole ich gleich neue, mit Schiff und Bahn zum normalen Preis."
		"ende":
			immer.erase(t[1])
			return "In Ordnung. Nach dieser Reise frage ich dich wieder."
		"ek", "vk":
			return _verhandeln(art, w, t[0]) if w != "" else ""
		"los":
			return _los(art, w, t[1]) if w != "" else ""
	return ""

# Einmal je Geschaeft und Preis: meistens klappt es, sonst bleibt der Preis (nie schlechter, Wunsch des Nutzers)
func _verhandeln(art: String, w: String, was: String) -> String:
	if preise.has(was + "|" + w):
		return "Darüber haben wir schon verhandelt. Mehr geht nicht."
	var gut: bool = randf() < 0.6
	if was == "ek":
		preise["ek|" + w] = 0.92 if gut else 1.0
		return ("Geschafft! Der Händler gibt nach. Der Einkauf kostet jetzt %s." if gut else "Der Händler bleibt hart. Der Einkauf kostet weiter %s.") % _eur(einkauf(w))
	preise["vk|" + w] = 1.08 if gut else 1.0
	return ("Geschafft! Der Kunde zahlt mehr: %s." if gut else "Der Kunde bleibt dabei. Er zahlt weiter %s.") % _eur(verkauf(art, w))

func _los(art: String, w: String, weg: String) -> String:
	if voll():
		return "Mehr als %d Geschäfte auf einmal schaffe ich nicht." % GLEICHZEITIG
	if not (w in waren(art)):
		return "Diese Ware ist nicht mehr da."
	var k: float = kosten(art, w, weg)
	if k > 0.0 and not map._pay(k):
		return "Dafür reicht das Geld nicht."
	var d: Dictionary = WEGE[weg]
	var n: int = menge(w) if art == "export" else 0
	var e: float = verkauf(art, w)
	reisen.append({"art": art, "ware": w, "n": n, "rest": float(d["tage"]), "ganz": float(d["tage"]), "erloes": e, "gewinn": e - k, "co2": float(d["co2"]), "kosten": k + (map.projekte.entnommen(w, n) if art == "export" else 0.0)})
	if art == "export":
		map.prod.lager[w] = int(map.prod.lager[w]) - n
		if int(map.prod.lager[w]) <= 0:
			map.prod.lager.erase(w)
	if d["co2"] > 0.0:
		map._cut_co2(-float(d["co2"]))
	preise.erase("ek|" + w)
	preise.erase("vk|" + w)
	wahl[art] = ""
	map._rebuild_hand(true)
	return "Abgemacht, ich kümmere mich um alles! Dauer: %s. Dann ist die Ware verkauft und du bekommst %s." % [map._tage_text(float(d["tage"])), _eur(e)]

# Zeit vergeht: Ware verkauft, Geld da
func vor(tage: float) -> void:
	for w in fair.keys():
		fair[w] = float(fair[w]) - tage
		if float(fair[w]) <= 0.0:
			fair.erase(w)
	for r in reisen.duplicate():
		r["rest"] = float(r["rest"]) - tage
		if float(r["rest"]) > 0.0:
			continue
		reisen.erase(r)
		if map.dash != null:
			map.dash.player_capital += float(r["erloes"])
			map.dash.update_dashboard_ui()
		map.projekte.buche(("import|" if r["art"] == "import" else "") + r["ware"], maxi(1, int(r["n"])), float(r["erloes"]), float(r["erloes"]) - float(r.get("kosten", float(r["erloes"]) - float(r["gewinn"]))), -float(r.get("co2", 0.0)))
		var text: String = "🚢 Marco hat verkauft: %s. Du bekommst %s." % [name_von(r["art"], r["ware"]), _eur(r["erloes"])]
		if r["art"] == "import" and r["ware"] in FAIR:
			fair[r["ware"]] = FAIR_TAGE
			text += " Die Leute freuen sich über faire Bio-Ware: +%d %% Zufriedenheit für ein Jahr." % int(FAIR_FREUDE)
		if r["art"] == "import" and r["ware"] in immer and not pause:
			if map._owned_of_type("handelsfirma").is_empty():
				immer.erase(r["ware"])
			elif map._money_ok(kosten("import", r["ware"], "schiff")):
				_los("import", r["ware"], "schiff")
				text += " Neue Ware ist schon bestellt."
			else:
				immer.erase(r["ware"])
				text += " Zum Nachkaufen reicht das Geld nicht."
		map._show_toast(text)
		map._rebuild_hand(true)
