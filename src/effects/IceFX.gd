class_name IceFX
extends RefCounted

# ============================================================================
#  ICE FX — o que sobrou do gelo antigo (27/11/2026).
#
#  A Hie Hie do jogo é UMA só: `src/combat/hie/` (Z tridentes, X águia, C Ice Ball, V Ice Age). Daqui saíram as 4
#  técnicas antigas (Disparo de Gelo, Iceberg, Investida de Gelo, Ice Age) e o `cast`. Ficam:
#    • `congelar` / `_congelar_alvo` — o congelamento de combatente (servidor, rede, bloco de gelo, imunidade), usado pela Hie
#      nova, pelo Skills Builder (`executor_de_skill.gd`) e por `Player.congelar_em_rede`;
#    • `bullet` — a flecha de gelo (usada pelos testes do chefe como projétil genérico);
#    • `_crystal_mat` — o material de cristal (bloco de gelo do congelado e a pré-visualização do Builder).
# ============================================================================

const CONGELAR := 0.7
const IMUNIDADE := 0.5

static func _crystal_mat() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.65, 0.88, 1.0, 0.78)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.08
	mat.metallic = 0.25
	mat.emission_enabled = true
	mat.emission = Color(0.45, 0.75, 1.0)
	mat.emission_energy_multiplier = 2.5
	return mat

# FLECHA DE GELO (rajada do Z, análoga à bala de fogo da Mera) — projétil fino,
# ciano brilhante, viaja MUITO rápido, com rastro e knockback.
static func bullet(world: Node, origin: Vector3, dir: Vector3, damage: float, caster: Node,
		spec: DamageSpec = null) -> void:
	# Uma flecha da RAJADA Z — mesma spec do pente inteiro (`Player._spec_do_disparo`).
	var fwd := dir.normalized()
	var zone := DamageZone.new()
	world.add_child(zone)
	zone.global_position = origin
	if fwd != Vector3.ZERO:
		zone.look_at(origin + fwd, Vector3.UP)   # -Z aponta pro alvo

	var shard := MeshInstance3D.new()             # lasca alongada (flecha)
	var pm := PrismMesh.new()
	pm.size = Vector3(0.14, 0.14, 0.7)
	shard.mesh = pm
	shard.rotation_degrees.x = -90               # ponta pra frente (-Z)
	shard.material_override = _crystal_mat()
	zone.add_child(shard)

	var core := MeshInstance3D.new()              # miolo branco-gelo na ponta
	var sm := SphereMesh.new()
	sm.radius = 0.1
	sm.height = 0.2
	core.mesh = sm
	core.position.z = -0.32
	var cm := StandardMaterial3D.new()
	cm.albedo_color = Color(0.9, 0.97, 1.0)
	cm.emission_enabled = true
	cm.emission = Color(0.6, 0.92, 1.0)
	cm.emission_energy_multiplier = 6.0
	core.material_override = cm
	zone.add_child(core)

	var tp := ParticleProcessMaterial.new()       # rastro gelado
	tp.direction = Vector3(0, 0, 1)
	tp.spread = 8.0
	tp.initial_velocity_min = 1.0
	tp.initial_velocity_max = 3.0
	tp.scale_min = 0.25
	tp.scale_max = 0.7
	tp.color_ramp = FxUtil.gradient([Color(0.85, 0.97, 1.0, 1.0), Color(0.4, 0.75, 1.0, 0.5), Color(0.1, 0.3, 0.6, 0)])
	zone.add_child(FxUtil.particles(24, 0.3, false, tp, FxUtil.grain(0.2)))

	AudioFX.snap(world, origin, 1.5)              # "tiro" agudo e cristalino
	zone.setup(damage, 9.0, fwd * 55.0, 0.7, caster, 0.32)   # flecha RÁPIDA + knockback
	if spec != null:
		spec.marcar(zone)

## Congela `alvo` (combatente) por `segundos`, com `IMUNIDADE` depois. Quem decide é o
## servidor (o acerto). Jogador remoto: o corpo é do cliente dono, então o servidor
## espalha (`Player.congelar_em_rede`) — o dono trava e todos veem o bloco de gelo.
## Bicho, inimigo e boneco não leem `is_frozen`: a física deles (IA e movimento) pára
## enquanto o gelo dura (ver `_congelar_alvo`).
##
## `imunidade` (10/10/2026, Z da Hie no Modo História): quanto de imunidade o acerto deixa
## ao descongelar — o Z só dá imunidade na 3ª salva (as duas primeiras passam 0).
## `estender`: um acerto em quem JÁ está congelado estica o gelo até o fim deste novo
## (a sequência de salvas prende sem soltar no meio) e a imunidade do fim fica a MAIOR
## pedida. Sem `estender` (arena e o resto), o acerto em congelado é ignorado, como antes.
static func congelar(alvo: Node, segundos: float = CONGELAR, espalhar := true,
		imunidade: float = IMUNIDADE, estender := false) -> void:
	if alvo == null or not is_instance_valid(alvo) or not alvo.has_method("take_damage"):
		return
	if espalhar and alvo.has_method("congelar_em_rede") and alvo.is_inside_tree() \
			and alvo.multiplayer.has_multiplayer_peer() and alvo.multiplayer.is_server():
		alvo.congelar_em_rede(segundos)
	_congelar_alvo(null, alvo as Node3D, segundos, imunidade, estender)


## Este peer decide o congelamento? (o servidor, ou o jogo sem rede)
static func _decide(no: Node) -> bool:
	return no == null or not no.is_inside_tree() or not no.multiplayer.has_multiplayer_peer() or no.multiplayer.is_server()


# ---------- Helper: Congela Alvo com Bloco de Gelo 3D e Imunidade ----------
static func _congelar_alvo(world: Node, target: Node3D, freeze_duration: float, immunity_duration: float,
		estender := false) -> void:
	if not target:
		return

	# Só congela COMBATENTE. Sem esta guarda a investida congelava o cenário: a
	# auditoria imprimia "ALVO CONGELADO ... em: Plataforma" e em "@StaticBody3D@56",
	# pendurando um bloco de gelo de 1,6×2,4 m no meio do mapa por 5 s. `take_damage`
	# é o que define combatente neste projeto (mesmo critério da DamageZone).
	if not target.has_method("take_damage"):
		return

	# Checa se o alvo está imune ao congelamento
	if target.has_meta("ice_immune") and target.get_meta("ice_immune"):
		return

	# Checa se já está congelado no momento
	if target.has_meta("is_frozen") and target.get_meta("is_frozen"):
		if estender:
			var ate := Time.get_ticks_msec() + int(freeze_duration * 1000.0)
			if ate > int(target.get_meta("congelado_ate", 0)):
				target.set_meta("congelado_ate", ate)
			target.set_meta("imunidade_ao_descongelar", maxf(float(target.get_meta("imunidade_ao_descongelar", 0.0)), immunity_duration))
			StatusFX.aplicar(target, StatusFX.CONGELADO, freeze_duration)
		return

	# Marca como congelado
	target.set_meta("is_frozen", true)
	target.set_meta("congelado_ate", Time.get_ticks_msec() + int(freeze_duration * 1000.0))
	target.set_meta("imunidade_ao_descongelar", immunity_duration)
	StatusFX.aplicar(target, StatusFX.CONGELADO, freeze_duration)
	print("❄️ ALVO CONGELADO! Bloco de Gelo gerado por ", freeze_duration, "s em: ", target.name)

	# Bloco de gelo 3D ao redor do alvo
	var ice_block := MeshInstance3D.new()
	ice_block.name = "IceBlockFreeze"
	var box := BoxMesh.new()
	box.size = Vector3(1.6, 2.4, 1.6)
	ice_block.mesh = box
	ice_block.material_override = _crystal_mat()
	target.add_child(ice_block)
	# No MEIO do corpo (07/10/2026, foto): o jogador e o boneco têm a origem no meio da
	# cápsula, e o +0,8 de antes punha o bloco em cima da cabeça. Bicho tem a origem no pé
	# e diz onde é o meio (`centro_do_corpo`).
	if target.has_method("centro_do_corpo"):
		ice_block.global_position = target.call("centro_do_corpo")
	else:
		ice_block.position = Vector3.ZERO

	# Animação de criação do bloco
	ice_block.scale = Vector3(0.2, 0.2, 0.2)
	var tw := target.create_tween()
	tw.tween_property(ice_block, "scale", Vector3.ONE, 0.15).set_trans(Tween.TRANS_BACK)

	# Paralisa velocidade se for CharacterBody3D
	if target is CharacterBody3D:
		(target as CharacterBody3D).velocity = Vector3.ZERO
	# Não-jogador (bicho, inimigo, boneco de duelo) não lê `is_frozen`: pára a física
	# dele — IA, movimento e golpes — enquanto o gelo dura (07/10/2026; antes o bloco de
	# gelo aparecia e o boneco seguia lutando dentro dele).
	var parou := false
	if not target.is_in_group("player") and target.is_physics_processing():
		target.set_physics_process(false)
		parou = true
	target.set_meta("gelo_parou", parou)

	# Timer para DESCONGELAR. Referências FRACAS (07/10/2026): o alvo pode sumir congelado
	# (inimigo que morre, boneco removido) e uma função anônima segurando o nó liberado
	# enchia o console de "Lambda capture ... was freed".
	var freeze_timer := target.get_tree().create_timer(freeze_duration)
	freeze_timer.timeout.connect(_descongelar.bind(weakref(target), weakref(ice_block), parou, immunity_duration))


static func _descongelar(alvo_ref: WeakRef, bloco_ref: WeakRef, parou: bool, imunidade: float) -> void:
	var target := alvo_ref.get_ref() as Node
	if target == null or not target.is_inside_tree():
		return
	if not bool(target.get_meta("is_frozen", false)):
		return                                                      # já foi solto (gelo quebrado): o timer antigo não faz nada
	# Esticado por um acerto novo (`estender`): o gelo fica o que falta.
	var falta := (int(target.get_meta("congelado_ate", 0)) - Time.get_ticks_msec()) / 1000.0
	if falta > 0.01:
		target.get_tree().create_timer(falta).timeout.connect(_descongelar.bind(alvo_ref, bloco_ref, parou, imunidade))
		return
	imunidade = float(target.get_meta("imunidade_ao_descongelar", imunidade))
	if parou:
		target.set_physics_process(true)
	var bloco := bloco_ref.get_ref() as Node3D
	if bloco != null:
		var tw_out := target.create_tween()
		tw_out.tween_property(bloco, "scale", Vector3.ZERO, 0.12)
		tw_out.tween_callback(bloco.queue_free)
	target.set_meta("is_frozen", false)
	target.remove_meta("hie_gelo_de")
	if imunidade <= 0.0:
		print("🧊 DESCONGELADO (sem imunidade: pode congelar de novo).")
		return
	target.set_meta("ice_immune", true)
	print("🛡️ DESCONGELADO! Imunidade a gelo ativada por ", imunidade, "s.")
	target.get_tree().create_timer(imunidade).timeout.connect(_fim_da_imunidade.bind(weakref(target)))


## QUEBRA o gelo que prende `alvo` agora (Hie Hie, 28/11/2026): o bloco some em estilhaços e o alvo volta a se mover e fica `imunidade` s sem poder ser congelado de novo
## (senão a zona da Ice Age o prenderia outra vez no mesmo instante).
static func quebrar(alvo: Node, imunidade := 2.0) -> void:
	if alvo == null or not is_instance_valid(alvo) or not bool(alvo.get_meta("is_frozen", false)):
		return
	var bloco := alvo.get_node_or_null("IceBlockFreeze") as Node3D
	if bloco != null and alvo.is_inside_tree():
		HieFragmento.estilhaco(alvo.get_tree(), bloco.global_position, Vector3.UP, 10, 0.8)
	alvo.set_meta("congelado_ate", 0)
	alvo.set_meta("imunidade_ao_descongelar", imunidade)
	StatusFX.remover(alvo, StatusFX.CONGELADO)
	_descongelar(weakref(alvo), weakref(bloco), bool(alvo.get_meta("gelo_parou", false)), imunidade)


static func _fim_da_imunidade(alvo_ref: WeakRef) -> void:
	var target := alvo_ref.get_ref() as Node
	if target == null:
		return
	target.set_meta("ice_immune", false)
	print("⚡ Fim da Imunidade ao Gelo.")
