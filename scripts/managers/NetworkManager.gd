extends Node

# Seit 15.12.2026 liegt das Spiel in der Homearchive-Datenbank (eigenes Schema "greentycoon")
const SUPABASE_URL = "https://yahvzxcjthiayfemmrvd.supabase.co"
const SUPABASE_ANON_KEY = "sb_publishable_vCb4PuG_vIbyxr36SBXGHg_9O2l67hK"
const DB_SCHEMA = "greentycoon"

# Eigene Anmeldung (seit 19.12.2026, Wunsch des Nutzers): Spielername + Passwort, ohne E-Mail und
# getrennt von den Konten anderer Apps. Alles laeuft ueber Funktionen "spiel_*" im Schema greentycoon
# (Quelltext: supabase/anmeldung.sql); die Tabellen selbst sind von aussen gesperrt.

var access_token: String = ""   # Sitzungsschluessel
var user_id: String = ""        # "gt:<Kennung>", steht auch im lokalen Spielstand
var user_name: String = ""
var user_email: String = ""   # E-Mail des Kontos (nur zum Anzeigen, z. B. fuer „Link schicken“)

signal auth_success(user_id: String)
signal auth_error(message: String)
signal profile_loaded(profile: Dictionary)

# --- "Angemeldet bleiben": gemerkt werden Name und Sitzungsschluessel, nie das Passwort ---
const ANMELDUNG := "user://anmeldung.cfg"
var merken := true

func gemerkt() -> Dictionary:
	var c := ConfigFile.new()
	c.load(ANMELDUNG)
	return {"name": String(c.get_value("anmeldung", "name", "")), "sitzung": String(c.get_value("anmeldung", "sitzung", "")), "id": String(c.get_value("anmeldung", "id", ""))}

func _anmeldung_speichern() -> void:
	var c := ConfigFile.new()
	c.set_value("anmeldung", "name", user_name)
	c.set_value("anmeldung", "sitzung", access_token)
	c.set_value("anmeldung", "id", user_id)   # damit es auch ohne Internet weitergeht
	c.save(ANMELDUNG)

func anmeldung_vergessen() -> void:
	if FileAccess.file_exists(ANMELDUNG):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ANMELDUNG))

# Eine Funktion in der Datenbank aufrufen. Antwort: {"ok": bool, "fehler": String, ...}
func rufe(funktion: String, werte: Dictionary) -> Dictionary:
	var headers := PackedStringArray(["apikey: " + SUPABASE_ANON_KEY, "Content-Profile: " + DB_SCHEMA, "Content-Type: application/json"])
	var antwort: Dictionary = await Netz.anfrage(HTTPClient.METHOD_POST, SUPABASE_URL + "/rest/v1/rpc/" + funktion, headers, JSON.stringify(werte), 20.0)
	if not antwort["ok"]:
		return {"ok": false, "fehler": "netz"}
	var json = JSON.parse_string(antwort["text"])
	if int(antwort["code"]) != 200 or not (json is Dictionary):
		return {"ok": false, "fehler": "server %d" % int(antwort["code"])}
	return json

# Schickt den Spiel-Link an die E-Mail des Kontos (Edge Function link-mail, Resend). Antwort: {"ok": bool, "fehler": String}
func link_mail() -> Dictionary:
	var headers := PackedStringArray(["apikey: " + SUPABASE_ANON_KEY, "Content-Type: application/json"])
	var antwort: Dictionary = await Netz.anfrage(HTTPClient.METHOD_POST, SUPABASE_URL + "/functions/v1/link-mail", headers, JSON.stringify({"sitzung": access_token}), 25.0)
	if not antwort["ok"]:
		return {"ok": false, "fehler": "netz"}
	var json = JSON.parse_string(antwort["text"])
	if not (json is Dictionary):
		return {"ok": false, "fehler": "server"}
	return json

# Eine Edge Function aufrufen. Antwort: {"ok": bool, "fehler": String}
func server_funktion(name: String, werte: Dictionary) -> Dictionary:
	var headers := PackedStringArray(["apikey: " + SUPABASE_ANON_KEY, "Content-Type: application/json"])
	var antwort: Dictionary = await Netz.anfrage(HTTPClient.METHOD_POST, SUPABASE_URL + "/functions/v1/" + name, headers, JSON.stringify(werte), 25.0)
	if not antwort["ok"]:
		return {"ok": false, "fehler": "netz"}
	var json = JSON.parse_string(antwort["text"])
	return json if json is Dictionary else {"ok": false, "fehler": "server"}

# Passwort vergessen: Code an die E-Mail des Kontos (Edge Function passwort-mail). "ok" heisst nicht, dass es das Konto gibt
func passwort_code(wer: String) -> Dictionary:
	var headers := PackedStringArray(["apikey: " + SUPABASE_ANON_KEY, "Content-Type: application/json"])
	var antwort: Dictionary = await Netz.anfrage(HTTPClient.METHOD_POST, SUPABASE_URL + "/functions/v1/passwort-mail", headers, JSON.stringify({"wer": wer}), 25.0)
	if not antwort["ok"]:
		return {"ok": false, "fehler": "netz"}
	var json = JSON.parse_string(antwort["text"])
	return json if json is Dictionary else {"ok": false, "fehler": "server"}

# Mit dem Code ein neues Passwort setzen; klappt es, ist man gleich angemeldet
func passwort_neu(wer: String, code: String, passwort: String) -> Dictionary:
	var a: Dictionary = await rufe("spiel_passwort_neu", {"p_wer": wer, "p_code": code, "p_passwort": passwort})
	if a.get("ok", false):
		_angemeldet(a)
	return a

func sign_up(name: String, password: String, stadt: String, email: String = "") -> void:
	_angemeldet(await rufe("spiel_registrieren", {"p_name": name, "p_passwort": password, "p_stadt": stadt, "p_email": email}))

func sign_in(name: String, password: String) -> void:
	_angemeldet(await rufe("spiel_anmelden", {"p_name": name, "p_passwort": password}))

func anmeldung_fortsetzen() -> void:
	_angemeldet(await rufe("spiel_fortsetzen", {"p_sitzung": gemerkt()["sitzung"]}))

# Ohne Internet weiterspielen (Wunsch des Nutzers 26.12.2026): nur wer auf diesem Geraet angemeldet bleibt und
# hier schon einen eigenen Spielstand hat (sonst ueberschriebe ein leeres Spiel spaeter die Cloud)
var netz_fehlt := false

func offline_moeglich() -> bool:
	var g := gemerkt()
	return netz_fehlt and g["sitzung"] != "" and g["id"] != "" and CloudSpeicher.hat_stand(g["id"])

func offline_weiter() -> void:
	var g := gemerkt()
	access_token = g["sitzung"]
	user_id = g["id"]
	user_name = g["name"]
	emit_signal("auth_success", user_id)
	emit_signal("profile_loaded", {"username": user_name, "city_name": ""})

func _angemeldet(a: Dictionary) -> void:
	var fehler := String(a.get("fehler", ""))
	netz_fehlt = not a.get("ok", false) and (fehler == "netz" or fehler.begins_with("server"))
	if not a.get("ok", false):
		if a.get("fehler", "") == "sitzung":
			anmeldung_vergessen()
		emit_signal("auth_error", _deutsch(String(a.get("fehler", ""))))
		return
	access_token = String(a["sitzung"])
	user_id = "gt:" + String(a["id"])
	user_name = String(a["name"])
	user_email = String(a.get("email", ""))
	if merken:
		_anmeldung_speichern()
	emit_signal("auth_success", user_id)
	emit_signal("profile_loaded", {"username": user_name, "city_name": String(a.get("stadt", ""))})

# Meldungen fuer Kinder verstaendlich auf Deutsch
func _deutsch(fehler: String) -> String:
	match fehler:
		"falsch": return "Spielername oder Passwort stimmt nicht. Neu hier? Dann tippe auf „Registrieren“."
		"vergeben": return "Diesen Spielernamen gibt es schon. Nimm einen anderen oder tippe auf „Login“."
		"email": return "Diese E-Mail-Adresse sieht nicht richtig aus."
		"email_vergeben": return "Mit dieser E-Mail gibt es schon ein Konto. Tippe auf „Login“."
		"name": return "Nimm 3 bis 20 Buchstaben oder Zahlen als Spielername, oder deine E-Mail-Adresse."
		"passwort": return "Das Passwort braucht mindestens 6 Zeichen."
		"code": return "Der Code stimmt nicht oder ist abgelaufen. Schau noch einmal in die E-Mail oder hol dir einen neuen."
		"mail_aus": return "E-Mails kann das Spiel gerade nicht verschicken. Versuche es später noch einmal."
		"gesperrt": return "Zu oft falsch geraten. Warte 15 Minuten und versuche es noch einmal."
		"voll": return "Gerade melden sich sehr viele an. Versuche es in einer Stunde noch einmal."
		"sitzung": return "Bitte melde dich neu an."
		"abgebrochen": return "Die Anmeldung wurde abgebrochen."
		"anbieter": return "Die Anmeldung hat dort nicht geklappt. Versuche es noch einmal."
		"anbieter_abgelaufen": return "Das hat zu lange gedauert. Versuche es noch einmal."
		"anbieter_email": return "Mit dieser E-Mail gibt es schon ein Konto. Melde dich mit deinem Passwort an und verknüpfe es dann in den Einstellungen."
		"anbieter_vergeben": return "Damit ist schon ein anderes Konto verknüpft."
		"netz": return "Keine Verbindung zum Server. Prüfe dein Internet und versuche es noch einmal."
	return "Das hat nicht geklappt (%s)." % fehler

func update_city_name(city_name: String) -> void:
	if access_token != "":
		await rufe("spiel_stadt", {"p_sitzung": access_token, "p_stadt": city_name})

func abmelden() -> void:
	var alt := access_token
	anmeldung_vergessen()
	access_token = ""
	user_id = ""
	user_name = ""
	user_email = ""
	if alt != "":
		rufe("spiel_abmelden", {"p_sitzung": alt})

# Loescht Konto und Cloud-Spielstand
func konto_loeschen() -> bool:
	await Anbieter.trenne()
	var a: Dictionary = await rufe("spiel_konto_loeschen", {"p_sitzung": access_token})
	if not a.get("ok", false):
		return false
	abmelden()
	return true
