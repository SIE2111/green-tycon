extends Control
const Stadt = preload("res://scripts/Stadt.gd")
# Einfuehrung: Max, Student in Smogville 1980. Wird nach dem ersten Login gezeigt.
# Zum Ansehen jederzeit: scenes/Intro.tscn oeffnen und "Aktuelle Szene starten".

const NEXT_SCENE := "res://scenes/MainMap.tscn"
const SETTINGS_FILE := "user://einstellungen.cfg"
const CHARS_PER_SECOND := 45.0

const SPEAKERS := {
	"Erzähler": {"icon": "📖", "color": Color(0.88, 0.82, 0.6)},
	"Max": {"icon": "🎓", "color": Color(0.45, 0.85, 0.5)},
	"K.I.": {"icon": "🤖", "color": Color(0.45, 0.75, 1.0)},
	"Viktor Brachvogel": {"icon": "🏢", "color": Color(0.95, 0.42, 0.42)},
}

const Stimme = preload("res://scripts/Stimme.gd")

const SLIDES := [
	{"who": "Erzähler", "text": "Smogville, November 1980. Ein dicker, gelb-schwarzer Smogteppich aus Ruß und Abgasen schluckt jedes Sonnenlicht. Die Kohlekraftwerke im Tal rauchen ununterbrochen."},
	{"who": "Erzähler", "text": "Auf dem Balkon einer kleinen Dachgeschosswohnung steht Max, ein junger Student. Vormittags hört er Vorlesungen in Physik und Energietechnik, nachmittags arbeitet er in einer Werkstatt."},
	{"who": "Max", "text": "Ich habe gelesen, was die Wissenschaft sagt: Der CO2-Wert steigt, es gibt sauren Regen und die Wälder sterben. Jemand muss gegensteuern. Warum nicht ich?"},
	{"who": "Erzähler", "text": "Die Stadt gehört Bürgermeister Thomas Lindner und dem Kohlebaron Viktor Brachvogel. Beide verdienen ein Vermögen am Rauch und blockieren alles, was grün ist."},
	{"who": "Viktor Brachvogel", "text": "Ein Student will MEINE Stadt verändern? Ha! Ohne meine Kohle und meine Stahlwerke gäbe es hier gar nichts. Smogville gehört mir!"},
	{"who": "K.I.", "text": "System-Boot erfolgreich. Hallo Max! Ich bin K.I., dein Berater. Ich kenne jede Zahl dieser Stadt. Die schlechte Nachricht: Der CO2-Wert liegt bei 565 Tonnen."},
	{"who": "K.I.", "text": "Die gute Nachricht: Du hast 10.000 Euro Erspartes und verdienst in der Werkstatt dazu. Spare klug und kaufe erst ein Grundstück, dann baue Schritt für Schritt etwas Grünes!"},
	{"who": "Max", "text": "Dann legen wir los! In 60 Jahren soll Smogville die grünste Stadt des Jahrhunderts sein."},
]

var _index: int = -1
var _tween: Tween = null
var _bg: ColorRect
var _bild: TextureRect   # Ursprungsbild von Smogville (1980 grau, am Ende 2040 gruen)
var _portrait: Panel
var _icon_label: Label
var _name_label: Label
var _text_label: RichTextLabel
var _next_button: Button
var _skip_button: Button

func _ready() -> void:
	_build_ui()
	_next_slide()

func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	_bg = ColorRect.new()
	_bg.color = Color(0.16, 0.16, 0.18)
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.gui_input.connect(_on_bg_input)
	add_child(_bg)

	_bild = TextureRect.new()
	_bild.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bild)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Android: Knoepfe unten weiter oben, damit die Steuerleiste sie nicht verdeckt
	var bottom: int = 64 if OS.get_name() == "Android" else 24
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", bottom)
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 16)
	margin.add_child(vbox)

	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(center)

	_portrait = Panel.new()
	_portrait.custom_minimum_size = Vector2(160, 160)
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_portrait)

	_icon_label = Label.new()
	_icon_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_icon_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_icon_label.add_theme_font_size_override("font_size", 80)
	_portrait.add_child(_icon_label)

	var box := PanelContainer.new()
	box.custom_minimum_size = Vector2(0, 200)
	vbox.add_child(box)

	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 8)
	box.add_child(inner)

	_name_label = Label.new()
	_name_label.add_theme_font_size_override("font_size", 22)
	inner.add_child(_name_label)

	_text_label = RichTextLabel.new()
	_text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text_label.custom_minimum_size = Vector2(0, 90)
	_text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text_label.add_theme_font_size_override("normal_font_size", 20)
	inner.add_child(_text_label)

	var buttons := HBoxContainer.new()
	inner.add_child(buttons)

	_skip_button = Button.new()
	_skip_button.text = "Überspringen"
	_skip_button.focus_mode = Control.FOCUS_NONE
	_skip_button.pressed.connect(_finish)
	buttons.add_child(_skip_button)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(spacer)

	_next_button = Button.new()
	_next_button.text = "Weiter ▶"
	_next_button.focus_mode = Control.FOCUS_NONE
	_next_button.pressed.connect(_advance)
	buttons.add_child(_next_button)

func _next_slide() -> void:
	_index += 1
	if _index >= SLIDES.size():
		_finish()
		return
	var slide: Dictionary = SLIDES[_index]
	var who: String = slide["who"]
	var info: Dictionary = SPEAKERS.get(who, SPEAKERS["Erzähler"])
	var color: Color = info["color"]

	_icon_label.text = info["icon"]
	_name_label.text = who
	_name_label.add_theme_color_override("font_color", color)

	var style := StyleBoxFlat.new()
	style.bg_color = color.darkened(0.55)
	style.border_color = color
	style.set_border_width_all(4)
	style.set_corner_radius_all(24)
	_portrait.add_theme_stylebox_override("panel", style)

	if who == "Viktor Brachvogel":
		_bg.color = Color(0.22, 0.1, 0.1)
	else:
		_bg.color = Color(0.16, 0.16, 0.18)
	var letzte: bool = _index == SLIDES.size() - 1
	_bild.texture = load("res://assets/smogville_2040.jpg" if letzte else "res://assets/smogville_1980.jpg")
	_bild.modulate = Color(1.0, 0.7, 0.7, 0.55) if who == "Viktor Brachvogel" else Color(1, 1, 1, 0.55)

	var text: String = slide["text"]
	_text_label.text = Stadt.t(text)
	_text_label.visible_ratio = 0.0
	Stimme.sprich(text, who)
	if _tween != null:
		_tween.kill()
	var duration: float = maxf(0.4, float(text.length()) / CHARS_PER_SECOND)
	_tween = create_tween()
	_tween.tween_property(_text_label, "visible_ratio", 1.0, duration)

	if _index == SLIDES.size() - 1:
		_next_button.text = "Los geht's ▶"
	else:
		_next_button.text = "Weiter ▶"

# Erster Klick zeigt den ganzen Text sofort, der naechste geht weiter
func _advance() -> void:
	if _tween != null and _tween.is_running():
		_tween.kill()
		_text_label.visible_ratio = 1.0
	else:
		_next_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_advance()

func _on_bg_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_advance()

func _finish() -> void:
	Stimme.stopp()
	if _tween != null:
		_tween.kill()
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_FILE)
	cfg.set_value("spiel", "intro_gesehen_" + NetworkManager.user_id, true)   # je Konto, einmal
	cfg.save(SETTINGS_FILE)
	load("res://scripts/Ladeschirm.gd").zeige(self).wechsle(NEXT_SCENE)
