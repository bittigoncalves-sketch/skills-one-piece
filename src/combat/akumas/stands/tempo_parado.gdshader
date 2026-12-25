shader_type spatial;
// ZA WARUDO: a esfera que cresce e, dentro dela, o mundo sem cor. Desenhada por dentro (a câmera costuma estar no meio).
render_mode unshaded, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D tela : hint_screen_texture, repeat_disable, filter_linear;
uniform float forca : hint_range(0.0, 1.0) = 1.0;      // 1 = cinza cheio
uniform float virada : hint_range(0.0, 1.0) = 0.0;     // 1 = cores invertidas (o instante em que o tempo para)

void fragment() {
	vec3 cor = texture(tela, SCREEN_UV).rgb;
	float luz = dot(cor, vec3(0.30, 0.59, 0.11));
	vec3 parado = mix(vec3(luz), vec3(luz) * vec3(0.86, 0.90, 1.12), 0.8);
	ALBEDO = mix(mix(cor, parado, forca), vec3(1.0) - cor, virada);
}
