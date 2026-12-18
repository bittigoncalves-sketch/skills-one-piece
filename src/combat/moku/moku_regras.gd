class_name MokuRegras
extends RefCounted
## Moku Moku no Mi, kit CANÔNICO do Smoker (02/12/2026), portado do Unreal (`~/dev/unreal-akuma/Source/Akuma/MokuRules.h`). Distâncias em metros;
## dano original antes do fator da história (mesmo molde da `GuraRegras`). Substitui a Moku traduzida do mod (White Fist/Vine/Launcher/Out).
##   Z White Blow     — punho de fumaça que se estica 14 m e empurra
##   X White Snake    — serpente de fumaça que ondula e persegue; ao tocar, prende 1,5 s
##   C White Launcher — o corpo vira jato e investe ~9 m, ferindo no caminho; rajada no fim
##   V White Out      — nuvem de 14 m no ponto mirado por 5 s: fere em tiques e puxa para o centro
## Todas soltam nuvens E partículas (fiapos) de fumaça (pedido do dono, 02/12/2026).
const NUMERO := {"Z": 21, "X": 22, "C": 23, "V": 24}
const NOME := {"Z": "White Blow", "X": "White Snake", "C": "White Launcher", "V": "White Out"}
const CUSTO := {"Z": 20.0, "X": 35.0, "C": 35.0, "V": 50.0}
const RECARGA := {"Z": 4.0, "X": 9.0, "C": 10.0, "V": 20.0}
const PREPARO := {"Z": 0.2, "X": 0.35, "C": 0.3, "V": 0.6}
const SEGURAR_MAXIMO := 6.0

## F — Corpo de Fumaça (pedido do dono, 02/12/2026): o corpo INTEIRO vira fumaça e voa livre pelo mapa.
## Sem intangibilidade (regra das logias do dono): continua levando dano. Z/X/C/V desfazem a forma.
const F_NUMERO := 26
const F_NOME := "Corpo de Fumaça"
const F_CUSTO := 15.0               # para entrar
const F_DRENO := 6.0                # energia por segundo voando (nível 1 ≈ 600 de energia ≈ 1,5 min)
const F_RECARGA := 6.0              # depois de sair (com 2 s dava para sair e reentrar e o limite não valia nada)
const F_DURACAO := 10.0             # limite de tempo da forma (pedido do dono, 02/12/2026)
const F_VELOCIDADE := 14.0          # m/s, segue a mira da câmera (inclusive para cima/baixo)
const F_SUBIDA := 9.0               # Espaço sobe / Ctrl desce
## V: inimigos DENTRO da nuvem ficam amarelos — só na tela de quem usa a fruta (a fumaça é o sentido do Smoker).
const V_REALCE := Color(1.0, 0.88, 0.0, 0.9)

const Z_ALCANCE := 14.0
const Z_VELOCIDADE := 52.0
const Z_RAIO := 1.3
const Z_DANO := 28.0
## 06/12/2026 (dono: "knockback insuficiente"): 7 m/s com decaimento de 14 m/s² rendia ~1,7 m. Z 7→17 (~10 m), C 6→15, e o Z passou a erguer mais.
const Z_EMPURRAO := 17.0
const Z_ELEVA := 3.5

const X_ALCANCE := 26.0
const X_VELOCIDADE := 24.0
const X_RAIO := 1.4
const X_BUSCA := 11.0
const X_GIRO := 3.2
const X_DANO := 22.0
const X_PRENDE := 1.5

const C_VELOCIDADE := 32.0
const C_TEMPO := 0.28
const C_RECOMPOR := 0.3             # o corpo segue em fumaça e se recompõe depois do jato (visual; não muda dano nem distância)
const C_RAIO := 2.4
const C_DANO := 24.0
const C_EMPURRAO := 15.0
const C_ELEVA := 4.0
const C_RAJADA := 3.8
const C_RAJADA_DANO := 12.0


## Velocidade do corpo no jato do C (02/12, pedido do dono): segue a mira em QUALQUER direção, exceto atravessar o chão.
## No chão e mirando para baixo, o componente vertical cai fora e o jato desliza rente ao solo com a velocidade cheia;
## no chão (horizontal) mantém o leve 1,2 m/s para cima, que tira o atrito do primeiro quadro. No ar, direção pura.
static func velocidade_do_jato(dir: Vector3, no_chao: bool) -> Vector3:
	var d := dir.normalized() if dir.length_squared() > 0.0001 else Vector3.FORWARD
	if no_chao and d.y < 0.0:
		var plano := Vector3(d.x, 0.0, d.z)
		if plano.length_squared() < 0.01:
			return Vector3.ZERO               # mirando reto para o chão, parado no chão: não há para onde ir
		d = plano.normalized()
	var v := d * C_VELOCIDADE
	if no_chao:
		v.y = maxf(v.y, 1.2)
	return v

const V_RAIO := 14.0                # 9 → 14 m (pedido do dono, 02/12/2026: área maior)
const V_DURACAO := 5.0
const V_TIQUE := 0.5
const V_DANO := 5.0
const V_TETO := 35.0
const V_PUXAO := 3.5
const V_MIRA_MAX := 26.0
const V_MIRA_MIN := 4.0


static func teto(tomado: float, quer: float, limite: float) -> float:
	return clampf(limite - tomado, 0.0, quer)


## Ponto do chão onde cai a área: o raio da mira cruza o plano dos pés; olhando para cima vai ao alcance máximo.
## Sempre entre `minimo` e `maximo` do conjurador no plano horizontal (o chão real é achado depois, por raio vertical).
static func mira_no_chao(olho: Vector3, dir: Vector3, pe: Vector3, minimo := V_MIRA_MIN, maximo := V_MIRA_MAX) -> Vector3:
	var plano := Vector3(dir.x, 0.0, dir.z)
	plano = plano.normalized() if plano.length_squared() > 0.0001 else Vector3.FORWARD
	var p := pe + plano * maximo
	if dir.y < -0.02:
		var t := (pe.y - olho.y) / dir.y
		if t > 0.0:
			p = olho + dir * t
	var horiz := Vector3(p.x - pe.x, 0.0, p.z - pe.z)
	var l := clampf(horiz.length(), minimo, maximo)
	var d := horiz.normalized() if horiz.length_squared() > 0.0001 else plano
	return Vector3(pe.x + d.x * l, pe.y, pe.z + d.z * l)
