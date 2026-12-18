class_name CartazesDeProcurado
extends Node
# ============================================================================
#  CARTAZES DE PROCURADO (04/12/2026, pedido do dono): a ÚNICA porta das raids.
#    "o jogador começará a ver cartazes de procurado pelas casas no mapa, muros etc" — só com 1000 de honra OU recompensa (`Reputacao`);
#    "o cartaz contém uma imagem do chefe da raid, um número e a recompensa escrita";
#    "a partir da terceira ilha cada ilha tem uma ou mais raids; a terceira terá 3 e as demais abrigam as demais".
#  Distribuição (decisão minha, tabela única `RAIDS_POR_ILHA`): Dawn 1–3 (Higuma, Alvida, Marinha 153); Arlong Island 4, 5 e 7 (Buggy, Kuro,
#  Arlong); Ilha do East Blue 6, 8 e o EX (Krieg, Loguetown, Shanks). GATILHO: ilha nova da campanha → mover os estágios dela para lá.
#  Onde: na PAREDE mais próxima de pontos de busca da ilha (raio horizontal a 1,4 e 2,4 m de altura batendo na mesma face vertical); sem parede
#  ao alcance, uma tábua fincada no chão. A colocação é PREGUIÇOSA: o relevo das ilhas nasce em seções perto do jogador, então cada ilha recebe os
#  cartazes quando o jogador chega nela.
#  E no cartaz: inicia a raid daquele estágio (`Raid.iniciar_estagio`); bloqueado (anterior não vencido) ou raid em curso → aviso.
#  Imagem: o ROSTO do chefe recortado da skin 64×64 do modelo (frente da cabeça (8,8) + camada do chapéu (40,8)), ampliado sem filtro.
#  Recompensa escrita: a fama do chefe pelo mod (`Recompensa.xp_da_ficha`) ×1000 em berries — a escala do anime.
# ============================================================================

const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const RaidScript := preload("res://src/historia/raid/raid.gd")
const Recompensa := preload("res://src/historia/recompensa_mine_piece.gd")
const MAR := "east_blue"
const RAIDS_POR_ILHA := {
	"ilha_vila_comercio": [1, 2, 3],
	"ilha_arlong": [4, 5, 7],
	"ilha_east_blue": [6, 8, 20],
}
## Pontos de busca (coordenadas LOCAIS do centro da placa da ilha). Ilha sem entrada: o centro e um anel de 30 m.
const BUSCA := {
	"ilha_vila_comercio": [Vector2(0, 165), Vector2(-75, 150), Vector2(75, 160), Vector2(-35, 222), Vector2(0, -226)],
}
const ALCANCE := 2.6
const ALCANCE_DA_PAREDE := 14.0
const TAMANHO := Vector2(1.15, 1.6)       # foto de 04/12/2026: 0,9 × 1,25 sumia na fachada e o título vazava do papel
const AFASTAR_DA_PAREDE := 0.12
const COR_PAPEL := Color(0.93, 0.85, 0.66)
const COR_TINTA := Color(0.22, 0.13, 0.07)

var progressao: ProgressaoDoPersonagem
var raid: Node
var hud: Node
var biblioteca: BibliotecaDeModelos
var jogador_de: Callable
var ilha_de: Callable
var caixas := {}                       # ilha → Rect2 (DetectorDeIlha)
var raiz: Node3D                       # onde os cartazes entram (a raiz do mapa; o próprio nó se vazia)
var cartazes: Array[Node3D] = []
var _colocadas := {}                   # ilha → true
var _visiveis := false
var _relogio := 0.0
var _rostos := {}                      # modelo → ImageTexture


func _ready() -> void:
	add_to_group("cartazes_de_procurado")


func _process(delta: float) -> void:
	_relogio -= delta
	if _relogio > 0.0:
		return
	_relogio = 0.5
	var liberados := progressao != null and Reputacao.raids_liberadas(progressao)
	if liberados != _visiveis:
		_visiveis = liberados
		for c in cartazes:
			if is_instance_valid(c):
				c.visible = liberados
		if liberados and hud != null and hud.has_method("avisar"):
			hud.avisar("Cartazes de procurado pelas ilhas: ache um e aperte E")
	var j := _jogador()
	if j == null or not ilha_de.is_valid():
		return
	var ilha := str(ilha_de.call(j.global_position))
	if RAIDS_POR_ILHA.has(ilha) and not _colocadas.has(ilha):
		colocar_na_ilha(ilha)
	for c in cartazes:
		if is_instance_valid(c) and c.visible:
			_pintar_estado(c)


func _jogador() -> Node3D:
	return jogador_de.call() if jogador_de.is_valid() else null


# ------------------------------------------------------------------ colocação
## Põe os cartazes da ilha (uma vez). Devolve quantos entraram.
func colocar_na_ilha(ilha: String) -> int:
	if _colocadas.has(ilha) or not RAIDS_POR_ILHA.has(ilha) or not is_inside_tree():
		return 0
	var centro := _centro_da_ilha(ilha)
	if centro == Vector2.INF:
		return 0
	_colocadas[ilha] = true
	var busca: Array = BUSCA.get(ilha, [Vector2.ZERO, Vector2(30, 0), Vector2(-30, 0), Vector2(0, 30), Vector2(0, -30)])
	var usados: Array[Vector3] = []
	var n := 0
	var estagios: Array = RAIDS_POR_ILHA[ilha]
	for i in estagios.size():
		var origem := centro + (busca[i % busca.size()] as Vector2)
		var lugar := _lugar_na_parede(origem, usados)
		var c := _criar_cartaz(ilha, int(estagios[i]))
		(raiz if raiz != null and is_instance_valid(raiz) else self).add_child(c)
		if lugar.is_empty():
			var chao := _chao(origem + Vector2(2.0 * i, 0))
			c.global_position = chao + Vector3.UP * 1.5
			c.add_child(_tabua())
			c.set_meta("em_tabua", true)
		else:
			c.global_position = lugar["posicao"]
			c.look_at(c.global_position - (lugar["normal"] as Vector3), Vector3.UP)     # a frente (−Z… o quadro olha +Z) para fora da parede
			c.set_meta("em_tabua", false)
			c.set_meta("parede", str(lugar.get("parede", "")))      # em que objeto o cartaz se prendeu (diagnóstico/teste)
		usados.append(c.global_position)
		c.visible = _visiveis
		cartazes.append(c)
		n += 1
	return n


func _centro_da_ilha(ilha: String) -> Vector2:
	if caixas.has(ilha):
		var r: Rect2 = caixas[ilha]
		return r.get_center()
	return Vector2.INF


## Uma face vertical perto de `origem`: raios horizontais em 16 direções a 1,4 m e 2,4 m do chão; vale a face que os dois acertam a ±0,15 m,
## com normal quase horizontal, longe dos cartazes já postos. {} = nenhuma.
func _lugar_na_parede(origem: Vector2, usados: Array[Vector3]) -> Dictionary:
	var espaco := get_viewport().get_world_3d().direct_space_state
	var melhor := {}
	var melhor_d := INF
	for anel in [0.0, 6.0, 12.0]:
		for k in 16:
			var ang := TAU * k / 16.0
			var base := _chao(origem + Vector2(cos(ang + 0.3), sin(ang + 0.3)) * anel)
			var dir := Vector3(cos(ang), 0.0, sin(ang))
			var baixo := _raio(espaco, base + Vector3.UP * 1.4, dir)
			var alto := _raio(espaco, base + Vector3.UP * 2.4, dir)
			if baixo.is_empty() or alto.is_empty():
				continue
			var nb: Vector3 = baixo["normal"]
			var d := float(baixo["d"])
			if absf(nb.y) > 0.2 or absf(float(alto["d"]) - d) > 0.15 or d < 0.6:
				continue
			# A parede precisa ter a LARGURA do cartaz (foto de 04/12/2026: um ficou na quina, sobrando para fora): raios a ±0,65 m de lado.
			var lado := Vector3(-dir.z, 0.0, dir.x) * (TAMANHO.x * 0.5 + 0.08)
			var esq := _raio(espaco, base + Vector3.UP * 1.4 + lado, dir)
			var dir_ := _raio(espaco, base + Vector3.UP * 1.4 - lado, dir)
			if esq.is_empty() or dir_.is_empty() or absf(float(esq["d"]) - d) > 0.35 or absf(float(dir_["d"]) - d) > 0.35:      # 0,35: molduras e janelas da fachada
				continue
			var p: Vector3 = (baixo["posicao"] as Vector3) + Vector3.UP * 0.45 + nb * AFASTAR_DA_PAREDE
			if usados.any(func(u: Vector3) -> bool: return u.distance_to(p) < 3.0):
				continue
			if d < melhor_d:
				melhor_d = d
				melhor = {"posicao": p, "normal": Vector3(nb.x, 0.0, nb.z).normalized(), "parede": str(baixo.get("onde", ""))}
	return melhor


func _raio(espaco: PhysicsDirectSpaceState3D, de: Vector3, dir: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(de, de + dir * ALCANCE_DA_PAREDE, 1)
	var j := _jogador()
	if j != null:
		q.exclude = [j.get_rid()]
	var h := espaco.intersect_ray(q)
	if h.is_empty() or h.get("collider") is CharacterBody3D:
		return {}
	var quem: Object = h.get("collider")
	var onde := ""
	if quem is Node:
		onde = str((quem as Node).get_path())
	return {"posicao": h["position"], "normal": h["normal"], "d": de.distance_to(h["position"]), "onde": onde}


func _chao(p: Vector2) -> Vector3:
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, 300, p.y), Vector3(p.x, -50, p.y), 1)
	var h := get_viewport().get_world_3d().direct_space_state.intersect_ray(q)
	return Vector3(p.x, float((h["position"] as Vector3).y) if not h.is_empty() else 0.0, p.y)


# ------------------------------------------------------------------ o cartaz
func _criar_cartaz(ilha: String, n: int) -> Node3D:
	var c := Node3D.new()
	c.name = "Cartaz_%s_%d" % [ilha, n]
	c.set_meta("estagio", n)
	c.set_meta("ilha", ilha)
	c.add_to_group("cartaz_de_procurado")
	var moldura := MeshInstance3D.new()      # tábua de madeira atrás do papel: separa o cartaz da parede
	moldura.name = "Moldura"
	var tabua := BoxMesh.new()
	tabua.size = Vector3(TAMANHO.x + 0.12, TAMANHO.y + 0.12, 0.05)
	moldura.mesh = tabua
	moldura.position = Vector3(0, 0, -0.03)
	var mm := StandardMaterial3D.new()
	mm.albedo_color = Color(0.36, 0.24, 0.14)
	moldura.material_override = mm
	c.add_child(moldura)
	var papel := MeshInstance3D.new()
	papel.name = "Papel"
	var quad := QuadMesh.new()
	quad.size = TAMANHO
	papel.mesh = quad
	var m := StandardMaterial3D.new()
	m.albedo_color = COR_PAPEL
	m.roughness = 1.0
	papel.material_override = m
	c.add_child(papel)
	var modelo := RaidScript.chefe_principal(MAR, n)
	var rosto := Sprite3D.new()
	rosto.name = "Rosto"
	rosto.texture = rosto_de(modelo)
	rosto.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	rosto.pixel_size = 0.62 / 8.0 if rosto.texture != null and rosto.texture.get_width() == 8 else 0.004
	rosto.position = Vector3(0, 0.12, 0.006)
	rosto.shaded = true
	c.add_child(rosto)
	# Alturas em metros a partir do centro do papel (meia altura 0,8): título e número em cima, nome e valor embaixo — tudo DENTRO do papel.
	_texto(c, "Titulo", "PROCURADO", 48, Vector3(0, 0.65, 0.008))
	_texto(c, "Numero", "RAID %s" % ("EX" if n == 20 else str(n)), 30, Vector3(0, 0.5, 0.008))
	var e: Dictionary = RaidScript.ESTAGIOS[MAR].get(n, {})
	_texto(c, "Nome", str(e.get("nome", "")), 20, Vector3(0, -0.29, 0.008))
	_texto(c, "Recompensa", Reputacao.em_berries(recompensa_do_chefe(modelo)), 32, Vector3(0, -0.45, 0.008))
	var estado := _texto(c, "Estado", "", 22, Vector3(0, -0.62, 0.008))
	estado.modulate = Color(0.7, 0.1, 0.08)
	return c


func _texto(pai: Node3D, nome: String, texto: String, tamanho: int, pos: Vector3) -> Label3D:
	var l := Label3D.new()
	l.name = nome
	l.text = texto
	l.font_size = tamanho
	l.pixel_size = 0.004
	l.modulate = COR_TINTA
	l.outline_size = 0
	l.position = pos
	l.shaded = false
	l.double_sided = false
	pai.add_child(l)
	return l


func _tabua() -> Node3D:
	var t := Node3D.new()
	t.name = "Tabua"
	for x in [-0.42, 0.42]:
		var poste := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = Vector3(0.1, 2.2, 0.1)
		poste.mesh = caixa
		poste.position = Vector3(x, -0.4, -0.06)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.36, 0.24, 0.14)
		poste.material_override = m
		t.add_child(poste)
	return t


## Rosto do chefe: frente da cabeça da skin 64×64 + a camada do chapéu por cima (8×8 px). null = modelo sem textura.
func rosto_de(modelo: String) -> Texture2D:
	if _rostos.has(modelo):
		return _rostos[modelo]
	var tex: Texture2D = null
	if biblioteca != null and biblioteca.tem(modelo):
		var no: Node3D = biblioteca.instanciar(modelo)
		for mi in no.find_children("*", "MeshInstance3D", true, false):
			var mat := (mi as MeshInstance3D).get_active_material(0) as StandardMaterial3D
			if mat == null or mat.albedo_texture == null:
				continue
			var img := mat.albedo_texture.get_image()
			if img == null or img.get_width() != 64:
				continue
			img = img.duplicate()
			if img.is_compressed():
				img.decompress()
			img.convert(Image.FORMAT_RGBA8)
			var face := img.get_region(Rect2i(8, 8, 8, 8))
			face.blend_rect(img.get_region(Rect2i(40, 8, 8, 8)), Rect2i(0, 0, 8, 8), Vector2i.ZERO)
			tex = ImageTexture.create_from_image(face)
			break
		no.free()
	_rostos[modelo] = tex
	return tex


## A recompensa escrita no cartaz: fama do chefe pelo mod × 1000.
static func recompensa_do_chefe(modelo: String) -> int:
	var ficha := DadosEastBlue.ficha_do_modelo(modelo)
	if ficha.is_empty():
		return 0
	var vida := float(ficha.get("vida", ficha.get("max_health", 100.0)))
	return Recompensa.xp_da_ficha(ficha, vida) * 1000


func _pintar_estado(c: Node3D) -> void:
	var n := int(c.get_meta("estagio"))
	var estado := c.get_node("Estado") as Label3D
	var texto := ""
	if raid != null and raid.has_method("vencidos") and (raid.call("vencidos", MAR) as Array).has(n):
		texto = "VENCIDA · E: lutar de novo"
	elif raid != null and raid.has_method("liberado") and not bool(raid.call("liberado", MAR, n)):
		texto = "bloqueada"
	if estado.text != texto:
		estado.text = texto


# ------------------------------------------------------------------ interação (E)
func mais_perto() -> Node3D:
	var j := _jogador()
	if j == null or not _visiveis:
		return null
	var melhor: Node3D = null
	var melhor_d := ALCANCE
	for c in cartazes:
		if not is_instance_valid(c) or not c.visible:
			continue
		var d := c.global_position.distance_to(j.global_position + Vector3.UP * 0.6)
		if d <= melhor_d:
			melhor_d = d
			melhor = c
	return melhor


func dica() -> String:
	var c := mais_perto()
	if c == null:
		return ""
	var n := int(c.get_meta("estagio"))
	return "E: caçar a RAID %s — %s" % ["EX" if n == 20 else str(n), RaidScript.ESTAGIOS[MAR][n]["nome"]]


func interagir() -> bool:
	var c := mais_perto()
	if c == null or raid == null:
		return false
	var motivo := str(raid.call("iniciar_estagio", MAR, int(c.get_meta("estagio"))))
	if not motivo.is_empty() and hud != null and hud.has_method("avisar"):
		hud.avisar(motivo)
	return true
