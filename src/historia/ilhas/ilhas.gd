extends RefCounted
# ============================================================================
#  ILHAS DO MODO HISTÓRIA (08/10/2026) — o cadastro: nome, baseplate e mar. (O teto de nível por
#  ilha saiu em 26/10/2026: o nível vem só da recompensa, como no Mine Piece.)
#  Fonte ÚNICA (progressão, aviso de chegada, bússola e desenho por distância leem daqui).
#
#  Pedido do dono: "adicionar mais uma ilha a ilha dos macacos"; plano e decisões em
#  docs/ILHA_DOS_MACACOS_PLANO.md. O teto que vale é o da ilha MAIS AVANÇADA já
#  visitada (`ProgressaoDoPersonagem.ilhas_visitadas`): chegar à dos macacos libera o 20.
#
#  Ilha nova = uma entrada aqui + a baseplate dela no mapa (`baseplate_<algo>`). A forma
#  da ilha no mundo sai do MAPA: as baseplates que se tocam formam uma ilha (a mesma
#  regra do `FundoDoMar`), então aumentar a ilha no editor não pede mudança aqui.
# ============================================================================

const INICIAL := "ilha_inicial"
const MACACOS := "ilha_dos_macacos"
## 3ª ilha: a Dawn Island do Luffy (03/12/2026, docs/DAWN_ISLAND_PLANO.md; tools/mapa_ilha/gerar_ilha_dawn.gd). O id antigo
## (era a Vila de Comércio de 02/12) fica para não quebrar saves nem o desbloqueio `ilha_comercio`.
const COMERCIO := "ilha_vila_comercio"
## Ilha do East Blue (17/10/2026): os personagens do Mine Piece, uma zona por bando
## (docs/EAST_BLUE_PLANO.md; gerada por tools/mapa_ilha/gerar_ilha_east_blue.gd).
const EAST_BLUE := "ilha_east_blue"
## A 4ª ilha da jornada: para onde a bússola aponta depois da PARTIDA da Dawn (missão `a_partida`, desbloqueio `ilha_quarta`; 04/12/2026).
## Decisão do dono (04/12/2026): SHELLS TOWN, na ordem do mangá (cap. 2–7). Ela será construída no lugar da ilha da Marinha 153 do Mine Piece, mantendo o id
## (como a Dawn manteve `ilha_vila_comercio`). Plano em docs/SHELLS_TOWN_PLANO.md. A Arlong fica para mais adiante na jornada.
const QUARTA := "ilha_marinha_153"
## 5ª ilha (10/12/2026, docs/ORANGE_TOWN_PLANO.md): Orange Town, o arco do Buggy (mangá cap. 8–21). Desbloqueio `ilha_quinta`, dado
## pela despedida do Coby. Gerada por tools/mapa_ilha/gerar_ilha_orange_town.gd, num anexo do mapa (`orange_town.json`).
const QUINTA := "ilha_orange_town"
## 6ª ilha (10/12/2026, docs/SYRUP_VILLAGE_PLANO.md): a Vila Syrup, arco do Kuro (mangá cap. 23–41). Desbloqueio `ilha_sexta` (fase B).
const SEXTA := "ilha_syrup"
## 7ª parada (10/12/2026, docs/BARATIE_PLANO.md): o restaurante-navio; `chegada` = onde o jogador aparece, em metros do centro da placa.
const SETIMA := "ilha_baratie"
## 8ª parada (10/12/2026, docs/ARLONG_PARK_PLANO.md): o arco do Arlong sobre a Arlong Island construída em 02/12.
const OITAVA := "ilha_arlong"
## 9ª parada (11/12/2026, docs/LOGUETOWN_PLANO.md).
const NONA := "ilha_loguetown"
## 10ª parada, a primeira da Grand Line (11/12/2026, docs/CABO_GEMEO_PLANO.md).
const DECIMA := "ilha_cabo_gemeo"
## 11ª parada (11/12/2026, docs/WHISKEY_PEAK_PLANO.md).
const DECIMA_PRIMEIRA := "ilha_whiskey_peak"
## 12ª parada (11/12/2026, docs/LITTLE_GARDEN_PLANO.md).
const DECIMA_SEGUNDA := "ilha_little_garden"
## 13ª parada (11/12/2026, docs/DRUM_PLANO.md).
const DECIMA_TERCEIRA := "ilha_drum"
## 14ª parada (11/12/2026, docs/ALABASTA_PLANO.md).
const DECIMA_QUARTA := "ilha_alabasta"
## 15ª parada (11/12/2026, docs/JAYA_PLANO.md).
const DECIMA_QUINTA := "ilha_jaya"
## 16ª parada (11/12/2026, docs/SKYPIEA_PLANO.md).
const DECIMA_SEXTA := "ilha_skypiea"
## 17ª parada (11/12/2026, docs/WATER7_PLANO.md).
const DECIMA_SETIMA := "ilha_water7"
## 18ª parada (11/12/2026, docs/ENIES_LOBBY_PLANO.md).
const DECIMA_OITAVA := "ilha_enies_lobby"
## 19ª parada (11/12/2026, docs/THRILLER_BARK_PLANO.md).
const DECIMA_NONA := "ilha_thriller_bark"
## 20ª parada (11/12/2026, docs/SABAODY_PLANO.md).
const VIGESIMA := "ilha_sabaody"
## 21ª parada (11/12/2026, docs/AMAZON_LILY_PLANO.md).
const VIGESIMA_PRIMEIRA := "ilha_amazon_lily"
## 22ª parada (11/12/2026, docs/MARINEFORD_PLANO.md).
const VIGESIMA_SEGUNDA := "ilha_marineford"
## Ilhas das estruturas do Mine Piece (18/10/2026, docs/ESTRUTURAS_MINE_PIECE_PLANO.md; geradas
## por tools/mapa_ilha/gerar_ilhas_mine_piece.gd): uma por facção em volta do East Blue
## (teto 30) e as da Grand Line a leste, com teto maior.
const TABELA := {
	INICIAL: {"niveis": Vector2i(1, 30), "nome": "Ilha Inicial", "base": "baseplate", "mar": "east_blue", "elenco_mp": ["pirate", "suzume", "chouchou"]},
	# 05/12/2026 (pedido do dono): nos Macacos o mod só põe marinheiros e piratas comuns — antes vinham Buggy, Cabaji, Zoro, Arlong… (regra east_blue).
	MACACOS: {"niveis": Vector2i(30, 60), "nome": "Ilha dos Macacos", "base": "baseplate_macacos", "mar": "east_blue", "elenco_mp": ["marine", "pirate"]},
	COMERCIO: {"niveis": Vector2i(60, 100), "nome": "Dawn Island", "base": "baseplate_comercio", "mar": "east_blue"},
	QUINTA: {"niveis": Vector2i(140, 180), "nome": "Orange Town", "base": "baseplate_orange_town", "mar": "east_blue", "elenco_mp": ["pirate"]},
	SEXTA: {"niveis": Vector2i(180, 230), "nome": "Vila Syrup", "base": "baseplate_syrup", "mar": "east_blue", "elenco_mp": ["pirate"]},
	SETIMA: {"niveis": Vector2i(230, 280), "nome": "Baratie", "base": "baseplate_baratie", "mar": "east_blue", "elenco_mp": ["nenhum"], "chegada": Vector2(0, 25)},
	EAST_BLUE: {"niveis": Vector2i(100, 340), "nome": "Ilha do East Blue", "base": "baseplate_east_blue", "mar": "east_blue"},
	"ilha_marinha_153": {"niveis": Vector2i(100, 140), "nome": "Shells Town", "base": "baseplate_marinha_153", "mar": "east_blue"},
	"ilha_acampamento_pirata": {"niveis": Vector2i(30, 60), "nome": "Acampamento Pirata", "base": "baseplate_acampamento_pirata", "mar": "east_blue"},
	"ilha_acampamento_bandido": {"niveis": Vector2i(30, 60), "nome": "Acampamento Bandido", "base": "baseplate_acampamento_bandido", "mar": "east_blue"},
	"ilha_vila_shimotsuki": {"niveis": Vector2i(100, 180), "nome": "Vila Shimotsuki", "base": "baseplate_vila_shimotsuki", "mar": "east_blue"},
	"ilha_water_seven": {"niveis": Vector2i(900, 990), "nome": "Water Seven", "base": "baseplate_water_seven", "mar": "grand_line"},
	"ilha_wano": {"niveis": Vector2i(1350, 1500), "nome": "Wano", "base": "baseplate_wano", "mar": "grand_line"},
	"ilha_shandora": {"niveis": Vector2i(820, 900), "nome": "Shandora", "base": "baseplate_shandora", "mar": "grand_line"},
	# Arlong Island (02/12/2026): a 4ª ilha da campanha; Arlong Park com homens-peixe comuns (tools/mapa_ilha/gerar_ilha_arlong.gd).
	OITAVA: {"niveis": Vector2i(280, 340), "nome": "Arlong Island", "base": "baseplate_arlong", "mar": "east_blue"},
	# Ilhas de feras gigantes (23/12/2026, docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md): SECUNDÁRIAS, fora da `JORNADA`, então a bússola não aponta.
	# `elenco_mp` com id que não existe = ninguém do spawn natural (lista vazia seria "sem restrição").
	"ilha_animais_raros": {"niveis": Vector2i(170, 200), "nome": "Ilha dos Animais Raros", "base": "baseplate_animais_raros", "mar": "east_blue", "elenco_mp": ["nenhum"]},
	"ilha_tundra": {"niveis": Vector2i(60, 100), "nome": "Ilha da Tundra", "base": "baseplate_tundra", "mar": "east_blue", "elenco_mp": ["nenhum"]},
	"ilha_congelada": {"niveis": Vector2i(100, 140), "nome": "Deserto Congelado", "base": "baseplate_congelada", "mar": "east_blue", "elenco_mp": ["nenhum"]},
	"ilha_arvores": {"niveis": Vector2i(60, 100), "nome": "Ilha das Árvores Gigantes", "base": "baseplate_arvores", "mar": "east_blue", "elenco_mp": ["nenhum"]},
	"ilha_deserto": {"niveis": Vector2i(280, 340), "nome": "Ilha do Deserto", "base": "baseplate_deserto", "mar": "east_blue", "elenco_mp": ["nenhum"]},
	"ilha_montanha": {"niveis": Vector2i(340, 400), "nome": "Ilha da Montanha", "base": "baseplate_montanha", "mar": "east_blue", "elenco_mp": ["nenhum"]},
	"ilha_gigante": {"niveis": Vector2i(340, 400), "nome": "Ilha Gigante", "base": "baseplate_gigante", "mar": "east_blue", "elenco_mp": ["nenhum"]},
	"ilha_canion": {"niveis": Vector2i(230, 280), "nome": "Ilha do Cânion", "base": "baseplate_canion", "mar": "east_blue", "elenco_mp": ["nenhum"]},
	"ilha_ninho": {"niveis": Vector2i(140, 180), "nome": "Ilha do Ninho", "base": "baseplate_ninho", "mar": "east_blue", "elenco_mp": ["nenhum"]},
	DECIMA: {"niveis": Vector2i(400, 460), "nome": "Cabo Gêmeo", "base": "baseplate_cabo_gemeo", "mar": "grand_line", "elenco_mp": ["pirate"]},
	VIGESIMA_SEGUNDA: {"niveis": Vector2i(1350, 1500), "nome": "Marineford", "base": "baseplate_marineford", "mar": "grand_line", "elenco_mp": ["pirate"]},
	VIGESIMA_PRIMEIRA: {"niveis": Vector2i(1270, 1350), "nome": "Amazon Lily", "base": "baseplate_amazon_lily", "mar": "grand_line", "elenco_mp": ["pirate"]},
	VIGESIMA: {"niveis": Vector2i(1180, 1270), "nome": "Arquipélago Sabaody", "base": "baseplate_sabaody", "mar": "grand_line", "elenco_mp": ["pirate"]},
	DECIMA_NONA: {"niveis": Vector2i(1080, 1180), "nome": "Thriller Bark", "base": "baseplate_thriller_bark", "mar": "grand_line", "elenco_mp": ["pirate"]},
	DECIMA_OITAVA: {"niveis": Vector2i(990, 1080), "nome": "Enies Lobby", "base": "baseplate_enies_lobby", "mar": "grand_line", "elenco_mp": ["pirate"]},
	DECIMA_SETIMA: {"niveis": Vector2i(900, 990), "nome": "Water 7", "base": "baseplate_water7", "mar": "grand_line", "elenco_mp": ["pirate"]},
	DECIMA_SEXTA: {"niveis": Vector2i(820, 900), "nome": "Skypiea", "base": "baseplate_skypiea", "mar": "grand_line", "elenco_mp": ["pirate"]},
	DECIMA_QUINTA: {"niveis": Vector2i(740, 820), "nome": "Jaya", "base": "baseplate_jaya", "mar": "grand_line", "elenco_mp": ["pirate"]},
	DECIMA_QUARTA: {"niveis": Vector2i(660, 740), "nome": "Alabasta", "base": "baseplate_alabasta", "mar": "grand_line", "elenco_mp": ["pirate"]},
	DECIMA_TERCEIRA: {"niveis": Vector2i(590, 660), "nome": "Drum Island", "base": "baseplate_drum", "mar": "grand_line", "elenco_mp": ["pirate"]},
	DECIMA_SEGUNDA: {"niveis": Vector2i(520, 590), "nome": "Little Garden", "base": "baseplate_little_garden", "mar": "grand_line", "elenco_mp": ["pirate"]},
	DECIMA_PRIMEIRA: {"niveis": Vector2i(460, 520), "nome": "Whiskey Peak", "base": "baseplate_whiskey_peak", "mar": "grand_line", "elenco_mp": ["pirate"]},
	NONA: {"niveis": Vector2i(340, 400), "nome": "Loguetown", "base": "baseplate_loguetown", "mar": "east_blue", "elenco_mp": ["pirate", "marine"]},
}
## A ordem da viagem (19/12/2026): a bússola do vendedor de barcos leva à próxima desta lista. Ilha nova na jornada = mais uma entrada.
const JORNADA: Array[String] = [INICIAL, MACACOS, COMERCIO, QUARTA, QUINTA, SEXTA, SETIMA, OITAVA, NONA, DECIMA, DECIMA_PRIMEIRA, DECIMA_SEGUNDA,
	DECIMA_TERCEIRA, DECIMA_QUARTA, DECIMA_QUINTA, DECIMA_SEXTA, DECIMA_SETIMA, DECIMA_OITAVA, DECIMA_NONA, VIGESIMA, VIGESIMA_PRIMEIRA, VIGESIMA_SEGUNDA]


## A ilha depois de `id` na jornada; "" = fora dela ou na última.
static func proxima(id: String) -> String:
	var i := JORNADA.find(id)
	return JORNADA[i + 1] if i >= 0 and i + 1 < JORNADA.size() else ""


## Faixa de nível dos inimigos da ilha (17/12/2026): os comuns ficam entre `x` e `y`; os chefes, em `y`. Não bloqueia a viagem.
## Ilha desconhecida ("" = no mar): Vector2i.ZERO.
static func niveis(id: String) -> Vector2i:
	return TABELA.get(id, {}).get("niveis", Vector2i.ZERO)


## Além da placa ainda é "na ilha": o anel de praia (24 m) e o raso da costa.
const MARGEM := 40.0


## Elenco do Mine Piece liberado no spawn natural da ilha (ids de ficha). Vazio = sem restrição.
## Decisão do dono (25/11/2026): a primeira ilha só tem pirata, suzume (o "galo") e Chouchou;
## os demais voltam em outras ilhas conforme forem reconstruídos (ver docs/MINE_PIECE_MEDICAO_MODIFICACAO.md).
static func elenco_mp(id: String) -> Array:
	return TABELA.get(id, {}).get("elenco_mp", [])


static func existe(id: String) -> bool:
	return TABELA.has(id)


static func nome(id: String) -> String:
	return str(TABELA.get(id, {}).get("nome", id))


## O mar da ilha (o da raid do Mine Piece): "east_blue" ou "grand_line".
static func mar(id: String) -> String:
	return str(TABELA.get(id, {}).get("mar", ""))


## A placa (Rect2 em x, z) de cada ilha cadastrada que existe no mapa: id → Rect2.
static func caixas(mapa: Dictionary) -> Dictionary:
	var bases: Array = []
	for p: Dictionary in mapa.get("pecas", []):
		var id := String(p.get("id", ""))
		if p.get("tipo") == "caixa" and (id == "baseplate" or id.begins_with("baseplate_")):
			bases.append(p)
	var saida := {}
	for grupo in FundoDoMar.agrupar(bases):
		for ilha in TABELA:
			if grupo.any(func(b: Dictionary) -> bool: return b["id"] == TABELA[ilha]["base"]):
				saida[ilha] = FundoDoMar.caixa_de(grupo)
	return saida


## Distância (m, no plano) de `p` até a placa: 0 em cima dela.
static func distancia(caixa: Rect2, p: Vector3) -> float:
	var q := Vector2(p.x, p.z)
	return q.distance_to(q.clamp(caixa.position, caixa.end))


## Em qual ilha `p` está (até `margem` da placa); "" = no mar.
static func ilha_em(caixas_: Dictionary, p: Vector3, margem := MARGEM) -> String:
	var melhor := ""
	var menor := INF
	for id in caixas_:
		var d := distancia(caixas_[id], p)
		if d <= margem and d < menor:
			melhor = id
			menor = d
	return melhor
