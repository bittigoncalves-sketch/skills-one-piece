class_name DificuldadeDoInimigo
extends RefCounted
## NÍVEL DE DIFICULDADE DE UM INIMIGO CONTRA O JOGADOR (27/11/2026, pedido do dono: "use a diferença de dano e os status dos inimigos").
## É o número "L<n>" acima da cabeça (`BarrasDeCriaturas`). Compara os dois lados com as MESMAS contas de dano do jogo:
##
##   golpes_para_matar_o_jogador = vida do jogador / dano que UM golpe do inimigo causa a ele
##   golpes_para_matar_o_inimigo = vida do inimigo / dano que UM golpe do jogador causa a ele
##   razão   = golpes_para_matar_o_inimigo / golpes_para_matar_o_jogador        (>1: o inimigo ganha a troca de golpes)
##   L       = clamp(ceil(razão), 1, 99)
##
## Ou seja: L1 = o inimigo cai antes (ou junto) de derrubar o jogador; L2 = precisa de mais de 1× e até 2× os golpes do jogador; e assim por diante.
## Inimigo que não machuca (presa, doméstico) é sempre L1; imune ao golpe do jogador vai ao teto.
##
## Entradas (todas já existem no jogo, nada novo a manter):
##   jogador: vida = `Atributos.hp_maximo(nível)`; golpe = punho (1) + Força do nível (`bonus_fisico`); recebe pelas contas do nível
##     (`Atributos.dano_recebido`: armadura, tenacidade, Resistência). Atualiza sozinho com o nível.
##   personagem do Mine Piece: golpe = `dano_corpo` + 3×(Força+1); defesa viva (`_defesa_viva`: armadura, tenacidade, Resistência); vida atual máxima.
##   bicho/besta: golpe = `ficha.dano` × `ESCALA_DE_DANO`; sem armadura; vida atual máxima.
##   ambos: × `fator_dano_nivel` do inimigo (`NivelDosInimigos`) e os fatores da campanha (`DanoDaHistoria`: o jogador causa 0,5 e recebe 1,0).
## Limites declarados: conta UM golpe básico de cada lado — não considera velocidade de ataque, alcance, técnicas, frutas do jogador nem a esquiva. Boa para
## ordenar inimigos; não é simulação de luta. Gatilho para refinar: se o rótulo enganar em jogo (inimigo à distância, ou jogador com fruta forte), somar o
## dano por segundo (recarga da ficha) e a melhor técnica do jogador.
const Atributos := preload("res://src/historia/atributos_mine_piece.gd")
const PUNHO_BASE := 1.0
const TETO := 99
const MUITO := 1.0e9


## Golpe básico do jogador no nível `nivel`, ANTES da armadura do alvo (e do fator da campanha).
static func golpe_do_jogador(nivel: int) -> float:
	return PUNHO_BASE + Atributos.bonus_fisico(nivel)


## {"vida", "golpe", "defesa": {armadura, tenacidade, resistencia}} do inimigo `no` (valores vivos).
static func status_do_inimigo(no: Node) -> Dictionary:
	var vida := float(no.get("max_health")) if no.get("max_health") != null else 1.0
	var ficha: Variant = no.get("ficha")
	var golpe := 0.0
	var defesa := {}
	if ficha is Dictionary and ((ficha as Dictionary).has("dano_corpo") or (ficha as Dictionary).has("forca")):
		var f: Dictionary = ficha
		var forca := float(f.get("forca", -1.0))
		golpe = float(f.get("dano_corpo", 1.0)) + (3.0 * (forca + 1.0) if forca >= 0.0 else 0.0)
		defesa = no.call("_defesa_viva") if no.has_method("_defesa_viva") else f
	elif ficha is Dictionary:
		golpe = float((ficha as Dictionary).get("dano", 0.0)) * AnimalDaIlha.ESCALA_DE_DANO
	golpe *= float(no.get_meta("fator_dano_nivel", 1.0)) if no.has_meta("fator_dano_nivel") else 1.0
	return {"vida": maxf(vida, 1.0), "golpe": golpe, "defesa": defesa}


## Razão golpes-do-jogador / golpes-do-inimigo a partir dos números (testável sem nó). `defesa` do inimigo no formato de `DadosEastBlue.dano_recebido`.
static func razao(vida_inimigo: float, golpe_inimigo: float, defesa_inimigo: Dictionary, nivel_do_jogador: int) -> float:
	var ao_jogador := Atributos.dano_recebido(golpe_inimigo * DanoDaHistoria.fator_recebido, nivel_do_jogador)
	if ao_jogador <= 0.001:
		return 0.0                                   # não machuca: nunca passa de L1
	var ao_inimigo := DadosEastBlue.dano_recebido(defesa_inimigo, golpe_do_jogador(nivel_do_jogador) * DanoDaHistoria.fator)
	if ao_inimigo <= 0.001:
		return MUITO                                 # o golpe do jogador não o arranha
	var golpes_para_matar_o_jogador := float(Atributos.hp_maximo(nivel_do_jogador)) / ao_jogador
	var golpes_para_matar_o_inimigo := vida_inimigo / ao_inimigo
	return golpes_para_matar_o_inimigo / golpes_para_matar_o_jogador


static func nivel_de_dificuldade(razao_: float) -> int:
	return clampi(ceili(razao_), 1, TETO)


## O "L" do inimigo `no` contra um jogador de nível `nivel_do_jogador`.
static func nivel(no: Node, nivel_do_jogador: int) -> int:
	var s := status_do_inimigo(no)
	return nivel_de_dificuldade(razao(float(s["vida"]), float(s["golpe"]), s["defesa"], maxi(nivel_do_jogador, 1)))
