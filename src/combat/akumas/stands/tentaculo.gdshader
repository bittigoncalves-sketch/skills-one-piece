shader_type spatial;
// Tentáculo do HIEROPHANT GREEN: um tubo reto dobrado por uma curva de Bézier (a, b, c, d no espaço do nó). `cresce` 0→1 estica da base à ponta.
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
instance uniform vec3 b;
instance uniform vec3 c;
instance uniform vec3 d;
instance uniform float cresce = 1.0;
instance uniform float grossura = 0.09;
instance uniform float onda = 0.25;
uniform sampler2D ruido : hint_default_white, repeat_enable, filter_linear_mipmap;
uniform vec3 escuro : source_color = vec3(0.06, 0.36, 0.17);
uniform vec3 claro : source_color = vec3(0.42, 0.95, 0.55);
varying float ao_longo;

vec3 curva(float t) {
	float u = 1.0 - t;
	return 3.0 * u * u * t * b + 3.0 * u * t * t * c + t * t * t * d;
}

void vertex() {
	float t = UV.y * cresce;
	vec3 p = curva(t);
	vec3 tg = curva(min(t + 0.01, 1.0)) - curva(max(t - 0.01, 0.0));
	tg = length(tg) > 0.00001 ? normalize(tg) : vec3(0.0, 0.0, -1.0);
	vec3 lado = normalize(cross(tg, abs(tg.y) > 0.95 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0)));
	vec3 cima = cross(lado, tg);
	float meio = t * (1.0 - t) * 4.0;
	p += (lado * sin(t * 15.0 - TIME * 10.0) + cima * cos(t * 11.0 - TIME * 8.0)) * onda * meio;
	float raio = grossura * mix(1.0, 0.22, UV.y) * (1.0 + 0.14 * sin(UV.y * 90.0));
	vec3 fora = lado * NORMAL.x + cima * NORMAL.y;
	VERTEX = p + fora * raio;
	NORMAL = fora;
	ao_longo = UV.y;
}

void fragment() {
	float n = texture(ruido, vec2(UV.x * 1.0, ao_longo * 6.0 - TIME * 0.35)).g;
	float gomo = smoothstep(0.55, 0.95, sin(ao_longo * 90.0) * 0.5 + 0.5);
	vec3 cor = mix(escuro, claro, clamp(n * 0.7 + gomo * 0.45, 0.0, 1.0));
	ALBEDO = cor;
	ROUGHNESS = 0.24;
	SPECULAR = 0.6;
	EMISSION = claro * (0.10 + smoothstep(0.09, 0.05, grossura) * 0.9 + 0.55 * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5));
}
