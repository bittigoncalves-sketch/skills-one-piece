extends SceneTree
## NAVIO DA ALVIDA 2× (relatório de teste 09/12/2026: "o navio da Alvida está muito pequeno para um PvP, deve ser pelo menos o dobro"). Grava no CATÁLOGO o tamanho padrão
## (2× o do arquivo: 40,5 × 82,7 × 93,3 m) e o comprimento da ficha do navio, para o gerador de ilhas e a loja já nascerem no tamanho novo. As PEÇAS do mapa baseplate.json
## (navio + 3 tripulantes, escalados em torno da linha d'água −0,65) foram ajustadas à parte. Reexecutar é idempotente (sempre parte do tamanho do ARQUIVO).
##   godot --headless --path . --script tools/mapa_ilha/dobrar_navio_alvida.gd
const FATOR := 2.0
const ID := "mpe_ship_alvida"

func _initialize() -> void:
	var bib := BibliotecaDeModelos.padrao()
	if not bib.tem(ID):
		push_error("sem %s no catálogo" % ID)
		quit(1)
		return
	var t: Vector3 = bib.info(ID)["tamanho"]
	var erro := int(bib.definir_tamanho_padrao(ID, t * FATOR))
	var ficha: Dictionary = (bib.info(ID).get("navio", {}) as Dictionary).duplicate()
	ficha["comprimento"] = snappedf(maxf(t.x, maxf(t.y, t.z)) * FATOR, 0.1)
	erro += int(bib.definir_ficha_de_navio(ID, ficha) != OK)
	print("NAVIO_ALVIDA tamanho_padrao=%s comprimento=%s erros=%d" % [str(bib.tamanho_padrao(ID)), str(ficha["comprimento"]), erro])
	quit(erro)
