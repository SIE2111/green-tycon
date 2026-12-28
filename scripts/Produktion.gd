extends RefCounted
# Max laesst seine Erfindungen in den Werken bauen:
#  "auftrag": ein Kunde hat bestellt, das Werk liefert direkt, Max bekommt seinen Gewinn bei Lieferung
#  "vorrat":  Max zahlt die Herstellung voraus, die Ware kommt ins Lager und verkauft sich nach und nach

const LAGER_PLATZ := 20   # Stueck je Ausbaustufe der Lagerhalle
const AUSBAU := ["lagerhalle", "montagewerk", "technikwerk"]   # jede Ausbaustufe baut einen Auftrag mehr gleichzeitig
# frei: so viele Stueck pro Jahr hat das Werk fuer Max uebrig. Wie viele Auftraege gleichzeitig gehen: GLEICHZEITIG,
# Max' Hallen mit Ausbaustufen eine mehr je Stufe.
const WERKE := {
	"gewerbe": {"name": "Werkstatt", "frei": 150},
	"lagerhalle": {"name": "Lagerhalle", "frei": 150},   # baut dasselbe wie die Werkstatt (Wunsch des Nutzers 26.12.2026)
	"giesserei": {"name": "Stahlwerk", "frei": 60},
	"glashuette": {"name": "Glashütte", "frei": 120},
	"zementwerk": {"name": "Zementwerk", "frei": 100},
	"fabrik": {"name": "Alte Fabrik", "frei": 200},
	"montagewerk": {"name": "Montagewerk", "frei": 500},
	"solarfabrik": {"name": "Solarmodul-Fabrik", "frei": 200},
	"technikwerk": {"name": "Technikwerk", "frei": 400},
	"saegewerk": {"name": "Sägewerk", "frei": 120},
	"fahrradfabrik": {"name": "Fahrradfabrik", "frei": 300},
	"windradfabrik": {"name": "Windrad-Fabrik", "frei": 80},
	"eautowerk": {"name": "E-Auto-Werk", "frei": 150},
}
# Auftraege gleichzeitig (Wunsch des Nutzers 23.12.2026): Gewerbehalle 1, Alte Fabrik 3, alle anderen Werke 2.
# Ausbaustufen (AUSBAU) und Arbeiter in eigenen Werken bringen je einen dazu.
const GLEICHZEITIG := 2
const GLEICHZEITIG_WERK := {"gewerbe": 1, "fabrik": 3}
# Grosse Dinge (Autos, Busse, Zuege, Flugzeuge) passen nicht in die kleine Werkstatt der Gewerbehalle:
# die baut Max' Technikwerk oder sein E-Auto-Werk (Wunsch des Nutzers)
const GROSS := ["hybridauto", "dreiliter", "hybridbus", "eauto", "pluginhybrid", "etaxi", "ebus", "autobus", "wasserstoffzug", "eflug"]
# Werke, die alles bauen, was aus ihrem Material besteht (zusaetzlich zu SPEZIAL): Stahl, Glas, Holz
const AUS_STOFF := {"giesserei": "stahl", "glashuette": "glas", "saegewerk": "holz"}
# Max' eigene Fachfabriken (nur wenn gebaut): bauen Erfindungen aus ihrem Fach
const FACH := {
	"fahrradfabrik": ["fahrradanhaenger", "ebike", "lastenrad", "eroller"],
	"windradfabrik": ["miniwind", "windrad", "rotorblatt", "gearless", "turbine5", "turbine8", "dachwindrad", "windpumpe"],
	"eautowerk": ["hybridauto", "dreiliter", "hybridbus", "eauto", "pluginhybrid", "etaxi", "ebus", "wallbox", "autobus", "wasserstoffzug"],
}
# Wer baut was? Alles, was hier nicht steht, bauen Montagewerk und Werkstatt.
var SPEZIAL := {
	"gewerbe": ["windpumpe", "recyclingpapier", "algenduenger"],
	"saegewerk": ["kompostbox"],   # aus Holz, bei Sepp (Wunsch des Nutzers)
	"giesserei": ["waermetauscher", "windrad", "turbine5", "turbine8", "gearless", "kwk", "h2tank", "fusionsmagnet"],
	"glashuette": ["sparlampe", "solarwasser", "solarkollektor", "dreifachglas", "vakuumroehre", "solarmodul", "duennschicht", "perowskit"],
	"zementwerk": ["daemmplatte", "betonspeicher", "hanfbeton", "gruenzement", "heilbeton"],
}
var MONTAGE := ["sparlampe", "led", "solarrechner", "solarlader", "thermostat", "ebike", "wechselrichter", "smartmeter"]
# Eigene Werke (nur wenn gebaut): Max behaelt mehr vom Gewinn
const EIGENE := ["montagewerk", "technikwerk", "solarfabrik", "fahrradfabrik", "windradfabrik", "eautowerk"]
# Die Solarmodul-Fabrik baut zusaetzlich alles mit Solarzellen (die anderen Werke duerfen es weiterhin)
const SOLAR := ["taschenlampe", "solarrechner", "solarlader", "solartasche", "solarmodul", "duennschicht", "perowskit",
	"wechselrichter", "fairlampe", "balkonkraft", "solarradweg", "schwimmpv", "solarziegel", "agritracker", "solarroboter", "nanosolar", "raumsolarantenne",
	"parkautomat", "solarhalte", "solarpumpe", "muellpresse", "carport", "solarzaun", "paketbox", "solarladen", "schattenfolie"]
# Ab den 1990ern braucht jede Produktion Material, je Stueck eines (halb von jeder Sorte).
# Was hier nicht steht, braucht Kunststoff und Elektronik.
var STOFF := {
	"kompostbox": ["holz"], "miniwind": ["holz", "elektronik"], "solarkocher": ["holz", "glas"], "windpumpe": ["holz", "stahl"],
	"solarmodul": ["glas", "elektronik"], "duennschicht": ["glas", "elektronik"], "perowskit": ["glas", "elektronik"],
	"solarkollektor": ["glas", "stahl"], "solarwasser": ["glas", "stahl"], "vakuumroehre": ["glas", "stahl"], "dreifachglas": ["glas", "holz"],
	"brennwert": ["stahl", "elektronik"], "pelletpresse": ["stahl", "holz"], "niedrigenergiehaus": ["holz", "glas"],
	"gearless": ["stahl", "elektronik"], "rotorblatt": ["kunststoff", "glas"], "waermerueck": ["stahl", "kunststoff"],
	"partikelfilter": ["stahl", "kunststoff"], "mehrwegbecher": ["stahl", "kunststoff"], "sparlampe": ["glas", "elektronik"],
	"waermetauscher": ["stahl"], "daemmplatte": ["holz"], "hanfbeton": ["holz"],
	"pelletkessel": ["stahl", "holz"], "hanfdaemm": ["holz"], "lastenrad": ["holz", "stahl"], "fahrradanhaenger": ["holz", "stahl"],
}
const KUNDEN := ["die Stadtwerke", "das Rathaus", "ein Händler aus der Nachbarstadt", "eine Baugenossenschaft"]

var map                               # BuildingMap
var auftraege: Array = []             # {werk, pid, n, art, rest (Tage)}
var lager: Dictionary = {}            # Erfindung -> Stueck im Lager
var gefertigt: Dictionary = {}        # Erfindung -> true, sobald einmal gebaut
var auftrag_jahr: Dictionary = {}     # Erfindung -> Jahr des letzten Kundenauftrags

func _init(karte = null) -> void:
	map = karte

func speichern() -> Dictionary:
	return {"auftraege": auftraege, "lager": lager, "gefertigt": gefertigt, "auftrag_jahr": auftrag_jahr}

func laden(d: Dictionary) -> void:
	auftraege = d.get("auftraege", [])
	lager = d.get("lager", {})
	gefertigt = d.get("gefertigt", {})
	auftrag_jahr = d.get("auftrag_jahr", {})

func werk_name(werk: String) -> String:
	return String(WERKE[werk]["name"]) if WERKE.has(werk) else "Deine Halle"

func hat_lager() -> bool:
	return not map._owned_of_type("lagerhalle").is_empty()

func lager_summe() -> int:
	var n := 0
	for pid in lager.keys():
		if not map.filt.FILTER.has(pid):   # Filter sind Werkzeug fuers Werk und brauchen keinen Lagerplatz
			n += int(lager[pid])
	return n

# Im Lager und schon dorthin unterwegs
func lager_belegt() -> int:
	var n := lager_summe()
	for a in auftraege:
		if a["art"] == "vorrat" and not map.filt.FILTER.has(a["pid"]):
			n += int(a["n"])
	return n

func laufende(werk: String) -> Array:
	return auftraege.filter(func(a): return a["werk"] == werk)

func _stufe(t: String) -> int:
	return maxi(1, int(map._owned_of_type(t).get("level", 1)))

# So viele Auftraege schafft das Werk gleichzeitig
func plaetze(werk: String) -> int:
	return int(GLEICHZEITIG_WERK.get(werk, GLEICHZEITIG)) + (_stufe(werk) - 1 if werk in AUSBAU else 0) + int(map.werk_ma.get(werk, 0))   # dazu die Arbeiter im Werk

func voll(werk: String) -> bool:
	return laufende(werk).size() >= plaetze(werk)

# Beschriftung fuer den Knopf in der Halle: was liegt im Lager?
func lager_kurz() -> String:
	var l: Array = []
	for pid in lager:
		if int(lager[pid]) > 0:
			l.append("%d × %s" % [int(lager[pid]), map.PRODUCTS[pid][0]])
	var kommt: int = lager_belegt() - lager_summe()   # bestellt, aber noch nicht da
	if l.is_empty():
		return "📦 Lager: noch leer, %d Stück kommen (%d Plätze)" % [kommt, lager_platz()] if kommt > 0 else "📦 Lager: leer (%d Plätze)" % lager_platz()
	var mehr: String = " und mehr" if l.size() > 2 else ""
	return "📦 Lager %d/%d: %s%s" % [lager_summe(), lager_platz(), ", ".join(l.slice(0, 2)), mehr]

func lager_platz() -> int:
	return LAGER_PLATZ * _stufe("lagerhalle")

func auftraege_text(n: int) -> String:
	return "1 Auftrag" if n == 1 else "%d Aufträge" % n

# Satz, wenn alle Plaetze belegt sind: ausgebucht, und wann der naechste frei wird
func voll_satz(werk: String) -> String:
	var l: Array = laufende(werk)
	var frueh: float = INF
	for a in l:
		frueh = minf(frueh, float(a["rest"]))
	return "Wir sind ausgebucht! %s schon, mehr schaffen wir gerade nicht. %s" % [
		"1 Auftrag läuft" if l.size() == 1 else "%d Aufträge laufen" % l.size(),
		("Der erste ist in %s fertig, dann ist wieder Platz." % map._tage_text(frueh)) if frueh < INF else ""] + (" Oder erweitere die Halle." if werk in AUSBAU else "")

# Was gerade gebaut wird, fuer die Liste im Werk; bei eigenen Hallen auch, wie viel noch geht
func in_arbeit(werk: String) -> Array:
	# Kundenauftraege kommen nicht ins Lager, das steht dabei (sonst passen die Stueckzahlen scheinbar nicht)
	var l: Array = laufende(werk).map(func(a): return ["info|info", ("⏳ In Arbeit für Kunden: %d × %s, noch %s" if a["art"] == "auftrag" else "⏳ In Arbeit: %d × %s, noch %s") % [int(a["n"]), map.PRODUCTS[a["pid"]][0], map._tage_text(float(a["rest"]))], false])
	if werk in AUSBAU:
		l.append(["info|info", "🔧 Gleichzeitig gehen %s, gerade %s." % [auftraege_text(plaetze(werk)), "läuft keiner" if laufende(werk).is_empty() else "laufen %d" % laufende(werk).size()], false])
		if werk == "lagerhalle":
			l.append(["info|info", "📦 Ins Lager passen %d Stück: %d liegen da, %d sind bestellt." % [lager_platz(), lager_summe(), lager_belegt() - lager_summe()], false])
			for a in auftraege:   # was anderswo fuers Lager gebaut wird (Wunsch des Nutzers 28.12.2026: auf welche Ware wartet man?)
				if a["art"] == "vorrat" and a["werk"] != werk and not map.filt.FILTER.has(a["pid"]):
					l.append(["info|info", "🚚 Kommt ins Lager: %d × %s aus %s, noch %s" % [int(a["n"]), map.PRODUCTS[a["pid"]][0], ort_name(a["werk"]), map._tage_text(float(a["rest"]))], false])
		if voll(werk):
			l.append(["info|info", "⛔ Mehr geht gerade nicht. Warte, bis etwas fertig ist, oder erweitere die Halle.", false])
		var o: Dictionary = map._owned_of_type(werk)
		if map._im_umbau(o):
			l.append(["info|info", "🏗️ Die Halle wird gerade erweitert, noch %s." % map._tage_text(float(o["modern_left"])), false])
		elif int(o.get("level", 1)) < map.MAX_LEVEL:
			var mehr: String = " und %d Stück mehr Platz" % LAGER_PLATZ if werk == "lagerhalle" else ""
			l.append(["halle|erweitern", "🏗️ Halle erweitern: 1 Auftrag mehr%s · einmalig %d EUR" % [mehr, int(map.halle_preis(werk))], true])
	return l

# Welche fertigen Erfindungen kann dieses Werk bauen?
func produkte(werk: String) -> Array:
	var res: Array = []
	for pid in map.researched:
		if pid == "stahl" or map.filt.FILTER.has(pid) or map.sold.has(pid) or not map._aktiv(pid):
			continue
		if kann(werk, pid):
			res.append(pid)
	return res

func stoffe(pid: String) -> Array:
	return STOFF.get(pid, ["kunststoff", "elektronik"])

# Was fuer n Stueck noch fehlt: {Sorte: Menge}; vor 1990 nichts
func fehlt_stoff(pid: String, n: int) -> Dictionary:
	var f: Dictionary = {}
	if not map._nur_produktion(pid):
		return f
	var je: int = int(ceil(float(n) / stoffe(pid).size()))
	for s in stoffe(pid):
		var rest: int = je - int(map.mat.bestand.get(s, 0))
		if rest > 0:
			f[s] = rest
	return f

func stoff_kosten(f: Dictionary) -> float:
	var k := 0.0
	for s in f:
		k += f[s] * map.mat.preis(s)
	return roundf(k)

func stoff_text(f: Dictionary) -> String:
	return " und ".join(f.keys().map(func(s): return "%d %s%s" % [f[s], map.mat.name_von(s), " (aus deinem Werk, halb so teuer)" if map.mat.hat_gruen(s) else ""]))

# Die Alte Fabrik macht nur Material (Kunststoff), sie baut keine Erfindungen (Wunsch des Nutzers).
# Was kein Spezialwerk hat: Elektrogeraete (MONTAGE) baut das Montagewerk, den Rest das Technikwerk; extern die Werkstatt.
func allgemein(pid: String) -> bool:
	return not SPEZIAL.values().any(func(l): return pid in l)

func kann(werk: String, pid: String) -> bool:
	if werk == "lagerhalle":
		werk = "gewerbe"
	if werk == "fabrik":
		return false
	if FACH.has(werk):
		return pid in FACH[werk]
	if AUS_STOFF.has(werk) and STOFF.has(pid) and AUS_STOFF[werk] in STOFF[pid]:
		return true
	if werk == "montagewerk":   # Elektrogeraete
		return pid in MONTAGE
	if werk == "technikwerk":   # Mechanik und Kunststoff: Motoren, Kessel, Recycler, Fahrzeuge
		return (allgemein(pid) and not (pid in MONTAGE)) or pid in SPEZIAL["gewerbe"]
	if werk == "solarfabrik":
		return pid in SOLAR
	if werk == "gewerbe":
		return pid in SPEZIAL["gewerbe"] or (allgemein(pid) and not (pid in GROSS))
	return pid in SPEZIAL.get(werk, [])

# Diese Werke gibt es erst, wenn Max sie gebaut hat
func braucht_besitz(werk: String) -> bool:
	return werk in EIGENE or werk == "lagerhalle"

# Wo kann Max die Erfindung herstellen lassen? Das eigene Werk zuerst (mehr Gewinn)
func werke_fuer(pid: String) -> Array:
	if pid == "stahl" or map.filt.FILTER.has(pid):
		return []
	var l: Array = WERKE.keys().filter(func(w): return kann(w, pid) and (not braucht_besitz(w) or not map._owned_of_type(w).is_empty()))
	for w in EIGENE:   # eigene Werke zuerst
		if w in l:
			l.erase(w)
			l.push_front(w)
	return l

# Wie heisst der Ort auf dem Knopf?
func ort_name(werk: String) -> String:
	if braucht_besitz(werk):
		return werk_name(werk)
	return String(map._find(werk_ziel(werk)).get("name", werk_name(werk)))

# Ort als Text und die Id zum Hinfahren
func werk_ziel(werk: String) -> String:
	if not braucht_besitz(werk):
		if not map._find(werk).is_empty():
			return werk
		for o in map.objs:   # z. B. das Saegewerk hat eine andere Id als seine Art
			if String(o["type"]) == werk:
				return String(o["id"])
		return werk
	var o: Dictionary = map._owned_of_type(werk)
	return "" if o.is_empty() else String(o["id"])

func werk_text(pid: String) -> String:
	if werke_fuer(pid).is_empty() and pid in GROSS:
		return "dein Technikwerk (erst bauen: Bauen, ab 1990)"
	return " oder ".join(werke_fuer(pid).map(ort_name))   # immer das Gebaeude, nie der Name des Grundstuecks

func stueckzahl(werk: String) -> int:
	return int(WERKE[werk]["frei"]) / 2

const TEMPO := 1.0   # 26.12.2026 Kalender doppelt so schnell, in Minuten gleich; Erfindungen bauen geht doppelt so schnell (Wunsch des Nutzers 22.12.2026)

func dauer(werk: String, n: int) -> float:
	return clampf(n * 365.0 / float(WERKE[werk]["frei"]), 30.0, 365.0) / TEMPO

# Womit Max je Stueck rechnen kann (Auftrag, Vorrat, Lager, Export). Teure Ware (ueber LICENSE_TEUER) zaehlt
# gedaempft, wie bei den Lizenzen: Bauteile und Fachleute kosten dort am meisten (Wunsch des Nutzers 23.12.2026: weniger Einnahmen)
func _preis(pid: String) -> float:
	var p: float = float(map.PRODUCTS[pid][1])
	return p if p <= map.LICENSE_TEUER else sqrt(map.LICENSE_TEUER * p)

# Worauf der Lagerplatz wartet, z. B. „60 × Dynamos“
func bestellt_text() -> String:
	var l: Array = []
	for a in auftraege:
		if a["art"] == "vorrat" and not map.filt.FILTER.has(a["pid"]):
			l.append("%d × %s" % [int(a["n"]), map.PRODUCTS[a["pid"]][0]])
	return ", ".join(l)

# Auf Vorrat geht nur, was noch ins Lager passt
func vorrat_stueck(werk: String) -> int:
	return clampi(lager_platz() - lager_belegt(), 0, stueckzahl(werk))

# Herstellung auf Vorrat: die Haelfte vom Verkaufspreis, im eigenen Werk nur 30 %
func kosten(werk: String, pid: String) -> float:
	return roundf(vorrat_stueck(werk) * _preis(pid) * (0.3 if werk in EIGENE else 0.5))

# Gewinn bei einem Kundenauftrag, Anteil am Preis je Jahrzehnt
const ANTEIL := {1980: 0.10, 1990: 0.16, 2000: 0.15, 2010: 0.05, 2020: 0.04, 2030: 0.03}   # im eigenen Werk das Doppelte
var verdient := 0.0       # nur fuer den Bericht der Simulation

func auftrag_gewinn(werk: String, pid: String, n: int) -> float:
	var anteil: float = ANTEIL[clampi(map._year() / 10 * 10, 1980, 2030)]
	if float(map.PRODUCTS[pid][1]) <= map.LICENSE_TEUER:   # bei billiger Ware muss mehr bleiben, als das Material kostet
		anteil = maxf(0.10, anteil)
	return roundf(n * _preis(pid) * anteil * (2.0 if werk in EIGENE else 1.0) * map.gewinn_faktor())

func gewinn(werk: String, pid: String) -> float:
	return auftrag_gewinn(werk, pid, stueckzahl(werk))

# Seit 1990 hat jede Erfindung ihr Werk: Lagerhalle und Gewerbehalle sagen, welches (Wunsch des Nutzers 26.12.2026)
func wer_liste() -> Array:
	var l: Array = []
	for pid in map.researched:
		if pid == "stahl" or map.filt.FILTER.has(pid) or map.sold.has(pid) or not map._aktiv(pid) or not map._nur_produktion(pid):
			continue
		var nm: String = String(map.PRODUCTS[pid][0])
		if auftraege.any(func(a): return a["pid"] == pid):
			l.append(["info|info", "⏳ %s: wird gerade gebaut" % nm, false])
			continue
		var werke: Array = werke_fuer(pid)
		if werke.is_empty():   # das geht nur in einem eigenen Werk, das noch fehlt
			var eigen: Array = EIGENE.filter(func(w): return kann(w, pid) and map.NEW_BUILDINGS.has(w))
			if not eigen.is_empty():
				l.append(["bauen|" + String(eigen[0]), "🔒 %s: erst %s bauen" % [nm, werk_name(eigen[0])], true])
			continue
		for w in werke:   # jeder Ort einzeln zum Auswaehlen (Wunsch des Nutzers 26.12.2026)
			l.append(["geh|" + w, ("🏭 %s: %s (ausgebucht)" if voll(w) else "🏭 %s: %s") % [nm, ort_name(w)], true])
	if l.is_empty():
		l.append(["info|info", "Noch keine Erfindung zum Herstellen.", false])
	return l

func wer_geh(code: String) -> String:
	var teile: PackedStringArray = code.split("|")
	if teile[0] == "geh":
		map.zum_werk(werk_ziel(teile[1]))
	elif teile[0] == "bauen":
		map.zum_bauen(teile[1])
	return ""

# Liste fuer den Dialog im Werk: [id, Text, waehlbar]
func liste(werk: String) -> Array:
	var unten: Array = in_arbeit(werk)   # steht unter den Bestellungen
	if voll(werk):
		var wartet: Array = produkte(werk).map(func(pid): return ["info|info", "🔒 %s: sobald wieder ein Platz frei ist" % map.PRODUCTS[pid][0], false])
		return [["info|info", "⛔ Ausgebucht: " + voll_satz(werk).replace("Wir sind ausgebucht! ", ""), false]] + wartet + unten
	var l: Array = []
	var n: int = stueckzahl(werk)
	for pid in produkte(werk):
		var nm: String = String(map.PRODUCTS[pid][0])
		var f: Dictionary = fehlt_stoff(pid, n)
		if not f.is_empty():   # erst das Material, dann die Produktion
			var sk: float = stoff_kosten(f)
			l.append([pid + "|material", "🧱 %s: erst Material. Es fehlen %s · zukaufen für %d EUR" % [nm, stoff_text(f), int(sk)], map._money_ok(sk)])
			continue
		if int(auftrag_jahr.get(pid, 0)) != map._year():
			l.append([pid + "|auftrag", "📋 Auftrag: %d × %s · Gewinn %d EUR" % [n, nm, int(gewinn(werk, pid))], true])
		if not hat_lager():
			l.append([pid + "|info", "🔒 %s auf Vorrat: dafür brauchst du eine Lagerhalle" % nm, false])
		elif vorrat_stueck(werk) <= 0 and lager_summe() < lager_platz():   # noch nicht voll, aber schon verplant
			l.append([pid + "|info", "🔒 %s auf Vorrat: kein Platz, er ist reserviert für %s." % [nm, bestellt_text()], false])
		elif vorrat_stueck(werk) <= 0:
			l.append([pid + "|info", "🔒 %s auf Vorrat: das Lager ist voll. Erweitere die Lagerhalle, baue einen Verkaufsladen oder warte." % nm, false])
		else:
			var k: float = kosten(werk, pid)
			l.append([pid + "|vorrat", "📦 Auf Vorrat: %d × %s · kostet %d EUR" % [vorrat_stueck(werk), nm, int(k)], map._money_ok(k)])
	if l.is_empty():
		l.append(["info|info", "Hier gibt es gerade nichts zu bauen. Erfinde etwas Passendes!", false])
	return l + unten

func bestellen(werk: String, code: String) -> String:
	if code == "halle|erweitern":
		return map.halle_erweitern(werk)
	var teile: PackedStringArray = code.split("|")
	var pid: String = teile[0]
	var art: String = teile[1]
	if art == "info" or voll(werk):
		return "Eins nach dem anderen. Mehr Platz habe ich gerade nicht."
	if art == "material":
		var f: Dictionary = fehlt_stoff(pid, stueckzahl(werk))
		if not map._pay(stoff_kosten(f)):
			return "Dafür reicht das Geld nicht."
		for s in f:
			map.mat._liefern(s, int(f[s]))
		map._rebuild_hand(true)
		return "Das Material ist da. Jetzt können wir %s bauen." % map.PRODUCTS[pid][0]
	var n: int = stueckzahl(werk) if art == "auftrag" else vorrat_stueck(werk)
	if n <= 0:
		return "Dein Lager ist voll. Erweitere die Lagerhalle oder warte, bis etwas verkauft ist."
	if not fehlt_stoff(pid, n).is_empty():
		return "Erst das Material: %s." % stoff_text(fehlt_stoff(pid, n))
	var nm: String = String(map.PRODUCTS[pid][0])
	var zeit: float = dauer(werk, n)
	var text := ""
	if art == "auftrag":
		auftrag_jahr[pid] = map._year()
		var kunde: String = map.ideen.kunde(pid)
		if kunde == "":
			kunde = KUNDEN[randi() % KUNDEN.size()]
		text = "Abgemacht. Besteller: %s, %d × %s. Lieferzeit: %s. Danach bekommst du %d Euro Gewinn." % [kunde, n, nm, map._tage_text(zeit), int(gewinn(werk, pid))]
	else:
		var k: float = kosten(werk, pid)
		if not map._pay(k):
			return "Dafür reicht das Geld nicht."
		map.projekte.hergestellt(pid, k)
		text = "Abgemacht. %d × %s kommen in dein Lager. Lieferzeit: %s. Das macht %d Euro." % [n, nm, map._tage_text(zeit), int(k)]
	if map._nur_produktion(pid):   # das Material wird verbaut
		for s in stoffe(pid):
			map.mat.bestand[s] = maxi(0, int(map.mat.bestand.get(s, 0)) - int(ceil(float(n) / stoffe(pid).size())))
	auftraege.append({"werk": werk, "pid": pid, "n": n, "art": art, "rest": zeit})
	map._rebuild_hand(true)
	return text

# Zeit vergeht: fertige Auftraege ausliefern
func vor(tage: float) -> void:
	for a in auftraege.duplicate():
		a["rest"] = float(a["rest"]) - tage
		if float(a["rest"]) > 0.0:
			continue
		auftraege.erase(a)
		var pid: String = a["pid"]
		var n: int = int(a["n"])
		var nm: String = String(map.PRODUCTS[pid][0])
		gefertigt[pid] = true
		if a["art"] == "auftrag":
			var g: float = auftrag_gewinn(a["werk"], pid, n)
			verdient += g
			if map.dash != null:
				map.dash.player_capital += g
				map.dash.update_dashboard_ui()
			map.projekte.buche(pid, n, g, g)
			map._show_toast("Geliefert: %d × %s. Du verdienst %d EUR." % [n, nm, int(g)])
		else:
			lager[pid] = int(lager.get(pid, 0)) + n
			if map.filt.FILTER.has(pid):
				map._show_toast("%s ist fertig und liegt im Lager." % nm)
				if map._ki != null:   # K.I. sagt immer, wo er sich verkauft (Wunsch des Nutzers 22.12.2026)
					var satz: String = "🧯 Max, %d × %s ist fertig! %s" % [n, nm, map.filt.wo_verkaufen(pid)]
					var ziel_werk: Dictionary = map.filt.bestes_werk(pid)
					if ziel_werk.is_empty():
						map._ki.zeige(satz)
					else:   # die Meldung bleibt, bis Max sie liest, und fuehrt zum Werk (Wunsch des Nutzers 28.12.2026)
						map._ki.wichtig(satz, "📍 Zeig mir: %s" % ziel_werk["name"], map._ansehen.bind(String(ziel_werk["id"])))
						if not map._ki_gesagt.has("filter_fertig"):   # beim ersten Filter spricht K.I. von selbst
							map._ki_gesagt["filter_fertig"] = true
							map._ki_oeffnen = true
			else:
				map._show_toast("Im Lager angekommen: %d × %s." % [n, nm])
				# K.I. sagt gleich alles: was jetzt passiert und wo es sich verkauft (Wunsch des Nutzers)
				if map._ki != null:
					var wege: Array = ["In der Stadt verkaufen sich etwa %d im Monat von selbst aus deinem Lager." % absatz()]
					if map._owned_of_type("verkaufsladen").is_empty():
						wege.append("Mit einem Verkaufsladen (Bauen) gehen dreimal so viele weg.")
					if not map._owned_of_type("handelsfirma").is_empty():
						wege.append("Alles auf einmal verkauft Marco in deiner Import-Export-Firma ins Ausland.")
					map._ki.zeige("📦 Max, %d × %s liegen jetzt in deinem Lager. %s" % [n, nm, " ".join(wege)])
		map._rebuild_hand(true)

# So viele Stueck je Ware verkaufen sich im Monat (bei 6.000 Einwohnern etwa 20).
# Mit dem Verkaufsladen dreimal so viele, jede Ausbaustufe noch einmal so viele dazu.
func absatz() -> int:
	var n: int = maxi(2, int(map.population / 25.0 / 12.0))
	var laden: Dictionary = map._owned_of_type("verkaufsladen")
	return n if laden.is_empty() else n * (2 + int(laden["level"]))

# Was im Lager liegt und wie es weggeht (Lagerhalle und Verkaufsladen)
func regal() -> Array:
	var l: Array = []
	for pid in lager:
		var weg: String = "Filter: biete ihn einem Werk an" if map.filt.FILTER.has(pid) else ("veraltet, will keiner mehr" if not map._aktiv(pid) else "%d verkaufen sich im Monat" % mini(int(lager[pid]), absatz()))
		l.append([pid, "%d × %s · %s" % [int(lager[pid]), map.PRODUCTS[pid][0], weg], false])
	return l

# So viel Geld bringt das Lager in diesem Monat (fuer die Uebersicht)
func verkauf_monat() -> float:
	if not hat_lager():
		return 0.0
	var sum := 0.0
	for pid in lager:
		if not map.filt.FILTER.has(pid) and map._aktiv(pid):
			sum += mini(int(lager[pid]), absatz()) * _preis(pid)
	return sum * map.gewinn_faktor()

# Jeden Monat verkauft sich ein Teil aus dem Lager (mehr Einwohner = mehr Kaeufer)
func monat() -> void:
	if not hat_lager():
		return
	var nachfrage: int = absatz()
	var erloes := 0.0
	for pid in lager.keys():
		if map.filt.FILTER.has(pid):
			continue   # Filter verkauft Max selbst an die Fabriken
		if not map._aktiv(pid):
			continue   # veraltet: bleibt liegen
		var stueck: int = mini(int(lager[pid]), nachfrage)
		var geld: float = stueck * _preis(pid) * map.gewinn_faktor()
		erloes += geld
		map.projekte.buche(pid, stueck, geld, geld - map.projekte.entnommen(pid, stueck))
		lager[pid] = int(lager[pid]) - stueck
		if int(lager[pid]) <= 0:
			lager.erase(pid)
	if erloes > 0.0 and map.dash != null:
		map.dash.player_capital += erloes
		map.dash.update_dashboard_ui()
