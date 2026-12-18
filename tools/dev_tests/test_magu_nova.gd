extends SceneTree
## Magu Magu nova (29/11/2026): regras puras (números, arcos, tetos).
##   godot --headless --path . --script tools/dev_tests/test_magu_nova.gd
var ok := 0
var falhas := 0

func _init() -> void:
	rodar.call_deferred()

func confere(cond: bool, msg: String) -> void:
	if cond:
		ok += 1
	else:
		falhas += 1
		print("FALHOU: ", msg)

func rodar() -> void:
	# ---- escala de dano da história (06/12/2026, o dono mandou AUMENTAR o dano baixo: 98 · 140 · teto 180 · aura 28/230; vale ×0,5 da campanha por cima)
	confere(is_equal_approx(MaguRegras.dano_total("Z"), 98.0), "Z soma 98 (perfura 60 + detona 38)")
	confere(is_equal_approx(MaguRegras.dano_total("X"), 140.0), "X 140")
	confere(is_equal_approx(MaguRegras.C_TETO, 180.0) and MaguRegras.C_DANO_METEORO * MaguRegras.C_METEOROS > MaguRegras.C_TETO, "C: o teto 180 limita a chuva de 12 meteoros")
	confere(is_equal_approx(MaguRegras.V_DANO_AURA, 28.0) and is_equal_approx(MaguRegras.V_TETO_AURA, 230.0), "V: aura 28 por pulso, teto 230")
	# bruto; a campanha corta pela metade (DanoDaHistoria): nenhum golpe passa de 250 bruto = 125 reais, metade da vida do inimigo comum (250)
	confere(MaguRegras.dano_total("Z") <= 250.0 and MaguRegras.dano_total("X") <= 250.0 and MaguRegras.C_TETO <= 250.0, "nenhum golpe passa da metade da vida do inimigo comum (250) depois do ×0,5 da campanha")
	# ---- chaves
	for t: String in ["Z", "X", "C", "V"]:
		confere(MaguRegras.NUMERO.has(t) and MaguRegras.NOME.has(t) and MaguRegras.CUSTO.has(t) and MaguRegras.RECARGA.has(t) and MaguRegras.PREPARO.has(t), "ficha completa da " + t)
	confere(MaguRegras.RECARGA["Z"] == 5.0 and MaguRegras.RECARGA["X"] == 12.0 and MaguRegras.RECARGA["C"] == 14.0 and MaguRegras.RECARGA["V"] == 20.0, "recargas 5/12/14/20 como na Unreal")
	confere(MaguRegras.PREPARO["Z"] == 0.25 and MaguRegras.PREPARO["X"] == 0.8 and MaguRegras.PREPARO["C"] == 0.5 and MaguRegras.PREPARO["V"] == 0.2, "preparos .25/.8/.5/.2")
	# ---- teto por alvo: cheio, depois o resto, depois nada
	confere(MaguRegras.permitido(0.0, 12.0, 40.0) == 12.0 and is_equal_approx(MaguRegras.permitido(35.0, 12.0, 40.0), 5.0) and MaguRegras.permitido(40.0, 12.0, 40.0) == 0.0, "teto por alvo")
	# ---- meteoros: dentro da área, em ordem de tempo, não todos no mesmo ponto
	var dentro := true
	var ultimo := -1.0
	for i in MaguRegras.C_METEOROS:
		dentro = dentro and MaguRegras.meteoro_deslocamento(i).length() <= MaguRegras.C_AREA + 0.001
		dentro = dentro and MaguRegras.meteoro_tempo(i) >= ultimo
		ultimo = MaguRegras.meteoro_tempo(i)
	confere(dentro and is_equal_approx(MaguRegras.meteoro_tempo(MaguRegras.C_METEOROS - 1), MaguRegras.C_DURACAO), "meteoros: área, ordem e duração")
	confere(not MaguRegras.meteoro_deslocamento(0).is_equal_approx(MaguRegras.meteoro_deslocamento(1)), "meteoros espalhados")
	# ---- arco: o voo balístico chega EXATAMENTE ao ponto mirado, sobe antes de cair
	var de := Vector3(0, 2.5, 0)
	var para := Vector3(12, 0, -8)
	var t := MaguRegras.meteoro_tempo_de_voo(Vector2(12, -8).length())
	var v := MaguRegras.velocidade_balistica(de, para, t)
	confere(MaguRegras.posicao_balistica(de, v, t).is_equal_approx(para), "o arco chega exatamente ao ponto mirado")
	confere(v.y > 0.0, "o meteoro SOBE antes de cair (velocidade vertical inicial > 0)")
	var topo := 0.0
	for k in 100:
		topo = maxf(topo, MaguRegras.posicao_balistica(de, v, t * float(k) / 99.0).y)
	confere(topo > de.y + 2.0, "o topo do arco fica bem acima do braço (> 2 m)")
	confere(MaguRegras.meteoro_tempo_de_voo(0.0) == MaguRegras.C_VOO_BASE and MaguRegras.meteoro_tempo_de_voo(500.0) == MaguRegras.C_VOO_MAXIMO, "tempo de voo limitado entre 1,6 e 2,8 s")
	# ---- crescimento
	confere(is_equal_approx(MaguRegras.escala_segurando(0.0, 0.8), 0.45) and is_equal_approx(MaguRegras.escala_segurando(5.0, 0.8), 1.0), "o efeito cresce de 0,45 a 1")
	confere(MaguRegras.braco_crescimento(0.0) == 0.0 and MaguRegras.braco_crescimento(1.0) == 1.0 and MaguRegras.braco_crescimento(0.5) > 0.5, "braço sai do ombro rápido e desacelera")
	# ---- gotas: a 1ª de cada mão no alvo; as 6 posições são distintas e dentro do anel
	var pts: Array[Vector3] = []
	for mao in 2:
		for i in MaguRegras.GOTAS_POR_MAO:
			var d := MaguRegras.gota_deslocamento(i, mao)
			confere(d.length() <= MaguRegras.GOTA_ESPALHAR + 0.001, "gota dentro do anel")
			pts.append(d)
	var distintos := true
	for i in pts.size():
		for j in range(i + 1, pts.size()):
			if i == 0 and j == 3:
				continue                                     # as 2 gotas "no alvo" (uma por mão) coincidem de propósito
			distintos = distintos and not pts[i].is_equal_approx(pts[j])
	confere(distintos and pts.size() == 6, "6 gotas por rajada, pontos distintos (menos as 2 no alvo)")
	confere(MaguRegras.GOTA_SOLTAR > MaguRegras.GOTA_RECUO and MaguRegras.GOTA_SOLTAR < MaguRegras.GOTA_ANIMACAO and MaguRegras.GOTA_RECARGA > MaguRegras.GOTA_SOLTAR, "gotas: recuo < soltar < animação; recarga maior que o soltar")
	confere(MaguRegras.V_TETO_GOTAS < MaguRegras.V_TETO_AURA, "o teto das gotas não passa o da aura")
	print("test_magu_nova: %d ok, %d falhas" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
