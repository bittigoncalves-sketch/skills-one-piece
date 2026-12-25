extends Node
# ============================================================================
#  RECRUTAMENTO POR CAPTURA (30/10/2026, pedido do dono).
#
#  Antes: inimigo derrotado esperava no chão ("Derrotado · aproxime-se"), e F recrutava (com a
#  bandeira) ou finalizava. Agora quem recruta é a POKÉBOLA (item da barra, tecla 4 no kit
#  inicial): arremessada num inimigo VIVO com vida vermelha (`Estilo.LIMITE_VERMELHO`, 25 %),
#  ele é capturado e entra na tripulação (humanos como recrutas, animais como pets). Inimigo que
#  chega a 0 de vida morre normalmente: não há mais escolha nem F. O F fica livre.
#
#  Só decide e executa a captura; quem arremessa a bola e mostra o cubo na mão é a
#  `CapturaDeInimigos`. Servidor/solo apenas (a tripulação mora no progresso local).
#  Chefes e membros da tripulação não são capturáveis.
# ============================================================================
const Categorias := preload("res://src/historia/tripulantes/categorias.gd")
const P := preload("res://src/historia/tripulantes/provisoes.gd")
const Regras := preload("res://src/historia/tripulantes/regras_de_aliados.gd")
const GRUPO := "recrutamento_historia"
enum Resultado { CAPTURADO, VIDA_ALTA, NAO_CAPTURAVEL, TRIPULACAO_CHEIA, SEM_PERMISSAO, ESCAPOU }

var progressao: ProgressaoDoPersonagem
var jogador_de: Callable
var biblioteca: BibliotecaDeModelos
var hud: Node


func _ready() -> void:
	add_to_group(GRUPO)


static func fracao_de_vida(alvo: Node) -> float:
	var maxima := float(alvo.get("max_health")) if alvo.get("max_health") != null else 0.0
	if maxima <= 0.0 or alvo.get("health") == null:
		return 1.0
	return clampf(float(alvo.get("health")) / maxima, 0.0, 1.0)


func _facilidade(alvo: Node) -> float:
	return ProbabilidadeDeCaptura.bonus_de_nivel(progressao.nivel, preload("res://src/ui/barras_de_criaturas.gd").nivel_de(alvo))


func _modelo_de(alvo: Node) -> String:
	var modelo := str(alvo.get_meta("modelo_recrutavel", ""))
	# O corpo que o jogador VIA (05/12/2026, bug dos jogadores de teste: "piratas capturados ficando invisíveis"): o pirata mostra uma variante
	# própria (`pi_pirate_m1`…), mas o recruta guardava `mp_pirate` — arte do mod que nem existe nas cópias de teste — e nascia sem corpo.
	var visto := str(alvo.get("modelo_visual_id")) if alvo.get("modelo_visual_id") != null else ""
	if not visto.is_empty() and ResourceLoader.exists("res://mapas/modelos/%s.glb" % visto):
		return visto
	if alvo.get("especie") != null:
		modelo = str(alvo.get("especie"))
	# Arte própria (`pi_*`, 25/11/2026) fora do catálogo da biblioteca: o recruta usa o modelo do mod, que o catálogo conhece.
	var ficha: Variant = alvo.get("ficha")
	if ficha is Dictionary and biblioteca != null and not biblioteca.tem(modelo) and not str((ficha as Dictionary).get("modelo_do_mod", "")).is_empty():
		modelo = str((ficha as Dictionary)["modelo_do_mod"])
	return modelo


## Pode ser capturado AGORA? Não muda nada.
func avaliar(alvo: Node3D) -> Resultado:
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server():
		return Resultado.SEM_PERMISSAO
	if alvo == null or not is_instance_valid(alvo) or not alvo.is_inside_tree() or alvo.is_in_group("player") \
			or alvo.has_meta("membro_tripulacao") or alvo.is_queued_for_deletion():
		return Resultado.NAO_CAPTURAVEL
	if alvo.get("health") == null or float(alvo.get("health")) <= 0.0:
		return Resultado.NAO_CAPTURAVEL
	if alvo.has_method("boss") and bool(alvo.call("boss")):
		return Resultado.NAO_CAPTURAVEL
	var ficha: Variant = alvo.get("ficha")
	if ficha is Dictionary and bool(ficha.get("chefe", false)):
		return Resultado.NAO_CAPTURAVEL
	if not Regras.pode_capturar(alvo):          # qualquer ser que não seja boss, vendedor ou de missão (17/12/2026)
		return Resultado.NAO_CAPTURAVEL
	var modelo := _modelo_de(alvo)
	if not TripulanteHumano.modelo_desenhavel(modelo, biblioteca):      # catálogo OU o .glb da variante (`pi_*`, 05/12/2026)
		return Resultado.NAO_CAPTURAVEL
	if P.estado(progressao).membros.size() >= P.MAX_MEMBROS:
		return Resultado.TRIPULACAO_CHEIA
	return Resultado.CAPTURADO


## A pokébola acertou `alvo`: captura se puder. O corpo sai pelo caminho NORMAL de morte (XP, drops, respawn do
## ninho), sem animação de derrota (some na hora).
func capturar(alvo: Node3D, com_aviso := true) -> Resultado:
	var r := avaliar(alvo)
	if r != Resultado.CAPTURADO:
		return r
	var nome := str(biblioteca.info(_modelo_de(alvo)).get("nome", _modelo_de(alvo))) if biblioteca.tem(_modelo_de(alvo)) else str(alvo.get("ficha").get("nome", "Recruta")) if alvo.get("ficha") is Dictionary else "Recruta"
	if alvo.has_method("nome_de_exibicao"):
		nome = str(alvo.call("nome_de_exibicao"))
	var dados := {"modelo": _modelo_de(alvo), "nome": nome}
	if alvo.has_method("visual_de_recruta"):
		dados["visual"] = alvo.call("visual_de_recruta")      # morador da Dawn: o recruta mantém o rosto e a roupa (04/12/2026)
	var classe := Categorias.classe_de(alvo)          # a categoria de quem entra no time sai do que ele era
	if not classe.is_empty():
		dados["classe"] = classe
	if not _recrutar(alvo, dados):
		return Resultado.TRIPULACAO_CHEIA
	alvo.set_meta("capturado", true)
	alvo.set_meta("dano_do_jogador", true)
	var jogador: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	alvo.visible = false
	alvo.take_damage(maxf(float(alvo.get("max_health")), 1.0) * 100.0,
		jogador.global_position if jogador != null else alvo.global_position, Vector3.ZERO, 0.0)
	if com_aviso:          # a animação de captura (3 estrelas) substitui o texto
		_avisar("%s capturado · entrou na tripulação (M › Pets)" % nome)
	return Resultado.CAPTURADO


## O ARREMESSO (08/11/2026): sorteia pela conta dos jogos Pokémon (`ProbabilidadeDeCaptura`: raridade × vida). Só captura se sortear.
## Devolve {resultado, chance, chacoalhadas, raridade, a}. Quem não pode ser capturado (chefe, tripulação cheia...) não sorteia.
## Só SORTEIA (sem capturar nem avisar): a animação decide quando aplicar. Devolve o mesmo dicionário de `tentar`, com `capturou`.
func sortear_arremesso(alvo: Node3D, bola := 1.0) -> Dictionary:
	var pode := avaliar(alvo)
	if pode != Resultado.CAPTURADO:
		return {"resultado": pode, "capturou": false, "chance": 0.0, "chacoalhadas": 0, "raridade": "", "a": 0.0}
	var faixa := ProbabilidadeDeCaptura.faixa_de(alvo)
	var a := ProbabilidadeDeCaptura.valor_a(fracao_de_vida(alvo), float(faixa["taxa"]), bola * _facilidade(alvo))
	var sorteio := ProbabilidadeDeCaptura.sortear(a)
	return {"resultado": Resultado.CAPTURADO if bool(sorteio["capturou"]) else Resultado.ESCAPOU, "capturou": bool(sorteio["capturou"]),
		"chance": sorteio["chance"], "chacoalhadas": int(sorteio["chacoalhadas"]), "raridade": faixa["nome"], "a": a}


func tentar(alvo: Node3D, bola := 1.0) -> Dictionary:
	var pode := avaliar(alvo)
	if pode != Resultado.CAPTURADO:
		return {"resultado": pode, "chance": 0.0, "chacoalhadas": 0, "raridade": "", "a": 0.0}
	var faixa := ProbabilidadeDeCaptura.faixa_de(alvo)
	var a := ProbabilidadeDeCaptura.valor_a(fracao_de_vida(alvo), float(faixa["taxa"]), bola * _facilidade(alvo))
	var sorteio := ProbabilidadeDeCaptura.sortear(a)
	var resultado := Resultado.ESCAPOU
	if bool(sorteio["capturou"]):
		resultado = capturar(alvo)
	return {"resultado": resultado, "chance": sorteio["chance"], "chacoalhadas": sorteio["chacoalhadas"], "raridade": faixa["nome"], "a": a}


func mensagem(r: Resultado, alvo: Node) -> String:
	match r:
		Resultado.VIDA_ALTA:
			return "Vida ainda em %d%% · enfraqueça até ficar vermelha (abaixo de %d%%)" % [
				roundi(fracao_de_vida(alvo) * 100.0), roundi(Estilo.LIMITE_VERMELHO * 100.0)]
		Resultado.NAO_CAPTURAVEL:
			return "Este alvo não pode ser capturado · chefes, vendedores e personagens de missão ficam de fora"
		Resultado.TRIPULACAO_CHEIA:
			return "Tripulação cheia (%d) · libere uma vaga em M › Pets" % P.MAX_MEMBROS
	return ""


func _recrutar(alvo: Node3D, d: Dictionary) -> bool:
	var estado := P.estado(progressao)
	if estado.membros.size() >= P.MAX_MEMBROS:
		return false
	var id := ""
	# Animais entram pelo sistema de pets existente: modos, espécie e navegação próprios.
	if alvo is AnimalDaIlha or alvo.is_in_group("bestas_do_mar"):
		id = progressao.adicionar_pet(str(d.modelo), str(d.nome))
		# A ficha do corpo capturado vai junto: bicho da fauna não tem ficha na loja, e sem ela um pelicano voltava andando.
		var do_corpo: Variant = alvo.get("ficha")
		var ficha := FichaDeAnimal.normalizar(do_corpo)
		if not ficha.is_empty():
			progressao.pets[id]["ficha"] = ficha
		if alvo.is_in_group("bestas_do_mar"):
			progressao.pets[id]["aquatico"] = true
	else:
		id = gravar_humano(progressao, str(d.modelo), str(d.nome), float(alvo.get("max_health")), d.get("visual", {}))
		if d.has("classe"):
			var recrutas := progressao.dados_de("recrutas")
			recrutas[Tripulacao.tripulante_de(id)]["classe"] = d.classe
			progressao.sistemas["recrutas"] = recrutas
	if not entrar_na_tripulacao(progressao, id):
		return false
	_avisar("%s entrou no time  ·  %s" % [d.nome, Categorias.resumo(progressao, biblioteca, id)])
	return true


## Grava um recruta HUMANO no save (`sistemas["recrutas"]`, chave `recruta_N`) e devolve o id de aliado (`humano_recruta_N`).
## Usado pela captura e pelo recrutador da Ilha dos Macacos (`loja_do_recrutador.gd`, 05/12/2026). Não mexe na tripulação.
static func gravar_humano(prog: ProgressaoDoPersonagem, modelo: String, nome: String, vida: float, visual: Dictionary = {}) -> String:
	var dados := prog.dados_de("recrutas")
	var n := int(dados.get("sequencia", 0)) + 1
	var chave := "recruta_%d" % n
	while dados.has(chave):
		n += 1
		chave = "recruta_%d" % n
	dados.sequencia = n
	dados[chave] = {"modelo": modelo, "nome": nome, "vida": maxf(1, vida)}
	if not visual.is_empty():
		dados[chave]["visual"] = visual
	prog.sistemas["recrutas"] = dados
	return Tripulacao.id_do_humano(chave)


## Põe o aliado `id` na tripulação e numa vaga livre (se houver). false = tripulação cheia.
static func entrar_na_tripulacao(prog: ProgressaoDoPersonagem, id: String) -> bool:
	if not P.adicionar(prog, id):
		return false
	var vaga: int = P.estado(prog).vagas.find("")
	if vaga >= 0:
		P.atribuir(prog, id, vaga)
	return true


func _avisar(texto: String) -> void:
	if is_instance_valid(hud):
		hud.call("avisar", texto)
