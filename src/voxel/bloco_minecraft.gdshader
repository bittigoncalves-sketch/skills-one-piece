// ============================================================================
//  BLOCO ESTILO MINECRAFT (12/11/2026) — textura 16×16 do vanilla, filtro mais próximo, sem contorno.
//
//  A malha da `GradeVoxel` junta faces vizinhas em retângulos grandes (guloso), então o UV sai em UNIDADES DE BLOCO
//  (1.0 = um bloco) e o sampler repete: a textura se repete sozinha dentro do retângulo, como se cada bloco fosse um quadro.
//  UV2.x = camada da `Texture2DArray` (−1 = sem textura: usa a cor do vértice, que é a cor do tipo).
//
//  `textureGrad` com o UV SEM repetir: é o que impede o filtro de mipmap de pegar a costura do retângulo grande
//  (o gradiente seria enorme no pixel onde a fração dá a volta) e pintar uma linha entre blocos.
//
//  Translúcido (gelo, vidro, água): compilado com `TRANSLUCIDO` — o alfa vem da textura.
// ============================================================================
shader_type spatial;
#ifdef TRANSLUCIDO
render_mode specular_disabled, diffuse_lambert, cull_disabled, depth_draw_opaque;
#else
render_mode specular_disabled, diffuse_lambert;
#endif

uniform sampler2DArray blocos : source_color, filter_nearest_mipmap, repeat_enable;
// Só o topo da grama usa a arte autoral; o restante mantém o atlas pixelado.
uniform sampler2D grama_personalizada : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float camada_grama = -2.0;
// Uma imagem cobre 4 blocos (3,52 m), mantendo pequenas folhas legíveis na câmera do jogo.
uniform float grama_blocos_por_repeticao = 4.0;
varying float camada;
varying vec3 mundo;

// HIE HIE (27/11/2026, `HieGelo`): zonas congeladas em uma textura global 128×2 (linha 0: xyz = centro, w = raio). Dentro de uma
// zona o bloco vira BRANCO (tom claro) ou AZUL (tom escuro); o tom é a cor MÉDIA da textura do bloco (último mipmap).
global uniform sampler2D hie_zonas : filter_nearest;
global uniform int hie_zonas_n;
uniform sampler2D hie_gelo_branco : source_color, filter_nearest, repeat_enable;
uniform sampler2D hie_gelo_azul : source_color, filter_nearest, repeat_enable;

float hie_congelado(vec3 p) {
	float m = 0.0;
	for (int i = 0; i < 128; i++) {
		if (i >= hie_zonas_n) {
			break;
		}
		vec4 z = texelFetch(hie_zonas, ivec2(i, 0), 0);
		if (z.w > 0.0) {
			m = max(m, 1.0 - smoothstep(z.w * 0.94, z.w, distance(p, z.xyz)));    // borda curta: o limite da zona fica nítido
		}
	}
	return m;
}

// Caixa (x0, z0, x1, z1) onde os blocos já estão desenhados: a malha DISTANTE das árvores (`ModelosDeArvoreNoAnel`) não desenha ali,
// senão as duas ocupam o mesmo lugar e a textura pisca. Zero (todo o resto do mundo) não recorta nada.
uniform vec4 recorte = vec4(0.0);

void vertex() {
	camada = UV2.x;
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (recorte.z > recorte.x && mundo.x > recorte.x && mundo.x < recorte.z && mundo.z > recorte.y && mundo.z < recorte.w) {
		discard;
	}
	vec3 cor = COLOR.rgb;
	float alfa = COLOR.a;
	if (camada >= -0.5) {
		vec4 t = textureGrad(blocos, vec3(UV, camada), dFdx(UV), dFdy(UV));
		cor = t.rgb;
		alfa = t.a;
		if (abs(camada - camada_grama) < 0.25) {
			vec2 uv_grama = UV / grama_blocos_por_repeticao;
			cor = textureGrad(grama_personalizada, uv_grama, dFdx(uv_grama), dFdy(uv_grama)).rgb;
		}
	}
	if (hie_zonas_n > 0) {
		float gelo = hie_congelado(mundo);
		if (gelo > 0.001) {
			vec3 med = COLOR.rgb;
			if (camada >= -0.5) {
				med = textureLod(blocos, vec3(UV, camada), 8.0).rgb;
			}
			float tom = dot(pow(med, vec3(0.4545)), vec3(0.2126, 0.7152, 0.0722));
			bool claro = tom >= 0.45;
			vec4 ov = claro ? texture(hie_gelo_branco, fract(UV)) : texture(hie_gelo_azul, fract(UV));
			vec3 base = claro ? vec3(0.84, 0.91, 1.0) : vec3(0.02, 0.13, 0.49);
			// o gelo BRANCO deixa vazar mais da textura do bloco (senão a grama, a pedra e a areia viram uma placa lisa)
			// vaza só a LUMINOSIDADE da textura (cinza) no branco: o detalhe fica, a cor (o verde da grama) não
			vec3 vaza = claro ? vec3(dot(cor, vec3(0.299, 0.587, 0.114))) : cor;
			vec3 cor_gelo = mix(mix(base, ov.rgb, ov.a), vaza, claro ? 0.40 : 0.15);
			cor = mix(cor, cor_gelo, gelo);
		}
	}
	ALBEDO = cor;
	ROUGHNESS = 1.0;
#ifdef TRANSLUCIDO
	ALPHA = alfa;
#else
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALPHA = alfa;
#endif
}
