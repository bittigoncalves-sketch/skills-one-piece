#!/usr/bin/env python3
"""Efeitos sonoros das cutscenes de missão (03/12/2026), feitas no Godot (`CenaDeMissao` / `CenaDoResgateDoBau`).

SEM MÚSICA: o dono pediu para tirar a trilha das cutscenes (03/12/2026, "tira a musiquinha"); as funções de trilha saíram (estão no histórico do git).
Ficam os efeitos: baque do baú (~8,0 s da entrega da Missão 3), a ABERTURA do baú, som próprio (`bau_abertura`, 9,0), moedas (também na entrega genérica), a fruta surgindo (12,0).
Reaproveita os instrumentos sintetizados do Buggy (`sintetizar_buggy.py`: ondas, ruído, Karplus-Strong; nada de amostras nem voz).
Rodar:   python3 tools/audio/sintetizar_missao3.py [nome …]      Saídas em assets/audio/missoes/.
"""
import math, os, random, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sintetizar_buggy as B  # noqa: E402  (instrumentos, Faixa, nota, exportar)
from sintetizar_buggy import Faixa, nota, flauta, corda_longa, metal, acordeao, baixo, dedilhado, bumbo, timpano, caixa, prato, glissando, BEAT, BAR, SR  # noqa: E402

B.SAIDA = "assets/audio/missoes/"
random.seed(20261203)


def acorde(f, t0, nomes, dur, inst, amp, pan=0.0):
    for j, nm in enumerate(nomes):
        f.tocar(t0, inst(nota(nm), dur, amp), 1.0, pan + (j - 1) * 0.3)


def frase(f, t0, seq, inst, ganho=1.0, pan=0.0, passo=BEAT / 2):
    """`seq` = nomes de nota ou None (pausa), uma colcheia cada; nota seguida de '-' dura o dobro."""
    t = t0
    for nm in seq:
        longa = nm is not None and nm.endswith("-")
        d = passo * (2 if longa else 1)
        if nm:
            f.tocar(t, inst(nota(nm.rstrip("-")), d * 0.92), ganho, pan)
        t += d
    return t


# ---------------------------------------------------------------------------- trilhas
def _ruido(n, rng):
    return [rng.uniform(-1, 1) for _ in range(n)]


def bau_pousa():
    """Baque de madeira: corpo grave que desce (70→45 Hz), ruído abafado e um toc de tábua."""
    t = Faixa(0.9)
    rng = random.Random(1)
    n = int(0.9 * SR)
    s, baixo_f = [], 0.0
    for i in range(n):
        x = i / SR
        baixo_f += (rng.uniform(-1, 1) - baixo_f) * 0.05
        f = 45 + 25 * math.exp(-x * 18)
        v = math.sin(6.2832 * f * x) * math.exp(-x * 9) * 0.9 + baixo_f * 3.0 * math.exp(-x * 25)
        v += (math.sin(6.2832 * 190 * x) * 0.4 + math.sin(6.2832 * 330 * x) * 0.25) * math.exp(-x * 40)
        s.append(v)
    t.tocar(0, s)
    t.finalizar(0.8)
    return t


def _ressoa(n, impulsos, modos):
    """Soma de modos amortecidos (freq Hz, decaimento 1/s, ganho) excitados por `impulsos` [(amostra, força)]. Barato: cada impulso dura ~5 constantes."""
    s = [0.0] * n
    for (k0, forca) in impulsos:
        for (f, dec, g) in modos:
            m = min(n - k0, int(5.0 / dec * SR))
            w = 6.2832 * f / SR
            a = math.exp(-dec / SR)
            amp = forca * g
            for i in range(m):
                s[k0 + i] += amp * math.sin(w * i)
                amp *= a
    return s


def bau_abertura():
    """A ABERTURA do Baú misterioso (som próprio, pedido do dono 03/12/2026), casada com a tampa de `CenaDoResgateDoBau._e4`
    (a tampa abre de 0,25 a 1,05 s do plano):
      0,00  o fecho de metal destrava (dois cliques + clunk)
      0,25–1,05  a dobradiça RANGE: atrito em pulsos (stick-slip) que excitam a madeira; acelera e desacelera com a tampa
      1,05  a tampa bate no batente (toc de madeira)
      0,90–2,50  o tesouro brilha: arpejo de sininhos em Ré maior subindo + sopro dourado que cresce"""
    DUR = 2.6
    t = Faixa(DUR)
    rng = random.Random(7)
    # --- fecho: clique metálico agudo (modos inarmônicos) + clunk do trinco
    for (t0, forca) in [(0.0, 1.0), (0.065, 0.7)]:
        n = int(0.25 * SR)
        clique = _ressoa(n, [(0, forca)], [(1870, 90, 0.35), (2790, 120, 0.25), (4410, 160, 0.15), (620, 45, 0.3)])
        for i in range(int(0.004 * SR)):
            clique[i] += rng.uniform(-1, 1) * 0.5 * forca * (1 - i / (0.004 * SR))
        t.tocar(t0, clique, 0.9, 0.15)
    # --- dobradiça: pulsos de atrito com taxa que segue a velocidade da tampa (derivada do smoothstep)
    a0, a1 = 0.25, 1.05
    n = int((a1 - a0 + 0.1) * SR)
    impulsos, x = [], 0.0
    while x < a1 - a0:
        u = x / (a1 - a0)
        vel = 6 * u * (1 - u)                                   # derivada do smoothstep: 0 → 1,5 → 0
        taxa = 28 + 70 * vel + 10 * math.sin(6.2832 * 3.1 * x)  # pulsos por segundo (o "rrreeec" sobe e desce)
        impulsos.append((int(x * SR), (0.35 + 0.65 * vel / 1.5) * rng.uniform(0.75, 1.0)))
        x += 1.0 / taxa
    rangido = _ressoa(n, impulsos, [(780, 70, 0.30), (1190, 95, 0.22), (1730, 140, 0.12), (210, 30, 0.18)])
    t.tocar(a0, rangido, 0.8, -0.1)
    # --- batente: toc de madeira (corpo grave curto + tábua)
    n = int(0.5 * SR)
    toc = _ressoa(n, [(0, 1.0)], [(118, 22, 0.55), (415, 55, 0.35), (690, 80, 0.22)])
    for i in range(int(0.012 * SR)):
        toc[i] += rng.uniform(-1, 1) * 0.35 * (1 - i / (0.012 * SR))
    t.tocar(a1, toc, 0.9, 0.0)
    # --- sopro dourado: ruído suavizado que cresce e some, com uma quinta grave (Ré–Lá) por baixo
    n = int(1.6 * SR)
    sopro, lp = [], 0.0
    for i in range(n):
        x = i / SR
        lp += (rng.uniform(-1, 1) - lp) * 0.18
        env_ = math.sin(math.pi * min(x / 1.6, 1.0)) ** 2
        sopro.append((lp * 0.5 + 0.12 * math.sin(6.2832 * 146.8 * x) + 0.08 * math.sin(6.2832 * 220.0 * x)) * env_ * 0.55)
    t.tocar(0.9, sopro, 0.8, 0.0)
    # --- sininhos: arpejo de Ré maior subindo (Ré, Fá#, Lá, Ré, Fá#, Lá, Ré), sino inarmônico (1 : 2,76 : 5,4), espalhados no estéreo
    escala = [1174.7, 1480.0, 1760.0, 2349.3, 2960.0, 3520.0, 4698.6]
    for k, f in enumerate(escala):
        t0 = 0.95 + k * 0.085
        m = int(0.9 * SR)
        sino = _ressoa(m, [(0, 1.0)], [(f, 7, 0.16), (f * 2.76, 14, 0.06), (f * 5.4, 24, 0.03)])
        t.tocar(t0, sino, 1.0, -0.6 + 1.2 * k / (len(escala) - 1))
    for k in range(10):                                          # brilhos soltos depois do arpejo
        f = rng.choice(escala[3:])
        m = int(0.6 * SR)
        t.tocar(1.6 + rng.random() * 0.7, _ressoa(m, [(0, 0.6)], [(f, 10, 0.12), (f * 2.76, 20, 0.04)]), 1.0, rng.uniform(-0.7, 0.7))
    t.eco(0.13, 0.28, 0.22)
    t.finalizar(0.8)
    return t


def moedas():
    """Chuva de moedas: ~16 tinidos inarmônicos (parciais 1 : 1,52 : 2,23) espalhados em 1,2 s."""
    t = Faixa(1.7)
    rng = random.Random(3)
    for k in range(16):
        t0 = (k / 16.0) ** 1.4 * 1.2 + rng.random() * 0.04
        f0 = rng.uniform(2600, 3900)
        m = int(0.35 * SR)
        som = []
        for i in range(m):
            x = i / SR
            v = (math.sin(6.2832 * f0 * x) + 0.6 * math.sin(6.2832 * f0 * 1.52 * x) + 0.35 * math.sin(6.2832 * f0 * 2.23 * x)) * math.exp(-x * 14)
            som.append(v * 0.22 * (1.0 - 0.4 * k / 16))
        t.tocar(t0, som, 1.0, rng.uniform(-0.7, 0.7))
    t.finalizar(0.7)
    return t


def fruta_surge():
    """A fruta sobe: varredura que sobe (400→1300 Hz) com trêmulo, cama em Ré maior que cresce e brilhos."""
    t = Faixa(2.2)
    rng = random.Random(4)
    n = int(1.8 * SR)
    s, fase = [], 0.0
    for i in range(n):
        x = i / SR
        f = 400 * (1300 / 400) ** (x / 1.8)
        fase += f / SR
        s.append(math.sin(6.2832 * fase) * (0.5 + 0.5 * math.sin(6.2832 * 9 * x)) * 0.22 * min(1, x / 0.3) * (1 - x / 1.8) ** 0.5)
    t.tocar(0, s, 1.0, 0.0)
    for nm, pan in (("D4", -0.4), ("F#4", 0.0), ("A4", 0.4), ("D5", 0.1)):
        t.tocar(0.2, corda_longa(nota(nm), 1.9, 0.12), 1.0, pan)
    for k in range(12):
        f = rng.choice([2349, 2960, 3520, 4699])
        m = int(0.4 * SR)
        t.tocar(0.5 + k * 0.11, [math.sin(6.2832 * f * (i / SR)) * math.exp(-(i / SR) * 10) * 0.13 for i in range(m)], 1.0, rng.uniform(-0.6, 0.6))
    t.eco(0.13, 0.3, 0.25)
    t.finalizar(0.75)
    return t


# ---------------------------------------------------------------------------- trilhas GENÉRICAS (todas as missões)
if __name__ == "__main__":
    PECAS = {"bau_pousa": bau_pousa, "bau_abertura": bau_abertura, "moedas": moedas, "fruta_surge": fruta_surge}
    for nome in (sys.argv[1:] or list(PECAS)):
        B.exportar(PECAS[nome](), nome)
