extends SceneTree
## SONDA DO CO-OP COM O MAPA REAL — LADO CONVIDADO. Mede quantas entidades do servidor o convidado conhece e se vê alguma delas se mover.
var falhas := 0

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c:
		falhas += 1

func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	OS.set_environment("SOP_COOP_CARREGAR_TUDO", "1")            # o convidado de teste carrega todas as ilhas, para ter os nós dos 114 inimigos
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://coop_cliente_real.json")
	ok(root.get_node("GameFlow").join_room("127.0.0.1", int(OS.get_environment("SOP_PORTA")) if OS.get_environment("SOP_PORTA") != "" else 24565), "CONVIDADO(real): join_room")
	var cena_certa := false
	for i in 3600:
		await physics_frame
		if current_scene != null and current_scene.is_in_group("modo_historia_convidado"):
			cena_certa = true
			break
	ok(cena_certa, "CONVIDADO(real): abriu a cena do convidado")
	var esp: EspelhoDeEntidades = current_scene.get_node_or_null("EspelhoDeEntidades")
	var conhecidos := []
	for i in 40000:                                               # espera a cena do convidado terminar de montar TODAS as ilhas (minutos)
		await physics_frame
		if current_scene != null and current_scene.get("pronto") == true:
			break
	print("CONVIDADO(real): cena pronta (ilhas montadas)")
	var linha := []                                               # quantas entidades conhecidas a cada 5 s (até 90 s): sob perda de pacotes o retrato completo (a cada 5 s) pode levar vários ciclos
	for i in 5400:
		await physics_frame
		if i % 300 == 299:
			linha.append(esp._alvos.size())
			if esp._alvos.size() >= 200:
				break
	print("CONVIDADO(real): entidades conhecidas a cada 5 s: ", linha)
	ok(esp._alvos.size() >= 200, "CONVIDADO(real): depois de esperar vários retratos o convidado conhece quase todas as entidades (%d, esperado >= 200)" % esp._alvos.size())
	conhecidos = esp.alvos_conhecidos() if esp != null else []
	var raiz_g: Node3D = current_scene.raiz_do_mapa
	print("DIAG convidado: chaves recebidas do servidor=%d, filhos da raiz do mapa=%d, MP_bandidos_norte_3 existe=%s" % [esp._alvos.size(), raiz_g.get_child_count(), str(raiz_g.get_node_or_null("MP_bandidos_norte_3") != null)])
	var amostra := []
	for k in esp._alvos.keys():
		amostra.append(k)
		if amostra.size() >= 6:
			break
	print("DIAG convidado: primeiras chaves=%s" % str(amostra))
	var existem := 0
	for k in esp._alvos.keys():
		if raiz_g.get_node_or_null(NodePath(String(k))) != null:
			existem += 1
	print("DIAG convidado: das %d chaves, %d têm nó correspondente aqui e %d ganharam um marcador visual" % [esp._alvos.size(), existem, esp.quantos_marcadores()])
	ok(existem + esp.quantos_marcadores() >= esp._alvos.size(), "CONVIDADO(real): TODAS as entidades do servidor têm representação (nó da peça ou marcador): %d + %d de %d" % [existem, esp.quantos_marcadores(), esp._alvos.size()])
	var de_tempo_de_jogo := 0
	for k in esp._alvos.keys():
		if String(k).begins_with("~"):
			de_tempo_de_jogo += 1
	var bichos := 0
	for m in esp._marcadores.values():
		if is_instance_valid(m) and m.get_class() != "Node3D" and m.has_method("montar"):
			bichos += 1
	print("DIAG convidado: %d marcadores são BICHOS de verdade (modelo da biblioteca), o resto cápsulas" % bichos)
	ok(bichos > 0, "CONVIDADO(real): ao menos um animal aparece com o modelo de verdade, não como cápsula (%d)" % bichos)
	print("DIAG convidado: %d das %d entidades são criaturas de tempo de jogo (fora da raiz do mapa)" % [de_tempo_de_jogo, esp._alvos.size()])
	print("DIAG convidado: nomes dos 8 primeiros filhos da raiz: %s" % str(raiz_g.get_children().slice(0, 8).map(func(n): return String(n.name))))
	print("CONVIDADO(real): conhece %d entidades do servidor" % conhecidos.size())
	ok(conhecidos.size() > 0, "CONVIDADO(real): os nós de mesmo nome existem aqui (as peças do mapa foram montadas): %d" % conhecidos.size())
	var ini := {}
	for no in conhecidos:
		ini[no] = no.global_position
	var maior := 0.0
	for i in 7000:
		await physics_frame
		conhecidos = esp.alvos_conhecidos() if esp != null else []
		for no in conhecidos:
			if not ini.has(no):
				ini[no] = no.global_position
		for no in conhecidos:
			if is_instance_valid(no) and ini.has(no):
				maior = maxf(maior, no.global_position.distance_to(ini[no]))
		if maior >= 3.0:
			break
	ok(maior >= 3.0, "CONVIDADO(real): viu um inimigo REAL do servidor se mover (%.1f m)" % maior)
	print("net_historia_real_client_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
