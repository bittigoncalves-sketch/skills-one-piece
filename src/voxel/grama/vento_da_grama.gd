class_name VentoDaGrama
extends RefCounted
## Vento do mundo para a grama (12/12/2026, 2ª etapa da meta). Só dados: direção, força e velocidade da rajada; o shader inclina cada tufo PARA ONDE o vento sopra
## (`p.xz += direção · inclinação · h²`) e faz a rajada andar pelo chão no mesmo sentido (frente de onda ao longo da direção do vento).
## Padrão: brisa fraca com a direção e a força variando devagar (deriva). `forca` 0 = ar parado (a grama só reage a quem passa).
## Mudar em jogo (tempestade, golpe de vento, cena): `VentoDaGrama.definir(ângulo, força, velocidade, deriva)`.
const FORCA_PADRAO := 0.35
const VELOCIDADE_PADRAO := 2.4          # rad/s da fase da rajada (≈ 1,7 m/s a frente de onda)

static var _angulo := 0.6               # direção do vento no plano xz (rad; 0 = +x, π/2 = +z)
static var _forca := FORCA_PADRAO       # 0..1
static var _velocidade := VELOCIDADE_PADRAO
static var _deriva := true              # direção/força oscilam devagar (período ≈ 2 min); desligar nos testes e capturas


static func definir(angulo_rad: float, forca: float, velocidade := VELOCIDADE_PADRAO, deriva := false) -> void:
	_angulo = angulo_rad
	_forca = clampf(forca, 0.0, 1.0)
	_velocidade = velocidade
	_deriva = deriva


static func padrao() -> void:
	definir(0.6, FORCA_PADRAO, VELOCIDADE_PADRAO, true)


static func velocidade() -> float:
	return _velocidade


## (dir.x, dir.z, força 0..1, fase da rajada) — o que o shader lê em `vento`.
static func vetor(fase: float) -> Vector4:
	var ang := _angulo
	var f := _forca
	if _deriva:
		ang += 0.45 * sin(fase * 0.031) + 0.2 * sin(fase * 0.083)
		f *= 0.8 + 0.2 * sin(fase * 0.29)
	return Vector4(cos(ang), sin(ang), clampf(f, 0.0, 1.0), fase)
