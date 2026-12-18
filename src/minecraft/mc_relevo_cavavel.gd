class_name McRelevoCavavel
extends RefCounted
# ============================================================================
#  RELEVO CAVÁVEL (31/10/2026; reescrito sobre a GRADE DE BLOCOS em 11/11/2026, docs/MUNDO_VOXEL_PLANO.md, V2b) — as
#  crateras das técnicas do mod (`BlockDestroyAllDirection`: meteoro, tornado, relâmpago, buraco negro… ~10 ataques)
#  sobre o terreno das ilhas.
#
#  CRATERA QUE SE REFAZ: o buraco é real (visual e colisão) enquanto há jogador perto. A GradeVoxel repõe cada bloco quando
#  todos se afastam, preservando edições posteriores e usando a mesma regra das frutas nativas.
#
#  COMO: o terreno de cada ilha é uma `GradeVoxel` (blocos em seções 16³; o relevo em blocos gera as seções sob demanda).
#    1. `cavar(célula)` só ANOTA o bloco removido (o procedure chama uma vez por bloco, em qualquer ordem);
#    2. no fim do quadro cada bloco anotado vira ar na grade da ilha — só as seções tocadas são refeitas (malha E colisão,
#       numa thread; ~0,3 ms na thread principal numa cratera de 500 blocos, contra ~148 ms da colisão única de antes);
#    3. a grade registra o valor removido e gerencia a volta por distância, inclusive quem ficou dentro da cratera.
#  Agora há CAVERNAS de verdade: tirar um bloco do subsolo abre um buraco no subsolo (o modelo de alturas não deixava).
#
#  Limite conhecido (gatilho): construções/árvores sobre o relevo NÃO descem com ele; `RelevoEmBlocos.altura()` (animais, pomar,
#  spawn) continua lendo o terreno de BASE — numa cratera ainda aberta devolve a altura de antes.
# ============================================================================

var _mundo: McMundo
var _pendentes := {}                                 # Vector3i (bloco removido) → true


func _init(mundo: McMundo) -> void:
	_mundo = mundo


## O procedure removeu o bloco `c` (grade do mundo). Aplicado no fim do quadro.
func cavar(c: Vector3i) -> void:
	if _pendentes.is_empty() and _mundo != null and _mundo.arvore != null:
		_aplicar.call_deferred()
	_pendentes[c] = true


func _grades() -> Array[Node]:
	if _mundo == null or _mundo.arvore == null:
		return []
	return _mundo.arvore.get_nodes_in_group(GradeVoxel.GRUPO)


## A grade de terreno cuja coluna contém esta célula (null = fora de toda ilha). Sem isto `setBlock(air)` não tem o que cavar.
func ilha_em(c: Vector3i) -> GradeVoxel:
	for n in _grades():
		var g := n as GradeVoxel
		if g != null and g.gerador != null and g.gerador.contem_coluna(c):
			return g
	return null


## A grade diz se a célula tem bloco? 1 = sim, 0 = não, −1 = a célula não está em ilha nenhuma. Vem dos DADOS (não da física):
## é o que o procedure de destruição precisa para varrer o cubo sem uma consulta de colisão por bloco.
func terra_em(c: Vector3i) -> int:
	var g := ilha_em(c)
	if g == null:
		return -1
	return 1 if g.obter(c) != TiposDeBloco.AR else 0


func _aplicar() -> void:
	if _pendentes.is_empty():
		return
	var t_ap := Cronometro.ini()
	_aplicar_medido()
	Cronometro.fim(&"McMundo.relevo_aplicar", t_ap)


func _aplicar_medido() -> void:
	var por_grade := {}                              # GradeVoxel → Array[Vector3i]
	var sem_ilha := 0
	for c: Vector3i in _pendentes:
		var g := ilha_em(c)
		if g == null:
			sem_ilha += 1
			continue
		if g.obter(c) == TiposDeBloco.AR:
			continue
		if not por_grade.has(g):
			por_grade[g] = [] as Array[Vector3i]
		(por_grade[g] as Array[Vector3i]).append(c)
	_pendentes.clear()
	if sem_ilha > 0:
		Mc._falta("bloco", "cavar_fora_de_ilha")
	for g: GradeVoxel in por_grade:
		var celulas: Array[Vector3i] = por_grade[g]
		for c in celulas:
			g.destruir_por_fruta(c)


## Refeitura em curso ou pedida? (para os testes esperarem).
func ocupado() -> bool:
	if not _pendentes.is_empty():
		return true
	for n in _grades():
		var g := n as GradeVoxel
		if g != null and not g.pronto():
			return true
	return false
