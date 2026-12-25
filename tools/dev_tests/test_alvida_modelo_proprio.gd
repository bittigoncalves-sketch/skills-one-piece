extends SceneTree
## Verifica o GLB experimental bruto, incluindo o caminho de animação e a arma.
var falhas := 0
var passou := 0
func _init() -> void:
	_rodar.call_deferred()
func ok(nome: String, cond: bool) -> void:
	print("%s %s" % ["OK" if cond else "FALHA", nome])
	if cond: passou += 1
	else: falhas += 1
func _rodar() -> void:
	var arquivo := "res://art_src/alvida_boss/alvida_animada_teste.glb"
	var doc := GLTFDocument.new()
	var estado := GLTFState.new()
	var erro := doc.append_from_file(arquivo, estado)
	ok("GLB experimental carrega", erro == OK)
	if erro != OK:
		quit(1)
		return
	var modelo := doc.generate_scene(estado)
	root.add_child(modelo)
	await process_frame
	var anim := modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var braco := modelo.find_child("right_arm", true, false) as Node3D
	var mao := modelo.find_child("itemMainHand", true, false) as Node3D
	var maca := modelo.find_child("maca_referencia", true, false) as Node3D
	ok("rig tem braço, mão e maça vinculada", braco != null and mao != null and maca != null and mao.is_ancestor_of(maca))
	ok("animações de repouso, caminhada e ataque existem", anim != null and anim.has_animation("idle_loop") and anim.has_animation("walk_loop") and anim.has_animation("sword_overhead"))
	if anim != null and braco != null and anim.has_animation("idle_loop") and anim.has_animation("sword_overhead"):
		anim.play("idle_loop")
		anim.advance(0.05)
		var perna_d := modelo.find_child("right_leg", true, false) as Node3D
		var perna_e := modelo.find_child("left_leg", true, false) as Node3D
		var ombro := braco.get_parent() as Node3D
		var piv_d := perna_d.get_parent() as Node3D if perna_d != null else null
		var piv_e := perna_e.get_parent() as Node3D if perna_e != null else null
		ok("repouso preserva posições dos ombros e separação das pernas", ombro != null and absf(ombro.position.x) > 0.4 and ombro.position.y > 0.5 and piv_d != null and piv_e != null and absf(piv_d.position.x - piv_e.position.x) > 0.3)
		var antes: Quaternion = braco.quaternion
		anim.play("sword_overhead")
		anim.advance(0.3)
		ok("ataque altera efetivamente a rotação do braço", not antes.is_equal_approx(braco.quaternion))
	print("ALVIDA_MODELO_EXPERIMENTAL %d passaram / %d falhas" % [passou, falhas])
	quit(1 if falhas else 0)
