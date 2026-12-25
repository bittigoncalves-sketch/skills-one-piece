class_name ColocadorDeObjetos
extends Node
# ============================================================================
#  COLOCAR BANCADA, FOGUEIRA, FORNALHA E BAÚ NO CHÃO (16/12/2026, pedido do dono): com o item na mão, uma PRÉVIA do objeto aparece onde a mira
#  aponta — VERDE se pode ser colocado, VERMELHA se não pode (e então o clique não coloca nada).
#  Pode quando: (1) nenhum bloco sólido dentro da caixa do objeto, (2) o bloco abaixo do centro é sólido (apoio), (3) nenhum outro objeto, jogador
#  ou inimigo cruza a caixa. O objeto nasce virado para o jogador, em passos de 90°.
#  Quem usa: `CliqueDeBlocos` (chama `atualizar` todo quadro e `colocar` no botão direito).
# ============================================================================

const COR_VALIDA := Color(0.2, 1.0, 0.35, 0.45)
const COR_INVALIDA := Color(1.0, 0.2, 0.2, 0.45)

var _previa: MeshInstance3D
var _material: StandardMaterial3D
var _id_da_previa := ""
var ultimo_valido := false
var ultima_base := Vector3.ZERO
var ultimo_giro := 0.0


## O objeto cabe aqui? `base` = centro da face de baixo, em metros. `corpos`: quem não pode ficar dentro (jogador, inimigos).
static func pode(g: GradeVoxel, id: String, base: Vector3, giro: float, ignorar: Array = []) -> bool:
	if g == null or not ItensDeOficio.COLOCAVEIS.has(id):
		return false
	TiposDeBloco.iniciar()
	var t: Vector3 = ItensDeOficio.COLOCAVEIS[id].tamanho
	var gx := absf(cos(giro)) * t.x + absf(sin(giro)) * t.z
	var gz := absf(sin(giro)) * t.x + absf(cos(giro)) * t.z
	var caixa := AABB(base + Vector3(-gx * 0.5, 0.0, -gz * 0.5), Vector3(gx, t.y, gz))
	var enc := caixa.grow(-0.02)                                    # tolerância: encostar não é cruzar
	var a := GradeVoxel.celula_em(enc.position)
	var b := GradeVoxel.celula_em(enc.end)
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			for z in range(a.z, b.z + 1):
				if _solido(g.obter(Vector3i(x, y, z))):
					return false
	var abaixo := GradeVoxel.celula_em(base + Vector3(0.0, -0.1, 0.0))
	if not _solido(g.obter(abaixo)):
		return false                                               # sem apoio embaixo
	if g.is_inside_tree():
		for o in g.get_tree().get_nodes_in_group(ObjetoColocado.GRUPO):
			if o is ObjetoColocado and (o as ObjetoColocado).caixa().intersects(enc):
				return false
		var corpos: Array[Node] = []
		corpos.append_array(g.get_tree().get_nodes_in_group("enemy"))
		for n in corpos:
			var n3 := n as Node3D
			if n3 != null and not ignorar.has(n3) and AABB(n3.global_position + Vector3(-0.5, 0.02, -0.5), Vector3(1.0, 1.5, 1.0)).intersects(enc):
				return false
		for n in ignorar:
			var j := n as Node3D
			if j != null and is_instance_valid(j) and AABB(j.global_position + Vector3(-0.35, 0.02, -0.35), Vector3(0.7, 1.7, 0.7)).intersects(enc):
				return false
	return true


## Bloco que ocupa espaço e segura peso (ar e água não; `colide` do ar vale 1 na tabela, por isso o teste do tipo antes).
static func _solido(valor: int) -> bool:
	var t := TiposDeBloco.tipo_de(valor)
	return t != TiposDeBloco.AR and t != TiposDeBloco.AGUA and TiposDeBloco.colide[t] != 0


## Base (centro da face de baixo) para a mira: a célula vizinha da face clicada, centrada.
static func base_da_mira(celula: Vector3i, normal: Vector3i) -> Vector3:
	var alvo := celula + normal
	return (Vector3(alvo) + Vector3(0.5, 0.0, 0.5)) * GradeVoxel.BLOCO


static func giro_de_frente_para(olhar: Vector3) -> float:
	var v := Vector2(-olhar.x, -olhar.z)
	if v.length_squared() < 0.0001:
		return 0.0
	return roundf(atan2(v.x, v.y) / (PI * 0.5)) * (PI * 0.5)


## Mostra (ou esconde) a prévia. `id` vazio = nada na mão que se coloque.
func atualizar(g: GradeVoxel, id: String, mira: Dictionary, olhar: Vector3, ignorar: Array) -> void:
	if id.is_empty() or mira.get("tipo", &"nada") != &"bloco" or g == null:
		ultimo_valido = false
		if _previa != null:
			_previa.visible = false
		return
	ultima_base = base_da_mira(mira.celula, mira.normal)
	ultimo_giro = giro_de_frente_para(olhar)
	ultimo_valido = CabanaDeBlocos.pode(g, ultima_base) if id == "cabana" else pode(g, id, ultima_base, ultimo_giro, ignorar)
	_mostrar(id)


func _mostrar(id: String) -> void:
	if _previa == null:
		_previa = MeshInstance3D.new()
		_previa.name = "PreviaDoObjeto"
		_previa.top_level = true
		_previa.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_material = StandardMaterial3D.new()
		_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_material.cull_mode = BaseMaterial3D.CULL_DISABLED
		_previa.material_override = _material
		add_child(_previa)
	if id != _id_da_previa:
		var m := BoxMesh.new()
		m.size = _tamanho_de(id)
		_previa.mesh = m
		_id_da_previa = id
	var t: Vector3 = _tamanho_de(id)
	_previa.global_transform = Transform3D(Basis(Vector3.UP, ultimo_giro), ultima_base + Vector3(0.0, t.y * 0.5, 0.0))
	_material.albedo_color = COR_VALIDA if ultimo_valido else COR_INVALIDA
	_previa.visible = true


static func _tamanho_de(id: String) -> Vector3:
	return CabanaDeBlocos.TAMANHO if id == "cabana" else ItensDeOficio.COLOCAVEIS[id].tamanho


## Constrói a cabana de blocos onde a prévia está (só se VÁLIDA). Devolve quantos blocos escreveu.
func construir_cabana(g: GradeVoxel) -> int:
	if not ultimo_valido:
		return 0
	var n := CabanaDeBlocos.construir(g, ultima_base, ultimo_giro)
	ultimo_valido = false
	return n


## Coloca o objeto onde a prévia está (só se VÁLIDA). Devolve o objeto ou null.
func colocar(g: GradeVoxel, id: String) -> ObjetoColocado:
	if not ultimo_valido or not ItensDeOficio.COLOCAVEIS.has(id):
		return null
	var o := ObjetoColocado.criar(id, ultima_base, ultimo_giro)
	var pai: Node = g.get_tree().current_scene
	(pai if pai != null else g.get_parent()).add_child(o)
	o.global_position = ultima_base
	ultimo_valido = false                                          # a prévia se revalida no quadro seguinte
	return o
