// Grama interativa (12/12/2026). UM material para todas as seções: tudo é feito na GPU, sem custo por lâmina na CPU.
//  - pisada: até 16 "corpos" (jogador, inimigos, NPCs e a trilha que eles deixam) empurram e achatam o tufo;
//  - vento (missão 2): inclina o tufo na direção do vento, com rajadas que andam no sentido dele;
//  - distância: some suavemente (escala) e afina (menos tufos) com a distância da câmera, antes de a instância sair do desenho.
// Cada tufo é uma instância de MultiMesh sem rotação (só origem + escala xz/y): a rotação vem de INSTANCE_CUSTOM.x.
shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert;

uniform vec3 cor_base : source_color = vec3(0.24, 0.46, 0.12);
uniform vec3 cor_ponta : source_color = vec3(0.60, 0.84, 0.30);
uniform float dist_afinar = 12.0;       // a partir daqui só uma fração dos tufos fica
uniform float dist_inicio = 26.0;       // a partir daqui os tufos encolhem
uniform float dist_fim = 38.0;          // aqui já sumiram (a instância sai do desenho um pouco depois)
uniform vec4 corpos[16];                // xyz = posição no mundo, w = raio de influência (0 = vazio)
uniform float forca_pisada = 0.62;      // deslocamento da ponta (m) com o corpo em cima
uniform vec4 vento = vec4(1.0, 0.0, 0.0, 0.0);   // xy = direção (unitária, plano xz), z = força (0..1), w = tempo de rajada
uniform float escala_rajada = 0.22;

varying float v_h;
varying float v_tom;

void vertex() {
	float h = UV.y;
	vec3 base = MODEL_MATRIX[3].xyz;
	float sx = length(MODEL_MATRIX[0].xyz);
	float ang = INSTANCE_CUSTOM.x * 6.2831853;
	float cs = cos(ang);
	float sn = sin(ang);
	vec3 p = vec3(cs * VERTEX.x - sn * VERTEX.z, VERTEX.y, sn * VERTEX.x + cs * VERTEX.z);

	// distância: afinar (descarta tufos com hash alto) e encolher, sempre suave
	float dist = distance(base, CAMERA_POSITION_WORLD);
	float dens = mix(1.0, 0.35, smoothstep(dist_afinar, dist_inicio, dist));
	float fica = 1.0 - smoothstep(dens - 0.12, dens, INSTANCE_CUSTOM.y);
	float vivo = (1.0 - smoothstep(dist_inicio, dist_fim, dist)) * fica;
	p *= vivo;

	// pisada: afasta a ponta e achata
	vec2 empurrao = vec2(0.0);
	float achata = 0.0;
	for (int i = 0; i < 16; i++) {
		vec4 c = corpos[i];
		if (c.w <= 0.0) { break; }
		vec2 d = base.xz - c.xz;
		float dd = length(d);
		float f = 1.0 - smoothstep(c.w * 0.3, c.w, dd);
		f *= 1.0 - smoothstep(1.4, 2.4, abs(base.y - c.y));
		empurrao += (d / max(dd, 0.001)) * f;
		achata = max(achata, f);
	}
	float curva = h * h;
	p.xz += empurrao * forca_pisada * curva / sx;
	p.y *= 1.0 - 0.55 * min(achata, 1.0) * h;

	// vento: inclinação constante + rajada que viaja na direção dele (zero com força 0)
	float rajada = 0.5 + 0.5 * sin(dot(base.xz, vento.xy) * escala_rajada * 6.2831853 - vento.w + INSTANCE_CUSTOM.z * 1.7);
	float inclina = vento.z * (0.35 + 0.65 * rajada);
	p.xz += vento.xy * inclina * 0.5 * curva / sx;
	p.y *= 1.0 - 0.25 * inclina * h;

	VERTEX = p;
	v_h = h;
	v_tom = INSTANCE_CUSTOM.z;
}

void fragment() {
	float luz = mix(0.7, 1.0, v_h);
	ALBEDO = mix(cor_base, cor_ponta, v_h * v_h) * (0.86 + 0.28 * v_tom) * luz;
	ROUGHNESS = 0.37;      // ⚠️ assinatura lida por `fx/shaders/contorno.gdshader` (a grama não leva contorno); com lambert + sem specular a roughness não muda a cor
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);   // iluminação de relvado: todo mundo olha para cima
	BACKLIGHT = ALBEDO * 0.25 * v_h;
}
