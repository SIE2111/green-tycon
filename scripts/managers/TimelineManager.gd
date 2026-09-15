extends Node

signal year_advanced(new_year: int)
signal era_changed(era_name: String)

var current_year: int = 1980
var target_year: int = 2026 # Oder Gegenwart
var years_per_real_minute: int = 2 # Bestimmt die Geschwindigkeit des Zeitraffers

# Historische Epochen des Spiels
const ERAS: Array[Dictionary] = [
	{"start": 1980, "end": 1988, "name": "Die verrauchte Ära (1980–1988)", "description": "Kohle und Stahl dominieren Smogville."},
	{"start": 1989, "end": 1996, "name": "Die ersten Warnungen (1989–1996)", "description": "Erste Umweltwellen nach dem Erdgipfel in Rio de Janeiro."},
	{"start": 1997, "end": 2007, "name": "Das Kyoto-Dilemma (1997–2007)", "description": "Strengere CO₂-Grenzwerte setzen die Kohleindustrie unter Druck."},
	{"start": 2008, "end": 2026, "name": "Die grüne Revolution (2008–Gegenwart)", "description": "Die letzten fossilen Bastionen fallen."},
]

var current_era_name: String = ""

func _ready() -> void:
	update_era(current_year)
	print("TimelineManager gestartet. Startjahr: ", current_year)

# Wird über einen Timer im Hauptspiel aufgerufen (z. B. jede Sekunde oder Minute)
func advance_time(years_to_add: int = 1) -> void:
	current_year += years_to_add
	year_advanced.emit(current_year)

	check_era_transition(current_year)

	# K.I. über den Jahreswechsel informieren
	var context := {"year": current_year, "era": current_era_name}
	KIManager.ask_ki(context, "Das Jahr hat gewechselt. Gib einen kurzen Statusbericht.", func(reply: String) -> void:
		print("[K.I. Zeit-Update]: ", reply)
	)

func check_era_transition(year: int) -> void:
	for era in ERAS:
		if year >= era["start"] and year <= era["end"]:
			if current_era_name != era["name"]:
				current_era_name = era["name"]
				era_changed.emit(current_era_name)
				print("Neue Epoche erreicht: ", current_era_name)
			break

# Initialisiert die Epoche beim Spielstart, ohne ein doppeltes Startsignal zu feuern
func update_era(year: int) -> void:
	for era in ERAS:
		if year >= era["start"] and year <= era["end"]:
			current_era_name = era["name"]
			break

func get_current_era_info() -> Dictionary:
	for era in ERAS:
		if current_year >= era["start"] and current_year <= era["end"]:
			return era
	return ERAS[0]
