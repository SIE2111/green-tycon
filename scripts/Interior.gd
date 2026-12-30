extends CanvasLayer
const Stadt = preload("res://scripts/Stadt.gd")
const Stimme = preload("res://scripts/Stimme.gd")
# Innenraum eines Gebaeudes: Raum, eine Person und ein Gespraech mit Auswahl-Antworten.
# Platzhalter in Texten: {co2} = aktueller CO2-Wert, {geld} = Kapital.
# Neue Raeume: einfach in ROOMS einen Eintrag mit der Gebaeude-ID ergaenzen.

signal closed

const ROOMS := {
	"wohnzimmer": {
		"title": "Max' Wohnzimmer",
		"wall": Color(0.55, 0.45, 0.33), "floor": Color(0.36, 0.27, 0.18),
		"props": "🛋️  📚  🪴  🫖",
		"npc": "Max", "icon": "🎓", "color": Color(0.45, 0.85, 0.5),
		"greeting": "Endlich ein eigenes Wohnzimmer! Hier kommen mir die besten Ideen.",
		"options": [
			{"label": "Was macht mein Haus grün?", "reply": "Gute Dämmung hält die Wärme drinnen, und die Solarmodule liefern Strom. So brauche ich wenig Heizstoff."},
		],
	},
	"geheimlabor": {
		"title": "Geheimlabor im Keller",
		"wall": Color(0.2, 0.26, 0.3), "floor": Color(0.16, 0.18, 0.2),
		"props": "🧪  🔬  💻  ⚗️",
		"npc": "Max", "icon": "🎓", "color": Color(0.45, 0.85, 0.5),
		"greeting": "Pssst! Hier unten forsche ich an Dingen, die es noch fast nirgends gibt.",
		"options": [
			{"label": "Warum geheim?", "reply": "Brachvogel soll nichts abschauen, bevor es fertig ist. Danach darf es jeder wissen, damit die ganze Stadt etwas davon hat."},
		],
	},
	"altstadt_l": {
		"title": "Max' Bude",
		"wall": Color(0.45, 0.33, 0.25), "floor": Color(0.28, 0.2, 0.15),
		"props": "🛏️  📚  🕰️  ☎️",
		"npc": "Max", "icon": "🎓", "color": Color(0.45, 0.85, 0.5),
		"greeting": "Willkommen in meiner Bude! Viel Platz habe ich nicht, aber der Blick auf die graue Stadt erinnert mich jeden Morgen, warum ich das mache.",
		"options": [
			{"label": "Wie läuft das Studium?", "reply": "Morgens Physik und Energietechnik, nachmittags arbeite ich in der Werkstatt, und abends lese ich Schaltpläne. Müde bin ich, aber glücklich."},
			{"label": "Was ist unser Plan?", "reply": "Der CO2-Wert liegt bei {co2} Tonnen. Wir kaufen die alten Fabriken, wenn sie billig werden, bauen sie um und setzen auf Sonne, Wind und Recycling."},
			{"label": "Wie viel Geld haben wir?", "reply": "Im Moment {geld} Euro. Gib es klug aus. Umbauen ist meistens besser als Abreißen."},
			{"label": "Wie verdienen wir Geld?", "reply": "Drei Wege: Erstens mein Werkstatt-Job, das bringt 800 Euro im Monat. Wenn es knapp wird, kann ich zusätzlich in einer Fabrik arbeiten. Zweitens kaufen wir Gebäude, die gehören uns dann und bringen jeden Monat Geld. Und drittens erfinden wir etwas! In der Uni forschen wir an Solarmodulen, Windrädern und Akkus, und umgebaute Fabriken stellen sie her. Je mehr Menschen in Smogville wohnen, desto mehr verkaufen wir."},
			{"label": "Was sollen wir als Erstes tun?", "reply": "Geh in die Uni oder spare auf die Gewerbehalle, dort kannst du forschen und produzieren. Die erste Erfindung bringt Geld, davon kaufen wir die nächste Fabrik. Und gewinnen wir einen Umweltpreis, gibt es Preisgeld obendrauf!"},
		],
	},
	"uni": {
		"title": "Universität – Büro des Professors",
		"wall": Color(0.38, 0.4, 0.45), "floor": Color(0.25, 0.22, 0.2),
		"props": "📐  🔬  📖  🪑",
		"npc": "Professor Brandt", "icon": "🧑‍🏫", "color": Color(0.6, 0.75, 0.95),
		"greeting": "Guten Tag, Max! Schön, dass Sie sich für Wissenschaft interessieren. Setzen Sie sich. Sagen Sie mir, was Sie lernen oder erforschen möchten.",
		"options": [
			{"label": "Was lernt man hier?", "reply": "Photovoltaik, Wärmepumpen, später sogar Kernfusion. Aber alles der Reihe nach, das dauert Jahre."},
			{"label": "Kann uns die Uni helfen?", "reply": "Hier dürfen Sie forschen. Das schaltet neue Technik frei. Ab 2000 können Sie sogar selbst unterrichten, als Umwelt-Experte."},
			{"label": "Wie steht es um die Stadt?", "reply": "Der CO2-Wert liegt bei {co2} Tonnen. Jede saubere Anlage hilft."},
		],
	},
	"werkzeugladen": {
		"title": "Werkzeug-Laden",
		"wall": Color(0.5, 0.38, 0.24), "floor": Color(0.3, 0.22, 0.14),
		"props": "🔨  🪛  🔧  📦",
		"npc": "Verkäufer Fritz", "icon": "👴", "color": Color(0.9, 0.8, 0.4),
		"greeting": "Willkommen im Werkzeug-Laden! Schauen Sie sich in Ruhe um. Sagen Sie Bescheid, wenn Sie etwas brauchen.",
		"options": [
			{"label": "Was brauche ich fürs Labor?", "reply": "Einen Lötkolben für den Anfang. Später Messgeräte und bessere Werkbänke. Alles der Reihe nach."},
			{"label": "Wer kauft bei Ihnen?", "reply": "Bastler, Handwerker und neuerdings ein paar junge Erfinder. Sie sind der Erste, der gleich ein Labor baut!"},
		],
	},
	"greissler": {
		"title": "Greißler", "ersatz": "verkaufsladen", "npc_ersatz": "laden",
		"wall": Color(0.55, 0.45, 0.3), "floor": Color(0.36, 0.26, 0.16),
		"props": "🍎  🍞  🥕  🍲",
		"npc": "Greißlerin Resi", "icon": "👵", "color": Color(1.0, 0.85, 0.7),
		"greeting": "Grüß dich, Max! Hungrig siehst du aus. Bei mir gibt es alles frisch und fast ohne Verpackung.",
		"options": [
			{"label": "Woher kommt dein Gemüse?", "reply": "Vom Bauern vor der Stadt. Kurzer Weg, wenig Abgas. Und du bist zu Fuß da, das spart auch!"},
		],
	},
	"gewerbe": {
		"title": "Werkstatt",
		"wall": Color(0.35, 0.3, 0.28), "floor": Color(0.2, 0.2, 0.2),
		"props": "🔧  ⚙️  🔩  🪛",
		"npc": "Meister Hans", "icon": "🧑‍🔧", "color": Color(0.95, 0.75, 0.35),
		"greeting": "Hier wird noch echte Handarbeit gemacht. Keine Computer, keine Roboter, nur Muskeln und Verstand. Hast du etwas erfunden, das ich für dich bauen kann?",
		"options": [
			{"label": "Wie viel Dreck macht die Halle?", "reply": "Die alte Esse bläst ordentlich Ruß raus. Mit einem Filter wäre das schon viel besser."},
			{"label": "Brauchst du etwas?", "reply": "Neue Maschinen wären schön. Aber erst muss die Halle sauber werden."},
		],
	},
	"fabrik": {
		"title": "Alte Fabrik – Büro des Chefs",
		"wall": Color(0.4, 0.28, 0.22), "floor": Color(0.2, 0.18, 0.18),
		"props": "🏭  ⚙️  📋  🔥",
		"npc": "Chef Brachvogel", "icon": "🧔", "color": Color(0.95, 0.65, 0.3),
		"greeting": "Ah, der Student. Meine Zeit ist Geld. Wenn Sie etwas erfunden haben, das meine Fabrik bauen kann, zeigen Sie her. Sonst stehen Sie nur im Weg.",
		"options": [
			{"label": "Warum so viel Rauch?", "reply": "Rauch heißt Arbeit, junger Mann. Die Kessel brennen billige Kohle, und das bleibt vorerst so."},
			{"label": "Was passiert mit euren Jobs?", "reply": "Meine Leute haben Arbeit, solange die Maschinen laufen. Wer sauber umbauen will, soll mir erst zeigen, dass es sich rechnet."},
		],
	},
	"kraftwerk": {
		"title": "Kohlekraftwerk – Leitstand",
		"wall": Color(0.3, 0.32, 0.36), "floor": Color(0.15, 0.15, 0.17),
		"props": "📟  🔌  ⚡  🌡️",
		"npc": "Schichtleiter Otto", "icon": "🧑‍💼", "color": Color(0.7, 0.75, 0.9),
		"greeting": "Das ist der Leitstand. Aus unseren Schornsteinen kommt der meiste Rauch der Stadt. Fass bitte nichts an!",
		"options": [
			{"label": "Geht das auch sauberer?", "reply": "Wir haben 4 Kessel. Mit einem Filter an jedem kommt viel weniger Dreck heraus. Ganz sauber geht es nur mit Sonne, Wind und später Wasserstoff."},
			{"label": "Wem gehört das Kraftwerk?", "reply": "Viktor Brachvogel. Er verdient gut daran und will nichts ändern."},
		],
	},
	"rathaus": {
		"title": "Rathaus – Büro des Bürgermeisters",
		"wall": Color(0.45, 0.2, 0.22), "floor": Color(0.3, 0.2, 0.14),
		"props": "🖋️  📜  🕰️  🪑",
		"npc": "Bürgermeister Lindner", "icon": "🎩", "color": Color(0.95, 0.42, 0.42),
		"greeting": "Ah, der junge Max! Kommen Sie nur herein, nehmen Sie Platz. Smogville ist eine fleißige Stadt: Hier hat jeder Arbeit, und das ist mein ganzer Stolz.",
		"options": [
			{"label": "Wir müssen die Luft verbessern!", "reply": "Das ist nett gemeint, mein Junge. Aber sehen Sie: Die Fabriken geben den Leuten Arbeit und Brot. Arbeitsplätze sind wichtiger als gute Luft. Wer arbeitet, hat Geld für seine Familie."},
			{"label": "Es gibt auch saubere Technik.", "reply": "Sie sind ein Träumer, Max, das gefällt mir sogar! Träumen darf man ja. Nur bezahlt ein Traum keine Löhne. Kommen Sie wieder, wenn Sie etwas vorzeigen können."},
			{"label": "Das werden wir sehen.", "reply": "Hahaha, nur zu, junger Mann! Ich schaue Ihnen gern dabei zu. Aber vergessen Sie nicht: Hier zählt, was Arbeit bringt."},
		],
	},
	"recycling": {
		"title": "Recyclinghof-Büro", "im_bild": true,
		"wall": Color(0.35, 0.45, 0.35), "floor": Color(0.25, 0.2, 0.16),
		"props": "♻️  📦  ⚖️  🧤",
		"npc": "Frau Krause", "icon": "👩‍💼", "color": Color(0.6, 0.85, 0.6),
		"greeting": "Willkommen auf dem Recyclinghof! Wir sortieren Glas, Papier und Metall, damit weniger auf der Müllkippe landet.",
		"options": [
			{"label": "Was passiert mit dem Müll?", "reply": "Alles wird sortiert und wieder verkauft: Altpapier, Metall, Plastik. Was wiederverwendet wird, muss nicht neu hergestellt werden. Das spart viel Energie."},
			{"label": "Wie hilft das dem CO2?", "reply": "Jedes Jahr sinkt der CO2-Wert um ein Stück. Aktuell liegen wir bei {co2} Tonnen. Jede saubere Anlage hilft."},
			{"label": "Lohnt sich das Geld?", "reply": "Ja, wenn die Anlage dir gehört, bringt sie jedes Jahr Einnahmen. Du hast gerade {geld} Euro."},
		],
	},
	"altstadt_r": {
		"title": "Altstadt Ost – Max' Labor zur Untermiete",
		"wall": Color(0.55, 0.42, 0.35), "floor": Color(0.3, 0.22, 0.16),
		"props": "🗝️  🧶  🔬  🌱",
		"npc": "Frau Huber", "icon": "👵", "color": Color(1.0, 0.85, 0.75),
		"greeting": "Komm rein, Max! Ich hab in der Zeitung gelesen, was du alles für die Umwelt tust. Das begeistert mich! Und ich schätze den Mut von jungen Menschen, die etwas ändern wollen. Das Zimmer gehört jetzt dir. Ich bin jetzt viel bei meiner Schwester. Lüfte ordentlich, wenn du erfindest!",
		"options": [
			{"label": "Warum richtig lüften?", "reply": "Kurz alle Fenster ganz auf, das spart Heizwärme. Ein gekipptes Fenster kühlt stundenlang die Wand aus."},
			{"label": "Darf ich hier alles bauen?", "reply": "Solange nichts raucht und stinkt. Für die ganz großen Sachen brauchst du einmal ein eigenes Haus, Bub."},
		],
	},
	"altglas": {
		"title": "Altglas-Sammelstelle", "im_bild": true,
		"wall": Color(0.30, 0.50, 0.40), "floor": Color(0.25, 0.2, 0.16),
		"props": "🍾  🥃  🫙  ♻️",
		"npc": "Herr Brandl", "icon": "👨‍🔧", "color": Color(0.6, 0.85, 0.6),
		"greeting": "Grüß dich! Grünglas, Weißglas, Braunglas, hier kommt alles in den richtigen Container.",
		"options": [
			{"label": "Warum nach Farben trennen?", "reply": "Aus sortiertem Glas wird neues Glas, ohne Qualitätsverlust. Eine gemischte Tonne kann man nicht gut einschmelzen."},
			{"label": "Wie hilft das dem CO2?", "reply": "Jedes Jahr sinkt der CO2-Wert um ein Stück. Aktuell liegen wir bei {co2} Tonnen. Jede saubere Anlage hilft."},
			{"label": "Lohnt sich das Geld?", "reply": "Ja, wenn die Anlage dir gehört, bringt sie jedes Jahr Einnahmen. Du hast gerade {geld} Euro."},
		],
	},
	"kompost": {
		"title": "Kompostieranlage", "im_bild": true,
		"wall": Color(0.40, 0.32, 0.22), "floor": Color(0.25, 0.2, 0.16),
		"props": "🍂  🪱  🌱  🚜",
		"npc": "Frau Moos", "icon": "👩‍🌾", "color": Color(0.6, 0.85, 0.6),
		"greeting": "Hallo! Hier wird aus Laub und Küchenresten feinste Erde. Der Duft ist Geschmackssache!",
		"options": [
			{"label": "Was wird aus dem Kompost?", "reply": "Humus für Gärten und Felder. Die Bauern brauchen dann weniger Kunstdünger und der Boden wird gesünder."},
			{"label": "Wie hilft das dem CO2?", "reply": "Jedes Jahr sinkt der CO2-Wert um ein Stück. Aktuell liegen wir bei {co2} Tonnen. Jede saubere Anlage hilft."},
			{"label": "Lohnt sich das Geld?", "reply": "Ja, wenn die Anlage dir gehört, bringt sie jedes Jahr Einnahmen. Du hast gerade {geld} Euro."},
		],
	},
	"abgaspruef": {
		"title": "Abgas-Prüfstelle", "im_bild": true,
		"wall": Color(0.40, 0.40, 0.45), "floor": Color(0.25, 0.2, 0.16),
		"props": "🚗  📋  🔧  🌫️",
		"npc": "Herr Dr. Winter", "icon": "🧑‍🔬", "color": Color(0.6, 0.85, 0.6),
		"greeting": "Willkommen! Wir messen, was hinten aus dem Auspuff kommt. Wer zu dreckig ist, muss nachbessern.",
		"options": [
			{"label": "Was bringt die Prüfung?", "reply": "Dreckige Autos werden repariert oder bekommen Filter. Das macht die Luft in der Stadt spürbar besser."},
			{"label": "Wie hilft das dem CO2?", "reply": "Jedes Jahr sinkt der CO2-Wert um ein Stück. Aktuell liegen wir bei {co2} Tonnen. Jede saubere Anlage hilft."},
			{"label": "Lohnt sich das Geld?", "reply": "Ja, wenn die Anlage dir gehört, bringt sie jedes Jahr Einnahmen. Du hast gerade {geld} Euro."},
		],
	},
	"entschwefelung": {
		"title": "Entschwefelungsanlage", "im_bild": true,
		"wall": Color(0.38, 0.42, 0.50), "floor": Color(0.25, 0.2, 0.16),
		"props": "🧪  🏭  📟  🧯",
		"npc": "Frau Ingenieurin Sommer", "icon": "👩‍🔬", "color": Color(0.6, 0.85, 0.6),
		"greeting": "Schön, dass Sie da sind! Hier waschen wir den Schwefel aus dem Rauch, bevor er in die Luft kommt.",
		"options": [
			{"label": "Wozu das Ganze?", "reply": "Schwefel macht sauren Regen, der Bäume und Gebäude zerstört. Die Anlage wäscht ihn aus dem Rauch heraus."},
			{"label": "Wie hilft das dem CO2?", "reply": "Jedes Jahr sinkt der CO2-Wert um ein Stück. Aktuell liegen wir bei {co2} Tonnen. Jede saubere Anlage hilft."},
			{"label": "Lohnt sich das Geld?", "reply": "Ja, wenn die Anlage dir gehört, bringt sie jedes Jahr Einnahmen. Du hast gerade {geld} Euro."},
		],
	},
	"staubfilter": {
		"title": "Staubfilter-Anlage", "im_bild": true,
		"wall": Color(0.42, 0.40, 0.38), "floor": Color(0.25, 0.2, 0.16),
		"props": "🌫️  🧹  📊  ⚙️",
		"npc": "Herr Kurz", "icon": "👷", "color": Color(0.6, 0.85, 0.6),
		"greeting": "Hallo Max! Unser Filter fängt den Ruß und Staub aus den Schornsteinen.",
		"options": [
			{"label": "Wie funktioniert der Filter?", "reply": "Der Rauch strömt durch riesige Stoffschläuche. Der Staub bleibt hängen und die Luft wird sauberer."},
			{"label": "Wie hilft das dem CO2?", "reply": "Jedes Jahr sinkt der CO2-Wert um ein Stück. Aktuell liegen wir bei {co2} Tonnen. Jede saubere Anlage hilft."},
			{"label": "Lohnt sich das Geld?", "reply": "Ja, wenn die Anlage dir gehört, bringt sie jedes Jahr Einnahmen. Du hast gerade {geld} Euro."},
		],
	},
	"klaeranlage": {
		"title": "Kläranlage", "im_bild": true,
		"wall": Color(0.30, 0.45, 0.55), "floor": Color(0.25, 0.2, 0.16),
		"props": "💧  🧫  🔬  🐟",
		"npc": "Frau Dr. Wasser", "icon": "👩‍🔬", "color": Color(0.6, 0.85, 0.6),
		"greeting": "Willkommen in der Kläranlage! Hier wird Abwasser so sauber, dass der Fluss es verträgt.",
		"options": [
			{"label": "Wie wird das Wasser sauber?", "reply": "In großen Becken fressen Bakterien den Schmutz. Am Ende fließt klares Wasser zurück in den Fluss."},
			{"label": "Wie hilft das dem CO2?", "reply": "Jedes Jahr sinkt der CO2-Wert um ein Stück. Aktuell liegen wir bei {co2} Tonnen. Jede saubere Anlage hilft."},
			{"label": "Lohnt sich das Geld?", "reply": "Ja, wenn die Anlage dir gehört, bringt sie jedes Jahr Einnahmen. Du hast gerade {geld} Euro."},
		],
	},
	"fernwaerme": {
		"title": "Fernwärme-Station", "im_bild": true,
		"wall": Color(0.50, 0.32, 0.25), "floor": Color(0.25, 0.2, 0.16),
		"props": "♨️  🔧  🌡️  🏘️",
		"npc": "Herr Heiß", "icon": "👨‍🔧", "color": Color(0.6, 0.85, 0.6),
		"greeting": "Moin! Aus einem großen Kessel heizen wir viele Häuser auf einmal. Das ist sparsamer als lauter kleine Öfen.",
		"options": [
			{"label": "Was ist besser als viele Öfen?", "reply": "Eine große, moderne Anlage verbrennt effizienter und mit Filtern. Das spart Kohle und Ruß in jedem Haus."},
			{"label": "Wie hilft das dem CO2?", "reply": "Jedes Jahr sinkt der CO2-Wert um ein Stück. Aktuell liegen wir bei {co2} Tonnen. Jede saubere Anlage hilft."},
			{"label": "Lohnt sich das Geld?", "reply": "Ja, wenn die Anlage dir gehört, bringt sie jedes Jahr Einnahmen. Du hast gerade {geld} Euro."},
		],
	},
	"parkride": {
		"title": "Park-and-Ride-Bahnhof", "im_bild": true,
		"wall": Color(0.35, 0.40, 0.50), "floor": Color(0.25, 0.2, 0.16),
		"props": "🚉  🚌  🅿️  🎫",
		"npc": "Frau Fahrplan", "icon": "👩‍✈️", "color": Color(0.6, 0.85, 0.6),
		"greeting": "Herzlich willkommen! Auto abstellen, Zug nehmen und schon sind Sie in der Stadt.",
		"options": [
			{"label": "Warum Park-and-Ride?", "reply": "Weniger Autos in der Stadt heißt weniger Abgase und weniger Stau. Die Leute fahren trotzdem bequem."},
			{"label": "Wie hilft das dem CO2?", "reply": "Jedes Jahr sinkt der CO2-Wert um ein Stück. Aktuell liegen wir bei {co2} Tonnen. Jede saubere Anlage hilft."},
			{"label": "Lohnt sich das Geld?", "reply": "Ja, wenn die Anlage dir gehört, bringt sie jedes Jahr Einnahmen. Du hast gerade {geld} Euro."},
		],
	},
	"radweg": {
		"title": "Fahrrad-Zentrale", "im_bild": true,
		"wall": Color(0.35, 0.50, 0.40), "floor": Color(0.25, 0.2, 0.16),
		"props": "🚲  🛠️  🗺️  ⛑️",
		"npc": "Herr Speiche", "icon": "🚴", "color": Color(0.6, 0.85, 0.6),
		"greeting": "Hallo! Gute Wege fürs Rad machen das Fahren sicher. Und wer radelt, macht keinen Rauch.",
		"options": [
			{"label": "Wer fährt hier Rad?", "reply": "Schüler, Pendler und Einkäufer. Jede Fahrt auf dem Rad spart ein Auto und damit CO2."},
			{"label": "Wie hilft das dem CO2?", "reply": "Jedes Jahr sinkt der CO2-Wert um ein Stück. Aktuell liegen wir bei {co2} Tonnen. Jede saubere Anlage hilft."},
			{"label": "Lohnt sich das Geld?", "reply": "Ja, wenn die Anlage dir gehört, bringt sie jedes Jahr Einnahmen. Du hast gerade {geld} Euro."},
		],
	},
	"solarthermie": {
		"title": "Solarthermie-Büro", "im_bild": true,
		"wall": Color(0.55, 0.45, 0.25), "floor": Color(0.25, 0.2, 0.16),
		"props": "🌡️  ☀️  🚿  🏠",
		"npc": "Frau Sonnenschein", "icon": "👩‍🏫", "color": Color(0.6, 0.85, 0.6),
		"greeting": "Schön, dass Sie da sind! Die Röhren auf den Dächern machen aus Sonne warmes Wasser.",
		"options": [
			{"label": "Wie geht das ohne Strom?", "reply": "Die Sonne erhitzt Wasser in den Röhren. Das reicht für die Dusche und die Heizung und spart Kohle."},
			{"label": "Wie hilft das dem CO2?", "reply": "Jedes Jahr sinkt der CO2-Wert um ein Stück. Aktuell liegen wir bei {co2} Tonnen. Jede saubere Anlage hilft."},
			{"label": "Lohnt sich das Geld?", "reply": "Ja, wenn die Anlage dir gehört, bringt sie jedes Jahr Einnahmen. Du hast gerade {geld} Euro."},
		],
	},
	"kleinwasser": {
		"title": "Kleinwasserkraftwerk", "im_bild": true,
		"wall": Color(0.30, 0.42, 0.52), "floor": Color(0.25, 0.2, 0.16),
		"props": "🌊  ⚙️  ⚡  🐟",
		"npc": "Herr Strom", "icon": "👨‍🔧", "color": Color(0.6, 0.85, 0.6),
		"greeting": "Willkommen am Wehr! Der Fluss dreht unsere Turbine, Tag und Nacht, ganz ohne Rauch.",
		"options": [
			{"label": "Wie viel Strom macht das?", "reply": "Genug für mehrere Straßenzüge, und das mit sauberer Wasserkraft. Eine Fischtreppe schützt die Fische."},
			{"label": "Wie hilft das dem CO2?", "reply": "Jedes Jahr sinkt der CO2-Wert um ein Stück. Aktuell liegen wir bei {co2} Tonnen. Jede saubere Anlage hilft."},
			{"label": "Lohnt sich das Geld?", "reply": "Ja, wenn die Anlage dir gehört, bringt sie jedes Jahr Einnahmen. Du hast gerade {geld} Euro."},
		],
	},
	"giesserei": {
		"title": "Stahlwerk – Büro und Halle", "im_bild": true,
		"wall": Color(0.45, 0.32, 0.26), "floor": Color(0.3, 0.27, 0.25),
		"props": "🔥  ⚒️  🏗️  🧱",
		"npc": "Herr Eisenhart", "icon": "👨‍🏭", "color": Color(1.0, 0.8, 0.6),
		"greeting": "Na, Junge? Pass auf die Gussformen auf. Hier fließt Eisen mit über tausend Grad.",
		"options": [
			{"label": "Was wird hier gemacht?", "reply": "Wir schmelzen Schrott und gießen daraus Teile: Gullydeckel, Heizkörper, Maschinenteile. Altes Eisen wird also wieder zu etwas Neuem."},
			{"label": "Warum raucht es so?", "reply": "Der Ofen läuft mit Koks. Das kostet viel Luft: Ruß und CO2. Filter wären teuer, sagt Herr Brachvogel."},
			{"label": "Ginge das sauberer?", "reply": "Mit Rauchfiltern und einem Elektroofen, ja. Die Abwärme könnte sogar Häuser heizen. Aktuell liegen wir bei {co2} Tonnen CO2 in der Stadt."},
		],
	},
	"zementwerk": {
		"title": "Zementwerk – Leitstand", "im_bild": true,
		"wall": Color(0.55, 0.53, 0.5), "floor": Color(0.4, 0.39, 0.37),
		"props": "🏭  🧱  📊  🚚",
		"npc": "Frau Steinbach", "icon": "👷‍♀️", "color": Color(0.9, 0.9, 0.85),
		"greeting": "Hallo Max. Zieh lieber einen Helm an. Bei uns staubt es, aber ohne Zement steht kein Haus.",
		"options": [
			{"label": "Wie macht man Zement?", "reply": "Kalkstein und Ton kommen in den langen Drehofen und werden bei 1450 Grad gebrannt. Danach mahlen wir alles ganz fein."},
			{"label": "Warum so viel CO2?", "reply": "Zum einen heizen wir mit Kohle. Zum anderen gibt der Kalkstein beim Brennen selbst CO2 ab. Das ist das schwierige Problem."},
			{"label": "Ginge das sauberer?", "reply": "Staubfilter gehen bald. Irgendwann vielleicht Grüner Zement, wenn den jemand erfindet. Aktuell liegen wir bei {co2} Tonnen CO2 in der Stadt."},
		],
	},
	"glashuette": {
		"title": "Glashütte – Ofenraum", "im_bild": true,
		"wall": Color(0.45, 0.3, 0.22), "floor": Color(0.32, 0.26, 0.2),
		"props": "🔥  🍾  🏺  🪟",
		"npc": "Frau Kristall", "icon": "👩‍🏭", "color": Color(1.0, 0.85, 0.65),
		"greeting": "Komm rein, Max! Nur nicht zu nah an den Ofen. Willst du sehen, wie aus Sand Glas wird?",
		"options": [
			{"label": "Wie wird aus Sand Glas?", "reply": "Sand, Soda und Kalk schmelzen bei über 1400 Grad. Dann blase ich die zähe Masse mit der Pfeife in Form."},
			{"label": "Was ist mit Altglas?", "reply": "Altglas schmilzt leichter als Sand. Je mehr Scherben ich bekomme, desto weniger muss ich heizen."},
			{"label": "Kannst du auch Scheiben?", "reply": "Fensterscheiben ja. Und wenn du eines Tages Sonnenkollektoren erfindest, mache ich dir das Glas dafür."},
		],
	},
	"lagerhalle": {
		"title": "Lagerhalle klein", "im_bild": true,
		"wall": Color(0.55, 0.45, 0.35), "floor": Color(0.35, 0.33, 0.3),
		"props": "📦  📦  🛢️  🚚",
		"npc": "Paul", "icon": "👷", "color": Color(0.75, 0.85, 1.0),
		"greeting": "Hallo Chef! Ich passe auf deine Ware auf.",
		"options": [
			{"label": "Wie verkaufe ich die Ware?", "reply": "Das geht von selbst: Jeden Monat holen Kunden etwas ab. Je mehr Menschen in der Stadt leben, desto schneller."},
			{"label": "Was, wenn etwas liegen bleibt?", "reply": "Alte Erfindungen will irgendwann keiner mehr. Bestell lieber nicht zu viel davon."},
		],
	},
	"lager_gross": {
		"title": "Lagerhalle groß", "im_bild": true, "ersatz": "lagerhalle", "npc_ersatz": "lagerhalle",
		"wall": Color(0.55, 0.45, 0.35), "floor": Color(0.35, 0.33, 0.3),
		"props": "📦  📦  🛢️  🚚",
		"npc": "Bruno", "icon": "👷", "color": Color(0.75, 0.85, 1.0),
		"greeting": "Servus Chef! Hier ist Platz für die großen Lieferungen. Willst du sehen, was da ist?",
		"options": [
			{"label": "Warum so ein großes Lager?", "reply": "Wer viel auf einmal lagert, braucht weniger Fahrten. Ein voller Lastwagen verbraucht viel weniger Diesel als drei halb leere."},
			{"label": "Zählt das kleine Lager mit?", "reply": "Ja, alle deine Lager zählen zusammen."},
		],
	},
	"zentrallager": {
		"title": "Zentrallager", "im_bild": true, "ersatz": "lagerhalle", "npc_ersatz": "lagerhalle",
		"wall": Color(0.7, 0.75, 0.75), "floor": Color(0.5, 0.52, 0.52),
		"props": "🤖  📦  📦  🔋",
		"npc": "Technikerin Mira", "icon": "👩‍💻", "color": Color(0.8, 0.95, 1.0),
		"greeting": "Willkommen im Zentrallager, Max! Die Kräne arbeiten allein, ich passe nur auf.",
		"options": [
			{"label": "Wie findet der Roboter die Ware?", "reply": "Jede Kiste hat einen Strichcode. Der Computer merkt sich das Fach, und der Kran fährt genau dorthin."},
			{"label": "Was ist daran gut für die Umwelt?", "reply": "Hohe Regale brauchen wenig Boden. Und wenn ein Kran bremst oder eine Kiste absenkt, gewinnt er Strom zurück."},
		],
	},
	"saegewerk": {
		"title": "Sägewerk mit Holzplatz", "im_bild": true,
		"wall": Color(0.5, 0.4, 0.3), "floor": Color(0.45, 0.35, 0.25),
		"props": "🪵  🪛  🌲  🔥",
		"npc": "Sägemeister Sepp", "icon": "👨‍🌾", "color": Color(1.0, 0.9, 0.75),
		"greeting": "Servus Max! Bei uns kommt nur Holz aus dem Wald vor der Haustür auf den Holzplatz.",
		"options": [
			{"label": "Kann ich dir helfen?", "reply": "Gern! Arbeite bei mir mit, oder pflanz Bäume nach, der Auftrag hängt am Auftragsbrett 📋 oben rechts. Dafür schenke ich dir Holz. Damit baust du zum Beispiel die Fahrrad-Werkstatt oder den Flohmarkt billiger."},
			{"label": "Woher kommt das Holz?", "reply": "Aus nachhaltiger Forstwirtschaft: Für jeden gefällten Baum pflanzen die Förster einen neuen. Der Wald wächst so nach und speichert weiter CO2."},
			{"label": "Wozu ein Filter im Sägewerk?", "reply": "Beim Sägen fliegt feiner Holzstaub herum. Er schadet Lunge und Haut. Eine Absaugung fängt ihn gleich an der Säge ein."},
			{"label": "Was passiert mit den Sägespänen?", "reply": "Die pressen wir zu Pellets. Damit heizen viele Häuser, und das Heizöl bleibt im Boden."},
			{"label": "Warum Holz statt Beton?", "reply": "Ein Baum nimmt beim Wachsen CO2 auf, das bleibt im Holz gespeichert, solange das Haus steht. Zement dagegen setzt beim Brennen viel CO2 frei."},
		],
	},
	"technikwerk": {
		"title": "Technikwerk", "im_bild": true, "ersatz": "montagewerk", "npc_ersatz": "montagewerk",
		"wall": Color(0.5, 0.55, 0.5), "floor": Color(0.34, 0.34, 0.34),
		"props": "⚙️  🔩  🔧  🚜",
		"npc": "Vorarbeiterin Ida", "icon": "👩‍🔧", "color": Color(0.8, 1.0, 0.85),
		"greeting": "Chef, hier bauen wir Motoren, Kessel und Recycler. Was kommt zuerst?",
		"options": [
			{"label": "Was können wir bauen?", "reply": "Alles aus Stahl und Kunststoff: Heizkessel, Wärmetauscher, Biogas-Fermenter, Motoren, Recycler und Fahrzeuge. Elektrogeräte baut die große Montagehalle, Glas, Zement und Gussteile die Spezialwerke."},
			{"label": "Warum selbst bauen?", "reply": "Im eigenen Werk bleibt dir mehr Gewinn, und du entscheidest, woher das Material kommt. Mit grünem Material ist es sauberer und billiger."},
		],
	},
	"montage_klein": {
		"title": "Montagehalle klein", "im_bild": true, "ersatz": "montagewerk", "npc_ersatz": "montagewerk",
		"wall": Color(0.5, 0.55, 0.5), "floor": Color(0.34, 0.34, 0.34),
		"props": "🔩  🔧  💡  🚲",
		"npc": "Monteur Emil", "icon": "👨‍🔧", "color": Color(0.8, 1.0, 0.85),
		"greeting": "Hallo Chef! Werkbank frei, Schraubenschlüssel bereit. Was bauen wir?",
		"options": [
			{"label": "Was können wir bauen?", "reply": "Filter und die meisten deiner Erfindungen. Nur Autos, Busse und Züge sind zu groß für uns."},
			{"label": "Und wenn alles belegt ist?", "reply": "Dann erweitere die Halle, oder bau die große Montagehalle dazu."},
		],
	},
	"montagewerk": {
		"title": "Montagehalle groß", "im_bild": true,
		"wall": Color(0.5, 0.55, 0.5), "floor": Color(0.34, 0.34, 0.34),
		"props": "🔩  🔧  💡  🚲",
		"npc": "Vorarbeiterin Ida", "icon": "👩‍🔧", "color": Color(0.8, 1.0, 0.85),
		"greeting": "Chef, die Werkbänke sind bereit. Was bauen wir?",
		"options": [
			{"label": "Was können wir bauen?", "reply": "Filter und fast alle deine Erfindungen. Elektrogeräte wie Lampen, Solarrechner und Thermostate bringen ab 1990 doppelt so viel Gewinn."},
		],
	},
	"handelsfirma": {
		"title": "Import-Export-Firma", "im_bild": true, "ersatz": "lagerhalle",
		"wall": Color(0.5, 0.58, 0.62), "floor": Color(0.4, 0.33, 0.26),
		"props": "🌍  📦  🚢  ☎️",
		"npc": "Einkäufer Marco", "icon": "👨‍💼", "color": Color(1.0, 0.88, 0.6),
		"greeting": "Hallo Chef! Ich kenne Händler in der ganzen Welt. Was soll ich besorgen oder verkaufen?",
		"options": [
			{"label": "Was heißt Import und Export?", "reply": "Import heißt: Wir holen Ware aus einem anderen Land zu uns. Export heißt: Wir verkaufen unsere Ware in ein anderes Land."},
			{"label": "Wie verhandle ich gut?", "reply": "Du darfst bei jedem Geschäft einmal über den Einkauf und einmal über den Verkauf reden. Meistens klappt es. Geht es schief, wird der Preis etwas schlechter."},
			{"label": "Schiff oder Flugzeug?", "reply": "Schiff und Bahn brauchen drei Monate, sind aber viel sauberer. Das Flugzeug ist in einem Monat da, kostet mehr und pustet CO2 in die Luft."},
			{"label": "Was ist fairer Handel?", "reply": "Die Bauern bekommen einen guten Preis für ihre Arbeit. So können ihre Kinder zur Schule gehen, und die Felder werden geschont."},
		],
	},
	"verkaufsladen": {
		"title": "Verkaufsladen", "im_bild": true, "ersatz": "handelsfirma", "npc_ersatz": "laden",
		"wall": Color(0.62, 0.56, 0.45), "floor": Color(0.42, 0.33, 0.24),
		"props": "🏪  📦  🛒  💶",
		"npc": "Verkäufer Toni", "icon": "👨‍💼", "color": Color(1.0, 0.88, 0.7),
		"greeting": "Hallo Max! Der Laden läuft. Was im Lager liegt, verkaufe ich hier an die Leute aus der Stadt.",
		"options": [
			{"label": "Warum hier einkaufen?", "reply": "Was in der Stadt gebaut und verkauft wird, muss nicht weit gefahren werden. Kurze Wege sparen Sprit und CO2."},
			{"label": "Wie verkaufen wir noch mehr?", "reply": "Bau den Laden aus: Jede Stufe schafft mehr Stück im Monat. Und das Lager muss voll genug sein."},
		],
	},
	"forschungshalle": {
		"title": "Max' Forschungshalle – Windkanal", "im_bild": true,
		"wall": Color(0.5, 0.56, 0.62), "floor": Color(0.3, 0.3, 0.32),
		"props": "🌬️  🔬  💻  ✈️",
		"npc": "Dr. Luft", "icon": "👩‍🔬", "color": Color(0.8, 0.9, 1.0),
		"greeting": "Willkommen im Windkanal, Max! Hier testen wir, wie der Wind um Flügel und Windräder strömt, bevor etwas gebaut wird.",
		"options": [
			{"label": "Wozu ist ein Windkanal gut?", "reply": "Ein starker Ventilator bläst Luft über das Modell. Rauch macht die Strömung sichtbar. So bauen wir Flügel, die viel Strom machen und leise sind."},
			{"label": "Wie bekomme ich Mitarbeiter?", "reply": "Wähle hier „Mitarbeiter suchen“, dann gibst du eine Stellenanzeige auf. Nach etwa anderthalb Monaten meldet sich jemand. Wer einen Uni-Kurs gemacht hat, findet sofort Leute."},
			{"label": "Wie hilft das dem CO2?", "reply": "Bessere Windräder bringen mehr saubere Energie. Aktuell liegen wir bei {co2} Tonnen. Jede saubere Anlage hilft."},
		],
	},
	"maxlabor": {
		"title": "Max' Labor", "im_bild": true,
		"wall": Color(0.5, 0.56, 0.62), "floor": Color(0.3, 0.3, 0.32),
		"props": "🔬  💻  ⚗️  🔧",
		"npc": "Forscherin Lena", "icon": "👩‍🔬", "color": Color(0.8, 0.9, 1.0),
		"greeting": "Hallo Max! Schön, dass du da bist. Was erfinden wir heute?",
		"options": [
			{"label": "Wie geht es nach dem Erfinden weiter?", "reply": "Erst das Material besorgen, dann in deiner Montagehalle oder in einer Fabrik produzieren lassen, dann verkaufen."},
			{"label": "Warum erst im Labor testen?", "reply": "Fehler findet man am kleinen Modell. So landet weniger Material im Müll, und man braucht weniger Energie."},
		],
	},
	"werkhalle": {
		"title": "Werkhalle", "im_bild": true,
		"wall": Color(0.5, 0.56, 0.58), "floor": Color(0.36, 0.36, 0.36),
		"props": "⚙️  🔩  📦  🔧",
		"npc": "Meisterin Petra", "icon": "👩‍🏭", "color": Color(0.85, 1.0, 0.8),
		"greeting": "Moin Chef! Hier wird gebaut, was die Stadt sauberer macht. Solange genug Material da ist, läuft alles von allein.",
		"options": [
			{"label": "Woher kommt das Material?", "reply": "Das kaufst du bei anderen Werken in der Stadt: Stahl im Stahlwerk, Glas in der Glashütte, Kunststoff in der Alten Fabrik, Holz und Elektronik in der Gewerbehalle."},
			{"label": "Was ist ein Liefervertrag?", "reply": "Du sagst einmal Ja, und jeden Monat kommt genau so viel, wie alle deine Fabriken von diesem Stoff brauchen. Dann stehen die Maschinen nie still. Für einen Neubau kaufst du das Material einmal, dafür braucht es keinen Vertrag."},
			{"label": "Geht das auch grüner?", "reply": "Klar! Mit einer Altglas-Sammelstelle bekommt die Glashütte Scherben: Das Glas kostet nur die Hälfte und macht weniger CO2. Für Holz hilft eine Gärtnerei."},
		],
	},
	"forschungszentrum": {
		"title": "Forschungszentrum – Labor", "im_bild": true,
		"wall": Color(0.5, 0.56, 0.62), "floor": Color(0.3, 0.3, 0.32),
		"props": "🔬  💻  🌱  ⚗️",
		"npc": "Dr. Luft", "icon": "👩‍🔬", "color": Color(0.8, 0.9, 1.0),
		"greeting": "Schön, dass du da bist, Max! Hier arbeiten Leute aus allen Fächern zusammen an deinen Ideen.",
		"options": [
			{"label": "Was bringt mir das Zentrum?", "reply": "Alle Erfindungen sind ein Viertel schneller fertig. Viele Köpfe finden schneller eine Lösung als einer allein."},
			{"label": "Woran forscht ihr gerade?", "reply": "An allem, was der Stadt hilft: bessere Solarzellen, leise Windräder und Speicher für Ökostrom. Aktuell liegen wir bei {co2} Tonnen CO2."},
		],
	},
	"wind": {
		"title": "Windrad – Steuerraum", "im_bild": true,
		"wall": Color(0.55, 0.65, 0.75), "floor": Color(0.35, 0.35, 0.38),
		"props": "💨  ⚡  📈  🧭",
		"npc": "Frau Böe", "icon": "👩‍🔧", "color": Color(0.7, 0.9, 1.0),
		"greeting": "Willkommen im Windrad! Hier oben weht immer eine frische Brise. Der Wind macht den Strom ganz ohne Rauch.",
		"options": [
			{"label": "Wie macht ein Windrad Strom?", "reply": "Der Wind dreht die Flügel, die Flügel drehen einen Generator, und der macht Strom. Je windiger, desto mehr."},
			{"label": "Wie hilft das dem CO2?", "reply": "Jedes Jahr sinkt der CO2-Wert um ein Stück. Aktuell liegen wir bei {co2} Tonnen. Jede saubere Anlage hilft."},
			{"label": "Lohnt sich das Geld?", "reply": "Ja, wenn die Anlage dir gehört, bringt sie jedes Jahr Einnahmen. Du hast gerade {geld} Euro."},
		],
	},
}

var dash = null
const GeldFehlt = preload("res://scripts/GeldFehlt.gd")
var _room: Dictionary = {}
var _speech: Label
var _zieh_blase   # Sprechfeld verschieben (Ziehen.gd)
var _options: GridContainer
var _tween: Tween = null
var _stage_area: Control
var _max: Control
var _npc: Control = null
var _walk_tween: Tween = null
var _placed: bool = false
var _bid: String = ""

const MAX_TEX := "res://assets/max.png"
var fig_size: Vector2 = Vector2(80, 170)
const WALK_SPEED := 240.0

# Labor-Ausstattung (wird von BuildingMap vor open_room gesetzt)
var lab_level: int = 0
var umgezogen := ""   # Bude: hier war das Labor, der Satz sagt, wo es jetzt ist
var chef := false       # ab 1990 ist Max junger Unternehmer
var max_bild := MAX_TEX
var jahr: int = 1980
var villa: bool = false   # Max wohnt im Zukunftshaus: Wohnzimmer und Geheimlabor in modernerer Fassung (zimmer_<id>_villa.png)
var max_lauf: String = ""   # Muster der Laufbilder, z. B. res://assets/max_lauf_%d.png
var lab_title: String = ""
var erftest = null   # sagt, welche Erfindung ein Text nennt, und zeigt ihre Beschreibung
var huber_frei := false   # Frau Huber hat das Zimmer noch zu vermieten: Max verhandelt mit ihr
var lab_tools: Array = []   # Eintraege: [id, Name, Emoji]
# Zustand fuer Max' Wohnung (von BuildingMap gesetzt)
var ctx: Dictionary = {}          # visits, lab_seen, working, learning, skills, missing_tools
var invent_list: Array = []       # [pid, Name, Stunden, Kosten, fehlt-Text, Jahr]
var invent_leer := ""             # was Max sagt, wenn es gerade nichts zu erfinden gibt
var invent_extra: Array = []      # [Knopf, Text] fuer eingefallene Ideen, die man baut statt erfindet (Mini-Recycling-Station)
var invent_cb: Callable = Callable()
var zeit_cb: Callable = Callable()        # liefert "" oder den Grund, warum Max keine Zeit fuer Neues hat
var lic_list_cb: Callable = Callable()   # liefert [pid, Name, Preis, Anteil, gesperrt-bis, Jahresumsatz]
var lic_cb: Callable = Callable()
var sale_offer_cb: Callable = Callable()   # (pid, Preis) -> ["ok"|"counter", Preis]
var kauf_liste_cb: Callable = Callable()   # liefert [id, Name, Preis, Listenpreis]
var kauf_cb: Callable = Callable()         # (id, "kaufen"|"verhandeln") -> {text, preis, fertig}
var kauf_fokus: String = ""                # Grundstueck, ueber das Max verhandeln will
var _gehandelt: Dictionary = {}
var werk_titel: String = ""   # Werkhalle: welches Werk und was dort entsteht
var werk_satz: String = ""
var problem_cb: Callable = Callable()     # Problem beim Stadt-Projekt: [Text, gut, schlecht, warum] oder []
var entscheid_cb: Callable = Callable()   # (gut: bool) -> Antwort
var ausschreibung = null      # StadtProjekte.gd: Fragen zur Ausschreibung
var werk_z: Dictionary = {}   # Stand des Werks (WerkTexte.gd): umgebaut, Filter, wem es gehoert
var anruf := false            # Videoanruf: Max sitzt zu Hause und ist hier auf dem Bildschirm zu sehen (Videoanruf.gd)
var daheim_schirm := false    # zu Hause haengt der eigene Bildschirm an der Wand
var heim_bild: String = "altstadt_l"   # Zimmer hinter Max im Videoanruf
var _tv: Control = null
var buergermeister := false   # ab 2020: Max ist Buergermeister (Buergermeister.gd)
var pleite := false
var besuch: Dictionary = {}   # {"n": fruehere Besuche, "neu": "bau"|"land"|"erfindung"|"werkzeug"|""}
var _begruesst: bool = false
var angebote: Array = []   # {label, intro, list_cb -> [[id, Text, ok]], buy_cb(id) -> Text} oder {label, fenster(raum)}
var sale_done_cb: Callable = Callable()    # (pid, Preis) -> Text        # (pid, "annehmen"|"verhandeln") -> Text

static func has_room(building_id: String) -> bool:
	return ROOMS.has(building_id)

static func room_title(building_id: String) -> String:
	if ROOMS.has(building_id):
		var r: Dictionary = ROOMS[building_id]
		return String(r["title"])
	return ""

func open_room(building_id: String, dashboard) -> void:
	dash = dashboard
	_bid = building_id
	_room = ROOMS[building_id]
	if not werk_z.is_empty():
		_room = preload("res://scripts/WerkTexte.gd").raum(building_id, _room, werk_z)
	if building_id == "altstadt_r" and huber_frei:
		_room = _room.duplicate()
		_room["title"] = "Altstadt Ost – bei Frau Huber"
		_room["greeting"] = "Grüß dich, Max! Du suchst Platz für ein größeres Labor? Ich hätte ein Zimmer frei, hell und trocken. Setz dich, reden wir darüber."
		_room["options"] = [{"label": "Wofür brauche ich das Zimmer?", "reply": "In deiner Bude ist kein Platz für große Geräte. Mit dem Labor hier kannst du auch erfinden, was ab 1990 kommt."}] + _room["options"]
	elif building_id == "altstadt_r" and int(besuch.get("n", 0)) > 0:   # Frau Huber hat Max das Zimmer ueberlassen: jetzt ist es sein Labor
		_room = _room.duplicate()
		_room["title"] = "Max' Labor in der Altstadt"
		_room["npc"] = "Max"
		_room["greeting"] = "Mein Labor bei Frau Huber. Klein, aber hier entstehen meine Erfindungen."
		_room["options"] = []   # sie ist ja weg
	if buergermeister and building_id == "rathaus":
		_room = _room.duplicate()
		_room["title"] = "Rathaus – Dein Büro"
		_room["npc"] = "Frau Sommer"
		_room["icon"] = "👩‍💼"
		_room["npc_bild"] = "sommer"
		if ResourceLoader.exists("res://assets/zimmer_rathaus_max.png"):
			_room["bild"] = "rathaus_max"
		_room["greeting"] = "Guten Morgen, Herr Bürgermeister! Ihr Schreibtisch ist aufgeräumt. Was nehmen wir uns vor?"
		_room["options"] = [{"label": "Wie geht es der Stadt?", "reply": "Die Luft ist viel besser als früher. Jetzt müssen CO2 und Müll weiter runter."}, {"label": "Wo ist Herr Lindner?", "reply": "Abgewählt. Er hat seine Sachen gepackt."}]
	if building_id == "rathaus" and problem_cb.is_valid() and not (problem_cb.call() as Array).is_empty():
		_room = _room.duplicate()
		_room["greeting"] = "Gut, dass Sie da sind: Beim Stadt-Projekt gibt es ein Problem. Sie müssen entscheiden."
	elif building_id == "rathaus" and ausschreibung != null and ausschreibung.ausschreibung_offen():
		_room = _room.duplicate()
		_room["greeting"] = "Die Stadt vergibt ein Projekt: %s. Wollen Sie an der Ausschreibung teilnehmen?" % ausschreibung.naechstes()["name"]
	if pleite and building_id == "fabrik":
		_room = _room.duplicate()
		_room["greeting"] = "Alle Kunden sind weg. Ich bin pleite. Kaufen Sie das Ding halt."
	if werk_titel != "":
		_room = _room.duplicate()
		_room["title"] = werk_titel
	layer = 40
	_load_voice_setting()
	_build()
	_say(_greeting_text() + werk_satz)
	if kauf_fokus != "":
		call_deferred("_kauf_pick", kauf_fokus)

func _load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var t = load(path)
		if t is Texture2D:
			return t
	var abs_path: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img != null:
			return ImageTexture.create_from_image(img)
	return null

func _fill(text: String) -> String:
	var co2 := "?"
	var geld := "?"
	if dash != null:
		co2 = str(snappedf(dash.current_co2, 1.0))
		geld = str(snappedf(dash.player_capital, 1.0))
	return text.format({"co2": co2, "geld": geld})

# Manche Raeume nutzen das Bild eines anderen
func _bild_id() -> String:
	var id: String = String(_room.get("bild", _bid))
	if villa and (id == "wohnzimmer" or id == "geheimlabor") and ResourceLoader.exists("res://assets/zimmer_%s_villa.png" % id):
		return id + "_villa"
	return id

func _build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var wall := ColorRect.new()
	wall.color = _room["wall"]
	wall.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(wall)

	# Hintergrundbild des Raums, falls vorhanden: assets/zimmer_<Gebaeude-ID>.png
	var bg_tex: Texture2D = _load_tex("res://assets/zimmer_%s.png" % _bild_id())
	if bg_tex == null and _room.has("ersatz"):   # bis das eigene Bild da ist
		bg_tex = _load_tex("res://assets/zimmer_%s.png" % _room["ersatz"])
	if bg_tex != null:
		var bgr := TextureRect.new()
		bgr.texture = bg_tex
		bgr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bgr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bgr.set_anchors_preset(Control.PRESET_FULL_RECT)
		bgr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(bgr)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bottom: int = 0   # die Buehne reicht bis zum unteren Bildrand
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", bottom)
	root.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = ("💻 " if anruf else "") + String(_room["title"])
	title.add_theme_font_size_override("font_size", 26)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	title.add_theme_constant_override("outline_size", 8)
	vbox.add_child(title)

	_voice_btn = Button.new()
	_voice_btn.text = "🔊" if _voice_on else "🔇"
	_voice_btn.focus_mode = Control.FOCUS_NONE
	_voice_btn.tooltip_text = "Sprache an/aus"
	_voice_btn.custom_minimum_size = Vector2(56, 44)
	_voice_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_voice_btn.position = Vector2(-80, 16)
	_voice_btn.pressed.connect(_toggle_voice)
	root.add_child(_voice_btn)

	var props := Label.new()
	props.text = String(_room["props"])
	props.add_theme_font_size_override("font_size", 40)
	props.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	props.visible = bg_tex == null
	vbox.add_child(props)

	var pc: Color = _room["color"]
	var stage := PanelContainer.new()
	stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	var floor_style := StyleBoxFlat.new()
	var fl: Color = _room["floor"]
	floor_style.bg_color = Color(fl.r, fl.g, fl.b, 0.0 if bg_tex != null else 1.0)
	floor_style.set_corner_radius_all(12)
	stage.add_theme_stylebox_override("panel", floor_style)
	root.add_child(stage)
	root.move_child(stage, margin.get_index())   # Text und Auswahl liegen vor der Buehne
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Buehne: hier laeuft Max herum. Klick auf den Boden = Max geht dorthin.
	_stage_area = Control.new()
	_stage_area.custom_minimum_size = Vector2(0, 260)
	_stage_area.clip_contents = false
	_stage_area.gui_input.connect(_on_stage_input)
	stage.add_child(_stage_area)

	if _bid == "altstadt_l":
		_build_lab_corner()

	_max = _make_figure("👔" if chef else "🎓", max_bild, Color(0.45, 0.85, 0.5))
	_stage_area.add_child(_max)
	_baue_laufbild()
	_baue_schirm()
	# Neubau-Zimmer: Chef/Chefin ist schon im Zimmerbild gemalt, die extra Figur gibt es nur ohne Bild
	var im_bild: bool = bool(_room.get("im_bild", false)) and ResourceLoader.exists("res://assets/zimmer_%s.png" % _bild_id()) and not ResourceLoader.exists("res://assets/npc_%s.png" % _bild_id())
	if String(_room["npc"]) != "Max" and not im_bild:
		_npc = _make_figure(String(_room["icon"]), "res://assets/npc_%s.png" % (String(_room["npc_bild"]) if _room.has("npc_bild") else "laden" if _bid == "werkzeugladen" else (String(_room["npc_ersatz"]) if _room.has("npc_ersatz") and not ResourceLoader.exists("res://assets/npc_%s.png" % _bild_id()) else _bild_id())), pc)
		_stage_area.add_child(_npc)
		_npc.gui_input.connect(_on_npc_input)
		if _bid == "altstadt_r" and not huber_frei:   # Frau Huber begruesst Max einmal und geht dann zu ihrer Schwester
			var weg := create_tween()
			weg.tween_interval(9.0)
			weg.tween_property(_npc, "modulate:a", 0.0, 1.5)
			weg.tween_callback(func(): if is_instance_valid(_npc): _npc.visible = false)
	_stage_area.resized.connect(_place_figures)

	var bubble := PanelContainer.new()
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(bubble)
	bubble.z_index = 1
	_zieh_blase = preload("res://scripts/Ziehen.gd").new(bubble, "zimmer")
	vbox.sort_children.connect(_zieh_blase.anwenden)
	# Luecke bis unten: hier sieht man das Zimmer
	var luecke := Control.new()
	luecke.size_flags_vertical = Control.SIZE_EXPAND_FILL
	luecke.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bvbox := VBoxContainer.new()
	bubble.add_child(bvbox)
	var name_label := Label.new()
	name_label.text = String(_room["npc"])
	name_label.add_theme_font_size_override("font_size", 20)
	name_label.add_theme_color_override("font_color", pc)
	bvbox.add_child(name_label)
	_speech = Label.new()
	_speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_speech.custom_minimum_size = Vector2(0, 52)
	_speech.add_theme_font_size_override("font_size", 18)
	bvbox.add_child(_speech)

	_options = GridContainer.new()
	_options.columns = 2
	_options.add_theme_constant_override("h_separation", 8)
	_options.add_theme_constant_override("v_separation", 6)
	# Lange Listen scrollen; "Zurueck zur Stadt" bleibt immer sichtbar darunter
	var opt_scroll := ScrollContainer.new()
	opt_scroll.custom_minimum_size = Vector2(0, 150)
	opt_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	opt_scroll.custom_minimum_size.x = AUSWAHL_BREITE
	opt_scroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(luecke)
	_options.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opt_scroll.add_child(_options)
	vbox.add_child(_neben_schirm(opt_scroll))
	var leave := Button.new()
	leave.text = "❌ Auflegen" if anruf else "Zurück zur Stadt"
	leave.focus_mode = Control.FOCUS_NONE
	leave.custom_minimum_size = Vector2(AUSWAHL_BREITE, 0)
	leave.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	leave.pressed.connect(_leave)
	_knopf_lesbar(leave)
	vbox.add_child(_neben_schirm(leave))
	var unten := Control.new()
	unten.custom_minimum_size = Vector2(0, 10)
	unten.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(unten)
	_main_menu()

func _main_menu() -> void:
	if _bid == "altstadt_l":
		_home_menu()
	elif _bid == "fabrik":
		_fabrik_menu()
	elif _bid == "rathaus":
		_rathaus_menu()
	else:
		var entries: Array = _angebot_entries()
		for e in (kauf_liste_cb.call() if _bid == "glashuette" and kauf_liste_cb.is_valid() else []):
			var kid: String = String(e[0])
			entries.append(["🏷️ Glashütte kaufen · %d EUR" % int(e[2]), func(): _kauf_pick(kid)])
		for o in _room["options"]:
			var reply: String = o["reply"]
			entries.append([String(o["label"]), func(): _say(_fill(reply))])
		_set_options(entries)

# Erst reden, dann auswaehlen: Einkaufs-/Kurslisten gibt es nur im Gespraech mit der Person im Raum
func _angebot_entries() -> Array:
	var res: Array = []
	for a in angebote:
		var ad: Dictionary = a
		res.append([String(ad["label"]), func():
			if ad.has("fenster"):
				ad["fenster"].call(self)
			else:
				_angebot_zeigen(ad)])
	return res

func _angebot_zeigen(ad: Dictionary, text: String = "") -> void:
	var lst: Array = ad["list_cb"].call()
	_say(text if text != "" else (String(ad["intro_cb"].call()) if ad.has("intro_cb") else String(ad["intro"])))
	var entries: Array = []
	for it in lst:
		var iid: String = String(it[0])
		var b: Array = [String(it[1]), func():
			var t: String = String(ad["buy_cb"].call(iid))
			_angebot_zeigen(ad, t)]
		entries.append(b)
	entries.append(["« Zurück", _home_menu_back])
	_set_options(entries)
	# nicht leistbare Eintraege grau
	var n: int = 0
	for it in lst:
		if not bool(it[2]):
			var btn := _options.get_child(n) as Button
			var kosten: float = GeldFehlt.betrag(String(it[1]))
			if btn != null and _zu_teuer(kosten):   # Betrag ist rot, beim Klick sagt die Person, was fehlt
				GeldFehlt.faerbe(btn)
				for c in btn.pressed.get_connections():
					btn.pressed.disconnect(c["callable"])
				btn.pressed.connect(func():
					if _zu_teuer(kosten):
						_say(GeldFehlt.satz(kosten, dash.player_capital))
					else:   # inzwischen reicht es
						_angebot_zeigen(ad))
			elif btn != null:
				btn.disabled = true
				btn.add_theme_color_override("font_disabled_color", Color(0.85, 0.85, 0.82))   # vor dem Raumbild lesbar
		n += 1

func _zu_teuer(kosten: float) -> bool:
	return dash != null and kosten > 0.0 and float(dash.player_capital) < kosten

# Dunkler, fast undurchsichtiger Grund und helle Schrift: lesbar vor jedem Raumbild
func _knopf_lesbar(b: Button) -> void:
	for n in ["normal", "hover", "pressed", "disabled", "focus"]:
		var st := StyleBoxFlat.new()
		st.bg_color = {"normal": Color(0.11, 0.09, 0.07, 0.93), "hover": Color(0.24, 0.17, 0.08, 0.96), "pressed": Color(0.34, 0.23, 0.08, 0.97), "disabled": Color(0.11, 0.09, 0.07, 0.9), "focus": Color(0.11, 0.09, 0.07, 0.93)}[n]
		st.border_color = Color(0.85, 0.62, 0.25, 0.9) if n != "disabled" else Color(0.5, 0.42, 0.3, 0.8)
		st.set_border_width_all(2)
		st.set_corner_radius_all(6)
		st.content_margin_left = 10
		st.content_margin_right = 10
		st.content_margin_top = 5
		st.content_margin_bottom = 5
		b.add_theme_stylebox_override(n, st)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, Color(1, 1, 1))
	b.add_theme_color_override("font_disabled_color", Color(0.93, 0.9, 0.82))

# Auswahl-Knoepfe neu aufbauen; "Zurueck zur Stadt" steht immer am Ende
const AUSWAHL_BREITE := 600.0

func _set_options(entries: Array) -> void:
	for c in _options.get_children():
		_options.remove_child(c)
		c.queue_free()
	var gezeigt: Array = []
	for e in entries:
		var b := Button.new()
		b.text = String(e[0])
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(e[1])
		_knopf_lesbar(b)
		_options.add_child(b)
		var pid: String = erftest.pid_in(String(e[0])) if erftest != null else ""
		if pid != "" and not pid in gezeigt:   # je Erfindung ein „?“, auch wenn sie in mehreren Zeilen steht
			gezeigt.append(pid)
			_frage_knopf(b, pid)
		if e.size() > 2 and _zu_teuer(float(e[2])):   # dritter Wert = Preis
			GeldFehlt.faerbe(b)
	var laengste := 0
	for e in entries:
		laengste = maxi(laengste, String(e[0]).length())
	_options.columns = 2 if laengste <= 30 else 1
	var zeilen: int = ceili(entries.size() / float(_options.columns))
	(_options.get_parent() as ScrollContainer).custom_minimum_size.y = minf(270.0, zeilen * 41.0)

# Kleines rundes „?“ rechts im Knopf: zeigt Bild und Beschreibung der Erfindung (Wunsch des Nutzers 30.12.2026)
func _frage_knopf(b: Button, pid: String) -> void:
	for n in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.get_theme_stylebox(n).content_margin_right = 52
	var f := Button.new()
	f.text = "?"
	f.focus_mode = Control.FOCUS_NONE
	f.add_theme_font_size_override("font_size", 18)
	for n in ["normal", "hover", "pressed"]:
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.85, 0.62, 0.25) if n == "normal" else Color(1.0, 0.8, 0.4)
		st.set_corner_radius_all(15)
		f.add_theme_stylebox_override(n, st)
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		f.add_theme_color_override(c, Color(0.15, 0.1, 0.03))
	f.anchor_left = 1.0
	f.anchor_right = 1.0
	f.anchor_top = 0.5
	f.anchor_bottom = 0.5
	f.offset_left = -44
	f.offset_right = -8
	f.offset_top = -15
	f.offset_bottom = 15
	f.pressed.connect(func(): erftest.zeigen(pid))
	b.add_child(f)

const LAB_TALK := {
	1: "Geschafft, das Hobby-Labor steht! Ein Klapptisch unterm Dachfenster, ein Regal und Steckdosen. Jetzt fehlen noch Werkzeug und eine richtige Werkbank aus dem Laden, dann können wir erfinden.",
	2: "Stufe 2, das Werkstatt-Labor! Mehr Platz, mehr Strom und ein stabiler Arbeitstisch. Damit sind Erfindungen aus den Neunzigern möglich. Aber Werkzeug und Wissen brauchen wir trotzdem.",
	3: "Ein echtes Forschungslabor! Messtechnik, Abzug, ein eigener Starkstromanschluss und endlich ein eigenes Haus. Jetzt rücken die Erfindungen der 2000er in Reichweite.",
	4: "Das Hightech-Labor! Reinluft, Spezialmessgeräte, Datenleitungen. Wer hätte gedacht, dass alles mal auf einem Klapptisch angefangen hat.",
	5: "Das Spitzenlabor, besser geht es nicht. Jetzt hängt alles nur noch von unseren Ideen ab und davon, wie viele Stunden der Tag hat.",
}

# Kurze Begruessungen wie unter Menschen, ohne Kommentar zu Bau oder Kauf. Reihum je Besuch.
const GRUSS_SIE := ["Guten Tag, wie geht es Ihnen?", "Schön, Sie zu sehen. Was haben Sie für mich?", "Was führt Sie zu mir?", "Wie kann ich helfen?"]
const GRUSS_DU := ["Hallo Max, wie geht's dir?", "Servus Max! Was hast du für mich?", "Schön, dich zu sehen. Was gibt's Neues?", "Na, Max, wie läuft's?"]
const GRUSS_EIGEN := {
	"rathaus": ["Sie schon wieder. Fassen Sie sich kurz.", "Ich habe zu tun. Was gibt es?", "Na, was wollen Sie diesmal?"],
	"fabrik": ["Der Student. Was wollen Sie?", "Zeit ist Geld. Reden Sie.", "Haben Sie was für mich? Aber schnell."],
}

# Im Videoanruf: niemand kommt herein oder nimmt Platz
const GRUSS_ANRUF_SIE := ["Guten Tag! Ich sehe und höre Sie gut. Worum geht es?", "Schön, dass Sie anrufen. Wie kann ich helfen?", "Das Bild ist ganz scharf. Was haben Sie für mich?"]
const GRUSS_ANRUF_DU := ["Hallo Max! Ich sehe dich gut. Was gibt's?", "Servus Max! Schön, dass du anrufst.", "Na, Max, gemütlich zu Hause? Was brauchst du?"]

# Bildschirm im Raum; zu Hause haengt er an der Wand (die Villa hat schon gemalte)
func _baue_schirm() -> void:
	if not anruf and not (daheim_schirm and SCHIRM_WAND.has(_bild_id())):
		return
	_tv = preload("res://scripts/Videoanruf.gd").new()
	_tv.max_tex = _load_tex(max_bild)
	_tv.fertig = _load_tex(max_bild.replace("/max_", "/anruf_"))
	_tv.zimmer = _load_tex("res://assets/zimmer_%s.png" % heim_bild)
	_tv.an_wand = not anruf
	_stage_area.add_child(_tv)
	_stage_area.move_child(_tv, 0)
	_max.visible = not anruf

const SCHIRM_WAND := {"wohnzimmer": Rect2(0.468, 0.25, 0.112, 0.112)}   # Platz im Zimmerbild

func _schirm_platz() -> void:
	if _tv == null:
		return
	var s: Vector2 = _stage_area.size
	if _tv.an_wand:   # Zimmerbild fuellt den Schirm (KEEP_ASPECT_COVERED), der Bildschirm haengt mit
		var bild: Vector2 = _load_tex("res://assets/zimmer_%s.png" % _bild_id()).get_size()
		var ganz: Vector2 = get_viewport().get_visible_rect().size
		var m: float = maxf(ganz.x / bild.x, ganz.y / bild.y)
		var r: Rect2 = SCHIRM_WAND[_bild_id()]
		_tv.position = (ganz - bild * m) / 2.0 + r.position * bild * m - _stage_area.global_position
		_tv.size = r.size * bild * m
		return
	var b: float = minf(s.x * 0.37, s.y * 0.92)
	var oben: float = clampf(s.y * 0.94 - b * 9.0 / 16.0 - s.y * 0.17, s.y * 0.2, s.y * 0.6)
	_tv.position = Vector2(s.x * 0.025, oben)
	_tv.size = Vector2(b, _fuss_y() - oben)
	for m in _daneben:
		m.add_theme_constant_override("margin_left", int(_tv.position.x + b + 14.0 - 24.0))

# Im Videoanruf steht die Auswahl rechts neben dem Bildschirm, sonst verdeckt sie Max
var _daneben: Array = []
const ANRUF_BREITE := 510.0

func _neben_schirm(c: Control) -> Control:
	if not anruf:
		return c
	c.custom_minimum_size.x = ANRUF_BREITE
	c.size_flags_horizontal = Control.SIZE_FILL
	var m := MarginContainer.new()
	m.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	_daneben.append(m)
	return m

# Wer Unternehmer ist, wird nicht mehr "Student" genannt
func _greeting_text() -> String:
	var s: String = _greeting_roh()
	if chef:
		for p in [["Ah, der Student.", "Ah, der junge Unternehmer."], ["Der Student.", "Der junge Unternehmer."], ["Ein Student in meinem Büro?", "Ein junger Unternehmer in meinem Büro?"]]:
			s = s.replace(p[0], p[1])
	return s

func _greeting_roh() -> String:
	if _bid == "altstadt_l" and umgezogen != "":   # Wunsch des Nutzers 30.12.2026
		_begruesst = true
		return "Hier war mein altes Labor, ich bin schon umgezogen. " + umgezogen + " Komm, gehen wir hin!"
	if bool(_room.get("gruss_immer", false)) and not _begruesst:   # umgebautes Werk: man soll merken, dass es jetzt sauber ist
		_begruesst = true
		return String(_room["greeting"])
	if _bid != "altstadt_l" and String(_room["npc"]) == "Max":   # allein zu Hause gruesst man sich nicht selbst
		if int(besuch.get("n", 0)) == 0 and not _begruesst:
			_begruesst = true
			return String(_room["greeting"])
		_begruesst = true
		return "Was mache ich als Nächstes?"
	if anruf and not String(_room["greeting"]).begins_with("Gut, dass Sie da sind") and not String(_room["greeting"]).begins_with("Die Stadt vergibt"):
		var wie: Array = GRUSS_ANRUF_SIE if String(_room["greeting"]).contains(" Sie") or buergermeister and _bid == "rathaus" else GRUSS_ANRUF_DU
		_begruesst = true
		return String(wie[int(besuch.get("n", 0)) % wie.size()])
	if _bid != "altstadt_l":
		var n: int = int(besuch.get("n", 0))
		if n == 0 and not _begruesst:
			_begruesst = true
			return String(_room["greeting"])   # die ganze Vorstellung nur beim ersten Mal
		var satz: Array = GRUSS_SIE if String(_room["greeting"]).contains(" Sie") else GRUSS_DU
		if GRUSS_EIGEN.has(_bid) and not (buergermeister and _bid == "rathaus") and not (_bid == "fabrik" and (pleite or bool(werk_z.get("mein", false)))):
			satz = GRUSS_EIGEN[_bid]
		var welcher: int = (n + (1 if _begruesst else 0)) % satz.size()
		_begruesst = true
		return String(satz[welcher])
	if _begruesst:
		return "Was machen wir als Nächstes?"
	_begruesst = true
	var lvl: int = lab_level
	var seen: int = int(ctx.get("lab_seen", 0))
	var visits: int = int(ctx.get("visits", 0))
	if visits == 0:
		return String(_room["greeting"]) + " Wenn wir wirklich etwas erfinden wollen, brauche ich zuerst ein Labor."
	if lvl > seen and LAB_TALK.has(lvl):
		return _hobby_labor_text() if lvl == 1 else String(LAB_TALK[lvl])
	if lvl == 0:
		return "Schön, dass du da bist. Ohne Labor kann ich nichts erfinden. Richte es unter „Labor“ ein, das kostet 400 Euro. Danach brauchen wir Werkzeug aus dem Laden."
	var w: String = String(ctx.get("working", ""))
	if w != "":
		return "Ich bin mitten in der Arbeit: " + w + " Frag mich ruhig, was als Nächstes dran ist."
	return "Das Labor ist Stufe %d (%s). Es läuft gerade nichts. Was erfinden wir als Nächstes?" % [lvl, lab_title]

func _home_menu() -> void:
	var entries: Array = _angebot_entries()   # z. B. die Erfindung, wegen der Max hergekommen ist
	if umgezogen == "":
		entries.append(["💡 Was erfinden wir?", _invent_menu])
	entries.append(["💰 Wem verkaufen wir das?", func(): _say("Das besprichst du persönlich mit Herrn Brachvogel, dem Chef der Alten Fabrik, in seinem Büro. Er baut aber nur, was in seine Hallen passt: Dinge aus Metall, Motor, Akku oder Solarzelle. Keine Software, kein Gartenzeug. Und er zahlt entweder einen Anteil vom Umsatz oder einmalig einen Preis, den du nennst.")])
	if umgezogen == "":
		entries.append(["Wie sieht es im Labor aus?", func(): _say(_lab_status())])
	entries.append(["Wie läuft das Studium?", func(): _say(_study_text())])
	for o in _room["options"]:
		var lbl: String = String(o["label"])
		if lbl.begins_with("Wie läuft das Studium") or lbl.begins_with("Was sollen wir"):
			continue
		var reply: String = o["reply"]
		entries.append([lbl, func(): _say(_fill(reply))])
	if umgezogen == "":
		entries.append(["Was sollen wir als Erstes tun?", func(): _say(_next_step_text())])
	_set_options(entries)

func _lab_status() -> String:
	if lab_level == 0:
		return "Noch gibt es kein Labor, nur meine Bude. Unter „Labor“ kostet Stufe 1 nur 400 Euro."
	var names: Array = []
	for t in lab_tools:
		names.append(String(t[1]))
	var tools_txt: String = "noch kein Werkzeug" if names.is_empty() else ", ".join(names)
	return "Labor Stufe %d (%s). Werkzeug: %s. Mehr gibt es im Werkzeug-Laden unter „Shop“." % [lab_level, lab_title, tools_txt]

func _study_text() -> String:
	var sk: Array = ctx.get("skills", [])
	var ln: Array = ctx.get("learning", [])
	var t: String = "Ich kann schon: " + (", ".join(sk) if not sk.is_empty() else "noch nicht viel") + "."
	if not ln.is_empty():
		t += " Gerade lerne ich: " + ", ".join(ln) + ". Das kostet mich täglich Stunden."
	else:
		t += " Neue Fächer belege ich an der Uni" + (", oder ich mache ein Praktikum in der Alten Fabrik." if jahr < 1990 else ".")
	return t

# Nur nennen, was wirklich noch fehlt
func _hobby_labor_text() -> String:
	var bank: bool = lab_tools.any(func(t): return String(t[0]) == "werkbank")
	var werkzeug: bool = lab_tools.any(func(t): return String(t[0]) != "werkbank")
	var anfang := "Geschafft, das Hobby-Labor steht! Ein Klapptisch unterm Dachfenster, ein Regal und Steckdosen."
	if bank and werkzeug:
		return anfang.replace("Ein Klapptisch", "Deine Werkbank") + " Werkbank und Werkzeug haben wir schon. Dann können wir erfinden!"
	if bank:
		return anfang.replace("Ein Klapptisch", "Deine Werkbank") + " Jetzt fehlt noch Werkzeug aus dem Laden, dann können wir erfinden."
	if werkzeug:
		return anfang + " Werkzeug haben wir schon. Jetzt fehlt noch eine richtige Werkbank aus dem Laden."
	return String(LAB_TALK[1])

func _next_step_text() -> String:
	if lab_level == 0:
		return "Erst das Labor einrichten (400 Euro), dann im Laden einen Lötkolben kaufen. Danach erfinden wir die Solar-Taschenlampe, die bringt das erste Geld."
	if lab_tools.is_empty():
		return "Wir haben ein Labor, aber keine Werkzeuge. Im Werkzeug-Laden ein Lötkolben-Set, dann können wir loslegen."
	return "Such dir unter „Was erfinden wir?“ etwas aus. Vom Verkauf kaufen wir Grundstücke und bauen saubere Anlagen."

func _rathaus_menu() -> void:
	var entries: Array = _angebot_entries()
	if problem_cb.is_valid() and not (problem_cb.call() as Array).is_empty():
		entries.push_front(["⚠️ Problem beim Projekt", _problem_menu])
	if ausschreibung != null and ausschreibung.ausschreibung_offen():
		entries.push_front(["📝 Ausschreibung " + ("fortsetzen" if ausschreibung.angefangen() else "starten"), _ausschreibung_menu])
	entries.append_array(_nochmal_eintrag())
	entries.append(["🏷️ Grundstück oder Gebäude kaufen", _kauf_menu])
	for o in _room["options"]:
		var reply: String = o["reply"]
		entries.append([String(o["label"]), func(): _say(_fill(reply))])
	_set_options(entries)

# Ausschreibung fuer ein Stadt-Projekt (Wunsch des Nutzers 27.12.2026): Projekt und Arbeiten erklaeren, Regeln, dann Frage um Frage
func _ausschreibung_menu() -> void:
	var f: Dictionary = ausschreibung.frage()
	if f.is_empty():
		_home_menu_back()
		return
	if ausschreibung.angefangen():
		_ausschreibung_frage("")
		return
	_say(String(ausschreibung.AUFTRAG[f["projekt"]["id"]][0]))
	_set_options([["▶ Was ist zu tun?", _ausschreibung_arbeit], ["« Zurück", _home_menu_back]])

# Nicht genug richtig: die zweite Chance gibt es fuer AI-Coins gleich, sonst in einem Monat
func _nochmal_eintrag() -> Array:
	if ausschreibung == null or ausschreibung.wartezeit() <= 0.0:
		return []
	return [["📝 " + tr("Ausschreibung") + ": " + tr(ausschreibung.map.erftest.NOCHMAL), func():
		if ausschreibung.gleich_nochmal():
			_ausschreibung_frage("")
		else:
			_say("Dir fehlen %d AI-Coins. Hol dir neue beim Knopf „AI-Coins“." % (ausschreibung.map.erftest.NOCHMAL_COINS - ausschreibung.map.aicoins.coins))]]

func _ausschreibung_arbeit() -> void:
	var t: String = tr("Das ist zu tun:")
	var i := 0
	for a in ausschreibung.AUFTRAG[ausschreibung.frage()["projekt"]["id"]][1]:
		i += 1
		t += "\n%d. %s%s" % [i, tr(a), "" if a.ends_with("?") else "."]
	_say(t)
	_set_options([["▶ Weiter", _ausschreibung_regeln], ["« Zurück", _home_menu_back]])

func _ausschreibung_regeln() -> void:
	var f: Dictionary = ausschreibung.frage()
	var wer: String = "Auch der Bürgermeister muss sich bewerben. " if buergermeister else ""
	_say(wer + "%s: Ich stelle %d Fragen, %d müssen richtig sein. Dann gehört das Projekt Ihnen." % [f["projekt"]["name"], f["von"], f["noetig"]] + (" Das ist Ihre letzte Chance." if int(f["versuch"]) > 1 else ""))
	_set_options([["▶ Los geht's", _ausschreibung_frage.bind("")], ["« Zurück", _home_menu_back]])

func _ausschreibung_frage(vorweg: String) -> void:
	var f: Dictionary = ausschreibung.frage()
	if f.is_empty():
		_home_menu_back()
		return
	_say(vorweg + tr("Frage %d von %d") % [f["nr"], f["von"]] + "  ·  " + tr(f["thema"]) + "  ·  " + tr("%d richtig") % f["gut"] + "\n" + f["frage"])
	var entries: Array = []
	for i in f["antworten"].size():
		var gut: bool = i == 0
		entries.append([String(f["antworten"][i]), func(): _ausschreibung_antwort(f, gut)])
	entries.shuffle()
	if ausschreibung.joker_geht():
		entries.append([ausschreibung.map.erftest.JOKER, func():
			ausschreibung.joker()
			_ausschreibung_frage("")])
	_set_options(entries)

func _ausschreibung_antwort(f: Dictionary, gut: bool) -> void:
	var ende: String = ausschreibung.antworte(gut)
	var hinweis: String = "" if gut else tr("Falsch. Richtig ist: %s.") % String(f["antworten"][0]).trim_suffix(".") + " " + String(f["warum"])
	if ende != "":
		_say((hinweis + "\n" if hinweis != "" else "") + tr(ende))
		_set_options(_nochmal_eintrag() + [["« Zurück", _home_menu_back]])
	elif gut:
		_ausschreibung_frage(tr("Richtig!") + " ")
	else:
		_say(hinweis)
		_set_options([["▶ Nächste Frage", _ausschreibung_frage.bind("")]])

func _problem_menu() -> void:
	var p: Array = problem_cb.call()
	if p.is_empty():
		_home_menu_back()
		return
	_say(String(p[0]) + (" Was meinen Sie?" if p.size() > 4 else " Was tun wir?"))
	var entries: Array = []
	for i in [1, 2, 4]:
		if i >= p.size():
			continue
		var gut: bool = i == 1
		entries.append([String(p[i]), func():
			_say(String(entscheid_cb.call(gut)))
			_set_options([["« Zurück", _home_menu_back]])])
	entries.shuffle()
	_set_options(entries)

func _kauf_menu() -> void:
	var lst: Array = kauf_liste_cb.call() if kauf_liste_cb.is_valid() else []
	if lst.is_empty():
		_say("Ich habe nichts mehr zu verkaufen. Es gehört alles schon Ihnen oder jemand anderem.")
		return
	_say(_kauf_frage())
	var entries: Array = []
	for e in lst:
		var kid: String = String(e[0])
		entries.append(["%s · %d EUR" % [e[1], int(e[2])], func(): _kauf_pick(kid), float(e[2])])
	entries.append(["« Zurück", _home_menu_back])
	_set_options(entries)

func _kauf_frage() -> String:
	if _bid == "fabrik" and bool(werk_z.get("mein", false)):
		return "Brachvogel verkauft jetzt über mich. Das hier ist noch zu haben."
	if _bid == "fabrik":
		return "Sie wollen kaufen? Das lässt sich hören. Hier ist, was mir gehört und ich zu verkaufen bereit bin. Alles hat seinen Preis."
	return "Sie interessieren sich für Grundstücke der Stadt? Das lässt sich einrichten. Hier ist die Liste, die Preise sind amtlich."

func _kauf_pick(kid: String) -> void:
	var e: Array = []
	for it in (kauf_liste_cb.call() if kauf_liste_cb.is_valid() else []):
		if String(it[0]) == kid:
			e = it
	if e.is_empty():
		if _bid != "glashuette":
			_kauf_menu()
		return
	var preis: int = int(e[2])
	if _bid == "glashuette":
		_say("Meine Glashütte? Ich werde nicht jünger. Für %d Euro gehört sie dir, und ich bleibe am Ofen." % preis)
	elif _bid == "fabrik" and bool(werk_z.get("mein", false)):
		_say("%s kostet %d Euro. Sie können gleich zahlen oder verhandeln." % [e[1], preis])
	elif _bid == "fabrik":
		_say("%s? Ein feines Stück, das gebe ich nur ungern her. %d Euro. Das ist ein fairer Preis, junger Mann." % [e[1], preis])
	else:
		_say("%s gehört der Stadt. Der Preis liegt bei %d Euro. Sie können zahlen oder verhandeln, aber erwarten Sie nicht zu viel." % [e[1], preis])
	var entries: Array = []
	entries.append(["Kaufen für %d EUR" % preis, func(): _kauf_go(kid, "kaufen"), preis])
	if not _gehandelt.has(kid):
		entries.append(["Verhandeln (Rabatt möglich)", func(): _kauf_go(kid, "verhandeln")])
	entries.append(_kauf_zurueck())
	_set_options(entries)

func _kauf_zurueck() -> Array:
	return ["« Zurück", _home_menu_back] if _bid == "glashuette" else ["« Andere Liste", _kauf_menu]

func _kauf_go(kid: String, mode: String) -> void:
	var r: Dictionary = kauf_cb.call(kid, mode) if kauf_cb.is_valid() else {}
	if r.is_empty():
		return
	_say(String(r["text"]))
	if mode == "verhandeln":
		_gehandelt[kid] = true
	if bool(r["fertig"]):
		var entries: Array = [_kauf_zurueck()] if _bid == "glashuette" else [["« Weitere Liste ansehen", _kauf_menu]]
		_set_options(entries)
		return
	# Noch nicht gekauft: Auswahl mit neuem Preis wieder zeigen
	var preis: int = int(r["preis"])
	var entries2: Array = []
	entries2.append(["Kaufen für %d EUR" % preis, func(): _kauf_go(kid, "kaufen"), preis])
	if not _gehandelt.has(kid):
		entries2.append(["Verhandeln (Rabatt möglich)", func(): _kauf_go(kid, "verhandeln")])
	entries2.append(_kauf_zurueck())
	_set_options(entries2)

func _fabrik_menu() -> void:
	var entries: Array = _angebot_entries()
	var mein: bool = bool(werk_z.get("mein", false))   # Brachvogel ist weg, das Werk gehoert Max
	if not mein or (kauf_liste_cb.is_valid() and not (kauf_liste_cb.call() as Array).is_empty()):
		entries.append(["🏷️ Grundstück oder Gebäude kaufen", _kauf_menu])
	if mein:
		for o in _room["options"]:
			var antwort: String = o["reply"]
			entries.append([String(o["label"]), func(): _say(_fill(antwort))])
		_set_options(entries)
		return
	entries.append(["💡 Erfindung anbieten", _license_menu])
	entries.append(["Was baut die Fabrik?", func(): _say("Alles mit Metall, Motor, Akku oder Solarzelle: Lampen, Fahrräder, Lader, Kocher und dergleichen, wenn sie sich in Massen verkaufen lassen. Software, Gartenbedarf und Papier nicht.")])
	for o in _room["options"]:
		var reply: String = o["reply"]
		entries.append([String(o["label"]), func(): _say(_fill(reply))])
	_set_options(entries)

func _license_menu() -> void:
	var lst: Array = lic_list_cb.call() if lic_list_cb.is_valid() else []
	if lst.is_empty():
		_say("Sie haben noch nichts erfunden? Dann kommen Sie wieder, wenn Sie etwas in der Hand haben. Ich kaufe keine Ideen, nur fertige Dinge.")
		return
	_say("Zeigen Sie her. Ich baue etwa 100 Stück im Jahr, von teuren Dingen weniger, und nur was in meine Hallen passt. Entweder ein Anteil vom Umsatz, üblich sind 10 Prozent, oder Sie verkaufen mir die Rechte ganz. Was haben Sie?")
	var entries: Array = []
	for it in lst:
		var e: Array = it
		var pid: String = String(e[0])
		var rate: float = float(e[3])
		var lbl: String
		if String(e[8]) != "":
			entries.append(["✖ %s · nichts für uns" % e[1], func(): _say(String(e[8]))])
		elif float(e[6]) > 0.0:
			entries.append(["✔ %s · verkauft für %d EUR" % [e[1], int(e[6])], func(): _say("%s gehört mir bereits, ich habe Ihnen dafür %d Euro gezahlt." % [e[1], int(e[6])])])
		elif rate > 0.0:
			entries.append(["✔ %s · Vertrag %d %%" % [e[1], int(rate * 100.0)], func(): _say("Für %s haben wir einen Vertrag: %d Prozent vom Umsatz, etwa %d Euro jeden Monat." % [e[1], int(rate * 100.0), int(float(e[5]) * rate / 12.0)])])
		else:
			entries.append(["%s · 10 %% = %d € im Monat" % [e[1], int(float(e[5]) * 0.1 / 12.0)], func(): _license_pick(pid)])
	entries.append(["« Zurück", _home_menu_back])
	_set_options(entries)

func _license_pick(pid: String) -> void:
	var e: Array = []
	for it in lic_list_cb.call():
		if String(it[0]) == pid:
			e = it
	if e.is_empty():
		return
	if int(e[4]) > int(ctx.get("year", 0)):
		_say("Ich habe mich über %s bereits geärgert. Kommen Sie im Jahr %d wieder." % [e[1], int(e[4])])
		return
	_say("%s, ja, das kann ich bauen: für je %d Euro. Das sind %d Euro Umsatz im Jahr. Ich biete Ihnen zehn Prozent davon, also %d Euro jeden Monat. Wollen Sie mehr, verhandeln wir, Oder Sie nennen mir einen Preis für die kompletten Rechte, den zahle ich einmalig." % [e[1], int(e[2]), int(e[5]), int(float(e[5]) * 0.1 / 12.0)])
	_set_options([
		["Angebot annehmen (10 %)", func(): _license_go(pid, "annehmen")],
		["Verhandeln (Chance auf mehr)", func(): _license_go(pid, "verhandeln")],
		["Rechte verkaufen: Preis selbst nennen", func(): _price_menu(pid)],
		["« Zurück", _license_menu],
	])

func _price_menu(pid: String) -> void:
	var e: Array = []
	for it in lic_list_cb.call():
		if String(it[0]) == pid:
			e = it
	if e.is_empty():
		return
	_say("Sie wollen die Rechte an %s ganz verkaufen? Dann nennen Sie mir Ihren Preis in Euro. Ist er unverschämt, mache ich ein Gegenangebot." % e[1])
	_set_options([])
	var le := LineEdit.new()
	le.placeholder_text = "Preis in Euro"
	le.text = str(int(float(e[7]) * 1.2))
	le.custom_minimum_size = Vector2(0, 44)
	le.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	le.add_theme_font_size_override("font_size", 20)
	# gut lesbar: dunkle Schrift auf hellem Feld (vorher war die Eingabe kaum zu sehen)
	var feld := StyleBoxFlat.new()
	feld.bg_color = Color(1, 1, 0.96)
	feld.border_color = Color(0.85, 0.62, 0.25)
	feld.set_border_width_all(2)
	feld.set_corner_radius_all(8)
	feld.set_content_margin_all(8)
	le.add_theme_stylebox_override("normal", feld)
	le.add_theme_stylebox_override("focus", feld)
	le.add_theme_color_override("font_color", Color(0.15, 0.12, 0.08))
	le.add_theme_color_override("caret_color", Color(0.15, 0.12, 0.08))
	le.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Ohne Tastatur (Handy, Tablet): Preis mit Knoepfen aendern
	var zeile := HBoxContainer.new()
	zeile.add_theme_constant_override("separation", 6)
	for schritt in [-1000, -100, 100, 1000]:
		var sb := Button.new()
		sb.text = ("%+d" % schritt).replace("000", ".000")
		sb.focus_mode = Control.FOCUS_NONE
		sb.custom_minimum_size = Vector2(70, 44)
		sb.pressed.connect(func(): le.text = str(maxi(0, le.text.to_int() + schritt)))
		zeile.add_child(sb)
		if schritt == -100:
			zeile.add_child(le)
	_options.add_child(zeile)
	_options.move_child(zeile, 0)
	var ok := Button.new()
	ok.text = "Anbieten"
	ok.focus_mode = Control.FOCUS_NONE
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ok.pressed.connect(func(): _price_offer(pid, float(le.text.to_int())))
	_options.add_child(ok)
	_options.move_child(ok, 1)
	_options.columns = 1
	(_options.get_parent() as ScrollContainer).custom_minimum_size.y = 110.0   # sonst ist die Rolle leer und 0 hoch: kein Eingabefeld zu sehen

func _price_offer(pid: String, price: float) -> void:
	if price <= 0.0:
		_say("Ohne Preis wird das nichts. Nennen Sie eine Zahl in Euro.")
		return
	var r: Array = sale_offer_cb.call(pid, price)
	if String(r[0]) == "ok":
		_say(String(sale_done_cb.call(pid, float(r[1]))))
		_license_menu_after()
		return
	var counter: float = float(r[1])
	_say("%d Euro? Viel zu viel. Ich rechne mit zehn Prozent Umsatzanteil über fünf Jahre und biete Ihnen %d Euro." % [int(price), int(counter)])
	_set_options([
		["Annehmen (%d EUR)" % int(counter), func():
			_say(String(sale_done_cb.call(pid, counter)))
			_license_menu_after()],
		["Ablehnen, lieber Lizenz", func(): _license_pick(pid)],
	])

func _license_go(pid: String, mode: String) -> void:
	var t: String = String(lic_cb.call(pid, mode)) if lic_cb.is_valid() else ""
	_say(t)
	_license_menu_after()

func _license_menu_after() -> void:
	var lst: Array = lic_list_cb.call() if lic_list_cb.is_valid() else []
	var entries: Array = []
	for it in lst:
		var e: Array = it
		var pid: String = String(e[0])
		if String(e[8]) == "" and float(e[3]) <= 0.0 and float(e[6]) <= 0.0:
			entries.append(["%s · 10 %% = %d € im Monat" % [e[1], int(float(e[5]) * 0.1 / 12.0)], func(): _license_pick(pid)])
	entries.append(["« Zurück", _home_menu_back])
	_set_options(entries)

func _invent_menu() -> void:
	if _bid == "altstadt_l" and _placed:
		_walk_to(_stage_area.size.x * 0.74, false)
	if lab_level == 0:
		_say("Ohne Labor können wir nichts erfinden. Richte zuerst eins ein, Karte „Labor“.")
		return
	if invent_list.is_empty() and invent_extra.is_empty():
		_say(invent_leer)
		return
	_say("Was sollen wir erfinden? Hinter jeder Idee stehen Dauer und Material. Das Material bezahlen wir, wenn wir anfangen.")
	var entries: Array = []
	for it in invent_list:
		var e: Array = it
		var pid: String = String(e[0])
		var lbl: String = "%s · %s · %s" % [e[1], "1 Tag" if int(e[2]) == 1 else "%d Tage" % int(e[2]), ("alles da" if float(e[3]) <= 0.0 else "Material %d EUR" % int(e[3]))]
		if String(e[4]) != "":   # fehlt etwas: sagen was, damit Max weiss, was er tun muss (z. B. Uni-Kurs)
			lbl = "🔒 %s · fehlt: %s" % [e[1], String(e[4])]
		entries.append([lbl, func(): _invent_pick(pid)])
	for ex in invent_extra:
		var text: String = String(ex[1])
		entries.append([String(ex[0]), func(): _say(text)])
	entries.append(["« Zurück", _home_menu_back])
	_set_options(entries)

func _home_menu_back() -> void:
	_say(_greeting_text())
	_main_menu()

func _invent_pick(pid: String) -> void:
	var e: Array = []
	for it in invent_list:
		if String(it[0]) == pid:
			e = it
	if e.is_empty():
		return
	if String(e[4]) != "":
		_say("%s geht noch nicht. Uns fehlt:\n%s" % [e[1], String(e[6]) if e.size() > 6 and String(e[6]) != "" else String(e[4])])
		return
	var grund: String = String(zeit_cb.call()) if zeit_cb.is_valid() else ""
	if grund != "":
		_say(grund)
		return
	var cap: float = float(dash.player_capital) if dash != null else 0.0
	if cap < float(e[3]):
		_say("Das Material für %s bezahlen wir gleich mit. %s" % [e[1], GeldFehlt.satz(float(e[3]), cap)])
		return
	_say("%s: das dauert etwa %s%s. Fangen wir an?" % [e[1], "einen Tag" if int(e[2]) == 1 else "%d Tage" % int(e[2]), ("" if float(e[3]) <= 0.0 else " und braucht Material für %d Euro" % int(e[3]))])
	_set_options([
		["Ja, anfangen", func(): _invent_go(pid)],
		["Nein, lieber etwas anderes", _invent_menu],
	])

func _invent_go(pid: String) -> void:
	var nm: String = pid
	for it in invent_list:
		if String(it[0]) == pid:
			nm = String(it[1])
	if invent_cb.is_valid():
		var nein = invent_cb.call(pid)
		if nein is String and String(nein) != "":   # nicht angefangen: sagen warum, Idee bleibt in der Liste
			_say(String(nein))
			_set_options([["« Zurück", _invent_menu]])
			return
	_say("Los geht's, ich fange an: %s. Den Fortschritt siehst du rechts oben im Tagesplan." % nm)
	invent_list = invent_list.filter(func(it): return String(it[0]) != pid)
	_home_menu()

# Labor-Ecke in Max' Zimmer: Werkbank + alle gekauften Werkzeuge.
# Austauschbar: assets/items/<id>.png ersetzt das Symbol eines Werkzeugs,
# assets/items/werkbank_zimmer.png ersetzt die gezeichnete Werkbank.
func _build_lab_corner() -> void:
	if umgezogen != "" and _bid == "altstadt_l" or lab_level <= 0 and lab_tools.is_empty():   # umgezogen: Werkbank und Geraete sind im neuen Labor
		return
	var lab := Control.new()
	lab.anchor_left = 0.74
	lab.anchor_right = 0.995
	lab.anchor_top = 0.04
	lab.anchor_bottom = 1.0
	lab.offset_bottom = -BODEN_ABSTAND + 8.0   # Werkbank steht auf derselben Bodenlinie wie Max
	lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_area.add_child(lab)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_END
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lab.add_child(box)

	if lab_level > 0:
		var plate := Label.new()
		plate.text = "🔬 Labor Stufe %d: %s" % [lab_level, lab_title]
		plate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		plate.add_theme_font_size_override("font_size", 16)
		plate.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		plate.add_theme_constant_override("outline_size", 6)
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate.z_index = 1
		plate.anchor_left = 0.0
		plate.anchor_right = 1.0
		plate.anchor_top = 0.52
		plate.anchor_bottom = 0.57
		lab.add_child(plate)

	var items := HFlowContainer.new()
	items.alignment = FlowContainer.ALIGNMENT_CENTER
	items.add_theme_constant_override("h_separation", 6)
	items.add_theme_constant_override("v_separation", 2)
	items.mouse_filter = Control.MOUSE_FILTER_IGNORE
	items.z_index = 1
	box.add_child(items)
	for t in lab_tools:
		var id: String = String(t[0])
		if id == "werkbank":
			continue   # die Werkbank steht schon gross da
		var it := Control.new()
		it.custom_minimum_size = Vector2(64, 64)
		it.tooltip_text = String(t[1])
		it.mouse_filter = Control.MOUSE_FILTER_PASS
		var tex: Texture2D = _load_tex("res://assets/items/%s.png" % id)
		if tex != null:
			var tr := TextureRect.new()
			tr.texture = tex
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.set_anchors_preset(Control.PRESET_FULL_RECT)
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			it.add_child(tr)
		else:
			var l := Label.new()
			l.text = String(t[2])
			l.set_anchors_preset(Control.PRESET_FULL_RECT)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			l.add_theme_font_size_override("font_size", 40)
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			it.add_child(l)
		items.add_child(it)

	# Werkbank (gezeichnet oder Bild)
	# Die richtige Werkbank gibt es erst, wenn Max sie im Laden gekauft hat; vorher steht nur ein Klapptisch
	var hat_bank := false
	for wt in lab_tools:
		if String(wt[0]) == "werkbank":
			hat_bank = true
	var bench_tex: Texture2D = _load_tex("res://assets/items/werkbank_zimmer.png") if hat_bank else null
	if bench_tex != null:
		var br := TextureRect.new()
		br.texture = bench_tex
		br.custom_minimum_size = Vector2(0, 235)
		box.add_theme_constant_override("separation", -56)
		lab.offset_bottom += 30.0   # der Tisch steht tiefer, das Werkzeug bleibt, wo es ist
		br.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		br.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		br.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(br)
	else:
		# Noch keine Werkbank gekauft: eine einfache Holzkiste als Ablage
		var mitte := CenterContainer.new()
		mitte.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var kiste := Panel.new()
		kiste.custom_minimum_size = Vector2(170, 190)
		var ks := StyleBoxFlat.new()
		ks.bg_color = Color(0.62, 0.44, 0.24)
		ks.border_color = Color(0.3, 0.19, 0.08)
		ks.set_border_width_all(4)
		ks.set_corner_radius_all(4)
		kiste.add_theme_stylebox_override("panel", ks)
		kiste.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for ly in [0.33, 0.66]:
			var latte := ColorRect.new()
			latte.color = Color(0.3, 0.19, 0.08)
			latte.anchor_left = 0.0
			latte.anchor_right = 1.0
			latte.anchor_top = ly
			latte.anchor_bottom = ly
			latte.offset_bottom = 3.0
			latte.mouse_filter = Control.MOUSE_FILTER_IGNORE
			kiste.add_child(latte)
		mitte.add_child(kiste)
		box.add_child(mitte)

func _bench_leg() -> Control:
	var leg := Panel.new()
	leg.custom_minimum_size = Vector2(14, 56)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.4, 0.27, 0.12)
	st.border_color = Color(0.22, 0.14, 0.05)
	st.set_border_width_all(2)
	leg.add_theme_stylebox_override("panel", st)
	leg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return leg

# Figur: Bild (falls vorhanden) oder grosses Symbol
func _make_figure(icon: String, tex_path: String, color: Color) -> Control:
	var f := Control.new()
	f.custom_minimum_size = fig_size
	f.size = fig_size
	f.pivot_offset = fig_size / 2.0
	var ftex: Texture2D = null
	if tex_path != "":
		ftex = _load_tex(tex_path)
	if ftex != null:
		var tr := TextureRect.new()
		tr.texture = ftex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		f.add_child(tr)
		var bild: Image = ftex.get_image()
		if bild != null and not bild.is_empty():
			f.set_meta("tex_size", Vector2(ftex.get_width(), ftex.get_height()))
			f.set_meta("inhalt", Rect2(bild.get_used_rect()))
	else:
		var p := Panel.new()
		var st := StyleBoxFlat.new()
		st.bg_color = color.darkened(0.55)
		st.border_color = color
		st.set_border_width_all(4)
		st.set_corner_radius_all(40)
		p.add_theme_stylebox_override("panel", st)
		p.set_anchors_preset(Control.PRESET_FULL_RECT)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		f.add_child(p)
		var l := Label.new()
		l.text = icon
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 64)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		f.add_child(l)
	return f

# Fussboden-Linie: alle stehen fest unten, knapp ueber dem Bildrand (Wunsch des Nutzers)
const BODEN_ABSTAND := 4.0

func _fuss_y() -> float:
	return _stage_area.size.y - BODEN_ABSTAND

# Obere Kante von Max' Kasten, damit seine sichtbaren Fuesse auf der Bodenlinie stehen
func _ground_y() -> float:
	var fuss_im_kasten: float = fig_size.y
	if _max != null and _max.has_meta("inhalt"):
		var mt: Vector2 = _max.get_meta("tex_size")
		var mi: Rect2 = _max.get_meta("inhalt")
		var ms: float = minf(fig_size.x / mt.x, fig_size.y / mt.y)
		fuss_im_kasten = (fig_size.y - mt.y * ms) / 2.0 + (mi.position.y + mi.size.y) * ms
	return _fuss_y() - fuss_im_kasten

func _npc_y() -> float:
	if _npc.has_meta("inhalt"):
		# Fuesse der Figur (unterste Bildzeile mit Inhalt) stehen auf dem Boden
		var tsz: Vector2 = _npc.get_meta("tex_size")
		var inh: Rect2 = _npc.get_meta("inhalt")
		return _fuss_y() - (inh.position.y + inh.size.y) * (_npc.size.y / tsz.y)
	return _fuss_y() - _npc.size.y

func _resize_figures() -> void:
	var h: float = clampf(_stage_area.size.y * 0.74, 170.0, 1100.0)   # passend zu Tisch und Tuer im Zimmerbild
	fig_size = Vector2(h * 0.56, h)   # breit genug fuer jedes Max-Bild, sonst wird er verkleinert (nie schmaler!)
	for f in [_max, _npc]:
		if f == null:
			continue
		f.custom_minimum_size = Vector2.ZERO
		f.size = fig_size
		if f == _npc and f.has_meta("inhalt") and _max != null and _max.has_meta("inhalt"):
			# Gleiche Koerpergroesse wie Max: sichtbare Hoehe der Figur = sichtbare Hoehe von Max
			var mt: Vector2 = _max.get_meta("tex_size")
			var mi: Rect2 = _max.get_meta("inhalt")
			var ms: float = minf(fig_size.x / mt.x, fig_size.y / mt.y)
			var max_hoehe: float = mi.size.y * ms
			var nt: Vector2 = f.get_meta("tex_size")
			var ni: Rect2 = f.get_meta("inhalt")
			var ns: float = max_hoehe / maxf(1.0, ni.size.y)
			f.size = nt * ns
		elif f == _npc and _bid == "fabrik":
			f.size = Vector2(h * 0.52, h * 1.04)
		f.pivot_offset = Vector2(f.size.x / 2.0, f.size.y)   # Drehpunkt unten: Fuesse bleiben stehen
		_schatten(f)

# Weicher Schatten unter den Schuhen, sonst sieht es aus, als ob die Figur schwebt (Wunsch des Nutzers 25.12.2026)
func _schatten(f: Control) -> void:
	if not f.has_meta("inhalt"):
		return
	var t: Vector2 = f.get_meta("tex_size")
	var i: Rect2 = f.get_meta("inhalt")
	var m: float = minf(f.size.x / t.x, f.size.y / t.y)
	var ecke: Vector2 = (f.size - t * m) / 2.0
	var s: Control = f.get_node_or_null("Schatten")
	if s == null:
		s = Control.new()
		s.name = "Schatten"
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s.draw.connect(func():
			var r: float = float(s.get_meta("r", 0.0))
			s.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.2))
			for k in 4:
				s.draw_circle(Vector2.ZERO, r * (1.0 - k * 0.18), Color(0.08, 0.04, 0.0, 0.14)))
		f.add_child(s)
		f.move_child(s, 0)
	s.set_meta("r", i.size.x * m * 0.66)   # breiter als die Schuhe, sonst sieht man ihn nicht
	s.position = ecke + Vector2(i.position.x + i.size.x / 2.0, i.position.y + i.size.y) * m - Vector2(0, 6.0)
	s.queue_redraw()

func _place_figures() -> void:
	var w: float = _stage_area.size.x
	if w <= 0.0:
		return
	_resize_figures()
	_schirm_platz()
	if not _placed:
		_placed = true
		_max.position = Vector2(-fig_size.x * 0.5, _ground_y())
		_walk_to.call_deferred(w * 0.13, false)   # Max kommt herein
		if _npc != null:
			_npc.position = Vector2(w * 0.86 - _npc.size.x / 2.0, _npc_y())
	else:
		_max.position = Vector2(clampf(_max.position.x, 0.0, maxf(0.0, w - fig_size.x)), _ground_y())
		if _npc != null:
			_npc.position = Vector2(clampf(_npc.position.x, 0.0, maxf(0.0, w - _npc.size.x)), _npc_y())

var _atem: float = 0.0

# Figuren atmen leicht; beim Gehen (Klick oder Pfeiltasten) wechseln die Laufbilder
func _process(delta: float) -> void:
	if _max == null or _stage_area == null:
		return
	_atem += delta
	_max.scale.y = 1.0 + sin(_atem * 2.2) * 0.006
	if _npc != null:
		_npc.scale.y = 1.0 + sin(_atem * 1.9 + 1.0) * 0.006
	var richtung: float = Input.get_axis("ui_left", "ui_right")
	var laeuft: bool = _walk_tween != null and _walk_tween.is_running()
	if richtung != 0.0 and not laeuft:
		_max.scale.x = 1.0 if richtung > 0.0 else -1.0
		_max.position.x = clampf(_max.position.x + richtung * WALK_SPEED * delta, 0.0, _stage_area.size.x - fig_size.x)
		laeuft = true
	if laeuft:
		_zeige_gehend(delta)
	else:
		_zeige_stehend()

func _on_stage_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_walk_to(event.position.x, false)

func _on_npc_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_walk_to(_npc.position.x - fig_size.x / 2.0 - 6.0, true)
		get_viewport().set_input_as_handled()

func _walk_to(target_x: float, then_talk: bool) -> void:
	if anruf:   # Max sitzt zu Hause, hier geht niemand
		if then_talk:
			_say(_greeting_text())
		return
	var w: float = _stage_area.size.x
	var tx: float = clampf(target_x - fig_size.x / 2.0, 0.0, w - fig_size.x)
	var dist: float = absf(tx - _max.position.x)
	if dist < 4.0:
		if then_talk:
			_say(_greeting_text())
		return
	# in Laufrichtung drehen (Bild spiegeln)
	_max.scale.x = 1.0 if tx > _max.position.x else -1.0
	if _walk_tween != null:
		_walk_tween.kill()
	var dur: float = dist / WALK_SPEED
	_walk_tween = create_tween()
	_walk_tween.tween_property(_max, "position:x", tx, dur)
	_walk_tween.finished.connect(_on_walk_done.bind(then_talk))

func _on_walk_done(then_talk: bool) -> void:
	_zeige_stehend()
	if then_talk:
		_say(_greeting_text())

# ---- Gehen: vier Laufbilder (assets/max_lauf_1..4.png), Blick nach rechts ----
const LAUF_BILD_DAUER := 0.16   # Sekunden pro Schritt-Bild
var _lauf_bilder: Array = []
var _lauf: TextureRect = null    # nur beim Gehen sichtbar
var _lauf_zeit: float = 0.0

func _baue_laufbild() -> void:
	_lauf_bilder = []
	for i in range(1, 5):
		var t: Texture2D = _load_tex((max_lauf if max_lauf != "" else ("res://assets/max_unternehmer_lauf_%d.png" if chef else "res://assets/max_lauf_%d.png")) % i)
		if t != null:
			_lauf_bilder.append(t)
	_lauf = TextureRect.new()
	_lauf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_lauf.stretch_mode = TextureRect.STRETCH_SCALE
	_lauf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lauf.visible = false
	_max.add_child(_lauf)

func _zeige_gehend(delta: float) -> void:
	_lauf_zeit += delta
	if _lauf_bilder.size() < 4:   # noch keine Laufbilder: das Standbild watschelt
		_max.pivot_offset = Vector2(fig_size.x / 2.0, fig_size.y)
		_max.rotation = sin(_lauf_zeit * 12.0) * 0.06
		return
	var tex: Texture2D = _lauf_bilder[int(_lauf_zeit / LAUF_BILD_DAUER) % 4]
	# so gross wie der stehende Max, Fuesse auf derselben Linie
	var hoehe: float = fig_size.y
	var fuss: float = fig_size.y
	if _max.has_meta("inhalt"):
		var mt: Vector2 = _max.get_meta("tex_size")
		var mi: Rect2 = _max.get_meta("inhalt")
		var ms: float = minf(fig_size.x / mt.x, fig_size.y / mt.y)
		hoehe = mi.size.y * ms
		fuss = (fig_size.y - mt.y * ms) / 2.0 + (mi.position.y + mi.size.y) * ms
	var breite: float = hoehe * tex.get_width() / tex.get_height()
	_lauf.texture = tex
	_lauf.size = Vector2(breite, hoehe)
	_lauf.position = Vector2((fig_size.x - breite) / 2.0, fuss - hoehe)
	_lauf.visible = true
	_max.get_child(0).visible = false

func _zeige_stehend() -> void:
	_lauf_zeit = 0.0
	if _max != null:
		_max.rotation = 0.0
	if _lauf != null and _lauf.visible:
		_lauf.visible = false
		_max.get_child(0).visible = true

const SETTINGS_FILE := "user://einstellungen.cfg"
var _voice_on: bool = true
var _voice_btn: Button

func _load_voice_setting() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_FILE) == OK:
		_voice_on = bool(cfg.get_value("spiel", "sprache_an", true))

func _save_voice_setting() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_FILE)
	cfg.set_value("spiel", "sprache_an", _voice_on)
	cfg.save(SETTINGS_FILE)
	get_tree().call_group("stimm_knopf", "set_text", "🔊 Stimme" if _voice_on else "🔇 Stimme")

func _toggle_voice() -> void:
	_voice_on = not _voice_on
	_voice_btn.text = "🔊" if _voice_on else "🔇"
	_save_voice_setting()
	if not _voice_on:
		DisplayServer.tts_stop()

func _speak(text: String) -> void:
	DisplayServer.tts_stop()
	if not _voice_on:
		return
	# Jede Figur bekommt eine passende Stimme: Frauen weiblich, Maenner maennlich
	var who: String = String(_room["npc"])
	var frau: bool = String(_room.get("icon", "")).contains("👩") or who.begins_with("Frau") or who.begins_with("Vorarbeiterin")
	var liste: Array = Stimme.waehle(["Katja", "Hedda"] if frau else ["Stefan", "Michael"], frau)
	if liste.is_empty():
		return
	var h: int = abs(who.hash())
	var vid: String = liste[h % liste.size()]
	var pitch: float = (0.97 + float(h % 15) / 100.0) if frau else (0.88 + float(h % 18) / 100.0)
	var tempo: float = 1.05
	if who == "Max":
		vid = Stimme.waehle(["Michael", "Stefan"], false)[0]
		pitch = Stimme.MAX_TON_HANDY if Stimme.am_handy() else float(Stimme.SPRECHER["Max"][1])   # am PC jung und hell
		tempo = float(Stimme.SPRECHER["Max"][2])
	elif STIMMEN.has(who):
		pitch = float(STIMMEN[who][0])
		tempo = float(STIMMEN[who][1])
		vid = liste[0]
	DisplayServer.tts_speak(Stimme.sprechtext(text), vid, 85, pitch, tempo)

# Besondere Stimmen: Name -> [Tonhoehe, Tempo]
const STIMMEN := {
	"Herr Eisenhart": [0.7, 0.9],     # Giesser: tief und gemaechlich
	"Chef Brachvogel": [0.8, 0.95],
	"Bürgermeister Lindner": [0.85, 1.0],
	"Paul": [1.15, 1.08],
}

func _say(text: String) -> void:
	text = Stadt.t(text)
	_speak(_fill(text))
	_speech.text = _fill(text)
	_speech.visible_ratio = 0.0
	if _tween != null:
		_tween.kill()
	var duration: float = maxf(0.3, float(_speech.text.length()) / 60.0)
	_tween = create_tween()
	_tween.tween_property(_speech, "visible_ratio", 1.0, duration)

func _leave() -> void:
	DisplayServer.tts_stop()
	if _tween != null:
		_tween.kill()
	closed.emit()
	queue_free()
