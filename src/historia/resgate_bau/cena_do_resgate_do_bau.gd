class_name CenaDoResgateDoBau
extends CenaDeMissao
# ============================================================================
#  CUTSCENE DA MISSÃO 3 — RESGATE O BAÚ (03/12/2026), NO MOTOR. Substitui os vídeos do Unity (decisão do dono, 03/12: personagens reais, som e trilha,
#  animação de corpo, transições suaves; arte de UI do Codex). Sem música desde 03/12/2026 (pedido do dono); ficam os efeitos. Dois atos, ambos com o Barba Negra DE VERDADE (o NPC do mapa) e o corpo do jogador:
#    OFERTA  (17,6 s) — título · o Barba Negra ri e oferece · o jogador acena · ele vira e APONTA para onde o mímico está (direção real do mapa).
#    ENTREGA (22,6 s) — o jogador chega com o Baú misterioso · fala · pousa o baú · a tampa ABRE (moedas saltam, "MISSÃO CUMPRIDA", +XP, +moedas) ·
#                       a Ushi Ushi no Mi (Girafa, modelo voxel) sobe girando e voa para a mão do jogador · fala final.
#  Câmera, tarjas, legendas, vinheta, fades e ESC = `CenaCinematografica` (a mesma da chegada do Buggy). Os planos são montados AQUI a partir da posição
#  real dos dois; as POSES são funções do tempo do plano (`atualizar`), então pular no meio não deixa nada pela metade: `_limpar` devolve tudo num ponto só.
#  A recompensa NÃO mora aqui (a tabela `Missoes` paga antes; os cartões só a mostram, lendo a mesma tabela). Minutagem casa com tools/audio/sintetizar_missao3.py.
#  Herda de `CenaDeMissao` (03/12/2026: o estilo foi levado a TODAS as missões): geometria, trava, poses comuns, painel, moedas, som e limpeza moram lá;
#  aqui só o que é da Missão 3 — o baú, a fruta, o "apontar o mímico" e os 12 planos próprios.
# ============================================================================
const MISSAO := "resgate_do_bau"
const NPC := "npc_barba_negra"
const FRUTA := "ushi_ushi_giraffe"
const DUR_OFERTA := [3.2, 4.0, 4.0, 2.2, 4.2]
const DUR_ENTREGA := [3.0, 3.4, 2.6, 3.0, 4.0, 3.0, 3.6]

var bau: Node3D                        # o Baú misterioso da cena (leitura/testes)
var tampa: Node3D                      # pivô da tampa (rotation.x < 0 = aberta)
var fruta: Node3D
var _luz_bau: OmniLight3D
var _frente_do_bau := Vector3.FORWARD


func _ready() -> void:
	name = "CenaDoResgateDoBau"
	rosto_padrao_npc = 1.9               # o Barba Negra é alto
	super._ready()


## O Barba Negra do mapa (o NPC da missão) ou null — a qualquer distância (a cena dele sempre o traz).
func barba_negra() -> Node3D:
	return npc_do_tipo(NPC)


## Toca um ato. false (e nada muda) se falta o Barba Negra ou o jogador, ou se já há cena rodando.
func tocar(qual: String) -> bool:
	return tocar_missao(MISSAO, qual)


# ------------------------------------------------------------------ o que é só desta missão (pontos de extensão de `CenaDeMissao`)
func _achar_npc() -> Node3D:
	return barba_negra()


func _exige_npc() -> bool:
	return true


func _planos(qual: String) -> Array[Dictionary]:
	return _planos_oferta() if qual == OFERTA else _planos_entrega()


func _montar_objetos() -> void:
	if ato == ENTREGA:
		_montar_bau()


func _limpar_objetos() -> void:
	for n in [bau, fruta]:
		if n != null and is_instance_valid(n):
			n.queue_free()
	bau = null
	tampa = null
	fruta = null
	_luz_bau = null


func _animar(delta: float) -> void:
	if is_instance_valid(fruta):
		fruta.rotation.y += delta * 2.2


## A geometria comum + a direção do mímico (`m`) e o lugar do baú.
func geometria() -> Dictionary:
	var g := super.geometria()
	var m := RegrasDoResgateDoBau.PONTO_DO_MIMICO - (g["npc"] as Vector3)
	m.y = 0.0
	if m.length() < 2.0:
		m = g["l"]
	g["m"] = m.normalized()
	var meio: Vector3 = g["meio"]
	g["bau"] = _chao(meio + (g["f"] as Vector3) * 0.1, meio.y)
	return g


# ------------------------------------------------------------------ falas
## As falas do Barba Negra vêm de `data/dialogos/bau.json` (várias por estado); a tabela é o padrão.
func _linha(estado: String, i := 0) -> Dictionary:
	var d := Missoes.dados(MISSAO)
	var padrao: Array[Dictionary] = [DialogosDeNpc.linha("Barba Negra", str(d.get(estado, "")))]
	var ls := DialogosDeNpc.linhas("bau", estado, padrao)
	return ls[mini(i, ls.size() - 1)] if not ls.is_empty() else {}


# ------------------------------------------------------------------ ATO 1 — a oferta
## Cada plano: posições da câmera a partir de `_g` e um método `_o<N>(t, dur)` que anima os atores no tempo do plano.
func _planos_oferta() -> Array[Dictionary]:
	var f: Vector3 = _g["f"]
	var l: Vector3 = _g["l"]
	var m: Vector3 = _g["m"]
	var rb: Vector3 = _g["rosto_npc"]
	var rj: Vector3 = _g["rosto_j"]
	var jp: Vector3 = _g["j"]
	var meio: Vector3 = _g["meio"]
	var bn: Vector3 = _g["npc"]
	var lm := m.cross(Vector3.UP).normalized()       # o lado do braço que aponta
	if lm.dot(l) < 0.0:
		lm = -lm                                     # mesmo lado das outras câmeras (não cruza o eixo)
	var U := Vector3.UP
	var d := DUR_OFERTA
	return [
		# 1 · ampla, por trás e acima do jogador: o título entra; o Barba Negra ri ao fundo.
		{"dur": d[0], "fade_in": 0.8, "fov": 50.0, "de": jp + f * 4.2 + l * 2.8 + U * 2.4, "de_fim": jp + f * 3.4 + l * 2.3 + U * 2.0,
			"para": meio + U * 1.0, "ao_entrar": _o1_entrar, "atualizar": _o1},
		# 2 · close no Barba Negra: a oferta (1ª fala), rindo.
		{"dur": d[1], "fov": 45.0, "tremor": 0.012, "de": rb + f * 2.1 + l * 0.75, "de_fim": rb + f * 1.6 + l * 0.55, "para": rb - U * 0.12,
			"legenda": _linha("oferta", 0), "ao_entrar": _tirar_titulo, "atualizar": _o2},
		# 3 · plano médio do outro lado: a recompensa (2ª fala), gesticulando.
		{"dur": d[2], "fov": 48.0, "de": rb + f * 2.8 - l * 1.3 - U * 0.35, "de_fim": rb + f * 2.4 - l * 1.0 - U * 0.3, "para": rb - U * 0.45,
			"legenda": _linha("oferta", 1), "atualizar": _o3},
		# 4 · sobre o ombro do Barba Negra: o jogador acena com a cabeça.
		{"dur": d[3], "fov": 46.0, "de": rb - f * 1.6 + l * 1.25 + U * 0.3, "de_fim": rb - f * 1.35 + l * 1.15 + U * 0.25, "para": rj - U * 0.05,
			"atualizar": _o4},
		# 5 · perfil → por cima do ombro dele, olhando o horizonte para onde ele APONTA (a direção real do mímico).
		# Corpo INTEIRO de lado (vê o giro e o braço esticado); a câmera recua e sobe para trás do ombro e o braço leva o olho ao fundo.
		# Caminho achado por busca (03/12/2026): o alvo do olhar desliza em linha reta e um alvo a 25 m tirava ele do quadro em 1 s; este mantém
		# o Barba Negra a no máximo ~22° do eixo do começo ao fim (metade do campo horizontal ≈ 41° em 16:9). Teste: "fica no quadro".
		{"dur": d[4], "fov": 52.0, "de": bn + lm * 4.6 + m * 0.6 + U * 1.5, "para": rb - U * 0.5 + m * 0.8,
			"de_fim": bn + lm * 2.2 - m * 3.2 + U * 2.5, "para_fim": bn + m * 3.0 + U * 1.2,
			"legenda": _linha("andamento", 0), "atualizar": _o5},
	]


func _o1_entrar() -> void:
	painel_titulo(titulo_da_missao(MISSAO), str(Missoes.dados(MISSAO).get("nome", "Resgate o baú")).to_upper())


func _o1(t: float, _d: float) -> void:
	_pose_npc(_riso(t))
	_pose_j(_parado(t))


func _o2(t: float, _d: float) -> void:
	_pose_npc(_misturar(_riso(t), _fala(t), smoothstep(1.4, 2.2, t)))
	_pose_j(_parado(t))


func _o3(t: float, _d: float) -> void:
	_pose_npc(_fala(t + 3.0))
	_pose_j(_parado(t))


func _o4(t: float, _d: float) -> void:
	_pose_j(_aceno(t))
	_pose_npc(_fala(t * 0.3))


func _o5(t: float, _d: float) -> void:
	_npc.global_rotation.y = lerp_angle(_yaw_para(_g["f"]), _yaw_para(_g["m"]), smoothstep(0.1, 0.9, t))
	_pose_npc(_misturar(_fala(t), _aponta(t), smoothstep(0.5, 1.1, t)))
	_pose_j(_parado(t))


# ------------------------------------------------------------------ ATO 2 — a entrega
func _planos_entrega() -> Array[Dictionary]:
	var f: Vector3 = _g["f"]
	var l: Vector3 = _g["l"]
	var rb: Vector3 = _g["rosto_npc"]
	var rj: Vector3 = _g["rosto_j"]
	var jp: Vector3 = _g["j"]
	var bp: Vector3 = _g["bau"]
	var meio: Vector3 = _g["meio"]
	var hj: float = _g["h_j"]
	var U := Vector3.UP
	_g["nas_maos"] = jp - f * 0.5 + U * hj * 0.5
	_g["na_mao"] = jp - f * 0.35 + U * hj * 1.08
	var d := DUR_ENTREGA
	return [
		# 1 · baixo e de lado: o jogador com o Baú misterioso nos braços; o Barba Negra ao fundo.
		{"dur": d[0], "fade_in": 0.7, "fov": 52.0, "de": jp + l * 2.5 + f * 0.4 + U * 0.9, "de_fim": jp + l * 2.1 + f * 0.1 + U * 1.0,
			"para": jp + U * hj * 0.55 - f * 0.5, "atualizar": _e1},
		# 2 · close no Barba Negra: "é esse mesmo!".
		{"dur": d[1], "fov": 45.0, "tremor": 0.012, "de": rb + f * 2.0 + l * 0.7, "de_fim": rb + f * 1.6 + l * 0.5, "para": rb - U * 0.12,
			"legenda": _linha("pronta", 0), "atualizar": _e2},
		# 3 · os dois de lado: o jogador estende o baú e o pousa no chão entre eles (baque).
		{"dur": d[2], "fov": 50.0, "de": meio + l * 3.8 + U * 1.5, "de_fim": meio + l * 3.4 + U * 1.3, "para": meio + U * 0.9, "atualizar": _e3},
		# 4 · close baixo no baú: a tampa ABRE, luz dourada, moedas saltam; "MISSÃO CUMPRIDA", +XP, +moedas.
		{"dur": d[3], "fov": 48.0, "de": bp + l * 1.3 + f * 0.6 + U * 1.15, "de_fim": bp + l * 1.0 + f * 0.5 + U * 1.05, "para": bp + U * 0.25,
			"ao_entrar": _e4_entrar, "atualizar": _e4},
		# 5 · a Ushi Ushi no Mi sobe do baú girando; o Barba Negra ergue os braços.
		{"dur": d[4], "fov": 50.0, "de": bp + l * 2.3 + f * 0.9 + U * 0.8, "de_fim": bp + l * 1.9 + f * 0.7 + U * 1.3,
			"para": bp + U * 1.0, "para_fim": bp + U * 1.7, "ao_entrar": _e5_entrar, "atualizar": _e5},
		# 6 · por trás do Barba Negra: a fruta voa até a mão erguida do jogador e é guardada.
		{"dur": d[5], "fov": 48.0, "de": rb - f * 1.7 + l * 1.4 + U * 0.35, "de_fim": rb - f * 1.45 + l * 1.25 + U * 0.25, "para": rj,
			"atualizar": _e6},
		# 7 · plano médio do Barba Negra rindo: a fala final. Sem fade no último plano (a cena corta para o jogo).
		{"dur": d[6], "fov": 47.0, "tremor": 0.01, "de": rb + f * 2.5 + l * 1.0 - U * 0.2, "de_fim": rb + f * 2.0 + l * 0.8 - U * 0.15,
			"para": rb - U * 0.3, "legenda": _linha("concluida", 0), "ao_entrar": _e7_entrar, "atualizar": _e7},
	]


func _e1(t: float, _d: float) -> void:
	_bau_em(_g["nas_maos"], 0.0)
	_pose_j(_carrega(t))
	_pose_npc(_riso(t * 0.6))


func _e2(t: float, _d: float) -> void:
	_bau_em(_g["nas_maos"], 0.0)
	_pose_j(_carrega(t))
	_pose_npc(_riso(t))


func _e3(t: float, _d: float) -> void:
	var k := smoothstep(0.7, 1.6, t)
	_bau_em((_g["nas_maos"] as Vector3).lerp(_g["bau"], k) + Vector3.UP * sin(k * PI) * 0.35, 0.0)
	_pose_j(_misturar(_carrega(t), _estende(), smoothstep(0.0, 0.7, t) * (1.0 - smoothstep(1.7, 2.4, t))))
	_pose_npc(_fala(t))
	if t >= 1.6:
		_uma_vez("pousa", _som.bind("bau_pousa", 0.0))


## O som próprio da ABERTURA (`bau_abertura`, pedido do dono 03/12/2026) dita o tempo deste plano: fecho destrava em 0 s (a tampa treme no trinco),
## a dobradiça range de 0,25 a 1,05 s (a tampa sobe junto), bate no batente em 1,05 s (as moedas saltam) e o tesouro brilha depois.
func _e4_entrar() -> void:
	_som("bau_abertura", 0.0)


func _e4(t: float, _d: float) -> void:
	var dados := Missoes.dados(MISSAO)
	var aberto := smoothstep(0.25, 1.05, t)
	if t < 0.2:
		aberto = 0.025 * absf(sin(t * 55.0))       # o trinco solta: a tampa dá dois pulinhos antes de abrir
	_bau_em(_g["bau"], aberto)
	_pose_j(_parado(t))
	_pose_npc(_fala(t))
	if t >= 0.95:
		_uma_vez("moedas", _soltar_moedas_do_bau)
	if t >= 1.1:
		_uma_vez("titulo2", painel_titulo.bind("MISSÃO CUMPRIDA", str(dados.get("nome", ""))))
	if t >= 1.6:
		_uma_vez("xp", painel_cartao.bind("icone_xp", "+%d XP" % int(dados.get("xp", 0)), Color(0.55, 0.95, 0.45)))
	if t >= 2.2:
		_uma_vez("ouro", painel_cartao.bind("icone_moedas", "+%d moedas" % int(dados.get("ouro", 0)), EstiloDaHistoria.DOURADO))


func _e5_entrar() -> void:
	_criar_fruta((_g["bau"] as Vector3) + Vector3.UP * 0.3)
	_som("fruta_surge", 0.0)


func _e5(t: float, _d: float) -> void:
	var bp: Vector3 = _g["bau"]
	_bau_em(bp, 1.0)
	if is_instance_valid(fruta):
		fruta.global_position = bp + Vector3.UP * (lerpf(0.3, 1.7, smoothstep(0.0, 1.8, t)) + 0.06 * sin(t * 3.0))
	_pose_npc(_misturar(_fala(t), _celebra(t), smoothstep(0.3, 1.0, t)))
	_pose_j(_parado(t))
	if t >= 1.4:
		_uma_vez("fruta", _cartao_da_fruta)
	if t >= 2.6:
		_uma_vez("tira_titulo", _tirar_titulo)


func _cartao_da_fruta() -> void:
	var nome := PerfilDeFrutas.nome_da_fruta(str(Missoes.dados(MISSAO).get("fruta", FRUTA)))
	if painel != null:
		painel.cartao(_icone_da_fruta(), nome, Color(1.0, 0.82, 0.45))


func _e6(t: float, _d: float) -> void:
	var bp: Vector3 = _g["bau"]
	_bau_em(bp, 1.0)
	var k := smoothstep(0.0, 1.4, t)
	if is_instance_valid(fruta):
		fruta.global_position = (bp + Vector3.UP * 1.7).lerp(_g["na_mao"], k) + Vector3.UP * sin(k * PI) * 0.9
		fruta.scale = Vector3.ONE * (1.0 - smoothstep(2.2, 2.9, t) * 0.95)
	_pose_j(_misturar(_parado(t), _pega(), smoothstep(0.8, 1.3, t) * (1.0 - smoothstep(2.3, 2.9, t))))
	_pose_npc(_fala(t))
	if t >= 1.0:
		_uma_vez("tira_cartoes", _tirar_cartoes)


func _e7_entrar() -> void:
	if is_instance_valid(fruta):
		fruta.queue_free()


func _e7(t: float, _d: float) -> void:
	_bau_em(_g["bau"], 1.0)
	_pose_npc(_riso(t))
	_pose_j(_parado(t))


# ------------------------------------------------------------------ objetos da cena
## O Baú misterioso (as mesmas texturas do drop) com a tampa num PIVÔ na dobradiça de trás; a frente vira para o lado da câmera.
func _montar_bau() -> void:
	bau = Node3D.new()
	bau.name = "BauDaCena"
	_raiz_do_mundo().add_child(bau)
	var corpo := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(0.62, 0.34, 0.44)
	corpo.mesh = b
	corpo.material_override = BauMisteriosoDrop.material_madeira("mimico_corpo", Color(0.52, 0.33, 0.14))
	corpo.position.y = 0.17
	bau.add_child(corpo)
	tampa = Node3D.new()
	tampa.name = "Tampa"
	tampa.position = Vector3(0, 0.34, -0.22)
	bau.add_child(tampa)
	var tp := MeshInstance3D.new()
	var tb := BoxMesh.new()
	tb.size = Vector3(0.64, 0.14, 0.46)
	tp.mesh = tb
	tp.material_override = BauMisteriosoDrop.material_madeira("mimico_tampa", Color(0.6, 0.38, 0.17))
	tp.position = Vector3(0, 0.07, 0.22)
	tampa.add_child(tp)
	var ouro := StandardMaterial3D.new()
	ouro.albedo_color = Color(0.95, 0.8, 0.25)
	ouro.metallic = 0.6
	ouro.roughness = 0.35
	for z in [-0.15, 0.15]:
		var aro := MeshInstance3D.new()
		var ab := BoxMesh.new()
		ab.size = Vector3(0.66, 0.36, 0.05)
		aro.mesh = ab
		aro.material_override = ouro
		aro.position = Vector3(0, 0.17, z)
		aro.rotation.y = PI * 0.5
		aro.scale = Vector3(0.07, 1.0, 13.0)
		bau.add_child(aro)
	var fecho := MeshInstance3D.new()
	var fb := BoxMesh.new()
	fb.size = Vector3(0.1, 0.12, 0.04)
	fecho.mesh = fb
	fecho.material_override = ouro
	fecho.position = Vector3(0, 0.07, 0.46)
	tampa.add_child(fecho)
	# O tesouro lá dentro: uma camada de moedas (aparece quando a tampa abre) e a luz que muda de roxo para dourado.
	var tesouro := MeshInstance3D.new()
	var tsb := BoxMesh.new()
	tsb.size = Vector3(0.56, 0.04, 0.38)
	tesouro.mesh = tsb
	var brilho := StandardMaterial3D.new()
	brilho.albedo_color = Color(1.0, 0.82, 0.3)
	brilho.emission_enabled = true
	brilho.emission = Color(1.0, 0.75, 0.25)
	brilho.emission_energy_multiplier = 0.6
	tesouro.material_override = brilho
	tesouro.position.y = 0.31
	bau.add_child(tesouro)
	_luz_bau = OmniLight3D.new()
	_luz_bau.light_color = Color(0.7, 0.5, 1.0)
	_luz_bau.light_energy = 0.6
	_luz_bau.omni_range = 3.5
	_luz_bau.position.y = 0.5
	bau.add_child(_luz_bau)
	var f: Vector3 = _g["f"]
	var l: Vector3 = _g["l"]
	_frente_do_bau = (l + f * 0.4).normalized()
	_bau_em(_g["j"], 0.0)



## Põe o baú em `onde` (base no ponto) com a tampa aberta `aberto` (0..1); a luz vai de roxo discreto a dourado forte.
func _bau_em(onde: Vector3, aberto: float) -> void:
	if not is_instance_valid(bau):
		return
	bau.global_position = onde
	bau.look_at(onde - _frente_do_bau, Vector3.UP)          # look_at aponta −Z: a FRENTE (+Z, o fecho) fica para a câmera
	if is_instance_valid(tampa):
		tampa.rotation.x = -deg_to_rad(112.0) * aberto
	if is_instance_valid(_luz_bau):
		_luz_bau.light_color = Color(0.7, 0.5, 1.0).lerp(Color(1.0, 0.8, 0.35), aberto)
		_luz_bau.light_energy = lerpf(0.6, 2.4, aberto)


## As moedas saltam DE DENTRO do baú e deitam no chão em volta.
func _soltar_moedas_do_bau() -> void:
	var bp: Vector3 = _g["bau"]
	_soltar_moedas(bp + Vector3.UP * 0.4, bp.y + 0.01)


func _criar_fruta(onde: Vector3) -> void:
	if is_instance_valid(fruta):
		fruta.queue_free()
	fruta = Node3D.new()
	fruta.name = "FrutaDaCena"
	var raiz := bau.get_parent() if is_instance_valid(bau) else self
	raiz.add_child(fruta)
	var modelo := AlimentosVoxel.instanciar(AlimentosVoxel.PREFIXO_AKUMA + FRUTA)
	if modelo != null:
		modelo.scale = Vector3.ONE * 2.2           # 0,2 m na mão → 0,44 m na cena (ela é o centro do plano)
		fruta.add_child(modelo)
	else:
		var esfera := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.2
		sm.height = 0.4
		esfera.mesh = sm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.97, 0.89, 0.49)
		esfera.material_override = mat
		fruta.add_child(esfera)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.85, 0.45)
	luz.light_energy = 1.6
	luz.omni_range = 2.6
	fruta.add_child(luz)
	fruta.global_position = onde


func _icone_da_fruta() -> Texture2D:
	return icone_da_fruta(FRUTA)


# ------------------------------------------------------------------ poses só desta cena (as comuns estão em `CenaDeMissao`)
static func _carrega(s: float) -> Dictionary:
	return {"UpperArm_R": Vector3(60, 0, -10), "UpperArm_L": Vector3(60, 0, 10), "ForeArm_R": Vector3(40, 0, 0), "ForeArm_L": Vector3(40, 0, 0),
		"Torso": Vector3(-4.0 + 1.0 * sin(s * 1.6), 0, 0)}


static func _estende() -> Dictionary:
	return {"UpperArm_R": Vector3(86, 0, -6), "UpperArm_L": Vector3(86, 0, 6), "ForeArm_R": Vector3(6, 0, 0), "ForeArm_L": Vector3(6, 0, 0), "Torso": Vector3(10, 0, 0)}


static func _pega() -> Dictionary:
	return {"UpperArm_R": Vector3(150, 0, 8), "ForeArm_R": Vector3(14, 0, 0), "Head": Vector3(-12, 0, 0)}
