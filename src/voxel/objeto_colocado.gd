class_name ObjetoColocado
extends Node3D
# ============================================================================
#  OBJETO FIXO NO MUNDO (16/12/2026): bancada, fogueira, fornalha e baú colocados pelo jogador. Visual por caixas (sem arquivo de arte) e um
#  corpo estático para colidir e ser mirado. `conteudo` guarda o que o baú tem ({id: quantidade}).
#  Limite: vale só na sessão, como as edições de blocos (a grade ainda não salva edições). GATILHO: quando a grade passar a persistir blocos,
#  gravar `ObjetoColocado.para_dicionario()` no mesmo arquivo.
# ============================================================================

const GRUPO := &"objetos_colocados"
const LADOS_DO_BAU := 27

var id := ""
var tamanho := Vector3.ONE
var conteudo: Dictionary = {}                        # só o baú: id do item → quantidade


static func criar(id_do_objeto: String, posicao_base: Vector3, giro: float) -> ObjetoColocado:
	var o := ObjetoColocado.new()
	o.id = id_do_objeto
	o.tamanho = ItensDeOficio.COLOCAVEIS[id_do_objeto].tamanho
	o.name = "Objeto_" + id_do_objeto
	o.position = posicao_base
	o.rotation.y = giro
	o.add_to_group(GRUPO)
	o._montar()
	return o


## A caixa que o objeto ocupa (no mundo), útil para testar colisão antes de colocar.
func caixa() -> AABB:
	var girado := Vector3(absf(cos(rotation.y)) * tamanho.x + absf(sin(rotation.y)) * tamanho.z, tamanho.y,
		absf(sin(rotation.y)) * tamanho.x + absf(cos(rotation.y)) * tamanho.z)
	return AABB(global_position + Vector3(-girado.x * 0.5, 0.0, -girado.z * 0.5), girado)


func _caixa(tam: Vector3, pos: Vector3, cor: Color) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = tam
	m.mesh = b
	m.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.roughness = 1.0
	m.material_override = mat
	add_child(m)


func _montar() -> void:
	var cor: Color = ItensDeOficio.COLOCAVEIS[id].cor
	var t := tamanho
	var mesa := ItensDoRemaster.cena("mesa_de_trabalho") if id == "bancada" else null
	if mesa != null:
		add_child(mesa.instantiate())                                        # a mesa do Codex (19/12/2026); sem o arquivo, caixas
	match "" if mesa != null else id:
		"bancada":
			_caixa(Vector3(t.x, 0.14, t.z), Vector3(0, t.y - 0.07, 0), cor)                       # tampo
			_caixa(Vector3(t.x, 0.03, t.z), Vector3(0, t.y - 0.005, 0), cor.lightened(0.18))
			for sx in [-1, 1]:
				for sz in [-1, 1]:
					_caixa(Vector3(0.12, t.y - 0.14, 0.12), Vector3(sx * (t.x * 0.5 - 0.1), (t.y - 0.14) * 0.5, sz * (t.z * 0.5 - 0.1)), cor.darkened(0.35))
			_caixa(Vector3(0.28, 0.1, 0.18), Vector3(-t.x * 0.25, t.y + 0.05, 0), Color("#8d8f95"))   # peças em cima
			_caixa(Vector3(0.06, 0.28, 0.06), Vector3(t.x * 0.2, t.y + 0.14, 0.05), Color("#c9ccd1"))
		"fornalha":
			_caixa(t, Vector3(0, t.y * 0.5, 0), cor)
			_caixa(Vector3(t.x * 0.55, t.y * 0.35, 0.04), Vector3(0, t.y * 0.38, t.z * 0.5 + 0.005), Color("#222226"))
			_caixa(Vector3(t.x * 0.4, t.y * 0.18, 0.045), Vector3(0, t.y * 0.3, t.z * 0.5 + 0.01), Color("#e8892b"))
		"bau":
			_caixa(Vector3(t.x, t.y * 0.62, t.z), Vector3(0, t.y * 0.31, 0), cor)
			_caixa(Vector3(t.x, t.y * 0.38, t.z), Vector3(0, t.y * 0.81, 0), cor.lightened(0.12))
			_caixa(Vector3(0.1, 0.14, 0.04), Vector3(0, t.y * 0.62, t.z * 0.5 + 0.01), Color("#d8d8dc"))
		"fogueira":
			_caixa(Vector3(0.7, 0.12, 0.14), Vector3(0, 0.06, 0.12), cor)
			_caixa(Vector3(0.14, 0.12, 0.7), Vector3(0.12, 0.17, 0), cor.darkened(0.2))
			_caixa(Vector3(0.22, 0.34, 0.22), Vector3(0, 0.3, 0), Color("#e8892b"))
			_caixa(Vector3(0.12, 0.28, 0.12), Vector3(0, 0.36, 0), Color("#f5c542"))
			var luz := OmniLight3D.new()
			luz.position = Vector3(0, 0.6, 0)
			luz.light_color = Color("#ff9a3c")
			luz.light_energy = 1.6
			luz.omni_range = 7.0
			add_child(luz)
	var corpo := StaticBody3D.new()
	corpo.name = "Corpo"
	var forma := CollisionShape3D.new()
	var caixa_fisica := BoxShape3D.new()
	caixa_fisica.size = t
	forma.shape = caixa_fisica
	forma.position = Vector3(0, t.y * 0.5, 0)
	corpo.add_child(forma)
	corpo.set_meta(&"objeto_colocado", self)
	add_child(corpo)


# ------------------------------------------------------------------ janela (a `JanelaDeLoja` pede `nome()` e `loja()` a quem a abre)
func nome() -> String:
	return ItensDeOficio.nome(id)


## Tem janela? (a fogueira só ilumina)
func tem_janela() -> bool:
	return id == "bancada" or id == "fornalha" or id == "bau"


func loja() -> LojaDeNpc:
	if id == "bau":
		return LojaDoBau.new(self)
	return LojaDeEstacao.new(id)


# ------------------------------------------------------------------ baú
func guardar(item: String, n: int) -> void:
	conteudo[item] = int(conteudo.get(item, 0)) + n


func tirar(item: String, n: int) -> int:
	var tem := int(conteudo.get(item, 0))
	var t := mini(tem, n)
	if t <= 0:
		return 0
	if tem - t <= 0:
		conteudo.erase(item)
	else:
		conteudo[item] = tem - t
	return t


func para_dicionario() -> Dictionary:
	return {"id": id, "x": position.x, "y": position.y, "z": position.z, "giro": rotation.y, "conteudo": conteudo.duplicate()}
