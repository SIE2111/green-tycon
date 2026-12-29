extends Node
# Setzt das ganze Spiel auf den Anfang zurueck: Jahr, Lager, Besitz, Tutorial usw.
# Merkt sich beim Start den Anfangszustand aller anderen Manager (ausser Anmeldung und K.I.)
# und stellt ihn bei reset_alles() wieder her.

# Was nicht zum Spielstand gehoert, bleibt: Anmeldung, Cloud, Netz, Schirm, Sprache ...
const AUSNAHMEN := ["ResetManager", "NetworkManager", "KIManager", "Wischen", "Schriften", "CloudSpeicher", "Netz", "Bildschirm", "Sprache", "Support", "Anbieter"]
var _start: Dictionary = {}   # Manager-Name -> {Variable: Wert}

func _ready() -> void:
	for n in get_tree().root.get_children():
		if n == self or String(n.name) in AUSNAHMEN or n.get_script() == null:
			continue
		if n is Window or not ProjectSettings.has_setting("autoload/" + String(n.name)):
			continue
		var werte := {}
		for p in n.get_property_list():
			if (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0:
				var v = n.get(p["name"])
				werte[p["name"]] = v.duplicate(true) if (v is Dictionary or v is Array) else v
		_start[String(n.name)] = werte

func reset_alles() -> void:
	for mname in _start.keys():
		var n: Node = get_tree().root.get_node_or_null(mname)
		if n == null:
			continue
		var werte: Dictionary = _start[mname]
		for k in werte.keys():
			var v = werte[k]
			n.set(k, v.duplicate(true) if (v is Dictionary or v is Array) else v)
	# Epoche zum Startjahr neu setzen
	var tl = get_tree().root.get_node_or_null("TimelineManager")
	if tl != null:
		tl.current_year = 1980
		tl.update_era(1980)
