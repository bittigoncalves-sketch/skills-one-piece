extends RefCounted
## COMBATE BÁSICO DOS ALIADOS (26/11/2026) — pirata básico e marinheiro básico, corpo a corpo.
##
## Regras (todas por dado, para ajustar depois do playtest sem mexer no corpo do aliado):
##   • GUARDA: o aliado defende o DONO: escolhe o inimigo vivo mais perto do dono num raio `guarda`.
##   • PERSEGUIÇÃO com coleira: segue o alvo atual enquanto ele estiver a até `coleira` do dono; passou disso, larga o alvo e volta (não vai embora do dono).
##   • GOLPE: avisa (`aviso` s, animação), acerta se o alvo ainda estiver a até `alcance` + folga; depois espera `recarga`. Cada golpe usa um id ÚNICO
##     (o `CombatResolver` orça o dano por id de golpe). Empurra um pouco e atordoa pouco.
##   • Atiradores (mosquete) NÃO estão aqui: entram depois como outro perfil (decisão do dono, 26/11/2026).
const Regras := preload("res://src/historia/tripulantes/regras_de_aliados.gd")
const PERFIS := {
	"pirate": {"dano": 12.0, "alcance": 2.2, "recarga": 1.1, "aviso": 0.25, "empurrao": 3.0, "atordoa": 0.25, "guarda": 15.0, "coleira": 26.0},
	"marine": {"dano": 14.0, "alcance": 2.4, "recarga": 1.3, "aviso": 0.28, "empurrao": 3.5, "atordoa": 0.3, "guarda": 15.0, "coleira": 26.0},
	# Zoro (05/12/2026, recrutado no arco do Morgan): três espadas = golpe mais forte, mais rápido e de alcance um pouco maior que o
	# marinheiro, e guarda maior. Valores iniciais para o playtest (o jogador chega a Shells Town no nível 8–10).
	"zoro": {"dano": 24.0, "alcance": 2.8, "recarga": 0.9, "aviso": 0.2, "empurrao": 4.5, "atordoa": 0.35, "guarda": 18.0, "coleira": 28.0},
}
## Tripulantes fixos da roleta antiga (Nami, Sanji…) e qualquer ficha sem perfil: o golpe de antes (10, 1,2 s).
const PADRAO := {"dano": 10.0, "alcance": 2.2, "recarga": 1.2, "aviso": 0.22, "empurrao": 0.0, "atordoa": 0.2, "guarda": 15.0, "coleira": 26.0}
const FOLGA_DO_GOLPE := 0.5
static var _proximo_id := 880000000


static func perfil_de_ficha(ficha_id: String) -> Dictionary:
	return PERFIS.get(ficha_id, PADRAO)


## Perfil de quem tem `modelo` (modelo da biblioteca do recruta).
static func perfil_do_modelo(modelo: String) -> Dictionary:
	var f := DadosEastBlue.ficha_do_modelo(modelo) if not modelo.is_empty() else {}
	var id := str(f.get("id", ""))
	if not PERFIS.has(id):
		# As variantes (`pi_marine_m_ref`, `pi_pirate_f_gordo4_ref`…) não estão na ficha: o perfil sai do nome do corpo.
		var corpo := modelo.trim_prefix("pi_").trim_prefix("mp_")
		for chave: String in PERFIS:
			if corpo == chave or corpo.begins_with(chave + "_"):
				id = chave
				break
	return perfil_de_ficha(id)


static func id_de_golpe() -> int:
	_proximo_id += 1
	return _proximo_id


## O inimigo que o aliado deve enfrentar: mantém `atual` se ainda vale (vivo e dentro da coleira do dono); senão o mais perto do dono no raio de guarda.
static func escolher_alvo(arvore: SceneTree, dono_pos: Vector3, atual: Node3D, perfil: Dictionary) -> Node3D:
	if atual != null and is_instance_valid(atual) and ModoDoPet.inimigo_vivo(atual) and dono_pos.distance_to(atual.global_position) <= float(perfil["coleira"]):
		return atual
	return Tripulacao.inimigo_mais_proximo(arvore, dono_pos, float(perfil["guarda"]))


## O aliado em `de` pode começar um golpe em `alvo` agora?
static func pode_golpear(de: Vector3, alvo: Node3D, recarga_restante: float, perfil: Dictionary) -> bool:
	return alvo != null and is_instance_valid(alvo) and recarga_restante <= 0.0 and de.distance_to(alvo.global_position) <= float(perfil["alcance"])


## O golpe CHEGOU (depois do aviso): acerta se o alvo ainda está ao alcance. Devolve o dano aplicado (0 = errou).
static func acertar(autor: Node3D, alvo: Node3D, perfil: Dictionary) -> float:
	if alvo == null or not is_instance_valid(alvo) or not alvo.has_method("take_damage"):
		return 0.0
	if autor.global_position.distance_to(alvo.global_position) > float(perfil["alcance"]) + FOLGA_DO_GOLPE:
		return 0.0
	var para := alvo.global_position - autor.global_position
	para.y = 0.0
	var empurrao: Vector3 = para.normalized() * float(perfil["empurrao"]) if para.length() > 0.01 else Vector3.ZERO
	return CombatResolver.aplicar(alvo, float(perfil["dano"]), id_de_golpe(), 0.0, autor.global_position, empurrao, float(perfil["atordoa"]), 0.0, false, autor)
