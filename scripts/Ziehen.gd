extends RefCounted
# Ein Textfenster mit dem Finger (oder der Maus) verschieben (Wunsch des Nutzers). Der Versatz wird
# je Name gemerkt, bis das Spiel beendet wird.

static var gemerkt := {}
var ziel: Control
var name := ""
var _zieht := false
var tipp: Callable   # nur antippen (ohne Schieben), falls gesetzt
var _weit := 0.0

# griff: nur dort anfassen (Titelzeile), sonst am ganzen Fenster
func _init(fenster: Control, wie: String, griff: Control = null) -> void:
	ziel = fenster
	name = wie
	fenster.mouse_filter = Control.MOUSE_FILTER_STOP
	if griff != null:
		griff.mouse_filter = Control.MOUSE_FILTER_STOP
		griff.set_meta("zieh_griff", true)   # dort verschiebt der Finger das Fenster, er rollt nicht (Wischen.gd)
		griff.gui_input.connect(_eingabe)
		return
	fenster.gui_input.connect(_eingabe)

func weg() -> Vector2:
	return gemerkt.get(name, Vector2.ZERO)

# nach jedem neuen Platzieren: vom gewohnten Platz aus wieder dorthin schieben
func anwenden() -> void:
	_schiebe(weg())

func _schiebe(d: Vector2) -> Vector2:
	if not is_instance_valid(ziel) or not ziel.is_inside_tree():
		return Vector2.ZERO
	var max_p: Vector2 = (ziel.get_viewport_rect().size - ziel.size).max(Vector2.ZERO)
	var neu: Vector2 = (ziel.global_position + d).clamp(Vector2.ZERO, max_p)
	var echt: Vector2 = neu - ziel.global_position
	ziel.global_position = neu
	return echt

func _eingabe(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			_weit = 0.0
		elif _zieht and _weit < 10.0 and tipp.is_valid():
			tipp.call()   # erst beim Loslassen, sonst trifft der Klick die Karte darunter
		_zieht = ev.pressed
	elif ev is InputEventMouseMotion and _zieht:
		_weit += ev.relative.length()
		gemerkt[name] = weg() + _schiebe(ev.relative)
