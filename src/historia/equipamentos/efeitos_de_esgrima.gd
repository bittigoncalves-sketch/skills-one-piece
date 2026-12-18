class_name EfeitosDeEsgrima
extends Node3D
## SWORD TRAIL (rastro colado na lâmina, some logo) e SLASH VFX (arco luminoso exagerado, além da ponta) dos golpes da esgrima.
## Os dois saem das posições reais de `EspadaBase`/`EspadaPonta`, então acompanham qualquer lâmina e qualquer clipe.

const VIDA_DO_RASTRO := 0.16
const VIDA_DO_ARCO := 0.32
const SUBDIVISOES := 5              # a lâmina gira dezenas de graus por tick: sem isto o arco vira um polígono
## Meia espessura (m) do arco fora do plano do golpe (18/12/2026): chapado, visto de perfil pela 3ª pessoa, virava uma linha.
const MEIA_ESPESSURA := 0.3

var _arma: Node
var _jogador: Node3D
var _amostras: Array = []           # {base, ponta, t, corte}
var _relogio := 0.0
var _corte := 0                     # separa os golpes para o arco não ligar um no outro
var _ligado := false
var _malha := ImmediateMesh.new()
var _cor := Color(0.1, 0.9, 1.0)


func _ready() -> void:
	_arma = get_parent()
	_jogador = _arma.get_parent() as Node3D
	top_level = true
	global_transform = Transform3D.IDENTITY
	process_physics_priority = 110      # depois do animador
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_MIX      # somar luz (ADD) sumia contra o céu e a grama claros
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	var mi := MeshInstance3D.new()
	mi.mesh = _malha
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## A lâmina está num trecho de corte agora?
func _cortando() -> bool:
	var ex: ExecutorCorpoACorpo = _jogador.get("combate_direcional")
	if ex == null or ex.golpe_atual == null or not String(ex.golpe_atual.id).begins_with("esgrima_"):
		return false
	var t := float(ex.get("_t_acao"))
	var slot := String(ex.golpe_atual.id).trim_prefix("esgrima_").to_upper()
	if Esgrima.TECNICAS.has(slot):
		_cor = TecnicasDeEsgrima.ONDA[slot].luz
		for h: float in Esgrima.TECNICAS[slot].instantes:
			if t > h - 0.11 and t < h + 0.07:
				return true
		return false
	_cor = Color(0.1, 0.85, 1.0)
	return t > Esgrima.PREPARO_DO_CORTE - 0.08 and t < Esgrima.PREPARO_DO_CORTE + Esgrima.ATIVO_DO_CORTE + 0.05


func _physics_process(delta: float) -> void:
	_relogio += delta
	var cortando := _cortando()
	if cortando:
		var base: Vector3 = _arma.ponto(&"EspadaBase")
		var ponta: Vector3 = _arma.ponto(&"EspadaPonta")
		if base != Vector3.INF and ponta != Vector3.INF:
			if not _ligado:
				_corte += 1
			_amostras.append({"base": base, "ponta": ponta, "t": _relogio, "corte": _corte})
	_ligado = cortando
	while not _amostras.is_empty() and _relogio - float(_amostras[0].t) > VIDA_DO_ARCO:
		_amostras.pop_front()
	_desenhar()


func _desenhar() -> void:
	_malha.clear_surfaces()
	var fitas: Array = []           # [a0, a1, b0, b1, ca0, ca1, cb0, cb1]
	for i in range(1, _amostras.size()):
		var a: Dictionary = _amostras[i - 1]
		var b: Dictionary = _amostras[i]
		if a.corte != b.corte:
			continue
		var dir_a: Vector3 = a.ponta - a.base
		var dir_b: Vector3 = b.ponta - b.base
		var ant := [a.base, dir_a, float(a.t)]
		for k in range(1, SUBDIVISOES + 1):
			var u := float(k) / SUBDIVISOES
			var direcao := dir_a.normalized().slerp(dir_b.normalized(), u) * lerpf(dir_a.length(), dir_b.length(), u)
			var atual := [(a.base as Vector3).lerp(b.base, u), direcao, lerpf(a.t, b.t, u)]
			# rastro: da metade da lâmina à ponta, branco, curto
			_fita(fitas, ant, atual, 0.35, 1.1, VIDA_DO_RASTRO, Color(0.95, 1.0, 1.0), 0.15, 0.95)
			# arco exagerado: além da ponta, miolo branco e borda cheia na cor do golpe
			# seção em LOSANGO: duas folhas (uma para cada lado do plano do golpe) que se encontram por dentro e por fora
			var normal := (ant[1] as Vector3).cross((atual[0] as Vector3) + (atual[1] as Vector3) - (ant[0] as Vector3) - (ant[1] as Vector3))
			normal = normal.normalized() * MEIA_ESPESSURA if normal.length_squared() > 0.000001 else Vector3.ZERO
			for lado: Vector3 in [normal, -normal]:
				_fita(fitas, ant, atual, 0.85, 1.45, VIDA_DO_ARCO, Color(0.92, 1.0, 1.0), 0.45, 1.0, Vector3.ZERO, lado)
				_fita(fitas, ant, atual, 1.45, 2.15, VIDA_DO_ARCO, _cor, 1.0, 0.55, lado, Vector3.ZERO)
			ant = atual
	if fitas.is_empty():
		return
	_malha.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in fitas:
		_malha.surface_set_color(v[1])
		_malha.surface_add_vertex(v[0])
	_malha.surface_end()


## Um quadrilátero entre duas lâminas vizinhas, de `de` a `ate` (fração do comprimento; >1 passa da ponta). `sobe_de`/`sobe_ate` afastam cada
## borda do plano do golpe (volume).
func _fita(saida: Array, a: Array, b: Array, de: float, ate: float, vida: float, cor: Color, alfa_dentro: float, alfa_fora: float,
		sobe_de := Vector3.ZERO, sobe_ate := Vector3.ZERO) -> void:
	var fa := clampf(1.0 - (_relogio - float(a[2])) / vida, 0.0, 1.0)
	var fb := clampf(1.0 - (_relogio - float(b[2])) / vida, 0.0, 1.0)
	if fa <= 0.0 and fb <= 0.0:
		return
	var p := [
		[(a[0] as Vector3) + (a[1] as Vector3) * de + sobe_de, Color(cor, alfa_dentro * fa)],
		[(a[0] as Vector3) + (a[1] as Vector3) * ate + sobe_ate, Color(cor, alfa_fora * fa)],
		[(b[0] as Vector3) + (b[1] as Vector3) * ate + sobe_ate, Color(cor, alfa_fora * fb)],
		[(b[0] as Vector3) + (b[1] as Vector3) * de + sobe_de, Color(cor, alfa_dentro * fb)],
	]
	for i in [0, 1, 2, 0, 2, 3]:
		saida.append(p[i])
