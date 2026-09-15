extends Node

signal hydro_plant_constructed(plant_name: String, energy_output: float)

# Wasserkraft-Anlagen ohne gigantische Berg-Staudämme
var hydro_plants: Dictionary = {
	"run_of_river_plant": {
		"name": "Flusskraftwerk (Niederdruck)",
		"cost": {"steel": 40.0, "concrete": 60.0},
		"energy_output": 50.0,
		"co2_impact": 2.0, # Minimaler ökologischer Fußabdruck
		"description": "Nutzt die natürliche Strömung des Flusses in Smogville, ohne einen Damm zu bauen.",
	},
	"low_land_reservoir": {
		"name": "Dezentes Flachland-Speicherwerk",
		"cost": {"steel": 70.0, "concrete": 90.0, "lithium": 10.0},
		"energy_output": 110.0,
		"co2_impact": 5.0,
		"description": "Kompakter Speicher für überschüssigen Strom direkt am Flussufer.",
	},
}

func build_hydro_plant(plant_key: String) -> bool:
	if not hydro_plants.has(plant_key):
		print("Unbekannter Kraftwerkstyp.")
		return false

	var plant: Dictionary = hydro_plants[plant_key]

	# Materialprüfung über StorageManager
	if not StorageManager.has_resources(plant["cost"]):
		print("Nicht genügend Materialien für ", plant["name"])
		return false

	for item in plant["cost"].keys():
		StorageManager.consume_resource(item, plant["cost"][item])

	# Energie gutschreiben
	StorageManager.add_resource("energy", plant["energy_output"])

	hydro_plant_constructed.emit(plant["name"], plant["energy_output"])
	print("Wasserkraftwerk errichtet: ", plant["name"], " (Liefert ", plant["energy_output"], " Energie)")

	# K.I. kommentiert die saubere Energie am Fluss
	var context := {"plant": plant["name"]}
	KIManager.ask_ki(context, "Der Spieler hat gerade ein Wasserkraftwerk gebaut.", func(reply: String) -> void:
		print("[K.I. Hydro]: ", reply)
	)
	return true
