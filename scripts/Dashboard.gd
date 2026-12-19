extends Control

signal co2_changed(new_co2: float)

@onready var capital_label: Label = $TopBar/HBoxContainer/CapitalLabel
@onready var co2_label: Label = $TopBar/HBoxContainer/Co2Label
@onready var year_label: Label = $TopBar/HBoxContainer/YearLabel
@onready var storage_label: Label = $StoragePanel/VBoxContainer/StorageLabel

var player_capital: float = 10000.0 # Startkapital 1980 (Handbuch nennt 1.000 EUR, Grundstuecke kosten aber 3.000 bis 12.000)
var current_co2: float = 565.0      # Tonnen CO2 (Startwert unter der Smog-Glocke)

func _ready() -> void:
	update_dashboard_ui()
	StorageManager.inventory_changed.connect(_on_inventory_changed)
	TimelineManager.year_advanced.connect(_on_year_advanced)

func update_dashboard_ui() -> void:
	capital_label.text = "Kapital: %d €" % int(round(player_capital))
	co2_label.text = "CO2: %d t" % int(round(current_co2))
	year_label.text = "Jahr: %s" % str(TimelineManager.current_year)
	co2_changed.emit(current_co2)

	# Lagerbestände dynamisch zusammenfassen
	var storage_text := "Lagerbestand:\n"
	for item in StorageManager.inventory.keys():
		storage_text += "- %s: %s\n" % [item, StorageManager.inventory[item]]
	storage_label.text = storage_text

func _on_inventory_changed(_resource_type: String, _new_quantity: float) -> void:
	update_dashboard_ui()

func _on_year_advanced(_new_year: int) -> void:
	update_dashboard_ui()
