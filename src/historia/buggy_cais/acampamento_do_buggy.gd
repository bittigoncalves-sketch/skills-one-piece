class_name AcampamentoDoBuggy
extends Node3D
# ============================================================================
#  ACAMPAMENTO DO BUGGY (27/11/2026) — a tripulação já está na praia quando a cena mostra o bando: o navio só atraca ao longe (sem desembarque: ele dava bugs de colisão/prancha).
#  Cada tripulante tem uma PRESENÇA: escorado numa palmeira, deitado, armando a barraca. Tudo em coordenadas LOCAIS à âncora do cais (mesmo espaço de `ChegadaDoBuggy`),
#  e o `centro` é o ÚNICO ponto a mover se o dono re-marcar o local no editor (cubo "aqui"): as poses são offsets em torno dele.
#  Quem decide a pose do Buggy é `ChegadaDoBuggy` (ele fica atrás da mesa); aqui ficam os outros + a barraca + as palmeiras.
#  GATILHO: se o acampamento passar de 5 tripulantes/props, mover os offsets para um Resource (`DadosDoAcampamento`).
# ============================================================================
enum Pose { ESCORADO, DEITADO, ARMANDO_BARRACA }

const PALMEIRA := "palmeira_adulta"
## offset (x oeste−, z) do `centro` e giro (graus, 0 = olhando para −X) de cada elemento fixo.
const OFFSET_BARRACA := Vector3(2.4, 0.0, 4.2)
const OFFSET_PALMEIRA_A := Vector3(2.0, 0.0, -4.6)
const OFFSET_PALMEIRA_B := Vector3(-1.0, 0.0, 6.4)
const INCLINACAO_ESCORADO := 9.0            # graus: o corpo recosta no tronco

var centro := Vector3.ZERO                  # chão, mundo (o ponto do Buggy na praia)
var _chegada: ChegadaDoBuggy
var _biblioteca: BibliotecaDeModelos
var _palmeiras: Array[Node3D] = []
var barraca: Node3D


func montar(chegada: ChegadaDoBuggy, biblioteca: BibliotecaDeModelos) -> void:
	name = "AcampamentoDoBuggy"
	_chegada = chegada
	_biblioteca = biblioteca
	_montar_palmeiras()
	_montar_barraca()
	visible = false


func _chao(offset: Vector3) -> Vector3:
	var p := centro + Vector3(offset.x, 0.0, offset.z)
	return Vector3(p.x, _chegada.chao(p.x, p.z), p.z)


func _montar_palmeiras() -> void:
	for off in [OFFSET_PALMEIRA_A, OFFSET_PALMEIRA_B]:
		var n: Node3D = null
		if _biblioteca != null and _biblioteca.tem(PALMEIRA):
			var cena := load(_biblioteca.caminho_do_arquivo(PALMEIRA)) as PackedScene
			if cena != null:
				n = cena.instantiate() as Node3D
		if n == null:
			continue
		n.name = "Palmeira%d" % _palmeiras.size()
		add_child(n)
		n.global_position = _chao(off)
		_palmeiras.append(n)


## Barraca em caixas (a estética do jogo): duas águas de lona (prisma) sobre o chão + um mastro lateral. Fica aberta para o lado do Buggy (−X, a vila).
func _montar_barraca() -> void:
	barraca = Node3D.new()
	barraca.name = "BarracaDoBando"
	var lona := StandardMaterial3D.new()
	lona.albedo_color = Color(0.74, 0.66, 0.5)
	var prisma := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(3.2, 1.9, 2.8)               # largura Z (a frente aberta olha para −X)
	prisma.mesh = pm
	prisma.material_override = lona
	prisma.position.y = 0.95
	prisma.rotation.y = PI / 2.0                    # o prisma corre ao longo de X; a cumeeira fica paralela ao eixo da praia
	barraca.add_child(prisma)
	var madeira := StandardMaterial3D.new()
	madeira.albedo_color = Color(0.4, 0.26, 0.13)
	for dz in [-1.3, 1.3]:
		var estaca := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.1, 2.0, 0.1)
		estaca.mesh = bm
		estaca.material_override = madeira
		estaca.position = Vector3(-1.5, 1.0, dz)
		barraca.add_child(estaca)
	add_child(barraca)
	barraca.global_position = _chao(OFFSET_BARRACA)


## Posição e orientação de cada pose, relativa ao acampamento. Devolve onde o ator foi posto.
func posicionar(no: Node3D, pose: Pose, indice: int) -> void:
	match pose:
		Pose.ESCORADO:
			var palm := _palmeiras[0].global_position if not _palmeiras.is_empty() else _chao(OFFSET_PALMEIRA_A)
			no.global_position = palm + Vector3(-0.75, 0.0, 0.0)      # na frente do tronco (lado da vila), de costas para ele
			no.rotation = Vector3(0.0, deg_to_rad(-40.0), 0.0)    # meio de lado, olhando para o mar
			no.rotation.z = deg_to_rad(INCLINACAO_ESCORADO)
		Pose.DEITADO:
			var base := _chao(Vector3(0.6 + 0.9 * indice, 0.0, -1.8 + 1.7 * indice))
			no.global_position = base + Vector3(0.0, 0.28, 0.0)
			no.rotation = Vector3(deg_to_rad(-90.0), deg_to_rad(90.0 + 25.0 * indice), 0.0)       # de costas no chão, a cabeça para o Buggy
		Pose.ARMANDO_BARRACA:
			no.global_position = _chao(OFFSET_BARRACA + Vector3(-2.3, 0.0, -0.9 + 1.8 * indice))
			no.rotation = Vector3(0.0, _olhar_para(no.global_position, barraca.global_position), 0.0)


## Giro em Y para o ator (frente = −Z) olhar para `alvo`.
static func _olhar_para(de: Vector3, alvo: Vector3) -> float:
	var d := alvo - de
	return atan2(-d.x, -d.z)
