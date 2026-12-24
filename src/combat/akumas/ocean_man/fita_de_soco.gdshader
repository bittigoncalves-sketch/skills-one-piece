shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Fita de um soco do OCEAN MAN. Máscara, ruído e a conta de `forma`/`cor_da_fita` vêm do pacote "Free Trail3D Presets" (Pixel Dreamer Studio), que usa o nó
// Trail3D do Godot 4.8; aqui a fita é uma tira pronta que o vértice estica e vira para a câmera, sem refazer malha por quadro.
uniform sampler2D mascara : repeat_enable, filter_linear_mipmap, hint_default_white;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap, hint_default_white;
instance uniform float idade = 1.0;          // 0 nasce, 1 some
instance uniform float comprimento = 1.5;
instance uniform float largura = 0.2;
instance uniform vec2 curva = vec2(0.0);
instance uniform vec4 tinta : source_color = vec4(0.25, 0.85, 1.0, 1.0);
varying float ao_longo;                      // 0 no ombro, 1 no punho

void vertex() {
	float s = VERTEX.z;
	ao_longo = s;
	vec3 p = vec3(curva * 4.0 * s * (1.0 - s), s * comprimento);
	vec3 rumo = normalize(vec3(curva * 4.0 * (1.0 - 2.0 * s), comprimento));
	vec3 olho = (inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 lado = cross(p - olho, rumo);
	VERTEX = p + lado / max(length(lado), 0.0001) * VERTEX.x * largura * mix(0.25, 1.0, s);
}

void fragment() {
	float cabeca = smoothstep(0.0, 0.3, idade);
	float cauda = smoothstep(0.15, 1.0, idade) * 1.35;
	float vida = clamp((ao_longo - cauda + 0.35) / 0.35, 0.0, 1.0) * step(ao_longo, cabeca) * (1.0 - idade * idade);
	float n = texture(ruido, UV * vec2(0.6, 0.8) + TIME * vec2(-1.4, 0.0)).r;
	float m = max(texture(mascara, vec2(UV.x * comprimento * 0.5 - TIME * 2.0, clamp(UV.y + (n - 0.5) * 0.12, 0.01, 0.99))).r, 0.22);
	float borda = 1.0 - abs(UV.y * 2.0 - 1.0);
	float forma = m * smoothstep(0.0, 0.3, borda);
	float comido = smoothstep(0.0, 0.25, n + vida * 1.25 - 1.0) * smoothstep(0.0, 0.2, vida);
	forma *= mix(vida, comido, 0.5);
	vec3 cor_da_fita = mix(tinta.rgb, vec3(1.0), 0.65 * smoothstep(0.3, 1.0, forma * (0.5 + 0.5 * borda) + ao_longo * 0.25));
	float brilho = forma * 2.6 * tinta.a;
	ALBEDO = cor_da_fita * max(brilho, 1.0);
	ALPHA = min(brilho, 1.0);
}
