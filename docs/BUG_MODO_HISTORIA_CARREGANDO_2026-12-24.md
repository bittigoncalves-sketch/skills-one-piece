# Bug: Modo História fica carregando para sempre num clone novo

**Data:** 2026-12-24
**Branch:** `pika-espada-modos-2026-09-06` (commit `451629d5`)
**Máquina:** segundo PC (Kali Linux, Godot 4.6.3, usuário `administrador`), clone atualizado pelo git

## Sintoma

Ao entrar no Modo História, a tela de carga não termina. O jogo não fecha e não mostra erro na tela.

## Causa

A pasta `src/minecraft/gerado/` está no `.gitignore` (código traduzido do mod Mine Piece, que não pode ser
redistribuído). Num clone novo ela não existe, e com ela some a classe `McVariaveisDoMod`
(`src/minecraft/gerado/variaveis_do_mod.gd`).

Sem essa classe, `src/minecraft/mc.gd` não compila, e a falha se espalha para tudo que depende dele:

```
SCRIPT ERROR: Parse Error: Identifier "McVariaveisDoMod" not declared in the current scope.
          at: GDScript::reload (res://src/minecraft/mc.gd:447)
SCRIPT ERROR: Compile Error: Failed to compile depended scripts.
          at: GDScript::reload (res://src/minecraft/mc_entidade.gd / mc_mundo.gd / progressao.gd /
              itens_do_mod.gd / poder_da_fruta.gd / CombatResolver.gd / DamageSpec.gd / Balance.gd ...)
ERROR: Failed to load script "res://network/FruitNet.gd" with error "Compilation failed".
```

Durante a carga do Modo História:

```
SCRIPT ERROR: Invalid call. Nonexistent function 'isEmpty' in base 'Nil'.
          at: InventarioMinecraft.para_dict (res://src/inventario/inventario_minecraft.gd:373)
SCRIPT ERROR: Invalid access to property or key 'quantidade' on a base object of type 'Nil'.
          at: BarraDeItensHud.atualizar (res://src/ui/BarraDeItensHud.gd:241)
SCRIPT ERROR: Invalid call. Nonexistent function 'aquecer' in base 'GDScript'.
          at: _ready (res://src/historia/ModoHistoria.gd:265)
```

O `_ready` do `ModoHistoria.gd` morre em `Mc.aquecer()` (linha 265), no meio das etapas do
`MonitorDeCarga`. A etapa seguinte nunca é anunciada, e a tela de carga fica esperando para sempre.

## Por que não dá para regenerar no segundo PC

`tools/mine_piece/tradutor/gerar_variaveis.py` e `traduzir.py` leem as fontes do mod em
`~/dev/biblioteca-de-mecanicas/fontes-locais/minepiece-v14/`, que também só existem no PC principal.

## Outras pastas locais ausentes no clone (todas no `.gitignore`)

- `src/minecraft/gerado/`
- `assets/minecraft_local/`
- `assets/epic_fight/`
- `assets/models/stands/`
- `assets/models/frutas_codex/`
- `assets/animations/codex/`
- `assets/textures/terceiros/`
- `assets/audio/terceiros/`
- `mapas/modelos/mp_*`, `mpe_*`, `mpi_*`

## Contorno

Copiar essas pastas do PC principal para os mesmos caminhos (rsync, scp ou pendrive) e rodar `./setup.sh`
de novo.

```bash
cd ~/dev/skills-one-piece
rsync -avR src/minecraft/gerado assets/minecraft_local assets/epic_fight \
  assets/models/stands assets/models/frutas_codex assets/animations/codex \
  assets/textures/terceiros assets/audio/terceiros mapas/modelos/mp*_* \
  USUARIO@IP_DO_OUTRO_PC:~/dev/skills-one-piece/
```

## Correção sugerida

- O Modo História deveria falhar com mensagem na tela quando `Mc` não compila, em vez de travar na carga.
- O `setup.sh` / `checar_cache.sh` poderia avisar quando faltam as pastas locais do Mine Piece.

## Problema anterior na mesma máquina (já resolvido)

Em 2026-09-01 o `git pull` / `git reset --hard origin/master` foi rodado com `sudo`, e 484 arquivos do
projeto (mais 9 dentro do `.git`) ficaram com dono root. Depois disso o git do usuário normal não conseguia
trocar de branch. Resolvido com
`sudo chown -R administrador:administrador ~/dev/skills-one-piece`. Use o git sempre sem `sudo`.

## Resolução (2026-12-24, PC principal)

O jogo agora compila e carrega **sem** as pastas locais. `src/minecraft/mc_sem_mod.gd` entrega um procedure que
não faz nada e variáveis de reserva quando `src/minecraft/gerado/` não existe; o Modo História avisa na tela e o
`setup.sh` avisa no terminal. Com os arquivos presentes, o caminho é o mesmo de antes.

Sem o mod faltam: técnicas e eventos que vêm das procedures (Haki, modo de batalha, estilos e golpes de arma do
mod, patentes de recompensa, parte da hostilidade entre facções do mod). Para ter o jogo completo, ainda é preciso
copiar as pastas (seção Contorno). No co-op, o ideal é os dois PCs terem os mesmos arquivos: a combinação
"um com, outro sem" não foi testada.

Testado num clone sem as pastas ignoradas (e sem `art_src/` e `remaster/`, só para caber no disco): Modo História
carrega, co-op em 2 processos 22/22 na mesma máquina, 64 frutas equipadas com dano recebido e Z/X/C/V/clique sem
`SCRIPT ERROR` (isso não confere se cada técnica produz efeito). No PC principal: co-op 22/22 e 64 frutas sem erro.

## Stands no clone (2026-12-24)

`assets/models/stands/` está fora do git, por isso os Stands não apareciam. `tools/preparar_stands.sh` (chamado pelo
`setup.sh` e pelo `checar_cache.sh`) gera os modelos a partir dos scripts versionados: 11 saíram byte a byte iguais
aos do PC principal. O OCEAN MAN precisa de `sudo apt install python3-numpy python3-pil`. Os sons e texturas de
terceiros dele continuam só no PC principal (a licença não permite redistribuir).
