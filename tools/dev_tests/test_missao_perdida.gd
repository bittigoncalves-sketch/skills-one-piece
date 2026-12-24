extends SceneTree
## Uma missão PERDIDA (`falhou`) não trava o NPC, e a substituta só existe para quem perdeu (docs/PLANO_CONSEQUENCIAS.md, fase 0). Sem cena.
const Missoes = preload("res://src/historia/missoes/missoes.gd")
const Progressao = preload("res://src/historia/progressao.gd")
## O caso da Kaya no plano: Kuro → vingança (só se perdeu) → Merry.
const CASO := {
	"kuro": {"npc": "merry"},
	"vinganca": {"npc": "merry", "depois_de": "kuro", "so_apos_perder": "kuro"},
	"partida": {"npc": "merry", "depois_de": "kuro"},
}
var falhas := 0


class Falso:
	var estados := {}
	func estado_da_missao(id: String) -> String:
		return estados.get(id, "disponivel")


func ok(sim: bool, msg: String) -> void:
	print(("OK " if sim else "FALHA ") + msg)
	falhas += 0 if sim else 1


func _init() -> void:
	var p := Falso.new()
	ok(Missoes.atual_do_npc("merry", p, CASO) == "kuro", "começa pelo Kuro")
	ok(Missoes.falta_a_anterior("partida", p, CASO), "a partida espera o Kuro")
	ok(Missoes.falta_a_anterior("vinganca", p, CASO), "sem perder, a vingança não pode ser aceita")
	p.estados = {"kuro": "entregue"}
	ok(Missoes.atual_do_npc("merry", p, CASO) == "partida", "venceu: vai direto à partida, sem vingança")
	ok(Missoes.falta_a_anterior("vinganca", p, CASO), "venceu: a vingança segue fechada")
	p.estados = {"kuro": "falhou"}
	ok(Missoes.atual_do_npc("merry", p, CASO) == "vinganca", "perdeu: a vingança vem ANTES da partida")
	ok(not Missoes.falta_a_anterior("vinganca", p, CASO), "perdeu: a vingança pode ser aceita")
	p.estados = {"kuro": "falhou", "vinganca": "entregue"}
	ok(Missoes.atual_do_npc("merry", p, CASO) == "partida" and not Missoes.falta_a_anterior("partida", p, CASO), "vingou: a partida abre")
	p.estados["partida"] = "entregue"
	ok(Missoes.atual_do_npc("merry", p, CASO) == "", "tudo resolvido: nada a oferecer")
	ok(Missoes.ultima_do_npc("merry", CASO) == "partida", "a última é a partida")

	# Tabela real: perder qualquer missão com sucessora do mesmo NPC deixa a sucessora aceitável.
	var presas: Array[String] = []
	var n := 0
	for id: String in Missoes.TABELA:
		var antes := str(Missoes.TABELA[id].get("depois_de", ""))
		if antes.is_empty() or str(Missoes.TABELA.get(antes, {}).get("npc", "")) != str(Missoes.TABELA[id]["npc"]):
			continue
		n += 1
		var q := Falso.new()
		if not Missoes.falta_a_anterior(id, q):
			presas.append(id + " (aberta cedo)")
		q.estados = {antes: "falhou"}
		if Missoes.falta_a_anterior(id, q):
			presas.append(id)
	ok(n > 20 and presas.is_empty(), "tabela real: %d elos seguem depois de uma perda %s" % [n, str(presas)])

	# Progresso de verdade: a perdida não volta a ser aceita e a seguinte abre.
	var real = Progressao.new()
	real.nivel = 100
	real.missoes["o_canhao_do_buggy"] = {"estado": "falhou", "abates": 0}
	ok(not real.aceitar_missao("o_canhao_do_buggy"), "progresso: missão perdida não é aceita de novo")
	print("MISSAO_PERDIDA falhas=%d" % falhas)
	quit(1 if falhas else 0)
