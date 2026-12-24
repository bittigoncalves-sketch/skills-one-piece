shader_type spatial;
// Quadradinhos que sobem da borda da área a partir de 50% da carga. Uma malha múltipla, sem partículas simuladas.
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float enchimento = 0.0;
uniform float intensidade = 1.0;
uniform float sentido = 1.0;           // -1 = descem (golpe que cai do alto)
void vertex() {
	float fase = fract(INSTANCE_CUSTOM.x + TIME * INSTANCE_CUSTOM.y);
	float sobe = sentido > 0.0 ? fase : 1.0 - fase;
	float aparece = smoothstep(0.45, 0.6, enchimento) * intensidade * sin(fase * 3.14159) * INSTANCE_CUSTOM.z;
	VERTEX *= aparece;
	VERTEX.y += sobe * INSTANCE_CUSTOM.w;
}
void fragment() {
	ALBEDO = pow(COLOR.rgb, vec3(2.2)) * 1.5;
}
