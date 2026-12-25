extends SceneTree
## Registra no catálogo da loja as construções próprias de Shells Town (04/12/2026, a partir das folhas do Codex):
## `tools/blender/construcoes_shells_town.py` → `mapas/modelos/st_*.glb`. Idempotente. Mesmo formato de `registrar_construcoes_dawn.gd`.
##   "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/registrar_construcoes_shells_town.gd
const MODELOS := {
	"st_estatua_morgan": "Estátua do Capitão Morgan (voxel)",
	"st_cruz_execucao": "Cruz de execução da 153ª (voxel)",
	"st_restaurante": "Restaurante da mãe da Rika (voxel)",
	"st_quartel_153": "Quartel da 153ª da Marinha (voxel)",
	"st_bar": "Bar de Shells Town (voxel)",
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
