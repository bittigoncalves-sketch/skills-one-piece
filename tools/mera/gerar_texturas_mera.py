"""Placeholders por código das texturas da Mera Mera (o Codex sobrescreve com os mesmos nomes).
Uso: python3 tools/mera/gerar_texturas_mera.py   (saída: assets/mera/texturas/)"""
import numpy as np
from PIL import Image, ImageFilter
import os
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "mera", "texturas")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(7)

def ruido(n, escala, oitavas=4):
    r = np.zeros((n, n))
    for o in range(oitavas):
        k = max(2, int(n / escala) * 2 ** o)
        g = rng.random((k, k))
        im = Image.fromarray((g * 255).astype(np.uint8)).resize((n, n), Image.BICUBIC)
        r += np.asarray(im, float) / 255 / 2 ** o
    return r / r.max()

def rampa(v):
    """v 0..1 -> RGBA de fogo (vermelho -> laranja -> amarelo-branco), alfa pela intensidade."""
    v = np.clip(v, 0, 1)
    r = np.clip(v * 2.2, 0, 1)
    g = np.clip((v - 0.25) * 1.9, 0, 1)
    b = np.clip((v - 0.7) * 3.0, 0, 1)
    a = np.clip(v * 1.6, 0, 1)
    return np.dstack([r, g, b, a])

def salvar(nome, rgba):
    Image.fromarray((np.clip(rgba, 0, 1) * 255).astype(np.uint8), "RGBA").save(os.path.join(OUT, nome))

def grade(n):
    y, x = np.mgrid[0:n, 0:n] / (n - 1)
    return x * 2 - 1, y * 2 - 1

# chama flipbook 4x4
n = 256; cel = []
for q in range(16):
    x, y = grade(n)
    ru = ruido(n, 24)
    lar = 0.55 * (1 - (y + 1) / 2) ** 0.7 + 0.04
    desloc = (ru - 0.5) * 0.5 * (y + 1) / 2
    d = np.abs(x + desloc + 0.18 * np.sin(q / 16 * 6.28 + y * 4)) / lar
    v = np.clip(1 - d, 0, 1) ** 1.2 * np.clip(1 - (y + 1) / 2 * 0.25, 0, 1) * (0.6 + 0.6 * ru)
    v[y < -0.92] *= 0
    cel.append(rampa(v * 1.3))
folha = np.zeros((1024, 1024, 4))
for i, c in enumerate(cel):
    folha[(i // 4) * n:(i // 4 + 1) * n, (i % 4) * n:(i % 4 + 1) * n] = c
salvar("mera_chama_flipbook_4x4_1024.png", folha)

# punho/coluna de fogo de lado (cabeça à direita)
n = 512; x, y = grade(n); ru = ruido(n, 40)
cabeca = np.exp(-(((x - 0.55) / 0.38) ** 2 + (y / 0.5) ** 2) * 1.6)
cauda = np.clip(1 - np.abs(y) / (0.12 + 0.3 * np.clip((x + 1) / 1.6, 0, 1)), 0, 1) * np.clip((x + 1) / 1.2, 0, 1)
salvar("mera_punho_fogo_512.png", rampa((cabeca + cauda * 0.9) * (0.65 + 0.5 * ru)))

# anel de chamas visto de cima
n = 512; x, y = grade(n); ru = ruido(n, 20); r = np.hypot(x, y)
v = np.clip(1 - np.abs(r - 0.82) / 0.14, 0, 1) ** 1.3 * (0.55 + 0.7 * ru)
v += np.clip(1 - np.abs(r - 0.82) / 0.30, 0, 1) * 0.18 * ru
salvar("mera_anel_fogo_512.png", rampa(v))

# muro de chamas (tileável em x): línguas de tamanhos variados
n = 512; x, y = grade(n); ru = ruido(n, 30)
altura = 0.45 + 0.4 * (np.sin((x + 1) * 3.14159 * 4) * 0.5 + 0.5) * (0.6 + 0.4 * np.sin((x + 1) * 3.14159 * 9))
base = (y < 1) & (y > -1)
v = np.clip((altura - (1 - (y + 1) / 2) ) * 2.4, 0, 1) * (0.6 + 0.6 * ru)
v = np.where(base, v, 0)
salvar("mera_muro_chama_512.png", rampa(v * 1.2))

# disco de sol
n = 1024; x, y = grade(n); ru = ruido(n, 60); r = np.hypot(x, y); ang = np.arctan2(y, x)
esp = 0.5 + 0.5 * np.sin(ang * 7 + r * 14 + ru * 3)
v = np.clip(1.15 - r, 0, 1) ** 0.8 * (0.55 + 0.45 * esp) + np.clip(1 - r * 1.6, 0, 1) * 0.5
v *= (r < 1)
salvar("mera_sol_disco_1024.png", rampa(v))

# marca no chão
n = 512; x, y = grade(n); ru = ruido(n, 40); r = np.hypot(x, y)
borda = np.clip(1 - r, 0, 1) ** 0.6 * (0.5 + 0.8 * ru)
a = np.clip(borda * 1.4, 0, 0.9)
brasa = (ru > 0.74) * np.clip(1 - r, 0, 1)
rgba = np.dstack([0.05 + brasa, 0.03 + brasa * 0.45, 0.02 + brasa * 0.05, np.clip(a + brasa, 0, 1)])
salvar("mera_marca_chao_512.png", rgba)

# brasa
n = 128; x, y = grade(n); r = np.hypot(x, y)
salvar("mera_brasa_128.png", rampa(np.clip(1 - r, 0, 1) ** 1.8 * 1.4))
print("ok", sorted(os.listdir(OUT)))
