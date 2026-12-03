extends SceneTree
## CÂMERA DENTRO DAS CASAS VOXEL (26/11/2026): "a câmera se adapta ao ambiente em termos de proximidade dentro de casas, barcos etc.".
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_camera_interiores.gd
## Usa o `CameraRig` real (braço de mola) montado num corpo com a cápsula do jogador DENTRO de cada casa, em vários giros e alturas de mira, e mede:
##   A. a câmera nunca sai do cômodo (nenhum giro a joga para fora das paredes, do piso ou do teto);
##   B. o braço da mola encurta quando há parede atrás (a câmera se aproxima em vez de atravessar);
##   C. em campo aberto (sem casa) o braço vai até a distância pedida: o encurtamento vem da casa, não de um defeito.
## Os barcos têm teste próprio (`test_camera_barcos.gd`). Cápsula passando por portas e escadas: `test_casas_voxel_interior.gd`.
const R := 0.5
const H := 1.6
## id -> [x, z] do ponto de teste dentro, meia largura interna x, meia profundidade interna z (Godot), piso, teto
const CASAS := {
	"vila_casa_pequena": {"porta": 0.8, "p": Vector2(0.4, 0.9), "mx": 2.8, "mz": 2.2, "teto": 3.0},
	"vila_casa_media": {"porta": 1.6, "p": Vector2(1.6, 1.7), "mx": 4.4, "mz": 2.8, "teto": 3.0},
	"vila_estalagem": {"porta": 0.0, "p": Vector2(0.0, 0.9), "mx": 6.4, "mz": 4.6, "teto": 3.3},
	"vila_ferraria": {"porta": -1.8, "p": Vector2(-1.8, 0.9), "mx": 4.4, "mz": 3.2, "teto": 3.5},
}
const PISO := 0.3
var CR
var _ok_n := 0
var _falhas := 0


func _ok(c: bool, msg: String) -> void:
	if c:
		_ok_n += 1
	else:
		_falhas += 1
	print(("   ✓ " if c else "   ❌ ") + msg)


func _initialize() -> void:
	_rodar.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _rodar() -> void:
	CR = load("res://src/player/camera_rig.gd")
	var bib := BibliotecaDeModelos.padrao()
	var mundo := Node3D.new()
	root.add_child(mundo)
	var x_off := 0.0
	var origens := {}
	for id: String in CASAS:
		var tam := bib.tamanho_padrao(id)
		var centro: Vector3 = bib.info(id)["centro"]
		MapaMontador.montar_peca(mundo, {"id": id, "tipo": "modelo", "modelo": id, "posicao": Vector3(x_off, centro.y, 0), "tamanho": tam,
			"rotacao_graus": Vector3.ZERO, "cor": Color.WHITE, "material": "liso", "colisao": true})
		origens[id] = x_off
		x_off += 40.0
	await _frames(4)
	for id: String in CASAS:
		var cfg: Dictionary = CASAS[id]
		var ox: float = origens[id]
		var p: Vector2 = cfg["p"]
		var dono := CharacterBody3D.new()
		var forma := CollisionShape3D.new()
		var capsula := CapsuleShape3D.new()
		capsula.radius = R
		capsula.height = H
		forma.shape = capsula
		dono.add_child(forma)
		mundo.add_child(dono)
		dono.global_position = Vector3(ox + p.x, PISO + 0.05 + H * 0.5, p.y)
		var rig: Node3D = CR.new()
		dono.add_child(rig)
		rig.montar(dono, true)
		rig.aplicar_perspectiva()
		var fora := 0
		var encurtou := 0
		var testes := 0
		var pior := ""
		for graus in range(0, 360, 30):
			for pitch in [-0.35, 0.0, 0.3]:
				rig.apontar(deg_to_rad(float(graus)), pitch)
				await _frames(4)
				var cam: Camera3D = rig.get("_cam")
				var c := cam.global_position - Vector3(ox, 0, 0)
				testes += 1
				var dentro: bool = absf(c.x) <= float(cfg["mx"]) + 0.05 and absf(c.z) <= float(cfg["mz"]) + 0.05 and c.y >= PISO - 0.05 and c.y <= float(cfg["teto"]) + 0.05
				# A porta é um vão de verdade: a câmera pode sair POR ELA (o raio atravessa a parede da frente dentro do vão); por parede, nunca.
				if not dentro and c.z > float(cfg["mz"]) and (rig.get("_spring") as Node3D) != null:
					var ini := (rig.get("_spring") as Node3D).global_position - Vector3(ox, 0, 0)
					var t := (float(cfg["mz"]) + 0.2 - ini.z) / (c.z - ini.z)
					var cruza := ini.lerp(c, clampf(t, 0.0, 1.0))
					dentro = absf(cruza.x - float(cfg["porta"])) <= 0.75 and cruza.y >= PISO and cruza.y <= PISO + 2.5
				# Janela lateral (vão de 1,2 m, de 1,1 a 2,0 m acima do piso): a câmera pode ficar NO vão, dentro da espessura da parede.
				if not dentro and absf(c.x) > float(cfg["mx"]) and absf(c.x) <= float(cfg["mx"]) + 0.45 and absf(c.z) <= 0.65 and c.y >= PISO + 1.05 and c.y <= PISO + 2.05:
					dentro = true
				if not dentro:
					fora += 1
					pior = "giro %d° pitch %.2f -> câmera em (%.2f, %.2f, %.2f)" % [graus, pitch, c.x, c.y, c.z]
				var spring: SpringArm3D = rig.get("_spring")
				if spring.get_hit_length() < spring.spring_length - 0.05 or spring.spring_length < float(rig.get("distancia")) - 0.05:
					encurtou += 1
		_ok(fora == 0, "%s: a câmera não atravessa parede em %d/%d giros e inclinações (saída só por porta ou janela) %s" % [id, testes - fora, testes, pior])
		_ok(encurtou > testes / 2, "%s: o braço da mola encurta quando há parede (%d/%d poses mais curtas que os %.1f m pedidos)" % [id, encurtou, testes, float(rig.get("distancia"))])
		dono.queue_free()
	# C: campo aberto
	var livre := CharacterBody3D.new()
	var fl := CollisionShape3D.new()
	var cap2 := CapsuleShape3D.new()
	cap2.radius = R
	cap2.height = H
	fl.shape = cap2
	livre.add_child(fl)
	mundo.add_child(livre)
	livre.global_position = Vector3(500, 20, 500)
	var rig2: Node3D = CR.new()
	livre.add_child(rig2)
	rig2.montar(livre, true)
	rig2.aplicar_perspectiva()
	rig2.apontar(0.0, 0.0)
	await _frames(120)
	var sp2: SpringArm3D = rig2.get("_spring")
	_ok(sp2.get_hit_length() >= float(rig2.get("distancia")) - 0.2, "campo aberto: o braço vai até a distância pedida (%.2f de %.1f m)" % [sp2.get_hit_length(), float(rig2.get("distancia"))])
	print("CAMERA_INTERIORES %d conferem | %d divergem" % [_ok_n, _falhas])
	quit(1 if _falhas > 0 else 0)
