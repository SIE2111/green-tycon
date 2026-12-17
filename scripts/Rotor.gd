extends Node2D
# Dreht die Fluegel eines Windrads auf der Karte

const TEMPO := 1.3   # Bogenmass je Sekunde, etwa eine Umdrehung in 5 Sekunden

func _process(delta: float) -> void:
	rotation = fmod(rotation + TEMPO * delta, TAU)
