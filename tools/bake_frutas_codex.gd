extends "res://tools/bake_esgrima.gd"
## Corpo das técnicas das frutas do Codex: cada ação do GLB em `assets/models/frutas_codex/<fruta>.glb` vira
## `assets/animations/codex/<fruta>_<tecla>.res`. Rodar de novo quando o GLB mudar:
##   godot --headless --path . -s tools/bake_frutas_codex.gd

const PASTA := "res://assets/models/frutas_codex/"
const DESTINO := "res://assets/animations/codex/%s_%s.res"


func _assar() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/animations/codex"))
	var modelo: Node3D = Corpo.construir("masculino")["node"]
	root.add_child(modelo)
	_listar(modelo, modelo, Basis.IDENTITY, Vector3.ZERO)
	var frente := Basis.from_scale(Vector3(1, 1, -1))          # como na esgrima: o GLB ataca para +Z, as costas do rig
	var pior := 0.0
	for arquivo: String in DirAccess.get_files_at(PASTA):
		if not arquivo.ends_with(".glb"):
			continue
		var fruta := arquivo.get_basename()
		var so := OS.get_environment("SOFRUTA")          # reassar só uma
		if so != "" and fruta != so:
			continue
		var doc := GLTFDocument.new()
		var estado := GLTFState.new()
		if doc.append_from_file(ProjectSettings.globalize_path(PASTA + arquivo), estado) != OK:
			return _falhar("não li " + arquivo)
		var cena := doc.generate_scene(estado)
		root.add_child(cena)
		var esq: Skeleton3D = cena.find_children("*", "Skeleton3D", true, false)[0]
		var tocador: AnimationPlayer = cena.find_children("*", "AnimationPlayer", true, false)[0]
		var pulso_glb := esq.get_bone_global_rest(esq.find_bone("Wrist_R")).origin
		var pulso: Node3D = modelo.find_child("Wrist_R", true, false)
		var escala: float = (_rest_origem[pulso] as Vector3).y / pulso_glb.y
		for nome: String in tocador.get_animation_list():
			var tecla := nome.trim_prefix(fruta + "_").get_slice("_", 0)
			if nome.begins_with("Mochi_"):
				tecla = "M1" if nome.get_slice("_", 1) == "M" else nome.get_slice("_", 1)      # kit de 19/12: "Mochi_Z_Soco_Mochi"
			if "etapa_2" in nome:
				tecla = "F2"          # Shiro: o segundo estágio do F não pode sobrescrever o primeiro
			var feito := _converter(tocador, esq, modelo, nome, frente, escala)
			pior = maxf(pior, feito[1])
			ResourceSaver.save(feito[0], DESTINO % [fruta, tecla])
			print(fruta, " ", tecla, " ", snappedf((feito[0] as Animation).length, 0.01), " s, erro da mão ", snappedf(feito[1], 0.001))
		cena.free()
	print("Maior erro da mão direita: %.3f m" % pior)
	quit(0)
