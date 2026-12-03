extends SceneTree
## 27/11/2026 (pedidos do dono): (1) fauna retirada do mapa — gato, pássaro, cachorro, galinha, pintinho, cavalo, vaca, pato, ovelha — salvo Chouchou, Suzume e pelicano;
## (2) rótulo acima dos inimigos "L<dificuldade> <nome>", onde a dificuldade é relativa ao nível do jogador. Roda com --headless.
const Barras := preload("res://src/ui/barras_de_criaturas.gd")
var falhas := 0


class HudFalso extends CanvasLayer:
	func is_menu_open() -> bool: return false

var total := 0


func _init() -> void:
	rodar.call_deferred()


func ok(c: bool, t: String) -> void:
	total += 1
	if not c:
		falhas += 1
	print(("  ✅ " if c else "  ❌ ") + t)


func rodar() -> void:
	# --- lista de fauna ---
	for e in ["cat", "beagle", "corgi", "dog", "bird_2", "bird-h5izaudltz", "chicken", "chick", "duck", "horse", "cavalo_da_vila_leve", "animals__farm__horse_1__base", "cow", "sheep", "sheep_-_animated_low_poly"]:
		ok(FaunaRemovida.removida(e), "removida: " + e)
	for e in ["pelican_-_animated_low_poly", "suzume", "chouchou", "fox", "monkey_-_animated_low_poly", "bear"]:
		ok(not FaunaRemovida.removida(e), "mantida: " + e)

	# --- dificuldade e nome ---
	var pirata := {"armadura": 2.0, "resistencia": -1.0}
	var alvida := {"armadura": 2.0, "resistencia": 0.0}
	var r_pirata := DificuldadeDoInimigo.razao(20.0, 1.0, pirata, 1)
	ok(DificuldadeDoInimigo.nivel_de_dificuldade(r_pirata) == 1, "pirata comum (20 de vida, golpe 1) contra jogador nível 1 = L1 (razão %.2f)" % r_pirata)
	var r_forte := DificuldadeDoInimigo.razao(70.0, 7.0, alvida, 1)
	ok(DificuldadeDoInimigo.nivel_de_dificuldade(r_forte) >= 5, "inimigo de 70 de vida e golpe 7 pesa bem mais (L%d, razão %.1f)" % [DificuldadeDoInimigo.nivel_de_dificuldade(r_forte), r_forte])
	ok(DificuldadeDoInimigo.razao(70.0, 7.0, alvida, 10) < r_forte, "o mesmo inimigo fica mais fácil para um jogador de nível maior")
	ok(DificuldadeDoInimigo.razao(70.0, 14.0, alvida, 1) > r_forte, "mais dano do inimigo aumenta a dificuldade")
	ok(DificuldadeDoInimigo.razao(140.0, 7.0, alvida, 1) > r_forte, "mais vida do inimigo aumenta a dificuldade")
	ok(DificuldadeDoInimigo.razao(70.0, 7.0, {"armadura": 12.0, "tenacidade": 6.0, "resistencia": 2.0}, 1) > r_forte, "mais defesa do inimigo aumenta a dificuldade")
	ok(DificuldadeDoInimigo.nivel_de_dificuldade(DificuldadeDoInimigo.razao(25.0, 0.0, {}, 5)) == 1, "inimigo que não machuca (presa) é sempre L1")
	ok(DificuldadeDoInimigo.nivel_de_dificuldade(1.0e9) == DificuldadeDoInimigo.TETO, "imune ao golpe do jogador vai ao teto")
	var a := AnimalDaIlha.new()
	root.add_child(a)
	a.montar(BibliotecaDeModelos.padrao(), "bear", FichaDeAnimal.nova("predador", "quadrupede", {"nivel": 4, "nome": "Urso"}), {"centro": Vector3.ZERO, "tamanho": Vector3(10, 5, 10)})
	a.set_physics_process(false)
	ok(Barras.nome_de(a) == "urso", "nome em minúsculo vindo da ficha (%s)" % Barras.nome_de(a))
	var p := Node.new()
	p.set_script(load("res://src/historia/east_blue/personagem_mine_piece.gd"))
	ok(Barras.NOMES_PT["pirate"] == "pirata", "id 'pirate' vira 'pirata'")
	p.free()
	ok(Barras.e_alvo_de_dificuldade(a), "bicho hostil usa o rótulo L")
	var pet := Node3D.new()
	pet.add_to_group("pets_historia")
	root.add_child(pet)
	ok(not Barras.e_alvo_de_dificuldade(pet), "pet segue com N<nível>")

	# --- rótulo composto na barra de verdade ---
	var hud := HudFalso.new()
	root.add_child(hud)
	var barras: Control = Barras.new()
	hud.add_child(barras)
	var prog := ProgressaoDoPersonagem.new()
	prog.nivel = 3
	barras.progressao = prog
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.make_current()
	cam.global_position = Vector3(0, 2, 8)
	await physics_frame
	a.global_position = Vector3.ZERO
	a.add_to_group("animais")
	barras._process(0.3)
	var achou := {}
	for l in barras.get("_linhas"):
		if l.no == a:
			achou = l
	var esperado := "L%d urso" % DificuldadeDoInimigo.nivel(a, 3)
	ok(not achou.is_empty() and achou.texto == esperado, "rótulo do urso = '%s' (%s)" % [esperado, str(achou.get("texto", "?"))])
	var l3 := DificuldadeDoInimigo.nivel(a, 3)
	var l20 := DificuldadeDoInimigo.nivel(a, 20)
	ok(l20 <= l3 and l3 > 1, "urso (200 de vida, golpe 4): L%d para nível 3 e L%d para nível 20" % [l3, l20])
	a.set_meta("fator_dano_nivel", 3.0)
	ok(DificuldadeDoInimigo.nivel(a, 3) > l3, "fator_dano_nivel do inimigo entra na conta")

	print("\n%d/%d" % [total - falhas, total])
	quit(1 if falhas > 0 else 0)
