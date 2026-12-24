class_name NpcsDoCais
extends RefCounted
# ============================================================================
#  TRIO DO CAIS (16/12/2026, pedido do dono): em TODO cais de TODA ilha ficam o Barba Negra, o vendedor de barcos e o recrutador (100 moedas por recruta).
#
#  Por que em código e não como peças no JSON: são ~22 ilhas, 17 delas geradas (`tools/mapa_ilha/gerar_ilha_*.gd`); regerar uma ilha apaga o que se editou nela. Aqui a regra mora
#  num lugar só e vale para a ilha nova também. Cada ilha é ligada sozinha pelo streaming (`NpcsDaIlha.ligar_no_mapa`), então a cópia nasce e some com a ilha.
#
#  GEOMETRIA (medida nos 17 anexos + East Blue/Dawn/Shells/Arlong): o píer (`<prefixo>_pier`, `dock_long`) é o eixo da estrada do cais. O sentido "terra adentro" é o do centro
#  das demais peças da ilha (não se confia no giro do píer: o East Blue e a Arlong giram -90° e os outros 180° com o mar em lados opostos). A fileira fica `DISTANCIA` m adiante do
#  centro do píer — na zona plana do cais, depois da praia (24 m) — ao lado da estrada, de frente para o mar, como os moradores do cais que o gerador já põe.
#
#  O QUE A CÓPIA É: só a loja. Sem `missao` (o baú do Barba Negra e a Alvida do vendedor continuam nos originais), e com faixa maior de assentamento no chão porque a altura de
#  nascimento é ESTIMADA do topo do píer (o chão real só existe quando o relevo em seções chega perto da câmera).
#
#  Quem já está perto (o vendedor do Dawn, os da cidade inicial) não é duplicado; o lugar dele na fileira fica vago.
#  GATILHO: se o custo de 3 NPCs por ilha aparecer na medição (`Cronometro` NpcDaIlha.process), criar só quando o jogador chegar perto do cais.
# ============================================================================

const TIPOS: Array[String] = ["npc_vendedor_barcos", "npc_barba_negra", "npc_recrutador", "npc_armeiro", "npc_dio"]      # armeiro em toda ilha: 19/12/2026; Dio: 23/12/2026
const DISTANCIA := 40.0           # m do centro do píer até a fileira (terra adentro)
const LATERAL := 5.5              # m da estrada (eixo do píer) até o 1º; a estrada tem 3 m de meia-largura
const PASSO := 3.4                # m entre dois NPCs (o Barba Negra, de 2,25 m, não bate no vizinho)
const JA_TEM := 45.0              # m: um NPC do mesmo tipo mais perto que isto dispensa a cópia
const TOLERANCIA := 3.0           # m: faixa de `assentar_no_chao` das cópias
const FOLGA_DO_CORPO := 1.5       # m de folga entre o NPC e a parede de uma construção
## Deslocamentos tentados em torno de `DISTANCIA` quando a fileira cairia dentro de uma construção (a arena da Amazon Lily começa a 40 m do píer).
const CANDIDATOS: Array[float] = [0.0, -2.0, -4.0, 4.0, 8.0, 12.0, 16.0]
## Píeres cuja orla fica além dos 40 m (medido por grade de raios no mapa real, 16/12/2026): `wp_` tem terra a partir de ~46 m e `lgd_` de ~57 m do píer; antes disso só há fundo de mar (−1,0).
## GATILHO: ilha nova que falhar "todo o trio tem chão" em `test_npcs_do_cais_no_mapa` ganha uma linha aqui (a orla não está nas peças, só no relevo).
const DISTANCIA_DO_PIER := {"wp_pier": 58.0, "lgd_pier": 68.0, "bt_pier": 24.0}      # bt_: o navio é a ilha; 24 m cai na plataforma lateral, a ~20 m de Zeff e Sanji (a 40 m ficava no fundo do casco)
## Peças com colisão que SÃO o chão da ilha, não parede: o navio do Baratie (a caixa de 72×80 m cobre o convés e a plataforma lateral onde a fileira fica).
const CHAO_CAMINHAVEL: Array[String] = ["bt_navio"]
const FOLGA_DO_PE := 0.2          # m acima do topo do píer em que o NPC nasce (o chão real fica 0,05–0,3 acima)
## Cais que não são `<prefixo>_pier` de ilha gerada: id da peça → sentido terra adentro (vetor no plano) e distância do centro da peça até a fileira.
const CAIS_MANUAIS := {
	# Ilha dos Macacos: o cais sai para o oeste; a vila fica a leste. `y`: a peça é uma cabana alta (topo 4,55); o chão medido na fileira é 1,32 (estimar pelo topo errava 3,2 m, acima da tolerância).
	"macacos_vila_cais": {"terra": Vector2(1, 0), "distancia": 36.0, "y": 1.5},
	"dock_wide_1": {"terra": Vector2(-1, 0), "distancia": 21.0},        # Cidade inicial: o porto do vendedor (248, 40); o mar fica a leste
}


## Os pontos das cópias de cada cais da ilha: [{tipo, pos, yaw, cais}] (dados puros, testável sem cena).
static func pontos(pecas: Array, existentes: Array = []) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	for p: Dictionary in pecas:
		var id := str(p.get("id", ""))
		var modelo := str(p.get("modelo", ""))
		var terra := Vector2.ZERO
		var dist := DISTANCIA
		var y_fixo := NAN
		if id.ends_with("_pier") and modelo == "dock_long":
			terra = _terra_adentro(p, pecas)
			dist = float(DISTANCIA_DO_PIER.get(id, DISTANCIA))
		elif CAIS_MANUAIS.has(id):
			terra = CAIS_MANUAIS[id]["terra"]
			dist = float(CAIS_MANUAIS[id]["distancia"])
			y_fixo = float(CAIS_MANUAIS[id].get("y", NAN))
		if terra == Vector2.ZERO:
			continue
		var pos: Vector3 = p["posicao"]
		var tam: Vector3 = p["tamanho"]
		var y := pos.y + tam.y * 0.5 + FOLGA_DO_PE if is_nan(y_fixo) else y_fixo
		var lado := Vector2(-terra.y, terra.x)
		var yaw := rad_to_deg(atan2(terra.x, terra.y))      # de frente para o mar: a frente do NPC é −Z local; o mar é −terra
		var d := _distancia_livre(pecas, p, Vector2(pos.x, pos.z), terra, lado, dist)
		for k in TIPOS.size():
			var o := Vector2(pos.x, pos.z) + terra * d + lado * (LATERAL + PASSO * k)
			var ponto := Vector3(o.x, y, o.y)
			if _ja_tem(existentes, TIPOS[k], ponto):
				continue
			saida.append({"tipo": TIPOS[k], "pos": ponto, "yaw": yaw, "cais": id})
	return saida


## Sentido terra adentro de um píer gerado: o eixo comprido da pegada (X ou Z do mundo), com o sinal virado para o centro das outras peças da ilha.
static func _terra_adentro(pier: Dictionary, pecas: Array) -> Vector2:
	var giro := deg_to_rad(float((pier["rotacao_graus"] as Vector3).y))
	var t: Vector3 = pier["tamanho"]
	var ext_x := absf(cos(giro)) * t.x + absf(sin(giro)) * t.z
	var ext_z := absf(sin(giro)) * t.x + absf(cos(giro)) * t.z
	var eixo := Vector2(1, 0) if ext_x > ext_z else Vector2(0, 1)
	var soma := Vector2.ZERO
	var n := 0
	for q: Dictionary in pecas:
		if q == pier or str(q.get("tipo", "")) != "modelo":
			continue
		var c: Vector3 = q["posicao"]
		soma += Vector2(c.x, c.z)
		n += 1
	if n == 0:
		return -eixo
	var centro := soma / float(n)
	var o: Vector3 = pier["posicao"]
	return eixo if (centro - Vector2(o.x, o.z)).dot(eixo) >= 0.0 else -eixo


## A 1ª distância (da base para dentro e para fora) em que os 3 lugares da fileira ficam livres de construção; sem nenhuma livre, a base.
static func _distancia_livre(pecas: Array, pier: Dictionary, origem: Vector2, terra: Vector2, lado: Vector2, base: float) -> float:
	for delta: float in CANDIDATOS:
		var d := base + delta
		var livre := true
		for k in TIPOS.size():
			var o := origem + terra * d + lado * (LATERAL + PASSO * k)
			if _bate_em_construcao(pecas, pier, o):
				livre = false
				break
		if livre:
			return d
	return base


## O ponto (x, z) cai na pegada (girada) de alguma construção com colisão (menos o píer, o terreno e as áreas), com folga de um corpo?
static func _bate_em_construcao(pecas: Array, pier: Dictionary, o: Vector2) -> bool:
	for q: Dictionary in pecas:
		if q == pier or str(q.get("tipo", "")) != "modelo" or not bool(q.get("colisao", false)) or str(q["id"]).ends_with("_pier") or CHAO_CAMINHAVEL.has(str(q["id"])):
			continue
		var c: Vector3 = q["posicao"]
		var t: Vector3 = q["tamanho"]
		var g := deg_to_rad(float((q["rotacao_graus"] as Vector3).y))
		var local := (o - Vector2(c.x, c.z)).rotated(g)
		if absf(local.x) < t.x * 0.5 + FOLGA_DO_CORPO and absf(local.y) < t.z * 0.5 + FOLGA_DO_CORPO:
			return true
	return false


static func _ja_tem(existentes: Array, tipo: String, ponto: Vector3) -> bool:
	for e: Dictionary in existentes:
		if str(e["tipo"]) == tipo and (e["pos"] as Vector3).distance_to(ponto) < JA_TEM:
			return true
	return false


## CHEF EM TODA VILA (18/12/2026, pedido do dono): um por agrupamento de casas, num ponto livre perto do meio dele. Vila = o mesmo critério que
## afasta os piratas (`casas_de_vila`: três casas ou mais juntas; acampamento não conta).
const RAIO_DO_AGRUPAMENTO := 60.0


static func pontos_das_vilas(mapa: Dictionary) -> Array[Dictionary]:
	var casas: PackedVector2Array = preload("res://src/historia/east_blue/spawn_natural_mine_piece.gd").casas_de_vila(mapa, {})
	var grupos: Array = []
	for c in casas:
		var achou := false
		for g: Array in grupos:
			if g[0].distance_to(c) <= RAIO_DO_AGRUPAMENTO:
				g.append(c)
				achou = true
				break
		if not achou:
			grupos.append([c])
	var pecas: Array = mapa.get("pecas", [])
	var saida: Array[Dictionary] = []
	for g: Array in grupos:
		var meio := Vector2.ZERO
		for c: Vector2 in g:
			meio += c
		meio /= g.size()
		var ponto := Vector2.INF
		for anel in 8:
			for k in 12:
				var o := meio + Vector2.from_angle(TAU * k / 12.0) * (anel * 3.0)
				if not _bate_em_construcao(pecas, {}, o):
					ponto = o
					break
			if ponto != Vector2.INF:
				break
		if ponto == Vector2.INF:
			continue
		var base := 1.0                    # altura estimada: o pé da casa mais próxima; `assentar_no_chao` corrige
		var menor := INF
		for p: Dictionary in pecas:
			if not (p.has("posicao") and p.has("tamanho") and "casa" in str(p.get("modelo", "")).to_lower()):
				continue
			var d := Vector2((p["posicao"] as Vector3).x, (p["posicao"] as Vector3).z).distance_to(ponto)
			if d < menor:
				menor = d
				base = (p["posicao"] as Vector3).y - (p["tamanho"] as Vector3).y * 0.5
		saida.append({"pos": Vector3(ponto.x, base + FOLGA_DO_PE, ponto.y), "casas": g.size()})
	return saida


static func colocar_chefs(raiz: Node3D, mapa: Dictionary, bib: BibliotecaDeModelos, controlador: NpcsDaIlha) -> void:
	var existentes: Array = []
	for n: NpcDaIlha in controlador.npcs:
		if is_instance_valid(n) and n.tipo == "npc_comida":
			existentes.append({"tipo": n.tipo, "pos": n.position})
	var i := 0
	var lugares := pontos_das_vilas(mapa)
	if lugares.is_empty() and existentes.is_empty():
		var cais := pontos(mapa.get("pecas", []))          # ilha sem vila de casas (Macacos, Arlong…): o chef fica ao lado da fileira do cais
		if not cais.is_empty():
			var a: Vector3 = cais[0]["pos"]
			var b: Vector3 = cais[cais.size() - 1]["pos"]
			var passo := (b - a) / float(maxi(cais.size() - 1, 1))
			lugares = [{"pos": b + (passo if passo.length() > 0.5 else Vector3(PASSO, 0, 0)), "casas": 0}]
	for d: Dictionary in lugares:
		if _ja_tem(existentes, "npc_comida", d["pos"]):
			continue
		var npc := NpcDaIlha.new()
		npc.name = "ChefDaVila_%d_%d_%d" % [i, roundi((d["pos"] as Vector3).x), roundi((d["pos"] as Vector3).z)]
		i += 1
		npc.tipo = "npc_comida"
		npc.biblioteca = bib
		npc.sem_missao = true
		npc.tolerancia_do_chao = TOLERANCIA
		npc.position = d["pos"]
		raiz.add_child(npc)
		controlador.npcs.append(npc)


## Cria as cópias na ilha `raiz`. `controlador` guarda a lista dos NPCs (E, bússola, poda).
static func colocar(raiz: Node3D, mapa: Dictionary, bib: BibliotecaDeModelos, controlador: NpcsDaIlha) -> void:
	var existentes: Array = []
	for n: NpcDaIlha in controlador.npcs:
		if is_instance_valid(n) and TIPOS.has(n.tipo):
			existentes.append({"tipo": n.tipo, "pos": n.position})
	for d: Dictionary in pontos(mapa.get("pecas", []), existentes):
		var npc := NpcDaIlha.new()
		npc.name = "Cais_%s_%s" % [str(d["cais"]), str(d["tipo"])]
		npc.tipo = str(d["tipo"])
		npc.biblioteca = bib
		npc.sem_missao = true
		npc.tolerancia_do_chao = TOLERANCIA
		npc.position = d["pos"]
		npc.rotation.y = deg_to_rad(float(d["yaw"]))
		raiz.add_child(npc)
		controlador.npcs.append(npc)
