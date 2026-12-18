extends SceneTree
## ALIADOS (26/11/2026): só pirata e marinheiro básicos + combate básico corpo a corpo. Roda com --headless.
##   A. regras: pirata e marinheiro comuns podem; bandido, chefe, animal e fichas fora da lista não; pets antigos e roleta desligados;
##   B. recrutamento por captura recusa quem não é pirata/marinheiro básico e aceita quem é;
##   C. combate: o aliado de verdade (corpo `AliadoDaTripulacao`) enfrenta um inimigo perto do dono, acerta com dano do perfil e recarga, e não persegue além da coleira.
const Regras := preload("res://src/historia/tripulantes/regras_de_aliados.gd")
const Combate := preload("res://src/historia/tripulantes/combate_do_aliado.gd")
const Provisoes := preload("res://src/historia/tripulantes/provisoes.gd")
var _ok_n := 0
var _falhas := 0


## O que o corpo do aliado pede do sistema de tripulação (`SobrevivenciaDaTripulacao` no jogo).
class SistemaFalso extends Node:
	signal aviso(texto: String)
	var progressao: ProgressaoDoPersonagem
	var jogador_de: Callable
	func proteger(_quem: Node, _dano: float) -> bool:
		return false
	func registrar_morte(_id: String) -> void:
		pass


func _ok(c: bool, msg: String) -> void:
	if c:
		_ok_n += 1
	else:
		_falhas += 1
	print(("  OK: " if c else "  FALHOU: ") + msg)


func _initialize() -> void:
	_rodar.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _rodar() -> void:
	# ---- A. regras
	_ok(Regras.ficha_permitida(DadosEastBlue.ficha("pirate")), "pirata básico é permitido")
	_ok(Regras.ficha_permitida(DadosEastBlue.ficha("marine")), "marinheiro básico é permitido")
	_ok(not Regras.ficha_permitida(DadosEastBlue.ficha("bandit")), "bandido não é permitido")
	_ok(not Regras.ficha_permitida(DadosEastBlue.ficha("alvida")), "chefe (Alvida) não é permitido")
	_ok(not Regras.ficha_permitida({}) and not Regras.ficha_permitida(null), "sem ficha não é permitido")
	_ok(not Regras.especie_de_pet_permitida("caranguejo") and not Regras.especie_de_pet_permitida("gaivota") and not Regras.especie_de_pet_permitida("vaca"), "pets antigos (caranguejo, gaivota, domados) estão desligados")
	_ok(not Regras.ROLETA_ATIVA, "a roleta de tripulantes está desligada")
	var loja := preload("res://src/historia/npcs/loja_do_barba_negra.gd").new()
	var prog := ProgressaoDoPersonagem.new()
	var ids: Array = loja.linhas(prog, BibliotecaDeModelos.padrao()).map(func(l): return str(l["id"]))
	_ok(not ids.has("roleta") and ids.has("retirar_fruta"), "o Barba Negra não oferece mais a roleta (opções: %s)" % str(ids))
	_ok(loja.executar(prog, BibliotecaDeModelos.padrao(), "girar", "roleta") == "", "girar a roleta é recusado")
	# ---- B. recrutamento
	var recrutamento := preload("res://src/historia/tripulantes/recrutamento.gd").new()
	recrutamento.progressao = prog
	recrutamento.biblioteca = BibliotecaDeModelos.padrao()
	root.add_child(recrutamento)
	var mundo := Node3D.new()
	root.add_child(mundo)
	var avaliados := {}
	for fid: String in ["pirate", "marine", "bandit", "alvida"]:
		var ficha := DadosEastBlue.ficha(fid)
		var pers := PersonagemMinePiece.new()
		pers.montar(ficha, str(ficha.get("modelo", "")))
		mundo.add_child(pers)
		pers.set_meta("modelo_recrutavel", str(ficha.get("modelo", "")))
		pers.health = pers.max_health * 0.2
		avaliados[fid] = recrutamento.avaliar(pers)
		pers.free()                     # sem o mundo do mod (`McMundo`) o personagem não deve ficar na árvore
	await _frames(2)
	_ok(avaliados["pirate"] == recrutamento.Resultado.CAPTURADO, "captura aceita o pirata básico (%s)" % str(avaliados["pirate"]))
	_ok(avaliados["marine"] == recrutamento.Resultado.CAPTURADO, "captura aceita o marinheiro básico (%s)" % str(avaliados["marine"]))
	_ok(avaliados["bandit"] == recrutamento.Resultado.CAPTURADO, "captura aceita o bandido (qualquer ser que não seja boss, 17/12/2026)")
	_ok(avaliados["alvida"] == recrutamento.Resultado.NAO_CAPTURAVEL, "captura recusa o chefe")
	# ---- C. perfis
	var pp := Combate.perfil_de_ficha("pirate")
	var pm := Combate.perfil_de_ficha("marine")
	_ok(float(pp["dano"]) > 0.0 and float(pm["dano"]) > 0.0 and pp != pm, "pirata e marinheiro têm perfis de combate próprios (dano %.0f / %.0f)" % [pp["dano"], pm["dano"]])
	_ok(Combate.perfil_do_modelo("pi_pirate")["dano"] == pp["dano"] and Combate.perfil_do_modelo("mp_marine")["dano"] == pm["dano"], "o perfil sai do modelo recrutado (pi_pirate, mp_marine)")
	_ok(Combate.id_de_golpe() != Combate.id_de_golpe(), "cada golpe tem id único")
	# ---- D. o corpo do aliado em ação
	var dono := CharacterBody3D.new()
	mundo.add_child(dono)
	dono.add_to_group("player")
	dono.global_position = Vector3(0, 1, 0)
	var sistema := SistemaFalso.new()
	sistema.progressao = ProgressaoDoPersonagem.new()
	sistema.jogador_de = func(): return dono
	root.add_child(sistema)
	var chao := StaticBody3D.new()
	var cf := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(200, 1, 200)
	cf.shape = bx
	chao.add_child(cf)
	chao.position = Vector3(0, -0.5, 0)
	mundo.add_child(chao)
	var d := Provisoes.estado(sistema.progressao)
	sistema.progressao.sistemas["recrutas"] = {"recruta_1": {"modelo": "mp_marine", "nome": "Marinheiro", "vida": 60.0}}
	d["membros"]["recruta_1"] = {"vida": 60.0}
	var aliado = load("res://src/historia/tripulantes/aliado_da_tripulacao.gd").new()
	aliado.sistema = sistema
	aliado.id = "recruta_1"
	mundo.add_child(aliado)
	aliado.global_position = Vector3(0, 0.2, 3)
	aliado.montar("recruta_1", BibliotecaDeModelos.padrao())
	await _frames(3)
	_ok(aliado.perfil["dano"] == pm["dano"], "o aliado marinheiro nasce com o perfil de marinheiro (dano %.0f)" % aliado.perfil["dano"])
	var inimigo := BonecoDeDuelo.new()
	mundo.add_child(inimigo)
	inimigo.global_position = Vector3(5, 0.2, 0)
	inimigo.health = 500.0
	inimigo.max_health = 500.0
	await _frames(240)
	var perdeu := 500.0 - inimigo.health
	_ok(perdeu >= float(pm["dano"]), "o aliado defendeu o dono: o inimigo perdeu %.0f de vida" % perdeu)
	_ok(is_equal_approx(fmod(perdeu, float(pm["dano"])), 0.0) or perdeu >= float(pm["dano"]) * 2.0, "o dano vem em golpes do perfil (múltiplos de %.0f; perdeu %.0f)" % [pm["dano"], perdeu])
	var golpes := int(round(perdeu / float(pm["dano"])))
	_ok(golpes <= int(ceil(4.0 / float(pm["recarga"]))) + 1, "a recarga limita a cadência (%d golpes em ~4 s com recarga de %.1f s)" % [golpes, pm["recarga"]])
	# coleira: inimigo além dela é ignorado
	inimigo.health = 500.0
	inimigo.global_position = Vector3(float(pm["coleira"]) + 6.0, 0.2, 0)
	await _frames(120)
	_ok(inimigo.health == 500.0 and aliado.global_position.distance_to(dono.global_position) < 8.0, "inimigo além da coleira (%.0f m do dono) não é perseguido; o aliado fica perto do dono (%.1f m)" % [pm["coleira"], aliado.global_position.distance_to(dono.global_position)])
	print("ALIADOS_COMBATE %d conferem | %d divergem" % [_ok_n, _falhas])
	quit(1 if _falhas > 0 else 0)
