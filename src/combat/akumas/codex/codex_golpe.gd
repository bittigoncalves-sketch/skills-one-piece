class_name CodexGolpe
extends AkumaGolpe
## Técnica das frutas do Codex (18/12/2026): corpo e efeito são os clipes do Blender; o acerto vem de `g.codex` (números em `AkumaRegras`).
## Formas de acerto: "linha" (frente que avança), "arco" (leque), "area" (círculo, que pode estar à frente), "corvos" (bicadas em sequência), "forma" (F).

const CLIPE := "res://assets/animations/codex/%s_%s.res"
const POSE := "codex"
const ENTRADA_DA_FORMA := 1.0          # s de clipe até o corpo estar coberto

var _c: Dictionary
var _vis: CodexVisual
var _corpo: Animation
var _dur := 2.0
var _bicadas := 0
var _queimando := {}                   # alvo -> [fim, próximo pulso]
var _pecas: Array[Node3D] = []
var _forma_ligada := false
var _saindo := false
var _estagio := 1
var _avancado := false
var _porte := 1.0                      # corpo aumentado (Shiro, segundo estágio): só o desenho, a cápsula não muda


func _montar() -> void:
	_c = g.codex
	var forma := str(_c.forma) == "forma"
	var caminho := CLIPE % [fruta, tecla]
	_corpo = load(caminho) as Animation if ResourceLoader.exists(caminho) else null
	_dur = _corpo.length if _corpo != null else 2.0
	if dono.get("_yaw") != null:
		dono.set("_yaw", atan2(-dir.x, -dir.z))
	var anim := _animador()
	if anim != null and _corpo != null:
		anim.play_baked(_corpo, 1.0, 0.0, "", ENTRADA_DA_FORMA if forma else -1.0)
	dono.set_meta("custom_pose", POSE)
	_vis = CodexVisual.criar(self, fruta, tecla)
	_vis.posicionar(pes(), dir)
	ocupado_ate = ENTRADA_DA_FORMA if forma else float(_c.get("preso", 1.2))
	if not forma:
		firmar(ocupado_ate)


func _passo(dt: float) -> void:
	if str(_c.forma) == "forma":
		_passo_da_forma()
		return
	if t >= ocupado_ate:
		_largar_o_corpo()
	_avancar()
	_queimar()
	if str(_c.forma) == "corvos":
		_passo_dos_corvos()
	elif t >= float(_c.t0) and t <= float(_c.get("ate", _c.t1)):
		for a in _dentro():
			if primeira_vez(a, "golpe"):
				primeira_vez(a, "tique", float(_c.get("tique", -1.0)))
				_ferir(a, float(_c.dano), true)
			elif _c.has("tique") and primeira_vez(a, "tique", float(_c.tique)):
				_ferir(a, float(_c.dano_tique), false)
	if t >= _dur and _queimando.is_empty():
		encerrar(0.1)


## Quem está dentro da forma do golpe neste instante. A frente/raio cresce de t0 a t1, como no clipe.
func _dentro() -> Array[Node3D]:
	var cresce := clampf((t - float(_c.t0)) / maxf(float(_c.t1) - float(_c.t0), 0.01), 0.0, 1.0)
	match str(_c.forma):
		"linha":
			var de := origem + Vector3.UP * 1.0
			return alvos_na_linha(de, de + dir * lerpf(1.0, float(_c.alcance), cresce), float(_c.raio))
		"arco":
			return alvos_no_cone(origem, dir, float(_c.raio), float(_c.graus))
		"area":
			return alvos_perto((pes() if _c.has("avanco") else origem) + dir * float(_c.get("centro", 0.0)) + Vector3.UP,      # mergulho: a área é onde se emerge
				 lerpf(float(_c.raio) * 0.4, float(_c.raio), cresce))
	return []


## `avanco` = [de, ate, metros]: o corpo vai para a frente nesse trecho do clipe (mergulho, mordida).
func _avancar() -> void:
	if _avancado or not _c.has("avanco") or t < float(_c.avanco[0]):
		return
	_avancado = true
	var dur := maxf(float(_c.avanco[1]) - float(_c.avanco[0]), 0.05)
	mover(dir * float(_c.avanco[2]) / dur, dur)


func _ferir(a: Node3D, dano: float, primeiro: bool) -> void:
	# campo contínuo não empurra: o recuo do Minecraft tirava o alvo da área antes do pulso seguinte
	acertar(a, dano, Vector3.ZERO if _c.has("tique") else pes())
	if not primeiro:
		return
	if _c.has("lento"):
		AkumaAcerto.lentidao(a, float(_c.lento[0]), float(_c.lento[1]))
	if _c.has("empurra"):
		var fora := a.global_position - origem
		fora.y = 0.0
		empurrar(a, fora, float(_c.empurra))
	if _c.has("puxar"):                    # correntes: traz para perto, sem passar do usuário
		var para := origem - a.global_position
		para.y = 0.0
		empurrar(a, para, minf(float(_c.puxar), maxf(para.length() - 1.6, 0.0)), 0.35)
	if _c.has("prender"):
		prender(a, float(_c.prender))
	if _c.has("queimar"):
		_queimando[a] = [t + float(_c.queimar[1]), t + 0.5]


func acertar(alvo: Node3D, dano: float, de := Vector3.ZERO, extra: Dictionary = {}) -> void:
	super.acertar(alvo, dano * float(dono.get_meta("codex_forca", 1.0)), de, extra)


func _queimar() -> void:
	for a in _queimando.keys():
		var q: Array = _queimando[a]
		if not is_instance_valid(a) or t > float(q[0]):
			_queimando.erase(a)
		elif t >= float(q[1]):
			q[1] = float(q[1]) + 0.5
			acertar(a, float(_c.queimar[0]))


func _canal_voltou(_seg: float) -> void:
	_bicadas = 0
	_vis.pular_para(t)


func _passo_dos_corvos() -> void:
	while _bicadas < int(_c.n) and t >= float(_c.t0) + _bicadas * float(_c.passo):
		_bicadas += 1
		var perto: Node3D = null
		for a in alvos_no_cone(origem, dir, float(_c.alcance), float(_c.graus)):
			if perto == null or a.global_position.distance_to(origem) < perto.global_position.distance_to(origem):
				perto = a
		if perto != null:
			acertar(perto, float(_c.dano), pes())


# ------------------------------------------------------------------ F: forma que fica ligada
func _passo_da_forma() -> void:
	if _saindo:
		return
	_vis.posicionar(pes(), _frente_do_corpo())
	if not _forma_ligada and t >= ENTRADA_DA_FORMA:
		_forma_ligada = true
		_largar_o_corpo()
		dono.set_meta("akg_fator_andar", float(_c.get("andar", 1.0)))
		dono.set_meta("codex_defesa", float(_c.get("defesa", 1.0)))
		dono.set_meta("codex_forca", float(_c.get("forca", 1.0)))
		var modelo: Node3D = dono.call("modelo_visual") if dono.has_method("modelo_visual") else null
		_pecas = _vis.vestir(modelo, _corpo, float(_c.get("pose", ENTRADA_DA_FORMA)), float(_c.get("porte", 1.0)))
		if modelo != null and _c.has("porte"):
			_porte = float(_c.porte)
			modelo.scale *= _porte
	if _forma_ligada:
		_vis.manter(float(_c.get("pose", 1.0)), float(_c.get("volta", 2.2)))
		if t >= float(_c.dur):
			_desfazer()


func _desfazer() -> void:
	_saindo = true
	_tirar_bonus()
	_vis.pular_para(2.5)
	encerrar(0.5)


## Apertar F de novo desfaz a forma.
func repetir() -> bool:
	if str(_c.forma) != "forma" or not _forma_ligada or _saindo:
		return false
	if _c.has("estagio2") and _estagio == 1:          # Shiro: F de novo cresce para o Castelo Gigante; o terceiro desfaz
		_crescer()
		return true
	_desfazer()
	return true


func _crescer() -> void:
	_estagio = 2
	_tirar_bonus()
	_c = (_c.estagio2 as Dictionary).duplicate()
	_c.forma = "forma"
	t = 0.0
	var caminho := CLIPE % [fruta, "F2"]
	_corpo = load(caminho) as Animation if ResourceLoader.exists(caminho) else null
	var anim := _animador()
	if anim != null and _corpo != null:
		anim.play_baked(_corpo, 1.0, 0.0, "", ENTRADA_DA_FORMA)
	dono.set_meta("custom_pose", POSE)
	if is_instance_valid(_vis):
		_vis.queue_free()
	_vis = CodexVisual.criar(self, fruta, "F2")
	_vis.posicionar(pes(), _frente_do_corpo())


func _frente_do_corpo() -> Vector3:
	var modelo: Node3D = dono.call("modelo_visual") if dono.has_method("modelo_visual") else null
	return -modelo.global_basis.z if modelo != null else dir


func _animador() -> Node:
	var rig = dono.get("_rig")
	return rig.procedural() if rig != null and rig.has_method("procedural") else null


func _largar_o_corpo() -> void:
	if is_instance_valid(dono) and dono.get_meta("custom_pose", "") == POSE:
		dono.remove_meta("custom_pose")


func _tirar_bonus() -> void:
	for p in _pecas:
		if is_instance_valid(p):
			p.queue_free()
	_pecas.clear()
	if _porte != 1.0 and is_instance_valid(dono) and dono.has_method("modelo_visual") and dono.call("modelo_visual") != null:
		(dono.call("modelo_visual") as Node3D).scale /= _porte
		_porte = 1.0
	if _forma_ligada and is_instance_valid(dono):
		for m in ["akg_fator_andar", "codex_defesa", "codex_forca"]:
			if dono.has_meta(m):
				dono.remove_meta(m)
		_forma_ligada = false


func cancelar() -> void:
	var anim := _animador() if is_instance_valid(dono) else null
	if anim != null and dono.get_meta("custom_pose", "") == POSE:
		anim.play_baked(null)
	super.cancelar()


func _exit_tree() -> void:
	_largar_o_corpo()
	_tirar_bonus()
	super._exit_tree()
