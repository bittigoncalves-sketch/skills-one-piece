extends "res://src/historia/missoes/loja_de_missao.gd"
## A Makino no Partys Bar (Dawn Island, 03/12/2026, pedido do dono): a mesma conversa de missão (o Higuma) + as bebidas do bar
## (`Provisoes.BEBIDAS_DO_BAR`). A missão vem primeiro na janela; as bebidas sempre aparecem abaixo dela.
## 04/12/2026 (vegetação da Dawn, V3): a Makino também COMPRA o que se colhe e cozinha na ilha (itens com "venda" no estoque).
const Provisoes := preload("res://src/historia/tripulantes/provisoes.gd")


func fala() -> String:
	var m := super.fala()
	return m if not m.is_empty() else "Bem-vindo ao Partys Bar! O que vai beber?"


func linhas(prog: ProgressaoDoPersonagem, bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var r := super.linhas(prog, bib)
	var d := Provisoes.estado(prog)
	for id: String in Provisoes.BEBIDAS_DO_BAR:
		var f: Dictionary = Provisoes.ITENS[id]
		r.append(linha(id, str(f.nome), "+%d sede / +%d fome · estoque %d" % [f.sede, f.fome, int(d.estoque.get(id, 0))],
			[botao("Comprar 1", "comprar"), botao("Comprar 10", "dez")], int(f.preco)))
	for id: String in Provisoes.ITENS:
		var f: Dictionary = Provisoes.ITENS[id]
		var tem := int(d.estoque.get(id, 0))
		if int(f.get("venda", 0)) > 0 and tem > 0:
			r.append(linha("venda_" + id, "Vender %s" % f.nome, "a Makino paga %s cada · você tem %d" % [moedas(int(f.venda)), tem],
				[botao("Vender 1", "vender"), botao("Vender tudo", "vender_tudo")]))
	return r


func executar(prog: ProgressaoDoPersonagem, bib: BibliotecaDeModelos, acao: String, id: String) -> String:
	if acao in ["comprar", "dez"] and id in Provisoes.BEBIDAS_DO_BAR:
		return "Bebida guardada no B." if Provisoes.comprar(prog, id, 10 if acao == "dez" else 1) else "Moedas insuficientes."
	if acao in ["vender", "vender_tudo"] and id.begins_with("venda_"):
		var item := id.trim_prefix("venda_")
		var antes := prog.ouro
		var n := Provisoes.vender(prog, item, 999 if acao == "vender_tudo" else 1)
		return "Vendeu %d %s por %s." % [n, Provisoes.ITENS[item].nome, moedas(prog.ouro - antes)] if n > 0 else ""
	return super.executar(prog, bib, acao, id)


## Vende (as bebidas do bar): entra no localizador, apesar da conversa de missão herdada.
func vende() -> bool:
	return true
