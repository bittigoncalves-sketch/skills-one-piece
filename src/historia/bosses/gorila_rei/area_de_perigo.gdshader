shader_type spatial;
// Área de dano projetada no chão (24/12/2026, LISTA 6). A malha é uma caixa; cada pixel lê a profundidade do que está atrás dela e pinta só o topo dos
// blocos, então a área acompanha degraus sem flutuar nem sumir. As distâncias daqui são as mesmas de `dentro_*` em aviso_vermelho.gd.
render_mode unshaded, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;

uniform sampler2D profundidade : hint_depth_texture, repeat_disable, filter_nearest;
uniform int forma = 0;                 // 0 disco, 1 anel, 2 faixa, 3 cone, 6 xis, 7 meia-lua, 8 hexágono
uniform float raio = 4.0;
uniform float raio_interno = 0.0;
uniform vec2 meio = vec2(1.5, 8.0);
uniform float abertura = 0.8;
uniform float enchimento = 0.0;        // 0 a 1: quanto do aviso já passou
uniform float intensidade = 1.0;
uniform float clarao = 0.0;            // 1 = branco do contato
uniform int simbolo = 0;               // ver `Simbolo` em aviso_vermelho.gd
uniform bool devastador = false;       // fundo preto, dentes na borda
uniform bool protege = false;          // refúgio: mais cheio, para ler por cima da área que ele salva
uniform vec3 cor : source_color = vec3(1.0, 0.1, 0.06);
uniform vec3 cor_clara : source_color = vec3(1.0, 0.55, 0.45);
uniform float altura = 2.5;

const float VOLTA = 6.28318531;

float acaso(float n) { return fract(sin(n * 91.345) * 47453.5453); }

float caixa(vec2 p, vec2 b) {
	vec2 q = abs(p) - b;
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0);
}

float hexagono(vec2 p, float r) {      // r = do centro ao meio do lado
	const vec3 k = vec3(-0.866025404, 0.5, 0.577350269);
	p = abs(p);
	p -= 2.0 * min(dot(k.xy, p), 0.0) * k.xy;
	p -= vec2(clamp(p.x, -k.z * r, k.z * r), r);
	return length(p) * sign(p.y);
}

float ramo(vec2 q, float a0, float tam, float larg) {      // galho do floco a 60 graus do braço
	vec2 v = vec2(q.x - a0, abs(q.y));
	vec2 u = vec2(0.5, 0.866025404);
	float ao = clamp(dot(v, u), 0.0, tam);
	return step(length(v - u * ao), larg);
}

// p = metros a partir do centro da forma (x = direita, y = trás); R = tamanho de referência; s = metros desde a origem do golpe
float desenho(vec2 p, float R, float s, float e) {
	vec2 q = floor(p / R * 40.0 + 0.5) / 40.0;             // em quadradinhos, como o resto do jogo
	float r = length(p);
	if (simbolo == 1) {                                    // garras
		vec2 g = vec2(q.x - q.y, q.x + q.y) * 0.70710678;
		float m = 0.0;
		for (int i = -1; i <= 1; i++) {
			float a = g.x - float(i) * 0.05;
			float b = g.y - float(i) * 0.24 + (acaso(floor(a * 9.0) + float(i) * 7.0) - 0.5) * 0.04;
			m = max(m, step(abs(b), 0.075 * (1.0 - a * a / 0.3)) * step(a * a, 0.3));
		}
		return m;
	}
	if (simbolo == 2) {                                    // setas do avanço
		float passo = max(R * 2.0, 3.0);
		float v = s + abs(p.x) * 0.75 - TIME * 3.0;
		return step(fract(v / passo), 0.26) * step(abs(p.x), R * 0.6);
	}
	if (simbolo == 3) {                                    // ondas que saem da origem
		float v = fract(s / max(R * 0.38, 1.6) - TIME * 0.7);
		return step(0.9, v) + 0.35 * smoothstep(0.5, 0.9, v) * step(v, 0.9);
	}
	if (simbolo == 4) {                                    // floco de neve
		float a = atan(q.y, q.x);
		float setor = VOLTA / 6.0;
		a = mod(a + setor * 0.5, setor) - setor * 0.5;
		vec2 f = length(q) * vec2(cos(a), sin(a));
		float m = step(abs(f.y), 0.03) * step(f.x, 0.8);
		m = max(m, ramo(f, 0.34, 0.2, 0.03));
		m = max(m, ramo(f, 0.56, 0.16, 0.03));
		return m;
	}
	if (simbolo == 5) {                                    // rachaduras que crescem com a carga
		float k = atan(p.y, p.x) / VOLTA * 9.0;
		float id = floor(k);
		float n = r * 1.4;
		float t0 = acaso(id * 13.0 + floor(n));
		float t1 = acaso(id * 13.0 + floor(n) + 1.0);
		float desvio = (mix(t0, t1, fract(n)) - 0.5) * 0.55;
		float lado = abs(fract(k) - 0.5 + desvio) * r * VOLTA / 9.0;
		float galho = abs(fract(k) - 0.5 + desvio - (fract(n * 0.5) - 0.2) * 0.3) * r * VOLTA / 9.0;
		float alcance = step(r, R * (0.25 + 0.75 * e) * (0.7 + 0.3 * acaso(id)));
		return max(step(lado, 0.07), step(galho, 0.045) * step(0.2, fract(n * 0.5))) * alcance;
	}
	if (simbolo == 6 || simbolo == 10) {                                    // alvo: vai cair aqui
		vec2 g = abs(q.x) > abs(q.y) ? vec2(abs(q.x), q.y) : vec2(abs(q.y), q.x);
		float m = step(0.42, g.x) * step(g.x, 0.66) * step(abs(g.y), (g.x - 0.42) * 0.62);
		float anel = 1.0 - fract(TIME * 0.8);
		return max(m, step(abs(r / R - anel), 0.018) * 0.8);
	}
	if (simbolo == 7) {                                    // grade da prisão
		float l = R * 0.36;
		float m = 0.0;
		for (int i = 0; i < 3; i++) {
			float a = float(i) * VOLTA / 6.0;
			m = max(m, step(abs(fract(dot(p, vec2(sin(a), cos(a))) / l + 0.5) - 0.5) * l, 0.045));
		}
		return m * 0.75;
	}
	if (simbolo == 8) {                                    // escudo do refúgio
		float larg = q.y < 0.05 ? 0.36 : 0.36 * sqrt(max(0.0, 1.0 - pow((q.y - 0.05) / 0.42, 1.6)));
		float d = max(abs(q.x) - larg, max(-0.38 - q.y, q.y - 0.47));
		return step(abs(d + 0.03), 0.032);
	}
	if (simbolo == 9) {                                    // energia que se junta no centro
		float v = fract(r / R * 2.5 + TIME * 0.9);
		return step(0.88, v) + step(r / R, 0.08 + 0.14 * e);
	}
	return 0.0;
}

void fragment() {
	float z = texture(profundidade, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	v = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, z) * 2.0 - 1.0, 1.0);
	#endif
	vec3 mundo = (INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz;
	vec3 lp = transpose(mat3(MODEL_MATRIX)) * (mundo - MODEL_MATRIX[3].xyz);
	vec3 n = normalize(cross(dFdx(mundo), dFdy(mundo)));
	float topo = smoothstep(0.55, 0.8, abs(n.y));
	float chao = max(topo, 0.45 * step(abs(lp.y), 0.35)) * smoothstep(altura, altura - 0.3, abs(lp.y));

	vec2 p = lp.xz;
	float r = length(p);
	float d;
	float ao_longo;
	float R = raio;
	float s = r;                       // metros desde a origem do golpe
	vec2 centro = vec2(0.0);           // onde o símbolo fica
	if (forma == 0) {
		d = r - raio;
		ao_longo = r / raio;
	} else if (forma == 1) {
		d = max(r - raio, raio_interno - r);
		ao_longo = clamp((r - raio_interno) / max(raio - raio_interno, 0.001), 0.0, 1.0);
	} else if (forma == 3) {
		float a = abs(atan(p.x, -p.y));
		d = max(r - raio, (a - abertura) * r);
		ao_longo = r / raio;
		if (simbolo != 3) {
			centro = vec2(0.0, -raio * 0.62);
			R = raio * 0.55;
		}
	} else if (forma == 6) {           // duas faixas cruzadas a 45 graus
		vec2 g = vec2(p.x + p.y, p.x - p.y) * 0.70710678;
		d = min(caixa(g, meio), caixa(g.yx, meio));
		ao_longo = clamp(max(abs(g.x), abs(g.y)) / meio.y, 0.0, 1.0);
		R = meio.y;
	} else if (forma == 7) {           // meia-lua com as costas para o chefe
		d = max(r - raio, 0.75 * raio - length(p - vec2(0.0, 0.35 * raio)));
		ao_longo = clamp((atan(p.x, -p.y) / VOLTA + 0.35) / 0.7, 0.0, 1.0);      // a patada varre de um lado ao outro
		centro = vec2(0.0, -raio * 0.7);
		R = raio * 0.42;
	} else if (forma == 8) {
		d = hexagono(p, raio);
		ao_longo = clamp(1.0 + d / raio, 0.0, 1.0);
	} else {
		d = caixa(p, meio);
		s = meio.y - p.y;
		ao_longo = clamp(s / (2.0 * meio.y), 0.0, 1.0);
		R = meio.x;
	}

	float aa = max(fwidth(d), 0.004);
	aa = min(aa, 0.25);                // na quina de um degrau a derivada salta
	float dentro = 1.0 - smoothstep(-aa, aa, d);
	float e = clamp(enchimento, 0.0, 1.0);
	float pulso = e > 0.75 ? 0.75 + 0.25 * sin(TIME * 26.0) : 1.0;
	float forte = 1.0 + 0.9 * smoothstep(0.86, 0.95, e);
	float beira = dentro * smoothstep(-0.2 - aa, -0.2 + aa, d);
	float fio = dentro * (1.0 - smoothstep(0.035, 0.035 + aa, abs(d + 0.42)));
	float halo = dentro * exp(d * 1.5);

	float frente = (e - 0.25) / 0.75;                      // 25% da carga: começa a encher
	float cheio = dentro * step(ao_longo, frente) * step(0.001, frente);
	float crista = dentro * step(abs(ao_longo - frente), 0.012 + 0.05 / max(raio, meio.y)) * step(0.001, frente) * step(e, 0.999);
	float listras = dentro * step(0.72, fract((p.x + p.y) * 0.55 - TIME * 0.35));
	float marca = dentro * step(d, -0.5) * clamp(desenho(p - centro, R, s, e), 0.0, 1.0);

	float dentes = 0.0;
	if (devastador && forma != 2 && forma != 6) {
		float quantos = floor(raio * 2.6) + 6.0;
		float k = abs(fract(atan(p.y, p.x) / VOLTA * quantos) - 0.5) * raio * VOLTA / quantos;
		float fundo = -d - 0.5;
		dentes = dentro * step(0.0, fundo) * step(fundo, 0.5) * step(k, 0.24 * (1.0 - fundo / 0.5));
	}

	float vidro = dentro * 0.12 + halo * 0.18 + cheio * 0.16 + listras * 0.04 + (protege ? dentro * 0.4 : 0.0);
	float luz = max(max(beira * pulso, fio * 0.75), max(max(marca * 0.85, dentes), crista * 0.8));
	vec3 tinta = mix(cor, cor_clara, clamp(max(fio, marca * 0.55) + crista * 0.6 + beira * 0.25, 0.0, 1.0)) * (1.0 + 0.5 * luz) * forte;
	float alfa = max(vidro, luz);
	if (devastador) {
		tinta = mix(mix(vec3(0.02, 0.005, 0.008), cor * 0.5, halo * 0.35 + cheio * 0.08), tinta, clamp(luz, 0.0, 1.0));
		alfa = max(dentro * 0.84, luz);
	}
	tinta = mix(tinta, vec3(1.8), clarao * dentro);
	alfa = mix(alfa, 0.85, clarao * dentro) * dentro;
	ALBEDO = tinta;
	ALPHA = clamp(alfa, 0.0, 1.0) * chao * intensidade;
}
