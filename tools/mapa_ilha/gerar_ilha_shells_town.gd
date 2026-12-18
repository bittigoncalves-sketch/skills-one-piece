extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  SHELLS TOWN — a 4ª ilha da jornada do Luffy (04/12/2026, docs/SHELLS_TOWN_PLANO.md). Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_shells_town.gd [-- --saida=<caminho>]
#
#  Escolha do dono (04/12/2026): a 4ª é Shells Town, na ordem do mangá (cap. 2–7, arco do Capitão Morgan), com placa de 512 m e arte
#  como na Dawn (Codex faz as folhas; até lá, modelos da loja PROVISÓRIOS). Fica no lugar da ilha "Base da Marinha 153" do Mine Piece
#  (3000, −800) e mantém o id `ilha_marinha_153` (a bússola da partida da Dawn aponta para cá, `Ilhas.QUARTA`).
#
#  FASE A: relevo, porto ao sul, a vila (praça com o restaurante da mãe da Rika, mercado, casas, fazenda), a estrada que sobe ao PLATÔ
#  da Base da Marinha ao norte (muro com portão, o quartel `st_quartel_153` (folha S1 do Codex), o pátio de execução do Zoro) e um navio da
#  Marinha ancorado. As missões, os NPCs do arco (Rika, Coby, Zoro, Helmeppo, Morgan) e a estátua ficam para a fase B.
#
#  Troca as peças `st_` e a `baseplate_marinha_153`; apaga a ilha `ilha_marinha_153` do Mine Piece (`mpi_ilha_marinha_153*`) e a decoração
#  dela (`deco_marinha_153*`) — rode depois `decorar_ilhas.gd --so=marinha_153` para a vegetação nova.
#  Ordem de regeração: gerar_ilha_shells_town → decorar_ilhas --so=marinha_153.
# ============================================================================

const ANTIGA := ["mpi_ilha_marinha_153", "deco_marinha_153"]
## Platô da Base da Marinha (local): retângulo [centro, meia extensão], altura, e a rampa (m) para fora dele.
const PLATO := [Vector2(0, -112), Vector2(72, 62)]
const ALTURA_DO_PLATO := 6.0
const RAMPA_DO_PLATO := 24.0
## Muro da base: retângulo dentro do platô, portão no meio do lado sul (onde a estrada entra).
const MURO_CENTRO := Vector2(0, -116)
const MURO_MEIA := Vector2(62, 54)
const MURO := "stone_wall_towers"
const PORTAO := "castle_gate"
const SEGMENTO := 15.5
## Navio da Marinha ancorado a leste do píer (cenário: grupo `_ancorados`, `perfil_barco.gd`). Valores de origem e convés tirados do
## galeão naval do remaster (17/12/2026, substitui o do mod): origem y −3,85 (mesma linha d'água de antes), convés +9,40.
const NAVIO := "galeao_naval"
const NAVIO_ORIGEM_Y := -3.85
const NAVIO_CONVES_Y := 9.4
const NAVIO_TRIPULANTES := [Vector2(1.8, -3.0), Vector2(1.8, 3.0), Vector2(-1.8, -3.0), Vector2(-1.8, 3.0)]


func _configurar() -> void:
	nome = "SHELLS_TOWN"
	prefixo = "st_"
	base_id = "baseplate_marinha_153"
	grupo = "ilha_marinha_153"
	semente = 1153
	centro = Vector2(3000, -800)
	meia = 256.0
	recorte = 50.0
	prefixos_chao_externo = ["dawn_", "vila_", "st_"]
	# Sul (+z) = porto e vila; norte (−z) = Base da Marinha e a serra atrás dela.
	costas_fixas = [[Vector2(20, 240), 70.0], [Vector2(-256, 0), 60.0]]
	morros = [
		[Vector2(0, -228), 120.0, 12.0], [Vector2(-175, -70), 75.0, 9.0], [Vector2(178, -55), 80.0, 10.0],   # serra e morros de mata
		[Vector2(-150, 175), 40.0, 3.0], [Vector2(165, 180), 35.0, 3.0],                                      # colinas da vila
	]
	morros_de_mata = 3
	hub = "praca"
	zona_do_cais = "cais"
	zonas = {
		# Praça: o restaurante da mãe da Rika (provisório: a estalagem da vila) e um sobrado no lado norte; os ramais saem pelo sul.
		"praca": {"centro": Vector2(0, 150), "raio": 30.0,
			"construcoes": [["st_restaurante", 0.0, Vector2(-22, -14), 90.0], ["vila_casa_sobrado", 0.0, Vector2(22, -12), -90.0],
				["vila_poco", 0.0, Vector2(12, 4), 0.0]],
			"personagens": [["npc_rika", 1], ["npc_mae_da_rika", 1]]},           # fase B: a Rika e a mãe (dona do restaurante)
		# BAR (09/12/2026): onde a Marinha prende o Zoro (cutscene). Oeste da rua, perto da praça; a porta olha para a rua (leste).
		"bar": {"centro": Vector2(-34, 108), "raio": 14.0,
			"construcoes": [["st_bar", 0.0, Vector2(0, 0), 90.0]],
			"personagens": []},
		"mercado": {"centro": Vector2(-70, 140), "raio": 24.0,
			"construcoes": [["village_market", 15.0, Vector2(0, -12), 0.0], ["vila_barraca", 4.0, Vector2(-14, 8), 90.0],
				["vila_barraca", 4.0, Vector2(14, -2), -90.0]],
			# as lojas que a ilha antiga do Mine Piece tinha (ferreiro, comida, frutas) passam para o mercado da vila
			"personagens": [["npc_ferreiro", 1], ["npc_comida", 1], ["npc_vendedor_frutas", 1]]},
		"casas_leste": {"centro": Vector2(70, 150), "raio": 26.0,
			"construcoes": [["vila_casa_media", 11.0, Vector2(-10, -12), 0.0], ["vila_casa_pequena", 8.0, Vector2(12, -12), 0.0],
				["vila_casa_pequena", 8.0, Vector2(-12, 13), 180.0], ["vila_casa_media", 11.0, Vector2(12, 13), 180.0]],
			"personagens": []},
		"casas_norte": {"centro": Vector2(45, 70), "raio": 22.0,
			"construcoes": [["vila_casa_media", 11.0, Vector2(-8, -8), 0.0], ["vila_casa_pequena", 8.0, Vector2(10, -8), 0.0],
				["vila_casa_sobrado", 0.0, Vector2(0, 11), 180.0]],
			"personagens": []},
		"casas_oeste": {"centro": Vector2(-50, 75), "raio": 22.0,
			"construcoes": [["vila_casa_pequena", 8.0, Vector2(-8, -10), 0.0], ["vila_casa_media", 11.0, Vector2(10, -10), 0.0],
				["vila_casa_sobrado", 0.0, Vector2(0, 11), 180.0]],
			"personagens": []},
		"fazenda": {"centro": Vector2(140, 100), "raio": 24.0, "solo": SOLO_AUTO,
			"construcoes": [["windmill", 9.0, Vector2(-12, -10), 30.0], ["storage_house", 10.0, Vector2(12, 6), -90.0]],
			"personagens": []},
		"cais": {"centro": Vector2(20, 222), "raio": 15.0,
			"construcoes": [["storage_house", 10.0, Vector2(13, -6), 0.0], ["vila_barraca", 4.0, Vector2(-10, -2), 90.0]],
			"personagens": [["npc_coby", 1]]},                                     # fase B: o Coby desce do barco com o jogador
		# A Base da Marinha 153 (quartel voxel da folha S1) no platô; o pátio de execução a oeste, dentro do muro.
		"base_marinha": {"centro": Vector2(0, -112), "raio": 48.0, "solo": SOLO_CALCADA,
			"construcoes": [["st_quartel_153", 0.0, Vector2(0, -6), 0.0]],          # folha S1 do Codex (05/12/2026); antes o mpe_branch_153rd do mod
			"personagens": []},
		"patio": {"centro": Vector2(-48, -88), "raio": 10.0, "solo": SOLO_TERRA,
			"construcoes": [],
			"personagens": []},
	}
	caminhos = [
		# espinha: píer → cais → praça (entre o restaurante e o sobrado) → rua norte → rampa do platô → portão → frente do quartel
		[Vector2(20, meia), Vector2(20, 222), Vector2(14, 200), Vector2(4, 178), Vector2(0, 160), Vector2(0, 130), Vector2(-2, 100),
			Vector2(0, 72), Vector2(0, 40), Vector2(0, 0), Vector2(0, -40), Vector2(0, MURO_CENTRO.y + MURO_MEIA.y), Vector2(0, -79)],
		[Vector2(-2, 106), Vector2(-14, 108), Vector2(-24, 108)],                           # rua → porta do bar (09/12/2026)
		[Vector2(0, 158), Vector2(-25, 158), Vector2(-48, 156), Vector2(-62, 145), Vector2(-70, 141)],   # praça (lado sul) → mercado (por fora da barraca)
		[Vector2(0, 158), Vector2(30, 160), Vector2(55, 152), Vector2(70, 150)],           # praça (lado sul) → casas do leste
		[Vector2(70, 150), Vector2(100, 150), Vector2(122, 126), Vector2(134, 110)],       # casas → fazenda
		[Vector2(0, 72), Vector2(25, 71), Vector2(45, 71)],                                # rua → casas do norte
		[Vector2(0, 76), Vector2(-25, 76), Vector2(-50, 75)],                              # rua → casas do oeste
		[Vector2(-250, 0), Vector2(-180, 10), Vector2(-100, 25), Vector2(-40, 36), Vector2(0, 40)],   # chegada oeste → rua
		[Vector2(0, -70), Vector2(-25, -73), Vector2(-44, -82)],                           # dentro do muro: portão → pátio de execução
	]
	# Fauna (animais quadrados da Dawn, já na loja): bichos da vila e do cais; caça leve nos morros.
	areas_de_animais = [
		["cachorro", Vector2(40, 150), Vector2(80, 40), 2], ["gato", Vector2(-30, 150), Vector2(60, 30), 2],
		["galinha", Vector2(140, 112), Vector2(24, 20), 4], ["vaca", Vector2(150, 95), Vector2(30, 30), 2],
		["gaivota", Vector2(20, 225), Vector2(40, 30), 3], ["caranguejo", Vector2(-40, 232), Vector2(40, 16), 3],
		["coelho", Vector2(-150, 40), Vector2(50, 40), 3], ["cervo", Vector2(170, -40), Vector2(50, 40), 3],
		["javali", Vector2(-170, -60), Vector2(50, 40), 2],
	]


func _remover_peca(id: String) -> bool:
	return ANTIGA.any(func(x: String) -> bool: return id == x or id.begins_with(x + "_"))


func _remover_grupo(id: String) -> bool:
	return _remover_peca(id)


## Fora do retângulo do platô (m); 0 dentro.
func _fora_do_plato(l: Vector2) -> float:
	var d := ((l - PLATO[0]).abs() - (PLATO[1] as Vector2))
	return Vector2(maxf(d.x, 0.0), maxf(d.y, 0.0)).length()


func _altura_extra(l: Vector2) -> float:
	return ALTURA_DO_PLATO * (1.0 - smoothstep(0.0, RAMPA_DO_PLATO, _fora_do_plato(l)))


func _dentro_do_muro(l: Vector2) -> bool:
	var d := (l - MURO_CENTRO).abs()
	return d.x < MURO_MEIA.x and d.y < MURO_MEIA.y


func _solo_da_estrada(l: Vector2) -> int:
	return SOLO_CALCADA if _dentro_do_muro(l) else SOLO_ESTRADA


func _solo_especial(l: Vector2) -> int:
	return SOLO_CALCADA if _dentro_do_muro(l) else -1


func _modelos_proprios() -> Array:
	return [MURO, PORTAO, NAVIO, "mp_marine"]


func _grupos_proprios() -> Array:
	return ["base", "ancorados"]


func _pecas_proprias(bib: BibliotecaDeModelos, _novas: Array[Dictionary]) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	lista.append_array(_muro(bib))
	lista.append_array(_navio(bib))
	return lista


## Muro da base em volta do quartel e do pátio; o portão no meio do lado sul.
func _muro(bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var lados := [   # [início, fim, giro]
		[MURO_CENTRO + Vector2(-MURO_MEIA.x, MURO_MEIA.y), MURO_CENTRO + Vector2(MURO_MEIA.x, MURO_MEIA.y), 0.0],      # sul
		[MURO_CENTRO + Vector2(-MURO_MEIA.x, -MURO_MEIA.y), MURO_CENTRO + Vector2(MURO_MEIA.x, -MURO_MEIA.y), 0.0],    # norte
		[MURO_CENTRO + Vector2(-MURO_MEIA.x, -MURO_MEIA.y), MURO_CENTRO + Vector2(-MURO_MEIA.x, MURO_MEIA.y), 90.0],   # oeste
		[MURO_CENTRO + Vector2(MURO_MEIA.x, -MURO_MEIA.y), MURO_CENTRO + Vector2(MURO_MEIA.x, MURO_MEIA.y), 90.0],     # leste
	]
	for k in lados.size():
		var a: Vector2 = lados[k][0]
		var b: Vector2 = lados[k][1]
		var n := maxi(1, roundi(a.distance_to(b) / SEGMENTO))
		if k == 0 and n % 2 == 0:
			n += 1                                    # número ímpar no sul: um segmento cai bem no meio, e ele é o portão
		var passo := a.distance_to(b) / n
		for s in n:
			var l := a.lerp(b, (s + 0.5) / n)
			var modelo := PORTAO if k == 0 and s == n / 2 else MURO
			lista.append(_modelo(bib, "%smuro_%d_%d" % [prefixo, k, s], modelo, prefixo + "base", l, passo, float(lados[k][2])))
	contagem["muro da base"] = lista.size()
	return lista


## O navio da Marinha ancorado (paralelo à costa sul, a leste do píer) com 4 marinheiros no convés.
func _navio(bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var t := bib.tamanho_padrao(NAVIO)
	var giro := 90.0
	var local := Vector2(80, meia + LARGURA_PRAIA + 20.0 + t.x * 0.5)
	var c: Vector3 = bib.info(NAVIO)["centro"]
	var origem := Vector3(centro.x + local.x, NAVIO_ORIGEM_Y, centro.y + local.y)
	var base := Basis(Vector3.UP, deg_to_rad(giro))
	var lista: Array[Dictionary] = [{"id": prefixo + "navio_marinha", "tipo": "modelo", "modelo": NAVIO, "grupo": prefixo + "ancorados",
		"posicao": origem + base * c, "rotacao_graus": Vector3(0, giro, 0), "tamanho": bib.info(NAVIO)["tamanho"], "cor": Color.WHITE,
		"material": "liso", "grade_celula": 4.0, "colisao": true}]
	var tm := bib.tamanho_padrao("mp_marine")
	for k in NAVIO_TRIPULANTES.size():
		var o: Vector2 = NAVIO_TRIPULANTES[k]
		var pe := origem + base * Vector3(o.x, NAVIO_CONVES_Y, o.y)
		lista.append({"id": "%snavio_marinha_tripulante_%d" % [prefixo, k], "tipo": "modelo", "modelo": "mp_marine",
			"grupo": prefixo + "personagens", "posicao": pe + Vector3(0, tm.y * 0.5 + 0.02, 0), "rotacao_graus": Vector3(0, giro, 0),
			"tamanho": tm, "cor": Color.WHITE, "material": "liso", "grade_celula": 4.0, "colisao": false})
	contagem["navio"] = lista.size()
	return lista
