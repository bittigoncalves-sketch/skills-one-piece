extends SceneTree
## Reinício dos saves (17/12/2026): save antigo recomeça do zero, mantém só a aparência e deixa uma cópia do arquivo.
##   godot --headless --path . -s tools/dev_tests/test_reinicio_do_save.gd
const SAVE := "user://test_reinicio.json"
var falhas := 0


func ok(c: bool, m: String) -> void:
	print(("  ✅ " if c else "  ❌ ") + m)
	if not c:
		falhas += 1


func _init() -> void:
	rodar.call_deferred()


func escrever(d: Dictionary) -> void:
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()


func limpar() -> void:
	for c in [SAVE, SAVE + ".v3.bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(c))


func rodar() -> void:
	await process_frame
	var P: GDScript = load("res://src/historia/progressao.gd")
	limpar()
	var velho = P.new()
	velho.corpo = P.CORPOS[P.CORPOS.size() - 1]
	velho.nivel = 22
	velho.xp = 500
	velho.ouro = 90000
	velho.barcos["ship"] = true
	velho.missoes["treino"] = {"estado": "entregue", "abates": 1}
	velho.sistemas["vila"] = {"destruida": true}
	var d: Dictionary = velho.para_dict()
	d["versao"] = 3
	escrever(d)
	var texto_antigo := FileAccess.get_file_as_string(SAVE)

	var novo = P.carregar(SAVE)
	ok(novo.nivel == 1 and novo.xp == 0 and novo.ouro == 0, "nível, XP e moedas zerados (%d, %d, %d)" % [novo.nivel, novo.xp, novo.ouro])
	ok(novo.barcos.is_empty() and novo.missoes.is_empty() and not novo.sistemas.has("vila"), "barcos, missões e vila destruída zerados")
	ok(novo.corpo == velho.corpo and novo.raca == velho.raca, "corpo e raça mantidos")
	ok(FileAccess.get_file_as_string(SAVE + ".v3.bak") == texto_antigo, "a cópia é o arquivo antigo, byte a byte")
	ok(int(JSON.parse_string(FileAccess.get_file_as_string(SAVE))["versao"]) == 4, "o save novo já está gravado na versão 4")

	novo.nivel = 7
	novo.ouro = 123
	novo.salvar(SAVE)
	var de_novo = P.carregar(SAVE)
	ok(de_novo.nivel == 7 and de_novo.ouro == 123, "save da versão 4 não é reiniciado outra vez")

	escrever(d)
	P.carregar(SAVE)
	ok(FileAccess.get_file_as_string(SAVE + ".v3.bak") == texto_antigo, "uma cópia que já existe nunca é sobrescrita")
	limpar()
	print("RESULTADO: %d falha(s)" % falhas)
	quit(1 if falhas > 0 else 0)
