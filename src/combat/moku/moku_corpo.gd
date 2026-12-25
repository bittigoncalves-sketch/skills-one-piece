class_name MokuCorpo
extends Node3D
## F da Moku — Corpo de Fumaça (pedido do dono, 02/12/2026): o corpo inteiro vira fumaça e voa livre pelo mapa.
## Quem decide liga/desliga e gasta energia é o SERVIDOR; o estado vai aos convidados por `mostrar_moku("corpo")`,
## e a máquina dona do jogador (que move o corpo) aplica o voo em `velocidade`. O desenho roda em todas as máquinas.
## Sem intangibilidade (regra das logias): continua levando dano. Colide com o mapa (não atravessa parede).
var moku: MokuMoku
var ativo := false
var forma: MokuForma
var _rastro: GPUParticles3D      # fumaça GERADA no núcleo, que fica no mundo atrás do voo
var _sugada: GPUParticles3D      # fumaça PUXADA: casca em volta que gira e cai no núcleo
var _vel := Vector3.ZERO
var restante := 0.0              # segundos que faltam da forma (F_DURACAO)


func ator() -> Player:
	return moku.ator()


## Servidor: aperta F → entra (se pode pagar) ou sai.
func alternar() -> void:
	var c: Node = moku.controlador
	if not c.servidor():
		return
	if ativo:
		desligar(true)
		return
	var a := ator()
	if not c.fruta_ativa() or a.morrendo or not a.corpo_livre_para_golpe() or moku.segurando != "" or moku.investida > 0.0:
		return
	if c.recarga_da_tecnica(MokuRegras.F_NUMERO) > 0.0 or a.energy + 0.001 < MokuRegras.F_CUSTO:
		return
	a.gastar_energia(MokuRegras.F_CUSTO)
	c._sincronizar_para_o_mod()
	_aplicar(true)
	c.mostrar_moku("corpo", {"ligado": true})


## Servidor: sai da forma (F de novo, energia acabou, técnica, morte). `voluntario` só muda o som.
func desligar(voluntario := false) -> void:
	if not ativo:
		return
	var c: Node = moku.controlador
	_aplicar(false)
	if c.servidor():
		c.iniciar_recarga(MokuRegras.F_NUMERO, MokuRegras.F_RECARGA)
		if c.is_inside_tree():
			c.mostrar_moku("corpo", {"ligado": false})
	if voluntario:
		pass


## Liga/desliga o estado e o desenho (servidor e convidados).
func _aplicar(ligar: bool) -> void:
	var a := ator()
	if not is_instance_valid(a) or ligar == ativo:
		return
	ativo = ligar
	restante = MokuRegras.F_DURACAO if ligar else 0.0
	_vel = a.velocity
	a.set_meta("moku_corpo_de_fumaca", ligar)
	MokuVeu.garantir(get_tree())
	a._atualizar_visibilidade_corpo()
	var arv := get_tree()
	var peito := a.global_position + Vector3.UP * 1.0
	MokuFumaca.nuvem(arv, peito, 12, 2.4, 1.1, 3.0)
	MokuFumaca.fiapos(arv, peito, 20, 5.0)
	MokuFumaca.som(arv, "moku_fumaca" if ligar else "moku_impacto", peito, -3.0)
	if ligar:
		forma = MokuForma.criar(a)
		if forma != null:
			forma.position = Vector3.UP * 0.9
			_montar_nucleo(forma)
		_rastro = MokuFumaca.rastro(arv, a, 40.0, 1.25, 0.9, 1.1, false, 0.8)  # gerada: sai do núcleo; curta e rala (a câmera vem atrás e voa através dela)
		if _rastro != null:
			_rastro.position = Vector3.UP * 0.9
		_sugada = MokuFumaca.rastro(arv, a, 95.0, 1.0, 0.6, 0.0, false, 0.97)   # espessa (pedido do dono 02/12)  # puxada: nasce na casca e é sugada
		if _sugada != null:
			_sugada.position = Vector3.UP * 0.9
			_sugada.local_coords = true                                       # gira em volta do núcleo enquanto ele voa
			var pm := _sugada.process_material as ParticleProcessMaterial
			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE_SURFACE
			pm.emission_sphere_radius = 1.5                                  # 2,6 m engolia a câmera de 3ª pessoa (captura 02/12)
			pm.gravity = Vector3.ZERO
			pm.damping_min = 0.0
			pm.damping_max = 0.0
			pm.radial_accel_min = -11.0
			pm.radial_accel_max = -8.0
			pm.tangential_accel_min = 7.0
			pm.tangential_accel_max = 10.0
	else:
		if is_instance_valid(forma):
			MokuFumaca.dispersar(get_tree(), forma.global_position, 1.4, 1.2, 10)      # a fumaça do corpo se dispersa como a zona do V
			forma.dissolver(0.9)
		forma = null
		MokuFumaca.parar(_rastro)
		MokuFumaca.parar(_sugada)
		_rastro = null
		_sugada = null


## O ponto central (pedido do dono, 02/12/2026: "um ponto central que puxa/gera a fumaça", não o formato do corpo):
## um núcleo pequeno e denso; a fumaça em volta é sugada para ele e a que ele gera fica para trás.
func _montar_nucleo(f: MokuForma) -> void:
	f.lobulo(Vector3.ZERO, 0.5, 1.0)                              # núcleo discreto (pedido do dono: "o ponto menos destacado"):
	f.lobulo(Vector3(0.1, 0.08, -0.04), 0.35, 1.0)                # pequeno e meio transparente — um adensamento, não um ponto branco
	f._mat.set_shader_parameter("opacidade", 0.45)


func _physics_process(dt: float) -> void:
	if not ativo:
		return
	var a := ator()
	var c: Node = moku.controlador
	if not is_instance_valid(a):
		return
	restante = maxf(restante - dt, 0.0)
	if c.servidor() and restante <= 0.0:
		desligar()                                                # acabou o tempo
		return
	if c.servidor():
		if not c.fruta_ativa() or a.morrendo or a.get_meta("is_frozen", false):
			desligar()
			return
		a.gastar_energia(dreno(a) * dt)
		if a.energy <= 0.5:
			desligar()
			return
	if is_instance_valid(forma):                                   # o núcleo pulsa e gira: é ele que "respira" a fumaça
		var t := Time.get_ticks_msec() / 1000.0
		forma.scale = Vector3.ONE * (1.0 + 0.12 * sin(t * 7.0))
		forma.rotate_y(dt * 2.5)


## Energia por segundo voando. Como na invisibilidade da Suke, soma a regeneração do modo: sem isso a regen da
## história (que dobra com a vida cheia) venceria o dreno e o voo nunca acabaria (medido: +18/s líquidos, 02/12/2026).
static func dreno(a: Player) -> float:
	return MokuRegras.F_DRENO + a._vida.regen_energia_agora()


## Voo livre (máquina dona do corpo): W/S seguem a mira da câmera em 3D, A/D de lado, Espaço sobe, Ctrl desce. Sem gravidade.
func velocidade(dt: float, q: MoveFrame) -> Vector3:
	var olhar: Vector3 = moku.controlador.olhar()
	var quer := olhar * q.f + q.direita * q.r
	if quer.length_squared() > 1.0:
		quer = quer.normalized()
	quer *= MokuRegras.F_VELOCIDADE * (1.35 if q.sprint else 1.0)
	if q.espaco_segurado:
		quer.y += MokuRegras.F_SUBIDA
	if q.agachar_segurado:
		quer.y -= MokuRegras.F_SUBIDA
	_vel = _vel.lerp(quer, clampf(dt * 6.0, 0.0, 1.0))           # fumaça: acelera e freia macio
	return _vel
