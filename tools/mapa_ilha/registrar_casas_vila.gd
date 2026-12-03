extends SceneTree
## Registra no catálogo da loja os GLBs das casas voxel com interior da Ilha Inicial (`tools/blender/casas_vila.py` → `mapas/modelos/vila_*.glb`).
## Idempotente. Só executar explicitamente:
##   "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/registrar_casas_vila.gd
const MODELOS := {
	"vila_casa_pequena": ["Casa pequena (voxel)", "construao"], "vila_casa_media": ["Casa média (voxel)", "construao"],
	"vila_casa_sobrado": ["Sobrado (voxel)", "construao"], "vila_estalagem": ["Estalagem (voxel)", "construao"],
	"vila_ferraria": ["Ferraria (voxel)", "construao"], "vila_poco": ["Poço (voxel)", "construao"],
	"vila_poste": ["Poste de luz (voxel)", "construao"], "vila_cerca": ["Cerca de 4 m (voxel)", "construao"],
	"vila_placa": ["Placa de rua (voxel)", "construao"], "vila_barraca": ["Barraca de feira (voxel)", "construao"], "vila_banca_armeiro": ["Banca do armeiro (voxel)", "construao"],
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
		var erro := bib.adicionar({"id": id, "nome": MODELOS[id][0], "centro": caixa.get_center(), "tamanho": caixa.size, "tamanho_padrao": caixa.size,
			"triangulos": (medida["faces"] as PackedVector3Array).size() / 3, "sha256": FileAccess.get_sha256(caminho), "categorias": [MODELOS[id][1]]})
		print("  %s  %s  centro %s  colisao_propria=%d  (%s)" % [id, str(caixa.size), str(caixa.get_center()), (medida["faces_colisao"] as PackedVector3Array).size() / 3, error_string(erro)])
		falhou = falhou or erro != OK
	quit(1 if falhou else 0)
