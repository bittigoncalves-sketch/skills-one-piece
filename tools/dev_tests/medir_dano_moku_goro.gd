extends SceneTree
## Ciclo 15 (02/12/2026): DANO REAL por uso (1 alvo e grupo de 5) da Moku nova, Goro V e Gura (referência), no controlador da história.
## Imprime DANO|fruta|tecla|um|grupo|custo|max_energia.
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

var manter_energia := true

func quadros(n: int) -> void:
	for i in n:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true
			jogador.max_energy = 4000.0
			if manter_energia: jogador.energy = maxf(jogador.energy, 2000.0)
		await physics_frame
		await process_frame

func criar_alvo(p: Vector3) -> Alvo:
	var a := Alvo.new()
	current_scene.add_child(a)
	a.global_position = p
	return a

func limpar(lista: Array) -> void:
	for a in lista:
		if is_instance_valid(a): a.queue_free()

func equipar(modo, prog, id: String) -> Node:
	prog.fruta = id
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, id)
	await quadros(20)
	return jogador.get_node_or_null("FrutaMinePiece")

## Dispara `tecla` de `quem` com o alvo (ou grupo) onde a técnica naturalmente acerta; devolve o dano somado.
func medir(quem, tecla: String, pontos: Array, espera: int, goro := false) -> float:
	jogador.global_position = Vector3(0, 1, 0)
	jogador.velocity = Vector3.ZERO
	jogador.energy = 3000.0
	for n in [21, 22, 23, 24, 25]:
		quem.iniciar_recarga(n, 0.0)       # zera a recarga: cada disparo é medido sozinho
	await quadros(30)
	var alvos := []
	for p in pontos:
		alvos.append(criar_alvo(p))
	await quadros(3)
	quem.usar_tecla(tecla, true)
	await quadros(45)
	quem.usar_tecla(tecla, false)
	await quadros(espera)
	var soma := 0.0
	for a in alvos:
		soma += a.recebido
	limpar(alvos)
	await quadros(5)
	return soma

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://medir_dano_ciclo15.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador): jogador.capacidades.can_use_fruit = true)
	var prog = current_scene.get("progressao")
	jogador.global_position = Vector3(0, 1, 0)
	await quadros(5)
	var c = await equipar(modo, prog, "moku_moku")
	var dir: Vector3 = c.moku.direcao()
	var pl := Vector3(dir.x, 0, dir.z).normalized()
	var lado := pl.cross(Vector3.UP)
	var base := Vector3(0, 1, 0)
	var em := func(d: float, l := 0.0) -> Vector3: return base + pl * d + lado * l
	var grupo := func(centro: Vector3, r: float) -> Array:
		var g := [centro]
		for k in 4: g.append(centro + Vector3(cos(TAU * k / 4.0), 0, sin(TAU * k / 4.0)) * r)
		return g
	for f in ([] if OS.has_environment("SO_GORO") else [["moku_moku", MokuRegras], ["gura_gura", GuraRegras]]):
		c = await equipar(modo, prog, f[0])
		var R = f[1]
		var v_ponto := Vector3.ZERO
		for t: String in ["Z", "X", "C", "V"]:
			var esp := 400 if t == "V" else 120
			var um := []
			var gr := []
			if t == "V":
				var olho: Vector3 = jogador.global_position + Vector3.UP * 1.6
				var p: Vector3 = MokuRegras.mira_no_chao(olho, c.olhar(), jogador.global_position) if f[0] == "moku_moku" else em.call(6.0)      # Gura V: em volta de quem usa
				v_ponto = Vector3(p.x, 1.0, p.z)
				um = [v_ponto + Vector3(1.5, 0, 0)]
				gr = grupo.call(v_ponto, 3.0)
			else:
				um = [em.call(6.0)]
				gr = grupo.call(em.call(6.0), 1.6)
			var d1: float = await medir(c, t, um, esp)
			var d5: float = await medir(c, t, gr, esp)
			print("DANO|%s|%s|%.1f|%.1f|%.0f|%.0f" % [f[0], t, d1, d5, R.CUSTO[t], jogador.max_energy])
	# Goro V (área): aviso de 1 s + 5 s de raios
	var g = null
	prog.fruta = "goro_goro_mine_piece"
	modo.equipar_fruta(jogador, "goro_goro_mine_piece")
	await quadros(20)
	for filho in jogador.get_children():
		if filho.get_script() != null and filho.get_script().get_global_name() == "GoroGoroMinePiece":
			g = filho
	for t: String in ["Z", "X", "C"]:
		var num: int = {"Z": 21, "X": 22, "C": 23}[t]
		jogador.global_position = Vector3(0, 1, 0)
		jogador.energy = 3000.0
		g.recargas.clear()
		await quadros(int(8.0 * 60.0))
		var dirg: Vector3 = g.olhar() if g.has_method("olhar") else pl
		var plg := Vector3(dirg.x, 0, dirg.z).normalized()
		var alvo1 := criar_alvo(Vector3(0, 1, 0) + plg * 6.0)
		await quadros(3)
		g.usar_tecla(t, true)
		await quadros(30)
		g.usar_tecla(t, false)
		await quadros(240)
		print("DANO|goro|%s|%.1f|-|%.0f|%.0f" % [t, alvo1.recebido, g.energia_de(num), jogador.max_energy])
		alvo1.queue_free()
	jogador.global_position = Vector3(0, 1, 0)
	jogador.energy = 3000.0
	await quadros(10)
	g.usar_tecla("V", true)
	await quadros(2)
	g.usar_tecla("V", false)
	var centro: Vector3 = g.tempestade.global_position
	var um := [criar_alvo(centro + Vector3(1.5, 1, 0))]
	var gr := []
	for k in 5: gr.append(criar_alvo(centro + Vector3(cos(TAU * k / 5.0) * 4.0, 1, sin(TAU * k / 5.0) * 4.0)))
	await quadros(int((GoroTempestade.AVISO + GoroTempestade.DURACAO) * 60.0) + 30)
	var s5 := 0.0
	for a in gr: s5 += a.recebido
	print("DANO|goro|V|%.1f|%.1f|%.0f|%.0f" % [um[0].recebido, s5, float(g.energia_de(25)) if g.has_method("energia_de") else -1.0, jogador.max_energy])
	quit(0)
