// ============================================================================
//  GELO NO CENÁRIO (27/11/2026) — `material_overlay` das casas, árvores e pedras (modelos 3D, não são blocos da grade).
//  Lê as mesmas zonas congeladas dos blocos (`HieGelo`: textura global `hie_zonas`, 128×2; linha 0: xyz = centro, w = raio) e pinta
//  por cima do material original, com a textura de gelo do Codex em coordenadas do MUNDO (triplanar), sem depender dos UVs do modelo.
//  Fora das zonas o fragmento é descartado: o overlay fica invisível até a Ice Age passar por ali.
// ============================================================================
shader_type spatial;
render_mode blend_mix, depth_draw_never, specular_disabled;

global uniform sampler2D hie_zonas : filter_nearest;
global uniform int hie_zonas_n;
uniform sampler2D gelo : source_color, filter_nearest, repeat_enable;
uniform vec3 base : source_color = vec3(0.84, 0.91, 1.0);
uniform float forca = 0.92;
varying vec3 mundo;
varying vec3 normal_mundo;

float congelado(vec3 p) {
	float m = 0.0;
	for (int i = 0; i < 128; i++) {
		if (i >= hie_zonas_n) {
			break;
		}
		vec4 z = texelFetch(hie_zonas, ivec2(i, 0), 0);
		if (z.w > 0.0) {
			m = max(m, 1.0 - smoothstep(z.w * 0.94, z.w, distance(p, z.xyz)));
		}
	}
	return m;
}

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normal_mundo = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	// Z-FIGHTING (28/11/2026): o overlay é a MESMA malha do relevo/grama, coplanar; ao mover a câmera a profundidade empatava e a textura
	// piscava sobre a grama. Sobe o vértice ao longo da normal, um pouco mais quanto mais longe da câmera (a precisão da profundidade cai).
	float dist = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	VERTEX += NORMAL * (0.012 + dist * 0.0009);
}

void fragment() {
	float m = congelado(mundo);
	if (m < 0.01) {
		discard;
	}
	vec3 an = abs(normal_mundo);
	vec2 uv = an.y > max(an.x, an.z) ? mundo.xz : (an.x > an.z ? mundo.zy : mundo.xy);
	vec4 t = texture(gelo, uv * 0.6);
	ALBEDO = mix(base, t.rgb, t.a);
	ALPHA = m * forca;
	ROUGHNESS = 0.35;
}
