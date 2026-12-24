class_name PersonagemMinePiece
extends CharacterBody3D
# ============================================================================
#  PERSONAGEM DO EAST BLUE (Mine Piece) — o corpo (17/10/2026).
#
#  Pedido do dono: os inimigos, personagens e NPCs do East Blue do mod numa ilha nova,
#  "cada um com o comportamento original, poderes, ataques e aparência que eles têm no
#  minecraft" — provisórios, "mais tarde serão alterados". Plano: docs/EAST_BLUE_PLANO.md.
#
#  O corpo: o modelo convertido do mod (`mapas/modelos/mp_<id>.glb`, fora do git) com as
#  animações dele, cápsula do tamanho da entidade, vida/armadura/resistência da ficha
#  (`DadosEastBlue`), morte e renascimento no mesmo lugar. Quem decide é o
#  `CerebroMinePiece` (filho). As técnicas são skills do Builder (`mpeb_*`) que o
#  `ExecutorDeSkill` roda com este corpo como ator: daí os métodos
#  `definir_movimento_de_skill`, `definir_flutuar` e `centro_do_corpo`.
#
#  Sem o .glb (outra máquina: a arte do mod não vai para o git) o corpo é uma cápsula
#  na cor da facção com o nome em cima — o jogo continua jogável.
# ============================================================================

signal derrotado(personagem: PersonagemMinePiece)

const GRAVIDADE := 32.0
## Doll e Tashigi têm modelo, animações e golpes próprios (19/12/2026, `tools/bake_oficiais.gd` + `OficialDaMarinha`).
const OFICIAIS := ["doll", "tashigi"]
const CENA_DA_OFICIAL := "res://assets/models/oficiais/%s.scn"
const GIRO := 8.0                       # rad/s
## Velocidade do Minecraft (atributo 0,3) → m/s: ×15 dá 4,5 m/s, a do inimigo do mapa
## (`CerebroDeInimigo.VELOCIDADE`): alcança quem anda, quem corre escapa.
const VELOCIDADE_POR_ATRIBUTO := 15.0
## Renasce no mesmo lugar (regra dos inimigos do mapa). Chefe demora mais.
static var tempo_de_renascer := 60.0
static var tempo_de_renascer_chefe := 300.0
const SUMIR_EM := 1.6
## Humanoides comuns (ficha.altura 1,7–1,9 m, a maioria) saíam com ~2,05 m visíveis contra 1,51 m do corpo do jogador (1,36×; medido em 26/11/2026,
## `tools/dev_tests/medir_personagens_vs_jogador.gd`). Pedido do dono: tamanho próximo ao do jogador. 0,75 → ~1,5 m (1,02×). Gigantes, bichos e personagens
## de altura própria (Brook, Crocodile, Sentomaru, Brogy…) ficam como estão.
const ESCALA_HUMANOIDE := 0.75
## 26/11/2026 (pedido do dono: tamanho de NPCs e inimigos base em relação ao jogador). A escala fixa 0,75 deixava o MODELO visível em 1,6 m (hurtbox e cápsula de
## 1,35 m = o 1,8 m antigo da ficha × 0,75): a cabeça passava da caixa de acerto. Agora a escala sai da ALTURA REAL do modelo: o humanoide comum fica com
## `ALTURA_DO_HUMANOIDE` visíveis (a do jogador do Modo História) e cápsula, hurtbox, plaqueta e XP usam essa mesma altura. Mulheres: `FATOR_FEMININO`.
## 26/11/2026 (2ª correção, bug do dono "ainda menores que o jogador"): o jogador do Modo História mede `EscalaDoJogador.ALTURA_NO_MODO_HISTORIA` (2,05 m; o corpo de 1,5 m × 1,367), não os 1,512 m do corpo de NPC que servi
## de referência na 1ª tentativa — por isso saíam 24 % menores. A altura vem do jogador, num lugar só.
static func altura_do_humanoide() -> float:
	return EscalaDoJogador.ALTURA_NO_MODO_HISTORIA
const FATOR_FEMININO := 0.96
static var _altura_natural: Dictionary = {}
const COR_DA_FACCAO := {"marinha": Color("#3c78d8"), "aliado": Color("#e8c547"), "nenhuma": Color("#8a5a3c")}

const RegrasDeRecompensa := preload("res://src/historia/recompensa_mine_piece.gd")
const GolpesDeChefe := preload("res://src/historia/east_blue/golpes_de_chefe.gd")
const ArmaGuardada := preload("res://src/historia/east_blue/arma_guardada.gd")
const UniformesFaccoes := preload("res://src/historia/east_blue/uniformes_faccoes.gd")

var ficha: Dictionary = {}
var escala_base := 1.0
## Altura visível (m) do corpo com escala 1× de Pehkui: a da cápsula, da hurtbox e da plaqueta (humanoide comum = `ALTURA_DO_HUMANOIDE`; os demais, a da ficha).
var altura_base := 1.8
## O .glb realmente usado (a variante sorteada, quando há).
var modelo_visual_id := ""
## CAPANGA do chefe (08/11/2026, pedido do dono): não dá XP e morre com 5 GOLPES, não pela conta de vida. Um golpe que passaria da vida
## dele conta 1 golpe e o DERRUBA por `TEMPO_CAIDO` s. Capanga = não é chefe e é de raid ou de uma zona que tem chefe (`e_capanga`).
const GOLPES_DO_CAPANGA := 5
## 13/11/2026, pedido do dono ("volta a vida dos inimigos básicos ao normal sem a restrição da necessidade de 5 ataques para matar"): a regra dos 5 golpes
## está DESLIGADA — o capanga morre pela conta de vida como qualquer inimigo. Continua capanga para o resto (não dá XP, bando, raid). GATILHO: religar se o dono pedir.
const CAPANGA_POR_GOLPES := false
const TEMPO_CAIDO := 3.0
## Janela entre dois golpes contados (um tiro de área não pode tirar os 5 num quadro só).
const JANELA_DE_GOLPE_MS := 400
var capanga := false
var golpes_restantes := GOLPES_DO_CAPANGA
var _caido_ate_ms := 0
var _golpe_livre_ms := 0
## false: some depois de morrer em vez de renascer (inimigos da raid, 18/10/2026).
var renasce := true
var id_personagem := ""
var nivel := 1                          # barra das criaturas (`BarrasDeCriaturas.nivel_de`)
var health := 20.0
var max_health := 20.0
var ponto_de_origem := Vector3.ZERO
var yaw_de_origem := 0.0
var cerebro: CerebroMinePiece = null
## A IA do mod pela camada Minecraft (23/10/2026), junto com o cérebro; chave em `IaDoMod.ligada`.
var ia_do_mod: IaDoMod = null
## Quem bateu por último (o revide do mod: HurtByTargetGoal).
var ultimo_agressor: Node3D = null
var _modelo: Node3D = null
var _anim: AnimationPlayer = null
var _vel_fantoche := 0.0                 # m/s amaciados, só no convidado do co-op
var _vida: VidaDoNpc = null            # respiração, peso, golpe e queda (só visual)
var _clipe_atual := ""
var _clipe_trava := 0.0                 # clipe de golpe tocando: andar/parar não troca
var _mov_skill := Vector3.ZERO
var _mov_skill_quadro := -100
var _mov_skill_vertical := false
var _flutuar := false
var _empurrao := Vector3.ZERO
## Acima deste empurrão horizontal (m/s) o personagem não anda por conta própria até ele decair (ver BonecoDeDuelo.ESTONTEADO).
const ESTONTEADO := 1.5
## Empurrão do Minecraft (fixo, longe de quem bateu, pulinho no chão): quem leva golpe sem empurrão próprio também sai do lugar.
var _kb_mc := KnockbackMinecraft.new()
var _morto := false
var _camada := 1
var _rotulo: Label3D = null
var _quer_andar := Vector3.ZERO         # o cérebro pede: direção × velocidade
var _olhar_para := Vector3.INF


## Luta de mãos vazias, em combo (`CerebroMinePiece`).
var lutador := false


func montar(a_ficha: Dictionary, modelo_id: String) -> void:
	set_meta("modelo_recrutavel", modelo_id)
	ficha = a_ficha
	id_personagem = str(ficha.get("id", ""))
	# Pirata, marinheiro e bandido: um dos 5 corpos (3 M + 2 F). `semente_da_variante` (meta) fixa o corpo; sem ela, sorteio.
	var semente := int(get_meta("semente_da_variante")) if has_meta("semente_da_variante") else randi()
	modelo_id = VariantesDeHumanoide.escolher(id_personagem, modelo_id, semente)
	var corpo := str(get_meta("corpo", ""))          # quem faz nascer pode pedir um corpo do elenco (Mohji, bandos do Buggy e do Arlong)
	if corpo != "" and ResourceLoader.exists("res://mapas/modelos/%s.glb" % corpo):
		modelo_id = corpo
	var capitao := has_meta("capitao") and not VariantesDeHumanoide.capitaes(id_personagem).is_empty()
	if capitao:                                   # mini-chefe (17/12/2026): corpo de capitão, três vezes a vida e 1,5× o golpe
		modelo_id = VariantesDeHumanoide.capitaes(id_personagem)[posmod(semente, 6)]
		ficha = ficha.duplicate(true)
		ficha["mini_chefe"] = true
		ficha["nome"] = "Capitão da Marinha" if id_personagem == "marine" else "Capitão Pirata"
		ficha["vida"] = float(ficha.get("vida", 20.0)) * TropaDoCapitao.VIDA
		ficha["dano_corpo"] = float(ficha.get("dano_corpo", 1.0)) * TropaDoCapitao.DANO
	if id_personagem in OFICIAIS and ResourceLoader.exists(CENA_DA_OFICIAL % id_personagem):
		modelo_id = "of_" + id_personagem
	modelo_visual_id = modelo_id
	name = "MP_" + id_personagem
	max_health = float(ficha.get("vida", 20.0))
	# O mod não dá nível a criatura: o nível é o da recompensa dela (a que o jogador ganha ao
	# abatê-la), pela mesma curva `UpdateBountyProcedure` do jogador.
	nivel = RegrasDeRecompensa.nivel_da_recompensa(RegrasDeRecompensa.xp_da_ficha(ficha, max_health))
	health = max_health
	capanga = e_capanga(ficha) and not capitao
	golpes_restantes = GOLPES_DO_CAPANGA
	collision_layer = 1
	collision_mask = 1
	escala_base = escala_do_humanoide(ficha, modelo_id)
	altura_base = altura_do_personagem(ficha, modelo_id)
	var altura := altura_base
	var largura := float(ficha.get("largura", 0.6)) * (altura_base / float(ficha.get("altura", 1.8)))
	var col := CollisionShape3D.new()
	var forma := CapsuleShape3D.new()
	forma.radius = maxf(0.25, largura * 0.5)
	forma.height = maxf(altura, forma.radius * 2.0 + 0.05)
	col.shape = forma
	col.position.y = forma.height * 0.5
	add_child(col)
	HurtboxDeCombate.instalar(self, Vector3(largura + 0.2, altura, largura + 0.2))
	# A origem deste corpo é o PÉ (a do boneco é o meio): a caixa sobe meia altura.
	HurtboxDeCombate.redimensionar(self, Vector3(largura + 0.2, altura, largura + 0.2), altura * 0.5)
	_montar_modelo(modelo_id, altura)
	_vida = VidaDoNpc.instalar(self, _modelo)
	ArmaGuardada.instalar(_modelo, _anim)
	_rotulo = Label3D.new()
	_rotulo.text = str(ficha.get("nome", id_personagem))
	_rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_rotulo.position.y = altura + 0.45
	_rotulo.font_size = 40
	_rotulo.pixel_size = 0.004
	_rotulo.outline_size = 8
	_rotulo.no_depth_test = false
	add_child(_rotulo)
	var faccao := str(ficha.get("faccao", "nenhuma"))
	if faccao == "aliado":
		add_to_group("npc")
	else:
		add_to_group("enemy")
	add_to_group(AlvosDeGolpe.GRUPO)
	add_to_group("personagens_east_blue")
	if bool(ficha.get("chefe", false)) or bool(ficha.get("mini_chefe", false)):
		add_to_group(BarrasDeChefes.GRUPO)         # o capitão tem a barra no topo e, por isso, não é capturável
	cerebro = CerebroMinePiece.new()
	cerebro.name = "Cerebro"
	add_child(cerebro)
	if TaticaDeMissao.papel_de(ficha, id_personagem) != TaticaDeMissao.Papel.NENHUM:
		var tatica := TaticaDeMissao.new()          # em missão: atirador sobe com pulo duplo e mira; espadachim cerca defendendo
		tatica.name = "TaticaDeMissao"
		add_child(tatica)
	if bool(ficha.get("chefe", false)):
		var desvio := DesvioDeChefe.new()           # chefe desvia de projétil: teleporte, 15 s de recarga
		desvio.name = "DesvioDeChefe"
		add_child(desvio)
		var reacao := ReacaoDeChefe.new()           # porradão em quem ataca de longe e tropa igual à do jogador (23/12/2026)
		reacao.name = "ReacaoDeChefe"
		add_child(reacao)
	# Pirata e marinheiro BÁSICOS (17/12/2026): um em cada três é atirador de mosquete; os outros lutam com socos e chutes. Os dois sexos.
	var basico := VariantesDeHumanoide.tem(id_personagem) and modelo_visual_id.ends_with("_ref") and GolpesDeChefe.chave(ficha).is_empty()
	var atira := VariantesDeHumanoide.e_atirador(modelo_visual_id) or (basico and not capitao and posmod(semente >> 1, 3) == 0)
	lutador = not atira      # 19/12/2026: TODO inimigo usa o combate básico (os golpes eram os do mod)
	if basico:
		for arma in find_children("*_sabre", "MeshInstance3D", true, false):
			(arma as MeshInstance3D).visible = false      # quem soca ou atira não leva o sabre na mão
	if modelo_visual_id.begins_with("of_"):
		lutador = true
		var oficial := OficialDaMarinha.new()
		oficial.name = "Oficial"
		oficial.id = id_personagem
		add_child(oficial)
	if not modelo_visual_id.begins_with("of_"):
		GolpesDeChefe.instalar(self)                  # golpes próprios do chefe (22/12/2026)
	if atira:
		var atirador := AtiradorDeMosquete.new()      # atirador: o mosquete (mira, tiro, recarga) substitui a IA de golpes do mod
		atirador.name = "AtiradorDeMosquete"
		add_child(atirador)


## O construtor Java do mod põe a arma de fogo na mão (Yasopp/Benn Beckman: fuzil, Helmeppo: pistola…): ver `EquipamentoPadrao`.
## Vale ANTES do primeiro tick, em que o `ao_nascer` do mod (SetTagMarine/SetTagPirate) pode trocar a arma, como no Java.
func _equipar_de_fogo() -> void:
	var armas := EquipamentoPadrao.armas_de_fogo(id_personagem)
	if armas.is_empty():
		return
	var e := McEntidade.de(self)
	for mao in armas:
		e.setItemSlot(StringName(mao), Mc.novo(&"ItemStack", [Mc.item(StringName("minepiece:" + str(armas[mao])))]))


## Pehkui `height`/`width` do mod (`McEntidade.definirEscala`): modelo, cápsula, hurtbox e rótulo crescem juntos.
func aplicar_escala_mc(h: float, w: float) -> void:
	var altura := altura_base * h
	var largura := float(ficha.get("largura", 0.6)) * (altura_base / float(ficha.get("altura", 1.8))) * w
	for filho in get_children():
		if filho is CollisionShape3D and (filho as CollisionShape3D).shape is CapsuleShape3D:
			var forma := (filho as CollisionShape3D).shape as CapsuleShape3D
			forma.radius = maxf(0.25 * minf(h, w), largura * 0.5)
			forma.height = maxf(altura, forma.radius * 2.0 + 0.05)
			(filho as CollisionShape3D).position.y = forma.height * 0.5
	HurtboxDeCombate.redimensionar(self, Vector3(largura + 0.2, altura, largura + 0.2), altura * 0.5)
	if _modelo != null:
		_modelo.scale = Vector3(w, h, w) * escala_base
	if _rotulo != null:
		_rotulo.position.y = altura + 0.45


static func e_humanoide_comum(f: Dictionary) -> bool:
	var a := float(f.get("altura", 1.8))
	return a >= 1.7 and a <= 1.9


## Altura visível do corpo com escala 1×: o humanoide comum vira `ALTURA_DO_HUMANOIDE` (× `FATOR_FEMININO` nas variantes `_f*`); os demais, a da ficha.
static func altura_do_personagem(f: Dictionary, modelo_id := "") -> float:
	if not e_humanoide_comum(f):
		return float(f.get("altura", 1.8))
	var porte: float = VariantesDeHumanoide.PORTES_PROPRIOS.get(modelo_id, 1.12 if "_capitao" in modelo_id else 1.0)      # Morgan, Smoker e os capitães são grandes
	return altura_do_humanoide() * porte * (FATOR_FEMININO if "_f" in modelo_id.get_slice("pi_", 1) else 1.0)


## Escala do modelo: altura desejada ÷ altura natural do .glb (medida uma vez por modelo). 1,0 para quem tem altura própria.
static func escala_do_humanoide(f: Dictionary, modelo_id := "") -> float:
	if not e_humanoide_comum(f) and modelo_id not in VariantesDeHumanoide.ESCALA_PELA_FICHA:
		return 1.0
	var natural := altura_natural_do_modelo(modelo_id)
	return altura_do_personagem(f, modelo_id) / natural if natural > 0.1 else ESCALA_HUMANOIDE


## Altura (m) das malhas do `mapas/modelos/<id>.glb` na pose de repouso; 0 se o modelo não existe (cápsula de reserva).
static func altura_natural_do_modelo(modelo_id: String) -> float:
	if _altura_natural.has(modelo_id):
		return _altura_natural[modelo_id]
	var h := 0.0
	var caminho := "res://mapas/modelos/%s.glb" % modelo_id
	if modelo_id.begins_with("of_"):
		caminho = CENA_DA_OFICIAL % modelo_id.trim_prefix("of_")
	if ResourceLoader.exists(caminho):
		var cena := load(caminho) as PackedScene
		if cena != null:
			var raiz := cena.instantiate() as Node3D
			var lo := 1e9
			var hi := -1e9
			for m in raiz.find_children("*", "MeshInstance3D", true, false):
				var mi := m as MeshInstance3D
				if mi.mesh == null or str(mi.name).to_lower().begins_with("item"):
					continue
				var caixa := _caixa_no_repouso(mi, raiz)
				lo = minf(lo, caixa.position.y)
				hi = maxf(hi, caixa.end.y)
			raiz.free()
			h = hi - lo if hi > lo else 0.0
	_altura_natural[modelo_id] = h
	return h


static func _caixa_no_repouso(mi: MeshInstance3D, raiz: Node3D) -> AABB:
	var t := Transform3D.IDENTITY
	var n: Node = mi
	while n != null and n != raiz:
		t = (n as Node3D).transform * t
		n = n.get_parent()
	return t * mi.mesh.get_aabb()


func _montar_modelo(modelo_id: String, altura: float) -> void:
	var caminho := "res://mapas/modelos/%s.glb" % modelo_id
	if modelo_id.begins_with("of_"):
		_modelo = _corpo_de_oficial(modelo_id)
		_modelo.scale = Vector3.ONE * escala_base
		add_child(_modelo)
		_anim = _modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer
		_tocar_base("idle")
		return
	var removido := ConteudoDoMod.modelo_removido(modelo_id)
	var cena: PackedScene = load(caminho) as PackedScene if not removido and ResourceLoader.exists(caminho) else null
	if removido:                    # do mod: caixa branca com o nome em cima; anda e golpeia como os outros
		var largo := maxf(float(ficha.get("largura", 0.6)), 0.5)
		_modelo = ConteudoDoMod.caixa_branca(Vector3(largo, altura, largo * 0.6), Vector3(0, altura * 0.5, 0))
	elif cena != null:
		_modelo = cena.instantiate() as Node3D
	elif McVisual.tem_corpo(id_personagem):
		_modelo = McVisual.corpo(id_personagem)       # criatura só-visual do mod (mpx_<id>): o desenho GeckoLib já convertido
	else:
		_modelo = _capsula_de_reserva(altura)
	_modelo.name = "Modelo"
	_modelo.scale = Vector3.ONE if removido else Vector3.ONE * escala_base      # a caixa já nasce na altura certa
	UniformesFaccoes.aplicar(_modelo, modelo_id)
	add_child(_modelo)
	_anim = _modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim != null:
		for nome in _anim.get_animation_list():
			if str(nome).ends_with("_loop"):
				_anim.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	_tocar_base("idle")


## O rig olha para +Z (glTF) e o jogo anda para −Z: o giro fica num filho, porque a reação ao golpe usa a rotação do `_modelo`.
func _corpo_de_oficial(modelo_id: String) -> Node3D:
	var envelope := Node3D.new()
	envelope.name = "Modelo"
	var rig := (load(CENA_DA_OFICIAL % modelo_id.trim_prefix("of_")) as PackedScene).instantiate() as Node3D
	rig.rotation.y = PI
	envelope.add_child(rig)
	return envelope


func _capsula_de_reserva(altura: float) -> Node3D:
	var raiz := Node3D.new()
	var mi := MeshInstance3D.new()
	var m := CapsuleMesh.new()
	m.height = altura
	m.radius = 0.35
	mi.mesh = m
	mi.position.y = altura * 0.5
	var mat := StandardMaterial3D.new()
	var faccao := str(ficha.get("faccao", "nenhuma")).get_slice(":", 0)
	mat.albedo_color = COR_DA_FACCAO.get(faccao, Color("#c0392b"))
	mi.material_override = mat
	raiz.add_child(mi)
	return raiz


# ------------------------------------------------------------------ física

## Parado no chão: roda o `move_and_slide` 1 quadro em N. Desligar só nas medições.
static var economia_de_parado := true
const PASSO_PARADO := 4


func _physics_process(delta: float) -> void:
	var t := Cronometro.ini()
	_physics_process_corpo(delta)
	Cronometro.fim(&"PersonagemMinePiece.fisica", t)


## SALTO DE PERSEGUIÇÃO (18/11/2026, macacos humanoides da Ilha dos Macacos; ficha `"salta": true`): perseguindo o jogador de 5 a 13 m, no chão e fora de golpe, o
## personagem dá um pulo longo EM CIMA dele (impulso horizontal pelo `_empurrao` + vertical), de 4,5 em 4,5 s. É um deslocamento, não um golpe: o dano continua sendo dos
## golpes normais ao chegar. (O `mpeb_ataque_salto` do mod é só uma animação de golpe por cima, não um pulo.)
const SALTO_ALCANCE := Vector2(5.0, 13.0)
const SALTO_RECARGA := 4.5
const SALTO_IMPULSO := Vector2(14.0, 9.0)        # horizontal (m/s, decai 14 m/s²) e vertical (m/s)
var _salto_espera := 0.0


func _salto_de_perseguicao(delta: float) -> void:
	if not bool(ficha.get("salta", false)):
		return
	_salto_espera = maxf(_salto_espera - delta, 0.0)
	if _salto_espera > 0.0 or not is_on_floor() or esta_caido() or Engine.get_physics_frames() - _mov_skill_quadro <= 2:
		return
	var alvo: Node3D = cerebro.alvo if cerebro != null else null          # quem o cérebro persegue (o jogador, ou quem revidou)
	if alvo == null or not is_instance_valid(alvo) or float(alvo.get("health")) <= 0.0:
		return
	var para := alvo.global_position - global_position
	var plano := Vector3(para.x, 0.0, para.z)
	if plano.length() < SALTO_ALCANCE.x or plano.length() > SALTO_ALCANCE.y or absf(para.y) > 6.0:
		return
	_salto_espera = SALTO_RECARGA
	_empurrao = plano.normalized() * SALTO_IMPULSO.x
	velocity.y = SALTO_IMPULSO.y


func _physics_process_corpo(delta: float) -> void:
	if _morto:
		return
	if PresoNoCombo.preso(self):          # só a gravidade: não anda, não salta, não é empurrado
		_empurrao = Vector3.ZERO
		velocity = Vector3(0.0, velocity.y - 20.0 * delta if not is_on_floor() else 0.0, 0.0)
		move_and_slide()
		return
	_clipe_trava = maxf(0.0, _clipe_trava - delta)
	if _interrompido_ate_ms > 0:
		if interrompido():
			_quer_andar = Vector3.ZERO
			_mov_skill_quadro = -100
		else:
			_interrompido_ate_ms = 0
			if ia_do_mod != null and not esta_caido():
				ia_do_mod.process_mode = Node.PROCESS_MODE_INHERIT
	_kb_mc.passar_tempo(delta)
	if (Engine.get_physics_frames() + get_instance_id()) % 30 == 0:
		_atravessar_jogadores()
	if capanga and _caido_ate_ms > 0 and not esta_caido():
		_caido_ate_ms = 0
		_levantar()
	if ReacaoDeGolpe.paralisado(self):
		_quer_andar = Vector3.ZERO
		_mov_skill_quadro = -100
	else:
		_salto_de_perseguicao(delta)
		_passo_da_esquiva()
	var skill_movendo := Engine.get_physics_frames() - _mov_skill_quadro <= 2
	if skill_movendo:
		velocity.x = _mov_skill.x
		velocity.z = _mov_skill.z
		if _mov_skill_vertical:
			velocity.y = _mov_skill.y
	else:
		var alvo_v := _quer_andar * Lentidao.fator(self)
		if Vector2(_empurrao.x, _empurrao.z).length() > ESTONTEADO:
			alvo_v = Vector3.ZERO       # estontado: o empurrão manda (a caminhada somada o anulava)
		velocity.x = alvo_v.x + _empurrao.x
		velocity.z = alvo_v.z + _empurrao.z
	var kb := _kb_mc.impulso_do_quadro(delta, is_on_floor())
	velocity.x += kb.x
	velocity.z += kb.z
	if not (skill_movendo and _mov_skill_vertical) and not _flutuar:
		velocity.y = 0.0 if is_on_floor() and velocity.y < 0.0 else velocity.y - GRAVIDADE * delta
	elif _flutuar and not skill_movendo:
		velocity.y = 0.0
	_empurrao = _empurrao.move_toward(Vector3.ZERO, 14.0 * delta)
	# PARADO NO CHÃO (04/11/2026): `move_and_slide` era 4,3 ms dos 4,9 ms do corpo com 81 personagens (53 µs cada, por quadro).
	# Quem está no chão, sem andar, sem empurrão, sem knockback, sem skill e sem flutuar não sai do lugar: roda 1 quadro em
	# `PASSO_PARADO` (fase por instância, para não alinhar). Perder o chão sob um parado é notado em até PASSO_PARADO quadros.
	var parado := economia_de_parado and not skill_movendo and not _flutuar and is_on_floor() \
		and velocity.x * velocity.x + velocity.z * velocity.z < 0.0001 and velocity.y <= 0.0
	if parado and (Engine.get_physics_frames() + get_instance_id()) % PASSO_PARADO != 0:
		Cronometro.contar(&"PMP.slide_pulado")
	else:
		var t_m := Cronometro.ini()
		EscaladaDeMob.ajudar(self, delta)
		move_and_slide()
		Cronometro.fim(&"PMP.move_and_slide", t_m)
	var t_h := Cronometro.ini()
	HurtboxDeCombate.sincronizar(self)
	Cronometro.fim(&"PMP.hurtbox_sincronizar", t_h)
	# Vira para onde anda (ou para quem o cérebro mandou olhar).
	var dir := Vector3(velocity.x, 0, velocity.z)
	if _olhar_para.is_finite():
		dir = _olhar_para - global_position
		dir.y = 0.0
	if dir.length_squared() > 0.04:
		var alvo_yaw := atan2(-dir.x, -dir.z)
		rotation.y = lerp_angle(rotation.y, alvo_yaw, clampf(GIRO * delta, 0.0, 1.0))
	if _clipe_trava <= 0.0:
		var t_b := Cronometro.ini()
		_tocar_ciclo(Vector2(velocity.x, velocity.z).length())
		Cronometro.fim(&"PMP.tocar_base", t_b)
	# Caiu do mapa: volta para casa.
	if global_position.y < ponto_de_origem.y - 60.0:
		global_position = ponto_de_origem + Vector3.UP


## O cérebro pede para andar (direção no plano × m/s); ZERO = parar.
## Pulo (e pulo duplo, no ar) do corpo: impulso vertical em m/s. Só vale se o corpo estiver livre.
func pular(impulso: float) -> void:
	if not _morto and not esta_caido():
		velocity.y = impulso


func andar(direcao_vel: Vector3) -> void:
	_quer_andar = Vector3.ZERO if esta_caido() else Vector3(direcao_vel.x, 0, direcao_vel.z)


## O jogador e os inimigos NÃO se bloqueiam fisicamente (08/11/2026): uma roda de piratas em volta do jogador o travava no lugar — o relato
## "perdeu o controle do awsd". A camada 1 continua a mesma (golpes e projéteis acham o corpo); só o corpo deixa de empurrar o outro.
## Quem já foi liberado fica anotado aqui: perguntar ao motor (`get_collision_exceptions`) dava erro por quadro depois que um jogador do co-op saía.
var _atravessados := {}


func _atravessar_jogadores() -> void:
	for j in get_tree().get_nodes_in_group("player"):
		if j is CharacterBody3D and not _atravessados.has(j.get_instance_id()):
			_atravessados[j.get_instance_id()] = true
			add_collision_exception_with(j)
			(j as CharacterBody3D).add_collision_exception_with(self)


## Capanga de chefe: raid (todo estágio tem chefe) ou membro de um BANDO do East Blue (zona com chefe e subordinados). Chefe e aliado nunca.
## Zona de bando é lista fixa: grand_line e novo_mundo misturam chefes e personagens soltos (Ace, Bon Clay...) que NÃO são capangas de ninguém.
## GATILHO: quando as zonas da Grand Line ganharem bandos próprios, listar aqui.
const ZONAS_DE_BANDO: Array[String] = ["bandidos", "alvida", "shells_town", "orange_town", "vila_syrup", "baratie", "arlong_park", "loguetown"]


static func e_capanga(f: Dictionary) -> bool:
	if bool(f.get("chefe", false)) or str(f.get("faccao", "")) == "aliado":
		return false
	if str(f.get("faccao", "")).begins_with("raid:"):
		return true
	return ZONAS_DE_BANDO.has(str(f.get("zona", "")))


const PISO_DE_BRIGA := 0.1            # fração da vida abaixo da qual outro NPC não fere
const RAIO_DO_SOCORRO := 20.0         # m: colegas de facção que acodem o ferido


## Proteção de facção (19/12/2026; antes só a Marinha, 18/12): ferir alguém põe os colegas próximos contra quem feriu — pirata defende o
## pirata do MESMO bando, marinheiro defende marinheiro. "mod"/"nenhuma" não são grupo de ninguém.
func _chamar_a_faccao(quem: Node3D) -> void:
	var minha := str(ficha.get("faccao", ""))
	if quem == null or quem == self or not is_inside_tree() or not (minha == "marinha" or minha.begins_with("pirata:") or minha.begins_with("raid:")):
		return
	if quem is PersonagemMinePiece and str((quem as PersonagemMinePiece).ficha.get("faccao", "")) == minha:
		return                                  # golpe perdido de um colega não vira briga interna
	for m in get_tree().get_nodes_in_group("personagens_east_blue"):
		if m == self or not (m is PersonagemMinePiece) or not (m as PersonagemMinePiece).vivo():
			continue
		var colega := m as PersonagemMinePiece
		if str(colega.ficha.get("faccao", "")) != minha or colega.cerebro == null or colega.global_position.distance_to(global_position) > RAIO_DO_SOCORRO:
			continue
		IaUnificada.acordar_por_dano(colega)
		colega.cerebro.foi_atacado(quem)


## Quanto a lâmina do jogador deixa o inimigo comum sem agir (18/12/2026). Cada novo acerto renova.
const TEMPO_INTERROMPIDO := 0.7
var _interrompido_ate_ms := 0


func interrompido() -> bool:
	return Time.get_ticks_msec() < _interrompido_ate_ms


## Corta o golpe em preparação (soco, aviso, técnica) e segura o inimigo. Chefe e mini-chefe não são interrompidos; false = nada mudou.
func interromper(segundos := TEMPO_INTERROMPIDO) -> bool:
	if _morto or esta_caido() or bool(ficha.get("chefe", false)) or bool(ficha.get("mini_chefe", false)):
		return false
	_interrompido_ate_ms = Time.get_ticks_msec() + int(segundos * 1000.0)
	_quer_andar = Vector3.ZERO
	_mov_skill_quadro = -100
	if cerebro != null:
		cerebro.interromper()
	if ia_do_mod != null:
		ia_do_mod.interromper_golpe()
		ia_do_mod.process_mode = Node.PROCESS_MODE_DISABLED
	return true


## A lâmina do jogador (espada ou katana) acertou?
static func _golpe_de_lamina(quem: Node3D) -> bool:
	if quem == null or not quem.is_in_group("player"):
		return false
	var arma := quem.get_node_or_null("EspadaDaHistoria")
	return arma != null and bool(arma.get("ativa"))


func esta_caido() -> bool:
	return Time.get_ticks_msec() < _caido_ate_ms


## Derruba o capanga: fica estendido no chão, sem andar nem usar técnica, e levanta sozinho.
func derrubar(segundos := TEMPO_CAIDO) -> void:
	_caido_ate_ms = Time.get_ticks_msec() + int(segundos * 1000.0)
	_quer_andar = Vector3.ZERO
	velocity.x = 0.0
	velocity.z = 0.0
	_mov_skill_quadro = -100
	if cerebro != null:
		cerebro.cancelar()
	if ia_do_mod != null:
		ia_do_mod.process_mode = Node.PROCESS_MODE_DISABLED       # sem técnica enquanto está no chão
	if _modelo != null:
		_modelo.rotation.x = -PI * 0.5                            # deitado de costas (o pé é a origem do corpo)
		_modelo.position.y = 0.25


func _levantar() -> void:
	if _modelo != null:
		_modelo.rotation.x = 0.0
		_modelo.position.y = 0.0
	if ia_do_mod != null and not _morto:
		ia_do_mod.process_mode = Node.PROCESS_MODE_INHERIT


func encarar(ponto: Vector3) -> void:
	_olhar_para = ponto


func soltar_olhar() -> void:
	_olhar_para = Vector3.INF


func velocidade_de_andar() -> float:
	return float(ficha.get("velocidade", 0.3)) * VELOCIDADE_POR_ATRIBUTO


# ------------------------------------------------------------ ESQUIVA COM DASH
# Pedido do dono (22/11/2026): inimigo atacado pela Buki Buki dá um dash lateral para sair da linha do tiro, com recarga de 3 s.
# Quem avisa é a `BalaDaBuki` (bala no corredor, ou o inimigo foi ferido). É um deslocamento, não um golpe: não dá dano nem invulnerabilidade.
const ESQUIVA_VELOCIDADE := 15.0
const ESQUIVA_DURACAO := 0.24            # 15 m/s x 0,24 s = 3,6 m: sai do corredor da bala
var _esquiva_ate_ms := 0
var _esquiva_vel := Vector3.ZERO


func esquiva_pronta() -> bool:
	return not _morto and not ReacaoDeGolpe.paralisado(self) and EsquivaDeDisparo.pronta(self) and not esta_caido() \
		and not is_in_group("invocados_do_jogador") and not get_meta("is_frozen", false)


## `rumo`: direção do tiro. Devolve se deu o dash (lado, recarga e efeito: `EsquivaDeDisparo`).
func esquivar_de_disparo(rumo: Vector3, _chegada_em := 0.0) -> bool:
	if not esquiva_pronta() or not is_on_floor():
		return false
	var lateral := EsquivaDeDisparo.tentar(self, rumo)
	if lateral == Vector3.ZERO:
		return false
	_esquiva_vel = lateral * ESQUIVA_VELOCIDADE
	_esquiva_ate_ms = Time.get_ticks_msec() + int(ESQUIVA_DURACAO * 1000.0)
	_quer_andar = Vector3.ZERO
	return true


func _passo_da_esquiva() -> void:
	if Time.get_ticks_msec() < _esquiva_ate_ms:
		definir_movimento_de_skill(_esquiva_vel, false)


# ------------------------------------------------------------------ o executor de skill

func definir_movimento_de_skill(vel: Vector3, vertical: bool, parar: bool = false) -> void:
	if parar:
		_mov_skill_quadro = -100
		_mov_skill = Vector3.ZERO
		return
	_mov_skill = vel
	_mov_skill_vertical = vertical
	_mov_skill_quadro = Engine.get_physics_frames()


func definir_flutuar(sim: bool) -> void:
	_flutuar = sim
	if sim:
		velocity.y = 0.0


func centro_do_corpo() -> Vector3:
	return global_position + Vector3.UP * float(ficha.get("altura", 1.8)) * 0.55


## Esconde o corpo enquanto a skill o transforma em luz/fumaça ("Cometa").
func ocultar_corpo_por_skill(sim: bool) -> void:
	if is_instance_valid(_modelo):
		_modelo.visible = not sim


# ------------------------------------------------------------------ animação

## Toca um clipe de golpe do modelo (o original do mod), travando andar/parar por `duracao`.
func tocar_clipe(nome: String, duracao: float) -> void:
	if _anim == null or nome.is_empty():
		return
	var real := _achar_clipe(nome)
	if real.is_empty():
		return
	_anim.play(real, 0.08)
	_clipe_atual = real
	_clipe_trava = duracao
	EspelhoDeEntidades.difundir_clipe(self, nome, duracao)


## Convidado do co-op: o corpo não processa; o ciclo parado/andar/correr sai do deslocamento que o espelho lhe dá.
## A posição chega a 10 Hz e anda aos trancos: a velocidade é amaciada para o ciclo não ficar alternando.
func animar_fantoche(vel: Vector3, dt: float, perto: bool) -> void:
	if _anim == null:
		return
	_anim.active = perto
	_vel_fantoche = lerpf(_vel_fantoche, Vector2(vel.x, vel.z).length(), clampf(dt * 5.0, 0.0, 1.0))
	_clipe_trava = maxf(_clipe_trava - dt, 0.0)
	if perto and _clipe_trava <= 0.0:
		_tocar_ciclo(_vel_fantoche)


## Técnica do mod (`triggerAnim`): o clipe de mesmo nome; "empty"/"" solta o ciclo base. Clipe em laço (pose
## sustentada) vale até o reset ou 10 s; clipe único, pela duração dele.
func tocar_tecnica(nome: String) -> void:
	if _anim == null:
		return
	if nome.is_empty() or nome == "empty":
		_clipe_trava = 0.0
		_clipe_atual = ""
		EspelhoDeEntidades.difundir_clipe(self, "", 0.0)
		return
	var real := _achar_clipe(nome)
	if real.is_empty():
		return
	var a := _anim.get_animation(real)
	tocar_clipe(nome, 10.0 if a.loop_mode != Animation.LOOP_NONE else a.length)


const ARMA_OSSO := {&"MAINHAND": "itemMainHand", &"OFFHAND": "itemOffHand"}


## Prende (ou tira) o item na mão: `mapas/modelos/mpi_<item>.glb` (tools/mine_piece/geo_para_glb.py --itens).
func equipar_na_mao(espaco: StringName, item: StringName) -> void:
	if _modelo == null or modelo_visual_id.begins_with("of_"):
		return
	if (VariantesDeHumanoide.e_variante(modelo_visual_id) or modelo_visual_id == "pi_morgan_ref") and espaco == &"MAINHAND":
		return          # as variantes já trazem a arma própria na mão (sabre, espada, terçado, mosquete): o item sorteado do mod ficava duplicado por cima
	var osso := _modelo.find_child(ARMA_OSSO.get(espaco, "itemMainHand"), true, false) as Node3D
	if osso == null:
		osso = _modelo.find_child("right_arm", true, false) as Node3D
	if osso == null:
		return
	var nome := "Arma_" + String(espaco)
	var antiga := osso.get_node_or_null(nome)
	if antiga != null:
		osso.remove_child(antiga)
		antiga.queue_free()
	var caminho := "res://mapas/modelos/mpi_%s.glb" % item
	if item.is_empty() or ConteudoDoMod.modelo_removido("mpi_" + String(item)) or not ResourceLoader.exists(caminho):
		return
	var cena := load(caminho) as PackedScene
	if cena == null:
		return
	var arma := cena.instantiate() as Node3D
	arma.name = nome
	osso.add_child(arma)


func player_de_animacao() -> AnimationPlayer:
	return _anim


## A perseguição (4,5 m/s na maioria das fichas) é corrida; folga 3,4–4 m/s para não alternar: `sprint`, se o modelo tiver.
func _tocar_ciclo(plano: float) -> void:
	var corre := not _gigante() and plano > (3.4 if _clipe_atual.begins_with("sprint") else 4.0) and _anim != null and not _achar_clipe("sprint").is_empty()
	_tocar_base("sprint" if corre else ("walk" if plano > 0.6 else "idle"))
	# quadrúpede anda em duas velocidades (1,8 e 3,6 m/s): o ritmo do passo acompanha a real; `play` no mesmo clipe só troca o ritmo
	if CICLO_DO_PASSO.has(modelo_visual_id) and _anim != null and _clipe_atual.begins_with("walk") and _anim.current_animation == _clipe_atual:
		var ritmo := clampf(plano / float(CICLO_DO_PASSO[modelo_visual_id]), 0.5, 1.6)
		if absf(ritmo - _anim.get_playing_speed()) > 0.08 and _anim.speed_scale > 0.0:
			_anim.play(_clipe_atual, -1.0, ritmo)


## m/s em que a pata de apoio do clipe `walk` não escorrega (medido em `test_modelo_do_richie`).
const CICLO_DO_PASSO := {"pi_richie_ref": 2.7}


func _gigante() -> bool:
	return modelo_visual_id in VariantesDeHumanoide.ESCALA_PELA_FICHA


## Ritmo do clipe `walk` para o pé do gigante não escorregar: na escala 1 a passada do rig (perna de 1,08 m, ±45°, 1 s) cobre 3,06 m.
func _ritmo_do_passo() -> float:
	return velocidade_de_andar() / (3.06 * escala_base) if _gigante() else 1.0


func _tocar_base(tipo: String) -> void:
	if _anim == null:
		return
	var real := _achar_clipe(tipo)
	if real.is_empty() or real == _clipe_atual:
		return
	_anim.play(real, 0.15, _ritmo_do_passo() if tipo == "walk" else 1.0)
	_clipe_atual = real


## "walk" acha "walk_loop", "walk", "walking"… (cada modelo do mod nomeia do seu jeito).
func _achar_clipe(nome: String) -> String:
	if _anim.has_animation(nome):
		return nome
	if _anim.has_animation(nome + "_loop"):
		return nome + "_loop"
	for a in _anim.get_animation_list():
		if str(a).begins_with(nome):
			return str(a)
	return ""


# ------------------------------------------------------------------ dano

func vivo() -> bool:
	return not _morto and health > 0.0


func em_combate() -> bool:
	return cerebro != null and cerebro.alvo != null


func nome_de_exibicao() -> String:
	return str(ficha.get("nome", id_personagem))


## A defesa que vale AGORA. Com a IA do mod, Resistência e armadura são os do corpo vivo (efeito sorteado no nascimento,
## atributo com modificadores); sem ela, a ficha. Mesma conta do Minecraft (`DadosEastBlue.dano_recebido`).
func _defesa_viva() -> Dictionary:
	if ia_do_mod == null or not IaDoMod.ligada or not ia_do_mod.tem_ia():
		return ficha
	var e := McEntidade.de(self)
	var r := e.getEffect(Mc.efeito(&"minecraft:resistance"))
	var viva := ficha.duplicate()
	viva["resistencia"] = float(r.amplificador) if r != null else -1.0
	viva["armadura"] = e.getAttributeValue(Mc.atributo(&"minecraft:armor"))
	viva["tenacidade"] = e.getAttributeValue(Mc.atributo(&"minecraft:armor_toughness"))
	return viva


func take_damage(amount: float, from_pos: Vector3 = Vector3.ZERO, knockback: Vector3 = Vector3.ZERO, _hitstun: float = 0.0) -> void:
	# `damage_immune`: a mesma meta do jogador; o `Invulnerable:1b` do mod (`data merge`) liga ela.
	if _morto or amount <= 0.0 or get_meta("damage_immune", false):
		return
	IaUnificada.acordar_por_dano(self)      # IA unificada: levar dano acorda (10/11/2026)
	var quem := _quem_bateu(from_pos)
	# Aliado invocado do jogador: sem fogo amigo (entre os guerreiros do mesmo dono nem vindo do próprio dono).
	if is_in_group("invocados_do_jogador") and quem != null and quem != self \
			and (quem.is_in_group("invocados_do_jogador") or quem.is_in_group("player")):
		return
	# Aliado do mapa (Luffy, Zoro…): golpe de jogador não fere nem provoca revide. Era evento da IA do mod, retirada em 19/12/2026.
	if str(ficha.get("faccao", "")) == "aliado" and quem != null and quem.is_in_group("player"):
		return
	# Golpe de alguém do mesmo bando não fere (LogicAttack do mod): a rajada do Krieg
	# passa pelos piratas dele.
	if quem is PersonagemMinePiece and quem != self:
		var f_dele := str((quem as PersonagemMinePiece).ficha.get("faccao", ""))
		if f_dele == str(ficha.get("faccao", "")) and f_dele != "nenhuma" and not bool(ficha.get("invocado", false)):
			return
	# Eventos do Forge da IA do mod (chave ligada): LivingAttack/Hurt antes da armadura,
	# LivingDamage depois (camada Minecraft, 23/10/2026).
	if ia_do_mod != null:
		amount = ia_do_mod.ao_receber_dano(amount, quem)
		if amount < 0.0:
			return
	var d := DadosEastBlue.dano_recebido(_defesa_viva(), amount)
	if ia_do_mod != null:
		d = ia_do_mod.dano_final(d)
	# BRIGA ENTRE NPCs: fere até o piso e não mata — missão e XP contam a morte sem olhar quem matou, e as zonas não se esvaziam sozinhas.
	var briga := quem is PersonagemMinePiece and CerebroMinePiece.rivais(ficha, (quem as PersonagemMinePiece).ficha)
	if briga:
		d = minf(d, maxf(health - max_health * PISO_DE_BRIGA, 0.0))
	if capanga and CAPANGA_POR_GOLPES and not briga:
		# 5 GOLPES: cada golpe tira 1/5 da vida, qualquer que seja o dano; o que passaria da vida que resta não mata — custa 1 golpe e derruba.
		var agora := Time.get_ticks_msec()
		if agora < _golpe_livre_ms:
			return
		_golpe_livre_ms = agora + JANELA_DE_GOLPE_MS
		var passaria := d >= health
		golpes_restantes -= 1
		health = 0.0 if golpes_restantes <= 0 else maxf(max_health * float(golpes_restantes) / GOLPES_DO_CAPANGA, 0.001)
		if passaria and golpes_restantes > 0:
			derrubar()
	else:
		if is_in_group(BarrasDeChefes.GRUPO):
			d = VidaEmBarras.filtrar(self, d, health, max_health)   # chefe: 10 barras (10/11/2026)
		health = maxf(0.0, health - d)
	var resiste := clampf(float(ficha.get("resistencia_a_empurrao", 0.0)), 0.0, 1.0)
	_empurrao += Vector3(knockback.x, 0, knockback.z) * (1.0 - resiste)
	# O RangeAttack do mod também ERGUE o alvo (vertical do empurrão): sem isto o golpe de fruta só arrastava o inimigo.
	if knockback.y > 0.5 and not _flutuar:
		velocity.y = maxf(velocity.y, minf(knockback.y, 8.0) * (1.0 - resiste))
	# Golpe SEM empurrão próprio (soco comum, `hurt` de outro corpo): o Minecraft empurra 0,4 bloco/tick para longe de quem
	# bateu, uma vez a cada 0,5 s (a janela de invulnerabilidade só limita o EMPURRÃO; o dano entra como sempre).
	if Vector2(knockback.x, knockback.z).length() < 0.1 and from_pos != Vector3.ZERO and resiste < 1.0:
		if bool(_kb_mc.filtrar(amount).get("empurra", false)):
			var salto := _kb_mc.empurrar(global_position, from_pos, Vector3.ZERO, GRAVIDADE, is_on_floor())
			_kb_mc.atenuar(1.0 - resiste)
			if salto > 0.0:
				velocity.y = salto * (1.0 - resiste)
	_chamar_a_faccao(quem)
	ultimo_agressor = quem
	if cerebro != null:
		cerebro.foi_atacado(ultimo_agressor)
	if health <= 0.0:
		FxUtil.flash_dano(_modelo)
		_morrer()
	else:
		if _golpe_de_lamina(quem):
			interromper()
		# Aliado invocado do jogador pisca e sente, mas não trava.
		ReacaoDeGolpe.ao_ferir(self, null if esta_caido() else _modelo, from_pos, knockback, _hitstun,
			not is_in_group("invocados_do_jogador"))


## Paralisado enquanto recebe o dano (`ReacaoDeGolpe`): corta o golpe em preparo e não começa outro; o empurrão continua valendo.
func ao_paralisar(_segundos: float) -> void:
	_quer_andar = Vector3.ZERO
	_mov_skill_quadro = -100
	_esquiva_ate_ms = 0
	if ReacaoDeGolpe.e_chefe(self):
		return                      # o chefe só pausa (ver `CerebroMinePiece`); o golpe anunciado não é cancelado
	if cerebro != null:
		cerebro.interromper()
	if ia_do_mod != null:
		ia_do_mod.interromper_golpe()


## Corpo do inimigo inclinado agora pela reação (teste): ângulo em rad.
func angulo_da_reacao() -> float:
	return ReacaoDeGolpe.angulo(self)


## Quem bateu, para o revide. O `CombatResolver` marca o alvo durante o `take_damage`
## (`socorro.marcar`: "dano_do_jogador"; corpo a corpo: o id do autor). Sem marca, quem
## estava mais perto do ponto do golpe.
func _quem_bateu(from_pos: Vector3) -> Node3D:
	if has_meta("autor_do_dano"):
		var autor := instance_from_id(int(get_meta("autor_do_dano"))) as Node3D
		if autor != null and autor != self:
			return autor
	if has_meta("dano_do_jogador") and bool(get_meta("dano_do_jogador")):
		var j := get_tree().get_first_node_in_group("player") as Node3D
		if j != null:
			return j
	if has_meta(CombatResolver.META_CORPO_A_CORPO):
		var autor := instance_from_id(int(get_meta(CombatResolver.META_CORPO_A_CORPO))) as Node3D
		if autor != null and autor != self:
			return autor
	var melhor: Node3D = null
	var menor := 6.0
	for n in AlvosDeGolpe.todos(get_tree()):
		if n == self or not (n is Node3D) or not is_instance_valid(n):
			continue
		var dist := (n as Node3D).global_position.distance_to(from_pos)
		if dist < menor:
			menor = dist
			melhor = n
	return melhor


func _morrer() -> void:
	if ia_do_mod != null:
		ia_do_mod.ao_morrer(ultimo_agressor)
	_morto = true
	_quer_andar = Vector3.ZERO
	velocity = Vector3.ZERO
	if cerebro != null:
		cerebro.cancelar()            # a skill em curso morre com o corpo
	_mov_skill_quadro = -100
	_flutuar = false
	_camada = collision_layer
	collision_layer = 0
	_ligar_hurtbox(false)
	remove_from_group("enemy")
	remove_from_group("npc")
	remove_from_group(AlvosDeGolpe.GRUPO)
	remove_from_group(BarrasDeChefes.GRUPO)
	if _anim != null:
		var morte := _achar_clipe("death")
		if not morte.is_empty():
			_anim.play(morte, 0.1)
	if _vida != null:
		_vida.morrer(_anim != null and not _achar_clipe("death").is_empty(), SUMIR_EM,
			ultimo_agressor.global_position if is_instance_valid(ultimo_agressor) and ultimo_agressor.is_inside_tree() else Vector3.ZERO)
	derrotado.emit(self)
	_entrar_no_recrutador()
	get_tree().create_timer(SUMIR_EM).timeout.connect(_sumir)
	if not renasce:
		get_tree().create_timer(SUMIR_EM + 0.1).timeout.connect(queue_free)
		return
	var espera := tempo_de_renascer_chefe if bool(ficha.get("chefe", false)) else tempo_de_renascer
	get_tree().create_timer(espera).timeout.connect(_renascer)


## Derrotado = recrutável depois (a briga entre NPCs não mata, então toda morte é do jogador ou dos dele). Invocados não contam.
func _entrar_no_recrutador() -> void:
	if has_meta("dono_no") or is_in_group("invocados_do_jogador") or str(ficha.get("faccao", "")) == "aliado" or not is_inside_tree():
		return
	var cena := get_tree().current_scene
	var prog: Variant = cena.get("progressao") if cena != null else null
	if prog is ProgressaoDoPersonagem:
		preload("res://src/historia/npcs/loja_do_recrutador.gd").registrar_derrotado(prog, nome_de_exibicao(), modelo_visual_id)


func _sumir() -> void:
	if _morto:
		visible = false


func _ligar_hurtbox(sim: bool) -> void:
	var hb := get_node_or_null(HurtboxDeCombate.NOME) as StaticBody3D
	if hb != null:
		hb.collision_layer = HurtboxDeCombate.CAMADA if sim else 0


func _renascer() -> void:
	if not is_instance_valid(self) or not is_inside_tree():
		return
	_morto = false
	health = max_health
	golpes_restantes = GOLPES_DO_CAPANGA
	_caido_ate_ms = 0
	_levantar()
	global_position = ponto_de_origem
	rotation.y = yaw_de_origem
	velocity = Vector3.ZERO
	_empurrao = Vector3.ZERO
	visible = true
	collision_layer = _camada
	_ligar_hurtbox(true)
	add_to_group("npc" if str(ficha.get("faccao", "")) == "aliado" else "enemy")
	add_to_group(AlvosDeGolpe.GRUPO)
	if bool(ficha.get("chefe", false)) or bool(ficha.get("mini_chefe", false)):
		add_to_group(BarrasDeChefes.GRUPO)         # o capitão tem a barra no topo e, por isso, não é capturável
	_clipe_atual = ""
	_tocar_base("idle")
	if _vida != null:
		_vida.reviver()
	if cerebro != null:
		cerebro.reiniciar()
