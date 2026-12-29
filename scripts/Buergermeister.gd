extends RefCounted
# Geschichte ab 2020 (Wunsch des Nutzers): Max wird Buergermeister, Lindner geht, Brachvogel ist pleite.
# Max kauft die Alte Fabrik billig und baut sie zum gruenen Stahlwerk um, der Kohleplatz wird eine Wiese.

const AB := 2020
const FABRIK_PREIS := 150000.0
const WERK_NAME := "Grünes Stahlwerk"
const WIESE_NAME := "Energiewiese am Fluss"
const Stimme = preload("res://scripts/Stimme.gd")

var map   # BuildingMap

func _init(karte = null) -> void:
	map = karte

func aktiv() -> bool:
	return map._awards.has("buergermeister")

# Laeuft beim Laden und jeden Monat mit (_monatsabrechnung bzw. _process)
func tick() -> void:
	if map._year() < AB:
		return
	if not aktiv():
		if map._raum_offen != null and is_instance_valid(map._raum_offen):
			return
		map._awards["buergermeister"] = true
		map.brach._preise(map._year())   # die Alte Fabrik ist ab sofort billig, nicht erst im naechsten Jahr
		_wahlabend.call_deferred()
		return
	_stahlwerk()

func _wahlabend() -> void:
	var t: String = "Die Leute von Smogville haben gewählt: Du bist jetzt Bürgermeister!\n\nWarum? Du hast Filter gebaut, sauberen Strom gebracht und Arbeit geschaffen. Du hast viel Grün in die Stadt geholt und die Umwelt gerettet. Lindner hat nur an Brachvogels Rauch verdient. Er ist weg.\n\nAb heute ist dein Büro im Rathaus."
	Stimme.sprich(t, "Erzähler")
	map._confirm_buy(t, "", func(): _pleite.call_deferred(), "📝️ Wahlabend", "Weiter", true)

func _pleite() -> void:
	var f: Dictionary = map._find("fabrik")
	var t: String = "Brachvogel ist pleite! Niemand will mehr Stahl, der mit Kohle gemacht ist. Die Aufträge bleiben aus.\n\n"
	if not f.is_empty() and String(f["owner"]) != "player":
		t += "Kauf die Alte Fabrik billig (%d € einmalig) und bau sie um. Aus Schrott und grünem Strom entsteht Stahl mit nur etwa einem Viertel vom CO2." % int(FABRIK_PREIS)
	else:
		t += "Deine Fabrik wird zum grünen Stahlwerk. Aus Schrott und grünem Strom entsteht Stahl mit nur etwa einem Viertel vom CO2."
	Stimme.sprich(t, "Erzähler")
	map._confirm_buy(t, "", func(): map._ansehen("fabrik"), "📊 Die Alte Fabrik", "Zur Fabrik", true)

# Gehoert die Fabrik Max und ist umgebaut: Stahlwerk und neuer Platz statt der Kohle
func _stahlwerk() -> void:
	var f: Dictionary = map._find("fabrik")
	if f.is_empty() or String(f["owner"]) != "player" or String(f["type"]) != "umgebaut" or String(f["name"]) in [WERK_NAME, "Max' grünes Stahlwerk"]:
		return
	f["name"] = WERK_NAME
	map._place_bau_img(f)
	var k: Dictionary = map._find(map.kohle.ID)
	if not k.is_empty():
		k["name"] = WIESE_NAME
		k["owner"] = "player"
		k["hint"] = "Hier lag früher Brachvogels Kohle. Jetzt wachsen Blumen zwischen Solarmodulen, und der Regen versickert sauber."
		map.kohle.stufe = 3
		map._place_bau_img(k)
		map.kohle.auffrischen()
	map._refresh_all()

func stahl_gruen() -> bool:
	var f: Dictionary = map._find("fabrik")
	return aktiv() and not f.is_empty() and String(f["owner"]) == "player" and String(f["type"]) == "umgebaut"
