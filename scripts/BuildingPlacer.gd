extends Node2D

## Einfaches Klick-Menü für Gebäude: Spieler wählt ein Gebäude aus und klickt
## damit auf ein Grundstück. Platzierung läuft über InfrastructureValidator
## (Straße/Grundstück/Rohstoffe) und PropertyManager (tatsächlicher Bau).

signal placement_failed(reason: String)

# Welches Gebäude soll aktuell gebaut werden? (z. B. "solar_panel")
var selected_building: String = ""

# Wird aufgerufen, wenn der Spieler im Menü auf einen Button klickt
func select_building_to_build(building_name: String) -> void:
	selected_building = building_name
	print("Ausgewählt: ", building_name, ". Klicke auf ein freies Grundstück!")

# Wenn der Spieler mit der Maus in das Spiel klickt
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if selected_building != "":
			var click_position := get_global_mouse_position()
			attempt_placement(click_position)

func attempt_placement(pos: Vector2) -> void:
	var plot_id := _find_plot_at(pos)
	if plot_id == "":
		print("Hier gibt es kein Grundstück zum Bebauen.")
		placement_failed.emit("Hier gibt es kein Grundstück zum Bebauen.")
		return

	var check := InfrastructureValidator.can_build_here(plot_id, selected_building)
	if not check["success"]:
		print("[Baustopp] ", check["reason"])
		placement_failed.emit(check["reason"])
		return

	if not PropertyManager.build_green_structure(plot_id, selected_building):
		placement_failed.emit("Bau konnte nicht abgeschlossen werden.")
		return

	print("Platziere ", selected_building, " an Position: ", pos)

	# K.I. lobt den Spieler für den Bau
	KIManager.ask_ki({"action": "built", "item": selected_building}, "Der Spieler hat gerade ein Gebäude gebaut.", func(reply: String) -> void:
		print("[K.I.]: ", reply)
	)

	# Auswahl nach dem Bau wieder zurücksetzen
	selected_building = ""

# Platzhalter für die Grundstücks-Erkennung per Mausklick: Solange es noch
# keine Kartenszene mit Grundstücks-Flächen (Phase 5+) gibt, kann keine
# echte Positionsabfrage stattfinden. Sobald die Karte existiert, ersetzt
# eine echte Kollisionsabfrage (z. B. per Area2D) diese Funktion.
func _find_plot_at(_pos: Vector2) -> String:
	for plot_id in PropertyManager.properties.keys():
		if PropertyManager.properties[plot_id]["owner"] == "player":
			return plot_id
	return ""
