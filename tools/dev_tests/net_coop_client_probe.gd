extends "res://tools/dev_tests/net_coop_base.gd"
## Sonda de co-op, CONVIDADO: executa os passos do anfitrião e mede no processo dele. Rodar por `run_net_coop_reacao.sh`.
const Host := preload("res://tools/dev_tests/net_coop_host_probe.gd")
var eu: Node3D


func _init() -> void:
	rodar.call_deferred()


func rodar() -> void:
	var caso := OS.get_environment("SOP_CASO")
	eu = await entrar_na_sala("" if caso in ["vila", "mapa", "kaya"] else MAPA, "user://dr_convidado_%s.json" % caso, "ocean_man" if caso in ["ocean", "chefe"] else OS.get_environment("SOP_STAND") if caso == "stands" else "")
	ok(eu != null, "nasceu")
	if eu == null:
		quit(1)
		return
	if not caso in ["vila", "mapa", "kaya"]:
		plataforma()
		eu.global_position = Vector3(2, CHAO + 1.0, 6)
	var n := 0
	while true:
		n += 1
		var p := await esperar("passo_%d" % n, 150.0)
		if p.is_empty() or p.has("fim"):
			escrever("resposta_%d" % n, {"ok": true})
			break
		if p.has("ir"):
			eu.global_position = Vector3(p.ir[0], p.ir[1], p.ir[2])
			eu.velocity = Vector3.ZERO
			eu.set("_yaw", 0.0)
		if p.has("medir"):
			await medir_reacao(n, str(p.medir), float(p.por))
		elif p.has("passeio"):
			await passeio(n, str(p.passeio), float(p.por))
		elif p.has("contar"):
			escrever("resposta_%d" % n, {"guardioes": guardioes(), "sobras": sobras()})
		elif p.has("tecnica"):
			await tecnica(n, p)
		elif p.has("visual"):
			await visual(n, p)
		elif p.has("preso"):
			await preso(n, p)
		elif p.has("pedir_x"):
			eu.get_node("FrutaMinePiece")._pedir("tecla_x", true)
			eu.get_node("FrutaMinePiece")._pedir("tecla_x", false)
		elif p.has("sair_no_g"):
			eu.get_node("FrutaMinePiece")._pedir("tecla_g", true)
			await q(100)
			nota("saindo no meio do G (golpes em cena: %d)" % get_nodes_in_group("golpe_de_akuma").size())
			root.get_node("ClientManager").leave()
			await q(30)
			break
		elif p.has("corpo"):
			var c := _no(str(p.corpo))
			escrever("resposta_%d" % n, ficha_do_corpo(c) if c != null else {"erro": "sem nó"})
		elif p.has("parado"):
			escrever("resposta_%d" % n, {"ok": true})
		elif p.has("censo"):
			await censo(n)
		elif p.has("anda"):
			await anda(n, str(p.anda), float(p.por))
		elif p.has("laser"):
			await laser(n, str(p.laser), float(p.por))
		elif p.has("golpe_visto"):
			await golpe_visto(n, float(p.por))
		elif p.has("atrasado"):
			await atrasado(n, str(p.atrasado))
		elif p.has("aviso"):
			await aviso(n, p)
		elif p.has("kaya"):
			escrever("resposta_%d" % n, await kaya())
		elif p.has("vila"):
			escrever("resposta_%d" % n, vila())
	print("=== convidado %s: %d falhas ===" % [caso, falhas])
	quit(1 if falhas else 0)


func _no(chave: String) -> Node3D:
	var esp = current_scene.get_node("EspelhoDeEntidades")
	var no: Node3D = esp._achar(chave)
	return no if no != null else esp._vivo(esp._marcadores.get(chave))


func medir_reacao(n: int, chave: String, por: float) -> void:
	var no := _no(chave)
	if no == null:
		escrever("lendo_%d" % n, {"ok": false})
		escrever("resposta_%d" % n, {"erro": "sem nó para " + chave, "conhecidas": current_scene.get_node("EspelhoDeEntidades")._alvos.keys().slice(0, 12)})
		return
	var antes_vermelhas := malhas_vermelhas(no)
	var poses := {}
	for f in no.find_children("*", "Node3D", true, false):
		poses[f] = (f as Node3D).quaternion
	var d := {"corpo": no.get_script().get_global_name() if no.get_script() != null else no.get_class(), "processa": no.can_process(), "piscada": 0.0, "tranco": 0.0, "giro_de_peca": 0.0,
		"vermelhas_antes": antes_vermelhas, "vermelhas_pico": 0, "longe_da_camera": snappedf(no.global_position.distance_to(root.get_camera_3d().global_position), 0.1)}
	escrever("lendo_%d" % n, {"ok": true})
	var em_dano := 0
	var desvio := 0.0
	var ate := Time.get_ticks_msec() + int(por * 1000.0)
	while Time.get_ticks_msec() < ate:
		await physics_frame
		d.piscada = snappedf(maxf(d.piscada, piscada(no)), 0.01)
		d.tranco = snappedf(maxf(d.tranco, ReacaoDeGolpe.angulo(no)), 0.01)
		d.vermelhas_pico = maxi(d.vermelhas_pico, malhas_vermelhas(no))
		if no is AnimalDaIlha:
			em_dano += int((no as AnimalDaIlha).animador._atual == "dano")
			var camada := no.get_node_or_null("VidaDoNpc")
			desvio = snappedf(maxf(desvio, camada.desvio() if camada != null else 0.0), 0.001)
		for f in poses:
			if is_instance_valid(f):
				d.giro_de_peca = snappedf(maxf(d.giro_de_peca, (f as Node3D).quaternion.normalized().angle_to((poses[f] as Quaternion).normalized())), 0.01)
	if no is AnimalDaIlha:                             # o tranco do bicho é o clipe de dano (ossos) ou, sem clipe, o encolher da camada de vida
		d["clipe_de_dano"] = (no as AnimalDaIlha).animador.tem_clipe_de_dano()
		d["desvio_da_vida"] = desvio
		d["quadros_em_dano"] = em_dano
		d["tranco"] = 0.2 if em_dano > 3 else desvio
	d["vermelhas_no_fim"] = malhas_vermelhas(no)
	d["intensidade_no_fim"] = snappedf(piscada(no), 0.01)
	escrever("resposta_%d" % n, d)


func passeio(n: int, chave: String, por: float) -> void:
	var no := _no(chave)
	escrever("lendo_%d" % n, {"ok": true})
	if no == null:
		escrever("resposta_%d" % n, {"erro": "sem nó"})
		return
	var de := no.global_position
	var vida := no.get_node_or_null("VidaDoNpc")
	var art := no.get_node_or_null("Articulacoes")
	var aps := no.find_children("*", "AnimationPlayer", true, false)
	var d := {"andou": 0.0, "dobra": 0.0, "vida": 0.0, "clipes": [], "tem_vida": vida != null, "tem_juntas": art != null, "vida_processa": vida != null and vida.can_process(),
		"juntas_processam": art != null and art.can_process(), "clipe_processa": not aps.is_empty() and aps[0].can_process(),
		"corpo_processa": no.can_process(), "modo": no.process_mode, "vida_local_mudou": false}
	var vida_local: Variant = no.get("health")
	var ate := Time.get_ticks_msec() + int(por * 1000.0)
	while Time.get_ticks_msec() < ate:
		await physics_frame
		d.andou = snappedf(maxf(d.andou, no.global_position.distance_to(de)), 0.01)
		d.dobra = snappedf(maxf(d.dobra, maior_flexao(no)), 0.01)
		if vida != null:
			d.vida = snappedf(maxf(d.vida, vida.desvio()), 0.001)
		if not aps.is_empty() and (d.clipes.is_empty() or d.clipes[-1] != str(aps[0].current_animation)):
			d.clipes.append(str(aps[0].current_animation))
	d["longe_da_camera"] = snappedf(no.global_position.distance_to(root.get_camera_3d().global_position), 0.1)
	d.vida_local_mudou = vida_local != no.get("health")
	escrever("resposta_%d" % n, d)


func tecnica(n: int, p: Dictionary) -> void:
	var t := str(p.tecnica)
	var u: Node3D = eu if p.quem == "convidado" else current_scene.get_node("Players/1")
	escrever("lendo_%d" % n, {"ok": true})
	await esperar("ja_%d" % n, 20.0)
	var alvo := _no("MP_bandidos_norte_3")
	if p.quem == "convidado":
		load("res://src/ui/ToqueHud.gd").forcar = true
		eu.set("_yaw", 0.0)
		via = ""
		_acionar_ja(t)
	var d := await observar(t, u, alvo, float(p.por))
	d["via"] = via
	d["sobras"] = sobras()
	escrever("resposta_%d" % n, d)


var via := ""


func _acionar_ja(t: String) -> void:
	via = await acionar(t, eu)
	if t == "F":
		pousar_depois(5.0)


## Golpe de chefe longe do convidado: o que ele vê (nome, projétil, cubos), quando some, e que a vida dele não muda.
func visual(n: int, p: Dictionary) -> void:
	var d := {"nome": 0, "voo": 0, "voou": 0.0, "cubos": 0, "vermelho": 0, "dono": "", "vida_caiu": 0.0, "sobra_nome": 0, "sobra_voo": 0, "sobra_cubos": 0}
	var vida: float = eu.health
	var saiu := Vector3.INF
	escrever("lendo_%d" % n, {"ok": true})
	var ate := Time.get_ticks_msec() + int(float(p.por) * 1000.0)
	while Time.get_ticks_msec() < ate:
		await physics_frame
		for r in _vivos("NomeDoGolpe"):
			if r is Label3D and r.is_visible_in_tree() and r.text == str(p.visual) + "!":
				d.nome += 1
				d.dono = "%s (%s)" % [r.get_parent().name, "personagem" if r.get_parent() is PersonagemMinePiece else "marcador, sem corpo"]
		for v in _vivos("ProjetilDeChefe"):
			d.voo += 1
			if saiu == Vector3.INF:
				saiu = v.global_position
			d.voou = snappedf(maxf(d.voou, saiu.distance_to(v.global_position)), 0.01)
		d.cubos = maxi(d.cubos, get_nodes_in_group("cubo_de_golpe").size())
		d.vermelho += int(not _vivos("AvisoDoHost").is_empty())
	d.sobra_nome = _vivos("NomeDoGolpe").size()
	d.sobra_voo = _vivos("ProjetilDeChefe").size()
	d.sobra_cubos = get_nodes_in_group("cubo_de_golpe").size()
	d.vida_caiu = snappedf(vida - float(eu.health), 0.1)
	escrever("resposta_%d" % n, d)


func _vivos(nome: String) -> Array:
	return root.find_children(nome + "*", "", true, false).filter(func(x): return not x.is_queued_for_deletion())


func preso(n: int, p: Dictionary) -> void:
	escrever("lendo_%d" % n, {"ok": true})
	await esperar("ja_%d" % n, 20.0)
	if p.preso != "convidado":
		return
	await q(6)
	var vida: float = eu.health
	var vermelho := 0
	var ate := Time.get_ticks_msec() + 6000
	while eu.health >= vida and Time.get_ticks_msec() < ate:
		await physics_frame
		vermelho += int(not root.find_children("AvisoDoHost*", "", true, false).is_empty())
	var caiu: float = vida - float(eu.health)
	var d: Dictionary = await Host.medir_prisao(self, eu, float(p.prende))
	d["vermelho"] = vermelho
	d["vida_caiu"] = snappedf(caiu, 0.1)
	d["vida_max"] = eu._vida.vida_max
	escrever("resposta_%d" % n, d)


func kaya() -> Dictionary:
	for i in 60:                                    # a ilha monta aos poucos quando ele chega
		if current_scene._streaming.esta_carregada("ilha_syrup"):
			break
		await create_timer(1.0).timeout
	await create_timer(3.0).timeout
	var vivo := func(tipo: String) -> int:
		return current_scene.raiz_do_mapa.get_children().filter(func(x) -> bool: return x is NpcDaIlha and x.tipo == tipo and not x.is_queued_for_deletion()).size()
	return {"carregada": current_scene._streaming.esta_carregada("ilha_syrup"), "kaya": vivo.call("npc_kaya"), "merry": vivo.call("npc_merry"), "tumulos": current_scene._tumulos.size(),
		"aviso": str(current_scene.get_node("AvisoDeCrise").get("_texto").text) if current_scene.has_node("AvisoDeCrise") else ""}


func vila() -> Dictionary:
	var V: GDScript = load("res://src/historia/vila_destruida.gd")
	var raiz: Node3D = current_scene.raiz_do_mapa
	var d := {"construcoes": 0, "natureza": 0, "npcs": 0, "carregada": current_scene._streaming.esta_carregada("ilha_inicial"), "paredes": []}
	for p: Dictionary in current_scene._streaming.particao["ilha_inicial"]:
		var no := raiz.get_node_or_null(NodePath(str(p.id))) as Node3D
		if no == null:
			continue
		if V.sobrevive(p):
			d.natureza += 1
			continue
		d.construcoes += 1
		if str(p.get("modelo", "")).begins_with("npc_"):
			d.npcs += 1
		elif d.paredes.size() < 60 and not no.find_children("*", "CollisionShape3D", true, false).is_empty():
			d.paredes.append([no.global_position.x, no.global_position.y, no.global_position.z])
	return d


## O corpo parado e depois andando: maior giro de uma peça/osso, clipes que tocaram e para onde olha.
func anda(n: int, chave: String, por: float) -> void:
	var no := _no(chave)
	escrever("lendo_%d" % n, {"ok": true})
	if no == null:
		escrever("resposta_%d" % n, {"erro": "sem nó"})
		return
	var de := no.global_position
	var pose := pose_do_corpo(no)
	var aps := no.find_children("*", "AnimationPlayer", true, false)
	var d := {"giro": 0.0, "andou": 0.0, "clipes": [], "processa": no.can_process(), "camada": (no as CollisionObject3D).collision_layer if no is CollisionObject3D else 0,
		"grupos": no.get_groups().filter(func(g): return str(g) in ["enemy", "npc", "moradores", "alvo_de_golpe", "chefes"]), "vida_local": str(no.get("health"))}
	var ate := Time.get_ticks_msec() + int(por * 1000.0)
	while Time.get_ticks_msec() < ate:
		await physics_frame
		d.andou = snappedf(maxf(d.andou, no.global_position.distance_to(de)), 0.01)
		d.giro = snappedf(maxf(d.giro, maior_giro(pose, pose_do_corpo(no))), 0.01)
		if not aps.is_empty() and (d.clipes.is_empty() or d.clipes[-1] != str(aps[0].current_animation)):
			d.clipes.append(str(aps[0].current_animation))
	d["olha"] = snappedf(olhar(no), 0.01)
	d["vida_mudou"] = d.vida_local != str(no.get("health"))
	escrever("resposta_%d" % n, d)


## O convidado é o alvo do mosquete: quantos quadros vê o laser, se ele chega ao peito dele, e quanto antes de perder vida.
func laser(n: int, chave: String, por: float) -> void:
	var no := _no(chave)
	escrever("lendo_%d" % n, {"ok": true})
	var at := no.get_node_or_null("AtiradorDeMosquete") if no != null else null
	var d := {"aceso_s": 0.0, "perto_do_peito": 9.0, "antes_do_dano_s": 0.0, "no_fim": false, "arma_longe_da_mao": 9.0, "vida_caiu": 0.0, "bala_aqui": 0}
	var vida: float = eu.health
	var comecou := 0
	var ate := Time.get_ticks_msec() + int(por * 1000.0)
	while Time.get_ticks_msec() < ate and at != null:
		await process_frame
		var l: MeshInstance3D = at._laser
		var ligado := is_instance_valid(l) and l.visible
		if ligado:
			if comecou == 0:
				comecou = Time.get_ticks_msec()
			d.aceso_s = snappedf((Time.get_ticks_msec() - comecou) / 1000.0, 0.01)
			var a := l.global_position - l.global_basis.z * 0.5
			var b := l.global_position + l.global_basis.z * 0.5
			var peito := eu.global_position + Vector3.UP * 0.6
			d.perto_do_peito = snappedf(minf(d.perto_do_peito, Geometry3D.get_closest_point_to_segment(peito, a, b).distance_to(peito)), 0.01)
		d.no_fim = ligado
		if is_instance_valid(at._arma):
			d.arma_longe_da_mao = snappedf(at._arma.global_position.distance_to(at._mao.global_position), 0.01)
		d.bala_aqui += int(at.disparos)
		if eu.health < vida and d.vida_caiu == 0.0:
			d.vida_caiu = snappedf(vida - eu.health, 0.1)
			d.antes_do_dano_s = snappedf((Time.get_ticks_msec() - comecou) / 1000.0, 0.01) if comecou > 0 else 0.0
	escrever("resposta_%d" % n, d)


## Golpe de chefe pausado: quanto o vermelho leva para encher aqui, e a onda da Tashigi (quadros, metros, maior parada no ar).
func golpe_visto(n: int, por: float) -> void:
	escrever("lendo_%d" % n, {"ok": true})
	var d := {"encheu_em": 0.0, "onda": 0, "onda_andou": 0.0, "onda_parou_s": 0.0}
	var nasceu := 0
	var saiu := Vector3.INF
	var antes := Vector3.INF
	var parada := 0.0
	var ate := Time.get_ticks_msec() + int(por * 1000.0)
	while Time.get_ticks_msec() < ate:
		await physics_frame
		for v in _vivos("AvisoDoHost"):
			if nasceu == 0:
				nasceu = Time.get_ticks_msec()
			if d.encheu_em == 0.0 and v._enchimento >= 1.0:
				d.encheu_em = snappedf((Time.get_ticks_msec() - nasceu) / 1000.0, 0.01)
		for o in _vivos("OndaDaTashigi"):
			d.onda += 1
			if saiu == Vector3.INF:
				saiu = o.global_position
			parada = parada + 1.0 / 60.0 if antes != Vector3.INF and o.global_position.distance_to(antes) < 0.001 else 0.0
			d.onda_parou_s = snappedf(maxf(d.onda_parou_s, parada), 0.01)
			antes = o.global_position
			d.onda_andou = snappedf(maxf(d.onda_andou, saiu.distance_to(o.global_position)), 0.01)
	d["sobra"] = _vivos("AvisoDoHost").size() + _vivos("OndaDaTashigi").size()
	escrever("resposta_%d" % n, d)


## Um pacote de posição de ANTES da remoção chega depois dela (canais diferentes): a entidade não pode voltar.
func atrasado(n: int, chave: String) -> void:
	var esp = current_scene.get_node("EspelhoDeEntidades")
	var sumiu := _no(chave) == null
	var args := [PackedStringArray([chave]), PackedVector3Array([Vector3(0, CHAO, -8)]), PackedFloat32Array([0.0]), PackedByteArray([0]), PackedFloat32Array([50.0]), PackedStringArray([""])]
	if "_removidos" in esp:
		args.push_front(int((esp._removidos.get(chave, [0]) as Array)[0]))
	esp.callv("_receber", args)
	await q(30)
	escrever("resposta_%d" % n, {"sumiu_antes": sumiu, "voltou": _no(chave) != null})


## O que o convidado vê no mapa real: cápsulas (chave → descrição), corpos por classe, peças de NPC/besta que ficaram estáticas e o quadro dele.
func censo(n: int) -> void:
	var esp = current_scene.get_node("EspelhoDeEntidades")
	var d := {"entidades": esp._alvos.size(), "capsulas": {}, "corpos": {}, "estaticas": 0}
	for chave: String in esp._alvos:
		var no := _no(chave)
		if no == null:
			d.capsulas[chave] = "sem nó"
			continue
		var classe := (no.get_script() as Script).resource_path.get_file() if no.get_script() != null else no.get_class()
		if no.get_script() == null and no.get_child_count() > 0 and no.get_child(0) is MeshInstance3D and (no.get_child(0) as MeshInstance3D).mesh is CapsuleMesh:
			d.capsulas[chave] = str((esp._alvos[chave] as Array)[3])
		else:
			d.corpos[classe] = int(d.corpos.get(classe, 0)) + 1
	var bib := MapaMontador.biblioteca_em_uso()
	for ilha: String in current_scene._streaming.ids_carregadas():
		for p: Dictionary in current_scene._streaming.particao.get(ilha, []):
			var m := str(p.get("modelo", ""))
			if p.tipo == "modelo" and bib.tem(m) and (NpcDaIlha.FICHAS.has(bib.comportamento_do_modelo(m)) or m == "besta_mar_bovina"):
				var no: Node3D = current_scene.raiz_do_mapa.get_node_or_null(NodePath(str(p.id)))
				d.estaticas += int(no != null and no.get_script() == null)
	var t := []
	for i in 300:
		var a := Time.get_ticks_usec()
		await process_frame
		t.append((Time.get_ticks_usec() - a) / 1000.0)
	t.sort()
	d["mediana"] = snappedf(t[150], 0.01)
	d["pior"] = snappedf(t[-1], 0.01)
	escrever("resposta_%d" % n, d)


## Golpe de fera (ou bala do canhão) contra o convidado: o aviso que ele vê, e a vida dele. Ele só foge do que VÊ.
func aviso(n: int, p: Dictionary) -> void:
	var esp = current_scene.get_node("EspelhoDeEntidades")
	escrever("lendo_%d" % n, {"ok": true})
	await esperar("ja_%d" % n, 20.0)
	var fuga := eu.global_position + Vector3(30, 0, 0) if p.aviso == "foge" else Vector3.INF
	var d: Dictionary = await filmar_aviso(float(p.por), func() -> Array:
		return esp._avisos_locais.map(func(x): return x[0] if is_instance_valid(x[0]) and not x[0].is_queued_for_deletion() and x[0].visible else null).filter(func(x): return x != null),
		eu, fuga, float(p.get("lado", 0.0)))
	escrever("resposta_%d" % n, d)
