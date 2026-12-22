extends RefCounted
# Vorlesen ausserhalb der Raeume: Vorgeschichte, Einfuehrung und die Sprechblase von K.I.
# Die Figuren in den Raeumen spricht Interior.gd. Der Schalter "sprache_an" gilt fuer beide.

# Name -> [maennliche Stimme zuerst, Tonhoehe, Tempo]
const SPRECHER := {
	"K.I.": [["Stefan", "Michael"], 1.45, 1.08],
	"Max": [["Michael", "Stefan"], 1.7, 1.12],
	"Viktor Brachvogel": [["Stefan", "Michael"], 0.5, 0.95],
	"Erzähler": [["Stefan", "Michael"], 0.95, 1.0],
}

static func an() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load("user://einstellungen.cfg") == OK:
		return bool(cfg.get_value("spiel", "sprache_an", true))
	return true

# iPhone und Android haben andere Stimmen als der PC (dort Stefan/Michael/Katja/Hedda)
const HANDY_MANN := ["Markus", "Yannick", "Martin", "Reed", "Eddy"]
const HANDY_FRAU := ["Anna", "Helena", "Petra"]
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
	var stimmen: PackedStringArray = DisplayServer.tts_get_voices_for_language("de")
	if stimmen.is_empty():
		if not OS.has_feature("web"):
			return
		stimmen = PackedStringArray([""])   # Browser laedt die Stimmen erst nach: dann spricht seine Standardstimme (Seite ist "de")
	var s: Array = SPRECHER.get(wer, SPRECHER["Erzähler"])
	var wahl: String = stimmen[0]
	for name in s[0] + HANDY_MANN:
		for v in stimmen:
			if v.to_lower().contains(String(name).to_lower()):
				wahl = v
				break
		if wahl.to_lower().contains(String(name).to_lower()):
			break
	var emoji := RegEx.new()
	emoji.compile("[\\x{1F000}-\\x{1FFFF}\\x{2600}-\\x{27BF}\\x{FE0F}]")
	var klar: String = emoji.sub(text, "", true).replace("K.I.", "K I").replace("CO2", "C O 2").replace("[b]", "").replace("[/b]", "")
	# "2 × 2" oder "3x3" liest die Stimme als "zwei mal zwei" (Wunsch des Nutzers)
	var mal := RegEx.new()
	mal.compile("(\\d)\\s*[x×]\\s*(?=\\d)")
	klar = mal.sub(klar, "$1 mal ", true)
	klar = zahlen_sprechen(klar)
	var ton: float = MAX_TON_HANDY if wer == "Max" and am_handy() else float(s[1])
	DisplayServer.tts_speak(klar, wahl, 85, ton, float(s[2]))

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
