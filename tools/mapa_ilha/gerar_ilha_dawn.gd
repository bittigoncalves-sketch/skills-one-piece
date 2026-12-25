extends SceneTree
# ============================================================================
#  DAWN ISLAND — a 3ª ilha do Modo História, início da jornada do Luffy (03/12/2026). Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_dawn.gd [-- --saida=<caminho>]
#
#  Pedido do dono (03/12/2026): refazer a 3ª ilha (a Vila de Comércio de 02/12) como a Dawn Island completa do mangá
#  (cap. 1 e 582–588): Vila Foosha ao sul, Monte Colubo no centro, Floresta do Meio, Gray Terminal e o muro do Reino de Goa
#  ao norte. Pesquisa, decisões e fases em docs/DAWN_ISLAND_PLANO.md. Placa 512 × 512 m em (2250, 0); o id continua
#  `Ilhas.COMERCIO` (`ilha_vila_comercio`) para não quebrar saves nem o desbloqueio pelas 5 missões dos Macacos.
#
#  FASE A: relevo da ilha inteira, Vila Foosha com as lojas que eram da Vila de Comércio, cais, trilhas e MARCADORES
#  das zonas das fases B/C (Dadan, casa na árvore, Gray Terminal, muro e Edge Town). As construções são modelos da loja
#  usados como PROVISÓRIOS — serão trocados pelos modelos próprios feitos das imagens do Codex
#  (art_src/references/dawn_island_codex/). A vegetação sai de `decorar_ilhas.gd` (estilo `baseplate_comercio`, por região).
#
#  Troca as peças `dw_` e `vc_` (a Vila de Comércio antiga) e a `baseplate_comercio`; apaga a ilha `ilha_vila_foosha`
#  do Mine Piece (decisão do dono: duplicava a Foosha) e a decoração dela. Guarda cópia do mapa; NÃO grava se o arquivo
#  mudou durante a execução. Sem chefes: o Buggy saiu (cânone: Orange Town, mais adiante na jornada).
# ============================================================================

const MAPA := "res://mapas/historia/baseplate.json"
const BACKUPS := "res://art_src/backups/mapa_historia"
const PREFIXO := "dw_"
const PREFIXOS_ANTIGOS := ["vc_"]
const BASE_ID := "baseplate_comercio"
const GRUPO := "ilha_vila_comercio"
## A Foosha do Mine Piece (removida): grupos e peças com estes prefixos saem do mapa.
const FOOSHA_MP := ["mpi_ilha_vila_foosha", "deco_vila_foosha", "baseplate_vila_foosha"]
const SEMENTE := 1997                    # ano do cap. 1
const CENTRO := Vector2(2250, 0)
const MEIA := 256.0
const BLOCO := 64.0
const CELULAS := 32
const PASSO := BLOCO / CELULAS
const BASE_DOS_BLOCOS := -1.5
const LARGURA_PRAIA := 24.0
const COSTA := 40.0
const LARGURA_TRILHA := 3.0             # MEIA largura da estrada (a estrada tem 6 m: o cavalo da Makino passa folgado)
## Estrada (03/12/2026, pedido do dono: "ligando as construções e atravessando a ilha"): terra batida no campo, CALÇADA de pedra dentro do muro de
## Goa. Solos novos de TerrenoDoMapa.SOLOS — os únicos que o mundo em blocos desenha diferente no topo (terra / pedregulho).
const SOLO_ESTRADA := 7
const SOLO_CALCADA := 8
const AMOSTRA_DA_ESTRADA := 2.0         # m entre pontos da curva
const SUAVIZAR_ESTRADA := 6             # pontos de cada lado na média da altura ao longo da estrada (±12 m)
const BORDA_DA_ESTRADA := 4.0           # m de transição do leito aplainado para o terreno ao lado
const BALDE := 16.0                     # célula da grade de busca dos segmentos
const PIER := "dock_long"
## Costa irregular: até quanto (m) o mar entra pela borda da placa, e o fundo dentro dela.
const RECORTE := 55.0
const FUNDO := -1.3
## Costas que ficam inteiras: a do cais (o píer precisa de chão firme até a borda), a do platô de Goa (Edge Town) e a
## do meio da borda OESTE — é o ponto de chegada de toda ilha (`ModoHistoria._ponto_de_chegada`: x mínimo + 6 m, z do centro).
const COSTAS_FIXAS := [[Vector2(-35, 240), 70.0], [Vector2(0, -245), 150.0], [Vector2(-256, 0), 60.0]]
## Floresta do Meio: mancha de mata entre o Colubo e o Gray Terminal (centro, raio).
const FLORESTA_DO_MEIO := [Vector2(-25, -118), 62.0]
const DECK := 0.6
## Sul (+z) = mar e Vila Foosha; norte (−z) = Goa. Coordenadas locais (centro da placa = (0, 0)).
## Monte Colubo: pico principal + dois contrafortes (centro, raio, altura). O teto do relevo é ~29 m.
const MORROS := [
	[Vector2(20, -20), 150.0, 22.0], [Vector2(-95, -45), 70.0, 8.0], [Vector2(115, -35), 60.0, 7.0],
	[Vector2(-130, 150), 40.0, 4.0], [Vector2(150, 190), 35.0, 3.5],      # colinas suaves da Foosha
]
## Platô do Reino de Goa ao norte do muro.
const MURO_Z := -196.0
const ALTURA_GOA := 4.0
const SOLO_AUTO := 0                    # automático: rocha no íngreme, grama no resto
const SOLO_TERRA := 2
const SOLO_AREIA := 3
const SOLO_ROCHA := 4
const SOLO_MATA := 5
const HUB := "praca"
## Zonas: centro, raio da área plana, construções [modelo, largura (m; 0 = tamanho natural), deslocamento, giro], personagens [modelo, quantidade],
## As `dawn_*` são as construções PRÓPRIAS (tools/blender/construcoes_dawn.py, das folhas do Codex); o resto ainda é provisório.
## e "solo" da área (terra por padrão). NPCs `npc_*` viram NPC vivo pelo comportamento (`NpcsDaIlha`).
const ZONAS := {
	# Vila Foosha — praça do moinho (marco do cap. 1), Partys Bar da Makino, casa do prefeito Woop Slap.
	"praca": {"centro": Vector2(0, 165), "raio": 34.0,
		"construcoes": [["dawn_moinho", 0.0, Vector2(0, -8), 0.0], ["dawn_partys_bar", 0.0, Vector2(-21, 12), 90.0],
			["dawn_casa_prefeito", 0.0, Vector2(22, 12), -90.0], ["vila_poco", 0.0, Vector2(10, 12), 0.0],
			["dawn_amarra_cavalo", 0.0, Vector2(-19, 22.5), 90.0]],          # amarradouro do cavalo da Makino, ao sul do bar
		"personagens": [["npc_woop_slap", 1], ["npc_garp", 1]]},           # o prefeito (bloco 1) e o Garp de visita (bloco 3), 04/12/2026
	"mercado": {"centro": Vector2(-75, 150), "raio": 24.0,
		"construcoes": [["village_market", 15.0, Vector2(0, -12), 0.0], ["vila_barraca", 4.0, Vector2(-14, 8), 90.0],
			["vila_barraca", 4.0, Vector2(14, 8), -90.0]],
		"personagens": [["npc_comida", 1], ["npc_vendedor_frutas", 1], ["npc_armeiro", 1], ["npc_ferreiro", 1]]},
	"casas": {"centro": Vector2(75, 160), "raio": 26.0,
		"construcoes": [["vila_casa_media", 11.0, Vector2(-10, -12), 0.0], ["vila_casa_pequena", 8.0, Vector2(12, -12), 0.0],
			["vila_casa_pequena", 8.0, Vector2(-12, 13), 180.0], ["vila_casa_media", 11.0, Vector2(12, 13), 180.0]],
		"personagens": []},
	"fazenda": {"centro": Vector2(120, 105), "raio": 24.0, "solo": SOLO_AUTO,
		"construcoes": [["windmill", 9.0, Vector2(-12, -10), 30.0], ["storage_house", 10.0, Vector2(10, 8), -90.0]],
		"personagens": []},
	"cais": {"centro": Vector2(-35, 225), "raio": 15.0,
		"construcoes": [["dawn_banca_gyoru", 0.0, Vector2(-8, -2), 90.0], ["storage_house", 10.0, Vector2(10, -6), 0.0]],
		"personagens": [["npc_pescador", 1], ["npc_vendedor_barcos", 1]]},
	# Monte Colubo (fase B): esconderijo da Dadan e a casa na árvore dos três irmãos.
	"dadan": {"centro": Vector2(-75, -25), "raio": 15.0,
		"construcoes": [["dawn_casa_dadan", 0.0, Vector2(0, -3), 0.0]],
		"personagens": [["npc_dogra", 1], ["npc_dadan", 1], ["npc_magra", 1]]},   # o bando da Dadan (bloco 1, 04/12/2026)
	"arvore": {"centro": Vector2(65, -75), "raio": 10.0,
		"construcoes": [["dawn_casa_arvore", 0.0, Vector2(0, 0), -30.0]],
		"personagens": []},
	# Gray Terminal (fase C): lixão fora do muro; barracos.
	"gray_terminal": {"centro": Vector2(0, -160), "raio": 42.0,
		"construcoes": [["shack", 7.0, Vector2(-28, -8), 20.0], ["shack", 6.0, Vector2(25, -14), -35.0],
			["shack", 7.0, Vector2(8, 20), 160.0], ["vila_barraca", 4.0, Vector2(-14, 22), 75.0],
			["naufragio_bote", 6.0, Vector2(30, 16), 120.0], ["cart", 2.0, Vector2(-6, -24), 10.0]],
		"personagens": []},
	# Edge Town (fase C): atrás do muro, no platô de Goa.
	"edge_town": {"centro": Vector2(0, -226), "raio": 22.0, "solo": SOLO_CALCADA,
		"construcoes": [["houses", 11.0, Vector2(-26, 0), 0.0], ["house_2", 7.0, Vector2(26, 0), 0.0],
			["fantasy_house", 7.0, Vector2(-8, -8), 0.0], ["fantasy_house", 7.0, Vector2(12, -8), 0.0]],
		"personagens": []},
}
## Estradas: pontos de controle (locais) de cada curva. A ESPINHA atravessa a ilha de sul a norte (píer → cais → praça → subida do Colubo
## → Dadan → Floresta do Meio → Gray Terminal → portão → Edge Town); os ramais ligam cada construção e a chegada oeste. A 1ª fica em 1º: o píer
## sai do seu primeiro ponto.
const CAMINHOS := [
	[Vector2(-35, MEIA), Vector2(-35, 225), Vector2(-33, 210), Vector2(-15, 195), Vector2(-6, 182), Vector2(-12, 166), Vector2(-18, 140),
		Vector2(-30, 110), Vector2(-60, 60), Vector2(-90, 20), Vector2(-91, -12), Vector2(-85, -45), Vector2(-60, -95), Vector2(-38, -130),
		Vector2(0, -160), Vector2(0, MURO_Z), Vector2(0, -226)],
		# espinha: sai do cais por fora do armazém, passa entre o Partys Bar e o poço, contorna o moinho e a casa da Dadan pelo oeste
	[Vector2(-12, 166), Vector2(-32, 154), Vector2(-55, 151), Vector2(-72, 151)],          # praça → mercado (entre a loja e as barracas)
	[Vector2(-12, 166), Vector2(14, 166), Vector2(45, 165), Vector2(75, 160)],             # praça → pátio das casas (entre o poço e o prefeito)
	[Vector2(75, 160), Vector2(100, 160), Vector2(112, 136), Vector2(120, 112)],           # casas → fazenda (por fora das casas)
	[Vector2(-85, -45), Vector2(-40, -58), Vector2(10, -62), Vector2(55, -70)],             # Dadan → casa na árvore (para ao pé da árvore)
	[Vector2(-250, 0), Vector2(-190, 8), Vector2(-135, 18), Vector2(-90, 20)],             # chegada oeste → espinha
]
## Montes de lixo do Gray Terminal: caixotes e barris espalhados (centro local, raio, quantidade).
const MONTES_DE_LIXO := [[Vector2(-18, -150), 9.0, 14], [Vector2(20, -168), 10.0, 16], [Vector2(-32, -172), 7.0, 10],
	[Vector2(34, -142), 7.0, 10], [Vector2(4, -138), 6.0, 8]]
const PECAS_DE_LIXO := ["crate", "barrel", "barrel_2"]
## Muro de Goa: segmentos de 16 m ao longo de x, com o portão no meio (x = 0).
const MURO := "stone_wall_towers"
const PORTAO := "castle_gate"
const SEGMENTO := 16.0

var pontos := int(2.0 * MEIA / PASSO) + 1
var H := PackedFloat32Array()
var S := PackedByteArray()
var D_trilha := PackedFloat32Array()
var ruido := FastNoiseLite.new()
var ruido_fino := FastNoiseLite.new()
var rng := RandomNumberGenerator.new()
var trilhas: Array = []                  # [[a: Vector2, b: Vector2], ...] segmentos locais (a curva de cada estrada, a cada 2 m)
var estradas: Array[PackedVector2Array] = []
var _baldes := {}                        # Vector2i → [índices em `trilhas`] (grade de busca)
var tamanho_y := 0.0
var blocos := {}
var _relevo_visivel: RelevoEmBlocos     # o relevo como o JOGO o desenha (meios blocos de 0,44 m); montado sob demanda
var contagem := {}


func _initialize() -> void:
	_executar.call_deferred()


func _executar() -> void:
	var saida := MAPA
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			saida = a.trim_prefix("--saida=")
	var original := FileAccess.get_file_as_string(MAPA)
	var lido := MapaArquivo.carregar(MAPA)
	if not lido["ok"]:
		push_error("mapa inválido: " + "; ".join(lido["erros"]))
		quit(1)
		return
	var bib := BibliotecaDeModelos.padrao()
	var faltam: Array = []
	var usados: Array = [PIER, MURO, PORTAO] + PECAS_DE_LIXO
	for z: Dictionary in ZONAS.values():
		for c in z["construcoes"]:
			usados.append(c[0])
		for p in z["personagens"]:
			usados.append(p[0])
	for id in usados:
		if not bib.tem(str(id)) and not faltam.has(id):
			faltam.append(id)
	if not faltam.is_empty():
		push_error("falta na loja: %s" % str(faltam))
		quit(1)
		return
	var mapa: Dictionary = lido["mapa"]
	var pecas: Array = []
	var trocadas := 0
	var foosha_mp := 0
	for p: Dictionary in mapa["pecas"]:
		var id := String(p["id"])
		if id.begins_with(PREFIXO) or id == BASE_ID or PREFIXOS_ANTIGOS.any(func(x: String) -> bool: return id.begins_with(x)):
			trocadas += 1
			continue
		if _da_foosha_mp(id) or _da_foosha_mp(String(p.get("grupo", ""))):
			foosha_mp += 1
			continue
		pecas.append(p)
	for p: Dictionary in pecas:
		if p["tipo"] != "terreno":
			continue
		var t: Vector3 = p["tamanho"]
		if tamanho_y == 0.0:
			tamanho_y = t.y
		if not is_equal_approx(t.y, tamanho_y) or not is_equal_approx(p["posicao"].y - t.y * 0.5, BASE_DOS_BLOCOS):
			push_error("blocos de terreno com fundo/altura diferentes (%s)" % p["id"])
			quit(1)
			return
	if tamanho_y == 0.0:
		push_error("o mapa não tem relevo: gere a ilha inicial antes")
		quit(1)
		return

	var t0 := Time.get_ticks_msec()
	_preparar()
	_relevo()
	var novas: Array[Dictionary] = []
	novas.append({"id": BASE_ID, "tipo": "caixa", "grupo": GRUPO, "posicao": Vector3(CENTRO.x, -1.0, CENTRO.y),
		"rotacao_graus": Vector3.ZERO, "tamanho": Vector3(MEIA * 2.0, 2.0, MEIA * 2.0), "cor": Color("#41a05d"),
		"material": "grade", "grade_celula": 4.0, "colisao": true})
	novas.append_array(_blocos_de_terreno())
	novas.append_array(_anel_de_praia())
	novas.append(_pier(bib))
	novas.append_array(_construcoes(bib))
	_conferir_estradas(novas)
	novas.append_array(_muro(bib))
	novas.append_array(_lixo(bib))
	novas.append_array(_personagens(bib))
	novas.append_array(_makino(bib, novas))
	novas.append_array(_animais(bib))
	pecas.append_array(novas)

	var grupos: Array = []
	var meus := {GRUPO: "", "dw_relevo": GRUPO, "dw_praia": GRUPO, "dw_porto": GRUPO, "dw_construcoes": GRUPO,
		"dw_goa": GRUPO, "dw_lixo": GRUPO, "dw_personagens": GRUPO, "dw_animais": GRUPO}
	for g: Dictionary in mapa["grupos"]:
		var gid := String(g["id"])
		if meus.has(gid) or gid.begins_with("vc_") or _da_foosha_mp(gid):
			continue
		grupos.append(g)
	for id in meus:
		grupos.append({"id": id, "pai": meus[id]})
	mapa["grupos"] = grupos
	mapa["pecas"] = pecas
	var validado := MapaArquivo.validar(_cru(mapa), MapaArquivo.TETO_JUNTO)
	if not validado["ok"]:
		push_error("mapa gerado não valida: %s" % str(validado["erros"]).left(600))
		quit(1)
		return
	if saida == MAPA:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(BACKUPS))
		var copia := BACKUPS.path_join("baseplate_antes_dawn_%s.json" % original.sha256_text().left(12))
		if not FileAccess.file_exists(copia):
			var f := FileAccess.open(copia, FileAccess.WRITE)
			f.store_string(original)
			f.close()
		print("COPIA ", copia)
		if FileAccess.get_file_as_string(MAPA) != original:
			print("DAWN recusado: o mapa mudou durante a execução — mapa NÃO gravado")
			quit(1)
			return
	var err := MapaArquivo.salvar(saida, validado["mapa"])
	print("DAWN %d peças (trocadas %d, Foosha do Mine Piece removidas %d) ms=%d -> %s (%s)" % [novas.size(), trocadas, foosha_mp,
		Time.get_ticks_msec() - t0, saida, error_string(err)])
	for k in contagem:
		print("  %-18s %s" % [k, str(contagem[k])])
	quit(0 if err == OK else 1)


func _da_foosha_mp(id: String) -> bool:
	return FOOSHA_MP.any(func(x: String) -> bool: return id == x or id.begins_with(x + "_"))


# =================================================================== RELEVO
func _preparar() -> void:
	rng.seed = SEMENTE
	ruido.seed = SEMENTE
	ruido.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ruido.frequency = 1.0 / 90.0
	ruido_fino.seed = SEMENTE + 1
	ruido_fino.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ruido_fino.frequency = 1.0 / 26.0
	estradas.clear()
	for c: Array in CAMINHOS:
		var e := curva_da_estrada(c)
		estradas.append(e)
		for k in e.size() - 1:
			_guardar_segmento(e[k], e[k + 1])


## Aviso (não trava): estrada que passa por dentro da pegada de uma construção (retângulo girado, com 0,5 m de folga).
func _conferir_estradas(novas: Array[Dictionary]) -> void:
	var cortes := 0
	for p: Dictionary in novas:
		if not str(p["id"]).begins_with(PREFIXO + "construcao_"):
			continue
		var pos: Vector3 = p["posicao"]
		var t: Vector3 = p["tamanho"]
		var giro := deg_to_rad((p["rotacao_graus"] as Vector3).y)
		var c := Vector2(pos.x - CENTRO.x, pos.z - CENTRO.y)
		for e in estradas:
			var corta := false
			for q in e:
				var r := (q - c).rotated(giro)          # para o espaço da peça
				if absf(r.x) < t.x * 0.5 + LARGURA_TRILHA - 0.5 and absf(r.y) < t.z * 0.5 + LARGURA_TRILHA - 0.5:
					corta = true
					break
			if corta:
				print("ESTRADA_CORTA ", p["id"], " ", p.get("modelo"))
				cortes += 1
				break
	contagem["estrada cortando construção"] = cortes


## A curva de uma estrada, amostrada a cada AMOSTRA_DA_ESTRADA (o teste usa a mesma). Catmull-Rom: a tangente de cada ponto aponta do
## anterior para o seguinte — a curva PASSA pelos pontos de controle.
static func curva_da_estrada(c: Array) -> PackedVector2Array:
	var curva := Curve2D.new()
	for k in c.size():
		var ant: Vector2 = c[maxi(k - 1, 0)]
		var seg: Vector2 = c[mini(k + 1, c.size() - 1)]
		var t := (seg - ant) * 0.25 if k > 0 and k < c.size() - 1 else Vector2.ZERO
		curva.add_point(c[k], -t, t)
	return curva.tessellate_even_length(6, AMOSTRA_DA_ESTRADA)


func _guardar_segmento(a: Vector2, b: Vector2) -> void:
	var i := trilhas.size()
	trilhas.append([a, b])
	var lo := Vector2i(floori((minf(a.x, b.x) - LARGURA_TRILHA - BORDA_DA_ESTRADA) / BALDE), floori((minf(a.y, b.y) - LARGURA_TRILHA - BORDA_DA_ESTRADA) / BALDE))
	var hi := Vector2i(floori((maxf(a.x, b.x) + LARGURA_TRILHA + BORDA_DA_ESTRADA) / BALDE), floori((maxf(a.y, b.y) + LARGURA_TRILHA + BORDA_DA_ESTRADA) / BALDE))
	for bx in range(lo.x, hi.x + 1):
		for by in range(lo.y, hi.y + 1):
			var chave := Vector2i(bx, by)
			if not _baldes.has(chave):
				_baldes[chave] = []
			(_baldes[chave] as Array).append(i)


## Distância à estrada mais perto e o índice do segmento (INF/−1 se nenhuma passa a menos de meia largura + borda).
func _perto_da_estrada(l: Vector2) -> Array:
	var melhor := INF
	var qual := -1
	for i: int in _baldes.get(Vector2i(floori(l.x / BALDE), floori(l.y / BALDE)), []):
		var d := _dist_segmento(l, trilhas[i][0], trilhas[i][1])
		if d < melhor:
			melhor = d
			qual = i
	return [melhor, qual]


func _relevo() -> void:
	H.resize(pontos * pontos)
	D_trilha.resize(pontos * pontos)
	for j in pontos:
		for i in pontos:
			var l := _local(i, j)
			var idx := j * pontos + i
			var h := _altura_bruta(l)
			# Áreas planas das zonas: a altura do chão no centro, com borda suave.
			for z: Dictionary in ZONAS.values():
				var c: Vector2 = z["centro"]
				var r: float = z["raio"]
				var alvo_h := maxf(_altura_bruta(c), 1.0)
				h = lerpf(alvo_h, h, smoothstep(r * 1.05, r * 1.6, l.distance_to(c)))
			D_trilha[idx] = float(_perto_da_estrada(l)[0])
			H[idx] = clampf(h, FUNDO, tamanho_y - 1.0 + BASE_DOS_BLOCOS)
	_aplainar_estradas()
	_pintar_solo()


## O leito da estrada: a altura ao longo de cada curva, suavizada (média de ±12 m), e o terreno puxado para ela até BORDA_DA_ESTRADA para os
## lados — sem isso a estrada seguia cada degrau de meio bloco do relevo e o cavalo tropeçava.
func _aplainar_estradas() -> void:
	var leito := PackedFloat32Array()            # altura alvo no INÍCIO de cada segmento
	leito.resize(trilhas.size())
	var leito_fim := PackedFloat32Array()        # e no fim: no meio, interpola (constante por segmento virava escada de 0,28 m que,
	leito_fim.resize(trilhas.size())             # quantizada em meios blocos, às vezes dava degrau de um bloco inteiro)
	var i0 := 0
	for e in estradas:
		var bruto := PackedFloat32Array()
		var preso := []                          # ponto que encosta numa estrada ANTERIOR: fica na altura dela (cruzamento sem degrau)
		for p in e:
			bruto.append(_altura_da_grade(p))
			var anterior: Variant = _leito_anterior(p, i0, leito)
			preso.append(anterior)
		var alvo := PackedFloat32Array()
		for k in e.size():
			if preso[k] != null:
				alvo.append(float(preso[k]))
				continue
			var soma := 0.0
			var n := 0
			for d in range(-SUAVIZAR_ESTRADA, SUAVIZAR_ESTRADA + 1):
				soma += bruto[clampi(k + d, 0, e.size() - 1)]
				n += 1
			alvo.append(maxf(soma / n, 0.3))     # nunca abaixo do mar (a ponta do píer)
		_limitar_rampa(alvo, preso)
		for k in e.size() - 1:
			leito[i0 + k] = alvo[k]
			leito_fim[i0 + k] = alvo[k + 1]
		i0 += e.size() - 1
	for j in pontos:
		for i in pontos:
			var idx := j * pontos + i
			var d := D_trilha[idx]
			if d > LARGURA_TRILHA + BORDA_DA_ESTRADA:
				continue
			var perto: Array = _perto_da_estrada(_local(i, j))
			if int(perto[1]) < 0:
				continue
			var si := int(perto[1])
			var sa: Vector2 = trilhas[si][0]
			var sb: Vector2 = trilhas[si][1]
			var ab := sb - sa
			var t := clampf((_local(i, j) - sa).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
			H[idx] = lerpf(lerpf(leito[si], leito_fim[si], t), H[idx], smoothstep(LARGURA_TRILHA, LARGURA_TRILHA + BORDA_DA_ESTRADA, d))


## Altura do leito de uma estrada já feita (segmentos < `ate`) se `p` está em cima dela; null se não.
func _leito_anterior(p: Vector2, ate: int, leito: PackedFloat32Array) -> Variant:
	var melhor := LARGURA_TRILHA
	var valor: Variant = null
	for i: int in _baldes.get(Vector2i(floori(p.x / BALDE), floori(p.y / BALDE)), []):
		if i >= ate:
			continue
		var d := _dist_segmento(p, trilhas[i][0], trilhas[i][1])
		if d < melhor:
			melhor = d
			valor = leito[i]
	return valor


## Rampa máxima da estrada (o cavalo sobe sem tropeçar; quantizada em meios blocos de 0,44 m dá um degrau a cada 3 m ou mais).
## Limite exato: uma passada para a frente e outra para trás, cada uma prendendo o ponto a ±RAMPA_MAXIMA do vizinho já feito; a média das duas
## também respeita o limite (média de duas sequências com o mesmo limite de inclinação). Ponto preso num cruzamento recomeça a passada.
const RAMPA_MAXIMA := 0.28                 # m de subida a cada AMOSTRA_DA_ESTRADA (2 m) = 14 %
func _limitar_rampa(alvo: PackedFloat32Array, preso: Array) -> void:
	var n := alvo.size()
	var ida := alvo.duplicate()
	var volta := alvo.duplicate()
	for k in range(1, n):
		if preso[k] == null:
			ida[k] = clampf(ida[k], ida[k - 1] - RAMPA_MAXIMA, ida[k - 1] + RAMPA_MAXIMA)
	for k in range(n - 2, -1, -1):
		if preso[k] == null:
			volta[k] = clampf(volta[k], volta[k + 1] - RAMPA_MAXIMA, volta[k + 1] + RAMPA_MAXIMA)
	for k in n:
		if preso[k] == null:
			alvo[k] = (ida[k] + volta[k]) * 0.5


func _altura_da_grade(l: Vector2) -> float:
	var i := clampi(roundi((l.x + MEIA) / PASSO), 0, pontos - 1)
	var j := clampi(roundi((l.y + MEIA) / PASSO), 0, pontos - 1)
	return H[j * pontos + i]


func _dist_segmento(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _local(i: int, j: int) -> Vector2:
	return Vector2(-MEIA + i * PASSO, -MEIA + j * PASSO)


func _borda(l: Vector2) -> float:
	return minf(MEIA - absf(l.x), MEIA - absf(l.y))


## Distância até a COSTA de verdade: a borda da placa menos o recorte do mar (ruído largo), que some perto do cais.
func _costa(l: Vector2) -> float:
	var n := ruido.get_noise_2d(l.x * 0.7 + 400.0, l.y * 0.7) * 0.5 + 0.5
	var protegido := 1.0
	for c: Array in COSTAS_FIXAS:
		protegido = minf(protegido, smoothstep(float(c[1]) * 0.6, float(c[1]), l.distance_to(c[0])))
	return _borda(l) - RECORTE * n * protegido


## Quanto do Monte Colubo (só o pico principal e os contrafortes) há no ponto — decide o solo de mata.
func _monte(l: Vector2) -> float:
	var h := 0.0
	for k in 3:
		var m: Array = MORROS[k]
		var d := l.distance_to(m[0]) * (1.0 + 0.25 * ruido_fino.get_noise_2dv(l))
		h += float(m[2]) * (1.0 - smoothstep(0.0, float(m[1]), d))
	return h


func _altura_bruta(l: Vector2) -> float:
	var h := 1.2 + 1.8 * (ruido.get_noise_2dv(l) * 0.5 + 0.5)
	for m in MORROS:
		var d := l.distance_to(m[0]) * (1.0 + 0.25 * ruido_fino.get_noise_2dv(l))
		h += float(m[2]) * (1.0 - smoothstep(0.0, float(m[1]), d))
	# Platô de Goa: sobe logo ao norte do muro.
	h += ALTURA_GOA * smoothstep(MURO_Z + 6.0, MURO_Z - 4.0, l.y)
	var costa := _costa(l)
	var y := lerpf(FUNDO, h, smoothstep(-8.0, COSTA, costa))
	# Terra (costa ≥ 0) fica sempre seca, como nas ilhas antigas (que prendiam em 0,04 m): o mar é −0,65.
	return maxf(y, 0.04) if costa >= 0.0 else y


func _pintar_solo() -> void:
	var n := pontos - 1
	S.resize(n * n)
	var conta := {}
	for j in n:
		for i in n:
			var l := _local(i, j) + Vector2(PASSO, PASSO) * 0.5
			var d_trilha := (D_trilha[j * pontos + i] + D_trilha[(j + 1) * pontos + i + 1]) * 0.5
			var codigo := SOLO_AUTO
			var zona := ""
			for zid in ZONAS:
				if l.distance_to(ZONAS[zid]["centro"]) < float(ZONAS[zid]["raio"]):
					zona = zid
			if d_trilha < LARGURA_TRILHA and _costa(l) > 0.0:
				codigo = SOLO_CALCADA if l.y < MURO_Z + 2.0 else SOLO_ESTRADA      # a estrada passa por cima de praia e de zona
			elif _costa(l) < 6.0 + 3.0 * (ruido_fino.get_noise_2dv(l) * 0.5 + 0.5):
				codigo = SOLO_AREIA
			elif zona != "":
				codigo = int(ZONAS[zona].get("solo", SOLO_TERRA))
			elif l.y < MURO_Z:
				codigo = SOLO_ROCHA
			elif _monte(l) > 3.0 or l.distance_to(FLORESTA_DO_MEIO[0]) < float(FLORESTA_DO_MEIO[1]) * (1.0 + 0.3 * ruido_fino.get_noise_2dv(l)):
				codigo = SOLO_MATA
			S[j * n + i] = codigo
			conta[codigo] = int(conta.get(codigo, 0)) + 1
	contagem["solo (células)"] = conta


func _fracao(h: float) -> int:
	return clampi(int(round((h - BASE_DOS_BLOCOS) / tamanho_y * TerrenoDoMapa.ESCALA)), 0, TerrenoDoMapa.ESCALA)


# =================================================================== BLOCOS
func _blocos_de_terreno() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var por_lado := int(2.0 * MEIA / BLOCO)
	for tj in por_lado:
		for ti in por_lado:
			var alturas := PackedInt32Array()
			alturas.resize((CELULAS + 1) * (CELULAS + 1))
			for j in CELULAS + 1:
				for i in CELULAS + 1:
					alturas[j * (CELULAS + 1) + i] = _fracao(H[(tj * CELULAS + j) * pontos + (ti * CELULAS + i)])
			var solo := PackedByteArray()
			solo.resize(CELULAS * CELULAS)
			for j in CELULAS:
				for i in CELULAS:
					solo[j * CELULAS + i] = S[(tj * CELULAS + j) * (pontos - 1) + ti * CELULAS + i]
			var p := {"id": "%srelevo_%d_%d" % [PREFIXO, ti, tj], "tipo": "terreno", "grupo": "dw_relevo",
				"posicao": Vector3(CENTRO.x - MEIA + (ti + 0.5) * BLOCO, BASE_DOS_BLOCOS + tamanho_y * 0.5,
					CENTRO.y - MEIA + (tj + 0.5) * BLOCO),
				"rotacao_graus": Vector3.ZERO, "tamanho": Vector3(BLOCO, tamanho_y, BLOCO),
				"cor": Color.WHITE, "material": "liso", "grade_celula": 4.0, "colisao": true,
				"relevo": {"celulas": CELULAS, "alturas": alturas, "solo": solo, "agua": PackedInt32Array()}}
			lista.append(p)
			blocos["%d_%d" % [ti, tj]] = p
	contagem["blocos"] = lista.size()
	return lista


## Y do mundo do chão como a MALHA desenha.
func _chao(l: Vector2) -> float:
	var ti := clampi(int(floor((l.x + MEIA) / BLOCO)), 0, int(2.0 * MEIA / BLOCO) - 1)
	var tj := clampi(int(floor((l.y + MEIA) / BLOCO)), 0, int(2.0 * MEIA / BLOCO) - 1)
	var p: Dictionary = blocos["%d_%d" % [ti, tj]]
	var pos: Vector3 = p["posicao"]
	var y := TerrenoDoMapa.altura_local(p["relevo"], p["tamanho"], clampf(CENTRO.x + l.x - pos.x, -BLOCO * 0.5, BLOCO * 0.5),
		clampf(CENTRO.y + l.y - pos.z, -BLOCO * 0.5, BLOCO * 0.5))
	return pos.y + y


func _anel_de_praia() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var por_lado := int(2.0 * MEIA / BLOCO)
	var w := LARGURA_PRAIA
	var faixas: Array = []
	for k in por_lado:
		var ao_longo := -MEIA + (k + 0.5) * BLOCO
		faixas.append([Vector2(MEIA + w * 0.5, ao_longo), Vector2(w, BLOCO)])
		faixas.append([Vector2(-MEIA - w * 0.5, ao_longo), Vector2(w, BLOCO)])
		faixas.append([Vector2(ao_longo, -MEIA - w * 0.5), Vector2(BLOCO, w)])
		faixas.append([Vector2(ao_longo, MEIA + w * 0.5), Vector2(BLOCO, w)])
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			faixas.append([Vector2(sx * (MEIA + w * 0.5), sz * (MEIA + w * 0.5)), Vector2(w, w)])
	for f in faixas:
		var c: Vector2 = f[0]
		var t: Vector2 = f[1]
		var alturas := PackedInt32Array()
		alturas.resize((CELULAS + 1) * (CELULAS + 1))
		for j in CELULAS + 1:
			for i in CELULAS + 1:
				var l := Vector2(c.x + (float(i) / CELULAS - 0.5) * t.x, c.y + (float(j) / CELULAS - 0.5) * t.y)
				alturas[j * (CELULAS + 1) + i] = _fracao(_altura_praia(l))
		var solo := PackedByteArray()
		solo.resize(CELULAS * CELULAS)
		solo.fill(SOLO_AREIA)
		lista.append({"id": "%spraia_%d" % [PREFIXO, lista.size()], "tipo": "terreno", "grupo": "dw_praia",
			"posicao": Vector3(CENTRO.x + c.x, BASE_DOS_BLOCOS + tamanho_y * 0.5, CENTRO.y + c.y),
			"rotacao_graus": Vector3.ZERO, "tamanho": Vector3(t.x, tamanho_y, t.y), "cor": Color.WHITE,
			"material": "liso", "grade_celula": 4.0, "colisao": true,
			"relevo": {"celulas": CELULAS, "alturas": alturas, "solo": solo, "agua": PackedInt32Array()}})
	contagem["praia"] = lista.size()
	return lista


func _altura_praia(l: Vector2) -> float:
	var b := Vector2(clampf(l.x, -MEIA, MEIA), clampf(l.y, -MEIA, MEIA))
	var borda := H[int(round((b.y + MEIA) / PASSO)) * pontos + int(round((b.x + MEIA) / PASSO))]
	var d := l.distance_to(b)
	if d <= 0.0:
		return borda
	var alcance := LARGURA_PRAIA * (0.75 + 0.35 * (ruido.get_noise_2d(l.x * 2.0, l.y * 2.0) * 0.5 + 0.5))
	return lerpf(borda, -1.3, smoothstep(0.0, alcance, d))


## Píer na costa sul, na ponta da trilha do cais — de onde o Luffy zarpa no cap. 1.
func _pier(bib: BibliotecaDeModelos) -> Dictionary:
	var t := bib.tamanho_padrao(PIER)
	var topo_deck := t.y - 2.14
	var x: float = CAMINHOS[0][0].x
	var z := CENTRO.y + MEIA + t.z * 0.5 + 2.0
	return {"id": PREFIXO + "pier", "tipo": "modelo", "modelo": PIER, "grupo": "dw_porto",
		"posicao": Vector3(CENTRO.x + x, DECK - topo_deck + t.y * 0.5, z), "rotacao_graus": Vector3(0, 180, 0),
		"tamanho": t, "cor": Color.WHITE, "material": "liso", "grade_celula": 4.0, "colisao": true}


# =================================================================== ZONAS
## O menor chão sob a pegada (a construção não flutua na encosta).
func _chao_minimo(c: Vector2, meia: Vector2) -> float:
	var y := INF
	for dx in [-1.0, 0.0, 1.0]:
		for dz in [-1.0, 0.0, 1.0]:
			y = minf(y, _chao(c + Vector2(dx * meia.x, dz * meia.y)))
	return y


## Y do chão VISÍVEL no jogo: o relevo suave (`_chao`) é refeito em meios blocos de 0,44 m quando a ilha carrega (`RelevoEmBlocos`), e o
## topo pode ficar até ~0,4 m abaixo do suave. Usa a MESMA função do jogo (sem copiar a conta). Fora das peças de terreno, o suave.
func _chao_visivel(l: Vector2) -> float:
	if _relevo_visivel == null:
		_relevo_visivel = RelevoEmBlocos.de_pecas(blocos.values())
	var y := _relevo_visivel.altura(CENTRO.x + l.x, CENTRO.y + l.y)
	return _chao(l) if is_nan(y) else y


## O chão VISÍVEL MÉDIO sob a pegada (9 pontos). Não o máximo: com ele o degrau da porta passava de 0,28 m acima da rua onde a pegada pega um
## morrinho (a cápsula do jogador não sobe). Onde o terreno fica abaixo da média aparece um pouco do embasamento de pedra — é a função dele.
func _chao_medio(c: Vector2, meia: Vector2) -> float:
	var soma := 0.0
	for dx in [-1.0, 0.0, 1.0]:
		for dz in [-1.0, 0.0, 1.0]:
			soma += _chao_visivel(c + Vector2(dx * meia.x, dz * meia.y))
	return soma / 9.0


func _modelo(bib: BibliotecaDeModelos, id: String, modelo: String, grupo: String, l: Vector2, largura: float, giro: float,
		colisao := true) -> Dictionary:
	var base := bib.tamanho_padrao(modelo)
	var t := base * (largura / maxf(base.x, 0.01)) if largura > 0.0 else base
	var y_centro: float
	if modelo.begins_with("dawn_") or modelo.begins_with("vila_"):
		# Modelos dos nossos scripts Blender (casas_vila.py e derivados): o z = 0 do Blender é o CHÃO EXTERNO e o embasamento de pedra desce
		# 0,6–0,9 m para ficar ENTERRADO e esconder o desnível. Mesma regra da Vila Inicial (reorganizar_vila.gd `_modelo`): a origem no chão
		# MÉDIO da pegada (a Vila usa o mais alto; aqui ele deixava o degrau alto demais). Antes (até 03/12/2026) o FUNDO do modelo ia ao chão e o embasamento inteiro aparecia: casa, degrau e canteiro
		# ~0,75 m acima da rua (relato do dono).
		var escala := t.x / maxf(base.x, 0.01)
		y_centro = _chao_medio(l, Vector2(t.x, t.z) * 0.35) + float((bib.info(modelo)["centro"] as Vector3).y) * escala
	else:
		y_centro = _chao_minimo(l, Vector2(t.x, t.z) * 0.4) - 0.15 + t.y * 0.5
	return {"id": id, "tipo": "modelo", "modelo": modelo, "grupo": grupo,
		"posicao": Vector3(CENTRO.x + l.x, y_centro, CENTRO.y + l.y), "rotacao_graus": Vector3(0, giro, 0),
		"tamanho": t, "cor": Color.WHITE, "material": "liso", "grade_celula": 4.0, "colisao": colisao}


func _construcoes(bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for zid in ZONAS:
		var z: Dictionary = ZONAS[zid]
		for k in z["construcoes"].size():
			var c: Array = z["construcoes"][k]
			lista.append(_modelo(bib, "%sconstrucao_%s_%d" % [PREFIXO, zid, k], str(c[0]), "dw_construcoes",
				z["centro"] + (c[2] as Vector2), float(c[1]), float(c[3])))
	contagem["construções"] = lista.size()
	return lista


## Muro do Reino de Goa de costa a costa, com o portão onde a trilha do Gray Terminal chega.
func _muro(bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var n := int(floor((MEIA - 8.0) * 2.0 / SEGMENTO))
	for k in n:
		var x := -SEGMENTO * n * 0.5 + (k + 0.5) * SEGMENTO
		var modelo := PORTAO if absf(x) < SEGMENTO * 0.5 else MURO
		if _costa(Vector2(x, MURO_Z)) < 10.0:
			continue                                  # o muro acaba onde acaba a terra
		lista.append(_modelo(bib, "%smuro_%d" % [PREFIXO, k], modelo, "dw_goa", Vector2(x, MURO_Z), SEGMENTO, 0.0))
	contagem["muro de Goa"] = lista.size()
	return lista


## Montes de lixo do Gray Terminal (caixotes e barris de tamanhos variados). Sem colisão: não travam o caminho.
func _lixo(bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for m: Array in MONTES_DE_LIXO:
		for k in int(m[2]):
			var l: Vector2 = m[0] + Vector2.from_angle(rng.randf() * TAU) * float(m[1]) * sqrt(rng.randf())
			var modelo: String = PECAS_DE_LIXO[rng.randi() % PECAS_DE_LIXO.size()]
			var d := (m[0] as Vector2).distance_to(l) / float(m[1])
			var largura := lerpf(2.6, 1.0, d) * rng.randf_range(0.8, 1.2)       # maiores no meio do monte
			if float(_perto_da_estrada(l)[0]) < LARGURA_TRILHA + largura * 0.5 + 0.5:
				continue                     # a estrada atravessa o Gray Terminal livre
			lista.append(_modelo(bib, "%slixo_%d" % [PREFIXO, lista.size()], modelo, "dw_lixo", l, largura,
				rng.randf_range(-180.0, 180.0), false))
	contagem["lixo"] = lista.size()
	return lista


## NPCs em leque na zona, de frente para a praça (no cais, de frente para o píer).
func _personagens(bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var hub: Vector2 = ZONAS[HUB]["centro"]
	for zid in ZONAS:
		var z: Dictionary = ZONAS[zid]
		var c: Vector2 = z["centro"]
		var chegada := (hub - c).normalized() if zid != HUB else Vector2(0, 1)
		if zid == "cais":
			chegada = Vector2(0, 1)
		var lado := Vector2(-chegada.y, chegada.x)
		var yaw := rad_to_deg(atan2(-chegada.x, -chegada.y))
		var todos: Array[String] = []
		for p in z["personagens"]:
			for n in int(p[1]):
				todos.append(str(p[0]))
		for k in todos.size():
			var modelo := todos[k]
			var l := c + chegada * 4.0 + lado * ((k - (todos.size() - 1) * 0.5) * 3.0)
			var t := bib.tamanho_padrao(modelo)
			lista.append({"id": "%spersonagem_%s_%d" % [PREFIXO, zid, k], "tipo": "modelo", "modelo": modelo,
				"grupo": "dw_personagens", "posicao": Vector3(CENTRO.x + l.x, _chao(l) + t.y * 0.5 + 0.02, CENTRO.y + l.y),
				"rotacao_graus": Vector3(0, yaw, 0), "tamanho": t, "cor": Color.WHITE, "material": "liso",
				"grade_celula": 4.0, "colisao": false})
	contagem["personagens"] = lista.size()
	return lista


## ANIMAIS quadrados (03/12/2026, tools/blender/animais_dawn.py + registrar_animais_dawn.gd): [espécie, centro local, tamanho (x, z), quantos].
## Feras do Colubo nas encostas e no Midway Forest (longe da Dadan e da vila); fazenda na fazenda; cachorro e gato na vila; gaivotas no cais.
const AREAS_DE_ANIMAIS := [
	["urso", Vector2(-20, -60), Vector2(70, 50), 2], ["urso", Vector2(90, -20), Vector2(50, 50), 1],
	["tigre", Vector2(100, -95), Vector2(50, 40), 2], ["tigre", Vector2(-115, -80), Vector2(40, 40), 1],
	["javali", Vector2(-40, 25), Vector2(60, 40), 3], ["javali", Vector2(60, 10), Vector2(50, 40), 2],
	# Crocodilos (nível 41) a oeste do "rio": a área antiga (−25,−118; 60×40) engolia a clareira da Matilha (0,−115) e
	# matava quem fosse ao evento — decisão do dono 04/12/2026: afastar (≥ 40 m da clareira; aqui 60 m).
	["crocodilo", Vector2(-80, -125), Vector2(40, 30), 2],
	["vaca", Vector2(120, 105), Vector2(40, 36), 3], ["ovelha", Vector2(120, 105), Vector2(40, 36), 3],
	["porco", Vector2(112, 118), Vector2(24, 20), 2], ["galinha", Vector2(128, 112), Vector2(24, 20), 4],
	["cachorro", Vector2(40, 165), Vector2(80, 40), 2], ["gato", Vector2(-30, 160), Vector2(60, 30), 2],
	["gaivota", Vector2(-35, 225), Vector2(40, 30), 3],
	# Biodiversidade por zona (04/12/2026, docs/DAWN_FAUNA_E_EVENTOS_PLANO.md §2). Chefes de evento (javali_rei, lobo_alfa) NÃO têm área.
	["caranguejo", Vector2(-60, 228), Vector2(40, 18), 3], ["caranguejo", Vector2(30, 230), Vector2(30, 16), 2],
	["galinha", Vector2(10, 172), Vector2(30, 20), 2],
	["cabra", Vector2(140, 85), Vector2(30, 24), 2],
	["coelho", Vector2(-110, 70), Vector2(50, 40), 3], ["coelho", Vector2(110, 40), Vector2(40, 30), 2],
	["cervo", Vector2(40, -110), Vector2(50, 30), 3], ["cervo", Vector2(-80, -100), Vector2(40, 30), 2],
	["lobo", Vector2(75, -125), Vector2(40, 30), 2], ["lobo", Vector2(-100, -125), Vector2(30, 30), 2],
	["serpente", Vector2(-55, -20), Vector2(40, 30), 1], ["serpente", Vector2(45, -60), Vector2(30, 30), 1],
	["sapo", Vector2(-25, -118), Vector2(60, 40), 4],
	["rato", Vector2(0, -170), Vector2(70, 40), 4], ["corvo", Vector2(0, -175), Vector2(60, 40), 3],
]

func _animais(bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for k in AREAS_DE_ANIMAIS.size():
		var a: Array = AREAS_DE_ANIMAIS[k]
		var especie := "dawn_animal_" + str(a[0])
		if not bib.tem(especie):
			push_error("animal fora da loja (rode registrar_animais_dawn.gd): " + especie)
			continue
		var l: Vector2 = a[1]
		var t: Vector2 = a[2]
		lista.append({"id": "%sanimais_%d_%s" % [PREFIXO, k, a[0]], "tipo": "area_animais", "grupo": "dw_animais",
			"posicao": Vector3(CENTRO.x + l.x, _chao(l) + 3.0, CENTRO.y + l.y), "rotacao_graus": Vector3.ZERO,
			"tamanho": Vector3(t.x, 6.8, t.y), "cor": Color("#40f0a8"), "material": "liso", "colisao": false,
			"especie": especie, "quantidade": int(a[3])})
	contagem["animais"] = lista.size()
	return lista


## A Makino atrás do balcão do Partys Bar (03/12/2026). Ponto no MODELO do bar (Godot: x, piso, z; frente = +Z): entre o balcão e a estante,
## olhando para a porta. Convertido pela peça do bar: a posição da peça é o CENTRO da caixa (catálogo `centro`), o giro é o da peça.
const BAR := "dawn_partys_bar"
const MAKINO_NO_BAR := Vector3(-1.0, 0.3, -2.35)

func _makino(bib: BibliotecaDeModelos, pecas: Array[Dictionary]) -> Array[Dictionary]:
	for p: Dictionary in pecas:
		if str(p.get("modelo", "")) != BAR:
			continue
		var centro: Vector3 = bib.info(BAR)["centro"]
		var giro := deg_to_rad(float((p["rotacao_graus"] as Vector3).y))
		var local := (MAKINO_NO_BAR - centro).rotated(Vector3.UP, giro)
		var t := bib.tamanho_padrao("npc_makino")
		var pe: Vector3 = (p["posicao"] as Vector3) + local
		return [{"id": "%spersonagem_makino" % PREFIXO, "tipo": "modelo", "modelo": "npc_makino", "grupo": "dw_personagens",
			"posicao": pe + Vector3.UP * (t.y * 0.5 + 0.02), "rotacao_graus": Vector3(0, rad_to_deg(giro) + 180.0, 0), "tamanho": t,
			"cor": Color.WHITE, "material": "liso", "grade_celula": 4.0, "colisao": false}]
	push_error("Partys Bar não está nas construções: a Makino ficou de fora")
	return []


func _cru(mapa: Dictionary) -> Dictionary:
	return JSON.parse_string(MapaArquivo.para_texto({"nome": mapa["nome"], "spawn": mapa["spawn"],
		"pecas": mapa["pecas"], "grupos": mapa["grupos"]}))
