extends SceneTree
## O cavalo da vila (peça do mapa que concedia um pet inicial) foi RETIRADO em 27/11/2026, a pedido do dono (`FaunaRemovida`): a peça some do mapa e
## ninguém recebe o pet. (Antes este teste provava a concessão do cavalo guardado e a invocação; o fluxo de pets/montaria em si segue em
## `test_pets_comportamento` e `test_nado_montaria`.)
const Companhia := preload("res://src/historia/pets/companhia.gd")
var falhas := 0


func _initialize() -> void:
	_executar.call_deferred()


func verificar(condicao: bool, mensagem: String) -> void:
	print(("PASS " if condicao else "FAIL ") + mensagem)
	if not condicao:
		falhas += 1


func _executar() -> void:
	var bib := BibliotecaDeModelos.padrao()
	var mapa: Dictionary = MapaArquivo.carregar("res://tools/dev_tests/fixtures/mapa_baseplate.json")["mapa"]
	var p := {"id": Companhia.CAVALO_DA_VILA, "tipo": "modelo", "modelo": "cavalo_da_vila_leve",
		"posicao": Vector3(12, 1.2, 0), "rotacao_graus": Vector3.ZERO,
		"tamanho": bib.tamanho_padrao("cavalo_da_vila_leve"), "cor": Color.WHITE,
		"material": "liso", "grade_celula": 4.0, "colisao": true}
	mapa["pecas"].append(p)
	var mundo := Node3D.new()
	root.add_child(mundo)
	var raiz := MapaMontador.montar(mundo, mapa)
	verificar(raiz.get_node_or_null(NodePath(Companhia.CAVALO_DA_VILA)) != null, "a peça do cavalo existe no mapa montado")
	var dono := Node3D.new()
	mundo.add_child(dono)
	var progresso := ProgressaoDoPersonagem.new()
	var companhia := Companhia.new()
	companhia.progressao = progresso
	companhia.alvo_de = func(): return dono
	mundo.add_child(companhia)
	var iniciais := progresso.pets.size()
	companhia.ligar_no_mapa(raiz, mapa, bib)
	await physics_frame
	verificar(raiz.get_node_or_null(NodePath(Companhia.CAVALO_DA_VILA)) == null or raiz.get_node(NodePath(Companhia.CAVALO_DA_VILA)).is_queued_for_deletion(), "a peça do cavalo some do mapa")
	verificar(progresso.pets.size() == iniciais, "ninguém recebe o cavalo (pets: %d → %d)" % [iniciais, progresso.pets.size()])
	verificar(companhia.quantos_fora() == 0, "nenhum cavalo vivo no mundo")
	print("CAVALO_GUARDADO_RESULTADO falhas=%d" % falhas)
	quit(1 if falhas > 0 else 0)
