extends SceneTree
# ============================================================================
#  BASE DOS GERADORES DE ILHA DA JORNADA (04/12/2026). Saiu do gerador da Dawn (`gerar_ilha_dawn.gd`), que provou a receita:
#  relevo em blocos de terreno, costa recortada, praia em anel, estradas curvas com leito aplainado e rampa máxima, píer na costa sul,
#  zonas planas com construções e NPCs em leque, áreas de animais. Cada ilha herda (`extends "res://tools/mapa_ilha/gerador_de_ilha.gd"`)
#  e preenche a configuração em `_configurar()` e os ganchos `_altura_extra`, `_solo_especial`, `_pecas_proprias`.
#
#  Idempotente: troca só as peças com o PREFIXO da ilha (e a placa); guarda cópia do mapa; NÃO grava se o arquivo mudou durante a execução.
#
#  ⚠️ O gerador da Dawn ainda tem a SUA cópia desta maquinaria (não foi migrado para não arriscar o mapa aprovado).
#  GATILHO: na próxima mudança no gerador da Dawn, migrá-lo para esta base e conferir que a saída (`--saida=`) é idêntica byte a byte.
# ============================================================================

const MAPA := "res://mapas/historia/baseplate.json"
const BACKUPS := "res://art_src/backups/mapa_historia"
const BLOCO := 64.0
const CELULAS := 32
const PASSO := BLOCO / CELULAS
const BASE_DOS_BLOCOS := -1.5
const LARGURA_PRAIA := 24.0
const COSTA := 40.0
const AMOSTRA_DA_ESTRADA := 2.0         # m entre pontos da curva
const SUAVIZAR_ESTRADA := 6             # pontos de cada lado na média da altura ao longo da estrada (±12 m)
const BORDA_DA_ESTRADA := 4.0           # m de transição do leito aplainado para o terreno ao lado
const BALDE := 16.0                     # célula da grade de busca dos segmentos
const RAMPA_MAXIMA := 0.28              # m de subida a cada AMOSTRA_DA_ESTRADA (2 m) = 14 %
const FUNDO := -1.3
const DECK := 0.6
const PIER := "dock_long"
const SOLO_AUTO := 0                    # automático: rocha no íngreme, grama no resto
const SOLO_TERRA := 2
const SOLO_AREIA := 3
const SOLO_ROCHA := 4
const SOLO_MATA := 5
const SOLO_ESTRADA := 7
const SOLO_CALCADA := 8
const SOLO_NEVE := 9
const SOLO_DESERTO := 6              # (antes "leito", sem uso) areia de duna no topo — Alabasta

# ---------------------------------------------------------------- configuração da ilha (preenchida em `_configurar`)
var nome := "ILHA"                      # nas mensagens
var prefixo := "xx_"
var prefixos_antigos: Array = []        # peças de versões antigas da mesma ilha que também saem
var base_id := ""
var grupo := ""
var semente := 1
var centro := Vector2.ZERO
var meia := 256.0
var largura_trilha := 3.0               # MEIA largura da estrada
var recorte := 55.0                     # até quanto (m) o mar entra pela borda da placa
## Costas inteiras [centro local, raio]: a do cais e a do meio da borda OESTE (chegada de toda ilha, `ModoHistoria._ponto_de_chegada`).
var costas_fixas: Array = []
## Morros [centro local, raio, altura]; os `morros_de_mata` primeiros pintam mata onde passam de 3 m.
var morros: Array = []
var morros_de_mata := 0
## Zonas: centro, raio da área plana, construções [modelo, largura (0 = natural), deslocamento, giro], personagens [modelo, qtd], "solo".
var zonas: Dictionary = {}
var hub := ""
var zona_do_cais := ""                  # NPCs desta zona olham para o mar (sul)
## Estradas: pontos de controle de cada curva; a 1ª começa na borda sul (o píer sai do 1º ponto).
var caminhos: Array = []
## Modelos cujo z = 0 é o CHÃO EXTERNO (scripts Blender próprios, embasamento enterrado): vão ao chão médio da pegada.
var prefixos_chao_externo: Array = ["dawn_", "vila_"]
## [espécie (sem prefixo), centro local, tamanho (x, z), quantos]
var areas_de_animais: Array = []
var prefixo_animal := "dawn_animal_"
## Nome do arquivo anexo do mapa onde as peças da ilha moram ("" = no arquivo principal). Ver `MapaArquivo` (ANEXOS).
var anexo := ""

# ---------------------------------------------------------------- estado
var pontos := 0
var H := PackedFloat32Array()
var S := PackedByteArray()
var D_trilha := PackedFloat32Array()
var ruido := FastNoiseLite.new()
var ruido_fino := FastNoiseLite.new()
var rng := RandomNumberGenerator.new()
var trilhas: Array = []
var estradas: Array[PackedVector2Array] = []
var _baldes := {}
var tamanho_y := 0.0
## Navio-ilha em mar aberto (Baratie, 23/12/2026): fundo mais baixo que o das ilhas, para caber o casco dos barcos. As demais usam as constantes.
var base_dos_blocos := BASE_DOS_BLOCOS
var fundo_do_mar := FUNDO
var blocos := {}
var _relevo_visivel: RelevoEmBlocos
var contagem := {}


# ================================================================ GANCHOS (sobrescrever)
func _configurar() -> void:
	pass


## Peça de fora do prefixo que também sai do mapa (ex.: a ilha antiga do Mine Piece no mesmo lugar).
func _remover_peca(_id: String) -> bool:
	return false


## Grupo de fora do prefixo que também sai.
func _remover_grupo(_id: String) -> bool:
	return false


## Somado ao relevo bruto (platôs, vales).
## A última palavra sobre a altura (depois de zonas e morros): um navio-ilha troca o relevo inteiro por um platô sob o convés.
func _altura_final(_l: Vector2, h: float) -> float:
	return h


## Gancho: pontos que são canal (a terra pode descer abaixo do mar). Padrão: nenhum.
func _e_canal(_l: Vector2) -> bool:
	return false


func _altura_extra(_l: Vector2) -> float:
	return 0.0


## Solo da estrada naquele ponto (terra batida por padrão).
func _solo_da_estrada(_l: Vector2) -> int:
	return SOLO_ESTRADA


## Solo fora de estrada, praia e zona; −1 = o padrão (mata nos morros de mata, automático no resto).
func _solo_especial(_l: Vector2) -> int:
	return -1


## Peças próprias da ilha (muros, adereços). `novas` = o que já foi gerado (blocos, píer, construções).
func _pecas_proprias(_bib: BibliotecaDeModelos, _novas: Array[Dictionary]) -> Array[Dictionary]:
	return []


## Modelos usados pelas peças próprias (conferidos na loja antes de gerar).
func _modelos_proprios() -> Array:
	return []


## Subgrupos próprios (além de relevo, praia, porto, construcoes, personagens, animais), sem o prefixo.
func _grupos_proprios() -> Array:
	return []


# ================================================================ EXECUÇÃO
func _initialize() -> void:
	_configurar()
	pontos = int(2.0 * meia / PASSO) + 1
	_executar.call_deferred()


func _executar() -> void:
	var saida := MAPA
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			saida = a.trim_prefix("--saida=")
	var original := FileAccess.get_file_as_string(MAPA)
	var lido := MapaArquivo.carregar(MAPA)
	if not lido["ok"]:
		push_error("mapa inválido: " + "; ".join(lido["erros"]))
		quit(1)
		return
	var bib := BibliotecaDeModelos.padrao()
	var faltam: Array = []
	var usados: Array = [PIER] + _modelos_proprios()
	for z: Dictionary in zonas.values():
		for c in z["construcoes"]:
			usados.append(c[0])
		for p in z["personagens"]:
			usados.append(p[0])
	for id in usados:
		if not bib.tem(str(id)) and not faltam.has(id):
			faltam.append(id)
	if not faltam.is_empty():
		push_error("falta na loja: %s" % str(faltam))
		quit(1)
		return
	var mapa: Dictionary = lido["mapa"]
	var pecas: Array = []
	var trocadas := 0
	var removidas := 0
	for p: Dictionary in mapa["pecas"]:
		var id := String(p["id"])
		if id.begins_with(prefixo) or id == base_id or prefixos_antigos.any(func(x: String) -> bool: return id.begins_with(x)):
			trocadas += 1
			continue
		if _remover_peca(id) or _remover_peca(String(p.get("grupo", ""))):
			removidas += 1
			continue
		pecas.append(p)
	for p: Dictionary in pecas:
		if p["tipo"] != "terreno":
			continue
		if String(p["id"]).begins_with("bt_"):
			continue                                  # o Baratie tem fundo próprio
		var t: Vector3 = p["tamanho"]
		if tamanho_y == 0.0:
			tamanho_y = t.y
		if not is_equal_approx(t.y, tamanho_y) or not is_equal_approx(p["posicao"].y - t.y * 0.5, BASE_DOS_BLOCOS):
			push_error("blocos de terreno com fundo/altura diferentes (%s)" % p["id"])
			quit(1)
			return
	if tamanho_y == 0.0:
		push_error("o mapa não tem relevo: gere a ilha inicial antes")
		quit(1)
		return

	var t0 := Time.get_ticks_msec()
	_preparar()
	_relevo()
	var novas: Array[Dictionary] = []
	novas.append({"id": base_id, "tipo": "caixa", "grupo": grupo, "posicao": Vector3(centro.x, -1.98 if recorte > 0.0 else -1.0, centro.y),     # costa recortada: placa sob as ondas
		"rotacao_graus": Vector3.ZERO, "tamanho": Vector3(meia * 2.0, 2.0, meia * 2.0), "cor": Color("#e3cf93") if recorte > 0.0 else Color("#41a05d"),     # com a costa recortada a placa aparece no mar: areia
		"material": "grade", "grade_celula": 4.0, "colisao": true})
	novas.append_array(_blocos_de_terreno())
	novas.append_array(_anel_de_praia())
	novas.append(_pier(bib))
	novas.append_array(_construcoes(bib))
	_conferir_estradas(novas)
	novas.append_array(_pecas_proprias(bib, novas))
	novas.append_array(_personagens(bib))
	novas.append_array(_animais(bib))
	if not anexo.is_empty():
		for p: Dictionary in novas:
			p["anexo"] = anexo
	pecas.append_array(novas)

	var grupos: Array = []
	var meus := {grupo: ""}
	for g in ["relevo", "praia", "porto", "construcoes", "personagens", "animais"] + _grupos_proprios():
		meus[prefixo + str(g)] = grupo
	for g: Dictionary in mapa["grupos"]:
		var gid := String(g["id"])
		if meus.has(gid) or prefixos_antigos.any(func(x: String) -> bool: return gid.begins_with(x)) or _remover_grupo(gid):
			continue
		grupos.append(g)
	for id in meus:
		var g := {"id": id, "pai": meus[id]}
		if not anexo.is_empty():
			g["anexo"] = anexo
		grupos.append(g)
	mapa["grupos"] = grupos
	mapa["pecas"] = pecas
	var validado := MapaArquivo.validar(_cru(mapa), MapaArquivo.TETO_JUNTO)
	if not validado["ok"]:
		push_error("mapa gerado não valida: %s" % str(validado["erros"]).left(600))
		quit(1)
		return
	if saida == MAPA:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(BACKUPS))
		var copia := BACKUPS.path_join("baseplate_antes_%s_%s.json" % [prefixo.trim_suffix("_"), original.sha256_text().left(12)])
		if not FileAccess.file_exists(copia):
			var f := FileAccess.open(copia, FileAccess.WRITE)
			f.store_string(original)
			f.close()
		print("COPIA ", copia)
		if FileAccess.get_file_as_string(MAPA) != original:
			print("%s recusado: o mapa mudou durante a execução — mapa NÃO gravado" % nome)
			quit(1)
			return
	var err := MapaArquivo.salvar(saida, validado["mapa"])
	print("%s %d peças (trocadas %d, removidas %d) ms=%d -> %s (%s)" % [nome, novas.size(), trocadas, removidas,
		Time.get_ticks_msec() - t0, saida, error_string(err)])
	for k in contagem:
		print("  %-18s %s" % [k, str(contagem[k])])
	quit(0 if err == OK else 1)


func _cru(mapa: Dictionary) -> Dictionary:
	return JSON.parse_string(MapaArquivo.para_texto({"nome": mapa["nome"], "spawn": mapa["spawn"],
		"pecas": mapa["pecas"], "grupos": mapa["grupos"]}))


# ================================================================ RELEVO
func _preparar() -> void:
	rng.seed = semente
	ruido.seed = semente
	ruido.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ruido.frequency = 1.0 / 90.0
	ruido_fino.seed = semente + 1
	ruido_fino.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ruido_fino.frequency = 1.0 / 26.0
	estradas.clear()
	for c: Array in caminhos:
		var e := curva_da_estrada(c)
		estradas.append(e)
		for k in e.size() - 1:
			_guardar_segmento(e[k], e[k + 1])


## A curva de uma estrada (Catmull-Rom: passa pelos pontos de controle), amostrada a cada AMOSTRA_DA_ESTRADA.
static func curva_da_estrada(c: Array) -> PackedVector2Array:
	var curva := Curve2D.new()
	for k in c.size():
		var ant: Vector2 = c[maxi(k - 1, 0)]
		var seg: Vector2 = c[mini(k + 1, c.size() - 1)]
		var t := (seg - ant) * 0.25 if k > 0 and k < c.size() - 1 else Vector2.ZERO
		curva.add_point(c[k], -t, t)
	return curva.tessellate_even_length(6, AMOSTRA_DA_ESTRADA)


func _guardar_segmento(a: Vector2, b: Vector2) -> void:
	var i := trilhas.size()
	trilhas.append([a, b])
	var m := largura_trilha + BORDA_DA_ESTRADA
	var lo := Vector2i(floori((minf(a.x, b.x) - m) / BALDE), floori((minf(a.y, b.y) - m) / BALDE))
	var hi := Vector2i(floori((maxf(a.x, b.x) + m) / BALDE), floori((maxf(a.y, b.y) + m) / BALDE))
	for bx in range(lo.x, hi.x + 1):
		for by in range(lo.y, hi.y + 1):
			var chave := Vector2i(bx, by)
			if not _baldes.has(chave):
				_baldes[chave] = []
			(_baldes[chave] as Array).append(i)


## [distância à estrada mais perto, índice do segmento] (INF/−1 se nenhuma passa perto).
func _perto_da_estrada(l: Vector2) -> Array:
	var melhor := INF
	var qual := -1
	for i: int in _baldes.get(Vector2i(floori(l.x / BALDE), floori(l.y / BALDE)), []):
		var d := _dist_segmento(l, trilhas[i][0], trilhas[i][1])
		if d < melhor:
			melhor = d
			qual = i
	return [melhor, qual]


func _relevo() -> void:
	H.resize(pontos * pontos)
	D_trilha.resize(pontos * pontos)
	for j in pontos:
		for i in pontos:
			var l := _local(i, j)
			var idx := j * pontos + i
			var h := _altura_bruta(l)
			for z: Dictionary in zonas.values():             # áreas planas das zonas, com borda suave
				var c: Vector2 = z["centro"]
				var r: float = z["raio"]
				h = lerpf(maxf(_altura_bruta(c), 1.0), h, smoothstep(r * 1.05, r * 1.6, l.distance_to(c)))
			if _e_canal(l):                                   # canais cavam por cima do achatamento das zonas
				h = -1.5
			D_trilha[idx] = float(_perto_da_estrada(l)[0])
			H[idx] = clampf(_altura_final(l, h), fundo_do_mar, tamanho_y - 1.0 + base_dos_blocos)
	_aplainar_estradas()
	_pintar_solo()


## O leito de cada estrada: a altura ao longo da curva, suavizada e com rampa máxima; o terreno é puxado para ele até a borda.
func _aplainar_estradas() -> void:
	var leito := PackedFloat32Array()
	leito.resize(trilhas.size())
	var leito_fim := PackedFloat32Array()
	leito_fim.resize(trilhas.size())
	var i0 := 0
	for e in estradas:
		var bruto := PackedFloat32Array()
		var preso := []                          # ponto em cima de uma estrada ANTERIOR: fica na altura dela (cruzamento sem degrau)
		for p in e:
			bruto.append(_altura_da_grade(p))
			preso.append(_leito_anterior(p, i0, leito))
		var alvo := PackedFloat32Array()
		for k in e.size():
			if preso[k] != null:
				alvo.append(float(preso[k]))
				continue
			var soma := 0.0
			var n := 0
			for d in range(-SUAVIZAR_ESTRADA, SUAVIZAR_ESTRADA + 1):
				soma += bruto[clampi(k + d, 0, e.size() - 1)]
				n += 1
			alvo.append(maxf(soma / n, 0.3))
		_limitar_rampa(alvo, preso)
		for k in e.size() - 1:
			leito[i0 + k] = alvo[k]
			leito_fim[i0 + k] = alvo[k + 1]
		i0 += e.size() - 1
	for j in pontos:
		for i in pontos:
			var idx := j * pontos + i
			var d := D_trilha[idx]
			if d > largura_trilha + BORDA_DA_ESTRADA:
				continue
			var perto: Array = _perto_da_estrada(_local(i, j))
			if int(perto[1]) < 0:
				continue
			var si := int(perto[1])
			var sa: Vector2 = trilhas[si][0]
			var sb: Vector2 = trilhas[si][1]
			var ab := sb - sa
			var t := clampf((_local(i, j) - sa).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
			H[idx] = lerpf(lerpf(leito[si], leito_fim[si], t), H[idx], smoothstep(largura_trilha, largura_trilha + BORDA_DA_ESTRADA, d))


func _leito_anterior(p: Vector2, ate: int, leito: PackedFloat32Array) -> Variant:
	var melhor := largura_trilha
	var valor: Variant = null
	for i: int in _baldes.get(Vector2i(floori(p.x / BALDE), floori(p.y / BALDE)), []):
		if i >= ate:
			continue
		var d := _dist_segmento(p, trilhas[i][0], trilhas[i][1])
		if d < melhor:
			melhor = d
			valor = leito[i]
	return valor


## Uma passada para a frente e outra para trás, cada uma prendendo o ponto a ±RAMPA_MAXIMA do vizinho; a média respeita o limite.
func _limitar_rampa(alvo: PackedFloat32Array, preso: Array) -> void:
	var n := alvo.size()
	var ida := alvo.duplicate()
	var volta := alvo.duplicate()
	for k in range(1, n):
		if preso[k] == null:
			ida[k] = clampf(ida[k], ida[k - 1] - RAMPA_MAXIMA, ida[k - 1] + RAMPA_MAXIMA)
	for k in range(n - 2, -1, -1):
		if preso[k] == null:
			volta[k] = clampf(volta[k], volta[k + 1] - RAMPA_MAXIMA, volta[k + 1] + RAMPA_MAXIMA)
	for k in n:
		if preso[k] == null:
			alvo[k] = (ida[k] + volta[k]) * 0.5


func _altura_da_grade(l: Vector2) -> float:
	var i := clampi(roundi((l.x + meia) / PASSO), 0, pontos - 1)
	var j := clampi(roundi((l.y + meia) / PASSO), 0, pontos - 1)
	return H[j * pontos + i]


func _dist_segmento(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _local(i: int, j: int) -> Vector2:
	return Vector2(-meia + i * PASSO, -meia + j * PASSO)


func _borda(l: Vector2) -> float:
	return minf(meia - absf(l.x), meia - absf(l.y))


## Distância até a COSTA: a borda da placa menos o recorte do mar (ruído largo), que some perto das costas fixas.
func _costa(l: Vector2) -> float:
	var n := ruido.get_noise_2d(l.x * 0.7 + 400.0, l.y * 0.7) * 0.5 + 0.5
	var protegido := 1.0
	for c: Array in costas_fixas:
		protegido = minf(protegido, smoothstep(float(c[1]) * 0.6, float(c[1]), l.distance_to(c[0])))
	return _borda(l) - recorte * n * protegido


## Quanto dos morros de mata há no ponto.
func _monte(l: Vector2) -> float:
	var h := 0.0
	for k in mini(morros_de_mata, morros.size()):
		var m: Array = morros[k]
		var d := l.distance_to(m[0]) * (1.0 + 0.25 * ruido_fino.get_noise_2dv(l))
		h += float(m[2]) * (1.0 - smoothstep(0.0, float(m[1]), d))
	return h


func _altura_bruta(l: Vector2) -> float:
	var h := 1.2 + 1.8 * (ruido.get_noise_2dv(l) * 0.5 + 0.5)
	for m in morros:
		var d := l.distance_to(m[0]) * (1.0 + 0.25 * ruido_fino.get_noise_2dv(l))
		h += float(m[2]) * (1.0 - smoothstep(0.0, float(m[1]), d))
	h += _altura_extra(l)
	var costa := _costa(l)
	var y := lerpf(fundo_do_mar, h, smoothstep(-8.0, COSTA, costa))
	return maxf(y, 0.04) if costa >= 0.0 and not _e_canal(l) else y      # terra fica sempre seca (o mar é −0,65), salvo canais


func _pintar_solo() -> void:
	var n := pontos - 1
	S.resize(n * n)
	var conta := {}
	for j in n:
		for i in n:
			var l := _local(i, j) + Vector2(PASSO, PASSO) * 0.5
			var d_trilha := (D_trilha[j * pontos + i] + D_trilha[(j + 1) * pontos + i + 1]) * 0.5
			var codigo := SOLO_AUTO
			var zona := ""
			for zid in zonas:
				if l.distance_to(zonas[zid]["centro"]) < float(zonas[zid]["raio"]):
					zona = zid
			var especial := _solo_especial(l)
			if d_trilha < largura_trilha and _costa(l) > 0.0:
				codigo = _solo_da_estrada(l)
			elif _costa(l) < 6.0 + 3.0 * (ruido_fino.get_noise_2dv(l) * 0.5 + 0.5):
				codigo = SOLO_AREIA
			elif zona != "":
				codigo = int(zonas[zona].get("solo", SOLO_TERRA))
			elif especial >= 0:
				codigo = especial
			elif _monte(l) > 3.0:
				codigo = SOLO_MATA
			S[j * n + i] = codigo
			conta[codigo] = int(conta.get(codigo, 0)) + 1
	contagem["solo (células)"] = conta


func _fracao(h: float) -> int:
	return clampi(int(round((h - base_dos_blocos) / tamanho_y * TerrenoDoMapa.ESCALA)), 0, TerrenoDoMapa.ESCALA)


# ================================================================ BLOCOS
func _blocos_de_terreno() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var por_lado := int(2.0 * meia / BLOCO)
	for tj in por_lado:
		for ti in por_lado:
			var alturas := PackedInt32Array()
			alturas.resize((CELULAS + 1) * (CELULAS + 1))
			for j in CELULAS + 1:
				for i in CELULAS + 1:
					alturas[j * (CELULAS + 1) + i] = _fracao(H[(tj * CELULAS + j) * pontos + (ti * CELULAS + i)])
			var solo := PackedByteArray()
			solo.resize(CELULAS * CELULAS)
			for j in CELULAS:
				for i in CELULAS:
					solo[j * CELULAS + i] = S[(tj * CELULAS + j) * (pontos - 1) + ti * CELULAS + i]
			var p := {"id": "%srelevo_%d_%d" % [prefixo, ti, tj], "tipo": "terreno", "grupo": prefixo + "relevo",
				"posicao": Vector3(centro.x - meia + (ti + 0.5) * BLOCO, base_dos_blocos + tamanho_y * 0.5,
					centro.y - meia + (tj + 0.5) * BLOCO),
				"rotacao_graus": Vector3.ZERO, "tamanho": Vector3(BLOCO, tamanho_y, BLOCO),
				"cor": Color.WHITE, "material": "liso", "grade_celula": 4.0, "colisao": true,
				"relevo": {"celulas": CELULAS, "alturas": alturas, "solo": solo, "agua": PackedInt32Array()}}
			lista.append(p)
			blocos["%d_%d" % [ti, tj]] = p
	contagem["blocos"] = lista.size()
	return lista


## Y do mundo do chão como a MALHA desenha.
func _chao(l: Vector2) -> float:
	var ti := clampi(int(floor((l.x + meia) / BLOCO)), 0, int(2.0 * meia / BLOCO) - 1)
	var tj := clampi(int(floor((l.y + meia) / BLOCO)), 0, int(2.0 * meia / BLOCO) - 1)
	var p: Dictionary = blocos["%d_%d" % [ti, tj]]
	var pos: Vector3 = p["posicao"]
	var y := TerrenoDoMapa.altura_local(p["relevo"], p["tamanho"], clampf(centro.x + l.x - pos.x, -BLOCO * 0.5, BLOCO * 0.5),
		clampf(centro.y + l.y - pos.z, -BLOCO * 0.5, BLOCO * 0.5))
	return pos.y + y


## Y do chão VISÍVEL no jogo (o relevo refeito em meios blocos de 0,44 m, `RelevoEmBlocos`, a mesma função do jogo).
func _chao_visivel(l: Vector2) -> float:
	if _relevo_visivel == null:
		_relevo_visivel = RelevoEmBlocos.de_pecas(blocos.values())
	var y := _relevo_visivel.altura(centro.x + l.x, centro.y + l.y)
	return _chao(l) if is_nan(y) else y


func _chao_medio(c: Vector2, m: Vector2) -> float:
	var soma := 0.0
	for dx in [-1.0, 0.0, 1.0]:
		for dz in [-1.0, 0.0, 1.0]:
			soma += _chao_visivel(c + Vector2(dx * m.x, dz * m.y))
	return soma / 9.0


func _chao_minimo(c: Vector2, m: Vector2) -> float:
	var y := INF
	for dx in [-1.0, 0.0, 1.0]:
		for dz in [-1.0, 0.0, 1.0]:
			y = minf(y, _chao(c + Vector2(dx * m.x, dz * m.y)))
	return y


func _anel_de_praia() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var por_lado := int(2.0 * meia / BLOCO)
	var w := LARGURA_PRAIA
	var faixas: Array = []
	for k in por_lado:
		var ao_longo := -meia + (k + 0.5) * BLOCO
		faixas.append([Vector2(meia + w * 0.5, ao_longo), Vector2(w, BLOCO)])
		faixas.append([Vector2(-meia - w * 0.5, ao_longo), Vector2(w, BLOCO)])
		faixas.append([Vector2(ao_longo, -meia - w * 0.5), Vector2(BLOCO, w)])
		faixas.append([Vector2(ao_longo, meia + w * 0.5), Vector2(BLOCO, w)])
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			faixas.append([Vector2(sx * (meia + w * 0.5), sz * (meia + w * 0.5)), Vector2(w, w)])
	for f in faixas:
		var c: Vector2 = f[0]
		var t: Vector2 = f[1]
		var alturas := PackedInt32Array()
		alturas.resize((CELULAS + 1) * (CELULAS + 1))
		for j in CELULAS + 1:
			for i in CELULAS + 1:
				var l := Vector2(c.x + (float(i) / CELULAS - 0.5) * t.x, c.y + (float(j) / CELULAS - 0.5) * t.y)
				alturas[j * (CELULAS + 1) + i] = _fracao(_altura_praia(l))
		var solo := PackedByteArray()
		solo.resize(CELULAS * CELULAS)
		solo.fill(SOLO_AREIA)
		lista.append({"id": "%spraia_%d" % [prefixo, lista.size()], "tipo": "terreno", "grupo": prefixo + "praia",
			"posicao": Vector3(centro.x + c.x, base_dos_blocos + tamanho_y * 0.5, centro.y + c.y),
			"rotacao_graus": Vector3.ZERO, "tamanho": Vector3(t.x, tamanho_y, t.y), "cor": Color.WHITE,
			"material": "liso", "grade_celula": 4.0, "colisao": true,
			"relevo": {"celulas": CELULAS, "alturas": alturas, "solo": solo, "agua": PackedInt32Array()}})
	contagem["praia"] = lista.size()
	return lista


func _altura_praia(l: Vector2) -> float:
	var b := Vector2(clampf(l.x, -meia, meia), clampf(l.y, -meia, meia))
	var borda := H[int(round((b.y + meia) / PASSO)) * pontos + int(round((b.x + meia) / PASSO))]
	var d := l.distance_to(b)
	if d <= 0.0:
		return borda
	var alcance := LARGURA_PRAIA * (0.75 + 0.35 * (ruido.get_noise_2d(l.x * 2.0, l.y * 2.0) * 0.5 + 0.5))
	return lerpf(borda, fundo_do_mar, smoothstep(0.0, alcance, d))


## Píer na costa sul, na ponta da 1ª estrada.
func _pier(bib: BibliotecaDeModelos) -> Dictionary:
	var t := bib.tamanho_padrao(PIER)
	var topo_deck := t.y - 2.14
	var x: float = (caminhos[0][0] as Vector2).x
	var z := centro.y + meia + t.z * 0.5 + 2.0
	return {"id": prefixo + "pier", "tipo": "modelo", "modelo": PIER, "grupo": prefixo + "porto",
		"posicao": Vector3(centro.x + x, DECK - topo_deck + t.y * 0.5, z), "rotacao_graus": Vector3(0, 180, 0),
		"tamanho": t, "cor": Color.WHITE, "material": "liso", "grade_celula": 4.0, "colisao": true}


# ================================================================ ZONAS
func _modelo(bib: BibliotecaDeModelos, id: String, modelo: String, grp: String, l: Vector2, largura: float, giro: float,
		colisao := true) -> Dictionary:
	var base := bib.tamanho_padrao(modelo)
	var t := base * (largura / maxf(base.x, 0.01)) if largura > 0.0 else base
	var y_centro: float
	if prefixos_chao_externo.any(func(x: String) -> bool: return modelo.begins_with(x)):
		# z = 0 do Blender é o CHÃO EXTERNO; o embasamento desce enterrado (regra da Vila Inicial e da Dawn): origem no chão MÉDIO da pegada.
		var escala := t.x / maxf(base.x, 0.01)
		y_centro = _chao_medio(l, Vector2(t.x, t.z) * 0.35) + float((bib.info(modelo)["centro"] as Vector3).y) * escala
	else:
		y_centro = _chao_minimo(l, Vector2(t.x, t.z) * 0.4) - 0.15 + t.y * 0.5
	return {"id": id, "tipo": "modelo", "modelo": modelo, "grupo": grp,
		"posicao": Vector3(centro.x + l.x, y_centro, centro.y + l.y), "rotacao_graus": Vector3(0, giro, 0),
		"tamanho": t, "cor": Color.WHITE, "material": "liso", "grade_celula": 4.0, "colisao": colisao}


func _construcoes(bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for zid in zonas:
		var z: Dictionary = zonas[zid]
		for k in z["construcoes"].size():
			var c: Array = z["construcoes"][k]
			lista.append(_modelo(bib, "%sconstrucao_%s_%d" % [prefixo, zid, k], str(c[0]), prefixo + "construcoes",
				z["centro"] + (c[2] as Vector2), float(c[1]), float(c[3])))
	contagem["construções"] = lista.size()
	return lista


## Aviso (não trava): estrada que passa por dentro da pegada de uma construção.
func _conferir_estradas(novas: Array[Dictionary]) -> void:
	var cortes := 0
	for p: Dictionary in novas:
		if not str(p["id"]).begins_with(prefixo + "construcao_"):
			continue
		var pos: Vector3 = p["posicao"]
		var t: Vector3 = p["tamanho"]
		var giro := deg_to_rad((p["rotacao_graus"] as Vector3).y)
		var c := Vector2(pos.x - centro.x, pos.z - centro.y)
		for e in estradas:
			var corta := false
			for q in e:
				var r := (q - c).rotated(giro)
				if absf(r.x) < t.x * 0.5 + largura_trilha - 0.5 and absf(r.y) < t.z * 0.5 + largura_trilha - 0.5:
					corta = true
					break
			if corta:
				print("ESTRADA_CORTA ", p["id"], " ", p.get("modelo"))
				cortes += 1
				break
	contagem["estrada cortando construção"] = cortes


## NPCs em leque na zona, de frente para o hub (na zona do cais, de frente para o mar).
func _personagens(bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var c_hub: Vector2 = zonas[hub]["centro"] if zonas.has(hub) else Vector2.ZERO
	for zid in zonas:
		var z: Dictionary = zonas[zid]
		var c: Vector2 = z["centro"]
		var chegada := (c_hub - c).normalized() if zid != hub else Vector2(0, 1)
		if zid == zona_do_cais:
			chegada = Vector2(0, 1)
		var lado := Vector2(-chegada.y, chegada.x)
		var yaw := rad_to_deg(atan2(-chegada.x, -chegada.y))
		var todos: Array[String] = []
		for p in z["personagens"]:
			for n in int(p[1]):
				todos.append(str(p[0]))
		for k in todos.size():
			var modelo := todos[k]
			var l := c + chegada * 4.0 + lado * ((k - (todos.size() - 1) * 0.5) * 3.0)
			var t := bib.tamanho_padrao(modelo)
			lista.append({"id": "%spersonagem_%s_%d" % [prefixo, zid, k], "tipo": "modelo", "modelo": modelo,
				"grupo": prefixo + "personagens", "posicao": Vector3(centro.x + l.x, _chao(l) + t.y * 0.5 + 0.02, centro.y + l.y),
				"rotacao_graus": Vector3(0, yaw, 0), "tamanho": t, "cor": Color.WHITE, "material": "liso",
				"grade_celula": 4.0, "colisao": false})
	contagem["personagens"] = lista.size()
	return lista


func _animais(bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for k in areas_de_animais.size():
		var a: Array = areas_de_animais[k]
		var especie := prefixo_animal + str(a[0])
		if not bib.tem(especie):
			push_error("animal fora da loja: " + especie)
			continue
		var l: Vector2 = a[1]
		var t: Vector2 = a[2]
		lista.append({"id": "%sanimais_%d_%s" % [prefixo, k, a[0]], "tipo": "area_animais", "grupo": prefixo + "animais",
			"posicao": Vector3(centro.x + l.x, _chao(l) + 3.0, centro.y + l.y), "rotacao_graus": Vector3.ZERO,
			"tamanho": Vector3(t.x, 6.8, t.y), "cor": Color("#40f0a8"), "material": "liso", "colisao": false,
			"especie": especie, "quantidade": int(a[3])})
	contagem["animais"] = lista.size()
	return lista
