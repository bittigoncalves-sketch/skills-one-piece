extends SceneTree
## Registra as FERAS GIGANTES (`mapas/modelos/fera_*.glb`, feitas por `tools/blender/feras_raras.py`) na loja, com ficha de chefe. Idempotente.
##   "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/registrar_feras.gd
## `passeio`/`corrida` em m/s; `alcance` alto porque quem escolhe o golpe é o `combate_de_fera.gd`.
const FERAS := {
	"fera_urso_tigre": {"nome": "Urso-tigre", "vida": 1500.0, "passeio": 2.4, "corrida": 7.4, "dano": 14.0, "alerta": 26.0, "alcance": 11.0, "recarga": 1.0},
	"fera_tigre_elefante": {"nome": "Tigre-elefante", "vida": 1900.0, "passeio": 2.0, "corrida": 6.4, "dano": 15.0, "alerta": 28.0, "alcance": 20.0, "recarga": 1.0},
	"fera_tartaruga_vaca": {"nome": "Tartaruga-vaca", "vida": 2600.0, "passeio": 1.5, "corrida": 4.6, "dano": 14.0, "alerta": 24.0, "alcance": 18.0, "recarga": 1.0},
	"fera_komainu": {"nome": "Komainu", "vida": 1500.0, "passeio": 2.4, "corrida": 7.6, "dano": 14.0, "alerta": 24.0, "alcance": 17.0, "recarga": 1.0},
	"fera_besouro_hercules": {"nome": "Besouro-hércules", "vida": 1700.0, "passeio": 1.8, "corrida": 5.6, "dano": 14.0, "alerta": 22.0, "alcance": 18.0, "recarga": 1.0},
	"fera_leao_gordo": {"nome": "Leão Gordo", "vida": 1900.0, "passeio": 1.7, "corrida": 5.4, "dano": 14.0, "alerta": 22.0, "alcance": 20.0, "recarga": 1.0},
	"fera_white_walkie": {"nome": "White Walkie", "vida": 1900.0, "passeio": 1.8, "corrida": 5.4, "dano": 14.0, "alerta": 24.0, "alcance": 24.0, "recarga": 1.0},
	"fera_louva_a_deus": {"nome": "Louva-a-deus Gigante", "vida": 1450.0, "passeio": 2.2, "corrida": 7.4, "dano": 14.0, "alerta": 24.0, "alcance": 13.0, "recarga": 1.0},
	"fera_escorpiao": {"nome": "Escorpião Gigante", "vida": 1800.0, "passeio": 1.6, "corrida": 5.0, "dano": 14.0, "alerta": 26.0, "alcance": 24.0, "recarga": 1.0},
	"fera_dragao_milenar": {"nome": "Dragão Milenar", "vida": 2400.0, "passeio": 1.8, "corrida": 6.0, "dano": 15.0, "alerta": 28.0, "alcance": 24.0, "recarga": 1.0},
	"fera_tiranossauro": {"nome": "Tiranossauro", "vida": 2500.0, "passeio": 2.2, "corrida": 7.2, "dano": 15.0, "alerta": 30.0, "alcance": 24.0, "recarga": 1.0},
	"fera_lapahn": {"nome": "Lapahn", "vida": 1600.0, "passeio": 2.4, "corrida": 7.8, "dano": 14.0, "alerta": 26.0, "alcance": 20.0, "recarga": 1.0},
	"fera_triceratops": {"nome": "Tricerátops", "vida": 2100.0, "passeio": 1.8, "corrida": 6.0, "dano": 14.0, "alerta": 26.0, "alcance": 22.0, "recarga": 1.0},
	"fera_passaro_gigante": {"nome": "Pássaro Gigante", "vida": 1500.0, "passeio": 2.2, "corrida": 7.2, "dano": 14.0, "alerta": 22.0, "alcance": 20.0, "recarga": 1.0},
}


func _initialize() -> void:
	_executar.call_deferred()


func _executar() -> void:
	var bib := BibliotecaDeModelos.padrao()
	var falhou := false
	for id: String in FERAS:
		var caminho := "res://mapas/modelos/%s.glb" % id
		var cena := BibliotecaDeModelos.carregar_glb(caminho)
		if cena == null:
			push_error("GLB ausente ou inválido: " + caminho)
			falhou = true
			continue
		var medida := BibliotecaDeModelos.medir(cena)
		var caixa: AABB = medida["aabb"]
		cena.free()
		var extra: Dictionary = (FERAS[id] as Dictionary).duplicate()
		extra.merge({"boss": true, "domavel": false, "golpe_em": 0.0})
		var ficha := FichaDeAnimal.nova("predador", "quadrupede", extra)
		var erro := bib.adicionar({"id": id, "nome": extra.nome, "centro": caixa.get_center(), "tamanho": caixa.size, "tamanho_padrao": caixa.size,
			"triangulos": (medida["faces"] as PackedVector3Array).size() / 3, "sha256": FileAccess.get_sha256(caminho),
			"categorias": ["animais", "boss"], "animal": ficha})
		print("FERA %s: tamanho %s xp %s (%s)" % [id, str(caixa.size), str(ficha["xp"]), error_string(erro)])
		falhou = falhou or erro != OK
	quit(1 if falhou else 0)
