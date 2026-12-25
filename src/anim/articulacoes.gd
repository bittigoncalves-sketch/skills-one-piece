class_name Articulacoes
extends Node
## JUNTAS das criaturas (22/12/2026, "garantir nos movimentos de todas as criaturas o movimento das articulações").
## Os modelos voxel têm o membro numa peça só. Aqui a malha é CORTADA no meio do membro (uma vez por malha, em cache), a metade
## de baixo vira filha de um pivô e o pivô dobra conforme a fase do membro-pai, que continua sendo do `AnimationPlayer`.
## A dobradiça fica na face de FORA da dobra (frente do joelho, trás do cotovelo): a metade de baixo entra na de cima, sem fresta.
## APARÊNCIA PROTEGIDA (dono, 22/12): em repouso o modelo é o mesmo de antes — mesmas posições, UV, cores e materiais; as tampas
## das bocas do corte ficam escondidas e a metade de baixo só afina (1%) enquanto a junta está dobrada.
## Só VISUAL: não lê nem muda velocidade, hitbox, dano ou tempo de golpe. Tabela modelo → juntas: docs/ARTICULACOES.md.

const PERTO := 18.0
const LONGE := 40.0
const PASSO_LONGE := 3

const DOBRA_VISIVEL := 0.02           # rad: abaixo disto a junta é "repouso" (tampas escondidas, sem afinar)
const MUITAS := 32                    # acima disto cada criatura atualiza a junta em quadros alternados (orçamento de CPU)
const COTOVELO_MAX := 2.2             # rad, só para a frente
const JOELHO_MAX := 1.9               # rad, só para trás
const SUAVIZA := 18.0                 # 1/s

## Membros por tipo: nó do modelo → [nome da junta, é braço]. `leg1..4`: quadrúpede de peças (Chouchou).
const MEMBROS := {
	"right_arm": ["JuntaCotovelo", true], "left_arm": ["JuntaCotovelo", true],
	"right_leg": ["JuntaJoelho", false], "left_leg": ["JuntaJoelho", false],
	"Perna_D": ["JuntaJoelho", false], "Perna_E": ["JuntaJoelho", false],          # gaivota pet
	"leg1": ["JuntaJoelho", false], "leg2": ["JuntaJoelho", false], "leg3": ["JuntaJoelho", false], "leg4": ["JuntaJoelho", false],
}

static var ligado := true
static var _cache := {}               # chave da malha → [de cima, de baixo] (ArrayMesh ou null)

var dono: Node3D = null
var modelo: Node3D = null
var juntas: Array[Dictionary] = []    # {membro, pivo, braco, alfa, vel, flex}
var _dono_antes := Vector3.INF
var _rapidez := 0.0
var _ap: AnimationPlayer = null
var _em_repouso := false
var _vez := 0
static var _seguinte := 0
static var _ativas := 0
var _acumulado := 0.0


## Corta os membros de `no_modelo` e anima as juntas. null = o modelo não tem membros de peça única (ossos: nada a fazer aqui).
static func instalar(quem: Node3D, no_modelo: Node3D) -> Articulacoes:
	if quem == null or no_modelo == null or no_modelo.has_meta("articulado"):
		return null
	var achadas: Array[Dictionary] = []
	for nome in MEMBROS:
		var membro := no_modelo.find_child(nome, true, false) as Node3D
		if membro == null:
			continue
		var no_modelo_q := _orientacao(membro, no_modelo)
		var pivo := _dividir(membro, MEMBROS[nome][0], MEMBROS[nome][1], no_modelo_q)
		if pivo != null:
			achadas.append({"membro": membro, "pivo": pivo, "base": pivo.basis,
				"pai": _orientacao(membro.get_parent() as Node3D, no_modelo), "repouso": membro.basis.orthonormalized(),
				"reto": no_modelo_q.is_equal_approx(Basis.IDENTITY),
				"braco": MEMBROS[nome][1], "alfa": INF, "vel": 0.0, "flex": 0.0})
	if achadas.is_empty():
		achadas = _dividir_ossos(no_modelo)
	achadas.append_array(_ossos_parados(no_modelo))
	if achadas.is_empty():
		return null
	no_modelo.set_meta("articulado", true)
	var a := Articulacoes.new()
	a.name = "Articulacoes"
	a.dono = quem
	a.modelo = no_modelo
	a.juntas = achadas
	a.process_priority = 100          # depois do AnimationPlayer: lê a pose do quadro
	quem.add_child(a)
	a.repousar()
	return a


# ------------------------------------------------------------------ corte

## Orientação em repouso de `no` no espaço do corpo (até o nó `body`, sem contar quem vira o modelo por fora). A Alvida
## tem os braços desenhados na horizontal e um pai girado 90°: sem isto o corte saía ao COMPRIDO do braço.
static func _orientacao(no: Node3D, no_modelo: Node3D) -> Basis:
	var b := Basis.IDENTITY
	while no != null and no != no_modelo and no.name != &"body":
		b = no.basis.orthonormalized() * b
		no = no.get_parent() as Node3D
	return b


## Devolve o pivô da junta, ou null se o membro não tem malha que atravesse o meio.
static func _dividir(membro: Node3D, nome_da_junta: String, braco: bool, q: Basis) -> Node3D:
	if membro.has_node(nome_da_junta):
		return null
	var pecas: Array[Dictionary] = []          # {no, para_membro, caixa}
	var itens: Array[Node3D] = []
	_coletar(membro, Transform3D.IDENTITY, pecas, itens)
	var em_pe := Transform3D(q, Vector3.ZERO)          # daqui em diante: eixos do corpo (membro apontando para baixo)
	for p in pecas:
		p["para_membro"] = em_pe * (p["para_membro"] as Transform3D)
		p["caixa"] = (p["para_membro"] as Transform3D) * (p["no"] as MeshInstance3D).mesh.get_aabb()
	var lo := INF
	var hi := -INF
	for p in pecas:
		lo = minf(lo, (p["caixa"] as AABB).position.y)
		hi = maxf(hi, (p["caixa"] as AABB).end.y)
	if hi - lo < 0.05:
		return null
	var meio := (lo + hi) * 0.5 + 0.0017          # fora de qualquer face de caixa (face sobre o plano abriria buraco)
	# Face da dobradiça: z das peças que atravessam o corte. Frente do modelo = −Z.
	var z0 := INF
	var z1 := -INF
	for p in pecas:
		var c := p["caixa"] as AABB
		if c.position.y < meio and c.end.y > meio:
			z0 = minf(z0, c.position.z)
			z1 = maxf(z1, c.end.z)
	if z0 == INF:                                # nada atravessa (peças empilhadas): usa o membro todo
		for p in pecas:
			z0 = minf(z0, (p["caixa"] as AABB).position.z)
			z1 = maxf(z1, (p["caixa"] as AABB).end.z)
	var ancora := Vector3(0.0, meio, z1 if braco else z0)
	var pivo := Node3D.new()
	pivo.name = nome_da_junta
	pivo.transform = Transform3D(q.inverse(), q.inverse() * ancora)
	membro.add_child(pivo)
	var para_pivo := Transform3D(Basis.IDENTITY, -ancora)
	var tampas: Array[Node3D] = []
	pivo.set_meta("tampas", tampas)
	for p in pecas:
		var mi := p["no"] as MeshInstance3D
		var t := p["para_membro"] as Transform3D
		var c := p["caixa"] as AABB
		if c.position.y >= meio - 0.01:
			continue                             # inteira em cima
		if c.end.y <= meio + 0.01:
			_mudar_de_pai(mi, pivo, para_pivo * t)
			continue
		var metades := _metades(mi, t, meio, ancora)
		for lado in 2:
			if metades[2 + lado] != null:
				var tampa := _copia_de(mi, str(mi.name) + ("_tampa_baixo" if lado == 1 else "_tampa"), metades[2 + lado])
				tampa.visible = false
				if lado == 1:
					pivo.add_child(tampa)
				else:
					mi.add_child(tampa)            # filha da peça: mesmo espaço e gira junto com o membro
				tampas.append(tampa)
		if metades[1] != null:
			var baixo := _copia_de(mi, str(mi.name) + "_baixo", metades[1])
			pivo.add_child(baixo)
		if metades[0] != null:
			for s in mi.get_surface_override_material_count():
				mi.set_surface_override_material(s, null)        # o material já está na superfície nova
			mi.mesh = metades[0]
	for item in itens:
		var t := item.transform
		var n := item.get_parent() as Node3D
		while n != membro:
			t = n.transform * t
			n = n.get_parent() as Node3D
		t = em_pe * t
		if t.origin.y < meio:
			_mudar_de_pai(item, pivo, para_pivo * t)
	return pivo


static func _copia_de(mi: MeshInstance3D, nome: String, malha: Mesh) -> MeshInstance3D:
	var novo := MeshInstance3D.new()
	novo.name = nome
	novo.mesh = malha
	novo.material_override = mi.material_override
	novo.layers = mi.layers
	novo.cast_shadow = mi.cast_shadow
	novo.visibility_range_end = mi.visibility_range_end
	return novo


## Malhas do membro (no espaço dele) e os nós de item na mão, que acompanham o antebraço inteiros.
static func _coletar(no: Node3D, acumulado: Transform3D, pecas: Array[Dictionary], itens: Array[Node3D]) -> void:
	for filho in no.get_children():
		var f := filho as Node3D
		if f == null:
			continue
		if str(f.name).begins_with("item") or str(f.name).begins_with("Arma_"):
			itens.append(f)
			continue
		var t := acumulado * f.transform
		_coletar(f, t, pecas, itens)
		var mi := f as MeshInstance3D
		if mi != null and mi.mesh != null:
			pecas.append({"no": mi, "para_membro": t, "caixa": t * mi.mesh.get_aabb()})
	# o próprio membro pode ser a malha (modelos sem sub-peças)
	var eu := no as MeshInstance3D
	if eu != null and acumulado == Transform3D.IDENTITY and MEMBROS.has(str(eu.name)) and eu.mesh != null:
		pecas.append({"no": eu, "para_membro": Transform3D.IDENTITY, "caixa": eu.mesh.get_aabb()})


static func _mudar_de_pai(no: Node3D, pai: Node3D, t: Transform3D) -> void:
	var dono_antigo := no.owner
	no.owner = null
	no.get_parent().remove_child(no)
	pai.add_child(no)
	no.owner = dono_antigo if dono_antigo != null and dono_antigo.is_ancestor_of(no) else null
	no.transform = t


static func _metades(mi: MeshInstance3D, para_membro: Transform3D, meio: float, ancora: Vector3) -> Array:
	var mats: Array = []
	for s in mi.mesh.get_surface_count():
		var m: Material = mi.get_surface_override_material(s)
		mats.append(m if m != null else mi.mesh.surface_get_material(s))
	var chave := [mi.mesh, mats, para_membro, snappedf(meio, 0.001)]
	if not _cache.has(chave):
		_cache[chave] = _cortar(mi.mesh, mats, para_membro, meio, ancora)
	return _cache[chave]


## [de cima, de baixo, tampa de cima, tampa de baixo] (de cima: espaço da peça; de baixo: espaço do pivô).
static func _cortar(malha: Mesh, mats: Array, para_membro: Transform3D, meio: float, ancora: Vector3) -> Array:
	var saidas: Array[ArrayMesh] = [ArrayMesh.new(), ArrayMesh.new(), ArrayMesh.new(), ArrayMesh.new()]
	var volta := para_membro.affine_inverse()
	var partes: Array = []
	var cortes: Array = []                       # arestas sobre o plano [a, b, superfície]
	for s in malha.get_surface_count():
		var arr := malha.surface_get_arrays(s)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var nrm: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
		var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var cor: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] != null else PackedColorArray()
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var total := idx.size() if not idx.is_empty() else v.size()
		var lados: Array = [[], []]              # vértices [pos (membro), normal, uv, cor]
		for i in range(0, total, 3):
			var tri: Array = []
			for k in 3:
				var j := idx[i + k] if not idx.is_empty() else i + k
				tri.append([para_membro * v[j],
					(para_membro.basis * nrm[j]).normalized() if not nrm.is_empty() else Vector3.ZERO,
					uv[j] if not uv.is_empty() else Vector2.ZERO,
					cor[j] if not cor.is_empty() else Color.WHITE])
			var antes := cortes.size()
			_recortar(tri, meio, lados, cortes)
			for c in range(antes, cortes.size()):
				cortes[c].append(s)
		partes.append([lados, not nrm.is_empty(), not uv.is_empty(), not cor.is_empty()])
	var tampas: Array = partes.map(func(_p): return [[], []])
	_fechar(cortes, tampas)
	var para_pivo := Transform3D(Basis.IDENTITY, -ancora)
	for s in partes.size():
		for grupo in 2:                          # 0 = peças, 1 = tampas
			var lados: Array = partes[s][0] if grupo == 0 else tampas[s]
			for lado in 2:
				_superficie(saidas[grupo * 2 + lado], lados[lado], mats[s], partes[s][1], partes[s][2], partes[s][3],
					volta if lado == 0 else para_pivo)
	var r: Array = []
	for m in saidas:
		r.append(m if m.get_surface_count() > 0 else null)
	return r


## Parte um triângulo no plano y = `meio`: lados[0] recebe o de cima, lados[1] o de baixo, `cortes` a aresta sobre o plano.
## Vértice = [posição, normal, …]; os campos além dos dois primeiros Vector são interpolados quando dá (ossos são copiados).
static func _recortar(tri: Array, meio: float, lados: Array, cortes: Array) -> void:
	for lado in 2:
		var sinal := 1.0 if lado == 0 else -1.0
		var poli: Array = []
		var no_plano: Array = []
		for k in 3:
			var a: Array = tri[k]
			var b: Array = tri[(k + 1) % 3]
			var da: float = (a[0].y - meio) * sinal
			var db: float = (b[0].y - meio) * sinal
			if da >= 0.0:
				poli.append(a)
				if da == 0.0:
					no_plano.append(a)
			if (da > 0.0 and db < 0.0) or (da < 0.0 and db > 0.0):
				var f := da / (da - db)
				var p: Array = a.duplicate()
				p[0] = (a[0] as Vector3).lerp(b[0], f)
				p[1] = (a[1] as Vector3).lerp(b[1], f)
				p[2] = (a[2] as Vector2).lerp(b[2], f)
				p[3] = (a[3] as Color).lerp(b[3], f)
				poli.append(p)
				no_plano.append(p)
		for k in range(1, poli.size() - 1):
			var area: Vector3 = (poli[k][0] - poli[0][0]).cross(poli[k + 1][0] - poli[0][0])
			if area.length_squared() > 1e-20:        # só a degenerada de verdade (lasca de 2 mm é aparência)
				lados[lado].append_array([poli[0], poli[k], poli[k + 1]])
		if lado == 0 and no_plano.size() == 2 and poli.size() >= 3:
			cortes.append(no_plano)


## Tampa as duas bocas do corte: cada aresta fecha um leque até o centro do seu CONTORNO ligado (um por caixa). Cada leque vai
## para a superfície de onde a aresta veio — uma caixa dividida em dois materiais continua fechada.
static func _fechar(cortes: Array, lados_por_superficie: Array) -> void:
	var grupo := {}                              # ponto → raiz do contorno
	var chaves: Array = []
	for c in cortes:
		var a: Vector3i = Vector3i((c[0][0] as Vector3 * 2000.0).round())
		var b: Vector3i = Vector3i((c[1][0] as Vector3 * 2000.0).round())
		chaves.append(a)
		grupo[_raiz(grupo, a)] = _raiz(grupo, b)
	var soma := {}
	var quantos := {}
	for i in cortes.size():
		var r: Vector3i = _raiz(grupo, chaves[i])
		soma[r] = (soma.get(r, Vector3.ZERO) as Vector3) + (cortes[i][0][0] as Vector3) + (cortes[i][1][0] as Vector3)
		quantos[r] = int(quantos.get(r, 0)) + 2
	var meio_de := {}
	for i in cortes.size():
		var c: Array = cortes[i]
		var r: Vector3i = _raiz(grupo, chaves[i])
		if not meio_de.has(r):
			var v: Array = (c[0] as Array).duplicate()   # cor lisa, a da borda
			v[0] = (soma[r] as Vector3) / float(quantos[r])
			meio_de[r] = v
		for lado in 2:
			var normal := Vector3.DOWN if lado == 0 else Vector3.UP
			var meio: Array = (meio_de[r] as Array).duplicate()
			var a: Array = (c[0] as Array).duplicate()
			var b: Array = (c[1] as Array).duplicate()
			for v in [meio, a, b]:
				v[1] = normal
				v[2] = meio_de[r][2]
			if meio.size() > 6:                          # pele: a tampa de baixo é remarcada junto com o resto do lado
				meio[6] = a[6]
			# No Godot a face da frente é a de sentido horário: o produto vetorial aponta contra a normal.
			var vira: bool = ((a[0] - meio[0]) as Vector3).cross(b[0] - meio[0]).dot(normal) > 0.0
			lados_por_superficie[c[2]][lado].append_array([meio, b, a] if vira else [meio, a, b])


static func _raiz(grupo: Dictionary, p: Vector3i) -> Vector3i:
	while grupo.has(p) and grupo[p] != p:
		grupo[p] = grupo.get(grupo[p], grupo[p])
		p = grupo[p]
	if not grupo.has(p):
		grupo[p] = p
	return p


static func _superficie(destino: ArrayMesh, lista: Array, mat: Material, com_normal: bool, com_uv: bool, com_cor: bool,
		t: Transform3D) -> void:
	if lista.is_empty():
		return
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var cor := PackedColorArray()
	for p in lista:
		v.append(t * (p[0] as Vector3))
		n.append((t.basis * (p[1] as Vector3)).normalized())
		uv.append(p[2])
		cor.append(p[3])
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	if com_normal:
		arr[Mesh.ARRAY_NORMAL] = n
	if com_uv:
		arr[Mesh.ARRAY_TEX_UV] = uv
	if com_cor:
		arr[Mesh.ARRAY_COLOR] = cor
	destino.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	destino.surface_set_material(destino.get_surface_count() - 1, mat)


# ------------------------------------------------------------------ corte em esqueleto (bichos com um osso por membro)

## Ossos de peça única → [é braço, sentido da dobra (+1 frente, −1 trás, 0 lateral/asa)].
const OSSOS := {
	"pata_fd": -1, "pata_fe": -1, "pata_td": 1, "pata_te": 1, "perna_d": -1, "perna_e": -1, "braco_d": 1, "braco_e": 1,
	"asa_d": 0, "asa_e": 0, "perna_d0": 0, "perna_d1": 0, "perna_d2": 0, "perna_e0": 0, "perna_e1": 0, "perna_e2": 0,
}


static func _dividir_ossos(no_modelo: Node3D) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	for no in no_modelo.find_children("*", "Skeleton3D", true, false):
		var esq := no as Skeleton3D
		var presentes: Array[String] = []
		for nome: String in OSSOS:
			if esq.find_bone(nome) >= 0 and esq.find_bone("junta_" + nome) < 0:
				presentes.append(nome)
		if presentes.is_empty():
			continue
		var frente := Vector3(0, 0, _frente_z(esq))
		for m in no_modelo.find_children("*", "MeshInstance3D", true, false):
			var mi := m as MeshInstance3D
			if mi.mesh == null or mi.get_node_or_null(mi.skeleton) != esq:
				continue
			var chave := [mi.mesh, "ossos"]
			if not _cache.has(chave):
				_cache[chave] = _cortar_pele(mi, esq, presentes, frente)
			var r: Dictionary = _cache[chave]
			if r.is_empty():
				continue
			var tampa := _copia_de(mi, str(mi.name) + "_tampa", r["tampa"])
			tampa.visible = false
			tampa.skin = r["pele"]
			mi.add_sibling(tampa)
			tampa.transform = mi.transform
			tampa.skeleton = tampa.get_path_to(esq) if tampa.is_inside_tree() else mi.skeleton
			for j: Dictionary in r["juntas"]:
				if esq.find_bone(j["nome"]) >= 0:
					continue
				esq.add_bone(j["nome"])
				var i := esq.get_bone_count() - 1
				esq.set_bone_parent(i, esq.find_bone(j["pai"]))
				esq.set_bone_rest(i, j["repouso"])
				esq.reset_bone_pose(i)
				saida.append({"membro": mi, "esq": esq, "osso": i, "pai": esq.find_bone(j["pai"]), "nome": j["pai"], "sentido": OSSOS[j["pai"]],
					"braco": str(j["pai"]).begins_with("braco"), "u": j["u"], "f": j["f"], "alfa": INF, "vel": 0.0, "flex": 0.0,
					"tampas": [tampa], "magro": _magro(esq, esq.find_bone(j["pai"]), j["u"])})
			mi.mesh = r["malha"]
			mi.skin = r["pele"]
	return saida


## Ossos que o esqueleto JÁ tem e nenhum clipe de andar/correr dobra: junta → [osso-pai, ponta]. Gorila-rei: antebraço reto na passada.
const PARADOS := {"forearm_L": ["upper_arm_L", "fist_L"], "forearm_R": ["upper_arm_R", "fist_R"]}


static func _ossos_parados(no_modelo: Node3D) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	for no in no_modelo.find_children("*", "Skeleton3D", true, false):
		var esq := no as Skeleton3D
		for nome: String in PARADOS:
			var i := esq.find_bone(nome)
			var pai := esq.find_bone(PARADOS[nome][0])
			var ponta := esq.find_bone(PARADOS[nome][1])
			if i < 0 or pai < 0 or ponta < 0:
				continue
			var u := (esq.get_bone_global_rest(ponta).origin - esq.get_bone_global_rest(i).origin).normalized()
			var cabeca := esq.find_bone("head")
			var z := 1.0 if cabeca < 0 or esq.get_bone_global_rest(cabeca).origin.z >= 0.0 else -1.0
			saida.append({"membro": esq, "esq": esq, "osso": i, "pai": pai, "nome": nome, "sentido": 1, "braco": true, "existente": true,
				"u": Vector3.DOWN, "f": Vector3(0, 0, z), "u_osso": u, "alfa": INF, "vel": 0.0, "flex": 0.0})
	return saida


## Escala de "1% mais fino" nos dois eixos que atravessam o membro (no espaço do osso novo, alinhado ao pai).
static func _magro(esq: Skeleton3D, pai: int, u: Vector3) -> Vector3:
	var no_osso := (esq.get_bone_global_rest(pai).basis.inverse() * u).abs()
	var escala := Vector3.ONE * 0.99
	escala[no_osso.max_axis_index()] = 1.0
	return escala


## Para que lado do eixo Z do esqueleto o bicho olha: onde está a cabeça.
static func _frente_z(esq: Skeleton3D) -> float:
	var c := esq.find_bone("cabeca")
	var b := esq.find_bone("corpo")
	if c < 0 or b < 0:
		return -1.0
	return 1.0 if esq.get_bone_global_rest(c).origin.z > esq.get_bone_global_rest(b).origin.z else -1.0


## Malha com os vértices da metade de baixo de cada membro presos a um osso novo. {} = nada a cortar.
static func _cortar_pele(mi: MeshInstance3D, esq: Skeleton3D, presentes: Array[String], frente: Vector3) -> Dictionary:
	var pele: Skin = mi.skin.duplicate() if mi.skin != null else esq.create_skin_from_rest_transforms()
	var binds := {}                      # nome do osso -> índice do bind
	var n_binds := pele.get_bind_count()
	for b in n_binds:
		var nome := String(pele.get_bind_name(b))
		if nome.is_empty():
			nome = esq.get_bone_name(pele.get_bind_bone(b))
		binds[nome] = b
	var superficies: Array = []
	for s in mi.mesh.get_surface_count():
		var arr := mi.mesh.surface_get_arrays(s)
		if arr[Mesh.ARRAY_BONES] == null:
			return {}
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var ossos: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var pesos: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var por := ossos.size() / v.size()
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var verts: Array = []
		for i in v.size():
			var dom := 0
			for k in por:
				if pesos[i * por + k] > pesos[i * por + dom]:
					dom = k
			verts.append([v[i],
				arr[Mesh.ARRAY_NORMAL][i] if arr[Mesh.ARRAY_NORMAL] != null else Vector3.UP,
				arr[Mesh.ARRAY_TEX_UV][i] if arr[Mesh.ARRAY_TEX_UV] != null else Vector2.ZERO,
				arr[Mesh.ARRAY_COLOR][i] if arr[Mesh.ARRAY_COLOR] != null else Color.WHITE,
				ossos.slice(i * por, (i + 1) * por), pesos.slice(i * por, (i + 1) * por), ossos[i * por + dom]])
		var tris: Array = []
		var total := idx.size() if not idx.is_empty() else v.size()
		for i in total:
			tris.append(verts[idx[i] if not idx.is_empty() else i])
		superficies.append({"tris": tris, "por": por, "mat": mi.get_active_material(s), "normal": arr[Mesh.ARRAY_NORMAL] != null,
			"uv": arr[Mesh.ARRAY_TEX_UV] != null, "cor": arr[Mesh.ARRAY_COLOR] != null, "tampas": []})
	var novas: Array = []
	for nome in presentes:
		if not binds.has(nome):
			continue
		var bind: int = binds[nome]
		var osso := esq.find_bone(nome)
		var repouso := esq.get_bone_global_rest(osso)
		var para_esq := repouso * pele.get_bind_pose(bind)
		var sentido: int = OSSOS[nome]
		# Quadro do membro: ele aponta para −Y e a dobra positiva vai para −Z.
		var u := Vector3.DOWN
		var f := frente * (1.0 if sentido >= 0 else -1.0)
		if sentido == 0:
			u = Vector3(1.0 if repouso.origin.x >= 0.0 else -1.0, 0, 0)
			f = Vector3.UP
		var quadro := Basis((-u).cross(-f), -u, -f).inverse()
		var para_quadro := Transform3D(quadro) * para_esq
		var caixa := AABB()
		var primeiro := true
		for sup in superficies:
			for vert in sup["tris"]:
				if vert[6] == bind:
					var p: Vector3 = para_quadro * (vert[0] as Vector3)
					caixa = AABB(p, Vector3.ZERO) if primeiro else caixa.expand(p)
					primeiro = false
		if primeiro or caixa.size.y < 0.02:
			continue
		var meio := caixa.get_center().y
		var ancora := Vector3(caixa.get_center().x, meio, caixa.position.z)
		var na_esq: Vector3 = Transform3D(quadro).affine_inverse() * ancora
		var global_novo := Transform3D(repouso.basis, na_esq)
		var bind_novo := pele.get_bind_count()
		pele.add_named_bind("junta_" + nome, global_novo.affine_inverse() * repouso * pele.get_bind_pose(bind))
		novas.append({"nome": "junta_" + nome, "pai": nome, "repouso": repouso.affine_inverse() * global_novo, "u": u, "f": f})
		var volta := para_quadro.affine_inverse()
		var cortes: Array = []
		var partidas: Array = []                 # por superfície: [triângulos intactos, lados]
		for n_sup in superficies.size():
			var saida: Array = []
			var lados: Array = [[], []]
			var tris: Array = superficies[n_sup]["tris"]
			for i in range(0, tris.size(), 3):
				if tris[i][6] != bind or tris[i + 1][6] != bind or tris[i + 2][6] != bind:
					saida.append_array([tris[i], tris[i + 1], tris[i + 2]])
					continue
				var tri: Array = []
				for k in 3:
					var vert: Array = tris[i + k].duplicate()
					vert[0] = para_quadro * (vert[0] as Vector3)
					vert[1] = (para_quadro.basis * (vert[1] as Vector3)).normalized()
					tri.append(vert)
				var antes := cortes.size()
				_recortar(tri, meio, lados, cortes)
				for c in range(antes, cortes.size()):
					cortes[c].append(n_sup)
			partidas.append([saida, lados])
		var tampas: Array = partidas.map(func(_p): return [[], []])
		_fechar(cortes, tampas)
		for n_sup in superficies.size():
			var sup: Dictionary = superficies[n_sup]
			var saida: Array = partidas[n_sup][0]
			var lados: Array = partidas[n_sup][1]
			for passada in 4:                    # peças (cima, baixo) e depois tampas (cima, baixo)
				var lado := passada % 2
				var destino: Array = saida if passada < 2 else sup["tampas"]
				for vert in (lados if passada < 2 else tampas[n_sup])[lado]:
					var novo: Array = vert.duplicate()
					novo[0] = volta * (vert[0] as Vector3)
					novo[1] = (volta.basis * (vert[1] as Vector3)).normalized()
					if lado == 1:
						var o := PackedInt32Array()
						var w := PackedFloat32Array()
						o.resize(sup["por"])
						w.resize(sup["por"])
						o[0] = bind_novo
						w[0] = 1.0
						novo[4] = o
						novo[5] = w
						novo[6] = -1
					destino.append(novo)
			sup["tris"] = saida
	if novas.is_empty():
		return {}
	return {"malha": _malha_de_pele(superficies, "tris"), "tampa": _malha_de_pele(superficies, "tampas"), "pele": pele, "juntas": novas}


static func _malha_de_pele(superficies: Array, chave: String) -> ArrayMesh:
	var malha := ArrayMesh.new()
	for sup in superficies:
		if (sup[chave] as Array).is_empty():
			continue
		var v := PackedVector3Array()
		var n := PackedVector3Array()
		var uv := PackedVector2Array()
		var cor := PackedColorArray()
		var ossos := PackedInt32Array()
		var pesos := PackedFloat32Array()
		for vert in sup[chave]:
			v.append(vert[0])
			n.append(vert[1])
			uv.append(vert[2])
			cor.append(vert[3])
			ossos.append_array(vert[4])
			pesos.append_array(vert[5])
		var arr: Array = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		if sup["normal"]:
			arr[Mesh.ARRAY_NORMAL] = n
		if sup["uv"]:
			arr[Mesh.ARRAY_TEX_UV] = uv
		if sup["cor"]:
			arr[Mesh.ARRAY_COLOR] = cor
		arr[Mesh.ARRAY_BONES] = ossos
		arr[Mesh.ARRAY_WEIGHTS] = pesos
		malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {},
			Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if sup["por"] == 8 else 0)
		malha.surface_set_material(malha.get_surface_count() - 1, sup["mat"])
	return malha


# ------------------------------------------------------------------ movimento

func _enter_tree() -> void:
	_ativas += 1
	_seguinte += 1
	_vez = _seguinte


func _exit_tree() -> void:
	_ativas -= 1


## Dobra atual (rad, sempre ≥ 0) por nome de membro: testes e depuração.
func flexoes() -> Dictionary:
	var r := {}
	for j in juntas:
		if is_instance_valid(j["membro"]):
			r[str(j["nome"]) if j.has("nome") else str((j["membro"] as Node3D).name)] = j["flex"]
	return r


func repousar() -> void:
	for j in juntas:
		j["alfa"] = INF
		if j.has("existente"):
			if j["flex"] > 0.0 and is_instance_valid(j["esq"]):
				(j["esq"] as Skeleton3D).reset_bone_pose(j["osso"])
			j["flex"] = 0.0
			continue
		_dobrar(j, 0.0)
	_dono_antes = Vector3.INF
	_rapidez = 0.0
	_em_repouso = true


func _dobrar(j: Dictionary, flex: float) -> void:
	j["flex"] = flex
	var dobrada := absf(flex) > DOBRA_VISIVEL
	var mudou: bool = dobrada != j.get("dobrada", false)
	j["dobrada"] = dobrada
	if j.has("esq"):
		var esq := j["esq"] as Skeleton3D
		if not is_instance_valid(esq):
			return
		# Dobra positiva leva a ponta (u) na direção f; o eixo é dado no espaço do osso-pai.
		var ponta: Vector3 = j["u_osso"] if j.has("u_osso") else j["u"]
		var eixo := esq.get_bone_global_rest(j["pai"]).basis.inverse() * ponta.cross(j["f"])
		var repouso := esq.get_bone_rest(j["osso"]).basis.get_rotation_quaternion()
		esq.set_bone_pose_rotation(j["osso"], Quaternion(eixo.normalized(), flex) * repouso)
		if j.has("magro") and mudou:
			esq.set_bone_pose_scale(j["osso"], j["magro"] if dobrada else Vector3.ONE)
			for t in j["tampas"]:
				if is_instance_valid(t) and dobrada:
					(t as Node3D).visible = true
				elif is_instance_valid(t) and not _alguma_dobrada(t):
					(t as Node3D).visible = false
		return
	var pivo := j["pivo"] as Node3D
	if not is_instance_valid(pivo):
		return
	# +X leva o que está abaixo do pivô para a FRENTE (−Z): cotovelo positivo, joelho negativo.
	var angulo: float = flex if j["braco"] else -flex
	if j["reto"] and not mudou:
		pivo.rotation.x = angulo                      # caminho barato: a escala já está certa
		return
	var fino := Vector3(0.99, 1.0, 0.99) if dobrada else Vector3.ONE
	pivo.basis = (j["base"] as Basis) * Basis(Vector3.RIGHT, angulo) * Basis.from_scale(fino)
	if mudou:
		for t in pivo.get_meta("tampas", []):
			if is_instance_valid(t):
				(t as Node3D).visible = dobrada


## A tampa de uma malha de pele é de todas as juntas dela: só some quando nenhuma está dobrada.
func _alguma_dobrada(tampa: Node3D) -> bool:
	for j in juntas:
		if j.has("tampas") and tampa in j["tampas"] and absf(j["flex"]) > DOBRA_VISIVEL:
			return true
	return false


func _process(delta: float) -> void:
	processar(delta, Engine.get_process_frames())


## O `_process` com o quadro de fora (o teste mede o custo por aqui, com o mesmo revezamento do jogo).
func processar(delta: float, quadro: int) -> void:
	if not ligado or not is_instance_valid(dono) or not is_instance_valid(modelo):
		return
	_acumulado += delta
	var cada := 2 if _ativas > MUITAS else 1      # sem câmera (testes)
	var cam := modelo.get_viewport().get_camera_3d()
	if cam != null:
		var d2 := cam.global_position.distance_squared_to(dono.global_position)
		if d2 > LONGE * LONGE:
			if not _em_repouso:
				repousar()
			_acumulado = 0.0
			return
		cada = PASSO_LONGE if d2 > PERTO * PERTO else _cada_quantos(quadro)
	if cada > 1 and (quadro + _vez) % cada != 0:
		return
	var passo := minf(_acumulado, 0.1)
	_acumulado = 0.0
	if modelo.is_visible_in_tree():
		avancar(passo)


static var _quadro := -1
static var _perto := 0
static var _perto_antes := 0


## Como em `VidaDoNpc.cada_quantos`: conta só quem está PERTO, e não todo mundo que está no mapa.
static func _cada_quantos(quadro: int) -> int:
	if quadro != _quadro:
		_quadro = quadro
		_perto_antes = _perto
		_perto = 0
	_perto += 1
	return clampi(1 + _perto_antes / 24, 1, PASSO_LONGE)


## Um passo sem revezamento (testes).
func avancar(delta: float) -> void:
	if delta <= 0.0:
		return
	_em_repouso = false
	# Preso ou petrificado: estátua na pose em que estava.
	if PresoNoCombo.preso(dono) or Time.get_ticks_msec() < int(dono.get_meta("pedra_ate", 0)):
		return
	var dt := delta * Lentidao.fator(dono) * TempoLocal.fator_de(dono)
	if dt <= 0.0:
		return
	var p := dono.global_position
	if _dono_antes != Vector3.INF and p.distance_to(_dono_antes) < 3.0:
		_rapidez = lerpf(_rapidez, Vector2(p.x - _dono_antes.x, p.z - _dono_antes.z).length() / dt, clampf(dt * 10.0, 0.0, 1.0))
	_dono_antes = p
	var corrida := clampf((_rapidez - 3.0) / 2.5, 0.0, 1.0)
	var filtro := clampf(dt * 14.0, 0.0, 1.0)
	var mola := clampf(dt * SUAVIZA, 0.0, 1.0)
	for j in juntas:
		if not is_instance_valid(j["membro"]):
			continue
		if j.has("existente") and not _em_passada():
			if j["flex"] > 0.0:
				j["flex"] = 0.0
				(j["esq"] as Skeleton3D).reset_bone_pose(j["osso"])
			continue
		var alfa := _balanco(j)
		var antes: float = j["alfa"]
		var vel := 0.0 if antes == INF else clampf(wrapf(alfa - antes, -PI, PI) / dt, -12.0, 12.0)
		j["alfa"] = alfa
		j["vel"] = lerpf(j["vel"], vel, filtro)
		var quer: float
		if j.has("esq") and j["sentido"] == 0:
			quer = clampf(-j["vel"] * 0.14, -0.8, 0.8)            # ponta da asa (e da pata do caranguejo) atrasa o batimento
		elif j["braco"]:
			quer = cotovelo(alfa, j["vel"], corrida)
		else:
			quer = joelho(alfa, j["vel"])
		var nova := lerpf(j["flex"], quer, mola)
		if absf(nova) < DOBRA_VISIVEL and absf(quer) < DOBRA_VISIVEL:
			nova = 0.0
		if absf(nova - j["flex"]) > 0.008 or (nova == 0.0 and j["flex"] != 0.0):
			_dobrar(j, nova)


## O clipe tocando é de andar ou correr?
func _em_passada() -> bool:
	if _ap == null:
		_ap = modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _ap == null:
		return false
	var nome := String(_ap.current_animation).to_lower()
	return "walk" in nome or "run" in nome


## Balanço do membro no corpo (rad): 0 = repouso para baixo (asa: na horizontal), + = para a frente (asa: para cima).
func _balanco(j: Dictionary) -> float:
	if not j.has("esq"):
		if j["reto"]:
			var reto := -(j["membro"] as Node3D).transform.basis.y
			return atan2(-reto.z, -reto.y)
		var p: Basis = j["pai"]
		var giro_no_corpo := p * (j["membro"] as Node3D).basis.orthonormalized() * (j["repouso"] as Basis).inverse() * p.inverse()
		var baixo := giro_no_corpo * Vector3.DOWN
		return atan2(-baixo.z, -baixo.y)
	var esq := j["esq"] as Skeleton3D
	var pai: int = j["pai"]
	var avo := esq.get_bone_parent(pai)
	var base := esq.get_bone_global_rest(avo).basis if avo >= 0 else Basis.IDENTITY
	var giro := base * Basis(esq.get_bone_pose_rotation(pai)) * esq.get_bone_rest(pai).basis.orthonormalized().inverse() * base.inverse()
	var u: Vector3 = j["u"]
	var dir := giro * u
	var f: Vector3 = j["f"]
	if j["sentido"] == -1:
		f = -f                       # o balanço é sempre medido para a FRENTE do bicho
	return atan2(dir.dot(f), dir.dot(u))


## Joelho: dobra na fase em que a perna passa para a frente (pé no ar) e arrasta um pouco quando fica para trás; reto no apoio.
static func joelho(alfa: float, vel: float) -> float:
	return clampf(maxf(vel, 0.0) * 0.24 + maxf(-alfa - 0.15, 0.0) * 0.45, 0.0, JOELHO_MAX)


## Cotovelo: recolhe quando o braço vai atrás (antecipação do soco), acompanha o balanço e estica quando o golpe para na frente.
## Braço erguido e parado (mira) fica reto. Correndo, o antebraço sobe.
static func cotovelo(alfa: float, vel: float, corrida: float) -> float:
	return clampf(maxf(-alfa - 0.1, 0.0) * 0.9 + absf(vel) * 0.13 + corrida * 0.9, 0.0, COTOVELO_MAX)
