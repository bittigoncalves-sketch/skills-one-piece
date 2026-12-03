shader_type spatial;
// Rocha de obsidiana com fissuras de lava (Magu Magu, 29/11/2026). Porta do `M_Lava` da Unreal: a textura é rocha preta com veias laranja;
// as veias brilham (emissão = textura^contraste × tom × brilho) e a rocha fica quase preta.
uniform sampler2D textura : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec3 tom = vec3(1.0, 1.0, 1.0);
uniform float brilho = 5.0;
uniform float contraste = 2.0;
uniform float escala_uv = 1.0;
uniform float base = 0.25;

void fragment() {
	vec3 t = texture(textura, UV * escala_uv).rgb;
	ALBEDO = t * base;
	EMISSION = pow(t, vec3(contraste)) * tom * brilho;
	ROUGHNESS = 0.85;
	SPECULAR = 0.1;
}
