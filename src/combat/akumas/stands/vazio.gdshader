shader_type spatial;
// Esfera do vazio (CREAM): entorta o que está atrás, miolo escuro e borda violeta. Ruído do pacote Vefects Distortion; sem ele fica lisa.
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled;
uniform sampler2D tela : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D ruido : hint_default_black, repeat_enable, filter_linear;
uniform vec4 cor : source_color = vec4(0.48, 0.24, 1.0, 1.0);
uniform float forca = 0.16;
uniform float vida = 1.0;

void fragment() {
	float olho = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float r = texture(ruido, UV * vec2(3.0, 2.0) + vec2(TIME * 0.35, -TIME * 0.2)).r;
	float borda = pow(1.0 - olho, 2.2);
	vec2 puxa = NORMAL.xy * vec2(1.0, -1.0) * (0.35 + olho) * forca * (0.7 + 0.6 * r);
	vec3 fundo = textureLod(tela, SCREEN_UV + puxa, 0.0).rgb;
	float miolo = smoothstep(0.55, 1.0, olho + r * 0.15);
	ALBEDO = mix(fundo * 0.72, vec3(0.015, 0.0, 0.04), miolo * 0.9) + cor.rgb * borda * (0.7 + r * 1.3);
	ALPHA = clamp(0.35 + miolo + borda, 0.0, 1.0) * vida;
}
