shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
// Labareda em blocos (24/12/2026): ruído em degraus que sobe; base clara, ponta escura. `forca` 0..1 apaga.
uniform vec4 cor : source_color = vec4(1.0, 0.42, 0.08, 1.0);
uniform vec4 miolo : source_color = vec4(1.0, 0.86, 0.38, 1.0);
uniform float forca = 1.0;
uniform float fase = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float r(vec2 p) { vec2 i = floor(p); vec2 f = smoothstep(0.0, 1.0, fract(p)); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 uv = floor(vec2(UV.x * 24.0, min(UV.y * 2.0, 1.0) * 20.0)) / vec2(24.0, 20.0);          // CylinderMesh: a lateral só usa V de 0 a 0,5
	float sobe = 1.0 - uv.y;
	float n = r(vec2(uv.x * 7.0, uv.y * 4.0 + TIME * 3.4 + fase)) * 0.65 + r(vec2(uv.x * 15.0, uv.y * 9.0 + TIME * 5.6 + fase)) * 0.35;
	float f = n + (1.0 - sobe) * 0.75 - sobe * 0.35 - (1.0 - forca);
	float pe = smoothstep(0.0, 0.22, sobe);          // a base também se desfaz: sem borda de copo
	f = mix(n - 0.15, f, pe);
	if (f < 0.34) { discard; }
	float quente = floor(clamp((f - 0.34) * 2.2, 0.0, 1.0) * 4.0) / 4.0;
	ALBEDO = mix(cor.rgb, miolo.rgb, quente) * 1.35;
	ALPHA = clamp(0.42 + quente * 0.42, 0.0, 0.84);
}
