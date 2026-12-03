extends SceneTree
## Suna Suna nova (29/11/2026): regras puras (números, tetos, onda).
##   godot --headless --path . --script tools/dev_tests/test_suna_nova.gd
var ok := 0
var falhas := 0

func _init() -> void:
	rodar.call_deferred()

func confere(cond: bool, msg: String) -> void:
	if cond:
		ok += 1
	else:
		falhas += 1
		print("FALHOU: ", msg)

func rodar() -> void:
	for t: String in ["Z", "X", "C", "V"]:
		confere(SunaRegras.NUMERO.has(t) and SunaRegras.NOME.has(t) and SunaRegras.CUSTO.has(t) and SunaRegras.RECARGA.has(t) and SunaRegras.PREPARO.has(t), "ficha completa da " + t)
	confere(SunaRegras.NOME["Z"] == "Desert Spada" and SunaRegras.NOME["X"] == "Sables" and SunaRegras.NOME["C"] == "Desert Girasole" and SunaRegras.NOME["V"] == "Ground Secco", "os quatro nomes aprovados")
	confere(SunaRegras.RECARGA["Z"] == 5.0 and SunaRegras.RECARGA["X"] == 12.0 and SunaRegras.RECARGA["C"] == 14.0 and SunaRegras.RECARGA["V"] == 20.0, "recargas 5/12/14/20")
	confere(SunaRegras.NUMERO["Z"] == 21 and SunaRegras.NUMERO["X"] == 22 and SunaRegras.NUMERO["C"] == 24 and SunaRegras.NUMERO["V"] == 25, "teclas 21/22/24/25 (as mesmas da Hie e da Magu)")
	confere(SunaRegras.permitido(0.0, 12.0, 40.0) == 12.0 and is_equal_approx(SunaRegras.permitido(35.0, 12.0, 40.0), 5.0) and SunaRegras.permitido(40.0, 12.0, 40.0) == 0.0, "teto por alvo")
	confere(is_equal_approx(SunaRegras.escala_segurando(0.0, 0.8), 0.45) and is_equal_approx(SunaRegras.escala_segurando(5.0, 0.8), 1.0), "o efeito cresce de 0,45 a 1")
	confere(SunaRegras.raio_da_onda(0.0) == 0.0 and is_equal_approx(SunaRegras.raio_da_onda(SunaRegras.V_ONDA), SunaRegras.V_RAIO) and SunaRegras.raio_da_onda(99.0) == SunaRegras.V_RAIO, "a onda vai a 20 m em 0,8 s")
	confere(SunaRegras.opacidade_do_deserto(0.0) == 1.0 and SunaRegras.opacidade_do_deserto(SunaRegras.V_DURACAO) == 0.0 and SunaRegras.opacidade_do_deserto(SunaRegras.V_DURACAO - 1.0) == 0.5, "o deserto some nos últimos 2 s")
	confere(is_equal_approx(SunaRegras.cura_da_passiva(100.0), 12.0), "passiva cura 12 % do dano")
	confere(SunaRegras.X_DANO_TIQUE * (SunaRegras.X_DURACAO / SunaRegras.X_TIQUE) > SunaRegras.X_TETO, "X: o teto limita quem fica o tornado inteiro")
	confere(SunaRegras.C_DANO_TIQUE * (SunaRegras.C_DURACAO / SunaRegras.C_TIQUE) > SunaRegras.C_TETO, "C: o teto limita quem fica no poço inteiro")
	confere(SunaRegras.V_DANO_TIQUE * (SunaRegras.V_DURACAO / SunaRegras.V_TIQUE) > SunaRegras.V_TETO, "V: o teto limita quem fica no deserto inteiro")
	confere(SunaRegras.dano_total("Z") < 125.0 and SunaRegras.dano_total("X") < 125.0 and SunaRegras.dano_total("C") < 125.0 and SunaRegras.dano_total("V") < 125.0, "nenhum golpe passa da metade da vida do inimigo comum (250)")
	confere(SunaRegras.C_LENTO < SunaRegras.V_LENTO and SunaRegras.V_LENTO < 1.0, "areia movediça prende mais que o seco")
	for n in ["areia_duna_64", "areia_rachada_64", "areia_movedica_512", "redemoinho_areia_256", "lamina_areia_256", "grao_areia_32", "poeira_areia_flipbook_4x4"]:
		confere(SunaVisual.tem(n), "arte do Codex presente: " + n)
	print("test_suna_nova: %d ok, %d falhas" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
