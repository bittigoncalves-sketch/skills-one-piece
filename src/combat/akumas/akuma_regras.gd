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
	"atsu_atsu", "gasu_gasu", "susu_susu", "yuki_yuki",
	"bara_bara", "mochi_mochi", "noro_noro", "numa_numa", "ori_ori", "oto_oto", "shiro_shiro",
	"bomu_bomu", "bisu_bisu", "gomu_gomu", "hito_hito_daibutsu", "horo_horo", "kage_kage", "nikyu_nikyu", "ope_ope", "soru_soru", "tori_tori_phoenix", "uta_uta"]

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
	"yuki_yuki": [Color("dff6ff"), Color("5aa9e6")],
	"bara_bara": [Color("ff6f7d"), Color("8fd3ff")],
	"mochi_mochi": [Color("fff0e2"), Color("e8b7c4")],
	"noro_noro": [Color("ff77c8"), Color("b04fa0")],
	"numa_numa": [Color("9a8f4a"), Color("4b4526")],
	"ori_ori": [Color("8a6bff"), Color("2b2b36")],
	"oto_oto": [Color("ffd86b"), Color("54d6ff")],
	"shiro_shiro": [Color("d8d2c4"), Color("7d8aa0")],
	# Frutas que tinham ficado em branco (23/12/2026), docs/frutas/FRUTAS_SEM_KIT_23_12.md
	"bomu_bomu": [Color("ff8a3c"), Color("3a2a24")],
	"bisu_bisu": [Color("e0a25a"), Color("8a5525")],
	"gomu_gomu": [Color("ff5a4a"), Color("e0a479")],
	"hito_hito_daibutsu": [Color("ffcf45"), Color("b8791c")],
	"horo_horo": [Color("e7c9ff"), Color("ff8ac8")],
	"kage_kage": [Color("8a4dff"), Color("0c0712")],
	"nikyu_nikyu": [Color("ff9ec0"), Color("dff4ff")],
	"ope_ope": [Color("6fd6ff"), Color("1e3a6e")],
	"soru_soru": [Color("ff8ac8"), Color("ffb52e")],
	"tori_tori_phoenix": [Color("35b8ff"), Color("ffd84a")],
	"uta_uta": [Color("ff7a9e"), Color("ffd84a")],
	"ocean_man": [Color("4be3e8"), Color("0d5c8c")],                          # turquesa / azul fundo (Stand)
	"the_world": [Color("ffd23f"), Color("c98608")],                          # ouro (Stand)
	"hierophant_green": [Color("5dffa0"), Color("148a48")],                   # esmeralda (Stand)
	"magicians_red": [Color("ff8a2a"), Color("a81f1a")],                      # Stands da lista 5 (24/12)
	"silver_chariot": [Color("eaf4ff"), Color("7f8b99")],
	"star_platinum": [Color("a78cf0"), Color("523c92")],
	"emperor": [Color("ffd75a"), Color("7d6fb0")],
	"sex_pistols": [Color("ffd23f"), Color("6a3fa0")],
	"aerosmith": [Color("ffb347"), Color("c33a2c")],
	"cream": [Color("9a5cff"), Color("35104f")],
	"white_album": [Color("e6f7ff"), Color("6fb9e6")],
}

## Passiva de fruta (Riki: corpo ×1,3, dano ×1,25, defesa 0,8 = recebe 1/0,8 do dano; pedido do dono 06/12). Vazia = sem passiva.
const PASSIVA := {"riki_riki": {"escala": 1.3, "dano": 1.25, "defesa": 0.8}}

## Golpes de vários acertos: enquanto a tecla está presa, o trecho [de, até] (s do golpe) se repete (23/12/2026, pedido do dono).
## O trecho repetido gasta energia por segundo na proporção do custo da técnica (`CANAL_CUSTO`), então a energia é o limite.
const CANAL_CUSTO := 0.6
const CANAL := {
	"the_world": {"X": [0.05, 0.58], "C": [0.58, 1.98]},
	"hierophant_green": {"Z": [0.14, 0.6]},
	"silver_chariot": {"C": [0.58, 1.98]},
	"star_platinum": {"X": [0.58, 1.98]},
	"emperor": {"X": [0.2, 1.1]},
	"aerosmith": {"X": [0.37, 1.57]},
	"ocean_man": {"X": [0.6, 1.43], "C": [0.667, 2.0]},
	"mochi_mochi": {"V": [1.4, 2.9]},
	"gomu_gomu": {"X": [1.12, 2.12]},
	"nikyu_nikyu": {"X": [0.54, 1.53]},
	"mero_mero": {"C": [0.8, 1.604]},
	"bara_bara": {"Z": [0.45, 2.35]},
	"atsu_atsu": {"Z": [0.3, 0.8]},
	"susu_susu": {"X": [0.0, 1.9]},
	"horo_horo": {"X": [0.06, 0.66], "V": [2.0, 2.9]},
	"bomu_bomu": {"C": [0.08, 0.58]},
	"bisu_bisu": {"V": [0.35, 1.95]},
	"tori_tori_phoenix": {"X": [0.1, 0.55]},
	"uta_uta": {"Z": [0.08, 0.58], "C": [0.33, 1.29]},
	"imu": {"X": [0.1, 0.55]},
	"batto_batto": {"C": [0.5, 1.4]},
	"oto_oto": {"C": [0.5, 1.4]},
	"shiro_shiro": {"C": [0.7, 1.9]},
	"uo_uo_seiryu": {"V": [0.9, 1.7]},
	"neko_neko_sabertiger": {"X": [0.33, 0.97]},
	"ryu_ryu_pteranodon": {"X": [0.5, 1.1]},
	"ryu_ryu_brachiosaurus": {"X": [1.0, 2.0], "C": [0.4, 1.17]},
}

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
	"batto_batto": {"Z": 1551, "X": 1552, "C": 1553, "F": 1554},
	# Frutas que tinham ficado em branco (23/12/2026), docs/frutas/FRUTAS_SEM_KIT_23_12.md
	"bomu_bomu": {"Z": 1701, "X": 1702, "C": 1703, "V": 1704},
	"bisu_bisu": {"Z": 1711, "X": 1712, "C": 1713, "V": 1714},
	"gomu_gomu": {"Z": 1721, "X": 1722, "C": 1723, "V": 1724, "F": 1725},
	"hito_hito_daibutsu": {"Z": 1731, "X": 1732, "C": 1733, "V": 1734},
	"horo_horo": {"Z": 1741, "X": 1742, "C": 1743, "V": 1744},
	"kage_kage": {"Z": 1751, "X": 1752, "C": 1753, "V": 1754},
	"nikyu_nikyu": {"Z": 1761, "X": 1762, "C": 1763, "V": 1764},
	"ope_ope": {"Z": 1771, "X": 1772, "C": 1773, "V": 1774, "F": 1775},
	"soru_soru": {"Z": 1781, "X": 1782, "C": 1783, "V": 1784},
	"tori_tori_phoenix": {"Z": 1791, "X": 1792, "C": 1793, "V": 1794},
	"uta_uta": {"Z": 1801, "X": 1802, "C": 1803, "V": 1804},
	"imu": {"Z": 1491, "X": 1492, "C": 1493, "V": 1494, "F": 1495},
	"atsu_atsu": {"Z": 1501, "X": 1502, "M1": 1505},
	"gasu_gasu": {"Z": 1511, "X": 1512, "C": 1513, "F": 1514},
	"susu_susu": {"Z": 1521, "X": 1522, "C": 1523, "F": 1524},
	"yuki_yuki": {"Z": 1531, "X": 1532, "C": 1533, "F": 1534},
	"bara_bara": {"Z": 1541, "X": 1542, "C": 1543, "F": 1544, "M1": 1545},
	"mochi_mochi": {"Z": 1561, "X": 1562, "C": 1563, "V": 1564, "F": 1565, "M1": 1566},
	"noro_noro": {"Z": 1571, "X": 1572, "C": 1573, "V": 1574},
	"numa_numa": {"Z": 1581, "X": 1582, "C": 1583, "V": 1584},
	"ori_ori": {"Z": 1591, "X": 1592, "C": 1593, "V": 1594},
	"oto_oto": {"Z": 1601, "X": 1602, "C": 1603, "V": 1604},
	"shiro_shiro": {"X": 1611, "C": 1612, "F": 1613},
	"ocean_man": {"Z": 1621, "X": 1622, "C": 1623, "V": 1624, "F": 1625, "G": 1626, "M1": 1627},
	"the_world": {"Z": 1631, "X": 1632, "C": 1633, "V": 1634, "F": 1635, "G": 1636, "M1": 1637},
	"hierophant_green": {"Z": 1641, "X": 1642, "C": 1643, "V": 1644, "F": 1645, "M1": 1647},
	"magicians_red": {"Z": 1651, "X": 1652, "C": 1653, "V": 1654, "F": 1655, "M1": 1657},
	"silver_chariot": {"Z": 1661, "X": 1662, "C": 1663, "V": 1664, "F": 1665, "M1": 1667},
	"star_platinum": {"Z": 1671, "X": 1672, "C": 1673, "V": 1674, "F": 1675, "M1": 1677},
	"emperor": {"Z": 1681, "X": 1682, "C": 1683, "V": 1684, "F": 1685, "M1": 1687},
	"sex_pistols": {"Z": 1691, "X": 1692, "C": 1693, "V": 1694, "F": 1695, "M1": 1697},
	"aerosmith": {"Z": 1811, "X": 1812, "C": 1813, "V": 1814, "F": 1815, "M1": 1817},
	"cream": {"Z": 1821, "X": 1822, "C": 1823, "V": 1824, "F": 1825, "M1": 1827},
	"white_album": {"Z": 1831, "X": 1832, "C": 1833, "V": 1834, "F": 1835, "M1": 1837},
}

const GOLPES := {
	# ------------------------------------------------------------------ FRUTAS DO CODEX, lote 1 (18/12/2026). Alcances medidos no GLB (×1,4).
	# Logia sem intangibilidade (decisão do dono): a Forma Gasosa dá velocidade e defesa.
	# 19/12/2026: kit novo do Codex (clique, Z, X) em `golpes/frutas/atsu_atsu.gd`; o C e o F antigos saíram (decisão do dono).
	"atsu_atsu": {
		"M1": {"nome": "Soco Flamejante", "custo": 0.0, "recarga": 0.3, "tipo": "golpe", "alcance": 3.4, "dano": 14.0, "empurra": 2.5},
		"Z": {"nome": "Blocos de Calor", "custo": 16.0, "recarga": 5.0, "tipo": "golpe", "alcance": 24.0, "raio": 1.0, "dano": 30.0},
		"X": {"nome": "Net Tire", "custo": 22.0, "recarga": 9.0, "tipo": "golpe", "alcance": 16.0, "raio": 1.5, "dano": 95.0, "empurra": 4.0},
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
	# 19/12/2026: kit novo do dono (Z corvos, X lanças, C enxame, F voo) em `golpes/frutas/susu_susu.gd`. Distâncias em metros.
	"susu_susu": {
		"Z": {"nome": "Caçada de Karasu", "custo": 16.0, "recarga": 8.0, "tipo": "golpe", "alcance": 18.0, "dano": 14.0, "explosao": 35.0, "raio": 2.5, "cego": 3.0},
		"X": {"nome": "Lanças de Fuligem", "custo": 24.0, "recarga": 10.0, "tipo": "golpe", "segurar": true, "parado": false, "carga_max": 6.0,
			"alcance": 30.0, "mira_ate": 45.0, "dano": 40.0, "dano_2": 20.0},
		"C": {"nome": "Enxame de Corvos", "custo": 60.0, "recarga": 28.0, "tipo": "golpe", "alcance": 32.0, "mira_ate": 40.0, "dano": 25.0, "final": 90.0, "raio": 8.0},
		"F": {"nome": "Voo dos Sete Corvos", "custo": 15.0, "recarga": 6.0, "tipo": "golpe", "velocidade": 13.0, "acelerado": 24.0, "sobe": 9.0},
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
	# ------------------------------------------------------------------ Codex, lotes 2 e 3 (18/12/2026): Bara, Batto, Mochi e Noro
	# substituem os kits antigos no Modo História (decisão do dono); Numa, Ori, Oto e Shiro são novas.
	# 19/12/2026: kit novo do dono (clique, Z, X, C, F) em `golpes/frutas/bara_bara.gd`. Distâncias em BLOCOS. Custos proporcionais
	# à especificação (80/140/180/30) para caber na barra de 100 do nível 1; recargas iguais às dela.
	"bara_bara": {
		"Z": {"nome": "Cortes Aéreos", "custo": 25.0, "recarga": 7.0, "tipo": "golpe", "alcance": 20.0, "raio": 3.0, "dano": 14.0},
		"X": {"nome": "Gran Fiesta", "custo": 45.0, "recarga": 12.0, "tipo": "golpe", "alcance": 60.0, "raio": 2.2, "dano": 130.0, "empurra": 6.0, "mira_ate": 60.0},
		"C": {"nome": "Buggy Ball", "custo": 60.0, "recarga": 16.0, "tipo": "golpe", "alcance": 40.0, "raio": 10.0, "dano": 170.0, "atirar": [14.0, 9.0]},
		"F": {"nome": "Corte Dimensional", "custo": 10.0, "recarga": 16.0, "tipo": "golpe", "alcance": 50.0, "mira_ate": 60.0},
		"M1": {"nome": "Punho Lançado", "custo": 0.0, "recarga": 0.35, "tipo": "golpe", "alcance": 5.0, "raio": 0.6, "dano": 14.0, "empurra": 0.8},
	},
	"batto_batto": {
		"Z": {"nome": "Mordida Vampírica", "custo": 14.0, "recarga": 5.0, "tipo": "golpe",
			"codex": {"forma": "arco", "t0": 0.6, "t1": 1.1, "raio": 4.6, "graus": 90.0, "dano": 75.0, "avanco": [0.35, 0.7, 3.0]}},
		"X": {"nome": "Rajada Sombria", "custo": 16.0, "recarga": 5.0, "tipo": "golpe",
			"codex": {"forma": "linha", "t0": 0.5, "t1": 1.15, "alcance": 7.0, "raio": 0.9, "dano": 70.0}},
		"C": {"nome": "Enxame de Morcegos", "custo": 26.0, "recarga": 11.0, "tipo": "golpe",
			"codex": {"forma": "corvos", "t0": 0.55, "n": 10, "passo": 0.12, "alcance": 7.5, "graus": 80.0, "dano": 11.0, "preso": 1.4}},
		"F": {"nome": "Transformação Vampírica", "custo": 32.0, "recarga": 20.0, "tipo": "golpe",
			"codex": {"forma": "forma", "dur": 10.0, "andar": 1.35, "forca": 1.15, "defesa": 0.85, "pose": 1.1, "volta": 2.0}},
	},
	# 19/12/2026: kit novo do dono (clique, Z, X, C, V, F) em `golpes/frutas/mochi_mochi.gd`. Distâncias em metros; recargas da especificação.
	"mochi_mochi": {
		"Z": {"nome": "Soco Mochi", "custo": 14.0, "recarga": 5.0, "tipo": "golpe", "segurar": true, "carga_max": 600.0, "suspenso": true, "desvio": 2.5, "alcance": 16.0, "mira_ate": 30.0, "raio": 1.0, "dano": 75.0, "empurra": 5.0},
		"X": {"nome": "Chão Pegajoso", "custo": 22.0, "recarga": 10.0, "tipo": "golpe", "alcance": 18.0, "raio": 2.5, "dano": 30.0, "prender": 2.0},
		"C": {"nome": "Mochi Espinhoso", "custo": 30.0, "recarga": 12.0, "tipo": "golpe", "dura": 6.0, "velocidade": 10.0, "raio": 4.0, "dano": 110.0, "prender": 2.5},
		"V": {"nome": "Metralhadora de Mochi", "custo": 50.0, "recarga": 22.0, "tipo": "golpe", "segurar": true, "carga_max": 4.6, "alcance": 20.0, "mira_ate": 30.0, "dano": 9.0, "final": 60.0, "prender": 2.5},
		"F": {"nome": "Roda de Mochi", "custo": 15.0, "recarga": 8.0, "tipo": "golpe", "dura": 6.0, "velocidade": 10.0, "dano": 12.0},
		"M1": {"nome": "Combo de Punhos", "custo": 0.0, "recarga": 0.3, "tipo": "golpe", "alcance": 3.0, "dano": 14.0, "recuo": 0.6, "recuo_final": 4.0},
	},
	"noro_noro": {
		"Z": {"nome": "Tiro Noro Noro", "custo": 12.0, "recarga": 4.0, "tipo": "golpe",
			"codex": {"forma": "linha", "t0": 0.5, "t1": 1.0, "alcance": 8.0, "raio": 0.9, "dano": 30.0, "lento": [0.4, 4.0]}},
		"X": {"nome": "Anel de Lentidão", "custo": 22.0, "recarga": 10.0, "tipo": "golpe",
			"codex": {"forma": "area", "t0": 0.4, "t1": 1.4, "raio": 5.0, "dano": 25.0, "lento": [0.5, 4.0], "preso": 1.2}},
		"C": {"nome": "Marcação Noro Noro", "custo": 20.0, "recarga": 12.0, "tipo": "golpe",
			"codex": {"forma": "linha", "t0": 0.6, "t1": 1.1, "alcance": 8.0, "raio": 0.9, "dano": 20.0, "lento": [0.2, 6.0]}},
		"V": {"nome": "Explosão de Tempo", "custo": 45.0, "recarga": 22.0, "tipo": "golpe",
			"codex": {"forma": "area", "t0": 0.95, "t1": 1.6, "raio": 5.0, "dano": 60.0, "centro": 4.0, "lento": [0.25, 6.0], "preso": 1.8}},
	},
	"numa_numa": {
		"Z": {"nome": "Prisão de Pântano", "custo": 18.0, "recarga": 9.0, "tipo": "golpe",
			"codex": {"forma": "area", "t0": 0.55, "t1": 0.9, "raio": 2.0, "dano": 45.0, "centro": 3.6, "prender": 2.4}},
		"X": {"nome": "Jato Lamacento", "custo": 16.0, "recarga": 5.0, "tipo": "golpe",
			"codex": {"forma": "linha", "t0": 0.5, "t1": 1.1, "alcance": 6.5, "raio": 1.1, "dano": 70.0, "empurra": 2.5}},
		"C": {"nome": "Mergulho no Pântano", "custo": 20.0, "recarga": 8.0, "tipo": "golpe",
			"codex": {"forma": "area", "t0": 2.2, "t1": 2.6, "raio": 2.6, "dano": 55.0, "avanco": [0.7, 2.2, 7.0], "preso": 2.4, "empurra": 2.0, "centro": 0.0}},
		"V": {"nome": "Monstro do Pântano", "custo": 55.0, "recarga": 24.0, "tipo": "golpe",
			"codex": {"forma": "area", "t0": 1.45, "t1": 2.0, "raio": 3.6, "dano": 130.0, "centro": 3.8, "lento": [0.5, 3.0], "preso": 2.4}},
	},
	"ori_ori": {
		"Z": {"nome": "Algemas Negras", "custo": 16.0, "recarga": 8.0, "tipo": "golpe",
			"codex": {"forma": "linha", "t0": 0.5, "t1": 0.95, "alcance": 7.5, "raio": 0.9, "dano": 35.0, "prender": 2.4}},
		"X": {"nome": "Gaiola de Ferro", "custo": 24.0, "recarga": 12.0, "tipo": "golpe",
			"codex": {"forma": "area", "t0": 0.6, "t1": 1.05, "raio": 2.4, "dano": 30.0, "centro": 3.8, "prender": 3.0}},
		"C": {"nome": "Correntes de Repressão", "custo": 28.0, "recarga": 12.0, "tipo": "golpe",
			"codex": {"forma": "arco", "t0": 0.55, "t1": 1.2, "raio": 7.0, "graus": 80.0, "dano": 40.0, "puxar": 5.0, "prender": 0.8, "preso": 1.6}},
		"V": {"nome": "Prisão Absoluta", "custo": 50.0, "recarga": 24.0, "tipo": "golpe",
			"codex": {"forma": "area", "t0": 0.6, "t1": 1.25, "raio": 4.8, "dano": 70.0, "centro": 3.5, "prender": 3.0, "preso": 1.6}},
	},
	"oto_oto": {
		"Z": {"nome": "Onda Sonora", "custo": 12.0, "recarga": 4.0, "tipo": "golpe",
			"codex": {"forma": "linha", "t0": 0.45, "t1": 1.2, "alcance": 7.0, "raio": 1.3, "dano": 55.0, "empurra": 2.0}},
		"X": {"nome": "Explosão Sônica", "custo": 20.0, "recarga": 8.0, "tipo": "golpe",
			"codex": {"forma": "area", "t0": 0.5, "t1": 0.95, "raio": 3.5, "dano": 75.0, "empurra": 4.0}},
		"C": {"nome": "Projéteis Musicais", "custo": 24.0, "recarga": 9.0, "tipo": "golpe",
			"codex": {"forma": "corvos", "t0": 0.55, "n": 7, "passo": 0.13, "alcance": 9.0, "graus": 100.0, "dano": 16.0, "preso": 1.4}},
		"V": {"nome": "Onda Sônica Massiva", "custo": 52.0, "recarga": 22.0, "tipo": "golpe",
			"codex": {"forma": "arco", "t0": 0.45, "t1": 1.6, "raio": 9.0, "graus": 90.0, "dano": 120.0, "empurra": 5.0, "preso": 1.8}},
	},
	"shiro_shiro": {
		"X": {"nome": "Muralha do Castelo", "custo": 18.0, "recarga": 9.0, "tipo": "golpe",
			"codex": {"forma": "arco", "t0": 0.55, "t1": 1.1, "raio": 3.2, "graus": 160.0, "dano": 45.0, "empurra": 4.0}},
		"C": {"nome": "Canhões da Fortaleza", "custo": 32.0, "recarga": 13.0, "tipo": "golpe",
			"codex": {"forma": "corvos", "t0": 0.8, "n": 4, "passo": 0.27, "alcance": 12.0, "graus": 40.0, "dano": 45.0, "preso": 2.0}},
		"F": {"nome": "Castelo Humano", "custo": 35.0, "recarga": 26.0, "tipo": "golpe",
			"codex": {"forma": "forma", "dur": 12.0, "andar": 0.85, "defesa": 0.65, "forca": 1.2, "estagio2": {"porte": 1.85, "dur": 10.0, "andar": 0.75, "defesa": 0.55, "forca": 1.45, "pose": 1.2, "volta": 2.2}}},
	},
	# ------------------------------------------------------------------ OCEAN MAN (Stand, 22/12/2026): `golpes/frutas/ocean_man.gd`. Números PROVISÓRIOS (playtest).
	"ocean_man": {
		"M1": {"nome": "Rajada do Capitão", "custo": 0.0, "recarga": 0.5, "tipo": "golpe", "alcance": 4.5, "dano": 11.0, "empurra": 2.5},
		"Z": {"nome": "Âncora Fantasma", "custo": 20.0, "recarga": 8.0, "tipo": "golpe", "alcance": 16.0, "raio": 1.2, "dano": 35.0, "soco": 70.0, "empurra": 6.0},
		"X": {"nome": "Maré de Canhões", "custo": 18.0, "recarga": 7.0, "tipo": "golpe", "alcance": 14.0, "raio": 1.2, "dano": 30.0},
		"C": {"nome": "Metralhadora das Profundezas", "custo": 32.0, "recarga": 14.0, "tipo": "golpe", "alcance": 6.0, "raio": 2.4, "dano": 40.0, "pulso": 18.0},
		"V": {"nome": "Domínio dos Sete Mares", "custo": 55.0, "recarga": 26.0, "tipo": "golpe", "alcance": 10.0, "raio": 7.0, "dano": 130.0, "corrente": 15.0, "empurra": 5.0},
		"F": {"nome": "Corrente do Stand", "custo": 14.0, "recarga": 6.0, "tipo": "golpe", "velocidade": 14.0, "acelerado": 25.0, "sobe": 9.0, "raio": 1.4, "dano": 35.0, "de_novo": 2.5},
		"G": {"nome": "Onda Final", "custo": 80.0, "recarga": 80.0, "tipo": "golpe", "alcance": 9.0, "raio": 2.2, "captura": 40.0, "arrasto": 6.0, "dano": 180.0, "velocidade": 15.0, "giro": 2.4, "surfe": 9.0},
	},
	# ------------------------------------------------------------------ THE WORLD e HIEROPHANT GREEN (Stands, 23/12/2026). Números PROVISÓRIOS (playtest).
	"the_world": {
		"M1": {"nome": "Muda!", "custo": 0.0, "recarga": 0.35, "tipo": "golpe", "alcance": 4.5, "dano": 11.0, "empurra": 2.5},
		"Z": {"nome": "Soco Perfurante", "custo": 20.0, "recarga": 7.0, "tipo": "golpe", "alcance": 14.0, "raio": 1.3, "dano": 95.0, "empurra": 7.0},
		"X": {"nome": "Chuva de Facas", "custo": 18.0, "recarga": 7.0, "tipo": "golpe", "alcance": 30.0, "raio": 0.45, "dano": 12.0, "velocidade": 38.0, "leque": 26.0},
		"C": {"nome": "MUDA MUDA MUDA", "custo": 34.0, "recarga": 14.0, "tipo": "golpe", "alcance": 5.5, "dano": 45.0, "pulso": 9.0, "empurra": 9.0},
		"V": {"nome": "ZA WARUDO", "custo": 60.0, "recarga": 40.0, "tipo": "golpe", "alcance": 22.0, "raio": 22.0, "dano": 60.0, "dura": 4.0, "chefe": 2.0},
		"F": {"nome": "Passo no Tempo", "custo": 12.0, "recarga": 5.0, "tipo": "golpe", "alcance": 12.0},
		"G": {"nome": "ROLO COMPRESSOR", "custo": 80.0, "recarga": 80.0, "tipo": "golpe", "alcance": 18.0, "raio": 5.0, "dano": 140.0, "estouro": 60.0},
	},
	"hierophant_green": {
		"M1": {"nome": "Chicote Esmeralda", "custo": 0.0, "recarga": 0.4, "tipo": "golpe", "alcance": 6.5, "raio": 0.9, "dano": 10.0, "empurra": 1.5},
		"Z": {"nome": "Emerald Splash", "custo": 20.0, "recarga": 6.0, "tipo": "golpe", "alcance": 26.0, "raio": 0.45, "dano": 7.0, "velocidade": 30.0, "leque": 22.0},
		"X": {"nome": "Laço de Tentáculos", "custo": 18.0, "recarga": 8.0, "tipo": "golpe", "alcance": 16.0, "dano": 35.0, "prende": 1.6},
		"C": {"nome": "Nó de Tentáculos", "custo": 32.0, "recarga": 14.0, "tipo": "golpe", "alcance": 14.0, "raio": 5.0, "dano": 60.0, "pulso": 8.0, "prende": 2.5},
		"V": {"nome": "Barreira de 20 Metros", "custo": 58.0, "recarga": 32.0, "tipo": "golpe", "alcance": 12.0, "raio": 12.0, "dano": 15.0, "dura": 5.0, "prende": 2.0},
		"F": {"nome": "Cipó Esmeralda", "custo": 12.0, "recarga": 4.0, "tipo": "golpe", "alcance": 25.0, "velocidade": 26.0},
	},
	# ------------------------------------------------------------------ STANDS DA LISTA 5 (24/12/2026). Números PROVISÓRIOS (playtest).
	"magicians_red": {
		"M1": {"nome": "Garra em Chamas", "custo": 0.0, "recarga": 0.38, "tipo": "golpe", "alcance": 4.5, "dano": 11.0, "empurra": 2.0},
		"Z": {"nome": "Crossfire Hurricane", "custo": 20.0, "recarga": 6.0, "tipo": "golpe", "alcance": 30.0, "raio": 0.8, "dano": 90.0, "velocidade": 26.0, "explosao": 3.0},
		"X": {"nome": "Red Bind", "custo": 18.0, "recarga": 8.0, "tipo": "golpe", "alcance": 16.0, "dano": 25.0, "pulso": 9.0, "prende": 2.2},
		"C": {"nome": "Crossfire Hurricane Special", "custo": 32.0, "recarga": 13.0, "tipo": "golpe", "alcance": 26.0, "raio": 0.6, "dano": 27.0, "velocidade": 22.0, "explosao": 1.8},
		"V": {"nome": "Inferno do Mago", "custo": 58.0, "recarga": 32.0, "tipo": "golpe", "alcance": 11.0, "raio": 11.0, "dano": 70.0, "pulso": 16.0, "dura": 4.0},
		"F": {"nome": "Detector de Vida", "custo": 10.0, "recarga": 12.0, "tipo": "golpe", "raio": 45.0, "dura": 10.0},
	},
	"silver_chariot": {
		"M1": {"nome": "Estocada", "custo": 0.0, "recarga": 0.24, "tipo": "golpe", "alcance": 5.0, "raio": 0.8, "dano": 8.0, "empurra": 0.8},
		"Z": {"nome": "Investida do Cavaleiro", "custo": 18.0, "recarga": 6.0, "tipo": "golpe", "alcance": 12.0, "raio": 1.3, "dano": 85.0, "velocidade": 44.0},
		"X": {"nome": "Disparo da Lâmina", "custo": 18.0, "recarga": 8.0, "tipo": "golpe", "alcance": 40.0, "raio": 0.6, "dano": 65.0, "velocidade": 48.0, "ricochetes": 4},
		"C": {"nome": "Chuva de Estocadas", "custo": 32.0, "recarga": 13.0, "tipo": "golpe", "alcance": 6.5, "cone": 50.0, "tique": 0.12, "dano": 40.0, "pulso": 6.0, "empurra": 6.0},
		"V": {"nome": "Sem Armadura", "custo": 58.0, "recarga": 34.0, "tipo": "golpe", "alcance": 9.0, "raio": 9.0, "dano": 70.0, "pulso": 11.0, "dura": 2.5},
		"F": {"nome": "Passo de Esgrima", "custo": 8.0, "recarga": 2.5, "tipo": "golpe", "alcance": 9.0, "velocidade": 38.0},
	},
	"star_platinum": {
		"M1": {"nome": "Ora!", "custo": 0.0, "recarga": 0.32, "tipo": "golpe", "alcance": 4.5, "dano": 13.0, "empurra": 2.5},
		"Z": {"nome": "Star Finger", "custo": 18.0, "recarga": 6.0, "tipo": "golpe", "alcance": 15.0, "raio": 0.7, "dano": 95.0, "empurra": 4.0},
		"X": {"nome": "ORA ORA ORA", "custo": 32.0, "recarga": 13.0, "tipo": "golpe", "alcance": 5.5, "tique": 0.16, "dano": 55.0, "pulso": 9.0, "empurra": 10.0},
		"C": {"nome": "Inalação e Soco Meteoro", "custo": 30.0, "recarga": 13.0, "tipo": "golpe", "alcance": 14.0, "cone": 60.0, "puxa": 14.0, "dura": 1.0, "soco": 5.5, "dano": 110.0, "empurra": 12.0},
		"V": {"nome": "Star Platinum: O Mundo", "custo": 60.0, "recarga": 38.0, "tipo": "golpe", "alcance": 18.0, "raio": 18.0, "dano": 130.0, "dura": 2.5, "chefe": 1.5},
		"F": {"nome": "Salto Estrelar", "custo": 12.0, "recarga": 5.0, "tipo": "golpe", "velocidade": 15.0, "sobe": 13.0, "dura": 0.4, "raio": 3.0, "dano": 25.0},
	},
	"emperor": {
		"M1": {"nome": "Tiro que Curva", "custo": 0.0, "recarga": 0.38, "tipo": "golpe", "alcance": 26.0, "velocidade": 46.0, "raio": 0.45, "dano": 11.0, "empurra": 1.0},
		"Z": {"nome": "Bala Controlada", "custo": 24.0, "recarga": 9.0, "tipo": "golpe", "alcance": 40.0, "velocidade": 20.0, "curva": 7.0, "dura": 3.5, "repete": 0.9, "raio": 0.7, "dano": 55.0},
		"X": {"nome": "Descarga", "custo": 26.0, "recarga": 11.0, "tipo": "golpe", "alcance": 28.0, "velocidade": 40.0, "raio": 0.5, "dano": 22.0},
		"C": {"nome": "Tiro Impossível", "custo": 28.0, "recarga": 13.0, "tipo": "golpe", "alcance": 26.0, "dano": 105.0, "prende": 1.2},
		"V": {"nome": "Tempestade de Balas", "custo": 60.0, "recarga": 36.0, "tipo": "golpe", "alcance": 22.0, "raio": 8.0, "dura": 2.6, "tique": 0.2, "pulso": 9.0, "dano": 120.0},
		"F": {"nome": "Recuo do Pistoleiro", "custo": 12.0, "recarga": 5.0, "tipo": "golpe", "alcance": 24.0, "recua": 9.0, "velocidade": 24.0, "raio": 0.6, "dano": 25.0, "empurra": 4.0},
	},
	"sex_pistols": {
		"M1": {"nome": "Passe", "custo": 0.0, "recarga": 0.4, "tipo": "golpe", "alcance": 26.0, "saltos": 2, "salta": 9.0, "repete": 1, "dano": 11.0},
		"Z": {"nome": "Chute em Cadeia", "custo": 22.0, "recarga": 8.0, "tipo": "golpe", "alcance": 28.0, "saltos": 6, "salta": 10.0, "repete": 3, "dano": 32.0},
		"X": {"nome": "Rajada dos Seis", "custo": 26.0, "recarga": 11.0, "tipo": "golpe", "alcance": 28.0, "velocidade": 32.0, "raio": 0.5, "dano": 24.0},
		"C": {"nome": "Devolução", "custo": 24.0, "recarga": 14.0, "tipo": "golpe", "alcance": 24.0, "dura": 3.0, "de_longe": 5.0, "devolve": 60.0, "dano": 40.0},
		"V": {"nome": "Fuzilaria", "custo": 60.0, "recarga": 36.0, "tipo": "golpe", "raio": 10.0, "dura": 3.4, "tique": 0.2, "pulso": 7.0, "dano": 110.0},
		"F": {"nome": "Empurrão dos Seis", "custo": 10.0, "recarga": 4.0, "tipo": "golpe", "alcance": 11.0, "velocidade": 30.0, "dano": 0.0},
	},
	"cream": {
		"M1": {"nome": "Talho", "custo": 0.0, "recarga": 0.36, "tipo": "golpe", "alcance": 4.5, "dano": 14.0, "empurra": 3.0},
		"Z": {"nome": "Mergulho no Vazio", "custo": 22.0, "recarga": 8.0, "tipo": "golpe", "alcance": 14.0, "raio": 1.5, "velocidade": 26.0, "dano": 95.0},
		"X": {"nome": "Rota do Vazio", "custo": 32.0, "recarga": 14.0, "tipo": "golpe", "alcance": 14.0, "raio": 1.7, "velocidade": 12.0, "vira": 3.6, "dura": 3.0, "pulso": 16.0, "dano": 50.0},
		"C": {"nome": "Boca do Vazio", "custo": 30.0, "recarga": 13.0, "tipo": "golpe", "alcance": 9.0, "cone": 70.0, "puxa": 14.0, "prende": 1.4, "dano": 115.0},
		"V": {"nome": "Espiral do Vazio", "custo": 60.0, "recarga": 38.0, "tipo": "golpe", "alcance": 18.0, "mira_ate": 18.0, "raio": 11.0, "passa": 2.4, "centro": 4.5, "dura": 3.2, "pulso": 32.0, "dano": 120.0},
		"F": {"nome": "Passo pelo Vazio", "custo": 14.0, "recarga": 6.0, "tipo": "golpe", "alcance": 10.0, "dano": 0.0},
	},
	"white_album": {
		"M1": {"nome": "Soco Congelante", "custo": 0.0, "recarga": 0.32, "tipo": "golpe", "alcance": 3.6, "dano": 13.0, "empurra": 2.5},
		"Z": {"nome": "Patinada", "custo": 18.0, "recarga": 6.0, "tipo": "golpe", "alcance": 14.0, "raio": 1.4, "velocidade": 24.0, "dano": 80.0},
		"X": {"nome": "Zero Absoluto", "custo": 28.0, "recarga": 12.0, "tipo": "golpe", "alcance": 15.0, "raio": 1.8, "velocidade": 30.0, "prende": 1.6, "dano": 65.0},
		"C": {"nome": "Gently Weeps", "custo": 28.0, "recarga": 14.0, "tipo": "golpe", "alcance": 6.0, "raio": 6.0, "dura": 3.0, "prende": 1.4, "de_longe": 6.0, "devolve": 40.0, "dano": 45.0},
		"V": {"nome": "Era do Gelo", "custo": 60.0, "recarga": 38.0, "tipo": "golpe", "alcance": 12.0, "raio": 12.0, "dura": 2.2, "congela": 40.0, "dano": 135.0},
		"F": {"nome": "Armadura Completa", "custo": 20.0, "recarga": 18.0, "tipo": "golpe", "dura": 8.0, "reduz": 0.5, "anda": 1.35, "dano": 0.0},
	},
	"aerosmith": {
		"M1": {"nome": "Metralha", "custo": 0.0, "recarga": 0.45, "tipo": "golpe", "alcance": 24.0, "raio": 0.6, "dano": 5.0, "empurra": 0.6},
		"Z": {"nome": "Rasante", "custo": 20.0, "recarga": 7.0, "tipo": "golpe", "alcance": 22.0, "raio": 1.8, "dano": 90.0},
		"X": {"nome": "Vola Vola", "custo": 30.0, "recarga": 13.0, "tipo": "golpe", "alcance": 22.0, "cone": 16.0, "pulso": 8.0, "dano": 45.0},
		"C": {"nome": "Linha de Bombas", "custo": 28.0, "recarga": 12.0, "tipo": "golpe", "alcance": 18.0, "bombas": 4, "explode": 3.5, "dano": 60.0},
		"V": {"nome": "Bombardeio", "custo": 60.0, "recarga": 38.0, "tipo": "golpe", "alcance": 24.0, "raio": 11.0, "bombas": 12, "explode": 4.5, "dura": 4.0, "dano": 65.0},
		"F": {"nome": "Carona", "custo": 14.0, "recarga": 6.0, "tipo": "golpe", "velocidade": 17.0, "sobe": 7.0, "dura": 1.0, "dano": 0.0},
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
			"vida": 1.8, "gravidade": 0.0, "explosao": 1.2, "dano": 40.0, "tremor": [0.18, 0.3], "som": "snap", "rajada": 0.45},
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
			"vida": 0.8, "gravidade": 0.0, "explosao": 1.6, "dano": 34.0, "tremor": [0.2, 0.3], "som": "snap", "rajada": 0.45},      # `rajada`: tecla presa repete a cada tantos s (23/12/2026)
		"C": {"nome": "Yata no Kagami", "custo": 30.0, "recarga": 12.0, "tipo": "campo", "frente": 8.0, "raio": 7.0, "duracao": 3.5, "lento": [0.3, 0.8],
			"tique": 0.4, "dano_tique": 12.0, "teto": 90.0, "tremor": [0.3, 0.4], "som": "whoosh"},
		"V": {"nome": "Amaterasu", "custo": 62.0, "recarga": 24.0, "tipo": "campo", "frente": 0.0, "raio": 20.0, "duracao": 4.0, "lento": [0.4, 0.8],
			"tique": 0.4, "dano_tique": 18.0, "teto": 140.0, "fim_raio": 16.0, "fim_dano": 190.0, "tremor": [0.6, 0.5], "tremor_fim": [1.0, 0.8], "som": "impact"},
	},
	# MERO — 19/12/2026: kit do Codex em `golpes/frutas/mero_mero.gd`. `pedra`/`pedra_chefe` = segundos petrificado.
	"mero_mero": {
		"Z": {"nome": "Chutes Petrificantes", "custo": 14.0, "recarga": 5.0, "tipo": "golpe", "alcance": 30.0, "corpo": 3.6, "dano": 9.0, "final": 35.0, "pedra": 2.5, "pedra_chefe": 0.8},
		"X": {"nome": "Pistol Kiss", "custo": 20.0, "recarga": 7.0, "tipo": "golpe", "alcance": 90.0, "raio": 1.0, "dano": 90.0, "pedra": 3.0, "pedra_chefe": 1.0},
		"C": {"nome": "Slave Arrow", "custo": 28.0, "recarga": 10.0, "tipo": "golpe", "alcance": 24.0, "raio": 0.8, "dano": 20.0, "pedra": 2.5, "pedra_chefe": 0.8},
		"V": {"nome": "Mero Mero Mellow", "custo": 60.0, "recarga": 24.0, "tipo": "golpe", "alcance": 17.0, "dano": 110.0, "pedra": 4.0, "pedra_chefe": 1.2},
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
	# Frutas que tinham ficado em branco (23/12/2026), docs/frutas/FRUTAS_SEM_KIT_23_12.md
	"bomu_bomu": {
		"Z": {"nome": "Canhão do Nariz", "custo": 16.0, "recarga": 3.5, "tipo": "golpe", "alcance": 38.0, "desvio": 5.0, "velocidade": 36.0, "dano": 95.0},
		"X": {"nome": "Chute-Bomba", "custo": 20.0, "recarga": 6.0, "tipo": "golpe", "alcance": 8.0, "raio": 3.0, "dano": 130.0},
		"C": {"nome": "Revólver de Bafo", "custo": 22.0, "recarga": 7.0, "tipo": "golpe", "alcance": 34.0, "desvio": 6.0, "velocidade": 40.0, "dano": 26.0},
		"V": {"nome": "Bomba de Corpo Inteiro", "custo": 50.0, "recarga": 24.0, "tipo": "golpe", "raio": 8.0, "dano": 200.0},
	},
	"bisu_bisu": {
		"Z": {"nome": "Rosca de Pretzel", "custo": 16.0, "recarga": 4.0, "tipo": "golpe", "alcance": 14.0, "comprimento": 10.0, "dano": 105.0},
		"X": {"nome": "Soldados Biscoito", "custo": 28.0, "recarga": 12.0, "tipo": "golpe", "alcance": 26.0, "velocidade": 10.0, "dano": 20.0},
		"C": {"nome": "Armadura de Biscoito", "custo": 24.0, "recarga": 11.0, "tipo": "golpe", "alcance": 9.0, "dano": 80.0},
		"V": {"nome": "Chuva de Pretzel", "custo": 50.0, "recarga": 24.0, "tipo": "golpe", "alcance": 34.0, "desvio": 8.0, "raio": 5.0, "dano": 45.0},
	},
	"gomu_gomu": {
		"Z": {"nome": "Pistola", "custo": 12.0, "recarga": 2.5, "tipo": "golpe", "alcance": 18.0, "desvio": 3.5, "dano": 90.0},
		"X": {"nome": "Metralhadora", "custo": 24.0, "recarga": 8.0, "tipo": "golpe", "segurar": true, "carga_max": 3.0, "alcance": 10.0, "comprimento": 8.0, "dano": 8.0},
		"C": {"nome": "Bazuca", "custo": 20.0, "recarga": 7.0, "tipo": "golpe", "alcance": 10.0, "comprimento": 9.0, "dano": 125.0},
		"V": {"nome": "Elephant Gun", "custo": 50.0, "recarga": 22.0, "tipo": "golpe", "alcance": 24.0, "desvio": 6.0, "raio": 2.0, "dano": 240.0},
		"F": {"nome": "Foguete", "custo": 14.0, "recarga": 6.0, "tipo": "golpe", "alcance": 28.0, "desvio": 3.0, "velocidade": 34.0, "dano": 60.0},
	},
	"hito_hito_daibutsu": {
		"Z": {"nome": "Palma do Buda", "custo": 20.0, "recarga": 4.5, "tipo": "golpe", "alcance": 20.0, "desvio": 4.0, "velocidade": 30.0, "dano": 115.0},
		"X": {"nome": "Pisada do Buda", "custo": 24.0, "recarga": 8.0, "tipo": "golpe", "alcance": 24.0, "desvio": 6.0, "raio": 3.6, "dano": 130.0},
		"C": {"nome": "Iluminação", "custo": 30.0, "recarga": 20.0, "tipo": "golpe", "raio": 5.0, "dano": 9.0},
		"V": {"nome": "Onda de Choque", "custo": 60.0, "recarga": 26.0, "tipo": "golpe", "raio": 15.0, "dano": 230.0},
	},
	"horo_horo": {
		"Z": {"nome": "Negative Hollow", "custo": 20.0, "recarga": 7.0, "tipo": "golpe", "alcance": 30.0, "desvio": 7.0, "velocidade": 20.0, "dano": 22.0, "prender": 1.6},
		"X": {"nome": "Mini Hollow", "custo": 20.0, "recarga": 6.0, "tipo": "golpe", "alcance": 30.0, "desvio": 7.0, "velocidade": 18.0, "dano": 18.0},
		"C": {"nome": "Toku-Hollow", "custo": 30.0, "recarga": 12.0, "tipo": "golpe", "alcance": 36.0, "desvio": 7.0, "velocidade": 13.0, "dano": 160.0},
		"V": {"nome": "Procissão Negativa", "custo": 50.0, "recarga": 24.0, "tipo": "golpe", "raio": 10.0, "dano": 24.0},
	},
	"kage_kage": {
		"Z": {"nome": "Brick Bat", "custo": 16.0, "recarga": 4.0, "tipo": "golpe", "alcance": 34.0, "desvio": 7.0, "velocidade": 24.0, "dano": 14.0},
		"X": {"nome": "Tsuno-Tokage", "custo": 22.0, "recarga": 7.0, "tipo": "golpe", "alcance": 20.0, "desvio": 5.0, "dano": 120.0},
		"C": {"nome": "Kagemusha", "custo": 20.0, "recarga": 10.0, "tipo": "golpe", "alcance": 22.0, "desvio": 3.0, "raio": 3.6, "dano": 90.0},
		"V": {"nome": "Caixa Negra", "custo": 55.0, "recarga": 25.0, "tipo": "golpe", "alcance": 32.0, "desvio": 8.0, "raio": 3.6, "dano": 190.0, "prender": 1.9},
	},
	"nikyu_nikyu": {
		"Z": {"nome": "Pad Hō", "custo": 14.0, "recarga": 3.0, "tipo": "golpe", "alcance": 40.0, "desvio": 4.0, "velocidade": 44.0, "dano": 95.0},
		"X": {"nome": "Tsuppari Pad Hō", "custo": 26.0, "recarga": 8.0, "tipo": "golpe", "segurar": true, "carga_max": 2.6, "alcance": 30.0, "desvio": 6.0, "velocidade": 34.0, "dano": 9.0},
		"C": {"nome": "Repelir", "custo": 16.0, "recarga": 8.0, "tipo": "golpe", "alcance": 26.0, "desvio": 2.0, "raio": 3.4, "dano": 70.0},
		"V": {"nome": "Ursus Shock", "custo": 60.0, "recarga": 28.0, "tipo": "golpe", "alcance": 40.0, "desvio": 8.0, "velocidade": 13.0, "raio": 9.0, "dano": 250.0},
	},
	"ope_ope": {
		"Z": {"nome": "Injection Shot", "custo": 16.0, "recarga": 3.5, "tipo": "golpe", "alcance": 18.0, "desvio": 3.0, "dano": 105.0},
		"X": {"nome": "Takt", "custo": 24.0, "recarga": 7.0, "tipo": "golpe", "alcance": 34.0, "desvio": 7.0, "velocidade": 28.0, "dano": 28.0},
		"C": {"nome": "Shambles", "custo": 18.0, "recarga": 8.0, "tipo": "golpe", "alcance": 32.0, "desvio": 7.0, "dano": 50.0, "prender": 1.0},
		"V": {"nome": "Gamma Knife", "custo": 55.0, "recarga": 24.0, "tipo": "golpe", "alcance": 14.0, "desvio": 5.0, "dano": 250.0, "prender": 1.2},
		"F": {"nome": "Radio Knife", "custo": 28.0, "recarga": 13.0, "tipo": "golpe", "alcance": 14.0, "desvio": 5.0, "dano": 90.0, "prender": 1.4},
	},
	"soru_soru": {
		"Z": {"nome": "Prometheus", "custo": 22.0, "recarga": 6.0, "tipo": "golpe", "alcance": 36.0, "desvio": 6.0, "velocidade": 22.0, "dano": 95.0, "fogo": 8.0},
		"X": {"nome": "Zeus", "custo": 24.0, "recarga": 8.0, "tipo": "golpe", "alcance": 34.0, "desvio": 7.0, "dano": 34.0},
		"C": {"nome": "Vida ou Prazer", "custo": 30.0, "recarga": 15.0, "tipo": "golpe", "alcance": 14.0, "desvio": 5.0, "dano": 22.0, "prender": 1.3},
		"V": {"nome": "Ikoku", "custo": 60.0, "recarga": 27.0, "tipo": "golpe", "alcance": 34.0, "desvio": 6.0, "velocidade": 60.0, "raio": 2.4, "dano": 245.0},
	},
	"tori_tori_phoenix": {
		"Z": {"nome": "Garra da Fênix", "custo": 18.0, "recarga": 5.0, "tipo": "golpe", "alcance": 16.0, "desvio": 4.0, "comprimento": 14.0, "velocidade": 34.0, "dano": 100.0},
		"X": {"nome": "Penas Azuis", "custo": 18.0, "recarga": 5.0, "tipo": "golpe", "alcance": 32.0, "desvio": 7.0, "velocidade": 28.0, "dano": 16.0},
		"C": {"nome": "Chama da Restauração", "custo": 32.0, "recarga": 20.0, "tipo": "golpe", "alcance": 6.0},
		"V": {"nome": "Ascensão da Fênix", "custo": 55.0, "recarga": 26.0, "tipo": "golpe", "raio": 10.0, "dano": 75.0},
	},
	"uta_uta": {
		"Z": {"nome": "Colcheias", "custo": 16.0, "recarga": 4.0, "tipo": "golpe", "alcance": 34.0, "desvio": 7.0, "velocidade": 24.0, "dano": 28.0},
		"X": {"nome": "Pauta", "custo": 20.0, "recarga": 8.0, "tipo": "golpe", "alcance": 24.0, "desvio": 6.0, "velocidade": 30.0, "dano": 70.0, "prender": 1.8},
		"C": {"nome": "Lanças do Refrão", "custo": 24.0, "recarga": 9.0, "tipo": "golpe", "alcance": 32.0, "desvio": 7.0, "dano": 28.0},
		"V": {"nome": "Tot Musica", "custo": 55.0, "recarga": 27.0, "tipo": "golpe", "raio": 11.0, "dano": 14.0, "final": 120.0},
	},
	"imu": {
		"Z": {"nome": "Flecha do Demônio", "custo": 22.0, "recarga": 4.0, "tipo": "golpe", "segurar": true, "carga_max": 1.0, "alcance": 26.0, "desvio": 3.0},
		"X": {"nome": "Setas do Abismo", "custo": 18.0, "recarga": 5.0, "tipo": "golpe", "alcance": 40.0, "desvio": 6.0, "velocidade": 34.0, "dano": 24.0},
		"C": {"nome": "Círculo do Abismo", "custo": 26.0, "recarga": 9.0, "tipo": "golpe", "alcance": 32.0, "desvio": 5.0, "raio": 2.8, "velocidade": 9.0, "dano": 110.0, "prender": 1.3},
		"V": {"nome": "Julgamento dos Céus", "custo": 55.0, "recarga": 28.0, "tipo": "golpe", "alcance": 45.0, "desvio": 8.0, "raio": 3.2, "velocidade": 7.0, "busca": 14.0, "dura": 2.4,
			"dano": 9.0, "final": 110.0},
		"F": {"nome": "Domi Reversi", "custo": 24.0, "recarga": 14.0, "tipo": "golpe", "alcance": 34.0, "desvio": 8.0, "velocidade": 24.0, "dano": 20.0, "dreno": 9.0, "prender": 2.5},
	},
}


static func contem(fruta_id: String) -> bool:
	return GOLPES.has(fruta_id)


static func canal(fruta: String, tecla: String) -> Array:
	return CANAL.get(fruta, {}).get(tecla, [])


## Energia por segundo da rajada segurada.
static func custo_do_canal(fruta: String, tecla: String) -> float:
	var c := canal(fruta, tecla)
	return float(golpe(fruta, tecla).get("custo", 0.0)) * CANAL_CUSTO / maxf(float(c[1]) - float(c[0]), 0.1) if not c.is_empty() else 0.0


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
