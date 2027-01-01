extends RefCounted
# Das Auftragsbrett (Wunsch des Nutzers 23.12.2026): Max hilft den Leuten der Stadt und macht dabei selbst etwas
# auf der Karte. Am Brett haengt immer nur ein Auftrag. Er kommt erst, wenn Max gerade nichts bauen oder erfinden kann
# oder das Geld fehlt (Wunsch des Nutzers 24.12.2026). Groessere haben ein Ziel, das Max ueber mehrere Tage schafft. Belohnung sind AI-Coins, kein Geld (Wunsch des Nutzers 23.12.2026).
# Dazu das grosse Stadtprojekt ab 1985 "Der Fluss lebt wieder": vier Schritte, Max zahlt mit und packt selbst an.
# Belohnung, Kosten und Punkte sind Spielwerte; die Fakten stehen mit Quelle in docs/klimawissen.md.

const MONAT := 30.0
const PAUSE_TAGE := 60.0     # so lange ist nach einem Auftrag Ruhe (etwa 8 Minuten), dann liegt wieder einer am Brett
const WENIG_GELD := 2000.0   # darunter gilt: kein Geld da
const ANGELN_AB := 40.0      # Wasser in Prozent, ab dann gibt es den Angler
const RUNDE_TAGE := 7200.0   # zwei Jahrzehnte (20 x 360 Tage): jedes Spiel einmal, dann von vorn (Wunsch des Nutzers 25.12.2026)
# Die Minispiele kosten Max keine Zeit vom Tag (Wunsch des Nutzers 24.12.2026), nur die Bauarbeiten am Fluss
# Holz von Sepp (Wunsch des Nutzers 23.12.2026: Saegewerk am Anfang einbinden): Wer bei Sepp im Saegewerk arbeitet,
# bekommt Holz (beim Aufforsten nicht, dort gibt es AI-Coins, Wunsch des Nutzers 24.12.2026). Jede Ladung macht das naechste Holz-Gebaeude billiger. Gehoert Max das Saegewerk, gilt es immer.
const HOLZ_RABATT := 0.2
const HOLZ_MAX := 5
const HOLZBAU := ["badeanstalt", "almhuette", "almstall", "almjause", "anlegestelle", "wuerstelbude", "radwerkstatt", "schrebergarten", "baeckerei", "milchhof", "flohmarkt", "busbahnhof", "gasthaus", "spielplatz", "einfamilienhaus"]
# id: [Name, Zeichen, frueher Stunden je Einsatz (zaehlt nicht mehr), AI-Coins, Bitte, Umwelt-Satz am Ende, Ziele je Runde ([] = ein Einsatz), Stueck je Einsatz]
const KLEIN := {
	"wasser": ["Wasser prüfen", "🧪", 1, 3, "Irgendwo läuft Dreck in den Fluss. Finde die Stelle! Du hast nur drei Proben für sieben Messpunkte.", "Immer in der Mitte messen, dann bleibt nur noch die halbe Strecke übrig. So findet man die Stelle schnell.", [], 0],
	"trennen": ["Müll trennen", "♻️", 1, 3, "Am Wertstoffhof ist alles durcheinander. Von 15 Dingen müssen mindestens 12 in die richtige Tonne.", "Nur was richtig getrennt ist, kann wieder zu neuem Glas, Papier oder Metall werden.", [], 0],
	"baeume": ["Straßenbäume pflanzen", "🌳", 4, 3, "Die Straßen sind kahl und im Sommer heiß. Pflanz 20 Bäume, jede Art dort, wo sie hinpasst, und gieß sie, wenn sie Durst haben.", "Junge Bäume haben noch kurze Wurzeln. Darum gießen Städte sie in den ersten Jahren.", [20, 20, 20], 20],
	"wald": ["Sepps Wald aufforsten", "🌲", 4, 1, "Sepp vom Sägewerk hat viele Bäume gefällt. Pflanz neue, und zwar jede Art dort, wo sie sich wohlfühlt. Die Setzlinge gibt dir Sepp, sie kosten nichts. Nach je 20 Bäumen bekommst du AI-Coins.", "Ein Mischwald hält Sturm, Trockenheit und Käfer besser aus als ein Wald mit nur einer Baumart.", [40, 20], 20],
	"muell": ["Müll aus dem Fluss fischen", "🗑️", 2, 3, "Nach dem Hochwasser ist der Fluss voll mit kleinem Müll. Sammle 80 Stück heraus. Was treibt, zuerst, sonst ist es weg. Lass die Enten in Ruhe!", "Was im Fluss bleibt, spült er am Ende ins Meer.", [80], 40],
	"zaun": ["Weidezaun bauen", "🐄", 2, 3, "Der Bauer hat 40 Kühe, aber keine Weide. Bau draußen am Fluss einen Zaun um genug Gras: Die Tränke muss hinein, das Wasser bleibt draußen.", "Wenige Kühe auf viel Wiese: So bleibt Platz für Blumen und Insekten. Aber Kühe rülpsen Methan, und das heizt die Erde auf.", [], 0],
	"platz": ["Bau deinen Lieblingsplatz", "🪑", 1, 3, "Mach draußen eine Wiese gemütlich: zwei Bänke, ein Tisch, Schatten, Blumen in der Sonne, ein Mülleimer und ein Weg dorthin. Kein Feld bleibt leer. Rechne gut: Das Geld der Stadt muss reichen.", "Grüne Plätze mit Bäumen kühlen die Stadt an heißen Tagen, und an den Blumen finden Bienen Futter.", [], 0],
	"deich": ["Schafe am Deich", "🌾", 2, 3, "Ein Deich ist ein Damm aus Erde am Fluss, er schützt die Stadt vor Hochwasser. Der Schäfer ist krank: Führ seine Schafe immer dorthin, wo das Gras hoch ist.", "Schafe halten das Gras kurz und dicht. Seine Wurzeln halten die Erde fest, wenn Hochwasser kommt.", [], 0],
	"koppel": ["Pferdekoppel", "🌳", 2, 3, "Drei Pferde brauchen eine neue Weide. Such die Giftpflanzen heraus und bau dann die Koppel.", "Jakobskreuzkraut und Herbstzeitlose sind für Pferde giftig, auch getrocknet im Heu.", [], 0],
	"huehner": ["Hühner im Obstgarten", "🍎", 2, 3, "Die Bäuerin will Hühner unter Obstbäumen halten. Am Waldrand lauert aber der Fuchs.", "Bäume geben Hühnern Schatten und Schutz vor Greifvögeln. Nachts gehören sie in den Stall.", [], 0],
	"bienen": ["Bienenweide", "🐝", 1, 3, "Die Imkerin sagt: Im Frühling und im Herbst finden ihre Bienen nichts. Pflanz eine Wiese, die lange blüht.", "Bienen brauchen vom Frühling bis in den Herbst Blüten. Gefüllte Blüten bieten ihnen fast nichts.", [], 0],
	"schatz": ["Schatzsuche", "🗝", 1, 3, "Sepp hat eine alte Karte gefunden: Unter einem Baum ist ein Schatz vergraben. Grab nach! Der Metallsucher piept lauter, je näher du bist.", "Viele alte Gemüsesorten sind fast verschwunden. Wer ihre Samen aussät, rettet sie, und Vielfalt hilft auch, wenn das Klima sich ändert.", [], 0],
	"angeln": ["Der große Fang", "🐟", 1, 3, "Der Angler am Fluss braucht Hilfe. Fang Fische, erkenne sie, miss nach und entscheide fünfmal richtig: Darf er mit oder muss er zurück?", "Zu kleine und geschützte Fische müssen zurück, damit es auch morgen noch welche gibt. Je sauberer der Fluss, desto mehr Arten leben darin.", [], 0],
	"kroeten": ["Krötenzaun", "🐸", 2, 3, "Die Kröten wandern zum Teich, aber dazwischen liegt die Straße. Bau einen Zaun und trag sie hinüber.", "Helfer bauen im Frühling Zäune, leeren morgens und abends die Eimer und tragen die Tiere über die Straße.", [], 0],
}

# Wer fehlerfrei spielt, bekommt alle AI-Coins; jeder Fehler darueber kostet einen, einen gibt es immer (Wunsch des
# Nutzers 29.12.2026). So viele Fehler sind frei, weil sie auch dem besten Spieler passieren. Neue Spiele: falsch() rufen.
const FREI := {"baeume": 2, "muell": 14, "f0": 14, "schatz": 3, "wald": 2, "f1": 1, "f2": 1, "f3": 1}
var patzer: Dictionary = {}   # Auftrag -> Fehler seit der letzten Belohnung, auch ueber Abbrechen hinweg

func _patzer(id: String) -> void:
	patzer[id] = int(patzer.get(id, 0)) + 1
	_lohn_zeigen()

func lohn(id: String) -> int:
	var voll: int = FLUSS_COINS if id.begins_with("f") else int(KLEIN[id][3])
	return maxi(1, voll - maxi(0, int(patzer.get(id, 0)) - int(FREI.get(id, 0))))

func lohn_satz(id: String) -> String:
	var n: int = int(patzer.get(id, 0))
	var frei: int = int(FREI.get(id, 0))
	if id == "schatz":
		return "%s · Bestes Ergebnis: %d Versuche, jeder weitere kostet einen AI-Coin." % [map.aicoins.text(lohn(id)), frei + 1]
	if n < frei:
		return "%s · Noch %d Fehler frei, dann kostet jeder einen AI-Coin." % [map.aicoins.text(lohn(id)), frei - n]
	return "%s · Jeder Fehler kostet einen AI-Coin." % map.aicoins.text(lohn(id))

var _lohn_text: Label = null

func _lohn_zeigen() -> void:
	if _lohn_text != null and is_instance_valid(_lohn_text) and _spiel != "":
		_lohn_text.text = lohn_satz(_spiel)

# Was passt wohin? [Zeichen der Stelle, wie es dort ist, was dort hingehoert, warum]
const WAHL := {
	"baeume": [["🏘️", "enge Gasse", "Hainbuche", "Die Säulen-Hainbuche bleibt schmal und stößt nicht an die Häuser."], ["☀️", "heiß und trocken", "Feldahorn", "Der Feldahorn hält Hitze und Trockenheit gut aus."], ["🌳", "viel Platz", "Linde", "Eine Linde wird bis zu 25 Meter breit und gibt viel Schatten."]],
	"wald": [["💧", "nass", "Erle", "Die Erle mag nasse Füße."], ["🏝️", "trocken und sandig", "Kiefer", "Die Kiefer kommt mit trockenem Sand gut klar."], ["🌱", "guter Waldboden", "Buche", "Die Buche mag es nicht zu nass und nicht zu trocken."]],
	"f1": [["🌊", "flaches Wasser", "Schilf", "Schilf wächst im flachen Wasser."], ["💧", "nasses Ufer", "Weide", "Weiden halten mit ihren Wurzeln das Ufer fest."], ["☀️", "trockene Böschung", "Blumen", "Blumen am Ufer geben Bienen Futter."]],
	"f2": [["🌀", "schnell und flach", "Kies", "Im Kies legen Forellen ihre Eier ab."], ["🌊", "tief und ruhig", "Totholz", "Unter alten Stämmen verstecken sich Fische."], ["🧱", "hohe Stufe", "Rampe", "Über eine Rampe aus Steinen kommen Fische nach oben."]],
	"f3": [["🌀", "kühl und schnell", "Bachforelle", "Bachforellen brauchen kühles Wasser mit viel Sauerstoff."], ["🪨", "steiniger Grund", "Groppe", "Die Groppe versteckt sich unter Steinen."], ["🏖️", "flach und ruhig", "Jungfische", "Ganz junge Fische brauchen flache, ruhige Stellen am Ufer."]],
}
# Raetsel statt Zeichen (Wunsch des Nutzers 29.12.2026: Das Spiel war zu leicht): Auf der Karte steht nur "?", ein Tipp
# zeigt einen Hinweis, dann waehlt Max, was dorthin passt. Reihenfolge wie in WAHL.
const HINWEISE := {
	"baeume": [
		["Die Häuser stehen hier ganz dicht an der Straße.", "Der Gehsteig ist schmal, ein breiter Baum stößt an die Fenster.", "Hier kommt die Müllabfuhr gerade noch durch.", "Vom Balkon kann man fast ins Haus gegenüber greifen.", "Nur eine schlanke Krone hat hier Platz.", "Die Äste dürfen nicht an die Hauswand wachsen.", "Zwischen Mauer und Straße ist nur ein schmaler Streifen."],
		["Hier brennt die Sonne den ganzen Tag auf den Asphalt.", "Die Erde ist staubig, der Regen läuft gleich in den Kanal.", "Im Sommer flimmert hier die Luft über der Straße.", "Weit und breit kein Schatten, das Gras ist verdorrt.", "Die Mauer strahlt noch am Abend Wärme ab.", "Wer hier wächst, muss mit wenig Wasser auskommen.", "Der Boden hat Risse, so selten ist er nass."],
		["Eine große, freie Wiese neben der Straße.", "Hier darf ein Baum groß und breit werden.", "Unter diesem Baum soll später eine ganze Bankreihe Schatten haben.", "Kein Haus in der Nähe, die Wurzeln können weit wachsen.", "Hier stört auch eine Krone von 20 Metern niemanden.", "Tiefe, gute Erde und rundherum nichts als Platz.", "Ein weiter Platz, auf dem Kinder im Schatten spielen möchten."]],
	"wald": [
		["Nach dem Regen steht hier tagelang Wasser.", "Max versinkt mit den Gummistiefeln im Boden.", "Gleich daneben fließt ein Bach, alles ist matschig.", "Eine Senke, in der sich das Wasser sammelt."],
		["Der Boden rinnt wie Sand durch die Finger.", "Oben auf der Kuppe versickert der Regen sofort.", "Hier wachsen nur Heidekraut und dürres Gras.", "Karger Boden, im Sommer staubtrocken."],
		["Dunkle, krümelige Erde voller Regenwürmer.", "Die Erde ist frisch, weder nass noch staubig.", "Eine dicke Schicht aus altem Laub, darunter weiche Erde.", "Hier wächst Waldmeister. Er mag frischen, guten Boden."]],
	"f1": [
		["Das Wasser reicht Max bis zu den Knien und fließt kaum.", "40 cm Wasser über weichem Schlamm.", "Enten gründeln hier und kommen bis auf den Grund.", "Seichtes Wasser, in dem sich Libellen wohlfühlen."],
		["Grab eine Handbreit tief, schon kommt Wasser.", "Bei jedem Hochwasser bricht hier an der Kante Erde ab.", "Die Erde ist nass wie ein Schwamm, aber noch an Land.", "Weiche Erde direkt an der Wasserkante, sie rutscht leicht."],
		["Den ganzen Tag Sonne, und der Regen läuft sofort ab.", "Hoch über dem Wasser, der Boden ist staubig.", "Ein sandiger Hang, warm und dürr.", "Wildbienen sonnen sich hier, finden aber nichts zu fressen."]],
	"f2": [
		["Knöcheltiefes Wasser, es plätschert flott.", "Eine Forelle sucht einen Platz für ihre Eier.", "Flach, die Strömung spült allen Schlamm fort.", "Hier wirbelt das Wasser und nimmt viel Sauerstoff auf."],
		["Zwei Meter tief, das Wasser steht fast.", "Der Reiher sieht hier jeden Fisch, es gibt kein Versteck.", "Eine dunkle, stille Bucht mit kahlem Grund.", "Junge Fische suchen hier Schutz und finden nichts."],
		["Ein altes Wehr: Das Wasser stürzt einen Meter hinunter.", "Die Fische springen und kommen doch nicht weiter.", "Unterhalb stauen sich die Fische, oberhalb ist keiner.", "Eine Betonkante trennt zwei Teile des Flusses."]],
	"f3": [
		["Das Wasser hat 10 Grad und rauscht.", "Hier braucht es einen kräftigen Schwimmer.", "Starke Strömung, kalt und voller Sauerstoff.", "Schattig und frisch, in der Mitte zieht der Fluss kräftig."],
		["Zwischen Brocken am Grund sind lauter kleine Höhlen.", "Gesucht: ein Fisch ohne Schwimmblase, der am Boden bleibt.", "Unter jedem Brocken ist ein Versteck für den Tag.", "Der Grund ist voller faustgroßer Brocken."],
		["Zehn Zentimeter tief, das Wasser steht fast still.", "Für große Raubfische ist es hier zu seicht.", "Warmes, stilles Wasser hinter einer Sandbank.", "Wer noch schwach schwimmt, wird hier nicht fortgerissen."]],
}
# Das packt Max bei jedem Schritt am Fluss selbst an: [Text, Ziel, Stueck je Einsatz]
const FLUSS_TUN := [["Müll herausfischen", 80, 40], ["Ufer bepflanzen", 30, 10], ["Kies, Totholz und Rampen legen", 12, 6], ["Fische aussetzen", 20, 10]]
const FLUSS_COINS := 3       # je Schritt, wenn Max sein Ziel geschafft hat (seit 29.12.2026 weniger AI-Coins, Wunsch des Nutzers: Spiele 3 statt 5)

const FLUSS_AB := 1985
# [Name, Kosten, Tage, Stunden am Tag, Was passiert, Meldung am Ende, Wasser %]
const FLUSS := [
	["Müll aus dem Fluss holen", 10000.0, 60.0, 2.0, "Taucher und Bagger holen Reifen, Fässer und Schrott heraus.", "Der Schrott ist aus dem Fluss!", 1.0],
	["Ufer bepflanzen", 25000.0, 120.0, 2.0, "Die Betonkante kommt weg, dafür wachsen Schilf, Blumen und Weiden.", "Am Ufer wächst es wieder! Die Wurzeln halten die Erde fest, und Tiere finden Verstecke.", 2.0],
	["Kiesbänke und Fischtreppe", 20000.0, 90.0, 1.0, "Im Kies legen Fische ihre Eier ab. Über die Treppe kommen sie am Wehr vorbei.", "Kiesbänke und Fischtreppe sind fertig! Jetzt können Fische wandern.", 2.0],
	["Fische zurückbringen", 5000.0, 30.0, 1.0, "Bachforellen, Groppen und Jungfische ziehen ein. Sie brauchen sauberes, kühles Wasser.", "Die Fische sind zurück! Schau auf den Fluss, dort springen sie.", 1.0],
]
const FLUSS_FREUDE := 1.0    # Zufriedenheit je Schritt

# Muell trennen: [Zeichen, Name, Tonne 1980, Tonne ab dem Gelben Sack (1991)]
const DINGE_ZAHL := 15
const DINGE_GUT := 12
const TONNEN := {"papier": ["📰", "Altpapier"], "glas": ["🫙", "Altglas"], "kompost": ["🍂", "Kompost"], "metall": ["🔩", "Altmetall"], "plastik": ["🧴", "Kunststoff"], "gelb": ["🛍", "Gelber Sack\nKunststoff, Dosen"], "rest": ["🗑️", "Restmüll"]}
const DINGE := [
	["📰", "Alte Zeitung", "papier", "papier"], ["📘", "Volles Schulheft", "papier", "papier"], ["📦", "Pappkarton", "papier", "papier"], ["📄", "Briefumschlag", "papier", "papier"],
	["🫙", "Leeres Marmeladenglas", "glas", "glas"], ["🍾", "Glasflasche ohne Pfand", "glas", "glas"], ["🫒", "Leeres Gurkenglas", "glas", "glas"],
	["🍎", "Apfelrest", "kompost", "kompost"], ["🥕", "Kartoffelschalen", "kompost", "kompost"], ["🌼", "Verwelkte Blumen", "kompost", "kompost"], ["☕", "Kaffeesatz", "kompost", "kompost"],
	["🛢", "Leere Konservendose", "metall", "gelb"], ["🐟", "Leere Fischdose", "metall", "gelb"],
	["🥛", "Trinkglas mit Sprung", "rest", "rest"], ["🍽️", "Zerbrochener Teller", "rest", "rest"], ["🧹", "Staub vom Fegen", "rest", "rest"], ["🍨", "Joghurtbecher aus Plastik", "plastik", "gelb"],
	["🧴", "Leere Shampooflasche", "plastik", "gelb"], ["🛍️", "Plastiktüte", "plastik", "gelb"], ["🧸", "Kaputtes Plastikspielzeug", "plastik", "rest"],
]
const WARUM := {
	"Trinkglas mit Sprung": "Trinkglas schmilzt anders als Flaschenglas.",
	"Zerbrochener Teller": "Porzellan stört beim Schmelzen von Altglas.",
	"Kaputtes Plastikspielzeug": "In den Gelben Sack kommen nur Verpackungen.",
}

const Stadtprojekte = preload("res://scripts/StadtProjekte.gd")
var stadt                    # Stadt-Projekte alle fuenf Jahre (StadtProjekte.gd)
var map                      # BuildingMap
var angebot: Array = []      # am Brett, hoechstens einer
var woche: float = 0.0       # Tage, bis ein neuer Auftrag kommen darf
var letzte: Array = []       # in dieser Runde schon vorgeschlagen
var naechstes: float = 0.0   # Tage, bis K.I. das naechste Spiel vorschlaegt
var stand: Dictionary = {}   # id -> schon geschafft vom laufenden Ziel ("wald", "muell", "f1" ...)
var runden: Dictionary = {}  # id -> so oft war das Ziel schon geschafft
var laeuft: bool = false     # ein Schritt am Fluss ist bezahlt und noch nicht fertig
var geschafft: int = 0
var baeume: int = 0          # gepflanzte Baeume an Strassen
var wald: int = 0            # gepflanzte Baeume in Sepps Wald
var holz: int = 0            # Ladungen Holz von Sepp
var schritt: int = 0         # fertige Schritte am Fluss
var rest: float = 0.0        # laufender Schritt: Tage bis zum Ende

var knopf: Button = null
var _fenster: Control = null
var _marken: Array = []      # [Knopf, Kachel-Ort]
var _leiste: PanelContainer = null
var _leiste_text: Label = null
var _spiel: String = ""      # Auftrag, der gerade auf der Karte laeuft
var _leben: Array = []       # Schilf und Fische auf der Karte
var _leben_stufe: int = -1
var _leben_bruecken: int = 0   # wird eine Bruecke gebaut oder verschoben, wird neu verteilt
var weiden: Array = []       # fertige Weiden auf der Karte, genau wie gebaut, nur Schmuck (Weidezaun.gd, zeige)
var _weiden_bild: Array = []
var _weiden_zeit: int = 0
const WEIDEN_MAX := 3
const Zaun = preload("res://scripts/Weidezaun.gd")
const KartePlatz = preload("res://scripts/Lieblingsplatz.gd")
# Die Karten-Spiele in scripts/spiele (Wunsch des Nutzers 23.12.2026), Grundlage KartenSpiel.gd
const SPIELE := {
	"deich": preload("res://scripts/spiele/Deich.gd"),
	"koppel": preload("res://scripts/spiele/Koppel.gd"),
	"huehner": preload("res://scripts/spiele/Huehner.gd"),
	"bienen": preload("res://scripts/spiele/Bienen.gd"),
	"kroeten": preload("res://scripts/spiele/Kroeten.gd"),
	"schatz": preload("res://scripts/spiele/Schatz.gd"),
	"angeln": preload("res://scripts/spiele/Angeln.gd"),
}
var bauten: Dictionary = {}  # id -> fertiger Ort auf der Karte, nur Schmuck
var _bauten_bild: Dictionary = {}
var _bauten_zeit: int = 0
var entfernt: Dictionary = {}  # von Max selbst entfernte Orte: id -> Anzahl, sie werden nicht als verloren wieder angeboten
var platz: Dictionary = {}   # Max' Lieblingsplatz: {"k": [x, y], "d": [[x, y, Kennung]]}, nur Schmuck
var _platz_bild: Node2D = null
const Orte = preload("res://scripts/OrteSchieben.gd")
var orte = Orte.new(self)     # fertige Orte im Planen verschieben
var _platz_zeit: int = 0

func _init(karte = null) -> void:
	map = karte
	stadt = Stadtprojekte.new(karte)

func speichern() -> Dictionary:
	if not _test.is_empty():   # Probespiel des Admins: gespeichert wird der Stand davor
		var d: Dictionary = _test.duplicate(true)
		d["stadt"] = stadt.speichern()
		return d
	return {"angebot": angebot, "letzte": letzte, "woche": woche, "naechstes": naechstes, "geschafft": geschafft, "baeume": baeume, "wald": wald, "holz": holz, "schritt": schritt, "rest": rest, "stand": stand, "runden": runden, "laeuft": laeuft, "weiden": weiden, "platz": platz, "bauten": bauten, "entfernt": entfernt, "patzer": patzer, "stadt": stadt.speichern()}

func laden(d: Dictionary) -> void:
	angebot = (d.get("angebot", []) as Array).filter(func(i): return KLEIN.has(i))
	woche = float(d.get("woche", 0.0))
	naechstes = float(d.get("naechstes", 0.0))
	geschafft = int(d.get("geschafft", 0))
	baeume = int(d.get("baeume", 0))
	wald = int(d.get("wald", 0))
	holz = int(d.get("holz", 0))
	stadt.laden(d.get("stadt", {}), int(d.get("lampen", -1)))
	schritt = clampi(int(d.get("schritt", 0)), 0, FLUSS.size())
	rest = float(d.get("rest", 0.0))
	laeuft = bool(d.get("laeuft", rest > 0.0))
	weiden = (d.get("weiden", []) as Array).map(_weide_laden)
	for n in _weiden_bild:
		if is_instance_valid(n):
			n.queue_free()
	_weiden_bild = []
	_weiden_zeit = 0
	bauten = (d.get("bauten", {}) as Dictionary).duplicate(true)
	for n in _bauten_bild.values():
		if is_instance_valid(n):
			n.queue_free()
	_bauten_bild = {}
	_bauten_zeit = 0
	patzer = (d.get("patzer", {}) as Dictionary).duplicate()
	entfernt = (d.get("entfernt", {}) as Dictionary).duplicate()
	platz = (d.get("platz", {}) as Dictionary).duplicate(true)
	_platz_zeit = 0
	if _platz_bild != null and is_instance_valid(_platz_bild):
		_platz_bild.queue_free()
	_platz_bild = null
	stand = {}
	runden = {}
	for k in d.get("stand", {}):
		stand[k] = int(d["stand"][k])
	for k in d.get("runden", {}):
		runden[k] = int(d["runden"][k])
	if not d.has("stand"):   # alter Stand: schon gepflanzte Baeume zaehlen mit
		stand["wald"] = wald if wald < 30 else mini(wald - 30, 19)
		runden["wald"] = 0 if wald < 30 else 1
		stand["baeume"] = baeume % 15
		runden["baeume"] = baeume / 15
		woche = minf(woche, 1.0)
	if angebot.size() > 1:   # alter Stand mit zwei Auftraegen: nur einer bleibt, am liebsten der angefangene
		var offen: Array = angebot.filter(func(i): return int(stand.get(i, 0)) > 0)
		angebot = (offen if not offen.is_empty() else angebot).slice(0, 1)
	letzte = (d.get("letzte", angebot) as Array).filter(func(i): return KLEIN.has(i))
	_verlorenes_anbieten()

# Frueher verschwand ein fertiger Ort, wenn ein Weg darueber gebaut wurde: Das Spiel liegt gleich wieder am Brett
func _verlorenes_anbieten() -> void:
	if not angebot.is_empty() and int(stand.get(angebot[0], 0)) > 0:
		return
	for id in KLEIN:
		var r: int = int(runden.get(id, 0))
		var fehlt: bool = SPIELE.has(id) and r > 0 and r < 99 and not bauten.has(id) and not entfernt.has(id)
		if fehlt or id == "zaun" and r > weiden.size() + int(entfernt.get("zaun", 0)) and weiden.size() < 3:
			angebot = [id]
			woche = 0.0
			return

# ---- Zeit und Werte ----
func stunden() -> float:
	return (float(FLUSS[schritt][3]) if rest > 0.0 else 0.0) + stadt.stunden()

func vor(tage: float) -> void:
	stadt.vor(tage)
	if not _test.is_empty():
		_test_ende()
		return
	woche = maxf(0.0, woche - tage)   # neue Auftraege: ki_tipp
	naechstes = maxf(0.0, naechstes - tage)
	# Am Brett liegt immer ein Spiel (Wunsch des Nutzers 26.12.2026), nach der Pause kommt das naechste. Angefangenes bleibt.
	if woche <= 0.0 and _spiel == "" and _fenster == null and map._fuehrung_text() == "" and (angebot.is_empty() or int(stand.get(angebot[0], 0)) == 0):
		_neues_angebot()
	if rest > 0.0:
		rest -= tage
		if rest <= 0.0:
			rest = 0.0
			_schritt_pruefen(true)

# Ziel dieser Runde, 0 = Auftrag in einem Einsatz
func ziel(id: String) -> int:
	if id.begins_with("f"):
		return int(FLUSS_TUN[int(id.substr(1))][1])
	var z: Array = KLEIN[id][6]
	return 0 if z.is_empty() else int(z[mini(int(runden.get(id, 0)), z.size() - 1)])

func _wasser_wert() -> float:
	return map.klima.wert("wasser")

func _moeglich(id: String) -> bool:
	if id == "angeln":   # im schmutzigen Fluss beisst fast nichts
		return _wasser_wert() >= ANGELN_AB
	if id == "wald":
		return int(runden.get(id, 0)) < (KLEIN[id][6] as Array).size() and not _saege().is_empty()
	return id != "baeume" or int(runden.get(id, 0)) < (KLEIN[id][6] as Array).size()

# Auftraege am Brett, auch fuer den Admin nur, was gerade dran ist (Wunsch des Nutzers 28.12.2026)
func _am_brett() -> Array:
	return angebot

# Ein neuer Auftrag: in jeder Runde jedes Spiel nur einmal. Angefangenes behaelt seinen Stand und kommt in der naechsten wieder.
func _neues_angebot() -> void:
	var ids: Array = KLEIN.keys().filter(_moeglich)
	var neu: Array = ids.filter(func(i): return not (i in letzte))
	if neu.is_empty():   # alle waren dran: neue Runde, aber nicht gleich dasselbe noch einmal
		neu = ids.filter(func(i): return letzte.is_empty() or i != letzte.back())
		letzte = []
		if neu.is_empty():
			neu = ids
	var id: String = neu.pick_random()
	if letzte.is_empty() and "wald" in ids:   # der erste Auftrag fuehrt zu Sepp ins Saegewerk
		id = "wald"
	angebot = [id]
	letzte.erase(id)
	letzte.append(id)
	woche = PAUSE_TAGE   # erst dann darf ein anderer Auftrag diesen abloesen
	auffrischen()

# Ist gerade Zeit fuer ein Spiel? Nichts zu bauen oder zu erfinden, oder kein Geld da
func _ruhe() -> bool:
	return (map.dash != null and map.dash.player_capital < WENIG_GELD) or map._nichts_zu_tun()

func wasser() -> float:
	var s := 0.0
	for i in schritt:
		s += float(FLUSS[i][6])
	return s

func freude() -> float:
	return FLUSS_FREUDE * schritt + stadt.umwelt("zufrieden")

func fluss_offen() -> bool:
	return map._year() >= FLUSS_AB and schritt < FLUSS.size() and not laeuft

func arbeiten() -> Array:   # wie BuildingMap._laufende_arbeiten
	return [["🌊️ Fluss: " + String(FLUSS[schritt][0]), rest, float(FLUSS[schritt][2])]] if rest > 0.0 else []

# Fertig ist ein Schritt, wenn die Bauarbeiten zu Ende sind und Max sein eigenes Ziel geschafft hat
func _schritt_pruefen(gerade: bool = false) -> void:
	if not laeuft or rest > 0.0:
		return
	var id := "f%d" % schritt
	if int(stand.get(id, 0)) >= ziel(id):
		_schritt_fertig()
	elif gerade:
		map._show_toast("🌊️ Die Bagger sind fertig, jetzt fehlst nur noch du: %s, %d von %d. Los geht's am Auftragsbrett 📋." % [FLUSS_TUN[schritt][0], int(stand.get(id, 0)), ziel(id)])

func _schritt_fertig() -> void:
	rest = 0.0
	laeuft = false
	var s: Array = FLUSS[schritt]
	schritt += 1
	var weiter: String = " Nächster Schritt am Auftragsbrett 📋: %s." % FLUSS[schritt][0] if schritt < FLUSS.size() else ""
	if schritt >= FLUSS.size():
		map.projekt_fest("🌊 Der Fluss lebt wieder", s[5], "💧 Wasser +%d %%, 😊 Zufriedenheit +%d %%" % [int(FLUSS.reduce(func(a, x): return a + float(x[6]), 0.0)), int(FLUSS_FREUDE * FLUSS.size())])
	else:
		map._show_toast("🌊️ %s Wasser +%d %%, Zufriedenheit +%d.%s" % [s[5], int(s[6]), int(FLUSS_FREUDE), weiter])
	auffrischen()

# Aus der eigenen Fischzucht kommen die jungen Fische guenstiger
func kosten(i: int) -> float:
	return float(FLUSS[i][1]) * (0.5 if i == 3 and map._owned_of_type("fischzucht").size() > 0 else 1.0)

func schritt_start() -> bool:
	if not fluss_offen():
		return false
	var s: Array = FLUSS[schritt]
	if map._free_hours() < float(s[3]) or not (map._ist_admin() or map._pay(kosten(schritt))):   # Admin zahlt nicht
		return false
	rest = float(s[2])
	laeuft = true
	map._rebuild_hand(true)
	auffrischen()
	return true

# Ein Stueck geschafft (Baum, Pflanze, Muell): zaehlt gleich, auch wenn Max danach abbricht
func _plus(id: String) -> void:
	stand[id] = int(stand.get(id, 0)) + 1
	if not _test.is_empty():
		return
	if id == "wald" and int(stand[id]) % int(KLEIN[id][7]) == 0 and int(stand[id]) < ziel(id):   # am Ende zahlt _erledigt
		_zwischen = lohn(id)
		patzer.erase(id)
		map.aicoins.dazu(_zwischen)
		map._show_toast("🌲 %d Bäume gepflanzt! +%s." % [int(stand[id]), map.aicoins.text(_zwischen)])   # gleich sagen, falls Max danach abbricht

var _zwischen := 0   # AI-Coins, die es in diesem Einsatz schon unterwegs gab

# Nach einem Einsatz: Ziel erreicht oder wie viel noch fehlt
func _einsatz_ende(id: String) -> void:
	if not _test.is_empty():
		_test_fertig(id)
		return
	var n: int = int(stand.get(id, 0))
	var bekommen: int = _zwischen
	_zwischen = 0
	if n < ziel(id):
		var satz: String = "+%s." % map.aicoins.text(bekommen) if bekommen > 0 else "Noch %d, dann gibt es %s." % [(int(KLEIN[id][7]) - n % int(KLEIN[id][7])) if id == "wald" else ziel(id) - n, map.aicoins.text(lohn(id))]
		map._show_toast("✔ %d von %d geschafft! %s Weiter geht's am Auftragsbrett 📋." % [n, ziel(id), satz])
		auffrischen()
	elif id.begins_with("f"):
		var fc: int = lohn(id)
		patzer.erase(id)
		map.aicoins.dazu(fc)
		map._show_toast("🌊️ Ziel geschafft: %s! +%s.%s" % [FLUSS_TUN[schritt][0], map.aicoins.text(fc), " Die Bauarbeiten dauern noch %s." % map._tage_text(rest) if rest > 0.0 else ""])
		_schritt_pruefen()
	else:
		stand[id] = 0
		runden[id] = int(runden.get(id, 0)) + 1
		_erledigt(id)

# Auftrag erledigt: AI-Coins und Umwelt-Satz
func _erledigt(id: String, vorweg: String = "") -> void:
	if not _test.is_empty():
		_test_fertig(id)
		return
	var coins: int = lohn(id)
	if coins < int(KLEIN[id][3]):
		var viel: int = int(patzer[id]) - int(FREI.get(id, 0))
		if id == "schatz":
			vorweg += "%d Versuch%s zu viel. " % [viel, "" if viel == 1 else "e"]
		else:
			vorweg += "%d Fehler zu viel. " % viel
	patzer.erase(id)
	angebot.erase(id)
	woche = PAUSE_TAGE
	geschafft += 1
	map.aicoins.dazu(coins)
	map._show_toast("%s %sGeschafft! +%s. %s" % [KLEIN[id][1], vorweg, map.aicoins.text(coins), KLEIN[id][5]])
	auffrischen()

# ---- Admin: jedes Spiel sofort ausprobieren (Wunsch des Nutzers 29.12.2026). Danach ist alles wie vorher, ohne AI-Coins ----
var _test: Dictionary = {}   # Stand vor dem Probespiel
var _test_baeume: Array = []
var _test_bis: int = 0       # so lange bleibt der fertige Ort noch stehen

func _test_fenster() -> void:
	_test_ende(true)
	if map._area.has_node("ProjektTest"):
		map._show_toast("Erst den laufenden Projekt-Test beenden.")
		return
	var v := _neues_fenster("🔑 Alles testen", 720.0)
	_text(v, "Nur zum Ausprobieren: keine AI-Coins, danach ist alles wie vorher.", 14, Color(0.8, 0.85, 0.8))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 8)
	v.add_child(g)
	for i in KLEIN.keys() + range(FLUSS_TUN.size()).map(func(n): return "f%d" % n):
		var id: String = i
		var name_: String = "%s %s" % [KLEIN[id][1], KLEIN[id][0]] if KLEIN.has(id) else "🌊 %s" % FLUSS_TUN[int(id.substr(1))][0]
		_knopf(g, name_, _test_start.bind(id)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text(v, "Stadt-Projekte", 18, Color(1.0, 0.86, 0.45))
	var pg := GridContainer.new()
	pg.columns = 2
	pg.add_theme_constant_override("h_separation", 8)
	v.add_child(pg)
	for p in stadt.LISTE:
		var pid: String = p["id"]
		_knopf(pg, "%s %s" % [p["emoji"], tr(p["name"])], _projekt_test.bind(pid)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map.fenster_rollbar(v.get_parent())

func _projekt_test(id: String) -> void:
	_test_ende(true)
	schliesse()
	preload("res://scripts/ProjektTest.gd").new().starte(map, id)

func _test_start(id: String) -> void:
	_test_ende(true)
	_test = speichern().duplicate(true)
	_test_bis = 0
	stand[id] = 0
	runden[id] = 0
	patzer.erase(id)
	if id.begins_with("f"):
		_einsatz(id)
	else:
		angebot = [id]
		start(id)

func _test_fertig(id: String) -> void:
	map._show_toast("🔑 Test geschafft! Im Spiel gäbe es jetzt %s." % map.aicoins.text(lohn(id)))
	_test_bis = Time.get_ticks_msec() + 5000

# Stand von vorher zurueckholen, sobald das Probespiel zu ist
func _test_ende(gleich: bool = false) -> void:
	if _test.is_empty() or not gleich and (_spiel != "" or _wiese != null or _fenster != null or Time.get_ticks_msec() < _test_bis):
		return
	var d: Dictionary = speichern()
	_test = {}
	for b in _test_baeume:
		var i: int = map._welt.land.find(b)
		if i >= 0:
			map._welt.land_loesche(i)
	_test_baeume = []
	laden(d)
	angebot = d["angebot"]
	woche = float(d["woche"])
	auffrischen()

# Was K.I. dazu sagt; "" = nichts
# Die kleinen Spiele kommen einzeln und nur, wenn sonst nichts geht (Wunsch des Nutzers 24.12.2026)
func ki_tipp() -> String:
	var projekt: String = stadt.ki_tipp()
	if projekt != "":
		return projekt
	if not angebot.is_empty() and naechstes <= 0.0 and _spiel == "" and not map._walking and map._fuehrung_text() == "" and _ruhe():
		naechstes = RUNDE_TAGE / KLEIN.size()
		var neu: bool = not map._ki_gesagt.has("brett")
		map._ki_gesagt["brett"] = true
		var d: Array = KLEIN[angebot[0]]
		return "📋 Max, gerade ist etwas Zeit. Wie wäre es damit: %s? %s" % [d[0], "Tipp oben rechts auf das Auftragsbrett 📋. Dafür gibt es AI-Coins ⚡, damit wird Bauen schneller fertig." if neu else "Du findest es am Auftragsbrett 📋 oben rechts."]
	if fluss_offen() and map._year() >= FLUSS_AB and schritt == 0 and not map._ki_gesagt.has("fluss"):
		map._ki_gesagt["fluss"] = true
		return "🌊️ Max, unser Fluss ist fast tot. Wollen wir ihn retten? Das große Projekt „Der Fluss lebt wieder“ startest du am Auftragsbrett 📋 oben rechts. Der erste Schritt kostet einmalig %s €." % map.projekte.punkte(FLUSS[0][1])
	return ""

# Kurzer Satz fuer Fragen an K.I.
func antwort() -> String:
	var t: String = stadt.antwort() + "\nAufträge startest du am Auftragsbrett 📋 rechts über dem Tagesplan. "
	if not angebot.is_empty():
		t += "Gerade offen: %s. " % ", ".join(angebot.map(func(i): return "%s (%s)" % [KLEIN[i][0], map.aicoins.text(int(KLEIN[i][3]))]))
	else:
		t += "Neue Aufträge gibt es %s. " % _wann()
	if laeuft:
		t += "Am Fluss läuft: %s%s. Deine Hilfe: %d von %d." % [FLUSS[schritt][0], ", noch " + map._tage_text(rest) if rest > 0.0 else "", int(stand.get("f%d" % schritt, 0)), ziel("f%d" % schritt)]
	elif fluss_offen():
		t += "Das große Projekt „Der Fluss lebt wieder“ wartet auch: %s, einmalig %s €." % [FLUSS[schritt][0], map.projekte.punkte(kosten(schritt))]
	elif schritt < FLUSS.size():
		t += "Das erste große Projekt kommt %d: „Der Fluss lebt wieder“." % FLUSS_AB
	return t

# ---- Sepps Saegewerk ----
func _saege() -> Dictionary:
	for o in map.objs:
		if o["type"] == "saegewerk":
			return o
	return {}

func holz_da(t: String) -> bool:
	return t in HOLZBAU and (holz > 0 or _saege().get("owner", "") == "player")

func holz_faktor(t: String) -> float:
	return 1.0 - HOLZ_RABATT if holz_da(t) else 1.0

func holz_dazu(n: int) -> void:
	holz = mini(HOLZ_MAX, holz + n)

# beim Bauen: eine Ladung ist verbaut
func holz_weg(t: String) -> void:
	if t in HOLZBAU and holz > 0 and _saege().get("owner", "") != "player":
		holz -= 1

# Zeile auf der Baukarte
func holz_zeile(t: String) -> String:
	if not (t in HOLZBAU):
		return ""
	return " (🪵 mit Sepps Holz %d %% billiger)" % int(HOLZ_RABATT * 100.0) if holz_da(t) else "\n🪵 Arbeite bei Sepp im Sägewerk, dann wird es %d %% billiger." % int(HOLZ_RABATT * 100.0)

# Zeile im Lager: was der Holzvorrat ist und wofuer er gut ist
func holz_vorrat() -> String:
	var wofuer: Array = HOLZBAU.filter(func(t): return map._build_ok(t) and map._owned_of_type(t).is_empty()).slice(0, 4).map(func(t): return map.NEW_BUILDINGS[t][0])
	return "🪵 Holz von Sepp: %d %s. Beim Bauen macht jede ein Holz-Haus %d %% billiger, von selbst. Zum Beispiel: %s." % [holz, "Ladung" if holz == 1 else "Ladungen", int(HOLZ_RABATT * 100.0), ", ".join(wofuer)]

# Freie Wiese am Rand von Sepps Wald
func wald_orte(n: int) -> Array:
	var o: Dictionary = _saege()
	if o.is_empty():
		return []
	var mitte: Vector2 = Vector2(o["kachel"]) + Vector2.ONE * float(o["groesse"]) / 2.0
	var zu: Dictionary = map._belegte_kacheln()
	_weiden_zu(zu)
	_platz_zu(zu)
	var l: Array = []
	for x in range(int(mitte.x) - 14, int(mitte.x) + 15):
		for y in range(int(mitte.y) - 14, int(mitte.y) + 15):
			var k := Vector2i(x, y)
			if not zu.has(k) and not map._welt.radwege.has(k) and map._welt.flaeche_frei(k, 1):
				l.append(Vector2(k) + Vector2(0.5, 0.5))
	l.sort_custom(func(a, b): return a.distance_to(mitte) < b.distance_to(mitte))
	return _verteilt(l, n)

# Die ersten n Orte, die nicht aufeinander liegen, alle in der Naehe des ersten
func _verteilt(l: Array, n: int) -> Array:
	for weite in [5.0, 8.0, 12.0, 30.0]:
		for start in l.slice(0, 40):
			var res: Array = []
			for p in l:
				if res.size() < n and p.distance_to(start) < weite and res.all(func(q): return q.distance_to(p) >= 1.4):
					res.append(p)
			if res.size() == n:
				return res
	return []

# ---- Knopf und Fenster ----
var _knopf_zahl: Label = null

func baue_knopf(eltern: Control, groesse: Vector2) -> void:
	knopf = Button.new()
	knopf.tooltip_text = "Auftragsbrett: den Leuten helfen und große Projekte"
	knopf.focus_mode = Control.FOCUS_NONE
	knopf.custom_minimum_size = groesse
	knopf.text = "📋 Aufträge"
	knopf.z_index = 55
	knopf.add_theme_font_size_override("font_size", 18)
	var farben := {"normal": Color(0.16, 0.36, 0.55), "hover": Color(0.22, 0.46, 0.68), "pressed": Color(0.1, 0.27, 0.42)}
	for f in farben:
		var st: StyleBoxFlat = map._rund_kasten(farben[f], Color(0.93, 0.87, 0.70))
		st.set_corner_radius_all(12)
		st.content_margin_left = 12
		st.content_margin_right = 12
		knopf.add_theme_stylebox_override(f, st)
	for f in ["font_color", "font_hover_color", "font_pressed_color"]:
		knopf.add_theme_color_override(f, Color(1.0, 0.97, 0.86))
	knopf.pressed.connect(oeffne)
	eltern.add_child(knopf)
	_knopf_zahl = Label.new()   # rote Zahl an der Ecke: so viel liegt gerade am Brett
	_knopf_zahl.add_theme_font_size_override("font_size", 14)
	_knopf_zahl.add_theme_color_override("font_color", Color.WHITE)
	_knopf_zahl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_knopf_zahl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var rot := StyleBoxFlat.new()
	rot.bg_color = Color(0.82, 0.16, 0.12)
	rot.set_corner_radius_all(11)
	_knopf_zahl.add_theme_stylebox_override("normal", rot)
	_knopf_zahl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_knopf_zahl.size = Vector2(22, 22)
	_knopf_zahl.position = Vector2(-9, -9)
	knopf.add_child(_knopf_zahl)
	auffrischen()

func auffrischen() -> void:
	if knopf != null and is_instance_valid(knopf):
		var n: int = angebot.size() + (1 if fluss_offen() or laeuft and int(stand.get("f%d" % schritt, 0)) < ziel("f%d" % schritt) else 0)
		_knopf_zahl.text = str(n)
		_knopf_zahl.visible = n > 0

func schliesse() -> void:
	if _fenster != null and is_instance_valid(_fenster):
		_fenster.queue_free()
	_fenster = null

# Leeres Fenster in der Mitte, rollt am Handy; gibt die Spalte fuer den Inhalt zurueck
func _neues_fenster(titel: String, breite: float) -> VBoxContainer:
	schliesse()
	var vp: Vector2 = map.get_viewport().get_visible_rect().size
	_fenster = Control.new()
	_fenster.size = vp
	_fenster.z_index = 100
	_fenster.mouse_filter = Control.MOUSE_FILTER_STOP
	var dunkel := ColorRect.new()
	dunkel.color = Color(0, 0, 0, 0.55)
	dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	dunkel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fenster.add_child(dunkel)
	var feld := PanelContainer.new()
	feld.modulate.a = 0.0   # erst zeigen, wenn es in der Mitte liegt
	var st: StyleBoxFlat = map._leisten_kasten(Color(0.13, 0.17, 0.15), Color(0.55, 0.78, 0.45), 3)
	st.set_content_margin_all(12)
	feld.add_theme_stylebox_override("panel", st)
	_fenster.add_child(feld)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(minf(breite, vp.x - 60.0), 0)
	v.add_theme_constant_override("separation", 8)
	feld.add_child(v)
	var kopf := HBoxContainer.new()
	v.add_child(kopf)
	var l := _text(kopf, titel, 22, Color(1.0, 0.86, 0.45))
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var x := _knopf(kopf, "✖", schliesse)
	x.custom_minimum_size = Vector2(44, 44)
	map._area.add_child(_fenster)
	_mittig.call_deferred(feld)
	return v

func _mittig(feld) -> void:   # ohne Typ: das Fenster kann schon wieder zu sein
	if not is_instance_valid(feld):
		return
	await map.fenster_rollbar(feld)
	if not is_instance_valid(feld):
		return
	feld.reset_size()
	var vp: Vector2 = map.get_viewport().get_visible_rect().size
	feld.position = ((vp - feld.size) / 2.0).max(Vector2(8, 8))
	feld.modulate.a = 1.0

func _text(eltern: Control, t: String, gr: int, farbe: Color = Color(0.95, 0.95, 0.9)) -> Label:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_font_size_override("font_size", gr)
	l.add_theme_color_override("font_color", farbe)
	eltern.add_child(l)
	return l

func _knopf(eltern: Control, t: String, tu: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 46)
	if tu.is_valid():
		b.pressed.connect(tu)
	eltern.add_child(b)
	return b

func oeffne() -> void:
	if map._plan_mode or map._walking:
		return
	abbrechen()
	_test_ende(true)
	map._katalog_zu()
	map._close()
	var v := _neues_fenster("📋 Auftragsbrett", 620.0)
	if map._ist_admin():
		_knopf(v, "🔑 Admin: Spiele und Projekte testen", _test_fenster)
	_stadt_teil(v)
	_text(v, "🟢 Hilfe für die Leute", 18, Color(0.7, 1.0, 0.7))
	if _am_brett().is_empty():
		_text(v, "Gerade braucht niemand Hilfe. Neue Aufträge gibt es %s." % _wann(), 15)
	for id in _am_brett():
		var d: Array = KLEIN[id]
		var wer: String = id
		_text(v, "%s %s · +%s" % [d[1], d[0], map.aicoins.text(int(d[3]))], 16)
		_text(v, d[4], 14, Color(0.8, 0.85, 0.8))
		_ziel_knopf(v, id, start.bind(wer))
	# Erst ab 1985 zeigen (Wunsch des Nutzers 26.12.2026): vorher steht nur da, was Max jetzt tun kann
	if map._year() >= FLUSS_AB:
		_text(v, "🔴 Großes Projekt: Der Fluss lebt wieder", 18, Color(1.0, 0.75, 0.6))
		for i in FLUSS.size():
			var s: Array = FLUSS[i]
			if i < schritt:
				_text(v, "✔ %s" % s[0], 14, Color(0.7, 1.0, 0.7))
			elif i > schritt:
				_text(v, "%d. %s" % [i + 1, s[0]], 14, Color(0.7, 0.72, 0.7))
			else:
				_text(v, "%d. %s: %s" % [i + 1, s[0], s[4]], 15)
				if laeuft:
					_text(v, "🚜 Die Bagger arbeiten noch %s." % map._tage_lang(rest) if rest > 0.0 else "🚜 Die Bagger sind fertig.", 14)
					if rest > 0.0 and not _bagger.is_empty():
						_knopf(v, "🔍 Baustelle am Fluss zeigen", func():
							schliesse()
							map._center_on(_bagger[0].position))
					if rest > 0.0 and map._ist_admin():
						_knopf(v, "🔑 Admin: Bagger sofort fertig", func():
							rest = 0.0
							_schritt_pruefen(true)
							oeffne())
					var fid := "f%d" % i
					if int(stand.get(fid, 0)) >= ziel(fid):
						_text(v, "✔ Deine Hilfe: %s, geschafft!" % FLUSS_TUN[i][0], 14, Color(0.7, 1.0, 0.7))
					else:
						_text(v, "🤝 Deine Hilfe: %s · +%s" % [FLUSS_TUN[i][0], map.aicoins.text(FLUSS_COINS)], 15)
						_ziel_knopf(v, fid, _einsatz.bind(fid))
				elif map._free_hours() < float(s[3]):
					_knopf(v, "⏳ Zu wenig Zeit: %d h am Tag nötig" % int(s[3]), func(): map._show_toast(_keine_zeit()))
				else:
					var text: String = "Starten · einmalig %s € · %d Tage, %d h am Tag" % [map.projekte.punkte(kosten(i)), int(s[2]), int(s[3])]
					var los := func():
						if schritt_start():
							oeffne()
					var b := _knopf(v, text, Callable())
					if map._money_ok(kosten(i)) or map._ist_admin():
						_gruen(b).pressed.connect(los)
					else:
						map._zu_teuer(b, kosten(i), los)

func _stadt_teil(v: Control) -> void:
	_erfindung_fehlt(v)
	var p: Dictionary = stadt.naechstes()
	if p.is_empty():
		return
	_text(v, "%s Stadt-Projekt: %s" % [p["emoji"], p["name"]], 18, Color(1.0, 0.9, 0.55))
	if p["bild"] != "":
		var bild := TextureRect.new()
		bild.texture = load(p["bild"])
		bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bild.custom_minimum_size = Vector2(0, 90)
		bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(bild)
	if stadt.laeuft() and stadt.offen != 0:
		_text(v, "⚠️ Es gibt ein Problem. Bis du entschieden hast, kommt kein Geld.", 15)
		_gruen(_knopf(v, "🏛️ Ins Rathaus gehen", Callable())).pressed.connect(func():
			schliesse()
			map._hinein(["rathaus"]))
		return
	if stadt.laeuft():
		_text(v, "🔧 %d von %d Monaten bezahlt. %s € jeden Monat, %d h am Tag." % [int(stadt.stand.get(stadt.aktiv, 0)), stadt.MONATE, map.projekte.punkte(stadt.geld_monat()), int(stadt.STUNDEN)], 15)
		return
	_text(v, p["satz"], 14, Color(0.8, 0.85, 0.8))
	if map._free_hours() < stadt.STUNDEN:
		_knopf(v, "⏳ Zu wenig Zeit: %d h am Tag nötig" % int(stadt.STUNDEN), func(): map._show_toast(_keine_zeit()))
	elif stadt.wartezeit() > 0.0:
		_text(v, "⏳ Diesmal hat es nicht gereicht. Zweite Chance %s, mit denselben Fragen." % stadt.wann(), 15)
	elif stadt.ausschreibung_offen():
		_text(v, "%s € jeden Monat, 1 Jahr lang, %d h am Tag. Dafür musst du %d von %d Fragen richtig haben." % [map.projekte.punkte(p["geld"]), int(stadt.STUNDEN), stadt.noetig(p["id"]), stadt.fragen_zahl(p["id"])], 15)
		_gruen(_knopf(v, "🏛️ Zur Ausschreibung ins Rathaus", Callable())).pressed.connect(func():
			schliesse()
			map._hinein(["rathaus"]))
	else:
		var los := func():
			if stadt.start():
				oeffne()
		_gruen(_knopf(v, "Starten · %s € jeden Monat, 1 Jahr lang, %d h am Tag" % [map.projekte.punkte(p["geld"]), int(stadt.STUNDEN)], Callable())).pressed.connect(los)

# Ein Stadt-Projekt wartet auf eine Erfindung von Max: sagen, welche, und hinfuehren
func _erfindung_fehlt(v: Control) -> void:
	var p: Dictionary = stadt.wartet_auf_erfindung()
	if p.is_empty():
		return
	var pid: String = p["braucht"]
	_text(v, "%s Stadt-Projekt: %s" % [p["emoji"], p["name"]], 18, Color(1.0, 0.9, 0.55))
	if pid in map._pending:
		_text(v, "⏳ Du erfindest gerade, was dafür noch fehlt. Danach vergibt die Stadt das Projekt.", 15)
		return
	_text(v, "%s € jeden Monat, 1 Jahr lang. Zuerst musst du dafür etwas erfinden:" % map.projekte.punkte(p["geld"]), 15)
	_gruen(_knopf(v, "💡 %s" % map.PRODUCTS[pid][0], Callable())).pressed.connect(func():
		schliesse()
		map.zum_erfinden(pid))

# Balken bis zum Ziel und der Knopf fuer den naechsten Einsatz
func _ziel_knopf(v: Control, id: String, tu: Callable) -> void:
	var z: int = ziel(id)
	var n: int = int(stand.get(id, 0))
	if z > 0:
		var b := ProgressBar.new()
		b.max_value = z
		b.value = n
		b.show_percentage = false
		b.custom_minimum_size = Vector2(0, 24)
		b.add_theme_stylebox_override("fill", map._leisten_kasten(Color(0.3, 0.6, 0.35), Color(0.55, 0.78, 0.45), 1))
		v.add_child(b)
		var l := Label.new()
		l.text = "%d von %d" % [n, z]
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 14)
		b.add_child(l)
	_gruen(_knopf(v, "Weiter" if n > 0 else "Los geht's", tu))

func _wann() -> String:
	return "in %d Tagen" % ceili(woche) if woche > 0.0 else "bald"

func _gruen(b: Button) -> Button:
	for z in [["normal", Color(0.22, 0.47, 0.28)], ["hover", Color(0.28, 0.58, 0.35)], ["pressed", Color(0.16, 0.36, 0.21)]]:
		b.add_theme_stylebox_override(z[0], map._leisten_kasten(z[1], Color(0.55, 0.78, 0.45), 2))
	return b

func _keine_zeit() -> String:
	return "Max ist mit Kursen oder Arbeit beschäftigt (Tagesplan rechts). Danach hat er wieder Zeit."

# ---- Einsaetze ----
func start(id: String) -> void:
	_zwischen = 0
	schliesse()
	if not (id in _am_brett()):   # Minispiele kosten keine Zeit, auch bei vollem Tag (Wunsch des Nutzers 24.12.2026)
		return
	match id:
		"trennen":
			_trennen_start()
		"wasser":
			_wasser_start()
		"zaun":
			_zaun_start()
		"platz":
			_platz_start()
		"deich", "koppel", "huehner", "bienen", "kroeten", "schatz", "angeln":
			_spiel_start(id)
		_:
			_einsatz(id)

# Einsatz mit Ziel: so viele Stuecke, wie in einen Einsatz passen und noch fehlen
func _einsatz(id: String) -> void:
	schliesse()
	var je: int = int(FLUSS_TUN[int(id.substr(1))][2]) if id.begins_with("f") else int(KLEIN[id][7])
	var n: int = mini(je, ziel(id) - int(stand.get(id, 0)))
	_weg = 0
	if id in ["muell", "f0"]:
		_fischen_start(id, n)
		return
	var orte: Array = baum_orte(n) if id == "baeume" else (wald_orte(n) if id == "wald" else fluss_orte(id, n))
	if orte.size() < n:
		if KLEIN.has(id):   # kein Platz mehr: der Auftrag ist damit zu Ende
			angebot.erase(id)
			woche = 0.0
			naechstes = 0.0
			runden[id] = 99
			stand[id] = 0
		map._show_toast("Hier ist gerade kein Platz für neue Bäume.")
		auffrischen()
		return
	var arten: Array = []
	if id == "baeume":
		arten = _strassen_arten(orte)
	elif id == "wald":
		arten = orte.map(_boden_art)
	else:
		for o in orte:
			arten.append(int(o[1]))
		orte = orte.map(func(o): return o[0])
	# Erst kurz erklaeren, was wohin gehoert
	var v := _neues_fenster("%s Was passt wohin?" % ({"wald": "🌲", "baeume": "🌳"}.get(id, "🌊️")), 560.0)
	for w in WAHL[id]:
		_text(v, w[2], 18)
		_text(v, w[3], 14, Color(0.8, 0.85, 0.8))
	_text(v, "Tipp auf ein Fragezeichen und lies, wie es dort ist. Dann wähl unten, was dorthin passt.", 16)
	if id == "baeume":
		_text(v, "Kommt später 💧, hat der Baum Durst: gleich darauf tippen.", 16)
	_text(v, lohn_satz(id), 14, Color(0.8, 0.85, 0.8))
	_gruen(_knopf(v, "Los geht's", func():
		schliesse()
		_auf_karte(id, orte, arten.map(func(_a): return "?"), "Tipp auf ein Fragezeichen.", arten)))

# Strassenbaeume: Was passt an welche Stelle? Nah an Haeusern ist es eng, sonst heiss oder viel Platz, von jedem etwa gleich viele
func _strassen_arten(orte: Array) -> Array:
	var haeuser: Array = map._belegte_kacheln().keys()
	var nah: Array = []
	for i in orte.size():
		var weit := INF
		for k in haeuser:
			weit = minf(weit, (Vector2(k) + Vector2(0.5, 0.5)).distance_squared_to(orte[i]))
		nah.append([weit, i])
	nah.sort_custom(func(a, b): return a[0] < b[0])
	var rest_: Array = []
	for j in orte.size() - int(ceil(orte.size() / 3.0)):
		rest_.append(1 + j % 2)
	rest_.shuffle()
	var arten: Array = []
	arten.resize(orte.size())
	for j in nah.size():
		arten[nah[j][1]] = 0 if j < nah.size() - rest_.size() else rest_.pop_back()
	return arten

func abbrechen() -> void:
	for m in _marken:
		if is_instance_valid(m[0]):
			m[0].queue_free()
	_marken = []
	_spiel = ""
	if _wiese != null and is_instance_valid(_wiese):
		_wiese.queue_free()
	_wiese = null
	if _leiste != null and is_instance_valid(_leiste):
		_leiste.queue_free()
	_leiste = null
	if _gross != null and is_instance_valid(_gross):
		_gross.queue_free()
	_gross = null
	if _gross_karte != null and is_instance_valid(_gross_karte):
		_gross_karte.free()
	_gross_karte = null

const Ziehen = preload("res://scripts/Ziehen.gd")
var _leiste_zug: RefCounted = null
var _ganz: int = 0           # so viele Stuecke hat dieser Einsatz
var _zahl: int = 0           # davon geschafft
var _weg: int = 0            # weggeschwommen oder Ente erschreckt
var _auftrag_text: String = ""
var _hand: int = 0           # was Max gerade in der Hand hat (Nummer in WAHL)
var _hand_knoepfe: Array = []

# Ein runder Knopf an einer Stelle der Karte
func _marke(ort: Vector2, zeichen: String, nr: int = 0, art: int = 0) -> Button:
	var b := Button.new()
	b.text = zeichen
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(52, 52)
	b.size = Vector2(52, 52)
	b.add_theme_font_size_override("font_size", 24)
	for z in ["normal", "hover", "pressed"]:
		var k: StyleBoxFlat = map._rund_kasten(Color(1.0, 0.95, 0.75, 0.95) if z == "normal" else Color(1, 1, 1), Color(0.95, 0.72, 0.1))
		k.set_corner_radius_all(26)
		k.set_border_width_all(4)
		b.add_theme_stylebox_override(z, k)
	for f in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(f, Color(0.15, 0.1, 0.05))
	b.set_meta("nr", nr)
	b.set_meta("art", art)
	b.pressed.connect(func(): _getippt(b))
	map._karten_ebene.add_child(b)
	_marken.append([b, ort])
	return b

# Stellen auf der Karte, die Max antippt; die Karte schwenkt so, dass alle zu sehen sind
func _auf_karte(id: String, orte: Array, zeichen: Array, text: String, arten: Array = []) -> void:
	abbrechen()
	map._katalog_zu()
	map._close()
	_spiel = id
	_ganz = orte.size()
	_zahl = 0
	_auftrag_text = text
	for i in orte.size():
		_marke(orte[i], zeichen[i], i, int(arten[i]) if not arten.is_empty() else 0)
	_leiste = PanelContainer.new()
	_leiste.z_index = 60
	Ziehen.gemerkt.erase("spiel")   # jedes Spiel beginnt mit dem Fenster am gewohnten Platz, sonst verdeckt es das Feld
	_zurueck = _hinschwenken
	_leiste_zug = Ziehen.new(_leiste, "spiel")   # Fenster mit dem Finger wegschieben (Wunsch des Nutzers 26.12.2026)
	_leiste.add_theme_stylebox_override("panel", map._leisten_kasten(Color(0.13, 0.17, 0.15, 0.95), Color(0.95, 0.72, 0.1), 3))
	var spalte := VBoxContainer.new()
	spalte.add_theme_constant_override("separation", 6)
	_leiste.add_child(spalte)
	_leiste_text = Label.new()
	_leiste_text.add_theme_font_size_override("font_size", 16)
	spalte.add_child(_leiste_text)
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 10)
	spalte.add_child(r)
	_hand_knoepfe = []
	if WAHL.has(id):
		for i in 3:
			var nr: int = i
			var k := _knopf(r, WAHL[id][i][2], func(): _rate(nr))
			k.custom_minimum_size = Vector2(120, 46)
			_hand_knoepfe.append(k)
		_frage_marke = []
		_raetsel = {}
		_nimm(-1)
	if id == "baeume":
		for m in _marken:   # etwas kleiner, damit sie nicht uebereinander liegen
			var b: Button = m[0]
			b.add_theme_font_size_override("font_size", 19)
			b.custom_minimum_size = Vector2(42, 42)
			b.size = Vector2(42, 42)
	_zurueck_knopf(r)
	_knopf(r, "Aufhören" if ziel(id) > 0 else "Abbrechen", abbrechen)
	_lohn_text = _text(spalte, lohn_satz(id), 13, Color(1.0, 0.86, 0.45))
	_lohn_text.autowrap_mode = TextServer.AUTOWRAP_OFF
	map._area.add_child(_leiste)
	if map._toast != null:
		map._toast.visible = false   # eine alte Meldung wuerde Stellen verdecken
	_zaehlen()
	if not orte.is_empty():
		_hinschwenken()

var _frage_marke: Array = []   # Stelle, die Max gerade untersucht
var _raetsel: Dictionary = {}  # Nummer der Stelle -> ihr Hinweis (bleibt gleich)

func _untersuche(m: Array) -> void:
	_frage_marke = m
	for x in _marken:
		x[0].modulate.a = 1.0 if x == m else 0.5
	var nr: int = int(m[0].get_meta("nr"))
	if not _raetsel.has(nr):
		_raetsel[nr] = (HINWEISE[_spiel][int(m[0].get_meta("art"))] as Array).pick_random()
	_zaehlen("🔍 %s Was passt hierher?" % _raetsel[nr])

func _rate(nr: int) -> void:
	if _frage_marke.is_empty() or not is_instance_valid(_frage_marke[0]) or not _frage_marke in _marken:
		_zaehlen("Tipp zuerst auf ein Fragezeichen.")
		return
	var w: Array = WAHL[_spiel][nr]
	var m: Array = _frage_marke
	if int(m[0].get_meta("art")) != nr:
		_patzer(_spiel)
		_zaehlen("✖ %s passt hier nicht. %s\n🔍 %s" % [w[2], w[3], _raetsel[int(m[0].get_meta("nr"))]])
		return
	for x in _marken:
		x[0].modulate.a = 1.0
	_frage_marke = []
	_hand = nr
	if _spiel == "baeume":   # gepflanzt, bald hat er Durst
		m[0].text = "🌱"
		m[0].set_meta("ruht", Time.get_ticks_msec() + randi_range(RUHE_MS[0], RUHE_MS[1]))
		_zaehlen("✔ " + String(w[3]))
		return
	_stueck(m, "✔ " + String(w[3]))

func _nimm(nr: int) -> void:
	_hand = nr
	for i in _hand_knoepfe.size():
		for z in ["normal", "hover", "pressed"]:
			_hand_knoepfe[i].add_theme_stylebox_override(z, map._leisten_kasten(Color(0.22, 0.5, 0.28) if i == nr else Color(0.2, 0.23, 0.21), Color(1.0, 0.86, 0.45) if i == nr else Color(0.45, 0.5, 0.45), 3))

# Strassenbaeume: noch leere Stellen
func _leer(m: Array) -> bool:
	return not m[0].has_meta("bis") and not m[0].has_meta("ruht")

# Was ist als Naechstes zu tun?
func _baum_hinweis() -> String:
	if not _frage_marke.is_empty():   # das Raetsel bleibt stehen, bis es geloest ist
		return "🔍 %s Was passt hierher?" % _raetsel[int(_frage_marke[0].get_meta("nr"))]
	if _marken.any(func(m): return m[0].has_meta("bis")):
		return "💧 Durst! Tipp schnell auf die Tropfen."
	if _marken.any(_leer):
		return "Tipp auf ein Fragezeichen."
	return "🌱 Warte, bis wieder 💧 kommt."

func _zaehlen(satz: String = "") -> void:
	if _leiste == null or not is_instance_valid(_leiste):
		return
	if _spiel == "baeume":   # ein Satz bleibt kurz stehen, dann kommt wieder der naechste Schritt (_bewegen)
		_satz_bis = Time.get_ticks_msec() + 3500 if satz != "" else 0
	_leiste_text.text = "%d von %d · %s" % [_zahl, _ganz, satz if satz != "" else (_baum_hinweis() if _spiel == "baeume" else _auftrag_text)]
	_leiste.reset_size()

# Freier Teil der Karte: links neben Uhr und Tagesplan, unter den Knoepfen, ueber der Leiste
func _frei() -> Rect2:
	var vp: Vector2 = map.get_viewport().get_visible_rect().size
	return Rect2(20.0, 80.0, vp.x - 330.0, vp.y - map._hand_height() - 185.0)

func _hinschwenken(punkte: Array = []) -> void:
	if punkte.is_empty():
		punkte = _marken.map(func(m): return m[1])
	var r := Rect2(map._welt.iso(punkte[0]), Vector2.ZERO)
	for p in punkte:
		r = r.expand(map._welt.iso(p))
	var frei: Rect2 = _frei().grow(-26.0)
	var je: float = map._scale / map._zoom
	var z := 6.0
	while z > 1.5 and (r.size.x * je * z > frei.size.x or r.size.y * je * z > frei.size.y):
		z -= 0.25
	map._set_zoom(z)
	map._center_on(r.get_center())
	map._pan += frei.get_center() - map.get_viewport().get_visible_rect().size / 2.0
	map._layout()
	marken_lage()

# jedes Bild: Knoepfe bleiben an ihrer Stelle auf der Karte
func marken_lage() -> void:
	_orte_merken()
	_leben_auffrischen()
	_bagger_auffrischen()
	_bauten_auffrischen()
	_weiden_auffrischen()
	stadt.auffrischen()
	_platz_auffrischen()
	if _marken.is_empty() and _leiste == null:
		return
	if map._plan_mode:
		abbrechen()
		return
	_bewegen()
	for m in _marken:
		if is_instance_valid(m[0]):
			m[0].position = map._offset + map._welt.iso(m[1]) * map._scale - m[0].size / 2.0
	if _leiste != null and is_instance_valid(_leiste):
		_leiste.reset_size()   # umbrochener Text braucht erst seine Breite, sonst bleibt die Leiste riesig
		var f: Rect2 = _frei()
		_leiste.position = Vector2(maxf(8.0, f.get_center().x - _leiste.size.x / 2.0), minf(f.end.y + 14.0, map.get_viewport().get_visible_rect().size.y - map._hand_height() - _leiste.size.y - 6.0))
		if _wiese != null and is_instance_valid(_wiese) and _wiese.get("seitlich") == true:
			_leiste.position = Vector2(8.0, maxf(62.0, map.get_viewport().get_visible_rect().size.y - map._hand_height() - _leiste.size.y - 6.0))
		if _gross != null:
			_leiste.position = Vector2(20.0, 20.0)
		_leiste_zug.anwenden()

func _getippt(b: Button) -> void:
	var m: Array = []
	for x in _marken:
		if x[0] == b:
			m = x
	if m.is_empty():
		return
	if SPIELE.has(_spiel):
		var x: Array = _naechste(m)
		if _wiese != null and not (b.has_meta("von") and (b.get_meta("von") as Vector2).distance_to(map._pan) > 8.0):   # nicht beim Schieben
			_wiese.tippe(x[0].get_meta("feld"))
	elif _spiel == "wasser":
		_probe(b)
	elif _spiel in ["muell", "f0"]:
		_fang(_naechste(m))
	elif _spiel == "baeume":
		_baum_tipp(_naechste(m))
	elif WAHL.has(_spiel):
		_untersuche(_naechste(m))
	else:
		_stueck(m, "")

# Strassenbaum (Wunsch des Nutzers 28.12.2026: war zu einfach; seit 29.12.2026 Raetsel wie im Wald): Hinweis lesen, passende Art pflanzen, bei Durst giessen
func _baum_tipp(m: Array) -> void:
	var b: Button = m[0]
	if b.has_meta("ruht"):
		_zaehlen("🌱 Der Baum hat noch Wasser, warte auf 💧")
	elif b.has_meta("bis"):
		_stueck(m, "")   # ein offenes Raetsel bleibt stehen
	else:
		_untersuche(m)

func _durst(b: Button) -> void:
	b.text = "💧"
	b.set_meta("bis", Time.get_ticks_msec() + GIESSEN_MS)

# Ein Stueck ist geschafft: Knopf weg, zaehlen, am Ende den Einsatz abschliessen
func _stueck(m: Array, satz: String) -> void:
	var id: String = _spiel
	_marken.erase(m)
	m[0].queue_free()
	if id in ["baeume", "wald"]:
		_baum_setzen(m[1], id, int(m[0].get_meta("art")))
	_zahl += 1
	_plus(id)
	_zaehlen(satz)
	if _zahl >= _ganz:
		abbrechen()
		_einsatz_ende(id)

func _baum_setzen(ort: Vector2, id: String, art: int) -> void:
	if id == "wald":
		wald += 1
	else:
		baeume += 1
	map._welt.land_neu("baum_nadel" if id == "wald" and art == 1 else "baum_laub", Vector2i(ort.floor()), 1)
	if not _test.is_empty():
		_test_baeume.append(map._welt.land.back())

# Boden im Wald: nah am Wasser nass, sonst in Flecken trocken oder gut
func _boden_art(ort: Vector2) -> int:
	var k := Vector2i(ort.floor())
	for x in range(-2, 3):
		for y in range(-2, 3):
			if map._welt.boden.get(k + Vector2i(x, y), "gras") == "wasser":
				return 0
	return absi(hash(Vector2i(k.x / 2, k.y / 2))) % 3

# --- Fischen: Muell treibt den Fluss hinunter, dazwischen schwimmen Enten ---
const RUHE_MS := [8000, 20000]   # so lange reicht das Wasser nach dem Pflanzen
var _satz_bis: int = 0       # so lange bleibt ein Satz im Fenster stehen
const GIESSEN_MS := 15000     # so lange haelt ein frisch gepflanzter Baum ohne Wasser durch
const STRECKE := 12          # Reihen, die man vom Fluss sieht
# Wunsch des Nutzers 23.12.2026: viel mehr kleine Dinge. Gut die Haelfte liegt im Wasser fest, der Rest treibt vorbei.
const LIEGT := 0.55
const TREIBT_MAX := 10       # so viel Muell treibt gleichzeitig
const ENTEN := 4
const KLEINKRAM := ["☕", "🫙", "🧴", "📦", "🥾", "🔋", "👕", "🛍️", "📰", "🍾", "🎈", "🧂"]
var _reihen: Dictionary = {}
var _y0: int = 0
var _bild_zeit: int = 0

func _fischen_start(id: String, n: int) -> void:
	_reihen = _fluss_reihen()
	_y0 = _fluss_start(STRECKE)
	if _reihen.is_empty():
		map._show_toast("Hier ist gerade kein Fluss.")
		return
	_auf_karte(id, [], [], "Fisch den Müll heraus, aber lass die Enten in Ruhe")
	_ganz = n
	for i in ENTEN:
		_treibt(true, randf_range(0.0, STRECKE * 0.9))
	var fest: int = roundi(n * LIEGT)
	for i in fest:
		_liegt()
	for i in mini(TREIBT_MAX, n - fest):
		_treibt(false, randf_range(0.0, STRECKE * 0.7))
	_zaehlen()
	_hinschwenken([_fluss_punkt(0.0, 0.0), _fluss_punkt(0.0, 1.0), _fluss_punkt(STRECKE, 0.0), _fluss_punkt(STRECKE, 1.0)])

func _treibt(ente: bool, y: float) -> void:
	var b := _marke(Vector2.ZERO, "🦆" if ente else KLEINKRAM.pick_random())
	_klein(b)
	b.set_meta("ente", ente)
	b.set_meta("y", y)
	b.set_meta("quer", randf_range(0.15, 0.85))
	b.set_meta("tempo", randf_range(0.3, 0.6) if ente else randf_range(0.4, 0.9))
	_marken.back()[1] = _fluss_punkt(y, float(b.get_meta("quer")))

# Muell, der im Wasser festhaengt: moeglichst nicht auf einem anderen Stueck
func _liegt() -> void:
	var y := 0.0
	var quer := 0.5
	for versuch in 20:
		y = randf_range(0.0, STRECKE - 0.3)
		quer = randf_range(0.06, 0.94)
		var ort: Vector2 = _fluss_punkt(y, quer)
		if _marken.all(func(m): return (m[1] as Vector2).distance_to(ort) > 0.75):
			break
	var b := _marke(Vector2.ZERO, KLEINKRAM.pick_random())
	_klein(b)
	b.rotation = randf_range(-0.9, 0.9)
	b.set_meta("ente", false)
	b.set_meta("y", y)
	b.set_meta("quer", quer)
	b.set_meta("tempo", 0.0)
	_marken.back()[1] = _fluss_punkt(y, quer)

# Im Fluss liegt nur das kleine Bild, ohne gelben Knopf; antippen geht auch knapp daneben
func _klein(b: Button) -> void:
	for z in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(z, StyleBoxEmpty.new())
	b.add_theme_font_size_override("font_size", 19)
	b.custom_minimum_size = Vector2(42, 42)
	b.size = Vector2(42, 42)
	b.pivot_offset = Vector2(21, 21)

# Liegen Stuecke dicht beieinander, gilt das naechste am Finger
func _naechste(m: Array) -> Array:
	var maus: Vector2 = map._karten_ebene.get_local_mouse_position()
	var mitte := func(x): return x[0].position + x[0].size / 2.0
	if not Rect2(m[0].position, m[0].size).has_point(maus):
		return m
	for x in _marken:
		if mitte.call(x).distance_to(maus) < mitte.call(m).distance_to(maus):
			m = x
	return m

# Punkt auf dem Wasser, y Reihen nach dem Anfang der Strecke
func _fluss_punkt(y: float, quer: float) -> Vector2:
	var hier := func(r: int) -> float:
		var l: Array = _reihen.get(r, [])
		if l.is_empty():
			return NAN
		var xs: Array = l.map(func(k): return k.x)
		return lerpf(float(xs.min()), float(xs.max()) + 1.0, quer)
	var r0: int = _y0 + int(floor(y))
	var a: float = hier.call(r0)
	var b: float = hier.call(r0 + 1)
	if is_nan(a):
		a = b
	if is_nan(b):
		b = a
	return Vector2(lerpf(a, b, y - floor(y)), float(_y0) + y + 0.5)

func _fang(m: Array) -> void:
	if m[0].get_meta("ente"):
		_weg += 1
		_zaehlen("🦆 Quak! Die Ente ist erschrocken. Weggeschwommen: %d" % _weg)
		_patzer(_spiel)
		_marken.erase(m)
		m[0].queue_free()
		_treibt(true, 0.0)
		return
	_stueck(m, "")
	var muell: Array = _marken.filter(func(x): return not x[0].get_meta("ente"))
	if _spiel != "" and muell.size() < _ganz - _zahl and muell.filter(func(x): return float(x[0].get_meta("tempo")) > 0.0).size() < TREIBT_MAX:
		_treibt(false, 0.0)

# jedes Bild: Muell und Enten treiben weiter, ungegossene Baeume vertrocknen
func _bewegen() -> void:
	var jetzt: int = Time.get_ticks_msec()
	var dt: float = minf(0.1, (jetzt - _bild_zeit) / 1000.0)
	_bild_zeit = jetzt
	if _spiel in ["muell", "f0"]:
		for m in _marken:
			var y: float = float(m[0].get_meta("y")) + float(m[0].get_meta("tempo")) * dt
			if y >= STRECKE:   # unten hinaus, oben kommt Neues
				y = 0.0
				if not m[0].get_meta("ente"):
					_weg += 1
					_zaehlen("Weggeschwommen: %d" % _weg)
					_patzer(_spiel)
			m[0].set_meta("y", y)
			m[1] = _fluss_punkt(y, float(m[0].get_meta("quer")))
	elif _spiel == "baeume":
		for m in _marken:
			if m[0].has_meta("ruht") and jetzt >= int(m[0].get_meta("ruht")):
				m[0].remove_meta("ruht")
				_durst(m[0])
			if not m[0].has_meta("bis"):   # die untersuchte Stelle hell, die anderen blass
				m[0].modulate = Color(1, 1, 1, 1.0 if _frage_marke.is_empty() or m == _frage_marke else 0.5)
				continue
			var uebrig: float = (int(m[0].get_meta("bis")) - jetzt) / float(GIESSEN_MS)
			m[0].modulate = Color(1, 1, 1).lerp(Color(0.8, 0.5, 0.25), 1.0 - clampf(uebrig, 0.0, 1.0))
			if uebrig <= 0.0:
				m[0].remove_meta("bis")
				m[0].modulate = Color.WHITE
				m[0].text = "?"
				_weg += 1
				_zaehlen("🍂 Ein Baum ist vertrocknet, pflanz ihn neu. Fehler: %d" % _weg)
				_patzer(_spiel)
		if jetzt >= _satz_bis and _leiste != null and is_instance_valid(_leiste):
			var neu: String = "%d von %d · %s" % [_zahl, _ganz, _baum_hinweis()]
			if _leiste_text.text != neu:
				_zaehlen()

# --- Orte auf der Karte ---
# Der grosse Fluss (nicht Teiche): Reihe -> Kacheln. Das Wasser fliesst in Richtung groesser werdender Reihe.
func _fluss_reihen() -> Dictionary:
	var w = map._welt
	var offen: Dictionary = {}
	for k in w.boden:
		if w.boden[k] == "wasser":
			offen[k] = true
	var bestes: Array = []
	while not offen.is_empty():
		var stapel: Array = [offen.keys()[0]]
		offen.erase(stapel[0])
		var teil: Array = []
		while not stapel.is_empty():
			var k: Vector2i = stapel.pop_back()
			teil.append(k)
			for x in [-1, 0, 1]:
				for y in [-1, 0, 1]:
					var n := k + Vector2i(x, y)
					if offen.has(n):
						offen.erase(n)
						stapel.append(n)
		if teil.size() > bestes.size():
			bestes = teil
	var reihen: Dictionary = {}
	for k in bestes:
		if not reihen.has(k.y):
			reihen[k.y] = []
		reihen[k.y].append(k)
	return reihen

func _fluss_start(laenge: int) -> int:   # Reihe, ab der das Stueck Fluss beginnt, moeglichst nah an der Stadt
	var ys: Array = _fluss_reihen().keys()
	ys.sort()
	if ys.is_empty():
		return 0
	var von: int = maxi(int(ys[0]) + 1, -2)
	var bis: int = maxi(von, mini(int(ys.back()) - laenge - 1, map._welt.N - laenge + 2))
	return randi_range(von, bis)

# Stellen fuer das Flussprojekt: [Ort, Nummer in WAHL]
func fluss_orte(id: String, n: int) -> Array:
	var reihen: Dictionary = _fluss_reihen()
	var y0: int = _fluss_start(14)
	var rand: Array = []
	for y in range(y0, y0 + 14):
		for k in reihen.get(y, []):
			for d in [Vector2i(1, 0), Vector2i(-1, 0)]:
				if map._welt.boden.get(k + d, "gras") != "wasser" and not map._welt.strassen.has(k + d) and not map._welt.strassen.has(k):
					rand.append([Vector2(k) + Vector2(0.5, 0.5), Vector2(d)])
	rand.shuffle()
	# wie weit die Stelle vom Wasserrand weg liegt: am Ufer hinaus, sonst alles im Wasser
	var weit: Array = [0.0, 0.8, 1.7] if id == "f1" else [0.1, -0.5, -0.1]
	var res: Array = []
	for ab in [1.6, 1.2, 0.8, 0.0]:
		for e in rand:
			if res.size() >= n:
				return res
			var art: int = res.size() % 3
			var p: Vector2 = e[0] + e[1] * float(weit[art])
			if res.all(func(q): return q[0].distance_to(p) >= ab and q[0] != p):
				res.append([p, art])
	return res

# Freie Wiesenkacheln an einer Strasse, ganz in der Naehe voneinander
func baum_orte(n: int) -> Array:
	var zu: Dictionary = map._belegte_kacheln()
	_weiden_zu(zu)
	_platz_zu(zu)
	var w = map._welt
	var l: Array = []
	for s in w.strassen:
		if maxi(absi(int(s.x) - w.N / 2), absi(int(s.y) - w.N / 2)) > w.N / 2 + 6:
			continue
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var k: Vector2i = Vector2i(s) + d
			if not zu.has(k) and not (k in l) and not w.radwege.has(k) and w.flaeche_frei(k, 1):
				l.append(k)
	if l.is_empty():
		return []
	# Gut verteilt: Auf dem Bildschirm sollen die Knoepfe nicht uebereinander liegen. Je groesser der kleinste Abstand
	# im Verhaeltnis zum Ausschnitt, desto besser (_hinschwenken holt den Ausschnitt genau ins Bild).
	var platz_: Vector2 = _frei().size - Vector2(94, 94)
	var ganz_: Vector2 = platz_ / (map._scale / map._zoom * 1.5)   # mehr passt nicht ins Bild (kleinster Zoom in _hinschwenken)
	var beste: Array = []
	var beste_note := 0.0
	for weite in [8.0, 12.0, 18.0, 30.0]:   # 20 Baeume brauchen mehr Platz
		for versuch in 14:
			var mitte: Vector2 = w.iso(Vector2(l[randi() % l.size()]))
			var halb: Vector2 = (Vector2(platz_.x / platz_.y, 1.0) * weite * 40.0).min(ganz_ / 2.0)
			var nah: Array = l.map(func(k): return Vector2(k) + Vector2(0.5, 0.5)).filter(func(p): return Rect2(mitte - halb, halb * 2.0).has_point(w.iso(p)))
			if nah.size() < n:
				continue
			# immer den Platz nehmen, der von allen schon gewaehlten am weitesten weg ist
			var res: Array = [nah.pick_random()]
			var ab: Array = nah.map(func(p): return w.iso(p).distance_to(w.iso(res[0])))
			var kleinster := INF
			while res.size() < n:
				var i: int = ab.find(ab.max())
				kleinster = minf(kleinster, ab[i])
				res.append(nah[i])
				for j in nah.size():
					ab[j] = minf(ab[j], w.iso(nah[j]).distance_to(w.iso(nah[i])))
			var r := Rect2(w.iso(res[0]), Vector2.ZERO)
			for p in res:
				r = r.expand(w.iso(p))
			var note: float = kleinster * minf(platz_.x / maxf(1.0, r.size.x), platz_.y / maxf(1.0, r.size.y))
			if r.size.x > ganz_.x or r.size.y > ganz_.y:   # nur, wenn sonst nichts geht
				note *= 0.01
			if note > beste_note and res.all(func(p): return res.all(func(q): return p == q or p.distance_to(q) >= 1.4)):
				beste_note = note
				beste = res
	return beste

# --- Wasser pruefen: sieben Messpunkte, nur drei Proben. Ist eine Probe trueb, liegt die Stelle davor, sonst dahinter ---
const PUNKTE := 7
const PROBEN := 3
var _dreck_ab: int = 0       # ab diesem Messpunkt (0..7) ist das Wasser trueb, 7 = erst dahinter
var _proben: Dictionary = {}

func _wasser_start() -> void:
	var reihen: Dictionary = _fluss_reihen()
	var y0: int = _fluss_start(PUNKTE * 3)
	var orte: Array = []
	for i in PUNKTE:
		var r: Array = reihen.get(y0 + i * 3, [])
		if r.is_empty():
			map._show_toast("Hier ist gerade kein Fluss zum Prüfen.")
			return
		r.sort_custom(func(a, b): return a.x < b.x)
		orte.append(Vector2(r[r.size() / 2]) + Vector2(0.5, 0.5))
	_dreck_ab = randi() % (PUNKTE + 1)
	_proben = {}
	_auf_karte("wasser", orte, range(1, PUNKTE + 1).map(func(i): return str(i)), "Proben. Der Fluss fließt von 1 nach %d, nach dem Dreck ist er trüb" % PUNKTE)
	_ganz = PROBEN
	_zaehlen()

func _probe(b: Button) -> void:
	var nr: int = int(b.get_meta("nr"))
	if _proben.has(nr) or _proben.size() >= PROBEN:
		return
	_proben[nr] = true
	_zahl = _proben.size()
	b.text = "🌫" if nr >= _dreck_ab else "💧"
	_zaehlen("Punkt %d ist %s" % [nr + 1, "🌫 trüb: Der Dreck kommt weiter oben hinein" if nr >= _dreck_ab else "💧 klar: Der Dreck kommt erst danach"])
	if _zahl == PROBEN:
		await map.get_tree().create_timer(1.6).timeout
		if _spiel == "wasser":
			_wasser_frage()

func _wasser_frage() -> void:
	var v := _neues_fenster("🧪 Wo läuft der Dreck in den Fluss?", 600.0)
	var x: Button = v.get_child(0).get_child(1)
	x.pressed.connect(abbrechen)
	var nrn: Array = _proben.keys()
	nrn.sort()
	_text(v, "Deine Proben: " + " · ".join(nrn.map(func(i): return "Punkt %d %s" % [i + 1, "🌫 trüb" if i >= _dreck_ab else "💧 klar"])), 16)
	var wahl: Array = ["vor Punkt 1"]
	for i in range(1, PUNKTE):
		wahl.append("zwischen %d und %d" % [i, i + 1])
	wahl.append("nach Punkt %d" % PUNKTE)
	var gitter := GridContainer.new()
	gitter.columns = 2
	v.add_child(gitter)
	for i in wahl.size():
		var nr: int = i
		var k := _knopf(gitter, wahl[i], func():
			schliesse()
			abbrechen()
			if nr == _dreck_ab:
				_erledigt("wasser", "Richtig, dort kommt der Dreck her! ")
			else:
				_daneben("wasser", "🧪 Leider falsch, es war %s. Tipp: Nimm die erste Probe in der Mitte. Der Auftrag hängt noch am Brett." % wahl[_dreck_ab]))
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL

# Nicht geschafft: der Auftrag bleibt
func _daneben(id: String, text: String) -> void:
	if id == "wasser":
		_patzer(id)
	map._show_toast(text)
	auffrischen()

# --- Weidezaun: direkt auf der Karte, Regeln und Zeichnen in Weidezaun.gd ---
var _wiese: Node2D = null

func _zaun_start() -> void:
	var z: Node2D = Zaun.new()
	z.welt = map._welt
	var besetzt: Dictionary = map._belegte_kacheln()
	_weiden_zu(besetzt)
	_platz_zu(besetzt)
	if not z.neu(besetzt, int(runden.get("zaun", 0)) > 0):   # beim ersten Mal zwei Stueck Holz uebrig
		z.free()
		map._show_toast("Gerade ist keine Wiese frei. Verschieb etwas in „Stadt planen“, dann passt es wieder.")
		return
	_auf_karte("zaun", [], [], "")
	_gross_karte = z
	var g: Vector2i = GROSS["zaun"]
	z = Zaun.new()
	z.welt = map._welt
	z.neu_gross(g.x, g.y, int(runden.get("zaun", 0)) > 0)
	_gross_flaeche(z, Vector2(g) / 2.0, g, Vector2(_gross_karte.k0) + Vector2(_gross_karte.spalten, _gross_karte.reihen) / 2.0, func(p: Vector2):
		var q: Vector2 = p - z._punkt(Vector2.ZERO)
		var x: float = q.x / 128.0 + q.y / 64.0
		var e := Vector2i(roundi(x), roundi(q.y / 32.0 - x))
		if Rect2i(Vector2i.ZERO, g + Vector2i.ONE).has_point(e):
			z.tippe(e))
	var r: HBoxContainer = _leiste.get_child(0).get_child(1)
	var vor := _knopf(r, "↩ Zurück", z.zurueck)
	var neu_b := _knopf(r, "Neu anfangen", z.von_vorn)
	r.move_child(vor, 0)
	r.move_child(neu_b, 1)
	_leiste_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_leiste_text.custom_minimum_size = Vector2(_gross_text("zaun"), 44)
	_leiste_text.add_theme_font_size_override("font_size", 14)
	var fluss := HFlowContainer.new()   # schmale Leiste am Handy: Knoepfe brechen um
	fluss.add_theme_constant_override("h_separation", 8)
	r.get_parent().add_child(fluss)
	r.get_parent().move_child(fluss, 1)
	for c in r.get_children():
		c.reparent(fluss)
	r.visible = false
	z.melde = func(t: String):
		if _leiste == null or not is_instance_valid(_leiste):
			return
		var satz: String = t if t != "" else ("Tipp auf einen weißen Punkt für den ersten Pfosten." if z.punkte.is_empty() else "Tipp auf die nächste Ecke. Beim gelben Kreis geht der Zaun zu.")
		_leiste_text.text = "🪵 %d von %d Stück · %s" % [z.holz_rest(), z.holz, satz]
		_leiste.reset_size()
	var spalte: VBoxContainer = _leiste.get_child(0)
	spalte.move_child(_legende(spalte, [[Color(1, 1, 1), "Punkt: Platz für einen Pfosten"], [Color(1.0, 0.86, 0.3), "Gelb: Rand der Wiese und Start des Zauns"]], _leiste_text.custom_minimum_size.x), 1)
	z.fertig = _zaun_fertig
	z.fehler = _patzer.bind("zaun")
	z.melde.call("")

func _zaun_fertig() -> void:
	_gross_karte.vorbild()
	var w: Dictionary = _gross_karte.weide
	if not await _gross_zu():
		return
	abbrechen()
	runden["zaun"] = int(runden.get("zaun", 0)) + 1
	weiden.append(w)
	if weiden.size() > WEIDEN_MAX:
		weiden.pop_front()
	_weiden_neu()
	_schrumpfen(_weiden_bild.back())
	_erledigt("zaun")

# Alter Stand: nur die Ecke einer 5 x 4 grossen Weide
func _weide_laden(d) -> Dictionary:
	if d is Dictionary:
		return d.duplicate(true)
	var x := int(d[0])
	var y := int(d[1])
	var ecken: Array = []
	var gras: Array = []
	for i in 5:
		ecken.append([x + i, y])
		for j in 4:
			gras.append([x + i, y + j])
	for j in 4:
		ecken.append([x + 5, y + j])
	for i in 5:
		ecken.append([x + 5 - i, y + 4])
	for j in 5:
		ecken.append([x, y + 4 - j])
	return {"g": gras, "p": ecken, "s": [], "t": [x + 2, y]}

func _weiden_zu(besetzt: Dictionary) -> void:
	for id in bauten:
		var n = _bauten_bild.get(id)
		if n != null and is_instance_valid(n):
			for k in n.kacheln():
				besetzt[k] = true
	for w in weiden:
		for k in Orte.weide_kacheln(w):
			besetzt[k] = true

func _platz_zu(besetzt: Dictionary) -> void:
	if platz.has("k"):
		for k in Orte.platz_kacheln(Vector2i(int(platz["k"][0]), int(platz["k"][1])), KartePlatz.BREIT, KartePlatz.TIEF):
			besetzt[k] = true

# --- Lieblingsplatz: direkt auf der Karte, Regeln und Zeichnen in Lieblingsplatz.gd ---
var _platz_knoepfe: Dictionary = {}

func _platz_start() -> void:
	var k = Vector2i(int(platz["k"][0]), int(platz["k"][1])) if platz.has("k") else null
	if k == null or not _platz_frei(k) or not _draussen(k):   # sonst an derselben Stelle neu
		k = _platz_ort()
	if k == null:
		map._show_toast("Gerade ist keine Wiese frei. Verschieb etwas in „Stadt planen“, dann passt es wieder.")
		return
	_auf_karte("platz", [], [], "")
	_platz_weg()
	var z: Node2D = KartePlatz.new()
	z.welt = map._welt
	z.kachel = k
	var g: Vector2i = GROSS["platz"]
	_gross_flaeche(z, Vector2(k) + Vector2(g) / 2.0, g, Vector2(k) + Vector2(g) / 2.0, func(p: Vector2):
		var q: Vector2 = p - z._punkt(Vector2.ZERO)
		var x: float = q.x / 128.0 + q.y / 64.0
		var e := Vector2i(floori(x), floori(q.y / 32.0 - x))
		if Rect2i(Vector2i.ZERO, g).has_point(e):
			z.tippe(e))
	var spalte: VBoxContainer = _leiste.get_child(0)
	var wahl := HFlowContainer.new()   # drei Knoepfe nebeneinander, wie bei den anderen Spielen
	wahl.add_theme_constant_override("h_separation", 6)
	wahl.add_theme_constant_override("v_separation", 6)
	wahl.custom_minimum_size = Vector2(396.0, 0)
	spalte.add_child(wahl)
	spalte.move_child(wahl, 1)
	_platz_knoepfe = {}
	for art in z.DINGE:
		var a: String = art
		_platz_knoepfe[a] = _knopf(wahl, "", func():
			z.hand = a
			z.melde.call(""))
		_platz_knoepfe[a].icon = z.BODEN[a] if z.BODEN.has(a) else load("res://assets/landschaft/%s.png" % z.DINGE[a][3])
		_platz_knoepfe[a].add_theme_constant_override("icon_max_width", 26)
		_platz_knoepfe[a].add_theme_font_size_override("font_size", 12)
		_platz_knoepfe[a].custom_minimum_size = Vector2(127, 40)
	var r: HBoxContainer = spalte.get_child(2)
	var neu_b := _knopf(r, "Neu anfangen", z.leeren)
	var ok := _gruen(_knopf(r, "✔ Fertig", z.pruefen))
	ok.custom_minimum_size = Vector2(150, 46)
	r.move_child(neu_b, 0)
	r.move_child(ok, 1)
	_leiste_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_leiste_text.custom_minimum_size = Vector2(396.0, 44)
	_leiste_text.add_theme_font_size_override("font_size", 14)
	z.melde = func(t: String):
		if _leiste == null or not is_instance_valid(_leiste):
			return
		_leiste_text.text = t if t != "" else "Die Stadt gibt dir %d €. Stell alles auf und füll jedes leere Feld mit Wiese oder Weg. Nochmal antippen nimmt weg, Doppeltipp dreht." % z.geld
		for a in _platz_knoepfe:
			var n: int = z.anzahl(a)
			_platz_knoepfe[a].text = "%s %s\n%d € · %d/%d" % ["✔" if n >= int(z.DINGE[a][1]) and (a != "wiese" or z.leere_felder() == 0) else "", z.DINGE[a][0], int(z.preis[a]), n, n + z.leere_felder() if a == "wiese" else maxi(n, int(z.DINGE[a][1]))]
			for st in ["normal", "hover", "pressed"]:
				_platz_knoepfe[a].add_theme_stylebox_override(st, map._leisten_kasten(Color(0.22, 0.5, 0.28) if a == z.hand else Color(0.2, 0.23, 0.21), Color(1.0, 0.86, 0.45) if a == z.hand else Color(0.45, 0.5, 0.45), 3))
		_leiste.reset_size()
	spalte.move_child(_legende(spalte, [[z.ERDE, "Braun: noch leer"], [Color(0.45, 0.68, 0.3), "Grün: Wiese"], [Color(1.0, 0.86, 0.45), "Gelber Rand: das stellst du gerade hin"]], _leiste_text.custom_minimum_size.x), 1)
	z.frage = func(): _platz_frage(z, spalte, wahl, r)
	z.fehler = _patzer.bind("platz")
	z.neu()

# Alles steht: Wie viel Geld bleibt uebrig? Falsch: noch einmal rechnen.
func _platz_frage(z, spalte: VBoxContainer, wahl: Control, r: Control) -> void:
	wahl.visible = false
	r.visible = false
	var teile: Array = []
	for a in z.DINGE:
		if z.anzahl(a) > 0:
			teile.append("%d × %s zu %d\u00a0€" % [z.anzahl(a), z.DINGE[a][0], int(z.preis[a])])
	var aufgabe: String = "Schön! Jetzt die Rechnung: %s. Du hattest %d €. Wie viel bleibt übrig?" % [", ".join(teile), z.geld]
	_leiste_text.text = aufgabe
	var rest: int = z.geld - z.kosten()
	var wahlen: Array = [rest]
	var daneben: Array = [5, -5, 10, -10, 15, 20]
	daneben.shuffle()
	for d in daneben:
		if wahlen.size() < 4 and rest + d >= 0:
			wahlen.append(rest + d)
	wahlen.shuffle()
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 10)
	reihe.alignment = BoxContainer.ALIGNMENT_CENTER
	spalte.add_child(reihe)
	for w in wahlen:
		var zahl: int = w
		var b := _knopf(reihe, "%d €" % zahl, Callable())
		b.custom_minimum_size = Vector2(91, 50)
		b.pressed.connect(func():
			if zahl == rest:
				_platz_fertig()
				return
			b.disabled = true
			_patzer("platz")
			_leiste_text.text = "Nicht ganz. Rechne noch einmal: " + aufgabe.get_slice("Rechnung: ", 1)
			_leiste.reset_size())
	_leiste.reset_size()

func _platz_weg() -> void:
	if _platz_bild != null and is_instance_valid(_platz_bild):
		_platz_bild.queue_free()
	_platz_bild = null
	_platz_zeit = 0

func _platz_fertig() -> void:
	platz = _wiese.speichern()
	if not await _gross_zu():
		return
	abbrechen()
	runden["platz"] = int(runden.get("platz", 0)) + 1
	_platz_weg()
	_platz_auffrischen()
	if _platz_bild != null:
		_schrumpfen(_platz_bild)
	_erledigt("platz")

# fertig: sichtbar auf den Massstab der Stadt schrumpfen
func _schrumpfen(n: Node2D) -> void:
	var ziel_mass: Vector2 = n.scale
	n.scale = Vector2.ONE
	n.create_tween().tween_property(n, "scale", ziel_mass, 1.2).set_delay(0.5).set_trans(Tween.TRANS_SINE)

func _platz_frei(k: Vector2i) -> bool:
	var zu: Dictionary = map._belegte_kacheln()
	_weiden_zu(zu)
	return _flaeche_leer(k, zu)

# Freie Wiese fuer den Platz, moeglichst nah an der Stadt (nicht auf einer Weide)
func _platz_ort():
	var w = map._welt
	var mitte := Vector2(w.N, w.N) / 2.0
	var zu: Dictionary = map._belegte_kacheln()
	_weiden_zu(zu)
	for draussen in [true, false]:   # jenseits der letzten Strasse, sonst in der Stadt
		var best = null
		var weit := 1e9
		var f: Rect2i = w.SPIELFELD
		for x in range(f.position.x, f.end.x - KartePlatz.BREIT + 1):
			for y in range(f.position.y, f.end.y - KartePlatz.TIEF + 1):
				var k := Vector2i(x, y)
				var d: float = Vector2(k).distance_to(mitte)
				if d < weit and _flaeche_leer(k, zu) and (not draussen or _draussen(k)):
					best = k
					weit = d
		if best != null:
			return best
	return null

func _draussen(k: Vector2i) -> bool:
	return KartePlatz.Spiel.aussen(map._welt, k, KartePlatz.BREIT, KartePlatz.TIEF)

func _flaeche_leer(k: Vector2i, zu: Dictionary) -> bool:
	for x in KartePlatz.BREIT:
		for y in KartePlatz.TIEF:
			if zu.has(k + Vector2i(x, y)):
				return false
	return map._welt.flaeche_frei(k, KartePlatz.BREIT, KartePlatz.TIEF)

# Jede Sekunde: Bilder der fertigen Orte zeigen und ihre Kacheln der Karte sagen, damit kein automatischer Weg
# (Zufahrt, wachsende Stadt, Busbahnhof) darueber fuehrt. Frueher sprangen sie dann still weg (Nutzer, 29.12.2026).
var _orte_zeit: int = 0

func _orte_merken() -> void:
	if orte.zieht != "" or Time.get_ticks_msec() < _orte_zeit:
		return
	if map._welt == null or map._welt._ebene == null or map._welt.boden.is_empty():
		return
	_orte_zeit = Time.get_ticks_msec() + 1000
	if _weiden_bild.size() != weiden.size():
		_weiden_neu()
	for id in bauten:
		if _spiel != id and (not _bauten_bild.has(id) or not is_instance_valid(_bauten_bild[id])):
			_bild_neu(id)
	if _spiel != "platz":
		_platz_zeigen()
	var zu := {}
	for o in orte.alle():
		for k in orte.kacheln(o):
			zu[k] = true
	var w = map._welt
	var kern: Dictionary = orte.kern()
	if kern != w.orte_kern:
		w.orte_kern = kern
		if not w.wege.is_empty() or not w.radwege.is_empty():
			w.queue_redraw()
	if zu == w.orte_zu:
		return
	w.orte_zu = zu
	w.setze_randbaeume(map._year())
	var vorher: Array = [w.zufahrten.duplicate(true), w.stiche.duplicate(true)]
	w._rechne_zufahrten()
	if vorher != [w.zufahrten, w.stiche]:
		w.queue_redraw()

func _platz_zeigen() -> void:
	if platz.is_empty() or _platz_bild != null and is_instance_valid(_platz_bild):
		return
	_platz_bild = KartePlatz.new()
	_platz_bild.welt = map._welt
	_platz_bild.zeige(platz)
	map._welt._ebene.add_child(_platz_bild)

# Alle paar Sekunden: Wurde dort gebaut, zieht der Platz ein Stueck weiter. Strassen rundherum stoeren ihn nicht.
func _platz_auffrischen() -> void:
	if orte.zieht != "" or platz.is_empty() or _spiel == "platz" or Time.get_ticks_msec() < _platz_zeit:
		return
	if map._welt == null or map._welt._ebene == null or map._welt.boden.is_empty():
		return
	_platz_zeit = Time.get_ticks_msec() + 4000
	_platz_zeigen()
	if map._plan_mode:
		return
	var k := Vector2i(int(platz["k"][0]), int(platz["k"][1]))
	var zu: Dictionary = map._belegte_kacheln()
	_weiden_zu(zu)
	var passt: bool = Orte.platz_kacheln(k, KartePlatz.BREIT, KartePlatz.TIEF).all(func(t): return not zu.has(t) and map._welt.flaeche_frei(t, 1))
	if not passt:
		orte.ausweichen("platz")

# Alle paar Sekunden: Wurde auf einer Weide gebaut, ziehen die Kuehe fort
func _weiden_auffrischen() -> void:
	if orte.zieht != "" or weiden.is_empty() or Time.get_ticks_msec() < _weiden_zeit:
		return
	if map._welt == null or map._welt._ebene == null or map._welt.boden.is_empty():
		return
	_weiden_zeit = Time.get_ticks_msec() + 4000
	var zu: Dictionary = map._belegte_kacheln()
	var frei := func(w): return Orte.weide_kacheln(w).all(func(k): return not zu.has(k) and map._welt.flaeche_frei(k, 1))
	if _weiden_bild.size() != weiden.size():
		_weiden_neu()
	if map._plan_mode:
		return
	for i in weiden.size():
		if not frei.call(weiden[i]):
			orte.ausweichen("weide:%d" % i)

func _weiden_neu() -> void:
	for n in _weiden_bild:
		if is_instance_valid(n):
			n.queue_free()
	_weiden_bild = []
	for w in weiden:
		var n: Node2D = Zaun.new()
		n.welt = map._welt
		n.zeige(w)
		map._welt._ebene.add_child(n)
		_weiden_bild.append(n)

# --- Karten-Spiele: Regeln und Zeichnen in scripts/spiele, hier nur Marken, Leiste und Belohnung ---
var _spiel_leiste: VBoxContainer = null

func _spiel_start(id: String) -> void:
	if GROSS.has(id):
		_gross_start(id)
		return
	var z: Node2D = SPIELE[id].new()
	z.welt = map._welt
	if id == "angeln":
		z.klar = _wasser_wert() if _test.is_empty() else 100.0
		z.projekt = schritt if _test.is_empty() else FLUSS.size()
	var zu: Dictionary = map._belegte_kacheln()
	_weiden_zu(zu)
	_platz_zu(zu)
	if bauten.has(id):   # neu gebaut: der alte Ort darf wieder genommen werden
		var alt = _bauten_bild.get(id)
		if alt != null and is_instance_valid(alt):
			for k in alt.kacheln():
				zu.erase(k)
	if not z.suche(zu):
		z.free()
		map._show_toast("Gerade ist kein passender Platz frei.")
		return
	_auf_karte(id, [], [], "")
	_weg_mit_bild(id)
	_wiese = z
	map._welt._ebene.add_child(z)
	var felder: Dictionary = z.felder()
	for key in felder:
		var b := _marke(Vector2(felder[key]) + Vector2(0.5, 0.5), "")
		_klein(b)
		b.set_meta("feld", key)
		b.button_down.connect(func(): b.set_meta("von", map._pan))
	_leiste_fuer(id, z)
	z.fertig = func(): _spiel_fertig(id, z)
	z.oeffnen()
	_auf_feld(z, felder.values().map(func(k): return Vector2(k) + Vector2(0.5, 0.5)))

# Leiste fuer ein Karten-Spiel herrichten
func _leiste_fuer(id: String, z) -> void:
	var spalte: VBoxContainer = _leiste.get_child(0)
	spalte.get_child(1).queue_free()
	_leiste_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_leiste_text.custom_minimum_size = Vector2(_gross_text(id) if z.seitlich else minf(700.0, map.get_viewport().get_visible_rect().size.x - 80.0), 44)
	if z.seitlich:
		_leiste_text.add_theme_font_size_override("font_size", 14)
	_spiel_leiste = VBoxContainer.new()
	_spiel_leiste.add_theme_constant_override("separation", 6)
	spalte.add_child(_spiel_leiste)
	z.melde = func(): _spiel_zeigen(z)
	z.fehler = _patzer.bind(id)

# Karte auf das Spielfeld, ueber der Leiste. Erst einen Moment warten: Vorher stimmt die Hoehe der Leiste nicht.
func _auf_feld(z, ecken: Array) -> void:
	_zurueck = _auf_feld.bind(z, ecken)
	for i in 2:
		await map.get_tree().process_frame
		if _wiese != z or _leiste == null or not is_instance_valid(_leiste):
			return
		_leiste.reset_size()
	_hinschwenken(ecken)
	var kante: float = map._welt.iso(Vector2(1, 0)).distance_to(map._welt.iso(Vector2.ZERO)) * map._scale / map._zoom
	map._set_zoom(maxf(map._zoom, 32.0 / kante))
	map._center_on(map._welt.iso(z.blick()))
	var vp: Vector2 = map.get_viewport().get_visible_rect().size
	var unten: float = vp.y - map._hand_height() - minf(_leiste.size.y, vp.y * 0.45) - 14.0
	if z.seitlich:   # Fenster links, Wiese rechts daneben (Wunsch: nichts verdecken)
		unten = vp.y - map._hand_height()
		map._pan.x += (8.0 + _leiste.size.x + vp.x - 285.0) / 2.0 - vp.x / 2.0
	else:
		map._pan.x += _frei().get_center().x - vp.x / 2.0
	map._pan.y += (80.0 + unten) / 2.0 - vp.y / 2.0
	map._layout()
	marken_lage()

# Leiste: Satz, Auswahl, Knoepfe
func _spiel_zeigen(z) -> void:
	if _leiste == null or not is_instance_valid(_leiste):
		return
	var oben: String = z.kopf() if z.has_method("kopf") else ""
	_leiste_text.text = oben + ("\n" if oben != "" and z.text != "" else "") + z.text
	for c in _spiel_leiste.get_children():
		_spiel_leiste.remove_child(c)
		c.queue_free()
	_legende(_spiel_leiste, z.farben(), _leiste_text.custom_minimum_size.x)
	if z.has_method("bau_leiste"):   # eigene Bilder und Knoepfe des Spiels
		z.bau_leiste(_spiel_leiste, _knopf)
	var wahl: Array = z.wahl()
	if not wahl.is_empty():
		var g := HFlowContainer.new()
		g.add_theme_constant_override("h_separation", 6)
		g.add_theme_constant_override("v_separation", 6)
		g.custom_minimum_size = Vector2(_leiste_text.custom_minimum_size.x, 0)
		_spiel_leiste.add_child(g)
		for w in wahl:
			var key: String = w[0]
			var b := _knopf(g, w[1], func(): z.waehle(key))
			b.custom_minimum_size = Vector2(104, 44)
			b.add_theme_font_size_override("font_size", 13)
			if z.seitlich:   # Bild der Pflanze auf dem Knopf
				b.icon = z.textur(key)
				b.add_theme_constant_override("icon_max_width", 28)
				b.add_theme_font_size_override("font_size", 12)
				b.custom_minimum_size = Vector2(127, 40)
			for st in ["normal", "hover", "pressed"]:
				b.add_theme_stylebox_override(st, map._leisten_kasten(Color(0.22, 0.5, 0.28) if key == z.hand else Color(0.2, 0.23, 0.21), Color(1.0, 0.86, 0.45) if key == z.hand else Color(0.45, 0.5, 0.45), 2))
	var r := HFlowContainer.new()
	r.add_theme_constant_override("h_separation", 10)
	r.custom_minimum_size = Vector2(_leiste_text.custom_minimum_size.x, 0)
	_spiel_leiste.add_child(r)
	for a in z.aktionen():
		var b := _knopf(r, a[0], a[1])
		if a[2]:
			_gruen(b)
	_zurueck_knopf(r)
	_knopf(r, "Abbrechen", abbrechen)
	_leiste.reset_size()

# Hat Max die Karte verschoben, fuehrt der Knopf wieder zum Spiel (Wunsch des Nutzers 27.12.2026)
var _zurueck: Callable

func _zurueck_knopf(r: Control) -> void:
	if GROSS.has(_spiel):
		return   # das Fenster laesst sich nicht verschieben
	_knopf(r, "🔍 Zum Spielfeld", func():
		Ziehen.gemerkt.erase("spiel")
		_zurueck.call())

# --- Grosses Spielfeld im eigenen Fenster (Wunsch des Nutzers 29.12.2026, alle Spiele mit Kaestchen) ---
# Auf der Karte liegt der kleine Ort, das Fenster waechst von dort auf, hat mehr Kaestchen und zieht sich am Ende
# wieder auf den kleinen Ort zusammen. Spiel -> [Kacheln breit, tief]. Der Lieblingsplatz behaelt seine Kaestchen, damit
# genau der Platz auf der Karte steht, den Max gebaut hat. Angeln und die Arbeiten am Fluss brauchen den echten Fluss.
const GROSS := {
	"schatz": Vector2i(10, 9), "koppel": Vector2i(12, 9), "huehner": Vector2i(10, 8), "bienen": Vector2i(9, 7),
	"kroeten": Vector2i(14, 6), "deich": Vector2i(8, 14), "zaun": Vector2i(12, 10), "platz": Vector2i(6, 5),
}
var _gross: Control = null
var _gross_karte: Node2D = null   # der kleine Ort, noch unsichtbar

func _gross_start(id: String) -> void:
	var karte: Node2D = SPIELE[id].new()   # sucht nur den Platz auf der Karte
	karte.welt = map._welt
	var zu: Dictionary = map._belegte_kacheln()
	_weiden_zu(zu)
	_platz_zu(zu)
	if bauten.has(id) and _bauten_bild.has(id) and is_instance_valid(_bauten_bild[id]):
		for k in _bauten_bild[id].kacheln():
			zu.erase(k)
	var ort: Vector2 = Vector2(map._welt.N, map._welt.N) / 2.0
	if karte.suche(zu):
		ort = karte.mitte()
	else:   # kein Platz auf der Karte: gespielt wird trotzdem, nur bleibt nichts stehen
		karte.free()
		karte = null
	_auf_karte(id, [], [], "")
	_gross_karte = karte
	var z: Node2D = SPIELE[id].new()
	z.welt = map._welt
	z.gross = true
	z.seitlich = true
	z.breit = GROSS[id].x
	z.tief = GROSS[id].y
	z.kachel = Vector2i.ZERO
	_leiste_fuer(id, z)
	z.fertig = func(): _gross_fertig(id, z)
	_gross_flaeche(z, z.mitte(), GROSS[id], ort, func(p: Vector2):
		var k: Vector2i = z.kachel_bei(p)
		if z.felder().has(k):
			z.tippe(k))
	z.oeffnen()

# Hintergrund, Spielfeld rechts neben der Leiste. mitte = Mitte des Felds in Kacheln, g = seine Groesse, ort = Mitte des
# kleinen Orts auf der Karte, tipp bekommt den Punkt im Spielfeld
func _gross_flaeche(z: Node2D, mitte: Vector2, g: Vector2i, ort: Vector2, tipp: Callable) -> void:
	_wiese = z
	_zurueck = func(): pass
	map._center_on(map._welt.iso(ort))
	map._layout()
	var vp: Vector2 = map.get_viewport().get_visible_rect().size
	_gross = Control.new()
	_gross.size = vp
	_gross.z_index = 100
	_gross.mouse_filter = Control.MOUSE_FILTER_STOP
	_gross.pivot_offset = vp / 2.0   # dort liegt jetzt der kleine Ort
	var feld := Panel.new()
	feld.position = Vector2(8, 8)
	feld.size = vp - Vector2(16, 16)
	feld.add_theme_stylebox_override("panel", map._leisten_kasten(Color(0.2, 0.3, 0.2), Color(0.55, 0.78, 0.45), 3))
	feld.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gross.add_child(feld)
	var halter := Node2D.new()
	if _lohn_text != null and is_instance_valid(_lohn_text):   # sonst macht diese Zeile die Leiste breit
		_lohn_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_lohn_text.custom_minimum_size.x = _gross_text(_spiel)
	_gross_halter = halter
	_gross_feld = [mitte, g]
	_gross_mass = 0.0
	_gross_passen()
	_leiste.resized.connect(_gross_passen, CONNECT_DEFERRED)
	_gross.add_child(halter)
	halter.add_child(z)
	_gross.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and is_instance_valid(z):
			tipp.call(z.get_local_mouse_position()))
	map._area.add_child(_gross)
	_leiste.z_index = 101
	_leiste.move_to_front()
	_gross.scale = Vector2(0.12, 0.12)   # waechst aus dem kleinen Ort heraus
	_gross.modulate.a = 0.0
	var t := _gross.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(_gross, "scale", Vector2.ONE, 0.45)
	t.tween_property(_gross, "modulate:a", 1.0, 0.25)

var _gross_halter: Node2D = null

# Breite des Textes in der Leiste: am Handy schmal, damit das Feld gross wird (viele Knoepfe brauchen mehr Platz)
func _gross_text(id: String) -> float:
	var vp: Vector2 = map.get_viewport().get_visible_rect().size
	return 270.0 if vp.x > vp.y * 1.6 and not (id in ["bienen", "platz"]) else 396.0

var _gross_feld: Array = []     # [Mitte in Kacheln, Groesse in Kacheln]
var _gross_mass := 0.0

# Spielfeld so gross wie moeglich (Wunsch des Nutzers 29.12.2026): Die Raute darf unter die leere Ecke neben der Leiste
# ruecken, nur beruehren darf sie sie nicht. Wird die Leiste hoeher, weicht das Feld; groesser wird es erst, wenn es sich lohnt.
func _gross_passen() -> void:
	if _gross_halter == null or not is_instance_valid(_gross_halter) or _leiste == null or not is_instance_valid(_leiste):
		return
	var vp: Vector2 = map.get_viewport().get_visible_rect().size
	var g: Vector2 = Vector2(_gross_feld[1])
	var ecke: Vector2 = _leiste.position + _leiste.get_combined_minimum_size() + Vector2(12, 10)
	var mass := 2.0
	var ort := Vector2.ZERO   # obere Spitze der Raute
	var da := false
	while mass > 0.2 and not da:
		mass *= 0.985
		var b: float = (g.x + g.y) * 64.0 * mass
		var h: float = b / 2.0
		var krone: float = 64.0 * mass   # Baeume am oberen Rand
		if b > vp.x - 40.0 or h + krone > vp.y - 36.0:
			continue
		for i in 7:   # erst in der Mitte, dann immer weiter nach rechts unten
			var f: float = i / 6.0
			ort.x = lerpf((vp.x - b) / 2.0, vp.x - 20.0 - b, f) + g.y * 64.0 * mass
			ort.y = lerpf((vp.y - h + krone) / 2.0, vp.y - 18.0 - h, f)
			var links: float = ort.x - g.y * 64.0 * mass
			var kante: float = ort.y + (ort.x - ecke.x) * 0.5 if ecke.x < ort.x else ort.y
			if links >= ecke.x or kante - krone * 0.7 >= ecke.y:
				da = true
				break
	if _gross_mass > 0.0:
		var alt: Vector2 = _gross_halter.get_meta("spitze")
		var alt_kante: float = alt.y + (alt.x - ecke.x) * 0.5 - 45.0 * _gross_mass
		var frei: bool = alt.x - g.y * 64.0 * _gross_mass >= ecke.x - 2.0 or alt_kante >= ecke.y - 2.0
		if frei and mass < _gross_mass * 1.08:
			return   # nicht bei jedem Satz ruecken
	var ziel: Vector2 = ort - map._welt.iso(Vector2(_gross_feld[0]) - g / 2.0) * mass
	_gross_halter.set_meta("spitze", ort)
	if _gross_mass == 0.0 or not _gross_halter.is_inside_tree():
		_gross_halter.scale = Vector2(mass, mass)
		_gross_halter.position = ziel
	else:
		var t := _gross_halter.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(_gross_halter, "scale", Vector2(mass, mass), 0.25)
		t.tween_property(_gross_halter, "position", ziel, 0.25)
	_gross_mass = mass

# Fenster zieht sich auf den kleinen Ort zusammen; false = inzwischen abgebrochen
func _gross_zu() -> bool:
	var z: Node2D = _wiese
	if _gross == null:
		return true
	_leiste.visible = false
	var t := _gross.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.tween_property(_gross, "scale", Vector2(0.12, 0.12), 0.6)
	t.tween_property(_gross, "modulate:a", 0.0, 0.6)
	await map.get_tree().create_timer(0.62).timeout
	return is_instance_valid(z) and _wiese == z

func _gross_fertig(id: String, z) -> void:
	if _gross_karte != null:
		_gross_karte.vorbild()
		bauten[id] = _gross_karte.speichern()
		entfernt.erase(id)
		_bild_neu(id)
	await map.get_tree().create_timer(1.8).timeout   # kurz anschauen
	if not is_instance_valid(z) or _wiese != z or not await _gross_zu():
		return
	abbrechen()
	runden[id] = int(runden.get(id, 0)) + 1
	_erledigt(id)

# Farbkaestchen mit Erklaerung
func _legende(eltern: Control, liste: Array, breit: float) -> HFlowContainer:
	var g := HFlowContainer.new()
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 3)
	g.custom_minimum_size = Vector2(breit, 0)
	g.visible = not liste.is_empty()
	for f in liste:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 5)
		var c := ColorRect.new()
		c.color = f[0]
		c.custom_minimum_size = Vector2(14, 14)
		c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(c)
		_text(h, f[1], 13).autowrap_mode = TextServer.AUTOWRAP_OFF
		g.add_child(h)
	eltern.add_child(g)
	return g

func _spiel_fertig(id: String, z) -> void:
	bauten[id] = z.speichern()
	entfernt.erase(id)
	await map.get_tree().create_timer(1.8).timeout   # kurz anschauen, dann erst schrumpfen
	if _wiese != z:
		return
	abbrechen()
	runden[id] = int(runden.get(id, 0)) + 1
	_bild_neu(id)
	if _bauten_bild.has(id) and _bauten_bild[id].klein():
		_schrumpfen(_bauten_bild[id])
	_erledigt(id)

func _weg_mit_bild(id: String) -> void:
	var n = _bauten_bild.get(id)
	if n != null and is_instance_valid(n):
		n.queue_free()
	_bauten_bild.erase(id)

func _bild_neu(id: String) -> void:
	_weg_mit_bild(id)
	var n: Node2D = SPIELE[id].new()
	n.welt = map._welt
	n.zeige(bauten[id])
	map._welt._ebene.add_child(n)
	_bauten_bild[id] = n

# Alle paar Sekunden: fehlende Bilder zeigen; wurde dort gebaut, zieht der Ort um
func _bauten_auffrischen() -> void:
	if orte.zieht != "" or bauten.is_empty() or Time.get_ticks_msec() < _bauten_zeit:
		return
	if map._welt == null or map._welt._ebene == null or map._welt.boden.is_empty():
		return
	_bauten_zeit = Time.get_ticks_msec() + 4000
	var zu: Dictionary = map._belegte_kacheln()
	for id in bauten.keys():
		if _spiel == id:
			continue
		if not _bauten_bild.has(id) or not is_instance_valid(_bauten_bild[id]):
			_bild_neu(id)
		if not map._plan_mode and _bauten_bild[id].kacheln().any(func(k): return zu.has(k) or map._welt.strassen.has(k)):
			orte.ausweichen(id)

# --- Muell trennen: 15 Dinge, 12 muessen stimmen, sechs Tonnen (ab dem Gelben Sack fuenf) ---
var _dinge: Array = []
var _richtig: int = 0

func _trennen_start() -> void:
	var gelb: bool = map._year() >= 1992   # den Gelben Sack gab es ab 1991 nach und nach
	_dinge = DINGE.duplicate()
	_dinge.shuffle()
	_dinge = _dinge.slice(0, DINGE_ZAHL).map(func(d): return [d[0], d[1], d[3] if gelb else d[2]])
	_richtig = 0
	_trennen_zeigen("")

func _trennen_zeigen(rueck: String) -> void:
	var nr: int = DINGE_ZAHL + 1 - _dinge.size()
	var v := _neues_fenster("♻️ Müll trennen: %d von %d" % [nr, DINGE_ZAHL], 720.0)
	var ding: Array = _dinge[0]
	var bild := _text(v, ding[0], 56)
	bild.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text(v, ding[1], 22).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 6)
	v.add_child(reihe)
	var gelb: bool = map._year() >= 1992
	for t in (["papier", "glas", "kompost", "gelb", "rest"] if gelb else ["papier", "glas", "kompost", "metall", "plastik", "rest"]):
		var tonne: String = t
		var b := _knopf(reihe, "%s\n%s" % TONNEN[t], func(): _trennen_wahl(tonne))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 76)
	_text(v, rueck if rueck != "" else "In welche Tonne gehört das?", 15, Color(0.85, 0.95, 0.8))
	_text(v, lohn_satz("trennen"), 14, Color(1.0, 0.86, 0.45))

func _trennen_wahl(tonne: String) -> void:
	var d: Array = _dinge.pop_front()
	var gut: bool = tonne == d[2]
	if gut:
		_richtig += 1
	else:
		_patzer("trennen")
	var rueck: String = "✔ Richtig!" if gut else "✖ %s gehört zu: %s." % [d[1], String(TONNEN[d[2]][1]).get_slice("\n", 0)]
	if WARUM.has(d[1]) and d[2] == "rest":
		rueck += " " + String(WARUM[d[1]])
	if not _dinge.is_empty():
		_trennen_zeigen(rueck)
		return
	schliesse()
	if _richtig >= DINGE_GUT:
		_erledigt("trennen", "%s %d von %d richtig. " % [rueck, _richtig, DINGE_ZAHL])
	else:
		_daneben("trennen", "♻️ %s %d von %d richtig, nötig sind %d. Der Auftrag hängt noch am Brett." % [rueck, _richtig, DINGE_ZAHL, DINGE_GUT])

# ---- Der Fluss lebt: Schilf und Blumen ab Schritt 2, Kies ab 3, springende Fische ab 4 ----
# Eine Bruecke ragt ueber die Reihen davor und dahinter
func _bei_bruecke(k: Vector2i) -> bool:
	return range(-3, 3).any(func(dy): return map._welt.strassen.has(k + Vector2i(0, dy)))

func _leben_auffrischen() -> void:
	if map._welt == null or map._welt._ebene == null or map._welt.boden.is_empty():
		return
	var bruecken: int = hash(map._welt._neue_reihen)
	if _leben_stufe == schritt and _leben_bruecken == bruecken:
		return
	_leben_stufe = schritt
	_leben_bruecken = bruecken
	for n in _leben:
		if is_instance_valid(n):
			n.queue_free()
	_leben = []
	if schritt < 2:
		return
	var w = map._welt
	var rng := RandomNumberGenerator.new()
	rng.seed = 1985
	var reihen: Dictionary = _fluss_reihen()
	var mitte: Array = []
	for y in reihen:
		var r: Array = reihen[y]
		for k in r:
			if w.strassen.has(k) or not map._obj_bei(k).is_empty():   # nicht unter dem Steg
				continue
			if _bei_bruecke(k):   # sonst laege Kies oder Schilf auf der Fahrbahn (1.1.2027)
				continue
			var rand := false
			for d in [Vector2i(1, 0), Vector2i(-1, 0)]:
				var u: Vector2i = k + d
				if w.boden.get(u, "gras") == "wasser" or w.strassen.has(u):
					continue
				rand = true
				var wurf: float = rng.randf()
				if wurf < 0.45:
					_pflanze("schilf" if wurf < 0.28 or schritt < 3 else "kies", Vector2(k) + Vector2(0.5, rng.randf_range(0.2, 0.8)) + Vector2(d) * 0.3, rng.randi())
			if not rand:
				mitte.append(k)
	if schritt >= 4 and not mitte.is_empty():
		for i in 4:
			var f := _pflanze("fisch", Vector2(mitte[rng.randi() % mitte.size()]) + Vector2(0.5, 0.5), i)
			f.orte = mitte

# ---- Bagger am Fluss, solange ein Schritt laeuft (FlussBau.gd, Wunsch des Nutzers 27.12.2026) ----
var _bagger: Array = []
var _bagger_zeit := 0

func _bagger_auffrischen() -> void:
	if Time.get_ticks_msec() < _bagger_zeit:
		return
	_bagger_zeit = Time.get_ticks_msec() + 1000
	var w = map._welt
	if w == null or w._ebene == null or w.boden.is_empty():
		return
	var soll: Array = _bagger_orte() if laeuft and rest > 0.0 else []
	var felder := {}
	for o in soll:
		for i in range(-1, 3):
			for d in [1, 2]:
				felder[(o[0] as Vector2i) + Vector2i(int(o[1]) * (d - 1), i)] = true
	if felder != w.bagger_felder:
		w.bagger_felder = felder
		w._setze_gruenstreifen()
	if soll.size() != _bagger.size() or range(soll.size()).any(func(i): return _bagger[i].get_meta("ort") != soll[i] or _bagger[i].schritt != schritt):
		for n in _bagger:
			n.queue_free()
		_bagger = []
		for o in soll:
			var n: Node2D = load("res://scripts/FlussBau.gd").new()
			n.schritt = schritt
			n.seite = o[1]
			n.zufall = _bagger.size()
			n.set_meta("ort", o)
			n.position = w.iso(Vector2(o[0]) + Vector2(0.5, 0.5))
			w._ebene.add_child(n)
			_bagger.append(n)
	for n in _bagger:
		n.fertig = clampf(1.0 - rest / float(FLUSS[schritt][2]), 0.0, 1.0)

# Zwei freie Stellen am Ufer nahe der Stadtmitte: [Uferkachel, 1 = Ostufer oder -1 = Westufer]
func _bagger_orte() -> Array:
	var w = map._welt
	var l: Array = []
	var reihen: Dictionary = _fluss_reihen()
	for y in reihen:
		for seite in [1, -1]:
			var rand: int = reihen[y].map(func(k): return k.x * seite).max() * seite
			if range(-2, 3).all(func(i): return _ufer_frei(Vector2i(rand + seite, y + i), seite)):
				l.append([Vector2i(rand + seite, y), seite])
	var mitte: float = w.N / 2.0
	l.sort_custom(func(a, b): return absf(a[0].y - mitte) + (0.0 if a[1] == 1 else 6.0) < absf(b[0].y - mitte) + (0.0 if b[1] == 1 else 6.0))
	var gut: Array = []
	for o in l:
		if gut.size() < 2 and gut.all(func(g): return absi(g[0].y - o[0].y) >= 6):
			gut.append(o)
	return gut

func _ufer_frei(k: Vector2i, seite: int) -> bool:
	var w = map._welt
	if w.boden.get(k, "gras") == "wasser" or w.boden.get(k - Vector2i(seite, 0), "gras") != "wasser":
		return false
	for x in range(-2, 1):   # Ufer und zwei Felder Wasser: keine Bruecke, kein Steg, kein Kraftwerk
		var t: Vector2i = k + Vector2i(seite * x, 0)
		if w.strassen.has(t) or w.wege.has(t) or w.schienen.has(t) or w.radwege.has(t) or not map._obj_bei(t).is_empty() or w.land_index_bei(t) >= 0:
			return false
	return true

func _pflanze(art: String, ort: Vector2, z: int) -> Node2D:
	var n: Node2D = load("res://scripts/FlussLeben.gd").new()
	n.art = art
	n.zufall = z
	n.welt = map._welt
	n.position = map._welt.iso(ort)
	map._welt._ebene.add_child(n)
	_leben.append(n)
	return n

# ---- Admin-Simulation: erledigt Einsaetze ohne Tippen ----
func roboter(wie_viele: int) -> int:
	if laeuft:
		stand["f%d" % schritt] = ziel("f%d" % schritt)
		_schritt_pruefen()
	for i in wie_viele:
		if angebot.is_empty():
			_neues_angebot()
		var id: String = angebot[i % angebot.size()]
		if ziel(id) == 0:
			_erledigt(id)
		else:
			var n: int = mini(int(KLEIN[id][7]), ziel(id) - int(stand.get(id, 0)))
			if id in ["baeume", "wald"]:
				var orte: Array = baum_orte(n) if id == "baeume" else wald_orte(n)
				if orte.size() < n:
					runden[id] = 99
					stand[id] = 0
					angebot.erase(id)
					continue
				for o in orte:
					if id == "wald":
						wald += 1
					else:
						baeume += 1
					map._welt.land.append(["baum_laub", Vector2i((o as Vector2).floor()), 1])
			for k in n:
				_plus(id)
			_einsatz_ende(id)
	return wie_viele
