extends RefCounted
# Musikstueck aus einer Liste waehlen (Wunsch des Nutzers 29.12.2026); Antippen spielt es gleich. Rahmen wie bei der Stimme.

const Fenster = preload("res://scripts/StimmenFenster.gd")

static func oeffne(map: Node, beim_zu: Callable) -> void:
	Fenster.rahmen(map, "🎵 Musik", _fuellen.bind(map.musik), beim_zu)

static func _fuellen(v: VBoxContainer, musik: Node) -> void:
	for c in v.get_children():
		v.remove_child(c)
		c.queue_free()
	for s in [["aus", "Aus"], ["", "Abwechselnd"]] + musik.STUECKE:
		var id: String = s[0]
		var jetzt: bool = not musik.an if id == "aus" else musik.an and musik.wahl == id
		var zeichen := "✔ " if jetzt else ""
		var b: Button = Fenster._knopf(zeichen + v.tr(s[1]), func():
			if id == "aus":
				musik.schalte(false)
			else:
				musik.waehle(id)
			_fuellen.call_deferred(v, musik))
		v.add_child(b)
