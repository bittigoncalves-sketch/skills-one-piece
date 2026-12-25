// CLAREIRAS (23/12/2026): faixas do chão onde a grama some por um tempo, para o golpe rasteiro aparecer. Até 4 ao mesmo tempo.
uniform vec4 clareira_de[4];        // xyz = começo da faixa, w = meia largura (0 = vazia; as cheias vêm primeiro)
uniform vec4 clareira_ate[4];       // xyz = fim da faixa, w = quanto some (0..1)

float fora_da_clareira(vec3 base) {
	float fica = 1.0;
	for (int i = 0; i < 4; i++) {
		if (clareira_de[i].w <= 0.0) { break; }
		vec2 a = clareira_de[i].xz;
		vec2 ab = clareira_ate[i].xz - a;
		float k = clamp(dot(base.xz - a, ab) / max(dot(ab, ab), 0.0001), 0.0, 1.0);
		float d = length(base.xz - a - ab * k);
		float some = 1.0 - smoothstep(clareira_de[i].w * 0.8, clareira_de[i].w, d);
		some *= 1.0 - smoothstep(3.0, 4.0, abs(base.y - mix(clareira_de[i].y, clareira_ate[i].y, k)));
		fica = min(fica, 1.0 - some * clareira_ate[i].w);
	}
	return fica;
}
