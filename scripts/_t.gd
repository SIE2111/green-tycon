extends Node
func _ready() -> void:
	var m = load("res://scenes/MainMap.tscn").instantiate()
	add_child(m)
	await get_tree().create_timer(0.3).timeout
	for c in m.get_children():
		if c.has_method("_open_room_now"):
			c._no_save = true
			c._open_room_now("altstadt_l")
	await get_tree().create_timer(0.5).timeout
	var iv = get_tree().root.find_children("*", "Control", true, false)
	for n in iv:
		if n is Button and (n as Button).text.begins_with("💡 Was"):
			(n as Button).pressed.emit()
			break
