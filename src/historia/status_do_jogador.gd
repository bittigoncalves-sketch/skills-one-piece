class_name StatusDoJogador
extends RefCounted
# ============================================================================
#  STATUS DO PERSONAGEM (17/12/2026, pedido do dono): números fixos e PONTOS por nível.
#  Quatro status, cada um com base, ganho por ponto e teto de pontos. "Combate" vale para soco,
#  chute, armas e espadas; "fruta" para as técnicas da Akuma no Mi.
#
#  Contas (todos os ajustes ficam AQUI):
#    pontos = 3 por nível ganho; teto de 1500 pontos por status; nível máximo 1500
#    → 4497 pontos no fim: dá para encher quase 3 dos 4 status.
#    Dano = dano do golpe × (status / base). Combate 10 → 310 (×31); fruta idem.
#    Vida 100 → 3100; energia 100 → 1600.
#  O inimigo de nível L equivale a um jogador de nível L com os pontos divididos igualmente
#  (`fator_de_inimigo`), então a luta entre iguais dura sempre o mesmo.
# ============================================================================
const NIVEL_MAXIMO := 1500
const PONTOS_POR_NIVEL := 3
const TETO_DE_PONTOS := 1500
const STATUS: Array[String] = ["combate", "fruta", "vida", "energia"]
const NOMES := {"combate": "Combate", "fruta": "Fruta do Diabo", "vida": "Vida", "energia": "Energia"}
const RESUMOS := {
	"combate": "Dano de socos, chutes, armas e espadas.",
	"fruta": "Dano das técnicas da Akuma no Mi.",
	"vida": "Vida máxima.",
	"energia": "Energia máxima para técnicas.",
}
const BASE := {"combate": 10.0, "fruta": 10.0, "vida": 100.0, "energia": 100.0}
const POR_PONTO := {"combate": 0.2, "fruta": 0.2, "vida": 2.0, "energia": 1.0}

## A vida base antiga (Minecraft) era 20; agora é 100: o dano que chega ao jogador sobe na mesma proporção.
const ESCALA_DA_VIDA := 5.0
## Os custos `custo_mod` foram escritos para uma barra de 600 (a do mod no nível 1).
const ESCALA_DE_CUSTO_DO_MOD := 100.0 / 600.0
## Regeneração de energia por segundo, em fração do máximo (a do mod no nível 1: 4 de 600).
const REGEN_DE_ENERGIA_PCT := 4.0 / 600.0
## Inimigo: +1,5 % de vida e dano por nível = 3 pontos / 4 status × 0,2 / 10.
const INIMIGO_POR_NIVEL := 0.015


static func pontos_do_nivel(nivel: int) -> int:
	return PONTOS_POR_NIVEL * (clampi(nivel, 1, NIVEL_MAXIMO) - 1)


static func valor(status: String, pontos: int) -> float:
	return float(BASE[status]) + float(POR_PONTO[status]) * clampi(pontos, 0, TETO_DE_PONTOS)


## Multiplicador de dano de quem tem `pontos` no status (1 sem pontos).
static func fator(status: String, pontos: int) -> float:
	return valor(status, pontos) / float(BASE[status])


## Tiro de inimigo (17/12/2026, pedido do dono): com a vida ×5, os 12 do mosquete eram 60 de 100 já no nível 1. Atirador fraco bate menos:
## 35% no nível 1, subindo em linha reta até o dano cheio no 60.
const TIRO_NO_NIVEL_1 := 0.35
const NIVEL_DO_TIRO_CHEIO := 60


static func fator_de_tiro(nivel: int) -> float:
	return lerpf(TIRO_NO_NIVEL_1, 1.0, clampf(float(nivel - 1) / float(NIVEL_DO_TIRO_CHEIO - 1), 0.0, 1.0))


static func fator_de_inimigo(nivel: int) -> float:
	return 1.0 + INIMIGO_POR_NIVEL * float(maxi(nivel - 1, 0))


## Só o que é válido: status conhecido, dentro do teto e do total que o nível dá.
static func sanear(bruto: Variant, nivel: int) -> Dictionary:
	var saida := {}
	var sobra := pontos_do_nivel(nivel)
	for status in STATUS:
		var v: Variant = (bruto as Dictionary).get(status, 0) if bruto is Dictionary else 0
		var n := clampi(int(v) if v is int or v is float else 0, 0, mini(TETO_DE_PONTOS, sobra))
		sobra -= n
		if n > 0:
			saida[status] = n
	return saida


## Custo de uma técnica do mod neste corpo (fora da história: o número de sempre).
static func fator_de_custo_do_mod(ator: Object) -> float:
	return ESCALA_DE_CUSTO_DO_MOD if ator != null and ator.has_meta("nivel_historia") else 1.0
