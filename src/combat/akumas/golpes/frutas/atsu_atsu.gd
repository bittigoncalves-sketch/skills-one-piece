extends RefCounted
## Atsu Atsu no Mi (19/12/2026, kit novo do Codex em `remaster/0.1/atsu_atsu/novo_kit`; o C e o F antigos saíram por decisão do dono):
## clique Soco Flamejante (4 golpes), Z Blocos de Calor (3 tiros mirados), X Net Tire (rolar dentro da esfera). Números em `AkumaRegras`.

const Kit := preload("res://src/combat/akumas/codex/codex_kit.gd")


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"M1": return Soco.new()
		"Z": return Blocos.new()
		"X": return NetTire.new()
	return null


class Soco extends Kit:
	const TRECHO: Array[float] = [0.0, 0.3, 0.6, 0.9, 1.5]      # s do clipe de cada golpe
	const CONTATO: Array[float] = [0.17, 0.17, 0.17, 0.2]
	var _n := 0
	var _bateu := false

	func _montar() -> void:
		var agora := Time.get_ticks_msec()
		var antes: Vector2i = dono.get_meta("atsu_combo", Vector2i(0, 0))        # (próximo golpe, ms do último clique)
		_n = antes.x if agora - antes.y < 1000 else 0
		dono.set_meta("atsu_combo", Vector2i((_n + 1) % 4, agora))
		visual("M")
		if vis.tocador != null and vis.clipe != "":
			vis.pular_para(TRECHO[_n])
		corpo("M1", TRECHO[_n], TRECHO[_n + 1], 0.0)
		ocupado_ate = 0.45 if _n == 3 else 0.3
		if _n == 3 and com_dano and nativa != null:
			nativa.controlador.iniciar_recarga(nativa.numero_de("M1"), 0.4)
		tocar("M1", TRECHO[_n], TRECHO[_n + 1])

	func _passo(_dt: float) -> void:
		vis.posicionar(pes(), dir)
		if not _bateu and t >= CONTATO[_n]:
			_bateu = true
			for a in alvos_no_cone(pes(), dir, float(g.alcance), 100.0):
				acertar(a, float(g.dano) * (2.0 if _n == 3 else 1.0), pes())
				if _n == 3:
					empurrar(a, dir, float(g.empurra))
		if t >= TRECHO[_n + 1] - TRECHO[_n]:
			encerrar(0.1)


class Blocos extends Kit:
	const SAI: Array[float] = [0.35, 0.5, 0.65]
	const VEL := 26.0
	var _saiu := 0

	func _montar() -> void:
		limite_z = 0.9
		visual()
		corpo("Z", 0.0, 1.47, 0.85)
		tocar("Z")

	func _passo(_dt: float) -> void:
		vis.posicionar(pes(), dir)
		while _saiu < SAI.size() and t >= SAI[_saiu]:
			var de := peito() + dir * 0.7 + dir.cross(Vector3.UP).normalized() * (0.3 if _saiu % 2 == 0 else -0.3)
			var v := (alvo_mirado(float(g.alcance)) - de).normalized()
			atirar_projetil(de, {"vel": v * VEL, "vida": float(g.alcance) / VEL, "raio": float(g.raio), "dano": float(g.dano),
				"visual": copia("Z | Bloco", 0.6), "ao_bater": _impacto})
			_saiu += 1
		if t >= 1.47 and tiros_no_ar() == 0:
			encerrar(0.4)

	func _impacto(onde: Vector3, _alvo: Node3D) -> void:
		estouro(onde, 0.9)

	func _canal_voltou(_seg: float) -> void:
		_saiu = 0
		vis.pular_para(t)
		tocar("Z", t)


class NetTire extends Kit:
	const PREPARO := 0.4
	const ROLA := 0.7
	var _de := Vector3.ZERO
	var _rolando := false
	var _fim := false
	var _bola: Node3D

	func recusa() -> bool:
		return dono.has_method("is_on_floor") and not dono.is_on_floor()

	func _montar() -> void:
		limite_z = 0.9
		visual()
		corpo("X", 0.0, 1.6, PREPARO + ROLA + 0.3)
		tocar("X")

	func _passo(dt: float) -> void:
		if not _rolando and not _fim and t >= PREPARO:
			_rolando = true
			_de = pes()
			mover(dir * float(g.alcance) / ROLA, ROLA)
			_bola = Node3D.new()
			add_child(_bola)
			_bola.top_level = true
			_bola.add_child(copia("X | Net Tire", 0.9))
			_modelo(false)
		if not _rolando:
			vis.posicionar(pes(), dir)
			return
		var andou := Vector2(pes().x - _de.x, pes().z - _de.z).length()
		limite_z = andou / E + 0.6                    # o rastro da cena acompanha até onde a bola chegou
		_bola.global_position = pes() + Vector3.UP * 1.25
		_bola.global_basis = Basis(dir.cross(Vector3.UP).normalized(), -andou / 1.25)
		var perto := alvos_perto(pes() + dir * 0.8 + Vector3.UP, float(g.raio))
		var parede := bate_parede(peito(), peito() + dir * 1.4)
		if not perto.is_empty() or not parede.is_empty() or t >= PREPARO + ROLA:
			_parar(perto)

	func _parar(perto: Array[Node3D]) -> void:
		_rolando = false
		_fim = true
		mover(Vector3.ZERO, 0.05)
		for a in perto:
			acertar(a, float(g.dano), pes() - dir)
			empurrar(a, dir, float(g.empurra), 0.22)
		estouro(peito() + dir * 0.6, 1.6)
		tremor(0.12, 0.3)
		_bola.queue_free()
		_modelo(true)
		encerrar(0.5)

	func _modelo(ver: bool) -> void:
		var m: Node3D = dono.call("modelo_visual") if is_instance_valid(dono) and dono.has_method("modelo_visual") else null
		if m != null:
			m.visible = ver

	func _exit_tree() -> void:
		if _rolando:                    # cancelado no meio: o corpo tem de voltar
			_modelo(true)
		super._exit_tree()
