extends SceneTree
## Registra a fauna voxel da 1ª e da 2ª ilha (`mapas/modelos/fauna_*.glb`, feita por `tools/blender/animais_ilhas.py` a partir do lote H do
## Codex) no catálogo, com a FICHA de jogo (04/12/2026, docs/FAUNA_ILHAS_1_E_2_PLANO.md fase H3). Idempotente. Só executar explicitamente:
##   "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/registrar_fauna_ilhas.gd
## Números = os dos modelos low poly que cada um substitui (`aplicar_fichas_de_animais.gd`), para a troca (H4) não mudar o equilíbrio;
## espécies sem antecessor (papagaio, macaco-alfa) são ponto de partida. Chefes ficam MAIORES que o modelo ("escala"), como os de antes.
const MANIFESTO := "res://art_src/blender/fauna_ilhas/manifesto.json"
const FICHAS := {
	"macaco": {"nome": "Macaco", "comp": "territorial", "corpo": "quadrupede", "vida": 60.0, "dano": 2.0, "alerta": 6.0, "corrida": 6.0,
		"domavel": true},
	"macaco_alfa": {"nome": "Macaco-alfa", "comp": "territorial", "corpo": "quadrupede", "vida": 320.0, "dano": 6.0, "alerta": 12.0,
		"corrida": 6.5, "alcance": 2.0, "recarga": 1.6},
	"gorila_montanhas": {"nome": "Gorila-das-montanhas", "comp": "predador", "corpo": "quadrupede", "vida": 900.0, "dano": 7.0, "alerta": 18.0,
		"corrida": 5.5, "boss": true, "escala": 1.45},
	"raposa": {"nome": "Raposa", "comp": "presa", "corpo": "quadrupede", "vida": 30.0, "corrida": 7.5, "alerta": 10.0},
	"alce": {"nome": "Alce", "comp": "presa", "corpo": "quadrupede", "vida": 60.0, "corrida": 8.5, "alerta": 14.0, "domavel": true},
	"bufalo": {"nome": "Búfalo", "comp": "territorial", "corpo": "quadrupede", "vida": 200.0, "dano": 4.0, "alerta": 7.0, "domavel": true},
	"bisao": {"nome": "Bisão", "comp": "territorial", "corpo": "quadrupede", "vida": 200.0, "dano": 4.0, "alerta": 7.0, "domavel": true},
	"lagarto": {"nome": "Lagarto", "comp": "presa", "corpo": "rastejante", "vida": 8.0, "corrida": 5.0, "alerta": 5.0},
	"aguia": {"nome": "Águia", "comp": "predador", "corpo": "voador", "vida": 70.0, "dano": 3.0, "alerta": 16.0, "passeio": 5.0, "corrida": 11.0,
		"altura_voo": 14.0},
	"harpia": {"nome": "Harpia", "comp": "predador", "corpo": "voador", "vida": 700.0, "dano": 6.0, "alerta": 22.0, "corrida": 12.0,
		"passeio": 6.0, "altura_voo": 12.0, "boss": true, "escala": 2.8},
	"papagaio": {"nome": "Papagaio", "comp": "presa", "corpo": "voador", "vida": 8.0, "alerta": 8.0, "altura_voo": 6.0},
	"pelicano": {"nome": "Pelicano", "comp": "domestico", "corpo": "ave_chao", "vida": 40.0},
}


func _initialize() -> void:
	_executar.call_deferred()


func _executar() -> void:
	var manifesto: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MANIFESTO)) if FileAccess.file_exists(MANIFESTO) else {}
	var bib := BibliotecaDeModelos.padrao()
	var falhas := 0
	for esp: String in FICHAS:
		var id := "fauna_" + esp
		var caminho := "res://mapas/modelos/%s.glb" % id
		var cena := BibliotecaDeModelos.carregar_glb(caminho)
		if cena == null:
			push_error("GLB ausente: " + caminho)
			falhas += 1
			continue
		var medida := BibliotecaDeModelos.medir(cena)
		var caixa: AABB = medida["aabb"]
		cena.free()
		var f: Dictionary = FICHAS[esp]
		var extra := {"nome": str(f["nome"])}
		for k in ["vida", "passeio", "corrida", "dano", "alerta", "alcance", "recarga", "altura_voo", "domavel", "boss"]:
			if f.has(k):
				extra[k] = f[k]
		var impacto: Variant = ((manifesto.get(esp, {}) as Dictionary).get("clipes", {}) as Dictionary).get("attack", {}).get("impacto")
		if impacto != null:
			extra["golpe_em"] = float(impacto)
		var ficha := FichaDeAnimal.nova(str(f["comp"]), str(f["corpo"]), extra)
		var padrao: Vector3 = caixa.size * float(f.get("escala", 1.0))
		if bib.tem(id):
			bib.remover(id)
		var erro := bib.adicionar({"id": id, "nome": str(f["nome"]), "centro": caixa.get_center(), "tamanho": caixa.size, "tamanho_padrao": padrao,
			"triangulos": (medida["faces"] as PackedVector3Array).size() / 3, "sha256": FileAccess.get_sha256(caminho),
			"categorias": ["animais"] + (["inimigos"] if str(f["comp"]) in ["predador", "territorial"] else []), "animal": ficha})
		print("FAUNA %-24s %-11s tamanho %s  xp %s  golpe_em %s  (%s)" % [id, ficha["comportamento"], str(padrao.snappedf(0.01)),
			str(ficha["xp"]), str(ficha.get("golpe_em")), error_string(erro)])
		if erro != OK:
			falhas += 1
	print("REGISTRO_FAUNA falhas=%d" % falhas)
	quit(1 if falhas > 0 else 0)
