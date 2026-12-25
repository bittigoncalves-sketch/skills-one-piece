extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  BARATIE — a 7ª parada: o restaurante-navio no meio do mar (10/12/2026, docs/BARATIE_PLANO.md). Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_baratie.gd
#
#  Não há terra: o relevo fica submerso, menos um PLATÔ escondido sob o convés (`_altura_final`) — assim os NPCs, os inimigos e o
#  jogador usam o chão de sempre. O navio (`tools/blender/construcoes_baratie.py`) é uma peça só, posta aqui à mão.
# ============================================================================

## Altura do platô: 5 meios-blocos de 0,44 m (`RelevoEmBlocos`); o topo do convés do modelo fica em 2,28.
const PLATO := 2.2
const FUNDO_DO_CASCO := -1.5


func _configurar() -> void:
	nome = "BARATIE"
	prefixo = "bt_"
	base_id = "baseplate_baratie"
	grupo = "ilha_baratie"
	anexo = "baratie.json"
	semente = 3107
	base_dos_blocos = -9.5                       # 23/12/2026: com o fundo a −1,3 nenhum barco cabia (o cais pede calado + 0,6 m de água)
	fundo_do_mar = -9.2
	centro = Vector2(5000, -1050)
	meia = 128.0
	recorte = 0.0
	hub = "proa"
	zonas = {"proa": {"centro": Vector2(0, 10), "raio": 8.0, "solo": SOLO_DESERTO, "construcoes": [],
		"personagens": [["npc_zeff", 1], ["npc_sanji_baratie", 1], ["npc_comida", 1]]}}
	areas_de_animais = [["gaivota", Vector2(0, -50), Vector2(40, 20), 4]]


## Meia largura do casco (o mesmo contorno de `meia_largura` do Blender; z positivo = proa).
func _meia_do_casco(z: float) -> float:
	if z < -20.0:
		return 13.0 - 5.0 * pow(minf(1.0, (-z - 20.0) / 10.0), 1.6)
	if z > 22.0:
		return 13.0 - 2.5 * minf(1.0, (z - 22.0) / 8.0)
	return 13.0


## Dentro do convés, recuado ~2 m da borda do modelo (a parede do casco esconde o degrau do terreno).
func _no_conves(l: Vector2) -> bool:
	var x := absf(l.x)
	var z := absf(l.y)
	var casco := z <= 28.0 and x <= _meia_do_casco(l.y) - 2.0
	var ponte := x >= 10.0 and x <= 16.0 and z <= 4.0
	var plataforma := absf(x - 25.0) <= 9.0 and z <= 12.0 and absf(x - 25.0) + z <= 17.0
	return casco or ponte or plataforma


func _altura_final(l: Vector2, _h: float) -> float:
	return PLATO if _no_conves(l) else fundo_do_mar


## As gaivotas nascem sobre a água, não no fundo do mar.
func _chao(l: Vector2) -> float:
	return maxf(super(l), FUNDO)


## Areia de duna: é o único topo em que não nasce grama ("areia" vira bloco de grama no mundo em blocos, e o mato furava o convés).
func _solo_especial(_l: Vector2) -> int:
	return SOLO_DESERTO


func _pecas_proprias(bib: BibliotecaDeModelos, novas: Array[Dictionary]) -> Array[Dictionary]:
	novas[0]["posicao"] = Vector3(centro.x, -11.0, centro.y)         # a placa-base fica sob o fundo do mar
	var t := bib.tamanho_padrao("bt_baratie")
	return [{"id": prefixo + "navio", "tipo": "modelo", "modelo": "bt_baratie", "grupo": prefixo + "construcoes",
		"posicao": Vector3(centro.x, FUNDO_DO_CASCO, centro.y) + (bib.info("bt_baratie")["centro"] as Vector3),
		"rotacao_graus": Vector3.ZERO, "tamanho": t, "cor": Color.WHITE, "material": "liso", "grade_celula": 4.0, "colisao": true}]


## O píer ao pé da escada de boreste (o barco atraca no navio, não na borda da placa).
func _pier(bib: BibliotecaDeModelos) -> Dictionary:
	var t := bib.tamanho_padrao(PIER)
	return {"id": prefixo + "pier", "tipo": "modelo", "modelo": PIER, "grupo": prefixo + "porto",
		"posicao": Vector3(centro.x + 14.6, DECK - (t.y - 2.14) + t.y * 0.5, centro.y + 19.0 + t.z * 0.5), "rotacao_graus": Vector3(0, 180, 0),
		"tamanho": t, "cor": Color.WHITE, "material": "liso", "grade_celula": 4.0, "colisao": true}


func _modelos_proprios() -> Array:
	return ["bt_baratie"]
