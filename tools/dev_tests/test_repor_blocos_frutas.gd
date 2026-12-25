extends SceneTree
## Restauração por distância, edição posterior, efeitos sobrepostos e ocupantes.

var falhas := 0
var total := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(condicao: bool, descricao: String) -> void:
	total += 1
	falhas += 0 if condicao else 1
	print(("  ✅ " if condicao else "  ❌ ") + descricao)

func _rodar() -> void:
	await process_frame
	var grade := GradeVoxel.new()
	root.add_child(grade)
	grade.set_process(false)                  # teste controla explicitamente a varredura
	var jogador := Node3D.new()
	jogador.add_to_group("player")
	root.add_child(jogador)
	jogador.position = Vector3(1, 0, 1)
	var convidado := Node3D.new()
	convidado.add_to_group("player")
	root.add_child(convidado)
	convidado.position = Vector3(100, 0, 100)
	var base := Vector3i(0, 0, 0)
	var alto := Vector3i(0, 1, 0)
	var editado := Vector3i(2, 0, 0)
	var secco := Vector3i(3, 0, 0)
	var manual := Vector3i(4, 0, 0)
	var estado_laje := TiposDeBloco.valor(TiposDeBloco.LAJE_BASE + 2, 1)
	grade.definir(base, estado_laje)
	grade.definir(alto, TiposDeBloco.TERRA)
	grade.definir(editado, TiposDeBloco.GRAMA)
	grade.definir(secco, TiposDeBloco.AREIA)
	grade.definir(manual, TiposDeBloco.PEDRA)
	grade.definir(manual, TiposDeBloco.AR)    # escavação manual não vira temporária
	for c in [base, alto, editado, secco]:
		ok(grade.destruir_por_fruta(c), "fruta remove %s" % str(c))
	ok(not grade.destruir_por_fruta(base) and grade.blocos_de_fruta_pendentes() == 4, "explosão repetida preserva registro original")
	grade.definir(editado, TiposDeBloco.MADEIRA)
	grade.definir(editado, TiposDeBloco.AR)
	SunaSecco._restaurar(grade, {secco: TiposDeBloco.PEDRA})
	ok(grade.blocos_de_fruta_pendentes() == 3, "edição posterior invalida registro; areia temporária mantém o seu")
	ok(grade.repor_blocos_distantes() == 0 and grade.obter(base) == GradeVoxel.AR, "jogador próximo mantém a cratera")
	jogador.position = Vector3(100, 0, 100)
	convidado.position = Vector3(2, 0, 2)
	ok(grade.repor_blocos_distantes() == 0, "segundo jogador próximo também impede reposição")
	convidado.position = Vector3(100, 0, 100)
	jogador.remove_from_group("player")
	convidado.remove_from_group("player")
	ok(grade.repor_blocos_distantes() == 0, "ausência temporária de jogadores não repõe prematuramente")
	jogador.add_to_group("player")
	convidado.add_to_group("player")
	var npc := CharacterBody3D.new()
	npc.add_to_group("npc")
	var col := CollisionShape3D.new()
	var forma := CapsuleShape3D.new()
	forma.radius = 0.3
	forma.height = 1.6
	col.shape = forma
	col.position.y = 0.8
	npc.add_child(col)
	root.add_child(npc)
	npc.position = Vector3(0.44, 0.1, 0.44)
	ok(grade.repor_blocos_distantes() == 3, "todos longe: três blocos são repostos")
	ok(grade.obter(base) == estado_laje and grade.obter(alto) == TiposDeBloco.TERRA, "tipo e estado dos blocos originais voltam")
	ok(grade.obter(editado) == GradeVoxel.AR and grade.obter(manual) == GradeVoxel.AR, "edição posterior e escavação manual permanecem")
	ok(grade.obter(secco) == TiposDeBloco.PEDRA, "após expirar Ground Secco volta o material anterior")
	ok(npc.position.y >= 2.0 * GradeVoxel.BLOCO and grade.obter(GradeVoxel.celula_em(npc.position + Vector3.UP * 0.05)) == GradeVoxel.AR,
		"NPC que estava no buraco é posto em espaço livre acima")
	ok(grade.blocos_de_fruta_pendentes() == 0, "registro da grade é esvaziado")
	var automatico := Vector3i(6, 0, 0)
	grade.definir(automatico, TiposDeBloco.PEDRA)
	grade.destruir_por_fruta(automatico)
	grade.set_process(true)
	for i in 100:
		await physics_frame
		if grade.obter(automatico) == TiposDeBloco.PEDRA:
			break
	ok(grade.obter(automatico) == TiposDeBloco.PEDRA, "a varredura periódica repõe sem chamada manual")
	print("REPOR_BLOCOS_FRUTAS %d/%d" % [total - falhas, total])
	quit(1 if falhas else 0)
