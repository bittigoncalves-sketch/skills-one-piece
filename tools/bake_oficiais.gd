extends SceneTree
## Converte os GLBs de combate das oficiais (remaster/tashigi_e_doll) em `assets/models/oficiais/<id>.scn`: só o esqueleto com as malhas da
## personagem (sem o cenário de demonstração) e um AnimationPlayer com as ações. O deslocamento HORIZONTAL da raiz sai (quem move o corpo é o jogo).
## Rodar de novo quando o Codex atualizar os GLBs:  godot --headless --path . -s tools/bake_oficiais.gd

const ORIGEM := "res://remaster/tashigi_e_doll/%s/combate_%s.glb"
const DESTINO := "res://assets/models/oficiais/%s.scn"
const SONS := "res://assets/audio/oficiais/%s"
const FPS := {"doll": 30.0, "tashigi": 45.0}
## Ossos das pernas e do quadril: a caminhada da Tashigi usa os da Doll, com o tronco na guarda dela.
const PERNAS := ["Raiz", "Root", "Hips", "Pelvis", "Thigh", "UpperLeg", "Knee", "Leg", "Shin", "Calf", "Ankle", "Foot", "Ball", "Toe"]


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/models/oficiais"))
	var doll := _converter("doll", {})
	_converter("tashigi", doll)
	quit()


func _converter(id: String, emprestimo: Dictionary) -> Dictionary:
	var doc := GLTFDocument.new()
	var estado := GLTFState.new()
	var erro := doc.append_from_file(ProjectSettings.globalize_path(ORIGEM % [id, id]), estado)
	assert(erro == OK)
	var cena: Node = doc.generate_scene(estado, FPS[id])
	var rig: Node3D = null
	for filho in cena.get_children():
		if str(filho.name).ends_with(" Rig"):
			rig = filho
	var origem := cena.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var esqueleto := rig.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var caminho_origem := str(cena.get_path_to(esqueleto))
	var lib := AnimationLibrary.new()
	for nome in origem.get_animation_list():
		lib.add_animation(nome, _limpar(origem.get_animation(nome), caminho_origem, str(nome).ends_with("_ar") or str(nome) == "kick_air"))
	for nome in ["idle", "walk"]:
		if lib.has_animation(nome):
			lib.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	if not emprestimo.is_empty():
		_completar_tashigi(lib, emprestimo)
	var morte := lib.get_animation("ko").duplicate() as Animation
	lib.add_animation("death", morte)

	rig.get_parent().remove_child(rig)
	rig.name = "Corpo"
	rig.transform = Transform3D.IDENTITY
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	rig.add_child(player)
	player.add_animation_library("", lib)
	_donos(rig, rig)
	var pacote := PackedScene.new()
	pacote.pack(rig)
	ResourceSaver.save(pacote, DESTINO % id, ResourceSaver.FLAG_COMPRESS)
	_copiar_sons(id)
	print("BAKE ", id, ": ", lib.get_animation_list().size(), " clipes, ", rig.find_children("*", "MeshInstance3D", true, false).size(), " malhas")
	cena.free()
	var saida := {}
	for nome in lib.get_animation_list():
		saida[str(nome)] = lib.get_animation(nome)
	rig.free()
	return saida


## Só as faixas de ossos, com o caminho refeito a partir do nó do rig. Raiz: sem X/Z; nos clipes aéreos o Y começa em zero (o corpo sobe no jogo).
func _limpar(a: Animation, caminho_origem: String, aereo: bool) -> Animation:
	var nova := Animation.new()
	nova.length = a.length
	for i in a.get_track_count():
		var caminho := str(a.track_get_path(i))
		if not caminho.begins_with(caminho_origem + ":"):
			continue
		var osso := caminho.get_slice(":", 1)
		var t := nova.add_track(a.track_get_type(i))
		nova.track_set_path(t, "Skeleton3D:" + osso)
		var y0 := 0.0
		for k in a.track_get_key_count(i):
			var v: Variant = a.track_get_key_value(i, k)
			if osso == "Raiz" and a.track_get_type(i) == Animation.TYPE_POSITION_3D:
				var p: Vector3 = v
				if k == 0 and aereo:
					y0 = p.y
				v = Vector3(0.0, p.y - y0, 0.0)
			nova.track_insert_key(t, a.track_get_key_time(i, k), v, a.track_get_key_transition(i, k))
	return nova


## Parada (a guarda do primeiro quadro do corte), caminhada (pernas da Doll + tronco em guarda), reação e morte emprestadas da Doll.
func _completar_tashigi(lib: AnimationLibrary, doll: Dictionary) -> void:
	var guarda := lib.get_animation("corte_veloz_solo")
	var parada := Animation.new()
	parada.length = 1.0
	parada.loop_mode = Animation.LOOP_LINEAR
	var andar := (doll["walk"] as Animation).duplicate() as Animation
	for i in range(andar.get_track_count() - 1, -1, -1):
		if not _e_perna(str(andar.track_get_path(i))):
			andar.remove_track(i)
	for i in guarda.get_track_count():
		var caminho := guarda.track_get_path(i)
		var tipo := guarda.track_get_type(i)
		if guarda.track_get_key_count(i) == 0:
			continue
		var valor: Variant = guarda.track_get_key_value(i, 0)
		var t := parada.add_track(tipo)
		parada.track_set_path(t, caminho)
		parada.track_insert_key(t, 0.0, valor)
		if not _e_perna(str(caminho)):
			var u := andar.add_track(tipo)
			andar.track_set_path(u, caminho)
			andar.track_insert_key(u, 0.0, valor)
	lib.add_animation("idle", parada)
	lib.add_animation("walk", andar)
	for nome in ["hit_light", "ko"]:
		var copia := (doll[nome] as Animation).duplicate() as Animation
		for i in range(copia.get_track_count() - 1, -1, -1):      # outra proporção de corpo: só as rotações (e a raiz)
			if copia.track_get_type(i) != Animation.TYPE_ROTATION_3D and not str(copia.track_get_path(i)).ends_with(":Raiz"):
				copia.remove_track(i)
		lib.add_animation(nome, copia)


func _e_perna(caminho: String) -> bool:
	var osso := caminho.get_slice(":", 1)
	return PERNAS.any(func(p: String) -> bool: return osso.begins_with(p))


func _donos(no: Node, raiz: Node) -> void:
	for filho in no.get_children():
		filho.owner = raiz
		_donos(filho, raiz)


func _copiar_sons(id: String) -> void:
	var de := "res://remaster/tashigi_e_doll/%s/sons" % id
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SONS % id))
	for f in DirAccess.get_files_at(de):
		if f.ends_with(".wav"):
			DirAccess.copy_absolute(ProjectSettings.globalize_path(de.path_join(f)), ProjectSettings.globalize_path((SONS % id).path_join(f)))
