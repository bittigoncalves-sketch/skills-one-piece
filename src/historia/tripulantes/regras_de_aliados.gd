extends RefCounted
## QUEM PODE SER ALIADO / PET (26/11/2026, pedido do dono): só o PIRATA BÁSICO e o MARINHEIRO BÁSICO (fichas `pirate` e `marine` do East Blue).
## Atiradores (pirata/marinheiro com mosquete) entram depois, como outras fichas desta lista. Fonte única: recrutamento por captura, pets, doma e a
## roleta do Barba Negra consultam este arquivo; o código dos pets antigos (caranguejo, gaivota, domados) e da roleta continua no projeto, DESLIGADO
## por `PETS_ANTIGOS_ATIVOS` (gatilho para religar: o dono pedir de volta; é uma constante).
const FICHAS_PERMITIDAS: Array[String] = ["pirate", "marine"]
## `static var` (não const) para os testes dos sistemas antigos ligarem o código dormante e provarem que religar é só trocar isto.
## false = qualquer ficha capturável pode ser aliado (o recrutamento volta ao que era antes de 26/11/2026). Só os testes da mecânica de captura desligam.
static var RESTRINGIR := true
static var PETS_ANTIGOS_ATIVOS := false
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
	return ficha_permitida(alvo.get("ficha"))


## Espécie de pet (caranguejo, gaivota, bichos domados): desligadas.
static func especie_de_pet_permitida(_especie: String) -> bool:
	return PETS_ANTIGOS_ATIVOS
