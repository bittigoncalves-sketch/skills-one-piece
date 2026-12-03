class_name MeraPoses
extends RefCounted
# ============================================================================
#  MERA MERA NO MI — animações autorais de X (Hiken), C (Enjōmō) e V (Entei).
#  O Z segue o fluxo do mod (Kagerō) e não tem pose daqui.
#
#  Cada golpe é uma lista de QUADROS-CHAVE [tempo, tabela]; a `fase` (segundos
#  desde que `custom_pose` mudou) escolhe e interpola o par vizinho. Todas as
#  tabelas de um mesmo golpe têm AS MESMAS CHAVES (o interpolador percorre só as
#  chaves da tabela anterior). Convenções do rig: ver o cabeçalho de GuraPoses.
#
#  SINCRONIA: o efeito (`MeraEfeito`) dispara o impacto `MeraRegras.IMPACTO[t]`
#  segundos depois de soltar; os quadros "alvo" abaixo caem nesse instante.
# ============================================================================
const GOLPES := ["mera_x_prep", "mera_x_soco", "mera_c_prep", "mera_c_circulo", "mera_v_prep", "mera_v_arremesso"]
const CORPO_INTEIRO := ["mera_x_prep", "mera_x_soco", "mera_c_prep", "mera_c_circulo", "mera_v_prep", "mera_v_arremesso"]
## Duração total de cada golpe até assentar (o efeito devolve o corpo à locomoção).
const DURACAO := {"mera_x_soco": 0.55, "mera_c_circulo": 0.9, "mera_v_arremesso": 0.75}

static func e_golpe(nome: String) -> bool:
	return GOLPES.has(nome)

static func toma_o_corpo(nome: String) -> bool:
	return CORPO_INTEIRO.has(nome)

static func _t(torso: Vector3, cabeca: Vector3, ul: Vector3, ur: Vector3, fl: Vector3, fr: Vector3, coxa: float, joelho: float) -> Dictionary:
	return {"Torso": torso, "Head": cabeca, "UpperArm_L": ul, "UpperArm_R": ur, "ForeArm_L": fl, "ForeArm_R": fr,
		"Thigh_L": Vector3(0.0, 0.0, -coxa), "Thigh_R": Vector3(0.0, 0.0, coxa),
		"Shin_L": Vector3(-joelho, 0.0, 0.0), "Shin_R": Vector3(-joelho, 0.0, 0.0)}

# ------------------------------------------------------------------ X — HIKEN
# Carga: punho direito recuado no quadril, tronco torcido para o lado do braço, guarda à frente.
const _X_PREP := {"Torso": Vector3(0.05, 0.55, 0.0), "Head": Vector3(0.0, -0.4, 0.0),
	"UpperArm_L": Vector3(1.25, 0.0, -0.45), "UpperArm_R": Vector3(-0.65, 0.0, 0.45),
	"ForeArm_L": Vector3(0.9, 0.0, 0.0), "ForeArm_R": Vector3(1.95, 0.0, 0.0),
	"Thigh_L": Vector3(0.0, 0.0, -0.28), "Thigh_R": Vector3(0.0, 0.0, 0.28),
	"Shin_L": Vector3(-0.18, 0.0, 0.0), "Shin_R": Vector3(-0.22, 0.0, 0.0)}
# Golpe: recuo (0,00) → estica passando do alvo no impacto (0,12) → assenta (0,32) → volta (0,55).
const _X_SOCO := [
	[0.00, _X_PREP],
	[0.06, {"Torso": Vector3(0.12, 0.7, 0.0), "Head": Vector3(0.0, -0.5, 0.0),
		"UpperArm_L": Vector3(1.0, 0.0, -0.6), "UpperArm_R": Vector3(-0.85, 0.0, 0.5),
		"ForeArm_L": Vector3(1.0, 0.0, 0.0), "ForeArm_R": Vector3(2.1, 0.0, 0.0),
		"Thigh_L": Vector3(0.0, 0.0, -0.3), "Thigh_R": Vector3(0.0, 0.0, 0.3),
		"Shin_L": Vector3(-0.2, 0.0, 0.0), "Shin_R": Vector3(-0.25, 0.0, 0.0)}],
	[0.12, {"Torso": Vector3(-0.28, -0.6, 0.0), "Head": Vector3(0.12, 0.45, 0.0),
		"UpperArm_L": Vector3(0.2, 0.0, -0.9), "UpperArm_R": Vector3(1.72, 0.0, 0.05),
		"ForeArm_L": Vector3(1.2, 0.0, 0.0), "ForeArm_R": Vector3(0.0, 0.0, 0.0),
		"Thigh_L": Vector3(0.0, 0.0, -0.34), "Thigh_R": Vector3(0.0, 0.0, 0.34),
		"Shin_L": Vector3(-0.3, 0.0, 0.0), "Shin_R": Vector3(-0.15, 0.0, 0.0)}],
	[0.32, {"Torso": Vector3(-0.2, -0.45, 0.0), "Head": Vector3(0.1, 0.35, 0.0),
		"UpperArm_L": Vector3(0.3, 0.0, -0.8), "UpperArm_R": Vector3(1.5, 0.0, 0.12),
		"ForeArm_L": Vector3(1.1, 0.0, 0.0), "ForeArm_R": Vector3(0.1, 0.0, 0.0),
		"Thigh_L": Vector3(0.0, 0.0, -0.3), "Thigh_R": Vector3(0.0, 0.0, 0.3),
		"Shin_L": Vector3(-0.25, 0.0, 0.0), "Shin_R": Vector3(-0.15, 0.0, 0.0)}],
	[0.55, {"Torso": Vector3.ZERO, "Head": Vector3.ZERO, "UpperArm_L": Vector3(0.0, 0.0, -0.1), "UpperArm_R": Vector3(0.0, 0.0, 0.1),
		"ForeArm_L": Vector3.ZERO, "ForeArm_R": Vector3.ZERO, "Thigh_L": Vector3.ZERO, "Thigh_R": Vector3.ZERO,
		"Shin_L": Vector3.ZERO, "Shin_R": Vector3.ZERO}],
]

# ---------------------------------------------------------------- C — ENJŌMŌ
# Carga: braço direito estendido ao lado (T), indicador apontando o chão, corpo baixo e firme.
const _C_PREP := {"Torso": Vector3(0.1, 0.9, 0.0), "Head": Vector3(0.0, -0.7, 0.0),
	"UpperArm_L": Vector3(0.5, 0.0, -0.35), "UpperArm_R": Vector3(0.0, 0.0, 1.4),
	"ForeArm_L": Vector3(0.8, 0.0, 0.0), "ForeArm_R": Vector3(0.15, 0.0, 0.0),
	"Thigh_L": Vector3(0.0, 0.0, -0.42), "Thigh_R": Vector3(0.0, 0.0, 0.42),
	"Shin_L": Vector3(-0.3, 0.0, 0.0), "Shin_R": Vector3(-0.3, 0.0, 0.0)}
# Golpe: o tronco GIRA de +0,9 a −0,9 rad (o braço varre o círculo); a perna firme e o outro braço compensam.
const _C_CIRCULO := [
	[0.00, _C_PREP],
	[0.18, {"Torso": Vector3(0.12, 0.2, 0.0), "Head": Vector3(0.0, -0.2, 0.0),
		"UpperArm_L": Vector3(0.6, 0.0, -0.5), "UpperArm_R": Vector3(0.7, 0.0, 1.3),
		"ForeArm_L": Vector3(0.8, 0.0, 0.0), "ForeArm_R": Vector3(0.1, 0.0, 0.0),
		"Thigh_L": Vector3(0.0, 0.0, -0.45), "Thigh_R": Vector3(0.0, 0.0, 0.45),
		"Shin_L": Vector3(-0.32, 0.0, 0.0), "Shin_R": Vector3(-0.32, 0.0, 0.0)}],
	[0.38, {"Torso": Vector3(0.1, -0.9, 0.0), "Head": Vector3(0.0, 0.7, 0.0),
		"UpperArm_L": Vector3(0.8, 0.0, -0.7), "UpperArm_R": Vector3(1.0, 0.0, 1.2),
		"ForeArm_L": Vector3(0.9, 0.0, 0.0), "ForeArm_R": Vector3(0.1, 0.0, 0.0),
		"Thigh_L": Vector3(0.0, 0.0, -0.45), "Thigh_R": Vector3(0.0, 0.0, 0.45),
		"Shin_L": Vector3(-0.32, 0.0, 0.0), "Shin_R": Vector3(-0.32, 0.0, 0.0)}],
	[0.55, {"Torso": Vector3(0.05, -0.2, 0.0), "Head": Vector3(0.0, 0.15, 0.0),
		"UpperArm_L": Vector3(0.4, 0.0, -0.4), "UpperArm_R": Vector3(0.9, 0.0, 0.9),
		"ForeArm_L": Vector3(0.6, 0.0, 0.0), "ForeArm_R": Vector3(0.3, 0.0, 0.0),
		"Thigh_L": Vector3(0.0, 0.0, -0.35), "Thigh_R": Vector3(0.0, 0.0, 0.35),
		"Shin_L": Vector3(-0.2, 0.0, 0.0), "Shin_R": Vector3(-0.2, 0.0, 0.0)}],
	[0.9, {"Torso": Vector3.ZERO, "Head": Vector3.ZERO, "UpperArm_L": Vector3(0.0, 0.0, -0.1), "UpperArm_R": Vector3(0.0, 0.0, 0.1),
		"ForeArm_L": Vector3.ZERO, "ForeArm_R": Vector3.ZERO, "Thigh_L": Vector3.ZERO, "Thigh_R": Vector3.ZERO,
		"Shin_L": Vector3.ZERO, "Shin_R": Vector3.ZERO}],
]

# ---------------------------------------------------------------- V — ENTEI
# Carga: os dois braços para o alto segurando o sol (peito aberto, queixo erguido); o sol cresce acima das mãos.
const _V_PREP := {"Torso": Vector3(0.2, 0.0, 0.0), "Head": Vector3(0.35, 0.0, 0.0),
	"UpperArm_L": Vector3(-0.3, 0.0, -2.65), "UpperArm_R": Vector3(-0.3, 0.0, 2.65),
	"ForeArm_L": Vector3(0.25, 0.0, 0.0), "ForeArm_R": Vector3(0.25, 0.0, 0.0),
	"Thigh_L": Vector3(0.0, 0.0, -0.35), "Thigh_R": Vector3(0.0, 0.0, 0.35),
	"Shin_L": Vector3(-0.12, 0.0, 0.0), "Shin_R": Vector3(-0.12, 0.0, 0.0)}
# Arremesso: arco para trás (0,00) → braços varrem para a frente (0,15 = impacto da soltura) → assenta → volta.
const _V_ARREMESSO := [
	[0.00, _V_PREP],
	[0.08, {"Torso": Vector3(0.38, 0.0, 0.0), "Head": Vector3(0.45, 0.0, 0.0),
		"UpperArm_L": Vector3(-0.7, 0.0, -2.4), "UpperArm_R": Vector3(-0.7, 0.0, 2.4),
		"ForeArm_L": Vector3(0.5, 0.0, 0.0), "ForeArm_R": Vector3(0.5, 0.0, 0.0),
		"Thigh_L": Vector3(0.0, 0.0, -0.4), "Thigh_R": Vector3(0.0, 0.0, 0.4),
		"Shin_L": Vector3(-0.2, 0.0, 0.0), "Shin_R": Vector3(-0.2, 0.0, 0.0)}],
	[0.20, {"Torso": Vector3(-0.5, 0.0, 0.0), "Head": Vector3(0.1, 0.0, 0.0),
		"UpperArm_L": Vector3(1.85, 0.0, -0.25), "UpperArm_R": Vector3(1.85, 0.0, 0.25),
		"ForeArm_L": Vector3(0.05, 0.0, 0.0), "ForeArm_R": Vector3(0.05, 0.0, 0.0),
		"Thigh_L": Vector3(0.0, 0.0, -0.4), "Thigh_R": Vector3(0.0, 0.0, 0.4),
		"Shin_L": Vector3(-0.35, 0.0, 0.0), "Shin_R": Vector3(-0.35, 0.0, 0.0)}],
	[0.42, {"Torso": Vector3(-0.35, 0.0, 0.0), "Head": Vector3(0.1, 0.0, 0.0),
		"UpperArm_L": Vector3(1.6, 0.0, -0.3), "UpperArm_R": Vector3(1.6, 0.0, 0.3),
		"ForeArm_L": Vector3(0.15, 0.0, 0.0), "ForeArm_R": Vector3(0.15, 0.0, 0.0),
		"Thigh_L": Vector3(0.0, 0.0, -0.35), "Thigh_R": Vector3(0.0, 0.0, 0.35),
		"Shin_L": Vector3(-0.25, 0.0, 0.0), "Shin_R": Vector3(-0.25, 0.0, 0.0)}],
	[0.75, {"Torso": Vector3.ZERO, "Head": Vector3.ZERO, "UpperArm_L": Vector3(0.0, 0.0, -0.1), "UpperArm_R": Vector3(0.0, 0.0, 0.1),
		"ForeArm_L": Vector3.ZERO, "ForeArm_R": Vector3.ZERO, "Thigh_L": Vector3.ZERO, "Thigh_R": Vector3.ZERO,
		"Shin_L": Vector3.ZERO, "Shin_R": Vector3.ZERO}],
]

static func golpe(add: Callable, off: Dictionary, w: float, t: float, fase: float, estado: String) -> void:
	if w <= 0.001:
		return
	match estado:
		"mera_x_prep": _carga(add, off, w, t, fase, _X_PREP, 0.0)
		"mera_c_prep": _carga(add, off, w, t, fase, _C_PREP, 0.0)
		"mera_v_prep": _carga(add, off, w, t, fase, _V_PREP, 0.025)     # o sol pesa: tremor leve nos braços
		"mera_x_soco": _aplicar(add, off, _amostrar(_X_SOCO, fase), w)
		"mera_c_circulo": _aplicar(add, off, _amostrar(_C_CIRCULO, fase), w)
		"mera_v_arremesso": _aplicar(add, off, _amostrar(_V_ARREMESSO, fase), w)

static func _carga(add: Callable, off: Dictionary, w: float, t: float, fase: float, tabela: Dictionary, tremor: float) -> void:
	var k := _suave(clampf(fase / 0.25, 0.0, 1.0))
	for papel in tabela:
		add.call(off, papel, (tabela[papel] as Vector3) * (w * k))
	if tremor > 0.0:
		var a := sin(t * 31.0) * tremor * k
		add.call(off, "UpperArm_L", Vector3(a, 0.0, 0.0) * w)
		add.call(off, "UpperArm_R", Vector3(-a, 0.0, 0.0) * w)

## Tabela interpolada da linha do tempo na `fase`; depois do último quadro, fica nele.
static func _amostrar(quadros: Array, fase: float) -> Dictionary:
	if fase <= float(quadros[0][0]):
		return quadros[0][1]
	for i in range(1, quadros.size()):
		var t1 := float(quadros[i][0])
		if fase <= t1:
			var t0 := float(quadros[i - 1][0])
			return _mistura(quadros[i - 1][1], quadros[i][1], _suave(clampf((fase - t0) / maxf(t1 - t0, 0.0001), 0.0, 1.0)))
	return quadros[quadros.size() - 1][1]

static func _aplicar(add: Callable, off: Dictionary, tabela: Dictionary, w: float) -> void:
	for papel in tabela:
		add.call(off, papel, (tabela[papel] as Vector3) * w)

static func _mistura(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var r := {}
	for papel in a:
		r[papel] = (a[papel] as Vector3).lerp(b.get(papel, Vector3.ZERO), k)
	return r

static func _suave(k: float) -> float:
	return k * k * (3.0 - 2.0 * k)
