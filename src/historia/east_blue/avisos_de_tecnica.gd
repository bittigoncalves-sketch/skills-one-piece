class_name AvisosDeTecnica
extends Node
# ============================================================================
#  AVISO VERMELHO DAS TÉCNICAS DOS INIMIGOS FORTES (05/12/2026). Pedido do dono: "adição aos inimigos mais fortes (por exemplo Cabaji e Zoro) a
#  marcação de onde eles irão realizar os ataques como se estes fossem bosses, basicamente uma área vermelha de onde o ataque que estes estão
#  carregando será executado."
#
#  As técnicas são as do MOD (IA do mod, fiéis — ver a memória "inimigos-habilidades-do-mod-fieis"); este módulo só OBSERVA e DESENHA:
#   • `ao_mudar_skill` ← `IaDoMod.um_tick`: o `skill` do inimigo mudou no tick = um golpe começou (por qualquer caminho do mod);
#   • `ao_golpe`    ← invólucro de `RangeAttackProcedure`: o cubo de dano do mod (centro x,y,z e lado `Range`, em blocos) — também o de projéteis,
#                     atribuído ao dono.
#  ONDE O GOLPE CAI vem de MEDIÇÃO, não de palpite: `tools/dev_tests/medir_avisos_de_tecnica.gd` faz cada personagem forte usar as técnicas contra um
#  boneco a 4, 10 e 16 m, junta os cubos de dano no referencial do atacante (frente = o alvo) e grava em `ARQUIVO` a forma (faixa à frente ou disco)
#  e quando sai o 1º dano. Técnica sem medição não ganha aviso (não se inventa área). O desenho é o `AvisoVermelho` do Gorila-rei: enche até o
#  golpe e acende no 1º contato.
#  Forte = personagem do mod com vida ≥ `VIDA_DE_FORTE` ou chefe (Cabaji 120, Zoro 200; marinheiro/pirata comuns 20 ficam sem aviso).
#  Só aparece quando o alvo da técnica é um JOGADOR (é leitura para quem joga).
#  LIMITE: só no processo que roda a IA (anfitrião / jogo solo); o convidado do co-op não vê (como os avisos do Gorila-rei).
# ============================================================================
const ARQUIVO := "res://mapas/east_blue/avisos_de_tecnica.json"
const AvisoVermelho := preload("res://src/historia/bosses/gorila_rei/aviso_vermelho.gd")
const B := MundoMinePiece.METROS_POR_BLOCO
const VIDA_DE_FORTE := 100.0
const META := "aviso_de_tecnica"
## TEMPO DE AVISO POR TABELA (decisão do dono, 12/12/2026: TODO golpe de TODO inimigo tem área vermelha; "varia de acordo com o tempo para carregar o ataque
## originalmente: se demorava 0,2 s o aviso é de 0,1 s, se demorava 2 s é de 1 s, até 1,5 s; estabeleça uma tabela de acordo com o tempo e o dano").
## aviso = clamp(carga × 0,5 × fator_do_dano, AVISO_PISO, AVISO_TETO). O aviso ocupa os ÚLTIMOS `aviso` s da carga (o golpe não muda de ritmo); só um
## golpe com carga menor que o piso (jabs de 0,05 s) é PAUSADO pela diferença. Tabela e exemplos em docs/AVISOS_DE_TECNICA.md.
const AVISO_PISO := 0.1
const AVISO_TETO := 1.5
const FRACAO_DA_CARGA := 0.5
## Dano do mod (`Damage` do persistente) → fator: leve < 8, médio < 24, pesado < 40, brutal ≥ 40 (24 e 40 são os limiares que o próprio mod usa).
const FATORES_DE_DANO := [[8.0, 0.8], [24.0, 1.0], [40.0, 1.2], [INF, 1.4]]
const DANO_PADRAO := 10.0          # técnica medida antes do dano ser registrado: fator médio
## O aviso some sozinho se o 1º golpe não vier até `primeiro + FOLGA` (técnica interrompida, alvo fugiu).
const FOLGA := 1.2
## O ponto de origem acompanha o atacante enquanto ele carrega; se ele andar mais que isto (investida), a área trava onde estava.
const TRAVA_AO_ANDAR := 0.6

## Medição (ferramenta): junta {"personagem:skill": {"cubos": [[x, z, meia]], "primeiro": [s, ...]}} em vez de desenhar. A chave leva o personagem
## porque o mesmo número de técnica cai em procedures diferentes conforme a classe (o despacho é por tipo de personagem).
static var gravando := false
static var amostras := {}
static var amostras_dano: Array = []                # medição: [chave, Damage do mod no 1º impacto]
static var iniciadas := {}                         # medição: quantas vezes cada técnica começou (com ou sem dano por área)
## Medição: só conta o GOLPE CARREGADO — os cubos até `JANELA_DO_IMPACTO` depois do 1º dano. Técnica longa (o Kuro corre vários segundos) dava
## um disco de 78 m juntando tudo; o aviso é do primeiro impacto.
const JANELA_DO_IMPACTO := 1.0
static var _tabela: Variant = null


## A tabela medida: {"<personagem>:<skill>": {"forma": "faixa"|"disco", ...}}.
static func tabela() -> Dictionary:
	if _tabela == null:
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO)) if FileAccess.file_exists(ARQUIVO) else null
		_tabela = d.get("tecnicas", {}) if d is Dictionary else {}
	return _tabela


static func forte(no: Node) -> bool:
	if not (no is PersonagemMinePiece) or no.is_in_group("player"):
		return false
	var f: Dictionary = (no as PersonagemMinePiece).ficha
	return bool(f.get("chefe", false)) or float(f.get("vida", 0.0)) >= VIDA_DE_FORTE


## Todo inimigo do Mine Piece (não jogador) tem aviso; quem tem o aviso só aparece quando o alvo da técnica é um jogador.
static func com_aviso(no: Node) -> bool:
	return no is PersonagemMinePiece and not no.is_in_group("player")


static func fator_de_dano(dano: float) -> float:
	for par in FATORES_DE_DANO:
		if dano < float(par[0]):
			return float(par[1])
	return 1.0


## Segundos de aviso para um golpe que carrega `carga` s e causa `dano` (ver a tabela no topo).
static func segundos_de_aviso(carga: float, dano: float) -> float:
	return clampf(carga * FRACAO_DA_CARGA * fator_de_dano(dano), AVISO_PISO, AVISO_TETO)


## Disco vermelho avulso (o melee vanilla do cérebro usa; o gerente é o dono do nó).
static func aviso_de_disco(arvore: SceneTree, centro: Vector3, raio: float, duracao := 0.0) -> Node:
	var aviso: MeshInstance3D = AvisoVermelho.new()
	aviso.name = "AvisoDeMelee"
	_gerente(arvore).add_child(aviso)
	aviso.call("disco", centro, maxf(raio, 1.0))
	if duracao > 0.0:
		EspelhoDeEntidades.difundir_aviso(arvore, EspelhoDeEntidades.FORMA_DISCO, centro, centro, maxf(raio, 1.0), duracao, 0.0)
	return aviso


static func apagar_depois(no: Node, segundos: float) -> void:
	if segundos <= 0.0:
		no.queue_free()
	else:
		no.get_tree().create_timer(segundos).timeout.connect(no.queue_free)


static func _horizontal(v: Vector3) -> Vector3:
	v.y = 0.0
	return v.normalized() if v.length() > 0.001 else Vector3.ZERO


## O alvo do atacante e a frente (horizontal) até ele; sem alvo, a frente do corpo.
static func _alvo_e_frente(ent: McEntidade) -> Array:
	var alvo: McEntidade = ent.getTarget() if ent.has_method("getTarget") else null
	var frente := Vector3.ZERO
	if alvo != null and alvo.valida():
		frente = _horizontal(alvo.no.global_position - ent.no.global_position)
	if frente == Vector3.ZERO:
		frente = _horizontal(-ent.no.global_basis.z)
	return [alvo, frente if frente != Vector3.ZERO else Vector3.FORWARD]


# ------------------------------------------------------------------ ganchos (chamados pelos invólucros das procedures)
## Chamado por `IaDoMod.um_tick` com o `skill` de antes e de depois do tick. Mudou para ≠ 0 = um golpe COMEÇOU, venha de onde vier: StartTechnique
## (130 IAs), `CalculateAttackProcedure` chamado direto (o Buggy, 32 IAs), `putDouble("skill")` direto (40 IAs) ou o golpe comum que o
## CalculateAttack escolhe (650–660, os jabs 100/101). Observar o valor pega todos os caminhos sem embrulhar cada procedure.
static func ao_mudar_skill(ent: McEntidade, antes: float, agora: float) -> void:
	if agora == 0.0 or agora == antes or ent == null or not ent.valida() or not com_aviso(ent.no):
		return
	var e := ent
	var r := _registro(e, agora)
	e.no.set_meta(META, r)
	if gravando:
		iniciadas[r["chave"]] = int(iniciadas.get(r["chave"], 0)) + 1
		return
	var dados: Dictionary = tabela().get(r["chave"], {})
	var alvo: McEntidade = _alvo_e_frente(e)[0]
	if dados.is_empty() or alvo == null or not alvo.no.is_in_group("player"):
		return                                         # sem medição ou alvo que não é jogador: sem aviso
	var g := _gerente(e.no.get_tree())
	var carga := float(dados.get("primeiro", 0.0))
	var aviso := segundos_de_aviso(carga, float(dados.get("dano", DANO_PADRAO)))
	var mostrar := dados.duplicate()
	mostrar["aviso"] = aviso
	# NÃO se pausa a técnica (a pausa quebrava o ritmo do mod: o jab 101 levava 1,5 s depois de retomar). O aviso ocupa os últimos `aviso` s da carga e, se a carga
	# é menor que o aviso (jabs de 0,05 s), o DANO é que espera (`adia_golpe`): o aviso começa na hora e o golpe sai quando ele termina.
	mostrar["primeiro"] = maxf(carga, aviso)
	g.mostrar(e.no, r, mostrar)


static func _registro(e: McEntidade, skill: float) -> Dictionary:
	var af := _alvo_e_frente(e)
	var chave := "%s:%d" % [str((e.no as PersonagemMinePiece).ficha.get("id", "")), int(skill)]
	return {"skill": str(int(skill)), "chave": chave, "t0": Time.get_ticks_msec(), "tc0": e.tickCount, "origem": e.no.global_position,
		"frente": af[1], "partida": e.no.global_position, "travado": false, "aviso": null, "golpeou": false}


## GOLPE REPETIDO DA MESMA TÉCNICA (12/12/2026): os jabs 100/101 do mod batem 2–3 vezes seguidas com o `skill` parado em 100 — a detecção por mudança de `skill` só
## vê o 1º. Cada golpe depois de uma pausa de pelo menos `GAP_NOVO_GOLPE` s no dano (e que o aviso original não cobriu) ganha o PRÓPRIO disco vermelho: o
## `RangeAttack` é SEGURADO pelo tempo da tabela e só então executado (`original`). Rajada contínua (cubos de 0,05 s em 0,05 s) passa direto, é do mesmo golpe.
## Devolve true se segurou (o invólucro não executa a procedure agora).
const GAP_NOVO_GOLPE := 0.12
## Folga em volta da área anunciada para o cubo de dano ainda contar como "dentro" (m), além da meia-aresta do cubo.
const FOLGA_DA_AREA := 1.0
const LONGE_Z := 3.0
const LONGE_MIN := 8
const LONGE_FRACAO := 0.03
## Auditoria (testes): cada golpe que ACERTA de um inimigo com aviso grava [chave, segundos do aviso visível antes do golpe (−1 = sem aviso), segundos previstos pela tabela].
static var auditar := false
static var auditoria: Array = []


static func _auditar(chave: String, visivel_s: float, previsto: float) -> void:
	if auditar:
		auditoria.append([chave, visivel_s, previsto])
static func adia_golpe(ent: Variant, x: float, y: float, z: float, original: Callable) -> bool:
	if gravando or not (ent is McEntidade) or not (ent as McEntidade).valida():
		return false
	var golpe := ent as McEntidade
	var projetil := not com_aviso(golpe.no)
	var e := _dono_do_golpe(golpe) if projetil else golpe          # projétil: a retenção e o registro são do DONO
	if e == null or not com_aviso(e.no) or not e.no.has_meta(META):
		return false
	var r: Dictionary = e.no.get_meta(META)
	if str(int(e.getPersistentData().getDouble("skill"))) != r["skill"]:
		return false
	var agora := Time.get_ticks_msec()
	# Outro cubo do MESMO golpe chegando com uma retenção em curso (várias chamadas no mesmo tick): sai junto, no mesmo horário. Nunca passa na frente do aviso.
	if bool(r.get("pendente", false)):
		var falta := (int(r.get("pend_ate", agora)) - agora) / 1000.0
		if falta <= 0.0:
			return false
		e.no.get_tree().create_timer(falta).timeout.connect(_executar_simples.bind(e, r, original, x, y, z))
		return true
	var meia := maxf(float(golpe.getPersistentData().getDouble("Range")) * B * 0.5, 0.5)
	# DANO SÓ DENTRO DO VERMELHO (12/12/2026): o cubo de dano que cai FORA da área anunciada (técnica de projétil que a medição não cobriu, golpe que andou) não sai: ganha o
	# PRÓPRIO disco no lugar onde cairia e só então executa. Assim todo dano de inimigo que mira jogador acontece sobre uma área já mostrada.
	var fora := _fora_da_area(r, Vector3(x, y, z) * B, meia)
	if projetil:                                       # cubo de projétil (a bola de fogo do Cabaji): só a regra da área — fora do vermelho ganha o próprio disco
		return _segurar_disco(e, r, x, y, z, original, meia) if fora else false
	if not bool(r["golpeou"]):
		# 1º golpe da técnica: o aviso dela já cobre — a não ser que a carga desta vez seja mais CURTA que a medida (a 651 varia de 0,4 a 1,6 s):
		# então o dano espera o horário que o aviso anunciou (t0 + carga mediana). Nunca dano antes do aviso completo.
		var dd: Dictionary = r.get("dados", {})
		var devido := int(r["t0"]) + int(float(dd.get("primeiro", 0.0)) * 1000.0)
		var prev := float(dd.get("aviso", 0.0))
		if r.get("aviso") == null or agora >= devido - 20:
			if auditar:
				_auditar(r["chave"], -1.0 if r.get("aviso") == null else (agora - (devido - int(prev * 1000.0))) / 1000.0, prev)
			return _segurar_disco(e, r, x, y, z, original, meia) if fora else false
		r["pendente"] = true
		r["pend_ate"] = devido
		r["aud"] = [r["chave"], prev, devido - int(prev * 1000.0)]
		e.no.get_tree().create_timer((devido - agora) / 1000.0).timeout.connect(_executar_adiado.bind(e, r, null, original, x, y, z))
		return true
	if (agora - int(r.get("t_ultimo", agora))) < int(GAP_NOVO_GOLPE * 1000.0):
		return _segurar_disco(e, r, x, y, z, original, meia) if fora else false      # rajada contínua do mesmo golpe, a não ser que saia da área
	return _segurar_disco(e, r, x, y, z, original, meia)


## O cubo (centro `cubo`, meia-aresta `meia`) está fora da área anunciada (+ folga)? Sem área registrada não há como julgar: dentro.
static func _fora_da_area(r: Dictionary, cubo: Vector3, meia: float) -> bool:
	var a: Variant = r.get("area")
	if not (a is Dictionary):
		return false
	var folga := meia + FOLGA_DA_AREA
	if int(a["forma"]) == AvisoVermelho.Forma.FAIXA:
		return not AvisoVermelho.dentro_faixa(cubo, a["a"], a["b"], float(a["m"]) + 2.0 * folga)
	return not AvisoVermelho.dentro_disco(cubo, a["a"], float(a["m"]) + folga)


## Segura o `RangeAttack` por `aviso` s com um disco vermelho no próprio cubo de dano. Devolve false se o alvo não é jogador (sem aviso, sem retenção).
static func _segurar_disco(e: McEntidade, r: Dictionary, x: float, y: float, z: float, original: Callable, meia_cubo: float) -> bool:
	var alvo: McEntidade = _alvo_e_frente(e)[0]
	if alvo == null or not alvo.no.is_in_group("player"):
		return false
	var dados: Dictionary = tabela().get(r["chave"], {})
	var aviso := segundos_de_aviso(float(dados.get("primeiro", 0.0)), float(dados.get("dano", DANO_PADRAO)))
	var disco := aviso_de_disco(e.no.get_tree(), Vector3(x, y, z) * B, maxf(meia_cubo, 1.0), aviso)
	(disco as Node).call("preencher", 0.0)
	r["pendente"] = true
	var inicio := Time.get_ticks_msec()
	r["pend_ate"] = inicio + int(aviso * 1000.0)
	var g := _gerente(e.no.get_tree())
	g.get_tree().create_timer(aviso).timeout.connect(_executar_adiado.bind(e, r, disco, original, x, y, z))
	r["aud"] = [r["chave"], aviso, inicio]
	g.preenchendo.append([disco, inicio, aviso])
	return true


## REDE DE SEGURANÇA no funil de dano (`McEntidade.hurt`, 12/12/2026): dano de inimigo do Mine Piece (ou de projétil/explosão dele) a um JOGADOR que não veio de um `RangeAttack` (esses já
## passam por `adia_golpe`) — raio, flecha, explosão, procedures com `hurt` direto — só acontece sobre uma área já mostrada: se o jogador não está na área da técnica nem num disco segurado, o
## dano ESPERA o tempo da tabela com um disco vermelho sobre ele. Devolve true se segurou. Dano sem atacante (fogo, queda) e a pancada do jogador passam direto.
static var _em_range := 0
static var _liberando := false


## O `RangeAttack` (invólucro) roda a original por aqui: os `hurt` de dentro dele já foram julgados pela área do cubo e não passam de novo pela rede de segurança.
static func executar_range(original: Callable) -> void:
	_em_range += 1
	original.call()
	_em_range -= 1


static func retem_dano(alvo: McEntidade, fonte: Variant, dano: float) -> bool:
	if gravando or _liberando or _em_range > 0 or not (fonte is McFonteDeDano) or alvo == null or not alvo.valida() or not alvo.no.is_in_group("player"):
		return false
	var autor: McEntidade = (fonte as McFonteDeDano).atacante
	if autor == null or not autor.valida() or autor.no.is_in_group("player"):
		return false
	var dono := _dono_do_golpe(autor)
	if dono == null or not com_aviso(dono.no):
		return false
	var r: Dictionary = dono.no.get_meta(META)
	var agora := Time.get_ticks_msec()
	var pos := alvo.no.global_position
	var area: Variant = r.get("area")
	var dentro := false
	if area is Dictionary and agora - int(r["t0"]) < 8000:           # área de um golpe recente
		dentro = not _fora_da_area(r, pos, 0.0)
	if not dentro:
		for av in _gerente(alvo.no.get_tree()).get_children():       # ou um disco segurado/ativo que cubra o jogador
			if av is MeshInstance3D and (av as MeshInstance3D).visible and AvisoVermelho.dentro_disco(pos, (av as MeshInstance3D).centro, (av as MeshInstance3D).raio + 1.0) \
					and (av as MeshInstance3D).forma != AvisoVermelho.Forma.FAIXA:
				dentro = true
				break
	if dentro:
		return false
	var liberar := func() -> void:
		if alvo.valida():
			_liberando = true
			alvo.hurt(fonte, dano)
			_liberando = false
	var falta := (int(r.get("pend_direto_ate", 0)) - agora) / 1000.0
	if falta > 0.0:                                                 # já há um disco segurando outro dano deste inimigo: sai junto
		alvo.no.get_tree().create_timer(falta).timeout.connect(liberar)
		return true
	var dados: Dictionary = tabela().get(r["chave"], {})
	var aviso := segundos_de_aviso(float(dados.get("primeiro", 0.0)), float(dados.get("dano", DANO_PADRAO)))
	var disco := aviso_de_disco(alvo.no.get_tree(), Vector3(pos.x, pos.y, pos.z), 1.5, aviso)
	(disco as Node).call("preencher", 0.0)
	var inicio := agora
	r["pend_direto_ate"] = inicio + int(aviso * 1000.0)
	var g := _gerente(alvo.no.get_tree())
	g.preenchendo.append([disco, inicio, aviso])
	alvo.no.get_tree().create_timer(aviso).timeout.connect(func() -> void:
		if is_instance_valid(disco):
			disco.call("estourar")
			apagar_depois(disco, 0.3)
		liberar.call())
	return true


## Cubo do mesmo golpe que chegou durante a retenção: executa no mesmo horário (o aviso já está na tela).
static func _executar_simples(e: McEntidade, r: Dictionary, original: Callable, x: float, y: float, z: float) -> void:
	if e.valida() and (e.no as PersonagemMinePiece).vivo():
		ao_golpe(e, x, y, z)
		original.call()


## Passou o aviso do golpe repetido: executa o `RangeAttack` segurado (se o atacante ainda vive) e acende/apaga o disco.
static func _executar_adiado(e: McEntidade, r: Dictionary, disco: Node, original: Callable, x: float, y: float, z: float) -> void:
	r["pendente"] = false
	r["t_ultimo"] = Time.get_ticks_msec()
	if is_instance_valid(disco):
		disco.call("estourar")
		apagar_depois(disco, 0.3)
	if r.has("aud"):
		var a: Array = r["aud"]
		_auditar(a[0], (Time.get_ticks_msec() - int(a[2])) / 1000.0, float(a[1]))
		r.erase("aud")
	if e.valida() and (e.no as PersonagemMinePiece).vivo():
		ao_golpe(e, x, y, z)                          # marca o golpe como feito (acende o aviso da técnica) e então o dano
		original.call()


## Quem é o dono do golpe: o próprio inimigo (tem o registro) ou o dono do projétil/entidade de golpe (OWNER_UUID do mod). null = sem dono com aviso.
static func _dono_do_golpe(e: McEntidade) -> McEntidade:
	var dono := e
	if not e.no.has_meta(META):
		dono = e.getOwner()
		if dono == null:                              # o mod grava o dono do projétil em OWNER_UUID (SetRangedAmmo), como o RangeAttack lê
			var uuid := str(e.getPersistentData().getString("OWNER_UUID"))
			if not uuid.is_empty():
				var achado: Variant = Mc.proc(&"GetEntityByUUIDProcedure").execute(e.level(), uuid)
				dono = achado as McEntidade if achado is McEntidade else null
		if dono == null or not dono.valida() or not dono.no.has_meta(META):
			return null
	return dono


static func ao_golpe(ent: Variant, x: float, y: float, z: float) -> void:
	if not (ent is McEntidade) or not (ent as McEntidade).valida():
		return
	var e := ent as McEntidade
	var dono := _dono_do_golpe(e)
	if dono == null:
		return
	var r: Dictionary = dono.no.get_meta(META)
	r["t_ultimo"] = Time.get_ticks_msec()
	if str(int(dono.getPersistentData().getDouble("skill"))) != r["skill"]:
		return                                        # a técnica já acabou: golpe comum (soco/espada) não é dela
	if e != dono and e.tickCount > dono.tickCount - int(r["tc0"]) + 1:
		return                                        # projétil de um golpe ANTERIOR (nasceu antes deste começar): não é deste golpe
	if gravando:
		if not bool(r["golpeou"]):
			r["tc_impacto"] = dono.tickCount
			amostras_dano.append([r["chave"], float(dono.getPersistentData().getDouble("Damage"))])
		if (dono.tickCount - int(r.get("tc_impacto", dono.tickCount))) * MundoMinePiece.TICK > JANELA_DO_IMPACTO:
			return
		var s: Dictionary = amostras.get(r["chave"], {"cubos": [], "primeiro": []})
		var d := Vector3(x, y, z) * B - (r["partida"] as Vector3)
		var frente: Vector3 = r["frente"]
		var direita := Vector3(-frente.z, 0.0, frente.x)
		var meia := float(e.getPersistentData().getDouble("Range")) * B * 0.5
		s["cubos"].append([d.dot(direita), d.dot(frente), meia])
		if not bool(r["golpeou"]):
			s["primeiro"].append((dono.tickCount - int(r["tc0"])) * MundoMinePiece.TICK)       # em ticks do mod (a ferramenta roda mais rápido que o relógio)
		amostras[r["chave"]] = s
	if not bool(r["golpeou"]):
		r["golpeou"] = true
		var aviso: Variant = r.get("aviso")
		if aviso != null and is_instance_valid(aviso):
			(aviso as Node).call("estourar")


## Junta as amostras gravadas em formas desenháveis (a ferramenta chama). Cubos no referencial do atacante: x = lado (direita +), z = frente.
static func resumir(cubos: Array, primeiros: Array, danos: Array = []) -> Dictionary:
	# Percentis 10/90 das bordas, não mín/máx: um cubo perdido (o atacante teleportou, o projétil quicou) não pode inflar a área.
	var xs0: Array[float] = []
	var xs1: Array[float] = []
	var zs0: Array[float] = []
	var zs1: Array[float] = []
	for c in cubos:
		xs0.append(float(c[0]) - float(c[2]))
		xs1.append(float(c[0]) + float(c[2]))
		zs0.append(float(c[1]) - float(c[2]))
		zs1.append(float(c[1]) + float(c[2]))
	var x0 := _percentil(xs0, 0.1)
	var x1 := _percentil(xs1, 0.9)
	var z0 := _percentil(zs0, 0.1)
	var z1 := _percentil(zs1, 0.9)
	var primeiro := 0.0
	if not primeiros.is_empty():
		var p := primeiros.duplicate()
		p.sort()
		primeiro = float(p[p.size() / 2])            # mediana: a carga típica
	var largura := x1 - x0
	var comprimento := z1 - z0
	var dano := 0.0
	if not danos.is_empty():
		var dd := danos.duplicate()
		dd.sort()
		dano = float(dd[dd.size() / 2])             # mediana do `Damage` do mod no 1º impacto
	var saida := {"primeiro": snappedf(primeiro, 0.01), "dano": snappedf(dano, 0.1), "amostras": cubos.size(), "usos": primeiros.size(),
		"cargas": [snappedf(_percentil(_f(primeiros), 0.0), 0.01), snappedf(_percentil(_f(primeiros), 0.5), 0.01), snappedf(_percentil(_f(primeiros), 1.0), 0.01)]}
	# GRUPO DISTANTE (12/12/2026): técnica de projétil (Fresh Fire do Cabaji) tem a maioria dos cubos junto do atacante (a carga) e ~8 % espalhados por 2–9 m (o voo e o
	# impacto). Os percentis 10/90 jogavam esses fora e o golpe acertava a 6 m do disco. Com ≥ `LONGE_MIN` cubos e ≥ `LONGE_FRACAO` deles além de `LONGE_Z` m, a área é uma
	# FAIXA do atacante até o fim do grupo distante (percentil 90 do grupo, não do total: um cubo perdido ainda não infla).
	var longe: Array[float] = []
	var longe_x: Array[float] = []
	var longe_meia := 0.0
	for c in cubos:
		if float(c[1]) > LONGE_Z:
			longe.append(float(c[1]) + float(c[2]))
			longe_x.append(float(c[0]))
			longe_meia = maxf(longe_meia, float(c[2]))
	if longe.size() >= LONGE_MIN and float(longe.size()) / maxf(cubos.size(), 1) >= LONGE_FRACAO:
		var ate := _percentil(longe, 0.9)
		var lado := _percentil(longe_x, 0.5)
		saida.merge({"forma": "faixa", "lado": snappedf(lado, 0.01), "de": snappedf(maxf(z0, -1.0), 0.01), "ate": snappedf(ate, 0.01),
			"largura": snappedf(maxf(largura, longe_meia * 2.0), 0.01), "projetil": true})
		return saida
	if comprimento >= 1.5 * largura and z1 > 2.0:
		saida.merge({"forma": "faixa", "lado": snappedf((x0 + x1) * 0.5, 0.01), "de": snappedf(maxf(z0, -1.0), 0.01), "ate": snappedf(z1, 0.01),
			"largura": snappedf(largura, 0.01)})
	else:
		saida.merge({"forma": "disco", "lado": snappedf((x0 + x1) * 0.5, 0.01), "frente": snappedf((z0 + z1) * 0.5, 0.01),
			"raio": snappedf(maxf(largura, comprimento) * 0.5, 0.01)})
	return saida


static func _f(v: Array) -> Array[float]:
	var saida: Array[float] = []
	for x in v:
		saida.append(float(x))
	return saida


static func _percentil(v: Array[float], p: float) -> float:
	if v.is_empty():
		return 0.0
	var o := v.duplicate()
	o.sort()
	return o[clampi(int(round(p * (o.size() - 1))), 0, o.size() - 1)]


# ------------------------------------------------------------------ o gerente (um por árvore): desenha e acompanha os avisos ativos
var _ativos: Array = []                           # (sem tipo: um Array[Node3D] não deixa tirar um nó já liberado)
var preenchendo: Array = []                      # discos dos golpes repetidos: [nó, início_ms, segundos]


static func _gerente(arvore: SceneTree) -> AvisosDeTecnica:
	var g := arvore.root.get_node_or_null("AvisosDeTecnica") as AvisosDeTecnica
	if g == null:
		g = AvisosDeTecnica.new()
		g.name = "AvisosDeTecnica"
		arvore.root.add_child(g)
	return g


func mostrar(no: Node3D, registro: Dictionary, dados: Dictionary) -> void:
	var antigo: Variant = registro.get("aviso")
	if antigo != null and is_instance_valid(antigo):
		(antigo as Node).queue_free()
	var aviso: MeshInstance3D = AvisoVermelho.new()
	aviso.name = "AvisoDeTecnica"
	add_child(aviso)
	registro["aviso"] = aviso
	registro["dados"] = dados
	_desenhar(no, registro)
	_difundir(no, registro, dados)
	if not _ativos.has(no):
		_ativos.append(no)


## Origem e frente seguem o atacante enquanto ele carrega (o mod o vira para o alvo a cada tick); andou (investida), trava.
func _desenhar(no: Node3D, r: Dictionary) -> void:
	var aviso: MeshInstance3D = r["aviso"]
	var d: Dictionary = r["dados"]
	if not bool(r["travado"]):
		if no.global_position.distance_to(r["partida"]) > TRAVA_AO_ANDAR:
			r["travado"] = true
		else:
			r["origem"] = no.global_position
			var ent := McEntidade.de(no)
			r["frente"] = _alvo_e_frente(ent)[1]
	var o: Vector3 = r["origem"]
	var f: Vector3 = r["frente"]
	var direita := Vector3(-f.z, 0.0, f.x)
	var chao := _chao(no, o)
	if str(d.get("forma", "")) == "faixa":
		var base := o + direita * float(d["lado"])
		var a := base + f * float(d["de"])
		var b := base + f * float(d["ate"])
		a.y = chao
		b.y = chao
		aviso.call("faixa", a, b, maxf(float(d["largura"]), 1.0))
		r["area"] = {"forma": AvisoVermelho.Forma.FAIXA, "a": a, "b": b, "m": maxf(float(d["largura"]), 1.0)}
	else:
		var c := o + direita * float(d["lado"]) + f * float(d["frente"])
		c.y = chao
		aviso.call("disco", c, maxf(float(d["raio"]), 1.0))
		r["area"] = {"forma": AvisoVermelho.Forma.DISCO, "a": c, "b": c, "m": maxf(float(d["raio"]), 1.0)}
	var primeiro := maxf(float(d.get("primeiro", 0.5)), 0.05)
	var duracao := minf(float(d.get("aviso", primeiro)), primeiro)
	var passou := (Time.get_ticks_msec() - int(r["t0"])) / 1000.0
	var inicio := primeiro - duracao                   # o aviso só aparece nos últimos `aviso` s da carga
	aviso.visible = passou >= inicio
	aviso.call("preencher", clampf((passou - inicio) / maxf(duracao, 0.05), 0.0, 1.0))


## Manda o aviso aos convidados do co-op (só o host chama): a geometria que acabou de ser desenhada, com o atraso até ele aparecer e a duração do enchimento.
func _difundir(no: Node3D, r: Dictionary, d: Dictionary) -> void:
	var av: MeshInstance3D = r["aviso"]
	var primeiro := maxf(float(d.get("primeiro", 0.5)), 0.05)
	var duracao := minf(float(d.get("aviso", primeiro)), primeiro)
	var faixa: bool = int(av.get("forma")) == AvisoVermelho.Forma.FAIXA
	EspelhoDeEntidades.difundir_aviso(get_tree(), EspelhoDeEntidades.FORMA_FAIXA if faixa else EspelhoDeEntidades.FORMA_DISCO,
		av.get("inicio") if faixa else av.get("centro"), av.get("fim") if faixa else av.get("centro"),
		av.get("largura") if faixa else av.get("raio"), duracao, primeiro - duracao)


func _chao(no: Node3D, p: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.0, p + Vector3.DOWN * 6.0)
	q.exclude = [no.get_rid()] if no is CollisionObject3D else []
	var hit := no.get_world_3d().direct_space_state.intersect_ray(q)
	return float((hit["position"] as Vector3).y) if not hit.is_empty() else p.y - 0.8


func _process(_delta: float) -> void:
	var seguem: Array = []
	for p in preenchendo:
		if not is_instance_valid(p[0]):
			continue
		var f := ((Time.get_ticks_msec() - int(p[1])) / 1000.0) / maxf(float(p[2]), 0.05)
		(p[0] as Node).call("preencher", clampf(f, 0.0, 1.0))
		if f < 1.0:
			seguem.append(p)
	preenchendo = seguem
	for no in _ativos.duplicate():
		if not is_instance_valid(no) or not (no as Node3D).has_meta(META):
			_ativos.erase(no)
			continue
		var r: Dictionary = no.get_meta(META)
		var aviso: Variant = r.get("aviso")
		if aviso == null or not is_instance_valid(aviso):
			_ativos.erase(no)
			continue
		var passou := (Time.get_ticks_msec() - int(r["t0"])) / 1000.0
		var acabou := bool(r["golpeou"]) or passou > float(r["dados"].get("primeiro", 0.5)) + FOLGA \
			or not (no as PersonagemMinePiece).vivo()
		if acabou:
			_ativos.erase(no)
			if not bool(r["golpeou"]):
				(aviso as Node).queue_free()
			else:
				get_tree().create_timer(0.4).timeout.connect((aviso as Node).queue_free)
			r["aviso"] = null
			continue
		_desenhar(no, r)
