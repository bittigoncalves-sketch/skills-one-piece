class_name TremorDeImpacto
## Tremor de tela no IMPACTO de um golpe (02/12/2026): roda em cada peer, só mexe na câmera do jogador LOCAL.
## Quanto mais perto do impacto, mais forte (queda ^1,5); a tela é empurrada para LONGE do ponto de impacto.
## O servidor chama `em` e manda o mesmo evento aos convidados (cada fruta pelo seu canal de efeitos).
const ALCANCE := 28.0


static func em(arvore: SceneTree, ponto: Vector3, forca: float, alcance := ALCANCE) -> void:
	if arvore == null or DisplayServer.get_name() == "headless":
		return
	for j in arvore.get_nodes_in_group("player"):
		# Sem citar o tipo Player: este arquivo é usado por scripts que testes carregam por preload, e citar Player compila
		# Player.gd antes dos autoloads ("Identifier not found: FruitNet").
		if not j.has_method("add_camera_shake") or not j.get("_is_authority") or j.get("_camera") == null or not is_instance_valid(j.get("_cam")):
			continue
		var cam: Camera3D = j.get("_cam")
		var d: float = cam.global_position.distance_to(ponto)
		var f := forca * pow(clampf(1.0 - d / alcance, 0.0, 1.0), 1.5)
		if f < 0.02:
			continue
		var local: Vector3 = cam.global_basis.inverse() * (cam.global_position - ponto)
		j.get("_camera").pedir_impacto(f, Vector2(local.x, local.y))


## Força que um jogador a `d` m sentiria (para testes e ajuste).
static func forca_a(forca: float, d: float, alcance := ALCANCE) -> float:
	return forca * pow(clampf(1.0 - d / alcance, 0.0, 1.0), 1.5)
