extends SceneTree
## Registra os animais quadrados da Dawn Island (`mapas/modelos/dawn_animal_*.glb`, feitos por `tools/blender/animais_dawn.py`) no catálogo, com a
## FICHA de jogo de cada um. Idempotente (rodar de novo atualiza medidas e sha). Só executar explicitamente:
##   "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/registrar_animais_dawn.gd
## Decisões (dono, 03/12/2026): feras do Colubo HOSTIS; fazenda e vila MANSAS. Números = ponto de partida (a calibrar no playtest).
## O instante do golpe (`golpe_em`) vem do clipe `attack` do manifesto do Blender: o dano cai quando a cabeçada chega.
const MANIFESTO := "res://art_src/blender/dawn_island/animais/manifesto.json"
const FICHAS := {
	# Feras do Colubo — o Luffy cresceu apanhando delas.
	"urso": {"nome": "Urso do Colubo", "comp": "predador", "corpo": "quadrupede", "vida": 260.0, "passeio": 1.2, "corrida": 5.5, "dano": 10.0,
		"alerta": 14.0, "alcance": 2.2, "recarga": 1.8},
	"tigre": {"nome": "Tigre do Colubo", "comp": "predador", "corpo": "quadrupede", "vida": 200.0, "passeio": 1.5, "corrida": 7.5, "dano": 9.0,
		"alerta": 16.0, "alcance": 2.0, "recarga": 1.4},
	"javali": {"nome": "Javali", "comp": "territorial", "corpo": "quadrupede", "vida": 150.0, "passeio": 1.3, "corrida": 6.5, "dano": 7.0,
		"alerta": 7.0, "alcance": 1.6, "recarga": 1.5},
	"crocodilo": {"nome": "Crocodilo", "comp": "predador", "corpo": "quadrupede", "vida": 220.0, "passeio": 0.8, "corrida": 3.8, "dano": 11.0,
		"alerta": 9.0, "alcance": 2.6, "recarga": 2.0},
	# Fazenda da Foosha.
	"vaca": {"nome": "Vaca", "comp": "domestico", "corpo": "quadrupede", "vida": 60.0},
	"ovelha": {"nome": "Ovelha", "comp": "domestico", "corpo": "quadrupede", "vida": 40.0},
	"porco": {"nome": "Porco", "comp": "domestico", "corpo": "quadrupede", "vida": 45.0},
	"galinha": {"nome": "Galinha", "comp": "domestico", "corpo": "ave_chao", "vida": 15.0},
	# Bichos da vila.
	"cachorro": {"nome": "Cachorro", "comp": "domestico", "corpo": "quadrupede", "vida": 40.0, "domavel": true},
	"gato": {"nome": "Gato", "comp": "domestico", "corpo": "quadrupede", "vida": 25.0, "domavel": true},
	"gaivota": {"nome": "Gaivota", "comp": "presa", "corpo": "voador", "vida": 15.0, "altura_voo": 7.0},
	# Espécies novas (04/12/2026, docs/DAWN_FAUNA_E_EVENTOS_PLANO.md §2).
	"caranguejo": {"nome": "Caranguejo", "comp": "territorial", "corpo": "caranguejo", "vida": 30.0, "passeio": 0.7, "corrida": 2.6,
		"dano": 3.0, "alerta": 3.0, "alcance": 1.0, "recarga": 1.4},
	"cabra": {"nome": "Cabra", "comp": "domestico", "corpo": "quadrupede", "vida": 45.0},
	"coelho": {"nome": "Coelho", "comp": "presa", "corpo": "saltador", "vida": 12.0, "corrida": 7.0, "alerta": 8.0},
	"cervo": {"nome": "Cervo", "comp": "presa", "corpo": "quadrupede", "vida": 60.0, "passeio": 1.3, "corrida": 8.0, "alerta": 14.0},
	"lobo": {"nome": "Lobo", "comp": "predador", "corpo": "quadrupede", "vida": 120.0, "passeio": 1.6, "corrida": 7.0, "dano": 6.0,
		"alerta": 16.0, "alcance": 1.7, "recarga": 1.3},
	"serpente": {"nome": "Serpente do Colubo", "comp": "territorial", "corpo": "rastejante", "vida": 110.0, "passeio": 0.9,
		"corrida": 4.2, "dano": 8.0, "alerta": 5.0, "alcance": 2.2, "recarga": 1.2},
	"sapo": {"nome": "Sapo", "comp": "presa", "corpo": "saltador", "vida": 8.0, "passeio": 0.8, "corrida": 3.5, "alerta": 4.0},
	"rato": {"nome": "Rato", "comp": "presa", "corpo": "quadrupede", "vida": 6.0, "passeio": 1.2, "corrida": 5.0, "alerta": 6.0},
	"corvo": {"nome": "Corvo", "comp": "presa", "corpo": "voador", "vida": 10.0, "altura_voo": 5.0},
	# Chefes de EVENTO (não nascem pelas áreas: quem os cria é src/historia/dawn/eventos/).
	"javali_rei": {"nome": "Javali-Rei", "comp": "predador", "corpo": "quadrupede", "vida": 900.0, "passeio": 1.4, "corrida": 6.0,
		"dano": 14.0, "alerta": 22.0, "alcance": 3.4, "recarga": 2.2, "boss": true},
	"lobo_alfa": {"nome": "Lobo-Alfa", "comp": "predador", "corpo": "quadrupede", "vida": 600.0, "passeio": 1.6, "corrida": 7.6,
		"dano": 12.0, "alerta": 24.0, "alcance": 2.4, "recarga": 1.2, "boss": true},
}


func _initialize() -> void:
	_executar.call_deferred()


func _executar() -> void:
	var manifesto: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MANIFESTO)) if FileAccess.file_exists(MANIFESTO) else {}
	var bib := BibliotecaDeModelos.padrao()
	var falhas := 0
	for esp: String in FICHAS:
		var id := "dawn_animal_" + esp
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
		var erro := bib.adicionar({"id": id, "nome": str(f["nome"]), "centro": caixa.get_center(), "tamanho": caixa.size, "tamanho_padrao": caixa.size,
			"triangulos": (medida["faces"] as PackedVector3Array).size() / 3, "sha256": FileAccess.get_sha256(caminho),
			"categorias": ["animais"] + (["inimigos"] if str(f["comp"]) in ["predador", "territorial"] else []), "animal": ficha})
		print("ANIMAL %-20s %s  tamanho %s  xp %s  golpe_em %s  (%s)" % [id, ficha["comportamento"], str(caixa.size.snappedf(0.01)), str(ficha["xp"]),
			str(ficha.get("golpe_em")), error_string(erro)])
		if erro != OK:
			falhas += 1
	quit(falhas)
