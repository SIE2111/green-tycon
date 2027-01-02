extends RefCounted
# Was das Spiel ueber Umwelt, Klima und Nachhaltigkeit lehrt:
# 1. Werte der Stadt (Luft, Wasser, sauberer Strom, Recycling), 2. echte Klimageschichte je Jahr,
# 3. Technik-Linien: wie Forschung ueber die Jahrzehnte immer bessere Loesungen gefunden hat.
# Wichtig: Luftschmutz (Staub, Russ, Gase) und CO2 sind zweierlei. Filter machen die Luft sauber, sparen aber kein CO2.
# Quellen der Fakten: docs/klimawissen.md

# ---- 1. Werte der Stadt, alle in Prozent, je hoeher, desto besser ----
const WERTE := {
	"luft": {"emoji": "🌬️", "name": "Saubere Luft", "kurz": "Luft", "start": 30.0, "text": "Staub, Ruß und giftige Gase machen krank. Filter, saubere Fabriken und weniger Autos helfen."},
	"wasser": {"emoji": "💧", "name": "Sauberes Wasser", "kurz": "Wasser", "start": 20.0, "text": "Fluss und Grundwasser. Kläranlage, Wassersparen und Äcker ohne Gift helfen."},
	"strom": {"emoji": "⚡", "name": "Sauberer Strom", "kurz": "Sauberer Strom", "start": 4.0, "text": "Strom ohne Kohle und CO2. Sonne, Wind, Wasser und Speicher helfen."},
	"recycling": {"emoji": "♻️", "name": "Recycling", "kurz": "Recycling", "start": 10.0, "text": "So viel Müll wird wieder zu Rohstoff. Sammeln, reparieren und wiederverwenden hilft."},
}
# Die drei Haupt-Kennzahlen der Stadt: Alle drei muessen runter. Feinstaub kommt aus "luft", Restmuell aus "recycling".
const HAUPT := {
	"co2": {"emoji": "🌍", "kurz": "CO2", "einheit": "t", "text": "CO2 ist kein Schmutz: Man sieht und riecht es nicht. Aber es heizt die Erde auf. Filter halten es nicht auf. Alte Werke umbauen hilft am meisten."},
	"staub": {"emoji": "😷", "kurz": "Feinstaub", "einheit": "µg", "text": "Winzige Körnchen aus Rauch und Abgasen. Sie kommen tief in die Lunge. Filter, saubere Fabriken und weniger Autos helfen. Die EU erlaubt seit 2005 im Jahresmittel 40, ab 2030 nur noch 20."},
	"muell": {"emoji": "🗑️", "kurz": "Restmüll", "einheit": "kg", "text": "Was in der grauen Tonne landet, je Einwohner im Jahr. In Deutschland waren es 1985 etwa 239 kg, 2018 noch 128 kg. Recyceln, Reparieren und Mehrweg helfen."},
}
const ROH := {"staub": "luft", "muell": "recycling"}   # Kennzahl -> Wert, aus dem sie gerechnet wird
const STAUB_JE_PUNKT := 90.0 / 70.0   # µg je Prozent saubere Luft
const MUELL_START := 240.0
const MUELL_JE_PUNKT := 200.0 / 90.0   # kg je Prozent Recycling: 10 % = 240 kg, 60 % = etwa 129 kg wie heute
# Eigene Bauwerke: Punkte je Wert (jede Modernisierung bringt ein Viertel mehr)
const BAUWERK := {
	"luft": {"radwerkstatt": 1, "busbahnhof": 3, "staubfilter": 8, "entschwefelung": 8, "abgaspruef": 4, "fernwaerme": 4, "parkride": 3, "radweg": 3, "sbahn": 5, "carsharing": 2, "bikesharing": 2, "ladepark": 2, "stadtwald": 4, "tinyforest": 2, "gruenlogistik": 2, "oepnv": 5},
	"wasser": {"kleefeld": 1, "terrassenhaus": 2, "weingarten": 1, "heckenacker": 2, "zisterne": 4, "dachgartenblock": 2, "klaeranlage": 30, "trinkwasser": 15, "altlasten": 10, "auwald": 10, "biohof": 5, "gruendach": 3, "aquaponik": 6, "moor": 10, "vertfarm": 4, "entsalzung": 8},
	"strom": {"almsolar": 1, "solarhochhaus": 4, "zwillingsturm": 3, "oekoclub": 1, "maxhaus": 1, "maxvilla": 2, "gartenblock": 2, "klimablock": 3, "kleinwasser": 5, "flusskraft": 12, "wind": 8, "solardach": 5, "windpark": 15, "biogas": 5, "offshore": 20, "solar": 12, "solarsiedlung": 4, "solarturm": 10, "buergersolar": 8, "smartgrid": 6, "pumpspeicher": 8, "speicher": 6, "repowering": 10, "plusenergiehaus": 3, "agripv": 8, "carport": 3, "riesenwindrad": 20, "hybridkraftwerk": 20, "geothermie": 12, "fusion": 40, "raumsolar": 15, "energieinsel": 6, "hoehenwind": 10},
	"recycling": {"milchhof": 4, "brauerei": 3, "weingut": 2, "flohmarkt": 3, "saegewerk": 4, "minirecycling": 4, "recycling": 20, "altglas": 8, "kompost": 8, "muelltrennung": 25, "mhkw": 3, "reparaturhaus": 10, "kunststoffwerk": 12, "unverpackt": 5, "batterierecycling": 8, "kreislauf": 20, "nullmuell": 8, "modulhaus": 2},
}
# Erfindungen wirken auch ein wenig, sobald es sie gibt
var ERFINDUNG := {
	"luft": {"katalysator": 4, "partikelfilter": 3, "eauto": 3, "ebus": 3, "etaxi": 1, "alurad": 1, "pedelec": 2, "kurierrad": 2, "paketrad": 2},
	"wasser": {"wasserspar": 3, "abwasserfilter": 5, "wasserrecycler": 6, "algenduenger": 5, "meeresplastik": 5, "beetroboter": 2, "naturpool": 2},
	"strom": {"miniwind": 1, "solarmodul": 2, "heimspeicher": 2, "balkonkraft": 2, "kinetz": 3},
	"recycling": {"kompostbox": 3, "recyclingpapier": 4, "plastikrecycler": 4, "mehrwegbecher": 3, "sortierkamera": 5, "lithiumrecycling": 3, "plastikenzym": 4, "recyclingroboter": 4, "thermobox": 3},
}
# So viel vom Luftschmutz kommt aus den alten Werken (Punkte, zusammen gut 100). Der Rest: Oefen und Autos.
# Die Alte Fabrik hat zwei Hallen und vier Schornsteine und keinen Filter: Brachvogel will keinen.
const SCHMUTZ := {"kraftwerk": 40.0, "zementwerk": 14.0, "fabrik": 24.0, "giesserei": 12.0, "glashuette": 4.0}
const ABSAUGUNG := {"saegewerk": 4.0}   # so viele Punkte Luft bringt die Staubabsaugung im Saegewerk hoechstens
const SCHMUTZ_REST := 18.0
const SMOG := 70.0   # so viele Prozent saubere Luft fehlen 1980

# ---- 2. Echte Klimageschichte: Jahr -> [Bild, Titel, Text] ----
const GESCHICHTE := {
	1981: ["🌧️", "Saurer Regen", "Schwefel aus Kohlerauch macht den Regen sauer. Bäume werden krank, alle reden vom Waldsterben. Was hilft: den Schwefel aus dem Rauch waschen."],
	1983: ["📜", "Strenge Regeln für Schornsteine", "In Deutschland müssen große Kraftwerke ab jetzt ihren Rauch besser reinigen. Das wirkt: Von 1990 bis 2024 sinkt der Ausstoß von Schwefeldioxid um 96 %."],
	1985: ["🕳️", "Das Ozonloch", "Forscher entdecken über der Antarktis ein Loch in der Ozonschicht. Sie schützt uns vor gefährlicher Sonnenstrahlung. Schuld sind FCKW-Gase aus Kühlschränken und Spraydosen."],
	1987: ["🤝", "Die Welt hält zusammen", "Im Montrealer Protokoll beschließen die Länder, FCKW abzuschaffen. Im selben Jahr erklärt ein UNO-Bericht „nachhaltig“: heute so leben, dass auch die Kinder von morgen gut leben können."],
	1988: ["🔬", "Der Weltklimarat", "Die UNO gründet den IPCC. Forscher aus aller Welt sammeln dort, was man über den Klimawandel weiß."],
	1991: ["🏘️", "Das erste Passivhaus", "In Darmstadt ziehen Familien in das erste Passivhaus. Es ist so gut gedämmt, dass es nur ganz wenig Heizung braucht."],
	1990: ["📘", "Der erste Klimabericht", "Der Weltklimarat warnt: CO2 aus Kohle, Öl und Gas heizt die Erde auf, wenn wir so weitermachen."],
	1992: ["🌍", "Erdgipfel in Rio", "Sehr viele Länder treffen sich und beschließen einen Vertrag zum Schutz des Klimas."],
	1995: ["🚗", "Immer mehr Autos", "Seit 1990 kaufen die Menschen viel mehr Autos. Von 1991 bis 2000 wuchs die Zahl in Deutschland von etwa 32 auf 44 Millionen. Das bringt mehr Feinstaub. Bahn, Rad und Park-and-ride helfen."],
	1997: ["✍️", "Das Kyoto-Protokoll", "Zum ersten Mal versprechen Industrieländer verbindlich, weniger Treibhausgase auszustoßen. In Kraft tritt es erst 2005."],
	2000: ["☀️", "Vorfahrt für Ökostrom", "Ein neues Gesetz in Deutschland fördert Sonne und Wind. Damals kommen gut 6 % des Stroms aus erneuerbaren Quellen, 2025 sind es 55 %."],
	2005: ["🏭", "CO2 bekommt einen Preis", "In Europa brauchen Kraftwerke und große Fabriken jetzt für jede Tonne CO2 eine Erlaubnis, mit der man handeln kann. Wer CO2 spart, hat einen Vorteil."],
	2011: ["🔌", "Die Energiewende", "Nach dem Unglück im Atomkraftwerk Fukushima beschließt Deutschland den Ausstieg aus der Atomkraft. Sonne und Wind sollen schneller wachsen."],
	2014: ["🧪", "CO2 wird eingefangen", "In Kanada fängt ein großes Kohlekraftwerk einen Teil seines CO2 mit einer Waschlösung ein. Das kostet viel Energie. Besser ist es, CO2 gar nicht erst zu machen."],
	2015: ["🌡️", "Das Abkommen von Paris", "Fast alle Länder wollen die Erwärmung deutlich unter 2 Grad halten, am besten bei 1,5 Grad."],
	2019: ["📣", "Schüler für das Klima", "Auf der ganzen Welt gehen Millionen Leute für mehr Klimaschutz auf die Straße, viele davon sind Schüler."],
	2021: ["⚖️", "Deutschland will klimaneutral werden", "Neues Ziel im Gesetz: Bis 2045 soll das Land nur noch so viel Treibhausgas ausstoßen, wie wieder aufgenommen wird, zum Beispiel von Wäldern und Mooren."],
	2024: ["🔥", "Das wärmste Jahr", "2024 ist das wärmste Jahr seit Beginn der Messungen. Es ist etwa 1,6 Grad wärmer als vor der Zeit der Fabriken. Jedes Zehntelgrad weniger zählt."],
	2025: ["🧱", "Zement mit CO2-Fänger", "In Norwegen startet das erste Zementwerk, das im großen Stil CO2 auffängt: rund die Hälfte seines Ausstoßes."],
	2030: ["🎯", "Europas Zwischenziel", "Bis hierher will die EU ihre Treibhausgase um mindestens 55 % senken, verglichen mit 1990. Ab jetzt erzählt das Spiel eine mögliche Zukunft."],
	2034: ["⭐", "Fusion: so könnte es werden", "Im Spiel gelingt der Durchbruch. In echt wird daran noch geforscht, und keiner weiß, wann es klappt. Sonne und Wind gibt es schon heute."],
}

# Quiz zu jedem Ereignis: [Frage, richtige Antwort, falsch, falsch, Erklaerung]. K.I. mischt die Antworten.
const QUIZ := {
	2026: ["Wie viele Fahrten mit Waren in europäischen Städten könnte man laut einer Studie mit dem Rad erledigen?", "Etwa jede zweite", "Keine einzige", "Nur jede hundertste", "Ein EU-Projekt kam auf bis zu 51 von 100 solchen Fahrten: leichte Lasten auf kurzen Wegen."],
	2006: ["Was wird untersucht, bevor man in einem Badesee gut baden kann?", "Ob Keime im Wasser sind", "Ob das Wasser blau genug ist", "Wie viele Fische drin sind", "Zu viele Darmbakterien im Wasser machen krank. Seit 2006 gelten dafür in der ganzen EU dieselben Regeln, die Proben werden in jeder Badesaison genommen."],
	2003: ["Warum schont ein Lager mit hohen Regalen die Natur?", "Es braucht weniger Boden", "Es macht mehr Regen", "Die Kisten werden leichter", "Wer in die Höhe baut, bedeckt weniger Wiese mit Beton. Dort kann Regen weiter versickern und es bleibt Platz für Pflanzen und Tiere."],
	1982: ["Wie oft kann man eine Pfandflasche aus Glas neu füllen?", "Bis zu 50-mal", "Nur einmal", "Höchstens 3-mal", "Spülen und neu füllen braucht viel weniger Energie, als jedes Mal eine neue Flasche herzustellen."],
	1984: ["Womit kommt man in der Stadt klimafreundlicher zur Schule als allein im Auto?", "Mit dem Bus oder dem Rad", "Mit einem größeren Auto", "Mit laufendem Motor im Stau", "Im Bus teilen sich viele Leute eine Fahrt. Das Rad braucht gar keinen Sprit."],
	1986: ["Was macht eine Messstation bei Smog?", "Sie misst die Luft und warnt die Menschen", "Sie saugt den Dreck ein", "Sie macht Wind", "Nur wer misst, weiß, wie schlimm es ist. 1985 mussten bei Smogalarm im Ruhrgebiet private Autos stehen bleiben."],
	1995: ["Was hilft gegen Feinstaub von Autos?", "Öfter Bahn und Rad fahren", "Breitere Straßen bauen", "Den Motor laufen lassen", "Jede Autofahrt, die wegfällt, spart Abgase und den Abrieb von Reifen und Bremsen."],
	1993: ["Wozu braucht ein Flusskraftwerk eine Fischtreppe?", "Damit Fische am Wehr vorbeischwimmen können", "Damit Fische Strom machen", "Damit das Wasser wärmer wird", "Ein Wehr versperrt den Weg. Über die Fischtreppe kommen Fische trotzdem flussauf zu ihren Laichplätzen."],
	1996: ["Was bringt ein Dach, auf dem Pflanzen wachsen?", "Es hält Regen zurück und kühlt", "Es macht das Haus lauter", "Es zieht den Regen an", "Die Pflanzen und die Erde saugen Regen auf. Wenn das Wasser verdunstet, kühlt es das Haus und die Umgebung."],
	1980: ["Welche Straßenlampe braucht für gleich viel Licht weniger Strom?", "Die gelbe Natriumdampflampe", "Die alte Quecksilberlampe", "Beide gleich viel", "Natriumdampflampen machen aus Strom etwa doppelt so viel Licht. Heute sind LED-Lampen noch besser."],
	1981: ["Was macht den Regen sauer?", "Schwefel aus Kohlerauch", "Salz aus dem Meer", "Zu viel Sonne", "Schwefel und Wasser werden in den Wolken zu Säure. Saubere Schornsteine stoppen das."],
	1983: ["Was hat gegen den Schwefel in der Luft geholfen?", "Gesetze und Rauchwäscher", "Höhere Schornsteine", "Mehr Kohle", "Hohe Schornsteine verteilen den Dreck nur weiter weg. Erst das Reinigen hilft."],
	1985: ["Wovor schützt uns die Ozonschicht?", "Vor gefährlicher Sonnenstrahlung", "Vor Regen", "Vor Lärm", "Ohne sie bekämen wir viel schneller Sonnenbrand, und auch Pflanzen würden leiden."],
	1987: ["Was heißt „nachhaltig“?", "Auch an die Kinder von morgen denken", "Alles möglichst billig kaufen", "Jedes Jahr etwas Neues kaufen", "Wer nachhaltig lebt, nimmt nur so viel, dass für später genug bleibt."],
	1988: ["Was macht der Weltklimarat?", "Er sammelt das Wissen über den Klimawandel", "Er macht das Wetter", "Er verkauft Windräder", "Tausende Forscher helfen mit. So wissen alle Länder, was gesichert ist."],
	1989: ["Was braucht ein Wasserkraftwerk auch für die Fische?", "Eine Fischtreppe", "Einen Schornstein", "Ein Kohlelager", "Fische wandern im Fluss. Über eine Fischtreppe kommen sie am Wehr vorbei. In Turbinen können sie sich schwer verletzen."],
	1991: ["Warum braucht ein Passivhaus fast keine Heizung?", "Weil es sehr gut gedämmt und dicht ist", "Weil darin immer Sommer ist", "Weil es keine Fenster hat", "Die Wärme bleibt drinnen. Sonne, Menschen und Geräte liefern schon viel davon. Das erste Passivhaus wurde 1991 in Darmstadt bezogen."],
	1990: ["Welches Gas aus Kohle, Öl und Gas heizt die Erde auf?", "CO2", "Sauerstoff", "Stickstoff", "CO2 hält die Wärme fest wie eine Decke. Je mehr davon, desto wärmer wird es."],
	1992: ["Warum müssen beim Klima alle Länder mitmachen?", "CO2 verteilt sich um die ganze Erde", "Weil es überall gleich warm ist", "Weil CO2 an der Grenze stoppt", "Egal, wo CO2 entsteht: Es wirkt überall. Darum zählt jede Stadt, auch Smogville."],
	1994: ["Was macht ein Filter mit Aktivkohle?", "Er hält Gase an seiner großen Oberfläche fest", "Er verbrennt die Luft", "Er macht aus Rauch Sauerstoff", "Aktivkohle hat unzählige winzige Poren. Daran bleiben viele Schadstoff-Gase hängen. Ist der Filter voll, muss er getauscht werden."],
	1997: ["Was war neu am Kyoto-Protokoll?", "Länder haben verbindlich weniger Treibhausgas versprochen", "Autos wurden verboten", "Jedes Land bekam ein Windrad", "Verbindlich heißt: Das Versprechen gilt, man darf es nicht einfach vergessen."],
	1998: ["Welches Klimagas kommt aus dem Magen von Kühen?", "Methan", "Sauerstoff", "Helium", "Beim Verdauen rülpsen Kühe Methan. Es heizt die Erde auf 100 Jahre gerechnet 28-mal so stark auf wie gleich viel CO2. Weniger Fleisch zu essen hilft also dem Klima."],
	1999: ["Was spart im Supermarkt viel Strom?", "Glastüren vor den Kühlregalen", "Kühlregale ohne Türen", "Die Heizung neben das Kühlregal stellen", "Ohne Türen fällt die kalte Luft einfach heraus. Mit Glastüren braucht das Kühlen bis zu 40 % weniger Strom."],
	2000: ["Was ist erneuerbare Energie?", "Energie aus Sonne, Wind und Wasser", "Energie aus Kohle", "Energie aus alten Batterien", "Sonne und Wind gehen nie aus. Kohle ist irgendwann verbrannt und weg."],
	2001: ["Was ist an einem Solarschiff besser als an einem Dieselschiff?", "Es fährt ohne Ruß und Abgase", "Es braucht kein Wasser", "Es macht größere Wellen", "Sonnenstrom treibt einen leisen Elektromotor an. Das ist gut für die Luft, die Fische und die Fahrgäste. In Hamburg fährt so ein Schiff seit 2000."],
	2005: ["Warum bekommt CO2 einen Preis?", "Damit es sich lohnt, CO2 zu sparen", "Damit Fabriken mehr davon machen", "Weil man CO2 essen kann", "Wer viel CO2 macht, zahlt mehr. So lohnt sich saubere Technik."],
	2011: ["Was braucht man, wenn kein Wind weht und es dunkel ist?", "Stromspeicher", "Mehr Schornsteine", "Größere Lampen", "Akkus und Pumpspeicher heben den Strom auf, bis man ihn braucht."],
	2014: ["Was ist besser, als CO2 einzufangen?", "CO2 gar nicht erst zu machen", "CO2 grün anmalen", "Das Fenster zumachen", "Einfangen kostet viel Energie. Strom aus Sonne und Wind macht gar keinen Rauch."],
	2015: ["Welches Ziel gibt es seit Paris für die Erwärmung?", "Deutlich unter 2 Grad, am besten 1,5", "Höchstens 10 Grad", "Es soll überall gleich warm sein", "1,5 Grad klingt wenig. Aber schon das bringt mehr Hitze, Dürre und Starkregen."],
	2019: ["Was spart auf dem Schulweg das meiste CO2?", "Zu Fuß gehen oder Rad fahren", "Mit dem Auto gebracht werden", "Schneller fahren", "Füße und Fahrrad brauchen keinen Sprit. Das hält auch noch fit."],
	2021: ["Was heißt „klimaneutral“?", "Nur so viel ausstoßen, wie wieder aufgenommen wird", "Das Wetter ist allen egal", "Immer 20 Grad", "Wälder und Moore nehmen CO2 auf. Mehr darf dann nicht mehr dazukommen."],
	2022: ["Warum tauscht ein Elektro-Frachtschiff seine Akkus im Hafen?", "Dann muss es nicht warten, bis sie geladen sind", "Weil Akkus nicht nass werden dürfen", "Damit es schwerer wird", "Die Akkus stecken in Containern. Leere werden an Land mit grünem Strom geladen, volle fahren gleich mit."],
	2023: ["Warum soll ein Mähroboter in der Nacht stehen bleiben?", "Dann sind die Igel unterwegs", "Im Dunkeln findet er das Gras nicht", "Er muss schlafen", "Igel laufen bei Gefahr nicht weg, sie rollen sich ein. Darum verbieten manche Städte das Mähen bei Nacht."],
	2024: ["Was ist der Unterschied zwischen Wetter und Klima?", "Wetter ist heute, Klima ist der Durchschnitt vieler Jahre", "Es gibt keinen", "Klima gibt es nur im Sommer", "Ein kalter Tag widerlegt den Klimawandel nicht. Für das Klima schaut man auf etwa 30 Jahre."],
	2025: ["Warum ist Zement ein Problem für das Klima?", "Beim Brennen gibt der Kalkstein CO2 ab", "Zement ist zu schwer", "Zement ist grau", "Das CO2 steckt im Stein selbst. Darum hilft hier Einfangen oder weniger Beton, zum Beispiel Bauen mit Holz."],
	2030: ["Was hilft am besten gegen Müll?", "Dinge gar nicht erst wegwerfen", "Müll vergraben", "Größere Tonnen", "Erst vermeiden, dann reparieren, dann recyceln. Das spart auch CO2."],
	2032: ["Wie geht einem Pool am wenigsten Wasser verloren?", "Man deckt ihn ab, wenn niemand badet", "Man lässt immer Licht an", "Man rührt oft um", "An heißen Tagen verdunsten viele Liter. Unter einer Abdeckung bleibt das Wasser im Becken und auch wärmer."],
	2034: ["Worauf können wir beim Klimaschutz heute schon bauen?", "Auf Sonne und Wind", "Nur auf die Fusion", "Auf Zauberei", "Auf Fusion sollte niemand warten. Sonne, Wind und Energiesparen funktionieren schon jetzt."],
}
const QUIZ_COINS := 1   # AI-Coins, 23.12.2026 Wunsch des Nutzers (vorher 1.000 €); nur, wenn gleich die erste Antwort stimmt

# CO2 in der Luft der Welt, Teilchen je Million (NOAA, Messstation Mauna Loa, Jahresmittel 1980 bis 2025)
const PPM := [338.76, 340.12, 341.48, 343.15, 344.87, 346.35, 347.61, 349.31, 351.69, 353.20, 354.45, 355.70, 356.54, 357.21, 358.96, 360.97, 362.74, 363.88, 366.84, 368.54, 369.71, 371.32, 373.45, 375.98, 377.70, 379.98, 382.09, 384.02, 385.83, 387.64, 390.10, 391.85, 394.06, 396.74, 398.81, 401.01, 404.41, 406.76, 408.72, 411.65, 414.21, 416.41, 418.53, 421.08, 424.61, 427.35]

# ---- 3. Technik-Linien: [Bild, Name, was man daran lernt, Erfindungen] ----
const LINIEN := {
	"sonne": ["☀️", "Sonnenenergie", "Von der Taschenlampe zum Sonnendach: Solarmodule sind in 40 Jahren um etwa 99 % billiger geworden.", ["taschenlampe", "solarwasser", "solarkollektor", "solarmodul", "wechselrichter", "vakuumroehre", "duennschicht", "solarziegel", "balkonkraft", "perowskit", "agritracker", "nanosolar"]],
	"wind": ["🌬️", "Windkraft", "Längere Flügel, höhere Türme: Ein großes Windrad auf dem Meer leistet heute mehr als 100-mal so viel wie ein übliches um 1985.", ["miniwind", "windpumpe", "windrad", "gearless", "rotorblatt", "turbine5", "windfern", "turbine8", "wetterki"]],
	"rauch": ["🏭", "Saubere Schornsteine", "Erst fing man Staub, dann Schwefel, dann Stickoxide. CO2 einzufangen ist am schwersten.", ["russfilter", "staubfang", "ofenfilter", "kraftfilter", "rauchfilter", "denox", "partikelfilter", "co2waesche", "co2modul"]],
	"sparen": ["💡", "Strom sparen", "Strom, den keiner braucht, muss niemand machen. Eine LED braucht über 80 % weniger Strom als eine Glühbirne.", ["sparlampe", "aplusfridge", "led", "steckdose", "energierouter", "smartmeter", "smarthome"]],
	"heizen": ["🏠", "Warm ohne Kohle", "Erst dämmen, dann sauber heizen. Eine gute Wärmepumpe macht aus 1 Teil Strom etwa 3 bis 4 Teile Wärme.", ["daemmplatte", "waermerueck", "brennwert", "dreifachglas", "niedrigenergiehaus", "waermepumpe", "fussbodenheizung", "hanfdaemm", "aerogel", "thermostat", "plusenergie", "altbauwp"]],
	"fahren": ["🚗", "Sauber unterwegs", "Vom Katalysator zum E-Auto. Am saubersten sind Füße, Fahrrad, Bus und Bahn.", ["dynamo", "fahrradanhaenger", "alurad", "nabendynamo", "pedelec", "katalysator", "ebike", "hybridauto", "hybridbus", "dreiliter", "eauto", "pluginhybrid", "ebus", "lastenrad", "wasserstoffzug", "autobus", "kurierrad", "paketrad"]],
	"speicher": ["🔋", "Strom speichern", "Sonne und Wind liefern nicht immer. Gute Speicher machen sie erst richtig stark.", ["akku", "liion", "batteriezelle", "heimspeicher", "power2gas", "elektrolyseur", "h2tank", "festkoerper", "balkonspeicher", "salzbatterie"]],
	"kreislauf": ["♻️", "Kreislauf statt Müll", "Erst vermeiden, dann reparieren, dann recyceln. So bleiben Rohstoffe für später.", ["kompostbox", "recyclingpapier", "plastikrecycler", "mehrwegbecher", "sortierkamera", "lithiumrecycling", "plastikenzym", "recyclingroboter", "bioplastik", "meeresplastik"]],
	"roboter": ["🤖", "Roboter als Helfer", "Ein Roboter hilft der Umwelt nur, wenn er lange hält, sich reparieren lässt und mit sauberem Strom fährt.", ["poolroboter", "saugroboter", "maehroboter", "beetroboter", "haushelfer"]],
}
const VORWISSEN := 10       # je Vorgaenger in derselben Linie forscht Max so viel Prozent schneller
const VORWISSEN_MAX := 3

var map   # BuildingMap
var quiz: Dictionary = {}   # "Jahr" -> 0 = schon falsch geraten, 1 = geloest, 2 = gleich beim ersten Mal geloest

func _init(karte = null) -> void:
	map = karte

# ---- Werte berechnen ----
# 1 = Smog wie 1980, 0 = keiner. Ueber 1: noch schlimmer.
func _schmutz() -> float:
	var s: float = SCHMUTZ_REST * (clampf(float(map.dash.current_co2) / 500.0, 0.0, 1.5) if map.dash != null else 1.0)
	for w in SCHMUTZ:
		if float(map._find(w).get("emission", 0.0)) > 0.0:
			s += float(SCHMUTZ[w]) * (1.0 - map.filt.reinigung(w))
	return s / 100.0

# So viele Punkte Luft haengen an den Filtern dieses Werks
func staub_wert(w: String) -> float:
	return float(SCHMUTZ[w]) / 100.0 * SMOG if SCHMUTZ.has(w) else float(ABSAUGUNG.get(w, 0.0))

# Recycling-Punkte aller aufgestellten Container (hoechstens 10)
func container_punkte() -> float:
	var p := 0.0
	for c in map.CONTAINER:
		p += map._aufsteller_fertig(c) * float(map.CONTAINER[c][4])
	return minf(10.0, p)

# So viele µg Feinstaub weniger durch Max: seine Filter und seine Bauwerke
func staub_gespart() -> float:
	var roh: float = 100.0 - SMOG * _schmutz()
	for w in SCHMUTZ:
		if float(map._find(w).get("emission", 0.0)) > 0.0:
			roh -= SMOG * float(SCHMUTZ[w]) * map.filt.reinigung(w) / 100.0
	return maxf(0.0, 10.0 + 90.0 * clampf((100.0 - roh) / SMOG, 0.0, 1.4) - feinstaub())

# Wie stark eine Ausbaustufe wirkt: je Stufe ein Viertel mehr, beim Wasserkraftwerk mehr (groessere Turbinen)
static func stufe_mal(typ: String, stufe: int) -> float:
	return 1.0 + (0.4 if typ in ["kleinwasser", "flusskraft"] else 0.25) * maxi(0, stufe - 1)

func _punkte(k: String) -> float:
	var p := 0.0
	for o in map.objs:
		if o["owner"] == "player" and BAUWERK[k].has(o["type"]):
			p += float(BAUWERK[k][o["type"]]) * stufe_mal(o["type"], int(o["level"]))
	if k == "recycling":
		p += container_punkte()
	if k == "luft":
		for w in ABSAUGUNG:
			p += float(ABSAUGUNG[w]) * map.filt.reinigung(w)
	# Eine groessere Stadt braucht mehr davon
	p *= sqrt(minf(1.0, map.START_POP / maxf(1.0, map.population)))
	for e in ERFINDUNG[k]:
		if e in map.researched:
			p += float(ERFINDUNG[k][e])
	return p + map.ideen.punkte(k)

# So viele Punkte bringt ein Gebaeude bei einem Wert; negativ = es macht noch Dreck
func punkte_von(o: Dictionary, k: String) -> float:
	if SCHMUTZ.has(o["id"]):
		if k != "luft":
			return 0.0
		var p: float = float(SCHMUTZ[o["id"]]) / 100.0 * SMOG
		return p if float(o["emission"]) <= 0.0 else -p * (1.0 - map.filt.reinigung(o["id"]))
	return float(BAUWERK[k].get(o["type"], 0.0)) * stufe_mal(o["type"], int(o["level"])) * sqrt(minf(1.0, map.START_POP / maxf(1.0, map.population)))

# Was ein Gebaeude ueber Luft, Wasser und Recycling zur Zufriedenheit beitraegt (Gewichte wie in BuildingMap._zufrieden)
func freude(o: Dictionary) -> float:
	return 0.25 * punkte_von(o, "luft") + 0.1 * punkte_von(o, "wasser") + 0.1 * punkte_von(o, "recycling") + 0.05 * punkte_von(o, "strom")

func _luft_roh() -> float:
	return 100.0 - SMOG * _schmutz() + _punkte("luft") + (map.auftraege.stadt.umwelt("luft") if map.auftraege != null else 0.0)

func wert(k: String) -> float:
	var minus: float = map.kohle.wasser_minus() - map.auftraege.wasser() if k == "wasser" else 0.0   # Kohlelager am Fluss, Flussprojekt
	var v: float = clampf(_luft_roh() if k == "luft" else float(WERTE[k]["start"]) + _punkte(k) + map.auftraege.stadt.umwelt(k) + (map.turbine.strom() if k == "strom" else 0.0) - minus, 0.0, 100.0)
	return maxf(0.0, v - _problem(k))   # neue Probleme des Jahrzehnts (Dekadenziel.PROBLEME)

func _problem(k: String) -> float:
	return map.ziel.problem(k) if map.ziel != null else 0.0

# Fuer Karte, Dunst und Rauch: 0 = klar, 1 = Smog wie 1980
func smog() -> float:
	return clampf((100.0 - _luft_roh()) / SMOG, 0.0, 1.4)

# Feinstaub in Mikrogramm je Kubikmeter: aus demselben Schmutz wie "Saubere Luft" gerechnet.
# 1980 etwa 100 wie damals im Ruhrgebiet, ganz sauber etwa 10 wie heute (Quellen: docs/klimawissen.md)
func feinstaub() -> float:
	return 10.0 + 90.0 * smog() + _problem("staub")

# Restmuell in kg je Einwohner und Jahr
func restmuell() -> float:
	return MUELL_START - (wert("recycling") - float(WERTE["recycling"]["start"])) * MUELL_JE_PUNKT + _problem("muell")

# Wert einer Haupt-Kennzahl
func menge(k: String) -> float:
	match k:
		"staub":
			return feinstaub()
		"muell":
			return restmuell()
	return (float(map.dash.current_co2) if map.dash != null else 500.0) + _problem("co2")

# Immer aufrunden, damit ein knapp verfehltes Ziel nie wie erreicht aussieht
func menge_text(k: String) -> String:
	return "%d %s" % [ceili(menge(k) - 0.001), HAUPT[k]["einheit"]]

func staub_grenze(jahr: int) -> float:
	return 40.0 if jahr < 2030 else 20.0

# "Feinstaub -10 µg, Wasser +3 %" fuer Gebaeude (BAUWERK) und Erfindungen (ERFINDUNG)
func wirkung_text(id: String, tabelle: Dictionary) -> String:
	var l: Array = []
	for k in tabelle:
		if tabelle[k].has(id):
			var n: float = float(tabelle[k][id])
			if k == "luft":
				l.append("😷 Feinstaub -%d µg" % maxi(1, roundi(n * STAUB_JE_PUNKT)))
			elif k == "recycling":
				l.append("🗑️ Restmüll -%d kg" % roundi(n * MUELL_JE_PUNKT))
			else:
				l.append("%s %s +%d %%" % [WERTE[k]["emoji"], WERTE[k]["kurz"], int(n)])
	return ", ".join(l)

# ---- Klimageschichte ----
func ereignis(jahr: int) -> Array:
	return GESCHICHTE.get(jahr, [])

func quiz_geloest(jahr: int) -> bool:
	return int(quiz.get(str(jahr), 0)) > 0

# [Jahr, Frage, [[Antwort, richtig], ...]] gemischt, oder [] wenn es nichts zu fragen gibt
func quiz_frage(jahr: int) -> Array:
	if not QUIZ.has(jahr) or quiz_geloest(jahr):
		return []
	var q: Array = QUIZ[jahr]
	var a: Array = [[q[1], true], [q[2], false], [q[3], false]]
	a.shuffle()
	return [jahr, q[0], a]

# Gibt den Text von K.I. zurueck
func quiz_antwort(jahr: int, richtig: bool) -> String:
	var k := str(jahr)
	if quiz_geloest(jahr):
		return String(QUIZ[jahr][4])
	if not richtig:
		quiz[k] = 0
		return "Nicht ganz, Max. Versuch es noch einmal!"
	var gleich: bool = not quiz.has(k)
	quiz[k] = 2 if gleich else 1
	if gleich:
		map.aicoins.dazu(QUIZ_COINS)
	map._rebuild_hand(true)
	return "Richtig! %s%s" % [QUIZ[jahr][4], "\n\nDafür bekommst du %s." % map.aicoins.text(QUIZ_COINS) if gleich else ""]

func welt_text(jahr: int) -> Array:
	var n: int = maxi(0, jahr - 1980)
	if n < PPM.size():
		return ["%d ppm" % int(round(PPM[n])), "Echte Messung: So viele von 1 Million Luftteilchen sind CO2. 1980 waren es 339. Das betrifft die ganze Erde."]
	return ["%d ppm (2025)" % int(round(PPM[-1])), "Der letzte echte Messwert. 1980 waren es 339. Wie es weitergeht, entscheiden wir alle."]

# ---- Technik-Linien ----
func linie_ids(k: String) -> Array:
	var l: Array = LINIEN[k][3].duplicate()
	l.sort_custom(func(a, b): return int(map.PRODUCT_YEAR[a]) < int(map.PRODUCT_YEAR[b]))
	return l

func linie_von(pid: String) -> String:
	for k in LINIEN:
		if pid in LINIEN[k][3]:
			return k
	return ""

func _vorgaenger(pid: String) -> int:
	var k := linie_von(pid)
	if k == "":
		return 0
	return mini(VORWISSEN_MAX, LINIEN[k][3].filter(func(p): return p != pid and p in map.researched and int(map.PRODUCT_YEAR[p]) <= int(map.PRODUCT_YEAR[pid])).size())

# Faktor fuer die Forschungszeit
func vorwissen(pid: String) -> float:
	return 1.0 - VORWISSEN * _vorgaenger(pid) / 100.0

# Zeile auf der Erfinden-Karte
func linie_text(pid: String) -> String:
	var k := linie_von(pid)
	if k == "":
		return ""
	var l := linie_ids(k)
	var n := _vorgaenger(pid)
	return "%s %s: Schritt %d von %d%s" % [LINIEN[k][0], LINIEN[k][1], l.find(pid) + 1, l.size(), ". Vorwissen: %d %% schneller" % (n * VORWISSEN) if n > 0 else ""]

# Alles bis heute, vom naechsten Schritt nur das Jahr
func linie_verlauf(k: String) -> String:
	var t: Array = []
	for p in linie_ids(k):
		var j: int = int(map.PRODUCT_YEAR[p])
		if j > map._year():
			t.append("🔒 ab %d" % j)
			break
		t.append("%s %s (%d)" % ["✔" if p in map.researched else "💡", map.PRODUCTS[p][0], j])
	return "  →  ".join(t)
