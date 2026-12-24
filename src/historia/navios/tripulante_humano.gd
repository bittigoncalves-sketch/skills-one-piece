class_name TripulanteHumano
extends Node3D
# ============================================================================
#  TRIPULANTE HUMANO A BORDO (15/10/2026) — o personagem do elenco parado no convés.
#
#  O mesmo corpo dos NPCs da ilha (`PlayerRig` com o rig do `CatalogoDeTripulantes`), sem
#  colisão nem lógica: a função dele (a Nami aponta o rumo) mora no `comando.gd`. Fixo no
#  convés, filho do barco, então vai e volta com ele.
# ============================================================================

## 26/11/2026: do tamanho do JOGADOR do Modo História (era 1,75 m; o corpo de rig, 1,5 m).
const ALTURA_DO_COZINHEIRO := EscalaDoJogador.ALTURA_NO_MODO_HISTORIA

var tripulante := ""
var _rig: PlayerRig
var _clipes: AnimationPlayer       # os cozinheiros: clipes `descanso` / `caminhada` do GLB
var _velocidade := 0.0             # m/s do passeio (a animação segue)
var _acao := 0.0


## `bib` só é preciso para os tripulantes que vêm da biblioteca do mapa (os cozinheiros).
func montar(a_tripulante: String, bib: BibliotecaDeModelos = null, recrutado: Dictionary = {}) -> void:
	tripulante = a_tripulante
	name = "Tripulante_" + a_tripulante
	var corpo := Node3D.new()
	corpo.name = "Corpo"
	add_child(corpo)
	var da_biblioteca := str(recrutado.get("modelo", "")) if not recrutado.is_empty() else CatalogoDeTripulantes.modelo_da_biblioteca(a_tripulante)
	var tem_visual := recrutado.get("visual") is Dictionary
	var modelo: Node3D = null if tem_visual or da_biblioteca.is_empty() else _modelo_do_recruta(da_biblioteca, bib)
	if tem_visual:
		# Civil capturado (morador da Dawn, 04/12/2026): o mesmo corpo em caixas que ele tinha na vila, não o modelo genérico da biblioteca.
		corpo.position = Vector3.UP * NpcDaIlha.CENTRO_DO_CORPO * EscalaDoJogador.escala()
		corpo.scale = Vector3.ONE * EscalaDoJogador.escala()
		_rig = MoradorDaDawn.vestir_corpo(corpo, recrutado["visual"])
	elif modelo != null:
		# O pé do modelo fica em y=0 do corpo (já ajustado ao chão).
		corpo.add_child(Tripulacao.ajustar_ao_chao(modelo, ALTURA_DO_COZINHEIRO))
		var players := modelo.find_children("*", "AnimationPlayer", true, false)
		if not players.is_empty():
			_clipes = players[0] as AnimationPlayer
			_tocar("descanso")
		VidaDoNpc.instalar(self, modelo, corpo, get_parent() as Node3D if get_parent() is CharacterBody3D else self)
	else:
		# Tripulante do catálogo: o rig dele. Recruta SEM modelo nenhum nesta cópia (arte fora do git): o corpo base do jogador —
		# NUNCA um tripulante invisível (05/12/2026, bug dos jogadores de teste).
		var rig_id := str(CatalogoDeTripulantes.TRIPULANTES[a_tripulante]["rig"]) if CatalogoDeTripulantes.TRIPULANTES.has(a_tripulante) else "base"
		corpo.position = Vector3.UP * NpcDaIlha.CENTRO_DO_CORPO * EscalaDoJogador.escala()
		corpo.scale = Vector3.ONE * EscalaDoJogador.escala()
		_rig = PlayerRig.new()
		_rig.name = "Rig"
		corpo.add_child(_rig)
		_rig.montar_em(corpo)
		_rig.montar(rig_id)
	if _rig != null:
		_rig.dessincronizar()
	var rotulo := Label3D.new()
	rotulo.name = "Nome"
	rotulo.text = str(recrutado.get("nome", a_tripulante)) if not recrutado.is_empty() else CatalogoDeTripulantes.nome(a_tripulante)
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.font_size = 40
	rotulo.pixel_size = 0.0035
	rotulo.outline_size = 10
	rotulo.modulate = Color.LIGHT_GRAY if not recrutado.is_empty() else CatalogoDeTripulantes.cor_da_raridade(CatalogoDeTripulantes.raridade(a_tripulante))
	rotulo.position = Vector3.UP * (NpcDaIlha.ALTURA + 0.35)
	add_child(rotulo)
	if not recrutado.is_empty():
		max_health = maxf(1, float(recrutado.get("vida", 100)))
		health = max_health


## O nó do corpo (gira e inclina com o personagem).
func corpo() -> Node3D:
	return get_node_or_null("Corpo") as Node3D


## A mão direita do rig — onde a pistola do Barba Negra se pendura.
func mao() -> Node3D:
	return _rig.item_handle if _rig != null else null


## A arma entregue pelo jogador na mão (18/12/2026: era só um número no dano, nada aparecia).
var _arma_item := ""
var _arma_no: Node3D


func mostrar_arma(item: String) -> void:
	if item == _arma_item and (item.is_empty() or is_instance_valid(_arma_no)):
		return
	_arma_item = item
	if is_instance_valid(_arma_no):
		_arma_no.get_parent().remove_child(_arma_no)
		_arma_no.queue_free()
	_arma_no = null
	var nome := ""
	if item in ["jogo:machado", "minecraft:iron_axe"]:
		nome = "machado_de_ferro"
	elif item == "jogo:espada" or ItensEpicFight.e_de(item):
		nome = ItensDoRemaster.ESPADA_PADRAO
	else:
		nome = ItensDoRemaster.NA_MAO.get(item, "")
	var cena := ItensDoRemaster.cena(nome) if nome != "" else null
	var onde := _mao_da_arma()
	_mostrar_armas_do_modelo(cena == null)
	if cena == null or onde == null:
		return
	_arma_no = cena.instantiate() as Node3D
	_arma_no.name = "ArmaEntregue"
	if nome == "mosquete":
		_arma_no.rotation.x = PI * 0.5
	onde.add_child(_arma_no)
	var escala := onde.global_basis.get_scale()
	_arma_no.scale = Vector3(1.0 / escala.x, 1.0 / escala.y, 1.0 / escala.z)


func tem_arma_na_mao() -> bool:
	return is_instance_valid(_arma_no)


## Onde a arma se pendura: mão do rig, o osso de item dos modelos, ou o osso da mão direita do esqueleto.
func _mao_da_arma() -> Node3D:
	if mao() != null:
		return mao()
	var item := find_child("itemMainHand", true, false) as Node3D
	if item != null:
		return item
	var esq := find_children("*", "Skeleton3D", true, false)
	if esq.is_empty():
		return find_child("right_arm", true, false) as Node3D
	var s := esq[0] as Skeleton3D
	for i in s.get_bone_count():
		var n := s.get_bone_name(i).to_lower()
		if ("wrist" in n or "hand" in n) and (n.ends_with("_r") or n.ends_with(".r") or "right" in n):
			var preso := BoneAttachment3D.new()
			preso.name = "MaoDaArma"
			preso.bone_name = s.get_bone_name(i)
			s.add_child(preso)
			return preso
	return null


## O modelo já traz arma própria (sabre, mosquete): some enquanto há outra entregue.
func _mostrar_armas_do_modelo(sim: bool) -> void:
	for m in find_children("*_sabre", "MeshInstance3D", true, false):
		(m as MeshInstance3D).visible = sim


func esqueleto() -> Skeleton3D:
	if _rig == null or _rig.modelo() == null:
		return null
	var achados := _rig.modelo().find_children("*", "Skeleton3D", true, false)
	return achados[0] as Skeleton3D if not achados.is_empty() else null


## Vira o corpo para `direcao` (plano XZ) com a suavidade de `peso` (0..1). O personagem olha −Z.
func virar_para(direcao: Vector3, peso := 1.0) -> void:
	var c := corpo()
	if c == null or Vector2(direcao.x, direcao.z).length_squared() < 0.0001:
		return
	var alvo := atan2(-direcao.x, -direcao.z) - global_rotation.y
	c.rotation.y = lerp_angle(c.rotation.y, alvo, clampf(peso, 0.0, 1.0))


## Velocidade do passeio (m/s): o rig anda no ritmo dela e o cozinheiro troca o clipe.
func definir_velocidade(v: float) -> void:
	_velocidade = v
	if _clipes != null and _acao <= 0:
		var corre := v > (3.4 if str(_clipes.current_animation) == "sprint" else 4.0) and _clipes.has_animation("sprint")   # aliado segue a 5,5 m/s
		_tocar("sprint" if corre else ("caminhada" if v > 0.05 else "descanso"))


func _process(delta: float) -> void:
	if is_instance_valid(sistema_tripulacao):          # quem está a bordo também mostra a arma que recebeu
		var m: Dictionary = preload("res://src/historia/tripulantes/companheiros.gd").dados(sistema_tripulacao.progressao, membro_id)
		mostrar_arma(str(m.get("arma", "")))
	_acao = maxf(0, _acao - delta)
	var animador := _rig.procedural() if _rig != null else null
	if animador != null:
		animador.update(Vector3(0, 0, -_velocidade), true, false, delta, 0.0)


## O modelo do recruta: da biblioteca; senão o .glb direto em mapas/modelos (as variantes `pi_*` dos humanoides não estão no catálogo);
## recrutas antigos gravados com a arte do mod (`mp_pirate`) caem na arte própria equivalente (`pi_pirate`). null = nenhum desenho existe.
static func _modelo_do_recruta(id_modelo: String, bib: BibliotecaDeModelos) -> Node3D:
	if bib != null and bib.tem(id_modelo):
		var do_catalogo := bib.instanciar(id_modelo)
		if do_catalogo != null:
			return do_catalogo                       # (o catálogo pode listar arte que não está nesta cópia: aí segue para o .glb)
	var caminho := arquivo_do_modelo(id_modelo)
	return (load(caminho) as PackedScene).instantiate() as Node3D if not caminho.is_empty() else null


## O .glb que desenha `id_modelo` fora do catálogo ("" = nenhum): ele mesmo ou a arte própria equivalente (`mp_x` → `pi_x`).
static func arquivo_do_modelo(id_modelo: String) -> String:
	var proprio := "pi_" + id_modelo.trim_prefix("mp_")
	for tentativa in [id_modelo, VariantesDeHumanoide.substituto(id_modelo), proprio, VariantesDeHumanoide.substituto(proprio)]:
		var caminho := "res://mapas/modelos/%s.glb" % tentativa
		if ResourceLoader.exists(caminho):
			return caminho
	return ""


## Há desenho para este recruta (catálogo ou .glb)?
static func modelo_desenhavel(id_modelo: String, bib: BibliotecaDeModelos) -> bool:
	return not id_modelo.is_empty() and ((bib != null and bib.tem(id_modelo)) or not arquivo_do_modelo(id_modelo).is_empty())


func _tocar(clipe: String) -> void:
	if _clipes != null and not _clipes.has_animation(clipe):
		var termos := ["walk", "run", "caminhada"] if clipe == "caminhada" else ["idle", "stand", "descanso"]
		for nome in _clipes.get_animation_list():
			if termos.any(func(t: String): return t in nome.to_lower()):
				clipe = nome
				break
	if _clipes != null and _clipes.has_animation(clipe) and _clipes.current_animation != clipe:
		_clipes.get_animation(clipe).loop_mode = Animation.LOOP_LINEAR
		_clipes.play(clipe)

# Só o corpo de bordo recebe isto; o visual filho do aliado terrestre não vira outro alvo.
var health := 100.0
var max_health := 100.0
var sistema_tripulacao: Node
var membro_id := ""
func ligar_sobrevivencia(sistema: Node, id: String) -> void:
	sistema_tripulacao = sistema
	membro_id = id
	set_meta("membro_tripulacao", id)
	add_to_group("alvo_de_besta")
	if get_node_or_null("AlvoTripulante") != null: return
	var hb := StaticBody3D.new()
	hb.name = "AlvoTripulante"
	hb.collision_layer = HurtboxDeCombate.CAMADA
	hb.collision_mask = 0
	hb.set_meta("hurtbox_de", self)
	var c := CollisionShape3D.new()
	var forma := CapsuleShape3D.new()
	forma.height = 1.8
	forma.radius = 0.35
	c.shape = forma
	c.position.y = 0.9
	hb.add_child(c)
	add_child(hb)

func take_damage(amount: float, _de := Vector3.ZERO, _kb := Vector3.ZERO, _stun := 0.0) -> void:
	if bool(get_meta("dano_do_jogador", false)): return
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server(): return
	if health <= 0 or amount <= 0 or not is_instance_valid(sistema_tripulacao): return
	if sistema_tripulacao.proteger(self, amount): return
	health = maxf(0, health - amount)
	ReacaoDeGolpe.ao_ferir(self, corpo(), _de, _kb, _stun, false)
	if health <= 0:
		sistema_tripulacao.registrar_morte(membro_id)
		ReacaoDeGolpe.limpar(self)
		VidaDoNpc.queda(self, corpo(), _de)
		queue_free()

## `clipe` = a animação própria do golpe (modelos de pirata/marinheiro trazem os clipes); quem não a tem faz o gesto genérico.
func golpear(clipe := "") -> void:
	if _clipes != null and not clipe.is_empty() and _clipes.has_animation(clipe):
		var a := _clipes.get_animation(clipe)
		a.loop_mode = Animation.LOOP_NONE
		_clipes.stop()
		_clipes.play(clipe, 0.08)
		_acao = minf(1.2, a.length)
		return
	if _rig != null and _rig.procedural() != null:
		_rig.procedural().play_baked(load("res://assets/animations/boxing.res") as Animation)
	elif _clipes != null:
		for nome in _clipes.get_animation_list():
			if "attack" in nome.to_lower() or "ataque" in nome.to_lower():
				_clipes.get_animation(nome).loop_mode = Animation.LOOP_NONE
				_clipes.play(nome)
				_acao = minf(1.2, _clipes.get_animation(nome).length)
				break
