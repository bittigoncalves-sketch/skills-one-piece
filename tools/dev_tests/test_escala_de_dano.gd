extends SceneTree
## Escala de dano por nível (17/12/2026): técnica, soco/arma (Força), golpe direto do mod, aliados e pets; e o clipe de cada golpe.
var ok_n := 0
var falhas := 0

class Alvo extends Node3D:
	var levado := 0.0
	func take_damage(a: float, _f := Vector3.ZERO, _k := Vector3.ZERO, _h := 0.0) -> void:
		levado += a

func ok(c: bool, m: String) -> void:
	if c: ok_n += 1
	else:
		falhas += 1
		print("  ❌ " + m)

func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	var C: GDScript = load("res://src/historia/tripulantes/companheiros.gd")
	var Atr: GDScript = load("res://src/historia/atributos_mine_piece.gd")
	var jogador := Node3D.new()
	jogador.add_to_group("player")
	root.add_child(jogador)
	var alvo := Alvo.new()
	root.add_child(alvo)
	var anterior := [0.0, 0.0, 0.0]
	print("ESCALA nível | técnica (x) | arma de 20 (dano) | vida do inimigo (x)")
	for n in [1, 5, 10, 20, 35]:
		jogador.set_meta("nivel_historia", n)
		var equilibrado: float = load("res://src/historia/status_do_jogador.gd").fator_de_inimigo(n)
		jogador.set_meta("fator_combate", equilibrado)
		jogador.set_meta("fator_tecnica", equilibrado)
		var tec := FatorDeTecnica.de(jogador)
		alvo.levado = 0.0
		CombatResolver.aplicar(alvo, 20.0, 0, 0.0, Vector3.ZERO, Vector3.ZERO, 0.3, 0.0, false, jogador, null, false)
		var vida := NivelDosInimigos.fator_de_vida(n - 1)
		print("ESCALA %5d | %10.2f | %17.1f | %.2f" % [n, tec, alvo.levado, vida])
		ok(tec >= anterior[0] and alvo.levado > anterior[1], "nível %d causa mais que o anterior" % n)
		anterior = [tec, alvo.levado, vida]
	var prog := ProgressaoDoPersonagem.new()
	prog.sistemas["recrutas"] = {"recruta_0": {"modelo": "pi_pirate_m_ref", "nome": "R", "vida": 100.0}}
	var P: GDScript = load("res://src/historia/tripulantes/provisoes.gd")
	var id := "humano_recruta_0"
	P.adicionar(prog, id)
	var m: Dictionary = C.dados(prog, id)
	var base: float = C.fator_de_dano(prog, id)
	prog.nivel = 20
	ok(C.fator_de_dano(prog, id) > base * 1.2, "aliado e pet crescem com o nível (%.2f → %.2f)" % [base, C.fator_de_dano(prog, id)])
	var sem: float = C.fator_de_dano(prog, id)
	for arma in [["jogo:espada", 1.35], ["jogo:machado", 1.4], ["arsenal:mosquete", 1.5]]:
		m.arma = arma[0]
		ok(is_equal_approx(C.fator_de_dano(prog, id), sem * arma[1]), "%s muda o dano" % arma[0])
	var modelo := (load("res://mapas/modelos/pi_pirate_m_ref.glb") as PackedScene).instantiate()
	var clipes: AnimationPlayer = modelo.find_children("*", "AnimationPlayer", true, false)[0]
	var usados := {}
	for classe in C.CLASSES:
		for g: Array in C.CLASSES[classe].golpes:
			ok(clipes.has_animation(g[5]), "%s tem o clipe %s" % [g[0], g[5]])
			usados[g[5]] = true
	var total := 0
	for classe in C.CLASSES: total += (C.CLASSES[classe].golpes as Array).size()
	ok(usados.size() == total, "cada golpe com clipe próprio (%d de %d)" % [usados.size(), total])
	var h := TripulanteHumano.new()
	root.add_child(h)
	h.montar("recruta_0", null, {"modelo": "pi_pirate_m_ref", "nome": "R", "vida": 100.0})
	h.golpear("kick_flying")
	ok(h._clipes != null and h._clipes.current_animation == "kick_flying", "o corpo toca o clipe do golpe")
	modelo.free()
	print("ESCALA_DE_DANO ok=%d falhas=%d" % [ok_n, falhas])
	quit(1 if falhas else 0)
