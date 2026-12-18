# Projeto temporário com os dois GLBs na raiz. Conferir reprodução, inclusive morph targets.
extends SceneTree

func _initialize() -> void:
	call_deferred("conferir")

func conferir() -> void:
	for arquivo in ["esgrima.glb", "visualizar_esgrima.glb"]:
		var cena: PackedScene = load("res://" + arquivo)
		var modelo := cena.instantiate()
		root.add_child(modelo)
		var player: AnimationPlayer = modelo.find_children("*", "AnimationPlayer", true, false)[0]
		var rig: Skeleton3D = modelo.find_children("*", "Skeleton3D", true, false)[0]
		var malhas := modelo.find_children("*", "MeshInstance3D", true, false)
		var efeitos := []
		for m in malhas:
			if m.get_blend_shape_count() > 0:
				efeitos.append(m)
		var acoes := 0
		var variacao := {}
		for nome in player.get_animation_list():
			if not (nome.begins_with("Esgrima_") or nome=="Demonstracao_Esgrima"):
				continue
			player.play(nome)
			var frames := roundi(player.get_animation(nome).length * 45) + 1
			for j in range(frames):
				player.seek(j/45.0, true)
				for efeito in efeitos:
					if efeito.global_transform.basis.get_scale().length() < 0.01:
						continue
					for k in range(efeito.get_blend_shape_count()-2):
						if efeito.get_blend_shape_value(k)>0.45:
							if not variacao.has(efeito.name):
								variacao[efeito.name]={}
							variacao[efeito.name][k]=true
			print(nome," quadros ",frames)
			acoes+=1
		print(arquivo," ossos ",rig.get_bone_count()," malhas ",malhas.size()," ações ",acoes," efeitos ativos ",variacao.size())
		var demo: bool = arquivo=="visualizar_esgrima.glb"
		if rig.get_bone_count()!=69 or acoes!=(1 if demo else 8) or (demo and variacao.size()!=51):
			quit(1)
			return
		for n in variacao:
			if variacao[n].size()<2:
				print("Sem variação ",n)
				quit(1)
				return
		modelo.free()
	print("ESGRIMA OK")
	quit()
