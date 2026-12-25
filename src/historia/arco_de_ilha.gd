class_name ArcoDeIlha
extends Node3D
# ============================================================================
#  BASE DOS ARCOS DE ILHA (10/12/2026). Saiu do `ArcoDoMorgan` quando Orange Town passou a precisar da mesma maquinaria: cenas com
#  legendas e objetos temporários, inimigos de missão (IA do mod, facção "raid:" = hostis, não renascem, somem se o jogador vai embora)
#  e vida do chefe pelo nível do jogador. Cada ilha herda e escreve só o que é dela (missões, pontos, roteiros).
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Marcador := preload("res://src/ui/marcador_de_missao.gd")
const AtorMorador := preload("res://src/historia/npcs/ator_morador.gd")

const ALCANCE := 3.4
## VIDA DO CHEFE (23/12/2026, dono: "alguns têm muita vida e demora para matar mesmo que não sejam muito fortes"): ficha × `vida_extra`, presa nesta
## faixa (a dos chefes soltos no mapa vai até 700). O nível entra UMA vez, em `NivelDosInimigos` (topo da faixa da ilha); antes o arco ainda dobrava.
const VIDA_MINIMA_DO_CHEFE := 120.0
const VIDA_MAXIMA_DO_CHEFE := 700.0
const SEM_TETO_DE_VIDA: Array[String] = ["mp_smoker"]          # Loguetown: não é para vencer, é para fugir

var progressao: ProgressaoDoPersonagem
var hud: Node
var jogador_de: Callable
var biblioteca: BibliotecaDeModelos
var ao_derrotar: Callable                         # (PersonagemMinePiece) -> void: XP e moedas
var cena: CenaCinematografica
var inimigos: Array[PersonagemMinePiece] = []
## Nível esperado do jogador neste arco (só informativo desde 23/12/2026: o nível do chefe vem da faixa da ilha).
var nivel_de_referencia := 8
var _objetos: Array[Node3D] = []
var _escondidos: Array[Node3D] = []               # NPCs de verdade fora de vista enquanto o ator deles está em cena


func _ready() -> void:
	cena = CenaCinematografica.new()
	cena.name = "CenaDoArco"
	add_child(cena)
	if hud != null:
		cena.hud = hud
		cena.caixa = hud.caixa_de_fala()


# ------------------------------------------------------------------ interação (HUD: `ligar_interagivel`)
## {missao, dica} do que o E faz aqui ({} = nada). Cada ilha sobrescreve.
func ao_alcance() -> Dictionary:
	return {}


func realizar(_missao: String) -> bool:
	return false


func dica() -> String:
	var a := ao_alcance()
	return "" if a.is_empty() else str(a["dica"])


func interagir() -> bool:
	var a := ao_alcance()
	return false if a.is_empty() else realizar(str(a["missao"]))


## Toca os planos e limpa os objetos de cena no fim (ou já, se não há HUD/planos).
func tocar(planos: Array[Dictionary]) -> void:
	if hud != null and CenaCinematografica.validos(planos):
		cena.tocar(planos, func(_pulou: bool) -> void: _limpar_objetos())
	else:
		_limpar_objetos()


# ------------------------------------------------------------------ inimigos de missão
## Um inimigo da missão em `onde` (x, z do mundo; a altura vem do chão). `vida_extra` multiplica a ficha; chefe passa por `vida_de_chefe`.
func nascer(modelo: String, nome: String, onde: Vector3, missao: String, faccao: String, chefe := false, vida_extra := 1.0,
		giro := PI, corpo := "") -> PersonagemMinePiece:
	var ficha := DadosEastBlue.ficha_do_modelo(modelo).duplicate(true)
	if ficha.is_empty():
		push_warning("%s: sem ficha para %s" % [name, modelo])
		return null
	ficha["faccao_original"] = str(ficha.get("faccao", ""))
	ficha["faccao"] = faccao
	ficha["alcance_de_perseguicao"] = 70.0
	ficha["vida"] = vida_de_chefe(modelo, float(ficha.get("vida", 20.0)) * vida_extra) if chefe else float(ficha.get("vida", 20.0)) * vida_extra
	ficha["nome"] = nome
	if chefe:
		ficha["chefe"] = true
	var p := PersonagemMinePiece.new()
	p.set_meta("corpo", corpo)
	p.montar(ficha, modelo)
	p.renasce = false
	p.name = "Arco_%s_%d" % [modelo, inimigos.size()]
	p.position = _no_chao(onde)
	p.rotation.y = giro                            # PI = de frente para o sul (de onde o jogador chega)
	p.ponto_de_origem = p.position
	p.yaw_de_origem = p.rotation.y
	p.set_meta("arco_missao", missao)
	p.set_meta("arco_chefe", chefe)
	add_child(p)
	p.derrotado.connect(_ao_derrotar)
	if chefe:
		Marcador.marcar(p, missao, 2.6, true)
	inimigos.append(p)
	return p


static func vida_de_chefe(modelo: String, vida: float) -> float:
	return vida if modelo in SEM_TETO_DE_VIDA else clampf(vida, VIDA_MINIMA_DO_CHEFE, VIDA_MAXIMA_DO_CHEFE)


## Tira os caídos da lista (chamar uma vez por quadro, antes de decidir se nascem).
func podar_inimigos() -> void:
	inimigos = inimigos.filter(func(p) -> bool: return is_instance_valid(p) and not p.has_meta("arco_caiu"))


## Foi embora ou a missão acabou: os vivos somem (na volta nascem de novo; o progresso fica na missão).
func sumir_inimigos() -> void:
	for p in inimigos:
		if is_instance_valid(p):
			p.queue_free()
	inimigos.clear()


func _ao_derrotar(p: PersonagemMinePiece) -> void:
	p.set_meta("arco_caiu", true)
	if ao_derrotar.is_valid():
		ao_derrotar.call(p)
	if not bool(p.get_meta("arco_chefe", false)):
		return
	var missao := str(p.get_meta("arco_missao"))
	Marcador.marcar(p, missao, 2.6, false)
	_chefe_caiu(missao)
	if inimigos.any(func(o) -> bool: return is_instance_valid(o) and o != p and not o.has_meta("arco_caiu") and bool(o.get_meta("arco_chefe", false))):
		return                                  # luta com dois chefes (Sham e Buchi): só acaba quando o último cai
	for o in inimigos:                         # sem o chefe, os capangas largam as armas
		if is_instance_valid(o) and o != p and not o.has_meta("arco_caiu"):
			o.queue_free()


## O chefe da `missao` caiu (contar o alvo, avisar). Cada ilha sobrescreve.
func _chefe_caiu(_missao: String) -> void:
	pass


# ------------------------------------------------------------------ pontos do arco (onde as lutas e os "E" acontecem)
var _pontos := {}                                  # nome -> Node3D (o chão é medido quando o jogador chega perto)


func criar_ponto(nome: String, posicao: Vector3, medido := false) -> void:
	var n := Node3D.new()
	n.name = "Ponto_" + nome
	add_child(n)
	n.position = posicao                           # o arco fica na origem: local = mundo
	n.set_meta("chao_medido", medido)
	_pontos[nome] = n


func ponto(nome: String) -> Vector3:
	return (_pontos[nome] as Node3D).global_position


func medido(nome: String) -> bool:
	return bool((_pontos[nome] as Node3D).get_meta("chao_medido"))


## Baixa cada ponto até o chão, quando a ilha em volta dele já está montada.
func medir_pontos(j: Node3D) -> void:
	for n: Node3D in _pontos.values():
		if bool(n.get_meta("chao_medido")) or _plano(j.global_position).distance_to(_plano(n.global_position)) > 90.0:
			continue
		var de := Vector3(n.global_position.x, 60.0, n.global_position.z)
		var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, de + Vector3.DOWN * 80.0, 1))
		if not hit.is_empty():
			n.global_position = hit["position"]
			n.set_meta("chao_medido", true)


# ------------------------------------------------------------------ roteiros e objetos de cena
func _legenda(falante: String, texto: String) -> Dictionary:
	return {"falante": falante, "texto": texto}


func _modelo(id: String) -> Node3D:
	var remaster := VariantesDeHumanoide.substituto(id)
	if remaster != "":
		return _ator_do_remaster(remaster)
	var no := biblioteca.instanciar(id) if biblioteca != null and biblioteca.tem(id) else null
	if no != null and id.begins_with("npc_"):      # personagem sem clipe nenhum (voxel parado): só respira; objetos de cena não
		VidaDoNpc.instalar(no, no)
	return no


func _ator_do_remaster(id: String) -> Node3D:
	var ator := VariantesDeHumanoide.objeto_de_cena(id)
	if ator == null:
		return null
	Articulacoes.instalar(ator, ator)
	VidaDoNpc.instalar(ator, ator, ator.get_child(0) as Node3D)       # idle vivo com fase por ator; a frente é a do .glb
	return ator


## Um NPC da ilha em cena, com o MESMO corpo e roupa que ele tem no mapa; o de verdade some até a cena acabar.
func _morador(tipo: String, onde: Vector3, olhar: Vector3) -> Node3D:
	var remaster := str(NpcDaIlha.ficha(tipo).get("remaster", ""))
	var no: Node3D
	if remaster != "":
		no = _ator_do_remaster(remaster)
	elif VariantesDeHumanoide.substituto(tipo) == "" and VisualDeMorador.tem(tipo):
		no = AtorMorador.new(tipo)
	else:
		no = _modelo(tipo)
	_objeto(no, onde)
	_encarar(no, olhar)
	for n in get_tree().get_nodes_in_group("npc"):
		if n is NpcDaIlha and (n as NpcDaIlha).tipo == tipo and (n as Node3D).visible:
			(n as Node3D).visible = false
			_escondidos.append(n)
	return no


func _objeto(no: Node3D, onde: Vector3, escala := 1.0) -> Node3D:
	if no == null:
		return null
	add_child(no)
	no.global_position = onde
	no.scale = Vector3.ONE * escala
	_objetos.append(no)
	return no


## Vira o objeto de cena para `alvo` (os modelos do mod olham para +Z).
func _encarar(no: Node3D, alvo: Vector3) -> void:
	if no != null:
		no.look_at(Vector3(alvo.x, no.global_position.y, alvo.z), Vector3.UP)
		no.rotate_y(PI)


func _limpar_objetos() -> void:
	for o in _objetos:
		if is_instance_valid(o):
			o.queue_free()
	_objetos.clear()
	for n in _escondidos:
		if is_instance_valid(n):
			n.visible = true
	_escondidos.clear()


# ------------------------------------------------------------------ apoio
func _aceita(missao: String) -> bool:
	return progressao != null and progressao.estado_da_missao(missao) == Missoes.ACEITA


func _passou(missao: String) -> bool:
	var e := progressao.estado_da_missao(missao) if progressao != null else ""
	return e == Missoes.PRONTA or e == Missoes.ENTREGUE


func _plano(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


func _no_chao(p: Vector3) -> Vector3:
	var de := Vector3(p.x, 90.0, p.z)
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, de + Vector3.DOWN * 120.0, 1))
	return (hit["position"] as Vector3) + Vector3.UP * 0.1 if not hit.is_empty() else p + Vector3.UP * 8.0


func _avisar(texto: String) -> void:
	if hud != null and hud.has_method("avisar"):
		hud.avisar(texto)


func _jogador() -> Node3D:
	return jogador_de.call() if jogador_de.is_valid() else null
