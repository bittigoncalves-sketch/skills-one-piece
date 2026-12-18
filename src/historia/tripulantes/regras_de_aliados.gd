extends RefCounted
## QUEM PODE SER ALIADO / PET (26/11/2026, pedido do dono): só o PIRATA BÁSICO e o MARINHEIRO BÁSICO (fichas `pirate` e `marine` do East Blue).
## Atiradores (pirata/marinheiro com mosquete) entram depois, como outras fichas desta lista. Fonte única: recrutamento por captura, pets, doma e a
## roleta do Barba Negra consultam este arquivo; o código dos pets antigos (caranguejo, gaivota, domados) e da roleta continua no projeto, DESLIGADO
## por `PETS_ANTIGOS_ATIVOS` (gatilho para religar: o dono pedir de volta; é uma constante).
const FICHAS_PERMITIDAS: Array[String] = ["pirate", "marine"]
## `static var` (não const) para os testes dos sistemas antigos ligarem o código dormante e provarem que religar é só trocar isto.
## false = qualquer ficha capturável pode ser aliado (o recrutamento volta ao que era antes de 26/11/2026). Só os testes da mecânica de captura desligam.
static var RESTRINGIR := true
static var PETS_ANTIGOS_ATIVOS := true      # religado em 17/12/2026 (dono: "retirar a restrição que não podiam")
static var ROLETA_ATIVA := false
const MOTIVO := "Só piratas e marinheiros comuns podem ser aliados"


## `ficha` (de `DadosEastBlue`) é de um tipo permitido e não é chefe?
static func ficha_permitida(ficha: Variant) -> bool:
	if not (ficha is Dictionary):
		return false
	var f := ficha as Dictionary
	return FICHAS_PERMITIDAS.has(str(f.get("id", ""))) and not bool(f.get("chefe", false))


## O corpo no mundo pode virar aliado? Animais e qualquer outra ficha: não.
static func pode_ser_aliado(alvo: Node) -> bool:
	if alvo == null:
		return false
	if not RESTRINGIR:
		return true
	if alvo.has_meta("personagem_selvagem"):
		return true          # os personagens do remaster soltos no mapa (17/12/2026)
	if alvo.is_in_group("moradores"):
		return true          # civil capturado (moradores da Dawn, 04/12/2026, pedido do dono): entra na tripulação — e é crime (`Reputacao`)
	return ficha_permitida(alvo.get("ficha"))


## A BOLA DE CAPTURA (17/12/2026, pedido do dono): qualquer ser que não seja boss. Ficam de fora também os vendedores e os personagens de missão
## (grupo "npc" sem ser morador comum), para nenhuma loja ou missão sumir; e o que não é ser vivo (bonecos de treino, cascos).
## `pode_ser_aliado` (acima) continua valendo para o recrutador pago e a roleta.
static func pode_capturar(alvo: Node) -> bool:
	if alvo == null or alvo.is_in_group("player"):
		return false
	if alvo.has_method("boss") and bool(alvo.call("boss")):
		return false
	if alvo.is_in_group(BarrasDeChefes.GRUPO):
		return false
	var ficha: Variant = alvo.get("ficha")
	if ficha is Dictionary and (bool(ficha.get("chefe", false)) or bool(ficha.get("boss", false))):
		return false
	if alvo.is_in_group("moradores"):
		return true
	if alvo.is_in_group("npc"):
		return false
	return ficha is Dictionary or alvo is AnimalDaIlha or alvo is InimigoDoMapa or alvo.is_in_group("bestas_do_mar")


## Espécie de pet (caranguejo, gaivota, bichos domados): desligadas.
static func especie_de_pet_permitida(_especie: String) -> bool:
	return PETS_ANTIGOS_ATIVOS
