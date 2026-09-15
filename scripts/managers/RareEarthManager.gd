extends Node

signal rare_earth_price_updated(resource_name: String, new_price: float)

# Preise und Vorkommen seltener Erden
var rare_resources: Dictionary = {
	"neodymium": {"name": "Neodym (für Magnete)", "stock": 100.0, "base_price": 50.0, "volatility": 1.5},
	"lithium": {"name": "Lithium (für Akkus)", "stock": 80.0, "base_price": 75.0, "volatility": 1.6},
	"cobalt": {"name": "Kobalt", "stock": 50.0, "base_price": 90.0, "volatility": 1.8},
}

# Wird aufgerufen, wenn sich das Jahr ändert (über den TimelineManager)
func update_market_prices(current_year: int) -> void:
	# Je näher wir der Gegenwart kommen, desto teurer werden Seltene Erden wegen der Nachfrage.
	var inflation_factor: float = 1.0 + max(0, (current_year - 1980) * 0.04)

	for key in rare_resources.keys():
		var res: Dictionary = rare_resources[key]
		var current_price: float = res["base_price"] * inflation_factor
		rare_earth_price_updated.emit(key, current_price)
		print("Marktpreis für ", res["name"], " im Jahr ", current_year, ": ", snappedf(current_price, 0.01))

func extract_rare_earth(resource_key: String, amount: float) -> bool:
	if not rare_resources.has(resource_key):
		return false

	var res: Dictionary = rare_resources[resource_key]
	if res["stock"] < amount:
		print("Vorkommen erschöpft für: ", res["name"])
		return false

	res["stock"] -= amount
	print("Erfolgreich abgebaut: ", amount, "x ", res["name"])

	# Dem Lager hinzufügen via StorageManager
	StorageManager.add_resource(resource_key, amount)
	return true
