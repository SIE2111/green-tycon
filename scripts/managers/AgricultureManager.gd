extends Node

signal farm_product_harvested(product_name: String, amount: float)

# Landwirtschaftliche Produkte und Betriebe
var farms: Dictionary = {
	"wheat_field": {
		"name": "Weizen- und Roggenfeld",
		"cost": {"steel": 10.0},
		"output_item": "grain",
		"output_amount": 25.0,
		"description": "Baut Getreide für die Bevölkerung und Futter an.",
	},
	"rapeseed_field": {
		"name": "Raps-Anbaufläche (für Biotreibstoff)",
		"cost": {"steel": 15.0},
		"output_item": "rapeseed",
		"output_amount": 20.0,
		"description": "Raps liefert das Öl für die Rapsöl- und Biotreibstoff-Gewinnung.",
	},
	"livestock_farm": {
		"name": "Bauernhof (Kühe, Schafe, Schweine, Hühner)",
		"cost": {"steel": 30.0, "concrete": 20.0},
		"output_item": "organic_produce",
		"output_amount": 40.0,
		"description": "Erzeugt Lebensmittel und wertvollen Mist/Gülle für Biogasanlagen.",
	},
}

func harvest_farm(farm_key: String) -> bool:
	if not farms.has(farm_key):
		return false

	var farm: Dictionary = farms[farm_key]
	if not StorageManager.has_resources(farm["cost"]):
		print("Voraussetzungen für den Betrieb von ", farm["name"], " nicht erfüllt.")
		return false

	StorageManager.add_resource(farm["output_item"], farm["output_amount"])
	farm_product_harvested.emit(farm["output_item"], farm["output_amount"])
	print("Ernte eingefahren: ", farm["name"], " -> ", farm["output_amount"], "x ", farm["output_item"])
	return true

# Rapsöl- und Biotreibstoff-Raffinerie
func process_bio_fuel(rapeseed_amount: float) -> bool:
	if not StorageManager.has_resources({"rapeseed": rapeseed_amount}):
		print("Nicht genug Raps im Lager vorhanden.")
		return false

	StorageManager.consume_resource("rapeseed", rapeseed_amount)

	var biofuel_amount: float = rapeseed_amount * 0.5
	StorageManager.add_resource("bio_fuel", biofuel_amount)

	print("Biotreibstoff aus Raps gewonnen: ", biofuel_amount, " Liter")

	# K.I. kommentiert die grüne Energie vom Acker
	var context := {"action": "bio_fuel", "amount": biofuel_amount}
	KIManager.ask_ki(context, "Der Spieler hat gerade Rapsöl zu Biotreibstoff verarbeitet.", func(reply: String) -> void:
		print("[K.I. Agri]: ", reply)
	)
	return true
