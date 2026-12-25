class_name TreinoDoGarp
extends Node3D
# ============================================================================
#  O TREINO DO GARP (Dawn, 04/12/2026; docs/DAWN_O_QUE_FALTA.md, bloco 3). O avô do Luffy treinava os netos no Colubo à força (cap. 582; anime).
#  Missão `o_treino_do_garp`: com ela aceita, SAIR da roda do Garp na praça (`RAIO_DA_PARTIDA`) dispara a corrida: `TEMPO` s para chegar ao TOPO
#  do Monte Colubo (pico do gerador, local (20, −20); `RAIO_DO_TOPO`). Chegou → conta `treino_do_garp`. Estourou → "PUNHO DO AMOR!" (dano leve e
#  empurrão para cima) e a corrida só recomeça voltando à roda do Garp. Nada é salvo além da missão.
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Marcador := preload("res://src/ui/marcador_de_missao.gd")

const MISSAO := "o_treino_do_garp"
const ALVO := "treino_do_garp"
const NPC := "npc_garp"
const TOPO := Vector3(2270, 0, -20)        # pico do Monte Colubo (gerar_ilha_dawn.gd MORROS[0])
const TEMPO := 90.0
const RAIO_DA_PARTIDA := 12.0
const RAIO_DO_TOPO := 7.0
const DANO_DO_PUNHO := 3.0

enum Estado { ESPERANDO, CORRENDO, PUNIDO }

var progressao: ProgressaoDoPersonagem
var hud: Node
var jogador_de: Callable
var npcs: NpcsDaIlha

var estado := Estado.ESPERANDO
var tempo_restante := 0.0
var topo: Node3D
var _topo_medido := false


func _ready() -> void:
	name = "TreinoDoGarp"
	topo = Node3D.new()
	topo.name = "TopoDoColubo"
	add_child(topo)
	topo.global_position = TOPO + Vector3.UP * 25.0


func _garp() -> Node3D:
	if npcs == null:
		return null
	for n in npcs.npcs:
		if is_instance_valid(n) and n.tipo == NPC:
			return n
	return null


func _process(delta: float) -> void:
	var j: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	var aceita := progressao != null and progressao.estado_da_missao(MISSAO) == Missoes.ACEITA
	Marcador.marcar(topo, MISSAO, 1.0, aceita and estado == Estado.CORRENDO)
	if j == null or not aceita:
		estado = Estado.ESPERANDO
		return
	if not _topo_medido and Vector2(j.global_position.x - TOPO.x, j.global_position.z - TOPO.z).length() < 120.0:
		_medir_topo()
	var g := _garp()
	var na_roda := g != null and Vector2(j.global_position.x - g.global_position.x, j.global_position.z - g.global_position.z).length() < RAIO_DA_PARTIDA
	match estado:
		Estado.ESPERANDO, Estado.PUNIDO:
			if estado == Estado.PUNIDO and na_roda:
				estado = Estado.ESPERANDO
				_avisar("Garp: \"De novo! Saia da praça e corra!\"")
			elif estado == Estado.ESPERANDO and g != null and not na_roda and _estava_na_roda:
				largar()
			_estava_na_roda = na_roda
		Estado.CORRENDO:
			tempo_restante -= delta
			if int(tempo_restante + delta) / 10 != int(tempo_restante) / 10 and tempo_restante > 0.0:
				_avisar("Treino do Garp · %d s para o topo do Colubo" % int(ceil(tempo_restante)))
			if no_topo(j.global_position):
				chegar()
			elif tempo_restante <= 0.0:
				punir(j)


var _estava_na_roda := false


func largar() -> void:
	estado = Estado.CORRENDO
	tempo_restante = TEMPO
	_avisar("CORRA! %d s até o topo do Monte Colubo!" % int(TEMPO))


func no_topo(p: Vector3) -> bool:
	return Vector2(p.x - TOPO.x, p.z - TOPO.z).length() < RAIO_DO_TOPO and (not _topo_medido or p.y > topo.global_position.y - 2.5)


func chegar() -> void:
	estado = Estado.ESPERANDO
	progressao.contar_abate(ALVO)
	_avisar("No topo com %d s de sobra! Volte ao Garp." % int(tempo_restante))


func punir(j: Node3D) -> void:
	estado = Estado.PUNIDO
	_avisar("PUNHO DO AMOR!! Volte à praça e tente de novo.")
	if j.has_method("take_damage"):
		j.take_damage(DANO_DO_PUNHO, j.global_position + Vector3(0, -1, 0.5), Vector3(0, 9, 0))


func _medir_topo() -> void:
	var de := Vector3(TOPO.x, 90.0, TOPO.z)
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, de + Vector3.DOWN * 120.0, 1))
	if not hit.is_empty():
		topo.global_position = hit["position"]
		_topo_medido = true


func _avisar(texto: String) -> void:
	if hud != null and hud.has_method("avisar"):
		hud.avisar(texto)
