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
	"mp_alvida_2": "pi_alvida_ref", "mp_coby": "pi_koby_ref", "npc_coby": "pi_koby_ref", "npc_usopp": "pi_usopp_ref",
	"mp_sanji_east_blue": "pi_sanji_ref", "npc_sanji_baratie": "pi_sanji_ref",
	# Aldeões (18/12/2026) e bandos de Krieg e Kuro (17/12): `tools/mine_piece/montar_aldeoes_e_bandos.py`, na mesma escala (criança sai criança).
	# O Higuma do duelo (`npc_higuma`) fica no rig de caixas: o duelo posa o braço dele, o que o corpo novo não faz.
	"npc_makino": "pi_makino_ref", "mp_higuma": "pi_higuma_ref", "npc_woop_slap": "pi_woop_slap_ref", "npc_boodle": "pi_boodle_ref",
	"npc_kaya": "pi_kaya_ref", "npc_ninjin": "pi_ninjin_ref", "npc_piiman": "pi_piiman_ref", "npc_tamanegi": "pi_tamanegi_ref",
	"mp_krieg": "pi_krieg_ref", "mp_gin": "pi_gin_ref", "mp_pearl": "pi_pearl_ref", "mp_kuro": "pi_kuro_ref", "mp_jango": "pi_jango_ref",
	"mp_sham": "pi_sham_ref", "mp_buchi": "pi_buchi_ref"}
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
		return remaster
	if ficha_id == "pirate_fishman":              # os quatro homens-peixe do bando do Arlong (Codex)
		var peixe := "pi_%s_ref" % HOMENS_PEIXE[posmod(semente, HOMENS_PEIXE.size())]
		return peixe if ResourceLoader.exists("res://mapas/modelos/%s.glb" % peixe) else modelo_id
	if not tem(ficha_id) or e_variante(modelo_id):
		return modelo_id
	var lista := ids(ficha_id)
	var escolhido := lista[posmod(semente, lista.size())]
	return escolhido if ResourceLoader.exists("res://mapas/modelos/%s.glb" % escolhido) else modelo_id
