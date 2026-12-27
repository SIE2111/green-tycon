extends "res://scripts/PendelZug.gd"
# Der Zug auf dem Gleis rund um das Spielfeld (Aussenring.gd): faehrt immer im Kreis, so gross wie der grosse Zug.
# Kommt der grosse Zug an die Kreuzung, wartet er davor.

var kreuzungen: Array = []   # Zeilen (y), an denen das grosse Gleis kreuzt

func _ready() -> void:
	bild_breite = 165.0
	tempo = 2.6
	_abschnitte = [0.0]
	for i in weg.size():
		_laenge += (weg[i] as Vector2).distance_to(weg[(i + 1) % weg.size()])
		_abschnitte.append(_laenge)
	_s = randf() * _laenge
	for i in anzahl:
		var n := Node2D.new()
		n.draw.connect(_zeichne.bind(n, i))
		welt._ebene.add_child(n)
		_wagen.append(n)

func _punkt(s: float) -> Vector2:
	s = fposmod(s, _laenge)
	var i: int = clampi(_abschnitte.bsearch(s, false) - 1, 0, weg.size() - 1)
	var a: Vector2 = weg[i]
	var b: Vector2 = weg[(i + 1) % weg.size()]
	return a.lerp(b, (s - float(_abschnitte[i])) / maxf(0.001, a.distance_to(b)))

# Steht die Spitze knapp vor der Kreuzung, und der grosse Zug ist nah?
func _muss_warten() -> bool:
	var xh: float = welt.bahn.bahnhof.x + welt.bahn.GLEIS
	var p: Vector2 = _punkt(_s)
	for y in kreuzungen:
		if absf(p.y - y) < 0.5:
			var bis: float = (xh - p.x) * signf(_punkt(_s + 0.5).x - p.x)
			if bis > 1.0 and bis < 2.2 and welt.bahn.zug_kommt(y, 12.0):
				return true
	return false

func _process(delta: float) -> void:
	if _wagen.is_empty() or welt.bahn == null or _muss_warten():
		return
	_s = fposmod(_s + tempo * delta, _laenge)
	var mass: float = _mass()
	for i in anzahl:
		var vorn: float = _s - i * SCHRITT * mass
		var hinten: float = vorn - WLAENGE * mass
		var n: Node2D = _wagen[i]
		n.position = welt.iso(_punkt((vorn + hinten) / 2.0))
		n.set_meta("vorn", _punkt(vorn))
		n.set_meta("hinten", _punkt(hinten))
		n.queue_redraw()
