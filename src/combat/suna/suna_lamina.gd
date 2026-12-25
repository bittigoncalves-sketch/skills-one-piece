class_name SunaLamina
extends Node3D
## Z no CHÃO — Desert Spada (anime): uma LÂMINA de areia em alta pressão, FINA e curva, que corre rente ao chão (modelo do Blender `SM_SunaLamina`). SEGURANDO: parada
## à frente, cresce e segue a mira. Ao soltar corre em linha reta (18 m): ERGUE quem está no caminho (1 acerto por alvo) e CORTA os blocos que estiverem à frente
## (até `Z_CORTE_MAX` por golpe). `com_dano` só no servidor; cópias nos outros peers são só visuais e NÃO mexem no mundo.

var dono: Node3D
var com_dano := true
var ativo := false
var dir := Vector3.FORWARD           # direção horizontal (mundo)
var cortados := 0                    # blocos que esta lâmina já destruiu
var _idade := 0.0
var _percorrido := 0.0
var _acertados := {}
var _corpo: Node3D
var _poeira := 0.0
var _base_y := 0.0


static func criar(quem: Node3D, dano: bool) -> SunaLamina:
	var l := SunaLamina.new()
	l.dono = quem
	l.com_dano = dano
	quem.get_tree().current_scene.add_child(l)
	return l


func _ready() -> void:
	_corpo = Node3D.new()
	add_child(_corpo)
	var m := SunaVisual.modelo(_corpo, "SM_SunaLamina", "areia_lisa_estrias_256", Color(1.0, 0.9, 0.7))
	if m != null:
		m.position = Vector3(0.0, 0.05, 0.0)
	else:                                                              # sem o modelo: os dois planos 2D de antes
		var tex := SunaVisual.textura("lamina_areia_256")
		for g: float in [90.0, 0.0]:
			SunaVisual.plano(_corpo, tex, 2.4, 2.4, g)
	_posicionar_segurando()


func atualizar(direcao: Vector3) -> void:
	var h := Vector3(direcao.x, 0.0, direcao.z)
	if h.length_squared() > 0.0001:
		dir = h.normalized()


func soltar() -> void:
	ativo = true
	_percorrido = 0.0
	_base_y = global_position.y


func _chao(p: Vector3) -> Vector3:
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 3.0, p + Vector3.DOWN * 8.0, 1))
	return hit.position if not hit.is_empty() else Vector3(p.x, p.y, p.z)


func _posicionar_segurando() -> void:
	if not is_instance_valid(dono):
		return
	var c := _chao(dono.global_position + dir * 2.3)
	global_position = Vector3(c.x, c.y, c.z)
	global_basis = Basis.looking_at(dir, Vector3.UP)
	_corpo.scale = Vector3.ONE * SunaRegras.escala_segurando(_idade, SunaRegras.PREPARO["Z"])


## A lâmina CORTA o bloco que está à frente: no ponto `p` e nas colunas ao lado (ela tem ~1,8 m de largura) destrói os blocos que sobem acima do chão dela
## (até `Z_ALTURA_LAMINA`), no máximo `Z_CORTE_MAX` por golpe. Blocos abaixo do fio são chão e ficam.
func _cortar(p: Vector3) -> void:
	var g := SunaAcerto.grade(get_tree(), p)
	if g == null:
		return
	var direita := dir.cross(Vector3.UP).normalized()
	for lado: float in [0.0, -SunaRegras.Z_RAIO * 0.8, SunaRegras.Z_RAIO * 0.8]:
		var col := p + direita * lado
		while cortados < SunaRegras.Z_CORTE_MAX:
			var t := SunaAcerto.topo(g, col)
			if t.y == SunaAcerto.SEM_BLOCO:
				break
			var fundo := float(t.y) * GradeVoxel.BLOCO
			var topo := float(t.y + 1) * GradeVoxel.BLOCO
			if topo <= _base_y + 0.2 or fundo >= _base_y + SunaRegras.Z_ALTURA_LAMINA:
				break                                                   # abaixo do fio (é chão) ou acima da altura da lâmina
			var centro := (Vector3(t) + Vector3(0.5, 0.5, 0.5)) * GradeVoxel.BLOCO
			g.destruir_por_fruta(t)
			cortados += 1
			SunaVisual.jato(get_tree(), centro, 14, 5.0, 0.1, 1.1, 60.0)       # estilhaços do bloco
			SunaVisual.som(get_tree(), "suna_corte", centro, 0.0)


func _physics_process(dt: float) -> void:
	_idade += dt
	if not ativo:
		_posicionar_segurando()
		return
	var passo := SunaRegras.Z_VELOCIDADE * dt
	var proximo := global_position + dir * passo
	if com_dano:
		_cortar(proximo + dir * 0.3)
	var novo := _chao(proximo)
	global_position = novo
	_base_y = novo.y
	_percorrido += passo
	_poeira -= dt
	if _poeira <= 0.0:
		_poeira = 0.12
		SunaVisual.jato(get_tree(), novo, 3, 2.5, 0.07, 0.6, 70.0)               # rastro de poeira atrás da lâmina
	if com_dano:
		for a in SunaAcerto.alvos(get_tree(), dono):
			if _acertados.has(a.get_instance_id()):
				continue
			var d := a.global_position - global_position
			d.y = 0.0
			# 09/12/2026 ("Z está ruim de atingir o inimigo quando é forte"): a distância era até a ORIGEM do alvo; inimigo grande/forte (corpo largo, escalado) passava ao lado
			# da lâmina sem ser acertado. Agora mede até o CORPO (hurtbox), como Magu/Moku, num ponto à altura do fio.
			var ponto_do_fio := global_position + Vector3.UP * 0.5
			if AlvosDeGolpe.distancia_ao_corpo(a, ponto_do_fio) <= SunaRegras.Z_RAIO + 0.35 or d.length() <= SunaRegras.Z_RAIO + 0.35 and absf(a.global_position.y - global_position.y) < 2.5:
				_acertados[a.get_instance_id()] = true
				var lado := dir.cross(Vector3.UP) * signf(d.dot(dir.cross(Vector3.UP)) + 0.001)
				SunaAcerto.ferir(dono, a, SunaRegras.Z_DANO, global_position, dir * SunaRegras.Z_EMPURRAO * 0.5 + lado * SunaRegras.Z_EMPURRAO * 0.3)
				SunaAcerto.erguer(a, SunaRegras.Z_ERGUER)                    # a lâmina ERGUE quem está no caminho
				SunaVisual.estouro(get_tree(), a.global_position + Vector3.UP * 0.9, 0.5, 50, 6.0)
	if _percorrido >= SunaRegras.Z_ALCANCE:
		queue_free()
