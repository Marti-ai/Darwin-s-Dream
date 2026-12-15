extends CanvasLayer

const CODE_SHADER: String = """
shader_type canvas_item;

uniform float ratio = 1.78;
uniform float rayon = 0.5;
uniform float douceur = 0.16;

void fragment() {
	vec2 p = (UV - vec2(0.5)) * vec2(ratio, 1.0);
	float d = length(p);
	float bord = smoothstep(rayon, rayon + douceur, d);
	float ombre_douce = smoothstep(0.2, rayon, d) * 0.28;
	COLOR = vec4(0.0, 0.0, 0.0, clamp(bord + ombre_douce, 0.0, 1.0));
}
"""

var fond: ColorRect
var materiau: ShaderMaterial


func _ready() -> void:
	layer = 5  # au-dessus du monde, sous la barre de temps (layer 10)

	var shader := Shader.new()
	shader.code = CODE_SHADER
	materiau = ShaderMaterial.new()
	materiau.shader = shader

	fond = ColorRect.new()
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE  # ne bloque pas les clics
	fond.material = materiau
	fond.resized.connect(_mettre_a_jour_ratio)
	add_child(fond)
	_mettre_a_jour_ratio.call_deferred()


func _mettre_a_jour_ratio() -> void:
	if fond.size.y > 0.0:
		materiau.set_shader_parameter("ratio", fond.size.x / fond.size.y)
