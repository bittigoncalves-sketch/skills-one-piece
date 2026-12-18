class_name ArcoDoMorgan
extends ArcoDeIlha
# ============================================================================
#  SHELLS TOWN — O ARCO DO CAPITÃO MORGAN (fase B, 04/12/2026; docs/SHELLS_TOWN_PLANO.md). Mangá cap. 2–7.
#
#  Cinco missões em cadeia, todas na ilha `ilha_marinha_153` (missoes.gd):
#    1. `o_cacador_preso` (Coby, no cais)      — E na CRUZ do pátio: o Zoro amarrado, há semanas sem comer        → conta `ver_o_zoro`
#    2. `os_bolinhos_da_rika` (Rika, na praça) — E na cruz: os bolinhos de arroz; o Helmeppo aparece e pisa neles → `bolinhos_ao_zoro`
#    3. `as_espadas_do_zoro` (mãe da Rika)     — chegando à base, nascem o HELMEPPO (chefe pequeno) e marinheiros (facção "raid:" = hostis);
#                                                 o Helmeppo caído conta `espadas_do_zoro` (as 3 espadas estavam com ele)
#    4. `o_capitao_morgan` (Coby)              — E na cruz: soltar o Zoro e devolver as espadas → nasce o CAPITÃO MORGAN "Mão de Machado"
#                                                 com marinheiros; o Morgan caído conta `capitao_morgan`
#    5. `a_despedida_do_coby` (mãe da Rika)    — E na ponta do píer: o Coby fica para ser marinheiro, a base saúda    → `despedida_do_coby`
#
#  O Zoro é CENÁRIO (o modelo do mod diante de uma cruz de madeira), não NPC: amarrado até ser solto na missão 4, de pé ao lado da cruz
#  depois. Os inimigos usam a IA do mod (`PersonagemMinePiece`, decisão do dono: habilidades do mod, fiéis); não renascem e somem se o
#  jogador se afasta (`DESISTE`), e na volta nascem os que faltam. Nada disso é salvo além do estado das missões.
#  As cenas são `CenaCinematografica` com legendas que contam o momento do mangá (texto nosso, não a fala original).
#  GATILHO: modelos próprios (folhas do Codex) para o Zoro amarrado, a cruz, a estátua do Morgan e o Coby → trocar os do mod aqui.
# ============================================================================

const CENTRO := Vector3(3000, 0, -800)            # centro da placa (gerar_ilha_shells_town.gd)
const CRUZ := Vector2(-48, -92)                   # pátio de execução (local), dentro do muro
const BASE := Vector2(0, -100)                    # pátio diante do quartel (local): onde os inimigos nascem
const CHEGADA := 42.0
const DESISTE := 140.0
const FACCAO := "raid:marinha_morgan"
const M1 := "o_cacador_preso"
const M2 := "os_bolinhos_da_rika"
const M3 := "as_espadas_do_zoro"
const M4 := "o_capitao_morgan"
const M5 := "a_despedida_do_coby"
## Calibração (04/12/2026): o jogador chega aqui no nível 8–10 (61 mil de XP só em missões até a partida da Dawn); no 8 o soco tira ~13
## (2 + bônus físico 24, × 0,5 da campanha). Helmeppo ×4 = 80 (~6 socos, igual ao Porchemy; no mangá ele é fraco); Morgan ×4,5 = 360 (~28 socos).
## Chefe fica FORA do `NivelDosInimigos` (os marinheiros não): a mesma regra, +15 % de vida por nível acima de `nivel_de_referencia` (base).
const VIDA_HELMEPPO := 4.0                        # × a ficha do mod (20)
const VIDA_MORGAN := 4.5                          # × a ficha do mod (80, já chefe)
const NIVEL_DE_REFERENCIA := 8                    # (= o padrão da base)
const MARINHEIROS_M3 := 5
const MARINHEIROS_M4 := 6
## A estátua do Morgan (cap. 5–6: o Luffy a derruba): `st_estatua_morgan` (folha do Codex, tools/blender/construcoes_shells_town.py),
## 10,4 m, diante do quartel. De pé até o Morgan cair; depois, tombada.
const ESTATUA := Vector2(22, -78)
## Caída: de bruços (giro +90° em X = a frente para baixo), o pé junto do pedestal (meia-largura 2,9 m) e o peito a 0,9 m do chão.
const CORPO_CAIDO_POSICAO := Vector3(0, 0.9, 3.0)
const CORPO_CAIDO_GIRO := Vector3(deg_to_rad(90.0), 0, deg_to_rad(8.0))

var cruz: Node3D                                  # o ponto da cruz (o chão é medido por raio)
var ponta_do_pier: Vector3
## O BAR (09/12/2026): `st_bar`, porta para leste (+X). Cutscene da prisão do Zoro: E diante da porta, com a missão 1 aceita (1× por sessão; opcional).
var bar := Vector3.ZERO
var bar_visto := false
const ALCANCE_DO_BAR := 5.0
const PORTA_DO_BAR := Vector3(4.2, 0, 0)
const PISO_DO_BAR := -4.35                         # piso interno em relação à origem da peça `st_bar` (centro do modelo a +4,65 m, piso 0,3 m)
var zoro_solto := false                           # nesta sessão (missão 4): o Morgan só aparece depois de soltar o Zoro
var _zoro: TripulanteHumano
## Amarrado: os braços abertos na trave (2,5 m) pedem os pés presos acima da base, rente à frente do poste.
const ZORO_NA_CRUZ := Vector3(0, 0.95, 0.3)      # 0,6 deixava os braços 0,35 m abaixo da trave (vitrine de 05/12)
var _madeira: Node3D
var estatua: Node3D
var estatua_caida := false
var _marcador_pier: Node3D
var _marcador_base: Node3D


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	cruz = Node3D.new()
	cruz.name = "CruzDoZoro"
	add_child(cruz)
	cruz.position = CENTRO + Vector3(CRUZ.x, 40.0, CRUZ.y)
	cruz.set_meta("chao_medido", false)
	ponta_do_pier = CENTRO + Vector3(20, 2.7, 280)
	for p: Dictionary in pecas:
		if str(p.get("modelo", "")) == "st_bar":
			bar = p["posicao"]
		if str(p.get("id", "")) == "st_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			ponta_do_pier = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + t.z * 0.5 - 1.5)
	_marcador_pier = Node3D.new()
	_marcador_pier.name = "PontaDoPier"
	add_child(_marcador_pier)
	_marcador_pier.position = ponta_do_pier             # fora da árvore: local = mundo
	_marcador_base = Node3D.new()
	_marcador_base.name = "PatioDoQuartel"
	add_child(_marcador_base)
	_marcador_base.position = CENTRO + Vector3(BASE.x, 9.0, BASE.y)


func _ready() -> void:
	name = "ArcoDoMorgan"
	super()


func _process(_delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if not bool(cruz.get_meta("chao_medido")) and _plano(j.global_position).distance_to(_plano(cruz.global_position)) < 90.0:
		_medir_chao()
	_cuidar_da_entrada_do_zoro()
	_cuidar_do_zoro()
	_cuidar_da_estatua()
	# Um marcador por ponto (o `Marcador` guarda UMA missão por nó): escolhe qual missão aponta para cá e apaga as outras.
	var na_cruz := ""
	if _aceita(M1):
		na_cruz = M1
	elif _aceita(M2):
		na_cruz = M2
	elif _aceita(M4) and not zoro_solto:
		na_cruz = M4
	for m in [M1, M2, M4]:
		Marcador.marcar(cruz, m, 2.6, m == na_cruz and not cena.rodando())
	var luta := M3 if _aceita(M3) else (M4 if _aceita(M4) and zoro_solto else "")
	for m in [M3, M4]:
		Marcador.marcar(_marcador_base, m, 1.0, m == luta and inimigos.is_empty())
	Marcador.marcar(_marcador_pier, M5, 1.0, _aceita(M5) and not cena.rodando())
	_cuidar_dos_inimigos(_plano(j.global_position).distance_to(Vector2(CENTRO.x + BASE.x, CENTRO.z + BASE.y)))


# ------------------------------------------------------------------ o Zoro entra na tripulação
## Entregue a missão 4 (o Morgan caiu), o Zoro vira tripulante (`VisualDoZoro.recrutar`). Com a tripulação cheia ele espera de pé
## ao lado da cruz e entra assim que abrir vaga (checagem a cada ~1 s, não por quadro).
var _entrada_do_zoro_feita := false
var _proxima_checagem_da_entrada := 0.0


func _cuidar_da_entrada_do_zoro() -> void:
	if _entrada_do_zoro_feita or progressao.estado_da_missao(M4) != Missoes.ENTREGUE:
		return
	var agora := Time.get_ticks_msec() / 1000.0
	if agora < _proxima_checagem_da_entrada:
		return
	_proxima_checagem_da_entrada = agora + 1.0
	match VisualDoZoro.recrutar(progressao):
		VisualDoZoro.Entrada.ENTROU:
			_entrada_do_zoro_feita = true
			_avisar("Roronoa Zoro entrou na tripulação · ele luta ao seu lado (M › Pets)")
		VisualDoZoro.Entrada.JA_ESTAVA:
			_entrada_do_zoro_feita = true
		VisualDoZoro.Entrada.PENDENTE:
			if not has_meta("aviso_zoro_pendente"):            # avisa uma vez por sessão
				set_meta("aviso_zoro_pendente", true)
				_avisar("O Zoro quer entrar na tripulação, mas ela está cheia · libere uma vaga em M › Pets")


# ------------------------------------------------------------------ o Zoro na cruz
## Amarrado até ser solto (missão 4); de pé ao lado da cruz depois. Só existe perto (a ilha monta perto) e com o chão medido.
func _cuidar_do_zoro() -> void:
	if not bool(cruz.get_meta("chao_medido")):
		return
	if _madeira == null:
		_madeira = _montar_cruz()
	# já na tripulação: ele anda com o jogador (aliado de campo), então sai da cruz
	if _entrada_do_zoro_feita or VisualDoZoro.na_tripulacao(progressao):
		if _zoro != null:
			_zoro.queue_free()
			_zoro = null
		return
	var solto := zoro_solto or _passou(M4)
	# Corpo em caixas pela folha do Codex (`VisualDoZoro`, 05/12/2026): amarrado SEM as espadas; solto, de pé com elas.
	if _zoro != null and bool(_zoro.get_meta("solto", false)) != solto:
		_zoro.queue_free()
		_zoro = null
	if _zoro == null:
		_zoro = VisualDoZoro.montar(self, solto)
		_zoro.name = "Zoro"
		_zoro.set_meta("solto", solto)
		VisualDoZoro.amarrar(_zoro, not solto)
	_zoro.global_position = cruz.global_position + (Vector3(1.6, 0, 1.2) if solto else ZORO_NA_CRUZ)
	_zoro.rotation.y = PI * 1.15 if solto else PI          # o corpo olha para −Z: girado, encara a frente da cruz (+Z, a vila)


## A estátua aparece quando a ilha está montada perto (o chão sob ela por raio); cai junto com o Morgan.
func _cuidar_da_estatua() -> void:
	if estatua == null:
		if biblioteca == null or not bool(cruz.get_meta("chao_medido")):
			return
		estatua = _montar_estatua()
		if estatua == null:
			return
	var deve_cair := _passou(M4)
	if deve_cair and not estatua_caida:
		derrubar_estatua(not visible or cena.rodando())


func _montar_estatua() -> Node3D:
	var raiz := _modelo("st_estatua_morgan")
	if raiz == null:
		return null
	raiz.name = "EstatuaDoMorgan"
	add_child(raiz)
	raiz.global_position = _no_chao(CENTRO + Vector3(ESTATUA.x, 0, ESTATUA.y)) - Vector3.UP * 0.1
	return raiz


## Tomba o `Corpo` da estátua para a frente (+Z, rumo à vila) e o deixa de bruços no chão diante do pedestal, com poeira.
## `na_hora` = sem animação (ilha recarregada com o Morgan já derrotado, ou cena tocando).
func derrubar_estatua(na_hora := false) -> void:
	estatua_caida = true
	var corpo := estatua.find_child("Corpo", true, false) as Node3D if estatua != null else null
	if corpo == null:
		return
	if na_hora:
		corpo.position = CORPO_CAIDO_POSICAO
		corpo.rotation = CORPO_CAIDO_GIRO
		return
	var t := create_tween().set_parallel(true)
	t.tween_property(corpo, "rotation", CORPO_CAIDO_GIRO, 1.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_property(corpo, "position", CORPO_CAIDO_POSICAO, 1.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	t.chain().tween_callback(func() -> void: McVisual.particula(get_tree(), "minecraft:cloud",
		McVec3.de_godot(estatua.global_position + Vector3(0, 0.6, 6.5)), 40, 3.0, 0.6, 3.5, 0.05))


## A cruz do Codex (`st_cruz_execucao`, 3,4 m, trave a 2,5 m); sem o modelo, um poste e uma trave de caixas.
func _montar_cruz() -> Node3D:
	var modelo := _modelo("st_cruz_execucao")
	if modelo != null:
		modelo.name = "Madeira"
		cruz.add_child(modelo)
		return modelo
	var raiz := Node3D.new()
	raiz.name = "Madeira"
	cruz.add_child(raiz)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.42, 0.29, 0.17)
	for t: Array in [[Vector3(0.3, 3.4, 0.3), Vector3(0, 1.7, 0)], [Vector3(2.6, 0.26, 0.26), Vector3(0, 2.5, 0)]]:
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = t[0]
		m.mesh = b
		m.material_override = mat
		raiz.add_child(m)
		m.position = t[1]
	return raiz


func _medir_chao() -> void:
	var de := Vector3(cruz.global_position.x, 90.0, cruz.global_position.z)
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, de + Vector3.DOWN * 120.0, 1))
	if hit.is_empty():
		return
	cruz.global_position = hit["position"]
	cruz.set_meta("chao_medido", true)


# ------------------------------------------------------------------ interação (HUD: `ligar_interagivel`)
## {missao, dica} do que o E faz aqui ({} = nada).
func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	if bool(cruz.get_meta("chao_medido")) and j.global_position.distance_to(cruz.global_position) < ALCANCE:
		if _aceita(M1):
			return {"missao": M1, "dica": "E — falar com o homem amarrado"}
		if _aceita(M2):
			return {"missao": M2, "dica": "E — dar os bolinhos de arroz da Rika"}
		if _aceita(M4) and not zoro_solto:
			return {"missao": M4, "dica": "E — soltar o Zoro e devolver as espadas"}
	if bar != Vector3.ZERO and _aceita(M1) and not bar_visto and _plano(j.global_position).distance_to(_plano(bar + PORTA_DO_BAR)) < ALCANCE_DO_BAR:
		return {"missao": "bar", "dica": "E — entrar no bar"}
	if _aceita(M5) and j.global_position.distance_to(ponta_do_pier) < ALCANCE + 1.5:
		return {"missao": M5, "dica": "E — despedir-se do Coby"}
	return {}


## Faz o momento da missão (conta o alvo, ou solta o Zoro) e toca a cena. Devolve true se fez.
func realizar(missao: String) -> bool:
	if missao == "bar":
		if bar == Vector3.ZERO or bar_visto or not _aceita(M1):
			return false
		bar_visto = true
		tocar(_planos_prisao(bar))
		return true
	if not _aceita(missao):
		return false
	var p := cruz.global_position
	var planos: Array[Dictionary] = []
	match missao:
		M1:
			progressao.contar_abate("ver_o_zoro")
			planos = _planos_cacador(p)
		M2:
			progressao.contar_abate("bolinhos_ao_zoro")
			planos = _planos_bolinhos(p)
		M4:
			zoro_solto = true
			planos = _planos_soltar(p)
		M5:
			progressao.contar_abate("despedida_do_coby")
			planos = _planos_despedida(ponta_do_pier)
		_:
			return false
	tocar(planos)
	return true


# ------------------------------------------------------------------ os inimigos (missões 3 e 4)
func _cuidar_dos_inimigos(longe: float) -> void:
	podar_inimigos()
	var luta := ""
	if _aceita(M3):
		luta = M3
	elif _aceita(M4) and zoro_solto:
		luta = M4
	if luta == "" or longe > DESISTE:
		sumir_inimigos()
		return
	if inimigos.is_empty() and longe < CHEGADA and not cena.rodando():
		chamar(luta)


## Nasce o chefe da missão e os marinheiros dele, no pátio diante do quartel. Devolve os que nasceram.
func chamar(missao: String) -> Array[PersonagemMinePiece]:
	var n := MARINHEIROS_M3 if missao == M3 else MARINHEIROS_M4
	var base := CENTRO + Vector3(BASE.x, 0, BASE.y)
	if missao == M3:
		nascer("mp_helmeppo", "Helmeppo", base, missao, FACCAO, true, VIDA_HELMEPPO)
	else:
		nascer("mp_morgan", "Capitão Morgan \"Mão de Machado\"", base, missao, FACCAO, true, VIDA_MORGAN)
	for k in n:
		var ang := TAU * float(k + 1) / float(n + 1)
		nascer("mp_marine", "Marinheiro do Morgan", base + Vector3(cos(ang), 0, sin(ang)) * 8.0, missao, FACCAO)
	_avisar("O HELMEPPO e os marinheiros do Morgan!" if missao == M3 else "O CAPITÃO MORGAN \"MÃO DE MACHADO\"!")
	return inimigos


func _chefe_caiu(missao: String) -> void:
	if missao == M3:
		progressao.contar_abate("espadas_do_zoro")
		_avisar("O Helmeppo caiu — as 3 espadas do Zoro estão com você!")
	else:
		progressao.contar_abate("capitao_morgan")
		_avisar("O Capitão Morgan caiu! Shells Town está livre.")


# ------------------------------------------------------------------ roteiros
func _planos_cacador(p: Vector3) -> Array[Dictionary]:
	var lista: Array[Dictionary] = [
		{"dur": 3.2, "de": p + Vector3(6, 3, 6), "para": p + Vector3(0, 1.8, 0), "de_fim": p + Vector3(4, 2.4, 4), "fade_in": 0.5,
			"legenda": _legenda("", "Amarrado a uma cruz no pátio da Marinha, sob o sol, há semanas.")},
		{"dur": 3.6, "de": p + Vector3(1.6, 1.9, 2.2), "para": p + Vector3(0, 2.0, 0),
			"legenda": _legenda("Zoro", "\"Vá embora. Prometi aguentar um mês aqui. Depois disso eu saio, e ninguém se mete.\"")},
		{"dur": 3.2, "de": p + Vector3(-3, 2.4, 3.5), "para": p + Vector3(0, 1.8, 0),
			"legenda": _legenda("", "Roronoa Zoro, o caçador de piratas. Dizem que é um demônio. Os olhos dele dizem outra coisa.")},
	]
	return lista


func _planos_bolinhos(p: Vector3) -> Array[Dictionary]:
	var bolinhos := _bolinhos(p + Vector3(0.6, 0.05, 1.4))
	var helmeppo := _objeto(_modelo("mp_helmeppo"), p + Vector3(2.4, 0, 2.6), 1.0)
	if helmeppo != null:
		helmeppo.look_at(p + Vector3(0.6, 0, 1.4), Vector3.UP)
		helmeppo.rotate_y(PI)
	var lista: Array[Dictionary] = [
		{"dur": 3.2, "de": p + Vector3(2.5, 1.4, 3.5), "para": p + Vector3(0.6, 0.4, 1.4), "fade_in": 0.5,
			"legenda": _legenda("Rika", "\"Eu fiz bolinhos de arroz pra você! Com açúcar... ficou meio doce.\"")},
		{"dur": 3.4, "de": p + Vector3(4.5, 1.8, 4.0), "para": p + Vector3(2.0, 1.4, 2.4),
			"legenda": _legenda("Helmeppo", "\"Quem deixou comida chegar no prisioneiro? Meu pai é o Capitão Morgan, sabia?\""),
			"ao_entrar": func() -> void: _pisar(bolinhos)},
		{"dur": 3.8, "de": p + Vector3(1.4, 1.2, 2.4), "para": p + Vector3(0, 1.9, 0),
			"legenda": _legenda("Zoro", "\"...Me dá isso. Diga à menina: estava uma delícia.\"")},
	]
	return lista


func _planos_soltar(p: Vector3) -> Array[Dictionary]:
	var morgan := _objeto(_modelo("mp_morgan"), CENTRO + Vector3(BASE.x, 0, BASE.y) + Vector3(0, 0, 0), 1.0)
	if morgan != null:
		morgan.global_position = _no_chao(morgan.global_position)
		morgan.look_at(p, Vector3.UP)
		morgan.rotate_y(PI)
	var lista: Array[Dictionary] = [
		{"dur": 3.2, "de": p + Vector3(3, 2, 3), "para": p + Vector3(0, 1.8, 0), "fade_in": 0.4,
			"legenda": _legenda("", "As cordas caem. As três espadas voltam às mãos do dono.")},
		{"dur": 3.4, "de": p + Vector3(-2, 1.8, 2.5), "para": p + Vector3(1.6, 1.8, 1.2),
			"legenda": _legenda("Zoro", "\"Eu vou ser o maior espadachim do mundo. Se for pra virar pirata, que seja ao seu lado.\"")},
		{"dur": 3.6, "de": CENTRO + Vector3(BASE.x + 8, 6, BASE.y + 14), "para": CENTRO + Vector3(BASE.x, 2.5, BASE.y), "tremor": 0.03,
			"legenda": _legenda("Morgan", "\"Quem ousa desafiar a Marinha na MINHA cidade? Eu sou a lei aqui!\"")},
	]
	return lista


## A prisão do Zoro (mangá cap. 3: ele bebe no bar, o Helmeppo chega com a Marinha e o leva). Posições do `modelo_bar` (Blender → mundo, giro 90°):
## mesa do Zoro em (+1,35; +3,6), porta em +X, Helmeppo junto à porta (+2,9; 0).
func _planos_prisao(b: Vector3) -> Array[Dictionary]:
	var chao := b.y + PISO_DO_BAR            # NÃO por raio: de cima ele acerta o TELHADO (vitrine de 09/12/2026: câmeras do lado de fora)
	var mesa := Vector3(b.x + 1.35, chao, b.z + 3.6)
	var zoro := VisualDoZoro.montar(self, false)
	if zoro != null:
		zoro.name = "ZoroDoBar"
		zoro.global_position = mesa + Vector3(0, 0.05, 0)
		zoro.rotation.y = -PI * 0.5                       # de frente para a porta (+X)
		_objetos.append(zoro)
	var helmeppo := _objeto(_modelo("mp_helmeppo"), Vector3(b.x + 2.9, chao, b.z), 1.0)
	if helmeppo != null:
		helmeppo.look_at(Vector3(mesa.x, chao, mesa.z), Vector3.UP)
		helmeppo.rotate_y(PI)
	for k in 3:
		var m := _objeto(_modelo("mp_marine"), Vector3(b.x + 2.4 + (0.6 if k == 2 else 0.0), chao, b.z + [-1.3, 1.3, 0.0][k]), 1.0)
		if m != null:
			m.look_at(Vector3(mesa.x, chao, mesa.z), Vector3.UP)
			m.rotate_y(PI)
	var olho := Vector3(0, 1.3, 0)
	# Câmeras DENTRO do salão (mundo = bar + (x', z'); o salão vai de x' −3,9…+3,9 e z' −5,4…+5,4; a porta está em x' +4,0).
	var lista: Array[Dictionary] = [
		{"dur": 3.4, "de": Vector3(b.x + 3.6, chao + 1.9, b.z - 2.2), "para": mesa + olho, "de_fim": Vector3(b.x + 3.0, chao + 1.8, b.z - 1.2), "fade_in": 0.5,
			"legenda": _legenda("", "O bar de Shells Town. Um espadachim bebe sozinho, com três espadas encostadas na mesa.")},
		{"dur": 3.4, "de": mesa + Vector3(1.8, 1.5, -0.9), "para": mesa + olho,
			"legenda": _legenda("Zoro", "\"...Eu só queria comer em paz. Mas pelo visto a cidade tem outros planos.\"")},
		{"dur": 3.6, "de": Vector3(b.x - 0.2, chao + 1.7, b.z + 3.1), "para": Vector3(b.x + 2.9, chao + 1.5, b.z), "tremor": 0.02,
			"legenda": _legenda("Helmeppo", "\"É ele! O caçador de piratas! Meu pai, o Capitão Morgan, manda neste lugar. Prendam esse sujeito!\"")},
		{"dur": 3.6, "de": Vector3(b.x + 0.6, chao + 2.2, b.z - 2.6), "para": mesa + olho,
			"legenda": _legenda("", "Contra a Marinha inteira, Zoro não reage. Entrega as espadas e é levado para a cruz do pátio.")},
	]
	return lista


func _planos_despedida(p: Vector3) -> Array[Dictionary]:
	var coby := _objeto(_modelo("mp_coby"), p + Vector3(0, 0, -5.0), 1.0)
	if coby != null:
		coby.look_at(p + Vector3(0, 0, 4.0), Vector3.UP)
		coby.rotate_y(PI)
	for k in 4:
		var m := _objeto(_modelo("mp_marine"), p + Vector3(-3.0 + k * 2.0, 0, -9.0), 1.0)
		if m != null:
			m.look_at(p + Vector3(0, 0, 4.0), Vector3.UP)
			m.rotate_y(PI)
	var lista: Array[Dictionary] = [
		{"dur": 3.4, "de": p + Vector3(5, 2.5, 2), "para": p + Vector3(0, 1.4, -5), "fade_in": 0.6,
			"legenda": _legenda("Coby", "\"Eu vou ficar. Vou entrar para a Marinha e ser um marinheiro de verdade!\"")},
		{"dur": 3.6, "de": p + Vector3(-4, 2.2, -2), "para": p + Vector3(0, 1.4, -9),
			"legenda": _legenda("", "Os marinheiros da base, livres do Morgan, se perfilam no cais.")},
		{"dur": 3.6, "de": p + Vector3(0, 3.2, -14), "para": p + Vector3(0, 1.0, 6),
			"legenda": _legenda("", "Continência! Uma saudação de despedida a quem salvou a cidade.")},
	]
	return lista


func _bolinhos(onde: Vector3) -> Array[Node3D]:
	var lista: Array[Node3D] = []
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.94, 0.9)
	for k in 3:
		var m := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.09
		s.height = 0.16
		m.mesh = s
		m.material_override = mat
		lista.append(_objeto(m, onde + Vector3(k * 0.2 - 0.2, 0.06, 0), 1.0))
	return lista


func _pisar(bolinhos: Array[Node3D]) -> void:
	for b in bolinhos:
		if is_instance_valid(b):
			create_tween().tween_property(b, "scale", Vector3(1.6, 0.25, 1.6), 0.2)
