class_name GuraRegras
extends RefCounted
## Kit do Unreal (GuraRules.h): distâncias em metros; dano original antes do fator da história.
const NUMERO := {"Z": 21, "X": 22, "C": 24, "V": 25}
const NOME := {"Z": "Hakua", "X": "Kaishin", "C": "Shingen no Ichigeki", "V": "Shima Yurashi"}
const CUSTO := {"Z": 20.0, "X": 40.0, "C": 35.0, "V": 50.0}
const RECARGA := {"Z": 4.0, "X": 10.0, "C": 8.0, "V": 22.0}
const PREPARO := {"Z": 0.25, "X": 0.6, "C": 0.35, "V": 0.9}
const IMPACTO := {"Z": 0.09, "X": 0.12, "C": 0.10, "V": 0.25}
const SEGURAR_MAXIMO := 8.0
const Z_ALCANCE := 15.0
const Z_CONE := 0.75
const Z_DANO := 30.0
const X_ALCANCE := 32.0
const X_VELOCIDADE := 36.0
const X_RAIO := 1.7
const X_EXPLOSAO := 3.2
const X_DANO := 25.0
const C_DISTANCIA := 3.8
const C_RAIO := 5.2
const C_DANO := 55.0
const V_RAIO := 15.0
const V_DURACAO := 5.0
const V_TIQUE := 0.5
const V_DANO := 6.0
const V_TETO := 40.0
const V_BLOCOS := 24
const V_BLOCOS_POR_TIQUE := 4
const PASSIVA := 0.4

## Leque do Z em 3D (01/12/2026): o golpe pode ser mirado para cima e para baixo, então o cone usa a direção inteira, não só a horizontal.
static func no_leque(delta: Vector3, direcao: Vector3) -> bool:
	var frente := direcao.normalized()
	return delta.length() <= Z_ALCANCE and (delta.length_squared() < 0.0001 or delta.normalized().dot(frente) >= Z_CONE)
