extends RefCounted
# Vorlesen ausserhalb der Raeume: Vorgeschichte, Einfuehrung und die Sprechblase von K.I.
# Die Figuren in den Raeumen spricht Interior.gd. Der Schalter "sprache_an" gilt fuer beide.

# Name -> [bevorzugte Stimme, Tonhoehe, Tempo]
# Tonhoehen nah an 1.0: stark verstellte Stimmen klingen blechern
const SPRECHER := {
	"K.I.": [["Stefan", "Michael"], 1.2, 1.05],
	"Max": [["Michael", "Stefan"], 1.3, 1.08],
	"Viktor Brachvogel": [["Stefan", "Michael"], 0.8, 0.95],
	"Erzähler": [["Stefan", "Michael"], 0.95, 1.0],
}

static func an() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load("user://einstellungen.cfg") == OK:
		return bool(cfg.get_value("spiel", "sprache_an", true))
	return true

# iPhone und Android haben andere Stimmen als der PC (dort Stefan/Michael/Katja/Hedda)
# Maenner- und Frauenstimmen nach Namen (Windows, iPhone, Browser); Android nennt keine Namen
const MANN := ["Stefan", "Michael", "Conrad", "Florian", "Killian", "Markus", "Yannick", "Martin", "Viktor", "Reed", "Eddy", "Rocko", "Grandpa"]
const FRAU := ["Katja", "Hedda", "Amala", "Seraphina", "Vicki", "Marlene", "Anna", "Helena", "Petra", "Flo", "Sandy", "Shelley", "Grandma", "Google Deutsch"]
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
	var liste: Array = waehle(s[0], false)
	if liste.is_empty():
		return
	var ton: float = MAX_TON_HANDY if wer == "Max" and am_handy() else float(s[1])
	DisplayServer.tts_speak(klartext(text), liste[0], 85, ton, float(s[2]))

# Die besten deutschen Stimmen des Geraets fuer Mann oder Frau, Wunschnamen zuerst.
# Leer, wenn es keine Stimme gibt.
static func waehle(wunsch: Array, frau: bool) -> Array:
	var ids: PackedStringArray = DisplayServer.tts_get_voices_for_language("de")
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
	["[\\x{1F000}-\\x{1FFFF}\\x{2300}-\\x{27BF}\\x{2B00}-\\x{2BFF}\\x{FE0F}]", ""],
	["K\\.I\\.", "K I"],
	["CO[2₂]", "C O 2"],
	["z\\.\\s?B\\.", "zum Beispiel"],
	["(\\d)\\s*[x×]\\s*(?=\\d)", "$1 mal "],
	["(^|[\\s(])[−-](?=\\d)", "$1minus "],
	["(^|[\\s(])\\+(?=\\d)", "$1plus "],
	["\\s*€", " Euro"],
	["\\s*%", " Prozent"],
	["µg", "Mikrogramm"],
	["(\\d)\\s*kg\\b", "$1 Kilogramm"],
	["(?<![\\d.,])1\\s*t\\b", "eine Tonne"],
	["(\\d)\\s*t\\b", "$1 Tonnen"],
	["(?<![\\d.,])1\\s*h\\b", "eine Stunde"],
	["(\\d)\\s*h\\b", "$1 Stunden"],
	["→", ", "],
]

static func klartext(text: String) -> String:
	for a in _AUSSPRACHE:
		text = _re(a[0]).sub(text, a[1], true)
	return zahlen_sprechen(text)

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
