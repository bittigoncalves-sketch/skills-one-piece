extends SceneTree
## Registra no catálogo da loja as construções próprias de Alabasta (10/12/2026, folhas S1–S2 do Codex):
## `tools/blender/construcoes_alabasta.py` → `mapas/modelos/alb_*.glb`. Idempotente. Mesmo formato de `registrar_construcoes_dawn.gd`.
##   "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/registrar_construcoes_alabasta.gd
const MODELOS := {
	"alb_casa_a": "Casa de adobe com cúpula (voxel)",
	"alb_casa_b": "Casa de adobe com torre (voxel)",
	"alb_casa_c": "Casa de adobe redonda (voxel)",
	"alb_cassino": "Cassino Rain Dinner (voxel)",
	"alb_tumba": "Tumba de arenito (voxel)",
	"alb_mercado": "Mercado de toldos (voxel)",
	"alb_oasis": "Oásis com tendas (voxel)",
	"alb_muralha": "Muralha de adobe (voxel)",
	"alb_palacio": "Palácio de Alubarna (voxel)",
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
