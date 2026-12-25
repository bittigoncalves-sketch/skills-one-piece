extends SceneTree
## Registra no catálogo da loja as construções próprias da Vila Foosha (Dawn Island, 03/12/2026):
## `tools/blender/construcoes_dawn.py` → `mapas/modelos/dawn_*.glb`. Idempotente. Mesmo formato de `registrar_casas_vila.gd`.
##   "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/registrar_construcoes_dawn.gd
const MODELOS := {
	"dawn_moinho": "Moinho da Foosha (voxel)", "dawn_partys_bar": "Partys Bar (voxel)",
	"dawn_casa_prefeito": "Casa do prefeito (voxel)", "dawn_banca_gyoru": "Banca de peixe do Gyoru (voxel)",
	"dawn_casa_dadan": "Esconderijo da Dadan (voxel)", "dawn_casa_arvore": "Casa na árvore dos irmãos (voxel)",
	"dawn_amarra_cavalo": "Amarradouro do cavalo (voxel)",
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
