shader_type spatial;
// Corpo dos Stands: cor e brilho no vértice, contorno de aura na cor da peça (o "fantasma" do Stand sem transparência, que baralhava as peças).
render_mode diffuse_burley, specular_schlick_ggx;
uniform float aura = 0.55;

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.42;
	METALLIC = 0.12;
	float borda = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = COLOR.rgb * (COLOR.a * 2.2 + borda * aura + 0.06);
}
