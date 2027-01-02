extends RefCounted
# Material fuer die Fabriken. Max kauft es in einem Werk der Stadt, einmalig oder mit Liefervertrag.
# Besitzt er die gruene Quelle (z. B. das Wasserstoff-Stahlwerk), kostet es die Haelfte und macht kein CO2.
# Fehlt einer Fabrik Material, steht sie still und verdient nichts; mehr passiert nicht.

# Preis je kg, Elektronik je Chip (2.1.2027: Mengen in echten Einheiten, damit sie mit der Stueckzahl mitwachsen).
# je: so viel war frueher „ein Stueck“, damit Fabriken, Bauwerke und altes Lager gleich viel wert bleiben
const SORTEN := {
	"stahl": {"name": "Stahl", "emoji": "🔩", "preis": 0.05, "je": 800, "quelle": "giesserei", "wo": "im Stahlwerk", "gruen": "h2stahl"},
	"glas": {"name": "Glas", "emoji": "🍾", "preis": 0.04, "je": 750, "quelle": "glashuette", "wo": "in der Glashütte", "gruen": "altglas"},
	"kunststoff": {"name": "Kunststoff", "emoji": "🧴", "preis": 0.1, "je": 300, "quelle": "fabrik", "wo": "in der Alten Fabrik", "gruen": "kunststoffwerk"},
	"holz": {"name": "Holz", "emoji": "🌲", "preis": 0.04, "je": 500, "quelle": "gewerbe", "wo": "in der Gewerbehalle", "gruen": "saegewerk"},   # auch die Gaertnerei (AUCH_GRUEN)
	"elektronik": {"name": "Elektronik", "emoji": "🔌", "preis": 0.5, "je": 120, "quelle": "gewerbe", "wo": "in der Gewerbehalle", "gruen": "batterierecycling"},
}
# Was jede Fabrik im Monat braucht (je Sorte MENGE Stueck, mal Ausbaustufe)
const FABRIKEN := {
	"fahrradfabrik": ["stahl"],
	"biomasse": ["holz"],
	"pellet": ["holz"],
	"solarfabrik": ["glas", "elektronik"],
	"windradfabrik": ["stahl", "kunststoff"],
	"eautowerk": ["stahl", "elektronik"],
	"batteriefabrik": ["kunststoff", "elektronik"],
	"wpfabrik": ["stahl", "elektronik"],
}
# Was jedes Unternehmen herstellt (steht im Gebaeude-Fenster und auf der Bauen-Karte)
const HERSTELLT := {
	"giesserei": "Stahl und Gussteile", "glashuette": "Glas (Flaschen, Scheiben, Glas für Solarmodule)", "zementwerk": "Zement und Beton",
	"fabrik": "Kunststoff", "gewerbe": "Holz- und Elektronik-Teile", "kraftwerk": "Strom aus Kohle",
	"altglas": "Scherben für die Glashütte", "kompost": "Komposterde", "biogas": "Biogas aus Abfällen", "biodiesel": "Biodiesel", "biomethan": "Biomethan",
	"kunststoffwerk": "Kunststoff aus alten Verpackungen", "h2stahl": "Stahl mit Wasserstoff", "gaertnerei": "Holz und Pflanzen", "saegewerk": "Holz aus nachhaltigem Wald",
	"batterierecycling": "Elektronik-Teile aus alten Akkus", "fahrradfabrik": "Fahrräder", "solarfabrik": "Solarmodule",
	"windradfabrik": "Windräder", "eautowerk": "sparsame Autos", "batteriefabrik": "Batterien", "wpfabrik": "Wärmepumpen",
	"co2fabrik": "Ziegel aus CO2", "kreislauf": "neue Waren aus alten Sachen", "montagewerk": "Max' Elektrogeräte (Zusammenbau)", "technikwerk": "Max' Motoren, Kessel und Recycler",
	"pellet": "Wärme aus Holzpellets", "biomasse": "Strom und Wärme aus Holz",
}
const AUCH_GRUEN := {"holz": "gaertnerei"}   # zweite eigene Quelle
const IMMER_IM_WERK := ["glas"]   # auch mit Sammelstelle macht das Glas die Glashuette
const MENGE := 1
const PAKET := 20                # einmaliger Kauf
const PLATZ_HOF := 60            # ohne Lagerhalle liegt das Material im Hof
const PLATZ_LAGER := 600
const CO2_STUECK := 0.01         # t je Stueck aus einem alten Werk
# Bestellt wird im Werk, dann kommt ein Lastwagen (Wunsch des Nutzers 30.12.2026): so viele Tage dauert es
const TAGE_WERK := 10.0
const TAGE_EIGEN := 3.0          # aus Max' eigenem Werk
const TAGE_IMPORT := 30.0        # Marco (Import-Export-Firma): alles auf einmal, aus Recycling, halb so viel CO2
const BAU_MAX := 600             # so viele Stueck je Sorte braucht ein Bau hoechstens
const CO2_BAU := 0.03            # Baumaterial kommt in grossen Mengen: je Stueck weniger CO2, damit die Ziele erreichbar bleiben
const BONUS := 1.25              # Fabriken mit Material verdienen mehr als Gebaeude ohne

# ---- Material zum BAUEN (ab 1990): jedes technische Bauwerk braucht Stoffe, die Max kauft oder selbst herstellt ----
# Wie viele Sorten: 1990er 1, 2000er 2, 2010er 2 bis 3, 2020er 2 bis 4, 2030er 4. Die 1980er brauchen noch nichts.
const BauKatalogScript = preload("res://scripts/BauKatalog.gd")
const BAU_PRAEFERENZ := {
	"energie": ["stahl", "elektronik", "kunststoff", "glas", "holz"],
	"versorgung": ["stahl", "kunststoff", "glas", "elektronik", "holz"],
	"umwelt": ["stahl", "glas", "elektronik", "kunststoff", "holz"],
	"arbeit": ["stahl", "holz", "elektronik", "glas", "kunststoff"],
}
# Kein technisches Bauwerk: Wald, Moor, Angebote, Aemter und alles mit eigener Regel
const BAU_OHNE := ["weingarten", "hopfenfeld", "auwald", "stadtwald", "tinyforest", "moor", "algen", "carsharing", "bikesharing", "radweg", "emissionsamt", "niedrigschule", "altlasten", "muelltrennung", "recycling", "minirecycling", "altglas", "kompost", "abgaspruef", "fassadengruen", "gruendach", "urbangarden", "oepnv", "smartcity", "forschungshalle", "forschungszentrum", "lagerhalle", "montagewerk", "technikwerk", "maxlabor", "handelsfirma", "sbahn", "co2speicher", "gewaechshaus", "aquaponik", "vertfarm", "marktgarten", "obsthof", "biohof", "bauernhof", "gaertnerei"]

static func bau_sorten(typ: String, bauj: int) -> Array:
	var art: String = BauKatalogScript.art(typ)
	if not BAU_PRAEFERENZ.has(art) or bauj < 1990 or typ in BAU_OHNE:
		return []
	var h: int = absi(typ.hash())
	var n: int = 1
	match (bauj / 10) * 10:
		1990:
			n = 1
		2000:
			n = 2
		2010:
			n = 2 + h % 2
		2020:
			n = 2 + h % 3
		_:
			n = 4
	var pref: Array = BAU_PRAEFERENZ[art]
	var rest: Array = pref.slice(1)
	var dreh: int = (h / 7) % rest.size()
	var l: Array = [pref[0]]
	for i in rest.size():
		l.append(rest[(i + dreh) % rest.size()])
	return l.slice(0, n)

func bau_stueck(typ: String) -> int:
	# je Sorte 2 bis 6 % vom Baupreis, alles zusammen hoechstens 10 % (Wunsch des Nutzers)
	var satz: float = bau_sorten(typ, int(map.BUILD_YEAR.get(typ, 1980))).reduce(func(k, s): return k + float(SORTEN[s]["preis"]), 0.0)
	return clampi(int(map._bau_preis(typ) / maxf(1000.0, satz * 10.0)), 10, BAU_MAX)

# Wie viel von einer Sorte ein Bau braucht, in kg oder Chips
func bau_menge(typ: String, sorte: String) -> int:
	return bau_stueck(typ) * je(sorte)

func je(sorte: String) -> int:
	return int(SORTEN[sorte]["je"])

# „600 kg Kunststoff“, „64 t Stahl“, „600 Chips“
func menge_text(sorte: String, n: int) -> String:
	if sorte == "elektronik":
		return "%s Chips" % map.projekte.punkte(n)
	var nm: String = map.tr(name_von(sorte))
	if n >= 100000:
		return "%s t %s" % [map.projekte.punkte(ceili(n / 1000.0)), nm]
	if n >= 1000 and n % 1000 != 0:
		return "%s t %s" % [("%.1f" % (ceili(n / 100.0) / 10.0)).replace(".", ","), nm]
	if n >= 1000:
		return "%d t %s" % [n / 1000, nm]
	return "%d kg %s" % [n, nm]

func bau_liste(typ: String) -> Array:
	if map._admin_zukunft:   # Admin baut zum Ausprobieren ohne Material
		return []
	return bau_sorten(typ, int(map.BUILD_YEAR.get(typ, 1980)))

# Erste Sorte, die zum Bauen noch fehlt ("" = alles da)
func bau_fehlt(typ: String) -> String:
	for sorte in bau_liste(typ):
		if int(bestand.get(sorte, 0)) < bau_menge(typ, sorte):
			return sorte
	return ""

# So viel muss Max fuer diesen Bau noch bestellen (was unterwegs ist, zaehlt schon mit)
func bau_rest(typ: String, sorte: String) -> int:
	return maxi(0, bau_menge(typ, sorte) - int(bestand.get(sorte, 0)) - unterwegs(sorte))

func unterwegs(sorte: String) -> int:
	var n := 0
	for b in bestellt:
		if b["sorte"] == sorte:
			n += int(b["n"])
	return n

# Tage, bis die letzte Lieferung dieser Sorte da ist
func ankunft(sorte: String) -> float:
	var t := 0.0
	for b in bestellt:
		if b["sorte"] == sorte:
			t = maxf(t, float(b["rest"]))
	return t

func liefer_tage(sorte: String) -> float:
	return TAGE_WERK if beim_werk(sorte) or not hat_gruen(sorte) else TAGE_EIGEN

func titel(b: Dictionary) -> String:
	return "🚚 %s" % menge_text(b["sorte"], int(b["n"]))

func bestelle(sorte: String, n: int, fuer: String = "", imp: bool = false) -> bool:
	if n <= 0 or not map._pay(n * preis(sorte)):
		return false
	var t: float = TAGE_IMPORT if imp else liefer_tage(sorte)
	bestellt.append({"sorte": sorte, "n": n, "rest": t, "ganz": t, "fuer": fuer, "imp": imp})
	return true

func vor(tage: float) -> void:
	var da: Array = []
	for b in bestellt.duplicate():
		b["rest"] = float(b["rest"]) - tage
		if float(b["rest"]) <= 0.0:
			bestellt.erase(b)
			_liefern(b["sorte"], int(b["n"]), (0.5 if b["imp"] else 1.0) * (CO2_BAU if String(b.get("fuer", "")) != "" else 1.0))
			da.append(b)
	if da.is_empty():
		return
	_steht_pruefen()
	var fuer: String = da.back()["fuer"]
	var text: String = "🚚 Geliefert: %s." % ", ".join(da.map(func(b): return menge_text(b["sorte"], int(b["n"]))))
	if fuer != "" and map.NEW_BUILDINGS.has(fuer) and bau_fehlt(fuer) == "" and map._ki != null:
		var nm: String = String(map.NEW_BUILDINGS[fuer][0])
		map._ki.wichtig("%s Jetzt kannst du bauen: %s." % [text, nm], "🏗️ Zur Baukarte", func(): map._katalog_auf("bauen", nm))
		map._ki.nur_solange(func(): return not map.objs.any(func(o): return o["owner"] == "player" and o["type"] == fuer))
	else:
		map._show_toast(text)
	map._rebuild_hand(true)

func bau_meldung(typ: String, sorte: String) -> String:
	if bau_rest(typ, sorte) == 0:
		return "Zum Bauen fehlt noch Material: %s ist unterwegs, noch %s." % [name_von(sorte), map._tage_text(ankunft(sorte))]
	return "Zum Bauen fehlt Material: %s. Im Lager: %s. %s" % [menge_text(sorte, bau_menge(typ, sorte)), menge_text(sorte, int(bestand.get(sorte, 0))), wo_text(sorte, true)]

func bau_text(typ: String) -> String:
	var l: Array = []
	for sorte in bau_liste(typ):
		l.append("%s %s" % [SORTEN[sorte]["emoji"], menge_text(sorte, bau_menge(typ, sorte))])
	return ", ".join(l)

func bau_verbrauchen(typ: String) -> void:
	for sorte in bau_liste(typ):
		bestand[sorte] = maxi(0, int(bestand.get(sorte, 0)) - bau_menge(typ, sorte))

# Was das fehlende Material fuer einen Bau kostet
func bau_kosten(typ: String) -> float:
	var k := 0.0
	for sorte in bau_liste(typ):
		k += bau_rest(typ, sorte) * preis(sorte)
	return k

# Direkt kaufen, was zum Bauen fehlt (Admin-Simulation)
func bau_einkaufen(typ: String) -> void:
	for sorte in bau_liste(typ):
		var fehlt: int = bau_menge(typ, sorte) - int(bestand.get(sorte, 0))
		if fehlt > 0 and map._pay(fehlt * preis(sorte)):
			_liefern(sorte, fehlt, CO2_BAU)

# Sorten, die in den Werken zu kaufen sind: was die Fabriken brauchen und was fuer Neubauten gefragt ist
func kaufbar() -> Array:
	var l: Array = gebraucht()
	for t in map.NEW_BUILDINGS.keys():
		if map._build_ok(t):
			for sorte in bau_liste(t):
				if not sorte in l:
					l.append(sorte)
	return l

var map                          # BuildingMap
var bestand: Dictionary = {}     # Sorte -> Stueck
var vertrag: Dictionary = {}     # Sorte -> true
var bestellt: Array = []         # unterwegs: {sorte, n, rest, ganz, fuer (Bauwerk), imp}
var steht: Dictionary = {}       # Fabrik-Id -> fehlende Sorte

func _init(karte = null) -> void:
	map = karte

func speichern() -> Dictionary:
	return {"einheit": 2, "bestellt": bestellt, "bestand": bestand, "vertrag": vertrag, "steht": steht}

func laden(d: Dictionary) -> void:
	bestellt = d.get("bestellt", [])
	bestand = d.get("bestand", {})
	vertrag = d.get("vertrag", {})
	steht = d.get("steht", {})
	if not d.has("einheit"):   # alte Staende zaehlten „Stueck“: in kg und Chips umrechnen, gleich viel wert
		for s in bestand:
			bestand[s] = int(bestand[s]) * je(s)
		for b in bestellt:
			b["n"] = int(b["n"]) * je(b["sorte"])

func name_von(sorte: String) -> String:
	return String(SORTEN[sorte]["name"])

static func text_fuer(typ: String) -> String:
	var l: Array = []
	for sorte in FABRIKEN.get(typ, []):
		l.append("%s %s" % [SORTEN[sorte]["emoji"], SORTEN[sorte]["name"]])
	return " und ".join(l)

func eigene() -> Array:
	return map.objs.filter(func(o): return o["owner"] == "player" and FABRIKEN.has(String(o["type"])))

func hat_gruen(sorte: String) -> bool:
	if sorte == "stahl" and map.buerger.stahl_gruen():
		return true
	if not map._owned_of_type(String(SORTEN[sorte]["gruen"])).is_empty():
		return true
	return AUCH_GRUEN.has(sorte) and not map._owned_of_type(String(AUCH_GRUEN[sorte])).is_empty()

# Wo bestellt Max die Sorte? Beim Hersteller in der Stadt, sonst (eigenes Werk oder keiner da) in der Werkhalle
func beim_werk(sorte: String) -> bool:
	if hat_gruen(sorte) and not sorte in IMMER_IM_WERK:
		return false
	var o: Dictionary = map._find(String(SORTEN[sorte]["quelle"]))
	return not o.is_empty() and map._raum_key(o) != ""

func preis(sorte: String) -> float:
	return float(SORTEN[sorte]["preis"]) * (0.5 if hat_gruen(sorte) else 1.0)

func platz(sorte: String) -> int:
	return (PLATZ_LAGER if map.prod.hat_lager() else PLATZ_HOF) * je(sorte)

# Monatlicher Bedarf aller eigenen Fabriken
func bedarf(sorte: String) -> int:
	var n := 0
	for o in eigene():
		if sorte in FABRIKEN[o["type"]]:
			n += MENGE * je(sorte) * maxi(1, int(o["level"]))
	return n

func gebraucht() -> Array:
	return SORTEN.keys().filter(func(s): return bedarf(s) > 0)

# Umsatz im Monat: der normale Materialpreis ist schon eingerechnet, mit gruener Quelle bleibt mehr uebrig
func umsatz(o: Dictionary) -> float:
	var t: String = o["type"]
	var jahr: float = float(map.INCOME[t]) * BONUS * map.stufen_faktor(int(o["level"])) * map.umsatz_faktor()
	for sorte in FABRIKEN[t]:
		jahr += 12.0 * MENGE * je(sorte) * maxi(1, int(o["level"])) * float(SORTEN[sorte]["preis"])
	return jahr / 12.0

# Erwarteter Gewinn im Jahr (nur fuer die Anzeige)
func prognose() -> float:
	var sum := 0.0
	for o in eigene():
		if steht.has(o["id"]):
			continue
		sum += umsatz(o) * 12.0
		for sorte in FABRIKEN[o["type"]]:
			sum -= 12.0 * MENGE * je(sorte) * maxi(1, int(o["level"])) * preis(sorte)
	return sum

func _liefern(sorte: String, n: int, teil: float = 1.0) -> void:
	bestand[sorte] = int(bestand.get(sorte, 0)) + n
	var co2: float = minf(0.3, float(n) / je(sorte) * CO2_STUECK * teil)   # je Lieferung hoechstens 0,3 t
	if not hat_gruen(sorte):
		map._cut_co2(-co2)
	elif sorte in IMMER_IM_WERK:   # Scherben einschmelzen spart Energie, macht aber noch etwas CO2
		map._cut_co2(-co2 * 0.5)

# Jeden Monat: Vertraege liefern, Fabriken verarbeiten Material und verdienen
func monat() -> void:
	for sorte in vertrag.keys():
		var n: int = bedarf(sorte) - int(bestand.get(sorte, 0))
		if n <= 0:
			continue
		var k: float = n * preis(sorte)
		if float(map.dash.player_capital) >= k:
			map.dash.player_capital -= k
			_liefern(sorte, n)
	var neu := false
	for o in eigene():
		var id: String = o["id"]
		var stufe: int = MENGE * maxi(1, int(o["level"]))
		var fehlt := ""
		for sorte in FABRIKEN[o["type"]]:
			if int(bestand.get(sorte, 0)) < stufe * je(sorte) and fehlt == "":
				fehlt = sorte
		if fehlt == "":
			for sorte in FABRIKEN[o["type"]]:
				bestand[sorte] = int(bestand[sorte]) - stufe * je(sorte)
			map.dash.player_capital += umsatz(o)
			if steht.has(id):
				steht.erase(id)
				neu = true
				map._show_toast("%s: Das Material ist da, wir arbeiten wieder!" % map.NEW_BUILDINGS[o["type"]][0])
		elif steht.get(id, "") != fehlt:
			steht[id] = fehlt
			neu = true
			map._show_toast(meldung(o["type"], fehlt))
	if neu:
		map._refresh_all()

func meldung(typ: String, sorte: String) -> String:
	return "%s: Uns fehlt %s! %s" % [map.NEW_BUILDINGS[typ][0], name_von(sorte), wo_text(sorte)]

# bauen: Material fuer einen Neubau wird einmal gebraucht, dafuer lohnt kein Liefervertrag.
# Der Liefervertrag gilt fuer die Sorte und versorgt jeden Monat alle eigenen Fabriken, die sie brauchen.
func wo_text(sorte: String, bauen: bool = false) -> String:
	if bauen and not beim_werk(sorte):
		return "Es kommt aus deinem eigenen Werk." if hat_gruen(sorte) else "Bestell es hier, ein Lastwagen bringt es."
	if not beim_werk(sorte):
		return "Bestell es in der Werkhalle%s." % (" (aus deinem eigenen Werk)" if hat_gruen(sorte) else "")
	if hat_gruen(sorte):
		return "Bestell es %s. Mit deinem Altglas kostet es nur die Hälfte." % SORTEN[sorte]["wo"]
	if bauen:
		return "Bestell es %s, die Lieferung dauert %d Tage." % [SORTEN[sorte]["wo"], int(TAGE_WERK)]
	return "Kauf es %s, am besten mit Liefervertrag." % SORTEN[sorte]["wo"]

# Neue Fabrik: gleich melden, was sie braucht
func fabrik_fertig(o: Dictionary) -> void:
	for sorte in FABRIKEN.get(String(o["type"]), []):
		if not vertrag.has(sorte) and int(bestand.get(sorte, 0)) < MENGE * je(sorte):
			steht[o["id"]] = sorte
			map._show_toast(meldung(o["type"], sorte))
			return

# Gespraech: [id, Text, waehlbar]
func kauf_liste(sorten: Array, imp: bool = false) -> Array:
	var l: Array = []
	for s in sorten:
		var sorte: String = s
		var sd: Dictionary = SORTEN[sorte]
		var da: int = int(bestand.get(sorte, 0))
		var weg: int = unterwegs(sorte)
		var menge: int = mini(PAKET * je(sorte), platz(sorte) - da - weg)   # so viel passt noch ins Lager
		var k: float = menge * preis(sorte)
		if menge <= 0:
			l.append([sorte + "|voll", "%s %s: %s da, mehr Platz ist nicht%s" % [sd["emoji"], sd["name"], menge_text(sorte, da), "" if map.prod.hat_lager() else " (bau eine Lagerhalle)"], false])
		else:
			l.append([sorte + ("|import" if imp else "|kauf"), "%s %s bestellen · %d EUR · in %d Tagen da (im Lager: %s)" % [sd["emoji"], menge_text(sorte, menge), int(k), int(TAGE_IMPORT if imp else liefer_tage(sorte)), menge_text(sorte, da)], map._money_ok(k)])
		var bau: String = map._mat_wunsch   # der ganze Auftrag in einer Zeile (Wunsch des Nutzers 1.1.2027)
		if bau != "" and map.NEW_BUILDINGS.has(bau) and sorte in bau_liste(bau) and bau_rest(bau, sorte) > 0:
			var rest: int = bau_rest(bau, sorte)
			l.append([sorte + ("|auftragimport" if imp else "|auftrag"), "🛒 %s für %s bestellen · %d EUR · in %d Tagen da" % [menge_text(sorte, rest), map.tr(map.NEW_BUILDINGS[bau][0]), int(rest * preis(sorte)), int(TAGE_IMPORT if imp else liefer_tage(sorte))], map._money_ok(rest * preis(sorte))])
		if weg > 0:
			l.append(["x|info", "🚚 Unterwegs: %s, noch %s" % [menge_text(sorte, weg), map._tage_text(ankunft(sorte))], false])
		if imp:
			continue
		if vertrag.has(sorte):
			l.append([sorte + "|ende", "❌ %s: Liefervertrag kündigen" % sd["name"], true])
		elif bedarf(sorte) > 0:
			l.append([sorte + "|vertrag", "📝 %s-Liefervertrag für deine Fabriken: jeden Monat %s für %d EUR" % [sd["name"], menge_text(sorte, bedarf(sorte)), int(bedarf(sorte) * preis(sorte))], true])
		else:
			l.append([sorte + "|vertrag", "📝 Liefervertrag: erst, wenn eine deiner Fabriken jeden Monat %s braucht" % sd["name"], false])
	if l.is_empty():
		l.append(["x|info", "Gerade braucht keine deiner Fabriken etwas von hier.", false])
	return l

func handeln(code: String) -> String:
	var teile: PackedStringArray = code.split("|")
	var sorte: String = teile[0]
	var text := ""
	match teile[1]:
		"kauf", "import":
			var menge: int = mini(PAKET * je(sorte), platz(sorte) - int(bestand.get(sorte, 0)) - unterwegs(sorte))
			if menge <= 0:
				return "Dafür ist kein Platz mehr im Lager."
			if not bestelle(sorte, menge, "", teile[1] == "import"):
				return "Dafür reicht das Geld nicht."
			text = "Abgemacht: %s kommen in %d Tagen." % [menge_text(sorte, menge), int(bestellt.back()["ganz"])]
		"auftrag", "auftragimport":
			var bau: String = map._mat_wunsch
			if bau == "" or bau_rest(bau, sorte) <= 0:
				return ""
			var rest: int = bau_rest(bau, sorte)
			if not bestelle(sorte, rest, bau, teile[1] == "auftragimport"):
				return "Dafür reicht das Geld nicht."
			text = "Abgemacht: %s kommen in %d Tagen." % [menge_text(sorte, rest), int(bestellt.back()["ganz"])]
		"vertrag":
			vertrag[sorte] = true
			text = "Der Vertrag steht. Ab jetzt kommt jeden Monat so viel %s, wie deine Fabriken brauchen." % name_von(sorte)
		"ende":
			vertrag.erase(sorte)
			text = "In Ordnung, der Vertrag für %s ist beendet." % name_von(sorte)
		_:
			return ""
	_steht_pruefen()
	map._rebuild_hand(true)
	return text

# Nach dem Einkauf: Wer jetzt alles hat (oder einen Vertrag), arbeitet weiter
func _steht_pruefen() -> void:
	for o in eigene():
		if not steht.has(o["id"]):
			continue
		var fehlt := ""
		for sorte in FABRIKEN[o["type"]]:
			if not vertrag.has(sorte) and int(bestand.get(sorte, 0)) < MENGE * je(sorte) * maxi(1, int(o["level"])) and fehlt == "":
				fehlt = sorte
		if fehlt == "":
			steht.erase(o["id"])
		else:
			steht[o["id"]] = fehlt
	map._refresh_all()

# Uebersicht in der Werkhalle
func uebersicht() -> Array:
	var l: Array = []
	for o in eigene():
		var s: String = steht.get(o["id"], "")
		var was: String = String(HERSTELLT.get(String(o["type"]), ""))
		l.append(["x|info", "%s %s: %s" % ["⛔" if s != "" else "✅", map.NEW_BUILDINGS[o["type"]][0], "steht still, es fehlt " + name_von(s) if s != "" else "läuft" + (" und baut " + was if was != "" else "")], false])
	for sorte in gebraucht():
		var sd: Dictionary = SORTEN[sorte]
		l.append(["x|info", "%s %s: %s da, %s im Monat nötig. %s" % [sd["emoji"], sd["name"], menge_text(sorte, int(bestand.get(sorte, 0))), menge_text(sorte, bedarf(sorte)), "Liefervertrag läuft." if vertrag.has(sorte) else wo_text(sorte)], false])
	return l
