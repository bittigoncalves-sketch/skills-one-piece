extends SceneTree
# Pedido de 19/12/2026: frutas a 1 moeda com as novas no topo e sem presente no login; bússola do vendedor de barcos; missões sem a cadeia
# entre NPCs; treino sem limite de nível; mesa de trabalho do Codex à venda.
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")

var total := 0
var falhas := 0


func _init() -> void:
	rodar.call_deferred()


func ok(sim: bool, mensagem: String) -> void:
	total += 1
	if not sim:
		falhas += 1
	print(("OK " if sim else "FALHA ") + mensagem)


func rodar() -> void:
	await process_frame
	_frutas()
	_bussola()
	_missoes_e_treino()
	_mesa()
	print("PEDIDO 19/12: %d/%d" % [total - falhas, total])
	quit(1 if falhas else 0)


func _frutas() -> void:
	var p := ProgressaoDoPersonagem.new()
	var linhas := (load("res://src/historia/npcs/loja_de_frutas.gd").new() as LojaDeNpc).linhas(p, null)
	ok(linhas.all(func(l: Dictionary) -> bool: return int(l.preco) == 1), "todas as %d frutas a 1 moeda" % linhas.size())
	var topo: Array = linhas.slice(0, PerfilDeFrutas.FRUTAS_NOVAS.size()).map(func(l: Dictionary) -> String: return str(l.id))
	ok(topo == Array(PerfilDeFrutas.FRUTAS_NOVAS), "as novas no topo: %s" % str(topo))

	var modo: GDScript = load("res://src/historia/ModoHistoria.gd")
	p.dar_fruta_de_teste("mera_mera", 3)          # o que o login dava
	p.dar_fruta_de_teste("gomu_gomu", 2)          # comprada, fora da lista do login
	ok(modo.retirar_frutas_dadas(p) and p.quantas_akuma("mera_mera") == 0, "sai o que o login deu")
	ok(p.quantas_akuma("gomu_gomu") == 2, "o resto fica")
	p.receber_fruta("mera_mera")
	ok(not modo.retirar_frutas_dadas(p) and p.quantas_akuma("mera_mera") == 1, "a limpeza roda uma vez só")


func _bussola() -> void:
	var loja: LojaDeNpc = load("res://src/historia/npcs/loja_de_barcos.gd").new()
	var p := ProgressaoDoPersonagem.new()
	p.ilha = Ilhas.INICIAL
	p.ouro = 2
	var primeira: Dictionary = loja.linhas(p, null)[0]
	ok(primeira.nome == "Bússola para %s" % Ilhas.nome(Ilhas.MACACOS), "1ª ilha vende a bússola da 2ª")
	loja.executar(p, null, "bussola", primeira.id)
	ok(p.ouro == 1 and p.dados_de("bussola").get("destino") == Ilhas.MACACOS, "compra cobra 1 e marca o destino")
	loja.executar(p, null, "bussola", primeira.id)
	ok(p.ouro == 1, "não cobra duas vezes a mesma")

	var hud: Control = load("res://src/ui/bussola_hud.gd").new()
	hud.progressao = p
	hud.caixas = {Ilhas.MACACOS: Rect2(0, 0, 10, 10)}
	root.add_child(hud)
	ok(hud.destino_ativo()[0] == Ilhas.MACACOS, "a agulha aponta o destino comprado")
	ok(hud.get("_agulha") != null, "a bússola usa o modelo 3D com agulha")
	p.visitar(Ilhas.MACACOS)
	ok(p.dados_de("bussola").is_empty(), "chegando, a bússola comprada se cumpre")
	hud.free()

	p.ilha = Ilhas.JORNADA[-1]
	ok(loja.linhas(p, null).all(func(l: Dictionary) -> bool: return l.id != "bussola_da_rota"), "a última ilha não vende bússola")


func _missoes_e_treino() -> void:
	var p := ProgressaoDoPersonagem.new()
	ok(p.aceitar_missao("recado_do_prefeito"), "missão de outro NPC sem a anterior")
	ok(p.aceitar_missao("os_piratas_do_ruivo"), "missão do fim da cadeia da Dawn, de NPC sem anterior própria")
	p.nivel = 50
	ok(RegrasDoTreino.motivo_para_nao_treinar(p) == "", "treino liberado no nível 50")


func _mesa() -> void:
	var loja := LojaDoMestreFerreiro.new()
	var p := ProgressaoDoPersonagem.new()
	p.ouro = 1
	loja.executar(p, null, "comprar", "oficio:bancada")
	ok(p.inventario.contar("oficio:bancada") == 1 and p.ouro == 0, "o ferreiro vende a mesa")
	var mesa := ObjetoColocado.criar("bancada", Vector3.ZERO, 0.0)
	root.add_child(mesa)
	var caixa := AABB()
	var primeira := true
	for m: MeshInstance3D in mesa.find_children("*", "MeshInstance3D", true, false):
		var a := m.global_transform * m.get_aabb()
		caixa = a if primeira else caixa.merge(a)
		primeira = false
	print("   modelo da mesa: ", caixa)
	ok(mesa.find_child("Tampo*", true, false) != null, "usa o modelo do Codex")
	ok(absf(caixa.position.y) < 0.03 and absf(caixa.size.x - mesa.tamanho.x) < 0.1 and absf(caixa.size.z - mesa.tamanho.z) < 0.1, "pés no chão e colisão do tamanho da mesa")
	mesa.free()
