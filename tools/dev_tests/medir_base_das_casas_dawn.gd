extends SceneTree
## TESTE + MEDIÇÃO (código de saída = falhas): toda construção nossa com porta (`dawn_*`/`vila_*`) tem o pé da porta entre +0,15 e +0,45 m
## do chão visível em volta (projeto: PISO 0,3; o degrau ≤ 0,28 m que a cápsula sobe). Mede, no jogo carregado (headless), o vão entre a BASE de cada construção da Dawn Island e o chão real em volta (03/12/2026: o dono viu
## casas "elevadas no fundo" e um canteiro que não encosta no chão). Para cada peça `dw_construcao_*`: base = posição − altura/2; o chão é o
## raio de cima para baixo 0,6 m FORA da pegada (8 pontos), ignorando a própria casa. Vão > 0 = a casa flutua.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/medir_base_das_casas_dawn.gd
const CENTRO := Vector3(2250, 0, 0)


func _init() -> void: _rodar.call_deferred()


func _rodar() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://medir_base_dawn.json"))
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://medir_base_dawn.json")
	modo.set("ilha_de_teste", "ilha_vila_comercio")
	root.get_node("GameFlow").start_story()
	var p: Node3D = null
	for i in 3600:
		await physics_frame
		p = get_first_node_in_group("player")
		if p != null and p.global_position.x > 1900.0:
			break
	p.global_position = CENTRO + Vector3(0, 30, 150)
	for i in 900:
		await physics_frame
	var mapa: Dictionary = MapaArquivo.carregar("res://mapas/historia/baseplate.json")["mapa"]
	var espaco := root.get_world_3d().direct_space_state
	var piores: Array = []
	var falhas := 0
	for peca: Dictionary in mapa["pecas"]:
		var id := str(peca["id"])
		if not id.begins_with("dw_construcao_") and id != "dw_personagem_makino":
			continue
		var pos: Vector3 = peca["posicao"]
		var t: Vector3 = peca["tamanho"]
		var giro := deg_to_rad((peca["rotacao_graus"] as Vector3).y)
		var base := pos.y - t.y * 0.5
		var chaos: Array[float] = []
		for k in 8:
			var a := TAU * k / 8.0
			var local := Vector3(cos(a) * (t.x * 0.5 + 0.6), 0, sin(a) * (t.z * 0.5 + 0.6)).rotated(Vector3.UP, giro)
			var de := pos + local
			var q := PhysicsRayQueryParameters3D.create(Vector3(de.x, base + 1.0, de.z), Vector3(de.x, base - 15.0, de.z))
			var h := espaco.intersect_ray(q)
			if not h.is_empty():
				chaos.append(float(h["position"].y))
		if chaos.is_empty():
			print("SEM_CHAO ", id)
			continue
		chaos.sort()
		var vao_max := base - chaos[0]
		var vao_med := base - chaos[chaos.size() / 2]
		var no := current_scene.find_child(id, true, false) as Node3D
		var malha_min := INF
		var baixas := []
		if no != null:
			for mi in no.find_children("*", "MeshInstance3D", true, false):
				var m := mi as MeshInstance3D
				if m.mesh == null:
					continue
				var caixa := m.global_transform * m.get_aabb()
				malha_min = minf(malha_min, caixa.position.y)
				baixas.append([caixa.position.y, str(m.name)])
		baixas.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		print("MALHA %-30s no=%s  malha_min %.2f  base_peça %.2f  chão_med %.2f  → malha−chão %+.2f  menores %s" % [id, no != null,
			malha_min, base, chaos[chaos.size() / 2], malha_min - chaos[chaos.size() / 2], str(baixas.slice(0, 3))])
		for b: Array in baixas:
			if str(b[1]).begins_with("Porta_0") and (str(peca.get("modelo")).begins_with("dawn_") or str(peca.get("modelo")).begins_with("vila_")) \
					and str(peca.get("modelo")) != "dawn_casa_arvore":
				var porta: float = float(b[0]) - chaos[chaos.size() / 2]
				var certo := porta >= 0.15 and porta <= 0.45
				print(("  ✅ " if certo else "  ❌ ") + "%s: pé da porta %+.2f m do chão" % [id, porta])
				falhas += 0 if certo else 1
				break
		piores.append([vao_med, id, str(peca.get("modelo")), vao_max, chaos[0], chaos[-1], base])
	piores.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for r in piores:
		print("BASE %-34s %-26s vão_mediano %+.2f  vão_máx %+.2f  chão %.2f..%.2f  base %.2f" % [r[1], r[2], r[0], r[3], r[4], r[5], r[6]])
	print("medir_base_das_casas_dawn: %d falhas" % falhas)
	quit(falhas)
