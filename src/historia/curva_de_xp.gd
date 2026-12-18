extends RefCounted
# ============================================================================
#  CURVA DE XP ATÉ O NÍVEL 1500 (17/12/2026). Todos os números do XP ficam AQUI.
#
#    xp_base(n) = 20 + 5n            → XP de um inimigo comum de nível n
#    do nível n ao n+1 = 25 xp_base(n)  → "cerca de 25 inimigos do seu nível por nível" (escolha do dono)
#    abate = xp_base(nível do inimigo) × tipo (comum 1, forte 3, chefe 25 = um nível inteiro)
#    inimigo mais de 10 níveis abaixo: 10 % · mais de 10 acima: conta como nível + 10
#    moedas do abate = (1 + nível do inimigo / 20) × (chefe 25, resto 1)
#    missão = 3 níveis do nível mínimo da ilha dela (opcional: 1)
# ============================================================================
const COMUM := 1
const FORTE := 3
const CHEFE := 25
const INIMIGOS_POR_NIVEL := 25
const FOLGA_DE_NIVEL := 10
const FRACAO_DE_INIMIGO_FRACO := 0.1


static func xp_base(nivel: int) -> int:
	return 20 + 5 * maxi(nivel, 1)


static func xp_para(nivel: int) -> int:
	return INIMIGOS_POR_NIVEL * xp_base(nivel)


static func de_abate(nivel_inimigo: int, tipo: int, nivel_jogador: int) -> int:
	var xp := float(xp_base(mini(nivel_inimigo, nivel_jogador + FOLGA_DE_NIVEL)) * tipo)
	if nivel_inimigo < nivel_jogador - FOLGA_DE_NIVEL:
		xp *= FRACAO_DE_INIMIGO_FRACO
	return maxi(roundi(xp), 1)


static func moedas_de_abate(nivel_inimigo: int, tipo: int) -> int:
	return (1 + maxi(nivel_inimigo, 1) / 20) * (CHEFE if tipo == CHEFE else 1)


static func de_missao(nivel_da_ilha: int, niveis: int) -> int:
	var total := 0
	for i in niveis:
		total += xp_para(nivel_da_ilha + i)
	return total
