extends RefCounted
const Sprache_ = preload("res://scripts/Sprache.gd")
# Vorlesen ausserhalb der Raeume: Vorgeschichte, Einfuehrung und die Sprechblase von K.I.
# Die Figuren in den Raeumen spricht Interior.gd. Der Schalter "sprache_an" gilt fuer beide.

# Name -> [bevorzugte Stimme, Tonhoehe, Tempo]
# Tonhoehen nah an 1.0: stark verstellte Stimmen klingen blechern
const SPRECHER := {
	"K.I.": [["Stefan", "Michael"], 1.08, 1.03],
	"Max": [["Michael", "Stefan"], 1.12, 1.05],
	"Viktor Brachvogel": [["Stefan", "Michael"], 0.9, 0.95],
	"Erzähler": [["Stefan", "Michael"], 0.95, 1.0],
}

static func an() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load("user://einstellungen.cfg") == OK:
		return bool(cfg.get_value("spiel", "sprache_an", true))
	return true

# iPhone und Android haben andere Stimmen als der PC (dort Stefan/Michael/Katja/Hedda)
# Maenner- und Frauenstimmen nach Namen (Windows, iPhone, Browser); Android nennt keine Namen
const MANN := ["Stefan", "Michael", "Conrad", "Florian", "Killian", "Markus", "Yannick", "Martin", "Viktor", "David", "Mark", "George", "Guy", "Daniel", "Alex", "Reed", "Eddy", "Rocko", "Grandpa"]
const FRAU := ["Katja", "Hedda", "Amala", "Seraphina", "Vicki", "Marlene", "Anna", "Helena", "Petra", "Zira", "Hazel", "Susan", "Samantha", "Jenny", "Aria", "Flo", "Sandy", "Shelley", "Grandma", "Google Deutsch"]
const MAX_TON_HANDY := 1.05   # am Handy klingt 1.7 viel zu hell (Wunsch des Nutzers)

static func am_handy() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_ios") or OS.has_feature("web_android")

static func stopp() -> void:
	DisplayServer.tts_stop()

static func sprich(text: String, wer: String = "K.I.") -> void:
	text = load("res://scripts/Stadt.gd").t(text)
	stopp()
	if not an():
		return
	var s: Array = SPRECHER.get(wer, SPRECHER["Erzähler"])
	var stimmen: Array = waehle(s[0], false)
	if stimmen.is_empty():
		return
	var id: String = stimmen[0]
	if wer in ["K.I.", "Erzähler"] and gewaehlt() != "":
		id = gewaehlt()
	var ton: float = MAX_TON_HANDY if wer == "Max" and am_handy() else float(s[1])
	DisplayServer.tts_speak(sprechtext(text), id, 85, ton, float(s[2]))

# ---- Stimme selbst waehlen (scripts/StimmenFenster.gd) ----
const TIPP := "Ich kann schöner sprechen! Lade am iPhone unter Einstellungen → Bedienungshilfen → Gesprochene Inhalte → Stimmen eine deutsche Stimme in „Erweitert“ oder „Premium“."

static func _sprachkurz() -> String:
	return "en" if Sprache_.an else "de"

# [[Kennung, Name], ...] der Stimmen in der Spielsprache, die natuerlichsten zuerst; Spassstimmen bleiben weg
static func liste() -> Array:
	var ids: PackedStringArray = DisplayServer.tts_get_voices_for_language(_sprachkurz())
	var namen := {}
	for v in DisplayServer.tts_get_voices():
		namen[v["id"]] = v["name"]
	var res: Array = []
	for id in ids:
		var voll: String = (String(namen.get(id, "")) + " " + id).to_lower()
		var g: int = guete(voll)
		if g < 0:
			continue
		var name: String = String(namen.get(id, id))
		for art in [["premium", " (Premium)"], ["enhanced", " (Erweitert)"]]:
			if voll.contains(art[0]) and not name.to_lower().contains(art[0]):
				name += art[1]
		res.append([id, name, g])
	res.sort_custom(func(a, b): return a[2] > b[2] or (a[2] == b[2] and a[1] < b[1]))
	return res.map(func(e): return [e[0], e[1]])

static func gewaehlt() -> String:
	var cfg := ConfigFile.new()
	cfg.load("user://einstellungen.cfg")
	var id: String = String(cfg.get_value("spiel", "stimme_wahl_" + _sprachkurz(), ""))
	return id if id != "" and DisplayServer.tts_get_voices_for_language(_sprachkurz()).has(id) else ""

static func waehle_fest(id: String) -> void:
	var cfg := ConfigFile.new()
	cfg.load("user://einstellungen.cfg")
	cfg.set_value("spiel", "stimme_wahl_" + _sprachkurz(), id)
	cfg.save("user://einstellungen.cfg")

# Anhoeren, auch wenn die Stimme im Spiel ausgeschaltet ist
static func probe(id: String, satz: String) -> void:
	stopp()
	if id == "":
		var auto: Array = waehle(SPRECHER["K.I."][0], false)
		if auto.is_empty():
			return
		id = auto[0]
	DisplayServer.tts_speak(sprechtext(load("res://scripts/Stadt.gd").t(satz)), id, 85, float(SPRECHER["K.I."][1]), float(SPRECHER["K.I."][2]))

# Nur am iPhone: Ist fuer die Spielsprache bloss die einfache Stimme geladen?
static func nur_einfach() -> bool:
	if not OS.has_feature("ios"):
		return false
	var ids: PackedStringArray = DisplayServer.tts_get_voices_for_language(_sprachkurz())
	for id in ids:
		if guete(id.to_lower()) >= 3:
			return false
	return not ids.is_empty()

# Auf Englisch: erst uebersetzen, ohne die deutschen Ausspracheregeln
static func sprechtext(text: String) -> String:
	if not Sprache_.an:
		return klartext(text)
	text = Sprache_.englisch(text)
	for a in [_AUSSPRACHE[0], _AUSSPRACHE[2]]:   # Formatzeichen und Bildzeichen
		text = _re(a[0]).sub(text, a[1], true)
	return text.replace("K.I.", "K I").replace("CO2", "C O 2").replace("Hmpf", "Humph").strip_edges()

# Die besten deutschen Stimmen des Geraets fuer Mann oder Frau, Wunschnamen zuerst.
# Leer, wenn es keine Stimme gibt.
static func waehle(wunsch: Array, frau: bool) -> Array:
	var ids: PackedStringArray = DisplayServer.tts_get_voices_for_language("en" if Sprache_.an else "de")
	if ids.is_empty():
		# Browser laedt die Stimmen erst nach: dann spricht seine Standardstimme (Seite ist "de")
		return [""] if OS.has_feature("web") else []
	var namen := {}
	for v in DisplayServer.tts_get_voices():
		namen[v["id"]] = v["name"]
	var voll := {}
	for id in ids:
		voll[id] = (String(namen.get(id, "")) + " " + id).to_lower()
	return beste(voll, wunsch, frau)

# voll: Stimmen-Kennung -> Name und Kennung klein geschrieben
static func beste(voll: Dictionary, wunsch: Array, frau: bool) -> Array:
	var passend: Array = voll.keys().filter(func(id): return _enthaelt(voll[id], FRAU if frau else MANN))
	if passend.is_empty():   # lieber eine Stimme ohne Namen als die des anderen Geschlechts
		passend = voll.keys().filter(func(id): return not _enthaelt(voll[id], MANN if frau else FRAU))
	if passend.is_empty():
		passend = voll.keys()
	var top := -100
	for id in passend:
		top = maxi(top, guete(voll[id]))
	passend = passend.filter(func(id): return guete(voll[id]) == top)
	var res: Array = []
	for n in wunsch:
		for id in passend:
			if _enthaelt(voll[id], [n]) and not res.has(id):
				res.append(id)
	for id in passend:
		if not res.has(id):
			res.append(id)
	return res

# Wie natuerlich klingt eine Stimme? Geraete schreiben es in den Namen.
static func guete(name: String) -> int:
	if _enthaelt(name, ["eloquence", "espeak", "reed", "eddy", "rocko", "grandpa", "grandma", "sandy", "shelley"]):
		return -1
	if name.contains("premium"):
		return 5
	if name.contains("natural") or name.contains("neural"):
		return 4
	if name.contains("enhanced"):
		return 3
	if _enthaelt(name, ["online", "network", "google"]):
		return 2
	if name.contains("compact"):
		return 0
	return 1

# Ganze Woerter, sonst findet "Flo" auch "Florian"
static func _enthaelt(text: String, namen: Array) -> bool:
	for n in namen:
		if _re("(?i)(?<![a-zäöü])" + String(n) + "(?![a-zäöü])").search(text) != null:
			return true
	return false

static var _muster := {}

static func _re(muster: String) -> RegEx:
	if not _muster.has(muster):
		_muster[muster] = RegEx.create_from_string(muster)
	return _muster[muster]

# Macht aus dem Anzeigetext das, was die Stimme sagen soll
const _AUSSPRACHE := [
	["\\[/?[a-z_]+(=[^\\]]*)?\\]", ""],
	["→", ", "],
	["[\\x{1F000}-\\x{1FFFF}\\x{2190}-\\x{21FF}\\x{2300}-\\x{27BF}\\x{2B00}-\\x{2BFF}\\x{FE0F}]", ""],
	# Zeile ohne Satzzeichen: trotzdem eine Pause machen
	["([^.,;:!?\\s])[ \\t]*\\n\\s*", "$1. "],
	["\\s*[·•|]\\s*", ", "],
	# Englische Woerter so schreiben, wie man sie spricht (deutsche Stimme liest sonst deutsch)
	["(?i)\\bSmogville", "Smogwill"],
	["(?i)\\bSmoke?y?[- ]?vill?e\\b", "Smouk-Will"],
	["(?i)(\\p{L}{3,})ville\\b", "$1will"],   # selbst gewaehlte Stadtnamen auf -ville
	["(?i)\\bGreenest\\b", "Grihnest"],
	["(?i)\\bGreen\\b", "Grihn"],
	["(?i)\\bTycoon", "Taikuhn"],
	["\\bCity of the Century\\b", "Sitti of se Sentschurie"],
	["\\bE-Bike", "I-Beik"],
	["(?i)\\bPark[- ]and[- ]ride\\b", "Park änd Raid"],
	["(?i)\\bCar-?sharing\\b", "Kar-Schäring"],
	["(?i)\\bSecond-?hand", "Säkend-Händ"],
	["\\bShuttle", "Schattel"],
	["(?i)(?<=\\p{Ll})recycling", "-Rihsaikling"],
	["(?i)recycling-?(?=\\p{Ll})", "Rihsaikling-"],   # Recyclinghof, Recyclingpapier (Wunsch des Nutzers 30.12.2026: englisch)
	["(?i)recycling", "Rihsaikling"],
	["(?<=\\p{Ll})recycler", "-Rihsaikler"],
	["(?i)recycler", "Rihsaikler"],
	["(?i)recycel", "rihsaikel"],
	["(?i)\\bhmpf\\b", "Humpf"],   # ohne Selbstlaut buchstabieren es die Stimmen
	# Abkuerzungen und Woerter
	["K\\.I\\.|\\bKI\\b", "K I"],
	# "Koin" lesen viele Stimmen als "Ko-in", "Äi" als zwei Buchstaben (Wunsch des Nutzers 28.12.2026: englisch)
	["\\bAI[- ]?Coin(s?)\\b", "Ey-Ei Keun$1"],
	["\\bAI\\b", "Ey-Ei"],
	["\\bCoin(s?)\\b", "Keun$1"],
	["CO[2₂]", "C O 2"],
	["\\bFCKW\\b", "F C K W"],
	["\\bLED\\b", "L E D"],
	["\\bz\\.\\s?B\\.", "zum Beispiel"],
	["\\bbzw\\.", "beziehungsweise"],
	["\\bca\\.", "circa"],
	["\\bDr\\.", "Doktor"],
	["\\bStd\\b\\.?", "Stunden"],
	["(\\d)\\s*Min\\b\\.?", "$1 Minuten"],
	["\\bMax['’](?!\\p{L})", "Max"],
	# Rechenzeichen
	["(?<![\\d.,])1\\s*[x×](?!\\p{L})", "einmal"],   # "1x" und "1 ×" heisst einmal, nicht "eins x"
	["(\\d)\\s*[x×]\\s*(?=\\d)", "$1 mal "],
	["(\\d)\\s*x(?!\\p{L})", "$1 mal"],
	["×", " mal "],
	["(^|[\\s(])[−-](?=\\d)", "$1minus "],
	["(^|[\\s(])\\+(?=\\d)", "$1plus "],
	["(\\d)\\s*–\\s*(?=\\d)", "$1 bis "],
	["\\s\\+\\s", " plus "],
	["\\s*=\\s*", " ist "],
	["\\s*&\\s*", " und "],
	["[~≈]\\s*", "etwa "],
	# Einheiten
	["\\s*€", " Euro"],
	["\\s*%", " Prozent"],
	["µg/m³", "Mikrogramm je Kubikmeter"],
	["µg", "Mikrogramm"],
	["km/h", "Kilometer pro Stunde"],
	["\\bkWh\\b", "Kilowattstunden"],
	["\\bMW\\b", "Megawatt"],
	["\\bkW\\b", "Kilowatt"],
	["m²", "Quadratmeter"],
	["m³", "Kubikmeter"],
	["\\s*°C", " Grad"],
	["°", " Grad"],
	["(\\d)\\s*km\\b", "$1 Kilometer"],
	["(\\d)\\s*cm\\b", "$1 Zentimeter"],
	["(\\d)\\s*m\\b", "$1 Meter"],
	["(\\d)\\s*kg\\b", "$1 Kilogramm"],
	["(?<![\\d.,])1\\s*t\\b", "eine Tonne"],
	["(\\d)\\s*t\\b", "$1 Tonnen"],
	["(?<![\\d.,])1\\s*h\\b", "eine Stunde"],
	["(\\d)\\s*h\\b", "$1 Stunden"],
	# Schraegstrich
	["(Stunden?)/Tag\\b", "$1 am Tag"],
	["/(Tag|Monat|Jahr|Woche|Stunde)\\b", " pro $1"],
	["(\\d)\\s*/\\s*(?=\\d)", "$1 von "],
	["(\\p{L})/(?=\\p{L})", "$1 oder "],
]

static func klartext(text: String) -> String:
	for a in _AUSSPRACHE:
		text = _re(a[0]).sub(text, a[1], true)
	text = _jahrzehnte(text)
	text = _klein_schreiben(text)
	return zahlen_sprechen(text).strip_edges()

# "1990er" -> "neunziger", "2010er" -> "zweitausendzehner"
static func _jahrzehnte(text: String) -> String:
	var treffer := _re("\\b(19|20)(\\d)0er").search_all(text)
	for i in range(treffer.size() - 1, -1, -1):
		var m: RegExMatch = treffer[i]
		var z := int(m.get_string(2)) * 10
		var wort := ""
		if m.get_string(1) == "20":
			wort = "zweitausend" + (_bis100(z) if z > 0 else "")
		elif z > 0:
			wort = _bis100(z)
		else:
			wort = "neunzehnhundert"
		text = text.substr(0, m.get_start()) + wort + "er" + text.substr(m.get_end())
	return text

# Grossgeschriebene Woerter (NICHT, JAHR) buchstabiert manche Stimme
const _BUCHSTABEN := ["EUR", "UNO", "IPCC", "ÖPNV", "PET", "FCKW", "LED"]

static func _klein_schreiben(text: String) -> String:
	for m in _re("(?<!\\p{L})[A-ZÄÖÜ]{3,}(?!\\p{L})").search_all(text):
		var w: String = m.get_string()
		if not _BUCHSTABEN.has(w):
			text = text.substr(0, m.get_start()) + w.to_lower() + text.substr(m.get_end())
	return text

# "1.500 Euro" oder "1500" spricht man "eintausendfünfhundert" (Wunsch des Nutzers 22.12.2026); Jahreszahlen bleiben
static func zahlen_sprechen(text: String) -> String:
	var re := RegEx.new()
	re.compile("\\d{1,3}(?:\\.\\d{3})+|\\d{4,}")
	var treffer := re.search_all(text)
	for i in range(treffer.size() - 1, -1, -1):
		var m: RegExMatch = treffer[i]
		var zahl := int(m.get_string().replace(".", ""))
		if not m.get_string().contains(".") and zahl >= 1900 and zahl <= 2100:
			continue
		text = text.substr(0, m.get_start()) + zahl_wort(zahl) + text.substr(m.get_end())
	return text

const _EINER := ["null", "ein", "zwei", "drei", "vier", "fünf", "sechs", "sieben", "acht", "neun", "zehn", "elf", "zwölf", "dreizehn", "vierzehn", "fünfzehn", "sechzehn", "siebzehn", "achtzehn", "neunzehn"]
const _ZEHNER := ["", "", "zwanzig", "dreißig", "vierzig", "fünfzig", "sechzig", "siebzig", "achtzig", "neunzig"]

static func _bis100(n: int) -> String:
	if n < 20:
		return _EINER[n]
	return (_EINER[n % 10] + "und" if n % 10 > 0 else "") + _ZEHNER[n / 10]

static func _bis1000(n: int) -> String:
	var t := ""
	if n >= 100:
		t = _EINER[n / 100] + "hundert"
	if n % 100 > 0:
		t += _bis100(n % 100)
	return t

static func zahl_wort(n: int) -> String:
	if n == 0:
		return "null"
	var t := ""
	var mio: int = n / 1000000
	if mio > 0:
		t += ("eine Million " if mio == 1 else _bis1000(mio) + " Millionen ")
	var tsd: int = (n / 1000) % 1000
	if tsd > 0:
		t += ("eintausend" if tsd == 1 else _bis1000(tsd) + "tausend")
	var rest: int = n % 1000
	if rest > 0:
		t += "eins" if rest == 1 else _bis1000(rest)
	return t.strip_edges()
