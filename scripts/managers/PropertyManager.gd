extends Node

signal property_purchased(property_id: String, price: float)
signal building_constructed(building_type: String, position: Vector2)

# Zustand der Grundstücke in Smogville
var properties: Dictionary = {
	"plot_old_quarry": {"name": "Alter Steinbruch", "owner": "city", "price": 5000.0, "is_polluting": true},
	"plot_coal_yard": {"name": "Kohle-Lagerplatz von Korf", "owner": "korf", "price": 12000.0, "is_polluting": true},
	"plot_empty_field": {"name": "Brachland am Fluss", "owner": "city", "price": 3000.0, "is_polluting": false},
}

# Grundstück von der Stadt oder dem klammen Bürgermeister abkaufen
func buy_property(property_id: String, player_capital: float) -> float:
	if not properties.has(property_id):
		print("Grundstück existiert nicht.")
		return player_capital

	var prop: Dictionary = properties[property_id]
	if prop["owner"] == "player":
		print("Grundstück gehört dir bereits.")
		return player_capital

	var price: float = prop["price"]
	if player_capital < price:
		print("Nicht genug Kapital, um ", prop["name"], " zu kaufen. Benötigt: ", price)
		return player_capital

	player_capital -= price
	prop["owner"] = "player"
	property_purchased.emit(property_id, price)
	print("Grundstück erfolgreich erworben: ", prop["name"])

	# K.I. über den Landkauf informieren
	KIManager.ask_ki({"event": "land_acquired", "plot": prop["name"]}, "Der Spieler hat gerade ein Grundstück gekauft.", func(reply: String) -> void:
		print("[K.I. Property]: ", reply)
	)

	return player_capital

# Ein grünes Gebäude auf einem erworbenen Grundstück errichten
func build_green_structure(property_id: String, building_type: String) -> bool:
	if not properties.has(property_id):
		return false

	var prop: Dictionary = properties[property_id]
	if prop["owner"] != "player":
		print("Kann nicht bauen: Grundstück gehört dir nicht!")
		return false

	# Verschmutzendes Element bereinigen
	if prop.get("is_polluting", false):
		prop["is_polluting"] = false
		print("Umweltsünde beseitigt auf Grundstück: ", prop["name"])

	building_constructed.emit(building_type, Vector2.ZERO)
	print("Grünes Gebäude errichtet: ", building_type, " auf ", prop["name"])
	return true
