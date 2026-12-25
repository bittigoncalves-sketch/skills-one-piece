#!/usr/bin/env bash
# Roda um teste headless pela fila única e GUARDA o resultado. Se nada mudou no jogo desde a última vez, devolve o resultado
# guardado sem gastar a fila (vários agentes pediam os mesmos testes ao mesmo tempo, 22/12/2026).
# Roda numa FOTO do código (/tmp/sop_foto: src/, scripts e testes copiados; assets e mapas por link): quem edita durante o teste não o invalida.
# Uso: tools/dev_tests/testar.sh test_animais [test_x ...]      FORCAR=1 ignora o guardado      TETO_S=300 muda o limite
# Histórico de todos: .cache_testes/historico.tsv (quando, teste, impressão, saída, segundos, log)
cd "$(dirname "$0")/../.." || exit 1
R="$PWD"; FOTO=/tmp/sop_foto
D=.cache_testes; mkdir -p "$D"; [ -f "$D/.gdignore" ] || touch "$D/.gdignore"
FALHAS="FALHA|❌|✗|SCRIPT ERROR|falhas=|RESULTADO|TUDO OK|\[vigia\]"
pior=0
impressao() { # código por conteúdo; assets e mapas por tamanho e data
  { find src \( -name '*.gd' -o -name '*.gdshader' -o -name '*.tscn' -o -name '*.tres' -o -name '*.json' \) | sort | xargs -d '\n' sha1sum
    sha1sum ./*.gd project.godot "tools/dev_tests/$1.gd" 2>/dev/null
    find -H assets mapas -type f ! -name '*.import' ! -name '*.uid' -printf '%p %s %T@\n' | sort
  } | sha1sum | cut -c1-12; }
fotografar() {
  mkdir -p "$FOTO/tools"
  rsync -a --delete src/ "$FOTO/src/" && rsync -a --delete tools/dev_tests/ "$FOTO/tools/dev_tests/" || return 1
  rsync -a --delete --include='/*.gd' --include='/*.uid' --include='/project.godot' --include='/*.sh' --exclude='*' ./ "$FOTO/" || return 1
  local f n
  for f in .[!.]* * tools/*; do
    n="$FOTO/$f"
    case "$f" in src|tools|tools/dev_tests|.git|.cache_testes) continue;; esac
    [ -e "$n" ] || [ -L "$n" ] || ln -s "$R/$f" "$n"
  done; }
resumo() { grep -aE "$FALHAS" "$1" | sort | uniq -c | sort -rn | head -12; }
guardado() { # $1 teste → 0 se há resultado do jogo como está agora
  h=$(impressao "$1"); r="$D/$1.$h"
  [ -z "$FORCAR" ] && [ -f "$r.saida" ] || return 1
  s=$(cat "$r.saida"); echo "== $1 saida=$s (guardado $(date -r "$r.saida" +%H:%M), jogo sem mudança desde então) log=$r.log"; resumo "$r.log"; }
for t in "$@"; do
  t=${t%.gd}; t=${t##*/}
  [ -f "tools/dev_tests/$t.gd" ] || { echo "$t: não existe"; pior=2; continue; }
  if ! guardado "$t"; then
    exec 9>"/tmp/sop_godot${SOP_PISTA:-}.lock"; flock 9                  # espera a vez; a impressão é a do jogo NA HORA de rodar
    fotografar || { echo "não consegui fotografar o projeto"; exit 3; }
    if ! guardado "$t"; then                              # outro agente pode ter rodado o mesmo enquanto isso
      p="$D/$t.$$.parcial"; ini=$(date +%s)
      h=$(cd "$FOTO" && impressao "$t"); r="$D/$t.$h"
      "$FOTO/tools/dev_tests/godot_seguro.sh" --na-vez -s "res://tools/dev_tests/$t.gd" > "$p" 2>&1; s=$?
      dur=$(( $(date +%s) - ini ))
      rm -f "$D/$t".*.log "$D/$t".*.saida; l="$r.log"; mv "$p" "$l"; echo "$s" > "$r.saida"
      printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$(date +%FT%T)" "$t" "$h" "$s" "$dur" "$l" >> "$D/historico.tsv"
      echo "== $t saida=$s ${dur}s (rodado agora) log=$l"; resumo "$l"
    fi
    exec 9>&-
  fi
  (( s > pior )) && pior=$s
done
exit "$pior"
