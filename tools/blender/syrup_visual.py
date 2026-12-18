# -*- coding: utf-8 -*-
"""
Visual de USOPP e MERRY (Vila Syrup) — peças do sistema de aparência do Modo História (10/12/2026).
Referências do Codex: art_src/references/syrup_village_codex/{usopp,merry_mordomo}_tres_vistas.png.

    blender --background --python tools/blender/syrup_visual.py

Saída: assets/models/cabelos/cabelo_{usopp,merry}.glb (um material só: o catálogo tinge com `cor_cabelo`) e
assets/models/acessorios/{nariz,bandana,alcas}_usopp.glb, {chifres,bigode,jabot}_merry.glb. Convenções de `customizacao_codex.py`
(Blender X = largura, Y = FRENTE, Z = cima; cabeça 0,50 × 0,50 × 0,74), como `higuma_visual.py`. Só NPC (EXCLUSIVAS_DE_NPC).
"""
import math
import os
import random

_AQUI = os.path.dirname(os.path.abspath(__file__))
_base = {"__name__": "customizacao_codex_base", "__file__": os.path.join(_AQUI, "customizacao_codex.py")}
exec(open(_base["__file__"], encoding="utf-8").read(), _base)
limpar, mat, caixa, exportar = _base["limpar"], _base["mat"], _base["caixa"], _base["exportar"]
L, P, NEUTRO = _base["L"], _base["P"], _base["NEUTRO"]

PELE_MORENO = (0.52, 0.25, 0.14)                              # tom "medio" (tons.json #c9906d) em linear, um pouco escurecido


def _tufos(nome, m, lado, z_topo, z_nuca, semente, raio_extra):
    """Cabeleira em cubinhos: calota, laterais e nuca; a frente fica livre da testa para baixo."""
    rng = random.Random(semente)
    p = [caixa(nome + "Calota", (L, P, 0.12), (0, 0, -0.04), m)]
    meia_l, meia_p = L * 0.5 + raio_extra, P * 0.5 + raio_extra * 0.6
    z = z_topo
    k = 0
    while z > z_nuca:
        passos = 22
        for i in range(passos):
            a = (i + (k % 2) * 0.5) / passos * math.tau
            x, y = math.cos(a) * meia_l * 0.96, math.sin(a) * meia_p * 0.96
            if y > P * 0.22 and z < -0.1:               # rosto
                continue
            if z > -0.02 and rng.random() < 0.35:
                x *= 0.6
                y *= 0.6
            t = lado * rng.uniform(0.85, 1.15)
            p.append(caixa(nome + "Tufo", (t, t, t), (x + rng.uniform(-0.02, 0.02), y + rng.uniform(-0.02, 0.02), z + rng.uniform(-0.025, 0.025)), m))
        z -= lado * 0.78
        k += 1
    for ix in range(-3, 4):                              # topo em cúpula, com tufos em alturas desencontradas
        for iy in range(-4, 5):
            x, y = ix * lado * 0.72, iy * lado * 0.72
            fora = (x / meia_l) ** 2 + (y / meia_p) ** 2
            if fora > 1.05:
                continue
            t = lado * rng.uniform(0.75, 1.15)
            z = z_topo - 0.07 + (1.0 - fora) * lado * 0.9 + rng.choice((-0.045, 0.0, 0.045))
            p.append(caixa(nome + "Topo", (t, t, t), (x, y, z), m))
    return p


def cabelo_usopp():
    limpar()
    exportar(_tufos("U", mat("Cabelo", NEUTRO, 0.0, 0.95), 0.13, 0.04, -0.56, 7, 0.05), "cabelos", "cabelo_usopp")


def cabelo_merry():
    """A lã: tufos maiores e mais salientes."""
    limpar()
    exportar(_tufos("M", mat("Cabelo", NEUTRO, 0.0, 0.95), 0.16, 0.09, -0.48, 19, 0.08), "cabelos", "cabelo_merry")


def nariz_usopp():
    """O nariz comprido. Origem no centro da FACE FRONTAL (como o cavanhaque)."""
    limpar()
    pele = mat("Pele", PELE_MORENO, 0.0, 0.7)
    p = [caixa("Base", (0.085, 0.08, 0.085), (0, 0.04, -0.045), pele), caixa("Meio", (0.065, 0.13, 0.065), (0, 0.145, -0.045), pele),
         caixa("Ponta", (0.05, 0.10, 0.05), (0, 0.26, -0.045), pele)]
    exportar(p, "acessorios", "nariz_usopp")


def bandana_usopp():
    """Lenço amarelo quadriculado no alto da cabeça, nó atrás e os óculos de proteção na testa. Origem no TOPO do crânio."""
    limpar()
    pano = mat("Lenco", (0.5, 0.36, 0.03), 0.0, 0.9)
    risco = mat("LencoRisco", (0.82, 0.7, 0.28), 0.0, 0.9)
    aro = mat("OculosAro", (0.2, 0.2, 0.23), 0.4, 0.5)
    lente = mat("OculosLente", (0.05, 0.22, 0.45), 0.2, 0.2)
    couro = mat("OculosCouro", (0.07, 0.05, 0.04), 0.0, 0.8)
    larg, prof = L + 0.09, P + 0.07
    p = [caixa("Coroa", (larg - 0.1, prof - 0.12, 0.09), (0, 0, 0.115), pano), caixa("Faixa", (larg, prof, 0.12), (0, 0, 0.02), pano)]
    for x in (-0.16, -0.055, 0.055, 0.16):
        p.append(caixa("RiscoX", (0.012, prof - 0.1, 0.012), (x, 0, 0.165), risco))
        p.append(caixa("RiscoXF", (0.012, 0.012, 0.12), (x, prof * 0.5 + 0.002, 0.02), risco))
        p.append(caixa("RiscoXT", (0.012, 0.012, 0.12), (x, -prof * 0.5 - 0.002, 0.02), risco))
    for y in (-0.24, -0.12, 0.0, 0.12, 0.24):
        p.append(caixa("RiscoY", (larg - 0.08, 0.012, 0.012), (0, y, 0.167), risco))
    p.append(caixa("No", (0.12, 0.09, 0.10), (0, -prof * 0.5 - 0.03, -0.01), pano))
    for s in (1, -1):
        for i in range(3):
            p.append(caixa("Ponta", (0.09, 0.04, 0.06), (s * (0.09 + i * 0.06), -prof * 0.5 - 0.05, -0.03 - i * 0.045), pano))
    yf = prof * 0.5 + 0.025
    p.append(caixa("Tira", (larg + 0.01, 0.025, 0.045), (0, yf - 0.025, -0.03), couro))
    for s in (1, -1):
        p.append(caixa("Aro", (0.17, 0.07, 0.12), (s * 0.11, yf, -0.02), aro))
        p.append(caixa("Lente", (0.11, 0.02, 0.07), (s * 0.11, yf + 0.037, -0.02), lente))
        p.append(caixa("TiraLado", (0.025, prof * 0.9, 0.045), (s * (larg * 0.5 + 0.004), 0.0, -0.03), couro))
    p.append(caixa("Ponte", (0.06, 0.03, 0.025), (0, yf, -0.02), aro))
    exportar(p, "acessorios", "bandana_usopp")


def alcas_usopp():
    """Alças do macacão com fivelas, faixa clara na cintura, a bandoleira e a bolsa. Origem no nó Chest (como peito_aberto_higuma)."""
    limpar()
    pele = mat("Pele", PELE_MORENO, 0.0, 0.7)
    alca = mat("Alca", (0.045, 0.02, 0.012), 0.0, 0.9)
    fivela = mat("Fivela", (0.75, 0.45, 0.05), 0.5, 0.4)
    bolsa = mat("Bolsa", (0.33, 0.18, 0.02), 0.0, 0.85)
    tira = mat("Tira", (0.55, 0.38, 0.16), 0.0, 0.85)
    p = []
    for i, (largura, z) in enumerate(((0.30, 0.22), (0.24, 0.15), (0.18, 0.08))):      # o peito à mostra, acima do macacão
        p.append(caixa("PeitoNu%d" % i, (largura, 0.012, 0.075), (0, 0.192, z), pele))
    for s in (1, -1):
        p.append(caixa("Alca", (0.065, 0.016, 0.42), (s * 0.14, 0.203, 0.06), alca))
        p.append(caixa("AlcaCostas", (0.065, 0.016, 0.42), (s * 0.14, -0.203, 0.06), alca))
        p.append(caixa("Fivela", (0.075, 0.02, 0.075), (s * 0.14, 0.215, -0.04), fivela))
    for k in range(11):                                                                  # bandoleira na diagonal
        t = k / 10.0
        p.append(caixa("Tiracolo", (0.065, 0.016, 0.075), (-0.20 + 0.40 * t, 0.218, -0.34 + 0.60 * t), tira))
        p.append(caixa("TiracoloCostas", (0.065, 0.016, 0.075), (-0.20 + 0.40 * t, -0.218, -0.34 + 0.60 * t), tira))
    p.append(caixa("Bolsa", (0.2, 0.13, 0.18), (-0.27, 0.14, -0.44), bolsa))
    p.append(caixa("Aba", (0.21, 0.14, 0.055), (-0.27, 0.14, -0.35), tira))
    for x in (-0.31, -0.23):
        p.append(caixa("Presilha", (0.025, 0.012, 0.05), (x, 0.212, -0.39), fivela))
    exportar(p, "acessorios", "alcas_usopp")


def chifres_merry():
    """Chifres de carneiro enrolados, um de cada lado. Origem no TOPO do crânio."""
    limpar()
    chifre = mat("Chifre", (0.45, 0.26, 0.06), 0.0, 0.7)
    sombra = mat("ChifreSombra", (0.28, 0.15, 0.03), 0.0, 0.7)
    p = []
    cy, cz = -0.02, -0.17
    n = 20
    for s in (1, -1):
        for i in range(n):
            t = i / (n - 1)
            a = math.radians(120) + t * math.radians(480)          # começa no alto, desce por trás e enrola para dentro
            r = 0.17 * (1 - 0.68 * t)
            lado = 0.115 - 0.065 * t
            p.append(caixa("Volta", (0.085 - 0.03 * t, lado, lado), (s * (L * 0.5 + 0.115 + 0.04 * t), cy + math.cos(a) * r, cz + math.sin(a) * r), chifre if i % 3 else sombra))
    exportar(p, "acessorios", "chifres_merry")


def bigode_merry():
    """Bigode branco farto e óculos redondos de aro fino. Origem no centro da FACE FRONTAL."""
    limpar()
    pelo = mat("Barba", (0.82, 0.8, 0.76), 0.0, 0.95)
    aro = mat("Aro", (0.55, 0.36, 0.06), 0.5, 0.4)
    p = [caixa("Meio", (0.11, 0.04, 0.045), (0, 0.035, -0.07), pelo)]
    for s in (1, -1):
        p.append(caixa("Asa", (0.09, 0.035, 0.035), (s * 0.085, 0.032, -0.085), pelo))
        p.append(caixa("Ponta", (0.04, 0.03, 0.03), (s * 0.14, 0.03, -0.065), pelo))
        x = s * 0.11
        for dx, dz, w, h in ((0, 0.05, 0.12, 0.016), (0, -0.04, 0.12, 0.016), (0.06, 0.005, 0.016, 0.105), (-0.06, 0.005, 0.016, 0.105)):
            p.append(caixa("Aro", (w, 0.02, h), (x + dx, 0.03, 0.06 + dz), aro))
    p.append(caixa("Ponte", (0.045, 0.018, 0.014), (0, 0.03, 0.08), aro))
    exportar(p, "acessorios", "bigode_merry")


def jabot_merry():
    """Gravata de babados com o broche roxo e botões dourados. Origem no nó Chest."""
    limpar()
    pano = mat("Babado", (0.86, 0.84, 0.8), 0.0, 0.9)
    gema = mat("Broche", (0.16, 0.02, 0.4), 0.3, 0.3)
    ouro = mat("Ouro", (0.75, 0.45, 0.05), 0.5, 0.4)
    p = []
    for i, (w, z) in enumerate(((0.22, 0.22), (0.18, 0.155), (0.14, 0.09), (0.09, 0.025))):
        p.append(caixa("Babado%d" % i, (w, 0.028 + 0.008 * (i % 2), 0.065), (0, 0.205, z), pano))
    p.append(caixa("Broche", (0.065, 0.03, 0.065), (0, 0.235, 0.235), gema))
    for s in (1, -1):
        for k in range(3):
            p.append(caixa("Botao", (0.04, 0.02, 0.04), (s * 0.13, 0.205, -0.06 - k * 0.13), ouro))
        for k in range(8):
            p.append(caixa("Lapela", (0.028, 0.016, 0.075), (s * (0.19 - k * 0.012), 0.2, 0.24 - k * 0.065), ouro))
    exportar(p, "acessorios", "jabot_merry")


if __name__ == "__main__":
    for fn in (cabelo_usopp, cabelo_merry, nariz_usopp, bandana_usopp, alcas_usopp, chifres_merry, bigode_merry, jabot_merry):
        fn()
    print("[syrup] 8 peças exportadas")
