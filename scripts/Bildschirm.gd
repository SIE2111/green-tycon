extends Node
# Auf dem Handy ist 1280x720 zu klein zum Lesen: die ganze Oberflaeche groesser zeichnen (Wunsch des
# Nutzers). Die logische Breite bleibt mindestens BREITE, damit die Leiste unten hineinpasst,
# Tablets werden deshalb kaum vergroessert.

const BREITE := 1100.0
const HOECHSTENS := 1.45
var erzwingen := false   # nur zum Testen am PC

func _ready() -> void:
	for merkmal in ["mobile", "web_ios", "web_android"]:
		if OS.has_feature(merkmal):
			anpassen()
			get_window().size_changed.connect(anpassen)
			return

func anpassen() -> void:
	var w := get_window()
	var s := Vector2(w.size)
	if s.x <= 0.0 or s.y <= 0.0:
		return
	var breite: float = s.x / minf(s.x / 1280.0, s.y / 720.0)   # logische Breite ohne Vergroesserung
	var f: float = clampf(breite / BREITE, 1.0, HOECHSTENS)
	if not is_equal_approx(w.content_scale_factor, f):
		w.content_scale_factor = f

# Ein Tipp neben das Eingabefeld schliesst die Bildschirm-Tastatur wieder (Wunsch des Nutzers)
func _input(ev: InputEvent) -> void:
	if not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		return
	var feld: Control = get_viewport().gui_get_focus_owner()
	if (feld is LineEdit or feld is TextEdit) and not feld.get_global_rect().has_point(ev.position):
		feld.release_focus()
		DisplayServer.virtual_keyboard_hide()
