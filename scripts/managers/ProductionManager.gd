extends Node

# Signal, wenn ein Produkt fertiggestellt wurde
signal production_finished(product_name: String, amount: float)

# Bekannte Produktionsrezepte mit ihren typischen Produktionszeiten
const RECIPES: Dictionary = {
	"quarry": {
		"requirements": {},
		"output_item": "stone",
		"output_amount": 10.0,
		"duration": 5.0,
	},
	"heavy_factory": {
		"requirements": {"stone": 20.0},
		"output_item": "steel",
		"output_amount": 10.0,
		"duration": 15.0,
	},
	"solar_factory": {
		"requirements": {"silicon": 15.0, "steel": 10.0},
		"output_item": "solar_component",
		"output_amount": 5.0,
		"duration": 30.0,
	},
	"green_hydrogen_plant": {
		"requirements": {"water": 30.0},
		"output_item": "hydrogen",
		"output_amount": 10.0,
		"duration": 45.0,
	},
}

# Aktive Produktionsaufträge: Array von Dictionaries
var active_productions: Array[Dictionary] = []

func start_production(recipe_name: String, requirements: Dictionary, output_item: String, output_amount: float, duration_seconds: float) -> bool:
	# Prüfen, ob genug Ressourcen vorhanden sind
	if not StorageManager.has_resources(requirements):
		print("Nicht genug Ressourcen für: ", recipe_name)
		return false

	# Ressourcen sofort verbrauchen (Start der Produktion)
	for item in requirements.keys():
		StorageManager.consume_resource(item, requirements[item])

	# Auftrag zur Warteschlange hinzufügen
	var order := {
		"recipe_name": recipe_name,
		"output_item": output_item,
		"output_amount": output_amount,
		"time_left": duration_seconds,
		"total_time": duration_seconds,
	}
	active_productions.append(order)
	print("Produktion gestartet: ", recipe_name, " (Dauert ", duration_seconds, " Sekunden)")
	return true

# Komfortfunktion für die in RECIPES hinterlegten Standardaufträge
func start_known_production(recipe_key: String) -> bool:
	if not RECIPES.has(recipe_key):
		print("Unbekanntes Rezept: ", recipe_key)
		return false

	var recipe: Dictionary = RECIPES[recipe_key]
	return start_production(recipe_key, recipe["requirements"], recipe["output_item"], recipe["output_amount"], recipe["duration"])

func _process(delta: float) -> void:
	if active_productions.is_empty():
		return

	# Rückwärts iterieren, um fertige Aufträge sicher zu entfernen
	for i in range(active_productions.size() - 1, -1, -1):
		var order: Dictionary = active_productions[i]
		order["time_left"] -= delta

		if order["time_left"] <= 0:
			# Produktion abgeschlossen -> ins Lager legen
			StorageManager.add_resource(order["output_item"], order["output_amount"])
			production_finished.emit(order["output_item"], order["output_amount"])
			print("Produktion abgeschlossen: ", order["recipe_name"])

			# Aus der Liste entfernen
			active_productions.remove_at(i)
