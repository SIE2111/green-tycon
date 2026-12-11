extends Node2D

@onready var building_placer = $BuildingPlacer
@onready var dashboard = $Dashboard
@onready var solar_button: Button = $UILayer/BuildMenu/solar_button
@onready var wind_button: Button = $UILayer/BuildMenu/wind_button
@onready var recycling_button: Button = $UILayer/BuildMenu/recycling_button
@onready var buy_quarry_button: Button = $UILayer/BuildMenu/buy_quarry_button
@onready var buy_coalyard_button: Button = $UILayer/BuildMenu/buy_coalyard_button
@onready var buy_field_button: Button = $UILayer/BuildMenu/buy_field_button

func _ready() -> void:
	# Neue Stadtkarte mit anklickbaren Gebaeuden (ersetzt die Platzhalter-Kaestchen)
	var backdrop = get_node_or_null("CityBackdrop")
	if backdrop != null:
		backdrop.visible = false
	$UILayer/BuildMenu.visible = false # ersetzt durch die Kartenhand
	var city_map = load("res://scripts/BuildingMap.gd").new()
	add_child(city_map)
	city_map.setup(dashboard)
	solar_button.pressed.connect(func(): building_placer.select_building_to_build("solar_panel"))
	wind_button.pressed.connect(func(): building_placer.select_building_to_build("wind_turbine"))
	recycling_button.pressed.connect(func(): building_placer.select_building_to_build("recycling_plant"))

	buy_quarry_button.pressed.connect(func(): _buy("plot_old_quarry"))
	buy_coalyard_button.pressed.connect(func(): _buy("plot_coal_yard"))
	buy_field_button.pressed.connect(func(): _buy("plot_empty_field"))

func _buy(plot_id: String) -> void:
	dashboard.player_capital = PropertyManager.buy_property(plot_id, dashboard.player_capital)
	dashboard.update_dashboard_ui()
