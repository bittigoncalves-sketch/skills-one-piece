# Pedido de 18/12: baús na ilha inicial, armadura no HUD, navios e recrutamento

## Feito
- `src/historia/baus/baus_da_ilha.gd`: 8 baús de equipamento (uma vez por personagem, tabela `CONTEUDOS`) + 12 de moedas (15–50, voltam em 300 s).
- HUD: linha "ARMADURA n" com capacete de ferro abaixo de fome/sede (`SobrevivenciaHud.gd`).
- Barcos 1,5× (`barco.gd`, `FATOR_DE_VELOCIDADE`).
- Navio básico: casco oco, vãos/rampas das escadas (`montar_remaster_navio.py`), escala 1,25 (`tamanho_padrao` no `catalogo.json`).
- Recrutamento 40 moedas; Barba Negra também recruta.

## Não visto / não mexido
- Navio e escadas só testados por sonda headless (andando); falta o dono ver em jogo.
- Galeões: podem ter o mesmo problema de escada/pé-direito (não testados).
- `test_navios_colisao` tem 6 falhas iguais com o casco antigo.
