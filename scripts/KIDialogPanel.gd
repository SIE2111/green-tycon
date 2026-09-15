extends Control

@onready var text_label: RichTextLabel = $Panel/VBoxContainer/RichTextLabel
@onready var input_field: LineEdit = $Panel/VBoxContainer/HBoxContainer2/LineEdit
@onready var ask_button: Button = $Panel/VBoxContainer/HBoxContainer2/AskButton

func _ready() -> void:
	ask_button.pressed.connect(_on_ask_button_pressed)
	input_field.text_submitted.connect(_on_input_submitted)
	# Beispiel: K.I. beim Start begrüßen lassen
	trigger_ki_interaction("Das System wurde gebootet. Wir sind online, Boss.")

func trigger_ki_interaction(prompt_text: String) -> void:
	text_label.text = "[K.I.]: Analysiere..."

	# Aktuellen Spielkontext für die KI zusammenstellen
	var context := {
		"year": TimelineManager.current_year,
		"era": TimelineManager.current_era_name,
	}

	# Anfrage an den KIManager schicken
	KIManager.ask_ki(context, prompt_text, func(reply: String) -> void:
		display_typed_text(reply)
	)

# Text anzeigen (Retro-Schreibmaschineneffekt kommt in der UI-Feinarbeit)
func display_typed_text(full_text: String) -> void:
	text_label.text = "[K.I.]: " + full_text

func _on_ask_button_pressed() -> void:
	_ask_from_input()

func _on_input_submitted(_text: String) -> void:
	_ask_from_input()

func _ask_from_input() -> void:
	var question := input_field.text.strip_edges()
	if question == "":
		return
	input_field.text = ""
	trigger_ki_interaction(question)
