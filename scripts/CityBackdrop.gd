extends Node2D

const START_CO2 := 500.0
const SMOKE_SCENE := "res://scenes/Smoke.tscn"
const FABRIK_BILD := "res://assets/alte_fabrik.png"

# Anzeigegroesse des Fabrik-Bildes (Seitenverhaeltnis 877:582)
const FABRIK_SIZE := Vector2(210, 139)

# Schornsteine mit Bild: Position relativ zum Gebaeude-Feld (links oben = 0,0)
const FABRIK_CHIMNEYS := [Vector2(0, -39), Vector2(30, -13), Vector2(117, -36), Vector2(135, 4)]
# Schornsteine ohne Bild (Platzhalter-Felder)
const CHIMNEYS := {
	"alte_fabrik_landmark": [Vector2(105, 5)],
	"kohlekraftwerk_landmark": [Vector2(110, 5)],
}

var smoke_nodes: Array = []

func _ready() -> void:
	if TimelineManager:
		TimelineManager.year_advanced.connect(_on_year_advanced)
	var chimneys := CHIMNEYS.duplicate()
	if _show_factory_image():
		chimneys["alte_fabrik_landmark"] = FABRIK_CHIMNEYS
	_add_smoke(chimneys)
	# Rauch an den CO2-Wert im Dashboard koppeln (Dashboard liegt neben dem Backdrop in MainMap)
	var dashboard = null
	if get_parent():
		dashboard = get_parent().get_node_or_null("Dashboard")
	if dashboard and dashboard.has_signal("co2_changed"):
		dashboard.co2_changed.connect(_on_co2_changed)
		_on_co2_changed(dashboard.current_co2)

# Ersetzt das braune Feld "Alte Fabrik" durch das Bild. Gibt true zurueck, wenn es geklappt hat.
func _show_factory_image() -> bool:
	var building = get_node_or_null("alte_fabrik_landmark")
	if building == null:
		return false
	var tex: Texture2D = null
	if ResourceLoader.exists(FABRIK_BILD):
		tex = load(FABRIK_BILD)
	elif FileAccess.file_exists(FABRIK_BILD):
		# Bild ist noch nicht von Godot importiert (nur im Editor-Lauf moeglich)
		var img := Image.load_from_file(FABRIK_BILD)
		if img:
			tex = ImageTexture.create_from_image(img)
	if tex == null:
		return false
	building.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var label = building.get_node_or_null("Label")
	if label:
		label.visible = false
	var rect := TextureRect.new()
	rect.name = "Bild"
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.size = FABRIK_SIZE
	# mittig ueber dem Feld, unten buendig
	rect.position = Vector2((building.size.x - FABRIK_SIZE.x) / 2.0, building.size.y - FABRIK_SIZE.y)
	building.add_child(rect)
	building.move_child(rect, 0)
	return true

func _add_smoke(chimneys: Dictionary) -> void:
	if not ResourceLoader.exists(SMOKE_SCENE):
		push_warning("Rauch-Szene nicht gefunden: " + SMOKE_SCENE)
		return
	var smoke_scene: PackedScene = load(SMOKE_SCENE)
	for building_name in chimneys.keys():
		var building := get_node_or_null(building_name)
		if building == null:
			continue
		var points: Array = chimneys[building_name]
		for point in points:
			var smoke = smoke_scene.instantiate()
			smoke.name = "Rauch"
			smoke.position = point
			# bei mehreren Schornsteinen pro Gebaeude weniger Partikel je Schornstein
			smoke.max_particles = maxi(6, int(16.0 / float(points.size()) * 1.6))
			building.add_child(smoke)
			smoke_nodes.append(smoke)

func _on_co2_changed(new_co2: float) -> void:
	var intensity: float = clampf(new_co2 / START_CO2, 0.0, 1.0)
	for smoke in smoke_nodes:
		smoke.intensity = intensity

func _on_year_advanced(new_year: int) -> void:
	# Platzhalter-Hook: hier später visuelles Umfärben der Landmarken
	# je nach Epoche einbauen (z.B. Kohlekraftwerk wird durch
	# Solarpark-Sprite ersetzt, sobald TechInfrastructureManager
	# die entsprechende Epoche meldet).
	pass
