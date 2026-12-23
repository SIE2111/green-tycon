extends Node2D
# Eine Bahnschranke am Bahnuebergang (ab 1990). Pfosten mit Andreaskreuz und rotem Licht, der rot-weisse
# Arm liegt quer ueber der Strasse, wenn ein Zug kommt, sonst zeigt er nach oben.
# Bild: assets/verkehr/schranke_pfosten.png (Pfosten ohne Arm, tools/deko_schneiden.py); den Arm dreht der Code.

const BILD := preload("res://assets/verkehr/schranke_pfosten.png")
const BILD_MASS := 0.22    # so gross wird das Bild gezeichnet
const TEMPO := 0.8         # so viel vom Weg schafft der Arm in einer Sekunde

var arm := Vector2(60, 30)   # Arm geschlossen, vom Pfosten aus (Bildschirm-Pixel)
var spiegeln := false        # Bild fuer die andere Strassenseite
var zu := false              # soll unten sein
var offen := 1.0             # 1 = ganz oben, 0 = ganz unten
var hoehe := 0.0             # Verschiebung nach oben, wenn der Pfosten weiter vorne einsortiert ist
var _blink := 0.0

func ist_frei() -> bool:
	return not zu and offen >= 0.98

func _process(delta: float) -> void:
	var ziel: float = 0.0 if zu else 1.0
	var vorher := offen
	offen = move_toward(offen, ziel, delta * TEMPO)
	_blink += delta
	if offen != vorher or zu:
		queue_redraw()

func _draw() -> void:
	var f := Vector2(0, hoehe)
	var s: float = -1.0 if spiegeln else 1.0
	var g: Vector2 = BILD.get_size() * BILD_MASS
	draw_set_transform(f, 0.0, Vector2(s, 1.0))
	draw_texture_rect(BILD, Rect2(-g.x / 2.0, -g.y + 5.0, g.x, g.y), false)
	draw_set_transform(Vector2.ZERO)
	# rotes Licht: blinkt, solange die Schranke zu ist oder sich bewegt
	if (zu or offen < 0.98) and fmod(_blink, 0.8) < 0.4:
		var licht := f + Vector2(6.5 * s, -36.0)
		draw_circle(licht, 5.0, Color(1.0, 0.2, 0.1, 0.35))
		draw_circle(licht, 2.8, Color(1.0, 0.2, 0.12))
	# Arm: dreht von oben (offen) auf quer ueber die Strasse (zu)
	var dreh: float = lerp_angle(arm.angle(), -PI / 2.0, offen)
	var a := f + Vector2(-4.5 * s, -19.0)
	var r := Vector2.from_angle(dreh) * arm.length()
	var teile := 6
	for i in teile:
		var p0: Vector2 = a + r * (float(i) / teile)
		var p1: Vector2 = a + r * (float(i + 1) / teile)
		draw_line(p0, p1, Color(0.85, 0.12, 0.1) if i % 2 == 0 else Color(1, 1, 1), 3.2)
	draw_circle(a, 2.6, Color(0.3, 0.3, 0.32))
