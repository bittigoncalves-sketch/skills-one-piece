extends "res://src/combat/akumas/stands/tecnica_de_stand.gd"
## Base das técnicas de revólver (EMPEROR e SEX PISTOLS): empunhar, disparar e a bala que salta entre alvos.

const OURO := Color("ffd75a")
static var _forma: CapsuleMesh


## Bala comprida no sentido do voo (-Z).
static func bala(tamanho := 1.0) -> Node3D:
	if _forma == null:
		_forma = CapsuleMesh.new()
		_forma.radius = 0.07
		_forma.height = 0.36
		_forma.radial_segments = 8
		_forma.rings = 2
	var no := Node3D.new()
	AkumaGolpe.malha(no, _forma, AkumaGolpe.material_vivo(OURO, 1.6), Vector3.ZERO, Vector3(90, 0, 0))
	no.scale = Vector3.ONE * tamanho
	return no


func empunhar(dur: float) -> void:
	tomar_stand()
	virar_dono(dir)
	pose("akg_vetor", dur, 0.06)


## A arma na mão direita estendida, apontada para a mira.
func segurar_arma(dt: float, para := Vector3.ZERO) -> void:
	levar(pes() + dir * 0.72 - Vector3.UP.cross(dir) * 0.34 + Vector3.UP * 1.12, para if para != Vector3.ZERO else rumo(peito()), dt, 60.0)


func estampido(pesado := false) -> void:
	if not is_instance_valid(corpo):
		return
	corpo.tiro()
	var boca: Vector3 = corpo.mao()
	Prontos.clarao(get_tree(), boca, -corpo.global_basis.z, 2.4 if pesado else 1.4)
	estouro(boca, 0.2 if not pesado else 0.5, 4 if not pesado else 12, 5.0)
	tocar(SOM_ARMA % ("tiro_pesado" if pesado else "tiro_leve"), boca, -4.0 if pesado else -9.0, rng.randf_range(0.95, 1.08))


func _tiro_bateu(onde: Vector3, normal: Vector3, alvo: Node3D) -> void:
	Prontos.bala(get_tree(), onde, normal, alvo != null)


## Trajeto da bala que salta: [[onde, ajudante], ...]. Só o servidor calcula; vai em `extra`. Um alvo sozinho leva até `repete` acertos.
func trajeto(primeiro: Node3D, saltos: int, raio: float, repete := 3) -> Array:
	var pontos: Array = []
	var vezes := {}
	var atual := primeiro
	while atual != null and pontos.size() < saltos:
		var onde := AlvosDeGolpe.centro(atual)
		pontos.append(onde)
		vezes[atual] = int(vezes.get(atual, 0)) + 1
		var melhor: Node3D = null
		var nota := INF
		for a in AkumaAcerto.perto(dono.get_tree(), dono, onde, raio):          # na mira o golpe ainda não está na cena: `alvos_perto` não serve
			if int(vezes.get(a, 0)) >= repete or not visivel(onde, a):
				continue
			var n := AlvosDeGolpe.centro(a).distance_to(onde) + 100.0 * int(vezes.get(a, 0)) + (50.0 if a == atual else 0.0)          # primeiro quem ainda não levou
			if n < nota:
				nota = n
				melhor = a
		atual = melhor
	return pontos


## Quem está hoje no ponto guardado (o alvo pode ter andado).
func quem_estava(onde: Vector3, folga := 3.0) -> Node3D:
	return o_mais_perto(em_volta(onde, folga), onde)


## Bala que percorre um `trajeto` chutada pelos ajudantes. Chamar `andar` todo passo; `false` = acabou.
class Salto extends RefCounted:
	var tec: Node
	var pontos: Array
	var dano := 0.0
	var vel := 46.0
	var extra := {}
	var no: Node3D
	var i := 0
	var pos := Vector3.ZERO

	func _init(tec_: Node, de: Vector3, pontos_: Array, dano_: float, extra_ := {}, tamanho := 1.0) -> void:
		tec = tec_
		pos = de
		pontos = pontos_
		dano = dano_
		extra = extra_
		no = tec.bala(tamanho)
		tec.add_child(no)
		no.top_level = true
		no.global_position = de

	func andar(dt: float) -> bool:
		if i >= pontos.size():
			if is_instance_valid(no):
				no.queue_free()
			return false
		var a: Node3D = tec.quem_estava(pontos[i])
		var para: Vector3 = AlvosDeGolpe.centro(a) if a != null else pontos[i]
		if i > 0 and pontos[i - 1].distance_to(pontos[i]) < 0.6 and pos.distance_to(para) < 0.3:          # o mesmo alvo outra vez: a bala sai e volta
			pos = para + Vector3(tec.rng.randf_range(-1, 1), 0.7, tec.rng.randf_range(-1, 1)).normalized() * 2.6
		var falta := pos.distance_to(para)
		var anda := vel * dt
		var antes := pos
		pos = para if falta <= anda else pos + (para - pos) / falta * anda
		AkumaGolpe.apontar(no, pos, (para - antes).normalized() if falta > 0.01 else Vector3.FORWARD)
		tec.rasto(antes, pos, 0.22, OURO, 0.2)
		if falta > anda:
			return true
		if a != null:
			tec.acertar(a, dano, antes, extra)
		tec.estouro(para, 0.4, 10, 5.0)
		tec.impacto("L")
		if is_instance_valid(tec.corpo) and tec.corpo.has_method("mandar") and i < pontos.size() - 1:
			tec.corpo.mandar((i + 1) % 6, para + Vector3.UP * 0.35)
			tec.tocar(tec.SOM_ARMA % "ricochete", para, -7.0, tec.rng.randf_range(1.1, 1.5))
		i += 1
		return true
