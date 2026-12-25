extends RefCounted
## COMPANHEIROS (17/12/2026, pedido do dono): classe, lealdade, dinheiro próprio, itens/armadura/arma e quem segue o jogador.
## Fonte única dos números e dos dados por membro (dentro de `sobrevivencia.membros[id]`); corpo e tela só leem daqui.
## GATILHO: se uma classe ganhar comportamento próprio além de distância + golpes + efeito, ela vira um arquivo.
const P := preload("res://src/historia/tripulantes/provisoes.gd")

const MAX_SEGUINDO := 6
const LEALDADE_INICIAL := 50.0
const LEALDADE_MINIMA := 20.0           # abaixo disso se recusa a seguir: fica no navio
const FATIA_DO_OURO := 0.10             # cada seguidor ganha 10 % do ouro que o jogador ganha, sem tirar dele
const QUEDA_S := 60.0                   # caído sem socorro por isso: ressuscita ao lado do jogador (18/12/2026)
const REANIMAR_S := 3.0
const REANIMAR_RAIO := 2.5
const PRECO_DA_ARMADURA := 60
const ARMADURA_COMPRADA := "minecraft:iron_chestplate"

## Cada golpe: nome, multiplicador do dano do perfil, alcance (m), recarga (s), aviso (s), clipe do modelo. Máximo de 3 por classe.
## `distancia`: a que raio do jogador a pessoa caminha (longe de propósito: acompanha, não gruda).
const CLASSES := {
	"guerreiro": {"nome": "Guerreiro", "distancia": 4.5, "efeito": "Vai à frente e bate mais forte.",
		"golpes": [["Soco", 1.0, 2.4, 1.0, 0.25, "punch_right"], ["Gancho", 1.3, 2.4, 2.5, 0.35, "punch_overhead"], ["Investida", 1.8, 3.6, 6.0, 0.5, "kick_flying"]]},
	"atirador": {"nome": "Atirador", "distancia": 8.0, "efeito": "Ataca de longe.",
		"golpes": [["Tiro", 0.9, 18.0, 1.8, 0.6, "right_arm_front"], ["Tiro certeiro", 1.6, 24.0, 6.0, 1.1, "both_arm_front"], ["Coronhada", 0.7, 2.2, 1.2, 0.2, "sword_overhead"]]},
	"medico": {"nome": "Médico", "distancia": 7.0, "efeito": "Levanta companheiros caídos e cura o grupo.",
		"golpes": [["Bisturi", 0.7, 2.2, 1.2, 0.2, "sword_to_right"], ["Seringa", 0.9, 8.0, 4.0, 0.5, "right_arm_front2"]]},
	"musico": {"nome": "Músico", "distancia": 6.0, "efeito": "Perto dele o grupo bate 15 % mais forte.",
		"golpes": [["Acorde", 0.6, 6.0, 2.5, 0.4, "clap"], ["Baquetada", 0.8, 2.2, 1.2, 0.2, "punch_left"]]},
	"navegador": {"nome": "Navegador", "distancia": 9.0, "efeito": "Gosta de ficar no navio; vigiando, protege mais o casco.",
		"golpes": [["Bastão", 0.8, 2.6, 1.3, 0.25, "sword_rotate"], ["Rajada de vento", 1.0, 9.0, 7.0, 0.6, "enkai"]]},
	"cartografo": {"nome": "Mapas", "distancia": 8.5, "efeito": "Acha atalhos: o grupo ganha 5 % a mais de ouro.",
		"golpes": [["Compasso", 0.8, 2.2, 1.2, 0.2, "iai1"], ["Tubo de mapas", 1.1, 2.6, 3.0, 0.35, "sword_to_left"]]},
	"arqueologo": {"nome": "Textos antigos", "distancia": 7.5, "efeito": "Lê o passado: ganha lealdade mais depressa.",
		"golpes": [["Livro", 0.8, 2.2, 1.2, 0.2, "headbutt_1"], ["Selo antigo", 1.4, 10.0, 7.0, 0.8, "both_arm_ground"]]},
	"domador": {"nome": "Domador", "distancia": 6.5, "efeito": "Os pets do grupo batem 20 % mais forte.",
		"golpes": [["Chicote", 0.9, 4.0, 1.5, 0.35, "kick_rotate2"], ["Assobio", 0.6, 9.0, 5.0, 0.5, "breath1"]]},
	# Personagens próprios (capturados selvagens): cada um só tem a sua classe.
	"robin": {"nome": "Arqueóloga (Robin)", "distancia": 7.5, "efeito": "Lê o passado: ganha lealdade mais depressa.",
		"golpes": [["Mãos que brotam", 1.0, 9.0, 1.4, 0.3, "both_arm_up"], ["Chave de braço", 1.5, 8.0, 6.0, 0.7, "right_arm_up"]]},
	"zoro": {"nome": "Espadachim (Zoro)", "distancia": 3.5, "efeito": "Avança sozinho no inimigo e bate forte.",
		"golpes": [["Corte direito", 1.3, 2.9, 0.9, 0.2, "onigiri1"], ["Corte esquerdo", 1.3, 2.9, 0.9, 0.2, "toragari1"], ["Três lâminas", 2.6, 3.4, 7.0, 0.5, "sanzen_sekai1"]]},
	"nami": {"nome": "Navegadora (Nami)", "distancia": 9.5, "efeito": "Prefere ficar no navio; vigiando, protege o casco em dobro.",
		"golpes": [["Bastão meteorológico", 0.8, 2.6, 1.3, 0.25, "kick_rotate5"], ["Raio", 1.7, 14.0, 8.0, 0.8, "raimei_hakke1"]]},
	"helmeppo": {"nome": "Atirador (Helmeppo)", "distancia": 11.0, "efeito": "Fica bem atrás e atira.",
		"golpes": [["Disparo", 0.9, 17.0, 1.7, 0.6, "ul_zugan"], ["Coice de pistola", 0.7, 2.2, 1.4, 0.2, "punch_right_jinbe"]]},
	"dadan": {"nome": "Chefona (Dadan)", "distancia": 4.0, "efeito": "Aguenta pancada: recebe 25 % menos dano.",
		"golpes": [["Pancada", 1.4, 2.4, 1.6, 0.35, "ragnaraku1"], ["Cabeçada", 1.1, 2.2, 3.0, 0.3, "kick_right"]]},
	"rika": {"nome": "Cozinheira (Rika)", "distancia": 8.0, "efeito": "Não luta: fica atrás e cura o grupo com comida.", "golpes": []},
	"pet": {"nome": "Pet", "distancia": 5.0, "efeito": "Companheiro animal.",
		"golpes": [["Mordida", 1.0, 2.2, 1.2, 0.2, "headbutt_2"]]},
}
const CARGOS_DE_GENTE := ["guerreiro", "atirador", "medico", "navegador", "musico", "cartografo", "arqueologo", "domador"]


## Dados do membro (cria o que faltar). Humano recebe a classe MENOS usada: enquanto houver classe livre ninguém repete.
static func dados(prog: ProgressaoDoPersonagem, id: String) -> Dictionary:
	var d := P.estado(prog)
	if not d.membros.has(id):
		return {}
	var m: Dictionary = d.membros[id]
	if not CLASSES.has(str(m.get("classe", ""))):
		var recruta: Dictionary = Tripulacao.ficha_recrutada(prog, Tripulacao.tripulante_de(id)) if Tripulacao.e_humano(id) else {}
		var proprio := str(recruta.get("classe", recruta.get("perfil", "")))
		m["classe"] = proprio if CLASSES.has(proprio) else (_classe_livre(d) if Tripulacao.e_humano(id) else "pet")
	m["lealdade"] = clampf(float(m.get("lealdade", LEALDADE_INICIAL)), 0.0, 100.0)
	m["dinheiro"] = maxi(0, int(m.get("dinheiro", 0)))
	if not m.get("armadura") is Dictionary: m["armadura"] = {}
	m["arma"] = str(m.get("arma", ""))
	m["comida"] = clampi(int(m.get("comida", 0)), 0, 9)
	if not m.has("segue"):
		# Navegador prefere o navio; os demais seguem enquanto houver vaga.
		m["segue"] = m.classe not in ["navegador", "nami"] and seguindo(prog).size() < MAX_SEGUINDO
	return m


static func _classe_livre(d: Dictionary) -> String:
	var uso := {}
	for c in CARGOS_DE_GENTE: uso[c] = 0
	for outro: Dictionary in d.membros.values():
		var c := str(outro.get("classe", ""))
		if uso.has(c): uso[c] += 1
	var melhor: String = CARGOS_DE_GENTE[0]
	for c in CARGOS_DE_GENTE:
		if uso[c] < uso[melhor]: melhor = c
	return melhor


static func seguindo(prog: ProgressaoDoPersonagem) -> Array[String]:
	var saida: Array[String] = []
	var d := P.estado(prog)
	for id in d.membros:
		var m: Dictionary = d.membros[id]
		if bool(m.get("segue", false)) and not bool(m.get("morto", false)) and saida.size() < MAX_SEGUINDO:
			saida.append(str(id))
	return saida


## Manda seguir ou vigiar o navio. Devolve o motivo da recusa ("" = feito).
static func definir_segue(prog: ProgressaoDoPersonagem, id: String, sim: bool) -> String:
	var m := dados(prog, id)
	if m.is_empty(): return "Não é da tripulação."
	if sim and float(m.lealdade) < LEALDADE_MINIMA: return "Lealdade baixa: prefere ficar no navio."
	if sim and not bool(m.segue) and seguindo(prog).size() >= MAX_SEGUINDO: return "No máximo %d seguem você." % MAX_SEGUINDO
	m.segue = sim
	prog.mudou.emit()
	return ""


static func mudar_lealdade(prog: ProgressaoDoPersonagem, id: String, delta: float) -> void:
	var m := dados(prog, id)
	if m.is_empty(): return
	if delta > 0 and m.classe in ["arqueologo", "robin"]: delta *= 1.5
	m.lealdade = clampf(float(m.lealdade) + delta, 0.0, 100.0)


## O jogador ganhou ouro: cada seguidor recebe a sua fatia (e um pouco de lealdade) e faz as próprias compras.
static func repartir(prog: ProgressaoDoPersonagem, ouro_ganho: int) -> void:
	if ouro_ganho <= 0: return
	var grupo := seguindo(prog)
	var bonus := 1.05 if _tem_classe(prog, grupo, "cartografo") else 1.0
	for id in grupo:
		var m := dados(prog, id)
		m.dinheiro += maxi(1, int(round(ouro_ganho * FATIA_DO_OURO * bonus)))
		mudar_lealdade(prog, id, 0.5)
		comprar_para_si(prog, id)


static func _tem_classe(prog: ProgressaoDoPersonagem, ids: Array, classe: String) -> bool:
	return ids.any(func(i): return str(dados(prog, i).get("classe", "")) == classe)


## Compra o que falta, nesta ordem: até 2 refeições; depois uma armadura de peito. Pets não fazem compras.
static func comprar_para_si(prog: ProgressaoDoPersonagem, id: String) -> void:
	var m := dados(prog, id)
	if m.is_empty() or not Tripulacao.e_humano(id): return
	var preco := int(P.ITENS.refeicao.preco)
	while m.comida < 2 and m.dinheiro >= preco:
		m.comida += 1
		m.dinheiro -= preco
	if not m.armadura.has("1") and m.dinheiro >= PRECO_DA_ARMADURA:
		m.armadura["1"] = ARMADURA_COMPRADA
		m.dinheiro -= PRECO_DA_ARMADURA


static func e_arma(item: String) -> bool:
	return item.begins_with("arsenal:mosquete") or item in ["jogo:espada", "jogo:machado", "minecraft:iron_sword", "minecraft:iron_axe"] or ItensEpicFight.e_de(item)


## O jogador entrega um item do próprio inventário; o que a pessoa usava no lugar volta para o jogador.
static func equipar(prog: ProgressaoDoPersonagem, id: String, item: String) -> bool:
	var m := dados(prog, id)
	var inv := prog.inventario
	if m.is_empty() or inv.contar(item) <= 0: return false
	var peca := RegrasDeItens.peca_de_armadura(item)
	if peca < 0 and not e_arma(item): return false
	var antigo := str(m.armadura.get(str(peca), "")) if peca >= 0 else str(m.arma)
	if not antigo.is_empty() and not inv.pode_receber(antigo): return false
	inv.remover(item, 1)
	if not antigo.is_empty(): inv.inserir(InventarioMinecraft.nova(antigo, 1))
	if peca >= 0: m.armadura[str(peca)] = item
	else: m.arma = item
	mudar_lealdade(prog, id, 3.0)
	prog.mudou.emit()
	return true


## Devolve ao jogador tudo o que a pessoa carrega (o que não couber fica com ela).
static func recolher_itens(prog: ProgressaoDoPersonagem, id: String) -> void:
	var m := dados(prog, id)
	if m.is_empty(): return
	var inv := prog.inventario
	if not str(m.arma).is_empty() and inv.pode_receber(m.arma):
		inv.inserir(InventarioMinecraft.nova(m.arma, 1))
		m.arma = ""
	for k in m.armadura.keys():
		if inv.pode_receber(m.armadura[k]):
			inv.inserir(InventarioMinecraft.nova(m.armadura[k], 1))
			m.armadura.erase(k)
	mudar_lealdade(prog, id, -5.0)
	prog.mudou.emit()


## Fração do dano que a armadura deixa passar: 7 % por peça (até 28 %).
static func fator_de_dano_recebido(m: Dictionary) -> float:
	return (1.0 - 0.07 * float((m.get("armadura", {}) as Dictionary).size())) * (0.75 if str(m.get("classe", "")) == "dadan" else 1.0)


## Bônus de cada arma entregue (multiplica o dano).
static func fator_da_arma(item: String) -> float:
	if item.is_empty(): return 1.0
	if item.begins_with("arsenal:mosquete"): return 1.5
	if item in ["jogo:machado", "minecraft:iron_axe"]: return 1.4
	return 1.35


## Fator do aliado que está atacando (pets usam: eles têm o próprio código de golpe). 1 para quem não é da tripulação nem pet.
static func fator_do_aliado(corpo: Node) -> float:
	if corpo == null or not corpo.is_inside_tree() or not corpo.has_meta("membro_tripulacao"): return 1.0
	var sistema := corpo.get_tree().get_first_node_in_group("sobrevivencia_historia")
	return fator_de_dano(sistema.progressao, str(corpo.get_meta("membro_tripulacao"))) if sistema != null else 1.0


## Nível dos aliados = o do jogador (é ele que entra em `fator_de_dano`). Só este ponto decide: a barra, a etiqueta e o HUD leem daqui.
static func nivel(prog: ProgressaoDoPersonagem) -> int:
	return maxi(1, prog.nivel) if prog != null else 1


## Multiplicador do dano causado: nível do jogador (mesma curva das técnicas), lealdade (0,75–1,25), arma e apoio de músico/domador.
static func fator_de_dano(prog: ProgressaoDoPersonagem, id: String) -> float:
	var m := dados(prog, id)
	if m.is_empty(): return 1.0
	var f := (0.75 + float(m.lealdade) / 200.0) * StatusDoJogador.fator_de_inimigo(nivel(prog)) * fator_da_arma(str(m.arma))
	var grupo := seguindo(prog)
	if _tem_classe(prog, grupo, "musico"): f *= 1.15
	if m.classe == "pet" and _tem_classe(prog, grupo, "domador"): f *= 1.2
	return f


## A arma entregue manda no jeito de lutar (18/12/2026): mosquete atira de longe; lâmina ou machado cortam. Sem arma, os golpes da classe.
const GOLPES_DE_MOSQUETE := [["Tiro de mosquete", 1.0, 18.0, 2.2, 0.6, "right_arm_front"], ["Coronhada", 0.7, 2.2, 1.2, 0.2, "sword_overhead"]]
const GOLPES_DE_LAMINA := [["Corte", 1.0, 2.6, 1.0, 0.25, "sword_to_right"], ["Golpe alto", 1.5, 2.6, 3.0, 0.35, "sword_overhead"]]


static func golpes_de(classe: String, arma := "") -> Array:
	var da_classe: Array = CLASSES.get(classe, CLASSES.pet).golpes
	if arma.is_empty() or da_classe.is_empty():
		return da_classe
	return GOLPES_DE_MOSQUETE if arma.begins_with("arsenal:mosquete") else GOLPES_DE_LAMINA


## O golpe mais forte que está pronto e alcança `distancia`; [] se nenhum. `recargas`: nome → segundos restantes.
static func escolher_golpe(classe: String, distancia: float, recargas: Dictionary, arma := "") -> Array:
	var melhor: Array = []
	for g: Array in golpes_de(classe, arma):
		if distancia <= float(g[2]) and float(recargas.get(g[0], 0.0)) <= 0.0 and (melhor.is_empty() or float(g[1]) > float(melhor[1])):
			melhor = g
	return melhor


## Alcance em que a classe gosta de brigar (o maior dos golpes de longe; os de perto avançam até o alvo).
static func alcance_de_briga(classe: String, arma := "") -> float:
	var golpes := golpes_de(classe, arma)
	return float(golpes[0][2]) if not golpes.is_empty() else 8.0
