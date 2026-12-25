extends RefCounted
## RYU RYU BRACHIOSAURUS (Queen) — o peso do pescoço e o arsenal cibernético (plano §8).

const LASER := Color(1.0, 0.96, 0.72)
const RUBRO := Color(1.0, 0.18, 0.22)
const CHAMA := Color(1.0, 0.55, 0.15)


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return BombaBraquio.new()
		"X": return RaioCafeNegro.new()
		"C": return LancadorBraquio.new()
		"V": return QueenCintilante.new()
	return null


# ====================================================================================================== Z
## Ergue 2 m, o pescoço desce de cabeça no ponto mirado (até 6 m, fixo ao subir). Cabeça 230; chão em volta (3 m) 90. Sem 3 m livres, recusa.
class BombaBraquio extends AkumaGolpe:
	var _destino := Vector3.ZERO
	var _forma: FormaZoan
	var _marca: MeshInstance3D
	var _desceu := false
	var _feito := false
	const RAPIDEZ := 2.0

	func recusa() -> bool:
		return chao_mirado(6.0) == Vector3.ZERO or not teto_livre(2.0) or not no_chao()

	func _montar() -> void:
		ocupado_ate = 1.90 / RAPIDEZ
		pose("akg_cabeca", 1.90 / RAPIDEZ, 1.10 / RAPIDEZ)
		_destino = chao_mirado(6.0)
		mover(Vector3.UP * (2.0 / 0.75 * RAPIDEZ), 0.75 / RAPIDEZ, true)
		_forma = transformar([FormaBraquiossauro.PARTE_CABECA])
		var braquio := FormaBraquiossauro.do_golpe(_forma)
		if braquio != null:
			braquio.tocar_clipe("Z", RAPIDEZ)
		FormaBraquiossauro.som(dono, "z_salto")
		var anel := TorusMesh.new()
		anel.inner_radius = 2.85
		anel.outer_radius = 3.0
		_marca = malha(self, anel, material_vivo(c2, 1.1, 0.7))
		_marca.top_level = true
		_marca.global_position = _destino + Vector3.UP * 0.06
		som("whoosh", pes(), 0.4)

	func _passo(_dt: float) -> void:
		var tt := t * RAPIDEZ                                     # o golpe inteiro no relógio antigo, duas vezes mais depressa
		if not _feito:
			_marca.scale = Vector3.ONE * clampf(tt / 1.10, 0.25, 1.0) * Vector3(1.0, 0.1, 1.0)
		if not _desceu and tt >= 0.75:
			_desceu = true
			mover((_destino - dir * 2.0 - pes()) / (0.35 / RAPIDEZ), 0.35 / RAPIDEZ, true)
		if not _feito and tt >= 1.10:
			_feito = true
			_golpear_o_chao()
			FormaBraquiossauro.som(dono, "z_impacto", 1.0, 4.0)
			firmar(0.80 / RAPIDEZ)
			sumir_em(_marca, 0.3)
			encerrar(0.8 / RAPIDEZ)

	func _golpear_o_chao() -> void:
		var cabeca := _destino + Vector3.UP * 0.8
		for a in na_esfera(cabeca, 0.8):
			primeira_vez(a)
			acertar(a, 230.0, pes())
			empurrar(a, AlvosDeGolpe.centro(a) - _destino, 2.0)
		for a in alvos_no_anel(cabeca, 0.0, 3.0 + 0.35, 0.6):
			if primeira_vez(a) and visivel(cabeca, a):
				acertar(a, 90.0, _destino)
				empurrar(a, AlvosDeGolpe.centro(a) - _destino, 2.0)
		onda(_destino, 3.0, 0.4)
		estouro(_destino + Vector3.UP * 0.3, 1.2, 12, 7.0)
		quebrar_blocos(_destino, 0.0, 0)
		som("impact", _destino, 0.35)
		impacto("F")


# ====================================================================================================== X
## Black Coffee: carrega na boca e dispara um laser (18 m) que DURA enquanto a tecla estiver segura (até 4 s). Primeiro contato: 150 direto e 65 nos
## outros à volta; depois, 30 a cada 0,25 s em quem estiver no feixe. O feixe segue a mira.
class RaioCafeNegro extends AkumaGolpe:
	const DISPARO := 0.65
	const PASSO := 0.25
	const ALCANCE := 18.0
	var _forma: FormaZoan
	var _feixe: Node3D
	var _solto := false
	var _primeiro := true
	var _tique := 0.0

	func _montar() -> void:
		ocupado_ate = DISPARO + 0.4
		pose("akg_sopro", 1.30, 0.65)
		firmar(DISPARO)
		_forma = transformar([FormaBraquiossauro.PARTE_CABECA])
		var braquio := FormaBraquiossauro.do_golpe(_forma)
		if braquio != null:
			braquio.tocar_clipe("X")
		FormaBraquiossauro.som(dono, "x_carga")
		som("snap", pes(), 0.5)

	func soltar() -> void:
		_solto = true

	func _passo(dt: float) -> void:
		if t < DISPARO:
			return
		mira = mira_viva()
		var h := Vector3(mira.x, 0.0, mira.z)
		if h.length_squared() > 0.001:
			dir = h.normalized()
		if nativa != null:
			ponto = nativa.ponto_mirado()
		var de := pes() + Vector3.UP * 1.6 + dir * 0.9
		var braquio := FormaBraquiossauro.do_golpe(_forma)
		if braquio != null:
			de = braquio.ponta_do_focinho(mira.normalized(), de)
		var rumo_ := rumo(de)                                  # da boca até o que a mira aponta
		var hit := bate_parede(de, de + rumo_ * ALCANCE)
		var fim: Vector3 = hit.position if not hit.is_empty() else de + rumo_ * ALCANCE
		if _feixe == null:
			_feixe = Feixe.criar(self, 0.14, LASER, CHAMA)
			FormaBraquiossauro.som(dono, "x_raio", 1.0, 3.0)
			som("cannon", de, 1.7)
			impacto("M")
		Feixe.esticar(_feixe, de, fim, t)
		ocupado_ate = t + 0.2
		firmar(0.1)
		_tique -= dt
		if _tique <= 0.0:
			_tique = PASSO
			_ferir(de, fim, rumo_, not hit.is_empty())
		if _solto or t >= DISPARO + float(g.get("carga_max", 4.0)) or interrompido():
			_feixe.queue_free()
			encerrar(0.4)

	func _ferir(de: Vector3, fim: Vector3, rumo_: Vector3, parede: bool) -> void:
		var na := alvos_na_linha(de, fim, 0.25 + 0.35)
		if _primeiro:
			var direto := o_mais_perto(na, de)
			if direto == null and not parede:
				return
			_primeiro = false
			var perto: Vector3 = (AlvosDeGolpe.centro(direto) if direto != null else fim) - rumo_ * 0.1
			if direto != null:
				primeira_vez(direto, "x", PASSO)
				acertar(direto, 150.0, de)
			for a in na_esfera(perto, 1.5):
				if a != direto:
					acertar(a, 65.0, perto)
			estouro(perto, 1.2, 26, 5.0)
			som("impact", perto, 1.1)
			return
		for a in na:
			if primeira_vez(a, "x", PASSO - 0.02):
				acertar(a, 30.0, de, {"atordoar": 0.1})
		if parede or not na.is_empty():
			estouro(fim, 0.5, 8, 3.0)


# ====================================================================================================== C
## Seis mísseis teleguiados: saem dos lançadores, buscam o alvo mais próximo e explodem (1,8 m, 80 cada) em QUALQUER coisa: alvo, parede ou chão.
class LancadorBraquio extends AkumaGolpe:
	const QUANTOS := 6
	const INTERVALO := 0.12
	const VELOCIDADE := 20.0
	const CURVA := 70.0            # m/s² de correção de rumo
	const BUSCA := 45.0
	const VIDA := 4.0
	var _misseis: Array = []
	var _saidas := 0
	var _forma: FormaZoan

	func _montar() -> void:
		ocupado_ate = 1.25
		pose("akg_cruz", 1.25, 0.45)
		_forma = transformar([FormaBraquiossauro.PARTE_LANCADORES])
		var braquio := FormaBraquiossauro.do_golpe(_forma)
		if braquio != null:
			braquio.tocar_clipe("C")
		FormaBraquiossauro.som(dono, "rugido", 1.15, -3.0)
		som("snap", pes(), 0.6)

	func _sair() -> void:
		var s := -1.0 if _saidas % 2 == 0 else 1.0
		var lado := dir.cross(Vector3.UP).normalized() * s
		var de := pes() + Vector3.UP * 1.6 + lado * 0.5 - dir * 0.2
		var braquio := FormaBraquiossauro.do_golpe(_forma)
		if braquio != null:
			de = braquio.lancador(s, de)
		var vel := (Vector3.UP * 0.8 + lado * (0.5 + 0.25 * (_saidas / 2)) + dir * 0.6).normalized() * VELOCIDADE * 0.6
		_misseis.append({"pos": de, "vel": vel, "idade": 0.0, "no": peca("braquio_missil", de, vel)})
		FormaBraquiossauro.som(dono, "c_missil", 1.0 + 0.05 * _saidas)
		_saidas += 1

	## Quem o míssil persegue agora (null = ninguém ao alcance). Vale também nos peers sem dano, para o desenho bater com o servidor.
	func _buscar(de: Vector3) -> Node3D:
		var a := o_mais_perto(AkumaAcerto.alvos(get_tree(), dono), de)
		return a if a != null and AlvosDeGolpe.centro(a).distance_to(de) <= BUSCA else null

	func _passo(dt: float) -> void:
		while _saidas < QUANTOS and t >= 0.45 + INTERVALO * _saidas:
			_sair()
		for i in range(_misseis.size() - 1, -1, -1):
			var m: Dictionary = _misseis[i]
			m.idade += dt
			var antes: Vector3 = m.pos
			if m.idade > 0.18:                                   # sobe um instante e só então vira para o alvo
				var alvo := _buscar(antes)
				var meta: Vector3 = AlvosDeGolpe.centro(alvo) if alvo != null else (ponto if ponto != Vector3.ZERO else antes + dir * 8.0 + Vector3.DOWN * 4.0)
				m.vel = (m.vel as Vector3).move_toward((meta - antes).normalized() * VELOCIDADE, CURVA * dt)
			var pos: Vector3 = antes + (m.vel as Vector3) * dt
			risco(antes, pos, CHAMA, 0.18, 0.12, 1.4)
			risco(antes, pos, LASER, 0.10, 0.05, 1.5)
			var onde := Vector3.INF
			var hit := bate_parede(antes, pos)
			if not hit.is_empty():
				onde = hit.position + hit.normal * 0.15
			elif AkumaAcerto.alvos(get_tree(), dono).any(func(a: Node3D) -> bool: return na_linha(AlvosDeGolpe.centro(a), antes, pos, 0.55)):
				onde = pos
			elif m.idade >= VIDA:
				onde = pos
			apontar(m.no, pos, m.vel)
			m.pos = pos
			if onde != Vector3.INF:
				_explodir(onde)
				(m.no as Node3D).queue_free()
				_misseis.remove_at(i)
		if _saidas >= QUANTOS and _misseis.is_empty():
			encerrar(0.5)

	func _explodir(onde: Vector3) -> void:
		for a in na_esfera(onde, 1.8):
			acertar(a, 80.0, onde)
			empurrar(a, AlvosDeGolpe.centro(a) - onde, 1.0)
		estouro(onde, 1.4, 28, 6.0)
		onda(onde, 1.8, 0.3)
		som("impact", onde, 0.9)
		impacto("M")

	func _canal_voltou(_seg: float) -> void:
		_saidas = 0
		var braquio := FormaBraquiossauro.do_golpe(_forma)
		if braquio != null:
			braquio.tocar_clipe("C")


# ====================================================================================================== V
## Queen Cintilante: um LASER GIGANTE (3,2 m de largura, 40 m). Carrega 0,8 s e queima por 1,5 s, 55 a cada 0,25 s; o corpo fica parado e o
## feixe segue a mira.
class QueenCintilante extends AkumaGolpe:
	const CARGA := 0.8
	const DURA := 1.5
	const RAIO := 1.6
	const ALCANCE := 40.0
	const PASSO := 0.25
	var _forma: FormaZoan
	var _feixe: Node3D
	var _orbe: MeshInstance3D
	var _tique := 0.0
	var _rumo := Vector3.ZERO

	func _montar() -> void:
		ocupado_ate = CARGA + DURA + 0.4
		pose("akg_sopro", ocupado_ate, CARGA)
		firmar(CARGA + DURA)
		_forma = transformar([FormaBraquiossauro.PARTE_CABECA])
		var braquio := FormaBraquiossauro.do_golpe(_forma)
		if braquio != null:
			braquio.tocar_clipe("V")
		FormaBraquiossauro.som(dono, "rugido", 0.8, 4.0)
		var bola := SphereMesh.new()
		bola.radius = 0.6
		bola.height = 1.2
		_orbe = malha(self, bola, material_vivo(RUBRO.lerp(LASER, 0.5), 1.6, 0.8))
		_orbe.top_level = true

	func _boca() -> Vector3:
		var de := pes() + Vector3.UP * 1.9 + dir * 1.0
		var braquio := FormaBraquiossauro.do_golpe(_forma)
		return braquio.ponta_do_focinho(_rumo, de) if braquio != null else de

	func _passo(dt: float) -> void:
		mira = mira_viva()
		if nativa != null:
			ponto = nativa.ponto_mirado()
		var alvo_da_mira := rumo(_boca() if _rumo != Vector3.ZERO else pes() + Vector3.UP * 1.9)
		_rumo = alvo_da_mira if _rumo == Vector3.ZERO else _rumo.slerp(alvo_da_mira, clampf(dt * 4.0, 0.0, 1.0)).normalized()      # feixe pesado: gira devagar
		var h := Vector3(_rumo.x, 0.0, _rumo.z)
		if h.length_squared() > 0.001:
			dir = h.normalized()
		var de := _boca()
		if t < CARGA:
			_orbe.global_position = de
			_orbe.scale = Vector3.ONE * clampf(t / CARGA, 0.1, 1.0)
			return
		var hit := bate_parede(de, de + _rumo * ALCANCE)
		var fim: Vector3 = hit.position if not hit.is_empty() else de + _rumo * ALCANCE
		if _feixe == null:
			_feixe = Feixe.criar(self, RAIO, LASER, RUBRO)
			FormaBraquiossauro.som(dono, "v_laser", 0.7, 6.0)
			som("cannon", de, 0.7)
			impacto("F")
		_orbe.global_position = de
		_orbe.scale = Vector3.ONE * (1.4 + 0.15 * sin(t * 40.0))
		Feixe.esticar(_feixe, de, fim, t)
		tremor(0.12, 0.1)
		_tique -= dt
		if _tique <= 0.0:
			_tique = PASSO
			for a in alvos_na_linha(de, fim, RAIO + 0.35):
				if primeira_vez(a, "v", PASSO - 0.02):
					acertar(a, 55.0, de)
					empurrar(a, _rumo, 0.6)
			if not hit.is_empty():
				estouro(fim, 2.0, 30, 9.0)
				onda(fim, 3.0, 0.3)
				quebrar_blocos(fim, 1.5, 12)
		if t >= CARGA + DURA or interrompido():
			_feixe.queue_free()
			_orbe.queue_free()
			encerrar(0.4)


## Feixe contínuo: miolo claro e capa colorida, do comprimento e rumo de agora.
class Feixe:
	static func criar(golpe: AkumaGolpe, raio: float, miolo: Color, capa: Color) -> Node3D:
		var no := Node3D.new()
		golpe.add_child(no)
		no.top_level = true
		for c: Array in [[raio, capa, 0.55], [raio * 0.55, miolo, 1.0]]:
			var cil := CylinderMesh.new()
			cil.top_radius = c[0]
			cil.bottom_radius = c[0]
			cil.height = 1.0
			cil.radial_segments = 12
			AkumaGolpe.malha(no, cil, AkumaGolpe.material_vivo(c[1], 1.5, c[2]), Vector3(0, 0, -0.5), Vector3(90, 0, 0))
		return no

	static func esticar(no: Node3D, de: Vector3, ate: Vector3, relogio: float) -> void:
		var rel := ate - de
		if rel.length() < 0.05:
			return
		AkumaGolpe.apontar(no, de, rel)
		var pulso := 1.0 + 0.08 * sin(relogio * 35.0)
		no.scale = Vector3(pulso, pulso, rel.length())
