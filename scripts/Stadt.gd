extends RefCounted
# Name der Stadt: "Smogville", bis der Spieler zu Beginn einen eigenen eingibt (Wunsch des Nutzers).
# Texte schreiben weiter "Smogville"; Stadt.t() setzt beim Anzeigen den eigenen Namen ein.

const STANDARD := "Smogville"
static var _name := ""

static func name_der_stadt() -> String:
	if _name == "":
		var c := ConfigFile.new()
		c.load("user://einstellungen.cfg")
		_name = String(c.get_value("spiel", "stadtname", STANDARD))
	return _name

static func setze(neu: String) -> void:
	_name = neu.strip_edges() if neu.strip_edges() != "" else STANDARD
	var c := ConfigFile.new()
	c.load("user://einstellungen.cfg")
	c.set_value("spiel", "stadtname", _name)
	c.save("user://einstellungen.cfg")

static func t(text: String) -> String:
	return text.replace(STANDARD, name_der_stadt())
