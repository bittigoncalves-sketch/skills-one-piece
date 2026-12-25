class_name VariantesDeHumanoide
extends RefCounted
# ============================================================================
#  VARIANTES DE PIRATA, MARINHEIRO E BANDIDO (26/11/2026, pedido do dono).
#  5 corpos por ficha: 3 masculinos (`_m1.._m3`) e 2 femininos (`_f1`, `_f2`), todos arte PRÓPRIA (`mapas/modelos/pi_<ficha>_<v>.glb`,
#  gerados por `tools/mine_piece/variantes_humanoides.py`; textura do Codex). Quem monta o personagem pede o modelo por aqui: a ficha segue
#  uma só (vida, IA, golpes do mod); só o corpo muda. O bandido NÃO tem mais corpo "de mod" nem "Base com roupa": só estes cinco.
#  Atiradores de mosquete: UMA variante por sexo (`bandit_m3`, `bandit_f2`); as outras três usam o terçado curvo.
# ============================================================================
const FICHAS: Array[String] = ["pirate", "marine", "bandit"]
const SUFIXOS: Array[String] = ["m1", "m2", "m3", "f1", "f2"]
## Corpos do REMASTER (16/12/2026, feitos pelo Codex no Blender e convertidos por `tools/mine_piece/montar_remaster_humanoide.py`): um masculino e um feminino
## por ficha; são os ÚNICOS corpos de pirata e marinheiro (os antigos foram apagados em 17/12/2026).
const REFERENCIAS := {"pirate": ["pi_pirate_m_ref", "pi_pirate_f_ref"], "marine": ["pi_marine_m_ref", "pi_marine_f_ref"]}
const ATIRADORES: Array[String] = ["pi_bandit_m3", "pi_bandit_f2"]
## Tripulações do Codex (17/12/2026, `remaster/tripulacoes` → `montar_tripulacoes.py`): magros, gordos e normais se MISTURAM aos 4 corpos acima
## (decisão do dono); os capitães só saem no mini-chefe (`TropaDoCapitao`). 1–3 homens, 4–6 mulheres.
const PORTES: Array[String] = ["magro", "gordo", "normal"]
const HOMENS_PEIXE: Array[String] = ["kaneshiro", "pisaro", "shioyaki", "take"]
## Personagens NOMEADOS do remaster (lote "trio voxel": Dadan, Rika e Helmeppo, feitos pelo Codex): o modelo do mod que eles substituem → o corpo novo. Só vale quando o
## .glb existe (outra máquina mantém o modelo do mod). Convertidos por `montar_remaster_humanoide.py ... sem-sabre`, todos com a MESMA escala (as alturas da imagem
## do Codex se mantêm: Helmeppo e Dadan iguais, Rika 0,69 deles). `REFERENCIA_DO_REMASTER` é a altura em que o conversor deixa o Helmeppo (m, antes da escala do jogo).
## Lote "east_blue" (17/12/2026): Buggy, Nami e Zoro (o Zoro já com as três espadas na cintura, `montar_remaster_itens.py`).
const SUBSTITUTOS := {"mp_helmeppo": "pi_helmeppo_ref", "mp_helmeppo_2": "pi_helmeppo_ref", "mp_buggy": "pi_buggy_ref",
	"mp_morgan": "pi_morgan_ref", "mp_zoro_east_blue": "pi_zoro_ref", "mp_zoro_1": "pi_zoro_ref", "npc_nami_ot": "pi_nami_ref", "npc_nami_arlong": "pi_nami_ref",
	"mp_arlong": "pi_arlong_ref", "mp_chu": "pi_chew_ref", "mp_hatchan": "pi_hatchan_ref", "mp_kuroobi": "pi_kuroobi_ref", "mp_cabaji": "pi_cabaji_ref",
	"mp_alvida": "sop_alvida_boss", "mp_alvida_2": "pi_alvida_ref", "mp_coby": "pi_koby_ref", "npc_coby": "pi_koby_ref", "npc_usopp": "pi_usopp_ref",
	"mp_sanji_east_blue": "pi_sanji_ref", "npc_sanji_baratie": "pi_sanji_ref",
	# Aldeões (18/12/2026) e bandos de Krieg e Kuro (17/12): `tools/mine_piece/montar_aldeoes_e_bandos.py`, na mesma escala (criança sai criança).
	# O Higuma do duelo (`npc_higuma`) fica no rig de caixas: o duelo posa o braço dele, o que o corpo novo não faz.
	"npc_makino": "pi_makino_ref", "mp_higuma": "pi_higuma_ref", "npc_woop_slap": "pi_woop_slap_ref", "npc_boodle": "pi_boodle_ref",
	"npc_kaya": "pi_kaya_ref", "npc_ninjin": "pi_ninjin_ref", "npc_piiman": "pi_piiman_ref", "npc_tamanegi": "pi_tamanegi_ref",
	"mp_krieg": "pi_krieg_ref", "mp_gin": "pi_gin_ref", "mp_pearl": "pi_pearl_ref", "mp_kuro": "pi_kuro_ref", "mp_jango": "pi_jango_ref",
	"mp_sham": "pi_sham_ref", "mp_buchi": "pi_buchi_ref",
	# Chefes que estavam em caixa branca, modelados aqui (23/12/2026): docs/MODELOS_DE_CHEFES.md
	"mp_smoker": "pi_smoker_ref", "mp_crocodile": "pi_crocodile_ref", "mp_bon_clay": "pi_bon_clay_ref", "mp_bellamy_grand_line": "pi_bellamy_ref", "mp_mr_5": "pi_mr_5_ref", "mp_mr_9": "pi_mr_9_ref", "mp_dorry": "pi_dorry_ref", "mp_brogy": "pi_brogy_ref", "mp_richie": "pi_richie_ref",
	# Outras versões do mesmo personagem, que nascem soltas na Grand Line e no Novo Mundo: o corpo que ele já tem. Mr. 3 e Wapol dos arcos citam `mp_mr_1`
	# e pedem o corpo deles no `nascer`, que vale antes desta tabela.
	"mp_mr_1": "pi_mr_1_ref", "mp_waporu": "pi_wapol_ref", "mp_bellamy_new_world": "pi_bellamy_ref", "mp_jango_marine": "pi_jango_ref",
	"mp_smoker_2_years": "pi_smoker_ref", "mp_crocodile_cross_guild": "pi_crocodile_ref",
	"mp_macaco_humanoide": "pi_macaco_saqueador_ref", "mp_girl_icecream": "pi_girl_icecream_ref",
	# Raros da Grand Line e do Novo Mundo: as versões do mesmo personagem dividem o corpo.
	"mp_mihawk": "pi_mihawk_ref", "mp_mihawk_cross_guild": "pi_mihawk_ref", "mp_ace_1": "pi_ace_ref", "mp_franky": "pi_franky_ref", "mp_brook": "pi_brook_ref",
	"mp_trafalgar_d_water_law_grand_line": "pi_trafalgar_law_ref", "mp_trafalgar_d_water_law_seven_warlordsofthe_sea": "pi_trafalgar_law_ref",
	"mp_trafalgar_d_water_law_wano_country": "pi_trafalgar_law_ref",
	"mp_luffy_east_blue": "pi_luffy_east_blue_ref", "mp_yosaku": "pi_yosaku_ref", "mp_jonny": "pi_johnny_ref", "mp_fullbody": "pi_fullbody_ref",
	# Bando do Ruivo, 12 anos antes (a ficha é essa): mesa do Partys Bar e raid EX.
	"mp_shanks": "pi_shanks_ref", "mp_benn_beckman": "pi_benn_beckman_ref", "mp_lucky_roux": "pi_lucky_roux_ref", "mp_yasopp": "pi_yasopp_ref", "mp_lime_juice": "pi_lime_juice_ref", "mp_hongo": "pi_hongo_ref", "mp_gab": "pi_gab_ref", "mp_bonk_punch": "pi_bonk_punch_ref", "mp_monster_1": "pi_monster_ref", "mp_building_snake": "pi_building_snake_ref",
	# Soltos da Grand Line (spawn_natural.json), 23/12/2026.
	"mp_foxy": "pi_foxy_ref", "mp_perona": "pi_perona_ref", "mp_jinbe": "pi_jinbe_ref", "mp_ms_goldenweek": "pi_ms_goldenweek_ref", "mp_ms_valentine": "pi_ms_valentine_ref",
	"mp_mr_13": "pi_mr_13_ref", "mp_killer": "pi_killer_ref", "mp_urouge_san": "pi_urouge_san_ref",
	"mp_kalgara": "pi_kalgara_ref", "mp_mont_blanc_noland": "pi_mont_blanc_noland_ref", "mp_sentomaru": "pi_sentomaru_ref", "mp_vergo": "pi_vergo_ref", "mp_pacifista": "pi_pacifista_ref",
	"mp_kumacy": "pi_kumacy_ref", "mp_charlos": "pi_charlos_ref",
	"mp_aokiji": "pi_aokiji_ref", "mp_kuzan": "pi_kuzan_ref", "mp_boa_hancock": "pi_boa_hancock_ref", "mp_monkey_d_garp": "pi_monkey_d_garp_ref", "mp_coby_2": "pi_coby_2_ref",
	"mp_sabo": "pi_sabo_ref", "mp_sabo_flame_emperor": "pi_sabo_ref", "mp_yamato": "pi_yamato_ref", "mp_tashigi_2_years": "pi_tashigi_2_years_ref",
	"mp_charlotte_linlin_wano_country": "pi_charlotte_linlin_wano_country_ref", "mp_chinjao": "pi_chinjao_ref", "mp_elizabello_ii": "pi_elizabello_ii_ref", "mp_gunko": "pi_gunko_ref", "mp_kyros": "pi_kyros_ref",
	"mp_queen": "pi_queen_ref", "mp_ryokugyu": "pi_ryokugyu_ref", "mp_shamrock": "pi_shamrock_ref", "mp_shanks_knightsof_god": "pi_shanks_knightsof_god_ref", "mp_zephyr": "pi_zephyr_ref",
	# Bichos (tools/blender/bichos_raros.py): esqueleto próprio, com os nomes de clipe que o `PersonagemMinePiece` pede.
	"mp_bananawani": "pi_bananawani_ref", "mp_fighting_fish": "pi_fighting_fish_ref", "mp_hiking_bear": "pi_hiking_bear_ref", "mp_island_whale": "pi_island_whale_ref",
	"mp_komachiyo": "pi_komachiyo_ref", "mp_kungfu_jugon": "pi_kungfu_jugon_ref", "mp_super_penguin": "pi_super_penguin_ref"}
## Corpo substituto com mais de um desenho: a semente escolhe (a mesma peça do mapa, sempre o mesmo corpo). O primeiro é o de `SUBSTITUTOS`.
const VARIACOES := {"pi_macaco_saqueador_ref": ["pi_macaco_saqueador_ref", "pi_macaco_saqueador_b_ref", "pi_macaco_saqueador_c_ref"]}
## Porte (× a altura do jogador) dos personagens grandes; os outros medem 1,0.
const PORTES_PROPRIOS := {"pi_mihawk_ref": 1.16, "pi_trafalgar_law_ref": 1.07, "pi_ace_ref": 1.06, "pi_franky_ref": 1.22, "pi_yosaku_ref": 1.04, "pi_johnny_ref": 1.04, "pi_fullbody_ref": 1.03, "pi_morgan_ref": 1.45, "pi_smoker_ref": 1.2, "pi_crocodile_ref": 1.195, "pi_mr_1_ref": 1.1, "pi_bon_clay_ref": 1.12, "pi_bellamy_ref": 1.13, "pi_mr_3_ref": 1.12, "pi_wapol_ref": 1.1,
	"pi_shanks_ref": 1.06, "pi_benn_beckman_ref": 1.1, "pi_lucky_roux_ref": 1.1707, "pi_sabo_crianca_ref": 0.71, "pi_lime_juice_ref": 1.06, "pi_hongo_ref": 1.02, "pi_gab_ref": 1.2, "pi_bonk_punch_ref": 1.22, "pi_building_snake_ref": 1.09,
	"pi_perona_ref": 1.04, "pi_ms_goldenweek_ref": 0.8, "pi_killer_ref": 1.12, "pi_kalgara_ref": 1.2, "pi_mont_blanc_noland_ref": 1.2, "pi_vergo_ref": 1.2,
	"pi_aokiji_ref": 1.25, "pi_kuzan_ref": 1.25, "pi_boa_hancock_ref": 1.08, "pi_monkey_d_garp_ref": 1.25, "pi_coby_2_ref": 1.03, "pi_sabo_ref": 1.1, "pi_yamato_ref": 1.22, "pi_shamrock_ref": 1.06}
## GIGANTES: malha na altura comum; o jogo a leva à altura da ficha (Dorry e Brogy 11 m, Urouge 4 m, Pacifista 6,9 m, Kumacy 3 m, Big Mom 6,9 m, Queen 4,5 m…), com os clipes juntos, e casa o ritmo do andar com a velocidade.
const ESCALA_PELA_FICHA: Array[String] = ["pi_dorry_ref", "pi_brogy_ref", "pi_urouge_san_ref", "pi_pacifista_ref", "pi_kumacy_ref",
	"pi_charlotte_linlin_wano_country_ref", "pi_chinjao_ref", "pi_elizabello_ii_ref", "pi_queen_ref", "pi_ryokugyu_ref"]
const REFERENCIA_DO_REMASTER := 2.45


## O corpo do remaster que substitui `modelo_id` ("" = nenhum, ou o .glb não existe nesta máquina).
static func substituto(modelo_id: String) -> String:
	var novo: String = SUBSTITUTOS.get(modelo_id, "")
	if novo == "":
		novo = _corpo_retirado(modelo_id)
	return novo if novo != "" and ResourceLoader.exists("res://mapas/modelos/%s.glb" % novo) else ""


## Personagem do remaster como OBJETO DE CENA: na altura do jogador e parado no `idle`. O arquivo olha para −Z, como os modelos do mod;
## as cenas de ilha (`_encarar`) esperam +Z e recebem a meia-volta; as do cais (`virar_para_terra`, ringue) pedem `frente_em_menos_z`.
static func objeto_de_cena(id: String, frente_em_menos_z := false) -> Node3D:
	var cena := load("res://mapas/modelos/%s.glb" % id) as PackedScene
	if cena == null:
		return null
	var corpo := cena.instantiate() as Node3D
	corpo.rotation.y = 0.0 if frente_em_menos_z else PI
	corpo.scale = Vector3.ONE * escala_do_remaster()
	var raiz := Node3D.new()
	raiz.name = id
	raiz.add_child(corpo)
	var anim := corpo.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim != null and anim.has_animation("idle"):          # o importador tira o "_loop" do nome
		anim.get_animation("idle").loop_mode = Animation.LOOP_LINEAR
		anim.autoplay = "idle"
		anim.play("idle")
	return raiz


## Escala que põe um modelo do remaster na altura do jogador do Modo História (Helmeppo = 2,05 m; a Rika sai com ~1,4 m).
static func escala_do_remaster() -> float:
	return PersonagemMinePiece.altura_do_humanoide() / REFERENCIA_DO_REMASTER


## Os corpos antigos de pirata e marinheiro foram apagados (17/12/2026): um nome antigo (recruta gravado, ficha) vale o remaster do mesmo sexo.
static func _corpo_retirado(modelo_id: String) -> String:
	for ficha: String in REFERENCIAS:
		if modelo_id == "pi_" + ficha:
			return REFERENCIAS[ficha][0]
		var sufixo := modelo_id.trim_prefix("pi_%s_" % ficha)
		if sufixo != modelo_id and sufixo in SUFIXOS:
			return REFERENCIAS[ficha][1 if sufixo.begins_with("f") else 0]
	return ""


static func tem(ficha_id: String) -> bool:
	return ficha_id in FICHAS


static func ids(ficha_id: String) -> Array[String]:
	if REFERENCIAS.has(ficha_id):
		var todos: Array[String] = []
		todos.assign(REFERENCIAS[ficha_id])
		for porte in PORTES:
			todos.append_array(_tripulacao(ficha_id, porte))
		return todos
	var saida: Array[String] = []
	for s in SUFIXOS:
		saida.append("pi_%s_%s" % [ficha_id, s])
	return saida


## Os seis capitães da ficha ([] se não há).
static func capitaes(ficha_id: String) -> Array[String]:
	return _tripulacao(ficha_id, "capitao") if REFERENCIAS.has(ficha_id) else ([] as Array[String])


static func _tripulacao(ficha_id: String, porte: String) -> Array[String]:
	var saida: Array[String] = []
	for n in range(1, 7):
		var id := "pi_%s_%s_%s%d_ref" % [ficha_id, "m" if n <= 3 else "f", porte, n]
		if ResourceLoader.exists("res://mapas/modelos/%s.glb" % id):
			saida.append(id)
	return saida


static func e_variante(modelo_id: String) -> bool:
	for f in FICHAS:
		if modelo_id.begins_with("pi_%s_" % f):
			return true
	return false


static func e_feminina(modelo_id: String) -> bool:
	return e_variante(modelo_id) and modelo_id.get_slice("_", 2).begins_with("f")


static func e_atirador(modelo_id: String) -> bool:
	return modelo_id in ATIRADORES


## O corpo de `ficha_id` para a semente dada (a mesma semente dá sempre o mesmo corpo). Sem os .glb (outra máquina) devolve `modelo_id`.
static func escolher(ficha_id: String, modelo_id: String, semente: int) -> String:
	var remaster := substituto(modelo_id)
	if remaster != "":
		if VARIACOES.has(remaster):
			var outro: String = VARIACOES[remaster][posmod(semente, VARIACOES[remaster].size())]
			return outro if ResourceLoader.exists("res://mapas/modelos/%s.glb" % outro) else remaster
		return remaster
	if ficha_id == "pirate_fishman":              # os quatro homens-peixe do bando do Arlong (Codex)
		var peixe := "pi_%s_ref" % HOMENS_PEIXE[posmod(semente, HOMENS_PEIXE.size())]
		return peixe if ResourceLoader.exists("res://mapas/modelos/%s.glb" % peixe) else modelo_id
	if not tem(ficha_id) or e_variante(modelo_id):
		return modelo_id
	var lista := ids(ficha_id)
	var escolhido := lista[posmod(semente, lista.size())]
	return escolhido if ResourceLoader.exists("res://mapas/modelos/%s.glb" % escolhido) else modelo_id
