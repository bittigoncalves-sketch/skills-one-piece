extends "res://tools/dev_tests/test_ilha_animais_raros.gd"
## ILHA DO CÂNION no MAPA REAL (24/12/2026): ilha de pedra do tricerátops. Rodar: TETO_S=590 tools/dev_tests/testar.sh test_ilha_canion


func dados() -> Dictionary:
	return {"id": "ilha_canion", "chefes": [["fera_triceratops", Vector3(0, 0, -22)]],
		"chao": [["chegada (borda oeste)", Vector3(-104, 0, 0)], ["cais", Vector3(0, 0, 98)], ["bacia", Vector3(0, 0, -22)], ["planalto", Vector3(40, 0, 40)]],
		"estrada": [Vector2(0, 118), Vector2(0, 100), Vector2(-9, 42), Vector2(-3, 8)]}


## A parede do cânion encerra a sequência de investidas e deixa o tricerátops tonto.
func extra(cena: Node, p: CharacterBody3D, c: Vector3) -> void:
	var b: AnimalDaIlha = cena._animais.animais.filter(func(a) -> bool: return is_instance_valid(a) and a.especie == "fera_triceratops")[0]
	for caso: Array in [["leste", Vector3(17, 2.4, -26), Vector3(1, 0, 0)], ["norte", Vector3(0, 2.4, -39), Vector3(0, 0, -1)]]:
		var de: Vector3 = c + caso[1]
		b.combate.cancelar()
		p.global_position = de + caso[2] * 4.0 + Vector3.UP
		await quadros(40)
		p.global_position = de + caso[2] * 4.0 + Vector3.UP
		b.global_position = de                                                    # só agora: ele anda durante a espera
		b.velocity = Vector3.ZERO
		b.combate.iniciar("investida", p)
		for i in 400:
			await physics_frame
			if b.combate.etapa == "aviso" and b.combate.t > 0.6:                   # o jogador sai da frente, sem sair do covil
				p.global_position = c + Vector3(-6, 3, -14)
			if b.combate.etapa == "recuperacao":
				break
		var andou := Vector2(b.global_position.x - de.x, b.global_position.z - de.z).length()
		ok(b.combate.etapa == "recuperacao" and b.combate._elos == 0 and b.combate._clipe == "atordoado" and andou > 5.0 and andou < 16.0, "bate na parede %s e fica tonto, sem emendar (andou %.1f m dos 17,2; investidas a mais %d, etapa %s, clipe %s)" % [caso[0], andou, b.combate._elos, b.combate.etapa, b.combate._clipe])
