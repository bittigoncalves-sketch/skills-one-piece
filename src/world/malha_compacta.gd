extends RefCounted
# ============================================================================
#  VÉRTICES COMPACTADOS SEM FRESTA (24/12/2026). A compressão do Godot guarda a posição em 16 bits por eixo DENTRO da caixa
#  da malha: cada malha arredonda de um jeito e o encaixe entre blocos abre. Aqui a caixa de quantização é fixada em
#  65535 × `passo` (dois vértices-âncora num triângulo degenerado, que não desenha nada) e todo vértice é levado antes a um
#  múltiplo de `passo`. O arredondamento passa a ser exato e igual entre malhas. `custom_aabb` devolve a caixa real ao descarte.
#  A sobra contra junções em T (`RelevoEmBlocos.SOBRA`) é arredondada PARA FORA, senão sumiria.
#  Só a malha visível passa por aqui: a colisão continua com os triângulos originais.
# ============================================================================

const NA_GRADE := 0.02          # em passos: erro de float num vértice que já estava na grade


## Acrescenta `arrays` como superfície compactada em `m`. `passo` é o desejado; dobra até a malha caber nos 16 bits.
static func superficie(m: ArrayMesh, arrays: Array, passo: float) -> void:
	aplicar(m, preparar(arrays, passo))


static func aplicar(m: ArrayMesh, pronto: Array) -> void:
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, pronto[0], [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	m.custom_aabb = pronto[1]


## A conta toda, só com dados (pode rodar numa thread): [arrays com os vértices na grade e as âncoras, caixa real].
static func preparar(arrays: Array, passo: float) -> Array:
	var v: PackedVector3Array = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
	var menor := v[0]
	var maior := v[0]
	for p in v:
		menor = menor.min(p)
		maior = maior.max(p)
	var caixa := AABB(menor, maior - menor)
	while caixa.size[caixa.get_longest_axis_index()] + passo * 4.0 > 65535.0 * passo:
		passo *= 2.0
	# Arredonda em bloco (operações de vetor, sem chamada por vértice): a até `NA_GRADE` da grade fica nela; a sobra vai para fora.
	var inverso := 1.0 / passo
	var meio := Vector3.ONE * 0.5
	var folga := Vector3.ONE * NA_GRADE
	for k in v.size():
		var q := v[k] * inverso
		var perto := q.round()
		var sobra := q - perto
		if absf(sobra.x) > folga.x or absf(sobra.y) > folga.y or absf(sobra.z) > folga.z:
			var baixo := q.floor()
			var f := q - baixo
			if absf(sobra.x) > NA_GRADE: perto.x = baixo.x + (1.0 if f.x < meio.x else 0.0)
			if absf(sobra.y) > NA_GRADE: perto.y = baixo.y + (1.0 if f.y < meio.y else 0.0)
			if absf(sobra.z) > NA_GRADE: perto.z = baixo.z + (1.0 if f.z < meio.z else 0.0)
		v[k] = perto * passo
	# O Godot TRUNCA ao quantizar: um quarto de passo de folga, senão o erro de float derruba o vértice um degrau.
	var canto := (menor * inverso).floor() * passo - Vector3.ONE * (passo * 2.25)
	var oposto := canto + Vector3.ONE * (65535.0 * passo)
	var usados := v.size()
	v.append_array(PackedVector3Array([canto, oposto, oposto]))
	var saida := arrays.duplicate()
	saida[Mesh.ARRAY_VERTEX] = v
	var n: PackedVector3Array = (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate()
	n.append_array(PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP]))
	saida[Mesh.ARRAY_NORMAL] = n
	if arrays[Mesh.ARRAY_COLOR] != null:
		var c: PackedColorArray = (arrays[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate()
		c.append_array(PackedColorArray([Color.BLACK, Color.BLACK, Color.BLACK]))
		saida[Mesh.ARRAY_COLOR] = c
	if arrays[Mesh.ARRAY_INDEX] != null:
		var i: PackedInt32Array = (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).duplicate()
		i.append_array(PackedInt32Array([usados, usados + 1, usados + 2]))
		saida[Mesh.ARRAY_INDEX] = i
	return [saida, caixa.grow(passo)]
