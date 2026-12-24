extends SceneTree
## Doll e Tashigi: modelo, clipes, golpes com aviso, dano, teleporte nos combos, ataque aéreo e interrupção.
const P := "user://test_oficiais.json"
var passou := 0
var total := 0
func _init() -> void:
	_r.call_deferred()
func ok(c: bool, n: String) -> void:
	total += 1
	if c: passou += 1
	else: print("FALHA: ", n)
func q(n: int) -> void:
	for i in n:
		await physics_frame
func _r() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", P)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(P))
	var per = load("res://src/historia/progressao.gd").carregar(P)
	per.corpo = "masculino"
	per.salvar(P)
	root.get_node("GameFlow").start_story()
	var j: CharacterBody3D = null
	for i in 3000:
		j = get_first_node_in_group("player")
		if j != null:
			break
		await process_frame
	await q(200)
	var P_ = load("res://src/historia/east_blue/personagem_mine_piece.gd")
	var Dados = load("res://src/historia/east_blue/dados_east_blue.gd")
	for id in ["doll", "tashigi"]:
		var ficha: Dictionary = Dados.ficha(id)
		ok(not ficha.is_empty(), id + ": tem ficha")
		var n: CharacterBody3D = P_.new()
		n.montar(ficha, str(ficha.get("modelo", "")))
		n.renasce = false
		n.position = j.global_position + Vector3(0, -0.8, -6)
		n.ponto_de_origem = n.position
		current_scene.add_child(n)
		await q(10)
		n.cerebro.set_physics_process(false)
		var of: Node = n.get_node_or_null("Oficial")
		ok(of != null and n.modelo_visual_id == "of_" + id, id + ": corpo novo e golpes próprios")
		var anim: AnimationPlayer = n.player_de_animacao()
		var faltam: Array = []
		for g in load("res://src/historia/east_blue/oficial_da_marinha.gd").GOLPES[id]:
			for chave in ["clipe", "ar"]:
				if g.has(chave) and not anim.has_animation(g[chave]):
					faltam.append(g[chave])
		ok(faltam.is_empty() and anim.has_animation("idle") and anim.has_animation("walk") and anim.has_animation("death"), id + ": clipes " + str(faltam))
		var sk: Skeleton3D = n.find_children("*", "Skeleton3D", true, false)[0]
		var cabeca := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head")).origin
		ok(cabeca.y - n.global_position.y > 1.0 and cabeca.y - n.global_position.y < 2.4, "%s: altura da cabeça %.2f" % [id, cabeca.y - n.global_position.y])
		for g in load("res://src/historia/east_blue/oficial_da_marinha.gd").GOLPES[id]:
			j.health = j.max_health
			j.velocity = Vector3.ZERO
			var onde := 2.0 if g.tipo == "corpo" else 8.0
			n.global_position = Vector3(j.global_position.x, n.global_position.y, j.global_position.z - onde)
			n.velocity = Vector3.ZERO
			await q(20)
			var vida: float = j.health
			var antes := n.global_position
			of.executar(g, j)
			var avisou: bool = not (g.contatos as Array).is_empty() and is_instance_valid(of._aviso)
			if g.get("teleporte", false):
				var yaw: float = j.get("_yaw")
				var costas := Vector3(sin(yaw), 0, cos(yaw))
				var rel := n.global_position - j.global_position
				rel.y = 0
				ok(rel.length() < 2.0 and rel.normalized().dot(costas) > 0.8, "%s %s: aparece nas costas (%.2f, %.2f)" % [id, g.clipe, rel.length(), rel.normalized().dot(costas)])
			for i in 400:
				await physics_frame
				if not of.ocupado():
					break
			await q(5)
			if (g.contatos as Array).is_empty():
				ok(n.global_position.distance_to(antes) > 1.5, "%s %s: avança %.2f m" % [id, g.clipe, n.global_position.distance_to(antes)])
			else:
				ok(avisou and j.health < vida, "%s %s: aviso=%s dano=%.1f" % [id, g.clipe, avisou, vida - j.health])
				print("DANO %s %s %.1f" % [id, g.clipe, vida - j.health])
				ok(vida - j.health < 45.0, "%s %s: não mata num golpe (%.1f)" % [id, g.clipe, vida - j.health])
			ok(not of.ocupado() and not is_instance_valid(of._aviso), "%s %s: termina e limpa o aviso" % [id, g.clipe])
		# sair do disco evita o dano; levar um golpe de lâmina interrompe
		var primeiro: Dictionary = load("res://src/historia/east_blue/oficial_da_marinha.gd").GOLPES[id][0]
		j.health = j.max_health
		n.global_position = Vector3(j.global_position.x, n.global_position.y, j.global_position.z - 2.0)
		await q(10)
		var casa := j.global_position
		of.executar(primeiro, j)
		j.global_position = casa + Vector3(8, 0, 0)
		await q(150)
		ok(j.health >= j.max_health - 0.01, id + ": quem sai do disco não apanha")
		j.global_position = casa
		of.executar(primeiro, j)
		await q(5)
		var interrompeu: bool = n.interromper()
		await q(5)
		ok(of.ocupado() != interrompeu, id + ": só quem não é chefe perde o golpe (interrompeu=%s)" % interrompeu)
		await q(100)
		j.health = j.max_health
		for i in 30:                       # chefe perde no máximo uma barra por golpe
			if is_instance_valid(n) and n.vivo():
				n.take_damage(99999.0, j.global_position)
			await q(45)
		ok(not is_instance_valid(n) or not n.vivo(), id + ": morre")
		if is_instance_valid(n):
			n.queue_free()
		await q(5)
	print("=== oficiais: %d/%d ===" % [passou, total])
	quit()
