extends Node
# Zweite Sprache Englisch (Wunsch des Nutzers 25.12.2026). Die Texte bleiben im Code deutsch;
# erst beim Anzeigen wird uebersetzt. Spielstaende und Kennungen bleiben so unveraendert.
# Woerterbuecher: scripts/englisch/*.gd (deutsch -> englisch), erzeugt mit tools/englisch.py.
# Controls uebersetzen sich selbst; was in _draw gezeichnet oder zusammengesetzt wird, braucht tr().

const Stadt = preload("res://scripts/Stadt.gd")
const ORDNER := "res://scripts/englisch/"
const TEILE := ["menue", "bauten", "erfindungen", "ziele", "karte", "raeume", "vorgeschichte", "ki", "wissen", "klima", "auftraege", "spiele", "fische", "werke", "rest", "ideen", "hand"]

class Uebersetzer extends Translation:
	var sprache
	func _get_message(src: StringName, _context: StringName) -> StringName:
		return StringName(sprache.englisch(String(src)))

static var an := false
static var _buch := {}
static var _muster: Array = []   # [Regex, englische Vorlage, Festtext-Laenge]
static var _merk := {}
static var _ueb: Translation = null

func _ready() -> void:
	var c := ConfigFile.new()
	c.load("user://einstellungen.cfg")
	stelle(String(c.get_value("spiel", "sprache", "de")) == "en")

func _exit_tree() -> void:   # sonst stuerzt Godot auf Englisch beim Beenden ab
	if _ueb != null:
		TranslationServer.remove_translation(_ueb)
		_ueb = null

static func waehle(englisch_an: bool) -> void:
	var c := ConfigFile.new()
	c.load("user://einstellungen.cfg")
	c.set_value("spiel", "sprache", "en" if englisch_an else "de")
	c.save("user://einstellungen.cfg")
	stelle(englisch_an)

static func stelle(englisch_an: bool) -> void:
	an = englisch_an
	if _ueb != null:   # auf Deutsch ganz weg, sonst nimmt Godot Englisch als Ersatz
		TranslationServer.remove_translation(_ueb)
		_ueb = null
	if an:
		lade()
		_ueb = Uebersetzer.new()
		_ueb.sprache = load("res://scripts/Sprache.gd")
		_ueb.locale = "en"
		TranslationServer.add_translation(_ueb)
	TranslationServer.set_locale("en" if an else "de")

static func lade() -> void:
	if not _buch.is_empty():
		return
	for teil in TEILE:
		_buch.merge(load(ORDNER + teil + ".gd").T)
	for de in _buch.keys():   # Stuecke mit Leerzeichen am Rand auch ohne
		var knapp: String = de.strip_edges()
		if knapp != de and not _buch.has(knapp):
			_buch[knapp] = String(_buch[de]).strip_edges()
	var platz := RegEx.create_from_string("%[+]?[0-9.]*[sdf]|%%")
	var sonder := RegEx.create_from_string("[.*+?^${}()|\\[\\]\\\\]")
	for de in _buch:
		if platz.search(de) == null:
			continue
		var muster := "(?s)^"
		var fest := ""
		var ab := 0
		for m in platz.search_all(de):
			var stueck: String = de.substr(ab, m.get_start() - ab)
			fest += stueck
			muster += sonder.sub(stueck, "\\$0", true)
			var p: String = m.get_string()
			if p == "%%":
				muster += "%"
			elif p.ends_with("s"):
				muster += "(.*?)"
			else:
				muster += "([+-]?[0-9][0-9.,]*)"
			ab = m.get_end()
		fest += de.substr(ab)
		muster += sonder.sub(de.substr(ab), "\\$0", true) + "$"
		var buchstaben := RegEx.create_from_string("\\p{L}").search_all(fest).size()
		if buchstaben >= 2:   # reine Platzhalter wie "%s: %s" wuerden alles treffen
			_muster.append([RegEx.create_from_string(muster), _buch[de], fest.length(), de.contains("\n")])
	_muster.sort_custom(func(a, b): return a[2] > b[2])

# Ein angezeigter Text auf Englisch; Unbekanntes bleibt, wie es ist
static func englisch(text: String) -> String:
	if _merk.has(text):
		return _merk[text]
	var stadt: String = Stadt.name_der_stadt()
	var roh: String = text if stadt == Stadt.STANDARD else text.replace(stadt, Stadt.STANDARD)
	var neu: String = _suche(roh, 0)
	neu = Stadt.t(neu)
	if _merk.size() > 4000:
		_merk.clear()
	_merk[text] = neu
	return neu

static func _suche(text: String, tiefe: int) -> String:
	if _buch.has(text):
		return String(_buch[text]).replace("%%", "%") if text.contains("%%") else _buch[text]
	if tiefe > 6 or text.length() < 2:
		return text
	var rand := RegEx.create_from_string("(?s)^([^\\p{L}0-9%„]+)(.+?)(\\s*)$").search(text)
	if rand != null and _buch.has(rand.get_string(2)):   # Symbol vor einem bekannten Satz
		return rand.get_string(1) + String(_buch[rand.get_string(2)]) + rand.get_string(3)
	if _buch.has(text + "."):
		return String(_buch[text + "."]).trim_suffix(".")
	var mehrzeilig: bool = text.contains("\n")
	for m in _muster:
		if mehrzeilig and not m[3]:   # einzeilige Muster nicht ueber Zeilen hinweg
			continue
		var treffer: RegExMatch = m[0].search(text)
		if treffer != null:
			return _fuelle(m[1], treffer, tiefe)
	# Punkt am Ende: derselbe Satz steht vielleicht ohne im Woerterbuch
	if text.ends_with(".") and _buch.has(text.left(-1)):
		return String(_buch[text.left(-1)]) + "."
	# Zeichen davor und dahinter (Emoji, Haken) abtrennen
	var teile := RegEx.create_from_string("(?s)^([^\\p{L}0-9%„]+)(.*?)(\\s*[✔✖▶◀→›]*\\s*)$").search(text)
	if teile != null:
		var kern: String = teile.get_string(2)
		var uebersetzt: String = _suche(kern, tiefe + 1)
		if uebersetzt != kern:
			return teile.get_string(1) + uebersetzt + teile.get_string(3)
	# Zusammengesetztes an seinen Nahtstellen teilen
	for naht in ["\n", "  →  ", "   |   ", "  (", " · ", " × "]:
		if text.contains(naht):
			var neu_: String = _teile(text, naht, naht, tiefe)
			if neu_ != text:
				return neu_
	var grenzen := RegEx.create_from_string("[.!?][“\"]?\\s+(?=\\S)").search_all(text)
	if not grenzen.is_empty():   # aneinandergehaengte Saetze einzeln
		var satzweise := ""
		var ab := 0
		for m in grenzen:
			var stueck: String = text.substr(ab, m.get_end() - ab)
			var satz: String = stueck.strip_edges(false, true)
			satzweise += _suche(satz, tiefe + 1) + stueck.substr(satz.length())
			ab = m.get_end()
		satzweise += _suche(text.substr(ab), tiefe + 1)
		if satzweise != text:
			return satzweise
	var punkt: int = text.find(": ")
	if punkt > 0:   # "Name: Aussage"
		var beide: String = _suche(text.substr(0, punkt), tiefe + 1) + ": " + _suche(text.substr(punkt + 2), tiefe + 1)
		if beide != text:
			return beide
	for naht in [[" (", " ("], [", ", ", "], [" oder ", " or "]]:
		if text.contains(naht[0]):
			var reihe: String = _teile(text, naht[0], naht[1], tiefe)
			if reihe != text:
				return reihe
	return text

static func _teile(text: String, an_: String, mit: String, tiefe: int) -> String:
	var stuecke := PackedStringArray()
	for z in text.split(an_):
		stuecke.append(_suche(z, tiefe + 1))
	return mit.join(stuecke)

# Die Werte aus dem deutschen Text in die englische Vorlage setzen; {2} {1} stellt um
static func _fuelle(vorlage: String, treffer: RegExMatch, tiefe: int) -> String:
	var werte: Array = []
	for i in range(1, treffer.get_group_count() + 1):
		werte.append(_suche(treffer.get_string(i), tiefe + 1))
	var platz := RegEx.create_from_string("%[+]?[0-9.]*[sdf]|%%|\\{([0-9])\\}")
	var aus := ""
	var ab := 0
	var nr := 0
	for m in platz.search_all(vorlage):
		aus += vorlage.substr(ab, m.get_start() - ab)
		ab = m.get_end()
		if m.get_string() == "%%":
			aus += "%"
			continue
		var i: int = nr
		if m.get_string(1) != "":
			i = int(m.get_string(1)) - 1
		else:
			nr += 1
		if i >= 0 and i < werte.size():
			aus += werte[i]
	return aus + vorlage.substr(ab)
