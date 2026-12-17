extends RefCounted
# Ideen-Ecke: Im Wohnzimmer seines Hauses denkt Max nach, im Geheimlabor im Keller des neuen
# Hauses (maxvilla, ab 2000) auch.
# Jedes Mal faellt ihm zufaellig eine Idee ein. Erst wenn sie umgesetzt ist, kommt die naechste.
# Feste, geprüfte Ideen statt freier KI: die Umwelt-Fakten muessen stimmen (docs/klimawissen.md).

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
	"entsiegeln": ["Pflaster raus!", "🪴", 6000.0, 90, 70.0, {"wasser": 3, "luft": 1}, "Wird Pflaster zu Beeten, kann Regen wieder in den Boden. Das hilft bei Hochwasser.", "Was hilft, wenn es stark regnet?", "Boden, in dem Wasser versickern kann", "Noch mehr Asphalt"],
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
	"solarfenster": ["Strom aus Fenstern", "🪟", 40000.0, 180, 900.0, {"strom": 3, "co2": 4.0}, "Fast durchsichtige Solarzellen machen aus Fenstern kleine Kraftwerke. Sie liefern noch wenig Strom (Forschung).", "Was sollen Solarfenster können?", "Durchsichtig sein und Strom machen", "Regen in Cola verwandeln"],
	"nebelnetz": ["Nebelfänger", "🌫️", 18000.0, 90, 450.0, {"wasser": 4}, "Feine Netze fangen Tröpfchen aus dem Nebel. In trockenen Bergländern wird so Wasser gewonnen.", "Woraus gewinnt ein Nebelnetz Wasser?", "Aus dem Nebel", "Aus Sand"],
	"flussfaenger": ["Schwimmender Müllfänger", "🛟", 26000.0, 120, 500.0, {"wasser": 3, "recycling": 2}, "Eine schräge Barriere lenkt Treibgut zum Ufer, ehe es ins Meer schwimmt. Fische tauchen darunter durch.", "Wo fängt man Plastik am besten?", "Schon im Fluss", "Erst am Meeresgrund"],
}

var map
var aktuell := {"wohnzimmer": "", "geheimlabor": ""}   # gerade eingefallen oder in Arbeit
var rest := {"wohnzimmer": -1.0, "geheimlabor": -1.0}  # >= 0: wird umgesetzt, noch so viele Tage
var fertig: Array = []
var gefragt: Array = []    # Quizfrage schon richtig beantwortet
var _falsch: Array = []    # beim ersten Versuch daneben: kein Geld mehr

func _init(m = null) -> void:
	map = m

func alle() -> Dictionary:
	var d: Dictionary = WOHNZIMMER.duplicate()
	d.merge(KELLER)
	return d

func _liste(ort: String) -> Dictionary:
	return WOHNZIMMER if ort == "wohnzimmer" else KELLER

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
	if rest[ort] >= 0.0:
		l.append(["info", "⏳ %s: noch %d Tage" % [_liste(ort)[cur][0], int(ceil(rest[ort]))], false])
	elif cur != "":
		var d: Array = _liste(ort)[cur]
		l.append(["bau", "%s Umsetzen: %s, %s € einmalig (%d Tage)" % [d[1], d[0], map.projekte.punkte(d[2]), d[3]], map._money_ok(d[2])])
	elif _offen(ort).is_empty():
		l.append(["info", "✔ Alle Ideen sind umgesetzt!", false])
	else:
		l.append(["denk", "💭 Nachdenken (noch %d Ideen)" % _offen(ort).size(), true])
	return l

func _offen(ort: String) -> Array:
	return _liste(ort).keys().filter(func(id): return not (id in fertig))

func tat(ort: String, code: String) -> String:
	if code.begins_with("q|"):
		var t: PackedStringArray = code.split("|")
		return _quiz(t[1], t[2] == "1")
	if code == "denk" and aktuell[ort] == "":
		var offen: Array = _offen(ort)
		if offen.is_empty():
			return ""
		aktuell[ort] = offen[randi() % offen.size()]
		var d: Array = _liste(ort)[aktuell[ort]]
		return "Heureka! %s %s: %s\nDas bringt %d € jeden Monat." % [d[1], d[0], d[6], int(float(d[4]) * map.gewinn_faktor())]
	if code == "bau" and aktuell[ort] != "" and rest[ort] < 0.0:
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
	if not (id in _falsch) and map.dash != null:
		map.dash.player_capital += map.klima.QUIZ_GELD
		map.dash.update_dashboard_ui()
		geld = " Dafür bekommst du %d € einmalig." % int(map.klima.QUIZ_GELD)
	return "Richtig!%s" % geld

func speichern() -> Dictionary:
	return {"aktuell": aktuell, "rest": rest, "fertig": fertig, "gefragt": gefragt, "falsch": _falsch}

func laden(d: Dictionary) -> void:
	for k in d.get("aktuell", {}):
		aktuell[k] = String(d["aktuell"][k])
		rest[k] = float(d.get("rest", {}).get(k, -1.0))
	fertig = d.get("fertig", [])
	gefragt = d.get("gefragt", [])
	_falsch = d.get("falsch", [])
