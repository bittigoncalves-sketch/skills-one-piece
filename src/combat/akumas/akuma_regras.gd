class_name AkumaRegras
extends RefCounted
# ============================================================================
#  YAMI YAMI, MORI MORI E RIKI RIKI — REGRAS (06/12/2026). Refeitas em código NATIVO (sem Skills Builder), no molde da Suna/Magu: `AkumaNativa`
#  (controle), `AkumaEfeito` (o golpe), `AkumaAcerto` (dano/puxão), `AkumaVisual` (partículas, shader, som). Números PROVISÓRIOS: o dono confirma no playtest.
#
#  Regras do dono (kits de 06 e 09/12): Z investida · X projétil · C ataque em área · V ultimate em área; tremor de tela, VFX e som em todas.
#  13/12: as dez frutas de 12/12 saíram dessa regra — `tipo: "golpe"` = classe própria em `golpes/frutas/`, com as teclas que o mod oferece.
#  Dano na escala da Suna (inimigo comum 250 de vida; a campanha ainda aplica ×0,5 a todas as frutas).
#  Chaves de cada golpe:  tipo  investida | projetil | campo | pulsos  (ver `AkumaEfeito`).
# ============================================================================

const FRUTAS: Array[String] = ["yami_yami", "mori_mori", "riki_riki", "pika_pika", "mero_mero", "inu_inu_wolf", "inu_inu_okuchi_no_makami",
	"neko_neko_leopard", "neko_neko_sabertiger", "uo_uo_seiryu",
	"ryu_ryu_brachiosaurus", "ryu_ryu_pachycephalosaurus", "ryu_ryu_pteranodon",
	"aro_aro", "supa_supa", "batto_batto", "imu",
	"atsu_atsu", "gasu_gasu", "susu_susu", "yuki_yuki"]

const COR := {
	"yami_yami": [Color("9b30ff"), Color("07010f")],      # violeta luminoso / quase preto (folha do Codex)
	"mori_mori": [Color("b6f01c"), Color("8a5a2b")],      # verde-amarelado / madeira
	"riki_riki": [Color("ff5a3c"), Color("6b6258")],      # vermelho-laranja / pedra
	"pika_pika": [Color("ffe98a"), Color("ffffff")],      # ouro-claro / branco (luz)
	"mero_mero": [Color("ff4fa8"), Color("ffd1ec")],      # rosa-choque / rosa-pálido (amor)
	"inu_inu_wolf": [Color("8fb4ff"), Color("5a4a3a")],   # azul-lunar / pelagem
	"inu_inu_okuchi_no_makami": [Color("7fe0ff"), Color("ff8a3c")],   # gelo / chama (o deus-lobo de Yamato)
	"neko_neko_leopard": [Color("ffb02e"), Color("2b1a0e")],          # âmbar / rosetas escuras (Lucci)
	"neko_neko_sabertiger": [Color("f2ead0"), Color("c0392b")],       # marfim das presas / vermelho das listras
	"uo_uo_seiryu": [Color("39c6ff"), Color("ffd34d")],               # azul do dragão-azure / ouro do vajra e do trovão (Kaido)
	"ryu_ryu_brachiosaurus": [Color("8fa05f"), Color("d98e5c")],      # oliva das placas / cobre das fitas (folha do Codex 12/12: 6D7650, 7C8B8C, A76B48, realçadas p/ emissão)
	"ryu_ryu_pachycephalosaurus": [Color("a35f93"), Color("d7c8b3")], # ameixa do crânio / osso das placas (folha do Codex: 744C68, D7C8B3, C57B6D)
	"ryu_ryu_pteranodon": [Color("d2704f"), Color("d7c4a2")],         # ferrugem das penas / creme (folha do Codex: A85D45, 30363B, D7C4A2)
	# Lote 3a (12/12/2026), paletas das folhas do Codex (art_src/codex_frutas/<id>/), realçadas para emissão.
	"aro_aro": [Color("e85a55"), Color("f3e6cf")],                    # coral / marfim (setas)
	"supa_supa": [Color("eef0e4"), Color("a9b7bc")],                  # fio branco / aço (lâminas)
	"batto_batto": [Color("cf8297"), Color("9a3d62")],                # rosa-morcego / carmim
	"imu": [Color("c23346"), Color("0b0710")],
	# Frutas do Codex, lote 1 (18/12/2026)
	"atsu_atsu": [Color("ffd23a"), Color("ff6214")],
	"gasu_gasu": [Color("c46bff"), Color("7b2fb5")],
	"susu_susu": [Color("b88be0"), Color("3a2440")],
	"yuki_yuki": [Color("dff6ff"), Color("5aa9e6")],                        # carmim / vazio
}

## Passiva de fruta (Riki: corpo ×1,3, dano ×1,25, defesa 0,8 = recebe 1/0,8 do dano; pedido do dono 06/12). Vazia = sem passiva.
const PASSIVA := {"riki_riki": {"escala": 1.3, "dano": 1.25, "defesa": 0.8}}

## Número de cada golpe (a chave da recarga no controlador; fora da faixa 1–60 do mod para não colidir).
const NUMERO := {
	"yami_yami": {"Z": 1311, "X": 1312, "C": 1313, "V": 1314},
	"mori_mori": {"Z": 1321, "X": 1322, "C": 1323, "V": 1324},
	"riki_riki": {"Z": 1331, "X": 1332, "C": 1333, "V": 1334},
	"pika_pika": {"Z": 1341, "X": 1342, "C": 1343, "V": 1344},
	"mero_mero": {"Z": 1351, "X": 1352, "C": 1353, "V": 1354},
	"inu_inu_wolf": {"Z": 1361, "X": 1362, "C": 1363, "V": 1364},
	"inu_inu_okuchi_no_makami": {"Z": 1371, "X": 1372, "C": 1373, "V": 1374},
	"neko_neko_leopard": {"Z": 1381, "X": 1382, "C": 1383, "V": 1384, "B": 1385},
	"neko_neko_sabertiger": {"Z": 1391, "X": 1392, "C": 1393, "V": 1394},
	"uo_uo_seiryu": {"Z": 1401, "X": 1402, "C": 1403, "V": 1404, "B": 1405, "N": 1406},
	"ryu_ryu_brachiosaurus": {"Z": 1411, "X": 1412, "C": 1413, "V": 1414},
	"ryu_ryu_pachycephalosaurus": {"Z": 1421, "X": 1422, "C": 1423},
	"ryu_ryu_pteranodon": {"Z": 1431, "X": 1432},
	"aro_aro": {"Z": 1441, "X": 1442},
	"supa_supa": {"Z": 1461, "X": 1462, "C": 1463, "V": 1464},
	"batto_batto": {"Z": 1471, "X": 1472, "C": 1473, "V": 1474, "B": 1475},
	"imu": {"Z": 1491},
	"atsu_atsu": {"Z": 1501, "X": 1502, "C": 1503, "F": 1504},
	"gasu_gasu": {"Z": 1511, "X": 1512, "C": 1513, "F": 1514},
	"susu_susu": {"Z": 1521, "X": 1522, "C": 1523, "F": 1524},
	"yuki_yuki": {"Z": 1531, "X": 1532, "C": 1533, "F": 1534},
}

const GOLPES := {
	# ------------------------------------------------------------------ FRUTAS DO CODEX, lote 1 (18/12/2026). Alcances medidos no GLB (×1,4).
	# Logia sem intangibilidade (decisão do dono): a Forma Gasosa dá velocidade e defesa.
	"atsu_atsu": {
		"Z": {"nome": "Explosão Térmica", "custo": 14.0, "recarga": 4.0, "tipo": "golpe",
			"codex": {"forma": "linha", "t0": 0.55, "t1": 1.2, "alcance": 5.4, "raio": 1.2, "dano": 55.0, "empurra": 2.5, "queimar": [6.0, 3.0]}},
		"X": {"nome": "Lâmina Incandescente", "custo": 16.0, "recarga": 5.0, "tipo": "golpe",
			"codex": {"forma": "arco", "t0": 0.6, "t1": 1.2, "raio": 3.6, "graus": 150.0, "dano": 85.0}},
		"C": {"nome": "Campo de Superaquecimento", "custo": 30.0, "recarga": 12.0, "tipo": "golpe",
			"codex": {"forma": "area", "t0": 0.5, "t1": 1.0, "ate": 2.0, "raio": 3.9, "dano": 50.0, "tique": 0.5, "dano_tique": 14.0, "preso": 1.6}},
		"F": {"nome": "Corpo de Calor", "custo": 35.0, "recarga": 20.0, "tipo": "golpe",
			"codex": {"forma": "forma", "dur": 10.0, "andar": 1.35, "defesa": 0.8, "forca": 1.2, "pose": 0.9, "volta": 1.1}},
	},
	"gasu_gasu": {
		"Z": {"nome": "Nuvem Tóxica", "custo": 16.0, "recarga": 6.0, "tipo": "golpe",
			"codex": {"forma": "linha", "t0": 0.6, "t1": 1.5, "ate": 1.8, "alcance": 6.5, "raio": 1.4, "dano": 30.0, "tique": 0.35, "dano_tique": 12.0}},
		"X": {"nome": "Explosão Gasosa", "custo": 20.0, "recarga": 7.0, "tipo": "golpe",
			"codex": {"forma": "area", "t0": 0.85, "t1": 1.05, "centro": 4.1, "raio": 2.2, "dano": 95.0, "empurra": 3.0}},
		"C": {"nome": "Paralisia Asfixiante", "custo": 28.0, "recarga": 12.0, "tipo": "golpe",
			"codex": {"forma": "area", "t0": 0.6, "t1": 0.9, "ate": 1.9, "centro": 3.7, "raio": 1.9, "dano": 20.0, "tique": 0.4, "dano_tique": 12.0, "lento": [0.45, 3.0], "preso": 1.6}},
		"F": {"nome": "Forma Gasosa", "custo": 30.0, "recarga": 20.0, "tipo": "golpe",
			"codex": {"forma": "forma", "dur": 8.0, "andar": 1.5, "defesa": 0.7}},
	},
	"susu_susu": {
		"Z": {"nome": "Nuvem de Fuligem", "custo": 14.0, "recarga": 5.0, "tipo": "golpe",
			"codex": {"forma": "linha", "t0": 0.6, "t1": 1.5, "ate": 1.7, "alcance": 6.5, "raio": 1.4, "dano": 45.0, "empurra": 2.5, "prender": 0.9}},
		"X": {"nome": "Corvos de Fuligem", "custo": 20.0, "recarga": 7.0, "tipo": "golpe",
			"codex": {"forma": "corvos", "t0": 0.95, "n": 6, "passo": 0.12, "alcance": 6.5, "graus": 90.0, "dano": 18.0}},
		"C": {"nome": "Cúpula de Sufocação", "custo": 28.0, "recarga": 13.0, "tipo": "golpe",
			"codex": {"forma": "area", "t0": 0.8, "t1": 1.3, "ate": 2.0, "centro": 3.8, "raio": 4.1, "dano": 15.0, "tique": 0.4, "dano_tique": 8.0, "lento": [0.5, 3.0], "preso": 1.6}},
		"F": {"nome": "Corpo de Fuligem", "custo": 30.0, "recarga": 20.0, "tipo": "golpe",
			"codex": {"forma": "forma", "dur": 10.0, "andar": 1.3, "defesa": 0.75, "forca": 1.1}},
	},
	"yuki_yuki": {
		"Z": {"nome": "Rajada de Neve", "custo": 14.0, "recarga": 4.0, "tipo": "golpe",
			"codex": {"forma": "linha", "t0": 0.55, "t1": 1.2, "ate": 1.5, "alcance": 6.8, "raio": 1.1, "dano": 50.0, "lento": [0.6, 2.5]}},
		"X": {"nome": "Pilar Congelante", "custo": 24.0, "recarga": 10.0, "tipo": "golpe",
			"codex": {"forma": "area", "t0": 1.0, "t1": 1.15, "centro": 3.4, "raio": 2.7, "dano": 70.0, "prender": 2.2}},
		"C": {"nome": "Nevasca", "custo": 30.0, "recarga": 13.0, "tipo": "golpe",
			"codex": {"forma": "area", "t0": 0.6, "t1": 1.0, "ate": 2.0, "raio": 4.1, "dano": 20.0, "tique": 0.4, "dano_tique": 12.0, "lento": [0.55, 2.0], "preso": 1.6}},
		"F": {"nome": "Forma de Neve", "custo": 30.0, "recarga": 20.0, "tipo": "golpe",
			"codex": {"forma": "forma", "dur": 10.0, "andar": 1.3, "defesa": 0.75, "forca": 1.1}},
	},
	# ------------------------------------------------------------------ YAMI: escuridão, gravidade, buracos negros
	"yami_yami": {
		"Z": {"nome": "Mergulho nas Trevas", "custo": 12.0, "recarga": 4.0, "tipo": "investida", "distancia": 11.0, "velocidade": 28.0, "dano": 60.0,
			"puxar": 12.0, "tremor": [0.35, 0.5], "som": "dash"},
		# X (09/12/2026): SEGURAR carrega a esfera na palma (até `carga_max` s); ela suga o inimigo mais próximo em `atracao_blocos` blocos e absorve (espaguetifica) todo
		# dano que atingiria o usuário; soltar dispara — o inimigo e o dano absorvido saem junto e são liberados no impacto. `absorve_max` limita a carga absorvida.
		"X": {"nome": "Esfera Negra", "custo": 18.0, "recarga": 8.0, "tipo": "esfera", "carga_max": 2.0, "carga_min": 0.25, "atracao_blocos": 50.0, "atracao_vel": 16.0,
			"velocidade": 22.0, "raio": 1.2, "vida": 3.0, "explosao": 9.0, "dano": 110.0, "absorve_max": 900.0, "tremor": [0.35, 0.5], "som": "whoosh"},
		# C (09/12/2026): SEGURAR espalha a massa negra pelo solo (`expansao` m/s até `raio`, máx. `duracao` s); soltar libera tudo para cima. Gravidade ×(1+extra) dentro.
		"C": {"nome": "Pântano Negro", "custo": 30.0, "recarga": 14.0, "tipo": "pantano", "duracao": 7.0, "raio": 18.0, "expansao": 4.5, "tique": 0.4, "dano_tique": 14.0,
			"teto": 160.0, "gravidade_extra": 2.0, "atracao": 10.0, "afunda_blocos": 160, "lote": 6, "liberta_blocos": 220, "impulso_subida": 24.0,
			"tremor": [0.3, 7.0], "tremor_fim": [0.9, 0.8], "som": "whoosh"},
		"V": {"nome": "Singularidade", "custo": 60.0, "recarga": 24.0, "tipo": "campo", "frente": 0.0, "raio": 15.0, "duracao": 5.4, "puxar": 20.0, "blocos": 260,
			"tique": 0.4, "dano_tique": 16.0, "teto": 140.0, "fim_raio": 12.0, "fim_dano": 140.0, "tremor": [0.5, 5.4], "tremor_fim": [1.0, 0.8], "som": "whoosh"},
	},
	# ------------------------------------------------------------------ MORI: árvores e florestas
	"mori_mori": {
		"Z": {"nome": "Investida de Raízes", "custo": 12.0, "recarga": 4.0, "tipo": "investida", "distancia": 10.0, "velocidade": 26.0, "dano": 55.0,
			"lento": [0.45, 1.5], "empurrao": 5.0, "tremor": [0.3, 0.4], "som": "dash"},
		"X": {"nome": "Estacas de Madeira", "custo": 16.0, "recarga": 5.0, "tipo": "projetil", "quantidade": 5, "abertura": 10.0, "velocidade": 34.0, "raio": 0.6,
			"vida": 1.8, "gravidade": 0.0, "explosao": 1.2, "dano": 40.0, "tremor": [0.18, 0.3], "som": "snap"},
		"C": {"nome": "Floresta Viva", "custo": 28.0, "recarga": 11.0, "tipo": "campo", "frente": 6.5, "raio": 6.5, "duracao": 3.0, "prender": true, "lento": [0.25, 0.6],
			"tique": 0.4, "dano_tique": 11.0, "teto": 70.0, "tremor": [0.3, 0.45], "som": "whoosh"},      # tremor só no DISPARO (09/12/2026, relatório do dono); era [0,22 × 3,0 s] durante o campo todo
		"V": {"nome": "Bosque Colossal", "custo": 60.0, "recarga": 24.0, "tipo": "campo", "frente": 0.0, "raio": 14.0, "duracao": 5.0, "prender": true, "lento": [0.15, 0.6],
			"tique": 0.4, "dano_tique": 13.0, "teto": 110.0, "fim_raio": 13.0, "fim_dano": 120.0, "tremor": [0.5, 0.5], "som": "whoosh"},      # tremor só no DISPARO (09/12/2026); sem tremor sustentado nem no fechamento (era [0,35 × 5 s] + fim [0,9 × 0,7 s])
	},
	# ------------------------------------------------------------------ RIKI: força bruta
	"riki_riki": {
		"Z": {"nome": "Investida de Ombro", "custo": 12.0, "recarga": 4.0, "tipo": "investida", "distancia": 9.0, "velocidade": 24.0, "dano": 75.0,
			"atirar": 16.0, "tremor": [0.5, 0.4], "som": "dash"},
		"X": {"nome": "Arremesso de Bloco", "custo": 18.0, "recarga": 6.0, "tipo": "projetil", "quantidade": 1, "abertura": 0.0, "velocidade": 28.0, "raio": 1.1,
			"vida": 2.5, "gravidade": 8.0, "explosao": 4.0, "dano": 100.0, "atirar": 12.0, "blocos": 6, "atraso": 0.55, "tremor": [0.4, 0.4], "som": "cannon"},
		"C": {"nome": "Pisão", "custo": 26.0, "recarga": 10.0, "tipo": "pulsos", "pulsos": [{"t": 0.4, "raio": 6.5, "dano": 90.0, "atirar": 14.0, "tremor": [0.7, 0.6]}],
			"som": "impact"},
		"V": {"nome": "Terremoto de Força", "custo": 55.0, "recarga": 22.0, "tipo": "pulsos", "pulsos": [
			{"t": 0.8, "raio": 9.0, "dano": 80.0, "atirar": 14.0, "tremor": [0.8, 0.7]},
			{"t": 1.6, "raio": 13.0, "dano": 110.0, "atirar": 18.0, "tremor": [1.0, 0.9]}], "som": "impact"},
	},
	# ------------------------------------------------------------------ KITS NOVOS (09/12/2026, relatório de teste: "pika pika precisa ser refeita", "mero mero remake completo",
	# "recriar inu inu por completo"). Mesmo molde de dados das três acima; nomes dos golpes do mangá/anime. Números PROVISÓRIOS (playtest).
	# PIKA — luz: tudo rápido, fino e de longa distância; o V é o clarão que cega e fere em área enorme.
	"pika_pika": {
		"Z": {"nome": "Ama no Habakiri", "custo": 12.0, "recarga": 3.5, "tipo": "investida", "distancia": 18.0, "velocidade": 62.0, "dano": 70.0,
			"empurrao": 6.0, "tremor": [0.3, 0.3], "som": "dash"},
		"X": {"nome": "Yasakani no Magatama", "custo": 20.0, "recarga": 6.0, "tipo": "projetil", "quantidade": 9, "abertura": 16.0, "velocidade": 70.0, "raio": 0.35,
			"vida": 0.8, "gravidade": 0.0, "explosao": 1.6, "dano": 34.0, "tremor": [0.2, 0.3], "som": "snap"},
		"C": {"nome": "Yata no Kagami", "custo": 30.0, "recarga": 12.0, "tipo": "campo", "frente": 8.0, "raio": 7.0, "duracao": 3.5, "lento": [0.3, 0.8],
			"tique": 0.4, "dano_tique": 12.0, "teto": 90.0, "tremor": [0.3, 0.4], "som": "whoosh"},
		"V": {"nome": "Amaterasu", "custo": 62.0, "recarga": 24.0, "tipo": "campo", "frente": 0.0, "raio": 20.0, "duracao": 4.0, "lento": [0.4, 0.8],
			"tique": 0.4, "dano_tique": 18.0, "teto": 140.0, "fim_raio": 16.0, "fim_dano": 190.0, "tremor": [0.6, 0.5], "tremor_fim": [1.0, 0.8], "som": "impact"},
	},
	# MERO — amor: controla o inimigo (lento forte = "petrificado") em vez de só ferir; golpes de curto alcance e alto efeito.
	"mero_mero": {
		"Z": {"nome": "Perfume Femur", "custo": 12.0, "recarga": 4.0, "tipo": "investida", "distancia": 10.0, "velocidade": 30.0, "dano": 80.0,
			"lento": [0.15, 2.5], "empurrao": 4.0, "tremor": [0.35, 0.4], "som": "dash"},
		"X": {"nome": "Love Beam", "custo": 20.0, "recarga": 7.0, "tipo": "projetil", "quantidade": 1, "abertura": 0.0, "velocidade": 44.0, "raio": 0.7,
			"vida": 1.4, "gravidade": 0.0, "explosao": 3.0, "dano": 95.0, "lento": [0.1, 3.0], "tremor": [0.25, 0.3], "som": "snap"},
		"C": {"nome": "Slave Arrow", "custo": 28.0, "recarga": 10.0, "tipo": "projetil", "quantidade": 7, "abertura": 22.0, "velocidade": 46.0, "raio": 0.45,
			"vida": 1.2, "gravidade": 0.0, "explosao": 1.5, "dano": 44.0, "lento": [0.4, 1.5], "tremor": [0.25, 0.3], "som": "snap"},
		"V": {"nome": "Mero Mero Mellow", "custo": 60.0, "recarga": 24.0, "tipo": "campo", "frente": 0.0, "raio": 13.0, "duracao": 5.0, "prender": true, "lento": [0.1, 0.8],
			"tique": 0.4, "dano_tique": 14.0, "teto": 120.0, "fim_raio": 11.0, "fim_dano": 110.0, "tremor": [0.5, 0.5], "som": "whoosh"},
	},
	# INU INU (Lobo) — Zoan predador: mordida, garras em leque, uivo que assusta (lento) e matilha.
	"inu_inu_wolf": {
		"Z": {"nome": "Mordida Lupina", "custo": 12.0, "recarga": 3.5, "tipo": "investida", "distancia": 12.0, "velocidade": 34.0, "dano": 85.0,
			"empurrao": 5.0, "tremor": [0.4, 0.35], "som": "dash"},
		"X": {"nome": "Garras em Leque", "custo": 18.0, "recarga": 5.0, "tipo": "projetil", "quantidade": 3, "abertura": 8.0, "velocidade": 40.0, "raio": 0.55,
			"vida": 1.0, "gravidade": 0.0, "explosao": 1.4, "dano": 48.0, "tremor": [0.25, 0.3], "som": "snap"},
		"C": {"nome": "Uivo da Lua", "custo": 28.0, "recarga": 11.0, "tipo": "campo", "frente": 0.0, "raio": 12.0, "duracao": 3.0, "lento": [0.35, 0.8],
			"tique": 0.4, "dano_tique": 10.0, "teto": 70.0, "tremor": [0.4, 0.5], "som": "whoosh"},
		"V": {"nome": "Matilha Selvagem", "custo": 58.0, "recarga": 22.0, "tipo": "campo", "frente": 8.0, "raio": 14.0, "duracao": 5.0, "lento": [0.3, 0.6],
			"tique": 0.4, "dano_tique": 15.0, "teto": 110.0, "fim_raio": 12.0, "fim_dano": 130.0, "tremor": [0.5, 0.5], "som": "impact"},
	},
	# INU INU (Okuchi no Makami) — Mítica do deus-lobo: bagua de trovão, ondas de gelo e nuvens de chama.
	"inu_inu_okuchi_no_makami": {
		"Z": {"nome": "Raimei Hakke", "custo": 14.0, "recarga": 4.0, "tipo": "investida", "distancia": 11.0, "velocidade": 30.0, "dano": 105.0,
			"atirar": 14.0, "tremor": [0.5, 0.4], "som": "dash"},
		"X": {"nome": "Onda de Hakke", "custo": 20.0, "recarga": 6.0, "tipo": "projetil", "quantidade": 1, "abertura": 0.0, "velocidade": 30.0, "raio": 1.0,
			"vida": 2.0, "gravidade": 0.0, "explosao": 4.0, "dano": 120.0, "atirar": 10.0, "tremor": [0.4, 0.4], "som": "cannon"},
		"C": {"nome": "Hakke de Gelo", "custo": 30.0, "recarga": 12.0, "tipo": "campo", "frente": 7.0, "raio": 8.0, "duracao": 3.5, "prender": true, "lento": [0.2, 0.6],
			"tique": 0.4, "dano_tique": 13.0, "teto": 90.0, "tremor": [0.3, 0.45], "som": "whoosh"},
		"V": {"nome": "Nuvens de Chama", "custo": 62.0, "recarga": 24.0, "tipo": "campo", "frente": 0.0, "raio": 16.0, "duracao": 5.0, "lento": [0.5, 0.6],
			"tique": 0.4, "dano_tique": 18.0, "teto": 130.0, "fim_raio": 14.0, "fim_dano": 160.0, "tremor": [0.6, 0.5], "tremor_fim": [1.0, 0.8], "som": "impact"},
	},
	# ------------------------------------------------------------------ LOTE 1 DE ZOANS (12/12/2026, meta "identidade visual das frutas do Mine Piece"). Números PROVISÓRIOS (playtest).
	# NEKO LEOPARD — velocidade e cortes de ar: tudo rápido, fino e em leque; o V é a rajada dos seis reis.
	"neko_neko_leopard": {
		"Z": {"nome": "Pistola de Garra", "custo": 22.0, "recarga": 2.0, "tipo": "golpe"},
		"X": {"nome": "Chute Tempestade", "custo": 38.0, "recarga": 4.5, "tipo": "golpe"},
		"C": {"nome": "Rankyaku: Pássaro da Vitória", "custo": 70.0, "recarga": 9.0, "tipo": "golpe"},
		"V": {"nome": "Pistola de Mão", "custo": 60.0, "recarga": 7.0, "tipo": "golpe", "segurar": true, "carga_max": 0.7},
		"B": {"nome": "Pistola dos Seis Reis", "custo": 110.0, "recarga": 16.0, "tipo": "golpe"},
	},
	# NEKO SABERTIGER — presas: mordida pesada, manchas em leque, presas gêmeas e o clarão dos dentes.
	"neko_neko_sabertiger": {
		"Z": {"nome": "Pistola de Dedo", "custo": 25.0, "recarga": 2.5, "tipo": "golpe"},
		"X": {"nome": "Pistola de Dedo: Manchas", "custo": 55.0, "recarga": 6.0, "tipo": "golpe", "segurar": true, "carga_max": 1.35},
		"C": {"nome": "Pistola de Presas", "custo": 48.0, "recarga": 5.5, "tipo": "golpe"},
		"V": {"nome": "Clarão das Presas", "custo": 80.0, "recarga": 10.0, "tipo": "golpe"},
	},
	# UO UO (Dragão Azure) — Zoan mítico de força bruta: trovão, vajra, vendaval e o sopro destruidor.
	"uo_uo_seiryu": {
		"Z": {"nome": "Bagua do Trovão", "custo": 55.0, "recarga": 5.0, "tipo": "golpe"},
		"X": {"nome": "Flecha Vajra", "custo": 50.0, "recarga": 6.0, "tipo": "golpe"},
		"C": {"nome": "Vendaval Demolidor", "custo": 70.0, "recarga": 9.0, "tipo": "golpe"},
		"V": {"nome": "Sopro Destruidor", "custo": 90.0, "recarga": 12.0, "tipo": "golpe", "segurar": true, "carga_max": 1.9},
		"B": {"nome": "Ragnaraku dos Três Mundos", "custo": 110.0, "recarga": 16.0, "tipo": "golpe"},
		"N": {"nome": "Soberania Ikoku", "custo": 150.0, "recarga": 24.0, "tipo": "golpe", "segurar": true, "carga_max": 1.4},
	},
	# LOTE 2 DE ZOANS (12/12/2026): os três dinossauros Ryu Ryu. Brachio = peso e alcance; Pachy = crânio e meteoros; Ptera = céu e penas. Z/X do mod; C/V do Ptera são autorais (o mod só tem 2).
	"ryu_ryu_brachiosaurus": {
		"Z": {"nome": "Bomba Braquio", "custo": 85.0, "recarga": 11.0, "tipo": "golpe"},
		"X": {"nome": "Raio Café Negro", "custo": 65.0, "recarga": 8.0, "tipo": "golpe", "segurar": true, "carga_max": 4.0, "parado": true},
		"C": {"nome": "Lançador Braquio", "custo": 75.0, "recarga": 10.0, "tipo": "golpe"},
		"V": {"nome": "Queen Cintilante", "custo": 90.0, "recarga": 13.0, "tipo": "golpe"},
	},
	"ryu_ryu_pachycephalosaurus": {
		"Z": {"nome": "Cabeçada", "custo": 20.0, "recarga": 2.0, "tipo": "golpe"},
		"X": {"nome": "Morteiro da Ulti", "custo": 50.0, "recarga": 6.0, "tipo": "golpe", "segurar": true, "carga_max": 0.75},
		"C": {"nome": "Meteoro da Ulti", "custo": 85.0, "recarga": 12.0, "tipo": "golpe"},
	},
	"ryu_ryu_pteranodon": {
		"Z": {"nome": "Arqueiro Imperial", "custo": 60.0, "recarga": 7.0, "tipo": "golpe"},
		"X": {"nome": "Flechas e Fundas Imperiais", "custo": 70.0, "recarga": 9.0, "tipo": "golpe", "segurar": true, "carga_max": 1.35, "parado": false},
	},
	# LOTE 3a — PARAMÉCIAS SEM MECÂNICA ÚNICA (12/12/2026): Aro, Supa, Batto, Imu. Nomes do mod onde há; C/V que o mod não tem são autorais. Kiro (peso), Horo (fantasmas) e Soru (almas/raio)
	# ficam FORA: recomendação do Codex — preservar a mecânica original e só trocar a apresentação (ver docs/CHECKPOINT_IDENTIDADE_FRUTAS.md).
	"aro_aro": {       # golpes próprios (13/12/2026, plano do Codex): `golpes/frutas/aro_aro.gd`
		"Z": {"nome": "Seta Vetorial", "custo": 40.0, "recarga": 4.0, "tipo": "golpe", "segurar": true, "carga_max": 0.8},
		"X": {"nome": "Combo de Duas Setas", "custo": 75.0, "recarga": 7.0, "tipo": "golpe"},
	},
	"supa_supa": {
		"Z": {"nome": "Corte Projetado", "custo": 35.0, "recarga": 3.5, "tipo": "golpe"},
		"X": {"nome": "Patinação Atômica", "custo": 45.0, "recarga": 5.0, "tipo": "golpe", "segurar": true, "carga_max": 1.38, "parado": false},
		"C": {"nome": "Margarida Cortante", "custo": 65.0, "recarga": 7.0, "tipo": "golpe"},
		"V": {"nome": "Ruptura Cruzada", "custo": 95.0, "recarga": 12.0, "tipo": "golpe"},
	},
	"batto_batto": {
		"Z": {"nome": "Pistola de Dedo", "custo": 18.0, "recarga": 1.5, "tipo": "golpe"},
		"X": {"nome": "Chute Tempestade", "custo": 35.0, "recarga": 4.0, "tipo": "golpe"},
		"C": {"nome": "Pistola de Dedo Voadora", "custo": 38.0, "recarga": 5.0, "tipo": "golpe"},
		"V": {"nome": "Arte de Papel: Pós-imagem", "custo": 45.0, "recarga": 9.0, "tipo": "golpe"},
		"B": {"nome": "Me perdoe...♡", "custo": 65.0, "recarga": 12.0, "tipo": "golpe"},
	},
	"imu": {
		"Z": {"nome": "Flecha do Demônio", "custo": 65.0, "recarga": 6.0, "tipo": "golpe", "segurar": true, "carga_max": 1.0},
	},
}


static func contem(fruta_id: String) -> bool:
	return GOLPES.has(fruta_id)


static func golpe(fruta_id: String, tecla: String) -> Dictionary:
	return (GOLPES.get(fruta_id, {}) as Dictionary).get(tecla, {})


static func numero(fruta_id: String, tecla: String) -> int:
	return int((NUMERO.get(fruta_id, {}) as Dictionary).get(tecla, 0))


static func cores(fruta_id: String) -> Array:
	return COR.get(fruta_id, [Color.WHITE, Color.BLACK])


static func passiva(fruta_id: String) -> Dictionary:
	return PASSIVA.get(fruta_id, {})


## Teto do dano de tique por alvo (um alvo preso o campo todo não passa disso).
static func permitido(ja_tomado: float, quanto: float, teto: float) -> float:
	return clampf(teto - ja_tomado, 0.0, quanto)
