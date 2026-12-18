class_name HieAcerto
extends RefCounted
## Quem a Hie Hie pode ferir/congelar e como (molde de `kira_pedra.gd`): alvos atacáveis (sem fogo amigo), dano por
## `CombatResolver` e gelo por `IceFX.congelar` (o mesmo caminho do servidor/rede do Skills Builder).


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


## Dano + gelo. Cada chamada é uma conjuração própria (sem teto compartilhado entre projéteis).
## `empurrao` é o vetor de knockback (direção × força); o vertical vem de `HieRegras.ELEVACAO_DO_EMPURRAO`.
static func ferir(autor: Node, alvo: Node3D, dano: float, gelo: float, de: Vector3, empurrao := Vector3.ZERO) -> void:
	if not is_instance_valid(alvo):
		return
	dano *= FatorDeTecnica.de(autor)                       # técnica acompanha o nível (09/12/2026)
	var spec := DamageSpec.avulso(dano).para_cast()
	alvo.set_meta("hie_golpeando", true)                   # o golpe da própria Hie não quebra o gelo que ela põe
	CombatResolver.aplicar(alvo, dano, spec.cast_id, 0.0, de, empurrao, HieRegras.ATORDOAMENTO, 0.0, false, null, autor)
	CombatResolver.encerrar(spec.cast_id)
	if is_instance_valid(alvo):
		alvo.remove_meta("hie_golpeando")
	if gelo > 0.0 and is_instance_valid(alvo):
		congelar(autor, alvo, gelo)


## Congela e MARCA o gelo como da Hie do `autor` (`hie_gelo_de`): é esse gelo que ataques quebram e que usar outra skill solta.
static func congelar(autor: Node, alvo: Node, segundos: float) -> void:
	IceFX.congelar(alvo, segundos)
	if is_instance_valid(alvo) and autor != null and bool(alvo.get_meta("is_frozen", false)) and not alvo.has_meta("hie_gelo_de"):
		alvo.set_meta("hie_gelo_de", autor.get_instance_id())
