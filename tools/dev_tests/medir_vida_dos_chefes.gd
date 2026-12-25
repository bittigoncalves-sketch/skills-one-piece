extends SceneTree
## Vida final de cada chefe de arco e golpes para matar (23/12/2026, dono: "alguns têm muita vida e demoram para matar").
## Lê as constantes dos arcos; dano de referência = clique e técnica do jogador no nível do topo da ilha. Só conta, não monta o mapa.
func _init() -> void:
	_rodar.call_deferred()
func _rodar() -> void:
	await process_frame
	var Ilhas: GDScript = load("res://src/historia/ilhas/ilhas.gd")
	var D: GDScript = load("res://src/historia/east_blue/dados_east_blue.gd")
	for id: String in Ilhas.TABELA:
		print("ILHA %s %s" % [id, Ilhas.niveis(id)])
	for m in ["pirate_pirate5", "gin", "krieg", "helmeppo", "morgan", "dorry", "mr_1", "pirate_pirate2", "mr_5", "bellamy_grand_line", "pirate_pirate4", "cabaji", "buggy", "bon_clay", "crocodile", "alvida_2", "tashigi", "smoker", "sham", "buchi", "kuro", "jango", "hatchan", "chu", "kuroobi", "arlong", "alvida", "higuma"]:
		var f: Dictionary = D.ficha_do_modelo("mp_" + m)
		print("FICHA %s vida=%s dano=%s chefe=%s" % [m, f.get("vida"), f.get("dano_corpo"), f.get("chefe")])
	quit(0)
