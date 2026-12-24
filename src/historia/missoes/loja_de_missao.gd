extends LojaDeNpc
# ============================================================================
#  CONVERSA DE MISSÃO (08/10/2026) — o NPC da "?" amarela usa a mesma janela das lojas
#  (`JanelaDeLoja`): uma linha com a missão e o botão do momento (Aceitar → em
#  andamento → Entregar → concluída). Regras e recompensa: `Missoes` + o progresso.
#  Com `npc`, a missão é a DA VEZ na cadeia dele (Guarda: madeira → bandidos → pet → fruta →
#  corrida → provisões); entregue uma, a próxima aparece na mesma janela.
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")

## O NPC (tipo da ficha em `NpcDaIlha.FICHAS`), a missão fixa (sem cadeia) e o
## progresso, postos por quem cria a conversa.
var npc := ""
var missao := ""
var progressao: ProgressaoDoPersonagem
const Consequencias := preload("res://src/historia/consequencias/regras.gd")
var _arriscar := ""                  # missão de risco com o aviso na tela, à espera do "Aceitar o risco"


## A missão a mostrar: a da vez na cadeia do NPC; com todas entregues, a última.
func atual(prog: ProgressaoDoPersonagem = null) -> String:
	var p := prog if prog != null else progressao
	if npc.is_empty() or p == null:
		return missao
	var id := Missoes.atual_do_npc(npc, p)
	return id if not id.is_empty() else Missoes.ultima_do_npc(npc)


## Só conversa de missão: não entra no localizador de vendedores (04/12/2026). Quem herda E vende (bar, pescador, ferreiro) devolve true.
func vende() -> bool:
	return false


func fala() -> String:
	var missao := atual()
	var d := Missoes.dados(missao)
	if d.is_empty() or progressao == null:
		return ""
	d = Consequencias.com_textos(missao, d, progressao)
	var crise := Consequencias.arma_com(missao, progressao)
	if not crise.is_empty() and _arriscar == missao:
		return str(Consequencias.Crises.TABELA[crise]["risco"])
	match progressao.estado_da_missao(missao):
		Missoes.DISPONIVEL: return str(d["oferta"])
		Missoes.ACEITA: return str(d["andamento"])
		Missoes.PRONTA: return str(d["pronta"])
	return str(d["concluida"])


func linhas(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var missao := atual(prog)
	var d := Missoes.dados(missao)
	if d.is_empty():
		return []
	d = Consequencias.com_textos(missao, d, prog)
	var premio := "Recompensa: %d XP + %s" % [int(d["xp"]), moedas(int(d["ouro"]))]
	if str(d.get("premio", "")) in ["ilha_quarta", "ilha_quinta", "ilha_sexta", "ilha_setima", "ilha_oitava", "ilha_nona", "ilha_decima", "ilha_decima_primeira", "ilha_decima_segunda", "ilha_decima_terceira", "ilha_decima_quarta", "ilha_decima_quinta", "ilha_decima_sexta", "ilha_decima_setima", "ilha_decima_oitava", "ilha_decima_nona", "ilha_vigesima", "ilha_vigesima_primeira", "ilha_vigesima_segunda"]:
		premio += " + a rota da próxima ilha"
	elif d.has("premio"):
		premio += " + a bússola"
	if d.has("fruta"):
		premio += " + " + PerfilDeFrutas.nome_da_fruta(str(d["fruta"]))
	if d.has("equipamento"): premio = "Recompensa: machado"
	elif d.has("alimentos"): premio = "Recompensa: 60 pães"
	elif int(d.xp) == 0 and int(d.ouro) == 0: premio = "Sem recompensa"
	var botoes: Array
	var detalhe := "%s  ·  %s" % [d["tarefa"], premio]
	var andamento := "%s: %s  ·  %s" % [d["contador"], Missoes.contagem(missao, prog), premio]
	match prog.estado_da_missao(missao):
		Missoes.DISPONIVEL:
			botoes = [botao("Aceitar", "aceitar")]
			var crise := Consequencias.arma_com(missao, prog)
			if not crise.is_empty():
				botoes = [botao("Aceitar", "avisar_risco")]
				if _arriscar == missao:
					detalhe = Consequencias.Crises.resumo(crise)
					botoes = [botao("Aceitar o risco", "aceitar"), botao("Ainda não", "desistir")]
		Missoes.ACEITA:
			detalhe = andamento
			botoes = [botao("Em andamento", "", false)]
		Missoes.PRONTA:
			detalhe = andamento
			botoes = [botao("Entregar", "entregar")]
		Missoes.FALHOU:
			detalhe = "Perdida"
			botoes = [botao("Perdida", "", false)]
		_:
			detalhe = "Concluída  ·  %s" % premio
			botoes = [botao("Concluída", "", false)]
	if Missoes.falta_a_anterior(missao, prog):
		var outra := Missoes.exigida_que_falta(missao, prog)
		botoes = [botao("Conclua a missão anterior" if outra.is_empty() else "Antes: %s" % str(Missoes.dados(outra)["nome"]), "", false)]
	if missao == "faccao_inicial" and prog.estado_da_missao("ferraria") == Missoes.ENTREGUE and prog.estado_da_missao(missao) != Missoes.ENTREGUE:
		botoes = [botao("Pirata", "pirata"), botao("Marinheiro", "marinheiro")]
	return [linha(missao, str(d["nome"]), detalhe, botoes)]


func executar(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos, acao: String, _id: String) -> String:
	var missao := atual(prog)
	var d := Missoes.dados(missao)
	if acao in ["pirata", "marinheiro"] and missao == "faccao_inicial" and prog.estado_da_missao("ferraria") == Missoes.ENTREGUE and prog.estado_da_missao(missao) != Missoes.ENTREGUE:
		prog.aceitar_missao(missao)
		prog.sistemas["faccao"] = {"id": acao}
		prog.contar_abate("faccao_inicial")
		if prog.entregar_missao(missao): return "Você escolheu %s e recebeu 60 pães. Coma pelo menu B." % acao.capitalize()
	if acao == "avisar_risco" or acao == "desistir":
		_arriscar = missao if acao == "avisar_risco" else ""
		return ""
	if acao == "aceitar" and prog.aceitar_missao(missao):
		_arriscar = ""
		return "Missão aceita: %s  ·  0 / %d" % [d["nome"], int(d["meta"])]
	var comercio_antes := bool(prog.desbloqueios.get("ilha_comercio", false))
	if acao == "entregar" and prog.entregar_missao(missao):
		var texto := "Missão concluída: %s  ·  +%d XP  ·  +%s" % [d["nome"], int(d["xp"]), moedas(int(d["ouro"]))]
		if str(d.get("premio", "")) == "ilha_quarta":
			texto += "  ·  BÚSSOLA: aponta para %s" % Ilhas.nome(Ilhas.QUARTA)
		elif str(d.get("premio", "")) == "ilha_quinta":
			texto += "  ·  BÚSSOLA: aponta para %s" % Ilhas.nome(Ilhas.QUINTA)
		elif str(d.get("premio", "")) == "ilha_sexta":
			texto += "  ·  BÚSSOLA: aponta para %s" % Ilhas.nome(Ilhas.SEXTA)
		elif str(d.get("premio", "")) == "ilha_setima":
			texto += "  ·  BÚSSOLA: aponta para %s" % Ilhas.nome(Ilhas.SETIMA)
		elif str(d.get("premio", "")) == "ilha_oitava":
			texto += "  ·  BÚSSOLA: aponta para %s" % Ilhas.nome(Ilhas.OITAVA)
		elif str(d.get("premio", "")) == "ilha_nona":
			texto += "  ·  BÚSSOLA: aponta para %s" % Ilhas.nome(Ilhas.NONA)
		elif str(d.get("premio", "")) == "ilha_decima":
			texto += "  ·  BÚSSOLA: aponta para %s" % Ilhas.nome(Ilhas.DECIMA)
		elif str(d.get("premio", "")) == "ilha_decima_primeira":
			texto += "  ·  LOG POSE: aponta para %s" % Ilhas.nome(Ilhas.DECIMA_PRIMEIRA)
		elif str(d.get("premio", "")) == "ilha_decima_segunda":
			texto += "  ·  LOG POSE: aponta para %s" % Ilhas.nome(Ilhas.DECIMA_SEGUNDA)
		elif str(d.get("premio", "")) == "ilha_decima_terceira":
			texto += "  ·  LOG POSE: aponta para %s" % Ilhas.nome(Ilhas.DECIMA_TERCEIRA)
		elif str(d.get("premio", "")) == "ilha_decima_quarta":
			texto += "  ·  LOG POSE: aponta para %s" % Ilhas.nome(Ilhas.DECIMA_QUARTA)
		elif str(d.get("premio", "")) == "ilha_decima_quinta":
			texto += "  ·  LOG POSE: aponta para %s" % Ilhas.nome(Ilhas.DECIMA_QUINTA)
		elif str(d.get("premio", "")) == "ilha_decima_sexta":
			texto += "  ·  LOG POSE: aponta para %s" % Ilhas.nome(Ilhas.DECIMA_SEXTA)
		elif str(d.get("premio", "")) == "ilha_decima_setima":
			texto += "  ·  LOG POSE: aponta para %s" % Ilhas.nome(Ilhas.DECIMA_SETIMA)
		elif str(d.get("premio", "")) == "ilha_decima_oitava":
			texto += "  ·  LOG POSE: aponta para %s" % Ilhas.nome(Ilhas.DECIMA_OITAVA)
		elif str(d.get("premio", "")) == "ilha_decima_nona":
			texto += "  ·  LOG POSE: aponta para %s" % Ilhas.nome(Ilhas.DECIMA_NONA)
		elif str(d.get("premio", "")) == "ilha_vigesima":
			texto += "  ·  LOG POSE: aponta para %s" % Ilhas.nome(Ilhas.VIGESIMA)
		elif str(d.get("premio", "")) == "ilha_vigesima_primeira":
			texto += "  ·  LOG POSE: aponta para %s" % Ilhas.nome(Ilhas.VIGESIMA_PRIMEIRA)
		elif str(d.get("premio", "")) == "ilha_vigesima_segunda":
			texto += "  ·  LOG POSE: aponta para %s" % Ilhas.nome(Ilhas.VIGESIMA_SEGUNDA)
		elif d.has("premio"):
			texto += "  ·  BÚSSOLA: aponta para a Ilha dos Macacos"
		if d.has("fruta"):
			texto += "  ·  %s (N › FRUTAS)" % PerfilDeFrutas.nome_da_fruta(str(d["fruta"]))
		if not comercio_antes and bool(prog.desbloqueios.get("ilha_comercio", false)):
			texto += "  ·  BÚSSOLA: aponta para a Dawn Island"
		if d.has("barco") and prog.barcos.has(str(d["barco"])):
			var nav := Engine.get_main_loop().get_first_node_in_group("navegacao_historia") as Node
			var motivo: String = nav.lancar(str(d["barco"]), str(d.get("barco_npc", ""))) if nav != null else "O porto não está pronto."
			texto += "  ·  BOTE seu atracado fora da ilha (Y no leme)" if motivo.is_empty() else "  ·  BOTE seu (%s)" % motivo
		return texto
	return ""
