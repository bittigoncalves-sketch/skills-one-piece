extends SceneTree
## Registra no catálogo da loja as construções próprias de Loguetown (10/12/2026, folhas S1–S2 do Codex):
## `tools/blender/construcoes_loguetown.py` → `mapas/modelos/lg_*.glb`. Idempotente. Mesmo formato de `registrar_construcoes_dawn.gd`.
##   "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/registrar_construcoes_loguetown.gd
const MODELOS := {
	"lg_casa_azul": "Sobrado de telhado azul (voxel)",
	"lg_casa_vermelha": "Casa de telhado vermelho (voxel)",
	"lg_casa_verde": "Sobrado de telhado verde (voxel)",
	"lg_loja_espadas": "Loja de espadas do Ipponmatsu (voxel)",
	"lg_bar_roger": "Bar Gold Roger (voxel)",
	"lg_cadafalso": "Cadafalso do Rei dos Piratas (voxel)",
	"lg_fonte": "Fonte da praça (voxel)",
	"lg_poste": "Poste de lampião (voxel)",
	"lg_corrente": "Cerca de corrente, 6 m (voxel)",
	"lg_arco": "Portal de Loguetown (voxel)",
	"lg_qg_marinha": "Base da Marinha de Loguetown (voxel)",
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
