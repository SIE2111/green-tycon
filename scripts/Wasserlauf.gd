extends Node2D
# Das gemalte Wasser fliesst (Wunsch des Nutzers 1.1.2027): liegt genau ueber dem Bild und schiebt nur dort, wo die Maske
# Wasser zeigt, das Gemalte in Flussrichtung weiter, dazu ziehen helle Schaumstreifen mit. Masken: tools/wasser_masken.py

const SHADER := "shader_type canvas_item;
uniform sampler2D maske : filter_linear;
uniform float saettigung = 1.0;
uniform float helligkeit = 1.0;
uniform vec3 toenung = vec3(1.0);
float zufall(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rauschen(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(zufall(i), zufall(i + vec2(1.0, 0.0)), f.x), mix(zufall(i + vec2(0.0, 1.0)), zufall(i + vec2(1.0)), f.x), f.y);
}
void fragment() {
	vec4 m = texture(maske, UV);
	vec2 r = m.rg * 2.0 - 1.0;
	float tempo = m.b;
	vec2 punkt = UV / TEXTURE_PIXEL_SIZE;
	float t = TIME * (0.5 + tempo * 0.9);
	float a = fract(t);
	float b = fract(t + 0.5);
	vec2 weit = r * TEXTURE_PIXEL_SIZE * (5.0 + tempo * 12.0);
	vec4 f = mix(texture(TEXTURE, UV - weit * (a - 0.5)), texture(TEXTURE, UV - weit * (b - 0.5)), abs(a * 2.0 - 1.0));
	vec2 laengs = vec2(dot(punkt, r), dot(punkt, vec2(-r.y, r.x)));
	float s = rauschen(vec2(laengs.x / 14.0 - TIME * (1.5 + tempo * 4.0), laengs.y / 4.0));
	f.rgb = mix(f.rgb, vec3(0.94, 0.98, 1.0), smoothstep(0.62, 0.9, s) * (0.25 + 0.35 * tempo));
	f.rgb = mix(vec3(dot(f.rgb, vec3(0.299, 0.587, 0.114))), f.rgb, saettigung) * helligkeit * toenung;
	COLOR = vec4(f.rgb, m.a * step(0.5, f.a));
}"

static var _shader: Shader = null
var bild: Texture2D
var ziel := Rect2()

static func neu(pfad: String, wo: Rect2) -> Node2D:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER
	var n = load("res://scripts/Wasserlauf.gd").new()
	n.bild = load(pfad + ".png")
	n.ziel = wo
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("maske", load(pfad + "_fluss.png"))
	n.material = m
	return n

# Bei schmutziger Luft matt wie der Berg darunter
func farbe(wie: ShaderMaterial) -> void:
	for p in ["saettigung", "helligkeit", "toenung"]:
		var w = wie.get_shader_parameter(p)
		if w != null:
			(material as ShaderMaterial).set_shader_parameter(p, w)

func _draw() -> void:
	draw_texture_rect(bild, ziel, false)
