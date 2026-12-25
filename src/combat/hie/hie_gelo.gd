class_name HieGelo
extends Node
# ============================================================================
#  O GELO DA HIE HIE NOS BLOCOS (27/11/2026).
#
#  Congelar o ambiente = registrar ZONAS (esferas) aqui; o shader dos blocos (`bloco_minecraft.gdshader`) lê a lista
#  (textura global `hie_zonas`, 128×2 floats) e pinta o que está dentro: bloco de tom CLARO vira BRANCO, bloco de tom
#  ESCURO vira AZUL (o tom é a cor média da textura do próprio bloco, calculada no shader). Texturas do Codex.
#
#  Por que máscara no shader e não trocar o tipo do bloco (decisão declarada):
#   + vale para QUALQUER forma (laje, escada, octante, porta) e tipo, sem criar tipos nem renumerar ids salvos em mundos;
#   + nada é escrito na grade (sem refazer malha/colisão): congelar e degelar custam uma textura de 128×2 pixels por quadro;
#   + o tom é por bloco; degelo = a zona encolhe (suave).
#   − só pinta (a colisão não muda: o gelo não é um bloco novo) e só nas ilhas com texturas de bloco (o plano B sem textura
#     do `GradeVoxel` usa material padrão, sem shader). Gatilho: pedido de gelo ESCORREGADIO ou sólido → virar tipo de bloco.
#
#  O que o jogo pergunta: `congelado_em(ponto)` (a Ice Age congela quem pisa no chão congelado).
#  Uma zona: {id, centro, raio, ate (s, relógio do jogo; 0 = só some por `remover`), vida}. Zonas que crescem (Ice Age)
#  mudam o raio por `definir_raio`. Máximo de 128 zonas ativas: a mais antiga sai primeiro.
# ============================================================================

const MAX_ZONAS := 128
const NOME_GLOBAL := &"hie_zonas"
const NOME_CONTAGEM := &"hie_zonas_n"
const DEGELO_SUAVE := 3.0            # s finais em que a zona encolhe até sumir
const BRANCO := preload("res://assets/hie/texturas/gelo_branco.png")
const AZUL := preload("res://assets/hie/texturas/gelo_azul.png")

static var _no: HieGelo
static var _zonas: Array[Dictionary] = []
static var _proximo_id := 1
static var _imagem: Image
static var _textura: ImageTexture
static var _suja := true


## Registra a textura global (idempotente). Chamar ANTES de compilar o shader dos blocos.
static func registrar_global() -> void:
	if _textura != null:
		return
	_imagem = Image.create(MAX_ZONAS, 2, false, Image.FORMAT_RGBAF)
	_textura = ImageTexture.create_from_image(_imagem)
	# Processo novo: as globais não existem ainda (`global_shader_parameter_get_list` só funciona no editor); o guarda `_textura` evita registrar duas vezes.
	RenderingServer.global_shader_parameter_add(NOME_GLOBAL, RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, _textura)
	RenderingServer.global_shader_parameter_add(NOME_CONTAGEM, RenderingServer.GLOBAL_VAR_TYPE_INT, 0)


static func agora() -> float:
	return Time.get_ticks_msec() / 1000.0


## Cria a zona e devolve o id. `vida` em segundos (0 = permanente até `remover`). `contexto` = qualquer nó da árvore (acha/instala o nó que atualiza a textura).
static func adicionar(contexto: Node, centro: Vector3, raio: float, vida := 0.0) -> int:
	_garantir_no(contexto)
	if _zonas.size() >= MAX_ZONAS:
		_zonas.remove_at(0)
	var z := {"id": _proximo_id, "centro": centro, "raio": raio, "vida": vida, "ate": (agora() + vida) if vida > 0.0 else 0.0}
	_proximo_id += 1
	_zonas.append(z)
	_suja = true
	return int(z.id)


static func definir_raio(id: int, raio: float) -> void:
	for z in _zonas:
		if int(z.id) == id:
			z["raio"] = raio
			_suja = true
			return


## Dá prazo a uma zona que era permanente (a Ice Age, ao acabar): a partir de agora ela degela em `vida` s.
static func definir_vida(id: int, vida: float) -> void:
	for z in _zonas:
		if int(z.id) == id:
			z["vida"] = vida
			z["ate"] = agora() + vida
			_suja = true
			return


static func remover(id: int) -> void:
	for i in _zonas.size():
		if int(_zonas[i].id) == id:
			_zonas.remove_at(i)
			_suja = true
			return


static func limpar() -> void:
	_zonas.clear()
	_suja = true


static func quantas() -> int:
	return _zonas.size()


## O ponto está dentro de alguma zona congelada (já descontado o degelo suave)?
static func congelado_em(ponto: Vector3) -> bool:
	var t := agora()
	for z in _zonas:
		if ponto.distance_to(z.centro) <= _raio_efetivo(z, t):
			return true
	return false


static func _raio_efetivo(z: Dictionary, t: float) -> float:
	var r: float = z.raio
	if float(z.ate) > 0.0:
		var falta: float = float(z.ate) - t
		if falta <= 0.0:
			return 0.0
		if falta < DEGELO_SUAVE:
			r *= falta / DEGELO_SUAVE
	return r


static func _garantir_no(contexto: Node) -> void:
	registrar_global()
	if is_instance_valid(_no) or contexto == null or not contexto.is_inside_tree():
		return
	_no = HieGelo.new()
	_no.name = "HieGelo"
	contexto.get_tree().root.add_child(_no)


func _process(_dt: float) -> void:
	var t := agora()
	var mudou := _suja
	# zonas vencidas saem; zonas em degelo suave mudam todo quadro
	for i in range(_zonas.size() - 1, -1, -1):
		var z := _zonas[i]
		if float(z.ate) > 0.0:
			if t >= float(z.ate):
				_zonas.remove_at(i)
				mudou = true
			elif float(z.ate) - t < DEGELO_SUAVE:
				mudou = true
	if _zonas.is_empty() and HieGeloCenario.quantos() > 0:
		HieGeloCenario.limpar()                           # acabou todo o gelo: casas, árvores e pedras degelam
	if not mudou:
		return
	_suja = false
	_imagem.fill(Color(0, 0, 0, 0))
	for i in _zonas.size():
		var z := _zonas[i]
		var c: Vector3 = z.centro
		_imagem.set_pixel(i, 0, Color(c.x, c.y, c.z, _raio_efetivo(z, t)))
	_textura.update(_imagem)
	RenderingServer.global_shader_parameter_set(NOME_CONTAGEM, _zonas.size())


func _exit_tree() -> void:
	if _no == self:
		_no = null
