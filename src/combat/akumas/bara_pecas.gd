extends RefCounted
## Peças do kit Bara Bara de 19/12 (`remaster/0.1/bara_bara/novo_kit`), tiradas do GLB do Codex. O GLB é uma coreografia com
## alvos e distâncias fixos; o jogo usa só as MALHAS e move cada uma por código (acerto, parede e mira de verdade).
## Frente das peças: +Z. Arte fora do git: sem o GLB os golpes ferem do mesmo jeito, só não desenham.

const CENA := "res://assets/models/frutas_codex/bara_bara.glb"
const CLIPE_DO_CANHAO := "bara_bara_C_Buggy_Ball"
const CANHAO_MONTADO := 0.83          # s do clipe C em que todas as peças já encaixaram
const BASE_DO_CANHAO := Vector3(0, 0, 2.0)

static var _malhas := {}              # nome do nó -> Mesh
static var _canhao: Array = []        # [Mesh, Transform3D em volta da base]
static var _lido := false


static func _carregar() -> void:
	if _lido or not ResourceLoader.exists(CENA):
		return
	_lido = true
	var cena: Node3D = (load(CENA) as PackedScene).instantiate()
	var tocadores := cena.find_children("*", "AnimationPlayer", true, false)
	var arvore := Engine.get_main_loop() as SceneTree
	arvore.root.add_child(cena)                  # o seek só aplica a pose com o nó na árvore
	if not tocadores.is_empty():
		var t: AnimationPlayer = tocadores[0]
		t.play(CLIPE_DO_CANHAO)
		t.seek(CANHAO_MONTADO, true)
	for m: MeshInstance3D in cena.find_children("*", "MeshInstance3D", true, false):
		var nome := str(m.name)
		_malhas[nome] = m.mesh
		for prefixo in ["C | Carreta", "C | Roda", "C | Tubo", "C | Cinta"]:
			if nome.begins_with(prefixo):
				var no := m.transform
				no.origin -= BASE_DO_CANHAO
				_canhao.append([m.mesh, no])
	arvore.root.remove_child(cena)
	cena.free()


## Uma cópia da peça `nome` ("Z | Meia-lua 01"), solta na origem. Sem arte: um nó vazio.
static func peca(nome: String, pai: Node3D, escala := 1.0) -> MeshInstance3D:
	_carregar()
	var m := MeshInstance3D.new()
	m.mesh = _malhas.get(nome)
	m.scale = Vector3.ONE * escala
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(m)
	return m


## As peças do canhão, cada uma já no lugar montado. Devolve os nós, para o golpe animar a montagem.
static func canhao(pai: Node3D) -> Array[MeshInstance3D]:
	_carregar()
	var saida: Array[MeshInstance3D] = []
	for p in _canhao:
		var m := MeshInstance3D.new()
		m.mesh = p[0]
		m.transform = p[1]
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pai.add_child(m)
		saida.append(m)
	return saida
