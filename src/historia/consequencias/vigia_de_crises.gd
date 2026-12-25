extends Node
## VIGIA DAS CRISES: conta o tempo, a distância da ilha e as quedas e avisa na tela. Parado sem crise armada.
## No co-op a história é do anfitrião: só as quedas DELE contam, mas basta um jogador na ilha para ela não estar abandonada.
## O tempo gasto vai para o save pelo salvamento periódico do `ModoHistoria`; não emite `mudou`, que reequipa a fruta e cortaria a técnica em uso.
## A queda é a borda de `Player.morrendo`: não toca em `ao_morrer`, que a Alvida e o Higuma trocam e devolvem.
const Regras := preload("res://src/historia/consequencias/regras.gd")
const Crises := preload("res://src/historia/consequencias/tabela_de_crises.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")

## Uma crise acabou de se perder (o co-op avisa o convidado).
signal perdida

var progressao: ProgressaoDoPersonagem
var jogador_de: Callable
var caixas := {}                         # as do `DetectorDeIlha`
var avisar: Callable                     # (texto, texto do convidado = o mesmo)
var pausado: Callable                    # () -> bool: menu de pausa aberto
var _morrendo := false
var _anunciadas := {}

## Uma crise começou: (texto curto). O anfitrião já o leu ao aceitar; é para o convidado.
signal armada(texto: String)


func _process(delta: float) -> void:
	var j: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	if j == null or progressao == null:
		return
	var morrendo: bool = j.get("morrendo") == true
	var caiu := morrendo and not _morrendo
	_morrendo = morrendo
	var ids := Regras.armadas(progressao)
	for id in _anunciadas.keys():
		if not ids.has(id):
			_anunciadas.erase(id)
			if Regras.estado(progressao, id) == Regras.SALVA:
				avisar.call(str(Crises.TABELA[id]["salvou"]))
	if ids.is_empty():
		return
	for id in ids:
		if not _anunciadas.has(id):
			_anunciadas[id] = true
			armada.emit(anuncio(id))
	var em_pausa: bool = pausado.is_valid() and pausado.call()
	for id in ids:
		var c: Dictionary = Crises.TABELA[id]
		if not caixas.has(c["ilha"]):
			continue                                     # mapa sem a ilha (teste, editor)
		var longe_dele := Ilhas.distancia(caixas[c["ilha"]], j.global_position) > Crises.DISTANCIA_DE_ABANDONO
		var longe := longe_dele and not _alguem_na_ilha(caixas[c["ilha"]])
		if caiu and not longe_dele:
			var por := Regras.registrar_queda(progressao, id)
			if por.is_empty():
				var conta := [c["nome"], int(progressao.sistemas[Regras.CHAVE]["crises"][id]["quedas"]), int(c["quedas"])]
				avisar.call("%s: queda %d de %d" % conta, "%s: o anfitrião caiu (%d de %d)" % conta)
			else:
				avisar.call(str(c["perdeu"][por]), str(c["quedas_convidado"]))
				perdida.emit()
				continue
		if morrendo or em_pausa or CenaCinematografica.alguma_rodando(get_tree()):
			continue                                     # cena, pausa e morte não gastam o tempo
		var fora_antes := float(progressao.sistemas[Regras.CHAVE]["crises"][id]["fora"])
		var antes := Regras.restam(progressao, id)
		var motivo := Regras.avancar(progressao, id, delta, longe)
		if not motivo.is_empty():
			avisar.call(str(c["perdeu"][motivo]))
			perdida.emit()
			continue
		if longe and fora_antes == 0.0:
			avisar.call("Você está abandonando a ilha! Volte em %d s ou tudo estará perdido." % int(Crises.TOLERANCIA))
		var agora := Regras.restam(progressao, id)
		for marco: float in [float(c["segundos"]) * 0.5, float(c["segundos"]) * 0.25, 120.0]:
			if antes > marco and agora <= marco:
				avisar.call("%s: restam %d min" % [c["nome"], roundi(marco / 60.0)])


## Para o convidado, com o que resta AGORA: ele pode entrar no meio.
func anuncio(id: String) -> String:
	var c: Dictionary = Crises.TABELA[id]
	var quedas := int(progressao.sistemas[Regras.CHAVE]["crises"][id]["quedas"])
	return "%s!  Restam %d min  ·  o anfitrião caiu %d de %d (só as quedas dele contam)  ·  não deixem a ilha vazia" % [
		c["nome"], ceili(Regras.restam(progressao, id) / 60.0), quedas, int(c["quedas"])]


func _alguem_na_ilha(caixa: Variant) -> bool:
	for p in get_tree().get_nodes_in_group("player"):
		if p is Player and Ilhas.distancia(caixa, (p as Node3D).global_position) <= Crises.DISTANCIA_DE_ABANDONO:
			return true
	return false
