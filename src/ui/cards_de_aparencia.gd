class_name CardsDeAparencia
extends Node
## Prévias das roupas e partes do corpo da personalização (pedido do dono, 16/12/2026): cada opção vira um CARD de imagem com um boneco CINZA já vestindo a peça.
##
## Como: um único SubViewport (próprio mundo 3D, fundo transparente) monta o corpo da campanha com SÓ aquela opção trocada, pinta de cinza tudo o que é igual ao corpo
## "original" e deixa com as cores próprias o que a opção trouxe de novo (a peça aparece, o resto vira silhueta). Uma foto por vez; o resultado fica em cache por
## (corpo, chave, id) e os cards pendentes recebem a textura quando ela sai. Sem renderizador (`--headless`, testes) nenhuma foto sai e o card segue com o rótulo.
##
## GATILHO: se a fila passar de ~120 fotos por abertura (hoje ≈ 190 opções de acessório + roupa + corpo, 1 foto a cada ~3 quadros), gravar as fotos em disco
## (user://cards_aparencia/) e reaproveitar entre sessões.

signal pronto(chave: String, id: String, textura: Texture2D)

const TAMANHO := Vector2i(192, 240)
const CINZA := Color(0.62, 0.64, 0.68)
## Que parte do corpo cada categoria enquadra: [fração de baixo, fração de cima] da altura do corpo (0 = pés, 1 = topo da cabeça).
const ENQUADRE := {
	"corpo": Vector2(0.0, 1.0),
	"cabeca": Vector2(0.68, 1.1),
	"pes": Vector2(-0.24, 0.0),
	"maos": Vector2(0.36, 0.62),
}
## Folga do enquadramento por região (acessório grande não pode cortar).
const FOLGA := {"corpo": 1.15, "cabeca": 1.7, "pes": 1.9, "maos": 1.6}
const REGIAO_DA_CHAVE := {
	"cabelo": "cabeca", "nariz": "cabeca", "olhos": "cabeca", "sobrancelhas": "cabeca", "oculos": "cabeca", "acc_cabeca": "cabeca", "acc_rosto": "cabeca",
	"acc_peruca": "cabeca", "acc_orelhas": "cabeca", "sapatos": "pes", "acc_pes": "pes", "acc_maos": "maos",
}

## Peças do corpo-base que cada categoria REPINTA no atlas de textura (a malha é a mesma; só a textura muda): ficam coloridas no card. O que a opção cria como
## malha nova (cabelo, acessórios, roupas em malha) é achado por não existir no corpo original.
const PECAS_DA_CATEGORIA := {
	"roupa": ["Peito", "Abdomen", "Manga", "Busto"], "roupa_intima": ["Quadril"], "calca": ["Coxa", "Canela", "Quadril"], "sapatos": ["Bota", "PontaBota"],
	"nariz": ["Cabeca"], "olhos": ["Cabeca"], "sobrancelhas": ["Cabeca"], "oculos": ["Cabeca"], "acc_tatuagem": ["Braco", "Antebraco"],
}

var _cache: Dictionary = {}                 # "corpo|chave|id" → Texture2D
var _fila: Array = []                       # [corpo, chave, id]
var _em_andamento := false
var _viewport: SubViewport
var _camera: Camera3D
var _caixas_base: Dictionary = {}           # corpo → AABB do corpo original (o enquadramento não depende do tamanho do acessório)
var _base_assinaturas: Dictionary = {}      # corpo → {caminho do nó → assinatura do material} do corpo "original"


func _ready() -> void:
	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.transparent_bg = true
	_viewport.size = TAMANHO
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_viewport)
	var amb := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.78, 0.85)
	env.ambient_light_energy = 0.9
	amb.environment = env
	_viewport.add_child(amb)
	var luz := DirectionalLight3D.new()
	luz.rotation = Vector3(deg_to_rad(-38.0), deg_to_rad(-30.0), 0.0)
	luz.light_energy = 1.3
	_viewport.add_child(luz)
	_camera = Camera3D.new()
	_camera.fov = 34.0
	_viewport.add_child(_camera)
	_camera.current = true


static func regiao_de(chave: String) -> String:
	return str(REGIAO_DA_CHAVE.get(chave, "corpo"))


static func chave_de_cache(corpo: String, chave: String, id: String) -> String:
	return "%s|%s|%s" % [corpo, chave, id]


## A textura pronta (ou null). Não pede nada.
func textura(corpo: String, chave: String, id: String) -> Texture2D:
	return _cache.get(chave_de_cache(corpo, chave, id)) as Texture2D


## Pede a foto: devolve a pronta na hora ou enfileira (e avisa por `pronto`).
func pedir(corpo: String, chave: String, id: String) -> Texture2D:
	var pronta := textura(corpo, chave, id)
	if pronta != null:
		return pronta
	for item in _fila:
		if item[0] == corpo and item[1] == chave and item[2] == id:
			return null
	_fila.append([corpo, chave, id])
	if not _em_andamento and is_inside_tree():
		_processar.call_deferred()
	return null


func pendentes() -> int:
	return _fila.size()


## Pinta de cinza tudo o que o corpo "original" também tem igual; mantém as cores do que a opção trouxe. Devolve quantas malhas ficaram coloridas (a peça).
static func pintar_de_cinza(modelo: Node3D, base: Dictionary, chave := "") -> int:
	var coloridas := 0
	var cinza := StandardMaterial3D.new()
	cinza.albedo_color = CINZA
	cinza.roughness = 0.85
	var malhas: Array = []
	FxUtil._collect_meshes(modelo, malhas)
	for m in malhas:
		if not (m is MeshInstance3D) or (m as MeshInstance3D).mesh == null:
			continue
		var mi := m as MeshInstance3D
		var caminho := str(modelo.get_path_to(mi))
		var assinatura := assinatura_de(mi)
		var do_corpo: bool = base.has(caminho) and base[caminho] == assinatura
		if do_corpo and not (mi.name in PECAS_DA_CATEGORIA.get(chave, []) or mi.get_parent().name in PECAS_DA_CATEGORIA.get(chave, [])):
			mi.material_override = cinza
		else:
			coloridas += 1
			if OS.get_environment("DEPURAR_CARDS") != "" and coloridas <= 2:
				print("[dif] ", caminho, " base=", base.get(caminho, "(sem)"), " opc=", assinatura)
	return coloridas


## Identidade visual de uma malha: cores e tamanho de textura de cada superfície (não depende da instância do material).
static func assinatura_de(mi: MeshInstance3D) -> String:
	return "%d#%s" % [mi.mesh.get_surface_count(), str(mi.mesh.get_aabb().size)]


## Textura gerada em código (atlas das roupas) não tem caminho: a identidade é o conteúdo.
static func _digital(t: Texture2D) -> String:
	var img := t.get_image()
	return "%s#%d" % [t.get_size(), hash(img.get_data())] if img != null else str(t.get_size())


static func assinaturas_do(modelo: Node3D) -> Dictionary:
	var saida := {}
	var malhas: Array = []
	FxUtil._collect_meshes(modelo, malhas)
	for m in malhas:
		if m is MeshInstance3D and (m as MeshInstance3D).mesh != null:
			saida[str(modelo.get_path_to(m))] = assinatura_de(m)
	return saida


func _processar() -> void:
	if _em_andamento:
		return
	_em_andamento = true
	while not _fila.is_empty() and is_inside_tree():
		var item: Array = _fila.pop_front()
		var tex := await _fotografar(item[0], item[1], item[2])
		if tex != null:
			_cache[chave_de_cache(item[0], item[1], item[2])] = tex
			pronto.emit(item[1], item[2], tex)
	_em_andamento = false


func _neutra() -> Dictionary:
	return Aparencia_neutra()


static func Aparencia_neutra() -> Dictionary:
	return preload("res://src/player/aparencia_historia.gd").normalizar({})


func _modelo(corpo: String, opcoes: Dictionary) -> Node3D:
	var dados := preload("res://src/player/corpo_historia.gd").construir(corpo, "medio", opcoes)
	return dados.get("node") as Node3D


func _fotografar(corpo: String, chave: String, id: String) -> Texture2D:
	if not _base_assinaturas.has(corpo):
		var base := _modelo(corpo, _neutra())
		if base == null:
			return null
		_viewport.add_child(base)
		_base_assinaturas[corpo] = assinaturas_do(base)
		await get_tree().process_frame
		_caixas_base[corpo] = PreviaDoPersonagem.caixa_visual(base)
		base.queue_free()
	var opcoes := _neutra()
	opcoes[chave] = id
	var modelo := _modelo(corpo, opcoes)
	if modelo == null:
		return null
	modelo.rotation.y = 0.0
	if chave == "porte" and preload("res://src/player/aparencia_historia.gd").PORTES.has(id):
		modelo.scale = preload("res://src/player/aparencia_historia.gd").PORTES[id]
	_viewport.add_child(modelo)
	var coloridas := pintar_de_cinza(modelo, _base_assinaturas[corpo], chave)
	if OS.get_environment("DEPURAR_CARDS") != "":
		print("[cards] %s/%s coloridas=%d base=%d" % [chave, id, coloridas, (_base_assinaturas[corpo] as Dictionary).size()])
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(modelo):
		return null
	_enquadrar(modelo, regiao_de(chave), _caixas_base[corpo], chave in ["acc_costas", "acc_cauda"])
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var imagem := _viewport.get_texture().get_image() if _viewport.get_texture() != null else null
	modelo.queue_free()
	if imagem == null or imagem.is_empty() or imagem.get_width() <= 0:
		return null
	return ImageTexture.create_from_image(imagem)


func _enquadrar(modelo: Node3D, regiao: String, cx: AABB, de_costas := false) -> void:
	modelo.rotation.y = PI if de_costas else 0.0
	if regiao == "pes":
		_enquadrar_nos_pes(modelo)
		return
	var faixa: Vector2 = ENQUADRE.get(regiao, ENQUADRE["corpo"])
	var y0 := cx.position.y + cx.size.y * faixa.x
	var y1 := cx.position.y + cx.size.y * faixa.y
	var alto := maxf(y1 - y0, 0.2)
	var alvo := Vector3(cx.position.x + cx.size.x * 0.5, (y0 + y1) * 0.5, cx.position.z + cx.size.z * 0.5)
	var dist := (alto * 0.5) / tan(deg_to_rad(_camera.fov * 0.5)) * float(FOLGA.get(regiao, 1.15))
	_camera.position = alvo + Vector3(0, 0, -dist)        # o personagem olha para −Z: a câmera fica do lado da frente
	_camera.look_at(alvo)


## Pés: enquadra pelas botas do próprio corpo (medidas, não frações da altura — a fração errava por metros conforme o porte).
func _enquadrar_nos_pes(modelo: Node3D) -> void:
	var caixa := AABB()
	var primeiro := true
	var malhas: Array = []
	FxUtil._collect_meshes(modelo, malhas)
	for m in malhas:
		if m is MeshInstance3D and (m as MeshInstance3D).mesh != null and (m.name == "Bota" or m.name == "PontaBota"):
			var a: AABB = (m as MeshInstance3D).global_transform * (m as MeshInstance3D).mesh.get_aabb()
			caixa = a if primeiro else caixa.merge(a)
			primeiro = false
	if primeiro:
		return
	var alvo := caixa.position + caixa.size * 0.5 + Vector3(0, 0.0, 0)        # centrado: mostra a canela junto
	var alto := maxf(caixa.size.x * 1.6, 0.5)
	_camera.position = alvo + Vector3(0, 0.0, -alto / tan(deg_to_rad(_camera.fov * 0.5)) * 0.62)
	_camera.look_at(alvo)
