extends SceneTree
## REGISTRA a vegetação voxel da Dawn na loja de modelos (04/12/2026, docs/DAWN_VEGETACAO_PLANO.md fase V4).
## Depois de `blender -b --python tools/blender/plantas_dawn.py` e `godot --headless --import`:
##   godot --headless --path . --script tools/mapa_ilha/registrar_plantas_dawn.gd
##
## Cada `dawn_planta_<id>.glb` entra com o tamanho medido, a colisão própria (malha "Colisao" do .glb, quando há) e:
##   · categoria `arvores` nas árvores DERRUBÁVEIS (o machado da `ColetaDeMadeira` as reconhece por ela) — a Árvore Anciã fica de fora;
##   · `escalavel` nas que se sobem (a escalada do parkour lê a meta);
##   · `frutifera` na laranjeira (o pomar pendura `fruta_laranja` nos pontos `Fruta_*`).
const MANIFESTO := "res://art_src/blender/dawn_island/plantas/manifesto.json"
const NOMES := {
	"carvalho_grande": "Carvalho grande", "palmeira_coco": "Palmeira de coco", "laranjeira": "Laranjeira", "salgueiro": "Salgueiro",
	"pinheiro": "Pinheiro", "abeto": "Abeto", "arvore_seca": "Árvore seca", "arvore_caida": "Árvore caída", "arvore_anciao": "Árvore Anciã",
	"amoreira": "Amoreira", "arbusto_praia": "Arbusto de praia", "camomila": "Camomila", "cogumelo_marrom": "Cogumelo marrom",
	"cogumelo_vermelho": "Cogumelo vermelho", "cogumelo_lume": "Cogumelo-lume", "moita_trevo": "Moita de trevo", "erva_cura": "Erva-cura",
	"samambaia": "Samambaia", "junco": "Junco", "lirio_dagua": "Lírio-d'água", "colmeia": "Colmeia", "ninho_ovos": "Ninho com ovos",
	"fogueira_cozinha": "Fogueira de cozinhar",
}
const DERRUBAVEIS := ["carvalho_grande", "palmeira_coco", "laranjeira", "salgueiro", "pinheiro", "abeto", "arvore_seca"]
const FRUTAS := {"laranjeira": ["fruta_laranja"]}


func _initialize() -> void:
	_executar.call_deferred()


func _executar() -> void:
	var manifesto: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MANIFESTO)) if FileAccess.file_exists(MANIFESTO) else {}
	var bib := BibliotecaDeModelos.padrao()
	var falhas := 0
	for planta: String in NOMES:
		var id := "dawn_planta_" + planta
		var caminho := "res://mapas/modelos/%s.glb" % id
		var cena := BibliotecaDeModelos.carregar_glb(caminho)
		if cena == null:
			push_error("GLB ausente: " + caminho)
			falhas += 1
			continue
		var medida := BibliotecaDeModelos.medir(cena)
		cena.free()
		var caixa: AABB = medida["aabb"]
		var ficha: Dictionary = manifesto.get(planta, {})
		var entrada := {"id": id, "nome": str(NOMES[planta]), "centro": caixa.get_center(), "tamanho": caixa.size, "tamanho_padrao": caixa.size,
			"triangulos": (medida["faces"] as PackedVector3Array).size() / 3, "sha256": FileAccess.get_sha256(caminho),
			"categorias": ["plantas_dawn"] + (["arvores"] if planta in DERRUBAVEIS else [])}
		if bool(ficha.get("escalavel", false)):
			entrada["escalavel"] = true
		if FRUTAS.has(planta):
			entrada["frutifera"] = FRUTAS[planta]
		if bib.tem(id):
			bib.remover(id)
		var erro := bib.adicionar(entrada)
		var tri_col := (medida.get("faces_colisao", PackedVector3Array()) as PackedVector3Array).size() / 3
		if erro == OK and tri_col > 0:
			erro = bib.definir_triangulos_colisao(id, tri_col)
		if erro != OK:
			falhas += 1
		print("PLANTA %-28s tamanho %s  colisão %3d tri  escalável %s  (%s)" % [id, str(caixa.size.snappedf(0.01)), tri_col,
			str(bib.escalavel(id)), error_string(erro)])
	print("REGISTRO_PLANTAS falhas=%d" % falhas)
	quit(1 if falhas > 0 else 0)
