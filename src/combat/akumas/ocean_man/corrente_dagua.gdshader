shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Cauda de água do F do OCEAN MAN: faixas em hélice nas cores do kit (abismo, oceânico, turquesa, espuma), recortadas (sem mistura: não embaralha com a água do mar).
// UV.x = volta do tubo; UV.y = metros desde o corpo; COLOR.a = vida do trecho (1 no corpo, 0 na ponta).
uniform vec3 fundo : source_color = vec3(0.02, 0.5, 0.66);
uniform vec3 meio : source_color = vec3(0.0, 0.64, 0.76);
uniform vec3 claro : source_color = vec3(0.05, 0.784, 0.8);
uniform vec3 espuma : source_color = vec3(0.92, 1.0, 1.0);

void fragment() {
	float faixa = fract(UV.x * 4.0 + UV.y * 0.55 - TIME * 3.2);
	float onda = sin(UV.y * 5.0 + UV.x * 25.13 - TIME * 14.0) * 0.06;
	float f = faixa + onda;
	vec3 cor = f < 0.3 ? fundo : (f < 0.6 ? meio : (f < 0.84 ? claro : espuma));
	float buraco = smoothstep(0.0, 1.0, 1.0 - COLOR.a);
	// some perto da câmera: quem voa olha por dentro da corrente
	float perto = clamp((-VERTEX.z - 3.0) / 3.5, 0.0, 1.0);
	float grade = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	if (abs(faixa - 0.45) * 2.0 > 1.05 - buraco * 1.1 || grade > perto) {
		discard;
	}
	ALBEDO = cor;
	EMISSION = cor * 0.25;
	ROUGHNESS = 0.435;      // assinatura lida por contorno.gdshader: sem ela cada furo da água ganhava uma linha preta
}
