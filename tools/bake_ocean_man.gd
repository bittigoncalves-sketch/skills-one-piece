extends "res://tools/bake_esgrima.gd"
## Gestos do capitão de `remaster/ocean_man` (juntas soltas, sem esqueleto) nos clipes do corpo do jogador: `assets/animations/ocean_man/<clipe>.res`.
## Só as rotações e a queda do quadril; o avanço (F e G) quem faz é o golpe, pela raiz do capitão. Rodar de novo quando o GLB mudar:
##   godot --headless --path . -s tools/bake_ocean_man.gd

const ORIGEM := "res://art_src/ocean_man/ocean_man.glb"
const DESTINO := "res://assets/animations/ocean_man/%s.res"
const PASSO := 30.0
const JUNTAS := {"quadril": "Torso", "peito": "Chest", "cabeca": "Head",
	"braco_d": "UpperArm_L", "antebraco_d": "ForeArm_L", "mao_d": "Wrist_L", "braco_e": "UpperArm_R", "antebraco_e": "ForeArm_R", "mao_e": "Wrist_R",
	"coxa_d": "Thigh_L", "canela_d": "Shin_L", "pe_d": "Foot_L", "coxa_e": "Thigh_R", "canela_e": "Shin_R", "pe_e": "Foot_R"}


func _assar() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/animations/ocean_man"))
	var doc := GLTFDocument.new()
	var estado := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(ORIGEM), estado) != OK:
		return _falhar("não li o GLB")
	var cena := doc.generate_scene(estado)
	root.add_child(cena)
	var tocador: AnimationPlayer = cena.find_children("*", "AnimationPlayer", true, false)[0]
	var raiz: Node3D = cena.find_child("Leme capitao", true, false)
	var do_glb := {}                          # junta do jogo -> nó do capitão
	for n: Node in raiz.find_children("*", "Node3D", true, false):
		var curto := str(n.name).trim_prefix("Leme capitao ").trim_prefix("Leme capitao_")
		if n.get_class() == "Node3D" and JUNTAS.has(curto):
			do_glb[JUNTAS[curto]] = n
	if do_glb.size() != JUNTAS.size():
		return _falhar("juntas do capitão: %s" % [do_glb.keys()])
	var modelo: Node3D = Corpo.construir("masculino")["node"]
	root.add_child(modelo)
	_listar(modelo, modelo, Basis.IDENTITY, Vector3.ZERO)
	var frente := Basis.from_scale(Vector3(-1, 1, -1))          # meia-volta, como o palco (23/12/2026): `d` do GLB é a ESQUERDA do corpo
	var quadril: Node3D = do_glb["Torso"]
	var escala: float = (_rest_origem[modelo.find_child("Torso", true, false)] as Vector3).y / 0.8927
	for nome: String in tocador.get_animation_list():
		var origem := tocador.get_animation(nome)
		var anim := Animation.new()
		anim.length = origem.length
		var faixas := {}
		var anterior := {}
		tocador.play(nome)
		tocador.seek(0.0, true)
		var pilotado := str(nome).begins_with("F_") or str(nome).begins_with("G_")          # no voo e na onda quem sobe é o corpo do jogador, não o gesto
		var chao_da_raiz := raiz.position.y
		for q in roundi(origem.length * PASSO) + 1:
			var t := minf(q / PASSO, origem.length)
			tocador.seek(t, true)
			var global_atual := {}
			var base_do_palco := (raiz.get_parent() as Node3D).global_basis.orthonormalized().inverse()
			for junta in _juntas:
				var nome_junta := str(junta.name)
				var base_pai: Basis = global_atual.get(junta.get_parent(), _rest_global.get(junta.get_parent(), Basis.IDENTITY))
				var alvo: Basis
				if do_glb.has(nome_junta):
					var giro := base_do_palco * (do_glb[nome_junta] as Node3D).global_basis.orthonormalized()
					alvo = frente * giro * frente * (_rest_global[junta] as Basis)
				else:
					alvo = base_pai * junta.basis.orthonormalized()
				global_atual[junta] = alvo
				if do_glb.has(nome_junta):
					var euler := _continuo((base_pai.inverse() * alvo).orthonormalized().get_euler(), anterior.get(nome_junta))
					anterior[nome_junta] = euler
					_chave(anim, faixas, nome_junta + ":rotation", t, euler)
			# a queda é o quanto o quadril sai da altura de repouso (a raiz também desce no agachamento)
			_chave(anim, faixas, "Corpo:queda", t, Vector3(0.0, (quadril.position.y + (chao_da_raiz if pilotado else raiz.position.y) - 0.8927) * escala, 0.0))
		ResourceSaver.save(anim, DESTINO % nome)
		print(nome, " ", snappedf(anim.length, 0.01), " s")
	quit(0)
