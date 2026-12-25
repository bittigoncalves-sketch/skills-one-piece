extends RefCounted
## OCEAN MAN (Stand, 22/12/2026) — roteiro em `remaster/ocean_man/README.md`, quadros em `clipes.json` (30 q/s, locais). O dono mantém o próprio corpo
## (gestos do capitão, `tools/bake_ocean_man.gd`); o Stand e os efeitos vêm do palco (`ocean_man/palco.gd`). Clique, Z, X, C, V, F, G.
## Alcances "de ensaio" (`ENSAIO`) são os do alvo na cena do Codex: o palco encurta/estica até o alvo travado, e o dano usa o MESMO ponto.

const Prontos := preload("res://src/combat/akumas/stands/efeitos_prontos.gd")
const Palco := preload("res://src/combat/akumas/ocean_man/palco.gd")
const Aviso := preload("res://src/combat/akumas/ocean_man/aviso_paralisado.gd")
const Sons := preload("res://src/combat/akumas/ocean_man/sons.gd")
const Corrente := preload("res://src/combat/akumas/ocean_man/corrente_dagua.gd")
const Fitas := preload("res://src/combat/akumas/ocean_man/fitas.gd")
const META_MARCA := "ocean_marca_ate"
const META_CENA := "ocean_golpe"
const MARCA_DURA := 10.0
const FPS := 30.0
const REACAO := "res://src/combat/reacao_de_golpe.gd"


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"M1": return Rajada.new()
		"X": return Canhoes.new()
		"Z": return Ancora.new()
		"C": return Metralhadora.new()
		"V": return Dominio.new()
		"F": return Voo.new()
		"G": return Onda.new()
	return null


## Há uma técnica mostrando o Stand deste dono?
static func em_cena(dono: Node) -> bool:
	var g = dono.get_meta(META_CENA) if dono.has_meta(META_CENA) else null          # `get_meta(k, null)` acusa erro
	return is_instance_valid(g) and not (g as Node).is_queued_for_deletion()


static func marcado(alvo: Node) -> bool:
	return Time.get_ticks_msec() < int(alvo.get_meta(META_MARCA, 0))


## Janela de controle: o alvo não age, mas continua podendo ser puxado. Sistema central da reação de golpe; sem ele, a interrupção do próprio corpo.
static func paralisar(alvo: Node3D, seg: float) -> void:
	if not is_instance_valid(alvo) or seg <= 0.0:
		return
	alvo.set_meta("ocean_paralisia_ms", Time.get_ticks_msec() + int(seg * 1000.0))          # para HUD/teste saberem a janela pedida
	if ResourceLoader.exists(REACAO):
		load(REACAO).paralisar(alvo, seg)
	elif alvo.has_method("interromper") and not AkumaGolpe.imune_a_prisao(alvo):
		alvo.call("interromper", seg)


class Tecnica extends AkumaGolpe:
	const POSE := "codex"
	var ensaio := 0.0          # m do GLB até o alvo de ensaio; 0 = o palco não encurta (F e G)
	var encosta := false       # o palco anda até o alvo em vez de esticar
	var preso := 1.5           # s em que o dono fica no gesto
	var dura := 2.5
	var palco: Node3D
	var sons: Node3D
	var _eventos: Array = []   # [quadro, Callable]
	var _solto := false
	var _gesto: Animation

	# ---------------------------------------------------------------- antes do disparo (só o servidor; o resultado viaja em `extra`)
	func mirar_assistido() -> void:
		_preparar()
		var alcance := float(g.get("alcance", 8.0))
		var alvo := _escolher(alcance)
		var longe := ensaio * Palco.ESCALA
		var tem := alvo != null
		if tem:
			var ate := alvo.global_position - pes()
			ate.y = 0.0
			if ate.length_squared() > 0.04:
				dir = ate.normalized()
				mira = dir
			if ensaio > 0.0:
				longe = clampf(ate.length(), longe * 0.45, maxf(longe * 1.6, alcance if encosta else 0.0))
		extra = {"clipe": clipe_de(alvo), "longe": longe}
		ponto = pes() + dir * longe

	func _escolher(alcance: float) -> Node3D:
		return _travar(alcance)

	func _travar(alcance: float) -> Node3D:
		var melhor: Node3D = null
		var nota := INF
		for a in AkumaAcerto.alvos(dono.get_tree(), dono):
			if not AkumaGolpe.no_cone(AlvosDeGolpe.centro(a), pes() + Vector3.UP, dir, alcance, 70.0):
				continue
			var n := a.global_position.distance_to(pes()) - (100.0 if get_script().marcado_de(a) else 0.0)
			if n < nota:
				nota = n
				melhor = a
		return melhor

	## Quem está mais perto da MIRA (menor ângulo), não do corpo. Usado pelo Z e pelo X.
	func _mais_perto_da_mira(alcance: float, graus: float) -> Node3D:
		var de := peito()
		var para := rumo(de)
		var melhor: Node3D = null
		var menor := deg_to_rad(graus * 0.5)
		for a in AkumaAcerto.alvos(dono.get_tree(), dono):
			var v := AlvosDeGolpe.centro(a) - de
			if v.length() > alcance or v.length_squared() < 0.01:
				continue
			var ang := v.angle_to(para)
			if ang < menor:
				menor = ang
				melhor = a
		return melhor

	static func marcado_de(a: Node) -> bool:
		return Time.get_ticks_msec() < int(a.get_meta("ocean_marca_ate", 0))

	func clipe_de(_alvo: Node3D) -> String:
		return ""

	func no_ar() -> bool:
		return not no_chao()          # a cópia do convidado no servidor não faz física: `is_on_floor()` mentia

	func dados_extras() -> Dictionary:
		return extra

	func _preparar() -> void:
		pass

	# ---------------------------------------------------------------- em cena
	func _montar() -> void:
		_preparar()
		var clipe := str(extra.get("clipe", clipe_de(null)))
		var longe := float(extra.get("longe", ensaio * Palco.ESCALA))
		if dono.get("_yaw") != null:
			dono.set("_yaw", atan2(-dir.x, -dir.z))
		palco = Palco.criar(self)
		if ensaio > 0.0:
			if encosta:
				palco.desloca = longe / Palco.ESCALA - ensaio
			else:
				palco.k = longe / (ensaio * Palco.ESCALA)
		palco.posicionar(pes(), dir)
		palco.tocar(clipe)
		sons = Sons.criar(self, clipe, pes() + dir * longe + Vector3.UP * 1.05)
		var antigo = dono.get_meta("ocean_golpe") if dono.has_meta("ocean_golpe") else null
		if is_instance_valid(antigo) and antigo.palco != null:
			antigo.palco.mostrar_stand(false)          # só um Stand em cena: o da técnica mais nova
		dono.set_meta("ocean_golpe", self)
		var anim := _animador()
		var caminho := "res://assets/animations/ocean_man/%s.res" % clipe
		if anim != null and ResourceLoader.exists(caminho):
			anim.play_baked(load(caminho), 1.0, 0.0, "", preso + 0.1)
			_gesto = load(caminho)
		dono.set_meta("custom_pose", POSE)
		ocupado_ate = preso
		firmar(preso)
		_roteiro()

	func _roteiro() -> void:
		pass

	func em(quadro: float, o_que: Callable) -> void:
		_eventos.append([quadro, o_que])

	func _passo(dt: float) -> void:
		palco.passo(dt)
		_eventos_de_agora()
		sons.passo()
		_durante(dt)
		if not _solto and t >= preso:
			_largar()
		if t >= dura:
			encerrar(0.05)

	## Quadro do CLIPE. Nas técnicas com laço (F e G) ele volta atrás; `t` não.
	func quadro() -> float:
		return t * 30.0

	func _eventos_de_agora() -> void:
		while not _eventos.is_empty() and quadro() >= float(_eventos[0][0]):
			(_eventos.pop_front()[1] as Callable).call()

	## Para onde o dono está virado AGORA: a câmera no computador dele, o facing replicado nos outros peers.
	func rumo_do_dono() -> Vector3:
		var f: Vector3 = dono.call("_mira_do_voo") if e_dono_local() and dono.has_method("_mira_do_voo") else RosaDosVentos.frente(float(dono.get("net_facing")) if dono.get("net_facing") != null else 0.0)
		f.y = 0.0
		return f.normalized() if f.length_squared() > 0.0001 else dir

	## O corpo olha para `rumo_` enquanto a técnica mandar (o facing replica sozinho).
	func virar_corpo(rumo_: Vector3) -> void:
		if e_dono_local() and not _solto:
			dono.set_meta("frente_forcada", atan2(-rumo_.x, -rumo_.z))

	func _durante(_dt: float) -> void:
		pass

	## Alvos pela geometria em TODOS os peers (a marca aparece para o convidado); dano e controle são no-op sem `com_dano`.
	func na_faixa(de: Vector3, ate: Vector3, raio: float) -> Array[Node3D]:
		return AkumaAcerto.alvos(get_tree(), dono).filter(func(a: Node3D) -> bool: return AkumaGolpe.na_linha(AlvosDeGolpe.centro(a), de, ate, raio))

	func em_volta(centro: Vector3, raio: float) -> Array[Node3D]:
		return AkumaAcerto.perto(get_tree(), dono, centro, raio)

	## Acerta e paralisa até o fim da janela (quadro local, inclusive).
	func atingir(a: Node3D, dano: float, fim_da_janela := -1.0) -> void:
		if fim_da_janela >= 0:
			parar(a, fim_da_janela)
		acertar(a, dano)

	func acertar(a: Node3D, dano: float, de := Vector3.ZERO, mais: Dictionary = {}) -> void:
		if is_instance_valid(a):
			sons.contato(AlvosDeGolpe.centro(a))          # em todos os peers; o dano, só no servidor
		super.acertar(a, dano, de, mais)

	func parar(a: Node3D, fim_da_janela: float) -> void:
		var seg := (fim_da_janela + 1 - quadro()) / 30.0
		Aviso.mostrar(a, seg)                  # todos os peers desenham o aviso; o controle é só do servidor
		if com_dano:
			get_script().pedir_paralisia(a, seg)

	static func pedir_paralisia(a: Node3D, seg: float) -> void:
		load("res://src/combat/akumas/golpes/frutas/ocean_man.gd").paralisar(a, seg)

	func marcar(a: Node3D) -> void:
		a.set_meta("ocean_marca_ate", Time.get_ticks_msec() + 10000)
		desmarcar_visual(a)
		var copia: Node3D = palco.copia_da_marca()
		if copia == null:
			return
		var no := Node3D.new()
		no.name = "MarcaDaMare"
		a.add_child(no)
		no.position.y = 1.5
		no.add_child(copia)
		var relogio := Timer.new()
		no.add_child(relogio)
		relogio.timeout.connect(no.queue_free)
		relogio.start(10.0)

	func desmarcar(a: Node3D) -> void:
		a.remove_meta("ocean_marca_ate")
		desmarcar_visual(a)

	func desmarcar_visual(a: Node3D) -> void:
		var velha := a.get_node_or_null("MarcaDaMare")
		if velha != null:
			a.remove_child(velha)
			velha.queue_free()

	func _animador() -> Node:
		var rig = dono.get("_rig")
		return rig.procedural() if rig != null and rig.has_method("procedural") else null

	func _largar() -> void:
		_solto = true
		if is_instance_valid(dono) and dono.get_meta("custom_pose", "") == POSE and dono.has_meta("ocean_golpe") and dono.get_meta("ocean_golpe") == self:
			dono.remove_meta("custom_pose")
		if is_instance_valid(dono) and dono.has_meta("frente_forcada"):
			dono.remove_meta("frente_forcada")

	func cancelar() -> void:
		var anim := _animador() if is_instance_valid(dono) else null
		if anim != null:
			anim.play_baked(null)
		super.cancelar()

	func _exit_tree() -> void:
		if not _solto:
			_largar()
		if is_instance_valid(dono) and dono.has_meta("ocean_golpe") and dono.get_meta("ocean_golpe") == self:
			dono.remove_meta("ocean_golpe")
		super._exit_tree()


## Clique · Rajada do Capitão (refeita em 23/12/2026 sobre a metralhadora da Doll): dez socos alternados, um a cada três quadros, e um 11º pesado que
## marca e empurra (no ar, derruba). O Stand soca à esquerda do dono. Janela 10–56. Soma do dano igual à da versão de quatro socos (5,2 × `dano`).
class Rajada extends Tecnica:
	const QUADROS: Array[int] = [12, 15, 18, 21, 24, 27, 30, 33, 36, 39, 48]
	const RAPIDO := 0.3
	const PESADO := 2.2

	func _preparar() -> void:
		ensaio = 2.16
		encosta = true
		preso = 1.75
		dura = 2.33

	func clipe_de(_a: Node3D) -> String:
		return "Clique_Rajada_do_Capitao_Ar" if no_ar() else "Clique_Rajada_do_Capitao"

	func _roteiro() -> void:
		for i in QUADROS.size():
			em(QUADROS[i], _soco.bind(i))

	## Os socos seguem quem soca (pedido do dono, 23/12/2026): virar a mira no meio da rajada vira o Stand e o cone de dano junto.
	func _durante(dt: float) -> void:
		if _solto:
			return
		dir = dir.rotated(Vector3.UP, dir.signed_angle_to(rumo_do_dono(), Vector3.UP) * (1.0 - exp(-22.0 * dt))).normalized()
		mira = dir
		virar_corpo(dir)
		var perto := _travar(float(g.alcance))          # o punho encosta em quem estiver na frente agora
		var longe := clampf(((perto.global_position - pes()) * Vector3(1, 0, 1)).length(), 1.1, float(g.alcance)) if perto != null else ensaio * Palco.ESCALA
		extra.longe = lerpf(float(extra.get("longe", longe)), longe, 1.0 - exp(-14.0 * dt))
		palco.desloca = float(extra.longe) / Palco.ESCALA - ensaio
		palco.posicionar(pes(), dir)
		sons.ponta = pes() + dir * float(extra.get("longe", 2.2)) + Vector3.UP * 1.05

	func _soco(i: int) -> void:
		var ultimo := i == QUADROS.size() - 1
		var longe := float(extra.get("longe", 2.2))
		for a in AkumaAcerto.alvos(get_tree(), dono):
			if not AkumaGolpe.no_cone(AlvosDeGolpe.centro(a), pes() + Vector3.UP, dir, maxf(longe + 1.2, 3.4), 100.0):
				continue
			atingir(a, float(g.dano) * (PESADO if ultimo else RAPIDO), 56)
			if ultimo:
				marcar(a)
				empurrar(a, dir, float(g.empurra), 0.25)
				if com_dano and a is CharacterBody3D and not AkumaGolpe.e_chefe(a) and str(extra.get("clipe", "")).ends_with("_Ar"):
					(a as CharacterBody3D).velocity.y = -14.0          # no ar, o último punho derruba


## X · Maré de Canhões (23/12/2026: 1,5x mais rápido): os canhões apontam para o inimigo mais perto da MIRA e o acompanham entre os três tiros; sem ninguém,
## atiram para onde a mira aponta. O terceiro aplica a Marca. Janelas 22–25, 30–33, 38–43.
class Canhoes extends Tecnica:
	const TIROS: Array = [[22.0, 25.4], [30.0, 33.4], [38.0, 42.7]]
	const CONE := 70.0
	var _alvo: Node3D

	func _preparar() -> void:
		ensaio = 4.2
		preso = 1.45
		dura = 1.8

	func clipe_de(_a: Node3D) -> String:
		return "X_Mare_de_Canhoes_Ar" if no_ar() else "X_Mare_de_Canhoes"

	func mirar_assistido() -> void:
		_preparar()
		var alcance := float(g.alcance)
		var alvo := _mais_perto_da_mira(alcance, CONE)
		var onde := AlvosDeGolpe.centro(alvo) if alvo != null else peito() + rumo(peito()) * alcance
		var plano := (onde - pes()) * Vector3(1, 0, 1)
		if plano.length_squared() > 0.04:
			dir = plano.normalized()
			mira = dir
		extra = {"clipe": clipe_de(alvo), "longe": ensaio * Palco.ESCALA, "mirado": onde, "travou": alvo != null}
		ponto = onde

	func _roteiro() -> void:
		if bool(extra.get("travou", false)):          # cada peer acha o mesmo corpo pelo ponto que o servidor escolheu
			var menor := 3.0
			for a in AkumaAcerto.alvos(get_tree(), dono):
				var d := AlvosDeGolpe.centro(a).distance_to(extra.mirado)
				if d < menor:
					menor = d
					_alvo = a
		palco.mirar_canhoes(_mirado())
		for i in 3:
			em(TIROS[i][0], _tiro.bind(i))

	func _canal_voltou(_seg: float) -> void:
		_eventos.clear()
		_roteiro()
		palco.ir_para(t)
		sons.emendar("X", quadro(), quadro())

	func _mirado() -> Vector3:
		if is_instance_valid(_alvo):
			extra.mirado = AlvosDeGolpe.centro(_alvo)
		return extra.get("mirado", peito() + dir * 4.6)

	func _durante(_dt: float) -> void:
		palco.mira_dos_canhoes = _mirado()

	func _tiro(i: int) -> void:
		var de := peito()
		var onde := _mirado()
		for a in na_faixa(de, onde + (onde - de).normalized(), float(g.raio)):
			atingir(a, float(g.dano) * (1.4 if i == 2 else 1.0), TIROS[i][1])
			if i == 2:
				marcar(a)
		tremor(0.05, 0.15)


## Z · Âncora Fantasma (23/12/2026, pedido do dono): mira automática em quem estiver mais perto da mira (cone de 60°), a até 16 m; captura no 14,5, puxa no 17
## e o Stand emenda a Rajada do Capitão (28–67): dez socos e um último que arremessa. O marcado leva 1,5x na surra e a marca se gasta. Errou: volta vazia.
class Ancora extends Tecnica:
	const CONE := 60.0
	const EMENDA := 28.0           # quadro em que a surra começa
	const DO_CLIPE := 9.0          # quadro do clipe da Rajada em que ela entra (o primeiro soco é no 12)
	const FIM := 78.0              # quadro em que o alvo volta a agir
	const PERTO := 1.9             # m: onde o puxão larga o alvo
	var _pego: Node3D
	var _surrando := false
	var _forte := false            # tinha a Marca da Maré

	func _preparar() -> void:
		ensaio = 4.2
		preso = 1.0
		dura = 1.25

	func _escolher(alcance: float) -> Node3D:
		return _mais_perto_da_mira(alcance, CONE)

	func mirar_assistido() -> void:
		super.mirar_assistido()
		var alvo := _escolher(float(g.alcance))
		extra.longe = clampf(((alvo.global_position - pes()) * Vector3(1, 0, 1)).length(), 2.0, float(g.alcance)) if alvo != null else float(g.alcance)
		ponto = pes() + dir * float(extra.longe)
		if alvo != null:
			mira = (AlvosDeGolpe.centro(alvo) - peito()).normalized()          # alvo no alto: a linha da âncora sobe até ele
		else:
			mira = dir                    # sem ninguém: reta para a frente, até o fim do alcance

	func clipe_de(_a: Node3D) -> String:
		return "Z_Puxao_sem_marca"

	func _roteiro() -> void:
		em(14.5, _capturar)
		em(17, _puxar)
		em(EMENDA, _comecar_surra)

	func _capturar() -> void:
		var de := peito()
		var longe := float(extra.get("longe", 4.6)) + 0.8
		var ate := de + mira * (longe / maxf(Vector2(mira.x, mira.z).length(), 0.3))
		for a in na_faixa(de, ate, float(g.raio)):
			if _pego == null or a.global_position.distance_to(pes()) < _pego.global_position.distance_to(pes()):
				_pego = a
		if _pego != null:
			_forte = marcado_de(_pego)
			atingir(_pego, float(g.dano), FIM)

	func _puxar() -> void:
		if is_instance_valid(_pego):
			var vem := (pes() - _pego.global_position) * Vector3(1, 0, 1)
			empurrar(_pego, vem, maxf(vem.length() - PERTO, 0.0), 0.33)

	## A corrente trouxe o inimigo: o Stand emenda a Rajada do Capitão nele. Quem não é puxado (chefe) apanha onde está: o punho espectral vai até lá.
	func _comecar_surra() -> void:
		if not is_instance_valid(_pego):
			return
		_surrando = true
		var clipe := "Clique_Rajada_do_Capitao_Ar" if no_ar() else "Clique_Rajada_do_Capitao"
		preso = (EMENDA + 56.0 - DO_CLIPE) / 30.0
		dura = preso + 0.5
		ocupado_ate = preso
		firmar(preso - t)
		palco.k = 1.0
		palco.tocar(clipe, DO_CLIPE / 30.0, 0.08)
		var anim := _animador()
		var caminho := "res://assets/animations/ocean_man/%s.res" % clipe
		if anim != null and ResourceLoader.exists(caminho):
			_gesto = load(caminho)
			anim.play_baked(_gesto, 1.0, DO_CLIPE / 30.0, "", 56.0 / 30.0)
		sons.emendar("M1", DO_CLIPE, EMENDA)
		for i in Rajada.QUADROS.size():
			em(EMENDA + Rajada.QUADROS[i] - DO_CLIPE, _soco.bind(i))

	func _durante(_dt: float) -> void:
		if not _surrando or _solto or not is_instance_valid(_pego):
			return
		var ate := (_pego.global_position - pes()) * Vector3(1, 0, 1)
		if ate.length_squared() > 0.04:
			dir = ate.normalized()
		virar_corpo(dir)
		palco.desloca = maxf(ate.length(), 1.1) / Palco.ESCALA - 2.16
		palco.posicionar(pes(), dir)
		sons.ponta = AlvosDeGolpe.centro(_pego)

	func _soco(i: int) -> void:
		if not is_instance_valid(_pego):
			return
		var ultimo := i == Rajada.QUADROS.size() - 1
		var total := float(g.soco) * (1.5 if _forte else 1.0)          # metade nos dez rápidos, metade no último
		acertar(_pego, total * 0.5 if ultimo else total * 0.05)
		Prontos.acerto(get_tree(), AlvosDeGolpe.centro(_pego), -dir, Color("4fc4ff"), Prontos.Estilo.CRITICO if ultimo else Prontos.Estilo.FAISCA, 2.0 if ultimo else 1.0)
		if ultimo:
			desmarcar(_pego)
			empurrar(_pego, dir, float(g.empurra), 0.3)
			tremor(0.2, 0.35)


## C · Metralhadora das Profundezas (23/12/2026, no lugar da Prisão): o marcado é puxado para a frente dos punhos (4); 24 socos, um a cada dois quadros
## (14–60), com fitas; o último (72) arremessa. Paralisa até o 80. Soma do dano igual à da Prisão: `dano` no último, `pulso` × 3 dividido pelos rápidos.
class Metralhadora extends Tecnica:
	const RAPIDOS := 24
	const FINAL := 72
	const FIM := 80.0
	const CIANO := Color(0.16, 0.8, 1.0, 1.0)
	const DOURADO := Color(1.0, 0.72, 0.28, 0.9)
	var fitas: Node3D

	func _preparar() -> void:
		ensaio = 2.2
		encosta = true
		preso = 2.65
		dura = 3.2

	func clipe_de(_a: Node3D) -> String:
		return "C_Metralhadora_das_Profundezas_Ar" if no_ar() else "C_Metralhadora_das_Profundezas"

	func _roteiro() -> void:
		fitas = Fitas.criar(self)
		em(4, _puxar)
		for i in RAPIDOS:
			em(14 + 2 * i, _soco.bind(i))
		em(FINAL, _soco.bind(RAPIDOS))

	func _canal_voltou(_seg: float) -> void:
		_eventos.clear()
		for i in RAPIDOS:
			if 14 + 2 * i >= quadro():
				em(14 + 2 * i, _soco.bind(i))
		em(FINAL, _soco.bind(RAPIDOS))
		palco.ir_para(t)
		sons.emendar("C", quadro(), quadro())

	func _durante(dt: float) -> void:
		fitas.passo(dt)

	func _longe() -> float:
		return float(extra.get("longe", 2.4))

	func _na_frente() -> Array[Node3D]:
		return AkumaAcerto.alvos(get_tree(), dono).filter(func(a: Node3D) -> bool:
			return AkumaGolpe.no_cone(AlvosDeGolpe.centro(a), pes() + Vector3.UP, dir, maxf(_longe() + 1.4, 3.8), 110.0))

	func _puxar() -> void:
		var frente := pes() + dir * _longe()
		for a in em_volta(frente + Vector3.UP, float(g.raio) * 2.2):
			if marcado_de(a):
				parar(a, 14.0)
				var vai := (frente - a.global_position) * Vector3(1, 0, 1)
				empurrar(a, vai, vai.length(), 0.3)

	func _soco(i: int) -> void:
		var ultimo := i == RAPIDOS
		for a in _na_frente():
			atingir(a, float(g.dano) if ultimo else float(g.pulso) * 3.0 / RAPIDOS, FIM)
			if ultimo:
				empurrar(a, dir, 3.0, 0.25)
		_riscar(i, ultimo)
		tremor(0.22 if ultimo else 0.03, 0.4 if ultimo else 0.08)

	## A fita do punho que bateu e duas dos punhos espectrais em volta. `rng` tem a mesma semente em todos os peers.
	func _riscar(i: int, ultimo: bool) -> void:
		var contato := pes() + dir * _longe() + Vector3.UP * 1.25
		var punho: Vector3 = palco.punho("d" if ultimo or i % 2 == 1 else "e", contato)
		var lado := dir.cross(Vector3.UP).normalized()
		for n in (6 if ultimo else 3):
			var ang := i * 2.4 + n * TAU / (6.0 if ultimo else 3.0) + rng.randf_range(-0.3, 0.3)
			var fora := (lado * cos(ang) + Vector3.UP * sin(ang)) * (0.0 if n == 0 else rng.randf_range(0.35, 0.75))
			var chega := punho + fora * 0.55 + dir * 0.15
			var sai := punho - dir * rng.randf_range(1.5, 2.0) + fora * 1.5
			fitas.lancar(sai, chega, (0.34 if ultimo else 0.2) if n == 0 else 0.13, Vector2(cos(ang), sin(ang)) * 0.16,
				DOURADO if n == 1 and i % 3 == 0 or ultimo and n % 2 == 0 else CIANO, 0.42 if ultimo else 0.24)


## V · Domínio dos Sete Mares (23/12/2026, pedido do dono: em volta de quem usa): o redemoinho abre no próprio dono, que fica IMUNE enquanto ele gira; a
## corrente arrasta quem entra, no sentido em que a água roda (24–88), junta todos à frente (88–106), o punho gigante cai ali (108) e a onda expulsa (118).
## PARALISIA: do 24 ao 122 ninguém dentro age. Chefe apanha e fica paralisado, mas não é carregado.
class Dominio extends Tecnica:
	const ABRE := 24.0
	const FECHA := 122.0
	const JUNTA := 88.0
	const SOLTA := 116.0          # antes da expulsão: quem está preso não é empurrado
	const GIRO := 2.6             # rad/s, no mesmo sentido das peças "Vórtice" do clipe (medido: positivo em volta do Y)
	const ORBITA := 3.6           # m: a corrente puxa para esta volta
	const FONTE := "ocean_v"
	var _centro := Vector3.ZERO
	var _cativos: Array[Node3D] = []
	var _presos_no_vortice := {}
	var _proxima := ABRE

	func _preparar() -> void:
		ensaio = 6.3
		preso = 3.8
		dura = 4.8

	func mirar_assistido() -> void:
		_preparar()
		extra = {"clipe": clipe_de(null)}

	func clipe_de(_a: Node3D) -> String:
		return "V_Dominio_dos_Sete_Mares"

	func _roteiro() -> void:
		_centro = pes()
		palco.k = 1.0
		palco.recentra = ensaio
		palco.punho_perto = 2.1
		palco.passo(0.0)
		sons.ponta = _centro + Vector3.UP
		if com_dano:
			YamiImunidade.ligar(dono, FONTE)
		for q in [47, 76]:
			em(q, _corrente)
		em(108, _punho)
		em(118, _expulsar)
		em(FECHA, _abrir_guarda)

	func _onde_cai() -> Vector3:
		return _centro + dir * 4.4

	func _durante(dt: float) -> void:
		var q := t * 30.0
		if q >= ABRE and q < FECHA and q >= _proxima:
			_proxima = q + 2.0
			for a in em_volta(_centro + Vector3.UP, float(g.raio)):
				if not a in _cativos:
					_cativos.append(a)
					parar(a, FECHA)
		if not com_dano or q < ABRE or q >= SOLTA:
			return
		for a in _dentro():
			if AkumaGolpe.imune_a_prisao(a) or not a is CharacterBody3D:
				continue
			# direto no PresoNoCombo: `prender` recusa quem saiu de outro controle há menos de 2 s, e aqui não pode haver brecha
			if not _presos_no_vortice.has(a):
				_presos_no_vortice[a] = true
				PresoNoCombo.prender(a, (SOLTA - q) / 30.0)
			var corpo_ := a as CharacterBody3D
			var rel := (corpo_.global_position - _centro) * Vector3(1, 0, 1)
			var quer: Vector3
			if q < JUNTA:
				var r := maxf(rel.length(), 0.8)
				var novo := lerpf(r, ORBITA, minf(1.0, dt * 1.6))
				quer = _centro + (rel.normalized() if rel.length_squared() > 0.01 else dir).rotated(Vector3.UP, GIRO * dt) * novo
			else:
				quer = _centro + rel.lerp(_onde_cai() - _centro, minf(1.0, dt * 7.0))
			corpo_.velocity = Vector3.ZERO
			corpo_.move_and_collide((quer - corpo_.global_position) * Vector3(1, 0, 1))
			AkumaAcerto.travar(corpo_)

	func _dentro() -> Array[Node3D]:
		return _cativos.filter(func(a: Variant) -> bool: return is_instance_valid(a))

	func _corrente() -> void:
		for a in _dentro():
			acertar(a, float(g.corrente))
		tremor(0.05, 0.3)

	func _punho() -> void:
		sons.ponta = _onde_cai() + Vector3.UP
		for a in _dentro():
			acertar(a, float(g.dano))
		tremor(0.3, 0.6)

	func _expulsar() -> void:
		for a in _dentro():
			var fora := a.global_position - _centro
			fora.y = 0.0
			empurrar(a, fora if fora.length_squared() > 0.04 else dir, float(g.empurra), 0.3)

	func _abrir_guarda() -> void:
		if com_dano and is_instance_valid(dono):
			YamiImunidade.desligar(dono, FONTE)

	func cancelar() -> void:
		for a in _presos_no_vortice:
			if is_instance_valid(a):
				PresoNoCombo.liberar(a)
		super.cancelar()

	func _exit_tree() -> void:
		_abrir_guarda()
		super._exit_tree()


## Técnica pilotada (F e G, 23/12/2026): o clipe tem entrada, um LAÇO de 44 quadros e saída; no laço quem manda no corpo é o jogador. O computador do dono
## move o corpo (`velocidade`), os outros peers seguem a posição e o facing replicados; o servidor decide quando acaba (`_pedir_fim`).
class Pilotada extends Tecnica:
	var laco := Vector2(20, 64)
	var q := 0.0                   # quadro do clipe
	var _sair_ja := false          # o fim chegou pela rede antes do laço
	var saindo := false            # passou do laço: não volta mais
	var voltas := 0
	var _desde := 0.0              # s no laço
	var _rumo := Vector3.FORWARD
	var _antes := Vector3.ZERO
	var _vel := Vector3.ZERO       # velocidade medida (todos os peers)
	var _atravessados: Array[Node3D] = []
	var _rever := 0.0

	func _roteiro() -> void:
		_rumo = dir
		_antes = pes()
		if nativa != null:
			nativa.piloto = self
		ocupado_ate = INF          # até sair: atacar encerra (ver `AkumaNativa.iniciar`)

	func quadro() -> float:
		return q

	func _passo(dt: float) -> void:
		if not is_instance_valid(dono) or dono.get("morrendo") == true or interrompido():
			cancelar()
			return
		q += dt * 30.0
		if _sair_ja and q >= laco.x:
			encerrar_voo()
		if not saindo and q >= laco.y:
			q -= laco.y - laco.x
			voltas += 1
			_nova_volta()
		if q >= laco.x and not saindo:
			_desde += dt
		_vel = (pes() - _antes) / maxf(dt, 0.001)
		_antes = pes()
		palco.ir_para(q / 30.0)
		var anim := _animador()
		if anim != null and _gesto != null and not _solto:
			anim._baked_t = q / 30.0          # o gesto acompanha o clipe, inclusive na volta do laço
		_eventos_de_agora()
		sons.passo()
		_durante(dt)
		_abrir_caminho(dt)
		if not _solto and q >= preso * 30.0:
			_largar()
		if q >= dura * 30.0:
			encerrar(0.05)

	func _nova_volta() -> void:
		pass

	## Servidor: acabou (tempo, parede, água). Avisa os outros peers pelo mesmo caminho do segundo aperto.
	func _pedir_fim() -> void:
		if com_dano and not saindo and repetir() and nativa != null:
			nativa.controlador.mostrar_akuma("repetir", {"tecla": tecla})

	func repetir() -> bool:
		if saindo:
			return false
		if q < laco.x:
			_sair_ja = not com_dano
			return false
		encerrar_voo()
		return true

	## Atacar com outra técnica também cai aqui.
	func encerrar_voo() -> void:
		if saindo:
			return
		saindo = true
		q = laco.y
		ocupado_ate = 0.0

	## O corpo passa pelos inimigos em vez de esbarrar neles.
	func _abrir_caminho(dt: float) -> void:
		_rever -= dt
		if _rever > 0.0 or not dono is PhysicsBody3D:
			return
		_rever = 0.25
		for a in AkumaAcerto.alvos(get_tree(), dono):
			if a is PhysicsBody3D and not a in _atravessados and a.global_position.distance_to(dono.global_position) < 14.0:
				(dono as PhysicsBody3D).add_collision_exception_with(a)
				_atravessados.append(a)

	func _tecla(k: Key) -> float:
		return 1.0 if Input.is_physical_key_pressed(k) else 0.0

	func _soltar_corpo() -> void:
		if nativa != null and nativa.piloto == self:
			nativa.piloto = null
		for a in _atravessados:
			if is_instance_valid(a) and is_instance_valid(dono):
				(dono as PhysicsBody3D).remove_collision_exception_with(a)
		_atravessados.clear()
		var rig = dono.get("_camera") if is_instance_valid(dono) else null
		if rig != null and e_dono_local():
			rig.fator_fov = 1.0
			rig.pedir_folga(0.0, 0.0)

	func _largar() -> void:
		super._largar()
		_soltar_corpo()

	func _exit_tree() -> void:
		_soltar_corpo()
		super._exit_tree()


## F · Corrente do Stand (23/12/2026, no lugar da Passagem das Marés): o Stand puxa o dono para o ar numa corrente d'água. W/S/A/D para onde a câmera olha,
## Espaço/Ctrl sobe e desce, Shift acelera; F de novo, clique ou outra técnica pousa. Atravessar um inimigo fere (o marcado para por um instante).
class Voo extends Pilotada:
	const ALTURA_DO_CLIPE := 1.35          # o clipe já ergue os dois; aqui quem ergue é o corpo
	var corrente: MeshInstance3D
	var _inclina := 0.0
	var _voa := Vector3.ZERO          # velocidade do voo: a do corpo já vem com a gravidade descontada

	func _preparar() -> void:
		laco = Vector2(20, 64)
		preso = 80.0 / 30.0
		dura = 92.0 / 30.0

	func clipe_de(_a: Node3D) -> String:
		return "F_Corrente_do_Stand"

	func mirar_assistido() -> void:
		_preparar()
		extra = {"clipe": clipe_de(null)}

	func _roteiro() -> void:
		super._roteiro()
		corrente = Corrente.new()
		add_child(corrente)
		palco.para_baixo = true
		palco.guardar_repouso()
		palco.aguas_claras()

	func velocidade(atual: Vector3) -> Vector3:
		if not e_dono_local():
			return Vector3.ZERO
		if q < 7.0:
			return Vector3(0, minf(atual.y, 0.0), 0)
		if saindo:          # solta no ar com um resto de embalo: a queda é do jogo
			return Vector3(atual.x, maxf(atual.y - 0.5, -9.0), atual.z) * Vector3(0.96, 1, 0.96)
		var frente: Vector3 = dono.call("_mira_do_voo")
		var lado := frente.cross(Vector3.UP).normalized()
		var v := frente * (_tecla(KEY_W) - 0.5 * _tecla(KEY_S)) + lado * 0.7 * (_tecla(KEY_D) - _tecla(KEY_A))
		v = v.limit_length(1.0) * float(g.acelerado if Input.is_physical_key_pressed(KEY_SHIFT) else g.velocidade)
		v.y += float(g.sobe) * (_tecla(KEY_SPACE) - _tecla(KEY_CTRL))
		if q < laco.x and voltas == 0:          # o arranco: a corrente levanta o corpo
			v = v * 0.5 + dir * 4.0 + Vector3.UP * 7.0
		elif _tecla(KEY_CTRL) == 0.0 and v.y < 3.0 and not bate_parede(pes() + Vector3.UP * 0.5, pes() + Vector3.DOWN * 1.1).is_empty():
			v.y = 3.0          # colchão de água: rente ao chão a corrente sobe (Ctrl desce até encostar)
		_voa = _voa.lerp(v, 1.0 - exp(-7.0 * get_physics_process_delta_time()))
		return _voa

	func _durante(dt: float) -> void:
		var plano := _vel * Vector3(1, 0, 1)
		var quer := rumo_do_dono() if plano.length() < 2.0 else plano.normalized()
		if e_dono_local() and _tecla(KEY_S) > 0.0:
			quer = rumo_do_dono()
		_rumo = _rumo.rotated(Vector3.UP, _rumo.signed_angle_to(quer, Vector3.UP) * minf(1.0, dt * 8.0)).normalized()
		dir = _rumo
		virar_corpo(_rumo)
		var sobe := 0.0 if saindo else clampf(atan2(_vel.y, maxf(plano.length(), 6.0)), -0.7, 0.7)
		_inclina = lerpf(_inclina, sobe, minf(1.0, dt * 6.0))
		palco.posicionar(pes(), _rumo)
		palco.voar(_inclina * 0.6)
		corrente.passo(pes() + Vector3.UP * 0.45, dt, q > 7.0 and not saindo)
		if not saindo:
			for a in na_faixa(peito() - _vel * dt, peito() + _rumo * 0.8, float(g.raio)):
				if primeira_vez(a, "voo", float(g.de_novo)):
					atingir(a, float(g.dano), q + 7.0 if marcado_de(a) else -1.0)
					sons.tocar("corte_dagua", -4.0, 1.0, "corpo")
					tremor(0.06, 0.15)
			var rig = dono.get("_camera")
			if e_dono_local() and rig != null:
				var rapido := _vel.length() > float(g.velocidade) + 3.0
				rig.fator_fov = 1.2 if rapido else 1.1
				rig.pedir_folga(3.0 if rapido else 1.6, 0.4)

	func _nova_volta() -> void:
		sons.tocar("travessia", -14.0, 0.9, "corpo")

	## No alto o corpo cai sozinho: o gesto não prende depois do laço.
	func encerrar_voo() -> void:
		super.encerrar_voo()
		preso = 70.0 / 30.0


## G · Onda Final (23/12/2026: pilotada): o dono surfa EM CIMA da prancha por até `surfe` s; a onda vai para onde ele olha (A/D fecham a curva, W acelera, S freia).
## Quem a crista toca é ferido, paralisado e levado; no fim (tempo, parede ou G de novo) ela quebra no 123.
class Onda extends Pilotada:
	var _levados: Dictionary = {}          # alvo -> deslocamento em relação ao ponto de transporte
	var _chao_y := 0.0
	const TIQUE := 0.4                     # s entre as mordidas da onda
	const MEDO := 5.0                      # m em volta da crista em que ninguém reage
	var _travado := 0.0
	var _renovar := 0.0
	var _solta_em := Vector3.ZERO          # onde a onda quebrou: o palco para ali

	func _preparar() -> void:
		laco = Vector2(72, 116)
		preso = 146.0 / 30.0
		dura = 170.0 / 30.0

	func clipe_de(_a: Node3D) -> String:
		return "G_Onda_Final"

	func mirar_assistido() -> void:
		_preparar()
		var alvo := _travar(float(g.alcance))
		if alvo != null:
			var ate := (alvo.global_position - pes()) * Vector3(1, 0, 1)
			if ate.length_squared() > 0.04:
				dir = ate.normalized()
				mira = dir
		extra = {"clipe": "G_Onda_Final"}

	func _roteiro() -> void:
		super._roteiro()
		_chao_y = pes().y
		palco.preso_no_capitao = true
		em(122, func() -> void: palco.preso_no_capitao = false)
		em(123, _quebrar)

	## Altura da prancha agora, em metros do jogo.
	func altura() -> float:
		return palco.altura_do_capitao(q / 30.0)

	## Terra firme ou superfície do mar, o que estiver mais alto, no ponto e logo à frente (sobe degrau antes de bater nele).
	func _base_da_onda() -> float:
		var alto := -INF
		var fora: Array[RID] = [(dono as CollisionObject3D).get_rid()]
		for adiante in [0.0, 1.2, 2.6]:
			var p: Vector3 = pes() + _rumo * adiante
			var raio := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.2, p + Vector3.DOWN * 40.0, 1, fora)
			var bate := mundo_fisico().intersect_ray(raio)
			if not bate.is_empty() and not bate.collider is CharacterBody3D:
				alto = maxf(alto, bate.position.y)
			var mar := get_tree().get_first_node_in_group(&"oceano_historia")
			if mar != null and mar.visible:
				alto = maxf(alto, mar.superficie_em(p.x, p.z))
		return alto if alto > -INF else _chao_y

	func velocidade(atual: Vector3) -> Vector3:
		if not e_dono_local():
			return Vector3.ZERO
		var dt := get_physics_process_delta_time()
		_chao_y = lerpf(_chao_y, _base_da_onda(), minf(1.0, dt * 9.0))
		var v := Vector3.ZERO
		if q >= 122.0:          # a onda parou: o corpo desce com o clipe
			v = _rumo * maxf(palco.avanco_em((q + 1.0) / 30.0) - palco.avanco_em(q / 30.0), 0.0) * 30.0
		elif q >= 19.0:
			var quer: Vector3 = rumo_do_dono().rotated(Vector3.UP, 0.9 * (_tecla(KEY_A) - _tecla(KEY_D)))
			var giro := clampf(_rumo.signed_angle_to(quer, Vector3.UP), -float(g.giro) * dt, float(g.giro) * dt)
			_rumo = _rumo.rotated(Vector3.UP, giro).normalized()
			var ritmo := 1.0 + 0.3 * _tecla(KEY_W) - 0.4 * _tecla(KEY_S)
			ritmo *= smoothstep(19.0, 50.0, q) if voltas == 0 and not saindo else 1.0
			ritmo *= lerpf(1.0, 0.35, clampf((q - 116.0) / 6.0, 0.0, 1.0)) if saindo else 1.0
			v = _rumo * float(g.velocidade) * ritmo
		v.y = clampf((_chao_y + altura() - pes().y) * 14.0, -16.0, 16.0)
		return v

	func _durante(dt: float) -> void:
		if q < 122.0:
			_rumo = _rumo.normalized()          # a soma de giros pequenos afasta o comprimento de 1 e o Godot recusa o eixo
			if not e_dono_local():
				# giro em torno do eixo vertical: `slerp` entre rumos quase iguais tira o eixo de um número minúsculo e o Godot o recusa
				_rumo = _rumo.rotated(Vector3.UP, _rumo.signed_angle_to(rumo_do_dono(), Vector3.UP) * minf(1.0, dt * 14.0)).normalized()
			dir = _rumo
			_solta_em = pes()
			_solta_em.y -= altura()
		virar_corpo(_rumo)
		palco.posicionar(_solta_em, _rumo)
		if q >= 122.0:
			return          # a cena ficou onde a onda parou; o corpo anda o resto do clipe
		if e_dono_local():
			var rig = dono.get("_camera")
			if rig != null:
				rig.fator_fov = 1.15
				rig.pedir_folga(4.0, 0.4)
		if q >= 24.0 or voltas > 0:          # assim que a onda anda: esperando a crista fechar (54) ela passava por cima de quem estava perto
			_varrer(dt)
		if com_dano and q >= laco.x and not saindo:
			_travado = _travado + dt if (_vel * Vector3(1, 0, 1)).length() < float(g.velocidade) * 0.2 else 0.0
			if _desde >= float(g.surfe) or _travado > 0.35:
				_pedir_fim()

	func _ponto_da_crista() -> Vector3:
		return _solta_em + dir * 2.28 + Vector3.UP * altura() * 0.45          # o "transporte" do clipe, já com a curva da onda

	func _varrer(dt: float) -> void:
		var crista := _ponto_da_crista()
		var lado := dir.cross(Vector3.UP).normalized() * 1.5
		var meio := crista + Vector3.UP * 0.6
		for a in na_faixa(meio - lado, meio + lado, float(g.raio)):
			if _levados.has(a):
				continue
			atingir(a, float(g.captura), q + 68.0)
			_levados[a] = ((a.global_position - crista) * Vector3(1, 0, 1)).limit_length(1.8)
			sons.tocar("captura", -7.0, rng.randf_range(0.92, 1.1), "corpo")
		_renovar -= dt
		var renova := _renovar <= 0.0
		if renova:          # dano e paralisia constantes (23/12/2026, pedido do dono), inclusive em chefe e em quem a onda ainda vai alcançar
			_renovar = TIQUE
			for a in em_volta(crista, MEDO):
				parar(a, q + 24.0)
			for a in _levados:
				if is_instance_valid(a) and (a as Node3D).global_position.distance_to(crista) < MEDO:
					acertar(a, float(g.arrasto))
		for a in _levados:
			if not is_instance_valid(a) or AkumaGolpe.e_chefe(a):
				continue
			if renova:          # preso enquanto a onda o leva, dure o que durar
				parar(a, q + 36.0)
			if com_dano and a is CharacterBody3D:
				var falta: Vector3 = crista + (_levados[a] as Vector3) - (a as Node3D).global_position
				(a as CharacterBody3D).velocity = Vector3.ZERO
				(a as CharacterBody3D).move_and_collide(falta.limit_length(float(g.velocidade) * 2.5 * dt))
				AkumaAcerto.travar(a)

	func _nova_volta() -> void:
		if voltas % 2 == 0:
			sons.tocar("onda", -9.0, 1.0, "corpo")

	func _quebrar() -> void:
		for a in _levados:
			if is_instance_valid(a) and (a as Node3D).global_position.distance_to(_solta_em) < 9.0:
				desmarcar(a)
				acertar(a, float(g.dano))
				if com_dano and not AkumaGolpe.e_chefe(a):
					AkumaAcerto.atirar(a, (a as Node3D).global_position - dir, 9.0, 6.0)
		tremor(0.35, 0.7)
