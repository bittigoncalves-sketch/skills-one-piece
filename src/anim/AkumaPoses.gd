extends RefCounted
## Poses dos golpes próprios das frutas (13/12/2026). Cada pose = PREPARO e CONTATO (13 ossos, graus). Os tempos vêm do golpe: metas `akg_pose_dur`
## (duração total) e `akg_pose_contato` (quando o corpo chega ao contato) — assim o braço chega junto com a hitbox.
## Ossos: Torso, Neck, Head, UpperArm_R, ForeArm_R, UpperArm_L, ForeArm_L, Thigh_R, Shin_R, Foot_R, Thigh_L, Shin_L, Foot_L.

const Manobra = preload("res://src/combat/akumas/seiryu_manobra.gd")

const ROLES := ["Torso", "Neck", "Head", "UpperArm_R", "ForeArm_R", "UpperArm_L", "ForeArm_L", "Thigh_R", "Shin_R", "Foot_R", "Thigh_L", "Shin_L", "Foot_L"]
const NEUTRO := [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3(10, 0, 8), Vector3(20, 0, 0), Vector3(10, 0, -8), Vector3(20, 0, 0),
	Vector3(4, 0, 4), Vector3(-8, 0, 0), Vector3(4, 0, -4), Vector3(4, 0, -4), Vector3(-8, 0, 0), Vector3(4, 0, 4)]

## nome -> [preparo, contato]. Só os ossos que mudam em relação ao neutro (índice -> graus).
const POSES := {
	# Aro: um braço puxa o vetor para trás, o outro aponta; o combo troca de braço com o quadril
	"akg_vetor": [{0: Vector3(0, 28, 0), 3: Vector3(60, 25, 30), 4: Vector3(95, 0, 0), 5: Vector3(80, 0, -10)},
		{0: Vector3(-4, -22, 0), 3: Vector3(92, -6, 8), 4: Vector3(8, 0, 0), 5: Vector3(-20, 0, -30), 6: Vector3(50, 0, 0)}],
	"akg_vetor2": [{0: Vector3(0, -30, 0), 5: Vector3(55, -30, -35), 6: Vector3(90, 0, 0), 3: Vector3(85, 0, 10)},
		{0: Vector3(-6, 24, 0), 5: Vector3(94, 8, -8), 6: Vector3(6, 0, 0), 3: Vector3(-18, 0, 32), 4: Vector3(55, 0, 0)}],
	# Supa
	"akg_sabre": [{0: Vector3(8, 34, 0), 3: Vector3(172, 0, 26), 4: Vector3(30, 0, 0), 5: Vector3(30, 0, -24)},
		{0: Vector3(-26, -26, 0), 3: Vector3(38, 0, -14), 4: Vector3(4, 0, 0), 5: Vector3(-28, 0, -34), 7: Vector3(28, 0, 6), 8: Vector3(-30, 0, 0)}],
	"akg_patim": [{0: Vector3(-18, 0, 0), 3: Vector3(15, 0, 55), 5: Vector3(15, 0, -55), 7: Vector3(34, 0, 8), 8: Vector3(-62, 0, 0), 10: Vector3(34, 0, -8), 11: Vector3(-62, 0, 0)},
		{0: Vector3(-34, 0, 0), 2: Vector3(22, 0, 0), 3: Vector3(-20, 0, 62), 4: Vector3(8, 0, 0), 5: Vector3(-20, 0, -62), 6: Vector3(8, 0, 0),
			7: Vector3(46, 0, 10), 8: Vector3(-70, 0, 0), 10: Vector3(12, 0, -14), 11: Vector3(-44, 0, 0)}],
	"akg_margarida": [{0: Vector3(-6, 0, 0), 3: Vector3(25, 0, 14), 4: Vector3(120, -30, 0), 5: Vector3(25, 0, -14), 6: Vector3(120, 30, 0), 7: Vector3(18, 0, 6), 8: Vector3(-36, 0, 0)},
		{0: Vector3(-24, 0, 0), 2: Vector3(14, 0, 0), 3: Vector3(86, -16, -4), 4: Vector3(6, 0, 0), 5: Vector3(86, 16, 4), 6: Vector3(6, 0, 0), 7: Vector3(42, 0, 4), 8: Vector3(-40, 0, 0), 10: Vector3(-26, 0, -4)}],
	"akg_cruz": [{0: Vector3(6, 0, 0), 3: Vector3(78, 62, -20), 4: Vector3(60, 0, 0), 5: Vector3(78, -62, 20), 6: Vector3(60, 0, 0), 7: Vector3(14, 0, 16), 8: Vector3(-28, 0, 0), 10: Vector3(14, 0, -16), 11: Vector3(-28, 0, 0)},
		{0: Vector3(-10, 0, 0), 3: Vector3(84, -58, 34), 4: Vector3(4, 0, 0), 5: Vector3(84, 58, -34), 6: Vector3(4, 0, 0), 7: Vector3(14, 0, 18), 8: Vector3(-28, 0, 0), 10: Vector3(14, 0, -18), 11: Vector3(-28, 0, 0)}],
	# Rokushiki (Batto; os animais repetem a base com a própria assinatura)
	"akg_dedo": [{0: Vector3(0, 20, 0), 3: Vector3(30, 20, 12), 4: Vector3(132, 0, 0), 5: Vector3(55, 0, -20), 6: Vector3(100, 0, 0)},
		{0: Vector3(-8, -20, 0), 3: Vector3(88, -10, 4), 4: Vector3(0, 0, 0), 5: Vector3(45, 0, -18), 6: Vector3(120, 0, 0), 7: Vector3(20, 0, 4), 8: Vector3(-18, 0, 0)}],
	"akg_chute": [{0: Vector3(10, 32, 0), 3: Vector3(30, 0, 46), 5: Vector3(30, 0, -46), 7: Vector3(-30, 0, 8), 8: Vector3(-95, 0, 0), 10: Vector3(10, 0, -6), 11: Vector3(-24, 0, 0)},
		{0: Vector3(22, -36, 12), 3: Vector3(-20, 0, 70), 5: Vector3(40, 0, -60), 7: Vector3(108, 20, 26), 8: Vector3(-6, 0, 0), 9: Vector3(-20, 0, 0), 10: Vector3(-8, 0, -8), 11: Vector3(-30, 0, 0)}],
	"akg_rajada": [{0: Vector3(0, 16, 0), 2: Vector3(0, -12, 0), 3: Vector3(62, 26, 18), 4: Vector3(122, 0, 0), 5: Vector3(36, 0, -22), 6: Vector3(70, 0, 0)},
		{0: Vector3(-4, -14, 0), 3: Vector3(96, -6, 6), 4: Vector3(14, 0, 0), 5: Vector3(36, 0, -22), 6: Vector3(70, 0, 0)}],
	"akg_desvio": [{0: Vector3(12, 0, -10), 2: Vector3(8, 0, 0), 3: Vector3(-6, 0, 24), 5: Vector3(-6, 0, -24)},
		{0: Vector3(16, 14, -34), 1: Vector3(0, 0, 12), 3: Vector3(-30, 0, 48), 5: Vector3(36, 0, -12), 7: Vector3(8, 0, 30), 10: Vector3(22, 0, -6), 11: Vector3(-40, 0, 0)}],
	"akg_mordida": [{0: Vector3(8, 0, 0), 2: Vector3(14, 0, 0), 3: Vector3(96, -14, 6), 4: Vector3(30, 0, 0), 5: Vector3(30, 0, -40), 6: Vector3(40, 0, 0)},
		{0: Vector3(-30, 0, 0), 1: Vector3(-14, 0, 0), 2: Vector3(-22, 0, 0), 3: Vector3(78, -26, -10), 4: Vector3(70, 0, 0), 5: Vector3(-18, 0, -34), 7: Vector3(32, 0, 6), 8: Vector3(-30, 0, 0)}],
	# Zoans e Imu: kanabo a duas mãos, sopro, garras, punhos, crânio e asas
	"akg_kanabo": [{0: Vector3(0, 46, 0), 3: Vector3(96, 60, 24), 4: Vector3(70, 0, 0), 5: Vector3(88, 70, -6), 6: Vector3(80, 0, 0), 7: Vector3(-14, 0, 8), 8: Vector3(-24, 0, 0), 10: Vector3(24, 0, -8), 11: Vector3(-30, 0, 0)},
		{0: Vector3(-10, -48, 0), 3: Vector3(80, -52, 10), 4: Vector3(12, 0, 0), 5: Vector3(72, -28, 26), 6: Vector3(24, 0, 0), 7: Vector3(34, 0, 8), 8: Vector3(-34, 0, 0), 10: Vector3(-18, 0, -6), 11: Vector3(-14, 0, 0)}],
	"akg_kanabo_alto": [{0: Vector3(20, 0, 0), 2: Vector3(12, 0, 0), 3: Vector3(178, 0, 12), 4: Vector3(62, 0, 0), 5: Vector3(178, 0, -12), 6: Vector3(62, 0, 0), 7: Vector3(52, 0, 10), 8: Vector3(-80, 0, 0), 10: Vector3(20, 0, -8), 11: Vector3(-60, 0, 0)},
		{0: Vector3(-28, 0, 0), 3: Vector3(46, -16, 0), 4: Vector3(6, 0, 0), 5: Vector3(46, 16, 0), 6: Vector3(6, 0, 0), 7: Vector3(48, 0, 16), 8: Vector3(-78, 0, 0), 10: Vector3(30, 0, -16), 11: Vector3(-72, 0, 0)}],
	"akg_sopro": [{0: Vector3(14, 0, 0), 2: Vector3(22, 0, 0), 3: Vector3(-24, 0, 36), 4: Vector3(60, 0, 0), 5: Vector3(-24, 0, -36), 6: Vector3(60, 0, 0), 7: Vector3(12, 0, 16), 10: Vector3(12, 0, -16)},
		{0: Vector3(-16, 0, 0), 1: Vector3(-10, 0, 0), 2: Vector3(-12, 0, 0), 3: Vector3(-36, 0, 30), 4: Vector3(20, 0, 0), 5: Vector3(-36, 0, -30), 6: Vector3(20, 0, 0), 7: Vector3(26, 0, 16), 8: Vector3(-34, 0, 0), 10: Vector3(26, 0, -16), 11: Vector3(-34, 0, 0)}],
	"akg_garras": [{0: Vector3(-4, 0, 0), 3: Vector3(80, 50, -10), 4: Vector3(100, 0, 0), 5: Vector3(80, -50, 10), 6: Vector3(100, 0, 0), 7: Vector3(20, 0, 10), 8: Vector3(-40, 0, 0), 10: Vector3(20, 0, -10), 11: Vector3(-40, 0, 0)},
		{0: Vector3(8, 0, 0), 3: Vector3(92, -44, 36), 4: Vector3(10, 0, 0), 5: Vector3(92, 44, -36), 6: Vector3(10, 0, 0), 7: Vector3(30, 0, 14), 8: Vector3(-36, 0, 0), 10: Vector3(-14, 0, -10)}],
	"akg_punhos": [{0: Vector3(10, 0, 0), 3: Vector3(30, 0, 30), 4: Vector3(128, 0, 0), 5: Vector3(30, 0, -30), 6: Vector3(128, 0, 0), 7: Vector3(30, 0, 12), 8: Vector3(-52, 0, 0), 10: Vector3(14, 0, -14), 11: Vector3(-40, 0, 0)},
		{0: Vector3(-18, 0, 0), 3: Vector3(86, -14, -6), 4: Vector3(10, 0, 0), 5: Vector3(86, 14, 6), 6: Vector3(10, 0, 0), 7: Vector3(40, 0, 8), 8: Vector3(-40, 0, 0), 10: Vector3(-28, 0, -8)}],
	"akg_cabeca": [{0: Vector3(22, 0, 0), 1: Vector3(16, 0, 0), 2: Vector3(26, 0, 0), 3: Vector3(20, 0, 34), 4: Vector3(70, 0, 0), 5: Vector3(20, 0, -34), 6: Vector3(70, 0, 0), 7: Vector3(22, 0, 8), 8: Vector3(-30, 0, 0)},
		{0: Vector3(-28, 0, 0), 1: Vector3(-16, 0, 0), 2: Vector3(-24, 0, 0), 3: Vector3(-34, 0, 40), 4: Vector3(40, 0, 0), 5: Vector3(-34, 0, -40), 6: Vector3(40, 0, 0), 7: Vector3(38, 0, 8), 8: Vector3(-36, 0, 0), 10: Vector3(-26, 0, -6)}],
	"akg_asa": [{0: Vector3(-22, 30, 0), 3: Vector3(30, 20, 90), 4: Vector3(30, 0, 0), 5: Vector3(30, -20, -90), 6: Vector3(30, 0, 0), 7: Vector3(36, 0, 8), 8: Vector3(-70, 0, 0), 10: Vector3(20, 0, -8), 11: Vector3(-60, 0, 0)},
		{0: Vector3(-20, -40, 0), 3: Vector3(84, -60, 20), 4: Vector3(8, 0, 0), 5: Vector3(-10, 0, -100), 6: Vector3(10, 0, 0), 7: Vector3(20, 0, 8), 8: Vector3(-40, 0, 0), 10: Vector3(10, 0, -8), 11: Vector3(-30, 0, 0)}],
	"akg_voo": [{3: Vector3(10, 0, 112), 4: Vector3(20, 0, 0), 5: Vector3(10, 0, -112), 6: Vector3(20, 0, 0), 7: Vector3(30, 0, 8), 8: Vector3(-70, 0, 0), 10: Vector3(16, 0, -8), 11: Vector3(-50, 0, 0)},
		{0: Vector3(-12, 0, 0), 3: Vector3(30, 0, 66), 4: Vector3(14, 0, 0), 5: Vector3(30, 0, -66), 6: Vector3(14, 0, 0), 7: Vector3(38, 0, 8), 8: Vector3(-80, 0, 0), 10: Vector3(24, 0, -8), 11: Vector3(-62, 0, 0)}],
}


static func e_golpe(state: String) -> bool:
	return POSES.has(state) or Manobra.tem_corpo(state)


static func _cheia(mudancas: Dictionary) -> Array:
	var p := NEUTRO.duplicate()
	for i in mudancas:
		p[i] = mudancas[i]
	return p


## Os 13 ângulos em `t` s: neutro → preparo (60 % do caminho até o contato) → contato → segura → volta.
static func amostra(state: String, t: float, dur: float, contato: float) -> Dictionary:
	if Manobra.tem_corpo(state):      # sequência de várias chaves por fração da duração (Seiryu): `contato` só vale para o corte de segurar
		var graus := Manobra.corpo(state, t / maxf(dur, 0.0001), NEUTRO)
		var rad := {}
		for r in ROLES.size():
			rad[ROLES[r]] = (graus[r] as Vector3) * (PI / 180.0)
		return rad
	var prep := _cheia(POSES[state][0])
	var golpe_no := _cheia(POSES[state][1])
	contato = clampf(contato, 0.04, dur)
	var chaves := [[0.0, NEUTRO], [contato * 0.6, prep], [contato, golpe_no], [maxf(contato, dur - 0.18), golpe_no], [dur, NEUTRO]]
	var i := 0
	while i < chaves.size() - 2 and float(chaves[i + 1][0]) < t:
		i += 1
	var a: float = chaves[i][0]
	var b: float = chaves[i + 1][0]
	var k := smoothstep(0.0, 1.0, clampf((t - a) / maxf(b - a, 0.0001), 0.0, 1.0))
	var saida := {}
	for r in ROLES.size():
		saida[ROLES[r]] = (chaves[i][1][r] as Vector3).lerp(chaves[i + 1][1][r], k) * (PI / 180.0)      # as tabelas são em graus; o animador soma radianos
	return saida


static func golpe(add: Callable, off: Dictionary, weight: float, t: float, state: String, dur: float, contato: float) -> void:
	if weight <= 0.001 or not e_golpe(state):
		return
	var pose := amostra(state, t, dur, contato)
	for role in pose:
		add.call(off, role, pose[role] * weight)
