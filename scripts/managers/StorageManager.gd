extends Node

# Signal, damit UI-Elemente oder Fabriken bei Bestandsänderungen benachrichtigt werden
signal inventory_changed(resource_type: String, new_quantity: float)
signal storage_limit_reached(resource_type: String)

# Maximale Lagerkapazität pro Rohstofftyp (kann später durch Lagerhäuser erhöht werden)
const MAX_STORAGE_CAPACITY: float = 1000.0

# Das zentrale Lager-Dictionary
var inventory: Dictionary = {
	"stone": 100.0,      # Grundrohstoff aus dem Steinbruch
	"silicon": 50.0,     # Für Solarmodule
	"steel": 80.0,       # Für Windkraft- und Fabrikanlagen
	"water": 200.0,      # Für grüne Wasserstoff-Produktion
	"food": 150.0,       # Für die Arbeiterversorgung
	"electronics": 20.0, # Für komplexe Steuerungen
}

func _ready() -> void:
	print("StorageManager initialisiert. Lagerbestand geladen.")

# Rohstoff hinzufügen (z. B. durch Produktion im Steinbruch). Unbekannte
# Rohstofftypen werden automatisch mit 0.0 im Lager angelegt, damit neue
# Manager (Seltene Erden, Recycling, Landwirtschaft, ...) keine eigene
# Registrierung im StorageManager brauchen.
func add_resource(resource_type: String, amount: float) -> bool:
	if not inventory.has(resource_type):
		inventory[resource_type] = 0.0

	var current_amount: float = inventory[resource_type]
	if current_amount + amount > MAX_STORAGE_CAPACITY:
		inventory[resource_type] = MAX_STORAGE_CAPACITY
		storage_limit_reached.emit(resource_type)
		print("Lagerlimit erreicht für: ", resource_type)
		return false

	inventory[resource_type] = current_amount + amount
	inventory_changed.emit(resource_type, inventory[resource_type])
	return true

# Rohstoff entfernen (z. B. für den Bau von Solarmodulen)
func consume_resource(resource_type: String, amount: float) -> bool:
	if not inventory.has(resource_type):
		return false

	var current_amount: float = inventory[resource_type]
	if current_amount < amount:
		print("Nicht genügend ", resource_type, " im Lager! Benötigt: ", amount, ", vorhanden: ", current_amount)
		return false

	inventory[resource_type] = current_amount - amount
	inventory_changed.emit(resource_type, inventory[resource_type])
	return true

# Prüfen, ob genug Ressourcen für ein Rezept (Stückliste) vorhanden sind
func has_resources(requirements: Dictionary) -> bool:
	for item in requirements.keys():
		var required_amount: float = requirements[item]
		if inventory.get(item, 0.0) < required_amount:
			return false
	return true

# Die Stückliste (Recipe Check) für eine Fabrik verarbeiten
func process_recipe(requirements: Dictionary, output_item: String, output_amount: float) -> bool:
	if not has_resources(requirements):
		return false

	for item in requirements.keys():
		consume_resource(item, requirements[item])
	add_resource(output_item, output_amount)
	return true
