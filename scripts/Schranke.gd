extends Node2D
# Eine Bahnschranke am Bahnuebergang (ab 1990). Pfosten mit Andreaskreuz und rotem Licht, der rot-weisse
# Arm liegt quer ueber der Strasse, wenn ein Zug kommt, sonst zeigt er nach oben.
# Bilder (freiwillig): assets/verkehr/schranke_auf.png und schranke_zu.png, siehe docs/bruecke_schranke.md.

const BILD := "res://assets/verkehr/schranke_%s.png"
const BILD_HOEHE := 64.0   # so hoch wird das Bild gezeichnet (Pixel)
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
	var bild: String = BILD % ("zu" if offen < 0.5 else "auf")
	if ResourceLoader.exists(bild):
		var tex: Texture2D = load(bild)
		var g: Vector2 = tex.get_size() * (BILD_HOEHE / tex.get_height())
		draw_set_transform(f, 0.0, Vector2(-1.0 if spiegeln else 1.0, 1.0))
		draw_texture_rect(tex, Rect2(-g.x / 2.0, -g.y, g.x, g.y), false)
		return
	draw_set_transform(Vector2.ZERO)
	draw_circle(f, 3.0, Color(0, 0, 0, 0.25))
	draw_line(f, f + Vector2(0, -30), Color(0.55, 0.56, 0.58), 3.0)
	# Andreaskreuz oben am Pfosten
	var k := f + Vector2(0, -34)
	for d in [Vector2(6, 4), Vector2(6, -4)]:
		draw_line(k - d, k + d, Color(0.8, 0.1, 0.1), 3.6)
		draw_line(k - d * 0.9, k + d * 0.9, Color(1, 1, 1), 1.6)
	# rotes Licht: blinkt, solange die Schranke zu ist oder sich bewegt
	var an: bool = (zu or offen < 0.98) and fmod(_blink, 0.8) < 0.4
	draw_circle(f + Vector2(0, -24), 2.6, Color(1.0, 0.15, 0.1) if an else Color(0.35, 0.08, 0.06))
	# Arm: dreht von oben (offen) auf quer ueber die Strasse (zu)
	var dreh: float = lerp_angle(arm.angle(), -PI / 2.0, offen)
	var a := f + Vector2(0, -16)
	var r := Vector2.from_angle(dreh) * arm.length()
	var teile := 6
	for i in teile:
		var p0: Vector2 = a + r * (float(i) / teile)
		var p1: Vector2 = a + r * (float(i + 1) / teile)
		draw_line(p0, p1, Color(0.85, 0.12, 0.1) if i % 2 == 0 else Color(1, 1, 1), 3.2)
	draw_circle(a, 2.6, Color(0.3, 0.3, 0.32))
