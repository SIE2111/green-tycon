extends Node
# Bewegung an fertigen Orten (Wunsch des Nutzers 29.12.2026: Tiere und Menschen sollen sich immer bewegen): Kuehe, Schafe,
# Pferde, Huehner und Kroeten gehen ein paar Schritte, fressen und gehen weiter. Der Ort wird dafuer nur achtmal je Sekunde
# neu gezeichnet, und nur, wenn er zu sehen ist.

const TAKT := 0.12
var welt = null
var _rest := 0.0

func _process(d: float) -> void:
	_rest -= d
	if _rest > 0.0:
		return
	_rest = TAKT
	var ort: Node2D = get_parent()
	if welt != null and welt.verkehr != null and welt.verkehr.zu_sehen(ort.position):
		ort.queue_redraw()

static func dazu(ort: Node2D, w) -> void:
	var r = load("res://scripts/Regung.gd").new()
	r.welt = w
	ort.add_child(r)

# Wo ist Tier i gerade? [Abstand von seinem Platz, schaut nach links, geht gerade, gegangener Weg]; weit = wie weit es herumgeht
static func streift(i: int, weit: Vector2) -> Array:
	var dauer: float = 6.0 + absi(hash(i * 31)) % 40 / 10.0
	var t: float = Time.get_ticks_msec() / 1000.0 / dauer + i * 0.37
	var a: Vector2 = _punkt(i, int(t)) * weit
	var b: Vector2 = _punkt(i, int(t) + 1) * weit
	var f: float = fmod(t, 1.0) / 0.65   # zwei Drittel der Zeit gehen, dann fressen
	return [a.lerp(b, minf(1.0, f)), b.x < a.x, f < 1.0, a.distance_to(b) * minf(1.0, f)]

static func _punkt(i: int, n: int) -> Vector2:
	var h: int = absi(hash(Vector2i(i, n)))
	return Vector2(h % 201 - 100, h / 211 % 201 - 100) / 100.0
