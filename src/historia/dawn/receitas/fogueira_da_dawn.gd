class_name FogueiraDaDawn
extends Node3D
## Uma FOGUEIRA DE COZINHAR da Dawn (04/12/2026, docs/DAWN_VEGETACAO_PLANO.md §5). Quem a põe no relevo e a liga ao E é a `ColetaDaDawn`;
## a janela de loja do HUD a abre como abre um NPC: chama `loja()` e lista as receitas (`LojaDaFogueira`).
const LojaDaFogueira := preload("res://src/historia/dawn/receitas/loja_da_fogueira.gd")
## Pontos locais (relativos ao centro da Dawn): acampamento da Dadan, fazenda (fora do curral) e cais. Sem chão embaixo: não nasce.
const PONTOS := [Vector2(-62, -18), Vector2(104, 92), Vector2(-20, 214)]
const ALCANCE := 2.8

var _loja := LojaDaFogueira.new()


func loja() -> LojaDeNpc:
	return _loja


## Título da janela de loja.
func nome() -> String:
	return "Fogueira de cozinhar"
