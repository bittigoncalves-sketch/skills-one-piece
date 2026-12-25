extends RefCounted
## Mochi Mochi no Mi (19/12/2026, especificação do dono + kit do Codex): clique Combo de Punhos, Z Soco Mochi, X Chão Pegajoso,
## C Mochi Espinhoso, V Metralhadora de Mochi, F Roda de Mochi. Números em `AkumaRegras` (metros); corpo em `animations/codex/mochi_mochi_*.res`.
## Todos os peers detectam (o desenho do convidado para onde o do servidor para); dano só no servidor (`acertar`).

static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"M1": return Combo.new()
		"Z": return Soco.new()
		"X": return Chao.new()
		"C": return Espinhoso.new()
		"V": return Metralhadora.new()
		"F": return Roda.new()
	return null


class Mochi extends AkumaGolpe:
	const Pecas := preload("res://src/combat/akumas/mochi_pecas.gd")
	const CLIPE := "res://assets/animations/codex/mochi_mochi_%s.res"
	const POSE := "codex"
	const BRANCO := Color("fff6ee")
	const SOM := "res://assets/audio/frutas_codex/mochi/%s.wav"
	var _solta_em := -1.0
	var _socos: Array = []
	var _clipe: Animation
	var _sons: Array[AudioStreamPlayer3D] = []
	var _pinos := {}                   # alvo -> {onde, ate}; só no servidor

	## Trecho [de, ate) de uma faixa do kit (`ate` < 0 = até o fim). O tocador fica na cena: a cauda não morre com o golpe.
	func tocar(faixa: String, de := 0.0, ate := -1.0, onde := Vector3.INF) -> AudioStreamPlayer3D:
		var caminho := SOM % faixa
		if not ResourceLoader.exists(caminho) or not is_inside_tree():
			return null
		var p := AudioStreamPlayer3D.new()
		p.stream = load(caminho)
		p.unit_size = 14.0
		get_tree().current_scene.add_child(p)
		p.global_position = peito() if onde == Vector3.INF else onde
		p.finished.connect(p.queue_free)
		p.play(de)
		if ate > de:
			get_tree().create_timer(ate - de, false).timeout.connect(func() -> void:
				if is_instance_valid(p):
					p.queue_free())
		_sons = _sons.filter(func(x: Variant) -> bool: return is_instance_valid(x))
		_sons.append(p)
		return p

	## Os sons vêm das faixas do kit: os genéricos ficam mudos.
	func som(_nome: String, _onde := Vector3.INF, _tom := 1.0) -> void:
		pass

	## O chão embaixo de `p`, ignorando o dono e os alvos (o raio comum batia no corpo e a massa nascia em cima dele).
	func piso(p: Vector3) -> Vector3:
		var hit := bate_parede(p + Vector3.UP * 1.5, p + Vector3.DOWN * 8.0)
		return hit.position if not hit.is_empty() else p

	## Toca o clipe do Blender de `de` até `ate` (s do clipe); `preso` > 0 firma o dono esse tempo.
	func corpo(clipe: String, de: float, ate: float, preso: float, vel := 1.0) -> void:
		if dono.get("_yaw") != null:
			dono.set("_yaw", atan2(-dir.x, -dir.z))
		var anim := _animador()
		var caminho := CLIPE % clipe
		if anim != null and ResourceLoader.exists(caminho):
			_clipe = load(caminho)
			anim.play_baked(_clipe, vel, de, "", ate)
		if preso > 0.0:
			travar(preso)
			firmar(preso)

	## O alvo fica parado onde foi atingido até `ate` (s do golpe). Chefe não é preso.
	func fixar(a: Node3D, ate: float) -> void:
		if not com_dano or not (a is CharacterBody3D) or imune_a_prisao(a):
			return
		if not _pinos.has(a):
			_pinos[a] = {"onde": a.global_position, "ate": ate}
		_pinos[a].ate = maxf(float(_pinos[a].ate), ate)
		PresoNoCombo.prender(a, float(_pinos[a].ate) - t)

	func _segurar_presos() -> void:
		for a in _pinos.keys():
			if not is_instance_valid(a) or t >= float(_pinos[a].ate):
				_pinos.erase(a)
				continue
			var onde: Vector3 = _pinos[a].onde
			var alvo_ := a as CharacterBody3D
			alvo_.global_position = Vector3(onde.x, minf(alvo_.global_position.y, onde.y), onde.z)
			AkumaAcerto.travar(alvo_)

	## Como o da base, mas o MINI-chefe (Doll, capitães) também recua; só chefe de verdade não sai do lugar.
	func empurrar(alvo: Node3D, rumo: Vector3, distancia: float, dur := 0.16) -> void:
		if com_dano and alvo is CharacterBody3D and not imune_a_prisao(alvo) and rumo.length_squared() >= 0.0001:
			_empurroes.append({"a": alvo, "v": rumo.normalized() * (distancia / dur), "resta": dur})

	func travar(seg: float) -> void:
		ocupado_ate = t + seg
		dono.set_meta("custom_pose", POSE)
		_solta_em = t + seg

	func _physics_process(dt: float) -> void:
		if _solta_em >= 0.0 and t >= _solta_em:
			_largar()
		super._physics_process(dt)
		if is_inside_tree() and not is_queued_for_deletion():
			_segurar_presos()

	func _largar() -> void:
		_solta_em = -1.0
		if is_instance_valid(dono) and dono.get_meta("custom_pose", "") == POSE:
			dono.remove_meta("custom_pose")
		devolver_corpo()

	## O corpo volta ao normal assim que a ação acaba (sem esperar o resto do clipe). Só corta o clipe que ESTE golpe pôs.
	func devolver_corpo() -> void:
		var anim := _animador() if is_instance_valid(dono) else null
		if anim != null and _clipe != null and anim.get("_baked") == _clipe:
			anim.play_baked(null)
		_clipe = null

	func _animador() -> Node:
		var rig = dono.get("_rig")
		return rig.procedural() if rig != null and rig.has_method("procedural") else null

	func modelo() -> Node3D:
		return dono.call("modelo_visual") if dono.has_method("modelo_visual") else null

	static func virado(rumo_: Vector3) -> Basis:
		return Basis.looking_at(rumo_, Vector3.UP if absf(rumo_.y) < 0.99 else Vector3.RIGHT, true)

	func solto(nome: String, onde: Vector3, escala := 1.0, base := Basis.IDENTITY) -> MeshInstance3D:
		var m: MeshInstance3D = Pecas.peca(nome, self)
		m.top_level = true
		m.global_transform = Transform3D(base.scaled_local(Vector3.ONE * escala), onde)
		return m

	## Peça que incha e some.
	func estalo(nome: String, onde: Vector3, de: float, para: float, dur: float, base := Basis.IDENTITY) -> MeshInstance3D:
		var m := solto(nome, onde, de, base)
		var tw := m.create_tween()
		tw.tween_property(m, "scale", Vector3.ONE * para, dur).set_ease(Tween.EASE_OUT)
		tw.tween_property(m, "scale", Vector3.ONE * 0.01, dur * 0.5)
		tw.tween_callback(m.queue_free)
		return m

	## Peça que fica `vive` s e encolhe (rastro, mancha no chão).
	func deixar(nome: String, onde: Vector3, escala: float, vive: float, base := Basis.IDENTITY) -> MeshInstance3D:
		var m := solto(nome, onde, escala, base)
		var tw := m.create_tween()
		tw.tween_interval(vive)
		tw.tween_property(m, "scale", Vector3.ONE * 0.01, 0.25)
		tw.tween_callback(m.queue_free)
		return m

	func cubos(onde: Vector3, raio := 0.6, n := 14) -> void:
		AkumaVisual.estouro(get_tree(), onde, BRANCO, c2, raio, n, 5.0)

	func clarao_de_tela(forca: float) -> void:
		var tela := get_tree().root.get_node_or_null("ScreenFX")
		if tela != null and e_dono_local():
			tela.call("flash", Color.WHITE, forca)

	# ---- reação do alvo: tudo só visual, em todos os peers ----
	static func corpo_de(a: Node3D) -> Node3D:
		if a.has_method("modelo_visual"):
			return a.call("modelo_visual")
		var m = a.get("_modelo")
		return m if m is Node3D else null

	## Pausa curta no alvo (só a pose) e no atacante; partículas e câmera seguem.
	func parada(a: Node3D, seg: float) -> void:
		var anim := _animador()
		if anim != null and anim.has_method("trigger_hitstop"):
			anim.trigger_hitstop(seg, 0.02)
		var m := corpo_de(a)
		if m == null:
			return
		for p: AnimationPlayer in m.find_children("*", "AnimationPlayer", true, false):
			p.speed_scale = 0.05
			get_tree().create_timer(seg, false).timeout.connect(func() -> void:
				if is_instance_valid(p):
					p.speed_scale = 1.0)

	func piscar(a: Node3D, depois := Color(1.0, 0.55, 0.55, 0.45)) -> void:
		var m := corpo_de(a)
		if m == null:
			return
		var malhas := m.find_children("*", "MeshInstance3D", true, false)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(1, 1, 1, 0.8)
		for mi: MeshInstance3D in malhas:
			mi.material_overlay = mat
		var tw := m.create_tween()
		tw.tween_interval(0.05)
		tw.tween_property(mat, "albedo_color", depois, 0.02)
		tw.tween_property(mat, "albedo_color:a", 0.0, 0.12)
		tw.tween_callback(func() -> void:
			for mi in malhas:
				if is_instance_valid(mi) and mi.material_overlay == mat:
					mi.material_overlay = null)

	## Inclina o corpo do alvo (rad: `frente` positivo curva para trás do golpe; `lado` balança) e volta. Chefe inclina menos.
	func inclinar(a: Node3D, frente: float, lado := 0.0, dur := 0.28) -> void:
		var m := corpo_de(a)
		if m == null:
			return
		if not m.has_meta("mochi_rot"):
			m.set_meta("mochi_rot", m.rotation)
		var base: Vector3 = m.get_meta("mochi_rot")
		var k := 0.4 if e_chefe(a) else 1.0
		if m.has_meta("mochi_tw") and is_instance_valid(m.get_meta("mochi_tw")):
			(m.get_meta("mochi_tw") as Tween).kill()
		var tw := m.create_tween()
		m.set_meta("mochi_tw", tw)
		tw.tween_property(m, "rotation", base + Vector3(frente * k, 0, lado * k), dur * 0.3).set_ease(Tween.EASE_OUT)
		tw.tween_property(m, "rotation", base, dur * 0.7)

	## Peça presa no alvo por `vive` s (mancha, laço, casulo). Uma do mesmo `nome_no` substitui a anterior.
	func grudar(a: Node3D, nome_no: String, pecas: Array, vive: float, alto: float, escala: float) -> Node3D:
		var antiga := a.get_node_or_null(nome_no)
		if antiga != null:
			antiga.name = nome_no + "Velha"
			antiga.queue_free()
		var no := Node3D.new()
		no.name = nome_no
		a.add_child(no)
		no.global_position = Vector3(a.global_position.x, AlvosDeGolpe.centro(a).y + alto, a.global_position.z)
		for nome: String in pecas:
			Pecas.peca(nome, no, escala)
		var tw := no.create_tween()
		tw.tween_interval(vive)
		tw.tween_callback(func() -> void:
			AkumaVisual.estouro(no.get_tree(), no.global_position, BRANCO, c2, 0.6, 14, 3.0)
			no.queue_free())
		return no

	func golpe_em(a: Node3D, onde: Vector3, pausa: float, abalo: float, tam: float, letra := "M") -> void:
		parada(a, pausa)
		piscar(a)
		estalo(letra + " | Estrela de contato", onde, tam * 0.3, tam, 0.1, virado(dir))
		cubos(onde, tam * 0.5)
		tremor(abalo, 0.18)
		som("impact", onde, 1.6 - abalo * 4.0)

	# ---- braço elástico: sai, para no primeiro alvo ou parede, fica e volta ----
	## o: de (Callable -> Vector3), rumo, alcance, raio, ida, fica, volta, punho (nome), escala, grossura, ao_bater (Callable(alvo, onde)).
	func socar(o: Dictionary) -> void:
		o.merge({"idade": 0.0, "comp": 0.0, "parou": false, "fica": 0.05, "volta": 0.14, "grossura": 0.28})
		o["braco"] = solto("M | Massa elástica", peito(), 0.01)
		o["mao"] = solto(str(o.punho), peito(), 0.01)
		_socos.append(o)

	func passo_dos_socos(dt: float) -> void:
		for i in range(_socos.size() - 1, -1, -1):
			var s: Dictionary = _socos[i]
			s.idade += dt
			var de: Vector3 = (s.de as Callable).call()
			var v: Vector3 = s.rumo
			var comp: float
			if not s.parou and s.idade <= float(s.ida):
				comp = float(s.alcance) * s.idade / float(s.ida)
			elif not s.parou:
				s.parou = true
				s.comp = s.alcance
				s.idade = 0.0
				comp = s.alcance
			else:
				comp = float(s.comp) * (1.0 - clampf((s.idade - float(s.fica)) / float(s.volta), 0.0, 1.0))
				if s.idade >= float(s.fica) + float(s.volta):
					(s.braco as Node3D).queue_free()
					(s.mao as Node3D).queue_free()
					_socos.remove_at(i)
					continue
			if not s.parou:
				var ate := de + v * comp
				var parede := bate_parede(de, ate)
				var achado: Node3D = null
				var dist := INF
				for a in AkumaAcerto.alvos(get_tree(), dono):
					var c := AlvosDeGolpe.centro(a)
					if na_linha(c, de + v * float(s.comp), ate, float(s.raio)) and de.distance_to(c) < dist:
						dist = de.distance_to(c)
						achado = a
				if achado != null and (parede.is_empty() or dist <= de.distance_to(parede.position)):
					comp = maxf(dist - 0.3, 0.2)
					s.parou = true
					(s.ao_bater as Callable).call(achado, AlvosDeGolpe.centro(achado))
				elif not parede.is_empty():
					comp = de.distance_to(parede.position)
					s.parou = true
					estalo("Z | Frente de pressão", parede.position, 0.3, float(s.escala) * 0.6, 0.12, virado(v))
					cubos(parede.position, 0.5)
				s.comp = comp
				if s.parou:
					s.idade = 0.0
			var base := virado(v)
			var cresce := clampf(comp / 1.5, 0.35, 1.0)
			(s.mao as Node3D).global_transform = Transform3D(base.scaled_local(Vector3.ONE * float(s.escala) * cresce), de + v * comp)
			var grosso := float(s.grossura)
			var mira_ := base.z
			var lado := mira_.cross(Vector3.UP if absf(mira_.y) < 0.99 else Vector3.RIGHT).normalized()
			(s.braco as Node3D).global_transform = Transform3D(Basis(lado * grosso, mira_ * maxf(comp, 0.05), lado.cross(mira_) * grosso), de)

	# ---- o braço que ataca VIRA massa: some do corpo até o soco voltar (23/12/2026, pedido do dono) ----
	var _braco: Node3D

	## Esconde o braço do lado de `lado` (direção no mundo; o corpo pode estar girado, por isso compara posições). A manga da roupa é filha dele e vai junto.
	func sem_braco(lado: Vector3) -> void:
		devolver_braco()
		var m := modelo()
		if m == null:
			return
		var melhor := -INF
		for nome in ["UpperArm_L", "UpperArm_R"]:
			var b := m.find_child(nome, true, false) as Node3D
			if b != null and (b.global_position - m.global_position).dot(lado) > melhor:
				melhor = (b.global_position - m.global_position).dot(lado)
				_braco = b
		if _braco != null:
			_braco.visible = false
			_braco.set_meta("mochi_dono", get_instance_id())      # o golpe seguinte pode esconder o mesmo braço: só o último o devolve

	func devolver_braco() -> void:
		if is_instance_valid(_braco) and int(_braco.get_meta("mochi_dono", 0)) == get_instance_id():
			_braco.visible = true
			_braco.remove_meta("mochi_dono")
		_braco = null

	func ombro(lado: Vector3) -> Vector3:
		return _braco.global_position if is_instance_valid(_braco) else peito() + lado * 0.35

	func cancelar() -> void:
		devolver_corpo()
		for p in _sons:
			if is_instance_valid(p):
				p.queue_free()
		super.cancelar()

	func _exit_tree() -> void:
		devolver_braco()
		_largar()
		super._exit_tree()


# ====================================================================================================== CLIQUE — Combo de Punhos
class Combo extends Mochi:
	const TRECHO: Array[float] = [0.0, 0.3, 0.6, 0.9, 1.5]      # s do clipe M de cada golpe
	const CONTATO: Array[float] = [0.2, 0.2, 0.2, 0.27]         # s depois do clique
	var _passo_n := 0
	var _saiu := false
	const IMPACTO: Array[float] = [0.2, 0.5, 0.8, 1.167]        # s da faixa M: os quatro contatos

	func _montar() -> void:
		var agora := Time.get_ticks_msec()
		var antes: Vector2i = dono.get_meta("mochi_combo", Vector2i(0, 0))       # (próximo golpe, ms do último clique)
		_passo_n = antes.x if agora - antes.y < 1000 else 0
		dono.set_meta("mochi_combo", Vector2i((_passo_n + 1) % 4, agora))
		var fim: float = TRECHO[_passo_n + 1]
		corpo("M1", TRECHO[_passo_n], fim, 0.0)
		travar(0.42 if _passo_n == 3 else 0.32)
		if _passo_n == 3 and com_dano and nativa != null:
			nativa.controlador.iniciar_recarga(nativa.numero_de("M1"), 0.6)
		tocar("M", TRECHO[_passo_n], IMPACTO[_passo_n])

	func _passo(dt: float) -> void:
		if not _saiu and t >= CONTATO[_passo_n] - 0.1:
			_saiu = true
			var ultimo := _passo_n == 3
			var lado: Vector3 = dir.cross(Vector3.UP).normalized() * float([0.35, -0.35, 0.2, 0.3][_passo_n])
			var v := _rumo_curto(float(g.alcance) + 1.5)
			sem_braco(lado)
			socar({"de": func() -> Vector3: return ombro(lado), "rumo": v.normalized(), "alcance": float(g.alcance) + (1.0 if ultimo else 0.0),
				"raio": 1.0 if ultimo else 0.7, "ida": 0.1, "volta": 0.12, "punho": "Z | Punho 01" if ultimo else "M | Punho 01",
				"escala": 1.9 if ultimo else 0.6, "grossura": 0.42 if ultimo else 0.2, "ao_bater": _acertou})
		passo_dos_socos(dt)
		if _saiu and _socos.is_empty():
			devolver_braco()
			encerrar(0.3)

	## Corpo a corpo: o braço vai no inimigo mais próximo à frente (a câmera olha de cima e o punho batia no chão).
	func _rumo_curto(ate: float) -> Vector3:
		var melhor := dir
		var d := ate
		for a in AkumaAcerto.alvos(get_tree(), dono):
			var rel := AlvosDeGolpe.centro(a) - peito()
			var plano := Vector3(rel.x, 0, rel.z)
			if plano.length() < d and absf(rel.y) < 2.5 and plano.normalized().dot(dir) > 0.6:
				d = plano.length()
				melhor = rel.normalized()
		return melhor

	func _acertou(a: Node3D, onde: Vector3) -> void:
		var ultimo := _passo_n == 3
		acertar(a, float(g.dano) * (2.0 if ultimo else 1.0))
		tocar("M", IMPACTO[_passo_n], TRECHO[_passo_n + 1], onde)
		golpe_em(a, onde, 0.08 if ultimo else 0.03, 0.12 if ultimo else 0.04, 1.3 if ultimo else 0.6)
		match _passo_n:
			2:
				inclinar(a, 0.45)
				erguer(a, 0.5)
				empurrar(a, dir, float(g.recuo))
			3:
				inclinar(a, 0.9, 0.0, 0.7)
				empurrar(a, dir, float(g.recuo_final), 0.22)
			_:
				inclinar(a, 0.22, 0.12 if _passo_n == 0 else -0.12)
				empurrar(a, dir, float(g.recuo))


# ====================================================================================================== Z — Soco Mochi
## Segura para mirar (no ar, o corpo fica suspenso: `suspenso` na regra) e só dispara ao SOLTAR (23/12/2026, pedido do dono).
class Soco extends Mochi:
	const SAI := 0.3                   # preparo mínimo: o toque curto sai no tempo de sempre
	const DEPOIS := 0.1                # s entre soltar (já armado) e o punho sair
	var _solto := false
	var _sai_em := INF
	var _lado := Vector3.RIGHT
	var _saiu := false
	var _v := Vector3.FORWARD
	var _aneis := 0

	func _montar() -> void:
		corpo("Z", 0.2, 0.4, 0.0)
		travar(3600.0)                                # até soltar
		var anim := _animador()
		if anim != null and _clipe != null:
			anim.play_baked(_clipe, 1.0, 0.2, "", 0.4, true)      # arma o soco e segura a última pose
		tocar("Z", 0.2, 0.4)
		estalo("Z | Pré-carga", pes() + Vector3.UP * 0.4, 0.4, 1.0, SAI)

	## O inimigo mais perto do CENTRO da mira, até `desvio` m dela. A linha da mira passa por `ponto` na direção `mira` (as duas vêm do servidor).
	func mirar_assistido() -> void:
		var melhor: Node3D
		var menor := float(g.desvio)
		for a in AkumaAcerto.alvos(dono.get_tree(), dono):
			var c := AlvosDeGolpe.centro(a)
			var rel := c - peito()
			if rel.length() > float(g.alcance) + 0.5 or rel.dot(mira) <= 0.0:
				continue
			var fora := (c - ponto).cross(mira.normalized()).length()
			if fora < menor and bate_parede(peito(), c).is_empty():
				menor = fora
				melhor = a
		if melhor == null:
			return
		mira = (AlvosDeGolpe.centro(melhor) - peito()).normalized()
		ponto = Vector3.ZERO                          # `rumo` passa a valer a `mira`
		var plano := Vector3(mira.x, 0.0, mira.z)
		if plano.length_squared() > 0.0001:
			dir = plano.normalized()

	func soltar() -> void:
		if _solto:
			return
		_solto = true
		_sai_em = maxf(SAI, t + DEPOIS)
		corpo("Z", 0.4, 1.87, 0.55)
		tocar("Z", 0.4, 0.633)

	func _passo(dt: float) -> void:
		if not _solto and interrompido():
			cancelar()
			return
		if not _saiu and t >= _sai_em:
			_saiu = true
			_v = rumo(peito())
			_lado = dir.cross(Vector3.UP).normalized()
			sem_braco(_lado)
			socar({"de": func() -> Vector3: return ombro(_lado), "rumo": _v, "alcance": float(g.alcance), "raio": float(g.raio), "ida": 0.16, "fica": 0.12,
				"volta": 0.3, "punho": "Z | Punho 01", "escala": 2.2, "grossura": 0.6, "ao_bater": _acertou})
			som("whoosh", peito(), 0.6)
		passo_dos_socos(dt)
		if _saiu and not _socos.is_empty() and not _socos[0].parou and _socos[0].idade > 0.04 * (_aneis + 1):
			_aneis += 1
			estalo("Z | Frente de pressão", ombro(_lado) + _v * float(g.alcance) * _socos[0].idade / 0.16, 0.3, 0.5 + 0.2 * _aneis, 0.18, virado(_v))
		if _saiu and _socos.is_empty():
			devolver_braco()
			encerrar(0.5)

	func _acertou(a: Node3D, onde: Vector3) -> void:
		acertar(a, float(g.dano))
		tocar("Z", 0.633, -1.0, onde)
		golpe_em(a, onde, 0.1, 0.18, 2.2, "Z")
		clarao_de_tela(0.25)
		inclinar(a, 0.8, 0.0, 0.6)
		grudar(a, "MochiMancha", ["Z | Respingos"], 1.0, 0.1, 0.55)
		var longe := Vector3(_v.x, 0, _v.z).normalized()
		var parede := bate_parede(onde, onde + longe * (float(g.empurra) + 0.5))
		empurrar(a, longe, float(g.empurra), 0.22)
		if not parede.is_empty() and not e_chefe(a):                 # bate na parede: um segundo tranco curto
			var ponto_ := parede.position as Vector3
			get_tree().create_timer(0.22, false).timeout.connect(func() -> void:
				if is_instance_valid(self) and is_instance_valid(a):
					inclinar(a, -0.5)
					cubos(ponto_, 0.8, 22)
					tremor(0.08, 0.15))


# ====================================================================================================== X — Chão Pegajoso
class Chao extends Mochi:
	const SAI := 0.45
	const VOO := 0.85
	const PASSO := 1.2                 # m entre fileiras da onda
	const LARGURA := 1.6               # m do eixo até a fileira de fora
	var _clareira := {}
	var _v := Vector3.FORWARD
	var _de := Vector3.ZERO
	var _andou := 0.0
	var _fileira := 0
	var _abriu := false
	var _bloqueada := false
	var _pegou := false

	## Precisa nascer de uma superfície. Raio até o chão: a cópia do convidado no servidor não roda física (`is_on_floor` é sempre falso).
	func recusa() -> bool:
		var p := pes()
		var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.3, p + Vector3.DOWN * 0.35, 1, [(dono as CollisionObject3D).get_rid()])
		return dono.get_world_3d().direct_space_state.intersect_ray(q).is_empty()

	func _montar() -> void:
		corpo("X", 0.0, 2.6, 0.8)
		tocar("X", 0.0, 1.333)
		deixar("X | Poça sob a mão", pes() + dir * 0.8 + Vector3.UP * 0.1, 1.0, 1.4, virado(dir))
		som("charge", pes(), 0.6)

	func _passo(_dt: float) -> void:
		if t < SAI:
			return
		if not _abriu:
			_abriu = true
			_v = nativa._horizontal() if nativa != null else dir      # a mira pode girar durante o preparo; daqui em diante é fixa
			_de = pes()
			_clareira = GramaInterativa.abrir_clareira(_de, _de, LARGURA + 1.4, 5.0)      # sem grama no caminho: a massa aparece inteira
			tremor(0.05, 0.2)
			som("whoosh", pes(), 0.45)
		if _bloqueada or _andou >= float(g.alcance):
			encerrar(2.6)
			return
		var antes := _andou
		_andou = minf(float(g.alcance), float(g.alcance) * (t - SAI) / VOO)
		_clareira["ate"] = _de + _v * _andou
		var lado := _v.cross(Vector3.UP).normalized()
		while _fileira * PASSO <= _andou:
			var centro := _de + _v * (_fileira * PASSO)
			if _fileira > 0 and not bate_parede(centro - _v * PASSO + Vector3.UP, centro + Vector3.UP).is_empty():
				_bloqueada = true
				_andou = antes
				return
			for k in [-LARGURA, 0.0, LARGURA]:
				var p := piso(centro + lado * (k + rng.randf_range(-0.2, 0.2)))
				var m := deixar("X | Língua de massa", p + Vector3.UP * 0.05, 0.2, 1.1 + rng.randf() * 0.5, virado(_v))
				var tw := m.create_tween()
				tw.tween_property(m, "scale", Vector3(1.5, 1.8, 1.5), 0.1).set_ease(Tween.EASE_OUT)
				tw.tween_property(m, "scale", Vector3(1.6, 0.6, 1.6), 0.25)
				if k == 0.0 and _fileira % 2 == 0:
					deixar("X | Crista", p + Vector3.UP * 0.25, 2.0, 0.15, virado(_v))
			_fileira += 1
		for a in AkumaAcerto.alvos(get_tree(), dono):
			var rel := a.global_position - _de
			var ao_longo := rel.dot(_v)
			var fora := absf(rel.dot(lado))
			if ao_longo >= -0.5 and ao_longo <= _andou + 0.3 and fora <= float(g.raio) and absf(AlvosDeGolpe.centro(a).y - _de.y - 1.0) < 2.0 and primeira_vez(a):
				_pegar(a)

	func _pegar(a: Node3D) -> void:
		var pe := Vector3(a.global_position.x, AlvosDeGolpe.centro(a).y - 0.9, a.global_position.z)
		acertar(a, float(g.dano))
		if not _pegou:
			_pegou = true
			tocar("X", 1.333, 2.2, pe)
			var solta := func() -> void:
				if is_instance_valid(self):
					tocar("X", 3.33, -1.0, pe)
			get_tree().create_timer(float(g.prender), false).timeout.connect(solta)
		parada(a, 0.04)
		piscar(a, Color(1, 1, 1, 0.3))
		cubos(pe, 0.6)
		tremor(0.04, 0.1)
		som("snap", pe, 0.5)
		if imune_a_prisao(a):                       # chefe: não prende, anda mais devagar por menos tempo
			AkumaAcerto.lentidao(a, 0.5, float(g.prender) * 0.6)
			grudar(a, "MochiLaco", ["X | Laço nas pernas"], float(g.prender) * 0.6, -0.9, 1.3)
			return
		fixar(a, t + float(g.prender))
		grudar(a, "MochiLaco", ["X | Laço nas pernas", "X | Poça sob a mão", "X | Fio do pé"], float(g.prender), -0.9, 1.3)
		inclinar(a, -0.55, 0.0, 0.8)                # tropeça para a frente


# ====================================================================================================== C — Mochi Espinhoso
## A mesma roda do F (dirigível, mesma duração e saída). Encostou num inimigo: abre a roda e desce o braço de espinhos.
class Espinhoso extends Roda:
	const QUEDA := 0.37                # s entre parar e a pancada
	var _v := Vector3.FORWARD
	var _parou_em := -1.0
	var _bateu := false
	var _partida := Vector3.ZERO       # onde o C foi usado: é para lá que o usuário volta
	var _voltou := false

	func _montar() -> void:
		_partida = dono.global_position
		super._montar()
		ocupado_ate = 0.15

	## Sai andando na hora, para onde a câmera olha (A/D desviam): não espera o W nem a transformação.
	func velocidade(atual: Vector3) -> Vector3:
		if not e_dono_local():
			return Vector3(0, atual.y, 0)
		var frente: Vector3 = dono.call("_mira_do_voo")
		frente.y = 0.0
		frente = frente.normalized()
		var lado := frente.cross(Vector3.UP).normalized()
		var v := frente
		if Input.is_physical_key_pressed(KEY_D):
			v += lado * 0.8
		if Input.is_physical_key_pressed(KEY_A):
			v -= lado * 0.8
		return v.normalized() * float(g.velocidade) + Vector3(0, atual.y, 0)

	func _voltar() -> void:
		_voltou = true
		var daqui := pes()
		tocar("teleporte", 0.0, -1.0, daqui + Vector3.UP)
		cubos(daqui + Vector3.UP, 0.9, 24)
		devolver_corpo()
		if com_dano:
			teleportar(_partida)
			dono.set("velocity", Vector3.ZERO)
		cubos(_partida, 0.9, 24)
		tocar("teleporte", 0.15, -1.0, _partida)

	func _contatos(onde: Vector3) -> void:
		for a in AkumaAcerto.alvos(get_tree(), dono):
			if na_linha(AlvosDeGolpe.centro(a), _antes, onde, 1.4):
				_atacar(a)
				return

	func _atacar(a: Node3D) -> void:
		var para := a.global_position - pes()
		_v = Vector3(para.x, 0, para.z).normalized() if Vector2(para.x, para.z).length() > 0.2 else _rumo
		_fim = true
		_parou_em = t
		if is_instance_valid(_rolando):
			_rolando.queue_free()
		_soltar()
		_recarregar()
		if is_instance_valid(dono) and dono.get("_yaw") != null:
			dono.set("_yaw", atan2(-_v.x, -_v.z))
		dir = _v
		corpo("C", 1.1, 2.4, 0.0)
		travar(QUEDA + 0.3)
		firmar(QUEDA + 0.3)
		tocar("C", 1.1, 1.47)
		piscar(a)
		parada(a, 0.02)
		_prender_alvo(a)
		acertar(a, float(g.dano) * 0.2, Vector3.ZERO, {"atordoar": float(g.prender)})

	func _prender_alvo(a: Node3D) -> void:
		var seg := QUEDA + float(g.prender)
		fixar(a, t + seg)
		if not imune_a_prisao(a):
			grudar(a, "MochiLaco", ["X | Laço nas pernas", "X | Poça sob a mão"], seg, -0.9, 1.3)

	func _passo(dt: float) -> void:
		if _parou_em < 0.0:
			super._passo(dt)
		elif not _bateu and t >= _parou_em + QUEDA:
			_esmagar()
		elif _bateu and not _voltou and t >= _parou_em + QUEDA + 0.08:
			_voltar()
		elif _voltou and t >= _parou_em + 1.3:
			encerrar(float(g.prender))

	func _esmagar() -> void:
		_bateu = true
		var onde := piso(pes() + _v * 1.8)
		tocar("C", 1.47, -1.0, onde)
		var braco := solto("C | Punho 01", onde + Vector3.UP * 2.6, 2.0, virado((_v * 0.4 + Vector3.DOWN).normalized()))
		var tw := braco.create_tween()
		tw.tween_property(braco, "global_position", onde + Vector3.UP * 0.8, 0.07)
		tw.tween_interval(0.25)
		tw.tween_property(braco, "scale", Vector3.ONE * 0.01, 0.15)
		tw.tween_callback(braco.queue_free)
		var r := float(g.raio)
		for a in alvos_perto(onde + Vector3.UP, r):
			acertar(a, float(g.dano), Vector3.ZERO, {"atordoar": float(g.prender)})
		for a in AkumaAcerto.alvos(get_tree(), dono):
			if AlvosDeGolpe.distancia_ao_corpo(a, onde + Vector3.UP) <= r:
				_prender_alvo(a)
				parada(a, 0.14)
				piscar(a)
				inclinar(a, 1.3, 0.0, 0.8)
				grudar(a, "MochiMancha", ["C | Respingos"], 1.2, 0.0, 0.6)
		estalo("C | Estrela de contato", onde + Vector3.UP * 0.8, 0.8, 2.4, 0.1, virado(_v))
		estalo("C | Frente de pressão", onde + Vector3.UP * 0.15, 0.5, r * 0.9, 0.3)
		deixar("C | Fraturas", onde + Vector3.UP * 0.04, r / 3.1, 1.6)
		deixar("C | Poça até a soltura", onde + Vector3.UP * 0.06, 1.4, 1.6)
		for i in 9:
			var fora := Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized() * rng.randf_range(1.0, r)
			var laje := deixar("C | Laje solta", onde + fora, 1.3, 0.5, Basis.from_euler(Vector3(rng.randf(), rng.randf() * TAU, rng.randf())))
			var sobe := laje.create_tween()
			sobe.tween_property(laje, "global_position:y", onde.y + rng.randf_range(0.5, 1.4), 0.2).set_ease(Tween.EASE_OUT)
			sobe.tween_property(laje, "global_position:y", onde.y + 0.1, 0.25).set_ease(Tween.EASE_IN)
		cubos(onde + Vector3.UP * 0.5, r * 0.5, 40)
		clarao_de_tela(0.4)
		tremor(0.35, 0.45)


# ====================================================================================================== V — Metralhadora de Mochi
class Metralhadora extends Mochi:
	const SAI := 0.65
	const DURA := 3.0
	const N := 16
	const PRECISA := 4                 # acertos para prender
	const FINAL_EM := 4.08             # s: o soco maior (bate com o quadro do clipe)
	const LUGARES: Array[Vector3] = [Vector3(-1.9, 0.4, -0.4), Vector3(-1.5, 1.5, -0.7), Vector3(-0.6, 2.0, -0.9), Vector3(0.6, 2.0, -0.9),
		Vector3(1.5, 1.5, -0.7), Vector3(1.9, 0.4, -0.4), Vector3(0.0, 1.3, -1.2)]
	var _aneis: Array[MeshInstance3D] = []
	var _v := Vector3.FORWARD
	var _area := Vector3.ZERO          # onde os socos convergem: o inimigo mais próximo à frente, senão o ponto mirado
	var _perto: Node3D
	var _dados_n := 0
	var _levou := {}
	var _final := false
	var _pintadas := {}
	var _rajada: AudioStreamPlayer3D
	var _amarelo: StandardMaterial3D
	var _cortado := false

	func _montar() -> void:
		_perto = _inimigo_a_frente()
		_area = AlvosDeGolpe.centro(_perto) if _perto != null else _limitar(ponto if ponto != Vector3.ZERO else peito() + dir * 8.0)
		_v = (_area - peito()).normalized()
		corpo("V", 0.494, 6.7, 0.0, 0.778)
		travar(4.45)                                  # quem segura o corpo é a tecla (`parado` na regra)
		_rajada = tocar("V_rajada", 0.0, 3.9)
		for i in LUGARES.size():
			_aneis.append(solto("V | Portal %d" % (i + 1), _lugar(i), 0.01, virado(dir) * Basis(Vector3.UP, PI * 0.5)))   # o furo do anel é o eixo X
		_por_aneis()
		som("charge", peito(), 0.5)

	func _inimigo_a_frente() -> Node3D:
		var frente: Vector3 = nativa._horizontal() if nativa != null else dir
		var melhor: Node3D
		var d := float(g.alcance)
		for a in AkumaAcerto.alvos(get_tree(), dono):
			var rel := AlvosDeGolpe.centro(a) - peito()
			var plano := Vector3(rel.x, 0, rel.z)
			if plano.length() < d and plano.normalized().dot(frente) > 0.5 and bate_parede(peito(), AlvosDeGolpe.centro(a)).is_empty():
				d = plano.length()
				melhor = a
		return melhor

	## Cada rosquinha com o MEIO DO FURO em `_lugar(i)` e virada para onde vai socar: o punho nasce no centro dela e atravessa o furo.
	func _por_aneis() -> void:
		for i in _aneis.size():
			var q := clampf((t - 0.04 * i) / 0.45, 0.0, 1.0)
			var tam := maxf(0.01, 0.65 * (1.0 + 0.25 * sin(q * PI)) * q)
			var base := (virado((_area - _lugar(i)).normalized()) * Basis(Vector3.UP, PI * 0.5)).scaled_local(Vector3.ONE * tam)
			_aneis[i].global_transform = Transform3D(base, _lugar(i) - base * _aneis[i].mesh.get_aabb().get_center())

	## Soltou antes do soco final: para ali. Quem já foi atingido fica livre.
	func soltar() -> void:
		if _final or _cortado:
			return
		if voltas_do_canal > 0:                        # segurou a rajada: soltar chama o soco final em vez de cortar
			_dados_n = N
			t = maxf(t, FINAL_EM - 0.4)
			return
		_cortado = true
		_apagar_destaque()
		_sumir_aneis()
		if is_instance_valid(_rajada):
			_rajada.queue_free()
		for a in _pinos:
			if is_instance_valid(a):
				PresoNoCombo.liberar(a)
		_pinos.clear()
		ocupado_ate = t
		_solta_em = t

	func _limitar(p: Vector3) -> Vector3:
		return peito() + (p - peito()).limit_length(float(g.alcance))

	func _lugar(i: int) -> Vector3:
		return pes() + virado(dir) * (LUGARES[i] * Vector3(1.45, 1.15, 1.0))      # afastados: o meio da tela fica livre

	func _passo(dt: float) -> void:
		if _cortado:                                  # os socos no ar só recolhem
			passo_dos_socos(dt)
			if _socos.is_empty():
				encerrar(0.4)
			return
		if interrompido():
			cancelar()
			return
		_perto = _inimigo_a_frente()                                         # auxílio de mira: o mais próximo à frente
		if _perto != null:
			_area = AlvosDeGolpe.centro(_perto)
		elif nativa != null:
			_area = _area.lerp(_limitar(nativa.ponto_mirado(float(g.alcance))), minf(1.0, dt * 1.6))
		_v = (_area - peito()).normalized()
		if e_dono_local() and t < FINAL_EM + 0.2:
			_destacar()
		else:
			_apagar_destaque()
		while _dados_n < N and t >= SAI + _dados_n * DURA / N:
			_um_soco(_dados_n)
			_dados_n += 1
		if t < SAI + DURA:
			_por_aneis()
		elif t < FINAL_EM - 0.1:
			for i in _aneis.size():
				_aneis[i].global_position = _aneis[i].global_position.lerp(peito() + _v * 1.2, minf(1.0, dt * 6.0))
		if not _final and t >= FINAL_EM - 0.14:
			_final = true
			firmar(0.5)                                # daqui em diante soltar a tecla não corta mais
			tocar("V_rajada", 3.94)
			socar({"de": func() -> Vector3: return peito() + _v * 0.8, "rumo": _v, "alcance": float(g.alcance), "raio": 2.0, "ida": 0.16, "fica": 0.25,
				"volta": 0.25, "punho": "Z | Punho 01", "escala": 3.4, "grossura": 0.9, "ao_bater": _fechar})
			som("whoosh", peito(), 0.4)
		passo_dos_socos(dt)
		if _final and _socos.is_empty():
			_sumir_aneis()
			if _pinos.is_empty():
				encerrar(3.0)

	## Só na tela de quem usa: os inimigos ao alcance ficam amarelos, para ajudar a mirar.
	func _destacar() -> void:
		if _amarelo == null:
			_amarelo = StandardMaterial3D.new()
			_amarelo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_amarelo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			_amarelo.albedo_color = Color(1.0, 0.85, 0.05, 0.75)
			_amarelo.no_depth_test = true          # aparece mesmo atrás dos punhos e anéis
			_amarelo.render_priority = 20
			_amarelo.emission_enabled = true
			_amarelo.emission = Color(1.0, 0.8, 0.0)
		for a in AkumaAcerto.alvos(get_tree(), dono):
			if AlvosDeGolpe.centro(a).distance_to(peito()) > float(g.alcance) + 2.0:
				continue
			# o alvo inteiro, inclusive a massa grudada nele (que cobria o corpo)
			for mi: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false):
				mi.material_overlay = _amarelo
				_pintadas[mi] = true

	func _apagar_destaque() -> void:
		for mi in _pintadas:
			if is_instance_valid(mi) and mi.material_overlay == _amarelo:
				mi.material_overlay = null
		_pintadas.clear()

	func _exit_tree() -> void:
		_apagar_destaque()
		super._exit_tree()

	func _um_soco(k: int) -> void:
		var i := k % LUGARES.size()
		var de := _lugar(i)
		var alvo_ := _area + _v * 1.0 + Vector3(rng.randf_range(-0.3, 0.3), rng.randf_range(-0.2, 0.2), rng.randf_range(-0.3, 0.3))
		var comp := de.distance_to(alvo_)
		estalo("V | Frente de pressão", de, 0.3, 0.8, 0.12, virado(_v))
		socar({"de": func() -> Vector3: return _lugar(i), "rumo": (alvo_ - de).normalized(), "alcance": comp, "raio": 1.1, "ida": 0.18, "fica": 0.3, "volta": 0.2,
			"punho": "V | Punho 01", "escala": rng.randf_range(1.0, 1.4), "grossura": 0.24, "ao_bater": _acertou.bind(k)})
		if k % 3 == 0:
			som("whoosh", de, 1.4 + rng.randf() * 0.4)

	func _acertou(a: Node3D, onde: Vector3, k: int) -> void:
		tocar("M", 0.2, 0.42, onde)                  # o impacto de cada soco
		var n := int(_levou.get(a, 0)) + 1          # no máximo os 16 socos da execução por inimigo
		_levou[a] = n
		acertar(a, float(g.dano), Vector3.ZERO, {"atordoar": 0.6})
		if _cortado:
			return
		piscar(a, Color(1, 1, 1, 0.25))
		parada(a, 0.02)
		estalo("V | Estrela de contato", onde, 0.2, 0.7, 0.08, virado(_v))
		cubos(onde, 0.35, 6)
		tremor(0.025, 0.08)
		if k % 2 == 0:
			som("impact", onde, 1.7)
		inclinar(a, 0.2, 0.18 if k % 2 == 0 else -0.18, 0.18)
		fixar(a, FINAL_EM + 0.3)
		if n <= PRECISA:
			grudar(a, "MochiMancha", ["V | Acúmulo %d" % n], 6.0, 0.0, 1.0)

	func _fechar(a: Node3D, onde: Vector3) -> void:
		acertar(a, float(g.final))
		golpe_em(a, onde, 0.16, 0.3, 3.0, "V")
		clarao_de_tela(0.45)
		inclinar(a, 0.7)
		cubos(onde, 2.0, 40)
		if int(_levou.get(a, 0)) < PRECISA:
			return
		som("snap", onde, 0.35)
		var mancha := a.get_node_or_null("MochiMancha")
		if mancha != null:
			mancha.queue_free()
		if imune_a_prisao(a):                       # chefe: a massa fecha só de vista; fica lento
			AkumaAcerto.lentidao(a, 0.45, 1.5)
			grudar(a, "MochiCasulo", ["V | Casulo 1", "V | Casulo 2"], 1.0, -0.2, 1.0)
			return
		fixar(a, t + float(g.prender))                     # o casulo segura no mesmo lugar
		var solta := func() -> void:
			if is_instance_valid(a):
				tocar("V", 6.1, -1.0, a.global_position)
		get_tree().create_timer(float(g.prender), false).timeout.connect(solta)
		grudar(a, "MochiCasulo", ["V | Casulo 1", "V | Casulo 2", "V | Casulo 3", "V | Casulo 4", "V | Casulo 5"], float(g.prender), -0.1, 1.0)

	func _sumir_aneis() -> void:
		for a in _aneis:
			if is_instance_valid(a):
				var tw := a.create_tween()
				tw.tween_property(a, "scale", Vector3.ONE * 0.01, 0.25)
				tw.tween_callback(a.queue_free)
		_aneis.clear()

	func _canal_voltou(seg: float) -> void:
		_dados_n -= roundi(seg * N / DURA)
		_rajada = tocar("V_rajada", t, 3.9)


# ====================================================================================================== F — Roda de Mochi
class Roda extends Mochi:
	const VIRA := 0.3
	var _roda: Node3D
	var _rumo := Vector3.FORWARD
	var _antes := Vector3.ZERO
	var _dentro := {}                  # alvos encostados agora: um acerto por passagem
	var _trilha := 0.0
	var _fim := false
	var _rolando: AudioStreamPlayer3D

	func _montar() -> void:
		_rumo = dir
		_antes = peito()
		ocupado_ate = VIRA
		if nativa != null:
			nativa.piloto = self
		corpo("F", 0.0, VIRA + 0.2, 0.0)
		_solta_em = VIRA + 0.05
		estalo("F | Enrolar", pes(), 0.3, 1.0, VIRA)
		_rolando = tocar("F", 0.0, 6.3)

	## Chamada pelo corpo do DONO (quem manda é o computador dele): WASD relativo à câmera; a gravidade segue valendo.
	func velocidade(atual: Vector3) -> Vector3:
		if not e_dono_local() or t < VIRA:
			return Vector3(0, atual.y, 0)
		var frente: Vector3 = dono.call("_mira_do_voo")
		frente.y = 0.0
		frente = frente.normalized()
		var lado := frente.cross(Vector3.UP).normalized()
		var v := Vector3.ZERO
		if Input.is_physical_key_pressed(KEY_W):
			v += frente
		if Input.is_physical_key_pressed(KEY_S):
			v -= frente
		if Input.is_physical_key_pressed(KEY_D):
			v += lado
		if Input.is_physical_key_pressed(KEY_A):
			v -= lado
		return v.limit_length(1.0) * float(g.velocidade) + Vector3(0, atual.y, 0)

	func _passo(dt: float) -> void:
		if _fim:
			return
		if not is_instance_valid(dono) or dono.get("morrendo") == true:
			cancelar()
			return
		if t >= float(g.dura):
			encerrar_voo()
			return
		if t < VIRA:
			return
		var onde := peito()
		if _roda == null:
			_roda = solto("F | Roda • corpo convertido", onde, 1.0, virado(_rumo))
			_visivel(false)
		var andou := onde - _antes
		andou.y = 0.0
		var inclina := 0.0
		if andou.length() > 0.02:
			var novo := andou.normalized()
			inclina = clampf(_rumo.signed_angle_to(novo, Vector3.UP) * -4.0, -0.5, 0.5)
			_rumo = _rumo.slerp(novo, minf(1.0, dt * 10.0)).normalized()
			_trilha += andou.length()
		var giro := float(_roda.get_meta("giro", 0.0)) + andou.length() / 1.0
		_roda.set_meta("giro", giro)
		_roda.global_transform = Transform3D(virado(_rumo) * Basis(Vector3.BACK, inclina) * Basis(Vector3.RIGHT, giro), pes() + Vector3.UP)
		if is_instance_valid(_rolando):
			_rolando.global_position = onde
		if _trilha > 0.8:
			_trilha = 0.0
			deixar("F | Trilha", pes() + Vector3.UP * 0.05, 1.0, 0.5, virado(_rumo))
			if absf(inclina) > 0.3:
				cubos(onde, 0.3, 5)
		_contatos(onde)
		_antes = onde

	func _contatos(onde: Vector3) -> void:
		for a in AkumaAcerto.alvos(get_tree(), dono):
			var encostado := na_linha(AlvosDeGolpe.centro(a), _antes, onde, 1.3)
			if encostado and not _dentro.has(a):
				_atropelar(a)
			if encostado:
				_dentro[a] = true
			else:
				_dentro.erase(a)

	func _atropelar(a: Node3D) -> void:
		var lado := _rumo.cross(Vector3.UP).normalized()
		if lado.dot(a.global_position - pes()) < 0.0:
			lado = -lado
		acertar(a, float(g.dano))
		golpe_em(a, AlvosDeGolpe.centro(a), 0.02, 0.05, 0.7, "F")
		inclinar(a, 0.2, 0.35)
		empurrar(a, lado, 1.6)
		grudar(a, "MochiMancha", ["F | Respingos"], 1.0, 0.0, 0.35)

	## Apertar F de novo (ou atacar) desfaz a roda; a recarga conta a partir daqui.
	func repetir() -> bool:
		if _fim or t < VIRA:
			return false
		encerrar_voo()
		return true

	func encerrar_voo() -> void:
		if _fim:
			return
		_fim = true
		_soltar()
		estalo("F | Enrolar", pes(), 1.0, 0.3, 0.2)
		cubos(peito(), 0.8, 18)
		corpo("F", 6.3, 6.97, 0.0)
		_solta_em = t + 0.25
		if is_instance_valid(_rolando):
			_rolando.queue_free()
		tocar("F", 6.3)
		_recarregar()
		encerrar(0.6)

	func _recarregar() -> void:
		if com_dano and nativa != null:
			nativa.controlador.iniciar_recarga(nativa.numero_de(tecla), float(g.recarga))

	func _soltar() -> void:
		if nativa != null and nativa.piloto == self:
			nativa.piloto = null
		_visivel(true)
		if _roda != null:
			_roda.queue_free()
			_roda = null

	func _visivel(sim: bool) -> void:
		var m := modelo() if is_instance_valid(dono) else null
		if m != null:
			m.visible = sim

	func _exit_tree() -> void:
		_soltar()
		super._exit_tree()
