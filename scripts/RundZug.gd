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
		var huelle := Node2D.new()   # ihre Hoehe zaehlt beim Sortieren, der Wagen darin bleibt, wo er ist
		var ab := Node2D.new()
		welt._ebene.add_child(huelle)
		huelle.add_child(ab)
		ab.add_child(n)
		_huellen.append(huelle)
		_wagen.append(n)

func _process(_delta: float) -> void:
	pass

func _wagen_name(nr: int) -> String:
	return folge[nr]

func setze(i: int, vorn: Vector2, hinten: Vector2) -> void:
	var n: Node2D = _wagen[i]
	n.position = welt.iso((vorn + hinten) / 2.0)
	tiefe(i, n.position.y)
	n.set_meta("vorn", vorn)
	n.set_meta("hinten", hinten)
	n.queue_redraw()

# Nur die Sortierhoehe, gezeichnet wird an derselben Stelle
func tiefe(i: int, y: float) -> void:
	_huellen[i].position.y = y
	_huellen[i].get_child(0).position.y = -y

func zeige(i: int, an: bool) -> void:
	_wagen[i].visible = an
