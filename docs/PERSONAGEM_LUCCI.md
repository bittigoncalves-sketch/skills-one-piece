# Personagem pronto: Rob Lucci (09/12/2026)

Entrada do Modo História → **Jogar com personagem pronto: Rob Lucci**.

- Save próprio: `user://historia/progresso_lucci.json` (o personagem comum não é tocado).
- Começa com a Neko Neko no Mi Leopardo; é da Marinha para sempre (`Reputacao.fixar_lado`).
- Humano em blocos (CP9: terno, cartola, cabelo longo). **J** transforma no modelo do Blender.
- Shigan (**Z**): segurar arma a pose de cowboy, soltar dispara, com som e tremida. Só visual: dano, alcance e energia são os da fruta.
- Código: `src/historia/lucci/`. Modelo e sons: `assets/models/lucci/` (gerados em `meus modelos blender/lucci/build.py`).
- Teste: `XDG_DATA_HOME=/tmp/x godot --headless --path . --script tools/dev_tests/test_personagem_lucci.gd`

Abordagens avaliadas: guepardo o tempo todo (menos trabalho, sem forma humana); só humano (sem o modelo); **humano que transforma** (escolhida).

Limites: no co-op o visual não é replicado e convidados não escolhem o Lucci; na forma humana o corpo não faz a pose do Shigan;
na forma leopardo só Shigan e Rankyaku têm clipe próprio; no corpo a corpo e nas outras técnicas ele fica na animação de movimento.
