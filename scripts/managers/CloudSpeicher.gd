extends Node
# Cloud-Spielstand (seit 18.12.2026): der lokale Spielstand (user://spielstand.save, karte.save)
# wird zusaetzlich in Supabase gesichert (greentycoon.staende, nur ueber die Funktionen spiel_*),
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
var _pannen: int = 0             # so oft hintereinander ging das Sichern schief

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
	var f := FileAccess.open(SPIELSTAND, FileAccess.READ) if FileAccess.file_exists(SPIELSTAND) else null
	if f == null:
		return {"da": false, "uid": "", "saved_at": 0.0}
	# Mit get_var lesen wie geschrieben: store_var setzt die Laenge davor, bytes_to_var verstand das nicht (nie hochgeladen)
	var d = f.get_var()   # ohne Objekte, also unbedenklich
	f.close()
	if not (d is Dictionary):
		return {"da": false, "uid": "", "saved_at": 0.0}
	return {"da": true, "uid": String(d.get("uid", "")), "saved_at": float(d.get("saved_at", 0.0))}

# Liegt auf diesem Geraet ein Stand dieses Spielers (gerade geladen oder weggelegt)?
func hat_stand(wem: String) -> bool:
	return wem != "" and (_lokal_info()["uid"] == wem or FileAccess.file_exists(_weggelegt(SPIELSTAND, wem)))

# Legt einen fremden lokalen Stand zur Seite (nicht loeschen: er kann dem Nutzer noch gehoeren), weg vom Spiel
func _fremden_stand_weglegen(wem: String) -> void:
	for pfad in [SPIELSTAND, KARTE]:
		if FileAccess.file_exists(pfad):
			var ziel: String = ProjectSettings.globalize_path(_weggelegt(pfad, wem))
			if FileAccess.file_exists(ziel):
				DirAccess.remove_absolute(ziel)
			DirAccess.rename_absolute(ProjectSettings.globalize_path(pfad), ziel)

# Je Spieler eine Ablage; Staende ohne Kennung bekommen die Uhrzeit
func _weggelegt(pfad: String, wem: String) -> String:
	var z: String = wem.validate_filename() if wem != "" else str(int(Time.get_unix_time_from_system()))
	return pfad.get_basename() + "_fremd_" + z + ".sicherung"

# Kommt ein Spieler auf dasselbe Geraet zurueck, holt er seinen weggelegten Stand wieder
func _eigenen_holen(wem: String) -> void:
	if wem == "" or FileAccess.file_exists(SPIELSTAND):
		return
	for pfad in [SPIELSTAND, KARTE]:
		var ab: String = _weggelegt(pfad, wem)
		if FileAccess.file_exists(ab):
			_lokal_loeschen(pfad)
			DirAccess.rename_absolute(ProjectSettings.globalize_path(ab), ProjectSettings.globalize_path(pfad))

# Beim Abmelden: ist alles gesichert, bleibt auf dem Geraet nichts vom Spieler zurueck
func nach_abmeldung_aufraeumen() -> void:
	var lok := _lokal_info()   # nur wegraeumen, was sicher in der Cloud liegt
	if letzter_fehler == "" and lok["da"] and lok["uid"] == NetworkManager.user_id and float(lok["saved_at"]) <= _hoch_stand:
		_lokal_loeschen(SPIELSTAND)
		_lokal_loeschen(KARTE)

# --- Anmeldung: Abgleich, danach wird die Karte geladen ---

# false = der Stand laesst sich gerade nicht holen und auf dem Geraet liegt keiner: dann nicht losspielen,
# sonst ueberschriebe ein leeres neues Spiel den guten Stand in der Cloud
func herunterladen() -> bool:
	var gut: bool = await _abgleichen()
	if gut and _falsches_jahr():
		_fremden_stand_weglegen("falsches_jahr")
	return gut

# Am 29.12.2026 bekam ein neues Konto Jahr und Lager vom Spieler davor: ein Stand ab 1990, in dem nie ein Jahrzehnt zu Ende
# ging und fast nichts erfunden ist. So einer wird weggelegt, das Spiel beginnt neu im Jahr 1980.
func _falsches_jahr() -> bool:
	var f := FileAccess.open(SPIELSTAND, FileAccess.READ) if aktiv() and FileAccess.file_exists(SPIELSTAND) else null
	var d = f.get_var() if f != null else null
	if not (d is Dictionary) or not (d.get("ziel") is Dictionary) or int(d.get("year", 1980)) < 1990:
		return false
	return (d["ziel"].get("sterne", {}) as Dictionary).is_empty() and not (d["ziel"].get("verlauf", {}) as Dictionary).has("1990") and (d.get("researched", []) as Array).size() < 4

func _abgleichen() -> bool:
	_bereit = false
	if not aktiv():
		_bereit = true
		return true
	var lok := _lokal_info()
	# Ein Stand gehoert nur dem Spieler mit seiner Kennung (Wunsch des Nutzers 22.12.2026). Auch Staende ohne Kennung
	# bekommt kein neues Konto: sie werden zur Seite gelegt (user://sicherung_*.save) statt uebernommen.
	if lok["da"] and lok["uid"] != NetworkManager.user_id:
		_fremden_stand_weglegen(lok["uid"])
		lok = _lokal_info()
	if not lok["da"]:
		_eigenen_holen(NetworkManager.user_id)
		lok = _lokal_info()
		if not lok["da"]:
			_fremden_stand_weglegen("")   # eine Karte ohne Spielstand gehoert niemandem
	var meins: bool = lok["uid"] == NetworkManager.user_id
	var a: Dictionary = await NetworkManager.rufe("spiel_laden", {"p_sitzung": NetworkManager.access_token})
	for i in 2:   # kurzer Aussetzer: gleich noch einmal
		if a.get("ok", false) or lok["da"]:
			break
		await get_tree().create_timer(2.0).timeout
		a = await NetworkManager.rufe("spiel_laden", {"p_sitzung": NetworkManager.access_token})
	if not a.get("ok", false):
		# Cloud nicht erreichbar: nie einen fremden lokalen Stand uebernehmen, sonst weiterspielen wie bisher
		letzter_fehler = "Cloud nicht erreichbar (%s)" % String(a.get("fehler", ""))
		if lok["da"] and not meins:
			_lokal_loeschen(SPIELSTAND)
			_lokal_loeschen(KARTE)
		_bereit = lok["da"] and meins
		return _bereit
	if a.get("stand") == null:
		if lok["da"] and not meins:   # Stand eines anderen Spielers auf diesem Geraet: neuer Spieler faengt neu an
			_lokal_loeschen(SPIELSTAND)
			_lokal_loeschen(KARTE)
		_hoch_stand = 0.0
		_bereit = true
		return true
	var z: Dictionary = a["stand"]
	var cloud_zeit: float = float(z.get("saved_at", 0.0))
	if lok["da"] and meins and float(lok["saved_at"]) > cloud_zeit:
		_hoch_stand = cloud_zeit   # lokal ist neuer: bleibt, wird gleich hochgeladen
		_bereit = true
		return true
	# Cloud gewinnt
	_lokal_schreiben(SPIELSTAND, Marshalls.base64_to_raw(String(z.get("spielstand", ""))))
	var k = z.get("karte")
	if k is String and k != "":
		_lokal_schreiben(KARTE, Marshalls.base64_to_raw(k))
	else:
		_lokal_loeschen(KARTE)
	_hoch_stand = cloud_zeit
	_bereit = true
	return true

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
	var a: Dictionary = await NetworkManager.rufe("spiel_speichern", {"p_sitzung": NetworkManager.access_token,
		"p_spielstand": Marshalls.raw_to_base64(_lokal_lesen(SPIELSTAND)),
		"p_karte": Marshalls.raw_to_base64(karte) if not karte.is_empty() else null,
		"p_saved_at": lok["saved_at"]})
	if a.get("ok", false):
		_hoch_stand = float(lok["saved_at"])
		letzter_fehler = ""
		_pannen = 0
	else:
		var f := String(a.get("fehler", ""))
		letzter_fehler = "Sichern fehlgeschlagen (%s)" % f
		if f != "netz" and f != "sitzung":   # fehlendes Internet ist kein Fehler im Spiel
			_pannen += 1
			if _pannen == 3:
				Support.melde("Dein Spielstand lässt sich gerade nicht in der Cloud sichern", letzter_fehler)
	_laeuft = false

# Neues Spiel: auch die Sicherung loeschen, sonst kommt der alte Stand bei der naechsten Anmeldung zurueck
func loeschen() -> void:
	_hoch_stand = 0.0
	if not aktiv():
		return
	await NetworkManager.rufe("spiel_stand_loeschen", {"p_sitzung": NetworkManager.access_token})
