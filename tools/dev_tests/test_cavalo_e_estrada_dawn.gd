extends SceneTree
## TESTE (código de saída = falhas): estrada da Dawn Island e cavalo da Makino (03/12/2026).
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_cavalo_e_estrada_dawn.gd
## Estrada: o mapa tem solo estrada/calçada; ao longo da espinha o chão visível não dá degrau > 1 meio bloco a cada 2 m; o mundo em blocos
## põe terra no topo da estrada, pedregulho em Edge Town e grama fora.
## Cavalo: sem a missão entregue não existe; entregue → aparece no amarradouro, no chão; monta e desmonta (Y); longe demais → volta ao
## amarradouro; fora da Dawn some; de volta reaparece.
const CENTRO := Vector3(2250, 0, 0)
const SAVE := "user://test_cavalo_dawn.json"
var falhas := 0


func _init() -> void: _rodar.call_deferred()


func _ok(cond: bool, msg: String) -> void:
	print(("  ✅ " if cond else "  ❌ ") + msg)
	falhas += 0 if cond else 1


func _rodar() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	var modo_gd = load("res://src/historia/ModoHistoria.gd")
	modo_gd.set("progresso_forcado", SAVE)
	modo_gd.set("ilha_de_teste", "ilha_vila_comercio")
	root.get_node("GameFlow").start_story()
	var p: CharacterBody3D = null
	for i in 3600:
		await physics_frame
		p = get_first_node_in_group("player")
		if p != null and p.global_position.x > 1900.0:
			break
	var cav := root.find_child("CavaloDaMakino", true, false) as CavaloDaMakino
	_ok(cav != null, "CavaloDaMakino existe no Modo História")
	if cav == null:
		quit(falhas)
		return
	await _estrada()
	# --- cavalo -------------------------------------------------------------------------------------------------------------
	p.global_position = CENTRO + Vector3(-10, 8, 185)
	for i in 240:
		await physics_frame
	cav.atualizar()
	_ok(cav.cavalo == null, "sem a missão entregue não há cavalo")
	cav.progressao.missoes[CavaloDaMakino.MISSAO] = {"estado": "entregue", "abates": 1}
	cav.atualizar()
	_ok(is_instance_valid(cav.cavalo), "missão entregue → o cavalo aparece")
	if not is_instance_valid(cav.cavalo):
		quit(falhas)
		return
	for i in 120:
		await physics_frame
	var c := cav.cavalo
	var chao := _chao_em(c.global_position)
	_ok(cav.no_amarradouro(), "ele está no amarradouro (%s)" % str(c.global_position))
	_ok(not is_nan(chao) and absf(c.global_position.y - chao) < 0.35, "no chão: pé %.2f, chão %.2f" % [c.global_position.y, chao])
	# Ao lado do Partys Bar: a menos de 15 m do bar.
	var bar := _peca("dawn_partys_bar")
	_ok(not bar.is_empty() and Vector2(c.global_position.x, c.global_position.z).distance_to(Vector2(bar["posicao"].x, bar["posicao"].z)) < 15.0,
		"o amarradouro fica ao lado do Partys Bar")
	for i in 120:
		await physics_frame
	_ok(cav.no_amarradouro(), "parado: não passeia nem segue (2 s depois ainda no amarradouro)")
	# montar
	var mont := root.find_child("Montarias", true, false)
	p.global_position = c.global_position + c.global_basis.x * 1.6 + Vector3.UP * 0.2
	p.velocity = Vector3.ZERO
	for i in 30:
		await physics_frame
	# A cena da missão entregue (CenaDeMissao) congela o jogador enquanto toca: esperar ela acabar (até 40 s de jogo).
	for i in 2400:
		if not p.get_meta("is_frozen", false) and not p.get_meta("em_cena", false):
			break
		await physics_frame
	p.global_position = c.global_position + c.global_basis.x * 1.6 + Vector3.UP * 0.2
	for i in 10:
		await physics_frame
	mont.aviso.connect(func(t: String) -> void: print("    [aviso da montaria] " + t))
	print("    [jogador] vida=%s parkour=%s vento=%s arremesso=%s frozen=%s" % [p.health, p._parkour.assumiu(), p.esta_capturado_pelo_vento(), p._arremesso.ativo(), p.get_meta("is_frozen", false)])
	print("    [jogador] assento=%s montaria=%s nav=%s pose=%s fsm=%s" % [p.get("assento"), p.get("montaria"), p.get("navegacao"), p.get_meta("custom_pose", ""), p._fsm.state.name if p._fsm and p._fsm.state else ""])
	print("    [jogador] livre=%s atacando=%s voo=%s esquiva=%s chao=%s" % [p.corpo_livre_para_golpe(), p.esta_atacando(), p._voo.ativo(), p.esquivando(), p.is_on_floor()])
	var montou: bool = mont.montar(c, true)
	_ok(montou and cav.montado(), "monta no cavalo (Montaria)")
	# Leva o cavalo pela estrada por 3 s com o piloto da montaria.
	var dir := Vector3(0, 0, -1)
	mont.piloto = func(_d: float) -> Dictionary: return {"dir": dir, "correr": true, "saltar": false}
	var antes := c.global_position
	for i in 180:
		await physics_frame
	mont.piloto = Callable()
	_ok(c.global_position.distance_to(antes) > 6.0, "anda montado (%.1f m em 3 s)" % c.global_position.distance_to(antes))
	mont.desmontar(true)
	for i in 10:
		await physics_frame
	_ok(not cav.montado(), "desmonta")
	cav.atualizar()
	_ok(is_instance_valid(cav.cavalo) and not cav.no_amarradouro(), "desmontado perto: fica onde o jogador desceu")
	# longe demais (ainda na Dawn)
	p.global_position = CENTRO + Vector3(-60, 30, -95)
	for i in 30:
		await physics_frame
	cav.atualizar()
	_ok(cav.no_amarradouro(), "jogador a > 70 m → o cavalo volta ao amarradouro")
	# fora da Dawn
	p.global_position = Vector3(CENTRO.x - 700, 5, 0)
	for i in 10:
		await physics_frame
	cav.atualizar()
	for i in 2:
		await process_frame
	_ok(cav.cavalo == null, "fora da Dawn o cavalo some")
	p.global_position = CENTRO + Vector3(-10, 8, 185)
	for i in 30:
		await physics_frame
	cav.atualizar()
	_ok(is_instance_valid(cav.cavalo) and cav.no_amarradouro(), "de volta à Dawn ele está de novo no amarradouro")
	print("test_cavalo_e_estrada_dawn: %d falhas" % falhas)
	quit(falhas)


## Material do bloco (laje/escada/octantes contam como o cubo do mesmo material).
static func _material(v: int) -> int:
	var t := v & TiposDeBloco.MASCARA_TIPO
	return TiposDeBloco.material_do[t] if t < TiposDeBloco.material_do.size() else t


func _peca(modelo: String) -> Dictionary:
	var mapa: Dictionary = MapaArquivo.carregar("res://mapas/historia/baseplate.json")["mapa"]
	for pc: Dictionary in mapa["pecas"]:
		if str(pc.get("modelo", "")) == modelo:
			return pc
	return {}


func _chao_em(q: Vector3) -> float:
	var r := PhysicsRayQueryParameters3D.create(q + Vector3.UP * 3.0, q + Vector3.DOWN * 10.0)
	r.collision_mask = 1
	var h := root.get_world_3d().direct_space_state.intersect_ray(r)
	return NAN if h.is_empty() else float(h["position"].y)


func _estrada() -> void:
	var mapa: Dictionary = MapaArquivo.carregar("res://mapas/historia/baseplate.json")["mapa"]
	var pecas: Array = []
	var solos := {}
	for pc: Dictionary in mapa["pecas"]:
		if pc.get("tipo") == "terreno" and str(pc["id"]).begins_with("dw_"):
			pecas.append(pc)
	_ok(not pecas.is_empty(), "peças de relevo da Dawn: %d" % pecas.size())
	var rel := RelevoEmBlocos.de_pecas(pecas)
	var g := GeradorDeRelevo.new(rel)
	# Espinha (os pontos de controle do gerador): amostra a cada 2 m entre os pontos.
	var gen = load("res://tools/mapa_ilha/gerar_ilha_dawn.gd")
	_ok(gen != null, "o gerador da Dawn carrega (pontos da espinha)")
	if gen == null:
		return
	var espinha: PackedVector2Array = gen.curva_da_estrada((gen.get("CAMINHOS") as Array)[0])
	var pior := 0.0
	var onde := Vector2.ZERO
	var terra := 0
	var pedregulho := 0
	var total := 0
	var h_ant := NAN
	for l in espinha:
		if l.y > 230.0:                           # o trecho do píer / praia
			continue
		if true:   # (bloco mantido para o diff ficar pequeno)
			var x := CENTRO.x + l.x
			var z := CENTRO.z + l.y
			var h := rel.altura(x, z)
			if is_nan(h):
				continue
			if OS.has_environment("SOP_PERFIL") and absf(l.y - float(OS.get_environment("SOP_PERFIL"))) < 12.0:
				print("PERFIL %s h=%.2f" % [str(l), h])
			if not is_nan(h_ant) and absf(h - h_ant) > pior:
				pior = absf(h - h_ant)
				onde = l
			h_ant = h
			var cel := GradeVoxel.celula_em(Vector3(x, h - 0.05, z))
			var tipo := _material(g.valor_em(cel))
			total += 1
			if tipo == TiposDeBloco.TERRA:
				terra += 1
			elif tipo == TiposDeBloco.PEDREGULHO:
				pedregulho += 1
	print("ESTRADA amostras %d  terra %d  pedregulho %d  maior degrau %.2f m em %s" % [total, terra, pedregulho, pior, str(onde)])
	_ok(pior <= RelevoEmBlocos.MEIO * 1.01, "ao longo da espinha nenhum degrau passa de meio bloco a cada 2 m (maior %.2f)" % pior)
	_ok(terra + pedregulho >= int(total * 0.9), "o topo da estrada é terra/pedregulho (%d de %d)" % [terra + pedregulho, total])
	_ok(pedregulho > 0, "Edge Town / dentro do muro: calçada de pedregulho (%d)" % pedregulho)
	# Fora da estrada (campo da Foosha, longe de trilha): grama.
	var fora := Vector2(-140, 90)
	var hf := rel.altura(CENTRO.x + fora.x, CENTRO.z + fora.y)
	var tf := _material(g.valor_em(GradeVoxel.celula_em(Vector3(CENTRO.x + fora.x, hf - 0.05, CENTRO.z + fora.y))))
	print("FORA tipo ", tf)
	_ok(tf != TiposDeBloco.TERRA and tf != TiposDeBloco.PEDREGULHO, "fora da estrada não é terra batida (tipo %d)" % tf)
