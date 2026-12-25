extends RefCounted
# Ideen-Ecke: Im Wohnzimmer seines Hauses denkt Max nach, im Geheimlabor im Keller des neuen
# Hauses (maxvilla, ab 2000) auch.
# Beim Nachdenken fallen ihm drei Ideen ein (Wunsch des Nutzers 22.12.2026), er waehlt eine; die anderen kommen
# spaeter wieder. Erst wenn sie umgesetzt ist, kommt die naechste.
# Feste Ideen statt freier KI: die Umwelt-Fakten muessen stimmen (docs/klimawissen.md).
# Im Wohnzimmer kommt per Zufall eine Idee aus dem laufenden Jahrzehnt (Ideenliste.gd): eine kleine,
# die Max selbst umsetzt, oder eine grosse, die zur Erfindung wird und in einem Werk gebaut werden muss.
# WOHNZIMMER unten sind die frueheren Ideen: sie zaehlen in alten Spielstaenden weiter.

const Liste := preload("res://scripts/Ideenliste.gd")
const Katalog := preload("res://scripts/ErfindungsKatalog.gd")
# grosse Ideen: Forschungsaufwand und Gewinn eines Auftrags (mit Zuschlag ab 1990) je Jahrzehnt
const AUFWAND := {1990: 3000.0, 2000: 8000.0, 2010: 20000.0, 2020: 40000.0, 2030: 60000.0}
const AUFTRAG_GEWINN := {1990: 8000.0, 2000: 14000.0, 2010: 22000.0, 2020: 32000.0, 2030: 45000.0}

# id: [Name, Emoji, Kosten einmalig, Tage, Euro im Monat, Wirkung, Erklaerung, Frage, richtig, falsch]
const WOHNZIMMER := {
	"repaircafe": ["Reparatur-Café", "🔧", 3000.0, 60, 90.0, {"recycling": 3}, "Nachbarn reparieren zusammen Toaster und Fahrräder. Das erste Repair Café gab es 2009 in Amsterdam.", "Warum ist Reparieren gut?", "Es entsteht weniger Müll", "Es macht den Müll bunter"],
	"leihladen": ["Leihladen", "🧰", 4000.0, 60, 100.0, {"recycling": 2, "co2": 2.0}, "Eine Bohrmaschine braucht man selten. Im Leihladen teilen sich viele eine, so muss weniger hergestellt werden.", "Was bringt Ausleihen?", "Weniger Dinge müssen hergestellt werden", "Die Dinge werden schwerer"],
	"essensretter": ["Essensretter-Regal", "🍎", 2000.0, 45, 70.0, {"co2": 4.0, "recycling": 1}, "Übriges Essen wird geteilt. Weggeworfenes und verlorenes Essen verursacht weltweit 8 bis 10 % der Treibhausgase.", "Wie viel der Treibhausgase kommt von verschwendetem Essen?", "Etwa 8 bis 10 %", "Gar nichts"],
	"kleidertausch": ["Kleidertausch-Fest", "👕", 1500.0, 30, 60.0, {"recycling": 2, "co2": 2.0}, "Wer Kleidung tauscht, spart Wasser, Energie und Müll für neue Kleidung.", "Was ist am umweltfreundlichsten?", "Kleidung lange tragen und tauschen", "Jede Woche neu kaufen"],
	"trinkbrunnen": ["Trinkbrunnen", "⛲", 5000.0, 60, 60.0, {"recycling": 2, "co2": 1.0}, "Leitungswasser aus dem Brunnen braucht keine Flasche und keinen Lastwagen.", "Warum Leitungswasser statt Flaschen?", "Weniger Müll und Transport", "Es hat mehr Farbe"],
	"regentonnen": ["Regentonnen-Aktion", "🛢️", 3000.0, 45, 80.0, {"wasser": 3}, "Regenwasser gießt die Gärten. So bleibt das gute Trinkwasser zum Trinken.", "Wofür eignet sich Regenwasser gut?", "Zum Gießen", "Zum Trinken ohne Reinigung"],
	"sternenlicht": ["Lampen nach unten", "🌙", 4000.0, 45, 60.0, {"co2": 2.0, "strom": 1}, "Straßenlampen, die nur nach unten leuchten, sparen Strom und stören Insekten weniger.", "Wem hilft weniger Licht in der Nacht?", "Den Insekten", "Den Autoreifen"],
	"pullitag": ["Pulli-Tag", "🧶", 1000.0, 30, 60.0, {"co2": 5.0, "luft": 1}, "Ein bisschen weniger heizen und dafür einen Pulli anziehen spart Heizstoff und CO2.", "Was spart Heizenergie?", "Die Heizung etwas niedriger stellen", "Im Winter das Fenster gekippt lassen"],
	"kochkiste": ["Kochkiste und Deckel drauf", "🍲", 1500.0, 30, 60.0, {"co2": 2.0, "strom": 1}, "Mit Deckel bleibt die Wärme im Topf. In der Kochkiste gart das Essen ohne Strom fertig.", "Was spart beim Kochen Energie?", "Deckel auf den Topf", "Topf ohne Deckel"],
	"laufbus": ["Laufbus zur Schule", "🚸", 1000.0, 30, 50.0, {"co2": 2.0, "luft": 2}, "Kinder gehen gemeinsam zu Fuß, wie ein Bus mit Haltestellen. Weniger Elterntaxis, bessere Luft.", "Was ist ein Laufbus?", "Eine Gruppe, die zusammen zu Fuß geht", "Ein Bus mit Beinen"],
	"bluehstreifen": ["Blühwiesen", "🌼", 2500.0, 60, 50.0, {"luft": 1, "wasser": 1, "co2": 1.0}, "Wildblumen geben Bienen Nahrung. Wo nicht alles zugepflastert ist, kann Regen versickern.", "Wem helfen Wildblumen besonders?", "Bienen und anderen Insekten", "Den Ampeln"],
	"baumpaten": ["Baumpaten", "🌳", 3500.0, 60, 50.0, {"co2": 2.0, "luft": 2}, "Jeder Pate gießt einen Baum. Bäume speichern CO2, spenden Schatten und kühlen die Stadt.", "Was tun Bäume in der Stadt?", "Sie spenden Schatten und kühlen", "Sie heizen die Straße"],
	"mitfahrbrett": ["Mitfahr-Brett", "🚗", 1000.0, 30, 60.0, {"co2": 3.0, "luft": 1}, "Wer denselben Weg hat, fährt zusammen. Vier Leute in einem Auto statt in vier Autos.", "Was bringt eine Fahrgemeinschaft?", "Weniger Autos, weniger Abgase", "Mehr Stau"],
	"saatgut": ["Saatgut-Tauschkiste", "🌱", 1000.0, 30, 40.0, {"co2": 1.0, "luft": 1}, "Alte Gemüsesorten werden getauscht. Gemüse aus dem eigenen Beet braucht keine weite Reise.", "Warum ist Gemüse aus dem eigenen Beet gut?", "Es muss nicht weit reisen", "Es wächst ohne Wasser"],
	"entsiegeln": ["Pflaster raus!", "🌷", 6000.0, 90, 70.0, {"wasser": 3, "luft": 1}, "Wird Pflaster zu Beeten, kann Regen wieder in den Boden. Das hilft bei Hochwasser.", "Was hilft, wenn es stark regnet?", "Boden, in dem Wasser versickern kann", "Noch mehr Asphalt"],
	"stromscouts": ["Stromspar-Scouts", "🔌", 2000.0, 45, 90.0, {"co2": 3.0, "strom": 1}, "Schüler suchen Geräte, die im Standby unnötig Strom ziehen, und schalten sie richtig ab.", "Was ist Standby?", "Das Gerät ist halb an und braucht Strom", "Das Gerät ist ganz ohne Strom"],
	"klimafruehstueck": ["Klima-Frühstück", "🥣", 1500.0, 30, 80.0, {"co2": 2.0}, "Äpfel vom Ort statt Obst aus dem Flugzeug: regionales Essen der Saison spart Transport und Kühlung.", "Was ist klimafreundlicher?", "Obst aus der Gegend zur Erntezeit", "Erdbeeren mit dem Flugzeug im Winter"],
	"waschen30": ["30-Grad-Wäsche", "🧺", 1000.0, 30, 60.0, {"co2": 2.0, "wasser": 1}, "Das meiste wird auch bei 30 Grad sauber. Die Maschine muss dann viel weniger Wasser heizen.", "Warum bei 30 statt 60 Grad waschen?", "Wasser heizen kostet viel Energie", "Die Wäsche wird dann trocken"],
	"bachputz": ["Bach-Putztag", "🦆", 1500.0, 30, 40.0, {"wasser": 3, "recycling": 1}, "Alle holen Müll aus dem Fluss. So landet weniger Plastik im Meer.", "Wohin kann Müll aus einem Fluss gelangen?", "Bis ins Meer", "Nirgendwohin"],
	"stoffbeutel": ["Smogville-Stoffbeutel", "👜", 2000.0, 45, 110.0, {"recycling": 2}, "Ein Beutel für viele Einkäufe. Er lohnt sich nur, wenn man ihn oft benutzt.", "Wann ist ein Stoffbeutel gut für die Umwelt?", "Wenn man ihn sehr oft benutzt", "Wenn man ihn nach einmal wegwirft"],
}
const KELLER := {
	"sandbatterie": ["Sand-Wärmespeicher", "🏖️", 30000.0, 150, 600.0, {"co2": 8.0, "strom": 2}, "Überschüssiger Ökostrom heizt Sand auf, die Wärme hält lange. 2022 ging so ein Speicher in Finnland in Betrieb.", "Was speichert die Sandbatterie?", "Wärme", "Regenwasser"],
	"plastikfresser": ["Plastik-Bakterien im Tank", "🦠", 35000.0, 180, 700.0, {"recycling": 4}, "2016 fanden Forscher in Japan ein Bakterium, das PET-Plastik zersetzt. Es ist noch langsam, daran wird geforscht.", "Was können die Bakterien aus Japan?", "PET-Plastik zersetzen", "Glas schmelzen"],
	"pilzverpackung": ["Verpackung aus Pilzen", "🍄", 22000.0, 120, 500.0, {"recycling": 4, "co2": 2.0}, "Pilzfäden wachsen um Pflanzenreste und werden fest wie Styropor. Danach kann man sie kompostieren.", "Was passiert mit der Pilz-Verpackung danach?", "Man kann sie kompostieren", "Sie bleibt ewig liegen"],
	"solarfenster": ["Strom aus Fenstern", "🏠", 40000.0, 180, 900.0, {"strom": 3, "co2": 4.0}, "Fast durchsichtige Solarzellen machen aus Fenstern kleine Kraftwerke. Sie liefern noch wenig Strom (Forschung).", "Was sollen Solarfenster können?", "Durchsichtig sein und Strom machen", "Regen in Cola verwandeln"],
	"nebelnetz": ["Nebelfänger", "🌫️", 18000.0, 90, 450.0, {"wasser": 4}, "Feine Netze fangen Tröpfchen aus dem Nebel. In trockenen Bergländern wird so Wasser gewonnen.", "Woraus gewinnt ein Nebelnetz Wasser?", "Aus dem Nebel", "Aus Sand"],
	"flussfaenger": ["Schwimmender Müllfänger", "⚓", 26000.0, 120, 500.0, {"wasser": 3, "recycling": 2}, "Eine schräge Barriere lenkt Treibgut zum Ufer, ehe es ins Meer schwimmt. Fische tauchen darunter durch.", "Wo fängt man Plastik am besten?", "Schon im Fluss", "Erst am Meeresgrund"],
}

# Die ersten drei Ideen fallen Max in seiner Bude ein (Wunsch des Nutzers 22.12.2026): erst nachdenken, dann erfinden.
# id: [Name, Emoji, 0, 0, 0, {}, Erklaerung]
const BUDE := {
	"taschenlampe": ["Solar-Taschenlampe", "🔦", 0.0, 0, 0.0, {}, "Eine Lampe, die ihren Strom aus Sonnenlicht macht. Keine Batterien, weniger Müll."],
	"russfilter": ["Filter für den Schornstein", "🌫️", 0.0, 0, 0.0, {}, "Ein Filter fängt den Ruß im Rauch. Die Luft wird sauberer, und Fabriken zahlen für gute Filter."],
	"minirecycling": ["Mini-Recycling-Station", "♻️", 0.0, 0, 0.0, {}, "Eine kleine Sammelstelle für Glas und Papier. Erst wenn es sie gibt, lohnen sich Container in der Stadt."],
}
const BUDE_ERFINDUNGEN := ["taschenlampe", "russfilter"]

var map
var aktuell := {"wohnzimmer": "", "geheimlabor": "", "bude": ""}   # gerade eingefallen oder in Arbeit
var rest := {"wohnzimmer": -1.0, "geheimlabor": -1.0, "bude": -1.0}  # >= 0: wird umgesetzt, noch so viele Tage
var auswahl := {"wohnzimmer": [], "geheimlabor": [], "bude": []}    # drei Ideen zur Wahl
var bude_frei: Array = []   # in der Bude eingefallen
const WAHL := 3
var fertig: Array = []
var gross: Array = []      # grosse Ideen, die Max schon hatte (sind damit Erfindungen)
var gefragt: Array = []    # Quizfrage schon richtig beantwortet
var _falsch: Array = []    # beim ersten Versuch daneben: kein Geld mehr

func _init(m = null) -> void:
	map = m

# ---- Bude: die ersten Ideen ----
# Alte Staende, die schon erfinden, und ab 1990 gilt alles als eingefallen
func _bude_alles() -> bool:
	# ganz alte Staende (vor der Bude) haben schon erfunden, ohne nachzudenken
	if bude_frei.is_empty() and ("taschenlampe" in map.researched or "taschenlampe" in map._pending):
		return true
	return map._year() >= 1990 or map._ohne_umweg() or map._admin_zukunft

# Alle Ideen der 1980er der Reihe nach: erst die drei ersten, dann die Erfindungen nach Jahr (Wunsch des Nutzers 22.12.2026:
# beim Nachdenken fallen Max immer hoechstens drei ein, der Reihe nach)
func reihe() -> Array:
	var l: Array = BUDE.keys()
	var rest: Array = []
	var i: int = 0
	for p in map.PRODUCTS.keys():
		if p != "stahl" and not (p in l) and int(map.PRODUCT_YEAR.get(p, 1980)) < 1990 and map._prod_ok(p):   # nichts, was es noch gar nicht gibt
			rest.append([int(map.PRODUCT_YEAR.get(p, 1980)), i, p])
		i += 1
	rest.sort()
	for r in rest:
		l.append(r[2])
	return l

# Name, Bild, ... Text einer Idee: die ersten drei stehen in BUDE, die anderen kommen aus den Erfindungen
func _daten(id: String) -> Array:
	if BUDE.has(id) and id != "russfilter":   # der Filter heisst wie die Erfindung (Zyklonfilter), die anderen Filter kommen danach einzeln
		return BUDE[id]
	var nutzen: Array = map.KatalogScript.NUTZEN.get(id, ["💡", "Das hilft der Umwelt in Smogville."])
	return [map.PRODUCTS[id][0], nutzen[0], 0.0, 0, 0.0, {}, nutzen[1]]

func frei(id: String) -> bool:
	return _bude_alles() or id in bude_frei

func gedacht() -> bool:
	return _bude_alles() or not bude_frei.is_empty()

# Erfindung, die erst nach dem Nachdenken in der Bude erscheint
func gesperrt_erf(pid: String) -> bool:
	return pid in reihe() and not frei(pid) and not (pid in map.researched)

func _bude_erledigt(id: String) -> bool:
	if id == "minirecycling":
		return not map._owned_of_type("minirecycling").is_empty()
	return id in map.researched

func bude_offen() -> Array:
	if _bude_alles() and bude_frei.is_empty():
		return []
	return reihe().filter(func(id): return not (id in bude_frei))

# Eingefallen, aber noch nicht umgesetzt (hoechstens drei gleichzeitig, Wunsch des Nutzers 22.12.2026)
func offene() -> Array:
	return bude_frei.filter(func(id): return not _bude_erledigt(String(id)))

# Alles, was Max gerade im Kopf hat: Ideen aus der Bude und die grosse Idee aus dem Wohnzimmer
func eingefallen() -> Array:
	return offene() + [String(aktuell["wohnzimmer"])]

# Die erste eingefallene Erfindung, die Max noch erfinden muss ("" = keine)
func erste_offen() -> String:
	for id in offene():
		if map.PRODUCTS.has(id):
			return String(id)
	return ""

func darf_denken() -> bool:
	return offene().size() < WAHL and not bude_offen().is_empty()

func _bude_liste() -> Array:
	var l: Array = []
	for id in offene():
		var d: Array = _daten(String(id))
		if id == "minirecycling":
			l.append(["info", "%s %s: jetzt bauen („Bauen & Kaufen“, %d € einmalig)" % [d[1], d[0], int(map._bau_preis("minirecycling"))], false])
		elif id in map._pending:
			l.append(["info", "⏳ %s %s: ist in Arbeit" % [d[1], d[0]], false])
		elif map.PRODUCTS.has(id) and not map._prod_ok(String(id)):   # alter Stand: Idee, die es noch nicht gibt
			l.append(["info", "%s %s: geht erst ab %d" % [d[1], d[0], int(map.PRODUCT_YEAR.get(id, 1980))], false])
		elif map.PRODUCTS.has(id) and not map._missing(String(id)).is_empty():   # z. B. Skill fehlt: gleich sagen, was
			l.append(["erfinden|" + String(id), "🔒 %s %s: erst %s" % [d[1], d[0], ", ".join(map._missing(String(id)))], true])
		else:
			l.append(["erfinden|" + String(id), "%s %s: jetzt erfinden" % [d[1], d[0]], true])   # Max ist schon in seinem Labor (der Bude)
	if darf_denken():
		l.append(["denk", "💭 Nachdenken", true])
	elif l.is_empty():
		l.append(["info", "✔ Die ersten Ideen sind umgesetzt!", false])
	return l

func _bude_tat(code: String) -> String:
	if code.begins_with("erfinden|"):
		if map._raum_offen != null and map._raum_offen.has_method("_invent_menu"):
			map._erfind_liste_setzen(map._raum_offen)   # eben eingefallene Ideen mit hinein
			map._raum_offen._invent_pick.call_deferred(code.trim_prefix("erfinden|"))   # gleich diese Idee
		return ""
	if code == "denk" and darf_denken():
		var neu: Array = bude_offen().slice(0, WAHL - offene().size())
		var namen: Array = []
		for id in neu:
			bude_frei.append(id)
			namen.append("%s %s" % [_daten(String(id))[1], _daten(String(id))[0]])
		map._rebuild_hand(true)
		var t: String = "Mir fallen gleich %s ein:\n%s\nErfinden: unter „Was erfinden wir?“." % ["drei Erfindungen" if neu.size() >= 3 else ("zwei Erfindungen" if neu.size() == 2 else "eine Erfindung"), "\n".join(namen)]
		if "minirecycling" in neu:
			t += "\nDie Mini-Recycling-Station baust du unter „Bauen & Kaufen“ (%d € einmalig)." % int(map._bau_preis("minirecycling"))
		return t
	return ""

func alle() -> Dictionary:
	var d: Dictionary = WOHNZIMMER.duplicate()
	d.merge(Liste.KLEIN, true)
	d.merge(KELLER)
	return d

func _liste(ort: String) -> Dictionary:
	if ort != "wohnzimmer":
		return KELLER
	var d: Dictionary = WOHNZIMMER.duplicate()
	d.merge(Liste.KLEIN, true)
	return d

# ---- Grosse Ideen ----
func _werk(stoffe: Array) -> String:
	if "holz" in stoffe:   # alles mit Holz baut Sepp (Wunsch des Nutzers 25.12.2026)
		return "saegewerk"
	return "glashuette" if stoffe[0] == "glas" else ("giesserei" if stoffe[0] == "stahl" else "gewerbe")

func kunde(pid: String) -> String:
	return String(Liste.GROSS[pid][3]) if Liste.GROSS.has(pid) else ""

# Wo gebaut, woraus, wie verkauft
func weg_text(pid: String) -> String:
	var d: Array = Liste.GROSS[pid]
	var wo: String = {"glashuette": "in der Glashütte", "giesserei": "im Stahlwerk", "gewerbe": "in der Werkstatt", "saegewerk": "im Sägewerk"}[_werk(d[2])]
	if "elektronik" in d[2]:
		wo += " oder in deinem Montagewerk"
	if not ("elektronik" in d[2]) and _werk(d[2]) == "gewerbe":
		wo += " oder in deinem Technikwerk"
	if pid in map.prod.SOLAR:
		wo += " oder in deiner Solarmodul-Fabrik"
	var stoffe: String = " und ".join(d[2].map(func(s): return map.mat.name_von(s)))
	return "Gebaut %s aus %s. Käufer: %s (Auftrag), oder auf Vorrat in die Lagerhalle." % [wo, stoffe, d[3]]

# Die Idee als Erfindung eintragen, mit festem Werk, Material und Wirkung
func _eintragen(pid: String) -> void:
	if map.PRODUCTS.has(pid) or not Liste.GROSS.has(pid):
		return
	var d: Array = Liste.GROSS[pid]
	var jz: int = int(d[6])
	var werk: String = _werk(d[2])
	var stueck: int = int(map.prod.WERKE[werk]["frei"]) / 2
	var preis: float = snappedf(float(AUFTRAG_GEWINN[jz]) / (stueck * 0.2 * 1.3), 10.0)
	map.PRODUCTS[pid] = [d[0], preis, float(AUFWAND[jz])]
	map.PRODUCT_ORDER.append(pid)
	map.PRODUCT_YEAR[pid] = jz
	map.prod.SPEZIAL[werk].append(pid)
	map.prod.STOFF[pid] = d[2]
	if "elektronik" in d[2]:
		map.prod.MONTAGE.append(pid)
	for k in d[5]:
		map.klima.ERFINDUNG[k][pid] = d[5][k]
	Katalog.NUTZEN[pid] = [d[1], "%s %s" % [d[4], weg_text(pid)]]

# Ist die grosse Idee erfunden, kann Max die naechste haben
func _aufraeumen() -> void:
	if Liste.GROSS.has(aktuell["wohnzimmer"]) and aktuell["wohnzimmer"] in map.researched:
		aktuell["wohnzimmer"] = ""

func geld_monat() -> float:
	var g := 0.0
	var d := alle()
	for id in fertig:
		if d.has(id):
			g += float(d[id][4])
	return g * map.gewinn_faktor() if g > 0.0 else 0.0

# Prozentpunkte bei Wasser, Strom, Recycling, Luft
func punkte(k: String) -> float:
	var p := 0.0
	var d := alle()
	for id in fertig:
		if d.has(id):
			p += float(d[id][5].get(k, 0.0))
	return p

# Laufende Umsetzungen: [[Name, Tage]]
func laufend() -> Array:
	var l: Array = []
	for ort in aktuell:
		if rest[ort] >= 0.0:
			l.append([alle()[aktuell[ort]][0], rest[ort]])
	return l

func vor(tage: float) -> void:
	for ort in aktuell:
		if rest[ort] < 0.0:
			continue
		rest[ort] = float(rest[ort]) - tage
		if rest[ort] > 0.0:
			continue
		var id: String = aktuell[ort]
		rest[ort] = -1.0
		aktuell[ort] = ""
		fertig.append(id)
		var d: Array = alle()[id]
		map._cut_co2(float(d[5].get("co2", 0.0)))
		map._last_done = "Idee umgesetzt: %s" % d[0]
		map._show_toast("💡 %s ist umgesetzt! +%d € jeden Monat." % [d[0], int(float(d[4]) * map.gewinn_faktor())])
		if map._ki != null:
			map._ki.zeige("💡 %s läuft! %s\n\nIm %s wartet eine Quizfrage, und dir kann die nächste Idee einfallen." % [d[0], d[6], "Wohnzimmer" if ort == "wohnzimmer" else "Geheimlabor"])
		map._rebuild_hand(true)

# ---- Gespraech im Raum: [[code, Text, moeglich]] ----
func liste(ort: String) -> Array:
	if ort == "bude":
		return _bude_liste()
	_aufraeumen()
	var l: Array = []
	for id in fertig:   # offene Quizfrage zuerst
		if _liste(ort).has(id) and not (id in gefragt):
			var d: Array = _liste(ort)[id]
			var antworten: Array = [["q|%s|1" % id, "❓ %s → %s" % [d[7], d[8]], true], ["q|%s|0" % id, "❓ %s → %s" % [d[7], d[9]], true]]
			if hash(id) % 2 == 0:
				antworten.reverse()
			l.append_array(antworten)
			break
	var cur: String = aktuell[ort]
	if Liste.GROSS.has(cur):
		l.append(["info", "💡 %s: jetzt im Labor erfinden („Was erfinden wir?“)" % Liste.GROSS[cur][0], false])
	elif rest[ort] >= 0.0:
		l.append(["info", "⏳ %s: noch %d Tage" % [_liste(ort)[cur][0], int(ceil(rest[ort]))], false])
	elif cur != "":
		var d: Array = _liste(ort)[cur]
		l.append(["bau", "%s Umsetzen: %s, %s € einmalig (%d Tage)" % [d[1], d[0], map.projekte.punkte(d[2]), d[3]], map._money_ok(d[2])])
	elif not (auswahl[ort] as Array).is_empty():
		for id in auswahl[ort]:
			if Liste.GROSS.has(id):
				l.append(["wahl|" + String(id), "%s %s (Erfindung)" % [Liste.GROSS[id][1], Liste.GROSS[id][0]], true])
			elif _liste(ort).has(id):
				l.append(["wahl|" + String(id), "%s %s (selbst umsetzen)" % [_liste(ort)[id][1], _liste(ort)[id][0]], true])
	elif _offen(ort).is_empty():
		l.append(["info", "✔ Alle Ideen sind umgesetzt!", false])
	else:
		l.append(["denk", "💭 Nachdenken", true])
	return l

func _offen(ort: String) -> Array:
	if ort != "wohnzimmer":
		return KELLER.keys().filter(func(id): return not (id in fertig))
	var jz: int = map._decade(map._year())
	var gross_offen: Array = Liste.GROSS.keys().filter(func(id): return int(Liste.GROSS[id][6]) == jz and not (id in gross))
	if not gross_offen.is_empty():
		return gross_offen   # erst die grossen Ideen des Jahrzehnts, die kleinen danach
	return Liste.KLEIN.keys().filter(func(id): return int(Liste.KLEIN[id][10]) == jz and not (id in fertig))

func tat(ort: String, code: String) -> String:
	if (code == "denk" or code.begins_with("wahl|")) and map._hungrig():
		return map._hunger_satz()
	if ort == "bude":
		return _bude_tat(code)
	if code.begins_with("q|"):
		var t: PackedStringArray = code.split("|")
		return _quiz(t[1], t[2] == "1")
	_aufraeumen()
	if code == "denk" and aktuell[ort] == "":
		var offen: Array = _offen(ort)
		if offen.is_empty():
			return ""
		offen.shuffle()
		var wahl: Array = offen.slice(0, WAHL)
		if wahl.size() < WAHL and ort == "wohnzimmer":   # zu wenig grosse Ideen: mit kleinen auffuellen
			var klein: Array = Liste.KLEIN.keys().filter(func(id): return int(Liste.KLEIN[id][10]) == map._decade(map._year()) and not (id in fertig) and not (id in wahl))
			klein.shuffle()
			wahl.append_array(klein.slice(0, WAHL - wahl.size()))
		auswahl[ort] = wahl
		map._rebuild_hand(true)
		return "Mir fallen gleich %s ein. Welche nehme ich?" % ("drei Ideen" if wahl.size() == 3 else ("zwei Ideen" if wahl.size() == 2 else "eine Idee"))
	if code.begins_with("wahl|") and aktuell[ort] == "":
		var id: String = code.trim_prefix("wahl|")
		if not (id in auswahl[ort]):
			return ""
		auswahl[ort] = []
		aktuell[ort] = id
		if Liste.GROSS.has(id):
			gross.append(id)
			_eintragen(id)
			map._rebuild_hand(true)
			return "%s %s: %s\nErfinden: in deinem Labor („Was erfinden wir?“).\n%s" % [Liste.GROSS[id][1], Liste.GROSS[id][0], Liste.GROSS[id][4], weg_text(id)]
		var d: Array = _liste(ort)[id]
		return "%s %s: %s\nDas setzt du selbst in der Stadt um und bekommst %d € jeden Monat." % [d[1], d[0], d[6], int(float(d[4]) * map.gewinn_faktor())]
	if code == "bau" and aktuell[ort] != "" and not Liste.GROSS.has(aktuell[ort]) and rest[ort] < 0.0:
		var d: Array = _liste(ort)[aktuell[ort]]
		if not map._pay(d[2]):
			return "Dafür reicht das Geld noch nicht."
		rest[ort] = float(d[3])
		map._rebuild_hand(true)
		return "Los geht's! In %d Tagen ist es fertig." % d[3]
	return ""

func _quiz(id: String, richtig: bool) -> String:
	var d: Array = alle()[id]
	if not richtig:
		if not (id in _falsch):
			_falsch.append(id)
		return "Nicht ganz, Max. Versuch es noch einmal!"
	gefragt.append(id)
	var geld := ""
	if not (id in _falsch):
		map.aicoins.dazu(map.klima.QUIZ_COINS)
		geld = " Dafür bekommst du %s." % map.aicoins.text(map.klima.QUIZ_COINS)
	return "Richtig!%s" % geld

func speichern() -> Dictionary:
	return {"bude_v": 2, "bude_frei": bude_frei, "aktuell": aktuell, "rest": rest, "auswahl": auswahl, "gross": gross, "fertig": fertig, "gefragt": gefragt, "falsch": _falsch}

func laden(d: Dictionary) -> void:
	for k in d.get("aktuell", {}):
		aktuell[k] = String(d["aktuell"][k])
		rest[k] = float(d.get("rest", {}).get(k, -1.0))
	for k in d.get("auswahl", {}):
		auswahl[k] = d["auswahl"][k]
	bude_frei = d.get("bude_frei", [])
	for id in (auswahl["bude"] as Array):   # alter Stand: angebotene Ideen sind einfach eingefallen
		if not (id in bude_frei):
			bude_frei.append(id)
	auswahl["bude"] = []
	if int(d.get("bude_v", 1)) < 2 and not bude_frei.is_empty():
		# alter Stand: aus jeder Dreierauswahl hat Max nur eine gewaehlt, die anderen waren aber schon eingefallen
		var r: Array = reihe()
		var letzte: int = 0
		for id in bude_frei:
			letzte = maxi(letzte, r.find(id))
		var bis: int = mini(r.size(), int(ceil(float(letzte + 1) / WAHL)) * WAHL)
		for i in range(bis):
			if not (r[i] in bude_frei):
				bude_frei.append(r[i])
	fertig = d.get("fertig", [])
	gross = d.get("gross", [])
	for pid in gross:
		_eintragen(String(pid))
	gefragt = d.get("gefragt", [])
	_falsch = d.get("falsch", [])
