extends SceneTree
## Goro Goro V = Mamaragan em área mirada (02/12/2026): aviso sem dano, raios no círculo, teto por alvo, quem está fora não apanha; Z/X/C intactos.
var jogador
var falhas := 0
var total := 0

class Alvo extends CharacterBody3D:
	var health := 1000.0
	var hits := 0
	var recebido := 0.0
	func _ready() -> void:
		add_to_group(AlvosDeGolpe.GRUPO)
		var hb := Node3D.new()
		hb.name = "Hurtbox"
		add_child(hb)
		var c := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.4
		cap.height = 1.7
		c.shape = cap
		hb.add_child(c)
	func take_damage(valor: float, _origem: Vector3, _empurrao: Vector3, _stun: float) -> void:
		hits += 1
		recebido += valor
		health -= valor

func _init() -> void:
	rodar.call_deferred()

func conferir(condicao: bool, mensagem: String) -> void:
	total += 1
	if not condicao:
		falhas += 1
	print(("PASS " if condicao else "FALHA ") + mensagem)

func quadros(n: int) -> void:
	for i in n:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true
			jogador.max_energy = 4000.0
			jogador.energy = maxf(jogador.energy, 2000.0)
		await physics_frame
		await process_frame

func criar_alvo(p: Vector3) -> Alvo:
	var a := Alvo.new()
	current_scene.add_child(a)
	a.global_position = p
	return a

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://goro_v_area_teste.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	if not is_instance_valid(jogador):
		printerr("Jogador não carregou")
		quit(1)
		return
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador): jogador.capacidades.can_use_fruit = true)
	var prog = current_scene.get("progressao")
	prog.fruta = "goro_goro_mine_piece"
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, "goro_goro_mine_piece")
	await quadros(15)
	var g = null
	for filho in jogador.get_children():
		if filho.get_script() != null and filho.get_script().get_global_name() == "GoroGoroMinePiece":
			g = filho
	conferir(g != null, "Goro equipada")
	if g == null:
		quit(1)
		return
	conferir(g.numeros_validos().slice(0, 4) == [21, 22, 23, 25], "Z/X/C seguem Vari/El Thor/Sango; V = 25")
	jogador.energy = 3000.0
	g.usar_tecla("V", true)
	await quadros(2)
	g.usar_tecla("V", false)
	var t = g.tempestade
	conferir(is_instance_valid(t), "V abre a tempestade em área (sem sessão canalizada)")
	conferir(g.sessao_de(25) == null, "nenhuma sessão do Mamaragan antigo")
	if not is_instance_valid(t):
		quit(1)
		return
	var centro: Vector3 = t.global_position
	var d := Vector3(centro.x - jogador.global_position.x, 0.0, centro.z - jogador.global_position.z).length()
	conferir(d >= GoroTempestade.MIRA_MIN - 0.2 and d <= GoroTempestade.MIRA_MAX + 0.2, "cai no ponto mirado (%.1f m)" % d)
	var dentro := criar_alvo(centro + Vector3(2.0, 1.0, 0.0))
	var fora := criar_alvo(centro + Vector3(GoroTempestade.RAIO + 6.0, 1.0, 0.0))
	await quadros(int(GoroTempestade.AVISO * 60.0 * 0.6))
	conferir(t.raios == 0 and dentro.hits == 0, "durante o aviso não cai raio nem há dano")
	conferir(g.recarga_da_tecnica(25) > 0.0 if g.has_method("recarga_da_tecnica") else float(g.recargas.get(25, 0.0)) > 0.0, "V entra em recarga")
	await quadros(int((GoroTempestade.AVISO + GoroTempestade.DURACAO) * 60.0) + 20)
	conferir(t == null or not is_instance_valid(t) or t.raios >= 15, "caíram vários raios")
	# Teto do V (300) + no máximo 3 descargas da Sobrecarga (recarga de 2,5 s por alvo em 5 s de tempestade).
	var descarga_max := 3.0 * MecanicaDaLogia.GORO_DESCARGA
	conferir(dentro.hits > 0 and dentro.recebido <= GoroTempestade.TETO + descarga_max + 0.01, "quem está no círculo apanha, dentro do teto + descargas (%d golpes, %.0f)" % [dentro.hits, dentro.recebido])
	conferir(dentro.recebido > GoroTempestade.TETO + 0.01, "os raios carregam a Sobrecarga e ela DESCARREGA no alvo (%.0f > teto %.0f)" % [dentro.recebido, GoroTempestade.TETO])
	conferir(fora.hits == 0, "quem está fora não apanha")
	await quadros(80)
	conferir(not is_instance_valid(t), "a tempestade termina")
	print("RESULTADO %d/%d" % [total - falhas, total])
	quit(1 if falhas > 0 else 0)
