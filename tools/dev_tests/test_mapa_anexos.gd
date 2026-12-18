extends SceneTree
# Anexos do mapa (10/12/2026): carregar junta, salvar separa, teto por arquivo.
#   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_mapa_anexos.gd

const PASTA := "user://teste_anexos"
var falhas := 0
var total := 0


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(PASTA)
	var principal := PASTA.path_join("principal.json")
	_escrever("ilha_b.json", _mapa([_peca("b1"), _peca("b2")], [{"id": "g_b", "pai": ""}]))
	var m := _mapa([_peca("a1")], [])
	m["anexos"] = ["ilha_b.json"]
	_escrever("principal.json", m)

	var lido := MapaArquivo.carregar(principal)
	_ok(lido["ok"] and lido["mapa"]["pecas"].size() == 3, "junta as peças do anexo (%s)" % str(lido["erros"]))
	if not lido["ok"]:
		quit(1)
		return
	var mapa: Dictionary = lido["mapa"]
	_ok(str(mapa["pecas"][1].get("anexo", "")) == "ilha_b.json" and not mapa["pecas"][0].has("anexo"), "marca só as peças do anexo")

	mapa["pecas"][1]["posicao"] = Vector3(9, 0, 0)
	_ok(MapaArquivo.salvar(principal, mapa) == OK, "salva")
	var cru_a: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(principal))
	var cru_b: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PASTA.path_join("ilha_b.json")))
	_ok(cru_a["pecas"].size() == 1 and cru_a["anexos"] == ["ilha_b.json"], "o principal fica só com o que é dele")
	_ok(cru_b["pecas"].size() == 2 and float(cru_b["pecas"][0]["posicao"][0]) == 9.0 and cru_b["grupos"].size() == 1,
		"a mudança volta para o anexo, com o grupo")

	var sem_b := MapaArquivo.carregar(principal)
	sem_b["mapa"]["pecas"] = [sem_b["mapa"]["pecas"][0]]
	sem_b["mapa"]["grupos"] = []
	MapaArquivo.salvar(principal, sem_b["mapa"])
	var vazio := MapaArquivo.carregar(principal)
	_ok(vazio["ok"] and vazio["mapa"]["pecas"].size() == 1, "anexo esvaziado é regravado (não ressuscita peça)")

	_escrever("ilha_b.json", _mapa([_peca("a1")], []))
	var repetido := MapaArquivo.carregar(principal)
	_ok(not repetido["ok"], "id repetido entre arquivos é recusado")

	var ruim := _mapa([_peca("a1")], [])
	ruim["anexos"] = ["../fora.json"]
	_escrever("principal.json", ruim)
	_ok(not MapaArquivo.carregar(principal)["ok"], "anexo fora da pasta é recusado")

	var muitas: Array = []
	for i in 4000:
		muitas.append(_peca("p%d" % i))
	var outras: Array = []
	for i in 4000:
		outras.append(_peca("q%d" % i))
	var grande := _mapa(muitas, [])
	grande["anexos"] = ["ilha_b.json"]
	_escrever("ilha_b.json", _mapa(outras, []))
	_escrever("principal.json", grande)
	var r := MapaArquivo.carregar(principal)
	_ok(r["ok"] and r["mapa"]["pecas"].size() == 8000, "o teto é por arquivo (8000 em dois)")

	print("RESULTADO %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)


func _peca(id: String) -> Dictionary:
	return {"id": id, "tipo": "caixa", "posicao": [0, 0, 0], "tamanho": [1, 1, 1]}


func _mapa(pecas: Array, grupos: Array) -> Dictionary:
	return {"formato": MapaArquivo.FORMATO, "versao": 1, "nome": "T", "spawn": {"posicao": [0, 0, 0]}, "pecas": pecas, "grupos": grupos}


func _escrever(nome: String, d: Dictionary) -> void:
	var f := FileAccess.open(PASTA.path_join(nome), FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()


func _ok(cond: bool, texto: String) -> void:
	total += 1
	if not cond:
		falhas += 1
		print("FALHA: ", texto)
