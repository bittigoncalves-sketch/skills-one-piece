extends SceneTree
## Registra na loja as peças próprias das ilhas de animais (24/12/2026): `tools/blender/ninho_gigante.py` `pecas_de_gelo.py` e `pecas_quentes.py`. Idempotente.
##   "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/registrar_construcoes_animais.gd
const MODELOS := {
	"ninho_gigante": "Ninho gigante (voxel)",
	"gelo_agulhas": "Agulhas de gelo (voxel)",
	"gelo_arco": "Arco de gelo (voxel)",
	"gelo_bloco": "Bloco de gelo (voxel)",
	"arvore_colossal": "Árvore colossal (voxel)",
	"tronco_oco": "Tronco oco (voxel)",
	"cacto_gigante": "Cacto gigante (voxel)",
	"rocha_do_deserto": "Rocha do deserto (voxel)",
}


func _initialize() -> void:
	_executar.call_deferred()


func _executar() -> void:
	var bib := BibliotecaDeModelos.padrao()
	var falhou := false
	for id: String in MODELOS:
		var caminho := "res://mapas/modelos/%s.glb" % id
		var cena := BibliotecaDeModelos.carregar_glb(caminho)
		if cena == null:
			push_error("GLB ausente ou inválido: " + caminho)
			falhou = true
			continue
		var medida := BibliotecaDeModelos.medir(cena)
		var caixa: AABB = medida["aabb"]
		cena.free()
		var erro := bib.adicionar({"id": id, "nome": MODELOS[id], "centro": caixa.get_center(), "tamanho": caixa.size, "tamanho_padrao": caixa.size,
			"triangulos": (medida["faces"] as PackedVector3Array).size() / 3, "sha256": FileAccess.get_sha256(caminho), "categorias": ["construao"]})
		print("  %s  %s  centro %s  colisao_propria=%d  (%s)" % [id, str(caixa.size), str(caixa.get_center()), (medida["faces_colisao"] as PackedVector3Array).size() / 3, error_string(erro)])
		falhou = falhou or erro != OK
	quit(1 if falhou else 0)
