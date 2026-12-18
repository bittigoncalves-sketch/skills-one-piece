class_name MaguAcerto
extends RefCounted
## Quem a Magu Magu pode ferir e como (molde de `HieAcerto`): alvos atacáveis (sem fogo amigo) e dano por `CombatResolver` — SÓ no servidor.


static func alvos(arvore: SceneTree, autor: Node) -> Array[Node3D]:
	var saida: Array[Node3D] = []
	for a in AlvosDeGolpe.todos(arvore):
		if a is Node3D and MundoMinePiece.atacavel(autor, a) and not CombatResolver.e_fogo_amigo(a, autor):
			saida.append(a as Node3D)
	return saida


## Alvos cujo CORPO está a menos de `raio` do ponto.
static func perto(arvore: SceneTree, autor: Node, ponto: Vector3, raio: float) -> Array[Node3D]:
	var saida: Array[Node3D] = []
	for a in alvos(arvore, autor):
		if AlvosDeGolpe.distancia_ao_corpo(a, ponto) <= raio:
			saida.append(a)
	return saida


## Dano com empurrão. Cada chamada é uma conjuração própria (o teto por alvo é de quem chama).
static func ferir(autor: Node, alvo: Node3D, dano: float, de: Vector3, empurrao := Vector3.ZERO) -> void:
	if not is_instance_valid(alvo) or dano <= 0.0:
		return
	dano *= FatorDeTecnica.de(autor)                       # técnica acompanha o nível (09/12/2026)
	var spec := DamageSpec.avulso(dano).para_cast()
	CombatResolver.aplicar(alvo, dano, spec.cast_id, 0.0, de, empurrao, 0.3, 0.0, false, null, autor)
	CombatResolver.encerrar(spec.cast_id)


## Empurrão para fora de `centro` (horizontal) com a elevação padrão.
static func empurrao_de(alvo: Node3D, centro: Vector3, forca: float) -> Vector3:
	var d := alvo.global_position - centro
	d.y = 0.0
	d = d.normalized() if d.length_squared() > 0.0001 else Vector3.FORWARD
	return d * forca + Vector3.UP * forca * MaguRegras.ELEVACAO_DO_EMPURRAO
