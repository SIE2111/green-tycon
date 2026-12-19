extends Node
# Auf dem Handy ist 1280x720 zu klein zum Lesen: die ganze Oberflaeche groesser zeichnen (Wunsch des
# Nutzers). Die logische Breite bleibt mindestens BREITE, damit die Leiste unten hineinpasst,
# Tablets werden deshalb kaum vergroessert.

const BREITE := 1200.0
const HOECHSTENS := 1.3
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
