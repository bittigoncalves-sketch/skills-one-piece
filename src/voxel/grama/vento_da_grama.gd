class_name VentoDaGrama
extends RefCounted
## Vento do mundo para a grama (12/12/2026). Só dados: direção, força e velocidade da rajada.
## O shader (`grama_vento.gdshaderinc`) inclina cada tufo PARA ONDE o vento sopra e faz a rajada andar pelo chão numa frente de onda.
## CONTÍNUO E ORDENADO (correção 12/12): a frente de onda usa SEMPRE a mesma direção (`onda()`) e uma fase que cresce linear no tempo
## (velocidade constante); só a direção da INCLINAÇÃO deriva, devagar. A versão anterior derivava a direção da própria onda: como a fase
## é `dot(posição_no_mundo, direção)`, qualquer giro da direção deslocava a fase em (distância à origem × giro) → a rajada parecia acelerar.
## `forca` 0 = ar parado (a grama só reage a quem passa). Mudar em jogo (tempestade, golpe, cena): `definir(ângulo, força, velocidade, deriva)`.
const FORCA_PADRAO := 0.5
const VELOCIDADE_PADRAO := 2.4          # rad/s da fase da rajada (a frente de onda anda ≈ 1,7 m/s)

static var _angulo := 0.6               # direção do vento no plano xz (rad; 0 = +x, π/2 = +z)
static var _forca := FORCA_PADRAO       # 0..1
static var _velocidade := VELOCIDADE_PADRAO
static var _deriva := true              # a inclinação oscila devagar (±0,25 rad, ciclo ≈ 3 min) e a força respira (ciclo ≈ 50 s); desligar nos testes e capturas


static func definir(angulo_rad: float, forca: float, velocidade := VELOCIDADE_PADRAO, deriva := false) -> void:
	_angulo = angulo_rad
	_forca = clampf(forca, 0.0, 1.0)
	_velocidade = velocidade
	_deriva = deriva


static func padrao() -> void:
	definir(0.6, FORCA_PADRAO, VELOCIDADE_PADRAO, true)


static func velocidade() -> float:
	return _velocidade


## Direção FIXA da frente de onda (unitária, plano xz).
static func onda() -> Vector2:
	return Vector2(cos(_angulo), sin(_angulo))


## (dir.x, dir.z da inclinação, força 0..1, fase da rajada) — o que o shader lê em `vento`.
static func vetor(fase: float) -> Vector4:
	var ang := _angulo
	var f := _forca
	if _deriva:
		ang += 0.25 * sin(fase * 0.0125)
		f *= 0.8 + 0.2 * sin(fase * 0.05)
	return Vector4(cos(ang), sin(ang), clampf(f, 0.0, 1.0), fase)
