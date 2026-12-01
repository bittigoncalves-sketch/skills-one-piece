class_name SunaAcerto
extends RefCounted
## Quem a Suna pode ferir e como (molde de `MaguAcerto`): alvos atacáveis (sem fogo amigo), dano por `CombatResolver`, mover corpos (erguer, puxar,
## atirar) pela `velocity` (como o tornado antigo) e a passiva Drenagem Desértica. SÓ no servidor.


static func alvos(arvore: SceneTree, autor: Node) -> Array[Node3D]:
	var saida: Array[Node3D] = []
	for a in AlvosDeGolpe.todos(arvore):
		if a is Node3D and MundoMinePiece.atacavel(autor, a) and not CombatResolver.e_fogo_amigo(a, autor):
			saida.append(a as Node3D)
	return saida


static func perto(arvore: SceneTree, autor: Node, ponto: Vector3, raio: float) -> Array[Node3D]:
	var saida: Array[Node3D] = []
	for a in alvos(arvore, autor):
		if AlvosDeGolpe.distancia_ao_corpo(a, ponto) <= raio:
			saida.append(a)
	return saida


## Dano + a passiva: o jogador se cura em 12 % do dano e o alvo perde 10 % do dano em energia (se tiver energia).
static func ferir(autor: Node, alvo: Node3D, dano: float, de: Vector3, empurrao := Vector3.ZERO) -> void:
	if not is_instance_valid(alvo) or dano <= 0.0:
		return
	var spec := DamageSpec.avulso(dano).para_cast()
	CombatResolver.aplicar(alvo, dano, spec.cast_id, 0.0, de, empurrao, 0.3, 0.0, false, null, autor)
	CombatResolver.encerrar(spec.cast_id)
	drenar(autor, alvo, dano)


## Drenagem Desértica.
static func drenar(autor: Node, alvo: Node, dano: float) -> void:
	if autor != null and is_instance_valid(autor) and autor.get("health") != null and autor.get("max_health") != null:
		autor.health = minf(float(autor.max_health), float(autor.health) + SunaRegras.cura_da_passiva(dano))
	if is_instance_valid(alvo) and alvo.get("energy") != null:
		alvo.energy = maxf(0.0, float(alvo.energy) - dano * SunaRegras.DRENO_DE_ENERGIA)


static func drenar_energia(alvo: Node, quanto: float) -> void:
	if is_instance_valid(alvo) and alvo.get("energy") != null:
		alvo.energy = maxf(0.0, float(alvo.energy) - quanto)


## Levanta o corpo (velocidade vertical mínima `vy`).
static func erguer(alvo: Node3D, vy: float) -> void:
	if alvo is CharacterBody3D:
		(alvo as CharacterBody3D).velocity.y = maxf((alvo as CharacterBody3D).velocity.y, vy)


## Puxa o corpo para `centro` (horizontal) a `forca` m/s.
static func puxar(alvo: Node3D, centro: Vector3, forca: float) -> void:
	if alvo is CharacterBody3D:
		var b := alvo as CharacterBody3D
		var d := centro - b.global_position
		d.y = 0.0
		if d.length() > 0.3:
			var v := d.normalized() * forca
			b.velocity.x = lerpf(b.velocity.x, v.x, 0.35)
			b.velocity.z = lerpf(b.velocity.z, v.z, 0.35)


## Atira o corpo para fora de `centro`.
static func atirar(alvo: Node3D, centro: Vector3, forca: float, subida := 4.0) -> void:
	if alvo is CharacterBody3D:
		var b := alvo as CharacterBody3D
		var f := b.global_position - centro
		f.y = 0.0
		f = f.normalized() if f.length_squared() > 0.01 else Vector3.FORWARD
		b.velocity.x = f.x * forca
		b.velocity.z = f.z * forca
		b.velocity.y = maxf(b.velocity.y, subida)


static func lentidao(alvo: Node, fator: float, segundos: float) -> void:
	if is_instance_valid(alvo):
		Lentidao.aplicar_local(alvo, fator, segundos)


const SEM_BLOCO := -100000

## A grade de blocos do mundo (a primeira do grupo) ou null (mapa sem blocos, como o de teste simples).
## A grade de blocos do mundo. O mapa real tem VÁRIAS (uma por ilha, 11 medidas em 30/11/2026): com `perto`, devolve a que tem bloco naquela coluna
## (senão, a primeira). Sem `perto` (testes com uma grade só), a primeira.
static func grade(arvore: SceneTree, perto := Vector3.INF) -> GradeVoxel:
	if arvore == null:
		return null
	var g := arvore.get_nodes_in_group(GradeVoxel.GRUPO)
	if g.is_empty():
		return null
	if perto != Vector3.INF and g.size() > 1:
		for n in g:
			if n is GradeVoxel and topo(n as GradeVoxel, perto).y != SEM_BLOCO:
				return n as GradeVoxel
	return g[0] as GradeVoxel


## Célula mais alta NÃO vazia na coluna de `p`, procurando de 4 células acima de `p` até 16 abaixo. y = SEM_BLOCO se não há.
static func topo(g: GradeVoxel, p: Vector3) -> Vector3i:
	var c := GradeVoxel.celula_em(p)
	for dy in range(4, -17, -1):
		var k := Vector3i(c.x, c.y + dy, c.z)
		if g.obter(k) != GradeVoxel.AR:
			return k
	return Vector3i(c.x, SEM_BLOCO, c.z)


## Prende o corpo no lugar na horizontal (areia movediça): zera a velocidade X/Z de um CharacterBody3D.
static func travar(a: Node3D) -> void:
	if a is CharacterBody3D:
		(a as CharacterBody3D).velocity.x = 0.0
		(a as CharacterBody3D).velocity.z = 0.0


## Treme a câmera de quem é `jogador` (controlador da Suna dele). amp em metros, seg em segundos. Sem controlador da Suna, não faz nada.
static func tremer(jogador: Node, amp: float, seg: float) -> void:
	var c = jogador.get_node_or_null("FrutaMinePiece") if jogador != null else null
	if c != null and c.get("suna_nova") != null:
		c.suna_nova.tremer(amp, seg)
