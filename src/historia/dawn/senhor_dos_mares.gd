class_name SenhorDosMares
extends Node
# ============================================================================
#  O SENHOR DOS MARES (Dawn Island, 04/12/2026; docs/DAWN_O_QUE_FALTA.md, bloco 1).
#
#  Cânone: a fera marinha que vive na costa da Foosha. Engoliu o Higuma e levou o braço do Shanks (cap. 1). Na partida, aos 17, o Luffy a
#  derruba com um soco (cap. 1; anime, ep. 4 e 504). No jogo é o fecho da ilha, a missão `a_partida` (a Makino dá, depois da Dadan):
#    • aceita → um marcador na PONTA DO PÍER da Foosha (`dw_pier` no mapa);
#    • o jogador chega a `SURGE_PERTO` da ponta → a fera sobe do mar a `DISTANCIA_NO_MAR` adiante e ataca;
#    • vencida → `contar_abate("senhor_dos_mares")`, o XP normal das bestas (`ao_abater`). Entregar à Makino dá a rota da 4ª ilha (`ilha_quarta`).
#  Corpo e IA: a besta marinha chefe que já existe (`BestaDoMar`, modelo `besta_mar_serpente`: enguia gigante, rajadas de água), maior e com
#  mais vida, com nome próprio. Nada disso é salvo: longe demais (`DESISTE_LONGE`), ou fechando o jogo, ela volta ao fundo e surge de novo
#  na próxima ida ao píer.
#  GATILHO: modelo próprio da fera (cabeça de enguia do anime) quando o Codex entregar a folha de referência.
# ============================================================================

const Besta := preload("res://src/historia/bestas_mar/besta_do_mar.gd")
const Marcador := preload("res://src/ui/marcador_de_missao.gd")
const Missoes := preload("res://src/historia/missoes/missoes.gd")

const MISSAO := "a_partida"
const ALVO := "senhor_dos_mares"
const NOME := "Senhor dos Mares"
const PIER := "dw_pier"
const MODELO := "besta_mar_serpente"
const ESCALA := 1.6                      # × o tamanho padrão da serpente
const VIDA := 3500.0                     # a serpente comum tem 2000
const SURGE_PERTO := 14.0                # m da ponta do píer (no plano)
const DISTANCIA_NO_MAR := 24.0           # m além da ponta, mar adentro
const DESISTE_LONGE := 140.0             # m: o jogador foi embora → a fera afunda
const SOME_DEPOIS := 5.0                 # s: o corpo derrotado fica na água antes de sumir

var progressao: ProgressaoDoPersonagem
var hud: Node
var jogador_de: Callable
var ao_abater: Callable                  # (besta) -> void: o XP das bestas (`ModoHistoria._ao_abater_besta`)
var biblioteca: BibliotecaDeModelos

var besta: Node3D
var ponta := Vector3.INF                 # ponta do píer, no deck
var ponto_no_mar := Vector3.INF          # onde a fera sobe
var _marca: Node3D
var _morta_ha := -1.0
var _relogio := 0.0


## Acha o píer da Foosha no mapa: a ponta é a extremidade MAIS LONGE do centro da ilha (a que entra no mar).
func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	for p: Dictionary in pecas:
		if str(p.get("id", "")) != PIER:
			continue
		var pos: Vector3 = p["posicao"]
		var base := Basis(Vector3.UP, deg_to_rad((p["rotacao_graus"] as Vector3).y))
		var meio := base * Vector3(0, 0, (p["tamanho"] as Vector3).z * 0.5)
		var centro_da_ilha := Vector3(2250, 0, 0)
		var a := pos + meio
		var b := pos - meio
		var fora := a if Vector2(a.x - centro_da_ilha.x, a.z).length() > Vector2(b.x - centro_da_ilha.x, b.z).length() else b
		var rumo := Vector3(fora.x - pos.x, 0, fora.z - pos.z).normalized()
		ponta = Vector3(fora.x, pos.y + (p["tamanho"] as Vector3).y * 0.5, fora.z)
		ponto_no_mar = Vector3(fora.x, 0.0, fora.z) + rumo * DISTANCIA_NO_MAR
		return
	push_warning("SenhorDosMares: o píer '%s' não está no mapa" % PIER)


func _ready() -> void:
	name = "SenhorDosMares"
	_marca = Node3D.new()
	_marca.name = "MarcaDoPier"
	add_child(_marca)
	if ponta != Vector3.INF:
		_marca.global_position = ponta


func aceita() -> bool:
	return progressao != null and progressao.estado_da_missao(MISSAO) == Missoes.ACEITA


func viva() -> bool:
	return is_instance_valid(besta) and str(besta.get("estado")) != "morto"


func _process(delta: float) -> void:
	_relogio += delta
	if _morta_ha >= 0.0 and _relogio - _morta_ha > SOME_DEPOIS:
		if is_instance_valid(besta):
			besta.queue_free()
		besta = null
		_morta_ha = -1.0
	Marcador.marcar(_marca, MISSAO, 1.5, aceita() and not is_instance_valid(besta))
	if ponta == Vector3.INF or not aceita():
		return
	var j: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	if j == null:
		return
	var longe := Vector2(j.global_position.x - ponta.x, j.global_position.z - ponta.z).length()
	if viva() and longe > DESISTE_LONGE:
		besta.queue_free()                   # foi embora: a fera volta ao fundo (surge de novo na próxima ida)
		besta = null
		_avisar("O Senhor dos Mares afundou de volta...")
	elif not is_instance_valid(besta) and longe < SURGE_PERTO:
		surgir()


## A fera sobe do mar diante do píer e ataca o jogador. Devolve a besta (null sem modelo ou sem píer).
func surgir() -> Node3D:
	if ponto_no_mar == Vector3.INF or biblioteca == null or not biblioteca.tem(MODELO):
		push_warning("SenhorDosMares: sem píer ou sem o modelo '%s'" % MODELO)
		return null
	var b := Besta.new()
	b.name = "SenhorDosMaresBesta"
	# Os golpes de água já têm valores próprios para esta missão da Dawn.
	# Não aplicar novamente a escala reservada aos mobs do mod no jogador.
	b.set_meta("dano_dawn_calibrado", true)
	b.alvo_de = jogador_de
	add_child(b)
	b.global_position = ponto_no_mar - Vector3.UP * 5.0
	var para := ponta - ponto_no_mar
	b.montar(biblioteca, MODELO, {"tamanho": biblioteca.tamanho_padrao(MODELO) * ESCALA,
		"rotacao_graus": Vector3(0, rad_to_deg(atan2(-para.x, -para.z)), 0)})
	b.ficha["nome"] = NOME
	b.ficha["vida"] = VIDA
	b.max_health = VIDA
	b.health = VIDA
	b.set("origem", b.global_position)
	b.set("praia", b.global_position)
	b.set("mar", b.global_position)
	b.add_to_group(BarrasDeChefes.GRUPO)      # vida no topo da tela
	b.add_to_group("enemy")
	b.set("agressiva", true)
	b.set("alvo", jogador_de.call() if jogador_de.is_valid() else null)
	b.mudar("irritado")
	b.morreu.connect(_ao_morrer)
	besta = b
	_avisar("O SENHOR DOS MARES surge diante do píer!")
	return b


func _ao_morrer(b: Node3D) -> void:
	_morta_ha = _relogio
	if progressao != null:
		progressao.contar_abate(ALVO)
	if ao_abater.is_valid():
		ao_abater.call(b)
	_avisar("O Senhor dos Mares caiu! Volte à Makino no Partys Bar.")


func _avisar(texto: String) -> void:
	if hud != null and hud.has_method("avisar"):
		hud.avisar(texto)
