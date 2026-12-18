class_name RegrasDaColeta
extends RefCounted
## COLETÁVEIS DA DAWN — lógica pura (04/12/2026, docs/DAWN_VEGETACAO_PLANO.md §3–4). Sem cena: o que cada planta dá, onde nasce,
## quanto demora a rebrotar e quando se pode colher. A cena (`ColetaDaDawn`) só posiciona, mostra e chama `colher`.
##
## Zonas em coordenadas LOCAIS da ilha (as mesmas da fauna, docs/DAWN_FAUNA_E_EVENTOS_PLANO.md §2).
## Números a calibrar no playtest.

## id da planta → {item, qtd [mín, máx], rebrota (s de jogo), noite (só colhe à noite), cor (visual provisório), zonas [[centro, raio, n]]}
const PLANTAS := {
	"concha": {"nome": "Concha", "item": "concha", "qtd": [1, 2], "rebrota": 300.0, "cor": Color(0.96, 0.86, 0.78),
		"zonas": [[Vector2(-40, 218), 14.0, 6], [Vector2(40, 218), 14.0, 6]]},      # faixa de areia dos dois lados do cais (a placa acaba em ±236)
	"amoreira": {"nome": "Amoreira", "item": "amora", "qtd": [2, 3], "rebrota": 300.0, "cor": Color(0.42, 0.12, 0.45),
		"zonas": [[Vector2(-120, 60), 35.0, 5], [Vector2(120, 60), 35.0, 5]]},
	"camomila": {"nome": "Camomila", "item": "camomila", "qtd": [1, 2], "rebrota": 300.0, "cor": Color(1.0, 0.95, 0.55),
		"zonas": [[Vector2(-110, 70), 30.0, 6], [Vector2(110, 40), 30.0, 6]]},
	"cogumelo_marrom": {"nome": "Cogumelo marrom", "item": "cogumelo_marrom", "qtd": [1, 2], "rebrota": 360.0, "cor": Color(0.62, 0.42, 0.24),
		"zonas": [[Vector2(0, 0), 45.0, 10]]},
	"cogumelo_vermelho": {"nome": "Cogumelo vermelho", "item": "cogumelo_vermelho", "qtd": [1, 1], "rebrota": 360.0, "cor": Color(0.88, 0.12, 0.1),
		"zonas": [[Vector2(-20, 10), 45.0, 6], [Vector2(0, -110), 35.0, 4]]},
	"erva_cura": {"nome": "Erva-cura", "item": "erva_cura", "qtd": [1, 2], "rebrota": 480.0, "cor": Color(0.2, 0.85, 0.45),
		"zonas": [[Vector2(-25, -118), 16.0, 5], [Vector2(20, -100), 30.0, 4]]},
	"samambaia": {"nome": "Samambaia", "item": "samambaia", "qtd": [1, 2], "rebrota": 240.0, "cor": Color(0.18, 0.5, 0.2),
		"zonas": [[Vector2(0, -110), 40.0, 10]]},
	"junco": {"nome": "Junco", "item": "junco", "qtd": [2, 3], "rebrota": 240.0, "cor": Color(0.6, 0.68, 0.3),
		"zonas": [[Vector2(-25, -118), 15.0, 8]]},
	"cogumelo_lume": {"nome": "Cogumelo-lume", "item": "cogumelo_lume", "qtd": [1, 1], "rebrota": 720.0, "noite": true,
		"cor": Color(0.35, 0.95, 1.0), "zonas": [[Vector2(0, -115), 35.0, 8]]},
	# Raro de verdade: só 2 moitas na ilha toda têm o trevo de 4 folhas (o resto do trevo é decoração).
	"trevo_4": {"nome": "Trevo de 4 folhas", "item": "trevo_4", "modelo": "moita_trevo", "qtd": [1, 1], "rebrota": 1800.0, "cor": Color(0.45, 1.0, 0.35),
		"zonas": [[Vector2(-120, 60), 40.0, 1], [Vector2(120, 50), 40.0, 1]]},
}
const ALCANCE := 2.6                  # m do jogador à planta para o E colher


## Quantas plantas de cada tipo a ilha tem (soma das zonas).
static func total(id: String) -> int:
	var n := 0
	for z: Array in PLANTAS[id]["zonas"]:
		n += int(z[2])
	return n


## Pontos locais (x, z) de todas as plantas, sorteados de forma ESTÁVEL (mesma semente = mesmos lugares entre sessões e no teste).
## [{id, local: Vector2}] — a altura vem da cena (raio no relevo).
static func pontos(semente := 4122026) -> Array[Dictionary]:
	var r := RandomNumberGenerator.new()
	var lista: Array[Dictionary] = []
	for id: String in PLANTAS:
		r.seed = semente + hash(id)
		for z: Array in PLANTAS[id]["zonas"]:
			var c: Vector2 = z[0]
			for i in int(z[2]):
				var ang := r.randf() * TAU
				var dist := sqrt(r.randf()) * float(z[1])          # √: uniforme na área do disco, não amontoado no centro
				lista.append({"id": id, "local": c + Vector2(cos(ang), sin(ang)) * dist})
	return lista


## Colher: {item, qtd} ou {"erro": motivo}. `noite`: se é noite agora; `rng` sorteia a quantidade.
static func colher(id: String, noite: bool, rng: RandomNumberGenerator) -> Dictionary:
	if not PLANTAS.has(id):
		return {"erro": "planta desconhecida"}
	var f: Dictionary = PLANTAS[id]
	if bool(f.get("noite", false)) and not noite:
		return {"erro": "%s só brilha (e só se colhe) à noite" % f["nome"]}
	var q: Array = f["qtd"]
	return {"item": f["item"], "qtd": rng.randi_range(int(q[0]), int(q[1]))}


## Modelo da loja desta planta (`dawn_planta_<modelo>`; o trevo de 4 folhas mora numa moita de trevo).
static func modelo(id: String) -> String:
	return "dawn_planta_" + str(PLANTAS[id].get("modelo", id))


## Só aparece agora? (o cogumelo-lume some de dia)
static func visivel(id: String, noite: bool) -> bool:
	return noite or not bool(PLANTAS[id].get("noite", false))
