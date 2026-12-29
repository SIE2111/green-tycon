extends RefCounted
# Eine einzige Mitteilung am iPhone, wenn Max drei Tage nicht da war (Wunsch des Nutzers 29.12.2026).
# Nur wer Ja sagt; das iPhone plant sie selbst, nichts geht ins Internet. Der Teil fuers iPhone liegt in
# ios/erinnerung/erinnerung.mm und liest die Dateien, die hier geschrieben werden.

const PLAN := "user://erinnerung.json"
const FRAGE := "user://erinnerung_frage"
const STATUS := "user://erinnerung_status.txt"
const CFG := "user://einstellungen.cfg"
const TEXT_FRAGE := "📣 Max, soll ich mich melden, wenn du drei Tage nicht da warst? Es kommt nur eine einzige Erinnerung. In den Einstellungen kannst du sie jederzeit ausschalten."

static var probe := false   # nur zum Testen am Computer

static func geht() -> bool:
	return probe or OS.has_feature("ios")

static func _wert(name: String, neu = null) -> bool:
	var c := ConfigFile.new()
	c.load(CFG)
	if neu != null:
		c.set_value("spiel", name, neu)
		c.save(CFG)
	return bool(c.get_value("spiel", name, false))

static func an() -> bool:
	return geht() and _wert("erinnerung") and status() != "nein"

static func status() -> String:
	return FileAccess.get_file_as_string(STATUS).strip_edges() if FileAccess.file_exists(STATUS) else "offen"

static func gefragt() -> bool:
	return _wert("erinnerung_gefragt")

static func gefragt_merken() -> void:
	_wert("erinnerung_gefragt", true)

# Einschalten fragt beim ersten Mal das iPhone. Zurueck kommt der Satz fuer Max.
static func setze(neu: bool) -> String:
	gefragt_merken()
	_wert("erinnerung", neu)
	if not neu:
		return "Es kommt keine Erinnerung mehr."
	if status() == "nein":
		return "Dein iPhone lässt das noch nicht zu. Öffne dort Einstellungen, dann Mitteilungen, dann Green Tycoon, und erlaube sie."
	if status() == "offen":
		var f := FileAccess.open(FRAGE, FileAccess.WRITE)
		if f != null:
			f.close()
	return "Gut, ich melde mich, wenn du drei Tage nicht da warst."

# Was in der Mitteilung steht: das Gebaeude, das als Naechstes fertig ist, sonst eine Erfindung, sonst die Ziele
static func satz(map) -> String:
	var beste: Array = []
	for a in map.aicoins._arbeiten():
		var rang: int = 0 if String(a[0]).begins_with("🚧") else (1 if String(a[0]).begins_with("💡") else 9)
		if rang < 9 and (beste.is_empty() or rang < beste[0] or (rang == beste[0] and float(a[1]) < beste[2])):
			beste = [rang, String(a[0]).get_slice(" ", 0), float(a[1]), String(a[0])]
	if not beste.is_empty():
		var tage: int = maxi(1, ceili(beste[2]))
		var name: String = map.tr(String(beste[3]).trim_prefix(String(beste[1]) + " "))
		if tage == 1:
			return map.tr("Max wartet auf dich! Schon morgen im Spiel ist es fertig: %s.") % name
		return map.tr("Max wartet auf dich! Noch %d Spieltage, dann ist es fertig: %s.") % [tage, name]
	var offen: int = map.ziel.ziele().filter(func(z): return not map.ziel.geschafft(z)).size()
	if offen > 1:
		return map.tr("Max wartet auf dich! Noch %d Ziele, dann beginnt das nächste Jahrzehnt.") % offen
	return map.tr("Max wartet auf dich! Deine Stadt soll noch grüner werden.")

# Beim Verlassen des Spiels: aufschreiben, was das iPhone melden soll
static func vormerken(map) -> void:
	if not geht():
		return
	var f := FileAccess.open(PLAN, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"an": an(), "titel": "Green Tycoon", "text": satz(map) if an() else ""}))
		f.close()
