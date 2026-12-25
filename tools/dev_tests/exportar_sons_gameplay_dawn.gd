extends SceneTree
## Amostras dos mesmos sintetizadores usados no jogo para revisão auditiva.

func _init() -> void:
	var saida := "res://art_src/validation/correcao_gameplay_dawn/"
	var impacto := AudioFX._dano_pah_stream().save_to_wav(saida + "som_dano_pah.wav")
	var passo := AudioFX._passo_stream().save_to_wav(saida + "som_passo.wav")
	print("SONS_DAWN: impacto=", impacto, " passo=", passo)
	quit(0 if impacto == OK and passo == OK else 1)
