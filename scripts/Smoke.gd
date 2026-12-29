extends CPUParticles2D
# Rauch fuer Schornsteine. intensity: 0.0 = kein Rauch, 1.0 = voller Rauch.

@export var max_particles: int = 16

# Farbe: 0.0 = dunkelgrauer, russiger Rauch (Stufe 1), 1.0 = heller, weisser Dampf (hohe Stufe)
@export_range(0.0, 1.0) var helligkeit: float = 0.0:
	set(value):
		helligkeit = clampf(value, 0.0, 1.0)
		if is_node_ready():
			_setze_farbe()

@export_range(0.0, 1.0) var intensity: float = 1.0:
	set(value):
		intensity = clampf(value, 0.0, 1.0)
		if is_node_ready():
			_apply_intensity()

func _ready() -> void:
	_setup_look()
	_apply_intensity()

func _setup_look() -> void:
	# Weicher runder Fleck als Textur (kein Bild noetig)
	var soft := Gradient.new()
	soft.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	soft.colors = PackedColorArray([Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
	var tex := GradientTexture2D.new()
	tex.gradient = soft
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	texture = tex

	# Rauch wird nach oben hin heller und durchsichtig
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 1.0])
	color_ramp = fade
	_setze_farbe()

	# Rauch wird beim Aufsteigen groesser
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.4))
	grow.add_point(Vector2(1.0, 1.6))
	scale_amount_curve = grow

	local_coords = true   # klebt an der Karte: beim Schieben und Zoomen blieb der Rauch sonst am Bildschirm zurueck
	z_index = 5
	lifetime = 4.0
	preprocess = 4.0
	direction = Vector2(0, -1)
	spread = 10.0
	initial_velocity_min = 18.0
	initial_velocity_max = 30.0
	gravity = Vector2(8, 0) # leichter Wind nach rechts
	scale_amount_min = 0.8
	scale_amount_max = 1.3

func _apply_intensity() -> void:
	amount = maxi(1, int(round(max_particles * intensity)))
	emitting = intensity > 0.02

func _setze_farbe() -> void:
	var g: Gradient = color_ramp
	if g == null:
		return
	var unten: float = lerpf(0.30, 0.85, helligkeit)   # am Schornstein
	var oben: float = lerpf(0.58, 0.97, helligkeit)   # oben, durchsichtig
	g.colors = PackedColorArray([Color(unten, unten, unten, lerpf(0.72, 0.55, helligkeit)), Color(oben, oben, oben, 0.0)])
