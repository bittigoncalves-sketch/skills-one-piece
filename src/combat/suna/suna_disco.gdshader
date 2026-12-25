shader_type spatial;
// Disco de areia no chão (Suna): areia movediça (C, textura circular que gira) e deserto rachado (V, textura de ladrilho com borda circular que some).
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float ladrilho = 1.0;        // quantas vezes a textura se repete de ponta a ponta
uniform float girar = 0.0;           // rad: gira a textura (areia movediça)
uniform float opacidade = 1.0;
uniform float borda = 0.18;          // fração do raio em que a borda desbota
uniform bool usar_alfa_da_textura = false;
uniform vec3 tom = vec3(1.0);

void fragment() {
	vec2 c = UV - vec2(0.5);
	float r = length(c) * 2.0;
	float s = sin(girar);
	float k = cos(girar);
	vec2 g = vec2(c.x * k - c.y * s, c.x * s + c.y * k);
	vec4 t = texture(tex, g * ladrilho + vec2(0.5));
	float mascara = 1.0 - smoothstep(1.0 - borda, 1.0, r);
	ALBEDO = t.rgb * tom;
	ALPHA = mascara * opacidade * (usar_alfa_da_textura ? t.a : 1.0);
}
