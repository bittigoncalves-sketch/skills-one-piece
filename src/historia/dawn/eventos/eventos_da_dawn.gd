class_name EventosDaDawn
extends Node
# ============================================================================
#  EVENTOS DA DAWN ISLAND — agenda e contexto (04/12/2026, docs/DAWN_FAUNA_E_EVENTOS_PLANO.md §3).
#
#  Um evento por vez, só com o jogador na Dawn, depois de 2 min na ilha; sorteio a cada 30 s (40 %) entre os que estão prontos
#  (recarga zerada e hora certa: Javali-Rei e Estouro de DIA, Matilha à NOITE). A regra fica em `RegrasDosEventosDaDawn` (testável);
#  aqui só o relógio, a criação/limpeza dos nós de evento e as ferramentas comuns (chão, farol, prêmio).
#  Sair da ilha encerra o evento em curso (os bichos somem) e conta a recarga. Nada vai ao save. Co-op: só o servidor agenda.
#  Também é o INTERAGÍVEL do HUD (tecla E): repassa ao evento ativo (o Estouro usa para levar bicho de volta ao curral).
# ============================================================================

const Provisoes := preload("res://src/historia/tripulantes/provisoes.gd")
const ILHA := "ilha_vila_comercio"            # Ilhas.COMERCIO (a Dawn ocupa a 3ª ilha)
const CENTRO := Vector2(2250, 0)              # centro da placa (tools/mapa_ilha/gerar_ilha_dawn.gd)
const ROTEIROS := {
	"javali_rei": preload("res://src/historia/dawn/eventos/evento_javali_rei.gd"),
	"estouro": preload("res://src/historia/dawn/eventos/evento_estouro_da_fazenda.gd"),
	"matilha": preload("res://src/historia/dawn/eventos/evento_matilha_da_lua.gd"),
}

signal comecou(id: String)
signal acabou(id: String)

var populacao: PopulacaoDeAnimais
var biblioteca: BibliotecaDeModelos
var hud: Node
var progressao: ProgressaoDoPersonagem
var ciclo: CicloDiaNoite
var jogador_de: Callable
var ilha_de: Callable
var regras := RegrasDosEventosDaDawn.new()
var ativo: Node = null
var id_ativo := ""
## Desliga o sorteio (testes que forçam o evento).
var agenda_ligada := true
## Teste: -1 = segue o `ciclo`; 0 = dia; 1 = noite.
var noite_forcada := -1
## Centro da placa no mundo (o teste o muda para perto do jogador no mapa de teste).
var centro := CENTRO
## Ilha e roteiros desta agenda (04/12/2026): a mesma agenda serve à 1ª e à 2ª ilha (`EventosDasIlhas.nova_agenda`), cada uma com
## a sua tabela (`regras.eventos`). Gatilho para renomear a classe para "EventosDaIlha": uma 4ª ilha com eventos.
var ilha := ILHA
var roteiros: Dictionary = ROTEIROS


func _process(delta: float) -> void:
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server():
		return
	var na_ilha := jogador_na_ilha()
	regras.passar(delta, na_ilha)
	if ativo != null:
		if not na_ilha or ativo.atualizar(delta):
			_terminar()
		return
	if not agenda_ligada or not na_ilha:
		return
	var id := regras.escolher(noite(), false, randf())
	if not id.is_empty():
		forcar(id)


func noite() -> bool:
	if noite_forcada >= 0:
		return noite_forcada == 1
	return ciclo != null and is_instance_valid(ciclo) and ciclo.noite()


func jogador() -> Node3D:
	return jogador_de.call() if jogador_de.is_valid() else null


func jogador_na_ilha() -> bool:
	var j := jogador()
	return j != null and is_instance_valid(j) and ilha_de.is_valid() and str(ilha_de.call(j.global_position)) == ilha


## Começa o evento `id` agora (agenda, teste, F8). Falso = já há um ou o evento não conseguiu montar.
func forcar(id: String) -> bool:
	if ativo != null or not roteiros.has(id):
		return false
	var ev: Node = roteiros[id].new()
	ev.name = "Evento_" + id
	ev.set("dono", self)
	add_child(ev)
	if not ev.iniciar():
		ev.queue_free()
		regras.terminou(id)
		return false
	ativo = ev
	id_ativo = id
	comecou.emit(id)
	return true


func _terminar() -> void:
	var id := id_ativo
	if is_instance_valid(ativo):
		ativo.encerrar()
		ativo.queue_free()
	ativo = null
	id_ativo = ""
	regras.terminou(id)
	acabou.emit(id)


# ------------------------------------------------------------------ ferramentas dos eventos
## Ponto do mundo para uma coordenada LOCAL da placa (a mesma do gerador e do plano), no chão.
func ponto(local: Vector2) -> Vector3:
	var x := centro.x + local.x
	var z := centro.y + local.y
	var y := 0.0
	if is_inside_tree():
		var q := PhysicsRayQueryParameters3D.create(Vector3(x, 300, z), Vector3(x, -50, z), 1)
		var h := get_viewport().get_world_3d().direct_space_state.intersect_ray(q)
		if not h.is_empty():
			y = float((h["position"] as Vector3).y)
	return Vector3(x, y, z)


func avisar(texto: String) -> void:
	if hud != null and is_instance_valid(hud) and hud.has_method("avisar"):
		hud.avisar(texto)


## Coluna de luz que sai do bicho e se vê de longe: o "marcador" do evento sem mexer na bússola.
## Som 3D de um bicho do evento (04/12/2026): os sons vanilla extraídos localmente (`tools/mine_piece/extrair_sons_minecraft.py`, EXTRAS)
## pelo mesmo caminho dos sons do mod (`McVisual.som`, limite de vozes incluso). Uivo = `entity.wolf.howl`; rugido = `entity.hoglin.angry`
## (o hoglin é a fera-javali do Minecraft) num tom mais grave para o tamanho do chefe. Sem o arquivo local (repositório limpo), fica mudo.
## Toca onde o EVENTO roda (o anfitrião); o convidado do co-op ainda não ouve (o espelho só replica posição/vida).
static func som(no: Node3D, evento: String, tom := 1.0, volume := 1.0) -> bool:
	if not is_instance_valid(no) or not no.is_inside_tree():
		return false
	return McVisual.som(no.get_tree(), evento, McVec3.de_godot(no.global_position), volume, tom)


static func farol(em: Node3D, cor: Color, altura := 70.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.name = "FarolDoEvento"
	var c := CylinderMesh.new()
	c.top_radius = 0.25
	c.bottom_radius = 0.55
	c.height = altura
	m.mesh = c
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = Color(cor.r, cor.g, cor.b, 0.45)
	mat.disable_receive_shadows = true
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = Vector3.UP * (altura * 0.5 + 2.5)
	em.add_child(m)
	return m


## Prêmio do evento: XP + moedas + comida (`Provisoes`). Devolve o texto para o aviso.
func premiar(xp: int, moedas: int, comida := "", quantidade := 0) -> String:
	if progressao == null:
		return ""
	var partes: Array[String] = []
	if xp > 0:
		progressao.ganhar_xp(xp)
		partes.append("+%d XP" % xp)
	if moedas > 0:
		progressao.ganhar_ouro(moedas)
		partes.append("+%d moedas" % moedas)
	if not comida.is_empty() and quantidade > 0 and Provisoes.guardar(progressao, comida, quantidade):
		partes.append("+%d %s" % [quantidade, str(Provisoes.ITENS.get(comida, {}).get("nome", comida))])
	return "  ·  ".join(partes)


# ------------------------------------------------------------------ interagível do HUD (tecla E)
func interagir() -> bool:
	return is_instance_valid(ativo) and ativo.has_method("interagir") and ativo.interagir()


func dica() -> String:
	return ativo.dica() if is_instance_valid(ativo) and ativo.has_method("dica") else ""
