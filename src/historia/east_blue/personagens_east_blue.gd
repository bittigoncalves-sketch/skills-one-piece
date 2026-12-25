class_name PersonagensEastBlue
extends RefCounted
# ============================================================================
#  PERSONAGENS DO EAST BLUE NO MAPA (17/10/2026).
#
#  Quem é personagem: peça `modelo` cujo modelo da loja tem o comportamento
#  `mine_piece` (categoria "East Blue (Mine Piece)", registrada por
#  tools/mine_piece/registrar_na_loja.gd). No JOGO a peça some e o personagem vivo
#  (`PersonagemMinePiece`) nasce no chão dela, virado para onde ela estava virada — a
#  mesma regra dos NPCs e do ninho de inimigo. No "Testar" do editor a peça continua
#  modelo parado (o editor não pode perder o nó da peça).
#
#  O dono move, tira e põe personagens pelo editor de mapa, como qualquer peça.
# ============================================================================


const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")


static func ligar_no_mapa(raiz: Node3D, mapa: Dictionary, biblioteca: BibliotecaDeModelos) -> Array[PersonagemMinePiece]:
	var saida: Array[PersonagemMinePiece] = []
	if raiz == null or biblioteca == null:
		return saida
	var caixas := Ilhas.caixas(mapa)
	for p: Dictionary in mapa.get("pecas", []):
		if p.get("tipo", "") != "modelo":
			continue
		var modelo := str(p.get("modelo", ""))
		if not biblioteca.tem(modelo):
			continue
		var bandido_do_mapa := biblioteca.comportamento_do_modelo(modelo) == NinhoDeInimigo.BANDIDO and not NinhoDeInimigo.bandido_antigo_ativo
		if biblioteca.comportamento_do_modelo(modelo) != DadosEastBlue.COMPORTAMENTO and not bandido_do_mapa:
			continue
		var ficha := DadosEastBlue.ficha("bandit") if bandido_do_mapa else DadosEastBlue.ficha_do_modelo(modelo)
		if ficha.is_empty():
			push_warning("[PersonagensEastBlue] modelo sem ficha: " + modelo)
			continue
		var pers := PersonagemMinePiece.new()
		pers.set_meta("peca_do_mapa", true)      # o convidado do co-op monta a mesma peça (ver `EspelhoDeEntidades._descrever`)
		pers.set_meta("semente_da_variante", absi(String(p["id"]).hash()))      # a mesma peça, sempre o mesmo corpo
		# Ficha com arte própria (`pi_*`, 25/11/2026): a peça do mapa pode ainda citar o modelo do mod; o visual é o da ficha.
		var onde := NinhoDeInimigo.pe_da_peca(p)
		if TropaDoCapitao.sorteado(str(ficha.get("id", "")), Ilhas.ilha_em(caixas, onde, 0.0), String(p["id"]).hash()):
			pers.set_meta("capitao", true)
		pers.montar(ficha, str(ficha.get("modelo", modelo)) if ficha.has("modelo_do_mod") else modelo)
		pers.name = "MP_" + String(p["id"])
		# Posição e giro ANTES de entrar na árvore (docs/erros.md, 16/09).
		pers.position = NinhoDeInimigo.pe_da_peca(p)
		pers.rotation.y = deg_to_rad((p["rotacao_graus"] as Vector3).y)
		pers.ponto_de_origem = pers.position
		pers.yaw_de_origem = pers.rotation.y
		var peca := raiz.get_node_or_null(NodePath(String(p["id"])))
		if peca != null:
			raiz.remove_child(peca)
			peca.queue_free()
		raiz.add_child(pers)
		saida.append(pers)
		if pers.has_meta("capitao"):
			for soldado in TropaDoCapitao.comandados(ficha, pers):
				raiz.add_child(soldado)
				saida.append(soldado)
	return saida
