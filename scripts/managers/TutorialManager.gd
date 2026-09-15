extends Node

signal tutorial_step_completed(step_index: int)

enum Step {
	WELCOME_1980,
	BUILD_QUARRY,
	CHECK_STORAGE,
	DEFEAT_KORF_PLANS,
	COMPLETED,
}

var current_step: int = Step.WELCOME_1980
var is_active: bool = true

func _ready() -> void:
	print("TutorialManager gestartet. K.I. übernimmt die Führung.")

func start_tutorial() -> void:
	if not is_active:
		return
	show_ki_dialog("K.I.", "System-Boot erfolgreich. Willkommen im Jahr 1980, Boss!")
	show_ki_dialog("K.I.", "Schritt 1: Wir brauchen Rohstoffe. Lass uns einen Steinbruch bauen.")

func advance_step() -> void:
	current_step += 1
	match current_step:
		Step.BUILD_QUARRY:
			show_ki_dialog("K.I.", "Ausgezeichnet! Der Steinbruch liefert Materialien.")
		Step.CHECK_STORAGE:
			show_ki_dialog("K.I.", "Überprüfe den StorageManager, um sicherzustellen, dass genug Rohstoffe da sind.")
		Step.DEFEAT_KORF_PLANS:
			show_ki_dialog("K.I.", "Der Bürgermeister versucht über die Stadtkasse, dich zu bremsen. Bleib wachsam!")
		Step.COMPLETED:
			show_ki_dialog("K.I.", "Tutorial abgeschlossen. Das grüne Imperium kann beginnen!")
			is_active = false

	tutorial_step_completed.emit(current_step)

func show_ki_dialog(sender: String, text: String) -> void:
	print("[" + sender + "]: " + text)
	# Hier wird später das UI-Fenster für den Dialog getriggert
