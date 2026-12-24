extends RefCounted
## O CLONE SEM O MOD (24/12/2026, docs/BUG_MODO_HISTORIA_CARREGANDO_2026-12-24.md). `src/minecraft/gerado/` é código
## traduzido do Mine Piece e fica fora do git; num clone novo ele não existe. A camada `Mc` tem de compilar e o Modo
## História tem de carregar mesmo assim: aqui ficam o procedure que não faz nada e as variáveis de reserva.
## Sem `class_name` de propósito (preload): não depende do cache de classes.

const GERADO := "res://src/minecraft/gerado/variaveis_do_mod.gd"
const AVISO := "Arquivos locais do Mine Piece ausentes: o jogo roda sem as funções do mod (veja docs/BUG_MODO_HISTORIA_CARREGANDO_2026-12-24.md)."


## Só os campos que o código VERSIONADO lê. GATILHO: ler um campo novo de `PlayerVariables` fora de `gerado/` → pôr aqui.
class VariaveisDeReserva:
	extends RefCounted
	var PlayerDevilFruit = McItem.pilha(null, 0)
	var PlayerSelectName := ""
	var PlayerSelectNumber := 0.0
	var PlayerSelectCost := 0.0
	var PlayerSelectCostOrgin := 0.0
	var PlayerBounty := 0.0
	var PlayerBountyOld := -1.0
	var PlayerSkill1 := 0.0
	var PlayerEnergy := 0.0
	var PlayerEnergyMAX := 200.0
	var PlayerLevel := 1.0
	var PlayerBattleMode := true
	var UseDevilAbilities := false
	func syncPlayerVariables(_e: Variant = null) -> void: pass


static var presente: bool = ResourceLoader.exists(GERADO)


## Uma instância de `PlayerVariables`/`MapVariables`/`WorldVariables` (a do mod quando existe).
static func variaveis(classe: String) -> RefCounted:
	if presente:
		return (load(GERADO) as GDScript).get_script_constant_map()[classe].new()
	return VariaveisDeReserva.new()


## `McVariaveisDoMod.REGRAS` (vazio sem o mod: valem só as regras vanilla).
static func regras() -> Dictionary:
	return (load(GERADO) as GDScript).get_script_constant_map()["REGRAS"] if presente else {}


## Procedure de reserva: aceita qualquer assinatura e devolve null.
static func execute(..._args: Array) -> Variant:
	return null
