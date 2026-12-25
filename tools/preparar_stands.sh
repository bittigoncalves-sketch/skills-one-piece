#!/usr/bin/env bash
# Os modelos dos Stands (assets/models/stands/) ficam FORA do git. Num clone eles são gerados aqui pelos scripts que estão no git
# (24/12/2026: no outro PC os Stands não apareciam). Chamado pelo setup.sh e pelo checar_cache.sh; não faz nada se já existem.
# Sai com código 10 quando gerou algo (é preciso importar de novo).
cd "$(dirname "$0")/.." || exit 1
P=assets/models/stands
command -v python3 >/dev/null || { echo "AVISO: sem python3 os Stands não aparecem." >&2; exit 0; }
gerou=0
mkdir -p "$P"
for par in gerar_stands:the_world gerar_stands_2:star_platinum gerar_stands_3:aerosmith gerar_stands_4:white_album; do
    [ -f "$P/${par#*:}.glb" ] && continue
    echo "==> Gerando Stands (${par%:*})"
    python3 "art_src/stands/${par%:*}.py" >/dev/null && gerou=10 || echo "AVISO: ${par%:*}.py falhou: esses Stands não vão aparecer." >&2
done
if [ ! -f "$P/ocean_man.glb" ]; then
    if python3 -c "import numpy, PIL" 2>/dev/null; then
        echo "==> Gerando o Stand OCEAN MAN"
        python3 tools/enxugar_ocean_man.py >/dev/null && gerou=10 || echo "AVISO: o OCEAN MAN não foi gerado." >&2
    else
        echo "AVISO: o Stand OCEAN MAN precisa de: sudo apt install python3-numpy python3-pil" >&2
    fi
fi
exit $gerou
