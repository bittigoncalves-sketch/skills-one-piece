class_name ColunaDAgua
extends MeshInstance3D
## Coluna d'água de Skypiea (11/12/2026): cilindro translúcido com listras que sobem, só visual (sem colisão).
## Um shader por coluna; o movimento é do tempo do motor (TIME), então não há _process nem custo por quadro no GDScript.

const ALTURA := 34.0
const RAIO := 3.2

const SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
void fragment() {
	float faixa = fract(UV.y * 9.0 - TIME * 0.9 + sin(UV.x * 6.2831 * 3.0) * 0.12);
	float brilho = smoothstep(0.55, 1.0, faixa);
	float borda = 1.0 - abs(UV.y - 0.5) * 0.25;
	ALBEDO = mix(vec3(0.25, 0.6, 0.95), vec3(0.92, 0.98, 1.0), brilho);
	ALPHA = (0.28 + brilho * 0.35) * borda;
}
"""


static func criar(base: Vector3) -> ColunaDAgua:
	var c := ColunaDAgua.new()
	var malha := CylinderMesh.new()
	malha.top_radius = RAIO
	malha.bottom_radius = RAIO * 1.15
	malha.height = ALTURA
	malha.radial_segments = 24
	malha.rings = 1
	c.mesh = malha
	var sh := Shader.new()
	sh.code = SHADER
	var mat := ShaderMaterial.new()
	mat.shader = sh
	c.material_override = mat
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.position = base + Vector3(0, ALTURA * 0.5, 0)
	c.name = "ColunaDAgua"
	return c
