shader_type spatial;
// Flipbook de explosão em billboard ADITIVO com máscara radial (os quadros do Codex preenchem a célula inteira: sem a máscara a borda aparece QUADRADA).
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 grade = vec2(4.0, 4.0);
uniform float quadro = 0.0;
uniform float intensidade = 1.2;
uniform float desbotar = 1.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
	vec2 q = vec2(mod(quadro, grade.x), floor(quadro / grade.x));
	vec4 c = texture(tex, (UV + q) / grade);
	float mascara = smoothstep(0.5, 0.28, distance(UV, vec2(0.5)));
	ALBEDO = c.rgb * intensidade;
	ALPHA = c.a * mascara * desbotar;
}
