extends Control
# ============================================================================
#  BÚSSOLA NA TELA (08/10/2026) — aponta para a Ilha dos Macacos.
#
#  Pedido do dono: completar as missões do Guarda "facilita a busca" da ilha; escolha
#  dele: "uma bússola que aponta para a ilha". É o prêmio da última missão
#  (`desbloqueios["bussola"]`).
#  Fica logo abaixo das barras de vida e energia (segue as barras se o dono as mover
#  no editor de janelas). A agulha gira com a CÂMERA: para cima = para onde a câmera
#  olha. Ao lado, o nome da ilha e a distância até a costa. Some na própria ilha, com
#  menu aberto e enquanto não há corpo.
# ============================================================================

const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const RAIO := 30.0
const PILULA := Vector2(214.0, 44.0)

var progressao: ProgressaoDoPersonagem
var jogador_de: Callable
var alvo := Ilhas.MACACOS
## Bússola de MISSÃO (21/11/2026): se `ponto_de_missao` devolver um Vector3, a agulha aponta para ele (com `nome_do_ponto`) e a bússola aparece sem exigir o prêmio da ilha.
var ponto_de_missao: Callable = Callable()
var nome_do_ponto := "Cais"
var caixa := Rect2()                     # a placa da ilha-alvo
## Vila de comércio (02/12/2026, pedido do dono: "apontar com a bússola"): ao entregar as 5 missões da Ilha dos Macacos (`desbloqueios.ilha_comercio`)
## a agulha passa a apontar a vila, até o jogador chegar a ela; depois volta ao alvo de antes.
var caixa_comercio := Rect2()
## Destinos seguintes da jornada (04/12/2026): [desbloqueio, id da ilha, caixa], depois da Dawn. A 1ª da lista que estiver LIBERADA e ainda NÃO
## VISITADA vira o alvo (a 4ª ilha: `ilha_quarta`, ganho ao vencer o Senhor dos Mares). Ilha nova na jornada = mais uma entrada aqui (ModoHistoria).
var destinos: Array = []
## Caixas de TODAS as ilhas: a bússola comprada no vendedor de barcos pode apontar qualquer uma.
var caixas: Dictionary = {}
var _agulha: Node3D                      # agulha do modelo do Codex; nulo = sem o arquivo (fica o losango)
var _vista: SubViewport                  # desenhada só quando a agulha muda: um mundo 3D a cada quadro custava FPS
var abaixo_de: Control                   # as barras de vida e energia
var _angulo := 0.0
var _rotulo: Label


func _ready() -> void:
	name = "Bussola"
	add_to_group("bussola_hud")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = PILULA
	_rotulo = Label.new()
	_rotulo.position = Vector2(30.0, 2.0)
	_rotulo.size = PILULA - Vector2(36.0, 4.0)
	_rotulo.clip_text = true
	_rotulo.add_theme_font_size_override("font_size", 12)
	_rotulo.add_theme_constant_override("line_spacing", -2)
	_rotulo.add_theme_color_override("font_shadow_color", Color.BLACK)
	_rotulo.add_theme_constant_override("shadow_offset_x", 1)
	_rotulo.add_theme_constant_override("shadow_offset_y", 1)
	add_child(_rotulo)
	_montar_modelo()
	visible = false


## A bússola do Codex em 3D no lugar do losango, num mundo próprio; a agulha gira junto com a direção.
func _montar_modelo() -> void:
	var cena := ItensDoRemaster.cena("bussola")
	if cena == null:
		return
	var quadro := SubViewportContainer.new()
	quadro.position = Vector2(1.0, 1.0)
	quadro.size = Vector2(29.0, 42.0)
	quadro.stretch = true
	quadro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vista := SubViewport.new()
	_vista = vista
	vista.own_world_3d = true
	vista.transparent_bg = true
	vista.render_target_update_mode = SubViewport.UPDATE_ONCE
	quadro.add_child(vista)
	var modelo := cena.instantiate() as Node3D
	vista.add_child(modelo)
	_agulha = modelo.find_child("Agulha*", true, false) as Node3D
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 0.36
	camera.position = Vector3(0.0, 0.62, 0.36)
	camera.rotation.x = deg_to_rad(-60.0)
	vista.add_child(camera)
	var luz := DirectionalLight3D.new()
	luz.rotation = Vector3(deg_to_rad(-55.0), deg_to_rad(30.0), 0.0)
	vista.add_child(luz)
	add_child(quadro)


## A pílula fica à esquerda da rosa dos ventos; a segunda bússola ativa desce uma linha.
func _posicionar() -> void:
	var antes := 0
	for b in get_tree().get_nodes_in_group("bussola_hud"):
		if b == self:
			break
		if (b as Control).visible:
			antes += 1
	position = Vector2(get_viewport_rect().size.x - PILULA.x - 130.0, 50.0 + antes * (PILULA.y + 6.0))


## [id da ilha, caixa] para onde a agulha aponta (sem ponto de missão): o 1º destino da jornada liberado e não visitado; senão o `alvo` de sempre.
func destino_ativo() -> Array:
	if progressao != null:
		var comprada := destino_comprado()
		if not comprada.is_empty():
			return [comprada, caixas[comprada]]
		for d: Array in [["ilha_comercio", Ilhas.COMERCIO, caixa_comercio]] + destinos:
			if bool(progressao.desbloqueios.get(d[0], false)) and (d[2] as Rect2).has_area() and not (str(d[1]) in progressao.ilhas_visitadas):
				return [str(d[1]), d[2]]
	return [alvo, caixa]


## A ilha da bússola comprada ("" = nenhuma, ou ilha que não está no mapa). Vale até o jogador chegar (`ProgressaoDoPersonagem.visitar`).
func destino_comprado() -> String:
	var id := str(progressao.dados_de("bussola").get("destino", "")) if progressao != null else ""
	return id if caixas.has(id) else ""


func _process(_delta: float) -> void:
	var j: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	var cam := get_viewport().get_camera_3d()
	var hud := get_parent()
	var ponto: Variant = ponto_de_missao.call() if ponto_de_missao.is_valid() else null
	if ponto is Vector3:
		_processar_ponto(j, cam, hud, ponto as Vector3)
		return
	var destino := destino_ativo()
	var alvo_ativo: String = destino[0]
	var caixa_ativa: Rect2 = destino[1]
	visible = progressao != null and (bool(progressao.desbloqueios.get("bussola", false)) or alvo_ativo != alvo or destino_comprado() == alvo_ativo or VilaDestruida.esta(progressao)) and progressao.ilha != alvo_ativo \
		and j != null and cam != null and caixa_ativa.has_area() \
		and not (hud != null and hud.has_method("is_menu_open") and hud.call("is_menu_open"))
	if not visible:
		return
	_posicionar()
	var p := j.global_position
	var para := Vector3(caixa_ativa.get_center().x, 0.0, caixa_ativa.get_center().y) - Vector3(p.x, 0.0, p.z)
	var frente := -cam.global_basis.z
	var direita := cam.global_basis.x
	var angulo := atan2(para.dot(Vector3(direita.x, 0.0, direita.z)), para.dot(Vector3(frente.x, 0.0, frente.z)))
	if absf(wrapf(angulo - _angulo, -PI, PI)) > deg_to_rad(0.5):
		_angulo = angulo
		_girar_agulha()
	_rotulo.text = "%s\n%s" % [Ilhas.nome(alvo_ativo), _distancia(Ilhas.distancia(caixa_ativa, p))]


func _processar_ponto(j: Node3D, cam: Camera3D, hud: Node, alvo_pos: Vector3) -> void:
	visible = j != null and cam != null and not (hud != null and hud.has_method("is_menu_open") and hud.call("is_menu_open"))
	if not visible:
		return
	_posicionar()
	_angulo = angulo_para(j.global_position, alvo_pos, cam.global_basis)
	_girar_agulha()
	_rotulo.text = "%s\n%s" % [nome_do_ponto, _distancia(Vector2(alvo_pos.x - j.global_position.x, alvo_pos.z - j.global_position.z).length())]


func _girar_agulha() -> void:
	if _agulha != null and absf(wrapf(-_angulo - _agulha.rotation.y, -PI, PI)) > deg_to_rad(3.0):
		_agulha.rotation = Vector3(0.0, -_angulo, 0.0)      # na tela: + = à direita (sentido horário visto de cima)
		_vista.render_target_update_mode = SubViewport.UPDATE_ONCE


## Ângulo da agulha (0 = em frente da câmera, + = à direita) de `de` para `para`, no plano horizontal. Estático para o teste.
static func angulo_para(de: Vector3, para: Vector3, base: Basis) -> float:
	var v := Vector3(para.x - de.x, 0.0, para.z - de.z)
	var frente := -base.z
	var direita := base.x
	return atan2(v.dot(Vector3(direita.x, 0.0, direita.z)), v.dot(Vector3(frente.x, 0.0, frente.z)))


func angulo() -> float:
	return _angulo


func _draw() -> void:
	ArteDoHud.moldura(self, Rect2(Vector2.ZERO, PILULA))
	if _agulha != null:
		return
	var c := Vector2(17.0, PILULA.y * 0.5)
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -9), c + Vector2(7, 0), c + Vector2(0, 9), c + Vector2(-7, 0)]), ArteDoHud.OURO_CLARO)


## "850 m", "1,2 km".
static func _distancia(m: float) -> String:
	if m < 1000.0:
		return "%d m" % roundi(m)
	return ("%.1f km" % (m / 1000.0)).replace(".", ",")
