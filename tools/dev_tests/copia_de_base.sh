#!/usr/bin/env bash
# Cópia leve do projeto (links simbólicos + src/ próprio, ~30 MB) para comparar ANTES x DEPOIS sem tocar no trabalho do dono.
# Uso: tools/dev_tests/copia_de_base.sh <pasta-nova>   → desfaça a mudança só em <pasta-nova>/src e rode lá
#      <pasta-nova>/rodar.sh test_x                    (mesma fila e teto de RAM do projeto)
R="$(cd "$(dirname "$0")/../.." && pwd)"; D="${1:?diga a pasta nova}"
[ -e "$D" ] && { echo "já existe: $D"; exit 1; }
mkdir -p "$D/tools" || exit 1; D="$(cd "$D" && pwd)"
shopt -s dotglob
for f in "$R"/*; do n=${f##*/}; [[ $n == src || $n == tools || $n == .git ]] || ln -s "$f" "$D/$n"; done
for f in "$R"/tools/*; do n=${f##*/}; [[ $n == dev_tests ]] || ln -s "$f" "$D/tools/$n"; done
cp -r "$R/src" "$D/src"; cp -r "$R/tools/dev_tests" "$D/tools/dev_tests"
cat > "$D/rodar.sh" <<'X'
#!/usr/bin/env bash
cd "$(dirname "$0")" && exec tools/dev_tests/godot_seguro.sh -s "res://tools/dev_tests/${1%.gd}.gd"
X
chmod +x "$D/rodar.sh"; echo "pronto: $D ($(du -sh "$D" | cut -f1))"
