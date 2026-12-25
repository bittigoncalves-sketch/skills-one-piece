class_name MokuVeu
extends CanvasLayer
## Camada 2D da Moku por cima do 3D (02/12/2026, meta "sobreposição de efeitos 2D e 3D"). Só na tela do jogador LOCAL:
## - forma F: véu de fumaça nas bordas ("eu sou fumaça");
## - C: véu curto enquanto o corpo é jato;
## - dentro do V de OUTRO jogador: a tela quase toda branca — a nuvem CEGA quem está nela (fumaça como terreno);
## - dentro do PRÓPRIO V: véu leve (o dono precisa ver os alvos realçados em amarelo).
## Um só por árvore (`garantir`); some sozinho quando a força chega a zero. Inerte em headless/sem tela.
const GRUPO_V := "moku_nuvem_v"
const FORCA_F := 0.35                # 0,5 engolia a cena (captura 02/12)
const FORCA_C := 0.35
const FORCA_V_DONO := 0.15
const FORCA_V_CEGO := 0.85
const SHADER := """
shader_type canvas_item;
uniform float forca : hint_range(0.0, 1.0) = 0.0;
// Ruído por somas de senos: contínuo por construção. O value noise com hash por célula deixava emendas retas de ~90 px na tela (captura 02/12).
float fbm(vec2 p) {
	float n = sin(p.x * 1.7 + sin(p.y * 1.3 + TIME * 0.21)) + sin(p.y * 2.3 - TIME * 0.17 + sin(p.x * 1.9));
	n += 0.5 * sin((p.x + p.y) * 3.1 + TIME * 0.33) + 0.35 * sin((p.x - p.y) * 4.7 - TIME * 0.29);
	return clamp(0.5 + n * 0.18, 0.0, 1.0);
}
void fragment() {
	vec2 uv = SCREEN_UV;
	float n = fbm(uv * 3.5);
	float d = distance(uv, vec2(0.5)) * 1.35;
	// Com pouca força só as bordas fumegam; com muita, a fumaça fecha até o centro.
	float raio_livre = mix(0.75, -0.2, forca);
	float a = smoothstep(raio_livre - 0.25, raio_livre + 0.35, d + (n - 0.5) * 0.45);
	a = max(a, forca * forca * (0.55 + 0.45 * n));          // véu no meio da tela só quando cego
	COLOR = vec4(vec3(0.93 + 0.07 * n), clamp(a * min(forca * 1.6, 1.0), 0.0, 0.97));
}
"""
var _rect: ColorRect
var _mat: ShaderMaterial
var _forca := 0.0
var _eu: Node3D


static func garantir(arvore: SceneTree) -> void:
	if arvore == null or DisplayServer.get_name() == "headless" or MokuFumaca.sem_tela():
		return
	if arvore.root.get_node_or_null("MokuVeu") != null:
		return
	var v := MokuVeu.new()
	v.name = "MokuVeu"
	arvore.root.add_child.call_deferred(v)


func _ready() -> void:
	layer = 2                                    # acima do mundo 3D, ABAIXO do HUD (5): vida/energia sempre legíveis (captura 02/12)
	_rect = ColorRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_rect.material = _mat
	add_child(_rect)
	_rect.visible = false


## A força que a tela deveria ter agora (0..1), lida do estado do jogador local e das nuvens do V.
func alvo_da_forca() -> float:
	if not is_instance_valid(_eu):
		_eu = null
		for p in get_tree().get_nodes_in_group("player"):
			if p.get("_is_authority"):
				_eu = p
				break
		if _eu == null:
			return 0.0
	var f := 0.0
	if _eu.get_meta("moku_corpo_de_fumaca", false):
		f = maxf(f, FORCA_F)
	if _eu.get_meta("moku_c_fumaca", false):
		f = maxf(f, FORCA_C)
	for n in get_tree().get_nodes_in_group(GRUPO_V):
		var e := n as MokuEfeito
		if e == null or e.raio <= 0.0:
			continue
		var d := Vector2(_eu.global_position.x - e.global_position.x, _eu.global_position.z - e.global_position.z).length()
		if d > e.raio:
			continue
		var dentro := clampf(1.2 - d / e.raio, 0.0, 1.0)      # mais denso no meio da nuvem
		f = maxf(f, (FORCA_V_DONO if e.dono == _eu else FORCA_V_CEGO) * clampf(dentro * 1.5, 0.3, 1.0))
	return f


func _process(dt: float) -> void:
	var alvo := alvo_da_forca()
	_forca = move_toward(_forca, alvo, dt * (3.0 if alvo > _forca else 1.5))   # entra rápido, dissipa devagar
	_rect.visible = _forca > 0.01
	if _rect.visible:
		_mat.set_shader_parameter("forca", _forca)
