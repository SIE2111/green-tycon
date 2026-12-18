extends Node
# Cloud-Spielstand (seit 18.12.2026): der lokale Spielstand (user://spielstand.save, karte.save)
# wird zusaetzlich in Supabase gesichert (Tabelle greentycoon.savegames, nur eigener Zeilenzugriff per RLS),
# damit er auf anderen Geraeten und nach dem Loeschen der Browserdaten noch da ist.
# Gespielt wird immer lokal; die Cloud ist die Sicherung. Ohne Anmeldung (Testmodus) tut dieses Skript nichts.
# Regel bei der Anmeldung (herunterladen): der neuere Stand gewinnt (saved_at im Spielstand), ein lokaler
# Stand eines anderen Spielers wird nie uebernommen. Format: rohe Dateibytes als Base64, version 1.

const SPIELSTAND := "user://spielstand.save"
const KARTE := "user://karte.save"
const HOCH_SEKUNDEN := 60.0

var _hoch_stand: float = 0.0     # saved_at des zuletzt hochgeladenen oder heruntergeladenen Standes
var _laeuft: bool = false
var _bereit: bool = false        # erst nach dem Abgleich bei der Anmeldung wird hochgeladen
var letzter_fehler: String = ""

func _ready() -> void:
	var t := Timer.new()
	t.wait_time = HOCH_SEKUNDEN
	t.autostart = true
	t.timeout.connect(hochladen)
	add_child(t)

func aktiv() -> bool:
	return NetworkManager.access_token != "" and NetworkManager.user_id != ""

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		hochladen()

# --- Hilfen ---

func _kopf(extra: Array = []) -> PackedStringArray:
	var h := PackedStringArray([
		"apikey: " + NetworkManager.SUPABASE_ANON_KEY,
		"Authorization: Bearer " + NetworkManager.access_token,
		"Accept-Profile: " + NetworkManager.DB_SCHEMA,
		"Content-Profile: " + NetworkManager.DB_SCHEMA,
		"Content-Type: application/json",
	])
	for e in extra:
		h.append(e)
	return h

# Rueckgabe: {"code": int, "daten": Variant}
func _anfrage(methode: int, pfad: String, body: String = "", extra: Array = []) -> Dictionary:
	if not await NetworkManager.token_pruefen():
		return {"code": 401, "daten": null}
	var http := HTTPRequest.new()
	http.timeout = 30.0
	add_child(http)
	var fehler := http.request(NetworkManager.SUPABASE_URL + "/rest/v1/savegames" + pfad, _kopf(extra), methode, body)
	if fehler != OK:
		http.queue_free()
		return {"code": 0, "daten": null}
	var antwort: Array = await http.request_completed
	http.queue_free()
	var text: String = (antwort[3] as PackedByteArray).get_string_from_utf8()
	return {"code": int(antwort[1]), "daten": JSON.parse_string(text) if text != "" else null}

func _lokal_lesen(pfad: String) -> PackedByteArray:
	if not FileAccess.file_exists(pfad):
		return PackedByteArray()
	return FileAccess.get_file_as_bytes(pfad)

func _lokal_schreiben(pfad: String, bytes: PackedByteArray) -> void:
	var f := FileAccess.open(pfad, FileAccess.WRITE)
	if f != null:
		f.store_buffer(bytes)
		f.close()

func _lokal_loeschen(pfad: String) -> void:
	if FileAccess.file_exists(pfad):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(pfad))

# Wer und wann steht im lokalen Spielstand: {"da": bool, "uid": String, "saved_at": float}
func _lokal_info() -> Dictionary:
	var b := _lokal_lesen(SPIELSTAND)
	if b.is_empty():
		return {"da": false, "uid": "", "saved_at": 0.0}
	var d = bytes_to_var(b)   # ohne Objekte, also unbedenklich
	if not (d is Dictionary):
		return {"da": false, "uid": "", "saved_at": 0.0}
	return {"da": true, "uid": String(d.get("uid", "")), "saved_at": float(d.get("saved_at", 0.0))}

# --- Anmeldung: Abgleich, danach wird die Karte geladen ---

func herunterladen() -> void:
	_bereit = false
	if not aktiv():
		_bereit = true
		return
	var lok := _lokal_info()
	var meins: bool = lok["uid"] == "" or lok["uid"] == NetworkManager.user_id
	var a := await _anfrage(HTTPClient.METHOD_GET, "?user_id=eq." + NetworkManager.user_id + "&select=spielstand,karte,saved_at,version")
	if a["code"] != 200 or not (a["daten"] is Array):
		# Cloud nicht erreichbar: nie einen fremden lokalen Stand uebernehmen, sonst weiterspielen wie bisher
		letzter_fehler = "Cloud nicht erreichbar (%s)" % str(a["code"])
		if lok["da"] and not meins:
			_lokal_loeschen(SPIELSTAND)
			_lokal_loeschen(KARTE)
		_bereit = lok["da"] and meins or not lok["da"]
		return
	var zeilen: Array = a["daten"]
	if zeilen.is_empty():
		if lok["da"] and not meins:   # Stand eines anderen Spielers auf diesem Geraet: neuer Spieler faengt neu an
			_lokal_loeschen(SPIELSTAND)
			_lokal_loeschen(KARTE)
		_hoch_stand = 0.0
		_bereit = true
		return
	var z: Dictionary = zeilen[0]
	var cloud_zeit: float = float(z.get("saved_at", 0.0))
	if lok["da"] and meins and float(lok["saved_at"]) > cloud_zeit:
		_hoch_stand = cloud_zeit   # lokal ist neuer: bleibt, wird gleich hochgeladen
		_bereit = true
		return
	# Cloud gewinnt
	_lokal_schreiben(SPIELSTAND, Marshalls.base64_to_raw(String(z.get("spielstand", ""))))
	var k = z.get("karte")
	if k is String and k != "":
		_lokal_schreiben(KARTE, Marshalls.base64_to_raw(k))
	else:
		_lokal_loeschen(KARTE)
	_hoch_stand = cloud_zeit
	_bereit = true

# --- Sichern ---

func hochladen() -> void:
	if _laeuft or not _bereit or not aktiv():
		return
	var lok := _lokal_info()
	if not lok["da"] or float(lok["saved_at"]) <= _hoch_stand:
		return
	if lok["uid"] != NetworkManager.user_id:
		return   # gehoert (noch) nicht diesem Spieler; das naechste Speichern im Spiel traegt die Kennung ein
	_laeuft = true
	var karte := _lokal_lesen(KARTE)
	var zeile := {
		"user_id": NetworkManager.user_id,
		"spielstand": Marshalls.raw_to_base64(_lokal_lesen(SPIELSTAND)),
		"karte": Marshalls.raw_to_base64(karte) if not karte.is_empty() else null,
		"saved_at": lok["saved_at"],
		"version": 1,
		"updated_at": Time.get_datetime_string_from_system(true) + "Z",
	}
	var a := await _anfrage(HTTPClient.METHOD_POST, "?on_conflict=user_id", JSON.stringify(zeile), ["Prefer: resolution=merge-duplicates,return=minimal"])
	if a["code"] == 200 or a["code"] == 201 or a["code"] == 204:
		_hoch_stand = float(lok["saved_at"])
		letzter_fehler = ""
	else:
		letzter_fehler = "Sichern fehlgeschlagen (%s)" % str(a["code"])
	_laeuft = false

# Neues Spiel: auch die Sicherung loeschen, sonst kommt der alte Stand bei der naechsten Anmeldung zurueck
func loeschen() -> void:
	_hoch_stand = 0.0
	if not aktiv():
		return
	await _anfrage(HTTPClient.METHOD_DELETE, "?user_id=eq." + NetworkManager.user_id)
