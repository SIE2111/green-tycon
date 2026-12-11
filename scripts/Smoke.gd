extends CPUParticles2D
# Rauch fuer Schornsteine. intensity: 0.0 = kein Rauch, 1.0 = voller Rauch.

@export var max_particles: int = 16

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
	soft.offsets = PackedFloat32Array([0.0, 1.0])
	soft.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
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
	fade.colors = PackedColorArray([Color(0.22, 0.22, 0.22, 0.85), Color(0.55, 0.55, 0.55, 0.0)])
	color_ramp = fade

	# Rauch wird beim Aufsteigen groesser
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.4))
	grow.add_point(Vector2(1.0, 1.4))
	scale_amount_curve = grow

	local_coords = false
	z_index = 5
	lifetime = 4.0
	preprocess = 4.0
	direction = Vector2(0, -1)
	spread = 12.0
	initial_velocity_min = 18.0
	initial_velocity_max = 30.0
	gravity = Vector2(8, 0) # leichter Wind nach rechts
	scale_amount_min = 0.5
	scale_amount_max = 0.8

func _apply_intensity() -> void:
	amount = maxi(1, int(round(max_particles * intensity)))
	emitting = intensity > 0.02
