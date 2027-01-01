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
const PRUEF_SEKUNDEN := 15.0
const BASIS := "user://cloud_stand.cfg"   # je Spieler: welchen Stand der Cloud dieses Geraet zuletzt kannte

# Immer nur ein Geraet zur Zeit (Wunsch des Nutzers 1.1.2027): Wer sich anmeldet, uebernimmt das Konto.
# Das andere Geraet haelt an, sichert nichts mehr und kann mit "Hier weiterspielen" den neuesten Stand holen.
var _geraet := Crypto.new().generate_random_bytes(16).hex_encode()   # je Spielstart neu, auch fuer zwei Browser-Fenster
var _beansprucht := false        # hat sich dieses Geraet schon als das aktive gemeldet?
var _prueft := false
var _sperre: CanvasLayer = null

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
	var p := Timer.new()
	p.wait_time = PRUEF_SEKUNDEN
	p.autostart = true
	p.timeout.connect(pruefen)
	add_child(p)

func aktiv() -> bool:
	return NetworkManager.access_token != "" and NetworkManager.user_id != ""

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		hochladen()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_APPLICATION_RESUMED:
		pruefen()

# --- Nur ein Geraet zur Zeit ---

func _basis(was: String) -> float:
	var c := ConfigFile.new()
	c.load(BASIS)
	return float(c.get_value(NetworkManager.user_id.validate_filename(), was, -1.0))

func _merke(was: String, wert: float) -> void:
	var c := ConfigFile.new()
	c.load(BASIS)
	c.set_value(NetworkManager.user_id.validate_filename(), was, wert)
	c.save(BASIS)

static func _gleich(a: float, b: float) -> bool:
	return absf(a - b) < 0.5

# Hat inzwischen ein anderes Geraet in die Cloud geschrieben? (dann gilt die Cloud, auch wenn die Uhr hier vorgeht)
func _woanders_gespielt(cloud_zeit: float) -> bool:
	var basis: float = _basis("basis")
	return basis >= 0.0 and not _gleich(cloud_zeit, basis) and not _gleich(cloud_zeit, _basis("versuch"))

func _nehmen() -> void:
	var a: Dictionary = await NetworkManager.rufe("spiel_geraet", {"p_sitzung": NetworkManager.access_token, "p_geraet": _geraet, "p_nehmen": true})
	if a.get("ok", false):
		_beansprucht = true

func pruefen() -> void:
	if _prueft or _sperre != null or not _bereit or not aktiv():
		return
	_prueft = true
	var a: Dictionary = await NetworkManager.rufe("spiel_geraet", {"p_sitzung": NetworkManager.access_token, "p_geraet": _geraet, "p_nehmen": false})
	if a.get("ok", false) and not a.get("aktiv", true) and aktiv():
		var frei := false
		if not _beansprucht:   # ohne Internet gestartet: hat seither niemand anderer gespielt, geht es einfach weiter
			var l: Dictionary = await NetworkManager.rufe("spiel_laden", {"p_sitzung": NetworkManager.access_token})
			if not l.get("ok", false):
				_prueft = false
				return
			var z = l.get("stand")
			frei = z == null or _gleich(float(z.get("saved_at", 0.0)), _basis("basis"))
		if frei:
			await _nehmen()
		else:
			sperren()
	_prueft = false

# Das Spiel steht still, bis Max hier weiterspielen soll
func sperren() -> void:
	if _sperre != null:
		return
	_bereit = false
	DisplayServer.tts_stop()
	_sperre = CanvasLayer.new()
	_sperre.layer = 125
	_sperre.process_mode = Node.PROCESS_MODE_ALWAYS
	var grund := ColorRect.new()
	grund.color = Color(0.07, 0.17, 0.11, 0.96)
	grund.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sperre.add_child(grund)
	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sperre.add_child(mitte)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	mitte.add_child(v)
	for zeile in [["📱 Du spielst gerade auf einem anderen Gerät", 30], ["Damit nichts durcheinanderkommt, ist das Spiel hier angehalten.", 20]]:
		var l := Label.new()
		l.text = zeile[0]
		l.add_theme_font_size_override("font_size", zeile[1])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	var b := Button.new()
	b.text = "▶ Hier weiterspielen"
	b.custom_minimum_size = Vector2(320, 64)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 24)
	v.add_child(b)
	var fehler := Label.new()
	fehler.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fehler.add_theme_color_override("font_color", Color(1.0, 0.6, 0.5))
	v.add_child(fehler)
	b.pressed.connect(_hier_weiter.bind(b, fehler))
	get_tree().root.add_child(_sperre)
	get_tree().paused = true

# Den neuesten Stand holen und die Karte damit neu aufbauen
func _hier_weiter(knopf: Button, fehler: Label) -> void:
	knopf.disabled = true
	fehler.text = ""
	if aktiv():
		var a: Dictionary = await NetworkManager.rufe("spiel_laden", {"p_sitzung": NetworkManager.access_token})
		if not a.get("ok", false):
			fehler.text = "Dein Spielstand lässt sich gerade nicht laden. Prüfe dein Internet und versuche es noch einmal."
			knopf.disabled = false
			return
	get_tree().paused = false
	var sanduhr = load("res://scripts/Ladeschirm.gd").zeige(self)
	var alt: Node = get_tree().current_scene
	if alt != null:   # zuerst weg mit dem alten Spiel, sonst speichert es ueber den geholten Stand
		alt.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	ResetManager.reset_alles()
	_sperre.queue_free()
	_sperre = null
	if await herunterladen():
		sanduhr.wechsle("res://scenes/MainMap.tscn")
	else:
		sanduhr.weg()
		get_tree().change_scene_to_file("res://scenes/MainScreen.tscn")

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
	_beansprucht = false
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
	await _nehmen()   # zuerst uebernehmen: das andere Geraet sichert danach nichts mehr, dann erst laden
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
		if not _woanders_gespielt(cloud_zeit):
			_hoch_stand = cloud_zeit   # lokal ist neuer: bleibt, wird gleich hochgeladen
			_merke("basis", cloud_zeit)
			_bereit = true
			return true
		for pfad in [SPIELSTAND, KARTE]:   # der Stand von diesem Geraet bleibt als Sicherung liegen
			if FileAccess.file_exists(pfad):
				DirAccess.copy_absolute(ProjectSettings.globalize_path(pfad), ProjectSettings.globalize_path(pfad.get_basename() + "_vorher.sicherung"))
	# Cloud gewinnt
	_lokal_schreiben(SPIELSTAND, Marshalls.base64_to_raw(String(z.get("spielstand", ""))))
	var k = z.get("karte")
	if k is String and k != "":
		_lokal_schreiben(KARTE, Marshalls.base64_to_raw(k))
	else:
		_lokal_loeschen(KARTE)
	_hoch_stand = cloud_zeit
	_merke("basis", cloud_zeit)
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
	_merke("versuch", float(lok["saved_at"]))   # kommt die Antwort nicht an, erkennt das Geraet seinen eigenen Stand wieder
	var a: Dictionary = await NetworkManager.rufe("spiel_sichern", {"p_sitzung": NetworkManager.access_token, "p_geraet": _geraet,
		"p_spielstand": Marshalls.raw_to_base64(_lokal_lesen(SPIELSTAND)),
		"p_karte": Marshalls.raw_to_base64(karte) if not karte.is_empty() else null,
		"p_saved_at": lok["saved_at"]})
	if a.get("ok", false):
		_hoch_stand = float(lok["saved_at"])
		_merke("basis", _hoch_stand)
		letzter_fehler = ""
		_pannen = 0
	elif String(a.get("fehler", "")) == "woanders":
		_laeuft = false
		await pruefen()
		return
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
	if aktiv():
		_merke("basis", -1.0)
		_merke("versuch", -1.0)
	if not aktiv():
		return
	await NetworkManager.rufe("spiel_stand_loeschen", {"p_sitzung": NetworkManager.access_token})
