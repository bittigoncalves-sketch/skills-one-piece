extends SceneTree
## Casas voxel da vila (26/11/2026): o jogador ENTRA pela porta e anda por dentro. Usa a cápsula real do Player (r 0,5 · h 1,6) contra a colisão
## do GLB montado pelo montador do mapa (a malha `Colisao`). Roda com --headless.
##   A. cada casa: a cápsula atravessa a porta de fora para dentro sem bater; fica livre no meio do salão;
##   B. paredes continuam sólidas: a cápsula não atravessa a parede lateral;
##   C. sobrado: CharacterBody3D com SubirDegrau sobe a escada até o andar de cima e fica livre lá em cima.
const SubirDegrau := preload("res://src/player/subir_degrau.gd")
const R := 0.5
const H := 1.6
const PISO := 0.3
## Eixos: o Blender +Y é o Godot −Z (a frente/porta fica em +Z). id -> {porta: x da porta, d: profundidade, alvo: z até onde a cápsula anda por dentro, dentro: Vector2 livre, lado: Vector2 (início) e dir x da parede lateral}
const CASAS := {
	"vila_casa_pequena": {"porta": 0.8, "d": 5.2, "alvo": 0.0, "dentro": Vector2(0.8, 0.9), "lado": Vector2(0.3, -1.6), "dir": 1.0},
	"vila_casa_media": {"porta": 1.6, "d": 6.4, "alvo": 1.7, "dentro": Vector2(1.6, 1.7), "lado": Vector2(0.0, 0.0), "dir": 1.0},
	"vila_casa_sobrado": {"porta": 1.4, "d": 7.0, "alvo": 1.5, "dentro": Vector2(-0.5, 1.5), "lado": Vector2(-0.5, -1.8), "dir": 1.0},
	"vila_estalagem": {"porta": 0.0, "d": 10.0, "alvo": 0.0, "dentro": Vector2(0.0, 0.9), "lado": Vector2(0.0, 0.0), "dir": 1.0},
	"vila_ferraria": {"porta": -1.8, "d": 7.2, "alvo": 0.0, "dentro": Vector2(-1.8, 0.9), "lado": Vector2(-3.0, 1.8), "dir": -1.0},
}
var _falhas := 0
var _total := 0


func _ok(c: bool, msg: String) -> void:
	_total += 1
	if not c:
		_falhas += 1
	print(("OK: " if c else "FALHOU: ") + msg)


func _initialize() -> void:
	_rodar.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _capsula() -> CapsuleShape3D:
	var c := CapsuleShape3D.new()
	c.radius = R
	c.height = H
	return c


func _rodar() -> void:
	var bib := BibliotecaDeModelos.padrao()
	var mundo := Node3D.new()
	root.add_child(mundo)
	var x_off := 0.0
	var corpos := {}
	for id: String in CASAS:
		var tam := bib.tamanho_padrao(id)
		var centro: Vector3 = bib.info(id)["centro"]
		var p := {"id": id, "tipo": "modelo", "modelo": id, "posicao": Vector3(x_off, centro.y, 0), "tamanho": tam, "rotacao_graus": Vector3.ZERO,
			"cor": Color.WHITE, "material": "liso", "colisao": true}
		corpos[id] = x_off
		MapaMontador.montar_peca(mundo, p)
		x_off += 40.0
	await _frames(4)
	var espaco := mundo.get_world_3d().direct_space_state
	for id: String in CASAS:
		var cfg: Dictionary = CASAS[id]
		var ox: float = corpos[id]
		var d: float = cfg["d"]
		var y_centro := PISO + 0.05 + H * 0.5
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = _capsula()
		q.transform = Transform3D(Basis(), Vector3(ox + float(cfg["porta"]), y_centro, d * 0.5 + 3.0))
		q.motion = Vector3(0, 0, -(d * 0.5 + 3.0 - float(cfg["alvo"])))
		var fr := espaco.cast_motion(q)
		_ok(fr.size() == 2 and fr[0] >= 0.999, "%s: a cápsula atravessa a porta e chega por dentro (fração %s)" % [id, str(fr)])
		var din: Vector2 = cfg["dentro"]
		var q2 := PhysicsShapeQueryParameters3D.new()
		q2.shape = _capsula()
		q2.transform = Transform3D(Basis(), Vector3(ox + din.x, y_centro, din.y))
		_ok(espaco.intersect_shape(q2, 4).is_empty(), "%s: dentro do salão a cápsula fica livre" % id)
		var lado: Vector2 = cfg["lado"]
		var q3 := PhysicsShapeQueryParameters3D.new()
		q3.shape = _capsula()
		q3.transform = Transform3D(Basis(), Vector3(ox + lado.x, y_centro, lado.y))
		q3.motion = Vector3(12.0 * float(cfg["dir"]), 0, 0)
		var fr3 := espaco.cast_motion(q3)
		_ok(fr3.size() == 2 and fr3[0] < 0.9, "%s: o lado fechado continua sólido (fração %s)" % [id, str(fr3)])
	# C: escadas (sobrado e estalagem): andando de verdade com a cápsula, `SubirDegrau` e gravidade
	await _subir_escada(mundo, espaco, corpos["vila_casa_sobrado"], "sobrado", [Vector3(1.4, 0, 2.6), Vector3(-3.1, 0, 2.6), Vector3(-3.1, 0, -2.3)], PISO + 2.4 + 0.3, Vector3(2.0, 0, 1.0), Vector3(1.4, 0, 6.0))
	await _subir_escada(mundo, espaco, corpos["vila_estalagem"], "estalagem", [Vector3(0.0, 0, 5.4), Vector3(0.0, 0, 3.8), Vector3(5.7, 0, 3.8), Vector3(5.7, 0, -1.7), Vector3(3.5, 0, -2.3)], PISO + 3.0 + 0.3, Vector3(-1.0, 0, -2.0), Vector3(0.0, 0, 7.0))
	print("CASAS_VOXEL_INTERIOR: %d verificações, %d falhas" % [_total, _falhas])
	quit(1 if _falhas > 0 else 0)


func _subir_escada(mundo: Node3D, espaco: PhysicsDirectSpaceState3D, ox: float, nome: String, rota_local: Array[Vector3], y_laje: float, livre_em_cima: Vector3, inicio: Vector3) -> void:
	var cb := CharacterBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = _capsula()
	cb.add_child(forma)
	cb.floor_max_angle = deg_to_rad(50.0)
	mundo.add_child(cb)
	var chao := StaticBody3D.new()
	var cf := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(40, 1, 40)
	cf.shape = bx
	chao.add_child(cf)
	chao.position = Vector3(ox, -0.5, 6.0)
	mundo.add_child(chao)
	cb.global_position = Vector3(ox + inicio.x, PISO + 0.05 + H * 0.5, inicio.z)
	await _frames(3)
	var passo := 0
	for quadro in 1800:
		var alvo := rota_local[passo] + Vector3(ox, 0, 0)
		var plano := Vector3(alvo.x - cb.global_position.x, 0, alvo.z - cb.global_position.z)
		if plano.length() < 0.15:
			passo += 1
			if passo >= rota_local.size():
				break
			continue
		var dir := plano.normalized()
		cb.velocity.x = dir.x * 3.0
		cb.velocity.z = dir.z * 3.0
		cb.velocity.y -= 20.0 / 60.0
		SubirDegrau.tentar(cb, 1.0 / 60.0, R)
		cb.move_and_slide()
		await physics_frame
	var pe := cb.global_position.y - H * 0.5
	_ok(pe > y_laje - 0.1, "%s: subiu a escada andando até o andar de cima (pé %.2f, laje %.2f, etapa %d)" % [nome, pe, y_laje, passo])
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _capsula()
	q.transform = Transform3D(Basis(), Vector3(ox + livre_em_cima.x, y_laje + 0.05 + H * 0.5, livre_em_cima.z))
	_ok(espaco.intersect_shape(q, 4).is_empty(), "%s: andar de cima livre e com pé-direito para a cápsula" % nome)
	cb.queue_free()
	chao.queue_free()
