extends SceneTree

func _initialize() -> void:
	call_deferred("_medir")

func _medir() -> void:
	for par in [["vermelho", 0.836735], ["azul", 0.803265]]:
		for prefixo in ["", "apoio_"]:
			var modelo := (load("res://%s%s.glb" % [prefixo, par[0]]) as PackedScene).instantiate() as Node3D
			root.add_child(modelo)
			modelo.scale = Vector3.ONE * float(par[1])
			var anim := modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer
			anim.play("walk")
			var minimo := INF
			var maximo := -INF
			for amostra in 129:
				anim.seek(anim.get_animation("walk").length * float(amostra) / 128.0, true)
				var pe := INF
				for no in modelo.find_children("PirataRef_*_leg", "MeshInstance3D", true, false):
					var mesh := (no as MeshInstance3D).mesh
					var t: Transform3D = modelo.global_transform.affine_inverse() * (no as Node3D).global_transform
					for s in mesh.get_surface_count():
						var vertices: PackedVector3Array = mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
						for v in vertices:
							pe = minf(pe, (t * v).y * modelo.scale.y)
				minimo = minf(minimo, pe)
				maximo = maxf(maximo, pe)
			print("APOIO ", par[0], " ", prefixo, " minimo=", minimo, " maximo=", maximo)
			modelo.free()
	quit()
