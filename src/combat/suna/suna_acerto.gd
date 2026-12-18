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
	dano *= FatorDeTecnica.de(autor)                       # técnica acompanha o nível (09/12/2026)
	var spec := DamageSpec.avulso(dano).para_cast()
	CombatResolver.aplicar(alvo, dano, spec.cast_id, 0.0, de, empurrao, 0.3, 0.0, false, null, autor)
	CombatResolver.encerrar(spec.cast_id)
	drenar(autor, alvo, dano)


## Dano de TIQUE (areia movediça, tornado, seco): sem origem do golpe. O inimigo do Mine Piece empurra 0,4 bloco/tick para longe da origem de
## todo golpe sem empurrão próprio (`PersonagemMinePiece.take_damage`); passando o centro do poço, o dano de cada tique empurrava para fora e
## brigava com a sucção (06/12/2026, dono: "C sem knockback no dano"). Origem ZERO = sem empurrão do Minecraft; o autor segue marcado no `ferir`.
static func ferir_sem_empurrao(autor: Node, alvo: Node3D, dano: float) -> void:
	ferir(autor, alvo, dano, Vector3.ZERO)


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


## DESLOCA o corpo `passo` (vetor) pela física — respeita paredes — SEM depender da `velocity`: a IA do inimigo (Mine Piece / chefes) reescreve a velocidade X/Z todo quadro e
## desfazia a sucção do X e do C (relatório de teste 09/12/2026: "as mecânicas de puxar o inimigo de X e C não estão funcionando"; funcionava com inimigo fraco e falhava com o forte).
## O deslocamento direto não pode ser desfeito pela IA; o chefe ainda age, só não escapa.
static func deslocar(alvo: Node3D, passo: Vector3) -> void:
	if passo.length_squared() < 1.0e-8:
		return
	if alvo is CharacterBody3D:
		(alvo as CharacterBody3D).move_and_collide(passo)
	else:
		alvo.global_position += passo


## Areia movediça (C): a velocidade horizontal vira "até o centro" a `forca` m/s (mais forte longe, nunca ultrapassa o centro), sem acumular.
static func sugar_ao_centro(alvo: Node3D, centro: Vector3, forca: float, dt := 0.0) -> void:
	if alvo is CharacterBody3D:
		var b := alvo as CharacterBody3D
		var d := centro - b.global_position
		d.y = 0.0
		var dist := d.length()
		if dist < 0.6:
			b.velocity.x = 0.0
			b.velocity.z = 0.0
			return
		var v := d / dist * minf(forca, dist * 4.0)
		b.velocity.x = v.x
		b.velocity.z = v.z
		if dt > 0.0:
			deslocar(b, v * dt)                       # a IA reescreve a velocidade: o deslocamento direto é o que de fato puxa


## SUGA e CARREGA (X, Sables): a velocidade horizontal vira "a do tornado + uma mola até o eixo" (nunca passa de `maximo`), e a vertical segura o corpo
## em `altura` m acima do chão do tornado. Sem a mola o inimigo ficava para trás; sem a velocidade do tornado, o sugado era deixado na estrada.
static func carregar(alvo: Node3D, centro: Vector3, vel_do_tornado: Vector3, mola: float, maximo: float, altura: float, subida: float, dt := 0.0) -> void:
	if alvo is CharacterBody3D:
		var b := alvo as CharacterBody3D
		var d := centro - b.global_position
		d.y = 0.0
		var v := vel_do_tornado + d * mola
		if v.length() > maximo:
			v = v.normalized() * maximo
		b.velocity.x = v.x
		b.velocity.z = v.z
		var h := b.global_position.y - centro.y
		b.velocity.y = clampf((altura - h) * 5.0, -3.0, subida)
		if dt > 0.0:
			deslocar(b, Vector3(v.x, b.velocity.y, v.z) * dt)       # idem: carregado de verdade, mesmo contra a IA de um chefe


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
