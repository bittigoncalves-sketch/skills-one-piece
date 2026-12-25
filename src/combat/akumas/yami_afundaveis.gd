class_name YamiAfundaveis
extends RefCounted
## Animais e plantas dentro do Pântano Negro (D3 do plano de 09/12/2026, decisão do dono): AFUNDAM com a massa e, na liberação, sobem; as plantas ficam
## ocultas e sem colisão por `restaura_s` (30 s) e então voltam INTACTAS ao ponto original. Roda em todos os peers (visual) — o movimento/gravidade/impulso dos animais
## é do servidor (`YamiPantano`). `AlvosDeGolpe.todos` não enxerga animais nem plantas; aqui elas entram pelos grupos `animais` e `vegetacao_coletavel`, só para o Pântano.
##   Animais:  só o `_visual` desce (0,6 m/s até 3 m) e encolhe; a física/vida ficam intactas. NÃO sofrem dano de pressão (não morrem por causa do golpe). Animal montado fica de fora.
##   Plantas:  só o `Modelo` desce (1,3 m/s até 2,5 m); estado da planta (vida, derrubada, regeneração) não é tocado; planta já derrubada é ignorada.
## Teto de nós animados por vez: `MAX_ANIMADOS` (as demais ficam como estão).

## Quanto as plantas ficam ausentes (decisão do dono, 09/12/2026: 30 s). `static var` só para o teste encurtar.
static var restaura_s := 30.0
const RESTAURA_PADRAO_S := 30.0
const MAX_ANIMADOS := 40
const VEL_ANIMAL := 0.6
const FUNDO_ANIMAL := 3.0
const VEL_PLANTA := 1.3
const FUNDO_PLANTA := 2.5

var _animais := {}               # instance_id -> {visual, base: Transform3D, entrada: float}
var _plantas := {}               # instance_id -> {planta, modelo, base: Transform3D, entrada: float}


static func animal_afundavel(a: Node) -> bool:
	if not is_instance_valid(a) or not (a is Node3D) or a.get("health") == null or float(a.get("health")) <= 0.0:
		return false
	if a.has_meta("cavaleiro") or (a.get("montaria") != null and is_instance_valid(a.get("montaria"))):
		return false
	return a.get("_visual") is Node3D


static func planta_afundavel(p: Node) -> bool:
	return is_instance_valid(p) and p is Node3D and p.get("corpo") is StaticBody3D and not bool(p.get("derrubada")) and p.get("_modelo") is Node3D


## Chamada a cada quadro físico pela massa: registra quem entrou no raio e afunda quem está dentro.
func atualizar(arvore: SceneTree, centro: Vector3, raio: float, agora: float, dentro := Callable()) -> void:
	for a in arvore.get_nodes_in_group("animais"):
		var id := a.get_instance_id()
		if not _animais.has(id):
			if _animais.size() + _plantas.size() >= MAX_ANIMADOS or not animal_afundavel(a) or not _dentro(a, centro, raio, dentro):
				continue
			var visual := a.get("_visual") as Node3D
			_animais[id] = {"visual": visual, "base": visual.transform, "entrada": agora}
		var r: Dictionary = _animais[id]
		if is_instance_valid(r.visual):
			_aplicar(r.visual, r.base, minf((agora - r.entrada) * VEL_ANIMAL, FUNDO_ANIMAL), FUNDO_ANIMAL)
	for p in arvore.get_nodes_in_group("vegetacao_coletavel"):
		var id := p.get_instance_id()
		if not _plantas.has(id):
			if _animais.size() + _plantas.size() >= MAX_ANIMADOS or not planta_afundavel(p) or not _dentro(p, centro, raio, dentro):
				continue
			var modelo := p.get("_modelo") as Node3D
			_plantas[id] = {"planta": p, "modelo": modelo, "base": modelo.transform, "entrada": agora}
		var q: Dictionary = _plantas[id]
		if is_instance_valid(q.modelo):
			_aplicar(q.modelo, q.base, minf((agora - q.entrada) * VEL_PLANTA, FUNDO_PLANTA), FUNDO_PLANTA)


## `dentro` (opcional) substitui o círculo: o Pântano passa a checagem por colunas de blocos infectados.
func _dentro(n: Node3D, centro: Vector3, raio: float, dentro := Callable()) -> bool:
	if dentro.is_valid():
		return bool(dentro.call(n.global_position))
	return Vector2(n.global_position.x - centro.x, n.global_position.z - centro.z).length() <= raio


## Desce em Y (espaço do pai) e encolhe até 40 % no fundo.
func _aplicar(no: Node3D, base: Transform3D, fundo: float, maximo: float) -> void:
	var k := clampf(fundo / maximo, 0.0, 1.0)
	var t := base
	t.origin.y -= fundo
	t.basis = base.basis.scaled(Vector3.ONE * lerpf(1.0, 0.4, k))
	no.transform = t


## Liberação: os animais voltam à pose (sobem num tween curto); as plantas sobem, somem, perdem a colisão e voltam sozinhas depois de 30 s.
func liberar(arvore: SceneTree) -> void:
	for id in _animais:
		var r: Dictionary = _animais[id]
		if is_instance_valid(r.visual):
			var v: Node3D = r.visual
			var tw := v.create_tween()
			tw.tween_property(v, "transform", r.base, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for id in _plantas:
		var q: Dictionary = _plantas[id]
		if not is_instance_valid(q.planta) or not is_instance_valid(q.modelo):
			continue
		_ocultar_planta(q.planta, q.modelo, q.base)
		arvore.create_timer(restaura_s).timeout.connect(_restaurar_planta.bind(q.planta, q.modelo, q.base, int(q.planta.get("_camada")), int(q.planta.get("_mascara"))))
	_animais.clear()
	_plantas.clear()


func _ocultar_planta(planta: Node, modelo: Node3D, base: Transform3D) -> void:
	var corpo := planta.get("corpo") as StaticBody3D
	corpo.set_deferred("collision_layer", 0)
	corpo.set_deferred("collision_mask", 0)
	var sensor: Variant = planta.get("_sensor")
	if sensor is StaticBody3D and is_instance_valid(sensor):
		(sensor as StaticBody3D).set_deferred("collision_layer", 0)
	var tw := modelo.create_tween()
	tw.tween_property(modelo, "transform:origin:y", base.origin.y + 12.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		if is_instance_valid(modelo):
			modelo.visible = false)


## Volta intacta: a pose original, a visibilidade e a colisão EXATAS de antes. Se a planta foi derrubada/regenerada nesse meio-tempo (não deveria: estava sem colisão),
## a pose original só é reposta quando ela não estiver derrubada.
static func _restaurar_planta(planta: Node, modelo: Node3D, base: Transform3D, camada: int, mascara: int) -> void:
	if not is_instance_valid(planta) or not is_instance_valid(modelo):
		return
	if bool(planta.get("derrubada")):
		return
	modelo.transform = base
	modelo.visible = true
	var corpo := planta.get("corpo") as StaticBody3D
	if corpo != null:
		corpo.set_deferred("collision_layer", camada)
		corpo.set_deferred("collision_mask", mascara)
	var sensor: Variant = planta.get("_sensor")
	if sensor is StaticBody3D and is_instance_valid(sensor):
		(sensor as StaticBody3D).set_deferred("collision_layer", int(planta.get("CAMADA_COLETA")) if planta.get("CAMADA_COLETA") != null else (1 << 21))


## Saída de emergência (o nó da massa saiu da árvore sem liberar): devolve animais e já agenda as plantas.
func devolver_tudo(arvore: SceneTree) -> void:
	for id in _animais:
		var r: Dictionary = _animais[id]
		if is_instance_valid(r.visual):
			(r.visual as Node3D).transform = r.base
	_animais.clear()
	for id in _plantas:
		var q: Dictionary = _plantas[id]
		if is_instance_valid(q.modelo):
			(q.modelo as Node3D).transform = q.base
	_plantas.clear()
