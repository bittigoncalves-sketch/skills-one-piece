class_name VisualDeMorador
extends RefCounted
# ============================================================================
#  VISUAL DOS MORADORES (21/11/2026) — os NPCs da vila no corpo em CAIXAS do Minecraft (o mesmo do jogador, `corpo_historia.gd`), do TAMANHO DO JOGADOR (escala 1,0).
#  A ficha do NPC (`NpcDaIlha.FICHAS`) guarda nome, `capa`, `calca` e a loja; AQUI ficam corpo, tom de pele e cabelo/barba por tipo — cabelo e barba vêm do catálogo da
#  campanha (`aparencia_historia.gd`), então a mesma peça do editor de personagem serve. Roupa: o peito/abdome/manga ganham a `capa` e coxa/canela a `calca` da ficha.
#  Quem tem `rig` (Barba Negra) ou `corpo` na ficha (o instrutor, com `vestir` próprio) NÃO passa por aqui.
#  GATILHO: morador com roupa de catálogo (kimono, pirata…) → pôr `roupa` no dicionário de aparência e não tingir (hoje só cor lisa, 1 NPC = 1 linha).
# ============================================================================
const APARENCIAS := {
	"npc_comida": {"corpo": "masculino", "tom": "claro", "aparencia": {"cabelo": "careca", "acc_rosto": "barba_curta"}},
	"npc_ferreiro": {"corpo": "masculino", "tom": "escuro", "aparencia": {"cabelo": "careca", "acc_rosto": "barba_cheia_bigode"}},
	"npc_pescador": {"corpo": "masculino", "tom": "medio", "aparencia": {"cabelo": "curto", "cor_cabelo": "castanho", "acc_cabeca": "chapeu_palha_verao"}},
	"npc_domador": {"corpo": "masculino", "tom": "medio", "aparencia": {"cabelo": "espetado", "cor_cabelo": "ruivo"}},
	"npc_vendedor_frutas": {"corpo": "feminino", "tom": "claro", "aparencia": {"cabelo": "cabelo_rabo_cavalo_laco", "cor_cabelo": "preto"}},
	"npc_corrida": {"corpo": "masculino", "tom": "medio", "aparencia": {"cabelo": "cabelo_spiky_curto", "cor_cabelo": "loiro"}},
	"npc_vendedor_barcos": {"corpo": "masculino", "tom": "claro", "aparencia": {"cabelo": "curto", "cor_cabelo": "branco", "acc_rosto": "barba_curta"}},
	"npc_mestre_geppo": {"corpo": "masculino", "tom": "escuro", "aparencia": {"cabelo": "cabelo_crespo_curto", "cor_cabelo": "castanho"}},
	"npc_makino": {"corpo": "feminino", "tom": "claro", "aparencia": {"cabelo": "cabelo_menta_rabo_baixo", "acc_cabeca": "bandana_listrada"}},
	# Higuma refeito pela referência do anime (03/12/2026, art_src/references/higuma/): cabelo preto longo com coque, bigode fino + cavanhaque
	# longo, peito aberto com colar de contas laranja (tools/blender/higuma_visual.py; liberadas em aparencia_historia.gd EXCLUSIVAS_DE_NPC). Casaco = sobretudo aberto bordô (comparado com kimono e casaco de capitão nas capturas de 03/12).
	"npc_higuma": {"corpo": "masculino", "tom": "moreno", "aparencia": {"cabelo": "cabelo_higuma", "cor_cabelo": "preto",
		"acc_rosto": "cavanhaque_higuma", "acc_pescoco": "peito_aberto_higuma",
		"roupa": "sobretudo", "cor_roupa": "bordo", "calca": "escura", "cor_calca": "preto"}},
	# Dawn — bloco 1 (04/12/2026): o prefeito idoso de barba branca; a Dadan grande e ruiva de cabelo cacheado; o Dogra baixo e o Magra alto e magro.
	"npc_woop_slap": {"corpo": "masculino", "tom": "claro", "aparencia": {"porte": "baixo_robusto", "cabelo": "curto", "cor_cabelo": "branco",
		"acc_rosto": "barba_cheia_bigode"}},
	"npc_garp": {"corpo": "masculino", "tom": "medio", "aparencia": {"porte": "musculoso", "cabelo": "curto", "cor_cabelo": "branco",
		"acc_rosto": "barba_curta", "acc_costas": "capa_marinha"}},
	# Shells Town pelas folhas do Codex (05/12/2026, art_src/references/shells_town_codex/npcs_rika_mae_coby.png): Coby de cabelo rosa volumoso,
	# óculos redondos e blusa de marinheiro (calça azul-marinho = `calca` da ficha); Rika de vestido vermelho e duas tranças castanhas, pequena;
	# a mãe de vestido vermelho, avental e lenço na cabeça.
	"npc_coby": {"corpo": "masculino", "tom": "claro", "aparencia": {"porte": "magro_alto", "cabelo": "cabelo_curto_volumoso", "cor_cabelo": "rosa",
		"acc_rosto": "oculos_coby", "roupa": "sailor", "calca": "escura", "cor_calca": "azul"}},
	"npc_rika": {"corpo": "feminino", "tom": "claro", "aparencia": {"porte": "baixo_robusto", "cabelo": "cabelo_duas_trancas_curtas", "cor_cabelo": "castanho",
		"roupa": "vestido_verao", "cor_roupa": "vermelho"}},
	# a mãe SEM o vestido do catálogo: a malha dele cobre o avental (vitrine de 05/12). Roupa lisa vermelha = `capa`/`calca` da ficha.
	"npc_mae_da_rika": {"corpo": "feminino", "tom": "claro", "aparencia": {"porte": "magro_alto", "cabelo": "cabelo_cacheado_lenco", "cor_cabelo": "castanho",
		"acc_tronco": "avental_branco"}},
	# Orange Town (10/12/2026; folha O5 do Codex pendente): a Nami de cabelo laranja curto e blusa listrada; o prefeito baixo, de barba
	# branca e ombreiras de armadura improvisada.
	"npc_nami_ot": {"corpo": "feminino", "tom": "claro", "aparencia": {"porte": "magro_alto", "cabelo": "cabelo_bob_chanel_franja", "cor_cabelo": "ruivo",
		"roupa": "listrada", "cor_roupa": "azul", "calca": "escura", "sapatos": "sandalia"}},
	"npc_boodle": {"corpo": "masculino", "tom": "medio", "aparencia": {"porte": "baixo_robusto", "cabelo": "curto", "cor_cabelo": "branco",
		"acc_cabeca": "elmo_boodle", "acc_rosto": "bigode_boodle", "acc_tronco": "couraca_boodle"}},
	"npc_nojiko": {"corpo": "feminino", "tom": "medio", "aparencia": {"porte": "magro_alto", "cabelo": "cabelo_curto_volumoso", "cor_cabelo": "azul",
		"acc_cabeca": "faixa_nojiko", "roupa": "listrada", "cor_roupa": "azul"}},
	"npc_genzo": {"corpo": "masculino", "tom": "claro", "aparencia": {"porte": "baixo_robusto", "cabelo": "curto", "cor_cabelo": "preto",
		"acc_cabeca": "quepe_genzo", "acc_rosto": "rosto_genzo"}},
	"npc_nami_arlong": {"corpo": "feminino", "tom": "claro", "aparencia": {"porte": "magro_alto", "cabelo": "cabelo_bob_chanel_franja", "cor_cabelo": "ruivo",
		"roupa": "listrada", "cor_roupa": "azul", "calca": "escura", "sapatos": "sandalia"}},
	"npc_ipponmatsu": {"corpo": "masculino", "tom": "claro", "aparencia": {"porte": "baixo_robusto", "cabelo": "curto", "cor_cabelo": "preto",
		"acc_rosto": "barba_cheia_bigode"}},
	"npc_crocus": {"corpo": "masculino", "tom": "claro", "aparencia": {"porte": "magro_alto", "cabelo": "cabelo_curto_volumoso", "cor_cabelo": "grisalho",
		"acc_rosto": "barba_cheia_bigode"}},
	"npc_igaram": {"corpo": "masculino", "tom": "claro", "aparencia": {"porte": "baixo_robusto", "cabelo": "cabelo_curto_volumoso", "cor_cabelo": "grisalho",
		"acc_rosto": "barba_cheia_bigode"}},
	"npc_cricket": {"corpo": "masculino", "tom": "claro", "aparencia": {"porte": "baixo_robusto", "cabelo": "cabelo_curto_volumoso", "cor_cabelo": "loiro",
		"acc_rosto": "barba_cheia_bigode"}},
	"npc_vivi": {"corpo": "feminino", "tom": "claro", "aparencia": {"porte": "magro_alto", "cabelo": "cabelo_longo_solto", "cor_cabelo": "azul",
		"roupa": "listrada", "cor_roupa": "branco"}},
	"npc_zeff": {"corpo": "masculino", "tom": "claro", "aparencia": {"porte": "baixo_robusto", "cabelo": "curto", "cor_cabelo": "loiro",
		"acc_cabeca": "toque_zeff", "acc_rosto": "bigode_zeff", "acc_pescoco": "dolma_zeff", "roupa": "chef"}},
	"npc_sanji_baratie": {"corpo": "masculino", "tom": "claro", "aparencia": {"porte": "magro_alto", "cabelo": "cabelo_sanji", "cor_cabelo": "loiro",
		"acc_rosto": "rosto_sanji", "acc_pescoco": "paleto_sanji", "calca": "escura", "cor_calca": "preto"}},
	"npc_usopp": {"corpo": "masculino", "tom": "medio", "aparencia": {"porte": "magro_alto", "cabelo": "cabelo_usopp", "cor_cabelo": "preto",
		"acc_cabeca": "bandana_usopp", "acc_rosto": "nariz_usopp", "acc_pescoco": "alcas_usopp"}},
	"npc_kaya": {"corpo": "feminino", "tom": "claro", "aparencia": {"porte": "magro_alto", "cabelo": "longo", "cor_cabelo": "loiro"}},
	"npc_merry": {"corpo": "masculino", "tom": "claro", "aparencia": {"porte": "magro_alto", "cabelo": "cabelo_merry", "cor_cabelo": "branco",
		"acc_cabeca": "chifres_merry", "acc_rosto": "bigode_merry", "acc_pescoco": "jabot_merry"}},
	"npc_dadan": {"corpo": "feminino", "tom": "medio", "aparencia": {"porte": "musculoso", "cabelo": "cacheado", "cor_cabelo": "ruivo"}},
	"npc_dogra": {"corpo": "masculino", "tom": "medio", "aparencia": {"porte": "baixo_robusto", "cabelo": "espetado", "cor_cabelo": "castanho"}},
	"npc_magra": {"corpo": "masculino", "tom": "claro", "aparencia": {"porte": "magro_alto", "cabelo": "careca", "oculos": "escuros"}},
	"npc_vendedor_cartas": {"corpo": "masculino", "tom": "moreno", "aparencia": {"cabelo": "curto", "cor_cabelo": "preto", "acc_rosto": "barba_curta"}},
	"npc_recrutador": {"corpo": "masculino", "tom": "medio", "aparencia": {"porte": "musculoso", "cabelo": "careca", "acc_rosto": "barba_curta"}},
	"npc_missao_bandidos": {"corpo": "masculino", "tom": "claro", "aparencia": {"cabelo": "curto", "cor_cabelo": "preto"}},
}
const PARTES_CAPA := ["Peito", "Abdomen", "Manga"]
const PARTES_CALCA := ["Coxa", "Canela"]


static func tem(tipo: String) -> bool:
	return APARENCIAS.has(tipo)


static func corpo(tipo: String) -> String:
	return str(APARENCIAS.get(tipo, {}).get("corpo", "masculino"))


static func tom(tipo: String) -> String:
	return str(APARENCIAS.get(tipo, {}).get("tom", "medio"))


## Aparência já normalizada para o catálogo (chave inválida cai em "original"), com as peças exclusivas de NPC
## (`aparencia_historia.gd` EXCLUSIVAS_DE_NPC: o Higuma).
static func aparencia(tipo: String) -> Dictionary:
	var A := load("res://src/player/aparencia_historia.gd")
	return A.normalizar_com_exclusivas(APARENCIAS.get(tipo, {}).get("aparencia", {}))


## Pinta a roupa lisa do corpo em caixas com as cores da ficha. Cada malha ganha MATERIAL PRÓPRIO (o do corpo é compartilhado entre os NPCs).
## `aparencia` (a do catálogo): quem veste uma ROUPA do catálogo não ganha a cor lisa da `capa` por cima, e quem escolhe calça ou cor de calça não
## ganha a `calca` (05/12/2026: com a cor lisa enfim aparecendo, o sobretudo bordô do Higuma virava liso). `barriga` (opcional) pinta só o
## abdome: o haramaki do Zoro.
static func vestir(modelo: Node3D, f: Dictionary, aparencia: Dictionary = {}) -> void:
	if modelo == null:
		return
	var com_roupa := str(aparencia.get("roupa", "original")) != "original"
	var com_calca := str(aparencia.get("calca", "original")) != "original" or str(aparencia.get("cor_calca", "original")) != "original"
	for mi in modelo.find_children("*", "MeshInstance3D", true, false):
		var nome := str(mi.name)
		var cor := Color.TRANSPARENT
		if nome == "Abdomen" and f.has("barriga"):
			cor = f["barriga"]
		elif nome in PARTES_CAPA and not com_roupa:
			cor = f.get("capa", Color.TRANSPARENT)
		elif nome in PARTES_CALCA and not com_calca:
			cor = f.get("calca", Color.TRANSPARENT)
		if cor.a <= 0.0:
			continue
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		# O corpo em caixas usa `material_override`, que no Godot VENCE o material por superfície: pintar só a superfície não
		# aparecia (04/12/2026, o "bug da roupa azul" dos moradores — docs/erros.md). Então a cor vai onde o material vale.
		if m.material_override != null:
			var dono: StandardMaterial3D = m.material_override.duplicate() if m.material_override is StandardMaterial3D else StandardMaterial3D.new()
			dono.albedo_color = cor
			dono.albedo_texture = null
			m.material_override = dono
			continue
		for s in m.mesh.get_surface_count():
			var original := m.get_active_material(s)
			var novo: StandardMaterial3D = original.duplicate() if original is StandardMaterial3D else StandardMaterial3D.new()
			novo.albedo_color = cor
			novo.albedo_texture = null            # a textura do corpo (pele/camisa) cobriria a cor lisa
			m.set_surface_override_material(s, novo)
