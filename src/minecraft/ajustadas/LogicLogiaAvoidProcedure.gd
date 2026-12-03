# AJUSTADA a partir de gerado/procedures/LogicLogiaAvoidProcedure.gd (02/12/2026) — NÃO é gerada e NÃO é equivalente à original: ver `Mc.AJUSTADAS`.
# POR QUE (pedido do dono, 02/12/2026: "retira o efeito logia de imunidade … desliga, não retira"): no mod, quem está com uma fruta logia
# e leva ataque físico tem o dano CANCELADO (`WhenEntityTakesDamageProcedure` → `cancel = true` + `LogiaDamageProcedure`). Aqui a regra do dono é
# "sem intangibilidade" (memória logias-transformacao-elemental); a imunidade fica DESLIGADA por padrão, mas o código original continua intacto.
# COMO LIGAR DE VOLTA: `LogicLogiaAvoidProcedure.IMUNIDADE_LOGIA = true` (ou remover a entrada de `Mc.AJUSTADAS`). Com `false` a função devolve
# sempre false: o golpe segue o fluxo normal de dano. Com `true` delega à procedure gerada, sem diferença.
extends RefCounted

static var IMUNIDADE_LOGIA := false
const ORIGINAL := "res://src/minecraft/gerado/procedures/LogicLogiaAvoidProcedure.gd"

static func execute(world, damagesource, entity, sourceentity) -> bool:
	if not IMUNIDADE_LOGIA:
		return false
	return load(ORIGINAL).execute(world, damagesource, entity, sourceentity)
