class_name Reputacao
extends RefCounted
# ============================================================================
#  REPUTAÇÃO (04/12/2026, pedido do dono): RECOMPENSA (pirata) × HONRA (marinha). Não há escolha de lado — o jogador É o que os atos dele dizem:
#  recompensa maior que a honra → PIRATA; honra maior → MARINHA; empate (ex.: 0 × 0) → CIVIL.
#    • sobe a RECOMPENSA: roubar morador, matar morador, matar marinheiro, capturar morador (pokébola);
#    • sobe a HONRA: derrotar pirata (e bandido), entregar missão de NPC.
#  As duas só sobem (atos não se desfazem). A recompensa daqui NÃO é o XP do Mine Piece (que o mod também chama de bounty): é a ficha criminal.
#  Mora em `progressao.sistemas["reputacao"]` = {recompensa, honra} → vai no save sem mexer no formato.
#  Os valores são decisão minha (04/12/2026), escolhidos para o limite de 1000 das raids (`LIMITE_DAS_RAIDS`) vir em ~20 abates ou ~8 missões:
#  ajustar SÓ aqui. GATILHO: se o dono pedir que atos opostos descontem (ex.: pirata que vira herói), trocar `somar` por saldo com piso 0.
# ============================================================================

const SISTEMA := "reputacao"
const LIMITE_DAS_RAIDS := 1000          # honra OU recompensa ≥ isto: os cartazes de procurado aparecem (`CartazesDeProcurado`)

## Ato → {campo, valor, texto do aviso}.
const ATOS := {
	"roubar_morador": {"campo": "recompensa", "valor": 60, "texto": "Roubo"},
	"matar_morador": {"campo": "recompensa", "valor": 150, "texto": "Morador morto"},
	"capturar_morador": {"campo": "recompensa", "valor": 120, "texto": "Morador capturado"},
	"matar_marinheiro": {"campo": "recompensa", "valor": 100, "texto": "Marinheiro abatido"},
	"matar_oficial_marinha": {"campo": "recompensa", "valor": 400, "texto": "Oficial da Marinha abatido"},
	"derrotar_pirata": {"campo": "honra", "valor": 50, "texto": "Pirata derrotado"},
	"derrotar_bandido": {"campo": "honra", "valor": 40, "texto": "Bandido derrotado"},
	"derrotar_capitao_pirata": {"campo": "honra", "valor": 400, "texto": "Capitão pirata derrotado"},
	"entregar_missao": {"campo": "honra", "valor": 150, "texto": "Missão cumprida"},
}

const PIRATA := "pirata"
const MARINHA := "marinha"
const CIVIL := "civil"

## O lado do jogador LOCAL, para quem decide hostilidade a cada quadro (`CerebroMinePiece._hostil_a`) sem achar o progresso.
## Atualizado por `registrar` e `sincronizar` (o painel chama ao mudar o progresso). Co-op: vale o lado de quem roda o servidor (limitação declarada).
static var lado_do_jogador := CIVIL


static func sincronizar(prog: Object) -> void:
	lado_do_jogador = lado(prog) if prog != null else CIVIL


static func recompensa(prog: Object) -> int:
	return int(_dados(prog).get("recompensa", 0))


static func honra(prog: Object) -> int:
	return int(_dados(prog).get("honra", 0))


## O lado pelos atos: pirata, marinha ou civil (empate).
static func lado(prog: Object) -> String:
	var fixo := str(_dados(prog).get("lado_fixo", ""))      # personagem pronto (Lucci): os atos não mudam o lado
	if fixo == MARINHA or fixo == PIRATA:
		return fixo
	var r := recompensa(prog)
	var h := honra(prog)
	if r > h:
		return PIRATA
	if h > r:
		return MARINHA
	return CIVIL


## Prende o personagem a um lado (marinha/pirata) para sempre; fica gravado no save.
static func fixar_lado(prog: Object, qual: String) -> void:
	var d := _dados(prog)
	if str(d.get("lado_fixo", "")) == qual:
		return
	d["lado_fixo"] = qual
	prog.call("gravar_dados", SISTEMA, d)
	sincronizar(prog)


## O valor que conta para o lado atual (o maior dos dois).
static func maior(prog: Object) -> int:
	return maxi(recompensa(prog), honra(prog))


## Os cartazes (raids) já apareceram?
static func raids_liberadas(prog: Object) -> bool:
	return maior(prog) >= LIMITE_DAS_RAIDS


## Registra um ato (`ATOS`). Devolve {campo, valor, texto, lado_antes, lado_depois} ou {} se o ato não existe / sem progresso.
static func registrar(prog: Object, ato: String, vezes := 1) -> Dictionary:
	if prog == null or not ATOS.has(ato) or vezes <= 0:
		return {}
	var a: Dictionary = ATOS[ato]
	var antes := lado(prog)
	var d := _dados(prog)
	var campo := str(a["campo"])
	d[campo] = int(d.get(campo, 0)) + int(a["valor"]) * vezes
	prog.call("gravar_dados", SISTEMA, d)
	sincronizar(prog)
	return {"campo": campo, "valor": int(a["valor"]) * vezes, "texto": str(a["texto"]), "lado_antes": antes, "lado_depois": lado(prog)}


## Qual ato é derrotar este personagem do East Blue ("" = nenhum). `faccao` da ficha: "marinha", "pirata:<bando>", "nenhuma" (bandidos)…
static func ato_de_derrota(ficha: Dictionary) -> String:
	var faccao := str(ficha.get("faccao_original", ficha.get("faccao", "")))
	var chefe := bool(ficha.get("chefe", false))
	if faccao == "marinha":
		return "matar_oficial_marinha" if chefe else "matar_marinheiro"
	if faccao.begins_with("pirata:") or faccao.begins_with("raid:"):
		return "derrotar_capitao_pirata" if chefe else "derrotar_pirata"
	if faccao == "nenhuma":
		return "derrotar_bandido"
	return ""


## "฿ 1.250" (milhar com ponto, como no anime) — para o CARTAZ (Label3D, fonte padrão, que tem o ฿).
static func em_berries(valor: int) -> String:
	return "฿ " + com_milhar(valor)


## "1.250 berries" — para a HUD: a fonte do Minecraft não tem ฿ (sai "."; foto de 04/12/2026).
static func em_berries_texto(valor: int) -> String:
	return com_milhar(valor) + " berries"


static func com_milhar(valor: int) -> String:
	var s := str(absi(valor))
	var saida := ""
	while s.length() > 3:
		saida = "." + s.substr(s.length() - 3) + saida
		s = s.substr(0, s.length() - 3)
	return s + saida


static func _dados(prog: Object) -> Dictionary:
	if prog == null:
		return {}
	return prog.call("dados_de", SISTEMA)
