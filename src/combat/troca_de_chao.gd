class_name TrocaDeChao
extends RefCounted
## Troca TEMPORÁRIA de blocos da grade voxel por uma técnica de fruta (09/12/2026): Mera C (blocos de FOGO no ar sobre o chão), Magu V (o chão vira LAVA).
## Mesmo molde do Ground Secco da Suna: guarda o original de cada célula e devolve depois — só se ainda for o bloco da técnica (se o jogador construiu/quebrou, não mexe).
## Só no servidor para dano; todos os peers veem os blocos porque a grade é replicada pelo próprio mundo (cada peer aplica a mesma troca pela mesma regra).
## GATILHO: se a grade passar a ter blocos pesados de efeito em número > ~2000 por técnica, trocar por `MultiMesh` em vez de blocos de verdade.

## Trocas com a devolução agendada: o `Callable` de um RefCounted NÃO o mantém vivo, e a técnica (dona da troca) some antes do prazo. Sem isto a lava/fogo ficaria para sempre.
static var _agendadas: Array[TrocaDeChao] = []

var grade: GradeVoxel
var tipo := 0                                  # bloco da técnica
var _originais := {}                           # Vector3i → bloco que estava ali
var _prazo := 0.0


func _init(g: GradeVoxel, bloco: int) -> void:
	grade = g
	tipo = bloco


## Colunas (x,z) em um disco de `raio` m ao redor de `centro`, da mais perto à mais longe: [[distância, ponto]...].
static func colunas(centro: Vector3, raio: float) -> Array:
	var lista: Array = []
	var n := int(ceil(raio / GradeVoxel.BLOCO))
	for cx in range(-n, n + 1):
		for cz in range(-n, n + 1):
			var p := centro + Vector3(cx * GradeVoxel.BLOCO, 0.0, cz * GradeVoxel.BLOCO)
			var d := Vector2(p.x - centro.x, p.z - centro.z).length()
			if d <= raio:
				lista.append([d, p])
	lista.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	return lista


## Troca o bloco mais alto da coluna (célula do TOPO) por `tipo`. Devolve a célula trocada ou SEM_BLOCO em y.
func trocar_topo(ponto: Vector3) -> Vector3i:
	var t := SunaAcerto.topo(grade, ponto)
	if t.y == SunaAcerto.SEM_BLOCO:
		return t
	var antes := grade.obter(t)
	if antes == GradeVoxel.AR or antes == tipo:
		return Vector3i(t.x, SunaAcerto.SEM_BLOCO, t.z)
	_originais[t] = antes
	grade.definir(t, tipo)
	return t


## Põe `tipo` na célula ACIMA do topo da coluna (bloco de fogo sobre o chão) se ela estiver vazia. Devolve a célula ou SEM_BLOCO em y.
func por_sobre_o_topo(ponto: Vector3) -> Vector3i:
	var t := SunaAcerto.topo(grade, ponto)
	if t.y == SunaAcerto.SEM_BLOCO:
		return t
	if grade.obter(t) == tipo:
		return Vector3i(t.x, SunaAcerto.SEM_BLOCO, t.z)                 # já é fogo (outra técnica igual): não empilha
	var acima := Vector3i(t.x, t.y + 1, t.z)
	if grade.obter(acima) != GradeVoxel.AR:
		return Vector3i(t.x, SunaAcerto.SEM_BLOCO, t.z)
	_originais[acima] = GradeVoxel.AR
	grade.definir(acima, tipo)
	return acima


func quantas() -> int:
	return _originais.size()


func celulas() -> Array:
	return _originais.keys()


## Programa a volta ao normal em `segundos` (uma vez; chamadas seguintes mantêm o primeiro prazo).
func devolver_em(arvore: SceneTree, segundos: float) -> void:
	if _prazo > 0.0:
		return
	_prazo = segundos
	_agendadas.append(self)
	arvore.create_timer(segundos).timeout.connect(devolver)


## Devolve tudo AGORA (idempotente). Se a célula já não é `tipo`, outra técnica ou o jogador mexeu: só atualiza o registro de reposição, sem desfazer a mudança dele.
func devolver() -> void:
	_agendadas.erase(self)
	if not is_instance_valid(grade):
		_originais.clear()
		return
	for c: Vector3i in _originais:
		if grade.obter(c) == tipo:
			grade.definir(c, int(_originais[c]))
		else:
			grade.atualizar_original_de_fruta(c, tipo, int(_originais[c]))
	_originais.clear()
