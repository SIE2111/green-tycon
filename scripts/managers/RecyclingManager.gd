extends Node

signal recycling_completed(output_item: String, amount: float)

# Verwertbare Abfallarten und deren Recycling-Ergebnisse
var recycling_recipes: Dictionary = {
	"construction_debris": {"name": "Bauschutt", "input_amount": 20.0, "output_item": "stone", "output_amount": 12.0},
	"electronic_waste": {"name": "Elektroschrott", "input_amount": 10.0, "output_item": "neodymium", "output_amount": 3.0},
	"general_garbage": {"name": "Siedlungsabfall", "input_amount": 50.0, "output_item": "energy", "output_amount": 15.0},
}

func process_recycling(waste_type: String) -> bool:
	if not recycling_recipes.has(waste_type):
		print("Unbekannter Abfalltyp.")
		return false

	var recipe: Dictionary = recycling_recipes[waste_type]

	# Prüfen, ob genug Müll im Lager ist
	if not StorageManager.has_resources({waste_type: recipe["input_amount"]}):
		print("Nicht genügend Abfall vom Typ ", waste_type, " im Lager vorhanden.")
		return false

	# Müll verbrauchen
	StorageManager.consume_resource(waste_type, recipe["input_amount"])

	# Wertvolle Rohstoffe oder Energie gutschreiben
	StorageManager.add_resource(recipe["output_item"], recipe["output_amount"])

	recycling_completed.emit(recipe["output_item"], recipe["output_amount"])
	print("Recycling erfolgreich: ", recipe["name"], " verarbeitet zu ", recipe["output_item"])

	# K.I. kommentiert den umweltfreundlichen Kreislauf
	var context := {"action": "recycle", "type": waste_type}
	KIManager.ask_ki(context, "Der Spieler hat gerade Müll recycelt. Lobe die Nachhaltigkeit kurz.", func(reply: String) -> void:
		print("[K.I. Recycling]: ", reply)
	)
	return true
