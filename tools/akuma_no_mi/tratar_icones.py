#!/usr/bin/env python3
"""Tratamento dos ícones 32×32 das Akuma no Mi (06/12/2026), idempotente: parte SEMPRE dos originais em art_src/akuma_no_mi/icones_originais_06_12/.
Por ícone: (1) saturação +14% e contraste leve; (2) luz de cima-esquerda (pixels do terço superior-esquerdo +10% de brilho, inferior-direito −12%);
(3) brilho especular de 2 px no ponto mais claro do quadrante superior-esquerdo; (4) contorno externo escuro contínuo de 1 px (fecha buracos do contorno do Codex).
Mantém a forma, a paleta-base e o canal alfa. Uso: python3 tools/akuma_no_mi/tratar_icones.py ; depois "$(./find_godot.sh)" --headless --path . --import"""
import os, glob
from PIL import Image, ImageEnhance
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ORIG = os.path.join(RAIZ, "art_src/akuma_no_mi/icones_originais_06_12")
DEST = os.path.join(RAIZ, "assets/ui/frutas/akuma")
CONTORNO = (18, 12, 24, 255)

def tratar(im):
    im = im.convert("RGBA")
    a = im.getchannel("A")
    rgb = ImageEnhance.Color(im.convert("RGB")).enhance(1.14)
    rgb = ImageEnhance.Contrast(rgb).enhance(1.06)
    out = rgb.convert("RGBA"); out.putalpha(a); px = out.load(); w, h = out.size
    for y in range(h):
        for x in range(w):
            r, g, b, al = px[x, y]
            if al < 128:
                continue
            k = 1.0 + 0.10 * (1 - (x + y) / (w + h) * 2) * 1.0   # +10% no canto sup-esq, −10% no inf-dir
            k -= 0.04 if (x + y) > (w + h) * 0.85 else 0
            px[x, y] = (min(255, int(r * k)), min(255, int(g * k)), min(255, int(b * k)), al)
    # especular: o pixel mais claro do quadrante superior-esquerdo vira um ponto branco-quente de 2 px
    melhor, pos = -1, None
    for y in range(2, h // 2):
        for x in range(2, w // 2):
            r, g, b, al = px[x, y]
            if al >= 128 and (r + g + b) > melhor and (r + g + b) < 720:
                melhor, pos = r + g + b, (x, y)
    if pos:
        for dx, dy in ((0, 0), (1, 0)):
            r, g, b, al = px[pos[0] + dx, pos[1] + dy]
            if al >= 128:
                px[pos[0] + dx, pos[1] + dy] = (min(255, r + 70), min(255, g + 70), min(255, b + 60), 255)
    # contorno externo contínuo
    base = out.copy(); bp = base.load()
    for y in range(h):
        for x in range(w):
            if bp[x, y][3] < 128:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and bp[nx, ny][3] >= 128 and bp[nx, ny][:3] != CONTORNO[:3]:
                        # só desenha se o vizinho NÃO for já contorno escuro (evita engrossar o do Codex)
                        if sum(bp[nx, ny][:3]) > 150:
                            px[x, y] = CONTORNO
                        break
    return out

n = 0
for f in sorted(glob.glob(ORIG + "/*.png")):
    im = Image.open(f)
    if im.size != (32, 32):
        continue
    tratar(im).save(os.path.join(DEST, os.path.basename(f))); n += 1
print(n, "ícones tratados")
