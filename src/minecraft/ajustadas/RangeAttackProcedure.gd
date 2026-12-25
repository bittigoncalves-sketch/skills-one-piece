# INVÓLUCRO (05/12/2026) de RangeAttackProcedure: a MESMA procedure gerada, mais o registro do cubo de dano para o aviso vermelho das técnicas dos
# inimigos fortes (`AvisosDeTecnica.ao_golpe`: acende o aviso no 1º contato; na medição, guarda onde o golpe caiu). Não muda nada do que o mod faz.
extends RefCounted
const ORIGINAL := preload("res://src/minecraft/gerado/procedures/RangeAttackProcedure.gd")

static func execute(world, x: float, y: float, z: float, entity) -> void:
	if entity != null and not world.isClientSide():
		if AvisosDeTecnica.adia_golpe(entity, x, y, z, func() -> void: AvisosDeTecnica.executar_range(entity, x, y, z, func() -> void: ORIGINAL.execute(world, x, y, z, entity))):
			return                                          # golpe repetido: segurado pelo aviso (12/12/2026)
		AvisosDeTecnica.ao_golpe(entity, x, y, z)
	AvisosDeTecnica.executar_range(entity, x, y, z, func() -> void: ORIGINAL.execute(world, x, y, z, entity))
