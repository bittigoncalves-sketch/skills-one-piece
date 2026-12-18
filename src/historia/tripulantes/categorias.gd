extends RefCounted
## CATEGORIAS (17/12/2026, pedido do dono: "categorizar cada criatura para que quando entre no time esteja categorizado o que cada um consegue fazer").
## Gente: a categoria é a CLASSE, decidida pelo que a pessoa era (quem atira vira atirador, o pescador vira navegador...). Bicho: a categoria sai
## do que o jogo realmente o deixa fazer (montar, voar, nadar, lutar). Nada aqui promete o que não existe.
const C := preload("res://src/historia/tripulantes/companheiros.gd")
const Tripulacao := preload("res://src/historia/navios/tripulacao.gd")
const FichaMontaria := preload("res://src/historia/pets/ficha_montaria.gd")
## Ofício do morador capturado → classe.
const CLASSE_DO_OFICIO := {"Pescador": "navegador", "Padeiro": "medico", "Lavadeira": "musico", "Tecelã": "musico", "Pastor": "domador",
	"Aprendiz": "cartografo", "Moradora": "arqueologo", "Carpinteiro": "guerreiro", "Lenhador": "guerreiro", "Lavrador": "guerreiro"}


## Classe de quem está sendo capturado ("" = deixa a tripulação sortear a que falta).
static func classe_de(alvo: Node) -> String:
	if alvo.has_meta("personagem_selvagem"):
		return str(alvo.get_meta("personagem_selvagem"))
	if alvo.get("oficio") != null:
		return str(CLASSE_DO_OFICIO.get(str(alvo.get("oficio")), ""))
	if alvo.has_node("AtiradorDeMosquete"):
		return "atirador"
	return "guerreiro" if alvo.get("ficha") is Dictionary or alvo is InimigoDoMapa else ""


## O que um bicho consegue fazer. Vazio para gente.
static func do_bicho(prog: ProgressaoDoPersonagem, bib: BibliotecaDeModelos, id: String) -> Array[String]:
	var saida: Array[String] = []
	if Tripulacao.e_humano(id) or not prog.tem_pet(id):
		return saida
	var especie := prog.especie_do_pet(id)
	var modelo := "caranguejo_grande" if especie == "caranguejo" else especie
	if bib != null and FichaMontaria.classificado(bib, modelo):
		saida.append("Montaria")
	var ficha: Dictionary = FichaMontaria.animal(bib, especie) if bib != null and bib.tem(especie) else {}
	if ficha.is_empty():
		ficha = prog.pets[id].get("ficha", {})
	var tipo := Tripulacao.categoria(especie, bib)
	if tipo == Tripulacao.Categoria.AVE or FichaDeAnimal.voa(ficha):
		saida.append("Voador")
	if tipo == Tripulacao.Categoria.MARINHA or prog.pets[id].get("aquatico", false):
		saida.append("Aquático")
	if float(ficha.get("dano", 0)) > 0.0 or CatalogoDePets.existe(especie):
		saida.append("Combatente")
	if saida.is_empty():
		saida.append("Companhia")
	return saida


const EXPLICA := {"Montaria": "você monta nele (Y)", "Voador": "acompanha voando", "Aquático": "acompanha nadando",
	"Combatente": "luta em guarda ou agressivo", "Companhia": "segue você e vigia o navio"}


## Uma linha para os cards e avisos: "Categoria: o que faz".
static func resumo(prog: ProgressaoDoPersonagem, bib: BibliotecaDeModelos, id: String) -> String:
	var do_animal := do_bicho(prog, bib, id)
	if not do_animal.is_empty():
		return "%s: %s" % [" + ".join(do_animal), "; ".join(do_animal.map(func(c: String) -> String: return str(EXPLICA[c])))]
	var classe := str(C.dados(prog, id).get("classe", ""))
	var d: Dictionary = C.CLASSES.get(classe, {})
	return "%s: %s" % [d.get("nome", "Sem categoria"), d.get("efeito", "")]
