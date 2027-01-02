extends Node
# Autoload: In jedem Fenster mit dem Finger (oder gedrueckter Maustaste) scrollen, auch wenn man auf einer
# Karte oder einem Knopf anfaengt. Kurzes Tippen bleibt ein Klick.

const SCHWELLE := 12.0   # so weit darf der Finger beim Tippen wackeln
const BREMSE := 4.0

var gewischt := false             # war die letzte Beruehrung ein Wischen? Dann gilt sie nicht als Klick
var _ziel: ScrollContainer = null
var _start := Vector2.ZERO
var _anfang := Vector2.ZERO       # Scroll-Stand beim Antippen
var _tempo := Vector2.ZERO
var _pos := Vector2.ZERO          # genauer Stand beim Ausrollen
var _rollt := false
var _zuletzt := 0

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			gewischt = false
			_rollt = false
			_tempo = Vector2.ZERO
			_ziel = null
			_start = event.position
			_merke.call_deferred()   # erst nach dem Klick steht fest, was darunter liegt
		else:
			_rollt = gewischt and _ziel != null and Time.get_ticks_msec() - _zuletzt < 80 and _tempo.length() > 60.0
			if not _rollt:
				_ziel = null
	elif event is InputEventMouseMotion and _ziel != null and not _rollt and (event.button_mask & MOUSE_BUTTON_MASK_LEFT):
		if not is_instance_valid(_ziel):
			_ziel = null
			return
		var weg: Vector2 = event.position - _start
		if not gewischt and weg.length() > SCHWELLE:
			gewischt = true
			_ziel.propagate_notification(Control.NOTIFICATION_SCROLL_BEGIN)   # Knoepfe brechen ihren Klick ab
		if gewischt:
			_pos = _anfang - weg
			_setze()
			_tempo = _tempo.lerp(-event.velocity, 0.5)
			_zuletzt = Time.get_ticks_msec()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and gewischt:
		get_viewport().set_input_as_handled()   # sonst scrollt Godot zusaetzlich selbst

# Ueber dem Sichtbaren kam etwas dazu (Fenster fuellt sich): gleich weiterwischen, ohne Sprung
func versetzt(sc: ScrollContainer, um: float) -> void:
	if _ziel == sc:
		_anfang.y += um
		_pos.y += um

func _setze() -> void:
	if _ziel.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		_ziel.scroll_horizontal = int(_pos.x)
	if _ziel.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		_ziel.scroll_vertical = int(_pos.y)

func _merke() -> void:
	var c: Node = get_viewport().gui_get_hovered_control()
	while c != null:
		if c is Range and not c is ProgressBar or c is LineEdit or c is TextEdit:
			return   # Scrollbalken, Regler und Textfelder behalten ihr eigenes Ziehen
		if c.has_meta("zieh_griff"):
			return   # am Titel wird das Fenster verschoben (Wunsch des Nutzers 2.1.2027)
		if c is ScrollContainer and (_kann(c.get_v_scroll_bar()) or _kann(c.get_h_scroll_bar())):
			_ziel = c
			_anfang = Vector2(c.scroll_horizontal, c.scroll_vertical)
			return
		c = c.get_parent()

func _kann(b: ScrollBar) -> bool:
	return b.max_value > b.page + 1.0

# Nach dem Loslassen rollt es noch kurz aus
func _process(delta: float) -> void:
	if not _rollt:
		return
	if not is_instance_valid(_ziel) or _tempo.length() < 20.0:
		_rollt = false
		_ziel = null
		return
	_pos += _tempo * delta
	_setze()
	_tempo = _tempo.lerp(Vector2.ZERO, minf(1.0, BREMSE * delta))
