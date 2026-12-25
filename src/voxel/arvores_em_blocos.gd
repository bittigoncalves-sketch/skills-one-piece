class_name ArvoresEmBlocos
extends RefCounted
# ============================================================================
#  ÁRVORES EM BLOCOS (16/12/2026, pedido do dono: "transformar as árvores em blocos; podem ser cortadas, destruídas e ter a madeira coletada;
#  se a base é cortada ela cai; ajustar as árvores em cima do bloco onde estão").
#
#  Cada árvore do mapa (peça `modelo` classificada como árvore pelo `LodDasIlhas`) vira uma SEMENTE: posição da coluna, altura da base (a
#  primeira célula livre acima do terreno daquela coluna — é o "ajuste em cima do bloco"), forma, altura e raio em blocos. A semente NÃO guarda
#  blocos: `tipo_em` calcula o tipo de qualquer célula por função (tronco, folhas ou ar), então milhares de árvores custam alguns inteiros cada.
#  O `GeradorDeRelevo` consulta as sementes por seção (`por_secao`) ao gerar e em `valor_em`; só o terreno mais ar é sobrescrito, e só onde o
#  terreno é ar (a árvore nunca apaga chão).
#
#  Formas (como as seis do `ArvoreVoxel`, reduzidas a três): carvalho (copa redonda), pinheiro (cone em camadas), palmeira (tronco alto e
#  quatro folhas de palma). Ruído da folhagem = hash da semente (a mesma árvore em toda leitura: `gerar` e `valor_em` precisam concordar).
#
#  A queda ao cortar a base é de `RegrasDeArvore`. Esta classe só descreve a árvore intacta.
# ============================================================================

enum Forma { CARVALHO, PINHEIRO, PALMEIRA }

## Modelos com "árvore" no nome que NÃO viram árvore de blocos: o lugar de uma missão. A casa na árvore do Colubo (Dawn) é onde fica a mesa com os copos de sakê da
## missão `os_copos_de_sake`; virando uma árvore de blocos comum ela sumia (o modelo era escondido) e a missão perdia o cenário (relato do dono, 16/12/2026).
## GATILHO: outra missão que dependa de um modelo "de árvore" → entra aqui.
const DA_HISTORIA: Array[String] = ["dawn_casa_arvore"]

const BLOCO := GradeVoxel.BLOCO
const ALTURA_MINIMA := 4
const ALTURA_MAXIMA := 22
const PALAVRAS_DE_PALMEIRA := ["palm", "coqueiro"]
const PALAVRAS_DE_PINHEIRO := ["pine", "pinheiro", "spruce", "fir"]


## Uma árvore: tudo em células da grade (cx, cy0, cz = a célula da BASE do tronco).
class Semente:
	extends RefCounted
	var id := ""                 # id da peça do mapa (o modelo antigo), para esconder o modelo dentro do anel de blocos
	var cx := 0
	var cy0 := 0
	var cz := 0
	var forma := Forma.CARVALHO
	var altura := 8              # blocos, do chão ao topo da copa
	var raio := 3                # raio da copa em blocos
	var tronco := 5              # blocos de tronco
	var ruido := 0               # semente do hash das folhas
	var posicao := Vector3.ZERO  # m, mundo (centro da base) — para distância


## O modelo da peça vira árvore de blocos? (`false` para os modelos de missão em `DA_HISTORIA`: eles ficam como o modelo 3D de sempre.)
static func vira_blocos(modelo: String) -> bool:
	return not DA_HISTORIA.has(modelo)


## Forma pelo nome do modelo.
static func forma_do_modelo(modelo: String) -> int:
	var m := modelo.to_lower()
	if PALAVRAS_DE_PALMEIRA.any(func(w: String) -> bool: return w in m):
		return Forma.PALMEIRA
	if PALAVRAS_DE_PINHEIRO.any(func(w: String) -> bool: return w in m):
		return Forma.PINHEIRO
	return Forma.CARVALHO


## Semente a partir da peça do mapa (`posicao`, `tamanho` em metros) e da altura do chão (m) na coluna dela. Altura NaN = sem chão: não há árvore.
static func semente_da_peca(peca: Dictionary, chao_y: float) -> Semente:
	if is_nan(chao_y):
		return null
	var pos: Vector3 = peca.get("posicao", Vector3.ZERO)
	var tam: Vector3 = peca.get("tamanho", Vector3.ONE)
	var s := Semente.new()
	s.id = String(peca.get("id", ""))
	s.forma = forma_do_modelo(String(peca.get("modelo", "")))
	s.cx = floori(pos.x / BLOCO)
	s.cz = floori(pos.z / BLOCO)
	# A base: a célula onde o chão termina. Em meio bloco (laje) é a PRÓPRIA célula da laje, que vira tronco (`GeradorDeRelevo._plantar`); antes o
	# tronco nascia uma célula acima e ficava 0,44 m no ar (23/12/2026, visto pelo dono).
	s.cy0 = floori(chao_y / BLOCO + 0.001)
	s.altura = clampi(roundi(tam.y / BLOCO), ALTURA_MINIMA, ALTURA_MAXIMA)
	s.raio = clampi(roundi(maxf(tam.x, tam.z) / BLOCO * 0.5), 1, 5)
	match s.forma:
		Forma.PALMEIRA:
			s.tronco = maxi(s.altura - 1, 3)
			s.raio = clampi(s.raio, 2, 4)
		Forma.PINHEIRO:
			s.tronco = clampi(roundi(s.altura * 0.35), 2, 8)
		_:
			s.tronco = clampi(roundi(s.altura * 0.55), 2, 12)
	s.ruido = hash(s.id) & 0xffff
	s.posicao = Vector3((s.cx + 0.5) * BLOCO, s.cy0 * BLOCO, (s.cz + 0.5) * BLOCO)
	return s


## Caixa de células (inclusive) que a árvore pode ocupar.
static func caixa(s: Semente) -> Array[Vector3i]:
	var r := s.raio + (2 if s.forma == Forma.PALMEIRA else 0)
	return [Vector3i(s.cx - r, s.cy0, s.cz - r), Vector3i(s.cx + r, s.cy0 + s.altura + 1, s.cz + r)]


## O tipo da célula `(x, y, z)` para esta árvore: TRONCO, FOLHAS ou AR (0).
static func tipo_em(s: Semente, x: int, y: int, z: int) -> int:
	var dx := x - s.cx
	var dz := z - s.cz
	var dy := y - s.cy0
	if dy < 0 or dy > s.altura:
		return TiposDeBloco.AR
	if dx == 0 and dz == 0 and dy < s.tronco:
		return TiposDeBloco.TRONCO
	match s.forma:
		Forma.PALMEIRA:
			return _palmeira(s, dx, dy, dz)
		Forma.PINHEIRO:
			return _pinheiro(s, dx, dy, dz)
		_:
			return _carvalho(s, dx, dy, dz)


static func _folha_ou_ar(s: Semente, dx: int, dy: int, dz: int, pior_chance: int) -> int:
	# Falha de folhagem por hash (borda mais rala): o contorno deixa de ser uma esfera perfeita.
	var h := (dx * 73856093) ^ (dy * 19349663) ^ (dz * 83492791) ^ (s.ruido * 2654435761)
	return TiposDeBloco.FOLHAS if (h & 0x7fffffff) % 100 >= pior_chance else TiposDeBloco.AR


static func _carvalho(s: Semente, dx: int, dy: int, dz: int) -> int:
	# Copa: elipsoide centrado no meio da parte alta (achatado em y), com o tronco entrando até o topo da copa.
	var centro := s.tronco + (s.altura - s.tronco) * 0.35
	var ry := maxf((s.altura - s.tronco) * 0.75, 2.0)
	var d := (dx * dx + dz * dz) / float(s.raio * s.raio) + ((dy - centro) * (dy - centro)) / (ry * ry)
	if d > 1.0:
		return TiposDeBloco.AR
	if dx == 0 and dz == 0 and dy <= s.tronco + 1:
		return TiposDeBloco.TRONCO
	return _folha_ou_ar(s, dx, dy, dz, 22 if d > 0.72 else 0)


static func _pinheiro(s: Semente, dx: int, dy: int, dz: int) -> int:
	if dy < s.tronco - 1:
		return TiposDeBloco.AR
	var camada := dy - (s.tronco - 1)
	var total := maxi(s.altura - (s.tronco - 1), 2)
	# Cone: o raio cai do máximo na base da copa a 0 no ponto; camadas alternadas mais largas (saia).
	var r := float(s.raio) * (1.0 - float(camada) / float(total))
	if camada % 2 == 1:
		r = maxf(r - 0.8, 0.0)
	var dist := sqrt(float(dx * dx + dz * dz))
	if dx == 0 and dz == 0 and dy < s.altura:
		return TiposDeBloco.TRONCO if dy < s.tronco + 2 else TiposDeBloco.FOLHAS
	return _folha_ou_ar(s, dx, dy, dz, 12) if dist <= r + 0.35 else TiposDeBloco.AR


static func _palmeira(s: Semente, dx: int, dy: int, dz: int) -> int:
	# Quatro folhas de palma saindo do topo, descendo 1 bloco a cada 2 de comprimento, mais o cacho central.
	var topo := s.tronco
	if dy < topo - 1 or dy > topo + 1:
		return TiposDeBloco.AR
	var ax := absi(dx)
	var az := absi(dz)
	if ax == 0 and az == 0:
		return TiposDeBloco.FOLHAS if dy >= topo else TiposDeBloco.AR
	if ax != 0 and az != 0 and ax != az:
		return TiposDeBloco.AR
	var comprimento := maxi(ax, az)
	if comprimento > s.raio + 1:
		return TiposDeBloco.AR
	if (ax == 0 or az == 0 or ax == az):
		var queda := comprimento / 2
		return TiposDeBloco.FOLHAS if dy == topo - queda else TiposDeBloco.AR
	return TiposDeBloco.AR


## Índice das sementes por seção: Vector3i(seção) → PackedInt32Array de posições em `sementes`. Pura; chamada uma vez ao montar a ilha.
static func por_secao(sementes: Array) -> Dictionary:
	var saida := {}
	for i in sementes.size():
		var cx: Array[Vector3i] = caixa(sementes[i])
		var a := GradeVoxel.secao_de(cx[0])
		var b := GradeVoxel.secao_de(cx[1])
		for sz in range(a.z, b.z + 1):
			for sy in range(a.y, b.y + 1):
				for sx in range(a.x, b.x + 1):
					var k := Vector3i(sx, sy, sz)
					var lista: PackedInt32Array = saida.get(k, PackedInt32Array())
					lista.append(i)
					saida[k] = lista                      # Packed* é por valor: sem reatribuir, a lista ficava vazia
	return saida
