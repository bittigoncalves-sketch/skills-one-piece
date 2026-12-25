shader_type spatial;
// Monstro de lava (V): cubos vinho-escuros; frestas, rosto, poça e gotas ACENDEM pelo UV2 (U = brilho, V = quanto vira amarelo), calculado no Blender
// (`blender_monstro.py` da Unreal: oclusão ambiente por vértice). Porta do `M_Monstro`.
uniform vec3 rocha = vec3(0.12, 0.005, 0.009);
uniform vec3 laranja = vec3(0.95, 0.14, 0.01);
uniform vec3 amarelo = vec3(1.0, 0.52, 0.06);
uniform float brilho = 2.1;
uniform float expoente = 1.6;
varying vec2 brilho_uv;

void vertex() {
	brilho_uv = UV2;
}

void fragment() {
	float g = pow(clamp(brilho_uv.x, 0.0, 1.0), expoente);
	vec3 cor = mix(laranja, amarelo, clamp(brilho_uv.y, 0.0, 1.0));
	float pulso = 1.0 + 0.12 * sin(TIME * 2.5);
	ALBEDO = rocha;
	EMISSION = cor * g * brilho * pulso;
	ROUGHNESS = 0.85;
	SPECULAR = 0.08;
}
