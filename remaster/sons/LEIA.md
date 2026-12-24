# Efeitos de combate • sessão de 19 de dezembro

Os WAVs são originais, sintetizados em estéreo a 48 kHz, PCM de 16 bits. Cada habilidade tem uma faixa pronta com preparação, ataque, impacto e cauda. Os sons ficam dentro dos arquivos Blender e também na pasta sons de cada kit. Use Espaço com o áudio do Blender ativo. O Sequenciador permite silenciar ou deslocar cada técnica.

| Kit | Prévia | Cena | Arquivos |
| --- | --- | --- | --- |
| Mochi | [Seis golpes](../0.1/mochi_mochi/novo_kit/mochi_mochi.mp4) | [Blender](../0.1/mochi_mochi/novo_kit/mochi_mochi.blend) | [M, Z, X, C, V e F](../0.1/mochi_mochi/novo_kit/sons/) |
| Bara Bara | [Seis golpes](../0.1/bara_bara/novo_kit/bara_bara.mp4) | [Blender](../0.1/bara_bara/novo_kit/bara_bara.blend) | [M1, M2, Z, X, C e F](../0.1/bara_bara/novo_kit/sons/) |
| Fuligem | [Quatro golpes](../0.1/susu_susu/novo_kit/susu_susu.mp4) | [Blender](../0.1/susu_susu/novo_kit/susu_susu.blend) | [Z, X, C e F](../0.1/susu_susu/novo_kit/sons/) |

O [recorte da Bara Bara](../0.1/bara_bara/novo_kit/cortes_z_x.mp4) tem [cena própria](../0.1/bara_bara/novo_kit/previas/cortes_z_x.blend) e mais dois WAVs com velocidade e altura reduzidas. O X lento acompanha só o trecho exibido. Na sequência principal os socos M1 e M2 partem de lados opostos. O par de lâminas do X cruza o estéreo a cada pulso do giro e a marca desaparece com sinos cada vez mais suaves.

A Mochi usa compressão, bolhas e estalos de retorno. Os 16 contatos do V seguem os quadros em clipes.json. A Fuligem combina ruído filtrado de vento e carvão, grasnados sintetizados e batidas de asa. O voo preserva sete ritmos e evita pancadas ofensivas.

## Reconstrução local

Guarde antes as edições manuais. Depois de regenerar as animações e os vídeos de cada kit, execute nesta pasta com Python e NumPy, Blender 5.2, FFmpeg e FFprobe disponíveis.

```bash
~/opt/blender/5.2/python/bin/python3.13 compor.py
~/opt/blender/5.2/python/bin/python3.13 publicar.py
```

A síntese usa sementes fixas. O segundo comando prepara as quatro cenas e os vídeos localmente, compara a mixagem do Blender com os WAVs e verifica duração, correlação, pico e hash do fluxo de vídeo. Ele preserva uma cópia temporária das cenas e MP4 anteriores no caminho impresso ao terminar. Na Bara Bara os vídeos de 30 fps recebem compensação de meio quadro quando o trecho original de 60 fps tem contagem ímpar. Os GLBs não contêm as trilhas de som.

## Conferência da entrega

As quatro cenas foram reabertas em segundo plano. O áudio incorporado foi conferido byte a byte e a correlação das mixagens com os arquivos PCM foi superior a 0,9999. Os 22 vídeos mantiveram o fluxo H.264 original após a inserção do som. Medição das três sequências completas com FFmpeg e filtro ebur128.

| Kit | Volume integrado | Pico verdadeiro |
| --- | --- | --- |
| Mochi | −13,8 LUFS | −2,4 dBTP |
| Bara Bara | −12,7 LUFS | −2,6 dBTP |
| Fuligem | −13,9 LUFS | −1,8 dBTP |
