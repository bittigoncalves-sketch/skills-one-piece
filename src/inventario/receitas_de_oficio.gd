class_name ReceitasDeOficio
extends RefCounted
# ============================================================================
#  RECEITAS DA BANCADA E DA FORNALHA (16/12/2026, pedido do dono). Dados puros: `fabricar` confere e gasta os ingredientes e entrega o resultado.
#  Estação "bancada": lista de receitas, um clique fabrica. Estação "fornalha": funde o minério bruto com lenha (toras), na hora (GATILHO: tempo de fundição se o dono pedir).
#
#  Madeira → gravetos, fogueira, cabana, baú, bote pequeno · pedra → fornalha · ferro fundido → armadura básica de ferro.
#  NÃO há ferramenta nem espada de madeira ou pedra (decisão do dono, 16/12/2026): picareta, machado, martelo e espada de ferro vêm do ferreiro da vila.
#  Quantidades iniciais (ajustar no playtest, a regra do projeto é equilibrar por poder): armadura de ferro usa as do vanilla (5/8/7/4 lingotes).
# ============================================================================



static var _pronta := false
static var _lista: Array[Dictionary] = []


static func tora() -> String:
	return ItensDeBloco.id_do_tipo(TiposDeBloco.TRONCO)


static func pedra() -> String:
	return ItensDeBloco.id_do_tipo(TiposDeBloco.PEDRA)


## Todas as receitas: [{id, nome, estacao, entradas: {id: qtd}, saida: id, quantidade}].
static func todas() -> Array[Dictionary]:
	if _pronta:
		return _lista
	TiposDeBloco.iniciar()
	var t := tora()
	_lista = [
		_r("gravetos", "Gravetos ×4", "bancada", {t: 1}, "minecraft:stick", 4),
		_r("fogueira", "Fogueira", "bancada", {t: 3, "minecraft:stick": 3}, ItensDeOficio.tag("fogueira"), 1),
		_r("bau", "Baú", "bancada", {t: 8}, ItensDeOficio.tag("bau"), 1),
		_r("cabana", "Cabana", "bancada", {t: 24}, ItensDeOficio.tag("cabana"), 1),
		_r("bote", "Bote pequeno", "bancada", {t: 14, "minecraft:stick": 6}, ItensDeOficio.tag("bote"), 1),
		_r("fornalha", "Fornalha", "bancada", {pedra(): 8}, ItensDeOficio.tag("fornalha"), 1),
		_r("capacete_de_ferro", "Capacete de ferro", "bancada", {"minecraft:iron_ingot": 5}, "minecraft:iron_helmet", 1),
		_r("peitoral_de_ferro", "Peitoral de ferro", "bancada", {"minecraft:iron_ingot": 8}, "minecraft:iron_chestplate", 1),
		_r("calcas_de_ferro", "Calças de ferro", "bancada", {"minecraft:iron_ingot": 7}, "minecraft:iron_leggings", 1),
		_r("botas_de_ferro", "Botas de ferro", "bancada", {"minecraft:iron_ingot": 4}, "minecraft:iron_boots", 1),
		_r("lingote_de_ferro", "Lingote de ferro (1 minério + 1 tora)", "fornalha", {"minecraft:raw_iron": 1, t: 1}, "minecraft:iron_ingot", 1),
	]
	_pronta = true
	return _lista


static func _r(id: String, nome: String, estacao: String, entradas: Dictionary, saida: String, quantidade: int) -> Dictionary:
	return {"id": id, "nome": nome, "estacao": estacao, "entradas": entradas, "saida": saida, "quantidade": quantidade}


static func da_estacao(estacao: String) -> Array[Dictionary]:
	var s: Array[Dictionary] = []
	for r in todas():
		if r["estacao"] == estacao:
			s.append(r)
	return s


static func por_id(id: String) -> Dictionary:
	for r in todas():
		if r["id"] == id:
			return r
	return {}


## Os ingredientes que faltam: {id: quanto falta}. Vazio = dá para fabricar.
static func falta(inv: InventarioMinecraft, r: Dictionary) -> Dictionary:
	var f := {}
	for ing: String in r["entradas"]:
		var tem := inv.contar(ing)
		if tem < int(r["entradas"][ing]):
			f[ing] = int(r["entradas"][ing]) - tem
	return f


static func pode(inv: InventarioMinecraft, r: Dictionary) -> bool:
	return not r.is_empty() and falta(inv, r).is_empty()


## Gasta os ingredientes e entrega o resultado. Falso (sem gastar nada) se faltar ingrediente ou se o resultado não couber na mochila.
static func fabricar(inv: InventarioMinecraft, r: Dictionary) -> bool:
	if not pode(inv, r):
		return false
	var resto := inv.inserir(InventarioMinecraft.nova(str(r["saida"]), int(r["quantidade"])))
	if not resto.isEmpty():
		inv.remover(str(r["saida"]), int(r["quantidade"]) - resto.quantidade)      # devolve o que coube: nada é gasto
		return false
	for ing: String in r["entradas"]:
		inv.remover(ing, int(r["entradas"][ing]))
	return true


## Nome legível de um ingrediente ou resultado.
static func nome_do(id: String) -> String:
	return RegrasDeItens.nome(id)
