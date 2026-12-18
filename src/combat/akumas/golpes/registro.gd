class_name AkumaGolpes
extends RefCounted
## Onde mora o código de cada golpe próprio: um arquivo por fruta em `golpes/frutas/<id>.gd` com `static func novo(tecla) -> AkumaGolpe`.
## Carregado por caminho (não por `preload`) para uma fruta em obras não derrubar as outras.

const PASTA := "res://src/combat/akumas/golpes/frutas/%s.gd"


static func novo(fruta_id: String, tecla: String) -> AkumaGolpe:
	if AkumaRegras.golpe(fruta_id, tecla).has("codex"):
		return CodexGolpe.new()
	var caminho := PASTA % fruta_id
	if not ResourceLoader.exists(caminho):
		return null
	var script := load(caminho) as GDScript
	return script.call("novo", tecla) if script != null and script.can_instantiate() else null
