extends RefCounted
## SEX PISTOLS (Stand, LISTA 5 de 24/12/2026, pedido do dono: "Manipulação de projéteis"). Seis ajudantes chutam as balas de um alvo a outro.
## Clique Passe; Z Chute em Cadeia; X Rajada dos Seis; C Devolução; V Fuzilaria; F Empurrão dos Seis. Números em `AkumaRegras.GOLPES.sex_pistols` (PROVISÓRIOS).

static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"M1": return Cadeia.new()
		"Z": return Cadeia.new()
		"X": return RajadaDosSeis.new()
		"C": return Devolucao.new()
		"V": return Fuzilaria.new()
		"F": return Empurrao.new()
	return null


## Clique (2 saltos) e Z (6): o trajeto sai do servidor, então a bala faz o mesmo caminho nas duas telas.
class Cadeia extends "res://src/combat/akumas/stands/tecnica_de_arma.gd":
	var _salto: Salto
	var _foi := false

	func mirar_assistido() -> void:
		extra = {"pontos": trajeto(_travado, int(g.saltos), float(g.salta), int(g.repete)) if travar(float(g.alcance), 40.0) else []}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		empunhar(0.32)
		ocupado_ate = 0.18

	func _passo(dt: float) -> void:
		if t < 0.4:
			segurar_arma(dt)
		if t >= 0.08 and not _foi:
			_foi = true
			var de := peito() + dir * 0.7
			var pontos: Array = extra.get("pontos", [])
			estampido(tecla == "Z")
			if pontos.is_empty():          # ninguém na mira: tiro reto
				atirar_projetil(de, {"vel": rumo(de) * 46.0, "vida": float(g.alcance) / 46.0, "raio": 0.4, "dano": float(g.dano), "visual": bala()})
			else:
				_salto = Salto.new(self, de, pontos, float(g.dano), {}, 1.0 if tecla == "M1" else 1.6)
		if _salto != null and not _salto.andar(dt):
			_salto = null
		if _foi and _salto == null and tiros_no_ar() == 0 and t > 0.3:
			encerrar(0.25)


class RajadaDosSeis extends "res://src/combat/akumas/stands/tecnica_de_arma.gd":
	var _n := 0

	func mirar_assistido() -> void:
		travar(float(g.alcance), 50.0)

	func _montar() -> void:
		empunhar(0.9)
		ocupado_ate = 0.8

	func _passo(dt: float) -> void:
		segurar_arma(dt)
		if _n < 6 and t >= 0.12 + _n * 0.11:
			var de := peito() + dir * 0.7
			var lado := Vector3.UP.cross(dir) * (1 if _n % 2 == 0 else -1)
			var v := (rumo(de) + lado * (0.35 + 0.1 * (_n % 3)) + Vector3.UP * 0.12 * (_n % 3)).normalized()
			atirar_projetil(de, {"vel": v * float(g.velocidade), "vida": 1.6, "raio": float(g.raio), "dano": float(g.dano), "guiado": 9.0, "visual": bala(1.2)})
			if is_instance_valid(corpo):
				corpo.mandar(_n, de + v * 1.6)
			estampido()
			impacto("L")
			_n += 1
		if _n >= 6 and tiros_no_ar() == 0:
			encerrar(0.2)


## Os seis cercam o dono: golpe vindo de longe volta como bala para quem atirou. Abre com um chute no alvo da mira.
class Devolucao extends "res://src/combat/akumas/stands/tecnica_de_arma.gd":
	var _saltos: Array = []
	var _foi := false

	func mirar_assistido() -> void:
		extra = {"pontos": trajeto(_travado, 2, 9.0, 1) if travar(float(g.alcance), 60.0) else []}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		empunhar(0.4)
		ocupado_ate = 0.3
		if com_dano and is_instance_valid(dono):
			dono.set_meta("esquiva_de_golpe", self)

	## Chamado pelo `Player.take_damage` no servidor. Só devolve o que veio de longe: soco e espada passam.
	func esquivar() -> bool:
		if t > float(g.dura) or not is_instance_valid(dono) or not dono.has_meta("autor_do_dano"):
			return false
		var autor := instance_from_id(int(dono.get_meta("autor_do_dano"))) as Node3D if is_instance_id_valid(int(dono.get_meta("autor_do_dano"))) else null
		if autor == null or autor == dono or AlvosDeGolpe.centro(autor).distance_to(peito()) < float(g.de_longe):
			return false
		_chutar([AlvosDeGolpe.centro(autor)], float(g.devolve))
		return true

	func _chutar(pontos: Array, dano: float) -> void:
		_saltos.append(Salto.new(self, peito() + (pontos[0] - peito()).normalized() * 0.9, pontos, dano, {"atordoar": 0.4}, 1.4))
		if is_instance_valid(corpo):
			corpo.mandar(_saltos.size() % 6, peito() + (pontos[0] - peito()).normalized() * 0.9)
		tocar(SOM_ARMA % "ricochete", peito(), -3.0, 1.2)

	func _passo(dt: float) -> void:
		if t < 0.4:
			segurar_arma(dt)
		elif com_stand():
			levar(pes() - Vector3.UP.cross(dir) * 0.4 + Vector3.UP * 1.0, dir, dt)
		if t >= 0.1 and not _foi:
			_foi = true
			estampido()
			if not (extra.get("pontos", []) as Array).is_empty():
				_chutar(extra.pontos, float(g.dano))
		if fmod(t, 0.5) < dt:
			onda(pes() + Vector3.UP * 0.1, 1.6, 0.4)
		_saltos = _saltos.filter(func(s) -> bool: return s.andar(dt))
		if t >= float(g.dura) and _saltos.is_empty():
			encerrar(0.1)

	func _exit_tree() -> void:
		if is_instance_valid(dono) and dono.get_meta("esquiva_de_golpe", null) == self:
			dono.remove_meta("esquiva_de_golpe")
		super()


## Uma cúpula de ricochetes em volta do dono.
class Fuzilaria extends "res://src/combat/akumas/stands/tecnica_de_arma.gd":
	const LINHAS := 3
	var _prox := 0.4
	var _pontas: PackedVector3Array = []
	var _fim := false

	func _montar() -> void:
		empunhar(0.6)
		firmar(0.4)
		for i in LINHAS:
			_pontas.append(peito())
		ocupado_ate = 0.7

	func _na_cupula() -> Vector3:
		var a := rng.randf() * TAU
		var r := float(g.raio) * sqrt(rng.randf_range(0.15, 1.0))
		return pes() + Vector3(cos(a) * r, rng.randf_range(0.3, 3.2), sin(a) * r)

	func _passo(dt: float) -> void:
		if t < 0.6:
			segurar_arma(dt)
		elif com_stand():
			levar(pes() - Vector3.UP.cross(dir) * 0.4 + Vector3.UP * 1.0, dir, dt)
		var dura := float(g.dura)
		if t >= _prox and t < 0.4 + dura:
			_prox += float(g.tique)
			if t < 1.4:
				estampido()
			for a in alvos_perto(pes(), float(g.raio)):
				acertar(a, float(g.pulso), Vector3.ZERO)
			for i in LINHAS:
				var nova := _na_cupula()
				rasto(_pontas[i], nova, 0.4, OURO, 0.3)
				Prontos.bala(get_tree(), nova, (peito() - nova).normalized(), true, 0.8)
				if is_instance_valid(corpo):
					corpo.mandar(rng.randi() % 6, nova, 0.25)
				_pontas[i] = nova
			for a in em_volta(pes(), float(g.raio)):
				rasto(_pontas[0], AlvosDeGolpe.centro(a), 0.3, OURO, 0.2)
			tocar(SOM_ARMA % "ricochete", _pontas[0], -9.0, rng.randf_range(1.0, 1.7))
		if t >= 0.55 + dura and not _fim:
			_fim = true
			for a in alvos_perto(pes(), float(g.raio)):
				acertar(a, float(g.dano), pes(), {"atirar": [6.0, 5.0], "de_atirar": pes()})
			for a in em_volta(pes(), float(g.raio)):
				explodir(AlvosDeGolpe.centro(a), 1.8)
			onda(pes() + Vector3.UP * 0.2, float(g.raio), 0.5)
			tocar(SOM_ARMA % "tiro_pesado", peito(), 2.0, 0.8)
			impacto("F")
			encerrar(0.5)


class Empurrao extends "res://src/combat/akumas/stands/tecnica_de_arma.gd":
	var _foi := false
	var _dur := 0.0

	func mirar_assistido() -> void:
		var v: Vector3 = dono.velocity if dono is CharacterBody3D else Vector3.ZERO
		v.y = 0.0
		if v.length() > 1.0:
			dir = v.normalized()
		extra = {"longe": maxf(0.0, ate_a_parede(peito(), dir, float(g.alcance)) - 0.6)}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		_dur = float(extra.get("longe", 0.0)) / float(g.velocidade)
		tomar_stand()
		pose("akg_voo", _dur + 0.1, 0.05)
		som("dash", Vector3.INF, 1.3)
		ocupado_ate = _dur * 0.7

	func _passo(dt: float) -> void:
		levar(pes() - Vector3.UP.cross(dir) * 0.4 + Vector3.UP * 1.0, dir, dt, 60.0)
		if is_instance_valid(corpo):
			for i in 6:
				corpo.mandar(i, peito() - dir * 0.7 + Vector3.UP.cross(dir) * (i % 3 - 1) * 0.35 + Vector3.UP * (0.25 if i < 3 else -0.25), 0.1)
		if not _foi:
			_foi = true
			mover(dir * float(g.velocidade), _dur)
		rasto(peito() - dir * 0.6, peito() + dir * 0.4, 0.5, OURO, 0.25)
		if t >= _dur:
			mover(Vector3.ZERO, 0.05)
			encerrar(0.2)
