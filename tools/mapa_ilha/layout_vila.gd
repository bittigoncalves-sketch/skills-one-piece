extends RefCounted
## Layout da vila da Ilha Inicial reorganizada em bairros (26/11/2026) — fonte única de `reorganizar_vila.gd`.
## Coordenadas de MUNDO (x leste, z sul). As ruas são as estradas que já existem no relevo (`planta.json`): a vila é uma praça com 3 braços.
##   Rua do Porto (leste)   -> Bairro Comercial (estalagem, ferraria, barracas).
##   Rua do Sul (sudoeste)  -> Bairro Residencial (casas voxel em duas fileiras, voltadas para a rua).
##   Rua Norte (norte)      -> Bairro Cívico (templo e casas, caminho das fazendas).
## Plano e decisões: docs/VILA_INICIAL_REORGANIZADA.md

const PRACA := Vector2(140, 20)
const RAIO_PRACA := 13.0

## Pontos de controle das estradas (a vila usa só o começo de cada uma).
const RUA_PORTO := [Vector2(150, 20), Vector2(190, 32), Vector2(240, 40)]
const RUA_SUL := [Vector2(150, 20), Vector2(90, 50), Vector2(40, 70)]
const RUA_NORTE := [Vector2(150, 20), Vector2(140, -60), Vector2(120, -130)]

## Meia largura da estrada + folga de calçada: distância mínima do eixo até a borda da fachada.
const RECUO_DA_RUA := 7.5

## Peças da vila antiga que ficam (reposicionadas ou não): o resto do grupo `vila` é trocado.
const MANTER := ["town_center-cuqufjeifh_1", "temple-nr264crtsr_1", "market_stalls_compact_1", "bandidos_guarda_da_vila"]
## Banco da praça: o modelo `bench` (1,9 × 0,9 × 0,7 m) ficava pequeno ao lado da fonte e do jogador (pedido do dono, 26/11/2026).
const ESCALA_DO_BANCO := 1.6
## Peças tiradas do mapa (26/11/2026): o NPC que vendia pets (domador). Aliados são só pirata e marinheiro básicos (`regras_de_aliados.gd`).
const REMOVER := ["npc_domador_1"]
## Grupos de vegetação limpos sob a pegada dos prédios novos.
const VEGETACAO := ["natureza", "campos", "coqueiros"]


## Ponto e direção (unitária) da polilinha a `s` metros do começo.
static func ponto_na_rua(pontos: Array, s: float) -> Dictionary:
	var resto := s
	for i in pontos.size() - 1:
		var a: Vector2 = pontos[i]
		var b: Vector2 = pontos[i + 1]
		var seg := a.distance_to(b)
		if resto <= seg:
			var dir := (b - a) / seg
			return {"p": a + dir * resto, "dir": dir}
		resto -= seg
	var ult: Vector2 = pontos[pontos.size() - 1]
	var pen: Vector2 = pontos[pontos.size() - 2]
	return {"p": ult, "dir": (ult - pen).normalized()}


## Centro de um prédio de profundidade `prof` na fileira de `lado` (+1/−1) da rua, a `s` m do começo, e o yaw que o volta para a rua.
static func na_fileira(pontos: Array, s: float, lado: int, prof: float) -> Dictionary:
	var r := ponto_na_rua(pontos, s)
	var dir: Vector2 = r["dir"]
	var normal := Vector2(-dir.y, dir.x) * float(lado)
	var centro: Vector2 = (r["p"] as Vector2) + normal * (RECUO_DA_RUA + prof * 0.5)
	return {"centro": centro, "yaw": rad_to_deg(atan2(-normal.x, -normal.y))}
