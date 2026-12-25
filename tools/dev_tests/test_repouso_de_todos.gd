extends "res://tools/dev_tests/test_articulacoes.gd"
## APARÊNCIA PROTEGIDA (regra do dono, 22/12/2026): TODO modelo de criatura parado tem de ficar idêntico com e sem as juntas.
## `test_articulacoes` prova isso numa amostra a cada mudança; este percorre os 142 (rodar quando `articulacoes.gd` ou um modelo mudar).

func _init() -> void:
	await process_frame          # fora da árvore, `global_transform` devolve identidade e um erro por triângulo
	var ids: Array[String] = []
	for f in DirAccess.get_files_at("res://mapas/modelos"):
		var id := f.trim_suffix(".import").trim_suffix(".glb")
		if f.contains(".glb") and not ids.has(id) and (id.begins_with("pi_") or id.begins_with("sop_alvida") or id.begins_with("dawn_animal_") or id.begins_with("fauna_")):
			ids.append(id)
	ids.erase("dawn_animal_serpente")            # sem membros: não recebe juntas (docs/ARTICULACOES.md)
	ids.erase("pi_richie_ref")                   # já nasce com canela e pata próprias, o jogo não cria juntas nele: joelhos em test_modelo_do_richie
	for id in ids:
		_repouso_identico("res://mapas/modelos/%s.glb" % id)
	print("MODELOS PERCORRIDOS: %d, falhas=%d" % [ids.size(), falhas])
	quit(1 if falhas > 0 else 0)
