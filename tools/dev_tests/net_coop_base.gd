extends SceneTree
## BASE das sondas de co-op de 22/12/2026 (`run_net_coop_reacao.sh`): sala em loopback, passos combinados por arquivo (SOP_SINC) e medidas comuns.
## O ANFITRIÃO dirige: escreve o passo; o CONVIDADO lê, mede no processo dele e responde.
const MAPA := "res://tools/dev_tests/fixtures/mapa_coop_reacao.json"
## O convidado carrega SEMPRE o mapa real (`ModoHistoriaConvidado` usa `MAPA_INICIAL`, ignora `mapa_forcado`): os dois lados lutam numa plataforma igual,
## a 60 m de altura, para o relevo de um não atrapalhar o outro.
const CHAO := 60.0
var falhas := 0
var lado := "?"
var sinc := OS.get_environment("SOP_SINC")
var porta := int(OS.get_environment("SOP_PORTA"))
var modo


func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + lado + ": " + t)
	if not c:
		falhas += 1


func nota(t: String) -> void:
	print("MEDIDA " + lado + ": " + t)


func q(n: int) -> void:
	for i in n:
		await physics_frame


func escrever(arquivo: String, d: Dictionary) -> void:
	var f := FileAccess.open(sinc + "/" + arquivo + ".tmp", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	DirAccess.rename_absolute(sinc + "/" + arquivo + ".tmp", sinc + "/" + arquivo)


func ler(arquivo: String) -> Dictionary:
	if not FileAccess.file_exists(sinc + "/" + arquivo):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(sinc + "/" + arquivo))
	return v if v is Dictionary else {}


## Espera o arquivo do outro lado. {} = estourou o prazo.
func esperar(arquivo: String, segundos := 60.0) -> Dictionary:
	var ate := Time.get_ticks_msec() + int(segundos * 1000.0)
	while Time.get_ticks_msec() < ate:
		var d := ler(arquivo)
		if not d.is_empty():
			return d
		await physics_frame
	return {}


## Tecla de verdade (evento de entrada), como o jogador aperta.
func apertar(tecla: String, baixo: bool) -> void:
	if tecla == "M1":
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT
		b.pressed = baixo
		Input.parse_input_event(b)
		return
	var e := InputEventKey.new()
	e.keycode = OS.find_keycode_from_string(tecla)
	e.physical_keycode = e.keycode
	e.pressed = baixo
	Input.parse_input_event(e)


## Aperta a tecla/botão REAL (mesma entrada do jogo) e espera até 0,4 s; se a técnica não sair, chama o controlador direto. Devolve por onde saiu.
func acionar(t: String, j: Node3D) -> String:
	var evento: InputEvent
	if t == "M1":
		evento = InputEventMouseButton.new()
		evento.button_index = MOUSE_BUTTON_LEFT
	else:
		evento = InputEventKey.new()
		evento.keycode = OS.find_keycode_from_string(t)
		evento.physical_keycode = evento.keycode
	evento.pressed = true
	root.push_input(evento)
	for i in 24:
		await physics_frame
		for g in get_nodes_in_group("golpe_de_akuma"):
			if g.dono == j and not g.is_queued_for_deletion():
				_soltar_evento(evento)
				return "tecla"
	_soltar_evento(evento)
	j.get_node("FrutaMinePiece").usar_tecla(t, true)
	return "chamada direta"


func _soltar_evento(evento: InputEvent) -> void:
	var solta := evento.duplicate()
	solta.pressed = false
	root.push_input(solta)


func palcos() -> int:
	return root.find_children("PalcoOceanMan*", "", true, false).filter(func(n): return not n.is_queued_for_deletion()).size()


func guardioes() -> int:
	return (root.find_children("StandOceanMan", "", true, false) + root.find_children("StandDaFruta", "", true, false)).filter(func(n): return not n.is_queued_for_deletion()).size()


## O que sobrou de técnica na cena (nada = tudo 0).
## O que se vê de um personagem: igual nos dois processos = o convidado vê o mesmo corpo.
func ficha_do_corpo(no: Node3D) -> Dictionary:
	if not no is PersonagemMinePiece:
		return ficha_de_outro(no)
	var p := no as PersonagemMinePiece
	var escondidas := 0
	for m in p.find_children("*_sabre", "MeshInstance3D", true, false):
		escondidas += int(not m.visible)
	return {"classe": "personagem", "modelo": p.modelo_visual_id, "nome": p._rotulo.text, "altura": snappedf(p.altura_base, 0.01),
		"escala": snappedf(p._modelo.scale.y, 0.001), "malhas": p._modelo.find_children("*", "MeshInstance3D", true, false).size(),
		"sabres_escondidos": escondidas, "mosquete": p.has_node("AtiradorDeMosquete"), "sorteio": "" if p._anim == null else str(p._anim.get_animation_list().size())}


## Qualquer outra classe: o script, as malhas visíveis (tamanho e cor, em ordem) e onde ficam os pés e a cabeça em relação ao chão da plataforma.
func ficha_de_outro(no: Node3D) -> Dictionary:
	if no.get_script() == null:
		return {"classe": "marcador, sem corpo"}
	var malhas := 0
	var marca := ""
	var caixa := AABB()
	for m: MeshInstance3D in no.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or not m.is_visible_in_tree() or m.mesh.get_aabb().size.length() < 0.001 or m.name == "FachoDeComida":
			continue
		malhas += 1
		var mat := m.get_active_material(0) as BaseMaterial3D
		marca += str(m.mesh.get_aabb().size.snapped(Vector3.ONE * 0.01)) + (mat.albedo_color.to_html() if mat != null else "-")
		var c := m.global_transform * m.get_aabb()
		caixa = c if malhas == 1 else caixa.merge(c)
	var nome := no.get_node_or_null("Nome") as Label3D
	return {"classe": (no.get_script() as Script).resource_path.get_file(), "malhas": malhas, "marca": str(marca.hash()), "nome": nome.text if nome != null else "",
		"pes": snappedf(caixa.position.y - CHAO, 0.01), "topo": snappedf(caixa.end.y - CHAO, 0.01)}


## Para onde o desenho olha (o selvagem e o boneco viram o desenho, não o nó).
func olhar(no: Node3D) -> float:
	if no.has_meta("personagem_selvagem"):
		return (no.get("_corpo") as Node3D).global_rotation.y
	return (no as BonecoDeDuelo).modelo_visual().global_rotation.y if no is BonecoDeDuelo else no.global_rotation.y


## Rotação de cada peça e osso do corpo (para medir se ele se mexe).
func pose_do_corpo(no: Node3D) -> Array:
	var s := []
	for f in no.find_children("*", "Node3D", true, false):
		if f is Skeleton3D:
			for i in (f as Skeleton3D).get_bone_count():
				s.append((f as Skeleton3D).get_bone_pose_rotation(i))
		elif not f is Label3D:
			s.append((f as Node3D).quaternion.normalized())
	return s


func maior_giro(a: Array, b: Array) -> float:
	var m := 0.0
	for i in mini(a.size(), b.size()):
		m = maxf(m, (a[i] as Quaternion).angle_to(b[i]))
	return m


func sobras() -> Dictionary:
	var d := {"golpes": 0, "palcos_a_mais": palcos() - guardioes(), "avisos": 0, "metas": 0, "poses": 0, "vozes": 0}
	d.vozes = get_nodes_in_group("voz_ocean_man").filter(func(v): return not v.is_queued_for_deletion()).size()
	for g in get_nodes_in_group("golpe_de_akuma"):
		if not g.is_queued_for_deletion():
			d.golpes += 1
			print("SOBRA %s %s de %s, t=%.2f" % [g.fruta, g.tecla, g.dono.name if is_instance_valid(g.dono) else "?", g.t])
	d.avisos = root.find_children("AvisoParalisado", "", true, false).size()
	for j in current_scene.get_node("Players").get_children():
		if j.has_meta("ocean_golpe"):
			d.metas += 1
		if str(j.get_meta("custom_pose", "")) == "codex":
			d.poses += 1
	return d


## O voo do F não tem prazo: quem voa aperta F de novo para descer. Sem isso ele segue no ar e "sobra" para a técnica seguinte.
func pousar_depois(seg: float) -> void:
	if OS.get_environment("SOP_STAND") != "":          # só o voo do OCEAN MAN fica no ar; nos outros isto lançava um segundo F
		return
	await create_timer(seg).timeout
	var evento := InputEventKey.new()
	evento.keycode = KEY_F
	evento.physical_keycode = KEY_F
	evento.pressed = true
	root.push_input(evento)
	for i in 6:
		await physics_frame
	_soltar_evento(evento)


## Uma técnica do OCEAN MAN do jogador `dono`, vista DESTE processo, durante `segundos`.
func observar(tecla: String, dono: Node3D, alvo: Node3D, segundos: float, saiu := Vector3.INF) -> Dictionary:
	var d := {"golpe": 0, "stand": 0, "aviso": 0, "marca": 0, "paral": 0, "andou": 0.0, "alvo_andou": 0.0, "dano": 0.0, "clipe": "", "cena": 0, "sons": []}
	var ouvidos := {}
	var de := saiu if saiu.is_finite() else dono.global_position      # teletransporte acontece já no aperto da tecla
	var alvo_de := alvo.global_position
	var vida := float(alvo.get("health"))
	var ate := Time.get_ticks_msec() + int(segundos * 1000.0)
	while Time.get_ticks_msec() < ate:
		await physics_frame
		for g in get_nodes_in_group("golpe_de_akuma"):
			if g.is_queued_for_deletion() or g.dono != dono or g.tecla != tecla:
				continue
			d.golpe += 1
			d.clipe = str(g.extra.get("clipe", ""))
			if g.get("palco") == null:          # The World e Hierophant: o corpo é o do guardião
				if g.get("corpo") != null and g.corpo.is_visible_in_tree():
					d.stand += 1
				elif g.fruta == "white_album":          # armadura vestida: a peça tem de estar no corpo DESTE dono (e o elmo fechado no F)
					var veste = g.nativa.get_node_or_null("StandDaFruta")
					var peca = veste.corpo._pecas.get("elmo" if tecla == "F" else "Chest") if veste != null else null
					var junta = dono.modelo_visual().find_child("Head" if tecla == "F" else "Chest", true, false)
					if peca != null and junta != null and peca.is_visible_in_tree() and peca.global_position.distance_to(junta.global_position) < 0.6:
						d.stand += 1
			elif g.palco.cena != null:
				d.cena += 1
				if g.palco.stand.is_visible_in_tree():
					d.stand += 1
		for v in get_nodes_in_group("voz_ocean_man"):          # som que este processo tocou para o golpe deste jogador
			if v.get_meta("dono", 0) == dono.get_instance_id() and v.playing and not ouvidos.has(v.get_instance_id()):
				ouvidos[v.get_instance_id()] = true
				d.sons.append(v.stream.resource_path.get_file().get_basename())
		if alvo.get_node_or_null("AvisoParalisado") != null:
			d.aviso += 1
		if alvo.get_node_or_null("MarcaDaMare") != null:
			d.marca += 1
		if ReacaoDeGolpe.paralisado(alvo):
			d.paral += 1
		var p := dono.global_position - de
		d.andou = snappedf(maxf(d.andou, Vector2(p.x, p.z).length()), 0.01)
		var pa := alvo.global_position - alvo_de
		d.alvo_andou = snappedf(maxf(d.alvo_andou, Vector2(pa.x, pa.z).length()), 0.01)
	d.dano = snappedf(vida - float(alvo.get("health")), 0.1)
	d["fim_z"] = snappedf(dono.global_position.z - de.z, 0.01)
	return d


## Maior intensidade da piscada e se ainda há vermelho preso no corpo de `no`.
func piscada(no: Node) -> float:
	var maior := 0.0
	for n in [no] + no.find_children("*", "Node3D", true, false):
		if n.has_meta("_flash_dano_mat"):
			var v: Variant = (n.get_meta("_flash_dano_mat") as ShaderMaterial).get_shader_parameter("intensidade")
			maior = maxf(maior, float(v) if v != null else -1.0)
	return maior


func maior_flexao(no: Node) -> float:
	var a := no.get_node_or_null("Articulacoes")
	var m := 0.0
	if a != null:
		for v in a.flexoes().values():
			m = maxf(m, float(v))
	return m


func malhas_vermelhas(no: Node) -> int:
	var n := 0
	for m in no.find_children("*", "GeometryInstance3D", true, false):
		if (m as GeometryInstance3D).material_overlay is ShaderMaterial:
			n += 1
	return n


# ------------------------------------------------------------------ sala

func abrir_sala(mapa: String, save: String) -> Node:
	lado = "HOST"
	modo = load("res://src/historia/ModoHistoria.gd")
	if mapa != "":
		modo.set("mapa_forcado", mapa)
	else:
		modo.set("carregar_tudo_forcado", 0)
	modo.set("progresso_forcado", save)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	var fluxo = root.get_node("GameFlow")
	fluxo.modo_da_sala = "historia"
	fluxo.mode = fluxo.Mode.HOST
	fluxo.is_dedicated = false
	var servidor = root.get_node("ServerManager")
	servidor.stop()
	var peer := ENetMultiplayerPeer.new()
	peer.set_bind_ip("127.0.0.1")
	if peer.create_server(porta, 2) != OK:
		ok(false, "porta local indisponível")
		return null
	root.multiplayer.multiplayer_peer = peer
	root.multiplayer.peer_connected.connect(servidor._on_peer_connected)
	root.multiplayer.peer_disconnected.connect(servidor._on_peer_disconnected)
	servidor.is_running = true
	servidor.started.emit()
	change_scene_to_file(fluxo.STORY_SCENE)
	for i in 20000:
		await physics_frame
		if current_scene != null and current_scene.has_method("jogador_local") and current_scene.jogador_local() != null:
			break
	return current_scene


func esperar_convidado() -> Node3D:
	for i in 20000:
		await physics_frame
		for n in current_scene.get_node("Players").get_children():
			if n.name != &"1":
				return n
	return null


func entrar_na_sala(mapa: String, save: String, fruta: String) -> Node3D:
	lado = "CONVIDADO"
	modo = load("res://src/historia/ModoHistoria.gd")
	if mapa != "":
		modo.set("mapa_forcado", mapa)
	modo.set("progresso_forcado", save)
	load("res://src/historia/ModoHistoriaConvidado.gd").set("fruta_forcada", fruta)
	if not root.get_node("GameFlow").join_room("127.0.0.1", porta):
		ok(false, "join_room recusou")
		return null
	for i in 20000:
		await physics_frame
		if current_scene != null and current_scene.is_in_group("modo_historia_convidado") and current_scene.pronto \
				and current_scene.jogador_local() != null:
			break
	await q(300)
	return current_scene.jogador_local()


## A mesma plataforma nos dois processos.
func plataforma() -> void:
	var corpo := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(200, 2, 200)
	col.shape = caixa
	corpo.add_child(col)
	current_scene.add_child(corpo)
	corpo.global_position = Vector3(0, CHAO - 1.0, 0)


## Filma o aviso no chão deste processo por `por` s. `nos` devolve os desenhos vivos (AvisoVermelho ou vento da Harpia). `fuga` = para onde o `eu` vai quando VÊ o
## aviso travado (≥ 72 % cheio, ou o vento já formado); INF = fica. `anda` = m/s de lado enquanto o aviso ainda segue o alvo.
func filmar_aviso(por: float, nos: Callable, eu: Node3D, fuga := Vector3.INF, anda := 0.0) -> Dictionary:
	var d := {"viu": false, "forma": -1, "geo": [], "encheu_s": 0.0, "saiu_s": 0.0, "junto": 0, "andou": 0.0, "vida_caiu": 0.0, "dano_s": 0.0, "fugiu": false, "no_fim": 0, "areas": []}
	var vida: float = eu.health if eu != null else 0.0
	var t0 := 0
	var antes := Vector3.INF
	var ini := Time.get_ticks_msec()
	while Time.get_ticks_msec() - ini < int(por * 1000.0):
		await physics_frame
		var agora := Time.get_ticks_msec()
		var vivos: Array = nos.call()
		d.junto = maxi(d.junto, vivos.size())
		d.no_fim = vivos.size()
		if vivos.size() > d.areas.size() or (vivos.size() > 0 and vivos.size() == d.areas.size()):      # cor, símbolo e lugar de cada área do golpe
			d.areas = vivos.filter(func(x): return "estilo" in x).map(func(x): return [x.estilo, x.forma, snappedf(x.centro.x, 0.1), snappedf(x.centro.z, 0.1), snappedf(x.raio, 0.1)])
		if not vivos.is_empty():
			var a: Node3D = vivos[0]
			if t0 == 0:
				t0 = agora
				d.viu = true
			d.saiu_s = snappedf((agora - t0) / 1000.0, 0.01)
			if antes != Vector3.INF:
				d.andou = snappedf(d.andou + antes.distance_to(a.global_position), 0.01)
			antes = a.global_position
			var cheio := 0.0
			if a is MeshInstance3D:
				cheio = a._enchimento
				d.forma = a.forma
				var g := []
				for v in ([a.inicio, a.fim] if a.forma == 2 else [a.centro]):
					g.append_array([v.x, v.y, v.z])
				g.append_array([a.largura] if a.forma == 2 else [a.raio, a.raio_interno, a.abertura])
				if a.forma == 3:
					g.append_array([a.rumo.x, a.rumo.z])
				if vivos.size() >= d.areas.size():          # se uma área já sumiu, a primeira que sobrou é outra
					d.geo = g.map(func(x): return snappedf(x, 0.01))
				if cheio >= 1.0 and d.encheu_s == 0.0:
					d.encheu_s = snappedf((agora - t0) / 1000.0, 0.01)
			else:
				cheio = 0.8 if agora - t0 > 500 else 0.3
			if fuga != Vector3.INF and not d.fugiu and cheio >= 0.72:
				d.fugiu = true
				eu.global_position = fuga
				eu.velocity = Vector3.ZERO
			elif anda > 0.0 and cheio < 0.6:
				eu.global_position.x += anda / 60.0
		if eu != null and eu.health < vida and d.vida_caiu == 0.0:
			d.vida_caiu = snappedf(vida - float(eu.health), 0.1)
			d.dano_s = snappedf((agora - (t0 if t0 > 0 else ini)) / 1000.0, 0.01)
	return d
