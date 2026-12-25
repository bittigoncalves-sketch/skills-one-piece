extends SceneTree
## Consequências (docs/PLANO_CONSEQUENCIAS.md): transições, save e invariantes de TODAS as crises da tabela. Sem cena.
const P := preload("res://src/historia/progressao.gd")
const M := preload("res://src/historia/missoes/missoes.gd")
const R := preload("res://src/historia/consequencias/regras.gd")
const T := preload("res://src/historia/consequencias/tabela_de_crises.gd")
const Loja := preload("res://src/historia/missoes/loja_de_missao.gd")
const Barcos := preload("res://src/historia/npcs/loja_de_barcos.gd")
const ARQ := "user://test_consequencias.json"
const K := "syrup_kaya"
var falhas := 0


func ok(sim: bool, msg: String) -> void:
	print(("OK " if sim else "FALHA ") + msg)
	falhas += 0 if sim else 1


func novo(ate: Array = ["o_mentiroso", "o_plano_do_mordomo"]) -> P:
	var p := P.new()
	p.nivel = 20
	for m: String in ate:
		p.missoes[m] = {"estado": M.ENTREGUE, "abates": 1}
	return p


func armado() -> P:
	var p := novo()
	p.aceitar_missao("a_ladeira")
	return p


func cumprir(p: P, m: String) -> bool:
	if not p.aceitar_missao(m):
		return false
	p.contar_abate(M.dados(m)["alvo"], int(M.dados(m)["meta"]))
	return p.entregar_missao(m)


func ida_e_volta(p: P) -> P:
	p.salvar(ARQ)
	return P.carregar(ARQ)


func _init() -> void:
	# transições
	var p := novo()
	ok(R.estado(p, K) == R.LATENTE and R.avancar(p, K, 9999.0, true) == "", "latente: tempo e distância não perdem nada")
	ok(not p.aceitar_missao("o_capitao_kuro") and not p.aceitar_missao("o_going_merry"), "Kuro e partida esperam a vez")
	p.aceitar_missao("a_ladeira")
	ok(R.estado(p, K) == R.ARMADA and R.armadas(p) == [K], "aceitar a ladeira arma")
	ok(R.avancar(p, K, 59.0, true) == "" and R.avancar(p, K, 0.1, false) == "" and R.avancar(p, K, 59.0, true) == "", "voltar a tempo zera o abandono")
	ok(R.avancar(p, K, 1.5, true) == "abandono" and p.estado_da_missao("o_capitao_kuro") == M.FALHOU, "60 s fora perde")
	ok(R.perder(p, K, "tempo") == "" and R.registrar_queda(p, K) == "" and not R.alvo_abatido(p, "kuro"), "perdida é definitiva")
	p = armado()
	ok(R.avancar(p, K, 1199.0, false) == "" and R.avancar(p, K, 2.0, false) == "tempo", "20 min perde")
	p = armado()
	ok(R.registrar_queda(p, K) == "" and R.registrar_queda(p, K) == "" and R.registrar_queda(p, K) == "quedas", "a 3ª queda perde")
	p = armado()
	p.contar_abate("kuro")
	ok(R.estado(p, K) == R.SALVA and R.registrar_queda(p, K) == "" and R.perder(p, K, "tempo") == "", "salvar é definitivo")
	ok(R.arma_com("os_gatos_de_guarda", p) == "", "salva não arma de novo")

	# conversa: aviso antes de aceitar
	p = novo()
	var l := Loja.new()
	l.npc = "npc_usopp"
	l.progressao = p
	l.executar(p, null, "avisar_risco", "")
	ok(p.estado_da_missao("a_ladeira") == M.DISPONIVEL and "Kaya morre" in l.fala(), "o primeiro clique só avisa")
	l.executar(p, null, "desistir", "")
	ok(not "Kaya morre" in l.fala() and R.estado(p, K) == R.LATENTE, "\"Ainda não\" não custa nada")
	l.executar(p, null, "avisar_risco", "")
	l.executar(p, null, "aceitar", "")
	ok(R.estado(p, K) == R.ARMADA, "aceitar o risco arma")
	ok(R.linha_de_tela(p).contains("20:00") and R.linha_de_tela(p).contains("0 / 3"), "a tela mostra tempo e quedas")

	# save
	R.registrar_queda(p, K)
	R.avancar(p, K, 300.0, false)
	var q := ida_e_volta(p)
	ok(R.estado(q, K) == R.ARMADA and is_equal_approx(R.restam(q, K), 900.0) and "1 / 3" in R.linha_de_tela(q), "recarregar mantém tempo e quedas")
	var velho := novo(["o_mentiroso", "o_plano_do_mordomo", "a_ladeira", "os_gatos_de_guarda"])
	velho.missoes["o_capitao_kuro"] = {"estado": M.ACEITA, "abates": 0}
	velho = ida_e_volta(velho)
	ok(R.armadas(velho).is_empty() and velho.estado_da_missao("o_capitao_kuro") == M.ACEITA, "save antigo no meio do arco não corre risco")
	for lixo: Variant in [{"crises": 3}, {"crises": {K: 7}}, {"crises": {K: {"estado": "xyz"}}}, {"crises": {K: {"estado": "armada", "segundos": "a", "quedas": -9, "fora": 1e300}}}, {"crises": {"outra": {"estado": "perdida"}}}]:
		var s := novo()
		s.sistemas[R.CHAVE] = lixo
		s = ida_e_volta(s)
		ok(R.linha_de_tela(s) != "" or R.armadas(s).is_empty(), "bloco estragado não derruba: %s" % str(lixo).left(60))

	# invariantes de toda crise
	for id: String in T.TABELA:
		var c: Dictionary = T.TABELA[id]
		ok(M.existe(c["perde"]) and M.existe(c["substituta"]) and M.TABELA[c["substituta"]]["so_apos_perder"] == c["perde"], "%s: substituta existe" % id)
		ok(M.dados(c["perde"])["xp"] == M.dados(c["substituta"])["xp"] and M.dados(c["perde"])["ilha"] == M.dados(c["substituta"])["ilha"], "%s: mesmo XP" % id)
		ok(not M.TABELA[c["substituta"]]["npc"] in c["npcs"], "%s: quem dá a substituta está vivo" % id)
		for m: String in M.TABELA:
			if M.TABELA[m]["npc"] in c["npcs"]:
				ok(m == c["perde"], "%s: quem morre só dava a missão perdida (%s)" % [id, m])
		for por in ["tempo", "quedas", "abandono"]:
			ok(c["perdeu"].has(por), "%s: tem texto para %s" % [id, por])

	# perdeu: segue até a rota, sem o navio, e recupera o navio
	p = armado()
	R.perder(p, K, "tempo")
	p.contar_abate("jango")
	ok(p.entregar_missao("a_ladeira") and cumprir(p, "os_gatos_de_guarda"), "a ladeira e os gatos seguem valendo")
	ok(M.atual_do_npc("npc_merry", p) == "a_vinganca_de_merry" and not p.aceitar_missao("o_going_merry"), "a vingança vem antes da partida")
	var cena := CenaDeMissao.new()
	cena.progressao = p
	cena.missao = "o_going_merry"
	ok("presente dela" in str(cena._dados()["oferta"]) and not CenaDeMissao.recompensas("o_going_merry", p).any(func(r: Array) -> bool: return r[0] == "icone_barco")
		and CenaDeMissao.recompensas("o_going_merry").any(func(r: Array) -> bool: return r[0] == "icone_barco"), "a cena de entrega fala dela no passado e não promete barco")
	cena.free()
	ok(not R.barco_liberado(p, "navio_going_merry"), "sem vingança o Merry não está à venda")
	ok(cumprir(p, "a_vinganca_de_merry") and cumprir(p, "o_going_merry"), "vingança e partida se cumprem")
	ok(p.desbloqueios["ilha_setima"] and not p.barcos.has("navio_going_merry"), "a rota abre, o navio não vem")
	q = ida_e_volta(p)
	ok(q.desbloqueios["ilha_setima"] and not q.barcos.has("navio_going_merry") and R.npc_ausente(q, "npc_kaya"), "recarregar não devolve o navio nem a Kaya")
	ok(R.barco_liberado(q, "navio_going_merry") and Barcos.preco_de("navio_going_merry") == 5000, "vingada, o Merry fica à venda por 5000")

	# salvou: tudo como antes
	p = armado()
	p.contar_abate("jango")
	p.entregar_missao("a_ladeira")
	ok(cumprir(p, "os_gatos_de_guarda") and cumprir(p, "o_capitao_kuro") and cumprir(p, "o_going_merry"), "salvou: a cadeia segue igual")
	q = ida_e_volta(p)
	ok(q.barcos.has("navio_going_merry") and not R.npc_ausente(q, "npc_kaya") and R.estado(q, K) == R.SALVA, "salvou: ganha o navio e a Kaya vive")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQ))
	print("CONSEQUENCIAS falhas=%d" % falhas)
	quit(1 if falhas else 0)
