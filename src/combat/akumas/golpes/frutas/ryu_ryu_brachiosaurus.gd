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

	func recusa() -> bool:
		return chao_mirado(6.0) == Vector3.ZERO or not teto_livre(2.0) or not no_chao()

	func _montar() -> void:
		ocupado_ate = 1.90
		pose("akg_cabeca", 1.90, 1.10)
		_destino = chao_mirado(6.0)
		mover(Vector3.UP * (2.0 / 0.75), 0.75, true)
		_forma = transformar(["Head", "Body"])
		var anel := TorusMesh.new()
		anel.inner_radius = 2.85
		anel.outer_radius = 3.0
		_marca = malha(self, anel, material_vivo(c2, 1.1, 0.7))
		_marca.top_level = true
		_marca.global_position = _destino + Vector3.UP * 0.06
		som("whoosh", pes(), 0.4)

	func _passo(_dt: float) -> void:
		if not _feito:
			_marca.scale = Vector3.ONE * clampf(t / 1.10, 0.25, 1.0) * Vector3(1.0, 0.1, 1.0)
		var queda := clampf((t - 0.75) / 0.35, 0.0, 1.0)
		if is_instance_valid(_forma):                               # o pescoço sobe e desce de cabeça, como o da girafa
			var ergue := clampf(t / 0.45, 0.0, 1.0) * (1.0 - queda)
			var volta := clampf((t - 1.45) / 0.3, 0.0, 1.0)
			var cabeca := pes() + Vector3.UP * (1.7 + 1.8 * ergue - 0.9 * queda) + dir * 2.0 * queda
			_forma.esticar_cabeca(cabeca.lerp(pes() + Vector3.UP * 1.7, volta) if volta < 1.0 else Vector3.INF)
		if not _desceu and t >= 0.75:
			_desceu = true
			mover((_destino - dir * 2.0 - pes()) / 0.35, 0.35, true)
		if not _feito and t >= 1.10:
			_feito = true
			_golpear_o_chao()
			firmar(0.80)
			sumir_em(_marca, 0.3)
			encerrar(0.8)

	func _exit_tree() -> void:
		super()
		if is_instance_valid(_forma):
			_forma.esticar_cabeca(Vector3.INF)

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
## Black Coffee: carrega na boca, um disparo de laser (18 m). Direto 150; a explosão no contato dá 65 AOS OUTROS. Sem contato, só some.
class RaioCafeNegro extends AkumaGolpe:
	var _rumo := Vector3.ZERO
	var _feito := false
	var _forma: FormaZoan

	func _montar() -> void:
		ocupado_ate = 1.30
		pose("akg_sopro", 1.30, 0.65)
		firmar(1.30)
		_forma = transformar(["Head", "Body"])
		som("snap", pes(), 0.5)

	func _boca() -> Vector3:
		return pes() + Vector3.UP * 1.5 + dir * 0.5

	func _exit_tree() -> void:
		super()
		if is_instance_valid(_forma):
			_forma.esticar_cabeca(Vector3.INF)

	func _passo(_dt: float) -> void:
		if is_instance_valid(_forma):                               # o pescoço leva a boca à frente e volta
			var k := clampf(t / 0.4, 0.0, 1.0) * (1.0 - clampf((t - 1.0) / 0.3, 0.0, 1.0))
			_forma.esticar_cabeca(pes() + Vector3.UP * lerpf(2.4, 1.6, k) + dir * 1.3 * k if k > 0.0 else Vector3.INF)
		if t < 0.50:
			return
		if _rumo == Vector3.ZERO:
			_rumo = rumo(_boca())
			for i in 3:
				var anel := TorusMesh.new()
				anel.inner_radius = 0.12 + i * 0.1
				anel.outer_radius = anel.inner_radius + 0.03
				var no := Node3D.new()
				add_child(no)
				no.top_level = true
				apontar(no, _boca() + _rumo * (0.2 + i * 0.12), _rumo)
				malha(no, anel, material_vivo(c2, 1.3), Vector3.ZERO, Vector3(90, 0, 0))
				sumir_em(no, 0.18)
		if _feito or t < 0.65:
			return
		_feito = true
		var de := _boca()
		var hit := bate_parede(de, de + _rumo * 18.0)
		var fim: Vector3 = hit.position if not hit.is_empty() else de + _rumo * 18.0
		var direto := o_mais_perto(alvos_na_linha(de, fim, 0.25 + 0.35), de)
		var contato := not hit.is_empty()
		if direto != null:
			fim = AlvosDeGolpe.centro(direto)
			contato = true
			acertar(direto, 150.0, de)
		risco(pes() + Vector3.UP * 1.55 + dir * 1.55, fim, LASER, 0.12, 0.14, 1.4)      # sai da boca, na ponta do pescoço
		som("cannon", de, 1.7)
		if contato:
			var perto := fim - _rumo * 0.1
			for a in na_esfera(perto, 1.5):
				if a != direto:
					acertar(a, 65.0, perto)
			estouro(perto, 1.2, 26, 5.0)
			risco(perto + Vector3(-0.5, 0, 0), perto + Vector3(0.5, 0, 0), CHAMA, 0.2, 0.3)
			som("impact", perto, 1.1)
		impacto("M")
		encerrar(0.5)


# ====================================================================================================== C
## Dois mísseis em parábola (ápice +3 m) para dois pontos fixos a ±1,2 m do mirado; explosão 1,8 m, 80 cada.
class LancadorBraquio extends AkumaGolpe:
	const VOO := 0.70
	var _destinos: Array[Vector3] = []
	var _misseis: Array = []
	var _saidas := 0

	func _montar() -> void:
		ocupado_ate = 1.25
		pose("akg_cruz", 1.25, 0.55)
		var rel := (ponto - pes()) if ponto != Vector3.ZERO else dir * 16.0
		rel.y = 0.0
		if rel.length() > 16.0:
			rel = rel.normalized() * 16.0
		var lado := dir.cross(Vector3.UP).normalized()
		for s: float in [-1.0, 1.0]:
			var p := chao(pes() + rel + lado * 1.2 * s)
			_destinos.append(p)
			var anel := TorusMesh.new()
			anel.inner_radius = 1.7
			anel.outer_radius = 1.8
			var marca := malha(self, anel, material_vivo(CHAMA, 1.0, 0.6))
			marca.top_level = true
			marca.global_position = p + Vector3.UP * 0.06
			marca.scale = Vector3(1.0, 0.1, 1.0)
			sumir_em(marca, 0.55 + 0.25 * _destinos.size() + VOO)
			peca("braquio_pod", pes() + Vector3.UP * 1.1 + lado * 0.5 * s, (dir + Vector3.UP * 0.7).normalized(), 1.2)
		som("snap", pes(), 0.6)

	func _passo(dt: float) -> void:
		while _saidas < 2 and t >= 0.55 + 0.25 * _saidas:
			var s := -1.0 if _saidas == 0 else 1.0
			var de := pes() + Vector3.UP * 1.45 + dir.cross(Vector3.UP).normalized() * 0.5 * s
			_misseis.append({"de": de, "ate": _destinos[_saidas], "idade": 0.0, "pos": de, "no": peca("braquio_missil", de, Vector3.UP)})
			som("cannon", de, 1.4)
			_saidas += 1
		for i in range(_misseis.size() - 1, -1, -1):
			var m: Dictionary = _misseis[i]
			m.idade += dt
			var k := minf(m.idade / VOO, 1.0)
			var pos: Vector3 = (m.de as Vector3).lerp(m.ate, k) + Vector3.UP * 12.0 * k * (1.0 - k)
			var antes: Vector3 = m.pos
			if antes.distance_to(pos) > 0.02:                              # propulsão: chama por fora, miolo claro
				risco(antes, pos, CHAMA, 0.18, 0.12, 1.4)
				risco(antes, pos, LASER, 0.10, 0.05, 1.5)
			var onde := Vector3.INF
			var hit := bate_parede(antes, pos)
			if not hit.is_empty():
				onde = hit.position + hit.normal * 0.15
			elif not alvos_na_linha(antes, pos, 0.20 + 0.35).is_empty():
				onde = pos
			elif k >= 1.0:
				onde = pos + Vector3.UP * 0.2
			apontar(m.no, pos, pos - antes if pos.distance_squared_to(antes) > 0.0001 else Vector3.UP)
			m.pos = pos
			if onde != Vector3.INF:
				_explodir(onde)
				(m.no as Node3D).queue_free()
				_misseis.remove_at(i)
		if _saidas >= 2 and _misseis.is_empty():
			encerrar(0.5)

	func _explodir(onde: Vector3) -> void:
		for a in na_esfera(onde, 1.8):
			acertar(a, 80.0, onde)
			empurrar(a, AlvosDeGolpe.centro(a) - onde, 1.0)
		estouro(onde, 1.4, 28, 6.0)
		onda(onde, 1.8, 0.3)
		som("impact", onde, 0.9)
		impacto("M")


# ====================================================================================================== V
## Postura de mira (2,4 s, andando a 40 %): cada toque em V dispara uma salva dos dois olhos (30 + 30), até 3, com 0,45 s entre elas.
class QueenCintilante extends AkumaGolpe:
	var _salvas: Array = []            # momento em que cada salva sai
	var _disparadas := 0
	var _lentes: Node3D
	var _acabou := false

	func _montar() -> void:
		ocupado_ate = 2.9
		pose("akg_desvio", 0.4, 0.2)
		_salvas = [0.35]
		_andar(0.4)
		_lentes = Node3D.new()
		add_child(_lentes)
		_lentes.top_level = true
		for s: float in [-1.0, 1.0]:
			var lente := SphereMesh.new()
			lente.radius = 0.04
			lente.height = 0.08
			malha(_lentes, lente, material_vivo(RUBRO, 1.5), Vector3(0.06 * s, 0, 0))

	func repetir() -> bool:
		if _acabou or _salvas.size() >= 3 or t + 0.12 - float(_salvas[-1]) < 0.45:
			return false
		_salvas.append(t + 0.12)
		return true

	func _olhos() -> Vector3:
		return pes() + Vector3.UP * 1.65 + dir * 0.28

	func _passo(_dt: float) -> void:
		if _acabou:
			return
		mira = mira_viva()
		var h := Vector3(mira.x, 0.0, mira.z)
		if h.length_squared() > 0.001:
			dir = h.normalized()
		apontar(_lentes, _olhos(), dir)
		if _disparadas < _salvas.size() and t >= float(_salvas[_disparadas]):
			_salva()
			_disparadas += 1
		if _disparadas >= 3 or t >= 2.4:
			_acabou = true
			ocupado_ate = t + 0.50
			_andar(1.0)
			_lentes.visible = false
			encerrar(0.3)

	func _salva() -> void:
		var centro := _olhos()
		var r := rumo(centro)
		if nativa != null and com_dano:
			ponto = nativa.ponto_mirado()
			r = rumo(centro)
		var primeiro := true
		for s: float in [-1.0, 1.0]:
			var de := centro + r.cross(Vector3.UP).normalized() * 0.06 * s
			var hit := bate_parede(de, de + r * 22.0)
			var fim: Vector3 = hit.position if not hit.is_empty() else de + r * 22.0
			var a := o_mais_perto(alvos_na_linha(de, fim, 0.08 + 0.35), de)
			if a != null:
				fim = de + r * de.distance_to(AlvosDeGolpe.centro(a))
				acertar(a, 30.0, de, {"atordoar": 0.0})
				estouro(fim, 0.2, 6, 2.0)
				if primeiro:
					primeiro = false
					impacto("L")
			risco(de, fim, RUBRO, 0.18, 0.11, 1.5)
			risco(de, fim, LASER, 0.14, 0.04, 1.6)
		som("snap", centro, 1.6 + 0.2 * _disparadas)

	## Andar a 40 % (no dono e no servidor); 1.0 devolve.
	func _andar(fator: float) -> void:
		if not is_instance_valid(dono) or not (com_dano or e_dono_local()):
			return
		if fator >= 1.0:
			if dono.has_meta("akg_fator_andar"):
				dono.remove_meta("akg_fator_andar")
		else:
			dono.set_meta("akg_fator_andar", fator)

	func cancelar() -> void:
		_andar(1.0)
		super()

	func _exit_tree() -> void:
		super()
		_andar(1.0)
