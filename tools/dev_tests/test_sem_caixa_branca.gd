extends SceneTree
## CENSO (23/12/2026): que personagem ainda nasce como caixa branca. Falha para todo modelo que algum código de `src/` faz nascer pelo nome e para toda peça mp_* do mapa;
## as fichas que ninguém cita só são listadas.
const MAPA := "res://mapas/historia/baseplate.json"
const SOLTOS := "res://mapas/east_blue/spawn_natural.json"
## Quem está no spawn_natural.json e AINDA não tem corpo próprio (23/12/2026). Lista explícita para o teste não esconder ninguém: branco fora dela falha,
## e quem ganhar corpo tem de sair dela (também falha).
const AINDA_FALTAM: Array[String] = []
var _f := 0


func _init() -> void:
	rodar.call_deferred()


func _corpo(ficha: Dictionary, modelo: String) -> String:
	var p := PersonagemMinePiece.new()
	p.montar(ficha.duplicate(true), modelo)
	var id := str(p.modelo_visual_id)
	var branca := p.find_child("CaixaBranca", true, false) != null
	p.free()
	return "BRANCA" if branca else id


func _citados(pasta: String, achados: Dictionary) -> void:
	var re := RegEx.create_from_string("\"(mp_[a-z_0-9]+)\"")
	for d in DirAccess.get_directories_at(pasta):
		_citados(pasta + "/" + d, achados)
	for f in DirAccess.get_files_at(pasta):
		if f.ends_with(".gd") and f not in ["variantes_de_humanoide.gd", "dados_east_blue.gd", "uniformes_faccoes.gd"]:
			for m in re.search_all(FileAccess.get_file_as_string(pasta + "/" + f)):
				achados[m.get_string(1)] = str(achados.get(m.get_string(1), "")) + " " + f


## Todo id do spawn natural que tem ficha nasce com corpo, menos os de AINDA_FALTAM.
func _soltos_do_mapa() -> void:
	var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(SOLTOS))
	var ids := {}
	for e: Dictionary in (dados.get("entradas", []) if dados is Dictionary else []):
		ids[str(e["id"])] = true
	if ids.is_empty():
		_f += 1
		print("FALHA spawn_natural.json não lido")
	var com_corpo := 0
	var faltam: Array[String] = []
	var sem_ficha: Array[String] = []
	for id: String in ids:
		var ficha := DadosEastBlue.ficha(id)
		if ficha.is_empty():
			sem_ficha.append(id)
			continue
		var branca := _corpo(ficha, str(ficha.get("modelo", ""))) == "BRANCA"
		if branca:
			faltam.append(id)
		else:
			com_corpo += 1
		if branca != AINDA_FALTAM.has(id):
			_f += 1
			print("FALHA %s (spawn natural) %s" % [id, "nasce como caixa branca e não está em AINDA_FALTAM" if branca else "já tem corpo: tirar de AINDA_FALTAM"])
	for id in AINDA_FALTAM:
		if not ids.has(id):
			_f += 1
			print("FALHA %s está em AINDA_FALTAM e não no spawn_natural.json" % id)
	print("SOLTOS NO MAPA %d: %d com corpo, %d ainda em caixa branca (%s), sem ficha: %s" % [ids.size(), com_corpo, faltam.size(), ", ".join(faltam), sem_ficha])


func rodar() -> void:
	await process_frame
	var citados := {}
	_citados("res://src/historia", citados)
	var pecas := 0
	for m in RegEx.create_from_string("\"modelo\":\\s*\"(mp_[a-z_0-9]+)\"").search_all(FileAccess.get_file_as_string(MAPA)):
		pecas += 1
		if not str(citados.get(m.get_string(1), "")).contains("peça do mapa"):
			citados[m.get_string(1)] = str(citados.get(m.get_string(1), "")) + " peça do mapa"
	print("peças mp_* no mapa: %d" % pecas)
	if pecas == 0:                        # mapa não lido: o censo não pode passar calado
		_f += 1
	var vistos := 0
	for m: String in citados:
		var ficha := DadosEastBlue.ficha_do_modelo(m)
		if ficha.is_empty():
			continue
		vistos += 1
		if _corpo(ficha, m) == "BRANCA":
			_f += 1
			print("FALHA %s (%s) nasce como caixa branca:%s" % [m, ficha.id, citados[m]])
	print("citados com ficha: %d" % vistos)
	_soltos_do_mapa()
	var soltas: Array[String] = []
	for id: String in DadosEastBlue.ids():
		var ficha := DadosEastBlue.ficha(id)
		if _corpo(ficha, str(ficha.get("modelo", ""))) == "BRANCA":
			soltas.append("%s/%s/%s" % [id, ficha.get("zona", ""), ficha.get("faccao", "")])
	print("FICHAS BRANCAS %d de %d: %s" % [soltas.size(), DadosEastBlue.ids().size(), ", ".join(soltas)])
	print("SEM_CAIXA_BRANCA " + ("TUDO OK" if _f == 0 else "%d FALHA(S)" % _f))
	quit(mini(_f, 1))
