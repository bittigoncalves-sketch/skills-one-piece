class_name MaguDominio
extends Node3D
## V — DOMÍNIO DE LAVA (09/12/2026; substitui o corpo de monstro). Uma onda de lava sai dos pés do Magu e vai a `DOMINIO_RAIO` m em `DOMINIO_ONDA` s: o chão do raio vira
## blocos de LAVA de verdade (grade voxel, via `TrocaDeChao`; volta ao normal `DOMINIO_VOLTA` s depois do fim) e quem está dentro — menos o dono e aliados — queima e fica lento
## enquanto o domínio durar. `com_dano` só no servidor (troca de blocos e dano); nos outros peers é só o visual (disco incandescente + luz).

var dono: Node3D
var com_dano := true
var raio_atual := 0.0
var _t := 0.0
var _tique := 0.0
var _tomado := {}
var _troca: TrocaDeChao
var _colunas: Array = []
var _prox := 0
var _disco: MeshInstance3D
var _luz: OmniLight3D
var _fx := 0.0


static func criar(quem: Node3D, dano: bool) -> MaguDominio:
	var d := MaguDominio.new()
	d.dono = quem
	d.com_dano = dano
	quem.get_tree().current_scene.add_child(d)
	return d


func _ready() -> void:
	if is_instance_valid(dono):
		global_position = dono.global_position
	_disco = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2.0, 2.0)
	_disco.mesh = q
	_disco.rotation_degrees.x = -90.0
	_disco.position.y = 0.06
	_disco.material_override = MaguVisual.brasa(5.0)
	_disco.scale = Vector3.ONE * 0.1
	add_child(_disco)
	_luz = OmniLight3D.new()
	_luz.light_color = Color(1.0, 0.45, 0.12)
	_luz.light_energy = 3.0
	_luz.omni_range = MaguRegras.DOMINIO_RAIO * 0.8
	_luz.position.y = 2.0
	add_child(_luz)
	if com_dano:
		var g := SunaAcerto.grade(get_tree(), global_position)
		var id := BlocosExtras.id_de("lava_viva")
		if g != null and id != 0:
			_troca = TrocaDeChao.new(g, id)
			_colunas = TrocaDeChao.colunas(global_position, MaguRegras.DOMINIO_RAIO)
			_troca.devolver_em(get_tree(), MaguRegras.DOMINIO_DURACAO + MaguRegras.DOMINIO_VOLTA)
	MaguVisual.som(get_tree(), "magu_corpo", global_position)


## Quantos blocos de lava existem agora (teste).
func blocos_de_lava() -> int:
	return 0 if _troca == null else _troca.quantas()


func _physics_process(dt: float) -> void:
	_t += dt
	raio_atual = MaguRegras.DOMINIO_RAIO * clampf(_t / MaguRegras.DOMINIO_ONDA, 0.0, 1.0)
	var some := 1.0 - clampf((_t - (MaguRegras.DOMINIO_DURACAO - 1.5)) / 1.5, 0.0, 1.0)
	_disco.scale = Vector3.ONE * maxf(raio_atual, 0.1)
	_luz.light_energy = 3.0 * some
	if com_dano:
		_converter()
		_queimar(dt)
	if _t >= MaguRegras.DOMINIO_DURACAO:
		queue_free()


## A onda troca o bloco de cima de cada coluna por lava, de dentro para fora.
func _converter() -> void:
	if _troca == null:
		return
	while _prox < _colunas.size() and float(_colunas[_prox][0]) <= raio_atual:
		_troca.trocar_topo(_colunas[_prox][1])
		_prox += 1


func _queimar(dt: float) -> void:
	_tique -= dt
	if _tique > 0.0 or not is_instance_valid(dono):
		return
	_tique = MaguRegras.DOMINIO_TIQUE
	for a in MaguAcerto.alvos(get_tree(), dono):
		var d := a.global_position - global_position
		var h := d.y
		d.y = 0.0
		# Está NA lava: dentro do raio já alcançado pela onda e perto do chão (até ~2,5 m de altura: o pulo não escapa na hora).
		if d.length() > raio_atual or h > 2.5 or h < -3.0:
			continue
		Lentidao.aplicar_local(a, MaguRegras.DOMINIO_LENTO, 0.8)
		var id := a.get_instance_id()
		var dano := MaguRegras.permitido(float(_tomado.get(id, 0.0)), MaguRegras.DOMINIO_DPS * MaguRegras.DOMINIO_TIQUE, MaguRegras.DOMINIO_TETO)
		_tomado[id] = float(_tomado.get(id, 0.0)) + dano
		MaguAcerto.ferir(dono, a, dano, global_position)
