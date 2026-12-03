shader_type spatial;
// Nuvem de poeira de areia: flipbook 4x4 do Codex num billboard (mistura normal, não aditiva: areia é fumaça, não luz).
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform float quadro = 0.0;
uniform float desbotar = 1.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
	vec2 q = vec2(mod(quadro, 4.0), floor(quadro / 4.0));
	vec4 c = texture(tex, (UV + q) / 4.0);
	ALBEDO = c.rgb;
	ALPHA = c.a * desbotar;
}
