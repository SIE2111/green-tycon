extends Node

signal tech_constructed(tech_name: String)

# Zukunftsweisende Groß-Infrastruktur ab den 2000er Jahren
var advanced_techs: Dictionary = {
	"battery_storage": {
		"name": "Groß-Batteriespeicher",
		"required_year": 2000,
		"cost": {"lithium": 30.0, "neodymium": 15.0, "steel": 50.0},
		"energy_buffer": 200.0,
		"description": "Puffert überschüssigen Ökostrom und verhindert Blackouts.",
	},
	"ai_data_center": {
		"name": "Grünes KI-Rechenzentrum",
		"required_year": 2010,
		"cost": {"neodymium": 40.0, "electronics": 50.0, "steel": 100.0},
		"energy_consumption": 150.0,
		"optimization_bonus": 1.25, # 25% Effizienzboost für alle Fabriken
		"description": "Optimiert Logistik und CO2-Einsparung durch Künstliche Intelligenz.",
	},
}

func build_advanced_tech(tech_key: String, current_year: int) -> bool:
	if not advanced_techs.has(tech_key):
		print("Unbekannte Technologie.")
		return false

	var tech: Dictionary = advanced_techs[tech_key]

	# Zeitalter-Prüfung
	if current_year < tech["required_year"]:
		print("Technologie noch nicht erforscht! Verfügbar ab Jahr: ", tech["required_year"])
		return false

	# Materialprüfung über StorageManager
	if not StorageManager.has_resources(tech["cost"]):
		print("Nicht genügend Seltene Erden oder Baustoffe für ", tech["name"])
		return false

	for item in tech["cost"].keys():
		StorageManager.consume_resource(item, tech["cost"][item])

	tech_constructed.emit(tech["name"])
	print("Zukunftsinfrastruktur errichtet: ", tech["name"])

	# K.I. reagiert stolz auf den technologischen Meilenstein
	var context := {"tech": tech["name"], "year": current_year}
	KIManager.ask_ki(context, "Der Spieler hat gerade modernste Infrastruktur gebaut.", func(reply: String) -> void:
		print("[K.I. Tech]: ", reply)
	)
	return true
