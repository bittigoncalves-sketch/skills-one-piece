extends SceneTree
## Hie Hie nova no modo história (27/11/2026): Z convergente, X águia, C Ice Ball (bola no alto, fragmentos), V Ice Age (chão, ar, energia).
##   godot --headless --path . --script tools/dev_tests/test_hie_hie_jogo.gd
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
	ok(h != null and is_instance_valid(h), "a Hie nova é o módulo da fruta")
	var mapa: Dictionary = c.mapa_de_teclas()
	ok(mapa.get("Z", 0) == 21 and mapa.get("X", 0) == 22 and mapa.get("C", 0) == 24 and mapa.get("V", 0) == 25, "Z/X/C/V mapeadas direto")
	var est: Array = c.estado_das_tecnicas()
	ok(est.size() == 4 and est[2].nome == "Ice Ball" and est[0].nome == "Tridentes", "HUD: 4 técnicas, C chama Ice Ball")

	var frente: Vector3 = c.olhar()
	frente.y = 0.0
	frente = frente.normalized()
	var olhos: Vector3 = jogador.global_position + Vector3.UP * 1.6
	var cam: Camera3D = jogador._cam
	# Um ponto da linha que o retículo marca, à altura do peito (a câmera olha para baixo: um ponto longe demais ficaria debaixo do chão).
	var na_mira := func(_d: float) -> Vector3:
		var f: Vector3 = -cam.global_basis.z
		var d: float = (cam.global_position.y - 1.0) / maxf(-f.y, 0.05) if f.y < -0.05 else 12.0
		return cam.global_position + f * d

	# ------------------------------------------------ Z: 5 tridentes convergem no MESMO alvo
	var alvo_z := alvo_em(na_mira.call(22.0))
	await quadros(3)
	ok(tocar(h, "Z"), "Z dispara")
	var ts := filhos_de("HieTridente")
	ok(ts.size() == 5, "5 tridentes AO MESMO TEMPO (%d)" % ts.size())
	var convergem := 0
	var xs := []
	for t in ts:
		if dist_ponto_reta(alvo_z.global_position, t.global_position, t.direcao) < 0.7:
			convergem += 1
		xs.append(t.global_position)
	ok(convergem == 5, "os 5 miram o mesmo alvo (%d/5)" % convergem)
	var largura := 0.0
	for a in xs:
		for b in xs:
			largura = maxf(largura, a.distance_to(b))
	ok(largura > 2.0 * HieRegras.TRIDENTE_ESPACO, "saem lado a lado (largura %.2f m)" % largura)
	ok(not h.iniciar("Z"), "em recarga não dispara de novo")
	await quadros(90)
	ok(alvo_z.hits >= 1, "o alvo levou dano dos tridentes (%d acertos)" % alvo_z.hits)
	ok(alvo_z.has_meta("is_frozen") and alvo_z.get_meta("is_frozen"), "e foi CONGELADO")
	ok(filhos_de("HieTridente").is_empty(), "tridentes somem ao acertar")
	ok(alvo_z.maior_empurrao >= HieRegras.TRIDENTE_EMPURRAO, "os tridentes EMPURRAM o alvo (%.1f)" % alvo_z.maior_empurrao)

	# ------------------------------------------------ X: águia congela o chão e o alvo
	var antes_zonas := HieGelo.quantas()
	await limpar_alvos()
	var alvo_x := alvo_em(jogador.global_position + frente * 9.0 + Vector3.UP * 0.9)
	await quadros(3)
	ok(tocar(h, "X"), "X dispara")
	ok(filhos_de("HieAguia").size() == 1, "uma águia")
	await quadros(100)
	ok(HieGelo.quantas() > antes_zonas + 3, "a águia congelou o chão pelo caminho (%d zonas)" % (HieGelo.quantas() - antes_zonas))
	ok(alvo_x.has_meta("is_frozen") and alvo_x.get_meta("is_frozen"), "a águia congelou o que acertou")
	ok(alvo_x.maior_empurrao >= HieRegras.AGUIA_EMPURRAO, "a águia EMPURRA o que acerta (%.1f)" % alvo_x.maior_empurrao)
	await quadros(150)
	ok(filhos_de("HieAguia").is_empty(), "a águia termina o caminho")

	# ------------------------------------------------ C: Ice Ball
	await limpar_alvos()
	var alvo_c := alvo_em(na_mira.call(20.0))
	await quadros(3)
	var zonas_antes := HieGelo.quantas()
	var energia_antes: float = jogador.energy
	ok(h.iniciar("C"), "C: apertar começa a SEGURAR")
	ok(is_equal_approx(jogador.energy, energia_antes), "segurando ainda não cobra a energia")
	await quadros(5)
	var bola = filhos_de("HieBola")[0]
	ok(jogador.get_meta("custom_pose", "") == "hie_bola", "o jogador estica o braço para cima (pose)")
	var acima: float = bola.global_position.y - c.pe().y
	ok(acima >= 2.0, "a bola nasce EM CIMA da mão (%.2f m acima dos pés)" % acima)
	ok(bola.fase == 0, "carregando")
	var d_cedo: float = bola.diametro()
	await quadros(60)
	ok(is_instance_valid(bola) and bola.fase == 0 and bola.diametro() > d_cedo, "segurando: a bola CONTINUA no alto e crescendo (%.2f m)" % bola.diametro())
	ok(jogador.velocity.length() < 0.01, "segurando: o corpo está paralisado")
	var energia_segurando: float = jogador.energy
	ok(h.soltar("C"), "soltar dispara")
	ok(energia_segurando - jogador.energy >= HieRegras.CUSTO["C"] - 0.5, "e SÓ ao soltar cobra a energia (%.1f)" % (energia_segurando - jogador.energy))
	await quadros(3)
	ok(not is_instance_valid(bola) or bola.fase == 1, "disparada como projétil")
	var fragmentos := 0
	for i in 150:
		await physics_frame
		fragmentos = maxi(fragmentos, filhos_de("HieFragmento").size())
		if not is_instance_valid(bola):
			break
	ok(not is_instance_valid(bola), "a bola se despedaça ao atingir algo")
	ok(fragmentos >= HieRegras.BOLA_FRAGMENTOS - 1, "em fragmentos de gelo (%d)" % fragmentos)
	ok(HieGelo.quantas() > zonas_antes, "congelando o local")
	ok(alvo_c.hits >= 1 and alvo_c.has_meta("is_frozen") and alvo_c.get_meta("is_frozen"), "o alvo levou a bola e congelou")
	ok(alvo_c.maior_empurrao >= HieRegras.BOLA_EMPURRAO, "a Ice Ball EMPURRA em cheio (%.1f)" % alvo_c.maior_empurrao)
	await quadros(30)
	ok(jogador.get_meta("custom_pose", "") != "hie_bola", "o braço volta depois do disparo")
	await quadros(120)
	ok(filhos_de("HieFragmento").is_empty(), "os fragmentos somem sozinhos")

	# ------------------------------------------------ V: Ice Age
	HieGelo.limpar()
	jogador.energy = 2000.0
	await limpar_alvos()
	var no_chao := alvo_em(jogador.global_position + frente * 5.0 + Vector3.UP * 0.9)
	var longe := alvo_em(jogador.global_position + frente * (HieRegras.ERA_RAIO + 6.0) + Vector3.UP * 0.9)
	ok(tocar(h, "V"), "V dispara")
	await quadros(8)
	var era = filhos_de("HieEra")[0]
	ok(era.raio() > 1.0 and era.raio() < HieRegras.ERA_RAIO, "a onda de gelo cresce rápido (%.1f m)" % era.raio())
	await quadros(100)
	ok(is_equal_approx(era.raio(), HieRegras.ERA_RAIO), "chega a %.0f m" % HieRegras.ERA_RAIO)
	ok(HieGelo.congelado_em(jogador.global_position + frente * 5.0), "os blocos ao redor estão congelados")
	ok(no_chao.has_meta("is_frozen") and no_chao.get_meta("is_frozen"), "quem está no chão congelado, congela")
	ok(not (longe.has_meta("is_frozen") and longe.get_meta("is_frozen")), "quem está fora do raio não")
	ok(not (jogador.has_meta("is_frozen") and jogador.get_meta("is_frozen")), "o dono é imune")
	# no ar: gasto ×2 e deslocamento ×0,5 (o dono é imune à Ice Age; para o teste marcamos o jogador como se fosse outro)
	jogador.set_meta("hie_era_ate", HieGelo.agora() + 5.0)
	jogador.global_position += Vector3.UP * 6.0
	jogador.velocity = Vector3.ZERO
	await quadros(3)
	jogador.set_meta("hie_era_ate", HieGelo.agora() + 5.0)
	print("  (no ar? chão=%s meta=%s)" % [jogador.is_on_floor(), jogador.has_meta("hie_era_ate")])
	ok(not jogador.is_on_floor() and jogador._no_ar_gelado(), "jogador no ar dentro da Ice Age")
	var e0: float = jogador.energy
	jogador.gastar_energia(10.0)
	ok(is_equal_approx(e0 - jogador.energy, 10.0 * HieRegras.ERA_ENERGIA_NO_AR), "no ar o gasto de energia DOBRA (%.1f)" % (e0 - jogador.energy))
	jogador.remove_meta("hie_era_ate")
	e0 = jogador.energy
	jogador.gastar_energia(10.0)
	ok(is_equal_approx(e0 - jogador.energy, 10.0), "fora da Ice Age o gasto é normal")
	await quadros(60)
	ok(HieGelo.quantas() >= 1, "o gelo segue durante a Ice Age")

	# ------------------------------------------------ SEGURAR: o corpo fica paralisado, também no AR
	await limpar_alvos()
	HieGelo.limpar()
	jogador.remove_meta("hie_era_ate")
	await quadros(200)                                       # a Ice Age acaba e a recarga do X passa
	jogador.energy = 2000.0
	jogador.global_position += Vector3.UP * 8.0
	jogador.velocity = Vector3.ZERO
	await quadros(2)
	var y0: float = jogador.global_position.y
	ok(not jogador.is_on_floor(), "jogador no ar")
	var e_ar: float = jogador.energy
	ok(h.iniciar("X"), "no ar: apertar X começa a segurar")
	await quadros(40)
	ok(absf(jogador.global_position.y - y0) < 0.05, "segurando: o corpo NÃO cai (variou %.3f m)" % absf(jogador.global_position.y - y0))
	ok(c.paralisa_o_corpo() if c.has_method("paralisa_o_corpo") else h.paralisa(), "o controlador declara o corpo paralisado")
	ok(filhos_de("HieAguia").is_empty(), "e nada sai enquanto segura")
	ok(h.soltar("X"), "soltar dispara a águia")
	ok(filhos_de("HieAguia").size() == 1, "a águia sai ao soltar")
	await quadros(25)
	ok(jogador.global_position.y < y0 - 0.5, "solto, o jogador volta a cair (%.2f m)" % (y0 - jogador.global_position.y))
	# toque + tecla errada: não segura duas ao mesmo tempo
	await quadros(250)
	ok(h.iniciar("Z"), "Z segura")
	ok(not h.iniciar("C"), "enquanto segura uma, outra não começa")
	h.cancelar()
	ok(h.segurando == "", "cancelar solta a trava sem disparar")

	# ------------------------------------------------ V: textura de gelo no personagem e no cenário
	await quadros(200)
	var casa := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(3, 3, 3)
	casa.mesh = caixa
	casa.layers = 1 << 10                                      # camada do CENÁRIO (casas, árvores, pedras)
	current_scene.add_child(casa)
	casa.global_position = jogador.global_position + frente * 10.0
	var pessoa := MeshInstance3D.new()
	pessoa.mesh = caixa
	current_scene.add_child(pessoa)                             # fora da camada do cenário (um NPC/bicho): não pode congelar
	pessoa.global_position = jogador.global_position + frente * 8.0
	await quadros(3)
	jogador.energy = 2000.0
	c.iniciar_recarga(HieRegras.NUMERO["V"], 0.0)                # o teste só avança segundos: zera a recarga de 25 s
	ok(tocar(h, "V"), "V dispara de novo")
	await quadros(3)
	var era2 = filhos_de("HieEra")[0]
	ok(era2.pintados_no_cenario >= 1 and casa.material_overlay != null, "a casa (cenário) ganha o gelo na hora (%d modelos)" % era2.pintados_no_cenario)
	ok(pessoa.material_overlay == null, "o que não é cenário não ganha")
	var com_gelo := 0
	for mi in jogador._char_model.find_children("*", "MeshInstance3D", true, false):
		if (mi as MeshInstance3D).material_overlay != null:
			com_gelo += 1
	ok(com_gelo >= 1, "o personagem ganha a textura de gelo (%d malhas)" % com_gelo)
	era2._t = HieRegras.ERA_DURACAO                             # acaba a Ice Age
	await quadros(3)
	var ainda := 0
	for mi in jogador._char_model.find_children("*", "MeshInstance3D", true, false):
		if (mi as MeshInstance3D).material_overlay != null:
			ainda += 1
	ok(ainda == 0, "acabou a Ice Age: o personagem perde a textura de gelo")
	HieGelo.limpar()
	await quadros(5)
	ok(casa.material_overlay == null, "sem gelo no mundo, a casa degela")

	print("test_hie_hie_jogo: %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)
