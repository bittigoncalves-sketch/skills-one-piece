class_name FormaZoan
extends Node3D
## FORMA ZOAN DO JOGADOR (09/11/2026, "frutas zoan não estão transformando"): a tecla J já mudava o atributo `minepiece:form` do mod,
## mas nada desenhava a forma. No mod quem desenha é o `KleidersRenderEventProcedure` (esconde o corpo e desenha as classes
## `Model*_humanbeast`); `tools/mine_piece/extrair_formas_zoan.py` extrai isso para `mapas/east_blue/formas_zoan.json` e este nó monta as
## peças (as mesmas caixas/UV do mod) e as faz SEGUIR as juntas do corpo do jogador — o rig do jogo é uma árvore de nós sem Skeleton3D,
## então cada peça de topo (Head, Body, braços, pernas) copia a rotação da sua junta; extras (cauda, asas, chifres) vão com o pai.
##
## Limites conhecidos (docs/FORMAS_ZOAN.md): braço/perna rígidos, exceto o Buda autoral articulado; só a forma 1
## (o mod só tem 0↔1 fora do Kaidou); variantes `_fly`/`_slim` fora; só o dono vê (a forma é atributo do servidor, não replicada).

const ARQUIVO := "res://mapas/east_blue/formas_zoan.json"
const CORPO := ["Head", "Body", "RightArm", "LeftArm", "RightLeg", "LeftLeg"]
## Peça do modelo do mod → junta do rig do jogador que a move. O que não é CORPO segue "Body".
const JUNTAS := {"Head": "Neck", "Body": "Chest", "RightArm": "UpperArm_R", "LeftArm": "UpperArm_L", "RightLeg": "Thigh_R", "LeftLeg": "Thigh_L"}
## O modelo do mod é desenhado a 0,9375 (`poseStack.scale` do evento) e tem o pivô a 24 px do chão.
const ESCALA_DO_MOD := 0.9375
const PIVO_PX := 24.0
const META_ATIVA := "forma_zoan_ativa"
## Quem tem esta meta desenha a própria forma (Lucci pronto): aqui só se esconde o corpo humano.
const META_MODELO_PROPRIO := "forma_zoan_modelo_proprio"
const BUDA_MODELO := "res://assets/models/buda/buda_transformacao.tscn"
const BUDA_JUNTAS := {
	"RightForeArm": "ForeArm_R", "LeftForeArm": "ForeArm_L",
	"RightShin": "Shin_R", "LeftShin": "Shin_L",
	"RightFoot": "Foot_R", "LeftFoot": "Foot_L",
}

## Formas que o mod desenha POR CIMA do jogador: só estas partes humanas são substituídas (as outras continuam). Fora da lista, o corpo todo.
## Vale para a forma inteira e para a transformação parcial dos golpes (14/12/2026: "sumir com a parte humana do que foi transformado").
const HUMANO_SUBSTITUIDO := {
	"batto_batto": [],                                          # só as asas nas costas
	"ryu_ryu_pteranodon": ["RightArm", "LeftArm"],              # os braços viram asas
	"ryu_ryu_pachycephalosaurus": ["RightLeg", "LeftLeg"],      # pernas de dinossauro; o crânio assenta na cabeça humana
	"tori_tori_phoenix": ["RightLeg", "LeftLeg"],               # pernas de ave; a plumagem vai nas costas
	"supa_supa": ["RightArm", "LeftArm", "RightLeg", "LeftLeg"],  # os membros viram lâminas
}
## Parte do modelo → nó do rig humano que ela substitui. "Body" são só as malhas do tronco (sem descer para braços e cabeça).
const HUMANO := {"Head": ["Head"], "RightArm": ["UpperArm_R"], "LeftArm": ["UpperArm_L"], "RightLeg": ["Thigh_R"], "LeftLeg": ["Thigh_L"],
	"Body": ["Torso", "SpineLower", "SpineMid", "Chest"]}
## Peças SOBRE o corpo humano (parcial e formas da lista acima): presas na junta real e ampliadas, porque o rig do jogo é maior que o
## boneco do mod (medido: braço 19 %, tronco/perna 27 %, cabeça 37 %). A forma inteira fica nas proporções do mod.
const ESCALA_NO_HUMANO := 1.25
## Parte → [junta humana, ponto da caixa do mod (px, já em eixos do Godot) que se apoia nela]. Braços: o topo, 2 px acima do pivô.
const APOIO := {"Head": ["Neck", Vector3.ZERO], "Body": ["Neck", Vector3.ZERO], "RightArm": ["UpperArm_R", Vector3(-1, 2, 0)],
	"LeftArm": ["UpperArm_L", Vector3(1, 2, 0)], "RightLeg": ["Thigh_R", Vector3.ZERO], "LeftLeg": ["Thigh_L", Vector3.ZERO]}
const META_OCULTA := "forma_zoan_oculta"                        # contador: duas transformações podem esconder a mesma malha

static var _dados: Dictionary = {}

var _ator: Node3D
var _juntas: Dictionary = {}          # nome da peça de topo → Node3D (junta do jogador)
var _topo: Dictionary = {}            # nome da peça de topo → Node3D (peça da forma)
var _base: Dictionary = {}            # nome da peça de topo → Basis de repouso
var _k := 0.0
var _buda_autoral := false
var peso_flor := 0.0
var pos_seguir: Callable          # gancho (Ushi Ushi): corrige a pose depois de copiar as juntas — recebe esta forma
var _posicoes_buda := {}
var _diamante: ShaderMaterial
var _materiais_anteriores := {}
var _fruta := ""
var _no_humano := false                # peças sobre o corpo humano (ver ESCALA_NO_HUMANO)
var _apoios := {}                      # chave de `_topo` → junta humana em que a peça se apoia
var _ocultas: Array[MeshInstance3D] = []
var _vida := 0.0                       # > 0: transformação parcial que se desfaz sozinha
var _cabeca_em := Vector3.INF          # alvo da cabeça esticada (pescoço); INF = no lugar
var _cabeca_repouso := {}              # chave de `_topo` → posição de montagem
var _pescoco: Node3D
var giro_extra := {}                   # parte → Basis por cima da junta (bater de asas)


static func dados() -> Dictionary:
	if _dados.is_empty():
		var f := FileAccess.open(ARQUIVO, FileAccess.READ)
		_dados = JSON.parse_string(f.get_as_text()) if f != null else {}
	return _dados


static func tem(fruta: String) -> bool:
	return dados().has(fruta)


## A forma esconde o corpo do jogador? Só quando algum modelo traz caixas no corpo (o Batto Batto só acrescenta asas).
static func substitui_corpo(fruta: String) -> bool:
	# Kira Kira usa Modeloverlay: o PNG é transparente e deve ser desenhado
	# sobre a skin do jogador, como no renderer do mod, não no lugar dela.
	if fruta == "kira_kira" or HUMANO_SUBSTITUIDO.has(fruta):
		return false
	for camada: Dictionary in dados().get(fruta, []):
		var pai_do_topo := _pai_de_topo(camada)
		for p: Dictionary in camada.partes:
			if not (p.caixas as Array).is_empty() and CORPO.has(pai_do_topo.get(p.nome, p.nome)):
				return true
	return false


## nome da peça → nome da peça de topo (filha da raiz) de onde ela desce.
static func _pai_de_topo(camada: Dictionary) -> Dictionary:
	var topo := {}
	for p: Dictionary in camada.partes:
		topo[p.nome] = p.nome if str(p.pai) == "" else topo.get(p.pai, p.pai)
	return topo


## Liga (forma > 0) ou desliga a forma no jogador. Idempotente.
static func aplicar(ator: Node3D, fruta: String, forma: int) -> void:
	if not is_instance_valid(ator):
		return
	var atual := ator.get_node_or_null("FormaZoan")
	if atual != null:
		if atual is FormaZoan:
			(atual as FormaZoan)._desvestir_diamante()
			(atual as FormaZoan)._devolver_humano()
		# Também é chamado do _exit_tree do controlador, com o pai ocupado removendo filhos.
		# Libera o nome e esconde imediatamente; queue_free retira o nó com segurança.
		atual.name = "FormaZoanRetirada_%d" % atual.get_instance_id()
		atual.visible = false
		atual.process_mode = Node.PROCESS_MODE_DISABLED
		atual.queue_free()
	ator.set_meta(META_ATIVA, false)
	if forma > 0 and ator.has_meta(META_MODELO_PROPRIO):
		ator.set_meta(META_ATIVA, true)
	elif forma > 0 and tem(fruta):
		var no := FormaZoan.new()
		no.name = "FormaZoan"
		ator.add_child(no)
		no._montar(ator, fruta)
		ator.set_meta(META_ATIVA, substitui_corpo(fruta))
		if HUMANO_SUBSTITUIDO.has(fruta):
			no._ocultar_humano(HUMANO_SUBSTITUIDO[fruta])
	if ator.has_method("_atualizar_visibilidade_corpo"):
		ator._atualizar_visibilidade_corpo()


## TRANSFORMAÇÃO PARCIAL: só as `partes` da forma (as mesmas caixas e texturas) nas juntas do jogador, com a parte humana substituída
## escondida. Vive como filha de `pai` (o nó do golpe): morre com ele, ou após `dur`. Já transformado na fruta, devolve a forma inteira.
static func parcial(pai: Node, ator: Node3D, fruta: String, partes: Array, dur := 0.0) -> FormaZoan:
	if not is_instance_valid(ator) or not tem(fruta) or ator.get("_char_model") == null:
		return null
	var cheia := ator.get_node_or_null("FormaZoan") as FormaZoan
	if cheia != null and cheia._fruta == fruta:
		return cheia
	var no := FormaZoan.new()
	no.name = "FormaParcial"
	no._vida = dur
	pai.add_child(no, true)
	if fruta == FormaBraquiossauro.FRUTA and FormaBraquiossauro.disponivel():      # humano: invoca as partes do HÍBRIDO do Codex
		no._montar_braquio_parcial(ator, fruta, partes)
		return no
	no._montar(ator, fruta, partes)
	var substituidas: Array = HUMANO_SUBSTITUIDO.get(fruta, CORPO)
	no._ocultar_humano(partes.filter(func(p: String) -> bool: return substituidas.has(p)))
	return no


func _montar_braquio_parcial(ator: Node3D, fruta: String, partes: Array) -> void:
	_ator = ator
	_fruta = fruta
	_k = MundoMinePiece.METROS_POR_BLOCO / 16.0 * ESCALA_DO_MOD
	var braquio := FormaBraquiossauro.new()
	add_child(braquio)
	braquio.montar(false, PIVO_PX * _k, partes, ator)
	_seguir()
	if FormaBraquiossauro.PARTE_CABECA in partes:
		_ocultar_humano(["Head"])


## Cópia solta de uma parte (projétil, invocação), com o centro na origem e a frente em −Z.
static func copia(fruta: String, parte: String, escala := 1.0) -> Node3D:
	var raiz := Node3D.new()
	if not tem(fruta):
		return raiz
	var no := FormaZoan.new()
	no._k = MundoMinePiece.METROS_POR_BLOCO / 16.0 * ESCALA_DO_MOD
	no._construir(fruta, [parte])
	raiz.add_child(no)
	var caixa := AABB()
	var primeira := true
	for m: MeshInstance3D in no.find_children("*", "MeshInstance3D", true, false):
		var t := m.transform
		var pai := m.get_parent() as Node3D
		while pai != no:
			t = pai.transform * t
			pai = pai.get_parent() as Node3D
		var a := t * m.mesh.get_aabb()
		caixa = a if primeira else caixa.merge(a)
		primeira = false
	no.transform = Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * escala), Vector3.ZERO)
	no.position = -(no.basis * caixa.get_center())
	no.set_process(false)
	return raiz


func _montar(ator: Node3D, fruta: String, partes: Array = []) -> void:
	_ator = ator
	_fruta = fruta
	_k = MundoMinePiece.METROS_POR_BLOCO / 16.0 * ESCALA_DO_MOD
	var raiz := ator.get("_char_model") as Node3D
	if fruta == "hito_hito_daibutsu":
		_montar_buda(raiz)
		_seguir()
		return
	if fruta == FormaBraquiossauro.FRUTA and partes.is_empty() and FormaBraquiossauro.disponivel():
		var braquio := FormaBraquiossauro.new()
		add_child(braquio)
		braquio.montar(bool(ator.get_meta(FormaBraquiossauro.META_COMPLETA, false)), PIVO_PX * _k)
		_seguir()
		return
	_construir(fruta, partes)
	_no_humano = not partes.is_empty() or HUMANO_SUBSTITUIDO.has(fruta)
	for chave: String in _topo:
		var junta_nome: String = JUNTAS.get(chave.get_slice("#", 0), JUNTAS["Body"])
		_juntas[chave] = raiz.find_child(junta_nome, true, false)
		if _no_humano:
			var apoio: Array = APOIO.get(chave.get_slice("#", 0), APOIO["Body"])
			_apoios[chave] = [raiz.find_child(apoio[0], true, false), apoio[1]]
	if fruta == "kira_kira":
		_vestir_diamante(raiz)
	_seguir()


## Peças (caixas/UV do mod) das camadas da fruta; `partes` vazio = todas.
func _construir(fruta: String, partes: Array = []) -> void:
	var miolos := _buracos(fruta)
	var indice_da_camada := -1
	for camada: Dictionary in dados()[fruta]:
		indice_da_camada += 1
		var tex := Vector2(float(camada.tex_w), float(camada.tex_h))
		var material := _material(str(camada.textura))
		var nos := {"": self}
		var topo_de := _pai_de_topo(camada)
		for p: Dictionary in camada.partes:
			if not partes.is_empty() and not partes.has(topo_de[p.nome]):
				continue
			var no := Node3D.new()
			# Peça de topo de camada extra (o `Modeloverlay` e os `…humanbeast2` repetem Head/Body/RightArm…): nome próprio, para não ser
			# renomeada pelo motor e para a chave de `_topo` ficar legível.
			no.name = str(p.nome) if indice_da_camada == 0 or str(p.pai) != "" else "%s_c%d" % [p.nome, indice_da_camada]
			var pai: Node3D = nos.get(p.pai, self)
			pai.add_child(no)
			nos[p.nome] = no
			no.transform = _pose(p.pos, p.rot)
			var parte: String = topo_de[p.nome]
			if miolos.has(parte) and miolos[parte].camada == indice_da_camada and miolos[parte].peca == p.nome:
				_por_miolo(no, miolos[parte])
			if indice_da_camada == 0 and ENFEITES.has(fruta):
				for e: Array in ENFEITES[fruta]:
					if e[0] == p.nome:
						_por_enfeite(no, e[1], e[2])
			if (p.caixas as Array).is_empty():
				continue
			var vs := PackedVector3Array()
			var uvs := PackedVector2Array()
			var idx := PackedInt32Array()
			for c: Array in p.caixas:
				McVisual._caixa_mc(vs, uvs, idx, c, Vector3.ZERO, Basis.IDENTITY, _k, tex)
			var arr := []
			arr.resize(Mesh.ARRAY_MAX)
			arr[Mesh.ARRAY_VERTEX] = vs
			arr[Mesh.ARRAY_TEX_UV] = uvs
			arr[Mesh.ARRAY_INDEX] = idx
			var mesh := ArrayMesh.new()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			var m := MeshInstance3D.new()
			m.mesh = mesh
			m.material_override = material
			if fruta == "kira_kira":
				m.visible = false # O overlay original não acompanha os membros articulados do personagem.
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			no.add_child(m)
		# TODAS as camadas seguem as juntas (11/11/2026, "partes desconectadas" na Uo Uo): antes só a primeira registrava as peças de topo
		# (`not _topo.has(nome)` recusava a repetida) e o overlay/`humanbeast2` de 9 das 14 frutas ficava parado na pose de repouso
		# enquanto o resto girava. A chave da primeira camada continua o nome da peça; as seguintes levam o sufixo `#N`.
		for nome: String in nos:
			if nome != "" and (nos[nome] as Node).get_parent() == self:
				var chave := nome if indice_da_camada == 0 else "%s#%d" % [nome, indice_da_camada]
				if _topo.has(chave):
					continue
				_topo[chave] = nos[nome]
				_base[chave] = (nos[nome] as Node3D).basis


## Uma única cabeça sólida; membros com cotovelos/joelhos próprios.
## A cena contém a paleta em vértices, sem depender de PNG externo no export.
func _montar_buda(raiz: Node3D) -> void:
	_buda_autoral = true
	var modelo := (load(BUDA_MODELO) as PackedScene).instantiate()
	for filho in modelo.get_children():
		modelo.remove_child(filho)
		add_child(filho)
	modelo.free()
	var juntas := JUNTAS.duplicate()
	juntas.merge(BUDA_JUNTAS)
	for nome: String in juntas:
		var peca := find_child(nome, true, false) as Node3D
		_topo[nome] = peca
		_base[nome] = peca.basis
		_posicoes_buda[nome] = peca.position
		_juntas[nome] = raiz.find_child(juntas[nome], true, false)


## Pose de uma peça do Minecraft (translada, depois gira Z, Y, X) no espaço do Godot: conjugada por (x, −y, −z).
func _pose(pos: Array, rot: Array) -> Transform3D:
	var b := Basis.from_euler(Vector3(rot[0], rot[1], rot[2]), EULER_ORDER_ZYX)
	var f := Basis.from_scale(Vector3(1, -1, -1))
	return Transform3D(f * b * f, f * Vector3(pos[0], pos[1], pos[2]) * _k)


func _material(textura: String) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = McVisual._textura_arquivo("entidades/" + textura)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	return mat


# ====================================================================================================== miolo e enfeites
# As texturas do mod têm peito, olhos e boca TRANSPARENTES: no Minecraft a pele do jogador aparece por baixo. Aqui o corpo humano fica
# escondido, e o buraco mostrava o interior oco da caixa ("sem a parte da frente"). O miolo é uma caixa um pouco menor, por dentro, com o
# ventre (ou os olhos e a boca) pintado na cor da própria fruta.

## Peças que as texturas lisas do mod não têm: [nó, caixa [x, y, z, l, a, p] em pixels do Minecraft, cor].
const ENFEITES := {
	"ryu_ryu_pteranodon": [
		["RightWing", [-15.0, -10.6, -0.9, 16.0, 1.7, 1.4], Color(0.66, 0.58, 0.50)], ["RightWing", [-8.0, -9.0, -0.75, 0.9, 19.0, 1.1], Color(0.42, 0.36, 0.50)],
		["RightWing2", [-28.0, -8.6, -0.9, 28.0, 1.7, 1.4], Color(0.66, 0.58, 0.50)], ["RightWing2", [-9.0, -7.0, -0.75, 0.9, 19.0, 1.1], Color(0.42, 0.36, 0.50)], ["RightWing2", [-18.0, -7.0, -0.75, 0.9, 16.0, 1.1], Color(0.42, 0.36, 0.50)], ["RightWing2", [-27.4, -7.0, -0.75, 0.9, 11.0, 1.1], Color(0.42, 0.36, 0.50)], ["RightWing2", [-28.0, -12.2, -0.8, 1.3, 4.0, 1.2], Color(0.93, 0.90, 0.82)],
		["LeftWing", [-1.0, -10.6, -0.9, 16.0, 1.7, 1.4], Color(0.66, 0.58, 0.50)], ["LeftWing", [7.1, -9.0, -0.75, 0.9, 19.0, 1.1], Color(0.42, 0.36, 0.50)],
		["LeftWing2", [0.0, -8.6, -0.9, 28.0, 1.7, 1.4], Color(0.66, 0.58, 0.50)], ["LeftWing2", [8.1, -7.0, -0.75, 0.9, 19.0, 1.1], Color(0.42, 0.36, 0.50)], ["LeftWing2", [17.1, -7.0, -0.75, 0.9, 16.0, 1.1], Color(0.42, 0.36, 0.50)], ["LeftWing2", [26.5, -7.0, -0.75, 0.9, 11.0, 1.1], Color(0.42, 0.36, 0.50)], ["LeftWing2", [26.7, -12.2, -0.8, 1.3, 4.0, 1.2], Color(0.93, 0.90, 0.82)],
	],
	"ryu_ryu_brachiosaurus": [
		["Head", [-2.9, -17.7, -7.55, 1.6, 1.5, 0.3], Color(0.97, 0.95, 0.88)], ["Head", [1.3, -17.7, -7.55, 1.6, 1.5, 0.3], Color(0.97, 0.95, 0.88)],
		["Head", [-2.3, -17.4, -7.75, 0.7, 1.0, 0.3], Color(0.12, 0.08, 0.05)], ["Head", [1.6, -17.4, -7.75, 0.7, 1.0, 0.3], Color(0.12, 0.08, 0.05)],
		["Head", [-3.0, -18.45, -7.7, 1.9, 0.6, 0.4], Color(0.45, 0.30, 0.08)], ["Head", [1.1, -18.45, -7.7, 1.9, 0.6, 0.4], Color(0.45, 0.30, 0.08)],
		["Head", [-1.5, -15.3, -7.55, 0.8, 0.6, 0.3], Color(0.30, 0.19, 0.05)], ["Head", [0.7, -15.3, -7.55, 0.8, 0.6, 0.3], Color(0.30, 0.19, 0.05)],
		["Head", [-3.35, -13.9, -7.5, 6.7, 0.7, 0.3], Color(0.36, 0.20, 0.07)],
		["Head", [-2.6, -13.25, -7.45, 0.7, 0.7, 0.3], Color(0.97, 0.95, 0.88)], ["Head", [1.9, -13.25, -7.45, 0.7, 0.7, 0.3], Color(0.97, 0.95, 0.88)],
		["Head", [-1.8, -11.0, -2.35, 3.6, 11.0, 0.4], Color(0.99, 0.87, 0.52)],
		["Body", [-2.8, 1.0, -2.35, 5.6, 10.0, 0.4], Color(0.99, 0.87, 0.52)],
	],
}

static var _cache_buracos := {}
static var _cache_miolos := {}


## Em que partes (cabeça/tronco) a fruta tem buraco sem nada por trás: {parte: {camada, peca, caixa, cor}}.
static func _buracos(fruta: String) -> Dictionary:
	if _cache_buracos.has(fruta):
		return _cache_buracos[fruta]
	var saida := {}
	var cobertas := {}
	var indice := -1
	for camada: Dictionary in dados().get(fruta, []):
		indice += 1
		var img := McVisual._textura_arquivo("entidades/" + str(camada.textura)).get_image()
		if img == null or fruta == "kira_kira" or fruta == "hito_hito_daibutsu":
			continue
		if img.is_compressed():
			img.decompress()
		var escala := Vector2(img.get_width() / float(camada.tex_w), img.get_height() / float(camada.tex_h))
		var topo := _pai_de_topo(camada)
		for p: Dictionary in camada.partes:
			var parte: String = topo[p.nome]
			if parte != "Head" and parte != "Body":
				continue
			if HUMANO_SUBSTITUIDO.has(fruta) and not (HUMANO_SUBSTITUIDO[fruta] as Array).has(parte):
				continue                                     # ali o corpo humano continua aparecendo: não há oco
			for c: Array in p.caixas:
				if float(c[5]) < 7.0 or float(c[6]) < 7.0:
					continue
				var u := int((float(c[0]) + float(c[7])) * escala.x)
				var v := int((float(c[1]) + float(c[7])) * escala.y)
				var vazios := 0
				var cheios := 0
				var soma := Color(0, 0, 0, 0)
				for x in range(u, mini(u + int(float(c[5]) * escala.x), img.get_width())):
					for y in range(v, mini(v + int(float(c[6]) * escala.y), img.get_height())):
						var cor := img.get_pixel(x, y)
						if cor.a < 0.5:
							vazios += 1
						else:
							cheios += 1
							soma += cor
				var furado := vazios / float(maxi(vazios + cheios, 1))
				if furado <= 0.12:
					cobertas[parte] = true
				elif cheios > 0 and not saida.has(parte):    # a primeira caixa com alguma cor define o tom
					saida[parte] = {"camada": indice, "peca": p.nome, "caixa": c, "cor": Color(soma.r / cheios, soma.g / cheios, soma.b / cheios), "parte": parte}
	for parte: String in cobertas:
		saida.erase(parte)
	_cache_buracos[fruta] = saida
	return saida


func _por_miolo(no: Node3D, info: Dictionary) -> void:
	var c: Array = (info.caixa as Array).duplicate()
	var w := float(c[5])
	var h := float(c[6])
	var d := float(c[7])
	c[0] = 0.0
	c[1] = 0.0
	c[8] = float(c[8]) - 0.15
	var vs := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	McVisual._caixa_mc(vs, uvs, idx, c, Vector3.ZERO, Basis.IDENTITY, _k, Vector2(2.0 * d + 2.0 * w, d + h))
	no.add_child(_malha_pronta(vs, uvs, idx, _material_do_miolo(info.parte, info.cor, int(w), int(h), int(d))))


## Ventre (tronco) ou olhos e boca (cabeça), em pixel art 2× sobre o desdobramento da caixa.
static func _material_do_miolo(parte: String, cor: Color, w: int, h: int, d: int) -> StandardMaterial3D:
	var chave := "%s:%s:%dx%dx%d" % [parte, cor.to_html(false), w, h, d]
	if _cache_miolos.has(chave):
		return _cache_miolos[chave]
	var img := Image.create_empty((2 * d + 2 * w) * 2, (d + h) * 2, false, Image.FORMAT_RGBA8)
	var base := cor.darkened(0.25)
	var claro := cor.lerp(Color(1.0, 0.95, 0.84), 0.55)
	var risca := claro.darkened(0.28)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for x in img.get_width():
		for y in img.get_height():
			img.set_pixel(x, y, base.lightened(rng.randf() * 0.07))
	var fx := d * 2                                       # canto da face da frente
	var fy := d * 2
	for x in w * 2:
		for y in h * 2:
			var px := fx + x
			var py := fy + y
			var meio := absf(x - w + 0.5) / float(w)       # 0 no centro, 1 na borda
			if parte == "Body":
				var t := claro.darkened(meio * meio * 0.35).lightened(rng.randf() * 0.05)
				var peito := int(h * 0.62)
				if (y == peito or (y == peito - 1 and meio > 0.45)) or (y > peito and meio < 1.0 / w) \
						or (y > peito and (y - peito) % 5 == 0 and meio < 0.5) or (y < peito and meio < 1.0 / w):
					t = risca
				img.set_pixel(px, py, t)
			else:
				var fundo := cor.darkened(0.55).lightened(rng.randf() * 0.04)
				var alto := y / float(h * 2)
				var lado := meio * w                          # pixels de Minecraft a partir do centro
				if alto >= 0.36 and alto < 0.56 and lado > 0.9 and lado < 3.1:      # olhos âmbar com pupila em fenda
					fundo = Color(0.10, 0.05, 0.02) if absf(lado - 1.8) < 0.45 else Color(1.0, 0.74, 0.14)
				elif alto >= 0.70 and alto < 0.90 and lado < 2.6:                   # boca com as duas presas
					fundo = Color(0.96, 0.94, 0.86) if alto < 0.80 and lado > 1.3 and lado < 2.0 else Color(0.27, 0.05, 0.06)
				img.set_pixel(px, py, fundo)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cache_miolos[chave] = mat
	return mat


func _por_enfeite(no: Node3D, c: Array, cor: Color) -> void:
	var chave := "cor:" + cor.to_html(false)
	if not _cache_miolos.has(chave):
		var mat := StandardMaterial3D.new()
		var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)      # pixel art: a cor com grão, como o resto da pele
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(chave)
		for y in 4:
			for x in 4:
				img.set_pixel(x, y, cor.darkened(rng.randf() * 0.12))
		mat.albedo_texture = ImageTexture.create_from_image(img)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_cache_miolos[chave] = mat
	var vs := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	McVisual._caixa_mc(vs, uvs, idx, [0.0, 0.0, c[0], c[1], c[2], c[3], c[4], c[5], 0.0], Vector3.ZERO, Basis.IDENTITY, _k, Vector2(16, 16))
	no.add_child(_malha_pronta(vs, uvs, idx, _cache_miolos[chave]))


static func _malha_pronta(vs: PackedVector3Array, uvs: PackedVector2Array, idx: PackedInt32Array, mat: Material) -> MeshInstance3D:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


func _vestir_diamante(raiz: Node3D) -> void:
	if raiz == null:
		return
	_diamante = ShaderMaterial.new()
	_diamante.shader = load("res://src/combat/kira/diamante.gdshader")
	for no in raiz.find_children("*", "MeshInstance3D", true, false):
		var malha := no as MeshInstance3D
		_materiais_anteriores[malha] = malha.material_overlay
		malha.material_overlay = _diamante


func _desvestir_diamante() -> void:
	for no in _materiais_anteriores:
		if is_instance_valid(no) and no.material_overlay == _diamante:
			no.material_overlay = _materiais_anteriores[no]
	_materiais_anteriores.clear()


func _exit_tree() -> void:
	_desvestir_diamante()
	_devolver_humano()


func _ocultar_humano(partes: Array) -> void:
	var raiz := _ator.get("_char_model") as Node3D
	if raiz == null:
		return
	for parte: String in partes:
		for nome: String in HUMANO.get(parte, []):
			var no := raiz.find_child(nome, true, false)
			if no != null:
				_ocultar_malhas(no, parte != "Body")


func _ocultar_malhas(no: Node, desce: bool) -> void:
	for filho in no.get_children():
		if filho is MeshInstance3D:
			var vezes := int(filho.get_meta(META_OCULTA, 0))
			if vezes == 0 and not filho.visible:
				continue                                        # já escondida por outro motivo: não é nossa para devolver
			filho.set_meta(META_OCULTA, vezes + 1)
			filho.visible = false
			_ocultas.append(filho)
		elif desce and not (filho.name.begins_with("Grip") or filho.name.begins_with("Weapon") or filho.name.begins_with("Buki")):
			_ocultar_malhas(filho, true)


func _devolver_humano() -> void:
	for m in _ocultas:
		if not is_instance_valid(m):
			continue
		var vezes := int(m.get_meta(META_OCULTA, 1)) - 1
		m.set_meta(META_OCULTA, vezes)
		if vezes <= 0:
			m.visible = true
	_ocultas.clear()


## Estica o pescoço até `alvo` (mundo): o crânio vai para lá e o pescoço da forma se repete até ele, como o da girafa. INF recolhe.
func esticar_cabeca(alvo: Vector3) -> void:
	_cabeca_em = alvo
	_seguir()


func _esticar() -> void:
	var cabecas := _topo.keys().filter(func(c: String) -> bool: return c == "Head" or c.begins_with("Head#"))
	if _cabeca_em == Vector3.INF:
		for c: String in _cabeca_repouso:
			(_topo[c] as Node3D).position = _cabeca_repouso[c]
			for filho in (_topo[c] as Node3D).get_children():
				if filho is Node3D:
					filho.visible = true
		if _pescoco != null:
			_pescoco.visible = false
		return
	if not _topo.has("Head"):
		return
	var cabeca := _topo["Head"] as Node3D
	var cranio: MeshInstance3D = null
	var pescoco: MeshInstance3D = null
	for filho in cabeca.get_children():
		if filho is MeshInstance3D:
			cranio = filho
		elif pescoco == null and filho.get_child_count() > 0:
			pescoco = filho.get_child(0) as MeshInstance3D
	if cranio == null:
		return
	for c: String in cabecas:
		if not _no_humano:                                   # sobre o humano o `_seguir` já repôs a peça neste quadro
			if not _cabeca_repouso.has(c):
				_cabeca_repouso[c] = (_topo[c] as Node3D).position
			(_topo[c] as Node3D).position = _cabeca_repouso[c]
	var base := cabeca.global_position
	var desvio := _cabeca_em - cabeca.global_transform * cranio.mesh.get_aabb().get_center()
	for c: String in cabecas:
		(_topo[c] as Node3D).global_position += desvio
	if pescoco == null:
		return
	(pescoco.get_parent() as Node3D).visible = false
	if _pescoco == null:
		_pescoco = Node3D.new()
		add_child(_pescoco)
		_pescoco.top_level = true
	_pescoco.visible = true
	var caixa := pescoco.mesh.get_aabb()
	var esc := global_basis.get_scale().x
	var trecho := _cabeca_em - base
	var quantos := clampi(ceili(trecho.length() / maxf(caixa.size.y * esc * 0.8, 0.05)), 1, 24)
	while _pescoco.get_child_count() < quantos:
		var m := MeshInstance3D.new()
		m.mesh = pescoco.mesh
		m.material_override = pescoco.material_override
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_pescoco.add_child(m)
	var cima := trecho.normalized() if trecho.length_squared() > 0.0001 else Vector3.UP
	var lado := cima.cross(global_basis.z.normalized()).normalized()
	if lado.length_squared() < 0.5:
		lado = cima.cross(Vector3.RIGHT).normalized()
	var comprimento := trecho.length() / quantos
	var base_do_trecho := Basis(lado * esc, cima * (comprimento * 1.15 / maxf(caixa.size.y, 0.01)), lado.cross(cima) * esc)
	for i in _pescoco.get_child_count():
		var m := _pescoco.get_child(i) as MeshInstance3D
		m.visible = i < quantos
		if i < quantos:
			m.global_transform = Transform3D(base_do_trecho, base + cima * comprimento * (i + 0.5)) * Transform3D(Basis.IDENTITY, -caixa.get_center())


func _process(delta: float) -> void:
	if _vida > 0.0 and not (get_parent() != null and get_parent().get("retido") == true):   # golpe retido: a parte fica
		_vida -= delta
		if _vida <= 0.0:
			visible = false
			_devolver_humano()
			set_process(false)
			queue_free()
			return
	# Flashes temporários podem usar a mesma camada e depois soltá-la.
	if _diamante != null:
		for no in _materiais_anteriores:
			if is_instance_valid(no) and no.material_overlay == null:
				no.material_overlay = _diamante
	_seguir()


## Acompanha o corpo do jogador: posição/direção do `_char_model` (sem a escala dele) e a rotação de cada junta.
func _seguir() -> void:
	if not is_instance_valid(_ator):
		return
	var raiz := _ator.get("_char_model") as Node3D
	if raiz == null:
		return
	var cam: Variant = _ator.get("_camera")
	visible = not (cam != null and cam.has_method("em_primeira_pessoa") and cam.em_primeira_pessoa())
	var giro := raiz.global_basis.orthonormalized()
	# O modelo do mod olha para +Z (e a sua direita é −X); o corpo do jogo olha para −Z: meia-volta em Y.
	# Forma gigante (Hito Hito ×3,5, girafa/braquiossauro ×1,75…): o mod escala o corpo pelo atributo de altura (Pehkui) e o jogo passa isso
	# ao `_char_model`/cápsula; a forma vai na mesma escala.
	var esc := float(McEntidade.de(_ator).escala(&"height"))
	global_transform = Transform3D(giro * Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * esc), raiz.global_position + Vector3.UP * PIVO_PX * _k * esc)
	var braquio := get_node_or_null("Braquiossauro") as FormaBraquiossauro
	if braquio != null:
		braquio.ajustar_escala(esc)
	for nome: String in _topo:
		var junta := _juntas.get(nome) as Node3D
		if junta == null or not is_instance_valid(junta):
			continue
		var rel := (giro.inverse() * junta.global_basis).orthonormalized()
		# rel está no espaço do jogador (−Z à frente); a peça vive no do modelo (meia-volta em Y): conjuga pela meia-volta.
		var meia := Basis(Vector3.UP, PI)
		var destino := meia * rel * meia.inverse() * (_base[nome] as Basis)
		if not giro_extra.is_empty():
			destino = (giro_extra.get(nome.get_slice("#", 0), Basis.IDENTITY) as Basis) * destino
		var peca := _topo[nome] as Node3D
		if _buda_autoral:
			# O antebraço já herda o ombro. Retirar o giro do pai evita dobrar duas vezes.
			var pai_rel := global_basis.orthonormalized().inverse() * (peca.get_parent() as Node3D).global_basis.orthonormalized()
			peca.basis = pai_rel.inverse() * destino
		else:
			peca.basis = destino
		if _apoios.has(nome) and is_instance_valid(_apoios[nome][0]):
			peca.basis = destino.scaled_local(Vector3.ONE * ESCALA_NO_HUMANO)
			peca.global_position = (_apoios[nome][0] as Node3D).global_position - peca.global_basis * (_apoios[nome][1] as Vector3 * _k)
	if _buda_autoral:
		_pose_flor()
	if _cabeca_em != Vector3.INF or (_pescoco != null and _pescoco.visible) or not _cabeca_repouso.is_empty():
		_esticar()
	if pos_seguir.is_valid():
		pos_seguir.call(self)


## Pose sentada própria da malha: não altera o rig escondido, a cápsula nem as animações do jogador.
func _pose_flor() -> void:
	var peso := clampf(peso_flor, 0.0, 1.0)
	for nome: String in _posicoes_buda:
		(_topo[nome] as Node3D).position = _posicoes_buda[nome]
	if peso <= 0.0: return
	global_position.y -= 0.48 * float(McEntidade.de(_ator).escala(&"height")) * peso
	for nome in ["Body", "Head"]:
		var peca := _topo[nome] as Node3D
		peca.basis = peca.basis.slerp(Basis(Vector3.RIGHT, 0.08 if nome == "Head" else 0.0), peso)
	for lado in [-1.0, 1.0]:
		var prefixo := "Right" if lado < 0 else "Left"
		var coxa := Basis(Quaternion(Vector3.DOWN, Vector3(lado*0.75,-0.06,0.72).normalized()))
		var canela := Basis(Quaternion(Vector3.DOWN, Vector3(-lado*0.92,0.04,-0.38).normalized()))
		var braco := Basis(Quaternion(Vector3.DOWN, Vector3(lado*0.22,-0.90,0.38).normalized()))
		var antebraco := Basis(Quaternion(Vector3.DOWN, Vector3(-lado*0.50,-0.10,0.86).normalized()))
		var poses := {prefixo+"Leg": coxa, prefixo+"Shin": coxa.inverse()*canela,
			prefixo+"Foot": canela.inverse(), prefixo+"Arm": braco, prefixo+"ForeArm": braco.inverse()*antebraco}
		for nome: String in poses:
			var peca := _topo[nome] as Node3D
			peca.basis = peca.basis.slerp(poses[nome], peso)
