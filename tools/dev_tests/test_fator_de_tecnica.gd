extends SceneTree
## Dano das técnicas de fruta (17/12/2026): `FatorDeTecnica` lê o status gasto em pontos (meta `fator_tecnica`).
##   godot --headless --path . --script tools/dev_tests/test_fator_de_tecnica.gd
var total := 0
var falhas := 0


class Alvo extends CharacterBody3D:
	var health := 99999.0
	var recebido := 0.0
	func _ready() -> void:
		add_to_group(AlvosDeGolpe.GRUPO)
	func take_damage(valor: float, _o: Vector3, _r: Vector3, _s: float) -> void:
		recebido += valor


func ok(v: bool, t: String) -> void:
	total += 1
	if not v:
		falhas += 1
	print(("PASS " if v else "FALHA ") + t)


func _init() -> void:
	rodar.call_deferred()


func rodar() -> void:
	var sem := Node3D.new()
	root.add_child(sem)
	ok(is_equal_approx(FatorDeTecnica.de(sem), 1.0) and is_equal_approx(FatorDeTecnica.de(null), 1.0), "sem a meta `fator_tecnica` (arena/testes) vale 1")
	# dano de verdade pelo acerto da Yami: fator 1 × fator 2,5
	var autor := Node3D.new()
	root.add_child(autor)
	autor.set_meta("fator_tecnica", 1.0)
	var alvo := Alvo.new()
	root.add_child(alvo)
	await physics_frame
	AkumaAcerto.ferir(autor, alvo, 100.0, Vector3.ZERO)
	var base: float = alvo.recebido
	await create_timer(0.7).timeout                          # passa a invulnerabilidade de clique rápido do alvo
	alvo.recebido = 0.0
	autor.set_meta("fator_tecnica", 2.5)
	AkumaAcerto.ferir(autor, alvo, 100.0, Vector3.ZERO)
	ok(base > 0.0 and is_equal_approx(alvo.recebido / base, 2.5), "Yami: o mesmo golpe causa 2,5× com o status 2,5× maior (%.1f → %.1f)" % [base, alvo.recebido])
	print("test_fator_de_tecnica: %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)
