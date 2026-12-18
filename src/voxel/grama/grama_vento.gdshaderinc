// Vento da grama (compartilhado pelos shaders de perto e de longe). Contínuo e ordenado: a frente de onda tem direção FIXA (`onda`),
// fase linear no tempo e duas harmônicas que viajam na MESMA velocidade (a forma da rajada não se deforma); sem ruído por tufo além de um desvio mínimo.
uniform vec4 vento = vec4(1.0, 0.0, 0.0, 0.0);   // xy = direção da inclinação (unitária, plano xz), z = força (0..1), w = fase da rajada
uniform vec2 onda = vec2(1.0, 0.0);              // direção da frente de onda (fixa)
const float K1 = 0.14;                           // ciclos por metro da onda principal (comprimento ≈ 7 m)
const float K2 = 0.31;                           // harmônica (≈ 3,2 m), viaja na mesma velocidade

// 0..1: quanto o tufo na posição `base` está inclinado agora (0 com força 0).
float vento_inclinacao(vec3 base, float tom) {
	float s = dot(base.xz, onda) * 6.2831853;
	float f1 = s * K1 - vento.w + tom * 0.5;
	float f2 = s * K2 - vento.w * (K2 / K1) + tom * 0.5;
	float rajada = 0.5 + 0.5 * (0.7 * sin(f1) + 0.3 * sin(f2));
	return vento.z * (0.5 + 0.5 * rajada);
}
