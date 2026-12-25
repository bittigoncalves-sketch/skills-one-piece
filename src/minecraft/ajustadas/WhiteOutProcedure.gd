# AJUSTADA de gerado/procedures/WhiteOutProcedure.gd (09/12/2026, relatório de teste: "boss Smoker responsável por lag altíssimo quando dispara skills").
# O QUE MUDA (só isto): a densidade da NÉVOA DO CHÃO. O original sorteia 50 % de 72 amostras × até 30 anéis por tick (~1000 amostras, cada uma com 2–12
# `getBlockState` + um `ParticleGeneratorProcedure`): ~100 ms de pico no mapa real (`tools/dev_tests/medir_smoker.gd`, golpe 30). Quem NÃO é jogador (chefe/inimigo)
# sorteia 12 % (`DENSIDADE_DA_NEVOA_DE_INIMIGO`) — ~4× menos amostras; jogador e dano/alcance/animação ficam IDÊNTICOS ao original.
# GATILHO: se a névoa do boss parecer rala no playtest, subir a constante (custo cresce linear); se `traduzir.py` regerar a original, refazer esta cópia.

extends RefCounted

const DENSIDADE_DA_NEVOA_DE_INIMIGO := 0.12

static func execute(world, x: float, y: float, z: float, entity) -> void:
	if (entity != null):
		var CNT6: float = 0.0
		var strength: float = 0.0
		var num1: float = 0.0
		var range_: float = 0.0
		var x_pos: float = 0.0
		var y_pos: float = 0.0
		var z_pos: float = 0.0
		var num3: float = 0.0
		var num2: float = 0.0
		var num4: float = 0.0
		var y_power: float = 0.0
		var z_power: float = 0.0
		var x_power: float = 0.0
		entity.getPersistentData().putDouble("cnt1", entity.getPersistentData().getDouble("cnt1") + 1.0)
		entity.getPersistentData().putDouble("cnt9", entity.getPersistentData().getDouble("cnt9") + 1.0)
		CNT6 = 1.0 + entity.getPersistentData().getDouble("cnt6") * 0.1
		entity.setDeltaMovement(Mc.novo(&"Vec3", [0.0, min(entity.getDeltaMovement().y, 0.0), 0.0]))
		if (Mc.e(entity, &"LivingEntity") and not (entity.level().isClientSide())):
			entity.addEffect(Mc.novo(&"MobEffectInstance", [Mc.efeito(&"minecraft:movement_slowdown"), 2, 9, false, false]))
		if (Mc.e(entity, &"LivingEntity") and not (entity.level().isClientSide())):
			entity.addEffect(Mc.novo(&"MobEffectInstance", [Mc.efeito(&"minepiece:attacking"), 5, 1, false, false]))
		if (entity.getPersistentData().getDouble("cnt1") <= 25.0):
			if (Mc.e(entity, &"LivingEntity") and not (entity.level().isClientSide())):
				entity.addEffect(Mc.novo(&"MobEffectInstance", [Mc.efeito(&"minepiece:cooldown_time"), int(entity.getPersistentData().getDouble("COOLDOWN_TICKS")), 0, false, false]))
			if (Mc.resto(entity.getPersistentData().getDouble("cnt9"), 5.0) == 1.0):
				if (Mc.e(entity, &"LivingEntity") and entity.getAttributes().hasAttribute(Mc.atributo(&"minepiece:animation_1"))):
					entity.getAttribute(Mc.atributo(&"minepiece:animation_1")).setBaseValue(-20.0)
				if (Mc.e(entity, &"LivingEntity") and entity.getAttributes().hasAttribute(Mc.atributo(&"minepiece:animation_2"))):
					entity.getAttribute(Mc.atributo(&"minepiece:animation_2")).setBaseValue(0.0)
				Mc.proc(&"PlayAnimationProcedure").execute(world, entity)
		if (entity.getPersistentData().getDouble("cnt1") >= 5.0 and entity.getPersistentData().getDouble("cnt1") <= 25.0):
			num1 = deg_to_rad(randf() * 360.0)
			num2 = min(5.0 * (entity.getPersistentData().getDouble("cnt1") - 5.0), 30.0)
			num3 = num2
			var index0: int = 0
			while index0 < int(num3):
				num2 -= 1
				var index1: int = 0
				while index1 < 72:
					if (randf() < (0.5 if Mc.e(entity, &"Player") else DENSIDADE_DA_NEVOA_DE_INIMIGO)):
						x_pos = entity.getX() + sin(num1) * num2
						y_pos = entity.getY()
						z_pos = entity.getZ() + cos(num1) * num2
						var index2: int = 0
						while index2 < 12:
							if (world.getBlockState(Mc.estatico(&"BlockPos", &"containing", [x_pos, y_pos, z_pos])).canOcclude()):
								y_pos += 1
							else:
								if (world.getBlockState(Mc.estatico(&"BlockPos", &"containing", [x_pos, y_pos - 1.0, z_pos])).canOcclude()):
									break
								y_pos -= 1
							index2 += 1
						Mc.proc(&"ParticleGeneratorProcedure").execute(world, 0.0, 1.0, 0.0, 1.5 * (num2 / 21.0), x_pos, entity.getX(), y_pos + Mc.estatico(&"Mth", &"nextDouble", [Mc.estatico(&"RandomSource", &"create", []), 0.0, 2.0]) * (num2 / 21.0), entity.getY(), z_pos, entity.getZ(), "minecraft:cloud")
					num1 += deg_to_rad(randf() * 10.0)
					index1 += 1
				index0 += 1
			if (entity.getPersistentData().getDouble("cnt2") == 0.0):
				entity.getPersistentData().putDouble("cnt2", 1.0)
				if (Mc.e(world, &"Level")):
					if (not (world.isClientSide())):
						world.playSound(null, Mc.estatico(&"BlockPos", &"containing", [x, y, z]), Mc.campo(&"ForgeRegistries", &"SOUND_EVENTS").getValue(Mc.novo(&"ResourceLocation", ["entity.wither.shoot"])), Mc.campo(&"SoundSource", &"NEUTRAL"), float((1.5 + CNT6)), 1.0)
					else:
						world.playLocalSound(x, y, z, Mc.campo(&"ForgeRegistries", &"SOUND_EVENTS").getValue(Mc.novo(&"ResourceLocation", ["entity.wither.shoot"])), Mc.campo(&"SoundSource", &"NEUTRAL"), float((1.5 + CNT6)), 1.0, false)
				if (Mc.e(world, &"Level")):
					if (not (world.isClientSide())):
						world.playSound(null, Mc.estatico(&"BlockPos", &"containing", [x, y, z]), Mc.campo(&"ForgeRegistries", &"SOUND_EVENTS").getValue(Mc.novo(&"ResourceLocation", ["entity.wither.shoot"])), Mc.campo(&"SoundSource", &"NEUTRAL"), float((1.5 + CNT6)), 0.5)
					else:
						world.playLocalSound(x, y, z, Mc.campo(&"ForgeRegistries", &"SOUND_EVENTS").getValue(Mc.novo(&"ResourceLocation", ["entity.wither.shoot"])), Mc.campo(&"SoundSource", &"NEUTRAL"), float((1.5 + CNT6)), 0.5, false)
			x_pos = entity.getX()
			y_pos = entity.getY()
			z_pos = entity.getZ()
			if (entity.getPersistentData().getDouble("cnt1") >= 25.0):
				if (Mc.e(((entity.getTarget() if Mc.e(entity, &"Mob") else null)), &"LivingEntity")):
					entity.getPersistentData().putBoolean("PRESS_Z", false)
				if (entity.getPersistentData().getDouble("cnt5") >= 4.0):
					entity.getPersistentData().putBoolean("PRESS_Z", false)
				if (entity.getPersistentData().getBoolean("PRESS_Z")):
					entity.getPersistentData().putDouble("cnt1", min(entity.getPersistentData().getDouble("cnt1"), 24.0))
					entity.getPersistentData().putDouble("cnt5", entity.getPersistentData().getDouble("cnt5") + 0.1)
		if (entity.getPersistentData().getDouble("cnt1") > 35.0):
			if (Mc.e(entity, &"LivingEntity") and entity.getAttributes().hasAttribute(Mc.atributo(&"minepiece:animation_1"))):
				entity.getAttribute(Mc.atributo(&"minepiece:animation_1")).setBaseValue(-16.0)
			if (Mc.e(entity, &"LivingEntity") and entity.getAttributes().hasAttribute(Mc.atributo(&"minepiece:animation_2"))):
				entity.getAttribute(Mc.atributo(&"minepiece:animation_2")).setBaseValue(0.0)
			Mc.proc(&"PlayAnimationProcedure").execute(world, entity)
			if (entity.getPersistentData().getDouble("cnt1") <= 45.0):
				x_pos = entity.getX()
				y_pos = entity.getY() + entity.getBbHeight() * 0.5
				z_pos = entity.getZ()
				if (Mc.e(world, &"ServerLevel")):
					world.getServer().getCommands().performPrefixedCommand(Mc.novo(&"CommandSourceStack", [Mc.campo(&"CommandSource", &"NULL"), Mc.novo(&"Vec3", [x_pos, y_pos, z_pos]), Mc.campo(&"Vec2", &"ZERO"), world, 4, "", Mc.estatico(&"Component", &"literal", [""]), world.getServer(), null]).withSuppressedOutput(), "particle minecraft:cloud ~ ~ ~ 1 1 1 4 30 force")
				var index3: int = 0
				while index3 < 8:
					Mc.proc(&"ParticleGeneratorCircleProcedure").execute(world, 8.0, 90.0, 0.0, 4.0, 2.0, x_pos, x_pos, entity.getY(), entity.getY() + randf(), 0.0, z_pos, z_pos, "minecraft:cloud")
					Mc.proc(&"ParticleGeneratorCircleProcedure").execute(world, 2.0, 90.0, 0.0, 4.0, 2.0, x_pos, x_pos, entity.getY(), entity.getY() + randf(), 0.0, z_pos, z_pos, "minecraft:cloud")
					index3 += 1
				entity.getPersistentData().putDouble("Damage", 18.0 * CNT6)
				entity.getPersistentData().putDouble("Range", 32.0 * CNT6)
				entity.getPersistentData().putDouble("knockback", 2.0)
				Mc.proc(&"RangeAttackProcedure").execute(world, x_pos, y_pos, z_pos, entity)
				if (Mc.resto(entity.getPersistentData().getDouble("cnt1"), 4.0) == 1.0):
					range_ = min((entity.getEffect(Mc.efeito(&"minecraft:damage_boost")).getAmplifier() if Mc.e(entity, &"LivingEntity") and entity.hasEffect(Mc.efeito(&"minecraft:damage_boost")) else 0), 30) * 0.25
					entity.getPersistentData().putDouble("BlockRange", 32.0 * CNT6)
					entity.getPersistentData().putDouble("BlockDamage", (0.1 + range_) * CNT6)
					entity.getPersistentData().putBoolean("noParticle", true)
					Mc.proc(&"BlockDestroyAllDirectionProcedure").execute(world, x_pos, y_pos, z_pos, entity)
				entity.getPersistentData().putDouble("Range", 32.0 * CNT6)
				entity.getPersistentData().putDouble("knockback", 2.0)
				entity.getPersistentData().putDouble("effect", 1.0)
				Mc.proc(&"KnockbackProcedure").execute(world, x_pos, y_pos, z_pos, entity)
				if (entity.getPersistentData().getDouble("cnt1") <= 36.0):
					if (Mc.e(world, &"Level")):
						if (not (world.isClientSide())):
							world.playSound(null, Mc.estatico(&"BlockPos", &"containing", [x_pos, y_pos, z_pos]), Mc.campo(&"ForgeRegistries", &"SOUND_EVENTS").getValue(Mc.novo(&"ResourceLocation", ["entity.generic.explode"])), Mc.campo(&"SoundSource", &"NEUTRAL"), 2.5, 0.75)
						else:
							world.playLocalSound(x_pos, y_pos, z_pos, Mc.campo(&"ForgeRegistries", &"SOUND_EVENTS").getValue(Mc.novo(&"ResourceLocation", ["entity.generic.explode"])), Mc.campo(&"SoundSource", &"NEUTRAL"), 2.5, 0.75, false)
					if (Mc.e(world, &"Level")):
						if (not (world.isClientSide())):
							world.playSound(null, Mc.estatico(&"BlockPos", &"containing", [x_pos, y_pos, z_pos]), Mc.campo(&"ForgeRegistries", &"SOUND_EVENTS").getValue(Mc.novo(&"ResourceLocation", ["entity.generic.explode"])), Mc.campo(&"SoundSource", &"NEUTRAL"), 2.5, 0.75)
						else:
							world.playLocalSound(x_pos, y_pos, z_pos, Mc.campo(&"ForgeRegistries", &"SOUND_EVENTS").getValue(Mc.novo(&"ResourceLocation", ["entity.generic.explode"])), Mc.campo(&"SoundSource", &"NEUTRAL"), 2.5, 0.75, false)
			if (entity.getPersistentData().getDouble("cnt1") > 45.0):
				entity.getPersistentData().putDouble("skill", 0.0)
		else:
			entity.getPersistentData().putDouble("Damage", 8.0)
			Mc.proc(&"DamageFixProcedure").execute(entity)
			if (entity.getPersistentData().getDouble("cnt1") >= 10.0):
				entity.getPersistentData().putDouble("Range", min(1.0 * (entity.getPersistentData().getDouble("cnt1") - 10.0), 24.0) * 2.0)
				num4 = 0.0
				var _center = Mc.novo(&"Vec3", [x, y, z])
				var _lambda_1 = func(e):
					return true
				for entityiterator in world.getEntitiesOfClass(&"Entity", Mc.novo(&"AABB", [_center, _center]).inflate(entity.getPersistentData().getDouble("Range") / 2.0), _lambda_1):
					if (entity != entityiterator):
						if (not ((Mc.e(entityiterator, &"LivingEntity")))):
							var _ent = entityiterator
							_ent.teleportTo(entity.getX() + randf() - 0.5, entity.getY() + entity.getBbHeight() + 5.0 + randf() - 0.5, entity.getZ() + randf() - 0.5)
							if (Mc.e(_ent, &"ServerPlayer")):
								_ent.connection.teleport(entity.getX() + randf() - 0.5, entity.getY() + entity.getBbHeight() + 5.0 + randf() - 0.5, entity.getZ() + randf() - 0.5, _ent.getYRot(), _ent.getXRot())
							entityiterator.setDeltaMovement(Mc.novo(&"Vec3", [0.0, 0.1, 0.0]))
							if (Mc.e(entityiterator, &"FallingBlockEntity")):
								num4 += 1
								if (num4 > 64.0 and not (entityiterator.level().isClientSide())):
									entityiterator.discard()
						elif (Mc.proc(&"LogicAttackProcedure").execute(world, entity, entityiterator)):
							if (Mc.e(entityiterator, &"LivingEntity") and not (entityiterator.level().isClientSide())):
								entityiterator.addEffect(Mc.novo(&"MobEffectInstance", [Mc.efeito(&"minecraft:movement_slowdown"), 20, 9, false, false]))
							if (Mc.e(entityiterator, &"LivingEntity") and not (entityiterator.level().isClientSide())):
								entityiterator.addEffect(Mc.novo(&"MobEffectInstance", [Mc.efeito(&"minepiece:cooldown_time"), 20, 9, false, false]))
							if (Mc.e(entityiterator, &"LivingEntity") and not (entityiterator.level().isClientSide())):
								entityiterator.addEffect(Mc.novo(&"MobEffectInstance", [Mc.efeito(&"minepiece:cooldown_time_combat"), 20, 9, false, false]))
							if (Mc.e(entityiterator, &"LivingEntity") and not (entityiterator.level().isClientSide())):
								entityiterator.addEffect(Mc.novo(&"MobEffectInstance", [Mc.efeito(&"minepiece:cooldown_time_back_step"), 20, 9, false, false]))
							if (Mc.e(entityiterator, &"LivingEntity") and not (entityiterator.level().isClientSide())):
								entityiterator.addEffect(Mc.novo(&"MobEffectInstance", [Mc.efeito(&"minepiece:cooldown_time_fly"), 20, 9, false, false]))
							if (Mc.e(entityiterator, &"LivingEntity")):
								entityiterator.removeEffect(Mc.efeito(&"minepiece:fly_effect"))
							if (Mc.e(entityiterator, &"LivingEntity")):
								entityiterator.removeEffect(Mc.efeito(&"minepiece:double_jump_effect"))
							if (entityiterator.onGround()):
								var _ent = entityiterator
								_ent.teleportTo(entityiterator.getX(), entityiterator.getY() + 0.1, entityiterator.getZ())
								if (Mc.e(_ent, &"ServerPlayer")):
									_ent.connection.teleport(entityiterator.getX(), entityiterator.getY() + 0.1, entityiterator.getZ(), _ent.getYRot(), _ent.getXRot())

