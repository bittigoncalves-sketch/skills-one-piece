class_name CartaDeCapturaVisual
extends RefCounted
# ============================================================================
#  BOLA DE CAPTURA (17/12/2026, pedido do dono: "bolas quadradas lançáveis"). Um cubo azul-noite com as 12 arestas de latão e um núcleo aceso em cada
#  face; o mesmo desenho na mão, em voo e caindo no chão. O nome da classe e o id "pokebola" ficam: são a chave do save, da barra e do estoque.
# ============================================================================

const LADO := 0.17
const ARESTA := 0.028
const CASCO := Color(0.09, 0.14, 0.27)
const LATAO := Color(0.86, 0.66, 0.24)
const NUCLEO := Color(0.35, 0.93, 0.86)


## O cubo inteiro, centrado na origem. `k` escala tudo; `brilho` > 0 acende de leve (em voo e no chão, para ler de longe).
static func montar(k := 1.0, brilho := 0.0) -> Node3D:
	var raiz := Node3D.new()
	raiz.name = "CartaDeCaptura"
	_caixa(raiz, "Casco", Vector3.ONE * LADO * k, Vector3.ZERO, CASCO, brilho * 0.5)
	var m := (LADO - ARESTA * 0.5) * 0.5
	for eixo in 3:
		for a: float in [-1.0, 1.0]:
			for b: float in [-1.0, 1.0]:
				var pos := Vector3.ZERO
				var tam := Vector3.ONE * ARESTA
				tam[eixo] = LADO + ARESTA * 0.4
				pos[(eixo + 1) % 3] = a * m
				pos[(eixo + 2) % 3] = b * m
				_caixa(raiz, "Aresta%d%d%d" % [eixo, int(a + 1), int(b + 1)], tam * k, pos * k, LATAO, brilho * 0.4)
		for lado: float in [-1.0, 1.0]:
			var pos := Vector3.ZERO
			var tam := Vector3.ONE * 0.06
			tam[eixo] = 0.012
			pos[eixo] = lado * LADO * 0.5
			_caixa(raiz, "Nucleo%d%d" % [eixo, int(lado + 1)], tam * k, pos * k, NUCLEO, maxf(brilho, 0.6))
	return raiz


static func _caixa(pai: Node3D, nome: String, tamanho: Vector3, posicao: Vector3, cor: Color, brilho: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.name = nome
	var caixa := BoxMesh.new()
	caixa.size = tamanho
	m.mesh = caixa
	var material := StandardMaterial3D.new()
	material.albedo_color = cor
	material.roughness = 0.7
	if brilho > 0.0:
		material.emission_enabled = true
		material.emission = cor
		material.emission_energy_multiplier = brilho
	m.material_override = material
	m.position = posicao
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(m)
	return m
