class_name ItensDeFruta
extends RefCounted
## FRUTAS COMO ITENS DO INVENTÁRIO (25/11/2026, pedido do dono: "passar todas as frutas para o inventário normal, de vez"): a aba FRUTAS acabou.
## Akuma no Mi = pilha `akuma:<id>`; fruta do pomar (comida de domar) = pilha `pomar:<id>`; as duas empilham até 64 e entram na hotbar/mochila como
## qualquer item. Comer a Akuma: botão direito com ela na mão (ou no slot da mochila); a do pomar fica "na mão" quando seu slot da hotbar está selecionado.
## A posse é do INVENTÁRIO; `ProgressaoDoPersonagem.frutas_compradas/frutas_do_pomar` só guardam o EXCEDENTE que não coube (e saves antigos até migrarem).
const AKUMA := "akuma:"
const POMAR := "pomar:"
const LIMITE := 64
## O item do OCEAN MAN é a FLECHA DO STAND (23/12/2026, pedido do dono): crava-se no peito para obter o Stand. O poder segue com o id `ocean_man`.
const FLECHA := "akuma:ocean_man"
const ICONE_DA_FLECHA := "res://assets/ui/frutas/flecha_do_stand.png"
## Todo Stand é obtido por uma flecha (23/12/2026): id do poder → nome do Stand. Um Stand novo entra aqui e o resto (nome, ícone, gesto, loja do Dio) segue.
const STANDS := {"ocean_man": "OCEAN MAN", "the_world": "THE WORLD", "hierophant_green": "HIEROPHANT GREEN",
	"magicians_red": "MAGICIAN'S RED", "silver_chariot": "SILVER CHARIOT", "star_platinum": "STAR PLATINUM",
	"emperor": "EMPEROR", "sex_pistols": "SEX PISTOLS", "aerosmith": "AEROSMITH", "cream": "CREAM", "white_album": "WHITE ALBUM"}
## Pasta dos ícones 2D novos (Codex, 32×32, nome = id do modelo da fruta; aliases usam o da base).
const PASTA_ICONES := "res://assets/ui/frutas/akuma/"
static var _texturas := {}


## Comer a Akuma `tag` (botão direito). `confirmado`: o jogador já aceitou perder a fruta que tem no corpo.
## `so_validar`: só confere (sem comer) e devolve "pode". Devolve {"estado": "comeu" | "pode" | "confirmar" | "igual" | "falhou", "texto": aviso}.
static func comer(prog: ProgressaoDoPersonagem, tag: String, confirmado: bool, so_validar := false) -> Dictionary:
	var id := id_de(tag)
	var nome_novo := nome(tag)
	if e_flecha(tag):
		return _cravar_flecha(prog, id, confirmado, so_validar)
	if prog.fruta == id:
		return {"estado": "igual", "texto": "Você já está com a %s" % nome_novo}
	var antiga := prog.fruta
	if not antiga.is_empty() and not confirmado:
		return {"estado": "confirmar", "texto": "Comer a %s faz perder a %s — botão direito de novo para confirmar" % [nome_novo, PerfilDeFrutas.nome_da_fruta(antiga)]}
	if so_validar:
		# Pode comer: quem chamou anima o gesto (com som) e chama `comer` de verdade ao fim (`so_validar = false`).
		if id != KitDoBuilder.ID and prog.quantas_akuma(id) <= 0:
			return {"estado": "falhou", "texto": "Não deu para comer a %s" % nome_novo}
		return {"estado": "pode", "texto": ""}
	var ok := prog.comer_fruta(id) if id == KitDoBuilder.ID else prog.comer_fruta_comprada(id)
	if not ok:
		return {"estado": "falhou", "texto": "Não deu para comer a %s" % nome_novo}
	return {"estado": "comeu", "texto": "Comeu a %s%s  ·  Z, X, C e V na barra" % [nome_novo, "" if antiga.is_empty() else "  ·  perdeu a %s" % PerfilDeFrutas.nome_da_fruta(antiga)]}


static func _cravar_flecha(prog: ProgressaoDoPersonagem, id: String, confirmado: bool, so_validar: bool) -> Dictionary:
	var antiga := prog.fruta
	if antiga == id:
		return {"estado": "igual", "texto": "A flecha não reage  ·  o %s já está com você" % STANDS[id]}
	if not antiga.is_empty() and not confirmado:
		return {"estado": "confirmar", "texto": "Cravar a %s faz perder a %s — botão direito de novo para confirmar" % [nome(tag_akuma(id)), PerfilDeFrutas.nome_da_fruta(antiga)]}
	if so_validar and prog.quantas_akuma(id) > 0:
		return {"estado": "pode", "texto": ""}
	if so_validar or not prog.comer_fruta_comprada(id):
		return {"estado": "falhou", "texto": "Você não tem a %s" % nome(tag_akuma(id))}
	return {"estado": "comeu", "texto": "O %s despertou%s  ·  %s na barra" % [STANDS[id], "" if antiga.is_empty() else "  ·  perdeu a %s" % PerfilDeFrutas.nome_da_fruta(antiga), ", ".join(golpes(id).keys().filter(func(k: String) -> bool: return k != "M1"))]}


static func tag_akuma(id: String) -> String:
	return AKUMA + id


static func tag_pomar(id: String) -> String:
	return POMAR + id


static func e_akuma(tag: String) -> bool:
	return tag.begins_with(AKUMA)


## A `tag` é uma flecha (crava-se no peito em vez de comer)?
static func e_flecha(tag: String) -> bool:
	return e_akuma(tag) and STANDS.has(id_de(tag))


static func icone_da_flecha(id: String) -> String:
	var proprio := "res://assets/ui/frutas/flecha_%s.png" % id
	return proprio if ResourceLoader.exists(proprio) else ICONE_DA_FLECHA


static func e_do_pomar(tag: String) -> bool:
	return tag.begins_with(POMAR)


static func e_de(tag: String) -> bool:
	return e_akuma(tag) or e_do_pomar(tag)


static func id_de(tag: String) -> String:
	return tag.trim_prefix(AKUMA).trim_prefix(POMAR)


static func nome(tag: String) -> String:
	var id := id_de(tag)
	if e_flecha(tag):
		return "Flecha do Stand" if tag == FLECHA else "Flecha do %s" % STANDS[id]
	if e_akuma(tag):
		return KitDoBuilder.NOME if id == KitDoBuilder.ID else PerfilDeFrutas.nome_da_fruta(id)
	var bib := MapaMontador.biblioteca_em_uso()
	return str(bib.info(id)["nome"]) if bib != null and bib.tem(id) else id.trim_prefix("fruta_").capitalize()


static func caminho_do_icone(tag: String) -> String:
	var id := id_de(tag)
	if e_flecha(tag):
		return icone_da_flecha(id)
	if e_akuma(tag) and ConteudoDoMod.fruta_em_branco(id):
		return PerfilDeFrutas.imagem_na_loja(id)
	if e_akuma(tag):
		var novo := PASTA_ICONES + TreeAndFruitGenerator.id_do_modelo(id) + ".png"
		if ResourceLoader.exists(novo):
			return novo
	return PerfilDeFrutas.imagem_na_loja(id)


static func icone(tag: String) -> Texture2D:
	if _texturas.has(tag):
		return _texturas[tag]
	var caminho := caminho_do_icone(tag)
	var tex: Texture2D = load(caminho) as Texture2D if ResourceLoader.exists(caminho) else null
	_texturas[tag] = tex
	return tex


## Cores por raridade (poder 1–5): Comum, Incomum, Rara, Épica, Lendária. Usadas no brilho do slot e na borda da dica.
const COR_DA_RARIDADE := [Color("b8c4c8"), Color("6fd36f"), Color("4aa8ff"), Color("c06bff"), Color("ffc233")]


static func cor_da_raridade(tag: String) -> Color:
	return COR_DA_RARIDADE[clampi(PerfilDeFrutas.poder_da_fruta(id_de(tag)), 1, 5) - 1]


## Nomes dos golpes Z/X/C/V da fruta (vazio se a fruta não tem kit nativo catalogado).
static func golpes(id: String) -> Dictionary:
	if AkumaRegras.contem(id):
		var d := {}
		for t: String in AkumaRegras.GOLPES[id]:
			d[t] = str(AkumaRegras.golpe(id, t).nome)
		return d
	match id:
		"hie_hie": return HieRegras.NOME
		"gura_gura": return GuraRegras.NOME
		"moku_moku": return MokuRegras.NOME
		"suna_suna": return SunaRegras.NOME
		"magu_magu": return MaguRegras.NOME
		"mera_mera": return MeraRegras.NOME
	return {}


## Texto da dica no inventário: nome, raridade e os 4 golpes (quando conhecidos).
static func ficha(tag: String) -> String:
	var id := id_de(tag)
	var linhas: Array[String] = [nome(tag)]
	if e_akuma(tag):
		linhas.append("%s  ·  poder %d" % [PerfilDeFrutas.raridade_da_fruta(id), PerfilDeFrutas.poder_da_fruta(id)])
		var g := golpes(id)
		for t: String in ["Z", "X", "C", "V", "B", "N", "F", "G"]:
			if g.has(t):
				linhas.append("%s  %s" % [t, str(g[t])])
		linhas.append("botão direito: cravar no peito e obter o Stand" if tag == FLECHA else "botão direito: comer")
	else:
		linhas.append("fruta do pomar")
	return "\n".join(linhas)
