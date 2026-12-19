extends Node

# Seit 15.12.2026 liegt das Spiel in der Homearchive-Datenbank (eigenes Schema "greentycoon")
const SUPABASE_URL = "https://yahvzxcjthiayfemmrvd.supabase.co"
const SUPABASE_ANON_KEY = "sb_publishable_vCb4PuG_vIbyxr36SBXGHg_9O2l67hK"
const DB_SCHEMA = "greentycoon"

var access_token: String = ""
var user_id: String = ""
var user_email: String = ""
var _pending_city: String = ""

signal auth_success(user_id: String)
signal auth_error(message: String)
signal profile_loaded(profile: Dictionary)

var refresh_token: String = ""
var token_ablauf: float = 0.0       # Unix-Zeit, ab der der Zugangsschluessel nicht mehr gilt (meist nach 1 Stunde)
var _erneuert_gerade: bool = false
signal _token_erneuert

func _token_merken(json: Dictionary) -> void:
	access_token = String(json["access_token"])
	refresh_token = String(json.get("refresh_token", refresh_token))
	token_ablauf = Time.get_unix_time_from_system() + float(json.get("expires_in", 3600))
	if merken:
		_anmeldung_speichern()

# --- "Angemeldet bleiben": gemerkt werden E-Mail und Erneuerungsschluessel, nie das Passwort ---
const ANMELDUNG := "user://anmeldung.cfg"
var merken := true

func gemerkt() -> Dictionary:
	var c := ConfigFile.new()
	c.load(ANMELDUNG)
	return {"email": String(c.get_value("anmeldung", "email", "")), "token": String(c.get_value("anmeldung", "token", ""))}

func _anmeldung_speichern() -> void:
	var c := ConfigFile.new()
	c.set_value("anmeldung", "email", user_email)
	c.set_value("anmeldung", "token", refresh_token)
	c.save(ANMELDUNG)

func anmeldung_vergessen() -> void:
	if FileAccess.file_exists(ANMELDUNG):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ANMELDUNG))

func abmelden() -> void:
	anmeldung_vergessen()
	access_token = ""
	refresh_token = ""
	user_id = ""
	user_email = ""

func anmeldung_fortsetzen() -> void:
	var g := gemerkt()
	user_email = g["email"]
	var headers := PackedStringArray(["apikey: " + SUPABASE_ANON_KEY, "Content-Type: application/json"])
	var antwort: Dictionary = await Netz.anfrage(HTTPClient.METHOD_POST, SUPABASE_URL + "/auth/v1/token?grant_type=refresh_token", headers, JSON.stringify({"refresh_token": g["token"]}), 20.0)
	if not antwort["ok"]:
		emit_signal("auth_error", "Keine Verbindung zum Server. Prüfe dein Internet und versuche es noch einmal.")
		return
	var json = JSON.parse_string(antwort["text"])
	if antwort["code"] != 200 or not (json is Dictionary and json.has("access_token")):
		anmeldung_vergessen()
		emit_signal("auth_error", "Bitte melde dich neu an.")
		return
	_token_merken(json)
	user_id = json["user"]["id"]
	emit_signal("auth_success", user_id)
	fetch_profile()

# true, wenn ein gueltiger Zugangsschluessel da ist (erneuert ihn bei Bedarf selbst)
func token_pruefen() -> bool:
	if access_token == "":
		return false
	if Time.get_unix_time_from_system() < token_ablauf - 60.0:
		return true
	if refresh_token == "":
		return false
	if _erneuert_gerade:   # nur eine Erneuerung zur Zeit, der Schluessel wird dabei ausgetauscht
		await _token_erneuert
		return Time.get_unix_time_from_system() < token_ablauf - 60.0
	_erneuert_gerade = true
	var headers := PackedStringArray(["apikey: " + SUPABASE_ANON_KEY, "Content-Type: application/json"])
	var antwort: Dictionary = await Netz.anfrage(HTTPClient.METHOD_POST, SUPABASE_URL + "/auth/v1/token?grant_type=refresh_token", headers, JSON.stringify({"refresh_token": refresh_token}), 20.0)
	var json = JSON.parse_string(antwort["text"])
	var ok: bool = antwort["code"] == 200 and json is Dictionary and json.has("access_token")
	if ok:
		_token_merken(json)
	_erneuert_gerade = false
	_token_erneuert.emit()
	return ok

# Konto loeschen (greentycoon.konto_loeschen): "konto" = alles weg, "daten" = nur die Spieldaten
# (das Konto gehoert auch zu anderen Apps), "" = hat nicht geklappt
func konto_loeschen() -> String:
	if not await token_pruefen():
		return ""
	var headers := PackedStringArray(["apikey: " + SUPABASE_ANON_KEY, "Authorization: Bearer " + access_token, "Content-Profile: " + DB_SCHEMA, "Content-Type: application/json"])
	var antwort: Dictionary = await Netz.anfrage(HTTPClient.METHOD_POST, SUPABASE_URL + "/rest/v1/rpc/konto_loeschen", headers, "{}", 20.0)
	if not antwort["ok"] or int(antwort["code"]) != 200:
		return ""
	var ergebnis := String(JSON.parse_string(antwort["text"]))
	abmelden()   # danach nichts mehr in die Cloud schreiben
	return ergebnis

func sign_up(email: String, password: String) -> void:
	_auth_request("/auth/v1/signup", email, password)

func sign_in(email: String, password: String) -> void:
	_auth_request("/auth/v1/token?grant_type=password", email, password)

func _auth_request(endpoint: String, email: String, password: String) -> void:
	user_email = email
	var headers := PackedStringArray(["apikey: " + SUPABASE_ANON_KEY, "Content-Type: application/json"])
	var daten := {"email": email, "password": password}
	if endpoint.ends_with("/signup"):
		daten["data"] = {"app": "greentycoon"}   # im Spiel registriert: darf beim Loeschen ganz weg
	var antwort: Dictionary = await Netz.anfrage(HTTPClient.METHOD_POST, SUPABASE_URL + endpoint, headers, JSON.stringify(daten))
	_on_auth_response(antwort)

func _on_auth_response(antwort: Dictionary) -> void:
	if not antwort["ok"]:
		emit_signal("auth_error", "Keine Verbindung zum Server. Prüfe dein Internet und versuche es noch einmal.")
		return
	var response_code: int = antwort["code"]
	var json = JSON.parse_string(antwort["text"])
	if response_code == 200 and json is Dictionary and json.has("access_token"):
		_token_merken(json)
		user_id = json["user"]["id"]
		emit_signal("auth_success", user_id)
		fetch_profile()
	elif response_code == 200 and json is Dictionary and not json.has("access_token"):
		# Registrieren ohne Anmeldeschluessel: die Adresse hat schon ein Konto, oder die Mail muss erst bestaetigt werden
		# Neues Konto: die Antwort hat eine Kennung ("identities"), bei schon vorhandener Adresse ist sie leer
		var wer: Dictionary = json.get("user", json)
		if (wer.get("identities", []) as Array).is_empty():
			emit_signal("auth_error", "Mit dieser E-Mail gibt es schon ein Konto. Versuche „Login“.")
		else:
			emit_signal("auth_error", "Fast fertig! Wir haben dir eine E-Mail geschickt (schau auch in den Spam-Ordner). Klicke auf den Link darin und dann hier auf „Login“.")
	else:
		var msg: String = "Unbekannter Fehler"
		if json is Dictionary:
			msg = str(json.get("msg", json.get("error_description", json.get("message", msg))))
		emit_signal("auth_error", _deutsch(msg))

# Meldungen von Supabase fuer Kinder verstaendlich auf Deutsch
func _deutsch(msg: String) -> String:
	var m := msg.to_lower()
	if m.contains("invalid login credentials"):
		return "E-Mail oder Passwort stimmt nicht. Schau auch, ob in der Adresse ein Punkt statt eines Kommas steht."
	if m.contains("invalid format") or m.contains("unable to validate email"):
		return "Die E-Mail-Adresse sieht nicht richtig aus. Steht vor „com“ oder „de“ ein Punkt?"
	if m.contains("email not confirmed"):
		return "Die E-Mail ist noch nicht bestätigt. Klicke auf den Link in der Mail, die wir dir geschickt haben."
	if m.contains("already registered"):
		return "Mit dieser E-Mail gibt es schon ein Konto. Versuche „Login“."
	if m.contains("at least") and m.contains("character"):
		return "Das Passwort ist zu kurz. Nimm mindestens 6 Zeichen."
	if m.contains("rate limit") or m.contains("too many"):
		return "Zu viele Versuche. Warte ein paar Minuten und versuche es noch einmal."
	if m.contains("password") and m.contains("weak") or m.contains("pwned") or m.contains("easy to guess"):
		return "Dieses Passwort ist zu leicht zu erraten. Nimm ein anderes."
	return "Das hat nicht geklappt (%s)." % msg

func fetch_profile() -> void:
	var headers := PackedStringArray([
		"apikey: " + SUPABASE_ANON_KEY,
		"Authorization: Bearer " + access_token,
		"Accept-Profile: " + DB_SCHEMA
	])
	var antwort: Dictionary = await Netz.anfrage(HTTPClient.METHOD_GET, SUPABASE_URL + "/rest/v1/profiles?id=eq." + user_id, headers)
	var json = JSON.parse_string(antwort["text"])
	if antwort["code"] == 200 and json is Array and json.size() > 0:
		emit_signal("profile_loaded", json[0])
	elif antwort["code"] == 200 and json is Array:
		# Noch kein Profil (neuer Spieler): wird hier angelegt, in Homearchive gibt es dafuer keinen Trigger
		_create_profile()
	else:
		# sonst bliebe der Login-Schirm ewig bei "Anmeldung laeuft"
		emit_signal("auth_error", "Dein Spielerprofil konnte nicht geladen werden (%s). Versuche es noch einmal." % str(antwort["code"]))

func _create_profile() -> void:
	var headers := PackedStringArray([
		"apikey: " + SUPABASE_ANON_KEY,
		"Authorization: Bearer " + access_token,
		"Content-Type: application/json",
		"Content-Profile: " + DB_SCHEMA,
		"Prefer: return=representation"
	])
	var daten = {"id": user_id, "username": user_email}
	if _pending_city != "":
		daten["city_name"] = _pending_city
	var antwort: Dictionary = await Netz.anfrage(HTTPClient.METHOD_POST, SUPABASE_URL + "/rest/v1/profiles", headers, JSON.stringify(daten))
	var json = JSON.parse_string(antwort["text"])
	if (antwort["code"] == 200 or antwort["code"] == 201) and json is Array and json.size() > 0:
		emit_signal("profile_loaded", json[0])
	else:
		emit_signal("auth_error", "Spielerprofil konnte nicht angelegt werden (%s)." % str(antwort["code"]))

func update_city_name(city_name: String) -> void:
	_pending_city = city_name   # wird beim Anlegen des Profils (neuer Spieler) mitgegeben
	var headers := PackedStringArray([
		"apikey: " + SUPABASE_ANON_KEY,
		"Authorization: Bearer " + access_token,
		"Content-Type: application/json",
		"Content-Profile: " + DB_SCHEMA
	])
	await Netz.anfrage(HTTPClient.METHOD_PATCH, SUPABASE_URL + "/rest/v1/profiles?id=eq." + user_id, headers, JSON.stringify({"city_name": city_name}))
