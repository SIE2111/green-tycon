extends Node2D
# Leben am Fluss nach dem Projekt "Der Fluss lebt wieder" (Auftraege.gd): Schilf mit Blumen, Kiesbank
# oder ein Fisch, der ab und zu aus dem Wasser springt. Nur Schmuck.

const FischBild = preload("res://scripts/FischBild.gd")
const FISCH_LANG := 46.0
const SCHILF_BILD = preload("res://assets/spiele/schilf.png")
const KIES_BILD = preload("res://assets/spiele/kies.png")
const SPRUNG := 1.1        # Sekunden in der Luft

var art := "schilf"
var zufall := 0
var welt = null
var orte: Array = []       # Kacheln, in denen der Fisch springen darf
var uhr := 0.0
var fisch := "forelle"

func _ready() -> void:
	_neuer_fisch()
	set_process(art == "fisch")
	uhr = -2.0 - zufall * 1.7

func _process(d: float) -> void:
	uhr += d
	if uhr > SPRUNG + 0.6:
		uhr = -randf_range(2.0, 6.0)
		_neuer_fisch()
		if not orte.is_empty():
			position = welt.iso(Vector2(orte[randi() % orte.size()]) + Vector2(0.5, 0.5))
	if uhr > -0.1:
		queue_redraw()

# Jeder Sprung zeigt eine andere Art
func _neuer_fisch() -> void:
	fisch = FischBild.ARTEN.keys().pick_random()

# Bild mit der Mitte der Unterkante bei "unten"
func _bild(b: Texture2D, unten: Vector2, hoch: float, spiegeln: bool) -> void:
	var breit: float = hoch * b.get_width() / b.get_height()
	draw_set_transform(unten, 0.0, Vector2(-1.0 if spiegeln else 1.0, 1.0))
	draw_texture_rect(b, Rect2(-breit / 2.0, -hoch, breit, hoch), false)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = zufall
	match art:
		"schilf":
			for i in 2:   # zwei Buesche, einer gespiegelt, damit nicht jeder gleich aussieht
				var h: float = rng.randf_range(38.0, 50.0)
				_bild(SCHILF_BILD, Vector2(-11.0 + i * 22.0 + rng.randf_range(-4.0, 4.0), 2.0 + i * 5.0), h, rng.randf() < 0.5)
		"kies":
			_bild(KIES_BILD, Vector2(0, 16), rng.randf_range(28.0, 33.0), rng.randf() < 0.5)
		"fisch":
			if uhr < 0.0:
				return
			var t: float = uhr / SPRUNG
			if t < 1.0:
				var p := Vector2(lerpf(-26.0, 26.0, t), -42.0 * 4.0 * t * (1.0 - t))
				draw_set_transform(p, atan2(-42.0 * 4.0 * (1.0 - 2.0 * t), 52.0))
				FischBild.male(self, fisch, Vector2.ZERO, FISCH_LANG)
				draw_set_transform(Vector2.ZERO)
			for s in [[0.0, -26.0], [1.0, 26.0]]:   # Ringe beim Heraus- und Hineinspringen
				var a: float = (uhr - float(s[0]) * SPRUNG) / 0.6
				if a > 0.0 and a < 1.0:
					draw_set_transform(Vector2(s[1], 0), 0.0, Vector2(1.0, 0.5))
					draw_arc(Vector2.ZERO, 6.0 + a * 18.0, 0.0, TAU, 20, Color(1, 1, 1, 0.7 * (1.0 - a)), 2.5, true)
					draw_set_transform(Vector2.ZERO)
