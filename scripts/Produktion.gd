extends RefCounted
# Max laesst seine Erfindungen in den Werken bauen:
#  "auftrag": ein Kunde hat bestellt, das Werk liefert direkt, Max bekommt seinen Gewinn bei Lieferung
#  "vorrat":  Max zahlt die Herstellung voraus, die Ware kommt ins Lager und verkauft sich nach und nach

# Hallen und Lager (Wunsch des Nutzers 29.12.2026): Gebaut wird in Montagehallen, Lager lagern nur.
# Jede Halle laesst sich einmal erweitern, bei jedem Lager kann Max dreimal dazubauen (map._max_stufe); alte Staende behalten, was sie haben.
const LAGER := {"lagerhalle": 20, "lager_gross": 60, "zentrallager": 200}   # Plaetze je Stufe, alle Lager zaehlen zusammen
const AUSBAU := {"montage_klein": [1, 2], "montagewerk": [2, 4], "technikwerk": [2, 4]}   # Auftraege gleichzeitig: neu und erweitert
# frei: so viele Stueck pro Jahr hat das Werk fuer Max uebrig. Wie viele Auftraege gleichzeitig gehen: GLEICHZEITIG,
# Max' Hallen mit Ausbaustufen eine mehr je Stufe.
const WERKE := {
	"gewerbe": {"name": "Werkstatt", "frei": 150},
	"montage_klein": {"name": "Montagehalle klein", "frei": 150},   # baut dasselbe wie die Werkstatt
	"lagerhalle": {"name": "Lagerhalle klein", "frei": 150},   # nur in alten Staenden, bis die erste Montagehalle steht (lager_baut)
	"giesserei": {"name": "Stahlwerk", "frei": 60},
	"glashuette": {"name": "Glashütte", "frei": 120},
	"zementwerk": {"name": "Zementwerk", "frei": 100},
	"fabrik": {"name": "Alte Fabrik", "frei": 200},
	"montagewerk": {"name": "Montagehalle groß", "frei": 500},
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
# Grosses (Wunsch des Nutzers 1.1.2027: "LKW nur in Fabrik oder grosser Montagehalle, alles was groesser ist"): Fahrzeuge,
# grosse Windkraft, Haus-Bausaetze, Pools. Nur Technikwerk, grosse Montagehalle und die Fachfabrik bauen das.
const GROSS := ["ebike", "hybridauto", "dreiliter", "hybridbus", "eauto", "pluginhybrid", "etaxi", "ebus", "autobus", "wasserstoffzug", "eflug",
	"windrad", "rotorblatt", "gearless", "turbine5", "turbine8", "niedrigenergiehaus", "plusenergie", "naturpool", "raumsolarantenne", "fusionsmagnet", "fusionproto"]
# Grosse Produkte (Wunsch des Nutzers 2.1.2027): wenige Stueck, echter Preis, viel mehr Gewinn je Stueck.
# [Preis je Stueck in Euro, Stueck im Monat (Serie), Gewinn je Stueck nach Material]
const GROSS_WERT := {
	"ebike": [30000, 10, 250], "hybridauto": [18000, 15, 400], "dreiliter": [15000, 15, 300], "hybridbus": [350000, 2, 3000],
	"eauto": [30000, 15, 400], "pluginhybrid": [35000, 12, 500], "etaxi": [40000, 10, 700], "ebus": [550000, 2, 4500],
	"autobus": [600000, 2, 5000], "wasserstoffzug": [5000000, 1, 12000], "eflug": [8000000, 1, 15000],
	"windrad": [3000, 15, 200], "rotorblatt": [150000, 4, 900], "gearless": [300000, 2, 1800], "turbine5": [6000000, 1, 8000],
	"turbine8": [12000000, 1, 12000], "niedrigenergiehaus": [150000, 3, 1500], "plusenergie": [300000, 2, 3000],
	"naturpool": [25000, 6, 700], "raumsolarantenne": [20000000, 1, 20000], "fusionsmagnet": [15000000, 1, 18000],
	"fusionproto": [50000000, 1, 25000],
}
const GROSS_MONATE := 6   # ein Kundenauftrag ist die Menge eines halben Jahres
# Werke, die alles bauen, was aus ihrem Material besteht (zusaetzlich zu SPEZIAL): Stahl, Glas, Holz
const AUS_STOFF := {"giesserei": "stahl", "glashuette": "glas", "saegewerk": "holz"}
# Max' eigene Fachfabriken (nur wenn gebaut): bauen Erfindungen aus ihrem Fach
const FACH := {
	"fahrradfabrik": ["dynamo", "nabendynamo", "alurad", "pedelec", "fahrradanhaenger", "lastenrad", "eroller", "kurierrad", "paketrad"],
	"windradfabrik": ["miniwind", "windrad", "rotorblatt", "gearless", "turbine5", "turbine8", "dachwindrad", "windpumpe"],
	"eautowerk": ["ebike", "hybridauto", "dreiliter", "hybridbus", "eauto", "pluginhybrid", "etaxi", "ebus", "wallbox", "autobus", "wasserstoffzug"],
}
# Das Hybrid-Werk baut erst nur das; alles aus FACH["eautowerk"] erst nach dem Umbau zum E-Auto-Werk
const HYBRID := ["ebike", "hybridauto", "dreiliter", "hybridbus"]
# Was in Max' Fachgeschaeften steht: das verkauft sich dreimal so oft (Wunsch des Nutzers 2.1.2027)
const LADEN := {
	"radladen": ["dynamo", "nabendynamo", "alurad", "pedelec", "fahrradanhaenger", "lastenrad", "eroller", "kurierrad", "paketrad"],
	"autohaus": ["ebike", "hybridauto", "dreiliter", "eauto", "pluginhybrid", "etaxi", "wallbox"],
}
# Roboter fuer Haus und Garten (Wunsch des Nutzers 31.12.2026): bauen alle Montagehallen und das Technikwerk
const ROBOTER := ["poolroboter", "saugroboter", "maehroboter", "beetroboter", "haushelfer"]
# Wer baut was? Alles, was hier nicht steht, bauen Montagewerk und Werkstatt.
var SPEZIAL := {
	"gewerbe": ["windpumpe", "recyclingpapier", "algenduenger"] + ROBOTER,
	"saegewerk": ["kompostbox"],   # aus Holz, bei Sepp (Wunsch des Nutzers)
	"giesserei": ["waermetauscher", "windrad", "turbine5", "turbine8", "gearless", "kwk", "h2tank", "fusionsmagnet"],
	"glashuette": ["sparlampe", "solarwasser", "solarkollektor", "dreifachglas", "vakuumroehre", "solarmodul", "duennschicht", "perowskit"],
	"zementwerk": ["daemmplatte", "betonspeicher", "hanfbeton", "gruenzement", "heilbeton"],
}
var MONTAGE := ["sparlampe", "led", "solarrechner", "solarlader", "thermostat", "ebike", "wechselrichter", "smartmeter"] + ROBOTER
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
	"pelletkessel": ["stahl", "holz"], "hanfdaemm": ["holz"], "lastenrad": ["holz", "stahl"], "thermobox": ["kunststoff"], "kurierrad": ["stahl", "elektronik"], "paketrad": ["stahl", "elektronik"], "alurad": ["stahl"], "nabendynamo": ["stahl", "elektronik"], "pedelec": ["stahl", "elektronik"], "fahrradanhaenger": ["holz", "stahl"],
}
const KUNDEN := ["die Stadtwerke", "das Rathaus", "ein Händler aus der Nachbarstadt", "eine Baugenossenschaft"]

var map                               # BuildingMap
var auftraege: Array = []             # {werk, pid, n, art, rest (Tage)}
var lager: Dictionary = {}            # Erfindung -> Stueck im Lager
var gefertigt: Dictionary = {}        # Erfindung -> true, sobald einmal gebaut
var auftrag_jahr: Dictionary = {}     # Erfindung -> Jahr des letzten Kundenauftrags
var serien: Array = []                 # Serienvertraege: {werk, pid, n (Stueck je Monat), rest (Monate)}
var modelle: Dictionary = {}           # Erfindung -> so viele Serien sind ausgelaufen

func _init(karte = null) -> void:
	map = karte

func speichern() -> Dictionary:
	return {"auftraege": auftraege, "lager": lager, "gefertigt": gefertigt, "auftrag_jahr": auftrag_jahr, "serien": serien, "modelle": modelle}

func laden(d: Dictionary) -> void:
	auftraege = d.get("auftraege", [])
	lager = d.get("lager", {})
	gefertigt = d.get("gefertigt", {})
	auftrag_jahr = d.get("auftrag_jahr", {})
	serien = d.get("serien", [])
	modelle = d.get("modelle", {})
	for s in serien:   # alte Serien grosser Produkte auf die neuen, kleinen Stueckzahlen
		if GROSS_WERT.has(s["pid"]):
			s["n"] = int(GROSS_WERT[s["pid"]][1])

func gross_wert(pid: String) -> bool:
	return GROSS_WERT.has(pid) and map._nur_produktion(pid)

# So viel bringt ein Stueck aus dem Lager (oder im Export), Material eingerechnet
func lager_wert(pid: String) -> float:
	if gross_wert(pid):
		return float(GROSS_WERT[pid][2]) + _stoff_liste(pid, 1)
	var w: float = _preis(pid) * map.gewinn_faktor()
	if map._nur_produktion(pid):   # wie beim Kunden: das Material zahlt der Kaeufer mit (2.1.2027, echte Materialpreise)
		w += _stoff_liste(pid, 100) / 100.0
	return w

func ist_ewerk() -> bool:
	var o: Dictionary = map._owned_of_type("eautowerk")
	return map._year() >= map.E_WERK_AB if o.is_empty() else bool(o.get("ewerk", false))

func werk_name(werk: String) -> String:
	if werk == "eautowerk":
		return "E-Auto-Werk" if ist_ewerk() else "Hybrid-Werk"
	return String(WERKE[werk]["name"]) if WERKE.has(werk) else "Deine Halle"

func hat_lager() -> bool:
	return LAGER.keys().any(func(t): return not map._owned_of_type(t).is_empty())

# In alten Staenden baut die Lagerhalle noch, bis Max' erste Montagehalle steht
func lager_baut() -> bool:
	return map._ki_gesagt.has("lager_baut") and not map._owned_of_type("lagerhalle").is_empty() \
		and map._owned_of_type("montage_klein").is_empty() and map._owned_of_type("montagewerk").is_empty()

# Kann Max in diesem Werk ueberhaupt bestellen?
func da(werk: String) -> bool:
	if werk == "lagerhalle":
		return lager_baut()
	return not braucht_besitz(werk) or not map._owned_of_type(werk).is_empty()

# Eigene Hallen, in denen Max Filter baut
func filter_hallen() -> Array:
	return ["montagewerk", "montage_klein", "lagerhalle"].filter(da)

# So viele Stueck im Jahr schafft das Werk; vor 1990 gibt es noch keine grossen Serien
func frei(werk: String) -> int:
	return 200 if werk == "montagewerk" and map._year() < 1990 else int(WERKE[werk]["frei"])

# Bringt das eigene Werk hier doppelt so viel Gewinn? Die grosse Montagehalle ab 1990 bei Elektrogeraeten
func doppelt(werk: String, pid: String) -> bool:
	if werk == "montagewerk":
		return map._year() >= 1990 and pid in MONTAGE
	return werk in EIGENE

# Lagerplaetze je Stueck (Wunsch des Nutzers 2.1.2027): Grosses braucht viel Platz und passt nur in ein grosses Lager
const PLATZ_RIESIG := ["hybridbus", "ebus", "autobus", "wasserstoffzug", "eflug", "rotorblatt", "gearless", "turbine5",
	"turbine8", "niedrigenergiehaus", "plusenergie", "raumsolarantenne", "fusionsmagnet", "fusionproto"]
const GROSSE_LAGER := ["lager_gross", "zentrallager"]

func platz_je(pid: String) -> int:
	if pid in PLATZ_RIESIG:
		return 20
	return 5 if pid in GROSS else 1

func stueck_summe() -> int:
	var n := 0
	for pid in lager.keys():
		if not map.filt.FILTER.has(pid):
			n += int(lager[pid])
	return n

# So viele Stueck dieser Ware passen noch hinein (mit dem, was schon unterwegs ist)
func frei_fuer(pid: String) -> int:
	var frei_plaetze: int = lager_platz() - lager_belegt()
	if pid in GROSS:
		var gross := 0
		for t in eigene_lager():
			if t in GROSSE_LAGER:
				gross += platz_in(t)
		for p in lager:
			if p in GROSS:
				gross -= int(lager[p]) * platz_je(p)
		for a in auftraege:
			if a["art"] == "vorrat" and a["pid"] in GROSS:
				gross -= int(a["n"]) * platz_je(a["pid"])
		frei_plaetze = mini(frei_plaetze, gross)
	return maxi(0, frei_plaetze) / platz_je(pid)

func lager_summe() -> int:
	var n := 0
	for pid in lager.keys():
		if not map.filt.FILTER.has(pid):   # Filter sind Werkzeug fuers Werk und brauchen keinen Lagerplatz
			n += int(lager[pid]) * platz_je(pid)
	return n

# Im Lager und schon dorthin unterwegs
func lager_belegt() -> int:
	var n := lager_summe()
	for a in auftraege:
		if a["art"] == "vorrat" and not map.filt.FILTER.has(a["pid"]):
			n += int(a["n"]) * platz_je(a["pid"])
	return n

func laufende(werk: String) -> Array:
	return auftraege.filter(func(a): return a["werk"] == werk)

func _stufe(t: String) -> int:
	return maxi(1, int(map._owned_of_type(t).get("level", 1)))

# So viele Auftraege schafft das Werk gleichzeitig
func plaetze(werk: String) -> int:
	return hallen_plaetze(werk, _stufe(werk)) + int(map.werk_ma.get(werk, 0))   # dazu die Arbeiter im Werk

func hallen_plaetze(werk: String, stufe: int) -> int:
	if AUSBAU.has(werk):
		return int(AUSBAU[werk][clampi(stufe, 1, 2) - 1]) if stufe <= 2 else maxi(int(AUSBAU[werk][1]), stufe + 1)   # alte Staende: Stufe 4 hatte 5
	return int(GLEICHZEITIG_WERK.get(werk, GLEICHZEITIG)) + (stufe - 1 if werk == "lagerhalle" else 0)

# Grosse Dinge (Wunsch des Nutzers 2.1.2027) brauchen drei Plaetze und mindestens drei Arbeiter im Werk
const GROSS_PLAETZE := 3
const GROSS_LEUTE := 3

func braucht_plaetze(pid: String) -> int:
	return GROSS_PLAETZE if pid in GROSS else 1

func belegt(werk: String) -> int:
	var n := 0
	for a in laufende(werk) + serien_in(werk):
		n += braucht_plaetze(a["pid"])
	return n

func voll(werk: String) -> bool:
	return belegt(werk) >= plaetze(werk)

# "" = das grosse Ding kann hier gebaut werden, sonst was fehlt
func gross_sperre(werk: String, pid: String) -> String:
	if not pid in GROSS:
		return ""
	if int(map.werk_ma.get(werk, 0)) < GROSS_LEUTE:
		return map.tr("Dafür brauchst du %d Arbeiter in diesem Werk, jetzt sind es %d.") % [GROSS_LEUTE, int(map.werk_ma.get(werk, 0))]
	if plaetze(werk) - belegt(werk) < GROSS_PLAETZE:
		return map.tr("Dafür müssen %d Plätze frei sein. Warte, bis etwas fertig ist, oder erweitere die Halle.") % GROSS_PLAETZE
	return ""

# Beschriftung fuer den Knopf in der Halle: wie voll ist dieses Lager?
func lager_kurz(t: String) -> String:
	var h: Dictionary = verteilt()[t]
	var kommt: int = int(h["belegt"]) - int(h["summe"])   # bestellt, aber noch nicht da
	if int(h["belegt"]) == 0:
		return "📦 Lager: leer (%d Plätze)" % int(h["platz"])
	if kommt > 0:
		return "📦 Lager: %d von %d Plätzen belegt, %d Stück kommen noch" % [int(h["summe"]), int(h["platz"]), kommt]
	return "📦 Lager: %d von %d Plätzen belegt" % [int(h["summe"]), int(h["platz"])]

func eigene_lager() -> Array:   # das groesste zuerst
	var l: Array = LAGER.keys().filter(func(t): return not map._owned_of_type(t).is_empty())
	l.sort_custom(func(x, y): return LAGER[x] > LAGER[y])
	return l

func platz_in(t: String) -> int:
	return int(LAGER[t]) * _stufe(t)

# Was liegt in welchem Lager? (Wunsch des Nutzers 30.12.2026: Klein und gross sahen aus wie ein einziges.) Gemerkt wird nur
# die Summe je Ware; verteilt wird immer gleich, das groesste Lager zuerst. Filter brauchen keinen Platz.
# Je Lager: platz, summe (liegt da), belegt (mit dem, was noch kommt), da {Ware: Stueck}, kommt {Ware: Stueck}
func verteilt() -> Dictionary:
	var h := {}
	var orte: Array = eigene_lager()
	for t in orte:
		h[t] = {"platz": platz_in(t), "summe": 0, "belegt": 0, "da": {}, "kommt": {}}
	if orte.is_empty():
		return h
	for pid in lager:
		_lege(h, orte, pid, int(lager[pid]), "da")
	for a in auftraege:
		if a["art"] != "auftrag":
			_lege(h, orte, a["pid"], int(a["n"]), "kommt")
	return h

func _lege(h: Dictionary, orte: Array, pid: String, n: int, was: String) -> void:
	var filter: bool = map.filt.FILTER.has(pid)
	if pid in GROSS and orte.any(func(t): return t in GROSSE_LAGER):
		orte = orte.filter(func(t): return t in GROSSE_LAGER)
	var pj: int = 1 if filter else platz_je(pid)
	for t in orte:
		if n <= 0:
			return
		var e: Dictionary = h[t]
		var hin: int = n if filter or t == orte[-1] else mini(n, (int(e["platz"]) - int(e["belegt"])) / pj)   # was zu viel ist, liegt im letzten
		if hin <= 0:
			continue
		e[was][pid] = int(e[was].get(pid, 0)) + hin
		n -= hin
		if not filter:
			e["belegt"] += hin * pj
			if was == "da":
				e["summe"] += hin * pj

func lager_platz() -> int:
	var n := 0
	for t in LAGER:
		if not map._owned_of_type(t).is_empty():
			n += platz_in(t)
	return n

# Was liegt im Lager, was ist reserviert, was ist noch frei? (Wunsch des Nutzers 29.12.2026, beim Antippen und im Raum)
func lager_zeilen(t: String) -> Array:
	var l: Array = []
	var h: Dictionary = verteilt().get(t, {})
	if h.is_empty():
		return l
	for pid in h["da"]:
		l.append(("🧯 %d × %s" if map.filt.FILTER.has(pid) else "📦 %d × %s") % [int(h["da"][pid]), map.PRODUCTS[pid][0]])
	if l.is_empty():
		l.append("📦 Noch nichts gelagert")
	for pid in h["kommt"]:
		if not map.filt.FILTER.has(pid):
			l.append("🔒 Reserviert: %d × %s" % [int(h["kommt"][pid]), map.PRODUCTS[pid][0]])
	l.append("✅ Noch frei: %d von %d Plätzen" % [maxi(0, int(h["platz"]) - int(h["belegt"])), int(h["platz"])])
	if eigene_lager().size() > 1:
		l.append("📦 Alle Lager zusammen: %d Plätze" % lager_platz())
	return l

# Knopf zum Erweitern, fuer Hallen und Lager gleich
func ausbau_zeile(t: String) -> Array:
	var o: Dictionary = map._owned_of_type(t)
	if o.is_empty():
		return []
	if map._im_umbau(o):
		return [["info|info", "🏗️ Die Halle wird gerade erweitert, noch %s." % map._tage_text(float(o["modern_left"])), false]]
	if int(o.get("level", 1)) >= map._max_stufe(t):
		return []
	return [["halle|erweitern", "🏗️ Halle erweitern: %s · einmalig %d EUR" % [ausbau_text(t), int(map.halle_preis(t))], true]]

func ausbau_text(t: String) -> String:
	if LAGER.has(t):
		return "%d Plätze mehr" % int(LAGER[t])
	return "dann gehen %s gleichzeitig" % auftraege_text(hallen_plaetze(t, _stufe(t) + 1) + int(map.werk_ma.get(t, 0)))

func auftraege_text(n: int) -> String:
	return "1 Auftrag" if n == 1 else "%d Aufträge" % n

# Satz, wenn alle Plaetze belegt sind: ausgebucht, und wann der naechste frei wird
func voll_satz(werk: String) -> String:
	var l: Array = laufende(werk)
	if l.is_empty() and not serien_in(werk).is_empty():
		return "Alle Plätze sind mit Serien belegt. Beende eine oder erweitere die Halle."
	var frueh: float = INF
	for a in l:
		frueh = minf(frueh, float(a["rest"]))
	return "Wir sind ausgebucht! %s schon. %s" % [
		"1 Auftrag läuft" if l.size() == 1 else "%d Aufträge laufen" % l.size(),
		("Noch %s, dann kannst du den nächsten starten." % map._tage_text(frueh)) if frueh < INF else ""] + (" Oder erweitere die Halle." if not ausbau_zeile(werk).is_empty() else "")

# ---- Auftrag abbrechen (Wunsch des Nutzers 30.12.2026): erst nachfragen, dann ist der Platz frei, Material und Geld sind weg ----
func _nummer(a: Dictionary) -> int:
	if not a.has("nr"):
		var hoch := 0
		for b in auftraege:
			hoch = maxi(hoch, int(b.get("nr", 0)))
		a["nr"] = hoch + 1
	return int(a["nr"])

func _mit_nummer(nr: int) -> Dictionary:
	for a in auftraege:
		if nr > 0 and int(a.get("nr", 0)) == nr:   # 0 = nach keinem gefragt
			return a
	return {}

func weg_satz(a: Dictionary) -> String:
	if a["art"] != "auftrag":
		return "Wirklich abbrechen? Dein Geld und das Material bekommst du nicht zurück."
	return "Wirklich abbrechen? Das Material ist dann weg, und den Gewinn bekommst du nicht." if map._nur_produktion(a["pid"]) else "Wirklich abbrechen? Den Gewinn bekommst du dann nicht."

func weg(nr: int) -> String:
	var a: Dictionary = _mit_nummer(nr)
	if a.is_empty():
		return "Der Auftrag ist schon fertig."
	var pid: String = a["pid"]
	if a["art"] == "auftrag":
		if int(auftrag_jahr.get(pid, 0)) == map._year():
			auftrag_jahr.erase(pid)   # der Kunde darf im selben Jahr noch einmal bestellen
	else:
		map.projekte.entnommen(pid, int(a["n"]))
	auftraege.erase(a)
	map._rebuild_hand(true)
	return "Abgebrochen. Der Platz ist frei, du kannst etwas Neues bestellen."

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

# Material (2.1.2027, Wunsch des Nutzers: es muss mit der Stueckzahl mitwachsen): je Stueck ein Rezept in kg und Chips,
# mal die Menge. Vor 1990 braucht es keines. Die Einheiten sind billig (Material.SORTEN), so kostet es je Stueck
# hoechstens ein Fuenftel vom Verkaufspreis.
const REZEPT := {
	"windrad": {"stahl": 600, "kunststoff": 100, "elektronik": 40},
	"alurad": {"stahl": 14},
	"biodieselmotor": {"kunststoff": 15, "elektronik": 10},
	"brennwert": {"stahl": 45, "elektronik": 8},
	"dreifachglas": {"glas": 30, "holz": 10},
	"plastikrecycler": {"kunststoff": 20, "elektronik": 10},
	"solarmodul": {"glas": 12, "elektronik": 6},
	"sparlampe": {"glas": 1, "elektronik": 8},
	"waermerueck": {"stahl": 25, "kunststoff": 8},
	"naturpool": {"stahl": 200, "kunststoff": 120, "elektronik": 10},
	"ebike": {"stahl": 800, "kunststoff": 100, "elektronik": 50},
	"pelletpresse": {"stahl": 120, "holz": 30},
	"akku": {"kunststoff": 3, "elektronik": 12},
	"mehrwegbecher": {"stahl": 60, "kunststoff": 20},
	"wechselrichter": {"kunststoff": 5, "elektronik": 20},
	"gearless": {"stahl": 650, "elektronik": 73},
	"niedrigenergiehaus": {"holz": 1000, "glas": 250},
	"partikelfilter": {"stahl": 12, "kunststoff": 4},
	"aplusfridge": {"kunststoff": 25, "elektronik": 10},
	"hybridauto": {"stahl": 680, "kunststoff": 97, "elektronik": 59},
	"hybridbus": {"stahl": 810, "kunststoff": 130, "elektronik": 54},
	"poolroboter": {"kunststoff": 8, "elektronik": 8},
	"rotorblatt": {"kunststoff": 400, "glas": 600},
	"dreiliter": {"stahl": 600, "kunststoff": 100, "elektronik": 50},
	"nabendynamo": {"stahl": 1, "elektronik": 2},
	"pedelec": {"stahl": 18, "elektronik": 10},
	"waermepumpe": {"kunststoff": 20, "elektronik": 30},
	"pelletkessel": {"stahl": 150, "holz": 40},
	"fairlampe": {"kunststoff": 1, "elektronik": 3},
	"vakuumroehre": {"glas": 40, "stahl": 15},
	"biogasmodul": {"kunststoff": 40, "elektronik": 50},
	"led": {"kunststoff": 0.5, "elektronik": 4},
	"duennschicht": {"glas": 10, "elektronik": 12},
	"energierouter": {"kunststoff": 0.5, "elektronik": 8},
	"fussbodenheizung": {"kunststoff": 60, "elektronik": 10},
	"eauto": {"stahl": 700, "kunststoff": 120, "elektronik": 60},
	"turbine5": {"stahl": 720, "kunststoff": 190, "elektronik": 97},
	"windfern": {"kunststoff": 2, "elektronik": 30},
	"co2app": {"kunststoff": 0.2, "elektronik": 4},
	"hanfdaemm": {"holz": 100},
	"steckdose": {"kunststoff": 0.3, "elektronik": 3},
	"liion": {"kunststoff": 8, "elektronik": 40},
	"solarlader": {"kunststoff": 0.3, "elektronik": 3},
	"aerogel": {"kunststoff": 25, "elektronik": 4},
	"solartasche": {"kunststoff": 0.5, "elektronik": 3},
	"pluginhybrid": {"stahl": 800, "kunststoff": 150, "elektronik": 90},
	"smartmeter": {"kunststoff": 1, "elektronik": 12},
	"betonspeicher": {"kunststoff": 50, "elektronik": 15},
	"heimspeicher": {"kunststoff": 20, "elektronik": 60},
	"batteriezelle": {"kunststoff": 5, "elektronik": 30},
	"kwk": {"kunststoff": 40, "elektronik": 60},
	"thermostat": {"kunststoff": 0.4, "elektronik": 6},
	"etaxi": {"stahl": 680, "kunststoff": 150, "elektronik": 151},
	"wallbox": {"kunststoff": 4, "elektronik": 10},
	"dachwindrad": {"kunststoff": 12, "elektronik": 8},
	"eroller": {"kunststoff": 6, "elektronik": 10},
	"schnelllader": {"kunststoff": 60, "elektronik": 80},
	"solarradweg": {"kunststoff": 100, "elektronik": 80},
	"ebus": {"stahl": 1180, "kunststoff": 230, "elektronik": 103},
	"plusenergie": {"holz": 2500, "glas": 800},
	"lastenrad": {"holz": 15, "stahl": 25},
	"power2gas": {"kunststoff": 400, "elektronik": 80},
	"smarthome": {"kunststoff": 120, "elektronik": 24},
	"sortierkamera": {"kunststoff": 440, "elektronik": 88},
	"lithiumrecycling": {"kunststoff": 480, "elektronik": 97},
	"turbine8": {"stahl": 1090, "kunststoff": 340, "elektronik": 131},
	"brennstoffzelle": {"kunststoff": 560, "elektronik": 114},
	"saugroboter": {"kunststoff": 4, "elektronik": 20},
	"elektrolyseur": {"kunststoff": 580, "elektronik": 118},
	"maehroboter": {"kunststoff": 12, "elektronik": 30},
	"schwimmpv": {"kunststoff": 540, "elektronik": 108},
	"altbauwp": {"kunststoff": 540, "elektronik": 110},
	"h2tank": {"kunststoff": 610, "elektronik": 123},
	"kurierrad": {"stahl": 25, "elektronik": 12},
	"paketrad": {"stahl": 60, "elektronik": 20},
	"solarziegel": {"kunststoff": 550, "elektronik": 112},
	"thermobox": {"kunststoff": 3},
	"wasserstoffzug": {"stahl": 2870, "kunststoff": 280, "elektronik": 77},
	"balkonkraft": {"kunststoff": 5, "elektronik": 15},
	"festkoerper": {"kunststoff": 640, "elektronik": 128},
	"hanfbeton": {"holz": 300},
	"agritracker": {"kunststoff": 560, "elektronik": 114},
	"balkonspeicher": {"kunststoff": 8, "elektronik": 20},
	"perowskit": {"glas": 14, "elektronik": 20},
	"beetroboter": {"kunststoff": 20, "elektronik": 60},
	"kinetz": {"kunststoff": 650, "elektronik": 131},
	"plastikenzym": {"kunststoff": 720, "elektronik": 144},
	"recyclingroboter": {"kunststoff": 730, "elektronik": 147},
	"efuel": {"kunststoff": 770, "elektronik": 154},
	"gruenzement": {"kunststoff": 770, "elektronik": 156},
	"eflug": {"stahl": 1000, "kunststoff": 1000, "elektronik": 200},
	"autobus": {"stahl": 1760, "kunststoff": 390, "elektronik": 295},
	"co2modul": {"kunststoff": 730, "elektronik": 147},
	"haushelfer": {"kunststoff": 30, "elektronik": 150},
	"raumluft": {"kunststoff": 810, "elektronik": 164},
	"algenkraft": {"kunststoff": 800, "elektronik": 161},
	"solarroboter": {"kunststoff": 850, "elektronik": 171},
	"algenduenger": {"kunststoff": 220, "elektronik": 44},
	"bioplastik": {"kunststoff": 830, "elektronik": 168},
	"nanosolar": {"kunststoff": 830, "elektronik": 168},
	"fusionsmagnet": {"kunststoff": 970, "elektronik": 195},
	"quanten": {"kunststoff": 900, "elektronik": 180},
	"wasserrecycler": {"kunststoff": 200, "elektronik": 42},
	"fusionproto": {"kunststoff": 1030, "elektronik": 208},
	"wetterki": {"kunststoff": 900, "elektronik": 181},
	"photosynthese": {"kunststoff": 940, "elektronik": 188},
	"salzbatterie": {"kunststoff": 920, "elektronik": 186},
	"meeresplastik": {"kunststoff": 880, "elektronik": 176},
	"supraleiter": {"kunststoff": 860, "elektronik": 174},
	"heilbeton": {"kunststoff": 860, "elektronik": 174},
	"plasmaverwerter": {"kunststoff": 980, "elektronik": 197},
	"fassadenmodul": {"kunststoff": 950, "elektronik": 192},
	"raumsolarantenne": {"kunststoff": 1010, "elektronik": 203},
}

# So viel Material braucht der Auftrag: {Sorte: kg oder Chips}
func stoff_bedarf(_werk: String, pid: String, n: int) -> Dictionary:
	var f: Dictionary = {}
	if n <= 0 or not map._nur_produktion(pid):
		return f
	var rezept: Dictionary = REZEPT.get(pid, {})
	if rezept.is_empty():
		for s in stoffe(pid):
			rezept[s] = _preis(pid) * 0.1 / stoffe(pid).size() / float(map.mat.SORTEN[s]["preis"])
	for s in rezept:
		f[s] = maxi(1, ceili(n * float(rezept[s]) - 0.001))
	return f

# Listenpreis ohne den Rabatt der eigenen gruenen Quelle: Den zahlt der Kunde mit
func _stoff_liste(pid: String, n: int) -> float:
	var f: Dictionary = stoff_bedarf("", pid, n)
	var k := 0.0
	for s in f:
		k += f[s] * float(map.mat.SORTEN[s]["preis"])
	return roundf(k)

# Was davon noch fehlt
func fehlt_stoff(werk: String, pid: String, n: int) -> Dictionary:
	var f: Dictionary = stoff_bedarf(werk, pid, n)
	for s in f.keys():
		f[s] -= int(map.mat.bestand.get(s, 0))
		if f[s] <= 0:
			f.erase(s)
	return f

func stoff_kosten(f: Dictionary) -> float:
	var k := 0.0
	for s in f:
		k += f[s] * map.mat.preis(s)
	return roundf(k)

func stoff_preis(werk: String, pid: String, n: int) -> float:
	return stoff_kosten(stoff_bedarf(werk, pid, n))

func stoff_text(f: Dictionary) -> String:
	return " und ".join(f.keys().map(func(s): return "%s%s" % [map.mat.menge_text(s, f[s]), " (aus deinem Werk, halb so teuer)" if map.mat.hat_gruen(s) else ""]))

# Die Alte Fabrik macht nur Material (Kunststoff), sie baut keine Erfindungen (Wunsch des Nutzers).
# Was kein Spezialwerk hat: Elektrogeraete (MONTAGE) baut das Montagewerk, den Rest das Technikwerk; extern die Werkstatt.
func allgemein(pid: String) -> bool:
	return not SPEZIAL.values().any(func(l): return pid in l)

func kann(werk: String, pid: String) -> bool:
	if werk == "lagerhalle" or werk == "montage_klein":
		werk = "gewerbe"
	if werk == "fabrik":
		return false
	if FACH.has(werk):
		if werk == "eautowerk" and not ist_ewerk():
			return pid in HYBRID
		return pid in FACH[werk]
	if pid in GROSS:
		return werk in ["montagewerk", "technikwerk"]
	if AUS_STOFF.has(werk) and STOFF.has(pid) and AUS_STOFF[werk] in STOFF[pid]:
		return true
	if werk == "montagewerk":   # alles wie die Werkstatt, dazu Elektrogeraete
		return pid in MONTAGE or kann("gewerbe", pid)
	if werk == "technikwerk":   # Mechanik und Kunststoff: Motoren, Kessel, Recycler, Fahrzeuge
		return (allgemein(pid) and not (pid in MONTAGE)) or pid in SPEZIAL["gewerbe"]
	if werk == "solarfabrik":
		return pid in SOLAR
	if werk == "gewerbe":
		return pid in SPEZIAL["gewerbe"] or (allgemein(pid) and not (pid in GROSS))
	return pid in SPEZIAL.get(werk, [])

# Diese Werke gibt es erst, wenn Max sie gebaut hat
func braucht_besitz(werk: String) -> bool:
	return werk in EIGENE or werk in ["lagerhalle", "montage_klein"]

# Wo kann Max die Erfindung herstellen lassen? Das eigene Werk zuerst (mehr Gewinn)
func werke_fuer(pid: String) -> Array:
	if pid == "stahl" or map.filt.FILTER.has(pid):
		return []
	var l: Array = WERKE.keys().filter(func(w): return kann(w, pid) and da(w))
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
		return "deine große Montagehalle oder dein Technikwerk (erst bauen: Bauen)"
	return " oder ".join(werke_fuer(pid).map(ort_name))   # immer das Gebaeude, nie der Name des Grundstuecks

func stueckzahl(werk: String) -> int:
	return frei(werk) / 2

const TEMPO := 1.0   # 26.12.2026 Kalender doppelt so schnell, in Minuten gleich; Erfindungen bauen geht doppelt so schnell (Wunsch des Nutzers 22.12.2026)

func dauer(werk: String, n: int, pid: String = "") -> float:
	if pid != "" and gross_wert(pid):
		return GROSS_MONATE * 365.0 / 12.0 / TEMPO
	return clampf(n * 365.0 / float(frei(werk)), 30.0, 365.0) / TEMPO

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
func vorrat_stueck(werk: String, pid: String = "") -> int:
	var hoechstens: int = int(GROSS_WERT[pid][1]) if pid != "" and gross_wert(pid) else stueckzahl(werk)
	return clampi(frei_fuer(pid) if pid != "" else lager_platz() - lager_belegt(), 0, hoechstens)

# Herstellung auf Vorrat: die Haelfte vom Verkaufspreis, im eigenen Werk nur 30 %
func kosten(werk: String, pid: String) -> float:
	if gross_wert(pid):   # grosse Produkte: nur das Material, der Gewinn ist nach Material gerechnet
		return 0.0
	var n: int = vorrat_stueck(werk)
	var k: float = n * _preis(pid) * (0.3 if doppelt(werk, pid) else 0.5)
	if map._nur_produktion(pid):   # was das Material kostet, ist bei der Herstellung schon abgezogen
		k = k + 0.1 * _anteil_geld(werk, pid, n)   # das Material kommt extra dazu und im Verkaufspreis zurueck
	return roundf(k)

# Gewinn bei einem Kundenauftrag, Anteil am Preis je Jahrzehnt
const ANTEIL := {1980: 0.10, 1990: 0.16, 2000: 0.15, 2010: 0.05, 2020: 0.04, 2030: 0.03}   # im eigenen Werk das Doppelte
var verdient := 0.0       # nur fuer den Bericht der Simulation

# Was der Kunde zahlt: Max' Anteil, ab 1990 dazu das Material (ein Zehntel vom Anteil ging schon immer dafuer weg)
func auftrag_gewinn(werk: String, pid: String, n: int) -> float:
	if n > 0 and gross_wert(pid):
		return n * float(GROSS_WERT[pid][2]) + _stoff_liste(pid, n)
	if n > 0 and map._nur_produktion(pid):
		return roundf(0.9 * _anteil_geld(werk, pid, n)) + _stoff_liste(pid, n)
	return _anteil_geld(werk, pid, n)

func _anteil_geld(werk: String, pid: String, n: int) -> float:
	var anteil: float = ANTEIL[clampi(map._year() / 10 * 10, 1980, 2030)]
	if float(map.PRODUCTS[pid][1]) <= map.LICENSE_TEUER:   # bei billiger Ware muss mehr bleiben, als das Material kostet
		anteil = maxf(0.10, anteil)
	return roundf(n * _preis(pid) * anteil * (2.0 if doppelt(werk, pid) else 1.0) * map.gewinn_faktor())

func gewinn(werk: String, pid: String) -> float:
	return auftrag_gewinn(werk, pid, kunden_stueck(werk, pid))

# Nachfrage der Kunden, je Erfindung und Monat verschieden (Wunsch des Nutzers 1.1.2027): 0 = niemand will es,
# 0.5 = wenig, 1 = normal, 1.5 = viel. Fest je Monat, damit erneutes Oeffnen nichts aendert.
func nachfrage(pid: String) -> float:
	var monat: int = clampi(int(map._days_done / map.TAGE_MONAT), 0, 11)
	var wurf: int = hash("%s|%d|%d" % [pid, map._year(), monat]) % 100
	if wurf < 20:
		return 0.0
	if wurf < 35:
		return 0.5
	return 1.0 if wurf < 75 else 1.5

# So viele bestellt der Kunde in diesem Monat
func kunden_stueck(werk: String, pid: String) -> int:
	if gross_wert(pid):
		return roundi(int(GROSS_WERT[pid][1]) * GROSS_MONATE * nachfrage(pid))
	return int(round(stueckzahl(werk) * nachfrage(pid)))

# Fuer so viele wird Material gebraucht: Kundenauftrag oder Lager, was mehr ist
func mat_stueck(werk: String, pid: String) -> int:
	return maxi(kunden_stueck(werk, pid) if kunde_da(pid) else 0, vorrat_stueck(werk, pid))

# Jede Erfindung bestellt nur ein Kunde im Jahr
func kunde_da(pid: String) -> bool:
	return serie_von(pid).is_empty() and int(auftrag_jahr.get(pid, 0)) != map._year() and nachfrage(pid) > 0.0

# Was die Ware aus dem Lager nach und nach einbringt, und was davon bleibt
func lager_erloes(werk: String, pid: String) -> float:
	return roundf(vorrat_stueck(werk, pid) * lager_wert(pid))

func lager_gewinn(werk: String, pid: String) -> float:
	return lager_erloes(werk, pid) - kosten(werk, pid) - stoff_preis(werk, pid, vorrat_stueck(werk, pid)) if hat_lager() else 0.0

# Bestellen im Werk (Fenster: BauFenster.gd), code = Erfindung|auftrag, |vorrat oder |material
func bestellen(werk: String, code: String) -> String:
	var teile: PackedStringArray = code.split("|")
	var pid: String = teile[0]
	var art: String = teile[1]
	if voll(werk):
		return "Eins nach dem anderen. Mehr Platz habe ich gerade nicht."
	if art == "material":
		var f: Dictionary = fehlt_stoff(werk, pid, mat_stueck(werk, pid))
		if not map._pay(stoff_kosten(f)):
			return "Dafür reicht das Geld nicht."
		for s in f:
			map.mat._liefern(s, int(f[s]))
		map._rebuild_hand(true)
		return "Das Material ist da. Jetzt können wir %s bauen." % map.PRODUCTS[pid][0]
	if gross_sperre(werk, pid) != "":
		return gross_sperre(werk, pid)
	var n: int = kunden_stueck(werk, pid) if art == "auftrag" else vorrat_stueck(werk, pid)
	if art == "auftrag" and not kunde_da(pid):
		return "Dafür gibt es gerade keinen Kunden."
	if n <= 0:
		return "Dein Lager ist voll. Erweitere es, bau ein größeres Lager oder warte, bis etwas verkauft ist."
	var braucht: Dictionary = stoff_bedarf(werk, pid, n)
	if not fehlt_stoff(werk, pid, n).is_empty():
		return "Erst das Material: %s." % stoff_text(fehlt_stoff(werk, pid, n))
	var nm: String = String(map.PRODUCTS[pid][0])
	var zeit: float = dauer(werk, n, pid if art == "auftrag" else "")
	var text := ""
	if art == "auftrag":
		auftrag_jahr[pid] = map._year()
		var kunde: String = map.ideen.kunde(pid)
		if kunde == "":
			kunde = KUNDEN[randi() % KUNDEN.size()]
		text = "Abgemacht. Besteller: %s, %d × %s. Lieferzeit: %s. Danach bekommst du %d Euro." % [kunde, n, nm, map._tage_text(zeit), int(gewinn(werk, pid))]
	else:
		var k: float = kosten(werk, pid)
		if not map._pay(k):
			return "Dafür reicht das Geld nicht."
		map.projekte.hergestellt(pid, k)
		text = "Abgemacht. %d × %s kommen in dein Lager. Lieferzeit: %s. Das macht %d Euro." % [n, nm, map._tage_text(zeit), int(k)]
	for s in braucht:   # das Material wird verbaut
		map.mat.bestand[s] = maxi(0, int(map.mat.bestand.get(s, 0)) - int(braucht[s]))
	auftraege.append({"werk": werk, "pid": pid, "n": n, "art": art, "rest": zeit, "v": 2})
	map._rebuild_hand(true)
	return text

# Zeit vergeht: fertige Auftraege ausliefern
func vor(tage: float) -> void:
	if int(map.werk_ma.get("lagerhalle", 0)) > 0 and not lager_baut():   # die Arbeiter ziehen in die neue Montagehalle um
		for w in ["montagewerk", "montage_klein"]:
			if da(w):
				map.werk_ma[w] = mini(map.WERK_MA_MAX, int(map.werk_ma.get(w, 0)) + int(map.werk_ma["lagerhalle"]))
				break
		map.werk_ma.erase("lagerhalle")
	for a in auftraege.duplicate():
		a["rest"] = float(a["rest"]) - tage
		if float(a["rest"]) > 0.0:
			continue
		auftraege.erase(a)
		var pid: String = a["pid"]
		var n: int = int(a["n"])
		var nm: String = String(map.PRODUCTS[pid][0])
		gefertigt[pid] = true
		map.liefern(pid)
		if a["art"] == "auftrag":
			var g: float = auftrag_gewinn(a["werk"], pid, n)
			if gross_wert(pid) and not a.has("v"):   # alter Auftrag mit grosser Stueckzahl: zum alten Gewinn
				g = roundf(0.9 * _anteil_geld(a["werk"], pid, n)) + _stoff_liste(pid, n)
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
					map._ki.nur_solange(func(): return int(lager.get(pid, 0)) > 0)
		map._rebuild_hand(true)

# So viele Stueck je Ware verkaufen sich im Monat (bei 6.000 Einwohnern etwa 20).
# Mit dem Verkaufsladen dreimal so viele, jede Ausbaustufe noch einmal so viele dazu.
func absatz(pid: String = "") -> int:
	var n: int = maxi(2, int(map.population / 25.0 / 12.0))
	if pid != "" and gross_wert(pid):
		n = maxi(1, ceili(int(GROSS_WERT[pid][1]) / 4.0))
	var laden: Dictionary = map._owned_of_type("verkaufsladen")
	var mal: int = 1 if laden.is_empty() else 2 + int(laden["level"])
	for t in LADEN:   # im Fachgeschaeft gehen Raeder und Autos besser weg
		if pid in LADEN[t] and not map._owned_of_type(t).is_empty():
			mal += 1 + int(map._owned_of_type(t)["level"])   # zum Verkaufsladen dazu
	return n * mal

# Jeden Monat verkauft sich von jeder Ware unterschiedlich viel (Wunsch des Nutzers 2.1.2027): 50 bis 150 %.
# Fest je Monat, damit Anzeige und Buchung dasselbe zeigen.
func schwankung(pid: String) -> float:
	var monat: int = clampi(int(map._days_done / map.TAGE_MONAT), 0, 11)
	return 0.5 + (hash("v|%s|%d|%d" % [pid, map._year(), monat]) % 101) / 100.0

# So viele gehen in diesem Monat aus dem Lager, hoechstens so viele, wie da sind
func verkauft_stueck(pid: String) -> int:
	return mini(int(lager.get(pid, 0)), maxi(1, roundi(absatz(pid) * schwankung(pid))))

# Aus einer Serie: die neuen und was vom letzten Monat noch dasteht
func serie_verkauft(s: Dictionary) -> int:
	return mini(int(s["n"]), maxi(1, roundi(int(s["n"]) * schwankung(s["pid"]))))

# Passt das Unverkaufte nicht mehr ins Lager, ruht die Serie in diesem Monat
func pausiert(s: Dictionary) -> bool:
	return hat_lager() and int(s["n"]) - serie_verkauft(s) > frei_fuer(s["pid"])

# ---- Serienvertraege (Wunsch des Nutzers 2.1.2027): in Max' eigenen Werken jeden Monat gleich viele, 2 oder 3 Jahre lang,
# dann gibt es neuere Modelle. Das Material wird jeden Monat gleich mitbezahlt.
func serie_von(pid: String) -> Dictionary:
	for s in serien:
		if s["pid"] == pid:
			return s
	return {}

func serien_in(werk: String) -> Array:
	return serien.filter(func(s): return s["werk"] == werk)

func serie_geht(werk: String) -> bool:
	return braucht_besitz(werk) and da(werk)

func serie_stueck(werk: String, pid: String = "") -> int:
	if pid != "" and gross_wert(pid):
		return int(GROSS_WERT[pid][1])
	return maxi(2, frei(werk) / 12)   # 2.1.2027 verdoppelt: sonst brachten Serien nur halb so viel wie Kundenauftraege

func serie_jahre(pid: String) -> int:
	return 2 + absi(hash("%s|%d" % [pid, int(modelle.get(pid, 0))])) % 2

func serie_netto(werk: String, pid: String, n: int) -> float:
	return auftrag_gewinn(werk, pid, n) - stoff_preis(werk, pid, n)

func serie_start(werk: String, pid: String) -> String:
	if not serie_geht(werk) or not serie_von(pid).is_empty() or not map._aktiv(pid):
		return ""
	if voll(werk):
		return voll_satz(werk)
	if gross_sperre(werk, pid) != "":
		return gross_sperre(werk, pid)
	serien.append({"werk": werk, "pid": pid, "n": serie_stueck(werk, pid), "rest": serie_jahre(pid) * 12})
	map._rebuild_hand(true)
	return "Abgemacht. Jeden Monat %d × %s, %d Jahre lang." % [serie_stueck(werk, pid), map.PRODUCTS[pid][0], serie_jahre(pid)]

func serie_ende(pid: String) -> String:
	serien.erase(serie_von(pid))
	map._rebuild_hand(true)
	return "Die Serie ist beendet, der Platz ist wieder frei."

func serien_monat() -> float:
	var sum := 0.0
	for s in serien:
		if da(s["werk"]) and map._aktiv(s["pid"]) and not pausiert(s):
			sum += serie_netto(s["werk"], s["pid"], int(s["n"])) / int(s["n"]) * serie_verkauft(s)
	return sum

func _serien_buchen() -> void:
	for s in serien.duplicate():
		var pid: String = s["pid"]
		if not da(s["werk"]):
			serien.erase(s)
			continue
		var n: int = int(s["n"])
		if map._aktiv(pid) and pausiert(s):
			if map._ki != null:
				var wo: String = "eine große Lagerhalle oder ein Zentrallager" if pid in GROSS else "mehr Lagerplatz"
				map._ki.zeige("📦 Max, die Serie %s ruht: Im Lager ist kein Platz. Du brauchst %s." % [map.PRODUCTS[pid][0], wo])
				map._ki.nur_solange(func(): return serien.has(s) and pausiert(s))
			continue
		if map._aktiv(pid):
			var stueck: int = serie_verkauft(s)
			var g: float = roundf(serie_netto(s["werk"], pid, n) / n * stueck)
			if hat_lager() and n > stueck:
				lager[pid] = int(lager.get(pid, 0)) + n - stueck
			gefertigt[pid] = true
			map.liefern(pid)
			map.projekte.buche(pid, stueck, g, g)
			if map.dash != null:
				map.dash.player_capital += g
				map.dash.update_dashboard_ui()
			s["rest"] = int(s["rest"]) - 1
		else:
			s["rest"] = 0
		if int(s["rest"]) > 0:
			continue
		serien.erase(s)
		modelle[pid] = int(modelle.get(pid, 0)) + 1
		if map._ki != null:
			var ziel: String = werk_ziel(s["werk"])
			var satz: String = "🔁 Max, die Serie %s ist ausgelaufen: Es gibt jetzt neuere Modelle." % map.PRODUCTS[pid][0]
			if ziel != "" and map._aktiv(pid):
				map._ki.wichtig(satz + " Für das neue Modell kannst du einen neuen Vertrag abschließen.", "📍 Zum Werk", map._ansehen.bind(ziel))
			else:
				map._ki.zeige(satz)

# So viel Geld bringt das Lager in diesem Monat (fuer die Uebersicht)
func verkauf_monat() -> float:
	if not hat_lager():
		return 0.0
	var sum := 0.0
	for pid in lager:
		if not map.filt.FILTER.has(pid) and map._aktiv(pid):
			sum += verkauft_stueck(pid) * lager_wert(pid)
	return sum

# Jeden Monat verkauft sich ein Teil aus dem Lager (mehr Einwohner = mehr Kaeufer)
func monat() -> void:
	_serien_buchen()
	if not hat_lager():
		return
	var erloes := 0.0
	for pid in lager.keys():
		if map.filt.FILTER.has(pid):
			continue   # Filter verkauft Max selbst an die Fabriken
		if not map._aktiv(pid):
			continue   # veraltet: bleibt liegen
		var stueck: int = verkauft_stueck(pid)
		var geld: float = stueck * lager_wert(pid)
		erloes += geld
		map.projekte.buche(pid, stueck, geld, geld - map.projekte.entnommen(pid, stueck))
		lager[pid] = int(lager[pid]) - stueck
		if int(lager[pid]) <= 0:
			lager.erase(pid)
	if erloes > 0.0 and map.dash != null:
		map.dash.player_capital += erloes
		map.dash.update_dashboard_ui()
