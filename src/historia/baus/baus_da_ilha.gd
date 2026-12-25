extends Node3D
# ============================================================================
#  BAÚS DA ILHA INICIAL (18/12/2026, pedido do dono: "espalha pela primeira ilha baús que contenham armas e armaduras, bem espalhados, pelo menos 7" e
#  "baús que contenham moedas de 15 a 50 e estes se regeneram").
#
#  • EQUIPAMENTO: um baú por linha de `CONTEUDOS`, aberto UMA vez por personagem (vai para o save).
#  • MOEDAS: `QUANTOS_DE_MOEDAS` baús; aberto, volta cheio depois de `VOLTA_EM` segundos. O horário de volta vai para o save, para sair e entrar não render.
#  • LUGARES: sorteio com SEMENTE FIXA sobre o relevo da ilha (os mesmos em toda partida), no chão de terreno (nunca em telhado), fora das construções e
#    afastados entre si. O relevo está sempre montado, então dá para sortear na ilha inteira de uma vez.
# ============================================================================
const Relevo := preload("res://src/historia/ilhas/relevo_das_ilhas.gd")
const BauTesouros := preload("res://src/inventario/bau_de_tesouros.gd")
const SISTEMA := "baus_da_ilha"
const ALCANCE := 3.2
const QUANTOS_DE_MOEDAS := 12
const MOEDAS := Vector2i(15, 50)
const VOLTA_EM := 300              # s para um baú de moedas encher de novo
const SEMENTE := 1812
const FOLGA_DA_BORDA := 12.0       # m para dentro da placa

# TODO(dono): o que há em cada baú de equipamento. Cada linha é um baú: {"nome", "itens": {id do inventário: quantidade}} ou {"nome", "espada": id de
# `ItensDoRemaster.ESPADAS`}. Hoje são 4 armas e as 4 peças de ferro; troque, acrescente ou tire linhas (mínimo pedido: 7).
const CONTEUDOS: Array[Dictionary] = [
	{"nome": "Facão de bordo", "espada": "facao_de_bordo"},
	{"nome": "Capacete de ferro", "itens": {"minecraft:iron_helmet": 1}},
	{"nome": "Mosquete com munição", "itens": {"arsenal:mosquete": 1, "arsenal:polvora": 12, "arsenal:bala": 12}},
	{"nome": "Peitoral de ferro", "itens": {"minecraft:iron_chestplate": 1}},
	{"nome": "Espada de ferro", "itens": {"minecraft:iron_sword": 1}},
	{"nome": "Calças de ferro", "itens": {"minecraft:iron_leggings": 1}},
	{"nome": "Machado de ferro", "itens": {"minecraft:iron_axe": 1}},
	{"nome": "Botas de ferro", "itens": {"minecraft:iron_boots": 1}},
]

var progressao: ProgressaoDoPersonagem
var hud: Node
var jogador_de: Callable
var caixa := Rect2()               # a placa da ilha
var mapa: Dictionary = {}
var rng := RandomNumberGenerator.new()
## {"chave": String, "conteudo": int (-1 = moedas), "no": Node3D}
var baus: Array[Dictionary] = []
var _tempo := 0.0


func ligar(prog: ProgressaoDoPersonagem, a_hud: Node, jogador: Callable, a_caixa: Rect2, o_mapa: Dictionary) -> void:
	progressao = prog
	hud = a_hud
	jogador_de = jogador
	caixa = a_caixa
	mapa = o_mapa
	rng.randomize()
	if hud != null and hud.has_method("ligar_interagivel"):
		hud.ligar_interagivel(self)


## Sorteia os lugares. Sem o chão pronto no mundo físico não faz nada: o `_process` tenta de novo a cada segundo. Os baús de equipamento vêm primeiro,
## para ficarem com os lugares mais afastados.
func espalhar() -> void:
	if not is_inside_tree() or not baus.is_empty() or caixa.size == Vector2.ZERO:
		return
	var total := CONTEUDOS.size() + QUANTOS_DE_MOEDAS
	var lugares := _lugares(total)
	if lugares.size() < total:
		return
	for i in lugares.size():
		var de_moedas := i >= CONTEUDOS.size()
		var chave := "moedas_%d" % (i - CONTEUDOS.size()) if de_moedas else "equipamento_%d" % i
		var no := _criar_no(chave, lugares[i], de_moedas)
		baus.append({"chave": chave, "conteudo": -1 if de_moedas else i, "no": no})
	_atualizar_visiveis()


## Ponto mais distante dos já escolhidos entre muitos candidatos válidos: espalha sem precisar adivinhar uma distância mínima para o tamanho da ilha.
func _lugares(quantos: int) -> Array[Vector3]:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = SEMENTE
	var dentro := caixa.grow(-FOLGA_DA_BORDA)
	var construcoes: Array = Relevo._pegadas_das_construcoes(mapa)
	var candidatos: Array[Vector3] = []
	for i in 600:
		var p := _chao(Vector2(sorteio.randf_range(dentro.position.x, dentro.end.x), sorteio.randf_range(dentro.position.y, dentro.end.y)), construcoes)
		if p != Vector3.INF:
			candidatos.append(p)
	var escolhidos: Array[Vector3] = []
	while escolhidos.size() < quantos and not candidatos.is_empty():
		var melhor := 0
		var melhor_d := -1.0
		for i in candidatos.size():
			var d := INF
			for e in escolhidos:
				d = minf(d, e.distance_to(candidatos[i]))
			if d > melhor_d:
				melhor_d = d
				melhor = i
		escolhidos.append(candidatos.pop_at(melhor))
	return escolhidos


## Chão de TERRENO firme e seco em (x, z), com espaço para o baú; `Vector3.INF` se não houver.
func _chao(q: Vector2, construcoes: Array) -> Vector3:
	var espaco := get_world_3d().direct_space_state
	var h := espaco.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(q.x, 200.0, q.y), Vector3(q.x, -20.0, q.y), 1))
	if h.is_empty() or not (h["collider"] as Object).has_meta(RelevoEmBlocos.META):
		return Vector3.INF
	var p: Vector3 = h["position"]
	if p.y < 1.0 or (h["normal"] as Vector3).y < 0.9:
		return Vector3.INF
	for c: Array in construcoes:
		if (c[2] as AABB).grow(1.0).has_point((c[1] as Transform3D) * p):
			return Vector3.INF
	var forma := BoxShape3D.new()
	forma.size = Vector3(1.6, 1.4, 1.6)
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = forma
	consulta.transform = Transform3D(Basis(), p + Vector3.UP * 1.0)
	consulta.collision_mask = 1
	return p if espaco.intersect_shape(consulta, 1).is_empty() else Vector3.INF


func _criar_no(chave: String, pos: Vector3, de_moedas: bool) -> Node3D:
	var no := Node3D.new()
	no.name = "BauDaIlha_" + chave
	add_child(no)
	no.global_position = pos
	no.rotation.y = rng.randf() * TAU
	var cor := Color(1.0, 0.82, 0.25) if de_moedas else Color(0.45, 0.75, 1.0)
	var modelo := BauTesouros.modelo()
	if modelo != null:
		modelo.scale = Vector3.ONE * (0.9 if de_moedas else 1.15)
		no.add_child(modelo)
	var rotulo := Label3D.new()
	rotulo.text = "MOEDAS" if de_moedas else "EQUIPAMENTO"
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.modulate = cor
	rotulo.outline_size = 10
	rotulo.pixel_size = 0.007
	rotulo.font_size = 36
	rotulo.visibility_range_end = 45.0
	no.add_child(rotulo)
	rotulo.position = Vector3(0, 1.6, 0)
	return no


# ------------------------------------------------------------------ estado (save)
func _estado() -> Dictionary:
	var d: Dictionary = progressao.dados_de(SISTEMA).duplicate(true)
	if not d.has("abertos"):
		d["abertos"] = []
	if not d.has("volta"):
		d["volta"] = {}
	return d


func cheio(b: Dictionary, estado: Dictionary = {}) -> bool:
	if progressao == null:
		return false
	var d := estado if not estado.is_empty() else _estado()
	if int(b["conteudo"]) >= 0:
		return not (d["abertos"] as Array).has(b["chave"])
	return Time.get_unix_time_from_system() >= float((d["volta"] as Dictionary).get(b["chave"], 0.0))


func _atualizar_visiveis() -> void:
	if progressao == null:
		return
	var d := _estado()
	for b in baus:
		(b["no"] as Node3D).visible = cheio(b, d)


func _process(delta: float) -> void:
	_tempo += delta
	if _tempo >= 1.0:
		_tempo = 0.0
		if baus.is_empty():
			espalhar()
		_atualizar_visiveis()


# ------------------------------------------------------------------ abrir
func ao_alcance() -> Dictionary:
	var j: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	if j == null or progressao == null:
		return {}
	for b in baus:
		var no: Node3D = b["no"]
		if no.visible and no.global_position.distance_to(j.global_position) < ALCANCE and cheio(b):
			return b
	return {}


func dica() -> String:
	var b := ao_alcance()
	if b.is_empty():
		return ""
	return "E — abrir o baú de moedas" if int(b["conteudo"]) < 0 else "E — abrir o baú de equipamento"


func interagir() -> bool:
	var b := ao_alcance()
	return false if b.is_empty() else abrir(b)


func abrir(b: Dictionary) -> bool:
	if not cheio(b):
		return false
	var d := _estado()
	var aviso := ""
	if int(b["conteudo"]) < 0:
		var moedas := rng.randi_range(MOEDAS.x, MOEDAS.y)
		(d["volta"] as Dictionary)[b["chave"]] = Time.get_unix_time_from_system() + VOLTA_EM
		progressao.ganhar_ouro(moedas)
		aviso = "+%d moedas" % moedas
	else:
		var c: Dictionary = CONTEUDOS[int(b["conteudo"])]
		if c.has("espada"):
			if not progressao.espadas_compradas.has(c["espada"]):
				progressao.espadas_compradas.append(c["espada"])
			if not progressao.equipamentos.has("espada"):
				progressao.espada_modelo = str(c["espada"])          # primeira espada: a da mão é esta
			progressao.equipamentos["espada"] = true
		else:
			for id: String in c["itens"]:
				if not progressao.inventario.pode_receber(id):
					_avisar("Libere espaço na mochila para pegar o que há no baú.")
					return false
			for id: String in c["itens"]:
				progressao.dar_item_do_mod(id, int(c["itens"][id]))
		(d["abertos"] as Array).append(b["chave"])
		aviso = "Encontrado: %s" % c["nome"]
	progressao.gravar_dados(SISTEMA, d)
	_atualizar_visiveis()
	_avisar(aviso)
	return true


func _avisar(texto: String) -> void:
	if hud != null and hud.has_method("avisar"):
		hud.avisar(texto)
