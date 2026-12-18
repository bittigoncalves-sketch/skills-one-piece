class_name CabanaDeBlocos
extends RefCounted
# ============================================================================
#  CABANA (16/12/2026, pedido do dono: craft de madeira "cabana"): uma casinha de blocos 5×5 por 4 de altura, construída NA GRADE no lugar da prévia.
#  Linhas 0–2: paredes de tábua com tronco nos 4 cantos, uma janela de vidro em cada lado (linha 1) e a PORTA (vão de 1×2) no meio da frente — a frente
#  olha para o jogador. Linha 3: telhado de tábua. Sem piso: o chão é o terreno. Os blocos são do jogador: quebram e dão madeira como qualquer outro.
#  Valida como os objetos (volume livre + apoio), mas exige apoio nos 4 cantos e no centro (cabana não fica no ar). GATILHO: fundação que desce até
#  o chão em terreno desnivelado, se o dono pedir.
# ============================================================================

const LADO := 5
const ALTURA := 4
const TAMANHO := Vector3(LADO, ALTURA, LADO) * GradeVoxel.BLOCO


## Célula de canto (menor x, menor z, y do chão livre) a partir da base (centro da face de baixo).
static func canto_da_base(base: Vector3) -> Vector3i:
	var c := GradeVoxel.celula_em(base + Vector3(0.0, 0.1, 0.0))
	return c - Vector3i(LADO / 2, 0, LADO / 2)


## Pode construir aqui? Volume livre de blocos sólidos + apoio nos 5 pontos do chão.
static func pode(g: GradeVoxel, base: Vector3) -> bool:
	if g == null:
		return false
	TiposDeBloco.iniciar()
	var c0 := canto_da_base(base)
	for x in LADO:
		for y in ALTURA:
			for z in LADO:
				if ColocadorDeObjetos._solido(g.obter(c0 + Vector3i(x, y, z))):
					return false
	for p in [Vector2i(0, 0), Vector2i(LADO - 1, 0), Vector2i(0, LADO - 1), Vector2i(LADO - 1, LADO - 1), Vector2i(LADO / 2, LADO / 2)]:
		if not ColocadorDeObjetos._solido(g.obter(c0 + Vector3i(p.x, -1, p.y))):
			return false
	return true


## O que vai em cada célula local (x, y, z em 0..4; z = LADO−1 é a frente): TiposDeBloco.AR para vazio.
static func tipo_local(x: int, y: int, z: int) -> int:
	var borda_x := x == 0 or x == LADO - 1
	var borda_z := z == 0 or z == LADO - 1
	if y == ALTURA - 1:
		return TiposDeBloco.MADEIRA                                           # telhado
	if not (borda_x or borda_z):
		return TiposDeBloco.AR                                                # interior
	if borda_x and borda_z:
		return TiposDeBloco.TRONCO                                            # canto
	if z == LADO - 1 and x == LADO / 2 and y <= 1:
		return TiposDeBloco.AR                                                # porta
	if y == 1 and (x == LADO / 2 or z == LADO / 2):
		return TiposDeBloco.VIDRO                                             # janela (no meio de cada lado, menos onde é porta)
	return TiposDeBloco.MADEIRA


## Gira a célula local em torno do centro, em passos de 90° (giro em radianos, múltiplo de π/2).
static func _girar(x: int, z: int, giro: float) -> Vector2i:
	var passos := posmod(roundi(giro / (PI * 0.5)), 4)
	var r := Vector2i(x - LADO / 2, z - LADO / 2)
	for i in passos:
		r = Vector2i(-r.y, r.x)
	return r + Vector2i(LADO / 2, LADO / 2)


## Constrói. Devolve quantos blocos escreveu (0 se não pode).
static func construir(g: GradeVoxel, base: Vector3, giro: float) -> int:
	if not pode(g, base):
		return 0
	var c0 := canto_da_base(base)
	var n := 0
	for x in LADO:
		for y in ALTURA:
			for z in LADO:
				var t := tipo_local(x, y, z)
				if t == TiposDeBloco.AR:
					continue
				var w := _girar(x, z, giro)
				g.definir(c0 + Vector3i(w.x, y, w.y), TiposDeBloco.valor(t))
				n += 1
	return n
