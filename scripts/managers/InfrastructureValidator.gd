extends Node

# Prüft, ob alle Bedingungen für ein Gebäude erfüllt sind
func can_build_here(plot_id: String, building_type: String) -> Dictionary:
	var result := {"success": true, "reason": ""}

	# 1. Gehört das Grundstück überhaupt dem Spieler?
	if PropertyManager.properties.has(plot_id):
		var prop: Dictionary = PropertyManager.properties[plot_id]
		if prop["owner"] != "player":
			result["success"] = false
			result["reason"] = "Grundstück gehört dir noch nicht! Kaufe es zuerst."
			return result

	# 2. Ist eine Straße in der Nähe? (Infrastruktur-Check)
	if not has_road_connection(plot_id):
		result["success"] = false
		result["reason"] = "Keine Straßenanbindung! Baue zuerst eine Straße dorthin."
		return result

	# 3. Genug Rohstoffe im Lager?
	var required_resources: Dictionary = get_required_resources(building_type)
	if not StorageManager.has_resources(required_resources):
		result["success"] = false
		result["reason"] = "Nicht genügend Rohstoffe im Lager!"
		return result

	return result

func has_road_connection(_plot_id: String) -> bool:
	# Vereinfachte Prüfung: In einem echten Spiel wird hier geprüft, ob ein Straßenteil angrenzt.
	return true

func get_required_resources(building_type: String) -> Dictionary:
	match building_type:
		"solar_panel":
			return {"silicon": 10.0, "steel": 5.0}
		"wind_turbine":
			return {"steel": 20.0, "electronics": 5.0}
		_:
			return {"steel": 5.0}
