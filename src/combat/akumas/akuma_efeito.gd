class_name AkumaEfeito
extends Node3D
const CapturaYami := preload("res://src/combat/akumas/yami_captura.gd")
const EspagueteYami := preload("res://src/combat/akumas/yami_espaguete.gd")
# ============================================================================
#  O GOLPE DAS FRUTAS YAMI/MORI/RIKI (06/12/2026). Um nó por golpe, criado no servidor (`com_dano = true`: dano, puxão, raízes) e nos outros peers
#  (`com_dano = false`: só o desenho, com a MESMA semente — os blocos arrancados e os leques saem iguais). Quatro tipos, escolhidos por `AkumaRegras`:
#    investida  segue o corpo do dono (o movimento é do `AkumaNativa`); fere uma vez cada alvo no caminho; Yami puxa, Mori prende, Riki atira.
#    projetil   uma ou várias cargas que voam, caem com gravidade e explodem ao tocar mundo/alvo/fim da vida (Yami suga, Riki atira).
#    campo      área que dura: puxa (Yami: buraco negro, arranca blocos), prende (Mori: raízes), fere em tiques, e estoura no fim (V).
#    pulsos     um ou mais choques no chão em volta do dono (Riki: Pisão e Terremoto).
# ============================================================================

var dono: Node3D
var fruta := ""
var tecla := ""
var g: Dictionary = {}
var com_dano := true
var dir := Vector3.FORWARD
var ponto := Vector3.ZERO
var origem := Vector3.ZERO
var semente := 1

var _rng := RandomNumberGenerator.new()
var _c1 := Color.WHITE
var _c2 := Color.BLACK
var _t := 0.0
var _giro := 0.0
var _tique := 0.0
var _tomado := {}
var _acertados := {}
var _projeteis: Array = []
var _lancou := false
var _pulso := 0
var _centro := Vector3.ZERO
var _altura := 0.0
var _discos: Array[MeshInstance3D] = []
var _giratorios: Array[Node3D] = []
var _raiz: Node3D
var _blocos_feitos := 0
var _prox_bloco := 0.0
var _prox_onda := 0.0
var _encerrando := false
var _junta: Node3D
var _capturados_yami := {}             # id -> corpo; só no servidor
var _visuais_yami := {}                # id do visual -> true; em cada peer
var _cores_sugadas: Array = []
var _angulos_yami := {}


## Partes da forma Zoan vestidas por tecla (frutas que ainda usam os quatro tipos fixos).
const PARTES_ZOAN := {
	"inu_inu_wolf": {"Z": ["RightArm", "LeftArm"], "X": ["RightArm", "LeftArm"], "C": ["Head"], "V": ["Head", "Body", "RightArm", "LeftArm"]},
	"inu_inu_okuchi_no_makami": {"Z": ["RightArm", "LeftArm"], "X": ["Head"], "C": ["Head"], "V": ["Head", "Body", "RightArm", "LeftArm"]},
}


static func criar(quem: Node3D, fruta_id: String, t: String, dano: bool, direcao: Vector3, mirado: Vector3, de: Vector3, sem: int) -> AkumaEfeito:
	var e := AkumaEfeito.new()
	e.dono = quem
	e.fruta = fruta_id
	e.tecla = t
	e.com_dano = dano
	e.dir = direcao
	e.ponto = mirado
	e.origem = de
	e.semente = sem
	quem.get_tree().current_scene.add_child(e)
	# Zoan no molde antigo: o golpe também veste as partes da própria forma (as do J) enquanto acontece.
	var partes: Array = PARTES_ZOAN.get(fruta_id, {}).get(t, [])
	if not partes.is_empty():
		FormaZoan.parcial(e, quem, fruta_id, partes, 0.9 if t != "V" else 1.6)
	return e


func _ready() -> void:
	g = AkumaRegras.golpe(fruta, tecla)
	var cores := AkumaRegras.cores(fruta)
	_c1 = cores[0]
	_c2 = cores[1]
	_rng.seed = semente
	global_position = origem
	_raiz = Node3D.new()
	add_child(_raiz)
	AkumaVisual.som(get_tree(), str(g.get("som", "whoosh")), origem, _tom())
	match str(g.get("tipo", "")):
		"investida": _montar_investida()
		"projetil": _montar_projetil()
		"campo": _montar_campo()
		"pulsos": _montar_pulsos()
		_: queue_free()


func _tom() -> float:
	return {"yami_yami": 0.55, "mori_mori": 0.9, "riki_riki": 0.7, "pika_pika": 1.4, "mero_mero": 1.15, "inu_inu_wolf": 0.8, "inu_inu_okuchi_no_makami": 0.65,
		"neko_neko_leopard": 1.3, "neko_neko_sabertiger": 0.85, "uo_uo_seiryu": 0.6,
		"ryu_ryu_brachiosaurus": 0.6, "ryu_ryu_pachycephalosaurus": 0.75, "ryu_ryu_pteranodon": 1.35,
		"aro_aro": 1.2, "supa_supa": 1.15, "batto_batto": 1.0, "imu": 0.7}.get(fruta, 1.0)


func _tremor(par: Array) -> void:
	if par.size() >= 2:
		AkumaNativa.tremer_de(dono, float(par[0]), float(par[1]))


func _physics_process(dt: float) -> void:
	if not is_instance_valid(dono):
		queue_free()
		return
	_t += dt
	_giro += dt
	for n in _giratorios:
		if is_instance_valid(n):
			n.rotate_y(dt * 3.0)
	for i in _discos.size():
		AkumaVisual.girar(_discos[i], _giro * (2.4 if i % 2 == 0 else -1.6))
	if _encerrando:
		if _t >= _fim_em:
			queue_free()
		return
	match str(g.get("tipo", "")):
		"investida": _passo_investida(dt)
		"projetil": _passo_projetil(dt)
		"campo": _passo_campo(dt)
		"pulsos": _passo_pulsos(dt)


var _fim_em := 0.0


func _encerrar(espera := 0.6) -> void:
	_encerrando = true
	_fim_em = _t + espera
	for c in find_children("*", "CPUParticles3D", true, false):
		(c as CPUParticles3D).emitting = false


func _chao(p: Vector3) -> Vector3:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 4.0, p + Vector3.DOWN * 12.0, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return hit.position if not hit.is_empty() else p


# ====================================================================================================== INVESTIDA (Z)
func _montar_investida() -> void:
	AkumaVisual.nuvem(_raiz, 0.7, _c1, 44, fruta != "riki_riki", 0.5, 0.26)
	if fruta == "riki_riki":
		AkumaVisual.nuvem(_raiz, 0.5, _c2, 30, false, 0.6, 0.3)
	_tremor(g.get("tremor", []))


## Onde está o corpo de quem investe. Dono LOCAL (ou cópia só visual): o corpo de verdade. Dono REMOTO visto pelo servidor (convidado): a cópia dele não anda aqui
## (ele mesmo se move no cliente), então o servidor segue o trajeto previsto — origem + direção × velocidade × tempo — para o golpe alcançar quem está no caminho.
func _corpo() -> Vector3:
	if not com_dano or dono._is_authority:
		return dono.global_position
	var andou := minf(_t * float(g.velocidade), float(g.distancia))
	return origem + dir * andou


func _passo_investida(dt: float) -> void:
	var dur: float = float(g.distancia) / float(g.velocidade)
	global_position = _corpo() + Vector3.UP * 1.0
	if com_dano:
		var centro := _corpo() + Vector3.UP * 1.0
		var puxar := float(g.get("puxar", 0.0))
		for a in AkumaAcerto.alvos(get_tree(), dono):
			var rel := AlvosDeGolpe.centro(a) - centro
			var proj := rel.dot(dir)
			var lateral := (rel - dir * proj).length()
			if puxar > 0.0 and proj > 0.0 and proj < 5.5 and lateral < 2.6 and absf(rel.y) < 2.6:
				AkumaAcerto.sugar(a, centro + dir * 1.2, puxar, false)       # Yami arrasta quem está no caminho para a frente do corpo
			if _acertados.has(a.get_instance_id()):
				continue
			if proj > -0.6 and proj < 3.0 and lateral < 1.8 and absf(rel.y) < 2.4:
				_acertados[a.get_instance_id()] = true
				_acertar_investida(a)
	if _t >= dur:
		AkumaVisual.estouro(get_tree(), _corpo() + Vector3.UP * 0.9, _c1, _c2, 1.0, 28, 4.0)
		_encerrar(0.6)


func _acertar_investida(a: Node3D) -> void:
	var de := Vector3.ZERO if fruta == "yami_yami" else _corpo()
	AkumaAcerto.ferir(dono, a, float(g.dano), de, dir * float(g.get("empurrao", 0.0)), 0.4)
	if g.has("lento"):
		AkumaAcerto.lentidao(a, float(g.lento[0]), float(g.lento[1]))
		if fruta == "mero_mero":
			AkumaFormas.petrificar(a, float(g.lento[1]), _c1, _c2)
	if g.has("atirar"):
		AkumaAcerto.atirar(a, _corpo(), float(g.atirar), 6.0)
	AkumaVisual.estouro(get_tree(), AlvosDeGolpe.centro(a), _c1, _c2, 1.2, 36, 6.0)
	AkumaVisual.som(get_tree(), "impact", a.global_position, _tom())


# ====================================================================================================== PROJÉTIL (X)
func _montar_projetil() -> void:
	if g.has("blocos"):                                                      # Riki: junta blocos do chão num bloco gigante antes de atirar
		AkumaAcerto.arrancar_blocos(get_tree(), origem + dir * 1.5, 3.2, int(g.blocos), _rng)
		_junta = AkumaVisual.modelo(_raiz, "riki_pedra", 0.2)
	AkumaVisual.nuvem(_raiz, 0.8, _c1, 24, true, 0.4, 0.14)
	_tremor(g.get("tremor", []))


func _atraso() -> float:
	return float(g.get("atraso", 0.0))


func _lancar() -> void:
	_lancou = true
	if is_instance_valid(_junta):
		_junta.queue_free()
	var inicio := origem + Vector3.UP * 1.3 + dir * 1.0
	var base := dir
	if ponto != Vector3.ZERO and ponto.distance_to(inicio) > 2.0:
		base = (ponto - inicio).normalized()
	var q := int(g.quantidade)
	for i in q:
		var ang := deg_to_rad((float(i) - float(q - 1) / 2.0) * float(g.abertura))
		var v := base.rotated(Vector3.UP, ang) * float(g.velocidade)
		_projeteis.append({"pos": inicio, "vel": v, "vida": float(g.vida), "no": _visual_do_projetil()})


func _visual_do_projetil() -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.top_level = true
	match fruta:
		"yami_yami":
			AkumaVisual.esfera_negra(n, float(g.raio) * 0.65, _c1)
			AkumaVisual.nuvem(n, float(g.raio) * 1.2, _c1, 26, true, 0.45, 0.16)
		"mori_mori":
			var m := MeshInstance3D.new()
			var c := CylinderMesh.new()
			c.top_radius = 0.0
			c.bottom_radius = 0.1
			c.height = 1.0
			m.mesh = c
			m.rotation_degrees.x = -90.0                                 # a ponta aponta para -Z (a frente do `look_at`)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = _c2
			mat.emission_enabled = true
			mat.emission = _c1
			mat.emission_energy_multiplier = 0.8
			m.material_override = mat
			n.add_child(m)
		"pika_pika", "mero_mero", "inu_inu_wolf", "inu_inu_okuchi_no_makami", "neko_neko_leopard", "neko_neko_sabertiger", "uo_uo_seiryu", "ryu_ryu_brachiosaurus", "ryu_ryu_pachycephalosaurus", "ryu_ryu_pteranodon", "aro_aro", "supa_supa", "batto_batto", "imu":      # silhueta própria (09/12/2026): `AkumaFormas`
			_giratorios.append_array(AkumaFormas.projetil(fruta, str(tecla), n, float(g.raio), _c1, _c2))
		_:
			var modelo := AkumaVisual.modelo(n, "riki_pedra", float(g.raio) * 1.1)
			if modelo != null:
				_giratorios.append(modelo)
			AkumaVisual.nuvem(n, 0.7, _c2, 22, false, 0.5, 0.2)
	return n


func _passo_projetil(dt: float) -> void:
	if _t < _atraso():
		if is_instance_valid(_junta):
			_junta.scale = Vector3.ONE * lerpf(0.2, 1.6, clampf(_t / maxf(_atraso(), 0.01), 0.0, 1.0))
			_junta.global_position = origem + dir * 1.4 + Vector3.UP * 1.6
		return
	if not _lancou:
		_lancar()
	for i in range(_projeteis.size() - 1, -1, -1):
		var p: Dictionary = _projeteis[i]
		var de: Vector3 = p.pos
		p.vel.y -= float(g.gravidade) * dt
		p.pos += p.vel * dt
		p.vida -= dt
		var no: Node3D = p.no
		if is_instance_valid(no):
			no.global_position = p.pos
			if (p.vel as Vector3).length_squared() > 0.01 and fruta == "mori_mori":
				no.look_at(p.pos + p.vel, Vector3.UP)
		if com_dano and g.has("atrai"):                                       # Yami X: a esfera suga quem está perto ENQUANTO voa
			for a in AkumaAcerto.perto(get_tree(), dono, p.pos, float(g.atrai[0])):
				AkumaAcerto.sugar(a, p.pos, float(g.atrai[1]), true)
		var q := PhysicsRayQueryParameters3D.create(de, p.pos, 1)
		if dono is CollisionObject3D:
			q.exclude = [dono.get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(q)
		var bateu := not hit.is_empty()
		if bateu:
			p.pos = hit.position
		elif com_dano and not AkumaAcerto.perto(get_tree(), dono, p.pos, float(g.raio)).is_empty():
			bateu = true
		if bateu or p.vida <= 0.0:
			_explodir(p.pos)
			if is_instance_valid(no):
				no.queue_free()
			_projeteis.remove_at(i)
	if _projeteis.is_empty():
		_encerrar(0.5)


func _explodir(onde: Vector3) -> void:
	var raio := float(g.explosao)
	AkumaVisual.estouro(get_tree(), onde, _c1, _c2, raio * 0.5, 36, 5.0 + raio)
	AkumaVisual.som(get_tree(), "impact", onde, _tom())
	_tremor([float(g.tremor[0]) * 1.4, 0.35] if g.has("tremor") else [])
	if not com_dano:
		return
	for a in AkumaAcerto.perto(get_tree(), dono, onde, raio):
		var de := Vector3.ZERO if fruta == "yami_yami" else onde
		AkumaAcerto.ferir(dono, a, float(g.dano), de, Vector3.ZERO, 0.4)
		if g.has("lento"):                                    # (09/12/2026) o projétil também trava: antes só investida e campo aplicavam o `lento` do golpe
			AkumaAcerto.lentidao(a, float(g.lento[0]), float(g.lento[1]))
			if fruta == "mero_mero":
				AkumaFormas.petrificar(a, float(g.lento[1]), _c1, _c2)
		if g.has("puxar"):
			AkumaAcerto.sugar(a, onde, float(g.puxar), true)                       # a esfera colapsa: junta tudo no centro
		if g.has("atirar"):
			AkumaAcerto.atirar(a, onde, float(g.atirar), 6.0)


func _aneis_do_uivo(boca: Vector3, frente: Vector3) -> void:
	var cena := get_tree().current_scene
	for k in 4:
		var toro := TorusMesh.new()
		toro.inner_radius = 0.9
		toro.outer_radius = 1.0
		var anel := MeshInstance3D.new()
		anel.mesh = toro
		anel.material_override = AkumaGolpe.material_vivo(Color(0.62, 0.76, 1.0), 1.3, 0.85)
		anel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cena.add_child(anel)
		anel.global_transform = Transform3D(Basis.looking_at(frente) * Basis(Vector3.RIGHT, PI * 0.5), boca)
		anel.scale = Vector3.ONE * 0.35
		var tw := anel.create_tween()
		tw.tween_interval(0.09 * k)
		tw.tween_property(anel, "scale", Vector3.ONE * (1.2 + 0.35 * k), 0.3)
		tw.parallel().tween_property(anel, "global_position", boca + frente * (1.0 + 0.7 * k), 0.3)
		tw.tween_callback(anel.queue_free)


# ====================================================================================================== CAMPO (C/V)
func _montar_campo() -> void:
	var raio := float(g.raio)
	var v := str(tecla) == "V"
	var h := dir
	h.y = 0.0
	h = h.normalized() if h.length_squared() > 0.001 else Vector3.FORWARD
	_centro = _chao(origem + h * float(g.frente))
	if fruta.begins_with("inu_inu") and not v:            # o uivo sai da boca: anéis de pé, abrindo para a frente
		_aneis_do_uivo(origem + Vector3.UP * 0.55 + h * 0.6, h)
	_altura = (2.6 if v else 1.4) if fruta == "yami_yami" else 0.0
	global_position = _centro
	if fruta != "mori_mori":                              # as árvores do Mori crescem cada uma no seu lugar (`_plantar_arvores`)
		_raiz.scale = Vector3.ONE * 0.15
		_raiz.create_tween().tween_property(_raiz, "scale", Vector3.ONE, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	if fruta == "yami_yami":
		var nucleo_r := raio * (0.16 if v else 0.14)
		var nucleo := AkumaVisual.esfera_negra(_raiz, nucleo_r, _c1)
		nucleo.position.y = _altura
		var acrecao := AkumaVisual.disco(_raiz, raio * 0.6, _c1, _c2, 2.6, 3.0, 0.22)
		acrecao.position.y = _altura
		acrecao.rotation_degrees = Vector3(0, 0, 18)
		_discos.append(acrecao)
		var chao := AkumaVisual.disco(_raiz, raio, _c1, _c2, 1.6, 5.0, 0.12)
		chao.position.y = 0.06
		_discos.append(chao)
		var modelo := AkumaVisual.modelo(_raiz, "yami_disco", nucleo_r * 1.6)
		if modelo != null:
			modelo.position.y = _altura
			_giratorios.append(modelo)
		var succao := AkumaVisual.nuvem(_raiz, raio * 0.85, _c1, 64, true, 1.0, 0.2)
		succao.position.y = _altura
	else:
		var chao2 := AkumaVisual.disco(_raiz, raio, _c1, _c2, 1.5, 6.0, 0.08)
		chao2.position.y = 0.06
		_discos.append(chao2)
		AkumaFormas.campo(fruta, str(tecla), _raiz, raio, _c1, _c2, _giratorios)
		if fruta == "mori_mori":
			_plantar_arvores(raio, v)
			AkumaVisual.nuvem(_raiz, raio * 0.7, _c1, 48, false, 1.6, 0.22)
	_tremor(g.get("tremor", []))
	AkumaVisual.onda(get_tree(), _centro, raio * 0.8, _c1, _c2, 0.6)


## Planta as árvores do Mori. C: uma árvore grande no centro da clareira e um anel de menores em volta. V: SÓ um anel (e um anel de fora), ao redor do jogador
## — o centro fica livre, senão a árvore nascia em cima dele. Cada uma brota do chão (escala em Y de 0 a 1, atrasada pela ordem) e fica de pé
## no solo real (`_chao`); a distância mínima ao centro (1,5 × a copa) impede o tronco de cair no jogador.
func _plantar_arvores(raio: float, v: bool) -> void:
	var lista: Array = []                                # {raio, ang, escala}
	if v:
		for i in 9:
			lista.append({"r": raio * 0.52, "a": TAU * (float(i) + _rng.randf_range(-0.2, 0.2)) / 9.0, "e": _rng.randf_range(1.3, 1.7)})
		for i in 11:
			lista.append({"r": raio * 0.86, "a": TAU * (float(i) + 0.5 + _rng.randf_range(-0.2, 0.2)) / 11.0, "e": _rng.randf_range(1.6, 2.1)})
	else:
		lista.append({"r": 0.0, "a": 0.0, "e": 1.45})
		for i in 5:
			lista.append({"r": raio * 0.68, "a": TAU * (float(i) + _rng.randf_range(-0.15, 0.15)) / 5.0, "e": _rng.randf_range(0.8, 1.05)})
	for k in lista.size():
		var it: Dictionary = lista[k]
		var pos := _centro + Vector3(cos(float(it.a)), 0.0, sin(float(it.a))) * float(it.r)
		pos = _chao(pos)
		var arv := AkumaVisual.modelo(self, "mori_arvore", float(it.e))
		if arv == null:
			continue
		arv.top_level = true
		arv.global_position = pos
		arv.rotation.y = _rng.randf() * TAU
		var alvo := arv.scale
		arv.scale = Vector3(alvo.x, 0.02, alvo.z)
		var t := arv.create_tween()
		t.tween_interval(0.05 * float(k))
		t.tween_property(arv, "scale", alvo, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		get_tree().create_timer(float(g.duracao) + 0.3).timeout.connect(arv.queue_free)


func _passo_campo(dt: float) -> void:
	var raio := float(g.raio)
	var dur := float(g.duracao)
	var nucleo := _centro + Vector3.UP * _altura
	if float(g.get("blocos", 0)) > 0.0 and _blocos_feitos < int(g.blocos) and _t >= _prox_bloco:       # em TODOS os peers (mesma semente)
		_prox_bloco = _t + 0.12
		var lote := maxi(1, int(g.blocos) / 25)
		_blocos_feitos += AkumaAcerto.arrancar_blocos(get_tree(), nucleo, raio, mini(lote, int(g.blocos) - _blocos_feitos), _rng, _cores_sugadas)
		if _blocos_feitos == 0 and _t > 0.6:
			_blocos_feitos = int(g.blocos)                                    # sem blocos por perto: não insiste
	if _t >= _prox_onda and fruta == "yami_yami":
		_prox_onda = _t + 0.9
		AkumaVisual.onda(get_tree(), _centro, raio * 0.7, _c1, _c2, 0.8)
	if _e_buraco_negro():
		_passo_buraco(nucleo, raio, dt)
	if com_dano:
		_tique -= dt
		var tique := _tique <= 0.0
		if tique:
			_tique = float(g.tique)
		for a in AkumaAcerto.alvos(get_tree(), dono):
			if AlvosDeGolpe.centro(a).distance_to(nucleo) > raio:
				continue
			if g.has("puxar") and (not _e_buraco_negro() or a.is_in_group("player")):
				AkumaAcerto.sugar(a, nucleo, float(g.puxar), true)
			if g.get("prender", false):
				AkumaAcerto.travar(a)
				if not AkumaGolpe.imune_a_prisao(a):
					PresoNoCombo.prender(a, float(g.tique) + 0.1)
			if g.has("lento") and tique:
				AkumaAcerto.lentidao(a, float(g.lento[0]), float(g.lento[1]))
				if fruta == "mero_mero":
					AkumaFormas.petrificar(a, float(g.lento[1]), _c1, _c2)
			if tique:
				var id := a.get_instance_id()
				var dano := AkumaRegras.permitido(float(_tomado.get(id, 0.0)), float(g.dano_tique), float(g.teto))
				_tomado[id] = float(_tomado.get(id, 0.0)) + dano
				AkumaAcerto.ferir(dono, a, dano, Vector3.ZERO, Vector3.ZERO, 0.2)
		if g.has("puxar"):
			AkumaAcerto.puxar_objetos(get_tree(), nucleo, raio, float(g.puxar))
	if _t >= dur - 0.4:
		for d in _discos:
			AkumaVisual.alfa(d, clampf((dur - _t) / 0.4, 0.0, 1.0))
	if _t >= dur:
		_fim_do_campo(nucleo)


func _fim_do_campo(nucleo: Vector3) -> void:
	if _e_buraco_negro():
		_limpar_buraco(true)
		_expulsar_fragmentos(nucleo)
		_explosao_do_buraco(nucleo)
	if g.has("fim_raio"):
		var fr := float(g.fim_raio)
		AkumaVisual.estouro(get_tree(), nucleo, _c1, _c2, fr * 0.45, 60, 7.0 + fr * 0.5)
		AkumaVisual.onda(get_tree(), _centro, fr * 1.3, _c1, _c2, 0.7)
		AkumaVisual.som(get_tree(), "impact", _centro, _tom())
		_tremor(g.get("tremor_fim", []))
		if com_dano and not _e_buraco_negro():
			for a in AkumaAcerto.perto(get_tree(), dono, nucleo, fr):
				AkumaAcerto.ferir(dono, a, float(g.fim_dano), nucleo, Vector3.ZERO, 0.5)
				AkumaAcerto.atirar(a, nucleo, 10.0, 6.0)
	_raiz.visible = false
	_encerrar(0.8)


func _e_buraco_negro() -> bool:
	return fruta == "yami_yami" and tecla == "C"


func _explosao_do_buraco(nucleo: Vector3) -> void:
	var onda := AkumaVisual.esfera_negra(self, 0.65, _c1)
	onda.global_position = nucleo
	var tween := onda.create_tween()
	tween.tween_property(onda, "scale", Vector3.ONE * 3.5, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(onda, "scale", Vector3.ONE * 0.02, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(onda.queue_free)


## Os blocos verdadeiros já são restaurados pela grade. Estes fragmentos mostram
## o que o campo engoliu saindo no estouro, sem criar blocos extras no mundo.
func _expulsar_fragmentos(nucleo: Vector3) -> void:
	for cor: Color in _cores_sugadas:
		var fragmento := MeshInstance3D.new()
		fragmento.name = "FragmentoEjetado"
		var caixa := BoxMesh.new()
		caixa.size = Vector3.ONE * _rng.randf_range(0.2, 0.55)
		fragmento.mesh = caixa
		var material := StandardMaterial3D.new()
		material.albedo_color = cor
		material.roughness = 1.0
		fragmento.material_override = material
		fragmento.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(fragmento)
		fragmento.global_position = nucleo
		var angulo := _rng.randf_range(0.0, TAU)
		var destino := nucleo + Vector3(cos(angulo), _rng.randf_range(0.2, 0.8), sin(angulo)) * _rng.randf_range(3.0, 8.0)
		var tween := fragmento.create_tween().set_parallel(true)
		tween.tween_property(fragmento, "global_position", destino, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(fragmento, "rotation", Vector3(_rng.randf_range(-6.0, 6.0), _rng.randf_range(-6.0, 6.0), _rng.randf_range(-6.0, 6.0)), 0.75)
		tween.tween_property(fragmento, "scale", Vector3.ZERO, 0.25).set_delay(0.5)


func _passo_buraco(nucleo: Vector3, raio: float, dt: float) -> void:
	var campo := get_instance_id()
	var alvos := AkumaAcerto.perto(get_tree(), dono, nucleo, raio)
	if not com_dano and get_tree().current_scene != null:
		var espelho := get_tree().current_scene.get_node_or_null("EspelhoDeEntidades")
		if espelho != null and espelho.has_method("alvos_visuais_de_combate"):
			for imagem in espelho.alvos_visuais_de_combate():
				if imagem is Node3D and is_instance_valid(imagem) and not alvos.has(imagem) and AlvosDeGolpe.distancia_ao_corpo(imagem, nucleo) <= raio:
					alvos.append(imagem)
	for alvo in alvos:
		# A rede mantém o movimento dos jogadores nas respectivas autoridades;
		# a captura integral aqui cobre inimigos e demais criaturas atacáveis.
		if not alvo.is_in_group("player") and com_dano:
			var captura := CapturaYami.tomar(alvo, dono, campo)
			if captura != null:
				var id := alvo.get_instance_id()
				if not _capturados_yami.has(id):
					var pos := alvo.global_position - nucleo
					_angulos_yami[id] = atan2(pos.z, pos.x) - _t * 0.8
				_capturados_yami[id] = alvo
		var distancia := AlvosDeGolpe.distancia_ao_corpo(alvo, nucleo)
		var intensidade := smoothstep(0.0, 1.0, clampf(_t / 0.65, 0.0, 1.0)) * lerpf(0.3, 1.0, 1.0 - clampf(distancia / raio, 0.0, 1.0))
		var visual := EspagueteYami.deformar(alvo, nucleo, intensidade, campo)
		if visual != 0:
			_visuais_yami[visual] = true
	if com_dano:
		for id in _capturados_yami.keys():
			var alvo: Variant = _capturados_yami[id]
			if not is_instance_valid(alvo):
				CapturaYami.soltar(id, campo, Vector3.ZERO)
				_capturados_yami.erase(id)
				_angulos_yami.erase(id)
				continue
			var captura := CapturaYami.tomar(alvo, dono, campo)
			if captura != null:
				var angulo := float(_angulos_yami[id]) + _t * 0.8
				var distancia := 1.6 + float(id % 3) * 0.12
				var horizonte := nucleo + Vector3(cos(angulo) * distancia, 0.0, sin(angulo) * distancia)
				captura.puxar_para(horizonte, float(g.puxar), dt)


func _limpar_buraco(explodir: bool) -> void:
	var campo := get_instance_id()
	for id in _visuais_yami:
		EspagueteYami.restaurar(id, campo)
	_visuais_yami.clear()
	for id in _capturados_yami:
		var alvo: Variant = _capturados_yami[id]
		var impulso := Vector3.ZERO
		if explodir and is_instance_valid(alvo):
			var direcao: Vector3 = alvo.global_position - _centro
			direcao.y = 0.0
			if direcao.length_squared() < 0.01:
				var angulo := float(id % 360) * TAU / 360.0
				direcao = Vector3(cos(angulo), 0, sin(angulo))
			impulso = direcao.normalized() * 10.0 + Vector3.UP * 6.0
		CapturaYami.soltar(id, campo, impulso)
	_capturados_yami.clear()
	_angulos_yami.clear()


func _exit_tree() -> void:
	_limpar_buraco(false)


# ====================================================================================================== PULSOS (C/V do Riki)
func _montar_pulsos() -> void:
	AkumaVisual.nuvem(_raiz, 0.9, _c1, 40, true, 0.5, 0.22)                    # a força se junta no corpo antes do golpe
	_raiz.position.y = 1.2


func _passo_pulsos(_dt: float) -> void:
	var lista: Array = g.pulsos
	if _pulso < lista.size() and _t >= float(lista[_pulso].t):
		_dar_pulso(lista[_pulso])
		_pulso += 1
	if _pulso >= lista.size() and _t >= float(lista[lista.size() - 1].t) + 0.9:
		_encerrar(0.2)


func _dar_pulso(p: Dictionary) -> void:
	var raio := float(p.raio)
	var chao := AkumaVisual.disco(self, raio * 0.9, _c2, _c1, 1.8, 9.0, 0.06)         # o chão racha: rachaduras em estrela
	chao.position.y = 0.08
	chao.global_position = _chao(origem) + Vector3.UP * 0.08
	chao.rotation.y = _rng.randf() * TAU
	_discos.append(chao)
	chao.create_tween().tween_method(func(v: float) -> void: AkumaVisual.alfa(chao, v), 1.0, 0.0, 1.0).set_delay(0.3)
	AkumaVisual.estouro(get_tree(), _chao(origem) + Vector3.UP * 0.4, _c1, _c2, raio * 0.35, 56, 9.0)
	AkumaVisual.onda(get_tree(), origem, raio * 1.1, _c1, _c2, 0.5)
	AkumaVisual.som(get_tree(), str(g.get("som", "impact")), origem, _tom())
	_tremor(p.get("tremor", []))
	if not com_dano:
		return
	for a in AkumaAcerto.perto(get_tree(), dono, origem, raio):
		AkumaAcerto.ferir(dono, a, float(p.dano), origem, Vector3.ZERO, 0.7)
		AkumaAcerto.atirar(a, origem, float(p.atirar), 6.5)
