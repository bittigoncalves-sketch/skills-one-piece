extends SceneTree
# ============================================================================
#  REORGANIZAÇÃO DA VILA DA ILHA INICIAL EM BAIRROS (26/11/2026). Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/reorganizar_vila.gd [-- --saida=<caminho>] [--seco]
#
#  Rodar DEPOIS de `registrar_casas_vila.gd`. Troca as peças do grupo `vila` (menos as de `Layout.MANTER`) e as dos grupos filhos
#  `vila_*` por casas voxel com interior, em três bairros ao longo das estradas existentes. NÃO mexe no relevo nem no resto do mapa
#  (o mapa é a fonte; o gerador da ilha inteira não é rodado). Planta: layout_vila.gd; decisões: docs/VILA_INICIAL_REORGANIZADA.md.
#  --seco: calcula, confere e imprime, sem gravar.
# ============================================================================
const Layout := preload("res://tools/mapa_ilha/layout_vila.gd")
const MAPA := "res://mapas/historia/baseplate.json"
const BACKUPS := "res://art_src/backups/mapa_historia"
const GRUPOS_NOVOS := ["vila_comercial", "vila_residencial", "vila_civico"]
## Pontos (NPCs soltos) que nenhum prédio pode cobrir.
const FOLGA_NPC := 3.0

var _bib: BibliotecaDeModelos
var _terrenos: Array[Dictionary] = []
var _pecas: Array = []
var _novas: Array[Dictionary] = []
var _pegadas: Array[Dictionary] = []     # {id, centro: Vector2, meia: Vector2, yaw}
var _contagem := {}
var _erros: Array[String] = []


func _initialize() -> void:
	_executar.call_deferred()


func _executar() -> void:
	var saida := MAPA
	var seco := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			saida = a.trim_prefix("--saida=")
		elif a == "--seco":
			seco = true
	var original := FileAccess.get_file_as_string(MAPA)
	var lido := MapaArquivo.carregar(MAPA)
	if not lido["ok"]:
		push_error("mapa inválido: " + "; ".join(lido["erros"]))
		quit(1)
		return
	_bib = BibliotecaDeModelos.padrao()
	var mapa: Dictionary = lido["mapa"]
	var mantidas: Dictionary = {}
	var removidas := 0
	for p: Dictionary in mapa["pecas"]:
		var id := String(p["id"])
		var grupo := String(p.get("grupo", ""))
		if Layout.REMOVER.has(id):
			removidas += 1
			continue
		var da_vila := grupo == "vila" or GRUPOS_NOVOS.has(grupo)
		if da_vila and not Layout.MANTER.has(id):
			removidas += 1
			continue
		_pecas.append(p)
		if Layout.MANTER.has(id):
			mantidas[id] = p
		if p["tipo"] == "terreno" and grupo == "relevo":
			_terrenos.append(p)
	for id: String in Layout.MANTER:
		if not mantidas.has(id):
			push_error("peça a manter não existe: " + id)
			quit(1)
			return
	if _terrenos.size() != 64:
		push_error("relevo da Ilha Inicial incompleto (%d blocos)" % _terrenos.size())
		quit(1)
		return
	_praca(mantidas)
	_comercial(mantidas)
	_residencial()
	_civico(mantidas)
	_limpar_vegetacao()
	_conferir()
	if not _erros.is_empty():
		for e in _erros:
			push_error(e)
		print("VILA recusada: %d problemas" % _erros.size())
		quit(1)
		return
	_pecas.append_array(_novas)
	var grupos: Array = []
	for g: Dictionary in mapa["grupos"]:
		if not GRUPOS_NOVOS.has(g["id"]):
			grupos.append(g)
	for g in GRUPOS_NOVOS:
		grupos.append({"id": g, "pai": "vila"})
	mapa["grupos"] = grupos
	mapa["pecas"] = _pecas
	var validado := MapaArquivo.validar(JSON.parse_string(MapaArquivo.para_texto({"nome": mapa["nome"], "spawn": mapa["spawn"], "pecas": mapa["pecas"], "grupos": mapa["grupos"]})), MapaArquivo.TETO_JUNTO)
	if not validado["ok"]:
		push_error("mapa gerado não valida: %s" % str(validado["erros"]).left(600))
		quit(1)
		return
	print("VILA: %d peças removidas, %d novas %s" % [removidas, _novas.size(), str(_contagem)])
	if seco:
		print("VILA seco: nada gravado")
		quit(0)
		return
	if saida == MAPA:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(BACKUPS))
		var copia := BACKUPS.path_join("baseplate_antes_vila_bairros_%s.json" % original.sha256_text().left(12))
		if not FileAccess.file_exists(copia):
			var f := FileAccess.open(copia, FileAccess.WRITE)
			f.store_string(original)
			f.close()
		print("COPIA ", copia)
		if FileAccess.get_file_as_string(MAPA) != original:
			print("VILA recusado: o mapa mudou durante a execução — NÃO gravado")
			quit(1)
			return
	var err := MapaArquivo.salvar(saida, validado["mapa"])
	print("VILA gravado em %s (%s)" % [saida, error_string(err)])
	quit(0 if err == OK else 1)


# ------------------------------------------------------------------ chão e peças
func _chao(p: Vector2) -> float:
	for t in _terrenos:
		var pos: Vector3 = t["posicao"]
		var s: Vector3 = t["tamanho"]
		if absf(p.x - pos.x) <= s.x * 0.5 and absf(p.y - pos.z) <= s.z * 0.5:
			return pos.y + TerrenoDoMapa.altura_local(t["relevo"], s, p.x - pos.x, p.y - pos.z)
	return 0.0


func _chao_da_pegada(c: Vector2, meia: Vector2, yaw: float) -> float:
	var alto := -INF
	for fx in [-1.0, 0.0, 1.0]:
		for fz in [-1.0, 0.0, 1.0]:
			var d := Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(fx * meia.x, 0, fz * meia.y)
			alto = maxf(alto, _chao(c + Vector2(d.x, d.z)))
	return alto


func _yaw_para(de: Vector2, para: Vector2) -> float:
	var d := para - de
	return rad_to_deg(atan2(d.x, d.y))


## Peça de modelo com o chão externo (z = 0 do Blender) sobre o relevo. `ocupa`: entra na conferência de sobreposição.
func _modelo(id: String, modelo: String, c: Vector2, yaw: float, grupo: String, ocupa := true, colisao := true, escala := 1.0) -> void:
	if not _bib.tem(modelo):
		_erros.append("falta no catálogo: " + modelo)
		return
	var tam := _bib.tamanho_padrao(modelo) * escala
	var centro: Vector3 = (_bib.info(modelo)["centro"] as Vector3) * escala
	var chao := _chao_da_pegada(c, Vector2(tam.x, tam.z) * 0.35, yaw)
	var desloc := Basis(Vector3.UP, deg_to_rad(yaw)) * centro
	_novas.append({"id": id, "tipo": "modelo", "modelo": modelo, "grupo": grupo,
		"posicao": Vector3(c.x + desloc.x, chao + centro.y, c.y + desloc.z), "tamanho": tam,
		"rotacao_graus": Vector3(0, yaw, 0), "cor": Color.WHITE, "material": "liso", "colisao": colisao and not _bib.atravessavel(modelo)})
	if ocupa:
		_pegadas.append({"id": id, "centro": c, "meia": Vector2(tam.x, tam.z) * 0.5, "yaw": yaw})
	_contagem[grupo] = int(_contagem.get(grupo, 0)) + 1


## NPC de pé no chão, olhando para `yaw` (a origem da peça é o centro do volume).
func _npc(id: String, modelo: String, c: Vector2, yaw: float, grupo: String) -> void:
	if not _bib.tem(modelo):
		_erros.append("falta no catálogo: " + modelo)
		return
	var tam := _bib.tamanho_padrao(modelo)
	_novas.append({"id": id, "tipo": "modelo", "modelo": modelo, "grupo": grupo, "posicao": Vector3(c.x, _chao(c) + 0.1 + tam.y * 0.5, c.y), "tamanho": tam,
		"rotacao_graus": Vector3(0, yaw, 0), "cor": Color.WHITE, "material": "liso", "colisao": false})
	_contagem[grupo] = int(_contagem.get(grupo, 0)) + 1


## Reposiciona uma peça mantida (NPCs que dependem dela a seguem em tempo de execução).
func _mover(p: Dictionary, c: Vector2, yaw: float, grupo: String) -> void:
	var tam: Vector3 = p["tamanho"]
	var chao := _chao_da_pegada(c, Vector2(tam.x, tam.z) * 0.35, yaw)
	var base_antiga := (p["posicao"] as Vector3).y - tam.y * 0.5
	var folga_base := base_antiga - _chao((Vector2((p["posicao"] as Vector3).x, (p["posicao"] as Vector3).z)))
	p["posicao"] = Vector3(c.x, chao + folga_base + tam.y * 0.5, c.y)
	p["rotacao_graus"] = Vector3(0, yaw, 0)
	p["grupo"] = grupo
	_pegadas.append({"id": p["id"], "centro": c, "meia": Vector2(tam.x, tam.z) * 0.5, "yaw": yaw})


# ------------------------------------------------------------------ bairros
func _praca(mantidas: Dictionary) -> void:
	var c := Layout.PRACA
	_poco_e_postes(c)
	# bancos voltados para o centro
	for i in 4:
		var a := deg_to_rad(45.0 + i * 90.0)
		var p := c + Vector2(cos(a), sin(a)) * 10.5
		_modelo("vila_banco_%d" % i, "bench", p, _yaw_para(p, c), "vila", false, false, Layout.ESCALA_DO_BANCO)
	_contagem["praca"] = 1


func _poco_e_postes(c: Vector2) -> void:
	var pp := c + Vector2(-9, 9)
	_modelo("vila_poco", "vila_poco", pp, 0.0, "vila")
	# postes em anel nos vãos entre os braços
	for graus in [60.0, 105.0, 215.0, 240.0]:
		var a := deg_to_rad(graus)
		var p := c + Vector2(cos(a), sin(a)) * Layout.RAIO_PRACA
		_modelo("vila_poste_praca_%d" % int(graus), "vila_poste", p, 0.0, "vila")


func _comercial(mantidas: Dictionary) -> void:
	var c := Layout.PRACA
	# estalagem na Rua do Porto (lado norte), de frente para a rua; ferraria no vão oeste da praça
	var fe := Layout.na_fileira(Layout.RUA_PORTO, 36.0, -1, _bib.tamanho_padrao("vila_estalagem").z)
	_modelo("vila_estalagem_1", "vila_estalagem", fe["centro"], fe["yaw"], "vila_comercial")
	var pf := c + Vector2(cos(deg_to_rad(208.0)), sin(deg_to_rad(208.0))) * 26.0
	_modelo("vila_ferraria_1", "vila_ferraria", pf, _yaw_para(pf, c), "vila_comercial")
	# feira ao sul: a barraca da cozinheira (existente) no centro e duas novas ao lado
	var ps := c + Vector2(cos(deg_to_rad(72.0)), sin(deg_to_rad(72.0))) * 25.0
	_mover(mantidas["market_stalls_compact_1"], ps, _yaw_para(ps, c) + 180.0, "vila_comercial")
	var pb := c + Vector2(cos(deg_to_rad(118.0)), sin(deg_to_rad(118.0))) * 17.5
	_modelo("vila_barraca_118", "vila_barraca", pb, _yaw_para(pb, c), "vila_comercial")
	# Banca do ARMEIRO (mosquete, pólvora e balas), na Rua do Porto, longe do cruzamento do nascimento; o NPC fica atrás do balcão, de frente para a rua.
	var fb := Layout.na_fileira(Layout.RUA_PORTO, 30.0, 1, _bib.tamanho_padrao("vila_banca_armeiro").z)
	_modelo("vila_banca_armeiro_1", "vila_banca_armeiro", fb["centro"], fb["yaw"], "vila_comercial")
	var atras := Basis(Vector3.UP, deg_to_rad(float(fb["yaw"]))) * Vector3(0, 0, -0.5)
	_npc("vila_npc_armeiro", "npc_armeiro", (fb["centro"] as Vector2) + Vector2(atras.x, atras.z), float(fb["yaw"]), "vila_comercial")
	# marco do bairro na Rua do Porto
	var m := Layout.na_fileira(Layout.RUA_PORTO, 22.0, 1, 0.4)
	_modelo("vila_placa_comercial", "vila_placa", m["centro"], m["yaw"], "vila_comercial", false)
	_postes_na_rua(Layout.RUA_PORTO, [16.0, 34.0], "vila_comercial", "porto")
	_contagem["comercial"] = 1


func _residencial() -> void:
	var tipos := ["vila_casa_media", "vila_casa_pequena", "vila_casa_sobrado", "vila_casa_pequena", "vila_casa_media", "vila_casa_sobrado"]
	var k := 0
	for s in [36.0, 50.0, 64.0]:
		for lado in [1, -1]:
			var modelo: String = tipos[k % tipos.size()]
			var prof: float = _bib.tamanho_padrao(modelo).z
			var f := Layout.na_fileira(Layout.RUA_SUL, s, lado, prof)
			_modelo("vila_casa_%d" % k, modelo, f["centro"], f["yaw"], "vila_residencial")
			k += 1
	var m := Layout.na_fileira(Layout.RUA_SUL, 29.0, -1, 0.4)
	_modelo("vila_placa_residencial", "vila_placa", m["centro"], m["yaw"], "vila_residencial", false)
	_postes_na_rua(Layout.RUA_SUL, [30.0, 44.0, 58.0], "vila_residencial", "sul")


func _civico(mantidas: Dictionary) -> void:
	var tipos := ["vila_casa_media", "vila_casa_pequena", "vila_casa_sobrado"]
	var templo: Dictionary = mantidas["temple-nr264crtsr_1"]
	var f0 := Layout.na_fileira(Layout.RUA_NORTE, 30.0, 1, (templo["tamanho"] as Vector3).z)
	_mover(templo, f0["centro"], f0["yaw"], "vila_civico")
	for i in 3:
		var modelo: String = tipos[i]
		var prof: float = _bib.tamanho_padrao(modelo).z
		var f := Layout.na_fileira(Layout.RUA_NORTE, 30.0 + i * 14.0, -1, prof)
		_modelo("vila_casa_civ_%d" % i, modelo, f["centro"], f["yaw"], "vila_civico")
	var f2 := Layout.na_fileira(Layout.RUA_NORTE, 44.0, 1, _bib.tamanho_padrao("vila_casa_media").z)
	_modelo("vila_casa_civ_3", "vila_casa_media", f2["centro"], f2["yaw"], "vila_civico")
	var f3 := Layout.na_fileira(Layout.RUA_NORTE, 58.0, 1, _bib.tamanho_padrao("vila_casa_pequena").z)
	_modelo("vila_casa_civ_4", "vila_casa_pequena", f3["centro"], f3["yaw"], "vila_civico")
	var m := Layout.na_fileira(Layout.RUA_NORTE, 24.0, -1, 0.4)
	_modelo("vila_placa_civico", "vila_placa", m["centro"], m["yaw"], "vila_civico", false)
	_postes_na_rua(Layout.RUA_NORTE, [26.0, 40.0, 54.0], "vila_civico", "norte")


func _postes_na_rua(rua: Array, distancias: Array, grupo: String, nome: String) -> void:
	for i in distancias.size():
		var r := Layout.ponto_na_rua(rua, float(distancias[i]))
		var dir: Vector2 = r["dir"]
		var normal := Vector2(-dir.y, dir.x)
		_modelo("vila_poste_%s_%d" % [nome, i], "vila_poste", (r["p"] as Vector2) + normal * 5.2, 0.0, grupo)


# ------------------------------------------------------------------ vegetação e conferência
func _gira(v: Vector2, yaw_graus: float) -> Vector2:
	var b := Basis(Vector3.UP, deg_to_rad(-yaw_graus)) * Vector3(v.x, 0, v.y)
	return Vector2(b.x, b.z)


func _dentro(pg: Dictionary, p: Vector2, folga: float) -> bool:
	var l := _gira(p - (pg["centro"] as Vector2), float(pg["yaw"]))
	var m: Vector2 = pg["meia"]
	return absf(l.x) <= m.x + folga and absf(l.y) <= m.y + folga


func _limpar_vegetacao() -> void:
	var fora: Array = []
	var tirou := 0
	for p: Dictionary in _pecas:
		var g := String(p.get("grupo", ""))
		var vegetacao: bool = Layout.VEGETACAO.has(g) or g.begins_with("mpi_") and g.ends_with("_natureza") and false
		if not vegetacao:
			fora.append(p)
			continue
		var pos: Vector3 = p["posicao"]
		var cobre := false
		for pg in _pegadas:
			if _dentro(pg, Vector2(pos.x, pos.z), 2.0):
				cobre = true
				break
		if cobre:
			tirou += 1
		else:
			fora.append(p)
	_pecas = fora
	_contagem["vegetacao_removida"] = tirou


func _conferir() -> void:
	for i in _pegadas.size():
		for j in range(i + 1, _pegadas.size()):
			var a: Dictionary = _pegadas[i]
			var b: Dictionary = _pegadas[j]
			# amostra os cantos e o centro de cada um dentro do outro (retângulos girados)
			if _cantos_dentro(a, b) or _cantos_dentro(b, a):
				_erros.append("sobreposição: %s x %s" % [a["id"], b["id"]])
	for p: Dictionary in _pecas:
		var modelo := String(p.get("modelo", ""))
		if not modelo.begins_with("npc") or String(p.get("grupo", "")) == "porto":
			continue
		var pos: Vector3 = p["posicao"]
		for pg in _pegadas:
			if _dentro(pg, Vector2(pos.x, pos.z), FOLGA_NPC):
				_erros.append("prédio cobre o NPC %s: %s" % [p["id"], pg["id"]])
	var plaza := Layout.PRACA
	for pg in _pegadas:
		if String(pg["id"]).begins_with("vila_poste_praca") or String(pg["id"]).begins_with("vila_poco"):
			continue
		var c: Vector2 = pg["centro"]
		if c.distance_to(plaza) < 8.0:
			_erros.append("%s invade o centro da praça" % pg["id"])


func _cantos_dentro(a: Dictionary, b: Dictionary) -> bool:
	var m: Vector2 = a["meia"]
	for fx in [-1.0, 0.0, 1.0]:
		for fz in [-1.0, 0.0, 1.0]:
			var d := Basis(Vector3.UP, deg_to_rad(float(a["yaw"]))) * Vector3(fx * m.x, 0, fz * m.y)
			if _dentro(b, (a["centro"] as Vector2) + Vector2(d.x, d.z), 0.0):
				return true
	return false
