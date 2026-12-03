extends SceneTree
## Hie Hie 28/11/2026: Z ×1,5, minicubos (X/C), V (dano, água andável, estalactites) e a restrição (gelo quebra com ataque; outra skill solta tudo).
##   godot --headless --path . --script tools/dev_tests/test_hie_v_gelo.gd
var total := 0
var falhas := 0
var jogador

class Alvo extends StaticBody3D:
	var health := 1000.0
	var hits := 0
	var maior_empurrao := 0.0
	func _ready() -> void:
		add_to_group(AlvosDeGolpe.GRUPO)
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape3D.new()
		var esfera := SphereShape3D.new()
		esfera.radius = 0.6
		col.shape = esfera
		add_child(col)
		var hb := Node3D.new()                     # inimigo de verdade tem Hurtbox: é a forma que `AlvosDeGolpe.distancia_ao_corpo` mede
		hb.name = "Hurtbox"
		add_child(hb)
		var forma := CollisionShape3D.new()
		forma.shape = esfera
		hb.add_child(forma)
	func take_damage(valor: float, _origem: Vector3, recebido: Vector3, _stun: float) -> void:
		hits += 1
		maior_empurrao = maxf(maior_empurrao, recebido.length())
		health -= valor

func _init() -> void:
	rodar.call_deferred()

func ok(valor: bool, texto: String) -> void:
	total += 1
	if not valor:
		falhas += 1
	print(("PASS " if valor else "FALHA ") + texto)

func quadros(n: int) -> void:
	for i in n:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true
			jogador.max_energy = 2000.0
		await physics_frame
		await process_frame

var alvos_criados: Array = []

## Toque rápido: aperta e solta (as técnicas agora são SEGURADAS até soltar).
func tocar(h, t: String) -> bool:
	if not h.iniciar(t):
		return false
	return h.soltar(t)

func alvo_em(pos: Vector3) -> Alvo:
	var a := Alvo.new()
	current_scene.add_child(a)
	a.global_position = pos
	alvos_criados.append(a)
	return a

## O corpo físico de um alvo novo só vale no quadro seguinte; e alvos velhos no caminho barrariam o disparo seguinte.
func limpar_alvos() -> void:
	for a in alvos_criados:
		if is_instance_valid(a):
			a.queue_free()
	alvos_criados.clear()
	await quadros(2)

## Filhos da cena pelo NOME da classe (citar `HieEra` etc. no código do teste compilaria o `Player.gd` antes dos autoloads).
func filhos_de(nome: String) -> Array:
	var s := []
	for n in current_scene.get_children():
		var sc: Script = n.get_script()
		if sc != null and sc.get_global_name() == nome:
			s.append(n)
	return s

func dist_ponto_reta(p: Vector3, origem: Vector3, dir: Vector3) -> float:
	var v := p - origem
	return (v - dir * v.dot(dir)).length()

class Mar extends Node3D:
	var nivel := 0.0
	var bases: Array = [{"posicao": Vector3(100000, 0, 100000), "tamanho": Vector3(1, 1, 1), "rotacao_graus": Vector3.ZERO}]

func preso(a) -> bool:
	return is_instance_valid(a) and bool(a.get_meta("is_frozen", false))

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://hie_nova_teste.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	var avancos = McEntidade.de(jogador).conquistas_do_jogador()
	for d in McConquistas.definicoes().values():
		if d != null:
			for criterio in d.criterios:
				avancos.award(d, criterio)
	var prog = current_scene.get("progressao")
	prog.fruta = "hie_hie"
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, "hie_hie")
	await quadros(15)
	var c = jogador.get_node("FrutaMinePiece")
	var h = c.hie
	jogador.max_energy = 2000.0
	jogador.energy = 2000.0
	jogador.set_meta("damage_immune", true)
	DanoDaHistoria.ligar_para(true)
	HieGelo.limpar()
	var frente: Vector3 = -jogador.global_basis.z
	frente.y = 0.0
	frente = frente.normalized()

	# ---- Z: tamanho ×1,5
	ok(is_equal_approx(HieRegras.TRIDENTE_ESCALA, 1.5), "tridente ×1,5")
	await limpar_alvos()
	ok(tocar(h, "Z"), "Z dispara")
	await quadros(2)
	var tri = filhos_de("HieTridente")
	ok(tri.size() == 5 and is_equal_approx(tri[0].RAIO, 0.45 * 1.5), "5 tridentes, raio de acerto ×1,5")
	ok(is_equal_approx(tri[0].get_child(0).scale.x, 1.15 * 1.5), "modelo do tridente ×1,5")
	await quadros(200)

	# ---- X: minicubos saem do jogador na partida
	var antes := filhos_de("HieFragmento").size()
	jogador.energy = 2000.0
	c.iniciar_recarga(HieRegras.NUMERO["X"], 0.0)
	ok(tocar(h, "X"), "X dispara")
	await quadros(1)
	ok(filhos_de("HieFragmento").size() - antes >= HieRegras.AGUIA_CUBOS_NA_PARTIDA, "a águia parte com minicubos do jogador")
	await quadros(200)

	# ---- C: minicubos enquanto segura a bola
	jogador.energy = 2000.0
	c.iniciar_recarga(HieRegras.NUMERO["C"], 0.0)
	var f0 := filhos_de("HieFragmento").size()
	ok(h.iniciar("C"), "C: começa a segurar")
	await quadros(40)
	ok(filhos_de("HieFragmento").size() - f0 >= 3, "a bola solta minicubos ao redor enquanto é segurada (%d)" % (filhos_de("HieFragmento").size() - f0))
	h.cancelar()
	await quadros(100)

	# ---- V: dano, água andável, estalactites
	var mar := Mar.new()
	mar.nivel = jogador.global_position.y - 1.0
	current_scene.add_child(mar)
	AguaDoMundo.registrar({"pecas": []}, mar)
	HieGelo.limpar()
	await limpar_alvos()
	jogador.energy = 2000.0
	c.iniciar_recarga(HieRegras.NUMERO["V"], 0.0)
	var vitima := alvo_em(jogador.global_position + frente * 5.0 + Vector3.UP * 0.9)
	await quadros(2)
	ok(tocar(h, "V"), "V dispara")
	ok(h.paralisa() and jogador.get_meta("custom_pose", "") == "hie_soco", "V: pose de soco no chão e corpo PARADO enquanto cresce")
	await quadros(10)
	ok(h.paralisa() and jogador.velocity.length() < 0.01, "ainda crescendo: o jogador não se move")
	await quadros(60)
	ok(not h.paralisa() and jogador.get_meta("custom_pose", "") != "hie_soco", "a onda terminou de crescer: solta o jogador e a pose")
	var era = filhos_de("HieEra")[0]
	ok(vitima.health < 1000.0, "a Ice Age FERE (vida %.0f)" % vitima.health)
	ok(era.placas.size() > 20, "a água virou placas de gelo (%d)" % era.placas.size())
	var topo: float = era.placas[0].global_position.y + HieRegras.AGUA_ESPESSURA * 0.5
	ok(is_equal_approx(topo, mar.nivel + HieRegras.AGUA_TOPO_ACIMA), "o topo da placa fica logo acima da água")
	ok(era.placas[0].collision_layer == 1, "a placa é sólida (andar em cima)")
	ok(era.espetos.size() >= 5, "estalactites no chão congelado (%d)" % era.espetos.size())
	ok(HieAguaGelo.quantas() == era.placas.size(), "placas registradas")

	# ---- restrição 1: ataque quebra o gelo que prende
	await quadros(30)
	ok(preso(vitima), "o inimigo no chão congelado está preso")
	CombatResolver.aplicar(vitima, 10.0, 0, 0.0, jogador.global_position, Vector3.ZERO, 0.0, 0.0, false, null, jogador)
	ok(not preso(vitima), "um ataque QUEBRA o gelo que prende o inimigo")
	await quadros(30)
	ok(not preso(vitima), "e a zona não o prende de novo na hora (imunidade)")
	# ataque também quebra a placa de gelo da água perto do golpe
	var n0 := HieAguaGelo.quantas()
	var p0: Vector3 = era.placas[0].global_position
	HieAguaGelo.golpe_perto(p0)
	await quadros(2)
	ok(HieAguaGelo.quantas() < n0, "golpe perto quebra a placa de gelo da água")

	# ---- restrição 2: outra skill solta o gelo e acaba a Ice Age
	await quadros(300)
	var presa := alvo_em(jogador.global_position + frente * 6.0 + Vector3.UP * 0.9)
	await quadros(40)
	ok(preso(presa) and not era.cancelada, "outro alvo preso, Ice Age ativa")
	load("res://src/combat/poder/poder_da_fruta.gd").ativacao(jogador, "kira_kira", 100.0)
	ok(era.cancelada and not preso(presa), "usar OUTRA fruta cancela a Ice Age e solta o preso")
	jogador.energy = 2000.0
	await quadros(250)
	ok(HieAguaGelo.quantas() == 0, "as placas derretem depois do cancelamento")
	# Z da própria Hie também cancela
	c.iniciar_recarga(HieRegras.NUMERO["V"], 0.0)
	c.iniciar_recarga(HieRegras.NUMERO["Z"], 0.0)
	ok(tocar(h, "V"), "V de novo")
	await quadros(20)
	var era3 = filhos_de("HieEra").back()
	ok(not era3.cancelada, "nova Ice Age ativa")
	ok(tocar(h, "Z"), "Z dispara")
	ok(era3.cancelada, "usar o Z da própria Hie cancela a Ice Age")
	await quadros(250)
	print("test_hie_v_gelo: %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)
