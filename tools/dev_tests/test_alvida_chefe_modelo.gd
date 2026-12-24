extends SceneTree
## A missão real cria a chefe com a arte nova e mantém IA, ataque e dano.
var falhas := 0
var passou := 0
func _init() -> void:
	_rodar.call_deferred()
func frames(n: int) -> void:
	for i in n: await physics_frame
func ok(nome: String, cond: bool) -> void:
	print("%s %s" % ["OK" if cond else "FALHA", nome])
	if cond: passou += 1
	else: falhas += 1
func _rodar() -> void:
	await process_frame
	var caminho := "res://mapas/modelos/sop_alvida_boss.glb"
	ok("arte da chefe importada", ResourceLoader.exists(caminho))
	if not ResourceLoader.exists(caminho):
		quit(1); return
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://teste_alvida_chefe_modelo.json")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://teste_alvida_chefe_modelo.json"))
	root.get_node("GameFlow").start_story()
	var p = null
	var missao = null
	for i in 2400:
		await physics_frame
		p = get_first_node_in_group("player")
		if p != null and current_scene != null and current_scene.get("missao_da_alvida") != null:
			missao = current_scene.missao_da_alvida
			break
	ok("missão e jogador disponíveis", missao != null and p != null)
	if missao == null or p == null:
		quit(1); return
	missao._montar_palco()
	missao._comecar_o_duelo()
	await frames(8)
	var chefe = missao.chefe
	ok("duelo usa a arte da Alvida chefe", chefe != null and chefe.modelo_visual_id == "sop_alvida_boss")
	if chefe == null:
		quit(1); return
	ok("chefe tem o combate próprio (cérebro, sem a IA do mod retirada em 19/12), barra e vida cheia", chefe.cerebro != null and chefe.lutador and chefe.is_in_group("chefes") and chefe.health == chefe.max_health)
	var modelo = chefe.get("_modelo")
	var anim := modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var mao := modelo.find_child("itemMainHand", true, false) as Node3D
	var maca := modelo.find_child("maca_referencia", true, false) as Node3D
	ok("modelo importado tem clipes e maça na mão", anim != null and anim.has_animation("idle") and anim.has_animation("sword_overhead") and mao != null and maca != null and mao.is_ancestor_of(maca))
	ok("repouso importado permanece em laço", anim != null and anim.has_animation("idle") and anim.get_animation("idle").loop_mode == Animation.LOOP_LINEAR)
	ok("largura da colisão acompanha o corpo largo", float(chefe.ficha.largura) >= 0.85)
	var braco := modelo.find_child("right_arm", true, false) as Node3D
	if anim != null and braco != null:
		anim.play("idle")
		anim.advance(0.05)
		var ombro := braco.get_parent() as Node3D
		ok("pivô do ombro permanece fora do centro durante animação", ombro != null and absf(ombro.position.x) > 0.4)
		var rotacao := braco.quaternion
		anim.play("sword_overhead")
		anim.advance(0.3)
		ok("golpe anima o braço da chefe", not rotacao.is_equal_approx(braco.quaternion))
	var vida: float = chefe.health
	chefe.take_damage(10.0, p.global_position)
	await frames(2)
	ok("chefe continua recebendo dano", chefe.health < vida)
	print("ALVIDA_CHEFE_MODELO %d passaram / %d falhas" % [passou, falhas])
	quit(1 if falhas else 0)
