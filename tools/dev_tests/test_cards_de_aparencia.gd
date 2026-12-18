extends SceneTree
## Cards de roupas/partes do corpo (16/12/2026). Sem renderizador (--headless) nenhuma FOTO sai: testa a estrutura, o enquadramento e a regra "cinza o que é do corpo base".
var ok := 0
var falhas := 0
func _init() -> void:
	rodar.call_deferred()
func confere(c: bool, m: String) -> void:
	if c: ok += 1
	else:
		falhas += 1
		print("FALHOU: ", m)
func rodar() -> void:
	confere(CardsDeAparencia.regiao_de("cabelo") == "cabeca" and CardsDeAparencia.regiao_de("sapatos") == "pes" and CardsDeAparencia.regiao_de("roupa") == "corpo", "regiões de enquadramento")
	# regra do cinza: camisa trocada pinta o resto de cinza e deixa a peça colorida
	var C := preload("res://src/player/corpo_historia.gd")
	var A := preload("res://src/player/aparencia_historia.gd")
	var neutra := A.normalizar({})
	var base: Node3D = C.construir("masculino", "medio", neutra)["node"]
	root.add_child(base)
	var assin := CardsDeAparencia.assinaturas_do(base)
	confere(assin.size() > 5, "o corpo base tem várias malhas (%d)" % assin.size())
	var base2: Node3D = C.construir("masculino", "medio", neutra)["node"]
	root.add_child(base2)
	confere(CardsDeAparencia.pintar_de_cinza(base2, assin) == 0, "corpo igual ao base fica TODO cinza")
	var com_roupa := neutra.duplicate()
	com_roupa["roupa"] = "casaco"
	var m: Node3D = C.construir("masculino", "medio", com_roupa)["node"]
	root.add_child(m)
	var n := CardsDeAparencia.pintar_de_cinza(m, assin, "roupa")
	confere(n > 0, "a roupa trocada fica colorida (%d malhas)" % n)
	var cabeca := neutra.duplicate()
	cabeca["acc_cabeca"] = "coroa"
	var c: Node3D = C.construir("masculino", "medio", cabeca)["node"]
	root.add_child(c)
	var n2 := CardsDeAparencia.pintar_de_cinza(c, assin, "acc_cabeca")
	confere(n2 > 0, "o acessório novo fica colorido (%d malhas)" % n2)
	# tela de personalização: cards existem e escolher pelo card muda a aparência
	var tela: Node = preload("res://src/ui/escolha_corpo_historia.gd").new()
	root.add_child(tela)
	await process_frame
	var grade: Node = tela.find_child("Cards_roupa", true, false)
	confere(grade != null and grade.get_child_count() == A.OPCOES["roupa"].size(), "grade de cards da roupa tem um card por opção")
	var card := tela.find_child("Card_camisa", true, false) as Button
	confere(card != null, "card da camisa existe")
	if card != null:
		card.pressed.emit()
		confere(tela.aparencia["roupa"] == "camisa", "clicar no card escolhe a roupa")
	confere(tela.find_child("Card_original", true, false) != null, "cada categoria tem o card Original (tirar a peça)")
	print("CARDS ok=%d falhas=%d" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
