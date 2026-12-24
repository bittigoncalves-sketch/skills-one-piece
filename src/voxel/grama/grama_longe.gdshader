// Grama DISTANTE (12/12/2026): cartões cruzados em MultiMesh, lâminas desenhadas por ALPHA_SCISSOR procedural (sem textura, sem memória extra).
// Entra em cena entre `dist_entra` e `dist_cheio` (enquanto os tufos 3D de perto encolhem, ver grama.gdshader) e some perto do fim do alcance.
// Mesmas cores e mesmo vento dos tufos; sem pisada (de longe não se vê).
shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert;

uniform vec3 cor_base : source_color = vec3(0.24, 0.46, 0.12);
uniform vec3 cor_ponta : source_color = vec3(0.60, 0.84, 0.30);
uniform float dist_entra = 24.0;        // começa a crescer
uniform float dist_cheio = 38.0;        // tamanho cheio (os tufos 3D já sumiram em 40)
uniform float dist_sai = 98.0;          // começa a encolher
uniform float dist_fim = 114.0;         // sumiu
uniform float laminas = 6.0;            // lâminas por cartão
#include "res://src/voxel/grama/grama_vento.gdshaderinc"
#include "res://src/voxel/grama/grama_clareira.gdshaderinc"

varying float v_h;
varying float v_tom;
varying float v_u;

void vertex() {
	float h = UV.y;
	vec3 base = MODEL_MATRIX[3].xyz;
	float sx = length(MODEL_MATRIX[0].xyz);
	float ang = INSTANCE_CUSTOM.x * 3.1415926;       // cruz simétrica: meia volta basta
	float cs = cos(ang);
	float sn = sin(ang);
	vec3 p = vec3(cs * VERTEX.x - sn * VERTEX.z, VERTEX.y, sn * VERTEX.x + cs * VERTEX.z);
	float dist = distance(base, CAMERA_POSITION_WORLD);
	float vivo = smoothstep(dist_entra, dist_cheio, dist) * (1.0 - smoothstep(dist_sai, dist_fim, dist));
	p *= vivo * fora_da_clareira(base);
	float curva = h * h;
	float inclina = vento_inclinacao(base, INSTANCE_CUSTOM.z);
	p.xz += vento.xy * inclina * 0.5 * curva / sx;
	p.y *= 1.0 - 0.25 * inclina * h;
	VERTEX = p;
	v_h = h;
	v_u = UV.x;
	v_tom = INSTANCE_CUSTOM.z;
}

float acaso(float n) {
	return fract(sin(n * 12.9898) * 43758.5453);
}

void fragment() {
	// lâminas triangulares lado a lado; cada uma com a sua altura (varia com o tom do cartão)
	float u = v_u * laminas + v_tom * 5.0;
	float cel = floor(u);
	float s = abs(fract(u) - 0.5) * 2.0;                       // 0 no eixo da lâmina, 1 na borda
	float alt = 0.55 + 0.45 * acaso(cel + floor(v_tom * 97.0));
	ALPHA = step(v_h, alt * (1.0 - pow(s, 1.3)) + 0.02);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	float luz = mix(0.7, 1.0, v_h);
	ALBEDO = mix(cor_base, cor_ponta, v_h * v_h) * (0.86 + 0.28 * v_tom) * luz;
	ROUGHNESS = 0.37;      // ⚠️ assinatura lida por `fx/shaders/contorno.gdshader` (a grama não leva contorno)
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
