shader_type spatial;
// Disco/anel de energia das frutas Yami/Mori/Riki (06/12/2026): espiral girando, furo no meio, HDR (energia > 1 acende o glow). Aditivo, sem luz, sem escrever
// profundidade (várias camadas transparentes não brigam). Uma só passada de fragmento: barato mesmo em área grande (overdraw é o custo, não o shader).
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 cor : source_color = vec4(0.6, 0.2, 1.0, 1.0);
uniform vec4 cor_2 : source_color = vec4(0.03, 0.0, 0.06, 1.0);
uniform float giro = 0.0;
uniform float energia = 2.2;
uniform float furo = 0.18;
uniform float bracos = 3.0;
uniform float aperto = 9.0;
uniform float alfa = 1.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float espiral = 0.5 + 0.5 * sin(a * bracos - r * aperto + giro);
	float borda = smoothstep(1.0, 0.72, r) * smoothstep(furo, furo + 0.18, r);
	float brilho = clamp(pow(max(1.0 - r, 0.0), 1.4) * 0.7 + espiral * 0.8, 0.0, 1.0);
	ALBEDO = mix(cor_2.rgb, cor.rgb, brilho) * energia;
	ALPHA = borda * alfa * (0.3 + 0.7 * espiral);
}
