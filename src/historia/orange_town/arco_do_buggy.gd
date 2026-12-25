class_name ArcoDoBuggy
extends ArcoDeIlha
# ============================================================================
#  ORANGE TOWN — O ARCO DO BUGGY (10/12/2026; docs/ORANGE_TOWN_PLANO.md). Mangá cap. 8–21.
#
#  Cinco missões em cadeia (missoes.gd), na ilha `ilha_orange_town`:
#    1. `a_ladra_do_mapa` (Nami)        — E na frente do circo: espiar o picadeiro                    → `espiar_o_circo`
#    2. `a_loja_do_chouchou` (Boodle)   — chegando à loja, Mohji e o leão Richie atacam; Mohji caído  → `mohji`
#    3. `o_canhao_do_buggy` (Boodle)    — Cabaji guarda o canhão; enquanto ele está de pé, Buggy Balls caem no jogador, com a área
#                                         marcada em VERMELHO antes (a mesma marca do Gorila-rei)      → `cabaji`
#    4. `o_palhaco` (Nami)              — no picadeiro, o BUGGY e o bando                             → `buggy_de_orange`
#    5. `rumo_a_syrup` (Boodle)         — E na ponta do píer: a partida                               → `partida_de_orange`
#  Entregue a 4, a Nami entra na tripulação. Inimigos: IA e técnicas do mod (`ArcoDeIlha.nascer`).
#  GATILHO: modelos próprios (folhas O1–O6 do Codex) para o canhão, o circo, a loja e o Mohji → trocar os provisórios.
# ============================================================================

const AvisoVermelho := preload("res://src/historia/bosses/gorila_rei/aviso_vermelho.gd")
const P := preload("res://src/historia/tripulantes/provisoes.gd")

const CENTRO := Vector3(3750, 0, -1050)           # centro da placa (gerar_ilha_orange_town.gd)
const CIRCO := Vector2(0, -100)                   # o picadeiro (local)
const MIRANTE := Vector2(0, -74)                  # de onde se espia o circo
const LOJA := Vector2(-66, 74)                    # a porta da loja de ração
const CANHAO := Vector2(66, -66)
const CHEGADA := 40.0
const DESISTE := 130.0
const FACCAO := "raid:buggy_orange"
const M1 := "a_ladra_do_mapa"
const M2 := "a_loja_do_chouchou"
const M3 := "o_canhao_do_buggy"
const M4 := "o_palhaco"
const M5 := "rumo_a_syrup"
## Calibração inicial (10/12/2026): o jogador chega no nível ~9–11 (83 mil de XP só em missões até aqui). Soco ~13–15.
const VIDA_MOHJI := 6.0                           # × a ficha do pirata comum (20) = 120
const VIDA_CABAJI := 2.5                          # × 120 = 300
const VIDA_BUGGY := 3.0                           # × 150 = 450
const NIVEL_DE_REFERENCIA := 10
const CAPANGAS := {M2: 3, M3: 4, M4: 5}
## A Buggy Ball: intervalo entre tiros, tempo de aviso, raio e dano (o jogador da história tem 20 de vida base).
const RECARGA_DA_BALA := 4.5
const AVISO_DA_BALA := 1.5
const RAIO_DA_BALA := 4.5
const DANO_DA_BALA := 6.0
const EMPURRAO_DA_BALA := 11.0

var ponta_do_pier: Vector3
const BOCA_DO_CANHAO := Vector3(0, 2.1, 2.37)        # boca do canhão do remaster (medida por `montar_remaster_itens.py`)
var _canhao: Node3D
var _chouchou: Node3D
var _canhao_tentado := false              # tenta carregar UMA vez (modelo ausente não vira erro por quadro)
var _chouchou_tentado := false
var _proxima_bala := 0.0
var bala_no_ar := false
var _entrada_da_nami_feita := false


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	ponta_do_pier = CENTRO + Vector3(10, 2.7, 216)
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "ot_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			ponta_do_pier = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + t.z * 0.5 - 1.5)
	for d: Array in [["mirante", MIRANTE], ["loja", LOJA], ["canhao", CANHAO], ["circo", CIRCO]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 3.0, (d[1] as Vector2).y))
	criar_ponto("pier", ponta_do_pier, true)


func _ready() -> void:
	name = "ArcoDoBuggy"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(_delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	_cuidar_da_nami()
	var longe_da_ilha := _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z))
	if longe_da_ilha > 400.0:                     # ilha desmontada: nada a medir nem a desenhar
		return
	medir_pontos(j)
	_cuidar_do_cenario()
	Marcador.marcar(_pontos["mirante"], M1, 2.6, _aceita(M1) and not cena.rodando())
	for d: Array in [[M2, "loja"], [M3, "canhao"], [M4, "circo"]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), 1.0, _aceita(str(d[0])) and inimigos.is_empty())
	Marcador.marcar(_pontos["pier"], M5, 1.0, _aceita(M5) and not cena.rodando())
	_cuidar_dos_inimigos(j)
	_cuidar_do_canhao(j)


# ------------------------------------------------------------------ cenário
## O canhão da Buggy Ball e o Chouchou (guardando a porta) existem quando o chão sob eles foi medido.
func _cuidar_do_cenario() -> void:
	if not _canhao_tentado and medido("canhao"):
		_canhao_tentado = true
		var novo := ItensDoRemaster.cena("canhao")          # remaster (17/12/2026): substitui o `ot_canhao_buggy`
		_canhao = novo.instantiate() as Node3D if novo != null else _modelo("ot_canhao_buggy")
		if _canhao != null:
			_canhao.name = "CanhaoDoBuggy"
			add_child(_canhao)
			_canhao.global_position = ponto("canhao") + Vector3(0, 0, -3.0)
	if not _chouchou_tentado and medido("loja"):
		_chouchou_tentado = true
		_chouchou = _cao()
		if _chouchou != null:
			_chouchou.name = "Chouchou"
			add_child(_chouchou)
			_chouchou.global_position = ponto("loja") + Vector3(1.8, 0, -1.0)


## O Chouchou de arte própria (`pi_chouchou.glb`, que não está na loja: os personagens o carregam direto). null se ausente.
func _cao() -> Node3D:
	const CAMINHO := "res://mapas/modelos/pi_chouchou.glb"
	if not ResourceLoader.exists(CAMINHO):
		return null
	var cao := (load(CAMINHO) as PackedScene).instantiate() as Node3D
	Articulacoes.instalar(cao, cao)
	return cao


# ------------------------------------------------------------------ interação
func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	if _aceita(M1) and _plano(j.global_position).distance_to(_plano(ponto("mirante"))) < ALCANCE + 2.0:
		return {"missao": M1, "dica": "E — espiar o circo"}
	if _aceita(M5) and j.global_position.distance_to(ponta_do_pier) < ALCANCE + 1.5:
		return {"missao": M5, "dica": "E — partir de Orange Town"}
	return {}


func realizar(missao: String) -> bool:
	if not _aceita(missao):
		return false
	match missao:
		M1:
			progressao.contar_abate("espiar_o_circo")
			tocar(_planos_circo(ponto("circo")))
		M5:
			progressao.contar_abate("partida_de_orange")
			tocar(_planos_partida(ponta_do_pier))
		_:
			return false
	return true


# ------------------------------------------------------------------ os inimigos (missões 2, 3 e 4)
## A missão de luta ativa e o ponto onde ela acontece (["", ""] = nenhuma).
func luta_ativa() -> Array:
	for d: Array in [[M2, "loja"], [M3, "canhao"], [M4, "circo"]]:
		if _aceita(str(d[0])):
			return d
	return ["", ""]


func _cuidar_dos_inimigos(j: Node3D) -> void:
	podar_inimigos()
	var luta := luta_ativa()
	if str(luta[0]) == "":
		sumir_inimigos()
		return
	var longe := _plano(j.global_position).distance_to(_plano(ponto(str(luta[1]))))
	if longe > DESISTE:
		sumir_inimigos()
	elif inimigos.is_empty() and longe < CHEGADA and not cena.rodando() and medido(str(luta[1])):
		chamar(str(luta[0]))


func chamar(missao: String) -> Array[PersonagemMinePiece]:
	var onde := ponto({M2: "loja", M3: "canhao", M4: "circo"}[missao])
	var capanga := "Pirata do Buggy"
	match missao:
		M2:
			nascer("mp_pirate_pirate4", "Mohji, o domador", onde + Vector3(0, 0, 6.0), missao, FACCAO, true, VIDA_MOHJI, PI, "pi_mohji_ref")
			nascer("mp_richie", "Richie", onde + Vector3(3.0, 0, 6.0), missao, FACCAO)
			_avisar("MOHJI e o leão RICHIE vieram queimar a loja!")
		M3:
			nascer("mp_cabaji", "Cabaji, o acrobata", onde, missao, FACCAO, true, VIDA_CABAJI)
			_proxima_bala = _agora() + 3.0
			_avisar("CABAJI e o canhão! Saia das marcas vermelhas!")
		M4:
			nascer("mp_buggy", "Buggy, o Palhaço", onde, missao, FACCAO, true, VIDA_BUGGY)
			_avisar("BUGGY, O PALHAÇO!")
		_:
			return inimigos
	var n: int = CAPANGAS[missao]
	for k in n:
		var ang := TAU * (float(k) + 0.5) / float(n)
		var modelo := "mp_pirate_pirate4" if k % 2 == 0 else "mp_pirate_pirate5"
		var corpo := "pi_buggy_secundario_%02d_ref" % (k + 1) if k < 3 else ""      # os três do Codex e, depois, os piratas comuns
		nascer(modelo, capanga, onde + Vector3(cos(ang), 0, sin(ang)) * 9.0, missao, FACCAO, false, 1.0, PI, corpo)
	return inimigos


func _chefe_caiu(missao: String) -> void:
	match missao:
		M2:
			progressao.contar_abate("mohji")
			_avisar("Mohji caiu — o leão fugiu e a loja está salva!")
		M3:
			progressao.contar_abate("cabaji")
			_avisar("O canhão do Buggy é seu!")
		M4:
			progressao.contar_abate("buggy_de_orange")
			_avisar("BUGGY CAIU! O mapa da Grand Line está com a Nami.")


# ------------------------------------------------------------------ o canhão (missão 3)
func _cuidar_do_canhao(j: Node3D) -> void:
	if bala_no_ar or cena.rodando() or not _aceita(M3):
		return
	var cabaji := inimigos.any(func(p) -> bool: return is_instance_valid(p) and bool(p.get_meta("arco_chefe", false)))
	if not cabaji or _agora() < _proxima_bala:
		return
	disparar(j.global_position)


## Marca a área em vermelho, a bala cai, e quem ainda estiver dentro toma o dano.
func disparar(alvo: Vector3) -> void:
	bala_no_ar = true
	_proxima_bala = _agora() + RECARGA_DA_BALA
	var chao := _no_chao_perto(alvo)
	var aviso: MeshInstance3D = AvisoVermelho.new()
	add_child(aviso)
	aviso.call("vestir", AvisoVermelho.estilo_de(AvisoVermelho.Nivel.PESADO, AvisoVermelho.Simbolo.ALVO))
	aviso.call("disco", chao, RAIO_DA_BALA)
	aviso.visible = true
	EspelhoDeEntidades.difundir_desenho(aviso, AVISO_DA_BALA)
	var bala := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 0.8
	esfera.height = 1.6
	bala.mesh = esfera
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.08, 0.06)
	mat.emission_enabled = true
	mat.emission = Color(0.8, 0.1, 0.05)
	bala.material_override = mat
	var ferro := ItensDoRemaster.cena("bala_de_canhao")         # remaster: bola de ferro de 1,6 m no lugar da esfera vermelha
	if ferro != null:
		bala.mesh = null
		var modelo := ferro.instantiate() as Node3D
		modelo.scale = Vector3.ONE * 1.6
		bala.add_child(modelo)
	add_child(bala)
	var saida := chao + Vector3(0, 25.0, -20.0)
	if _canhao != null:                            # a carreta gira para o alvo; a bala sai da boca (frente do modelo = +Z)
		var rumo := chao - _canhao.global_position
		_canhao.rotation.y = atan2(rumo.x, rumo.z)
		saida = _canhao.global_transform * BOCA_DO_CANHAO
	bala.global_position = saida
	var t := create_tween()
	t.tween_method(func(f: float) -> void:
		bala.global_position = saida.lerp(chao, f) + Vector3.UP * sin(f * PI) * 16.0
		aviso.call("preencher", f), 0.0, 1.0, AVISO_DA_BALA)
	t.tween_callback(func() -> void:
		_estourar(chao)
		bala.queue_free()
		aviso.queue_free()
		bala_no_ar = false)


func _estourar(onde: Vector3) -> void:
	McVisual.particula(get_tree(), "minecraft:explosion", McVec3.de_godot(onde + Vector3.UP), 6, RAIO_DA_BALA * 0.5, 0.6, RAIO_DA_BALA * 0.5, 0.0)
	McVisual.particula(get_tree(), "minecraft:cloud", McVec3.de_godot(onde + Vector3.UP * 0.5), 40, RAIO_DA_BALA * 0.5, 0.4, RAIO_DA_BALA * 0.5, 0.05)
	for j: Node3D in get_tree().get_nodes_in_group("player"):          # 23/12/2026: também o convidado do co-op, que agora vê o vermelho
		if not j.has_method("take_damage"):
			continue
		var d := j.global_position - onde
		if Vector2(d.x, d.z).length() <= RAIO_DA_BALA and absf(d.y) < 4.0:
			var fora := Vector3(d.x, 0, d.z).normalized() if Vector2(d.x, d.z).length() > 0.1 else Vector3.FORWARD
			j.call("take_damage", DANO_DA_BALA, onde, fora * EMPURRAO_DA_BALA + Vector3.UP * 5.0, 0.4)


func _no_chao_perto(p: Vector3) -> Vector3:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 2.0, p + Vector3.DOWN * 30.0, 1)
	var fora: Array[RID] = []
	for j in get_tree().get_nodes_in_group("player"):                 # sem isto o "chão" era a cabeça do alvo e o vermelho flutuava
		if j is CollisionObject3D:
			fora.append((j as CollisionObject3D).get_rid())
	q.exclude = fora
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return (hit["position"] as Vector3) if not hit.is_empty() else p


func _agora() -> float:
	return Time.get_ticks_msec() / 1000.0


# ------------------------------------------------------------------ a Nami entra na tripulação
## Entregue a missão 4, a navegadora vem junto (uma vez; com a tripulação cheia fica recrutada e o jogador a escala em M › Pets).
func _cuidar_da_nami() -> void:
	if _entrada_da_nami_feita or progressao.estado_da_missao(M4) != Missoes.ENTREGUE:
		return
	_entrada_da_nami_feita = true
	if not progressao.recrutar_por_sorteio("nami", 0):
		return                                     # já era da tripulação (roleta do Barba Negra)
	var id := Tripulacao.id_do_humano("nami")
	if P.adicionar(progressao, id):
		var vaga: int = P.estado(progressao).vagas.find("")
		if vaga >= 0:
			P.atribuir(progressao, id, vaga)
	_avisar("Nami entrou na tripulação · ela aponta o rumo das ilhas (M › Pets)")


# ------------------------------------------------------------------ roteiros
func _planos_circo(c: Vector3) -> Array[Dictionary]:
	var buggy := _objeto(_modelo("mp_buggy"), c)
	_encarar(buggy, c + Vector3(0, 0, 10.0))
	for k in 4:
		var m := _objeto(_modelo("mp_cabaji" if k == 0 else "mp_pirate_pirate4"), c + Vector3(-4.5 + 3.0 * k, 0, -2.5))
		_encarar(m, c + Vector3(0, 0, 10.0))
	return [
		{"dur": 3.4, "de": c + Vector3(0, 7, 22), "para": c + Vector3(0, 2, 0), "de_fim": c + Vector3(0, 4.5, 13), "fade_in": 0.5,
			"legenda": _legenda("", "O circo dos Piratas do Buggy, no coração de Orange Town.")},
		{"dur": 3.6, "de": c + Vector3(2.5, 2.2, 4.5), "para": c + Vector3(0, 1.7, 0), "tremor": 0.02,
			"legenda": _legenda("Buggy", "\"QUEM FALOU DO MEU NARIZ?! Preparem a Buggy Ball. Quero essa rua no chão!\"")},
		{"dur": 3.4, "de": c + Vector3(-6, 3, 6), "para": c + Vector3(0, 1.6, -2),
			"legenda": _legenda("Nami", "\"O mapa está com ele. E aquele canhão... precisamos pensar.\"")},
	]


func _planos_partida(p: Vector3) -> Array[Dictionary]:
	var boodle := _objeto(_modelo("npc_boodle"), p + Vector3(0, 0, -6.0))
	if boodle != null and VisualDeMorador.tem("npc_boodle") and VariantesDeHumanoide.substituto("npc_boodle") == "":
		VisualDeMorador.vestir(boodle, {"capa": Color(0.45, 0.3, 0.22), "calca": Color(0.55, 0.47, 0.33)})
	_encarar(boodle, p)
	var nami := _objeto(_modelo("npc_nami_ot"), p + Vector3(-1.6, 0, -1.5))
	if nami != null:
		_encarar(nami, p + Vector3(0, 0, -6.0))
	var cao := _objeto(_cao(), p + Vector3(1.8, 0, -5.0))
	_encarar(cao, p)
	return [
		{"dur": 3.4, "de": p + Vector3(5, 2.5, 2), "para": p + Vector3(0, 1.4, -5), "fade_in": 0.6,
			"legenda": _legenda("Boodle", "\"Eu devia pagar vocês... Mas só tenho um muito obrigado.\"")},
		{"dur": 3.4, "de": p + Vector3(-4, 2.2, 1), "para": p + Vector3(-1.6, 1.5, -1.5),
			"legenda": _legenda("Nami", "\"Ao sul fica a Vila Syrup. Lá a gente consegue um navio de verdade.\"")},
		{"dur": 3.8, "de": p + Vector3(0, 5, 10), "para": p + Vector3(0, 1.0, -6), "de_fim": p + Vector3(0, 8, 18),
			"legenda": _legenda("", "Atrás do cais, o Chouchou late uma despedida.")},
	]
