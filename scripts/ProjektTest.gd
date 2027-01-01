extends PanelContainer
# Admin: ein Stadt-Projekt zum Ausprobieren (Wunsch des Nutzers 1.1.2027). Vorher werden Spielstand und Karte zur Seite
# gelegt, gespeichert wird nichts, und beim Beenden kommt alles zurueck und die Karte wird neu geladen. Wird die App
# mitten im Test beendet, holt der naechste Start den alten Stand zurueck (zuruecklegen in BuildingMap._ready).

const DATEIEN := ["user://spielstand.save", "user://karte.save"]
const ENDUNG := ".vor_test"

var map
var id: String = ""
var _titel: Label
var _ort := Vector2.INF

static func zuruecklegen() -> void:
	for pfad in DATEIEN:
		if FileAccess.file_exists(pfad + ENDUNG):
			DirAccess.copy_absolute(pfad + ENDUNG, pfad)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(pfad + ENDUNG))

func starte(karte, projekt: String) -> void:
	map = karte
	id = projekt
	map._save_game()
	for pfad in DATEIEN:
		if FileAccess.file_exists(pfad):
			DirAccess.copy_absolute(pfad, pfad + ENDUNG)
	map._no_save = true
	var st = map.auftraege.stadt
	st.test_id = id
	st.aktiv = id
	st.bereit = ""
	st.bewerb = {}
	st.plan = []
	st.offen = 0
	st.verzug = 0
	st.verloren.erase(id)
	name = "ProjektTest"
	add_theme_stylebox_override("panel", map._leisten_kasten(Color(0.13, 0.17, 0.15), Color(0.95, 0.75, 0.3), 3))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	add_child(v)
	_titel = Label.new()
	_titel.add_theme_font_size_override("font_size", 15)
	v.add_child(_titel)
	var reihe := HBoxContainer.new()
	v.add_child(reihe)
	for k in [["❓ Fragen", _fragen], ["▶ +3 Monate", func(): _monate(3)], ["✔ Fertig", func(): _monate(12)], ["🔍 Baustelle", _hin], ["✖ Beenden", _ende]]:
		var b := Button.new()
		b.text = k[0]
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 40)
		b.pressed.connect(k[1])
		reihe.add_child(b)
	map._area.add_child(self)
	_setze(0)
	_hin.call_deferred()

func _process(_delta: float) -> void:
	var st = map.auftraege.stadt
	var p: Dictionary = st.eintrag(id)
	_titel.text = "🔑 %s %s: %s %d/12" % [p["emoji"], tr(p["name"]), tr("Monat"), int(st.stand.get(id, 0))]
	position = Vector2(8.0, map._area.size.y - size.y - 128.0)   # unten links ueber der Leiste, dort verdeckt sie nichts

func _setze(monat: int) -> void:
	var st = map.auftraege.stadt
	st.stand[id] = monat
	st._zeit = 0
	st._bilder_stand = ""
	st.auffrischen()
	map._arbeit_welt()
	if id == "seilbahn":
		map._seilbahn_anlegen()
		st._zeit = 0
		st._bilder_stand = ""
		st.auffrischen()
	var o: Dictionary = st.arbeitsort()
	if not o.is_empty():
		_ort = o["ort"]

func _monate(n: int) -> void:
	var st = map.auftraege.stadt
	if st.fertig(id):
		return
	st.aktiv = id
	st.offen = 0
	var monat: int = mini(12, int(st.stand.get(id, 0)) + n)
	_setze(monat)
	if monat >= 12:
		st._abschluss(st.eintrag(id))
	else:
		_hin()

# Die Ausschreibung im Rathaus wie im Spiel, mit den Fragen dieses Projekts
func _fragen() -> void:
	var st = map.auftraege.stadt
	st.aktiv = ""
	st.bereit = ""
	st.bewerb = {}
	st.verloren.erase(id)
	_setze(0)
	map._open_room_now("rathaus")

func _hin() -> void:
	var o: Dictionary = map.auftraege.stadt.arbeitsort()
	if not o.is_empty():
		_ort = o["ort"]
	if _ort != Vector2.INF:
		map._center_on(map._welt.iso(_ort))

func _ende() -> void:
	zuruecklegen()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/MainMap.tscn")
