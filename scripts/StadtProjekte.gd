extends RefCounted
# Stadt-Projekte (Wunsch des Nutzers 26.12.2026): alle fuenf Jahre eines, jedes ein Jahr lang,
# je groesser, desto mehr Geld jeden Monat (3.000 bis 15.000 €, fest, ohne gewinn_faktor), Max arbeitet 2 h am Tag,
# immer nur eines zur Zeit.
# Werte sind Spielwerte, Quellen zum Umwelt-Bezug: docs/klimawissen.md

const MONATE := 12
const STUNDEN := 2.0

# co2 in Tonnen (einmal am Ende), luft/wasser/recycling/strom in Punkten wie in Klima.BAUWERK
const LISTE := [
	{"id": "lampen", "geld": 3000.0, "ab": 1981, "emoji": "💡", "name": "Neue Straßenlampen", "bild": "res://assets/landschaft/natriumlampe.png", "werte": {"co2": 8.0},
		"satz": "Gelbe Natriumlampen statt alter Quecksilberlampen: gleich hell, viel weniger Strom und CO2."},
	{"id": "tram", "geld": 8000.0, "ab": 1986, "emoji": "🚃", "name": "Elektrische Straßenbahn", "bild": "res://assets/verkehr/strassenbahn_v.png", "werte": {"co2": 10.0, "luft": 4.0},
		"satz": "In eine Straßenbahn passen so viele Leute wie in sehr viele Autos: weniger Abgase und CO2."},
	{"id": "staudamm", "geld": 10000.0, "ab": 1988, "emoji": "🌊", "name": "Staumauer und Wasserkraftwerk", "bild": "", "werte": {"co2": 15.0, "strom": 8.0},
		"satz": "Der Stausee in der Schlucht hebt Wasser auf. Brauchen viele gleichzeitig Strom, laufen in wenigen Minuten die Turbinen, ganz ohne Rauch."},
	{"id": "belag", "geld": 7000.0, "ab": 1990, "emoji": "🛣️", "name": "Neuer Straßenbelag", "bild": "", "werte": {"co2": 4.0, "luft": 1.0},
		"satz": "Auf glattem Asphalt rollen Autos und Räder leiser und leichter als auf Pflaster. In der Innenstadt bleiben die Pflastersteine."},
	{"id": "seilbahn", "geld": 8000.0, "ab": 1990, "emoji": "⛰️", "name": "Seilbahn auf den Berg", "bild": "", "werte": {"co2": 3.0, "zufrieden": 4.0},
		"satz": "Ein Motor in der Station zieht alle Gondeln mit Strom. So kommen alle ohne Auto und ohne Abgase auf den Berg. Oben bitte auf den Wegen bleiben, dort wachsen seltene Blumen."},
	{"id": "solar", "geld": 6000.0, "ab": 1991, "emoji": "☀️", "name": "Solardächer auf Schulen", "bild": "", "werte": {"co2": 6.0, "strom": 3.0},
		"satz": "Solarzellen auf den Schulen machen Strom aus Sonnenlicht, ganz ohne Rauch."},
	{"id": "fenster", "geld": 6000.0, "ab": 1993, "braucht": "dreifachglas", "emoji": "🪟", "name": "Fenstertausch", "bild": "", "werte": {"co2": 8.0, "luft": 1.0},
		"satz": "Fenster mit drei Scheiben halten die Wärme im Haus: weniger heizen, weniger Rauch und CO2."},
	{"id": "bahn", "geld": 10000.0, "ab": 1995, "emoji": "🚆", "name": "Oberleitung für die Eisenbahn", "bild": "res://assets/verkehr/tw_kopf_v.png", "werte": {}, "nutzen": "🌍 CO2 -6 t im Jahr, mit sauberem Strom bis -20 t",
		"satz": "E-Züge haben keinen Auspuff: kein Ruß am Gleis, und mit sauberem Strom fast kein CO2."},
	{"id": "gleis2", "geld": 10000.0, "ab": 1996, "emoji": "🛤️", "name": "Zweites Gleis für die Eisenbahn", "bild": "res://assets/verkehr/tw_kopf_v.png", "werte": {"co2": 5.0, "luft": 1.0},
		"satz": "Jede Richtung hat ihr eigenes Gleis: Kein Zug muss mehr warten, und mehr Leute und Waren fahren mit der Bahn statt auf der Straße."},
	{"id": "fernwaerme", "geld": 10000.0, "ab": 1996, "emoji": "♨️", "name": "Fernwärme", "bild": "res://assets/landschaft/heizzentrale.png", "werte": {"co2": 12.0, "luft": 3.0},
		"satz": "Abwärme aus dem Werk heizt Wohnungen: Viele kleine Öfen werden überflüssig."},
	{"id": "biogas", "geld": 8000.0, "ab": 2001, "emoji": "🍂", "name": "Biotonne und Biogas", "bild": "res://assets/landschaft/biotonne.png", "werte": {"co2": 6.0, "recycling": 4.0, "strom": 2.0},
		"satz": "Aus Küchenabfall wird Biogas für Strom und guter Kompost statt Müll."},
	{"id": "mauern", "geld": 7000.0, "ab": 2003, "emoji": "🏛️", "name": "Saubere Mauern", "bild": "res://assets/gebaeude_klein/rathaus.png", "werte": {"zufrieden": 3.0},
		"satz": "Kohlerauch hat Dom, Rathaus und Altbauten geschwärzt. Jetzt kommt der Ruß herunter, und in sauberer Luft bleiben sie hell."},
	{"id": "led", "geld": 6000.0, "ab": 2006, "emoji": "💡", "name": "LED-Straßenlampen", "bild": "res://assets/landschaft/led_lampe.png", "werte": {"co2": 5.0},
		"satz": "LED-Lampen brauchen noch einmal viel weniger Strom als die gelben Lampen."},
	{"id": "laden", "geld": 8000.0, "ab": 2011, "emoji": "🔌", "name": "Ladestationen", "bild": "res://assets/landschaft/ladestation.png", "werte": {"co2": 6.0, "luft": 3.0},
		"satz": "Mit Ladestationen können mehr Leute elektrisch fahren: kein Auspuff in der Stadt."},
	{"id": "speicher", "geld": 12000.0, "ab": 2016, "emoji": "🔋", "name": "Großer Stromspeicher", "bild": "res://assets/gebaeude/speicher_1.png", "werte": {"co2": 4.0, "strom": 6.0},
		"satz": "Der Speicher hebt Sonnenstrom für die Nacht auf."},
	{"id": "glasfaser", "geld": 10000.0, "ab": 2020, "emoji": "📡", "name": "Glasfaserkabel", "bild": "res://assets/landschaft/kabelrolle.png", "werte": {"co2": 5.0, "zufrieden": 2.0},
		"satz": "Daten flitzen als Licht durch Glas. Max bleibt jetzt zu Hause und ruft überall mit dem Bildschirm an: Das spart viele Fahrten."},
	{"id": "moor", "geld": 10000.0, "ab": 2021, "emoji": "🌾", "name": "Moor wieder nass machen", "bild": "res://assets/landschaft/moor.png", "werte": {"co2": 10.0, "wasser": 3.0},
		"satz": "Ein nasses Moor hält viel CO2 im Boden fest. Trocken gibt es das CO2 wieder ab."},
	{"id": "schwamm", "geld": 12000.0, "ab": 2026, "emoji": "🌳", "name": "Schwammstadt", "bild": "res://assets/landschaft/regenbeet.png", "werte": {"wasser": 5.0},
		"satz": "Beete statt Beton saugen Regen auf wie ein Schwamm: weniger Überschwemmung, kühlere Stadt."},
	{"id": "wasserstoff", "geld": 15000.0, "ab": 2031, "emoji": "💧", "name": "Grüner Wasserstoff", "bild": "res://assets/landschaft/elektrolyseur.png", "werte": {"co2": 15.0},
		"satz": "Mit Sonnen- und Windstrom wird aus Wasser Wasserstoff. Er kann im Stahlwerk die Kohle ersetzen."},
	{"id": "autofrei", "geld": 15000.0, "ab": 2036, "emoji": "🚶", "name": "Autofreie Innenstadt", "bild": "res://assets/landschaft/baum_laub.png", "werte": {"co2": 6.0, "luft": 3.0, "zufrieden": 3.0},
		"satz": "In der Innenstadt haben jetzt Leute, Räder und Straßenbahn Platz. Die Autos fahren außen herum: weniger Abgase, weniger Lärm."},
]

# Unterwegs muss Max im Rathaus entscheiden (Wunsch des Nutzers 26.12.2026), bis dahin ruht die Zahlung. Nicht immer
# gleich: 2 oder 3 Mal zu zufaelligen Monaten, immer eine Quizfrage dabei, andere Probleme und andere Folgen.
# Die erste Antwort ist die gute (wird gemischt angezeigt).
const BONUS_COINS := 1
const STRAFE_GELD := [1000.0, 1500.0, 2000.0, 3000.0]
const PROBLEM_EIGEN := {   # je Projekt eines, kommt zuerst
	"lampen": ["Die alten Quecksilberlampen stapeln sich im Lager. Wohin damit?", "Als Sondermüll abgeben", "In den Restmüll werfen", "Quecksilber ist giftig. Als Sondermüll wird es sicher gesammelt."],
	"tram": ["Die Straßenbahn quietscht laut in der Kurve.", "Schienen schmieren und schleifen lassen", "Die Fahrgäste sollen sich die Ohren zuhalten", "Gepflegte Schienen sind leise. Dann fahren auch mehr Leute gern mit."],
	"staudamm": ["Die Turbinen könnten noch mehr Wasser brauchen. Dann wäre der Bach darunter trocken.", "Immer genug Wasser im Bach lassen", "Den ganzen Bach in das Rohr leiten", "Dieses Restwasser brauchen Fische, Krebse und Pflanzen zum Leben."],
	"belag": ["Wohin mit den alten Pflastersteinen?", "In der Innenstadt wieder verwenden", "Auf die Deponie kippen", "Natursteine halten sehr lange. Wer sie wieder verwendet, spart Geld und neues Material."],
	"seilbahn": ["Genau dort, wo eine Stütze stehen soll, wachsen seltene Blumen.", "Die Stütze ein Stück weiter aufstellen", "Die Blumen einfach zubetonieren", "Auf dem Berg wachsen Pflanzen sehr langsam. Ein paar Meter Abstand retten sie."],
	"mauern": ["Womit sollen die alten Steine gereinigt werden?", "Sanft, mit feinem Strahl und wenig Druck", "Mit starker Säure", "Säure greift den Stein an. Sanft gereinigt hält er noch viele Jahre."],
	"solar": ["Ein Schuldach ist alt und undicht.", "Zuerst das Dach reparieren, dann die Solarzellen", "Die Solarzellen trotzdem gleich drauf", "Solarzellen bleiben viele Jahre oben. Das Dach darunter muss halten."],
	"fenster": ["In den neuen Zimmern beschlagen die Wände.", "Den Leuten zeigen, wie man kurz und kräftig lüftet", "Löcher in die neuen Fenster bohren", "Neue Fenster sind dicht. Kurz ganz öffnen bringt die feuchte Luft hinaus."],
	"bahn": ["Auf einem Mast, der heute fertig werden soll, brütet ein Vogelpaar.", "Zuerst an den anderen Masten weiterbauen", "Das Nest hinunterwerfen", "Nester mit Eiern oder Jungen sind geschützt. In ein paar Wochen sind die Jungen ausgeflogen."],
	"gleis2": ["Im Schotter neben dem alten Gleis wohnen Eidechsen.", "Zuerst neue Steinhaufen für sie anlegen", "Den Schotter sofort überdecken", "Eidechsen sind geschützt. In den neuen Steinhaufen können sie sich weiter sonnen und verstecken."],
	"fernwaerme": ["Die Rohre verlieren unterwegs viel Wärme.", "Die Rohre dick dämmen", "Dünn dämmen, das ist billiger", "Gute Dämmung bringt die Wärme bis in die Wohnung, Jahr für Jahr."],
	"biogas": ["In den Biotonnen liegen Plastiksäcke.", "Den Leuten erklären: Plastik gehört nicht hinein", "Alles zusammen vergären", "Plastik verrottet nicht und verschmutzt den Kompost."],
	"led": ["Welches Licht sollen die neuen Lampen haben?", "Warmweiß und nur nach unten", "Grellweiß in alle Richtungen", "Warmes Licht nach unten stört Insekten und den Schlaf weniger."],
	"laden": ["Wo sollen die Ladestationen hin?", "Zu Wohnblocks, Schule und Bahnhof", "Alle vor das Rathaus", "Geladen wird dort, wo die Autos lange stehen."],
	"speicher": ["Ein paar Akkus sind kaputt. Wohin damit?", "Zum Batterie-Recycling", "Auf die Mülldeponie", "In Akkus stecken wertvolle Metalle, die man wieder verwenden kann."],
	"glasfaser": ["Beim Graben taucht ein Wasserrohr auf, das in keinem Plan steht.", "Anhalten und das Wasserwerk fragen", "Einfach weiterbaggern", "Ein zerrissenes Rohr macht viel Schaden. Nachfragen kostet nur einen Tag."],
	"moor": ["Ein Bauer sorgt sich um seine Wiese am Moor.", "Gemeinsam planen und ihm für die nasse Fläche Geld geben", "Die Wiese einfach fluten", "Klimaschutz klappt auf Dauer nur, wenn die Betroffenen mitmachen."],
	"schwamm": ["Für ein Regenbeet sollen Parkplätze weichen.", "Mit den Anwohnern reden und gemeinsam eine Lösung suchen", "Alles wieder zubetonieren", "Offener Boden nimmt Regen auf, Beton nicht."],
	"wasserstoff": ["Woher soll der Strom für den Wasserstoff kommen?", "Nur aus Sonne und Wind", "Aus dem Kohlekraftwerk", "Grün ist Wasserstoff nur mit Strom aus erneuerbaren Quellen."],
	"autofrei": ["Die Ladenbesitzer sorgen sich: Wie kommt ohne Autos die Ware herein?", "Lieferwagen dürfen früh am Morgen kurz hinein", "Dann gibt es eben keine Ware", "So bleiben die Läden voll, und tagsüber gehört die Straße den Leuten."],
}
const FRAGEN := {   # zur Halbzeit eine Quizfrage: [Frage, richtig, falsch, Erklaerung, falsch]
	"lampen": ["Wie viel Licht macht eine Natriumlampe aus gleich viel Strom wie eine Quecksilberlampe?", "Etwa doppelt so viel", "Nur halb so viel", "Darum spart die Stadt damit Strom.", "Genau gleich viel"],
	"tram": ["Welche Spannung braucht eine Straßenbahn aus der Oberleitung?", "Etwa 600 bis 750 Volt Gleichstrom", "230 Volt wie aus der Steckdose", "Die meisten Straßenbahnen fahren mit 600 bis 750 Volt, die große Eisenbahn bei uns mit 15.000 Volt.", "15.000 Volt wie die Eisenbahn"],
	"staudamm": ["Wozu staut man das Wasser zu einem See?", "Um Strom zu machen, wenn man ihn braucht", "Damit das Wasser wärmer wird", "Der See ist ein Vorrat. Das Wasser bleibt oben, bis viele gleichzeitig Strom brauchen.", "Um mehr Regen zu bekommen"],
	"belag": ["Auf welcher Straße sind Autos am lautesten?", "Auf Kopfsteinpflaster", "Auf glattem Asphalt", "Auf Pflaster rumpeln die Reifen über jede Fuge. Glatter Asphalt ist leiser.", "Auf allen gleich laut"],
	"seilbahn": ["Wo sitzt der Motor einer Seilbahn?", "In einer der beiden Stationen", "In jeder Gondel", "Ein einziger Motor bewegt das Seil und damit alle Gondeln. Sie brauchen keinen Tank und keinen Akku.", "Oben auf jeder Stütze"],
	"mauern": ["Woher kommt der schwarze Belag auf alten Mauern?", "Aus Ruß und Abgasen", "Stein wird im Alter von selbst schwarz", "Ruß, Staub und Abgase bilden auf dem Stein dunkle Krusten.", "Die Baumeister haben ihn schwarz gestrichen"],
	"solar": ["Liefert eine Solarzelle auch bei Wolken Strom?", "Ja, aber weniger", "Nein, gar nicht", "Auch das Licht durch die Wolken lässt sich nutzen.", "Sogar mehr als bei Sonne"],
	"fenster": ["Welches Fenster hält die Wärme am besten im Haus?", "Eines mit drei Scheiben", "Eines mit einer dicken Scheibe", "Das Gas zwischen den Scheiben hält die Wärme zurück, nicht das Glas selbst.", "Eines ohne Rahmen"],
	"bahn": ["Woher bekommt ein E-Zug seinen Strom?", "Über den Bügel auf dem Dach aus der Oberleitung", "Aus einem Tank unter dem Boden", "Der Bügel drückt von unten an den Draht. Der Strom fließt durch den Motor und über die Schienen zurück.", "Aus den Lampen am Bahnsteig"],
	"gleis2": ["Wo können sich zwei Züge auf einer Strecke mit nur einem Gleis begegnen?", "Nur an einer Ausweichstelle", "Überall", "Dort wartet immer einer auf den anderen. Mit zwei Gleisen fällt das Warten weg.", "Nur auf einer Brücke"],
	"fernwaerme": ["Woher kann die Wärme für Fernwärme kommen?", "Aus der Abwärme von Werken", "Aus dem Gefrierschrank im Laden", "So heizt Wärme, die sonst verloren geht.", "Aus dem Mondlicht"],
	"biogas": ["Welches Gas entsteht, wenn Küchenabfall ohne Luft vergärt?", "Methan, damit macht man Strom", "Sauerstoff", "Methan muss gut eingefangen werden: In der Luft heizt es das Klima stark auf.", "Helium"],
	"led": ["Warum sparen LED-Lampen Strom?", "Sie machen mehr Licht und weniger Wärme", "Sie leuchten nur jede zweite Nacht", "Weniger Strom für gleich viel Licht heißt weniger CO2.", "Sie brennen mit Gas"],
	"laden": ["Wann ist ein Elektro-Auto am besten für das Klima?", "Mit Strom aus Sonne und Wind", "Mit Strom aus Kohle", "Wie sauber das Auto ist, hängt auch vom Strom ab.", "Wenn es den ganzen Tag lädt und nie fährt"],
	"speicher": ["Wozu braucht man große Stromspeicher?", "Damit Sonnenstrom auch am Abend da ist", "Damit die Sonne länger scheint", "Sonne und Wind liefern nicht immer gleich viel.", "Um Strom loszuwerden"],
	"glasfaser": ["Womit schickt eine Glasfaser Nachrichten durch die Leitung?", "Mit Licht", "Mit Wasser", "Ein Laser blitzt viele Milliarden Mal in der Sekunde. Das Licht läuft durch das Glas bis ins Haus.", "Mit Schall"],
	"moor": ["Woraus besteht der Boden in einem Moor?", "Aus Torf: alten Pflanzen voller Kohlenstoff", "Aus reinem Sand", "Bleibt der Torf nass, bleibt der Kohlenstoff im Boden.", "Aus Kalkstein"],
	"schwamm": ["Was nimmt bei starkem Regen am meisten Wasser auf?", "Eine Wiese mit Beeten", "Ein Parkplatz aus Asphalt", "Was versickert, überschwemmt keine Keller.", "Ein Dach aus Blech"],
	"wasserstoff": ["Woraus wird grüner Wasserstoff gemacht?", "Aus Wasser, mit Strom aus Sonne und Wind", "Aus Kohle", "Strom teilt das Wasser in Wasserstoff und Sauerstoff.", "Aus Erdöl"],
	"autofrei": ["Wie viele Fahrräder passen auf einen einzigen Autoparkplatz?", "Etwa 6 bis 10", "Nur eines", "Räder brauchen viel weniger Platz als Autos. So bleibt Platz für Bäume und Bänke.", "Etwa 50"],
}
const PROBLEME := [   # [Problem, gute Antwort, schlechte Antwort, Erklaerung]
	["Starker Frost: Auf der Baustelle friert alles ein.", "Arbeiten verlegen, die bei Kälte gehen", "Trotz Frost weiterbauen", "Bei Frost wird manches Material brüchig und muss später neu gemacht werden."],
	["Eine Zeitung schreibt, das Projekt bringt nichts.", "Die Zahlen zeigen und zur Besichtigung einladen", "Die Zeitung beschimpfen", "Gute Gründe und echte Zahlen überzeugen am besten."],
	["Vom alten Material bleibt viel übrig.", "Trennen und zum Recycling bringen", "Alles in eine Grube kippen", "Getrenntes Material wird wieder zu neuen Dingen."],
	["Die Lieferung der Teile verspätet sich um Wochen.", "Arbeiten umplanen und ehrlich Bescheid sagen", "Billige Teile ohne Prüfung einbauen", "Ungeprüfte Teile gehen schnell kaputt und werden zu Müll."],
	["Die Leute beschweren sich über den Baulärm.", "Zur Versammlung einladen und nur am Tag bauen", "Nachts durcharbeiten", "Wer gefragt wird, macht eher mit."],
	["Ein Arbeiter ist ohne Helm unterwegs.", "Arbeit stoppen und Helm aufsetzen lassen", "Wegschauen", "Sicherheit geht immer vor."],
	["Die Kosten laufen davon.", "Nachrechnen und dem Stadtrat offen berichten", "Die Rechnungen verstecken", "Offene Zahlen schaffen Vertrauen. Versteckte Kosten kommen doch ans Licht."],
	["Beim Graben steht ein großer alter Baum im Weg.", "Um den Baum herum planen", "Den Baum fällen", "Ein alter Baum speichert CO2 und kühlt im Sommer."],
	["Brachvogel bietet billiges Material ohne Herkunftsnachweis an.", "Ablehnen und bei einer geprüften Firma kaufen", "Sofort zugreifen", "Ohne Nachweis weiß niemand, ob Schadstoffe darin sind."],
]

var map                        # BuildingMap
var stand: Dictionary = {}     # id -> bezahlte Monate
var aktiv: String = ""
var sprung: bool = false       # gerade wird ein Jahr uebersprungen
var offen: int = 0             # Monat, dessen Problem noch nicht entschieden ist (0 = keines)
var plan: Array = []           # [[Monat, "eigen"|"frage"|"allg", Nummer]] fuer das laufende Projekt
var verzug: int = 0            # Monate Verzoegerung nach falscher Antwort: kein Geld
# Ausschreibung (Wunsch des Nutzers 27.12.2026): Die Stadt vergibt das Projekt. Max beantwortet im Rathaus alle Fragen des
# Projekts in zufaelliger Reihenfolge. Reicht es nicht, gibt es nach einem Monat dieselben noch einmal, dann baut Brachvogel.
const Fragen := preload("res://scripts/AusschreibungFragen.gd")
const Sprache := preload("res://scripts/Sprache.gd")
# Worum es geht und was zu tun ist, erklaert vor den Fragen (Wunsch des Nutzers 27.12.2026)
const AUFTRAG := {
	"lampen": ["Unsere Straßen haben alte Quecksilberlampen. Sie brauchen viel Strom, und Quecksilber ist giftig. Neue Natriumlampen machen aus gleich viel Strom doppelt so viel Licht.", ["Zählen, wo Lampen stehen und wo es zu dunkel ist", "Strom abschalten, alte Lampen abbauen und als Sondermüll abgeben", "Neue Lampen auf die Masten setzen und parallel anschließen", "Prüfen, ob alle leuchten und niemanden blenden"]],
	"tram": ["Die Stadt bekommt eine elektrische Straßenbahn rund um Rathaus, Universität und Unipark. Eine volle Bahn ersetzt sehr viele Autos und hat keinen Auspuff.", ["Die Strecke und die Haltestellen planen", "Schienen in die Straße legen und verschweißen", "Masten setzen und die Oberleitung spannen", "Haltestellen bauen und Probe fahren"]],
	"staudamm": ["In der Schlucht zwischen den Bergen fällt das Wasser tief hinunter. Eine Mauer staut es zu einem See, und ein Kraftwerk macht daraus Strom ohne Rauch. Dann verbrennt das Kohlekraftwerk weniger Kohle.", ["Den Fels prüfen und den Wanderweg mit den Leuten absprechen", "Den Fluss umleiten und die Mauer aus Beton gießen", "Druckrohr, Turbine und Generator einbauen", "Den See langsam füllen und immer genug Wasser im Bach lassen"]],
	"belag": ["Die alten Pflasterstraßen sind laut und holprig. Glatter Asphalt ist leiser, und Radfahrer bekommen einen eigenen Weg. In der Innenstadt bleibt das Pflaster.", ["Pflaster aufnehmen und die Steine aufheben", "Schotter einfüllen und fest pressen", "Heißen Asphalt verteilen und walzen", "Radwege, Gehsteige und Zebrastreifen anlegen"]],
	"seilbahn": ["Viele Leute wünschen sich eine Seilbahn auf unseren Berg. Sie fährt mit Strom: kein Stau, keine Abgase, und auch wer nicht gut zu Fuß ist, kommt hinauf.", ["Mit Fachleuten Plätze suchen, wo der Bau der Natur am wenigsten schadet", "Talstation und Bergstation bauen, mit Einstieg ohne Stufen", "Stützen aufstellen und das Stahlseil darüber ziehen", "Gondeln einhängen, Bremsen prüfen und Probe fahren"]],
	"solar": ["Auf die Schuldächer kommen Solarzellen. Sie machen aus Sonnenlicht Strom für die Klassenzimmer, ganz ohne Rauch.", ["Dächer prüfen: Sind sie dicht, tragen sie das Gewicht, scheint die Sonne darauf?", "Gestelle montieren und Solarmodule festschrauben", "Kabel legen und den Wechselrichter anschließen", "Alles prüfen und eine Anzeige in den Schulgang hängen"]],
	"fenster": ["Schulen, Ämter und alte Wohnhäuser haben noch Fenster mit nur einer Scheibe. Dort geht viel Wärme verloren. Deine Dreifach-Verglasung hält sie drinnen.", ["Alle Fenster genau ausmessen", "Die neuen Fenster in der Glashütte bestellen", "Alte Fenster ausbauen und Glas und Holz getrennt sammeln", "Neue Fenster einsetzen, rundherum dämmen und das Lüften erklären"]],
	"bahn": ["Unsere Züge fahren noch mit Diesel. Das macht Ruß und CO2. Mit einer Oberleitung fahren sie elektrisch, leiser und ohne Auspuff.", ["Die Strecke vermessen und Plätze für die Masten aussuchen", "Fundamente gießen und Masten aufstellen", "Den Fahrdraht aus Kupfer spannen und isolieren", "Strom einschalten, Probe fahren und die Lokführer schulen"]],
	"gleis2": ["Unsere Züge müssen auf den Gegenzug warten, weil es fast überall nur ein Gleis gibt. Mit einem zweiten Gleis fahren mehr Züge, und mehr Leute lassen das Auto stehen.", ["Die Strecke vermessen: Wo ist neben dem Gleis Platz?", "Boden glätten und fest pressen, dann Schotter einfüllen", "Schwellen legen, Schienen festschrauben und Weichen einbauen", "Signale aufstellen und beide Gleise Probe fahren"]],
	"fernwaerme": ["Im Werk geht viel Wärme ungenutzt in die Luft. Mit Rohren bringen wir sie in die Wohnungen. Dann braucht dort niemand mehr einen Kohleofen.", ["Eine Heizzentrale beim Werk bauen", "Straßen aufgraben und gedämmte Rohre verlegen, hin und zurück", "In jedes Haus einen Wärmetauscher einbauen", "Wasser einfüllen, Pumpen starten und die alten Öfen abholen"]],
	"biogas": ["Küchenabfall ist kein Müll. In einer Anlage machen Bakterien daraus Biogas für Strom, und übrig bleibt guter Dünger.", ["An jedes Haus eine Biotonne stellen", "Den Leuten erklären, was hinein darf", "Den dichten Gärbehälter und den Gasmotor bauen", "Die Abholung planen und den Dünger zu den Bauern bringen"]],
	"mauern": ["Kohlerauch hat Dom, Rathaus und Altbauten schwarz gemacht. Wir holen den Ruß herunter, ohne den alten Stein zu beschädigen.", ["An einer kleinen Stelle testen, was der Stein verträgt", "Gerüste aufstellen und Wege für Fußgänger sichern", "Die Mauern sanft reinigen und das Schmutzwasser auffangen", "Risse schließen und Fugen neu füllen"]],
	"led": ["Die gelben Lampen werden durch LED-Lampen ersetzt. Sie brauchen noch weniger Strom, halten viele Jahre und lassen sich in der Nacht dimmen.", ["In einer Probestraße testen, welches Licht den Leuten gefällt", "Alte Lampen abbauen und zur Sammelstelle bringen", "LED-Lampen montieren: warmes Licht, nur nach unten", "Dimmer und Bewegungsmelder einstellen"]],
	"laden": ["Immer mehr Leute wollen elektrisch fahren, aber viele haben keine eigene Steckdose am Parkplatz. Darum bekommt die Stadt Ladestationen für alle.", ["Plätze aussuchen, wo Autos lange stehen: Wohnblocks, Schule, Bahnhof", "Starke Stromkabel im Boden verlegen", "Stationen aufstellen und den FI-Schutzschalter prüfen", "Parkplätze markieren und das Bezahlen einfach machen"]],
	"speicher": ["Mittags gibt es viel Sonnenstrom, am Abend fehlt er. Ein großer Speicher aus Akkus hebt ihn auf, dann läuft das Kohlekraftwerk seltener.", ["Einen sicheren Platz mit Abstand zu Häusern vorbereiten", "Akkus aufstellen und in Reihen und Gruppen verschalten", "Kühlung, Brandschutz und Temperaturfühler einbauen", "Ans Stromnetz anschließen und mit der Feuerwehr üben"]],
	"glasfaser": ["Die alten Kupferkabel sind langsam. Durch Glasfasern laufen Daten als Licht, mit viel weniger Strom. Dann geht vieles per Videoanruf, und wir sparen Fahrten.", ["Mit Wasserwerk und Straßenbau absprechen, wo ohnehin gegraben wird", "Schmale Gräben ziehen und die Leerrohre hineinlegen", "Verteilerkästen aufstellen und die Fasern einblasen", "Gräben schließen und jedes Haus anschließen"]],
	"moor": ["Das Moor am Stadtrand wurde früher entwässert. Trocken gibt der Torf viel CO2 ab. Wird es wieder nass, bleibt der Kohlenstoff im Boden.", ["Mit den Bauern reden und eine gute Lösung finden", "Die Gräben mit Dämmen aus Holz und Torf verschließen", "Messrohre setzen und den Wasserstand prüfen", "Einen Holzsteg für Besucher bauen"]],
	"schwamm": ["Bei Starkregen laufen Keller voll, im Sommer ist es zu heiß. Beete, Bäume und Speicher saugen den Regen auf wie ein Schwamm und kühlen die Stadt.", ["Beton und Asphalt aufbrechen, wo man sie nicht braucht", "Regenbeete mit einer Schicht Kies anlegen", "Bäume pflanzen, die Hitze vertragen", "Zisternen einbauen und Dächer begrünen"]],
	"wasserstoff": ["Unser Stahlwerk braucht Kohle, um Eisen aus Erz zu holen. Grüner Wasserstoff kann das auch, und dabei entsteht Wasser statt CO2.", ["Strom aus Sonne und Wind und genug Wasser sichern", "Den Elektrolyseur bauen, der Wasser mit Strom teilt", "Drucktanks und dichte Leitungen zum Stahlwerk bauen", "Die Arbeiter schulen und alles auf Sicherheit prüfen"]],
	"autofrei": ["Rund um Rathaus und Dom sollen die Straßen den Leuten gehören. Autos fahren außen herum, Straßenbahn und Räder dürfen hinein.", ["Mit Anwohnern und Läden Regeln für Lieferungen ausmachen", "Helles, ebenes Pflaster legen", "Bäume, Bänke und Radständer aufstellen", "Poller einbauen, die für Rettung und Feuerwehr versinken"]],
}
# Kleine Projekte (unter 10.000 € im Monat) 10 Fragen, grosse 20 (Wunsch des Nutzers 29.12.2026, vorher alle 24);
# vier von fuenf muessen richtig sein. Welche drankommen, ist Zufall, aber aus moeglichst vielen Themen.
const FRAGEN_KLEIN := 10
const FRAGEN_GROSS := 20
const GROSS_AB := 10000.0
const FREMD_WERT := 0.5        # baut es ein anderer, bringt es der Stadt nur die Haelfte
const THEMEN := {"T": "🔧 Technik", "U": "🌿 Umwelt", "V": "🟢 Verkehr", "S": "👥 Soziales", "M": "🔢 Mathe", "D": "📖 Sprache", "G": "🏺 Geschichte", "E": "🌍 Geografie"}
var bewerb: Dictionary = {}    # {"id", "liste": [Nummern], "nr", "gut", "versuch", "warte": Tage bis zum 2. Versuch}
var test_id: String = ""       # Admin probiert dieses Projekt aus (ProjektTest.gd)
var bereit: String = ""        # Ausschreibung gewonnen, Projekt noch nicht gestartet
var verloren: Dictionary = {}  # id -> true: baut ein anderer
var fremd: String = ""         # daran baut der andere gerade
var _bilder: Array = []        # Schmuck auf der Karte
var _bilder_stand: String = ""
var _zeit: int = 0

func _init(karte = null) -> void:
	map = karte

func speichern() -> Dictionary:
	return {"stand": stand, "aktiv": aktiv, "offen": offen, "verzug": verzug, "plan": plan, "bewerb": bewerb, "bereit": bereit, "verloren": verloren, "fremd": fremd, "v": 2}

func laden(d: Dictionary, alt_lampen: int = -1) -> void:
	stand = {}
	for k in d.get("stand", {}):
		stand[k] = int(d["stand"][k])
	aktiv = String(d.get("aktiv", ""))
	offen = int(d.get("offen", 0))
	verzug = int(d.get("verzug", 0))
	plan = (d.get("plan", []) as Array).duplicate(true)
	bewerb = (d.get("bewerb", {}) as Dictionary).duplicate(true)
	bereit = String(d.get("bereit", ""))
	verloren = (d.get("verloren", {}) as Dictionary).duplicate()
	fremd = String(d.get("fremd", ""))
	if int(d.get("v", 1)) < 2 and map._year() >= 1990:   # in alten Staenden liegt der Asphalt schon
		stand["belag"] = MONATE
	if alt_lampen >= 0 and not stand.has("lampen"):   # erster Stand mit nur den Lampen
		stand["lampen"] = alt_lampen
		aktiv = "lampen" if alt_lampen < MONATE else ""
	_weg()
	if tram != null and is_instance_valid(tram):   # anderer Stand, andere Stadt
		tram.queue_free()
		tram = null
		map._welt.setze_bahn_pflaster([])

# So weit ist der neue Strassenbelag, 0 bis 1
func belag() -> float:
	return clampf(float(stand.get("belag", 0)) / MONATE, 0.0, 1.0)

# Gebaeude der Stadt, die beim Projekt "Saubere Mauern" gereinigt werden, der Reihe nach
func _putzen(w, teil: float) -> void:
	var ids: Array = ["rathaus", "dom", "uni"] + map.objs.map(func(o): return o["id"]).filter(func(i): return String(i).begins_with("altbau_") or i in ["altstadt_w", "altstadt_r"])
	w.setze_geputzt(ids.slice(0, int(ceil(ids.size() * teil))))

func eintrag(id: String) -> Dictionary:
	for p in LISTE:
		if p["id"] == id:
			return p
	return {}

func fertig(id: String) -> bool:
	return int(stand.get(id, 0)) >= MONATE

var _platz_da: Array = [0, false]   # Jahr, Platz fuer die Talstation

# In aelteren Staenden hat Max die Oberleitung schon selbst gebaut: dann gibt es das Projekt nicht mehr
func entfaellt(id: String) -> bool:
	if id == "staudamm":   # erst wenn Berg, Hochalm und Schlucht da sind
		return map._welt == null or map._welt.hochalm == null or map._welt.hochalm.schlucht == null
	if id == "seilbahn":   # braucht den grossen Berg und einen freien Platz davor
		if map._welt == null or map._welt.berg == null:
			return true
		if not map._find(map._welt.Seilbahn.PLATZ).is_empty():
			return false
		if int(_platz_da[0]) != map._year():   # einmal im Jahr nachsehen
			_platz_da = [map._year(), map._seilbahn_suchen().x != -9999]
		return not _platz_da[1]
	if id == "gleis2":   # alte Staedte ohne Platz am Bahnhof
		var b = map._welt.bahn if map._welt != null else null
		return b != null and b.kreis != null and not b.hat_weiche()
	return id == "bahn" and map.bahnstrom.selbst()

# Manche Projekte brauchen eine Erfindung von Max (Wunsch des Nutzers 27.12.2026: Fenstertausch erst mit Dreifach-Verglasung).
# Solange sie fehlt, ist das naechste Projekt dran, das ohne geht.
func _hat_erfindung(p: Dictionary) -> bool:
	if p["id"] == "gleis2" and not map.bahnstrom.elektrisch:   # erst die Oberleitung (Wunsch des Nutzers 31.12.2026)
		return false
	return not p.has("braucht") or p["braucht"] in map.researched

# Dieses Projekt wartet nur noch auf die Erfindung; {} = keines
func wartet_auf_erfindung() -> Dictionary:
	for p in LISTE:
		if p.has("braucht") and not _hat_erfindung(p) and not fertig(p["id"]) and not verloren.has(p["id"]) and map._year() >= int(p["ab"]):
			return p
	return {}

# Das laufende Projekt, sonst das naechste, das schon dran ist; {} = gerade keines
func naechstes() -> Dictionary:
	if aktiv != "":
		return eintrag(aktiv)
	if test_id != "":
		return {} if fertig(test_id) else eintrag(test_id)
	for p in LISTE:
		if not fertig(p["id"]) and not verloren.has(p["id"]) and not entfaellt(p["id"]) and _hat_erfindung(p) and map._year() >= int(p["ab"]):
			return p
	return {}

func laeuft() -> bool:
	return aktiv != "" and not eintrag(aktiv).is_empty()

func stunden() -> float:
	return STUNDEN if laeuft() else 0.0

func geld_monat() -> float:
	return float(eintrag(aktiv)["geld"]) if laeuft() and offen == 0 and verzug == 0 else 0.0

func rest_tage() -> float:
	return (MONATE - int(stand.get(aktiv, 0))) * map.TAGE_MONAT

func start() -> bool:
	var p: Dictionary = naechstes()
	if p.is_empty() or laeuft() or bereit != String(p["id"]) or map._free_hours() < STUNDEN:
		return false
	aktiv = p["id"]
	bereit = ""
	stand[aktiv] = 0
	offen = 0
	verzug = 0
	plan = _neuer_plan()
	_zeit = 0
	map._rebuild_hand(true)
	map.auftraege.auffrischen()
	return true

# ---- Ausschreibung im Rathaus ----
func _fragen(id: String) -> Array:
	return Fragen.EN[id] if Sprache.an else Fragen.DE[id]

# Kann Max jetzt im Rathaus antreten?
func ausschreibung_offen() -> bool:
	var p: Dictionary = naechstes()
	return not p.is_empty() and not laeuft() and bereit != String(p["id"]) and float(bewerb.get("warte", 0.0)) <= 0.0

# Tage bis zum zweiten Versuch, 0 = keine Wartezeit
func wartezeit() -> float:
	return float(bewerb.get("warte", 0.0))

func wann() -> String:
	return "morgen" if wartezeit() <= 1.0 else "in %d Tagen" % int(ceil(wartezeit()))

func angefangen() -> bool:
	return int(bewerb.get("nr", 0)) > 0

# So viele Fragen stellt die Stadt bei diesem Projekt
func fragen_zahl(id: String) -> int:
	if String(bewerb.get("id", "")) == id and (int(bewerb["nr"]) > 0 or int(bewerb["versuch"]) > 1) and not (bewerb["liste"] as Array).is_empty():   # schon angefangen
		return bewerb["liste"].size()
	return mini(_fragen(id).size(), FRAGEN_GROSS if float(eintrag(id)["geld"]) >= GROSS_AB else FRAGEN_KLEIN)

func noetig(id: String) -> int:
	return ceili(fragen_zahl(id) * 0.8)

func _auswahl(id: String) -> Array:
	var alle: Array = range(_fragen(id).size())
	alle.shuffle()
	var l: Array = []
	var themen: Dictionary = {}
	for nr in alle:   # zuerst aus jedem Thema eine
		if not themen.has(_fragen(id)[nr][0]):
			themen[_fragen(id)[nr][0]] = true
			l.append(nr)
	for nr in alle:
		if not nr in l:
			l.append(nr)
	l = l.slice(0, fragen_zahl(id))
	l.shuffle()
	return l

# Die naechste Frage: {projekt, nr, von, noetig, versuch, gut, thema, frage, antworten, warum}; antworten[0] ist richtig
func frage() -> Dictionary:
	if not ausschreibung_offen():
		return {}
	var p: Dictionary = naechstes()
	if String(bewerb.get("id", "")) != String(p["id"]):
		bewerb = {"id": p["id"], "liste": [], "nr": 0, "gut": 0, "versuch": 1, "warte": 0.0}
	if (bewerb["liste"] as Array).size() != fragen_zahl(p["id"]):   # neu, oder noch nicht angefangen mit der alten Zahl
		bewerb["liste"] = _auswahl(p["id"])
	var f: Array = _fragen(p["id"])[int(bewerb["liste"][int(bewerb["nr"])])]
	return {"projekt": p, "nr": int(bewerb["nr"]) + 1, "von": bewerb["liste"].size(), "noetig": noetig(p["id"]), "versuch": int(bewerb["versuch"]), "gut": int(bewerb["gut"]),
		"thema": THEMEN[f[0]], "frage": f[1], "antworten": f.slice(2, 4 if bewerb.has("joker") else 6), "warum": f[6]}

# Joker: zwei falsche Antworten verschwinden, kostet AI-Coins (je Frage einmal)
func joker_geht() -> bool:
	return not bewerb.has("joker") and map.aicoins.coins >= map.erftest.JOKER_COINS

func joker() -> void:
	if joker_geht() and map.aicoins.zahle(map.erftest.JOKER_COINS):
		bewerb["joker"] = true

# Fuer AI-Coins gehoert das Projekt gleich Max, ohne (weitere) Fragen: schon zu Beginn, bei jeder Frage und nach dem Durchfallen
# (Wunsch des Nutzers 31.12.2026 und 1.1.2027). "" = geht nicht
const OHNE_COINS := 10
const OHNE_FRAGEN := "⚡ Projekt gleich bekommen, ohne Fragen (10 AI-Coins)"

func ohne_fragen() -> String:
	if wartezeit() <= 0.0 and frage().is_empty() or not map.aicoins.zahle(OHNE_COINS):
		return ""
	return _zuschlag(eintrag(bewerb["id"]), map.tr("Das Projekt gehört Ihnen!"))

func _zuschlag(p: Dictionary, text: String) -> String:
	bewerb = {}
	bereit = p["id"]
	if start():
		return text + " " + map.tr("%s € jeden Monat, ein Jahr lang.") % map.projekte.punkte(p["geld"])
	map.auftraege.auffrischen()
	return text + " " + map.tr("Starten Sie es am Auftragsbrett, sobald Sie %d Stunden am Tag Zeit haben.") % int(STUNDEN)

# Eine Antwort zaehlt sofort. "" = es geht weiter, sonst das Ergebnis der Ausschreibung
func antworte(gut: bool) -> String:
	if frage().is_empty():
		return ""
	bewerb["nr"] = int(bewerb["nr"]) + 1
	bewerb.erase("joker")
	bewerb["gut"] = int(bewerb["gut"]) + (1 if gut else 0)
	if int(bewerb["nr"]) < bewerb["liste"].size():
		return ""
	var p: Dictionary = eintrag(bewerb["id"])
	var n: int = int(bewerb["gut"])
	var von: int = bewerb["liste"].size()
	var soll: int = noetig(p["id"])
	if n >= soll:
		return _zuschlag(p, map.tr("%d von %d richtig: Das Projekt gehört Ihnen!") % [n, von])
	if int(bewerb["versuch"]) < 2:
		var liste: Array = bewerb["liste"].duplicate()   # dieselben Fragen, anders gereiht
		liste.shuffle()
		bewerb = {"id": p["id"], "liste": liste, "nr": 0, "gut": 0, "versuch": 2, "warte": map.TAGE_MONAT}
		map.auftraege.auffrischen()
		return "%d von %d richtig, nötig sind %d. In einem Monat bekommen Sie eine zweite Chance mit denselben Fragen." % [n, von, soll]
	bewerb = {}
	verloren[p["id"]] = true
	fremd = p["id"]
	stand[fremd] = 0
	_zeit = 0
	map.auftraege.auffrischen()
	return "%d von %d richtig, nötig sind %d. Das Projekt bekommt jetzt %s." % [n, von, soll, _wer()]

func _wer() -> String:
	return "eine fremde Firma" if map.buerger.aktiv() else "Herr Brachvogel"

func vor(tage: float) -> void:
	if wartezeit() <= 0.0:
		return
	bewerb["warte"] = maxf(0.0, wartezeit() - tage)
	if wartezeit() <= 0.0:
		map.auftraege.auffrischen()
		if map._ki != null:
			map._ki.zeige("🏛️ Max, deine zweite Chance für das Projekt %s ist da! Geh ins Rathaus, es kommen dieselben Fragen." % eintrag(bewerb["id"])["name"])
			map._ki.nur_solange(func(): return not bewerb.is_empty())

# Der andere baut auch ein Jahr lang, Max bekommt dafuer nichts
func _fremd_monat() -> void:
	if fremd == "":
		return
	stand[fremd] = int(stand.get(fremd, 0)) + 1
	_zeit = 0
	if not fertig(fremd):
		return
	var p: Dictionary = eintrag(fremd)
	fremd = ""
	if p["id"] == "bahn":
		map.bahnstrom.umbau_fertig()
	var co2: float = float(p["werte"].get("co2", 0.0)) * FREMD_WERT
	if co2 > 0.0:
		_werk_weniger(co2, "giesserei" if p["id"] == "wasserstoff" else "kraftwerk")
	map._show_toast("%s %s ist fertig, aber schlampig gebaut. Der Umwelt hilft es nur halb so viel." % [p["emoji"], p["name"]])

# Fuer die Simulation: ein Spieler, der etwa 85 % weiss und beim zweiten Mal mehr
func roboter(verliert: bool = false) -> void:
	while not frage().is_empty():
		var wert: float = 0.0 if verliert else (0.85 if int(bewerb["versuch"]) < 2 else 0.93)
		if antworte(randf() < wert) != "":
			return

func _neuer_plan() -> Array:
	var monate: Array = []
	var n: int = randi_range(2, 3)
	while monate.size() < n:
		var m: int = randi_range(2, 10)
		if monate.all(func(x): return absi(x - m) >= 2):
			monate.append(m)
	monate.sort()
	var arten: Array = ["eigen", "allg", "allg"]
	arten.shuffle()
	arten = arten.slice(0, n - 1) + ["frage"]
	arten.shuffle()
	var nummern: Array = range(PROBLEME.size())
	nummern.shuffle()
	var l: Array = []
	for i in n:
		l.append([monate[i], arten[i], nummern[i]])
	return l

func _anlass() -> Array:   # der Eintrag im Plan zum offenen Monat
	for e in plan:
		if int(e[0]) == offen:
			return e
	return []

# nach der Monatsabrechnung: ein Monat ist bezahlt
func monat() -> void:
	_fremd_monat()
	if sprung and laeuft() and offen != 0:   # niemand da zum Fragen: die Bauleitung entscheidet, weiter geht es
		_frage_weg()
	if not laeuft() or offen != 0:
		return
	if verzug > 0:
		verzug -= 1
		return
	stand[aktiv] = int(stand.get(aktiv, 0)) + 1
	_zeit = 0
	if fertig(aktiv):
		_abschluss(eintrag(aktiv))
	elif not sprung and plan.any(func(e): return int(e[0]) == int(stand[aktiv])):
		offen = int(stand[aktiv])
		if map._ki != null:
			map._ki.zeige("⚠️ Max, beim Projekt %s gibt es %s! Geh ins Rathaus. Bis dahin kommt kein Geld." % [eintrag(aktiv)["name"], "eine Frage an dich" if String(_anlass()[1]) == "frage" else "ein Problem"])
			map._ki.nur_solange(func(): return offen != 0)

# Uebersprungenes Jahr (Wunsch des Nutzers 29.12.2026): Das Projekt laeuft weiter, ohne im Rathaus auf Max zu warten
func springe(los: Callable) -> void:
	sprung = true
	if laeuft() and offen != 0:
		_frage_weg()
	los.call()
	sprung = false

func _frage_weg() -> void:
	offen = 0
	if map._ki != null:
		map._ki.vergiss("beim Projekt ")
	map._rebuild_hand(true)

# So weit ist das Projekt nach so vielen Monaten
func nach_sprung(monate: int) -> String:
	if not laeuft():
		return ""
	var m: int = int(stand.get(aktiv, 0)) + maxi(0, monate - verzug)
	if m >= MONATE:
		return "Danach ist das Projekt fertig: %s" % eintrag(aktiv)["name"]
	return "Danach beim Projekt %s: Monat %d von %d" % [eintrag(aktiv)["name"], m, MONATE]

# ---- Entscheidungen im Rathaus ----
func problem() -> Array:   # [Problem, gute Antwort, schlechte Antwort, Erklaerung], beim Quiz eine fuenfte Antwort; [] = keines
	if not laeuft() or offen == 0 or _anlass().is_empty():
		return []
	match String(_anlass()[1]):
		"eigen":
			return PROBLEM_EIGEN[aktiv]
		"frage":
			return FRAGEN[aktiv]
	return PROBLEME[int(_anlass()[2]) % PROBLEME.size()]

# Liefert die Antwort, die Max im Buero hoert
func entscheide(gut: bool) -> String:
	var p: Array = problem()
	if p.is_empty():
		return ""
	var quiz: bool = p.size() > 4
	offen = 0
	map._rebuild_hand(true)
	if quiz and not gut:   # falsche Antwort: ein Monat Verzoegerung ohne Geld (Wunsch des Nutzers)
		verzug = 1
		return "✖ Leider falsch: Das Projekt verzögert sich um einen Monat, so lange kommt kein Geld. %s" % p[3]
	if gut:
		map.aicoins.dazu(BONUS_COINS)
		return "✔ Gut entschieden! %s Dafür gibt es %s." % [p[3], map.aicoins.text(BONUS_COINS)]
	if randf() < 0.4:   # mal kostet es Zeit, mal Geld
		verzug = randi_range(1, 2)
		return "✖ Das ging schief: %s ohne Geld, bis alles repariert ist. %s" % ["Ein Monat Verzögerung" if verzug == 1 else "Zwei Monate Verzögerung", p[3]]
	var weg: float = 0.0
	if map.dash != null:
		weg = minf(STRAFE_GELD.pick_random() * map.gewinn_faktor(), float(map.dash.player_capital))
		map.dash.player_capital -= weg
		map.dash.update_dashboard_ui()
	return "✖ Das ging schief und musste repariert werden. Das kostet einmalig %s €. %s" % [map.projekte.punkte(weg), p[3]]

func _abschluss(p: Dictionary) -> void:
	aktiv = ""
	var co2: float = float(p["werte"].get("co2", 0.0))
	if co2 > 0.0:
		_werk_weniger(co2, "giesserei" if p["id"] == "wasserstoff" else "kraftwerk")
	if p["id"] == "bahn":   # ab jetzt fahren E-Zuege
		map.bahnstrom.umbau_fertig()
	if p["id"] == "glasfaser":   # ab jetzt sitzt Max zu Hause
		map._nach_hause()
		map._place_max()
	map._rebuild_hand(true)
	map.projekt_fest("%s %s" % [p["emoji"], p["name"]], p["satz"], _wirkung(p))

func _wirkung(p: Dictionary) -> String:
	var l: Array = [p["nutzen"]] if p.has("nutzen") else []
	var werte := {}
	for k in p["werte"]:
		if k == "co2":
			l.append("🌍 CO2 -%d t" % int(p["werte"][k]))
		elif k == "zufrieden":
			l.append("😊 Zufriedenheit +%d %%" % int(p["werte"][k]))
		else:
			werte[k] = {p["id"]: p["werte"][k]}
	if not werte.is_empty():
		l.append(map.klima.wirkung_text(p["id"], werte))
	return ", ".join(l)

# Weniger Strom oder Kohle heisst: ein Werk stoesst weniger aus (sonst hielte Klima den Wert am Boden fest)
func _werk_weniger(t: float, lieber: String) -> void:
	var werk: Dictionary = map._find(lieber)
	if werk.is_empty() or float(werk["emission"]) < t:
		werk = {}
		for o in map.objs:
			if float(o["emission"]) >= t and (werk.is_empty() or float(o["emission"]) > float(werk["emission"])):
				werk = o
	if not werk.is_empty():
		werk["emission"] = float(werk["emission"]) - t
	map._cut_co2(t)

# Punkte der fertigen Projekte fuer Klima.wert
func umwelt(k: String) -> float:
	var s := 0.0
	for p in LISTE:
		if fertig(p["id"]):
			s += float(p["werte"].get(k, 0.0)) * anteil(p["id"])
	return s

func anteil(id: String) -> float:
	return FREMD_WERT if verloren.has(id) else 1.0

# ---- K.I. ----
func ki_tipp() -> String:
	if offen != 0:
		return ""
	var g: Dictionary = wartet_auf_erfindung()
	if not g.is_empty() and not g["braucht"] in map._pending and not map._walking and map._fuehrung_text() == "" and not map._ki_gesagt.has("glas_" + String(g["id"])):
		map._ki_gesagt["glas_" + String(g["id"])] = true
		return "%s Max, die Stadt plant das Projekt %s, %s € jeden Monat. Dafür musst du zuerst das hier erfinden: %s. Am Auftragsbrett 📋 führt dich ein Knopf dorthin." % [g["emoji"], g["name"], map.projekte.punkte(g["geld"]), map.PRODUCTS[g["braucht"]][0]]
	var p: Dictionary = naechstes()
	if p.is_empty() or laeuft() or map._year() < int(p["ab"]) or map._walking or map._fuehrung_text() != "" or map._ki_gesagt.has("projekt_" + String(p["id"])):
		return ""
	map._ki_gesagt["projekt_" + String(p["id"])] = true
	return "%s Max, neues Stadt-Projekt: %s. Ein Jahr lang %s € jeden Monat. Geh ins Rathaus und nimm an der Ausschreibung teil: %d von %d Fragen musst du richtig haben." % [p["emoji"], p["name"], map.projekte.punkte(p["geld"]), noetig(p["id"]), fragen_zahl(p["id"])]

func antwort() -> String:
	if laeuft() and offen != 0:
		return "⚠️ Beim Projekt %s wartet ein Problem auf dich. Geh ins Rathaus und entscheide, dann kommt wieder Geld." % eintrag(aktiv)["name"]
	if laeuft():
		var p: Dictionary = eintrag(aktiv)
		return "%s Dein Stadt-Projekt: %s, %d von %d Monaten bezahlt. %s" % [p["emoji"], p["name"], int(stand.get(aktiv, 0)), MONATE, p["satz"]]
	var n: Dictionary = naechstes()
	if not n.is_empty():
		if wartezeit() > 0.0:
			return "🏛️ Deine zweite Chance für das Projekt %s kommt %s. Es sind dieselben Fragen." % [n["name"], wann()]
		if ausschreibung_offen():
			return "%s Die Stadt vergibt ein Projekt: %s, %s € jeden Monat, ein Jahr lang. Geh ins Rathaus zur Ausschreibung, %d von %d Fragen musst du richtig haben." % [n["emoji"], n["name"], map.projekte.punkte(n["geld"]), noetig(n["id"]), fragen_zahl(n["id"])]
		return "%s Stadt-Projekt am Auftragsbrett 📋: %s, %s € jeden Monat, ein Jahr lang, %d h am Tag. %s" % [n["emoji"], n["name"], map.projekte.punkte(n["geld"]), int(STUNDEN), n["satz"]]
	for q in LISTE:
		if not fertig(q["id"]) and not verloren.has(q["id"]) and not entfaellt(q["id"]):
			return "%s Das nächste Stadt-Projekt kommt %d: %s." % [q["emoji"], q["ab"], q["name"]]
	return "Alle Stadt-Projekte sind vergeben!"

# ---- Schmuck auf der Karte: waechst Monat fuer Monat ----
func _weg() -> void:
	for n in _bilder:
		if is_instance_valid(n):
			n.queue_free()
	_bilder = []
	_bilder_stand = ""
	_zeit = 0
	if map._welt != null:
		map._welt.setze_autofrei([])
		map._welt.setze_solardach([])

func auffrischen() -> void:
	if stand.is_empty() or Time.get_ticks_msec() < _zeit:
		return
	var w = map._welt
	if w == null or w._ebene == null or w.boden.is_empty():
		return
	_zeit = Time.get_ticks_msec() + 8000
	var neu: String = str([stand, map._year() < 1990, map.objs.size(), w.strassen.size(), w.sperren.keys()])
	if neu == _bilder_stand:
		return
	_weg()
	_zeit = Time.get_ticks_msec() + 8000
	_bilder_stand = neu
	var mitte := Vector2(w.N, w.N) / 2.0
	var strassen: Array = w.strassen.keys().filter(func(k): return w.im_kern(k) and str(w.strassen[k]) in ["true", "pflaster"])
	strassen.sort_custom(func(a, b): return Vector2(a).distance_squared_to(mitte) < Vector2(b).distance_squared_to(mitte))
	var belegt: Dictionary = map._belegte_kacheln()
	var zone: Array = _autofrei_zone(w, clampf(float(stand.get("autofrei", 0)) / MONATE, 0.0, 1.0))
	w.setze_autofrei(zone)
	if w.led_lampen != fertig("led"):   # auch die Laternen der neuen Strassen
		w.led_lampen = fertig("led")
		w.queue_redraw()
	if w.bahn != null:   # Masten und Fahrdraht wachsen am grossen Gleis entlang
		w.bahn.setze_draht(float(stand.get("bahn", 0)) / MONATE)
		w.bahn.setze_doppel(float(stand.get("gleis2", 0)) / MONATE)
	if w.hochalm != null:
		w.hochalm.setze_damm(clampf(float(stand.get("staudamm", 0)) / MONATE, 0.0, 1.0))
		map.turbine.zeigen()
	if w.seilbahn != null and is_instance_valid(w.seilbahn):
		w.seilbahn.setze(clampf(float(stand.get("seilbahn", 0)) / MONATE, 0.0, 1.0))
	if float(stand.get("tram", 0)) > 0.0:   # zuerst: auf der Strecke bleibt Pflaster, davon haengen die Lampen ab
		_strecke(w, mitte)
	_letztes = Vector2.INF
	for id in stand:
		var teil: float = clampf(float(stand[id]) / MONATE, 0.0, 1.0)
		if teil <= 0.0:
			continue
		var vorher: int = _bilder.size()
		match id:
			"lampen":
				# die neuen Strassen haben eigene Laternen
				_reihe(strassen.filter(func(k): return not w._modern(k)), teil, 3, 0, -1, 0.0, "natriumlampe", 52.0, 40)
			"led":
				_reihe(strassen.filter(func(k): return not w._modern(k)), teil, 6, 1, 1, 0.0, "led_lampe", 56.0, 24)
			"laden":
				_reihe(strassen.filter(func(k): return not k in zone), teil, 7, 2, -1, 0.25, "ladestation", 30.0, 12)
			"biogas":
				_reihe(strassen.filter(func(k): return not k in zone), teil, 4, 2, 1, -0.25, "biotonne", 17.0, 24)
			"schwamm":
				_reihe(strassen.filter(func(k): return not k in zone), teil, 5, 3, 1, 0.25, "regenbeet", 26.0, 20)
			"fenster":
				_fenster(w, teil)
			"mauern":
				_putzen(w, teil)
			"tram":
				_tram(w, teil, mitte, belegt)
			"glasfaser":
				_kabel(strassen.filter(func(k): return not k in zone), teil)
			"moor":
				for i in int(ceil(6 * teil)):
					_frei_setzen(w, belegt, Vector2(1.0, w.N - 2.0), 1, "res://assets/landschaft/moor.png", 70.0)
			"fernwaerme":
				_frei_setzen(w, belegt, _bei("kraftwerk", mitte), 2, "res://assets/landschaft/heizzentrale.png", 100.0)
			"speicher":
				_frei_setzen(w, belegt, _bei("kraftwerk", mitte), 2, "res://assets/gebaeude/speicher_1.png", 110.0)
			"wasserstoff":
				_frei_setzen(w, belegt, _bei("giesserei", mitte), 2, "res://assets/landschaft/elektrolyseur.png", 90.0)
			"solar":   # ein Schuldach nach dem anderen
				w.setze_solardach(["altschule", "schule", "kindergarten"].slice(0, int(ceil(3 * teil))))
		if id == aktiv and _bilder.size() > vorher:
			_letztes = _bilder[-1].position

	_autofrei_moebel(w, zone)

# Hier wird gerade gearbeitet (Bautrupp.gd): {} oder {"id", "ort" (Kacheln)}
var _fenster_haus := ""           # hier werden gerade Fenster getauscht
var _letztes := Vector2.INF   # das zuletzt aufgestellte Bild des laufenden Projekts

func arbeitsort() -> Dictionary:
	if not laeuft() or offen != 0:   # solange das Problem im Rathaus offen ist, steht die Baustelle
		return {}
	var w = map._welt
	var teil: float = clampf(float(stand.get(aktiv, 0)) / MONATE, 0.0, 1.0)
	var ort := Vector2.INF
	var haus := ""
	match aktiv:
		"bahn", "gleis2":
			if w.bahn == null:
				return {}
			if w.bahn.kreis == null:
				ort = Vector2(w.bahn.spalte - 0.7, w.bahn.bahnhof.y + 6.0)
			else:
				ort = w.bahn.kreis.baustelle(aktiv, teil)
		"belag":   # dort, wo der Asphalt gerade aufhoert
			var m := Vector2(w.INNENSTADT.get_center())
			var weit: float = 12.0 + 45.0 * teil
			var nah := 1e9
			for k in w.strassen:
				var ab: float = absf(Vector2(k).distance_to(m) - weit)
				if ab < nah and w.im_kern(k) and str(w.strassen[k]) == "true" and w.boden.get(k, "gras") != "wasser" and map._bautrupp._sichtbar(Vector2(k) + Vector2(0.5, 0.5)):
					nah = ab
					ort = Vector2(k) + Vector2(0.5, 0.5)
		"staudamm":
			if w.hochalm != null and w.hochalm.schlucht != null:
				ort = w.kachel_genau(w.hochalm.schlucht_ort(Vector2(690, 780)))
		"solar":
			haus = ["altschule", "schule", "kindergarten"][clampi(int(ceil(3 * teil)) - 1, 0, 2)]
		"seilbahn":
			haus = w.Seilbahn.PLATZ
		"fenster":
			haus = _fenster_haus
		"mauern":
			haus = w.geputzt.keys()[-1] if not w.geputzt.is_empty() else "rathaus"
		"autofrei":
			ort = Vector2(w.autofrei.keys()[-1]) + Vector2(0.5, 0.5) if not w.autofrei.is_empty() else Vector2.INF
		_:
			if _letztes != Vector2.INF:
				ort = w.kachel_genau(_letztes)
	if haus != "" or ort == Vector2.INF:   # noch nichts zu sehen: sie fangen beim Rathaus an
		var o: Dictionary = map._find(haus if haus != "" else "rathaus")
		if o.is_empty() or not o.has("kachel"):
			return {}
		ort = Vector2(o["kachel"]) + Vector2(float(o["groesse"]) + 0.3, float(o["groesse"]) * 0.6)
		return {"id": aktiv, "ort": ort, "haus": String(o["id"])}
	return {"id": aktiv, "ort": ort}

# ---- Autofreie Innenstadt: die Strassen im Strassenring rund ums Rathaus. Der Ring selbst bleibt offen, sonst kaemen
# die Autos nicht mehr zur Bruecke und zu den Werken. Strasse fuer Strasse, die kurze zuerst. ----
const ZONE := Rect2i(-7, 0, 14, 17)

func _autofrei_zone(w, teil: float) -> Array:
	if teil <= 0.0:
		return []
	var rest: Array = w.strassen.keys().filter(func(k): return ZONE.has_point(k) and w.boden.get(k, "gras") != "wasser")
	var stuecke: Array = []
	while not rest.is_empty():
		var stueck: Array = [rest.pop_back()]
		for k in stueck:   # waechst beim Durchgehen
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if k + d in rest:
					rest.erase(k + d)
					stueck.append(k + d)
		stuecke.append(stueck)
	stuecke.sort_custom(func(a, b): return a.size() < b.size())
	var zone: Array = []
	for i in int(ceil(stuecke.size() * teil)):
		if _bleibt_verbunden(w, zone + stuecke[i]):   # selbst gebaute Strassen duerfen nicht abgeschnitten werden
			zone += stuecke[i]
	return zone

# Kommen Autos ohne diese Felder noch ueberall hin, wo sie vorher hinkamen?
func _bleibt_verbunden(w, ohne: Array) -> bool:
	var start = null
	for k in w.strassen:
		if not k in ohne and ohne.any(func(z): return absi(z.x - k.x) + absi(z.y - k.y) == 1):
			start = k
			break
	if start == null:
		return false
	var vorher: Dictionary = _netz(w, start, {})
	var zu := {}
	for k in ohne:
		zu[k] = true
	return _netz(w, start, zu).size() == vorher.keys().filter(func(k): return not zu.has(k)).size()

func _netz(w, start: Vector2i, zu: Dictionary) -> Dictionary:
	var da := {start: true}
	var liste: Array = [start]
	for k in liste:
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)] + w.schraeg_von("strasse", k):
			if w.strassen.has(k + d) and not da.has(k + d) and not zu.has(k + d):
				da[k + d] = true
				liste.append(k + d)
	return da

# Baeume, Baenke und Blumen am Strassenrand, auf der Seite ohne Strassenbahn; Schilder an den Eingaengen
func _autofrei_moebel(w, zone: Array) -> void:
	var folge: Array = [["baum_laub", 74.0], ["bank", 24.0], ["blumenkuebel", 24.0], ["fahrradstaender", 22.0]]
	for k in zone:
		var quer := Vector2(_quer(k))
		if quer == Vector2.ZERO:
			continue
		var m: Vector2 = Vector2(k) + Vector2(0.5, 0.5)
		var bahn: bool = tram != null and is_instance_valid(tram) and k in tram.kacheln
		for seite in [1, -1]:
			if bahn and (tram.kurve.get_closest_point(m) - m).dot(quer) * seite > 0.0:
				continue   # hier faehrt die Bahn
			if seite == -1 and not bahn and posmod(k.x + k.y, 3) == 0 or seite == 1 and posmod(k.x + k.y, 6) == 1:
				continue   # hier steht eine Lampe
			var f: Array = folge[posmod(k.x + k.y + (2 if seite == 1 else 0), 4)]
			_bild("res://assets/landschaft/%s.png" % f[0], w.iso(m + quer * 0.36 * seite), f[1])
	for k in zone:
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if w.strassen.has(k + d) and not k + d in zone:
				var s := Schild.new()
				s.position = w.iso(Vector2(k) + Vector2(0.5, 0.5) + Vector2(d) * 0.42 + Vector2(absi(d.y), absi(d.x)) * 0.42)
				w._ebene.add_child(s)
				_bilder.append(s)

class Schild extends Node2D:   # blaues Schild "Fussgaengerzone"
	func _draw() -> void:
		draw_line(Vector2.ZERO, Vector2(0, -34), Color(0.42, 0.44, 0.46), 2.4, true)
		var m := Vector2(0, -40)
		draw_circle(m, 10.0, Color.WHITE, true, -1.0, true)
		draw_circle(m, 8.8, Color(0.08, 0.34, 0.72), true, -1.0, true)
		draw_circle(m + Vector2(0, -4.6), 1.7, Color.WHITE, true, -1.0, true)
		for l in [[0, -3, 0, 1.2], [0, 1, -2.4, 6], [0, 1, 2.4, 6], [0, -2, -3, 1], [0, -2, 3, 1]]:
			draw_line(m + Vector2(l[0], l[1]), m + Vector2(l[2], l[3]), Color.WHITE, 1.7, true)

# ---- Fenstertausch: Haus fuer Haus; davor lehnen die neuen Scheiben, an fertigen Haeusern blitzt das Glas ----
func _fenster(w, teil: float) -> void:
	var ids: Array = ["schule", "kindergarten", "altschule", "rathaus", "uni", "krankenhaus", "altstadt_w", "altstadt_r"]
	ids += map.objs.map(func(o): return String(o["id"])).filter(func(i): return i.begins_with("altbau_") or i.begins_with("wohnblock") or i in map.treff.HAEUSER and not i in ids)
	ids = ids.filter(func(i): return map._find(i).has("kachel"))
	var n: int = int(ceil(ids.size() * teil))
	for i in n:
		var o: Dictionary = map._find(ids[i])
		_fenster_haus = String(ids[i])
		var g: float = float(o["groesse"])
		var f := Scheiben.new()
		f.fertig = teil >= 1.0 or i < n - 2
		f.breit = g
		# steht in der Tiefe gleich vor der Mitte des Hauses: davor sichtbar, hinter dem naechsten Haus verdeckt
		f.position = Vector2(w.iso(Vector2(o["kachel"]) + Vector2(g, g)).x, w.mitte_y(Vector2(o["kachel"]), g, g) + 2.0)
		f.weg = w.iso(Vector2(o["kachel"]) + (Vector2(g, g) * 0.55 if f.fertig else Vector2(g * 0.95, g * 0.7))) - f.position
		w._ebene.add_child(f)
		_bilder.append(f)

class Scheiben extends Node2D:
	var fertig: bool = true
	var breit: float = 3.0
	var weg := Vector2.ZERO   # vom Sortierpunkt zum Bild
	var _t: float = randf_range(0.0, 6.0)
	var _ort := Vector2.ZERO

	func _process(d: float) -> void:
		if not fertig or not is_visible_in_tree():
			return
		var vorher: float = _t
		_t += d
		if _t > 6.0:
			_t = randf_range(-2.0, 0.0)
			_ort = Vector2(randf_range(-20.0, 20.0) * breit, randf_range(-24.0, -4.0) * breit)
		if _t > 0.0 and _t < 1.0 or vorher < 1.0 and _t >= 1.0:
			queue_redraw()

	func _draw() -> void:
		draw_set_transform(weg)
		if fertig:
			if _t > 0.0 and _t < 1.0:   # kurzer Lichtblitz auf dem neuen Glas
				var r: float = sin(_t * PI) * 13.0
				for v in [Vector2(r, 0), Vector2(0, r)]:
					var q: Vector2 = Vector2(v.y, v.x) * 0.14
					var f := Color(1, 1, 0.94, 0.9)
					draw_primitive(PackedVector2Array([_ort - v, _ort - q, _ort + v, _ort + q]), PackedColorArray([f, f, f, f]), PackedVector2Array())
			return
		draw_line(Vector2(-19, 6), Vector2(17, -12), Color(0, 0, 0, 0.2), 6.0, true)   # Holzgestell mit drei Scheiben
		for i in 3:
			var u := Vector2(-5.0 * i + 5.0, -2.5 * i + 1.0)
			var e := PackedVector2Array([u + Vector2(-15, 4), u + Vector2(13, -10), u + Vector2(13, -40), u + Vector2(-15, -26)])
			draw_colored_polygon(e, Color(0.66, 0.86, 0.93, 0.55))
			draw_line(e[3].lerp(e[2], 0.25), e[0].lerp(e[1], 0.6), Color(1, 1, 1, 0.55), 3.0, true)
			e.append(e[0])
			draw_polyline(e, Color(0.45, 0.29, 0.16), 2.4, true)

# Neben welchem Werk steht es?
func _bei(id: String, sonst: Vector2) -> Vector2:
	var o: Dictionary = map._find(id)
	return Vector2(o["kachel"]) if o.has("kachel") else sonst

# Jede n-te gerade Strassenkachel von der Mitte nach aussen, immer am Strassenrand, egal wohin die Strasse laeuft.
# seite: -1 = hinterer Rand, 1 = vorderer Rand; laengs: ein Stueck die Strasse entlang
func _reihe(strassen: Array, teil: float, schritt: int, versatz: int, seite: int, laengs: float, bild: String, hoehe: float, hoechstens: int) -> void:
	var orte: Array = []
	for k in strassen:
		if orte.size() >= hoechstens:
			break
		var quer := _quer(k)
		if quer != Vector2i.ZERO and posmod(k.x + k.y, schritt) == versatz % schritt:
			orte.append(Vector2(k) + Vector2(0.5, 0.5) + Vector2(quer) * RAND * seite + Vector2(quer.y, quer.x) * laengs)
	for i in int(ceil(orte.size() * teil)):
		_bild("res://assets/landschaft/%s.png" % bild, map._welt.iso(orte[i]), hoehe)

# Glasfaser: graue Verteilerkaesten an den Strassen; dort, wo gerade gebaut wird, liegt der Graben mit dem orangen Kabel offen
func _kabel(strassen: Array, teil: float) -> void:
	var w = map._welt
	var orte: Array = strassen.filter(func(k): return _quer(k) != Vector2i.ZERO).slice(0, 110)
	var bis: int = int(ceil(orte.size() * teil))
	for i in bis:
		var quer := Vector2(_quer(orte[i]))
		var m: Vector2 = Vector2(orte[i]) + Vector2(0.5, 0.5) - quer * RAND
		var laengs := Vector2(quer.y, quer.x)
		if teil < 1.0 and i >= bis - 14:
			var g := Node2D.new()
			for z in [[7.0, Color(0.36, 0.25, 0.16)], [2.5, Color(1.0, 0.5, 0.1)]]:
				var l := Line2D.new()
				l.points = PackedVector2Array([w.iso(m - laengs * 0.5) - w.iso(m), w.iso(m + laengs * 0.5) - w.iso(m)])
				l.width = z[0]
				l.default_color = z[1]
				g.add_child(l)
			g.position = w.iso(m)
			w._ebene.add_child(g)
			_bilder.append(g)
			if posmod(i, 5) == 2:   # Kabelrolle neben dem Graben
				_bild("res://assets/landschaft/kabelrolle.png", w.iso(m - quer * 0.12), 26.0)
		elif posmod(orte[i].x + orte[i].y, 9) == 4:
			_bild("res://assets/landschaft/glasfaser_kasten.png", w.iso(m), 24.0)

const RAND := 0.4   # Abstand von der Strassenmitte; die Fahrbahn reicht bis 0.28

# Quer zur Strasse. ZERO an Kreuzungen, Kurven und Enden: dort steht nichts
func _quer(k: Vector2i) -> Vector2i:
	var w = map._welt
	if not w.schraeg_von("strasse", k).is_empty():
		return Vector2i.ZERO
	var x: bool = w.strassen.has(k + Vector2i(1, 0)) and w.strassen.has(k - Vector2i(1, 0))
	var y: bool = w.strassen.has(k + Vector2i(0, 1)) and w.strassen.has(k - Vector2i(0, 1))
	var x_eins: bool = w.strassen.has(k + Vector2i(1, 0)) or w.strassen.has(k - Vector2i(1, 0))
	var y_eins: bool = w.strassen.has(k + Vector2i(0, 1)) or w.strassen.has(k - Vector2i(0, 1))
	if x and not y_eins:
		return Vector2i(0, 1)
	if y and not x_eins:
		return Vector2i(1, 0)
	return Vector2i.ZERO

func _bild(pfad: String, ort: Vector2, hoehe: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(pfad)
	s.centered = false
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.scale = Vector2.ONE * hoehe / s.texture.get_height()
	s.offset = Vector2(-s.texture.get_width() * 0.5, -s.texture.get_height() * 0.92)
	s.position = ort
	map._welt._ebene.add_child(s)
	_bilder.append(s)
	return s

# Freie Wiese moeglichst nah an "bei"; belegt wird gemerkt, damit nichts uebereinander steht
func _platz(w, belegt: Dictionary, bei: Vector2, g: int):
	var best = null
	var weit := 1e9
	for x in range(-8, w.N + 8):
		for y in range(-8, w.N + 8):
			var k := Vector2i(x, y)
			var d: float = Vector2(k).distance_squared_to(bei)
			if d >= weit or not w.flaeche_frei(k, g):
				continue
			var ok := true
			for i in g:
				for j in g:
					ok = ok and not belegt.has(k + Vector2i(i, j))
			if ok:
				best = k
				weit = d
	if best != null:
		for i in range(-1, g + 1):
			for j in range(-1, g + 1):
				belegt[best + Vector2i(i, j)] = true
	return best

func _frei_setzen(w, belegt: Dictionary, bei: Vector2, g: int, pfad: String, hoehe: float) -> void:
	var k = _platz(w, belegt, bei, g)
	if k != null:
		_bild(pfad, w.iso(Vector2(k) + Vector2(g, g) * 0.8), hoehe)

# Strassenbahn: Strecke, Oberleitung, Haltestellen und Fahrt stehen in Strassenbahn.gd
const Tram := preload("res://scripts/Strassenbahn.gd")
var tram: Node2D = null

# Das alles umfaehrt die Strassenbahn (Wunsch des Nutzers 29.12.2026), das Wichtigste zuerst
func _im_ring(ids: Array) -> Array:
	var l: Array = []
	for id in ids:
		var o: Dictionary = map._find(id)
		if o.has("kachel"):
			var m := Vector2(o["kachel"] + Vector2i(int(o["groesse"]), int(o.get("tiefe", o["groesse"]))) / 2)
			if l.is_empty() or m.distance_to(l[0]) < 14.0:   # in alten Staedten liegt der Park manchmal weit weg
				l.append(m)
	return l

func _strecke(w, mitte: Vector2) -> void:
	if tram == null or not is_instance_valid(tram):
		tram = Tram.new(w)
		w._ebene.add_child(tram)
		w.strassenbahn = tram
	if not tram.passt_noch():   # die Strecke bleibt, solange alle Strassen da sind
		tram.suche(_bei("rathaus", mitte), _im_ring(["rathaus", "uni", "unipark"]), _im_ring(["rathaus", "altschule"]).slice(1))
	var felder := {}
	for k in tram.kacheln:
		felder[k] = true
	w.setze_bahn_pflaster(felder.keys())

func _tram(w, teil: float, mitte: Vector2, belegt: Dictionary) -> void:
	_strecke(w, mitte)
	tram.setze(teil, belegt)
