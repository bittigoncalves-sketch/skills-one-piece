class_name CavaloDaMakino
extends Node
# ============================================================================
#  CAVALO DA MAKINO — Dawn Island (03/12/2026, pedido do dono)
#
#  "após sucesso na missão Makino concede ao jogador um cavalo temporário para se mover pela ilha". Decisões do dono (mesmo dia):
#    • dura ENQUANTO o jogador estiver na Dawn: sai da ilha → o cavalo some; volta → ele está de novo no amarradouro;
#    • se o jogador se afastar demais dele, o cavalo VOLTA para o amarradouro ao lado do Partys Bar (`dawn_amarra_cavalo`).
#  Não é pet do jogador: não vai ao save nem ocupa vaga de pet (`Companhia`). O direito vem só da missão entregue
#  (`o_bandido_higuma` = ENTREGUE), então persiste sozinho. Montar/desmontar é o sistema de montaria existente (Y).
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
const FichaMontaria := preload("res://src/historia/pets/ficha_montaria.gd")
const MISSAO := "o_bandido_higuma"
const ESPECIE := "horse"               # o cavalo da loja (categoria "montarias"); a fauna removida só impede que ele NASÇA em áreas
const NOME := "Cavalo da Makino"
const AMARRA := "dawn_amarra_cavalo"
const ILHA := "ilha_vila_comercio"     # Ilhas.COMERCIO (a Dawn ocupa o lugar da 3ª ilha)
## Longe disto (m, no plano) do jogador, sem cavaleiro e fora do amarradouro: volta para lá.
const LONGE_DEMAIS := 70.0
## À frente do bebedouro (m, no espaço do amarradouro; +Z = o lado do bebedouro).
const LUGAR_NA_AMARRA := Vector3(0.0, 0.0, 2.3)
const INTERVALO := 0.5                 # s entre conferências

var progressao: ProgressaoDoPersonagem
var hud: Node
var jogador_de: Callable
var biblioteca: BibliotecaDeModelos
## Callable(Vector3) -> String: em que ilha está o ponto (`ModoHistoria.Ilhas_ilha_em`).
var ilha_de: Callable
var cavalo: PetDomado
var _amarra := Transform3D()           # onde o cavalo fica (origem no chão, olhando para o bebedouro); identidade = não achado
var _tem_amarra := false
var _entregue_antes := false
var _relogio := 0.0


## Acha o amarradouro nas peças do mapa (é uma construção da praça; o nó pode estar descarregado, por isso a peça e não o nó).
func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	for p: Dictionary in pecas:
		if str(p.get("modelo", "")) != AMARRA:
			continue
		var giro := deg_to_rad((p["rotacao_graus"] as Vector3).y)
		var escala := (p["tamanho"] as Vector3) / bib.tamanho_padrao(AMARRA)
		var centro := (bib.info(AMARRA)["centro"] as Vector3) * escala
		var base := Basis(Vector3.UP, giro)
		var origem := (p["posicao"] as Vector3) - base * centro          # origem do modelo = chão externo (z = 0 no Blender)
		_amarra = Transform3D(base, origem + base * LUGAR_NA_AMARRA)
		_tem_amarra = true
		return
	push_warning("CavaloDaMakino: amarradouro '%s' não está no mapa" % AMARRA)


func _ready() -> void:
	_entregue_antes = _tem_direito()


func _tem_direito() -> bool:
	return progressao != null and progressao.estado_da_missao(MISSAO) == Missoes.ENTREGUE


func _jogador() -> Node3D:
	var j: Variant = jogador_de.call() if jogador_de.is_valid() else null
	return j as Node3D if j is Node3D and is_instance_valid(j) and (j as Node3D).is_inside_tree() else null


func montado() -> bool:
	return is_instance_valid(cavalo) and cavalo.has_meta("cavaleiro")


func no_amarradouro() -> bool:
	return is_instance_valid(cavalo) and _plano(cavalo.global_position - _amarra.origin).length() < 1.5


func _process(delta: float) -> void:
	_relogio -= delta
	if _relogio > 0.0:
		return
	_relogio = INTERVALO
	atualizar()


## Uma conferência (os testes chamam direto): concede, faz sumir fora da Dawn, faz voltar quando longe demais, refaz se morreu.
func atualizar() -> void:
	var j := _jogador()
	var direito := _tem_direito()
	var concedeu_agora := direito and not _entregue_antes
	_entregue_antes = direito
	if not direito or not _tem_amarra or j == null:
		_tirar()
		return
	var na_dawn := ilha_de.is_valid() and str(ilha_de.call(j.global_position)) == ILHA
	if not na_dawn:
		if not montado():                # montado, o cavalo vai junto (a ilha é dele): só some quando o jogador descer
			_tirar()
		return
	if not is_instance_valid(cavalo) or float(cavalo.get("health")) <= 0.0:
		_tirar()
		_criar()
	if concedeu_agora and hud != null:
		hud.avisar("Makino: Leve o meu cavalo enquanto estiver na ilha! Ele fica amarrado ao lado do Partys Bar  ·  Y para montar")
	if not montado() and not no_amarradouro() and _plano(j.global_position - cavalo.global_position).length() > LONGE_DEMAIS:
		_voltar_ao_amarradouro()
		if hud != null:
			hud.avisar("O cavalo da Makino voltou para o amarradouro do Partys Bar")


func _criar() -> void:
	var ficha := FichaMontaria.animal(biblioteca, ESPECIE)
	if ficha.is_empty():
		push_warning("CavaloDaMakino: sem ficha de '%s'" % ESPECIE)
		return
	cavalo = CavaloAmarrado.new()
	cavalo.montar_pet(biblioteca, ESPECIE, ficha, "cavalo_da_makino", NOME, ModoDoPet.LIVRE)
	FichaMontaria.orientar(cavalo)
	cavalo.alvo_de = jogador_de          # a montaria só aceita o pet cujo dono é o jogador
	cavalo.collision_layer = 0           # como os pets: não bloqueia nem é golpeado
	cavalo.position = _amarra.origin + Vector3.UP * 0.3
	add_child(cavalo)
	_virar(cavalo, _amarra)


func _voltar_ao_amarradouro() -> void:
	cavalo.global_position = _amarra.origin + Vector3.UP * 0.3
	cavalo.velocity = Vector3.ZERO
	_virar(cavalo, _amarra)


## De frente para o bebedouro: a locomoção anda para −Z; −Z do amarradouro aponta da frente do bebedouro para ele.
static func _virar(c: PetDomado, t: Transform3D) -> void:
	var yaw := t.basis.get_euler().y
	c.set("_yaw", yaw)
	(c.get("_visual") as Node3D).rotation.y = yaw + float(c.get("_desvio_yaw"))


func _tirar() -> void:
	if is_instance_valid(cavalo):
		if montado():
			return                       # nunca arranca o cavalo de baixo do jogador
		cavalo.queue_free()
	cavalo = null


static func _plano(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


## O cavalo parado onde ficou (no amarradouro ou onde o jogador desceu): não passeia, não segue, não briga. Montado, a montaria
## desliga a física dele de qualquer forma.
class CavaloAmarrado extends PetDomado:
	func _pensar(_delta: float) -> void:
		alvo = null
		oponente = null
		estado = Estado.PARADO

	func _ao_empacar() -> void:
		estado = Estado.PARADO
