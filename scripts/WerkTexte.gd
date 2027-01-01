extends RefCounted
# Was die Leute in Fabriken und Hallen sagen, passend zum Stand und zum Jahrzehnt (Wunsch des Nutzers 29.12.2026):
# Umgebaute Werke brauchen keinen Filter mehr; sie erklaeren, warum es sauber ist und wie es frueher war.
# Fakten: docs/klimawissen.md, Abschnitt "Alte Werke frueher und nach dem Umbau".

# Nach dem Umbau passt der alte Name nicht mehr
const NAMEN := {"kraftwerk": "Energiepark", "grosskraftwerk": "Speicherpark", "chemiewerk": "Grünes Chemiewerk"}

const SAUBER_FRAGE := "Warum ist es hier so sauber?"
const FRUEHER_FRAGE := "Wie war es vor dem Umbau?"
const FILTER_FRAGE := "Braucht ihr noch Filter?"

# Umgebaute Werke: [Titel, Begruessung, warum sauber, wie es frueher war, Filter]
const UMGEBAUT := {
	"kraftwerk": ["Energiepark – alter Leitstand", "Willkommen im Energiepark! Den alten Leitstand zeigen wir nur noch Besuchern. Kohle brennt hier keine mehr.",
		"Wir verbrennen nichts mehr. Der Strom kommt von Sonne und Wind, und die Speicher im Hof heben ihn für die Nacht auf. Wo kein Feuer ist, gibt es keinen Rauch.",
		"Vier Kessel haben Tag und Nacht Kohle verbrannt. Aus den Schornsteinen kamen Ruß, Schwefel und das meiste CO2 der Stadt. Heute klettern Kinder auf den alten Kühltürmen.",
		"Nein. Ein Filter holt Staub aus dem Rauch, und Rauch gibt es hier nicht mehr. Das CO2 konnte er sowieso nie aufhalten."],
	"grosskraftwerk": ["Speicherpark – alte Leitwarte", "Willkommen im Speicherpark! Hier, wo früher Kohle brannte, lagern wir jetzt Strom.",
		"Große Batterien nehmen Strom aus Sonne und Wind auf und geben ihn später ab. Dabei verbrennt nichts.",
		"Tag und Nacht wurde Kohle verbrannt. Aus dem Schornstein kamen Ruß, Schwefel und sehr viel CO2.",
		"Nein. Ohne Feuer gibt es keinen Rauch, den man filtern müsste."],
	"chemiewerk": ["Grünes Chemiewerk – Büro", "Hallo Max! Riechst du das? Nichts mehr! Wir arbeiten jetzt mit grünem Strom.",
		"Die Hitze kommt aus grünem Strom, und gebrauchter Kunststoff wird wieder zu Rohstoff. Das Prinzip ist noch jung und wird weiter erforscht.",
		"Die Öfen liefen mit Kohle, und die Rohstoffe kamen fast alle aus Erdöl. Die Abgase rochen bis in die Stadt.",
		"Nein. Hier verbrennt nichts mehr."],
	"giesserei": ["Stahlwerk – Büro und Halle", "Hallo Max! Endlich können wir hier durchatmen: Der Koksofen ist weg.",
		"Wir schmelzen Schrott im Elektroofen, mit Strom aus Sonne und Wind. Ohne Koks gibt es keinen Ruß und nur noch einen kleinen Rest CO2.",
		"Der Ofen lief mit Koks. Abends war mein Gesicht schwarz vom Ruß, und auf den Autos vor dem Tor lag Staub.",
		"Nein, die Schornsteine sind weg. Den Staub in der Halle saugt der Elektroofen gleich selbst ab."],
	"zementwerk": ["Zementwerk – Leitstand", "Hallo Max! Schau dich um: kein Staub mehr auf den Fenstern.",
		"Wir brennen viel weniger Kalkstein. Dafür mischen wir gebrannten Ton und gemahlenen alten Beton dazu. Der Ofen läuft mit grünem Strom. Ganz ohne CO2 geht es nicht, aber der Rest ist klein.",
		"Der lange Drehofen lief mit Kohle, bei 1450 Grad. Mehr als die Hälfte vom CO2 kam aber aus dem Kalkstein selbst. Und alles war grau vom Staub.",
		"Nein. Mühlen und Silos sind dicht verschlossen, da kommt kein Staub mehr heraus."],
	"glashuette": ["Glashütte – Ofenraum", "Hallo Max! Der Ofen ist heiß wie immer, nur der Rauch ist weg.",
		"Unser Ofen schmilzt jetzt mit grünem Strom statt mit Öl. Und wir nehmen viel Altglas: Zehn Prozent mehr Scherben sparen bis zu drei Prozent Energie.",
		"Der alte Ofen hat Tag und Nacht Öl verbrannt, auch wenn wir gerade kein Glas gemacht haben. Der Rauch zog über die Häuser.",
		"Nein. Hier verbrennt nichts mehr, also gibt es auch keinen Rauch zum Filtern."],
	"gewerbe": ["Werkstatt", "Servus Max! Riechst du das? Nichts! Die rußige Esse ist Geschichte. Was soll ich für dich bauen?",
		"Die Maschinen laufen mit Strom vom eigenen Dach, geheizt wird mit einer Wärmepumpe. Den Staub saugen wir gleich an der Werkbank ab.",
		"In der Esse brannte Kohle, und der Ruß zog durch die ganze Halle. Im Winter pfiff der Wind durch die Fenster, und wir haben umso mehr geheizt.",
		"Nein. Ohne Esse gibt es keinen Rauch mehr."],
	"fabrik": ["Grünes Stahlwerk – Büro", "Willkommen in deinem Werk, Chef! Hier entsteht Stahl aus Schrott und grünem Strom.",
		"Aus Schrott und grünem Strom entsteht Stahl mit nur etwa einem Viertel vom CO2. Im Elektroofen brennt keine Kohle, darum raucht kein Schornstein mehr.",
		"Vier Schornsteine und kein einziger Filter! Herr Brachvogel hat die billigste Kohle verheizt. Kein Werk der Stadt machte mehr Dreck, außer dem Kohlekraftwerk.",
		"Nein. Der letzte Schornstein steht nur noch als Erinnerung da."],
}

# Alte Werke: die Frage nach dem Sauberwerden, Antwort je Jahrzehnt (davor steht, wie viele Filter drin sind)
const SAUBERER := {
	"kraftwerk": ["Geht das auch sauberer?", {
		1980: "Ganz sauber geht es nur ohne Feuer, mit Sonne und Wind. Aber das gibt es bis jetzt kaum.",
		1990: "CO2 hält kein Filter auf. Draußen drehen sich schon die ersten Windräder, die machen Strom ganz ohne Kohle.",
		2000: "CO2 hält kein Filter auf. Strom aus Wind und Sonne wird aber jedes Jahr billiger.",
		2010: "Kein Brennstoff macht mehr CO2 als Kohle. Da hilft nur der Umbau auf Sonne, Wind und Speicher.",
		2020: "Kohle ist von gestern. Nach dem Umbau brennt hier nichts mehr, dann braucht auch niemand mehr einen Filter."}],
	"giesserei": ["Ginge das sauberer?", {
		1980: "Mit einem Elektroofen ginge es ohne Koks. Nur kommt der Strom hier noch aus Kohle.",
		2000: "Mit einem Elektroofen und Strom aus Wind und Sonne ginge es fast ohne CO2.",
		2020: "Stahl aus Koks will kaum noch jemand. Nach dem Umbau auf Elektroöfen bräuchten wir keinen Filter mehr."}],
	"zementwerk": ["Ginge das sauberer?", {
		1980: "Gegen das CO2 aus dem Kalkstein hilft kein Filter. Dafür hat noch niemand eine Lösung.",
		2000: "Gegen das CO2 aus dem Kalkstein hilft kein Filter. Forscher probieren Zement mit weniger Kalkstein aus.",
		2020: "Es gibt jetzt Zement mit gebranntem Ton und altem Beton, der viel weniger CO2 macht. Dafür muss das Werk umgebaut werden."}],
	"glashuette": ["Ginge das sauberer?", {
		1980: "Altglas hilft: Scherben schmelzen leichter als Sand, da brauche ich weniger Öl.",
		2000: "Zehn Prozent mehr Scherben sparen bis zu drei Prozent Energie. Noch besser wäre ein Ofen mit grünem Strom.",
		2020: "Mit einem Ofen, der mit grünem Strom läuft, gäbe es gar keinen Rauch mehr. Dafür braucht es den Umbau."}],
	"gewerbe": ["Wie viel Dreck macht die Halle?", {
		1980: "Die alte Esse bläst ordentlich Ruß raus. Ein Filter passt da nicht drauf, nur ein Umbau macht die Halle sauber.",
		2000: "Die Esse qualmt noch wie vor zwanzig Jahren. Mit Maschinen, die mit Strom laufen, wäre der Ruß weg.",
		2020: "Wir sind eine der letzten Hallen mit Kohle-Esse. Bau sie um, Max, dann raucht hier nichts mehr."}],
	"fabrik": ["Warum so viel Rauch?", {
		1980: "Rauch heißt Arbeit, junger Mann. Die Kessel brennen billige Kohle, und das bleibt vorerst so.",
		2000: "Alle reden vom Klima, ich rede vom Geld. Kohle ist billig, also wird sie verheizt.",
		2020: "Kohle, was sonst. Nur kauft mir den Stahl keiner mehr ab."}],
}

# Neue Fabriken und Hallen: von Anfang an ohne Rauch
const NEUBAU_FRAGE := "Warum raucht es hier nicht?"
const NEUBAU := {
	"montage_klein": "Wir schrauben und löten nur, da verbrennt nichts. In alten Fabriken trieb ein Kohlekessel alle Maschinen an, der hat geraucht.",
	"montagewerk": "Jede Maschine hat einen eigenen Elektromotor. In alten Fabriken trieb ein Kohlekessel alles an, darum haben sie so geraucht.",
	"technikwerk": "Unsere Pressen und Drehbänke laufen mit Strom. Früher trieb in den Fabriken ein Kohlekessel alles an. Einen Filter brauchen wir deshalb nicht.",
	"werkhalle": "Hier läuft alles mit Strom, nichts verbrennt. Früher brauchte jede Fabrik einen Kohlekessel mit Schornstein. Wir kommen ohne Schornstein und ohne Filter aus.",
	"holz": "Holz verbrennt bei uns sehr heiß und sauber, und der Staubfilter ist gleich eingebaut. Früher heizte hier jedes Haus mit Kohle, da hing der Ruß in allen Straßen.",
}
const LICHT_FRAGE := "Was ist hier anders als früher?"
const LICHT := {
	1980: "Früher haben wir jede Kiste einzeln getragen. Jetzt fährt ein Elektro-Stapler, der macht in der Halle keine Abgase.",
	2010: "Über uns leuchten jetzt LEDs, die brauchen etwa halb so viel Strom wie die alten Neonröhren. Und die Stapler laden mit Sonnenstrom.",
}

static func _je(d: Dictionary, jahr: int) -> String:   # der letzte Satz, dessen Jahrzehnt schon begonnen hat
	var s := ""
	for ab in d:
		if int(ab) <= jahr:
			s = d[ab]
	return s

static func _filter_satz(n: int, plaetze: int) -> String:
	if plaetze <= 0:
		return ""
	if n <= 0:
		return "Noch ist kein Filter eingebaut, darum raucht es so stark. "
	if n < plaetze:
		return "Schon eingebaut: %d von %d Filtern. Schau hinaus, der Rauch ist dünner geworden. " % [n, plaetze]
	if plaetze == 2:
		return "Beide Filter sind eingebaut. Staub und Ruß bleiben hängen, man sieht nur noch eine helle Fahne. "
	return "Alle %d Filter sind eingebaut. Staub und Ruß bleiben hängen, man sieht nur noch eine helle Fahne. " % plaetze

# z: umgebaut, mein, jahr, filter, plaetze, typ (Gebaeude-Art), sauber (kein Werk der Stadt raucht mehr), pleite
static func raum(id: String, alt: Dictionary, z: Dictionary) -> Dictionary:
	var r: Dictionary = alt.duplicate()
	var o: Array = (alt["options"] as Array).duplicate()
	var jahr: int = int(z["jahr"])
	var mein: bool = z["mein"]
	if id == "fabrik" and mein:   # Brachvogel ist weg
		r["npc"] = "Betriebsleiterin Vera"
		r["icon"] = "👩‍🏭"
		r["npc_bild"] = "technikwerk"
		r["title"] = "Alte Fabrik – Büro"
		r["greeting"] = "Guten Tag, Chef! Brachvogel hat seinen Schreibtisch geräumt. Bau das Werk um, dann hört der Rauch endlich auf."
		r["gruss_immer"] = true
		o = [{"label": "Wie sauber sind wir?", "reply": "Noch gar nicht. Vier Schornsteine mit Kohle und kein Filter. Nach dem Umbau kommt hier kein Rauch mehr heraus."}]
	if z["umgebaut"] and UMGEBAUT.has(id):
		var u: Array = UMGEBAUT[id]
		r["title"] = u[0]
		r["greeting"] = u[1]
		r["gruss_immer"] = true
		var neu: Array = [{"label": SAUBER_FRAGE, "reply": u[2]}, {"label": FRUEHER_FRAGE, "reply": u[3]}, {"label": FILTER_FRAGE, "reply": u[4]}]
		# was mit Rauch, Kohle und dem alten Besitzer zu tun hat, stimmt nicht mehr
		o = neu + o.filter(func(x): return x["label"] in ["Was wird hier gemacht?", "Wie wird aus Sand Glas?", "Kannst du auch Scheiben?"])
	elif SAUBERER.has(id) and not (id == "fabrik" and mein):
		var s: Array = SAUBERER[id]
		var text: String = _filter_satz(int(z["filter"]), int(z["plaetze"])) + _je(s[1], jahr)
		o = o.filter(func(x): return not x["label"] in [s[0], "Brauchst du etwas?"])
		o.append({"label": s[0], "reply": text})
		for i in o.size():
			if o[i]["label"] == "Wem gehört das Kraftwerk?" and (mein or jahr >= 2020):
				o[i] = {"label": o[i]["label"], "reply": "Dir, Max! Jetzt entscheidest du, wie es weitergeht." if mein else "Noch Viktor Brachvogel. Aber er ist pleite und will nur noch verkaufen."}
			elif o[i]["label"] == "Warum raucht es so?" and (mein or int(z["filter"]) > 0):
				o[i] = {"label": o[i]["label"], "reply": "Der Ofen läuft mit Koks. Dabei entstehen Ruß und CO2. Filter fangen den Ruß, das CO2 nicht."}
		if id == "gewerbe" and jahr >= 1990:
			r["greeting"] = "Hier wird noch viel mit der Hand gemacht, auch wenn jetzt ein Computer in der Ecke steht. Hast du etwas erfunden, das ich für dich bauen kann?"
		if id == "kraftwerk" and int(z["filter"]) >= int(z["plaetze"]):
			r["greeting"] = "Das ist der Leitstand. Mit deinen Filtern kommt viel weniger Dreck heraus, nur das CO2 bleibt. Fass bitte nichts an!"
	if NEUBAU.has(id):
		o.append({"label": NEUBAU_FRAGE, "reply": NEUBAU["holz" if String(z["typ"]) in ["pellet", "biomasse"] else id]})
	if id in ["lagerhalle", "lager_gross"]:
		o.append({"label": LICHT_FRAGE, "reply": _je(LICHT, jahr)})
	if id == "entschwefelung":
		if z["sauber"]:
			r["greeting"] = "Schön, dass Sie da sind! Seit in der Stadt keine Kohle mehr brennt, haben wir fast nichts mehr zu tun."
		if jahr >= 2000:
			o.append({"label": "Gibt es noch sauren Regen?", "reply": "Kaum noch. In Deutschland sind die Abgase mit Schwefel seit 1990 um etwa 95 Prozent gesunken, dank Anlagen wie dieser und weniger Kohle."})
	elif id == "staubfilter" and z["sauber"]:
		r["greeting"] = "Hallo Max! Die alten Werke rauchen nicht mehr. Unser Filter fängt jetzt fast nur noch Staub von der Straße."
	elif id == "fernwaerme" and jahr >= 2010:
		r["greeting"] = "Moin! Früher stand hier ein Kohlekessel. Heute heizen wir viele Häuser mit Abwärme und großen Wärmepumpen."
		o = o.filter(func(x): return x["label"] != "Was ist besser als viele Öfen?")
		o.push_front({"label": "Was ist besser als viele Öfen?", "reply": "Früher rauchte aus jedem Haus ein Ofen. Jetzt kommt die Wärme durch Rohre: aus Fabriken, die sie übrig haben, und aus Wärmepumpen. Da raucht nichts mehr."})
	elif id == "abgaspruef" and jahr >= 2010:
		r["greeting"] = "Willkommen! Früher haben wir hier Auspuffe gemessen. Bei Elektroautos gibt es keinen mehr."
		o = o.filter(func(x): return x["label"] != "Was bringt die Prüfung?")
		o.push_front({"label": "Was prüft ihr bei E-Autos?", "reply": "Bremsen, Reifen und Akku. Auch E-Autos machen etwas Feinstaub, weil sich die Reifen abreiben. Am saubersten ist das Fahrrad."})
	r["options"] = o
	return r
