extends Node
# Anmelden mit Apple und Google (Wunsch des Nutzers 29.12.2026), neben Spielername und Passwort. Die Knoepfe gibt es erst,
# wenn der Anbieter auf dem Server eingerichtet ist (Edge Function anbieter-login, Anleitung docs/login_apple_google.md).
# Ablauf: starte() holt die Adresse, der Spieler meldet sich beim Anbieter an, zurueck kommt ein Code, der nur zusammen
# mit dem hier erzeugten Geheimnis gilt (hole). Im Web laedt die Seite dabei neu, am iPhone oeffnet ios/erinnerung/anmeldung.mm
# das Fenster von Apple und spricht ueber zwei Dateien mit dem Spiel.

const FUNKTION := "anbieter-login"
const SEITE := "https://sie2111.github.io/green-tycon/"   # nur dorthin schickt der Server im Web zurueck
const START := "user://anmeldung_start.json"
const ANTWORT := "user://anmeldung_antwort.txt"
const NAMEN := {"apple": "Apple", "google": "Google"}

var liste: Array = []        # eingerichtete Anbieter
var verknuepft: Array = []   # damit ist das angemeldete Konto verbunden
var meldung := ""            # zeigt der naechste Schirm einmal an
var probe := false           # nur zum Testen am Computer
var _laeuft := false

func _ready() -> void:
	NetworkManager.auth_success.connect(func(_id): lade())

func geht() -> bool:
	if probe or OS.has_feature("ios"):
		return true
	return OS.has_feature("web") and String(JavaScriptBridge.eval("location.href", true)).begins_with(SEITE)

func _server(werte: Dictionary) -> Dictionary:
	return await NetworkManager.server_funktion(FUNKTION, werte)

func lade() -> void:
	if not geht():
		return
	var a: Dictionary = await _server({"aktion": "liste", "sitzung": NetworkManager.access_token})
	if a.get("ok", false):
		liste = a.get("anbieter", []).filter(func(x): return NAMEN.has(x))
		verknuepft = a.get("verknuepft", [])

func nimm_meldung() -> String:
	var t := meldung
	meldung = ""
	return t

# Knopf nach den Vorgaben der Anbieter: Apple schwarz, Google weiss mit buntem G
func knopf(anbieter: String, text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.icon = load("res://assets/login/%s.svg" % anbieter)
	b.expand_icon = false
	b.add_theme_constant_override("icon_max_width", 24)
	b.add_theme_constant_override("h_separation", 10)
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 48)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 17)
	var dunkel := anbieter == "apple"
	for f in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(f, Color.WHITE if dunkel else Color(0.12, 0.12, 0.12))
	for z in ["normal", "hover", "pressed"]:
		var s := StyleBoxFlat.new()
		s.bg_color = Color.BLACK if dunkel else Color.WHITE
		if z != "normal":
			s.bg_color = Color(0.2, 0.2, 0.2) if dunkel else Color(0.94, 0.94, 0.94)
		s.border_color = Color.BLACK if dunkel else Color(0.45, 0.47, 0.46)
		s.set_border_width_all(1)
		s.set_corner_radius_all(12)
		s.set_content_margin_all(8)
		b.add_theme_stylebox_override(z, s)
	return b

# Anmelden oder (verbinden = true) mit dem angemeldeten Konto verknuepfen.
# Antwort {"ok", "code", "geheim"} oder {"ok": false, "fehler"}; im Web laedt die Seite neu und zurueck() macht weiter
func starte(anbieter: String, verbinden: bool = false) -> Dictionary:
	if _laeuft:
		return {"ok": false, "fehler": "abgebrochen"}
	_laeuft = true
	var geheim := Crypto.new().generate_random_bytes(32).hex_encode()
	var web := OS.has_feature("web")
	var a: Dictionary = await _server({"aktion": "start", "anbieter": anbieter, "ziel": "web" if web else "app",
		"geheim_hash": geheim.sha256_text(), "sitzung": NetworkManager.access_token if verbinden else ""})
	if a.get("ok", false) and web:
		var merke := JSON.stringify({"geheim": geheim, "merken": NetworkManager.merken})
		JavaScriptBridge.eval("sessionStorage.setItem('gt_anmeldung', %s); location.assign(%s);" % [JSON.stringify(merke), JSON.stringify(String(a["url"]))], true)
		await get_tree().create_timer(20.0).timeout   # die Seite ist laengst weg
		a = {"ok": false, "fehler": "netz"}
	elif a.get("ok", false):
		a = _lies(await _iphone(String(a["url"])), geheim)
	_laeuft = false
	return a

func _iphone(url: String) -> String:
	if FileAccess.file_exists(ANTWORT):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ANTWORT))
	var f := FileAccess.open(START, FileAccess.WRITE)
	f.store_string(JSON.stringify({"url": url}))
	f.close()
	var ende := Time.get_ticks_msec() + 14 * 60000   # der Vorgang gilt 15 Minuten
	while Time.get_ticks_msec() < ende:
		await get_tree().create_timer(0.3).timeout
		if FileAccess.file_exists(ANTWORT):
			var t := FileAccess.get_file_as_string(ANTWORT)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(ANTWORT))
			return t
	return "fehler=anbieter_abgelaufen"

# "anmeldung=<Code>" oder "fehler=<Grund>", davor darf eine Adresse stehen
func _lies(t: String, geheim: String) -> Dictionary:
	for teil in t.strip_edges().get_slice("?", t.get_slice_count("?") - 1).split("&"):
		if teil.begins_with("anmeldung="):
			return {"ok": true, "code": teil.trim_prefix("anmeldung="), "geheim": geheim}
		if teil.begins_with("fehler="):
			return {"ok": false, "fehler": teil.trim_prefix("fehler=")}
	return {"ok": false, "fehler": "anbieter"}

# Web: kommt die Seite gerade vom Anbieter zurueck? Leer, wenn nicht
func zurueck() -> Dictionary:
	if not OS.has_feature("web"):
		return {}
	var h := String(JavaScriptBridge.eval("location.hash.slice(1)", true))
	if not h.begins_with("anmeldung=") and not h.begins_with("fehler="):
		return {}
	var m = JSON.parse_string(String(JavaScriptBridge.eval("(function(){var m = sessionStorage.getItem('gt_anmeldung') || '{}'; sessionStorage.removeItem('gt_anmeldung'); history.replaceState(null, '', location.pathname); return m;})()", true)))
	if not (m is Dictionary) or not m.has("geheim"):   # nicht von hier gestartet
		return {}
	NetworkManager.merken = bool(m.get("merken", true))
	return _lies(h, String(m["geheim"]))

# Den Code einloesen. Fehler "neu": noch kein Konto, Spielername fehlt
func hole(a: Dictionary, name: String = "", stadt: String = "") -> Dictionary:
	return await _server({"aktion": "abholen", "code": a["code"], "geheim": a["geheim"], "name": name, "stadt": stadt})

# Aus den Einstellungen. Zurueck kommt der Satz fuer Max
func verbinde(anbieter: String) -> String:
	var a: Dictionary = await starte(anbieter, true)
	if a.get("ok", false):
		a = await hole(a)
	return ergebnis(a)

func ergebnis(a: Dictionary) -> String:
	if a.get("ok", false) and a.has("verknuepft"):
		if not verknuepft.has(a["verknuepft"]):
			verknuepft.append(a["verknuepft"])
		return tr("Verknüpft! Ab jetzt kannst du dich auch mit %s anmelden.") % NAMEN.get(a["verknuepft"], "")
	return NetworkManager._deutsch(String(a.get("fehler", "")))

# Vor dem Loeschen des Kontos die Verbindung bei Apple beenden (Vorgabe von Apple). Klappt es nicht, wird trotzdem geloescht
func trenne() -> void:
	if not verknuepft.has("apple"):
		return
	var a: Dictionary = await _server({"aktion": "trennen", "sitzung": NetworkManager.access_token})
	if not a.get("ok", false):
		meldung = "Dein Konto ist gelöscht. Die Verbindung bei Apple beendest du selbst: iPhone-Einstellungen, dein Name, „Mit Apple anmelden“."
	verknuepft = []
