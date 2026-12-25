extends RefCounted
## Manobra do kanabo da Uo Uo Seiryu (15/12/2026): a ÚNICA tabela que diz, golpe a golpe, o que o corpo do jogador faz e para onde a
## maça aponta. O jogo (`AkumaPoses`, `SeiryuKanabo`, os golpes) e o Blender (`remaster/.../gerar_animacoes_seiryu.py`, via
## `tools/dev_tests/exportar_manobra_seiryu.gd`) leem estas mesmas chaves; mudar um número aqui muda os dois.
##
## CORPO: pose por fração da duração do golpe (0..1). Os 13 papéis são os de `AkumaPoses.ROLES`; só se escrevem os que saem do neutro.
##   Convenção (conferida em `AkumaPoses`): X+ na coxa = perna à frente, X+ no braço = braço à frente, X+ no tronco/cabeça = inclinar
##   para TRÁS, Y+ no tronco = girar para a ESQUERDA, Z+ no braço direito = abrir para fora.
## Ponta do kanabo (~2 m) nunca abaixo do chão: com a mão a ~1,05 m do chão o pitch de pancada não passa de -26°.
## MACA: [segundos, yaw, pitch, mao_lado, mao_alto, mao_frente]
##   yaw: graus em torno da vertical a partir da frente do golpe (+ = esquerda). pitch: graus acima do horizonte (>90 = para trás).
##   mao_*: onde as duas mãos seguram o cabo, em metros a partir do meio dos ombros (direita, cima, frente do golpe).
##
## O tempo de cada tabela casa com o golpe em `golpes/frutas/uo_uo_seiryu.gd`: o ápice do preparo cai em `contato * 0.6` s (é onde o
## corpo fica parado quando a tecla é SEGURADA, ver `ProceduralAnimator`), e o contato cai em `contato` s.

## Posição padrão das mãos no cabo (a antiga regra de `SeiryuKanabo`).
const MAO_PADRAO := [0.0, -0.22, 0.15]

## id da pose -> duração e contato do golpe. Os valores são repassados por `pose(id, dur, contato)` nos golpes.
const TEMPOS := {
	"akg_seiryu_z": [0.91, 0.467],
	"akg_seiryu_x": [0.90, 0.42],
	"akg_seiryu_c": [1.35, 0.50],
	"akg_seiryu_v": [2.50, 0.70],
	"akg_seiryu_b": [1.65, 0.90],
	"akg_seiryu_n_carga": [3.20, 1.60],
	"akg_seiryu_n_solta": [1.20, 0.15],
}

## Poses em que o kanabo está nas mãos (as outras, C e V, não usam a maça: ela fica nas costas).
const COM_MACA := ["akg_seiryu_z", "akg_seiryu_x", "akg_seiryu_b", "akg_seiryu_n_carga", "akg_seiryu_n_solta"]

const CORPO := {
	# Raimei Hakke: gira o tronco para a esquerda, carrega a maça atrás e varre da esquerda para a direita enquanto avança.
	"akg_seiryu_z": [
		[0.0, {}],
		[0.12, {0: Vector3(6, 14, 0), 2: Vector3(0, -8, 0), 7: Vector3(-6, 0, 6), 8: Vector3(-14, 0, 0), 10: Vector3(10, 0, -6), 11: Vector3(-16, 0, 0)}],
		[0.308, {0: Vector3(8, 56, 4), 1: Vector3(0, -18, 0), 2: Vector3(0, -40, 0), 3: Vector3(66, 40, 22), 4: Vector3(50, 0, 0), 5: Vector3(84, 64, -6), 6: Vector3(70, 0, 0),
			7: Vector3(-18, 0, 10), 8: Vector3(-36, 0, 0), 9: Vector3(10, 0, 0), 10: Vector3(22, 0, -10), 11: Vector3(-26, 0, 0)}],
		[0.40, {0: Vector3(-6, 0, 0), 1: Vector3(0, 6, 0), 2: Vector3(0, 12, 0), 3: Vector3(88, 10, 8), 4: Vector3(20, 0, 0), 5: Vector3(88, -6, -4), 6: Vector3(24, 0, 0),
			7: Vector3(38, 0, 6), 8: Vector3(-30, 0, 0), 10: Vector3(-28, 0, -6), 11: Vector3(-44, 0, 0)}],
		[0.505, {0: Vector3(-14, -60, -4), 1: Vector3(0, 18, 0), 2: Vector3(0, 36, 0), 3: Vector3(84, -48, 10), 4: Vector3(14, 0, 0), 5: Vector3(76, -28, 24), 6: Vector3(22, 0, 0),
			7: Vector3(44, 0, 8), 8: Vector3(-34, 0, 0), 9: Vector3(-8, 0, 0), 10: Vector3(-34, 0, -8), 11: Vector3(-50, 0, 0), 12: Vector3(12, 0, 0)}],
		[0.62, {0: Vector3(-14, -64, -4), 1: Vector3(0, 20, 0), 2: Vector3(0, 38, 0), 3: Vector3(84, -50, 10), 4: Vector3(14, 0, 0), 5: Vector3(76, -30, 24), 6: Vector3(22, 0, 0),
			7: Vector3(40, 0, 8), 8: Vector3(-30, 0, 0), 10: Vector3(-30, 0, -8), 11: Vector3(-44, 0, 0), 12: Vector3(10, 0, 0)}],
		[0.85, {0: Vector3(-4, -22, 0), 2: Vector3(0, 10, 0), 7: Vector3(14, 0, 6), 8: Vector3(-20, 0, 0), 10: Vector3(-8, 0, -6), 11: Vector3(-16, 0, 0)}],
		[1.0, {}],
	],
	# Kongō Kabura: puxa a maça para o quadril direito e estoca para a frente; a onda sai na ponta.
	"akg_seiryu_x": [
		[0.0, {}],
		[0.12, {0: Vector3(0, -14, 0), 7: Vector3(-4, 0, 6), 10: Vector3(8, 0, -6)}],
		[0.28, {0: Vector3(8, -42, 0), 1: Vector3(0, 14, 0), 2: Vector3(0, 36, 0), 3: Vector3(30, -10, 26), 4: Vector3(90, 0, 0), 5: Vector3(52, 20, -10), 6: Vector3(80, 0, 0),
			7: Vector3(-16, 0, 12), 8: Vector3(-30, 0, 0), 9: Vector3(10, 0, 0), 10: Vector3(30, 0, -10), 11: Vector3(-34, 0, 0)}],
		[0.467, {0: Vector3(-14, 18, 0), 1: Vector3(0, -6, 0), 2: Vector3(0, -14, 0), 3: Vector3(86, -12, 6), 4: Vector3(8, 0, 0), 5: Vector3(86, 6, -6), 6: Vector3(10, 0, 0),
			7: Vector3(-26, 0, 6), 8: Vector3(-24, 0, 0), 9: Vector3(10, 0, 0), 10: Vector3(46, 0, -8), 11: Vector3(-22, 0, 0)}],
		[0.62, {0: Vector3(-12, 14, 0), 1: Vector3(0, -4, 0), 2: Vector3(0, -10, 0), 3: Vector3(84, -10, 6), 4: Vector3(8, 0, 0), 5: Vector3(84, 4, -6), 6: Vector3(10, 0, 0),
			7: Vector3(-24, 0, 6), 8: Vector3(-22, 0, 0), 10: Vector3(42, 0, -8), 11: Vector3(-20, 0, 0)}],
		[0.88, {0: Vector3(-3, 4, 0), 7: Vector3(-6, 0, 6), 8: Vector3(-12, 0, 0), 10: Vector3(14, 0, -6), 11: Vector3(-10, 0, 0)}],
		[1.0, {}],
	],
	# Kaifū: o dragão enche o peito de ar (braços abertos, cabeça para cima) e solta as lâminas de vento. A maça fica nas costas.
	"akg_seiryu_c": [
		[0.0, {}],
		[0.222, {0: Vector3(14, 0, 0), 1: Vector3(8, 0, 0), 2: Vector3(22, 0, 0), 3: Vector3(-10, 0, 48), 4: Vector3(34, 0, 0), 5: Vector3(-10, 0, -48), 6: Vector3(34, 0, 0),
			7: Vector3(10, 0, 12), 8: Vector3(-20, 0, 0), 9: Vector3(6, 0, 0), 10: Vector3(10, 0, -12), 11: Vector3(-20, 0, 0), 12: Vector3(6, 0, 0)}],
		[0.37, {0: Vector3(-18, 0, 0), 1: Vector3(-8, 0, 0), 2: Vector3(-14, 0, 0), 3: Vector3(30, 0, 62), 4: Vector3(10, 0, 0), 5: Vector3(30, 0, -62), 6: Vector3(10, 0, 0),
			7: Vector3(24, 0, 12), 8: Vector3(-34, 0, 0), 10: Vector3(-14, 0, -12), 11: Vector3(-24, 0, 0)}],
		[0.74, {0: Vector3(-16, 0, 0), 1: Vector3(-8, 0, 0), 2: Vector3(-12, 0, 0), 3: Vector3(28, 0, 60), 4: Vector3(10, 0, 0), 5: Vector3(28, 0, -60), 6: Vector3(10, 0, 0),
			7: Vector3(22, 0, 12), 8: Vector3(-32, 0, 0), 10: Vector3(-12, 0, -12), 11: Vector3(-22, 0, 0)}],
		[1.0, {}],
	],
	# Bolo Breath: inspira fundo e mantém o sopro; o corpo fica firme e inclinado para a frente enquanto o feixe dura.
	"akg_seiryu_v": [
		[0.0, {}],
		[0.168, {0: Vector3(18, 0, 0), 1: Vector3(10, 0, 0), 2: Vector3(28, 0, 0), 3: Vector3(-14, 0, 56), 4: Vector3(40, 0, 0), 5: Vector3(-14, 0, -56), 6: Vector3(40, 0, 0),
			7: Vector3(10, 0, 14), 8: Vector3(-26, 0, 0), 9: Vector3(6, 0, 0), 10: Vector3(10, 0, -14), 11: Vector3(-26, 0, 0), 12: Vector3(6, 0, 0)}],
		[0.28, {0: Vector3(-22, 0, 0), 1: Vector3(-10, 0, 0), 2: Vector3(-16, 0, 0), 3: Vector3(26, 0, 66), 4: Vector3(14, 0, 0), 5: Vector3(26, 0, -66), 6: Vector3(14, 0, 0),
			7: Vector3(26, 0, 14), 8: Vector3(-38, 0, 0), 10: Vector3(-18, 0, -14), 11: Vector3(-26, 0, 0)}],
		[0.76, {0: Vector3(-20, 0, 0), 1: Vector3(-10, 0, 0), 2: Vector3(-14, 0, 0), 3: Vector3(24, 0, 66), 4: Vector3(14, 0, 0), 5: Vector3(24, 0, -66), 6: Vector3(14, 0, 0),
			7: Vector3(24, 0, 14), 8: Vector3(-36, 0, 0), 10: Vector3(-16, 0, -14), 11: Vector3(-24, 0, 0)}],
		[1.0, {}],
	],
	# Kōsanze Ragnaraku: agacha, salta com a maça erguida acima da cabeça, fica suspenso e desce dobrando o corpo sobre o golpe.
	"akg_seiryu_b": [
		[0.0, {}],
		[0.10, {0: Vector3(-24, 0, 0), 1: Vector3(10, 0, 0), 2: Vector3(14, 0, 0), 3: Vector3(56, 0, 14), 4: Vector3(70, 0, 0), 5: Vector3(56, 0, -14), 6: Vector3(70, 0, 0),
			7: Vector3(52, 0, 10), 8: Vector3(-92, 0, 0), 9: Vector3(30, 0, 0), 10: Vector3(52, 0, -10), 11: Vector3(-92, 0, 0), 12: Vector3(30, 0, 0)}],
		[0.20, {0: Vector3(10, 0, 0), 3: Vector3(150, 0, 10), 4: Vector3(30, 0, 0), 5: Vector3(150, 0, -10), 6: Vector3(30, 0, 0),
			7: Vector3(10, 0, 8), 8: Vector3(-14, 0, 0), 9: Vector3(-34, 0, 0), 10: Vector3(10, 0, -8), 11: Vector3(-14, 0, 0), 12: Vector3(-34, 0, 0)}],
		[0.327, {0: Vector3(28, 0, 0), 1: Vector3(8, 0, 0), 2: Vector3(14, 0, 0), 3: Vector3(172, 0, 14), 4: Vector3(70, 0, 0), 5: Vector3(172, 0, -14), 6: Vector3(70, 0, 0),
			7: Vector3(48, 0, 10), 8: Vector3(-78, 0, 0), 9: Vector3(10, 0, 0), 10: Vector3(36, 0, -10), 11: Vector3(-70, 0, 0)}],
		[0.42, {0: Vector3(34, 0, 0), 1: Vector3(10, 0, 0), 2: Vector3(16, 0, 0), 3: Vector3(176, 0, 14), 4: Vector3(74, 0, 0), 5: Vector3(176, 0, -14), 6: Vector3(74, 0, 0),
			7: Vector3(42, 0, 10), 8: Vector3(-70, 0, 0), 9: Vector3(10, 0, 0), 10: Vector3(30, 0, -10), 11: Vector3(-64, 0, 0)}],
		[0.545, {0: Vector3(-46, 0, 0), 1: Vector3(-14, 0, 0), 2: Vector3(-22, 0, 0), 3: Vector3(66, 0, 6), 4: Vector3(8, 0, 0), 5: Vector3(66, 0, -6), 6: Vector3(8, 0, 0),
			7: Vector3(40, 0, 12), 8: Vector3(-52, 0, 0), 9: Vector3(8, 0, 0), 10: Vector3(-26, 0, -12), 11: Vector3(-62, 0, 0)}],
		[0.66, {0: Vector3(-42, 0, 0), 1: Vector3(-12, 0, 0), 2: Vector3(-18, 0, 0), 3: Vector3(64, 0, 6), 4: Vector3(8, 0, 0), 5: Vector3(64, 0, -6), 6: Vector3(8, 0, 0),
			7: Vector3(38, 0, 12), 8: Vector3(-50, 0, 0), 10: Vector3(-24, 0, -12), 11: Vector3(-58, 0, 0)}],
		[0.88, {0: Vector3(-10, 0, 0), 7: Vector3(14, 0, 6), 8: Vector3(-24, 0, 0), 10: Vector3(-6, 0, -6), 11: Vector3(-22, 0, 0)}],
		[1.0, {}],
	],
	# Ikoku, carga: a maça sobe acima da cabeça, o corpo se arqueia e as pernas se abrem. Segurar a tecla prende o corpo em 0,30.
	"akg_seiryu_n_carga": [
		[0.0, {}],
		[0.15, {0: Vector3(14, 0, 0), 3: Vector3(120, 0, 14), 4: Vector3(60, 0, 0), 5: Vector3(120, 0, -14), 6: Vector3(60, 0, 0), 7: Vector3(12, 0, 10), 8: Vector3(-24, 0, 0), 10: Vector3(0, 0, -10), 11: Vector3(-20, 0, 0)}],
		[0.30, {0: Vector3(24, 0, 0), 1: Vector3(8, 0, 0), 2: Vector3(16, 0, 0), 3: Vector3(168, 0, 14), 4: Vector3(80, 0, 0), 5: Vector3(168, 0, -14), 6: Vector3(80, 0, 0),
			7: Vector3(22, 0, 14), 8: Vector3(-40, 0, 0), 9: Vector3(10, 0, 0), 10: Vector3(-6, 0, -14), 11: Vector3(-34, 0, 0)}],
		[1.0, {0: Vector3(24, 0, 0), 1: Vector3(8, 0, 0), 2: Vector3(16, 0, 0), 3: Vector3(168, 0, 14), 4: Vector3(80, 0, 0), 5: Vector3(168, 0, -14), 6: Vector3(80, 0, 0),
			7: Vector3(22, 0, 14), 8: Vector3(-40, 0, 0), 9: Vector3(10, 0, 0), 10: Vector3(-6, 0, -14), 11: Vector3(-34, 0, 0)}],
	],
	# Ikoku, soltura: parte da pose carregada e desce a maça de cima para a frente num golpe único.
	"akg_seiryu_n_solta": [
		[0.0, {0: Vector3(24, 0, 0), 1: Vector3(8, 0, 0), 2: Vector3(16, 0, 0), 3: Vector3(168, 0, 14), 4: Vector3(80, 0, 0), 5: Vector3(168, 0, -14), 6: Vector3(80, 0, 0),
			7: Vector3(22, 0, 14), 8: Vector3(-40, 0, 0), 9: Vector3(10, 0, 0), 10: Vector3(-6, 0, -14), 11: Vector3(-34, 0, 0)}],
		[0.125, {0: Vector3(-40, -10, 0), 1: Vector3(-12, 0, 0), 2: Vector3(-22, 0, 0), 3: Vector3(70, 0, 6), 4: Vector3(10, 0, 0), 5: Vector3(70, 0, -6), 6: Vector3(10, 0, 0),
			7: Vector3(40, 0, 14), 8: Vector3(-46, 0, 0), 10: Vector3(-22, 0, -14), 11: Vector3(-60, 0, 0)}],
		[0.30, {0: Vector3(-36, -8, 0), 1: Vector3(-10, 0, 0), 2: Vector3(-18, 0, 0), 3: Vector3(68, 0, 6), 4: Vector3(10, 0, 0), 5: Vector3(68, 0, -6), 6: Vector3(10, 0, 0),
			7: Vector3(38, 0, 14), 8: Vector3(-44, 0, 0), 10: Vector3(-20, 0, -14), 11: Vector3(-56, 0, 0)}],
		[0.62, {0: Vector3(-10, -2, 0), 7: Vector3(12, 0, 8), 8: Vector3(-22, 0, 0), 10: Vector3(-6, 0, -8), 11: Vector3(-22, 0, 0)}],
		[1.0, {}],
	],
}

## [segundos, yaw, pitch, lado, alto, frente]. Segundos do golpe (N solta: segundos desde a soltura).
const MACA := {
	"akg_seiryu_z": [
		[0.00, 0.0, 10.0, 0.0, -0.22, 0.15],
		[0.14, 100.0, 15.0, -0.10, -0.12, 0.05],
		[0.28, 130.0, 10.0, -0.20, -0.15, -0.05],
		[0.36, 40.0, 0.0, 0.0, -0.22, 0.25],
		[0.46, -70.0, -5.0, 0.18, -0.25, 0.30],
		[0.62, -80.0, -8.0, 0.20, -0.25, 0.28],
		[0.91, 0.0, 0.0, 0.0, -0.22, 0.15],
	],
	"akg_seiryu_x": [
		[0.00, 0.0, 10.0, 0.0, -0.22, 0.15],
		[0.15, 20.0, 25.0, 0.30, -0.42, -0.20],
		[0.25, 10.0, 18.0, 0.32, -0.48, -0.25],
		[0.42, 0.0, 0.0, 0.05, -0.20, 0.40],
		[0.60, 0.0, 0.0, 0.05, -0.20, 0.38],
		[0.90, 0.0, 0.0, 0.0, -0.22, 0.15],
	],
	"akg_seiryu_b": [
		[0.00, 0.0, 10.0, 0.0, -0.22, 0.15],
		[0.17, 0.0, 40.0, 0.0, -0.10, 0.10],
		[0.33, 0.0, 80.0, 0.0, 0.25, 0.0],
		[0.54, 0.0, 105.0, 0.0, 0.35, -0.05],
		[0.69, 0.0, 110.0, 0.0, 0.35, -0.05],
		[0.80, 0.0, 30.0, 0.0, 0.0, 0.35],
		[0.90, 0.0, -26.0, 0.0, -0.38, 0.50],
		[1.20, 0.0, -26.0, 0.0, -0.38, 0.50],
		[1.65, 0.0, 0.0, 0.0, -0.22, 0.15],
	],
	"akg_seiryu_n_carga": [
		[0.00, 0.0, 10.0, 0.0, -0.22, 0.15],
		[0.48, 0.0, 70.0, 0.0, 0.10, 0.05],
		[0.80, 0.0, 105.0, 0.0, 0.35, -0.05],
		[3.20, 0.0, 105.0, 0.0, 0.35, -0.05],
	],
	"akg_seiryu_n_solta": [
		[0.00, 0.0, 105.0, 0.0, 0.35, -0.05],
		[0.10, 0.0, 40.0, 0.0, 0.10, 0.30],
		[0.20, 0.0, -26.0, 0.0, -0.36, 0.50],
		[0.50, 0.0, -26.0, 0.0, -0.38, 0.50],
		[1.20, 0.0, 0.0, 0.0, -0.22, 0.15],
	],
}


static func tem_corpo(id: String) -> bool:
	return CORPO.has(id)


static func com_maca(id: String) -> bool:
	return id in COM_MACA


## Os 13 papéis (graus, na ordem de `AkumaPoses.ROLES`; `neutro` = `AkumaPoses.NEUTRO`) na fração `u` (0..1) da duração: neutro + mudanças da tabela, suavizado por Catmull-Rom entre as chaves.
static func corpo(id: String, u: float, neutro: Array) -> Array:
	var chaves: Array = CORPO[id]
	var n := chaves.size()
	u = clampf(u, 0.0, 1.0)
	var i := 0
	while i < n - 2 and float(chaves[i + 1][0]) < u:
		i += 1
	var a := _cheia(chaves[i][1], neutro)
	var b := _cheia(chaves[i + 1][1], neutro)
	var antes := _cheia(chaves[maxi(i - 1, 0)][1], neutro)
	var depois := _cheia(chaves[mini(i + 2, n - 1)][1], neutro)
	var ta: float = chaves[i][0]
	var tb: float = chaves[i + 1][0]
	var k := clampf((u - ta) / maxf(tb - ta, 0.0001), 0.0, 1.0)
	var t_antes: float = chaves[maxi(i - 1, 0)][0]
	var t_depois: float = chaves[mini(i + 2, n - 1)][0]
	var saida := []
	for r in neutro.size():
		saida.append(Vector3(
			_suave(a[r].x, b[r].x, antes[r].x, depois[r].x, k, ta, tb, t_antes, t_depois),
			_suave(a[r].y, b[r].y, antes[r].y, depois[r].y, k, ta, tb, t_antes, t_depois),
			_suave(a[r].z, b[r].z, antes[r].z, depois[r].z, k, ta, tb, t_antes, t_depois)))
	return saida


## Direção da cabeça e posição das mãos em `t` segundos: {"yaw", "pitch", "mao": Vector3(lado, alto, frente)}.
static func maca(id: String, t: float) -> Dictionary:
	if not MACA.has(id):
		return {"yaw": 0.0, "pitch": 0.0, "mao": Vector3(MAO_PADRAO[0], MAO_PADRAO[1], MAO_PADRAO[2])}
	var chaves: Array = MACA[id]
	var n := chaves.size()
	var i := 0
	while i < n - 2 and float(chaves[i + 1][0]) < t:
		i += 1
	var ta: float = chaves[i][0]
	var tb: float = chaves[i + 1][0]
	var t_antes: float = chaves[maxi(i - 1, 0)][0]
	var t_depois: float = chaves[mini(i + 2, n - 1)][0]
	var k := clampf((t - ta) / maxf(tb - ta, 0.0001), 0.0, 1.0)
	var v := []
	for c in range(1, 6):
		var x := _suave(chaves[i][c], chaves[i + 1][c], chaves[maxi(i - 1, 0)][c], chaves[mini(i + 2, n - 1)][c], k, ta, tb, t_antes, t_depois)
		# sem ultrapassar os valores das duas chaves: o spline passava da pancada e enterrava a ponta do kanabo no chão
		v.append(clampf(x, minf(chaves[i][c], chaves[i + 1][c]), maxf(chaves[i][c], chaves[i + 1][c])))
	return {"yaw": v[0], "pitch": v[1], "mao": Vector3(v[2], v[3], v[4])}


## Direção da cabeça da maça no mundo: `frente` é a frente horizontal do golpe.
static func rumo(frente: Vector3, yaw: float, pitch: float) -> Vector3:
	var f := Vector3(frente.x, 0.0, frente.z)
	f = f.normalized() if f.length_squared() > 0.0001 else Vector3.FORWARD
	var r := f.rotated(Vector3.UP, deg_to_rad(yaw))
	return r.rotated(r.cross(Vector3.UP).normalized(), deg_to_rad(pitch)).normalized()


static func _cheia(mudancas: Dictionary, neutro: Array) -> Array:
	var p := neutro.duplicate()
	for i in mudancas:
		p[i] = mudancas[i]
	return p


static func _suave(a: float, b: float, antes: float, depois: float, k: float, ta: float, tb: float, t_antes: float, t_depois: float) -> float:
	if is_equal_approx(a, b) and is_equal_approx(a, antes) and is_equal_approx(a, depois):
		return a
	# Catmull-Rom com tempos desiguais (`cubic_interpolate_in_time` espera tempos relativos ao trecho a→b).
	return cubic_interpolate_in_time(a, b, antes, depois, k, 1.0, (t_antes - ta) / maxf(tb - ta, 0.0001), (t_depois - ta) / maxf(tb - ta, 0.0001))
