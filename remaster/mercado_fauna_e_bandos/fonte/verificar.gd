# Executar apenas no projeto temporário com os 35 GLBs copiados para a raiz.
extends SceneTree

func _initialize() -> void:
	call_deferred("conferir")

func conferir() -> void:
	var quantidade := 0
	for nome in DirAccess.get_files_at("res://"):
		if not nome.ends_with(".glb"):
			continue
		var cena: PackedScene = load("res://" + nome)
		var modelo := cena.instantiate()
		root.add_child(modelo)
		var malhas := modelo.find_children("*", "MeshInstance3D", true, false)
		if malhas.is_empty():
			push_error(nome)
			quit(1)
			return
		for parte in malhas:
			assert(parte.mesh != null and parte.mesh.get_surface_count() > 0)
		if nome.ends_with("esgrima.glb"):
			var player: AnimationPlayer = modelo.find_children("*", "AnimationPlayer", true, false)[0]
			var rig: Skeleton3D = modelo.find_children("*", "Skeleton3D", true, false)[0]
			assert(rig.get_bone_count() == 69)
			var total := 0
			for acao in player.get_animation_list():
				if acao.begins_with("Esgrima_") or acao=="Demonstracao_Esgrima":
					player.play(acao)
					var duracao := player.get_animation(acao).length
					assert(duracao > 0.8)
					for t in [0.0, 0.3, 0.5, 0.88, 1.0]:
						player.seek(t*duracao, true)
					total += 1
			print(nome," clipes conferidos ",total)
			assert(total == (8 if nome=="esgrima.glb" else 1))
		modelo.free()
		print("OK ",nome," malhas ",malhas.size())
		quantidade += 1
	print("TOTAL ",quantidade)
	quit(0 if quantidade == 35 else 1)
