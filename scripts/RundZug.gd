extends "res://scripts/PendelZug.gd"
# Die Wagen des grossen Zugs in den Kurven und auf den anderen Seiten des Kreises (Aussenring.gd). Bahn.gd sagt fuer jeden
# Wagen, wo er ist; auf der Geraden am Bahnhof zeigt Bahn.gd ihre eigenen Bilder.

var folge: Array = []   # Bildnamen der Wagen

func _ready() -> void:
	bild_breite = 165.0
	for i in anzahl:
		var n := Node2D.new()
		n.visible = false
		n.draw.connect(_zeichne.bind(n, i))
		welt._ebene.add_child(n)
		_wagen.append(n)

func _process(_delta: float) -> void:
	pass

func _wagen_name(nr: int) -> String:
	return folge[nr]

func setze(i: int, vorn: Vector2, hinten: Vector2) -> void:
	var n: Node2D = _wagen[i]
	n.position = welt.iso((vorn + hinten) / 2.0)
	n.set_meta("vorn", vorn)
	n.set_meta("hinten", hinten)
	n.queue_redraw()

func zeige(i: int, an: bool) -> void:
	_wagen[i].visible = an
