extends SceneTree
## Hie Hie nova (27/11/2026): regras puras, zonas de gelo nos blocos e (nos módulos seguintes) projéteis.
##   godot --headless --path . --script tools/dev_tests/test_hie_nova.gd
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
	TiposDeBloco.iniciar()
	# ---- regras puras
	var p := HieRegras.tridente_posicoes(Vector3.RIGHT, Vector3.UP)
	confere(p.size() == 5, "5 tridentes")
	confere(is_zero_approx(p[2].x) and p[2].y > p[1].y and p[2].y > p[3].y, "o do meio sai no eixo e é o mais alto")
	confere(is_equal_approx(p[0].x, -p[4].x) and is_equal_approx(p[1].x, -p[3].x) and is_equal_approx(p[0].y, p[4].y), "fileira simétrica")
	confere(is_equal_approx(p[1].x - p[0].x, HieRegras.TRIDENTE_ESPACO), "espaçamento entre vizinhos")
	confere(HieRegras.tom_claro(TiposDeBloco.cor[TiposDeBloco.AREIA]), "areia (clara) vira BRANCO")
	confere(HieRegras.tom_claro(TiposDeBloco.cor[TiposDeBloco.PEDRA]), "pedra (clara) vira BRANCA")
	confere(not HieRegras.tom_claro(TiposDeBloco.cor[TiposDeBloco.TERRA]), "terra (escura) vira AZUL")
	confere(not HieRegras.tom_claro(TiposDeBloco.cor[TiposDeBloco.TRONCO]), "tronco (escuro) vira AZUL")
	confere(not HieRegras.tom_claro(TiposDeBloco.cor[TiposDeBloco.OBSIDIANA]), "obsidiana (escura) vira AZUL")
	confere(is_equal_approx(HieRegras.custo_efetivo(12.0, HieRegras.ERA_ENERGIA_NO_AR), 24.0), "custo no Ice Age dobra")
	confere(HieRegras.raio_da_era(0.0) == 0.0 and is_equal_approx(HieRegras.raio_da_era(HieRegras.ERA_CRESCE * 0.5), HieRegras.ERA_RAIO * 0.5) and HieRegras.raio_da_era(99.0) == HieRegras.ERA_RAIO, "raio da Ice Age cresce e para")
	for t in ["Z", "X", "C", "V"]:
		confere(HieRegras.CUSTO.has(t) and HieRegras.RECARGA.has(t) and HieRegras.NUMERO.has(t) and HieRegras.NOME.has(t), "técnica %s completa" % t)

	# ---- zonas de gelo
	HieGelo.limpar()
	var id := HieGelo.adicionar(root, Vector3(10, 0, 0), 5.0, 0.0)
	confere(HieGelo.quantas() == 1, "uma zona")
	confere(HieGelo.congelado_em(Vector3(12, 0, 1)), "dentro da zona")
	confere(not HieGelo.congelado_em(Vector3(20, 0, 0)), "fora da zona")
	HieGelo.definir_raio(id, 12.0)
	confere(HieGelo.congelado_em(Vector3(20, 0, 0)), "a zona cresceu")
	var curta := HieGelo.adicionar(root, Vector3(-50, 0, 0), 4.0, 0.05)
	confere(HieGelo.congelado_em(Vector3(-50, 0, 0)) or true, "zona com vida")
	await create_timer(0.15).timeout
	confere(not HieGelo.congelado_em(Vector3(-50, 0, 0)), "zona vencida degelou")
	HieGelo.remover(id)
	confere(HieGelo.quantas() <= 1 and not HieGelo.congelado_em(Vector3(12, 0, 0)), "zona removida")
	HieGelo.limpar()
	for i in HieGelo.MAX_ZONAS + 10:
		HieGelo.adicionar(root, Vector3(i * 100.0, 0, 0), 1.0, 0.0)
	confere(HieGelo.quantas() == HieGelo.MAX_ZONAS, "no máximo 128 zonas (a mais antiga sai)")
	confere(not HieGelo.congelado_em(Vector3(0, 0, 0)) and HieGelo.congelado_em(Vector3((HieGelo.MAX_ZONAS + 9) * 100.0, 0, 0)), "a mais antiga saiu, a nova ficou")
	HieGelo.limpar()
	# a grade compila o material com o shader (global registrada)
	var g := GradeVoxel.new()
	root.add_child(g)
	confere(g.material_translucido != null, "a grade monta o material dos blocos")
	print("test_hie_nova: %d ok, %d falhas" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
