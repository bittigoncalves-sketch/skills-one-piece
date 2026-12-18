extends SceneTree
## Converte as 8 ações `Esgrima_*` do GLB (armadura do `Jogador_masculino`) em clipes do rig por nós do jogo:
## `assets/animations/esgrima_*.res`, com faixas `<Junta>:rotation`, `Weapon_R:rotation` (encaixe da espada) e `Corpo:queda` (quadril).
##   godot --headless --path . -s tools/bake_esgrima.gd
## Rodar de novo sempre que `remaster/.../esgrima.glb` for regerado.

const GLB := "res://remaster/personagem_base_de_esgrima/esgrima_basica/esgrima.glb"
const SAIDA := "res://assets/animations/esgrima_%s.res"
const Corpo := preload("res://src/player/corpo_historia.gd")
const FPS := 45.0
const CLIPES := {
	"Esgrima_01_Direita": "direita", "Esgrima_02_Esquerda": "esquerda", "Esgrima_03_De_Cima": "cima",
	"Esgrima_04_De_Baixo": "baixo", "Esgrima_Z_Corte_a_Distancia": "z", "Esgrima_X_Sequencia_de_Cortes": "x",
	"Esgrima_C_Corte_Gigante": "c", "Esgrima_V_Combo_Relampago": "v",
}

var _juntas: Array[Node3D] = []
var _rest_global := {}      # Node3D -> Basis no espaço do modelo
var _rest_origem := {}


func _initialize() -> void:
	_assar.call_deferred()


func _assar() -> void:
	var doc := GLTFDocument.new()
	var estado := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(GLB), estado) != OK:
		return _falhar("não li o GLB")
	var cena := doc.generate_scene(estado)
	root.add_child(cena)
	var esq: Skeleton3D = cena.find_children("*", "Skeleton3D", true, false)[0]
	var tocador: AnimationPlayer = cena.find_children("*", "AnimationPlayer", true, false)[0]

	var modelo: Node3D = Corpo.construir("masculino")["node"]
	root.add_child(modelo)
	_listar(modelo, modelo, Basis.IDENTITY, Vector3.ZERO)

	# Os golpes do GLB vão para +Z, o LADO DE TRÁS do esqueleto (o repouso olha para -Z, como no jogo). Espelhar frente/trás leva os
	# golpes para a frente sem trocar a mão da espada nem o lado de cada corte. Num rig refeito virado certo, isto vira `Basis.IDENTITY`.
	var frente := Basis.from_scale(Vector3(1, 1, -1))
	var pulso_glb := esq.get_bone_global_rest(esq.find_bone("Wrist_R")).origin
	var pulso: Node3D = modelo.find_child("Wrist_R", true, false)
	if signf(pulso_glb.x) != signf((_rest_origem[pulso] as Vector3).x):
		return _falhar("a mão direita trocou de lado no GLB: revisar o espelhamento")
	var escala: float = (_rest_origem[pulso] as Vector3).y / pulso_glb.y

	var pior_mao := 0.0
	for nome: String in CLIPES:
		if not tocador.has_animation(nome):
			return _falhar("falta a ação " + nome)
		var feito := _converter(tocador, esq, modelo, nome, frente, escala)
		var anim: Animation = feito[0]
		pior_mao = maxf(pior_mao, feito[1])
		var caminho := SAIDA % CLIPES[nome]
		if anim.get_track_count() < 14 or ResourceSaver.save(anim, caminho) != OK:
			return _falhar("clipe vazio ou não salvo: " + caminho)
		print(caminho, " ", snappedf(anim.length, 0.001), " s ", anim.get_track_count(), " faixas")
	print("Maior erro de posição da mão direita: %.3f m" % pior_mao)
	quit(0 if pior_mao < 0.08 else 1)


## Uma ação do GLB -> [clipe do rig por nós, pior erro da mão direita]. Também usada pelas frutas do Codex (`bake_frutas_codex.gd`).
func _converter(tocador: AnimationPlayer, esq: Skeleton3D, modelo: Node3D, nome: String, frente: Basis, escala: float) -> Array:
	var pior_mao := 0.0
	var origem := tocador.get_animation(nome)
	var anim := Animation.new()
	anim.length = origem.length
	var faixas := {}
	var anterior := {}
	tocador.play(nome)
	for q in roundi(origem.length * FPS) + 1:
		var t := minf(q / FPS, origem.length)
		tocador.seek(t, true)
		var giro := {}
		for osso in esq.get_bone_count():
			var d := esq.get_bone_global_pose(osso).basis * esq.get_bone_global_rest(osso).basis.inverse()
			giro[esq.get_bone_name(osso)] = d.orthonormalized()
		var global_atual := {}
		for junta in _juntas:
			var nome_junta := str(junta.name)
			var pai: Node3D = junta.get_parent()
			var base_pai: Basis = global_atual.get(pai, _rest_global.get(pai, Basis.IDENTITY))
			var alvo: Basis
			if nome_junta == "Weapon_R" and giro.has(nome_junta):
				# A lâmina do jogo cresce em +Y com o fio em -X; a do GLB aponta +Z com o fio em -Y no repouso.
				var lamina: Vector3 = frente * (giro[nome_junta] * Vector3.BACK)
				var fio: Vector3 = frente * (giro[nome_junta] * Vector3.DOWN)
				alvo = Basis(-fio, lamina, (-fio).cross(lamina)).orthonormalized()
			elif giro.has(nome_junta):
				alvo = frente * (giro[nome_junta] as Basis) * frente * (_rest_global[junta] as Basis)
			else:
				alvo = base_pai * junta.basis.orthonormalized()
			global_atual[junta] = alvo
			if not giro.has(nome_junta):
				continue
			var local := (base_pai.inverse() * alvo).orthonormalized()
			var euler := _continuo(local.get_euler(), anterior.get(nome_junta))
			anterior[nome_junta] = euler
			_chave(anim, faixas, nome_junta + ":rotation", t, euler)
		var quadril := esq.find_bone("Torso")
		var queda := frente * (esq.get_bone_global_pose(quadril).origin - esq.get_bone_global_rest(quadril).origin)
		_chave(anim, faixas, "Corpo:queda", t, queda * escala)
		pior_mao = maxf(pior_mao, _erro_da_mao(modelo, anim, t, esq, frente, escala))
	return [anim, pior_mao]


## Juntas (tudo que não é malha) em pré-ordem, com a pose de repouso no espaço do modelo.
func _listar(no: Node, modelo: Node3D, base: Basis, origem: Vector3) -> void:
	for filho in no.get_children():
		if not filho is Node3D:
			continue
		var n := filho as Node3D
		var b := base * n.basis
		var o := origem + base * n.position
		if not n is VisualInstance3D:
			_juntas.append(n)
			_rest_global[n] = b.orthonormalized()
			_rest_origem[n] = o
		_listar(n, modelo, b, o)


## Aplica a amostra num corpo montado e mede a distância da mão à do GLB (pega erro de convenção de eixos).
func _erro_da_mao(modelo: Node3D, anim: Animation, t: float, esq: Skeleton3D, frente: Basis, escala: float) -> float:
	var antes := {}
	for i in anim.get_track_count():
		var partes := String(anim.track_get_path(i)).split(":")
		var no: Node3D = modelo.find_child("Torso" if partes[0] == "Corpo" else partes[0], true, false)
		if no == null:
			continue
		antes.get_or_add(no, no.transform)
		if partes[1] == "rotation":
			no.rotation = anim.value_track_interpolate(i, t)
		elif partes[1] == "queda":
			no.position = (antes[no] as Transform3D).origin + anim.value_track_interpolate(i, t)
	var mao: Node3D = modelo.find_child("Wrist_R", true, false)
	var no_jogo := modelo.global_transform.affine_inverse() * mao.global_position
	var no_glb: Vector3 = frente * esq.get_bone_global_pose(esq.find_bone("Wrist_R")).origin * escala
	for no: Node3D in antes:
		no.transform = antes[no]
	return no_jogo.distance_to(no_glb)


func _chave(anim: Animation, faixas: Dictionary, caminho: String, t: float, valor: Vector3) -> void:
	if not faixas.has(caminho):
		var f := anim.add_track(Animation.TYPE_VALUE)
		anim.track_set_path(f, NodePath(caminho))
		faixas[caminho] = f
	anim.track_insert_key(faixas[caminho], t, valor)


## Euler equivalente mais próximo da chave anterior (senão a interpolação dá a volta longa).
func _continuo(e: Vector3, antes: Variant) -> Vector3:
	if antes == null:
		return e
	var a: Vector3 = antes
	var outro := Vector3(PI - e.x, e.y + PI, e.z + PI)
	var perto := func(v: Vector3) -> Vector3:
		return Vector3(a.x + wrapf(v.x - a.x, -PI, PI), a.y + wrapf(v.y - a.y, -PI, PI), a.z + wrapf(v.z - a.z, -PI, PI))
	var p: Vector3 = perto.call(e)
	var q: Vector3 = perto.call(outro)
	return p if p.distance_squared_to(a) <= q.distance_squared_to(a) else q


func _falhar(motivo: String) -> void:
	push_error(motivo)
	quit(1)
