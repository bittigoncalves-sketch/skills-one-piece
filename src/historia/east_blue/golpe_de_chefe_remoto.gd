extends RefCounted
## O golpe de chefe VISTO PELO CONVIDADO do co-op (23/12/2026): nome sobre o chefe, projétil e cubos do contato. Só imagem: nada aqui fere, prende ou
## empurra. Quem manda é o executor do anfitrião (`EspelhoDeEntidades.difundir_golpe`), uma mensagem por etapa: assim a pausa por paralisia e o
## cancelamento chegam junto. O golpe é lido da MESMA tabela, por chave e índice.

enum Etapa { NOME, VOO, IMPACTO, FIM }

const GolpesDeChefe := preload("res://src/historia/east_blue/golpes_de_chefe.gd")
const Efeito := preload("res://src/historia/east_blue/efeito_de_golpe.gd")
## Se o FIM não chegar (chefe recolhido, anfitrião saiu), o nome e o projétil somem sozinhos (s).
const PRAZO := 5.0


## `dono`: o corpo do chefe aqui (fantoche ou marcador). `de`: de onde sai o projétil.
static func mostrar(dono: Node3D, etapa: int, chave: String, indice: int, a: Vector3, dir: Vector3, comprimento: float, de: Vector3, altura: float) -> void:
	var golpes: Array = GolpesDeChefe.golpes(chave)
	if dono == null or not dono.is_inside_tree() or indice < 0 or indice >= golpes.size():
		return
	var golpe: Dictionary = golpes[indice]
	match etapa:
		Etapa.NOME:
			_limpar(dono)
			var r := Efeito.rotulo(dono, altura)
			r.text = str(golpe.nome) + "!"
			guardar(dono, r)
		Etapa.VOO:
			var area := _area(golpe, a, dir, comprimento)
			var p := Efeito.projetil(dono, golpe)
			p.global_position = de
			guardar(dono, p)
			var t := p.create_tween()
			p.set_meta("tween", t)
			t.tween_method(func(f: float) -> void: p.global_position = Efeito.ponto_do_voo(de, area, f), 0.0, 1.0, float(golpe.get("voo", 0.3)))
			t.tween_callback(p.queue_free)
		Etapa.IMPACTO:
			Efeito.impacto(dono, golpe, _area(golpe, a, dir, comprimento))
		Etapa.FIM:
			_limpar(dono)


static func _area(golpe: Dictionary, a: Vector3, dir: Vector3, comprimento: float) -> Dictionary:
	var raio := float(golpe.get("raio", 0.0))
	return {"forma": str(golpe.forma), "a": a, "dir": dir, "b": a + dir * (comprimento if str(golpe.forma) == "linha" else raio), "raio": raio,
		"interno": float(golpe.get("interno", 0.0)), "meio": deg_to_rad(float(golpe.get("angulo", 0.0)) * 0.5), "comprimento": comprimento,
		"largura": float(golpe.get("largura", 0.0))}


static func guardar(dono: Node3D, no: Node3D) -> void:
	dono.set_meta("golpe_remoto", (dono.get_meta("golpe_remoto", []) as Array) + [no])
	var id := no.get_instance_id()                       # pelo id: capturar um nó que já sumiu daria erro
	dono.get_tree().create_timer(PRAZO).timeout.connect(func() -> void:
		if is_instance_id_valid(id):
			(instance_from_id(id) as Node).queue_free())


## O chefe pausou (paralisia): o projétil para no ar e o gesto congela, como no anfitrião.
static func pausar(dono: Node3D, sim: bool) -> void:
	for no: Variant in dono.get_meta("golpe_remoto", []):
		if is_instance_valid(no) and (no as Node).has_meta("tween"):
			var t: Tween = (no as Node).get_meta("tween")
			if t.is_valid():
				if sim:
					t.pause()
				else:
					t.play()
	var anim := (dono as PersonagemMinePiece).player_de_animacao() if dono is PersonagemMinePiece else null
	if anim == null or sim == dono.has_meta("pausa_coop"):
		return
	if sim:
		dono.set_meta("pausa_coop", anim.speed_scale)
		anim.speed_scale = 0.0
	else:
		anim.speed_scale = dono.get_meta("pausa_coop")
		dono.remove_meta("pausa_coop")


static func _limpar(dono: Node3D) -> void:
	if not dono.has_meta("golpe_remoto"):
		return
	for no: Variant in dono.get_meta("golpe_remoto", []):
		if is_instance_valid(no):
			(no as Node).queue_free()
	dono.remove_meta("golpe_remoto")
