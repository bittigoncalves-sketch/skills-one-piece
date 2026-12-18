extends SceneTree
## Registra no catálogo da loja as construções próprias de Orange Town (10/12/2026, folhas O1–O4 do Codex):
## `tools/blender/construcoes_orange_town.py` → `mapas/modelos/ot_*.glb`. Idempotente. Mesmo formato de `registrar_construcoes_dawn.gd`.
##   "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/registrar_construcoes_orange_town.gd
const MODELOS := {
	"ot_circo_buggy": "Circo do Buggy (voxel)",
	"ot_canhao_buggy": "Canhão da Buggy Ball (voxel)",
	"ot_loja_chouchou": "Loja de ração do Chouchou (voxel)",
	"ot_casa_toldo": "Casa com venda de Orange Town (voxel)",
	"ot_casa_sobrado": "Sobrado de Orange Town (voxel)",
	"ot_casa_enxaimel": "Casa de enxaimel de Orange Town (voxel)",
	"ot_ruina_toldo": "Casa com venda bombardeada (voxel)",
	"ot_ruina_sobrado": "Sobrado bombardeado (voxel)",
	"ot_ruina_enxaimel": "Casa de enxaimel bombardeada (voxel)",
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
