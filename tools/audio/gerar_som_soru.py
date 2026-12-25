#!/usr/bin/env python3
"""Som do Soru (19/12/2026), sintetizado: pisões em rajada + "shun" de ar cortado. Uso: python3 tools/audio/gerar_som_soru.py"""
import math, random, struct, wave
from pathlib import Path

TAXA = 44100
DESTINO = Path(__file__).resolve().parents[2] / "assets" / "audio" / "soru"


def passa_banda(sinal, centro, q):
    """Filtro de estado variável; `centro(i)` em Hz (pode varrer)."""
    baixo = banda = 0.0
    saida = []
    for i, x in enumerate(sinal):
        f = 2.0 * math.sin(math.pi * min(centro(i), TAXA / 6.5) / TAXA)
        baixo += f * banda
        banda += f * (x - baixo - banda / q)
        saida.append(banda)
    return saida


def gravar(nome, sinal):
    pico = max(abs(v) for v in sinal) or 1.0
    with wave.open(str(DESTINO / nome), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(TAXA)
        w.writeframes(b"".join(struct.pack("<h", int(v / pico * 0.85 * 32767)) for v in sinal))


def shun(dur, de, ate):
    """Ar cortado: ruído com a frequência varrendo de `de` até `ate`, ataque seco e cauda curta."""
    n = int(dur * TAXA)
    ruido = [random.uniform(-1, 1) for _ in range(n)]
    s = passa_banda(ruido, lambda i: de * (ate / de) ** (i / n), 2.2)
    return [v * min(1.0, i / (0.008 * TAXA)) * (1.0 - i / n) ** 1.6 for i, v in enumerate(s)]


def pisoes(quantos, intervalo):
    """Os chutes no chão que dão o nome à técnica: batidas graves cada vez mais juntas."""
    saida = [0.0] * int((quantos * intervalo + 0.05) * TAXA)
    t = 0.0
    for k in range(quantos):
        ini = int(t * TAXA)
        for i in range(int(0.03 * TAXA)):
            env = math.exp(-i / (0.006 * TAXA))
            v = (math.sin(2 * math.pi * 130 * i / TAXA) + 0.6 * random.uniform(-1, 1)) * env * (0.5 + 0.5 * k / quantos)
            if ini + i < len(saida):
                saida[ini + i] += v
        t += intervalo * (1.0 - 0.5 * k / quantos)
    return saida


def somar(*camadas):
    """(sinal, atraso em s, volume)"""
    total = [0.0] * max(int(a * TAXA) + len(s) for s, a, _ in camadas)
    for s, atraso, vol in camadas:
        base = int(atraso * TAXA)
        for i, v in enumerate(s):
            total[base + i] += v * vol
    return total


if __name__ == "__main__":
    random.seed(19)
    DESTINO.mkdir(parents=True, exist_ok=True)
    gravar("partida.wav", somar((pisoes(8, 0.016), 0.0, 0.55), (shun(0.26, 700, 5200), 0.06, 1.0), (shun(0.10, 5000, 6500), 0.07, 0.5)))
    gravar("chegada.wav", somar((shun(0.16, 5200, 900), 0.0, 1.0), (pisoes(2, 0.02), 0.11, 0.7)))
