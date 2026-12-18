extends SceneTree
## Ouro por abate (17/12/2026): (1 + nível do inimigo / 20), chefe × 25.
##   godot --headless --path . --script res://tools/dev_tests/test_ouro_por_abate.gd
var passou := 0
var falhas := 0
func ok(nome: String, cond: bool) -> void:
	print("%s %s" % ["OK" if cond else "FALHA", nome])
	if cond: passou += 1
	else: falhas += 1
func _init() -> void:
	var p := ProgressaoDoPersonagem.new()
	ok("comum de nível 1 = 1 moeda", p.ganhar_ouro_de_abate(1) == 1 and p.ouro == 1)
	ok("comum de nível 40 = 3 moedas", p.ganhar_ouro_de_abate(40) == 3 and p.ouro == 4)
	ok("chefe de nível 40 = 75 moedas", p.ganhar_ouro_de_abate(40, ProgressaoDoPersonagem.CurvaDeXp.CHEFE) == 75 and p.ouro == 79)
	var emitiu := [0]
	p.mudou.connect(func(): emitiu[0] += 1)
	p.ganhar_ouro_de_abate(1)
	ok("pagar emite `mudou` uma vez (salva)", emitiu[0] == 1 and p.ouro == 80)
	var d := p.para_dict()
	ok("o ouro vai para o save", ProgressaoDoPersonagem.de_dict(d).ouro == 80)
	print("OURO_POR_ABATE %d passaram / %d falhas" % [passou, falhas])
	quit(1 if falhas else 0)
