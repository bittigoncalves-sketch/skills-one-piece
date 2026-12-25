extends SceneTree
## Mecânicas únicas das logias (Goro Sobrecarga, Pika Ofuscar, Moku Sufocar): `MecanicaDaLogia.ao_ferir` e o gancho em `ataque_em_area`.
const MAPA := "user://test_mecanica_logia_mapa.json"
const SAVE := "user://test_mecanica_logia_progresso.json"
var falhas := 0
var passou := 0
var p: Node3D

class Alvo extends Node3D:
	var health := 100000.0
	var combate_direcional = null
	func _ready() -> void:
		add_to_group("alvo_de_golpe")
		var hb := Area3D.new()
		hb.name = "Hurtbox"
		hb.collision_layer = 0
		hb.collision_mask = 0
		add_child(hb)
		var cs := CollisionShape3D.new()
		var caixa := BoxShape3D.new()
		caixa.size = Vector3(2, 2, 2)
		cs.shape = caixa
		hb.add_child(cs)
	func take_damage(dano: float, _origem := Vector3.ZERO, _empurrao := Vector3.ZERO, _stun := 0.0) -> void:
		health -= dano

func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func conferir(nome: String, ok: bool) -> void:
	if ok: passou += 1
	else: falhas += 1
	print("%s %s" % ["OK" if ok else "FALHA", nome])

func novo_alvo(pos: Vector3) -> Alvo:
	var a := Alvo.new()
	current_scene.add_child(a)
	a.global_position = pos
	return a

func rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	var mapa := MapaArquivo.carregar("res://tools/dev_tests/fixtures/mapa_baseplate.json")
	MapaArquivo.salvar(MAPA, mapa.mapa)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	modo.set("mapa_forcado", MAPA)
	modo.set("progresso_forcado", SAVE)
	root.get_node("GameFlow").start_story()
	await quadros(120)
	p = get_first_node_in_group("player")
	p.set_meta("damage_immune", true)
	var M = load("res://src/combat/frutas_mine_piece/mecanica_logia.gd")
	var ZERO_FRUTA := ""
	# ------------------------------------------------ outra fruta: nada acontece
	p.current_fruit_id = ""
	var a0 := novo_alvo(Vector3(0, 1, -9))
	for i in 6:
		M.ao_ferir(p, a0, 10.0, a0.global_position)
	conferir("sem logia equipada o gancho é inerte", a0.health == 100000.0 and M.pilha(a0, M.GORO) == 0)
	a0.queue_free()
	# ------------------------------------------------ GORO
	p.current_fruit_id = M.GORO
	var alvo := novo_alvo(Vector3(0, 1, -9))
	var perto := novo_alvo(Vector3(2.5, 1, -9))
	var longe := novo_alvo(Vector3(12, 1, -9))
	for i in 3:
		M.ao_ferir(p, alvo, 10.0, alvo.global_position)
	conferir("Goro: 3 acertos empilham sem descarregar (pilha %d)" % M.pilha(alvo, M.GORO), M.pilha(alvo, M.GORO) == 3 and alvo.health == 100000.0)
	M.ao_ferir(p, alvo, 10.0, alvo.global_position)
	conferir("Goro: o 4º descarrega %.0f no alvo" % (100000.0 - alvo.health), is_equal_approx(100000.0 - alvo.health, M.GORO_DESCARGA) and M.pilha(alvo, M.GORO) == 0)
	conferir("Goro: o arco fere quem está perto (%.0f) e ignora quem está longe" % (100000.0 - perto.health),
		is_equal_approx(100000.0 - perto.health, M.GORO_DESCARGA * M.GORO_ARCO) and longe.health == 100000.0)
	var antes := alvo.health
	M.ao_ferir(p, alvo, 10.0, alvo.global_position)
	conferir("Goro: a descarga não empilha de novo (5º acerto só carrega)", alvo.health == antes and M.pilha(alvo, M.GORO) == 1)
	var ate_aqui := alvo.health
	for i in 6:
		M.ao_ferir(p, alvo, 10.0, alvo.global_position)
	conferir("Goro: dentro da recarga de %.1f s a pilha cheia espera, sem nova descarga" % M.GORO_RECARGA_S, alvo.health == ate_aqui and M.pilha(alvo, M.GORO) == M.GORO_PILHA - 1)
	var pilhas: Dictionary = alvo.get_meta(M.META)
	pilhas[M.GORO]["livre"] = 0
	alvo.set_meta(M.META, pilhas)
	M.ao_ferir(p, alvo, 10.0, alvo.global_position)
	conferir("Goro: passada a recarga, a pilha cheia descarrega (%.0f)" % (ate_aqui - alvo.health), is_equal_approx(ate_aqui - alvo.health, M.GORO_DESCARGA))
	pilhas = alvo.get_meta(M.META)
	pilhas[M.GORO]["t"] = Time.get_ticks_msec() - int((M.VALE_S + 1.0) * 1000.0)
	alvo.set_meta(M.META, pilhas)
	M.ao_ferir(p, alvo, 10.0, alvo.global_position)
	conferir("Goro: a pilha esquecida some depois de %.0f s sem acertar" % M.VALE_S, M.pilha(alvo, M.GORO) == 1)
	alvo.queue_free(); perto.queue_free(); longe.queue_free()
	# ------------------------------------------------ PIKA
	p.current_fruit_id = M.PIKA
	var a2 := novo_alvo(Vector3(0, 1, -9))
	M.ao_ferir(p, a2, 10.0, a2.global_position)
	conferir("Pika: o 1º acerto só marca (sem eco)", a2.health == 100000.0 and M.pilha(a2, M.PIKA) == 1)
	M.ao_ferir(p, a2, 10.0, a2.global_position)
	conferir("Pika: o 2º, com a marca viva, solta o eco de %.0f %% (%.2f)" % [M.PIKA_ECO * 100.0, 100000.0 - a2.health], is_equal_approx(100000.0 - a2.health, 10.0 * M.PIKA_ECO))
	var pil2: Dictionary = a2.get_meta(M.META)
	pil2[M.PIKA]["t"] = Time.get_ticks_msec() - int((M.PIKA_MARCA_S + 1.0) * 1000.0)
	a2.set_meta(M.META, pil2)
	var h := a2.health
	M.ao_ferir(p, a2, 10.0, a2.global_position)
	conferir("Pika: marca vencida não dá eco (só remarca)", a2.health == h)
	a2.queue_free()
	# ------------------------------------------------ MOKU
	p.current_fruit_id = M.MOKU
	var a3 := novo_alvo(Vector3(0, 1, -9))
	for i in 2:
		M.ao_ferir(p, a3, 10.0, a3.global_position)
	conferir("Moku: 2 acertos adensam a fumaça sem prender", not ImobilizacaoMinePiece.ativa(a3) and M.pilha(a3, M.MOKU) == 2)
	M.ao_ferir(p, a3, 10.0, a3.global_position)
	conferir("Moku: o 3º envolve e prende por %.1f s" % M.MOKU_PRESO_S, ImobilizacaoMinePiece.ativa(a3))
	await quadros(int(60.0 * (M.MOKU_PRESO_S + 0.6)))
	conferir("Moku: solta sozinho", not ImobilizacaoMinePiece.ativa(a3))
	for i in 3:
		M.ao_ferir(p, a3, 10.0, a3.global_position)
	conferir("Moku: dentro da recarga de %.0f s não prende de novo (sem prisão eterna)" % M.MOKU_RECARGA_S, not ImobilizacaoMinePiece.ativa(a3))
	a3.queue_free()
	# ------------------------------------------------ o gancho real: ataque_em_area com a fruta equipada
	p.current_fruit_id = M.GORO
	var B = load("res://src/combat/goro_mine_piece/mundo_mine_piece.gd")
	var a4 := novo_alvo(Vector3(0, 1, -3))
	var imun := {}
	var vida0 := a4.health
	for i in 4:
		B.ataque_em_area(p, p.global_position, a4.global_position, B.Ataque.new(1.0, 6.0, 0.0, false), i * 20, imun, 0.4, 0.3)
	var dano_total := vida0 - a4.health
	conferir("o gancho está em ataque_em_area: 4 golpes reais = 4 × dano + descarga (%.1f)" % dano_total, dano_total > 4.0 * 1.0 * 10.0 * 0.4 + M.GORO_DESCARGA - 0.5)
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	print("MECANICA_LOGIA %d passaram / %d falhas" % [passou, falhas])
	quit(1 if falhas else 0)
