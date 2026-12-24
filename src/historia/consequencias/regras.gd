extends RefCounted
## REGRAS DAS CONSEQUÊNCIAS: estado de cada crise e suas transições. Sem nó, sem cena; `prog` = `ProgressaoDoPersonagem` (sem tipo: ela carrega
## este arquivo). latente → armada → salva | perdida. Só arma ao ACEITAR uma missão da crise: save antigo nunca perde nada retroativamente.
## Save: `prog.sistemas["consequencias"] = {"v": 1, "crises": {id: {estado, segundos, quedas, fora, por, contada}}}`.
const Crises := preload("res://src/historia/consequencias/tabela_de_crises.gd")
const Missoes := preload("res://src/historia/missoes/missoes.gd")

const CHAVE := "consequencias"
const LATENTE := "latente"
const ARMADA := "armada"
const SALVA := "salva"
const PERDIDA := "perdida"


static func _crise(prog: Object, id: String) -> Dictionary:
	var bloco: Dictionary = prog.sistemas.get(CHAVE, {})
	return (bloco.get("crises", {}) as Dictionary).get(id, {})


static func estado(prog: Object, id: String) -> String:
	return str(_crise(prog, id).get("estado", LATENTE)) if prog != null else LATENTE


static func armadas(prog: Object) -> Array[String]:
	var saida: Array[String] = []
	for id: String in Crises.TABELA:
		if estado(prog, id) == ARMADA:
			saida.append(id)
	return saida


## A crise que ACEITAR `missao` começaria agora ("" = nenhuma).
static func arma_com(missao: String, prog: Object) -> String:
	for id: String in Crises.TABELA:
		var c: Dictionary = Crises.TABELA[id]
		if missao in c["arma"] and estado(prog, id) == LATENTE and prog.estado_da_missao(c["perde"]) in [Missoes.DISPONIVEL, Missoes.ACEITA]:
			return id
	return ""


## Quem chama já emite `mudou` (um save só).
static func ao_aceitar(prog: Object, missao: String) -> void:
	var id := arma_com(missao, prog)
	if id.is_empty():
		return
	var bloco: Dictionary = prog.sistemas.get_or_add(CHAVE, {"v": 1, "crises": {}})
	bloco["crises"][id] = {"estado": ARMADA, "segundos": 0.0, "quedas": 0, "fora": 0.0, "por": "", "contada": false}


## O alvo que encerra a crise caiu: vale na hora, sem esperar a entrega. Devolve se mudou algo.
static func alvo_abatido(prog: Object, alvo: String) -> bool:
	var mudou := false
	for id in armadas(prog):
		if Crises.TABELA[id]["salva"] == alvo:
			_crise(prog, id)["estado"] = SALVA
			mudou = true
	return mudou


## Passaram `delta` segundos de jogo. `longe` = o jogador está fora da ilha. Não emite `mudou` (o vigia grava de tempos em tempos).
## Devolve o motivo se a crise acabou de se perder ("" = segue).
static func avancar(prog: Object, id: String, delta: float, longe: bool) -> String:
	if estado(prog, id) != ARMADA:
		return ""
	var e := _crise(prog, id)
	e["segundos"] = float(e["segundos"]) + delta
	e["fora"] = float(e["fora"]) + delta if longe else 0.0
	if float(e["fora"]) >= Crises.TOLERANCIA:
		return perder(prog, id, "abandono")
	if float(e["segundos"]) >= float(Crises.TABELA[id]["segundos"]):
		return perder(prog, id, "tempo")
	return ""


static func registrar_queda(prog: Object, id: String) -> String:
	if estado(prog, id) != ARMADA:
		return ""
	var e := _crise(prog, id)
	e["quedas"] = int(e["quedas"]) + 1
	if int(e["quedas"]) >= int(Crises.TABELA[id]["quedas"]):
		return perder(prog, id, "quedas")
	prog.mudou.emit()
	return ""


## A perda e a missão `falhou` entram no MESMO salvamento.
static func perder(prog: Object, id: String, por: String) -> String:
	if estado(prog, id) != ARMADA:
		return ""
	var e := _crise(prog, id)
	e["estado"] = PERDIDA
	e["por"] = por
	prog.missoes[Crises.TABELA[id]["perde"]] = {"estado": Missoes.FALHOU, "abates": 0}
	prog.mudou.emit()
	return por


# ------------------------------------------------------------------ o que a perda muda no mundo
static func perdidas(prog: Object) -> PackedStringArray:
	return PackedStringArray(Crises.TABELA.keys().filter(func(id: String) -> bool: return estado(prog, id) == PERDIDA))


static func npc_ausente(prog: Object, tipo: String) -> bool:
	return Crises.TABELA.keys().any(func(id: String) -> bool: return tipo in Crises.TABELA[id]["npcs"] and estado(prog, id) == PERDIDA)


## O barco que a missão daria e, por causa da perda, não dá.
static func sem_barco(prog: Object, barco: String) -> bool:
	return Crises.TABELA.keys().any(func(id: String) -> bool: return Crises.TABELA[id]["sem_barco"] == barco and estado(prog, id) == PERDIDA)


## Redenção: cumprida a substituta, o barco perdido pode ser comprado.
static func barco_liberado(prog: Object, barco: String) -> bool:
	return Crises.TABELA.keys().any(func(id: String) -> bool:
		var c: Dictionary = Crises.TABELA[id]
		return c["sem_barco"] == barco and estado(prog, id) == PERDIDA and prog.estado_da_missao(c["substituta"]) == Missoes.ENTREGUE)


## Os dados da missão depois da perda: quem morreu não é citado como vivo, e o barco que não vem não é anunciado.
static func com_textos(missao: String, d: Dictionary, prog: Object) -> Dictionary:
	if prog == null:
		return d
	for id: String in Crises.TABELA:
		var troca: Dictionary = Crises.TABELA[id]["textos"].get(missao, {})
		if not troca.is_empty() and estado(prog, id) == PERDIDA:
			d = d.duplicate()
			d.merge(troca, true)
	if d.has("barco") and sem_barco(prog, str(d["barco"])):
		d = d.duplicate()
		d.erase("barco")
	return d


# ------------------------------------------------------------------ tela
static func restam(prog: Object, id: String) -> float:
	return maxf(0.0, float(Crises.TABELA[id]["segundos"]) - float(_crise(prog, id).get("segundos", 0.0)))


static func linha_de_tela(prog: Object) -> String:
	if prog == null:
		return ""
	var partes: PackedStringArray = []
	for id in armadas(prog):
		var e := _crise(prog, id)
		var s := ceili(restam(prog, id))
		var linha := "⚠ %s — %d:%02d  ·  quedas %d / %d" % [Crises.TABELA[id]["nome"], s / 60, s % 60, int(e["quedas"]), int(Crises.TABELA[id]["quedas"])]
		if float(e["fora"]) > 0.0:
			linha += "\n⚠ VOLTE À ILHA: %d s" % ceili(Crises.TOLERANCIA - float(e["fora"]))
		partes.append(linha)
	return "\n".join(partes)


# ------------------------------------------------------------------ a cena da perda (uma vez)
static func falta_contar(prog: Object, id: String) -> bool:
	return estado(prog, id) == PERDIDA and not bool(_crise(prog, id).get("contada", false))


static func marcar_contada(prog: Object, id: String) -> void:
	_crise(prog, id)["contada"] = true
	prog.mudou.emit()


# ------------------------------------------------------------------ carga do save
## Arquivo editado ou estragado: só ids e estados conhecidos, números finitos e presos aos limites; a missão acompanha o estado.
static func sanear(prog: Object) -> void:
	if not prog.sistemas.has(CHAVE):
		return
	var lidas: Variant = (prog.sistemas[CHAVE] as Dictionary).get("crises", {})
	var limpas := {}
	for id: String in Crises.TABELA:
		var e: Variant = lidas.get(id) if lidas is Dictionary else null
		if not e is Dictionary or not str(e.get("estado", "")) in [ARMADA, SALVA, PERDIDA]:
			continue
		var c: Dictionary = Crises.TABELA[id]
		var feito: bool = prog.estado_da_missao(c["perde"]) in [Missoes.PRONTA, Missoes.ENTREGUE]
		var novo := SALVA if feito else str(e["estado"])
		limpas[id] = {"estado": novo, "segundos": _numero(e.get("segundos"), float(c["segundos"])), "quedas": int(_numero(e.get("quedas"), float(c["quedas"]) - 1.0)),
			"fora": _numero(e.get("fora"), Crises.TOLERANCIA), "por": str(e.get("por", "")).left(16), "contada": e.get("contada") == true}
		if novo == PERDIDA:
			prog.missoes[c["perde"]] = {"estado": Missoes.FALHOU, "abates": 0}
	prog.sistemas[CHAVE] = {"v": 1, "crises": limpas}


static func _numero(v: Variant, teto: float) -> float:
	return clampf(float(v), 0.0, teto) if (v is float or v is int) and is_finite(float(v)) else 0.0
