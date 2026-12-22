extends RefCounted
# Artikel im Laden, nach Jahrzehnten: alles, was fuer Umwelt und Bau wichtig ist.
# Das Labor-Werkzeug fuer Erfindungen steht weiter in BuildingMap.TOOLS.

const DEKADEN := {
	1980: "Aufbruch: sparen, sammeln, selber bauen",
	1990: "Recycling wird normal",
	2000: "Energiewende beginnt",
	2010: "Digital und vernetzt",
	2020: "Klimaschutz überall",
	2030: "Die Stadt der Zukunft",
}

# id -> [Name, Bild, Preis, Jahr, Wirkung, Erklaerung]
# Wirkung: co2 = spart einmal t CO2, leben = EUR weniger Lebenshaltung im Monat,
#          bau = Bauen wird um % billiger, tempo = Bauen geht um % schneller
const ARTIKEL := {
	"jutebeutel": ["Jutebeutel", "👜", 10.0, 1980, {"leben": 2}, "„Jute statt Plastik“: hält jahrelang und spart viele Tüten."],
	"dichtband": ["Fenster-Dichtband", "🧵", 40.0, 1980, {"leben": 8}, "Keine Zugluft mehr, die Heizung läuft weniger."],
	"fahrrad": ["Stadtfahrrad", "🚲", 180.0, 1980, {"leben": 20}, "Spart Bus und Benzin, macht keinen Dreck."],
	"schubkarre": ["Schubkarre und Schaufel", "⛏️", 90.0, 1980, {"tempo": 2}, "Ohne sie bewegt sich auf der Baustelle nichts."],
	"regentonne": ["Regentonne", "🛢️", 60.0, 1981, {"leben": 4}, "Regenwasser gießt den Garten gratis."],
	"betonmischer": ["Betonmischer", "🌀", 650.0, 1981, {"tempo": 4}, "Mischt Beton, während du schon weiterbaust."],
	"steinwolle": ["Dämmwolle fürs Dach", "🧶", 400.0, 1982, {"leben": 15, "co2": 1.0}, "Die Wärme bleibt im Haus."],
	"altglascontainer": ["Mehrweg-Kiste", "🍾", 120.0, 1983, {"co2": 0.5, "leben": 3}, "Pfandflaschen werden bis zu 50-mal neu gefüllt."],
	"baugeruest": ["Baugerüst", "🚧", 1200.0, 1984, {"tempo": 3, "bau": 1}, "Sicher arbeiten in der Höhe."],
	"setzlinge": ["Baum-Setzlinge", "🌱", 150.0, 1985, {"co2": 1.0}, "Hundert kleine Bäume gegen das Waldsterben."],

	"akkus": ["Akkus mit Ladegerät", "🔋", 60.0, 1990, {"leben": 4}, "Hundertmal laden statt wegwerfen."],
	"trennset": ["Mülltrenn-Eimer", "🗑️", 80.0, 1991, {"co2": 1.0}, "Papier, Plastik, Bio und Rest getrennt sammeln."],
	"akkuschrauber": ["Akku-Bohrschrauber", "🔩", 250.0, 1992, {"tempo": 3}, "Schrauben ohne Kabel, überall auf der Baustelle."],
	"lehmputz": ["Lehmputz", "🧱", 600.0, 1993, {"co2": 1.0, "bau": 1}, "Natürlicher Baustoff, gut für die Raumluft."],
	"rcbeton": ["Recycling-Beton", "♻️", 1800.0, 1994, {"co2": 2.0, "bau": 2}, "Alte Mauern werden zu neuem Beton."],
	"minibagger": ["Minibagger", "🚜", 9000.0, 1995, {"tempo": 7}, "Eine Baugrube an einem Tag statt in einer Woche."],
	"zellulose": ["Zellulose-Dämmung", "📰", 900.0, 1996, {"co2": 1.5, "leben": 10}, "Dämmstoff aus altem Zeitungspapier."],
	"zisterne": ["Regenwasser-Zisterne", "💧", 2200.0, 1997, {"leben": 12}, "Regenwasser für Klospülung und Garten."],
	"cad": ["CAD-Bauprogramm", "📐", 2500.0, 1998, {"bau": 3}, "Pläne am Computer: weniger Fehler, weniger Abfall."],
	"oekostrom": ["Ökostrom-Vertrag", "🔌", 300.0, 1999, {"co2": 3.0}, "Strom aus Wind und Wasser statt aus Kohle."],

	"lasermesser": ["Laser-Entfernungsmesser", "🔴", 300.0, 2000, {"tempo": 2}, "Misst ein Zimmer in einer Sekunde."],
	"dreifachfenster": ["Passivhaus-Fenster", "🏠", 3500.0, 2000, {"leben": 18, "co2": 1.0}, "Drei Scheiben halten die Wärme drinnen."],
	"holzrahmen": ["Holzrahmen-Bausatz", "🌲", 4000.0, 2001, {"bau": 2, "co2": 2.0}, "Holz wächst nach und speichert CO2."],
	"waermebild": ["Wärmebild-Kamera", "📷", 4000.0, 2002, {"co2": 3.0}, "Zeigt, wo Häuser Wärme verlieren."],
	"gruendachset": ["Gründach-Set", "🌿", 2800.0, 2003, {"co2": 2.0}, "Pflanzen auf dem Dach kühlen und halten Regen zurück."],
	"gps": ["GPS-Vermessung", "🛰️", 5500.0, 2005, {"tempo": 4}, "Grundstücke vermessen mit Hilfe von Satelliten."],
	"carsharing": ["Carsharing-Karte", "🚗", 100.0, 2006, {"leben": 15}, "Ein Auto für viele, nur wenn man es braucht."],
	"bewegungsmelder": ["Bewegungsmelder", "💡", 120.0, 2007, {"leben": 4}, "Licht nur, wenn jemand da ist."],
	"sparpumpe": ["Sparsame Heizungspumpe", "♨️", 450.0, 2009, {"leben": 10}, "Braucht nur ein Zehntel des Stroms der alten Pumpe."],

	"insektenhotel": ["Insektenhotel", "🐝", 80.0, 2010, {"co2": 0.5}, "Wildbienen bestäuben Obst und Blumen."],
	"massivholz": ["Massivholz-Platten", "🏘️", 8000.0, 2011, {"bau": 2, "co2": 4.0}, "Damit baut man sogar Hochhäuser aus Holz."],
	"hochbeet": ["Hochbeet", "🥕", 200.0, 2012, {"leben": 8}, "Gemüse vor der Haustür, ohne Transport."],
	"drohne": ["Vermessungs-Drohne", "🚁", 3500.0, 2013, {"tempo": 4}, "Baustelle von oben prüfen, ganz ohne Gerüst."],
	"bim": ["Digitales Baumodell", "🖥️", 12000.0, 2014, {"bau": 4}, "Das ganze Haus erst am Computer, dann in echt."],
	"bauteilboerse": ["Bauteil-Börse", "🚪", 1500.0, 2015, {"bau": 2, "co2": 2.0}, "Alte Türen und Balken bekommen ein neues Haus."],
	"fassadengruen": ["Grüne Fassade", "🍃", 3000.0, 2016, {"co2": 3.0}, "Kletterpflanzen kühlen die Stadt im Sommer."],
	"luftsensor": ["Feinstaub-Sensoren", "🌫️", 900.0, 2017, {"co2": 2.0}, "Zeigen live, wo die Luft schlecht ist."],
	"ebagger": ["Elektro-Bagger", "🏗️", 45000.0, 2019, {"tempo": 5, "co2": 4.0}, "Leise und ohne Abgase."],

	"pflanzenkohle": ["Pflanzenkohle", "⚫", 1200.0, 2020, {"co2": 3.0}, "Bindet CO2 für Jahrhunderte im Boden."],
	"betondrucker": ["3D-Betondrucker", "🖨️", 60000.0, 2021, {"tempo": 8, "bau": 2}, "Druckt Wände Schicht für Schicht."],
	"schwammpflaster": ["Schwammstadt-Pflaster", "🧽", 6000.0, 2022, {"co2": 2.0}, "Regen versickert, statt Keller zu fluten."],
	"waermeplan": ["Wärmeplan der Stadt", "🗺️", 5000.0, 2023, {"co2": 5.0}, "Zeigt jedem Haus die beste saubere Heizung."],
	"klimabaeume": ["Klimabäume", "🌳", 4000.0, 2024, {"co2": 4.0}, "Arten, die Hitze und Trockenheit aushalten."],
	"holzmodul": ["Holz-Fertigmodule", "📦", 18000.0, 2025, {"tempo": 6, "bau": 2}, "Ganze Zimmer kommen fertig aus der Halle."],
	"pilzdaemmung": ["Dämmung aus Pilzen", "🍄", 7000.0, 2027, {"co2": 4.0, "leben": 12}, "Wächst in einer Woche und ist kompostierbar."],
	"materialpass": ["Digitaler Materialpass", "📋", 9000.0, 2028, {"bau": 3}, "Jedes Haus weiß, woraus es besteht: ein Rohstofflager."],

	"bauroboter": ["Bau-Roboter-Team", "🤖", 120000.0, 2030, {"tempo": 10}, "Arbeitet auch nachts, leise und genau."],
	"hkran": ["Wasserstoff-Kran", "🏗️", 80000.0, 2031, {"tempo": 4, "co2": 5.0}, "Hebt Tonnen, aus dem Auspuff kommt nur Wasserdampf."],
	"co2ziegel": ["CO2-Speicher-Ziegel", "🧱", 25000.0, 2032, {"co2": 8.0, "bau": 2}, "Diese Ziegel nehmen mehr CO2 auf, als sie machen."],
	"algenfassade": ["Algen-Fassade", "🟢", 35000.0, 2033, {"co2": 8.0}, "Algen in der Hauswand fressen CO2 und liefern Wärme."],
	"moor": ["Moor-Wiedervernässung", "🦆", 20000.0, 2034, {"co2": 10.0}, "Nasse Moore speichern mehr CO2 als Wälder."],
	"nebelfaenger": ["Nebelfänger", "🌁", 9000.0, 2036, {"leben": 15}, "Holt Trinkwasser aus der Luft."],
	"stadtzwilling": ["Digitaler Stadtzwilling", "🌐", 60000.0, 2037, {"bau": 5, "co2": 5.0}, "Probiert jede Idee erst am Computer aus."],
	"baumdrohnen": ["Baumpflanz-Drohnen", "🌲", 30000.0, 2038, {"co2": 10.0}, "Tausend Bäume am Tag, auch an steilen Hängen."],
}
const BAU_MAX := 30.0     # mehr Rabatt als so viel % gibt es nicht
const TEMPO_MAX := 50.0

var gekauft: Array = []

func speichern() -> Array:
	return gekauft

func laden(a: Array) -> void:
	gekauft = a

func _summe(art: String) -> float:
	var s := 0.0
	for id in gekauft:
		if ARTIKEL.has(id):
			s += float(ARTIKEL[id][4].get(art, 0))
	return s

func preisfaktor() -> float:
	return 1.0 - minf(_summe("bau"), BAU_MAX) / 100.0

func zeitfaktor() -> float:
	return 1.0 - minf(_summe("tempo"), TEMPO_MAX) / 100.0

func ersparnis_monat() -> float:
	return _summe("leben")

func co2_gespart() -> float:
	return _summe("co2")

func wirkung_text(id: String) -> String:
	var w: Dictionary = ARTIKEL[id][4]
	var t: Array = []
	if w.has("co2"):
		t.append("CO2 -%s t" % String.num(float(w["co2"]), 1).trim_suffix(".0").replace(".", ","))
	if w.has("leben"):
		t.append("spart %d € jeden Monat" % int(w["leben"]))
	if w.has("bau"):
		t.append("Bauen %d %% billiger" % int(w["bau"]))
	if w.has("tempo"):
		t.append("Bauen %d %% schneller" % int(w["tempo"]))
	return ", ".join(t)

static func ids_der_dekade(quelle: Dictionary, dekade: int) -> Array:
	var l: Array = quelle.keys().filter(func(id): return int(quelle[id][3]) / 10 * 10 == dekade)
	l.sort_custom(func(a, b): return int(quelle[a][3]) < int(quelle[b][3]))
	return l
