class_name Esgrima
extends RefCounted
## ESGRIMA BÁSICA (17/12/2026): o estilo de TODAS as lâminas do Modo História. Os 4 cortes do clique e as técnicas Z/X/C/V tocam os clipes
## assados do Blender (`tools/bake_esgrima.gd`); o relógio, o contato e o dano dos cliques continuam no executor direcional.
## Base de guarda/aparo/dano: `espada.tres`. A espada que uma fruta põe na mão (Pika) não usa este estilo.

## `false` devolve os golpes, a habilidade R e o Z/X de madeira do Epic Fight (os testes deles desligam por conta própria).
static var ligada := true

const BASE := preload("res://src/combat/direcional/estilos/espada.tres")
const CLIPE := "res://assets/animations/esgrima_%s.res"
## Clique: encaixe do executor → clipe. FRENTE era a estocada; na esgrima é o corte de baixo para cima.
const CORTES := {
	GolpeDirecional.Direcao.PARA_ESQUERDA: ["direita", "Corte direita → esquerda"],
	GolpeDirecional.Direcao.PARA_DIREITA: ["esquerda", "Corte esquerda → direita"],
	GolpeDirecional.Direcao.DE_CIMA: ["cima", "Corte descendente"],
	GolpeDirecional.Direcao.FRENTE: ["baixo", "Corte ascendente"],
}
const PREPARO_DO_CORTE := 0.23
const ATIVO_DO_CORTE := 0.15
## Técnicas: encaixe, duração do clipe e instantes (s) em que cada onda/impacto sai (quadro da animação ÷ 45).
const TECNICAS := {
	"Z": {"encaixe": GolpeDirecional.Direcao.HABILIDADE, "clipe": "z", "duracao": 1.067, "instantes": [0.489]},
	"X": {"encaixe": GolpeDirecional.Direcao.HABILIDADE_2, "clipe": "x", "duracao": 1.378, "instantes": [0.222, 0.378, 0.533, 0.689]},
	"C": {"encaixe": GolpeDirecional.Direcao.HABILIDADE_3, "clipe": "c", "duracao": 1.4, "instantes": [0.711]},
	"V": {"encaixe": GolpeDirecional.Direcao.HABILIDADE_4, "clipe": "v", "duracao": 1.6, "instantes": [0.511, 0.667, 0.867, 1.067]},
}

static var _cache: EstiloCorpoACorpo


static func estilo() -> EstiloCorpoACorpo:
	if _cache != null:
		return _cache
	var e := BASE.duplicate(true) as EstiloCorpoACorpo
	e.id = &"esgrima"
	e.nome = "Esgrima"
	var golpes: Array[GolpeDirecional] = []
	for direcao: int in CORTES:
		var g := (BASE.golpe_para(direcao as GolpeDirecional.Direcao)).duplicate(true) as GolpeDirecional
		var duracao := (load(CLIPE % CORTES[direcao][0]) as Animation).length
		_vestir(g, CORTES[direcao][0], CORTES[direcao][1], PREPARO_DO_CORTE, ATIVO_DO_CORTE, duracao)
		golpes.append(g)
	for slot: String in TECNICAS:
		var t: Dictionary = TECNICAS[slot]
		var g := (BASE.golpes[0] as GolpeDirecional).duplicate(true) as GolpeDirecional
		var instantes: Array = t.instantes
		var preparo: float = instantes[0] - 0.05
		_vestir(g, t.clipe, "Técnica " + slot, preparo, float(instantes.back()) - preparo + 0.1, t.duracao)
		g.direcao = t.encaixe
		g.sem_contato = true          # o dano das técnicas é das ondas (`TecnicasDeEsgrima`)
		golpes.append(g)
	e.golpes = golpes
	e.sequencia_cliques = [GolpeDirecional.Direcao.PARA_ESQUERDA, GolpeDirecional.Direcao.PARA_DIREITA,
		GolpeDirecional.Direcao.DE_CIMA, GolpeDirecional.Direcao.FRENTE] as Array[int]
	e.janela_sequencia = 1.0
	EstiloEpicFight._respeitar_invariantes(e)
	_cache = e
	return e


static func _vestir(g: GolpeDirecional, clipe: String, nome: String, preparo: float, ativo: float, duracao: float) -> void:
	g.id = StringName("esgrima_" + clipe)
	g.nome = nome
	g.clipe = CLIPE % clipe
	g.velocidade_clipe = 1.0
	g.preparo = preparo
	g.ativo = ativo
	g.recuperacao = maxf(duracao - preparo - ativo, 0.05)
	g.chaves = []
