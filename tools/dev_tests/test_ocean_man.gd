extends SceneTree
## OCEAN MAN (Stand): compra/equipa, o Stand flutua atrás, Clique/Z/X/C/V/F/G ferem e pedem paralisia na janela, o visual nasce e some,
## a Marca da Maré, a tecla G de verdade e a troca de fruta limpando tudo. Save isolado.
##   tools/dev_tests/godot_seguro.sh -s res://tools/dev_tests/test_ocean_man.gd
const PROGRESSO := "user://test_ocean_man.json"
const DISTANCIA := {"M1": 2.0, "Z": 4.0, "X": 4.0, "C": 3.0, "V": 4.0, "F": 2.5, "G": 5.0}
## Som de cada momento da técnica (quadros do `clipes.json`/README, 30 q/s). O 4º campo = o som sai do corpo do alvo.
const SONS := {
	"M1": [[12, "punho", true], [15, "punho", true], [18, "punho", true], [21, "punho", true], [24, "punho", true], [27, "punho", true], [30, "punho", true], [33, "punho", true], [36, "punho", true], [39, "punho", true], [48, "punho_pesado", true]],
	"Z": [[8.5, "corrente", false], [14.5, "ancora", true], [17, "puxao", false], [31, "punho", true], [34, "punho", true], [37, "punho", true], [40, "punho", true], [43, "punho", true], [46, "punho", true], [49, "punho", true], [52, "punho", true], [55, "punho", true], [58, "punho", true], [61, "punho_ar", false], [67, "punho_pesado", true]],
	"X": [[14.7, "canhao", false], [22, "jato", true], [22.7, "canhao", false], [30, "jato", true], [30.7, "canhao", false], [38, "jato", true]],
	"C": [[4, "succao", false], [14, "tp_soco_1", true], [16, "tp_soco_3", true], [18, "tp_soco_2", true], [20, "tp_soco_1", true], [22, "tp_soco_3", true], [24, "tp_soco_2", true], [26, "tp_soco_1", true], [28, "tp_soco_3", true], [30, "tp_soco_2", true], [32, "tp_soco_1", true], [34, "tp_soco_3", true], [36, "tp_soco_2", true], [38, "tp_soco_1", true], [40, "tp_soco_3", true], [42, "tp_soco_2", true], [44, "tp_soco_1", true], [46, "tp_soco_3", true], [48, "tp_soco_2", true], [50, "tp_soco_1", true], [52, "tp_soco_3", true], [54, "tp_soco_2", true], [56, "tp_soco_1", true], [58, "tp_soco_3", true], [60, "tp_soco_2", true], [72, "tp_soco_final", true]],
	"V": [[4, "redemoinho", false], [24, "succao", false], [47, "pulso", false], [76, "pulso", false], [108, "punho_gigante", false], [118, "expulsao", false]],
	"F": [[7, "travessia", false], [14, "corte_dagua", false]],
	"G": [[7, "onda", false], [123, "quebra", false]],
}
const PASTA_DOS_SONS := "res://assets/audio/frutas_codex/ocean_man/"
var falhas := 0
var total := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(c: bool, m: String) -> void:
	total += 1
	if not c:
		falhas += 1
		print("  FALHA ", m)

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func golpes_vivos() -> int:
	return get_nodes_in_group("golpe_de_akuma").size()

func vozes() -> Array:
	return get_nodes_in_group("voz_ocean_man").filter(func(v): return not v.is_queued_for_deletion())

## Anota os tocadores que nasceram desde a última chamada: [quadro do golpe, som, onde, tocando].
func ouvir(golpe: Node, vistos: Dictionary, lista: Array) -> void:
	for v in vozes():
		if not vistos.has(v.get_instance_id()):
			vistos[v.get_instance_id()] = true
			lista.append([golpe.t * 30.0, v.stream.resource_path.get_file().get_basename(), v.global_position, v.playing])

## {pico (0..1), ataque (quadros até metade do pico)} lidos do WAV de origem (mono, 16 bit, 48 kHz).
func medir_wav(som: String) -> Dictionary:
	var b := FileAccess.get_file_as_bytes(PASTA_DOS_SONS + som + ".wav")
	if b.size() < 46:
		return {"pico": 0.0, "ataque": 999.0}
	var maior := 0
	for i in range(44, b.size() - 1, 2):
		maior = maxi(maior, absi(b.decode_s16(i)))
	for i in range(44, b.size() - 1, 2):
		if absi(b.decode_s16(i)) * 2 >= maior:
			return {"pico": maior / 32768.0, "ataque": (i - 44) / 2.0 / 48000.0 * 30.0}
	return {"pico": 0.0, "ataque": 999.0}

func conferir_sons(tecla: String, ouvidos: Array, danos: Array, alvo_z: Array) -> void:
	var falta := []
	var fora := []
	for e in SONS[tecla]:
		var achou: Array = ouvidos.filter(func(o): return o[1] == e[1] and absf(o[0] - e[0]) <= 1.0)
		if achou.size() != 1 or not achou[0][3]:
			falta.append("%s@%d" % [e[1], e[0]])
		elif e[2] and (absf(achou[0][2].x) > 1.0 or achou[0][2].z < alvo_z[0] - 1.0 or achou[0][2].z > alvo_z[1] + 1.0):
			fora.append("%s@%d em %s" % [e[1], e[0], achou[0][2]])
	print("   sons: ", ouvidos.map(func(o): return "%s@%.1f" % [o[1], o[0]]), " danos em ", danos.map(func(d): return snappedf(d, 0.1)))
	ok(falta.is_empty(), "%s: cada momento toca o som certo no quadro certo (faltou %s)" % [tecla, falta])
	ok(fora.is_empty(), "%s: o som do contato sai do alvo (%s)" % [tecla, fora])
	var mudos := danos.filter(func(d): return not ouvidos.any(func(o): return o[0] <= d + 0.6 and absf(o[0] + medir_wav(o[1]).ataque - d) <= 2.0))
	ok(mudos.is_empty() and not danos.is_empty(), "%s: todo acerto (%d) tem um som cujo ataque cai a até 2 quadros (mudos: %s)" % [tecla, danos.size(), mudos])

## Cancelar cala na hora; clique repetido não empilha vozes; nenhum arquivo estoura.
func _sons_que_param(j: Node3D, c: Node, nativa: Node, boneco: Node3D) -> void:
	await quadros(120)
	boneco.global_position = Vector3(0, j.global_position.y, -30)
	j.energy = 500.0
	c._recargas.clear()
	ok(nativa.iniciar("V"), "começa o V a cancelar")
	await quadros(60)
	ok(vozes().size() > 0, "V no meio: soando (%d)" % vozes().size())
	c.cancelar()
	await quadros(2)
	ok(vozes().is_empty() and golpes_vivos() == 0, "V cancelado: nada continua tocando (%d)" % vozes().size())
	await quadros(30)
	var pico := 0
	var cliques := 0
	var fracos := []
	for i in 480:                                   # 8 s com o clique martelado
		c._recargas.clear()
		cliques += int(nativa.iniciar("M1"))
		await physics_frame
		pico = maxi(pico, vozes().size())
		for v in vozes():
			if v.stream.resource_path.get_file() == "punho.wav" and not fracos.has(v.volume_db):
				fracos.append(v.volume_db)
	ok(cliques >= 3 and pico > 0 and pico <= 8, "clique repetido: %d rajadas, no máximo %d vozes" % [cliques, pico])
	ok(fracos.size() == 1 and fracos[0] <= -9.0, "soco no vazio soa mais fraco (%s dB)" % [fracos])
	var g = j.get_meta("ocean_golpe") if j.has_meta("ocean_golpe") else null
	ok(g != null and g.get("sons") != null, "rajada em cena para o teto de vozes")
	if g != null and g.get("sons") != null:
		for i in 30:
			g.sons.tocar("punho", -20.0, 1.0, "corpo")
		ok(vozes().size() == 8, "teto de 8 vozes por jogador, mesmo com 30 pedidos (%d)" % vozes().size())
	await quadros(180)
	ok(vozes().is_empty(), "parou de clicar: silêncio (%d)" % vozes().size())
	var ruins := []
	var arquivos := {}
	for t in SONS:
		for e in SONS[t]:
			arquivos[e[1]] = true
	for som in arquivos.keys() + ["punho_ar", "ancora_chao"]:
		var m := medir_wav(som)
		if m.pico < 0.5 or m.pico > 0.70 or m.ataque > (5.0 if som in ["punho_ar", "travessia"] else 2.0):
			ruins.append([som, m])
	ok(ruins.is_empty(), "arquivos: pico entre -6 e -3,1 dBFS e ataque em até 2 quadros (menos os sopros) %s" % [ruins])

## Pedidos do dono em 23/12/2026: X mira quem está mais perto da mira; Z reta e no dobro da velocidade; C com fitas; V prende todos, até quem chega depois.
func _pedidos_de_23_12(j: Node3D, c: Node, nativa: Node, boneco: Node3D) -> void:
	var outro = load("res://src/combat/direcional/boneco_de_duelo.gd").new()
	outro.vida_maxima = 100000.0
	outro.position = Vector3(30, 0.8, 0)
	current_scene.add_child(outro)
	await quadros(150)
	var y: float = j.global_position.y
	var preparar := func(p1: Vector3, p2: Vector3) -> void:
		j.energy = 500.0
		c._recargas.clear()
		j.global_position = Vector3(0, y, 0)
		j.velocity = Vector3.ZERO
		j.set("_yaw", 0.0)
		j.set("_pitch", 0.0)
		for par in [[boneco, p1], [outro, p2]]:
			par[0].global_position = par[1] + Vector3.UP * y
			par[0].velocity = Vector3.ZERO
			par[0].remove_meta("ocean_marca_ate")
			ReacaoDeGolpe.limpar(par[0])
			PresoNoCombo.liberar(par[0])
	# X: o do lado está mais PERTO do corpo, o do fundo está mais perto da MIRA
	preparar.call(Vector3(1.0, 0, -10), Vector3(-3.0, 0, -3.5))
	await quadros(8)
	var v1: float = boneco.health
	var v2: float = outro.health
	ok(nativa.iniciar("X"), "X com dois inimigos: começa")
	nativa.soltar("X")          # toque curto: X e C presos repetem (canal, 23/12/2026)
	await quadros(3)
	var g: Node = j.get_meta("ocean_golpe")
	var pior := 0.0
	var medidos := 0
	while is_instance_valid(g) and golpes_vivos() > 0:
		if g.t * 30.0 > 8.0 and g.t * 30.0 < 14.0:
			for n: Node3D in g.palco._efeitos:
				if str(n.name).begins_with("Canhão") and n.visible and n.scale.x > 0.5:
					var boca := (n.global_basis * Vector3(0, 0, 1)).normalized()          # a boca do modelo aponta para +Z do GLB
					pior = maxf(pior, rad_to_deg(boca.angle_to(AlvosDeGolpe.centro(boneco) - n.global_position)))
					medidos += 1
		await physics_frame
	print("X: canhões medidos=", medidos, " maior desvio=", snappedf(pior, 0.1), "° dano fundo=", v1 - boneco.health, " lado=", v2 - outro.health)
	ok(medidos > 0 and pior < 6.0, "X: os canhões apontam para o alvo da mira (%.1f°)" % pior)
	ok(v1 - boneco.health > 0.0 and is_equal_approx(v2, outro.health), "X: acerta o mais perto da mira, não o mais perto do corpo")
	# Z: sem ninguém, reta para a frente
	preparar.call(Vector3(0, 0, 40), Vector3(30, 0, 0))
	await quadros(20)
	ok(nativa.iniciar("Z"), "Z livre: começa")
	await quadros(3)
	g = j.get_meta("ocean_golpe")
	var longe := 0.0
	var torto := 0.0
	var baixo := 9.0
	var volta := 0.0
	while is_instance_valid(g) and golpes_vivos() > 0:
		for n: Node3D in g.palco._efeitos:
			if str(n.name).begins_with("Âncora Fantasma") and n.visible and g.t * 30.0 > 9.0 and g.t * 30.0 < 17.0:
				if -n.global_position.z > longe:
					longe = -n.global_position.z
					volta = g.t
					torto = absf(n.global_position.x)          # no ponto mais longe: ela sai da mão do Stand, à esquerda, e fecha na linha da mira
				baixo = minf(baixo, n.global_position.y - (y - 0.96))
		await physics_frame
	print("Z livre: foi a ", snappedf(longe, 0.01), " m em ", snappedf(volta, 0.01), " s; desvio lateral ", snappedf(torto, 0.01), " altura mínima ", snappedf(baixo, 0.01))
	ok(longe > 13.0 and torto < 0.4 and baixo > 0.5 and volta < 0.6, "Z: a âncora vai reta para a frente, sem cair no chão")
	# Z: mira automática, no dobro da distância, num alvo fora do centro da mira
	preparar.call(Vector3(4, 0, -14), Vector3(30, 0, 0))
	await quadros(8)
	v1 = boneco.health
	ok(nativa.iniciar("Z"), "Z a 14,6 m: começa")
	await quadros(65)
	var trouxe: float = Vector2(boneco.global_position.x, boneco.global_position.z).length()
	await quadros(140)
	print("Z longe: trouxe a ", snappedf(trouxe, 0.1), " m; dano ", v1 - boneco.health, "; terminou a ", snappedf(Vector2(boneco.global_position.x, boneco.global_position.z).length(), 0.1), " m")
	ok(trouxe < 3.0 and v1 - boneco.health > 100.0, "Z: pega sozinho quem está a 14,6 m e surra")
	ok(Vector2(boneco.global_position.x, boneco.global_position.z).length() > 5.5, "Z: knockback no último soco")
	# C: fitas acesas nos socos e 25 danos
	preparar.call(Vector3(0, 0, -5), Vector3(30, 0, 0))
	await quadros(8)
	v1 = boneco.health
	ok(nativa.iniciar("C"), "C a 5 m: começa")
	nativa.soltar("C")          # toque curto: X e C presos repetem (canal, 23/12/2026)
	await quadros(3)
	g = j.get_meta("ocean_golpe")
	var fitas := 0
	var batidas := 0
	var vida: float = boneco.health
	while is_instance_valid(g) and golpes_vivos() > 0:
		fitas = maxi(fitas, g.fitas.acesas)
		if boneco.health < vida - 0.01:
			batidas += 1
		vida = boneco.health
		await physics_frame
	print("C: fitas=", fitas, " batidas=", batidas, " dano=", v1 - boneco.health)
	ok(fitas >= 6 and batidas == 25, "C: 24 socos + o final, com fitas (%d fitas, %d batidas)" % [fitas, batidas])
	# V: um na borda desde o começo, outro que entra no meio; nenhum fica livre
	preparar.call(Vector3(0, 0, -12), Vector3(30, 0, 0))
	await quadros(8)
	ok(nativa.iniciar("V"), "V: começa")
	await quadros(3)
	g = j.get_meta("ocean_golpe")
	var centro: Vector3 = g._centro
	boneco.global_position = centro + Vector3(6.0, boneco.global_position.y, 0)
	ok(centro.distance_to(nativa._pes()) < 0.1, "V: abre em volta de quem usa")
	var vida_j: float = j.health
	var girou := 0.0
	var angulo := 0.0
	var livre1 := 0
	var livre2 := 0
	var solto := 0
	var entrou := -1.0
	while is_instance_valid(g) and golpes_vivos() > 0:
		var q: float = g.t * 30.0
		if q > 70.0 and entrou < 0.0:
			entrou = q
			outro.global_position = centro + Vector3(-5.5, outro.global_position.y, 0)
		if q > 40.0 and q < 85.0:
			var rel: Vector3 = (boneco.global_position - centro) * Vector3(1, 0, 1)
			var agora := atan2(-rel.z, rel.x)
			if angulo != 0.0:
				girou += wrapf(agora - angulo, -PI, PI)
			angulo = agora
		if q > 58.0 and q < 60.0:
			j.take_damage(20.0, boneco.global_position)
		if q > 27.0 and q < 121.0:
			livre1 += int(not ReacaoDeGolpe.paralisado(boneco))
			if q > 50.0 and q < 114.0:
				solto += int(not PresoNoCombo.preso(boneco))
		if entrou > 0.0 and q > entrou + 4.0 and q < 121.0:
			livre2 += int(not ReacaoDeGolpe.paralisado(outro))
		await physics_frame
	print("V: a corrente girou o alvo ", snappedf(rad_to_deg(girou), 1.0), "° em 1,5 s; vida ", vida_j, " -> ", j.health)
	ok(girou > PI * 0.8, "V: o inimigo anda com a corrente (%.0f°)" % rad_to_deg(girou))
	ok(j.health >= vida_j and not YamiImunidade.ativa(j), "V: imune durante, e só durante")
	ok(livre1 == 0 and solto == 0, "V: quem está dentro fica paralisado e imóvel a janela toda (%d livres, %d soltos)" % [livre1, solto])
	ok(livre2 == 0 and entrou > 0.0, "V: quem entra no meio também paralisa (%d quadros livres)" % livre2)
	await quadros(10)
	ok(not PresoNoCombo.preso(boneco) and not PresoNoCombo.preso(outro), "V: ninguém sobra preso")
	preparar.call(Vector3(0, 0, -6), Vector3(30, 0, 0))
	await quadros(8)
	ok(nativa.iniciar("V"), "V a cancelar: começa")
	await quadros(110)
	var estava: bool = PresoNoCombo.preso(boneco)
	c.cancelar()
	await quadros(2)
	ok(estava and not PresoNoCombo.preso(boneco) and not YamiImunidade.ativa(j), "V cancelado solta quem prendeu e tira a imunidade")
	outro.queue_free()

func segurar(k: Key, sim: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = k
	ev.physical_keycode = k
	ev.pressed = sim
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

## Segundo pedido de 23/12/2026: o clique segue a mira, o F voa e o G é pilotado com o corpo em cima da prancha.
func _pilotadas(j: Node3D, c: Node, nativa: Node, boneco: Node3D) -> void:
	await quadros(150)
	var piso := StaticBody3D.new()          # mar de cimento longe do mapa: a onda anda mais de 100 m
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	(forma.shape as BoxShape3D).size = Vector3(900, 2, 900)
	piso.add_child(forma)
	current_scene.add_child(piso)
	piso.global_position = Vector3(3000, 49, 3000)
	var topo := 50.0
	var pe_do_corpo: float = j.global_position.y - nativa._pes().y
	var por := func(onde: Vector3) -> void:
		j.energy = 500.0
		c._recargas.clear()
		j.global_position = Vector3(3000, topo + pe_do_corpo, 3000)
		j.velocity = Vector3.ZERO
		j.set("_yaw", 0.0)
		j.set("_pitch", j.PITCH_DE_DESCANSO)
		ReacaoDeGolpe.limpar(boneco)
		PresoNoCombo.liberar(boneco)
		boneco.remove_meta("ocean_marca_ate")
		boneco.velocity = Vector3.ZERO
		boneco.global_position = Vector3(3000, topo + pe_do_corpo, 3000) + onde
	# ---- clique: começa olhando para -Z e vira 90° para +X no meio
	por.call(Vector3(2.4, 0, 0))
	await quadros(10)
	var vida: float = boneco.health
	ok(nativa.iniciar("M1"), "clique que vira: começa")
	await quadros(30)
	ok(is_equal_approx(boneco.health, vida), "clique: quem está ao lado não apanha enquanto a mira é para a frente")
	j.set("_yaw", -PI * 0.5)
	await quadros(12)
	var g: Node = j.get_meta("ocean_golpe")
	var frente_do_stand: Vector3 = g.palco.global_basis.z.normalized()
	ok(g.dir.dot(Vector3.RIGHT) > 0.97 and frente_do_stand.dot(Vector3.RIGHT) > 0.97, "clique: o Stand vira com a mira no meio da rajada (%.2f)" % frente_do_stand.dot(Vector3.RIGHT))
	await quadros(100)
	ok(vida - boneco.health > 20.0, "clique: os socos seguintes acertam para onde virou (%.0f)" % (vida - boneco.health))
	ok(not j.has_meta("frente_forcada"), "clique: devolve o corpo")
	# ---- F: voa, atravessa, sobe, pousa
	por.call(Vector3(0, 3.0, -14))
	boneco.set_physics_process(false)
	boneco.set_meta("ocean_marca_ate", Time.get_ticks_msec() + 9000)
	await quadros(6)
	vida = boneco.health
	ok(nativa.iniciar("F"), "F: começa")
	segurar(KEY_W, true)
	var maior := 0.0
	var aneis := 0
	var perto := 9.0
	var parou := false
	for i in 150:
		await physics_frame
		g = j.get_meta("ocean_golpe")
		maior = maxf(maior, Vector2(j.velocity.x, j.velocity.z).length())
		aneis = maxi(aneis, g.corrente.aneis())
		perto = minf(perto, 9.0 if g.q < 25.0 else (g.palco.stand.global_position - j.global_position).length())
		parou = parou or ReacaoDeGolpe.paralisado(boneco)
	var foi: float = 3000.0 - j.global_position.z
	print("F: foi ", snappedf(foi, 0.1), " m em 2,5 s; altura ", snappedf(nativa._pes().y - topo, 0.1), " vel ", snappedf(maior, 0.1), " anéis ", aneis, " dano ", vida - boneco.health, " stand a ", snappedf(perto, 0.01))
	ok(foi > 18.0 and nativa._pes().y - topo > 0.8, "F: sai voando para a frente e para cima")
	ok(aneis > 12 and perto < 2.5, "F: corrente d'água e Stand junto")
	var ps: Array[Vector3] = g.corrente.pontos()
	var torta := 0.0
	for i in range(1, ps.size()):
		torta = maxf(torta, rad_to_deg((ps[i] - ps[i - 1]).angle_to(Vector3.DOWN)))
	var de_lado := 0
	for n: Node3D in g.palco._efeitos:
		if n.visible and str(n.name).begins_with("Anel") and n.global_position.y > nativa._pes().y + 1.6:
			de_lado += 1
	ok(ps.size() > 12 and torta < 25.0 and de_lado == 0, "F: o rastro aponta para baixo (no máx %.0f° do prumo, %d anéis acima do corpo)" % [torta, de_lado])
	ok(is_equal_approx(vida - boneco.health, 35.0) and parou, "F: atravessar fere uma vez e para o marcado")
	segurar(KEY_SPACE, true)
	segurar(KEY_SHIFT, true)
	var y0: float = j.global_position.y
	maior = 0.0
	for i in 60:
		await physics_frame
		maior = maxf(maior, Vector2(j.velocity.x, j.velocity.z).length())
	ok(j.global_position.y - y0 > 4.0 and maior > 20.0, "F: Espaço sobe (%.1f m) e Shift acelera (%.1f m/s)" % [j.global_position.y - y0, maior])
	for k in [KEY_SPACE, KEY_SHIFT, KEY_W]:
		segurar(k, false)
	await quadros(60)
	ok(Vector2(j.velocity.x, j.velocity.z).length() < 1.0 and golpes_vivos() == 1, "F: sem tecla, paira")
	ok(nativa.iniciar("F"), "F de novo pousa")
	await quadros(150)
	ok(golpes_vivos() == 0 and nativa.piloto == null and not j.has_meta("frente_forcada") and nativa._pes().y - topo < 0.3, "F: acabou, corpo solto e no chão (%.1f)" % (nativa._pes().y - topo))
	boneco.set_physics_process(true)
	# ---- G: em cima da prancha, pilotada, leva o alvo
	por.call(Vector3(0, 0, -7))
	await quadros(10)
	vida = boneco.health
	ok(nativa.iniciar("G"), "G: começa")
	await quadros(3)
	g = j.get_meta("ocean_golpe")
	var prancha: Node3D = g.palco.cena.find_child("G • Prancha*", true, false)
	var folga := 0.0
	var alto := 0.0
	var livre := 0
	var preso_desde := -1
	var maior_x := 0.0
	var passos := 0
	var percurso := 0.0
	var antes: Vector3 = j.global_position
	var topo_vel := 0.0
	var longe_da_crista := 0.0
	var tirou := 0.0          # soma das quedas: o boneco regenera durante os 13 s
	var vida_antes := vida
	while golpes_vivos() > 0 and passos < 1200:
		await physics_frame
		passos += 1
		if passos == 240:
			j.set("_yaw", -PI * 0.5)          # vira a onda para a direita (+X)
		percurso += Vector2(j.global_position.x - antes.x, j.global_position.z - antes.z).length()
		topo_vel = maxf(topo_vel, j.velocity.length())
		antes = j.global_position
		if not is_instance_valid(g):
			break
		if g.q > 50.0 and g.q < 120.0:
			folga = maxf(folga, absf(prancha.global_position.y - nativa._pes().y) + Vector2(prancha.global_position.x - j.global_position.x, prancha.global_position.z - j.global_position.z).length())
			alto = maxf(alto, nativa._pes().y - topo)
		tirou += maxf(vida_antes - boneco.health, 0.0)
		if boneco.health < vida_antes - 1.0 and preso_desde < 0:
			preso_desde = passos
		vida_antes = boneco.health
		if preso_desde > 0 and passos > preso_desde + 3 and g.q < 121.0:
			livre += int(not ReacaoDeGolpe.paralisado(boneco))
			longe_da_crista = maxf(longe_da_crista, boneco.global_position.distance_to(j.global_position))
	print("G: durou ", snappedf(passos / 60.0, 0.1), " s, percurso ", snappedf(percurso, 0.1), " m, fim em ", (j.global_position - Vector3(3000, topo, 3000)).snapped(Vector3.ONE * 0.1),
		" altura ", snappedf(alto, 0.01), " corpo-prancha ", snappedf(folga, 0.02), " alvo a no máx ", snappedf(longe_da_crista, 0.1), " dano ", tirou, " vel ", snappedf(topo_vel, 0.1))
	ok(alto > 1.7 and folga < 0.35, "G: o corpo vai em cima da prancha (%.2f m de altura, desvio %.2f)" % [alto, folga])
	ok(passos > 600 and percurso > 100.0, "G: muito mais tempo e chão que os 4,9 s e 13,75 m de antes")
	ok(j.global_position.x - 3000.0 > 60.0, "G: a onda vira com a mira")
	ok(preso_desde > 0 and livre == 0 and longe_da_crista < 6.0, "G: o alvo capturado vai preso até quebrar (%d quadros livre, %.1f m)" % [livre, longe_da_crista])
	ok(tirou > 300.0 and tirou < 400.0, "G: captura 40 + mordidas da onda + quebra 180 (%.0f)" % tirou)
	await quadros(40)
	ok(nativa.piloto == null and not j.has_meta("frente_forcada") and nativa._pes().y - topo < 0.3, "G: devolve o corpo no chão")
	# ---- G: segundo aperto e parede encerram
	for caso in ["aperto", "parede"]:
		por.call(Vector3(200, 0, 0))
		var muro: StaticBody3D = null
		if caso == "parede":
			muro = StaticBody3D.new()
			var fm := CollisionShape3D.new()
			fm.shape = BoxShape3D.new()
			(fm.shape as BoxShape3D).size = Vector3(60, 30, 2)
			muro.add_child(fm)
			current_scene.add_child(muro)
			muro.global_position = Vector3(3000, topo + 15, 2960)
		await quadros(10)
		ok(nativa.iniciar("G"), "G (%s): começa" % caso)
		passos = 0
		while golpes_vivos() > 0 and passos < 1200:
			await physics_frame
			passos += 1
			if caso == "aperto" and passos == 200:
				ok(nativa.iniciar("G"), "G de novo é aceito")
		ok(passos < 480, "G (%s): quebra antes do tempo (%.1f s)" % [caso, passos / 60.0])
		if muro != null:
			muro.queue_free()
		await quadros(30)
	piso.queue_free()
	j.global_position = Vector3(0, pe_do_corpo + 0.1, 0)
	j.velocity = Vector3.ZERO
	boneco.global_position = Vector3(0, 0.96, -3)
	await quadros(60)

func _rodar() -> void:
	await process_frame
	var perfil = load("res://src/historia/frutas/perfil_de_frutas.gd")
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", PROGRESSO)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	var per = load("res://src/historia/progressao.gd").carregar(PROGRESSO)
	per.corpo = "masculino"
	per.salvar(PROGRESSO)
	root.get_node("GameFlow").start_story()
	await quadros(120)
	var j: Node3D = get_first_node_in_group("player")
	var prog = current_scene.get("progressao")

	# loja
	ok(perfil.frutas_a_venda().has("ocean_man"), "à venda")
	ok(perfil.nome_da_fruta("ocean_man") == "OCEAN MAN (Stand)", "nome na loja")
	ok(ResourceLoader.exists(perfil.imagem_na_loja("ocean_man")) and perfil.imagem_na_loja("ocean_man").ends_with("ocean_man.png"), "ícone próprio")
	var vitrine: Array = perfil.frutas_a_venda()
	vitrine.sort_custom(perfil.antes_na_loja)
	ok(vitrine.slice(0, 3).has("ocean_man"), "entre os Stands, no topo da loja (veio %s)" % str(vitrine.slice(0, 3)))
	# a loja do vendedor (as linhas que o painel desenha) e a compra pelo botão dela
	var loja = load("res://src/historia/npcs/loja_de_frutas.gd").new()
	prog.ouro = 10
	var linha: Dictionary = loja.linhas(prog, null).filter(func(l: Dictionary) -> bool: return str(l.id) == "ocean_man")[0]          # The World e Hierophant vêm antes desde 23/12
	print("Loja, 1ª linha: ", linha.get("nome", linha.get("titulo", "")), " preço=", linha.get("preco"), " imagem=", linha.get("imagem"), " chaves=", linha.keys())
	ok(str(linha.values()).contains("Flecha do Stand") and linha.get("imagem") == "res://assets/ui/frutas/flecha_do_stand.png" and load(linha.imagem) is Texture2D,
		"1ª linha da loja tem nome e ícone")
	var recado: String = loja.executar(prog, null, "comprar", "ocean_man")
	ok(prog.quantas_akuma("ocean_man") == 1 and recado.begins_with("Flecha do Stand comprada"), "compra pelo botão: " + recado)
	# come pelo mesmo caminho do inventário (N › FRUTAS), que equipa
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	ok(prog.comer_fruta_comprada("ocean_man"), "come a fruta comprada")
	prog.definir_fruta_ativa(true)
	prog.item_ativo = "fruta"
	prog.mudou.emit()
	await quadros(30)
	ok(str(j.current_fruit_id) == "ocean_man" and j.get_node_or_null("FrutaMinePiece/AkumaNativa/StandOceanMan") != null, "equipado: o Stand está no jogador")
	# salvar e recarregar: grava, derruba a cena inteira e começa o Modo História de novo do arquivo
	ok(prog.salvar(PROGRESSO) == OK, "salva")
	var velha: Node = current_scene
	ok(load("res://src/historia/progressao.gd").carregar(PROGRESSO).fruta == "ocean_man", "o arquivo guarda a fruta")
	root.get_node("GameFlow").start_story()
	for i in 600:
		await physics_frame
		if current_scene != null and current_scene != velha and not get_nodes_in_group("player").is_empty():
			break
	await quadros(150)
	j = get_first_node_in_group("player")
	prog = current_scene.get("progressao")
	ok(current_scene != velha and prog.fruta == "ocean_man", "recarregado: a fruta continua (%s)" % prog.fruta)
	var stand_recarregado := j.get_node_or_null("FrutaMinePiece/AkumaNativa/StandOceanMan")
	ok(stand_recarregado != null and stand_recarregado.palco.cena != null and stand_recarregado.palco.visible, "recarregado: o Stand volta sozinho")
	var c = j.get_node("FrutaMinePiece")
	var nativa: Node = c.akuma
	ok(nativa != null and nativa.estados().size() == 6, "HUD: Z X C V F G (%d)" % (nativa.estados().size() if nativa else -1))
	var stand: Node = nativa.get_node_or_null("StandOceanMan")
	ok(stand != null and stand.palco.cena != null and stand.palco.visible and stand.palco.stand.visible, "Stand nasce ao equipar")
	var atras: Vector3 = stand.palco.stand.global_position - j.global_position
	var frente: Vector3 = -(j.modelo_visual() as Node3D).global_basis.z
	print("Stand: relativo ao jogador ", atras.snapped(Vector3.ONE * 0.01), " frente ", frente.snapped(Vector3.ONE * 0.01))
	ok(atras.dot(frente) < 0.0 and atras.length() < 2.5, "Stand flutua atrás do jogador")
	var esquerda := Vector3.UP.cross(frente)
	ok(atras.dot(esquerda) > 0.4, "Stand fica à ESQUERDA do jogador (%.2f m)" % atras.dot(esquerda))

	var boneco = load("res://src/combat/direcional/boneco_de_duelo.gd").new()
	boneco.vida_maxima = 100000.0
	boneco.position = Vector3(0, 0.8, -3)
	current_scene.add_child(boneco)
	await quadros(30)

	var so := OS.get_environment("SOTECLA")
	for tecla: String in (["M1", "Z", "X", "C", "V"] if so.is_empty() else Array(so.split(","))):
		j.max_energy = 500.0
		j.energy = 500.0
		c._recargas.clear()
		boneco.combate_direcional.cancelar(&"teste")
		j.global_position = Vector3(0, j.global_position.y, 0)
		j.velocity = Vector3.ZERO
		j.set("_yaw", 0.0)
		boneco.global_position = Vector3(0, j.global_position.y, -float(DISTANCIA[tecla]))
		boneco.velocity = Vector3.ZERO
		boneco.remove_meta("ocean_paralisia_ms")
		await quadros(8)
		var antes: float = boneco.health
		var z0: float = j.global_position.z
		var comecou: bool = nativa.iniciar(tecla)
		nativa.soltar(tecla)          # toque curto: X e C presos repetem (canal, 23/12/2026)
		if not comecou:
			print("  motivo: livre=", j.corpo_livre_para_golpe(), " energia=", j.energy, " pose=", j.get_meta("custom_pose", ""))
		await quadros(3)
		var golpe: Node = j.get_meta("ocean_golpe") if j.has_meta("ocean_golpe") else null
		var palco_ok: bool = golpe != null and golpe.palco.cena != null and golpe.palco.stand.visible
		var clipe: String = golpe.palco.tocador.current_animation if golpe != null else ""
		var corpo: bool = j.get("_rig").procedural().is_playing_baked()
		var paralisia := false
		var vfx := 0
		var aviso := false
		var pior_passo := 0.0
		var pior_em := 0
		var seguinte := 0
		var ouvidos := []
		var vistos := {}
		var danos := []
		var mais_vozes := 0
		var vida_agora: float = boneco.health
		var boneco_z_min: float = boneco.global_position.z
		var boneco_z_max: float = boneco.global_position.z
		while golpes_vivos() > 0 and seguinte < 500:
			seguinte += 1
			await physics_frame
			if boneco.has_meta("ocean_paralisia_ms"):
				paralisia = true
			if boneco.get_node_or_null("AvisoParalisado") != null:
				aviso = true
			var custo := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
			if custo > pior_passo:
				pior_passo = custo
				pior_em = seguinte
			boneco_z_min = minf(boneco_z_min, boneco.global_position.z)
			boneco_z_max = maxf(boneco_z_max, boneco.global_position.z)
			if is_instance_valid(golpe):
				ouvir(golpe, vistos, ouvidos)
				mais_vozes = maxi(mais_vozes, vozes().size())
				if boneco.health < vida_agora - 0.01:
					danos.append(golpe.t * 30.0)
				vida_agora = boneco.health
				var n := 0
				for e in golpe.palco._efeitos:
					if e.visible:
						n += 1
				vfx = maxi(vfx, n)
		await quadros(20)
		var dano := antes - float(boneco.health)
		print("%s: comecou=%s clipe=%s dano=%.0f paralisia=%s vfx=%d andou=%.1f boneco_z=%.1f..%.1f quadros=%d" % [tecla, comecou, clipe, dano, paralisia, vfx,
			z0 - j.global_position.z, boneco_z_min, boneco_z_max, seguinte])
		ok(comecou and dano > 0.0, "%s fere" % tecla)
		conferir_sons(tecla, ouvidos, danos, [boneco_z_min, boneco_z_max])
		ok(vozes().is_empty() and mais_vozes > 0 and mais_vozes <= 8, "%s: nenhum som sobra no fim (%d; pico de %d vozes)" % [tecla, vozes().size(), mais_vozes])
		print("   %s: aviso=%s pior física=%.1f ms no quadro %d (CPU headless)" % [tecla, aviso, pior_passo, pior_em])
		ok(aviso == paralisia, "%s: indicação ALVO PARALISADO acompanha a paralisia" % tecla)
		ok(boneco.get_node_or_null("AvisoParalisado") == null or tecla in ["C", "V"], "%s: a indicação sai" % tecla)
		ok(palco_ok and vfx > 0 and corpo, "%s: Stand em cena, efeito e gesto" % tecla)
		ok(paralisia or tecla == "F", "%s paralisa na janela" % tecla)          # F só paralisa o marcado (abaixo)
		ok(golpes_vivos() == 0 and j.get_meta("custom_pose", "") != "codex" and stand.palco.visible, "%s: cena sai e o Stand volta" % tecla)
		if tecla not in ["F"] and ResourceLoader.exists("res://src/combat/reacao_de_golpe.gd"):
			ok(boneco.has_meta("paralisado_por_dano_ate"), "%s usa a ReacaoDeGolpe" % tecla)
		if tecla == "M1":
			ok(boneco.get_node_or_null("MarcaDaMare") != null and boneco.has_meta("ocean_marca_ate"), "Clique marca")
		if tecla == "Z":
			ok(danos.size() == 12 and not boneco.has_meta("ocean_marca_ate"), "Z: âncora + 11 socos, e gasta a marca (%d danos)" % danos.size())
			ok(boneco_z_max > -2.6, "Z puxa o alvo (z máx %.1f)" % boneco_z_max)
			ok(boneco_z_min < -6.0 or boneco.global_position.z < boneco_z_max - 4.0, "Z: o último soco arremessa (%.1f m)" % (boneco_z_max - boneco.global_position.z))
		if tecla == "X":
			ok(boneco.has_meta("ocean_marca_ate"), "terceiro tiro do X marca")

	# F no marcado paralisa; Z sem marca usa o puxão simples; Z sem ninguém vai reto e volta
	boneco.combate_direcional.cancelar(&"teste")
	for caso in [["Z", "Z_Puxao_sem_marca", false, 4.0], ["Z", "Z_Puxao_sem_marca", false, 40.0]]:
		j.energy = 500.0
		c._recargas.clear()
		j.global_position = Vector3(0, j.global_position.y, 0)
		j.set("_yaw", 0.0)
		boneco.global_position = Vector3(0, j.global_position.y, -float(caso[3]))
		boneco.remove_meta("ocean_paralisia_ms")
		if caso[2]:
			boneco.set_meta("ocean_marca_ate", Time.get_ticks_msec() + 5000)
		else:
			boneco.remove_meta("ocean_marca_ate")
		await quadros(8)
		ok(nativa.iniciar(caso[0]), "começa " + caso[1])
		nativa.soltar(caso[0])          # toque curto: X e C presos repetem (canal, 23/12/2026)
		await quadros(3)
		ok(j.get_meta("ocean_golpe").palco.tocador.current_animation == caso[1], "clipe " + caso[1])
		await quadros(160)
		ok(boneco.has_meta("ocean_paralisia_ms") == (caso[3] < 10.0), "paralisia em " + caso[1])

	await _pedidos_de_23_12(j, c, nativa, boneco)
	await _pilotadas(j, c, nativa, boneco)
	await _sons_que_param(j, c, nativa, boneco)

	# a tecla G de verdade (HUD da história)
	await quadros(100)
	c._recargas.clear()
	j.energy = 500.0
	var ev := InputEventKey.new()
	ev.keycode = KEY_G
	ev.physical_keycode = KEY_G
	ev.pressed = true
	root.push_input(ev)
	await quadros(10)
	ok(j.has_meta("ocean_golpe") and j.get_meta("ocean_golpe").tecla == "G", "apertar G solta a Onda Final")

	# sem o GLB (fora do git): o golpe continua ferindo e o F continua andando
	var palco_gd = load("res://src/combat/akumas/ocean_man/palco.gd")
	await quadros(400)
	palco_gd.caminho_da_cena = "res://nao_existe/ocean_man.glb"
	for tecla in ["X", "F"]:
		j.energy = 500.0
		c._recargas.clear()
		j.global_position = Vector3(0, j.global_position.y, 0)
		j.set("_yaw", 0.0)
		boneco.global_position = Vector3(0, j.global_position.y, -2.5)
		await quadros(8)
		var vida0: float = boneco.health
		ok(nativa.iniciar(tecla), "sem GLB: começa " + tecla)
		nativa.soltar(tecla)          # toque curto: X e C presos repetem (canal, 23/12/2026)
		segurar(KEY_W, tecla == "F")
		await quadros(180)
		segurar(KEY_W, false)
		if tecla == "F":
			nativa.iniciar("F")
			await quadros(90)
		print("sem GLB %s: dano=%.0f andou=%.1f" % [tecla, vida0 - boneco.health, -j.global_position.z])
		ok(vida0 - boneco.health > 0.0 and (tecla != "F" or -j.global_position.z > 3.0), "sem GLB: %s funciona" % tecla)
	palco_gd.caminho_da_cena = palco_gd.CENA

	var t0 := Time.get_ticks_usec()
	var p = palco_gd.criar(current_scene)
	print("criar um palco: %.1f ms; nós=%d malhas=%d" % [(Time.get_ticks_usec() - t0) / 1000.0, p.find_children("*", "Node", true, false).size(),
		p.find_children("*", "MeshInstance3D", true, false).size()])
	p.tocar("G_Onda_Final")
	t0 = Time.get_ticks_usec()
	for i in 300:
		p.passo(1.0 / 60.0)
	print("passo do palco: %.2f ms (média de 300, CPU)" % ((Time.get_ticks_usec() - t0) / 300000.0))
	p.free()

	# troca de fruta no meio limpa Stand, cena, som e bônus
	c._recargas.clear()
	j.energy = 500.0
	ok(nativa.iniciar("G"), "começa o G da troca de fruta")
	await quadros(40)
	ok(vozes().size() > 0 and vozes()[0].playing and vozes()[0].get_playback_position() > 0.2, "a onda está soando antes da troca")
	modo.equipar_fruta(j, "atsu_atsu")
	await quadros(3)
	ok(vozes().is_empty(), "trocar de fruta no meio do G cala tudo (%d)" % vozes().size())
	await quadros(30)
	ok(golpes_vivos() == 0 and root.find_children("StandOceanMan", "", true, false).is_empty() and root.find_children("PalcoOceanMan", "", true, false).is_empty(),
		"trocar de fruta limpa o Stand")
	ok(j.get_meta("custom_pose", "") != "codex" and not j.has_meta("ocean_golpe"), "sem pose presa")
	print("=== ocean man: %d/%d ===" % [total - falhas, total])
	quit(1 if falhas else 0)
