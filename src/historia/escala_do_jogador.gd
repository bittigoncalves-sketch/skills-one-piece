class_name EscalaDoJogador
extends RefCounted
# Fonte ÚNICA do tamanho do jogador no Modo História (26/11/2026). Sem dependência de autoload: pode ser lida de qualquer script, inclusive de testes em `--script`
# (referenciar `Player` direto arrastava o `FruitNet` e quebrava a compilação). `Player.ALTURA_DOS_INIMIGOS_BASICOS` e os NPCs/personagens leem daqui.
const ALTURA_NO_MODO_HISTORIA := 2.05     # medida (19/11/2026) dos piratas/marinheiros básicos; o jogador é escalado para ela em `ModoHistoria.colocar_civil`
const ALTURA_DO_CORPO_BASE := 1.5         # `PlayerRig.CHAR_TARGET_H`: o corpo de todos os personagens fora do Modo História


static func escala() -> float:
	return ALTURA_NO_MODO_HISTORIA / ALTURA_DO_CORPO_BASE
