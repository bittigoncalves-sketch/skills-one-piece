"""Sons do OCEAN MAN (Stand), 23/12/2026. Síntese própria, só biblioteca padrão: nada de amostra de terceiros nem do mod.

    python3 -I tools/audio/gerar_sons_ocean_man.py            gera assets/audio/frutas_codex/ocean_man/*.wav e mede
    python3 -I tools/audio/gerar_sons_ocean_man.py --medir    só mede (arquivos e a mistura de cada técnica)
    ... --medir --mistura PASTA                               grava também a mistura de cada técnica, para ouvir fora do jogo

Depois de gerar, importar: tools/dev_tests/godot_seguro.sh --import
A cara do kit: ÁGUA (bolhas que sobem de tom + jorro de ruído) sobre um BAQUE grave, e METAL inarmônico para âncora, correntes e elos.
Mono (som espacial), 48 kHz / 16 bit, pico -3,7 dBFS como as faixas do Codex. O início de cada som de contato é seco: o ataque cai no quadro.
"""
import json
import math
import random
import re
import sys
import wave
from array import array
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sintese import RATE, TAU, banda, corpo_grave, env_ad, escalar, multiplicar, n_amostras, normalizar, passa_alta, passa_baixa, ruido, somar, varredura

RAIZ = Path(__file__).resolve().parents[2]
SAIDA = RAIZ / "assets/audio/frutas_codex/ocean_man"
ROTEIRO = RAIZ / "src/combat/akumas/ocean_man/sons.gd"
PICO_DB = -3.7
FPS = 30.0
AGUA = 2.6          # peso das camadas de água (jorro e bolhas) sobre o baque: sem isto o kit ficava só no grave e sumia em caixa pequena
rng = random.Random(1)


def bolhas(n, quantas, f0, f1, ganho, ini=0.0, fim=None):
    """Bolha de Minnaert: seno curto cujo tom sobe enquanto apaga. É o que o ouvido lê como água."""
    x = [0.0] * n
    fim = n / RATE if fim is None else fim
    for _ in range(quantas):
        p = n_amostras(rng.uniform(ini, fim))
        d = n_amostras(rng.uniform(0.018, 0.075))
        f = rng.uniform(f0, f1)
        g = 0.7 * AGUA * ganho * rng.uniform(0.3, 1.0)
        fase = 0.0
        for k in range(min(d, n - p)):
            u = k / d
            fase += TAU * f * (1.0 + 1.1 * u * u) / RATE
            x[p + k] += g * math.sin(fase) * min(1.0, k / 60.0) * math.exp(-4.5 * u)
    return x


def jorro(n, de, ate, ataque, queda, ganho=1.0, q=0.9, curva=0.6):
    """Ruído de água com a cor varrendo de `de` a `ate` Hz."""
    return escalar(multiplicar(banda(ruido(rng, n), varredura(n, de, ate, curva), q, 1), env_ad(n, ataque, queda)), AGUA * ganho)


def estalo(n, ganho, queda=0.003):
    return escalar(multiplicar(passa_alta(ruido(rng, n), 900, 1), env_ad(n, 0.0003, queda)), 0.45 * ganho)


def baque(n, f0, f1, queda, ganho=1.0):
    """Corpo grave com uma segunda voz acima: o peso continua audível em caixa que não faz subgrave."""
    return somar(corpo_grave(n, f0, f1, queda, 0.8 * ganho), corpo_grave(n, f0 * 2.9, f1 * 2.9, queda * 0.7, 0.55 * ganho))


def metal(n, f, queda, ganho=1.0, em=0.0):
    """Barra de ferro: parciais inarmônicos, os agudos morrem antes."""
    x = [0.0] * n
    ini = n_amostras(em)
    for r, g in ((1.0, 1.0), (1.007, 0.5), (2.76, 0.6), (5.40, 0.35), (8.93, 0.18)):
        if f * r > 16000:
            continue
        cai = queda / (0.6 + 0.4 * r)
        for i in range(ini, min(n, ini + n_amostras(cai * 7))):
            t = (i - ini) / RATE
            x[i] += ganho * g * math.sin(TAU * f * r * t) * math.exp(-t / cai) * min(1.0, (i - ini) / 12.0)
    return x


def sino(n, topo, curva=1.4):
    """Sobe até `topo` (0..1) e desce."""
    return [math.sin(math.pi * ((i / n) ** (math.log(0.5) / math.log(topo)))) ** curva for i in range(n)]


def calda(x, forca=2.0):
    m = max(abs(v) for v in x)
    return [math.tanh(1.25 * forca * v / m) for v in x]


def cauda(x, seg):
    """Apaga os últimos `seg` s: nenhum som é cortado no meio quando a técnica termina."""
    n, k = len(x), n_amostras(seg)
    return [v * min(1.0, (n - 1 - i) / k) for i, v in enumerate(x)]


# ------------------------------------------------------------------ peças
def punho_ar():
    n = n_amostras(0.2)
    return multiplicar(banda(ruido(rng, n), varredura(n, 500, 2100), 1.4, 1), sino(n, 0.62))


def punho():
    n = n_amostras(0.36)
    return calda(somar(baque(n, 210, 62, 0.075, 1.0), estalo(n, 0.9), jorro(n, 2000, 600, 0.001, 0.05, 0.9), bolhas(n, 9, 420, 1300, 0.28, 0.02, 0.2)))


def punho_pesado():
    n = n_amostras(0.46)
    return cauda(calda(somar(baque(n, 175, 44, 0.12, 1.2), estalo(n, 1.0, 0.004), jorro(n, 3200, 420, 0.001, 0.08, 1.0),
        bolhas(n, 16, 280, 1100, 0.3, 0.03, 0.33), metal(n, 620, 0.05, 0.12)), 1.8), 0.12)


def canhao():
    n = n_amostras(0.55)
    tiro = multiplicar(passa_baixa(ruido(rng, n), 850), env_ad(n, 0.001, 0.09))
    return cauda(calda(somar(baque(n, 150, 40, 0.15, 1.1), escalar(tiro, 2.2), estalo(n, 1.0, 0.005), jorro(n, 1800, 500, 0.02, 0.13, 0.4)), 2.0), 0.15)


def jato():
    n = n_amostras(0.5)
    return cauda(calda(somar(jorro(n, 2500, 520, 0.001, 0.1, 1.5, 0.8), baque(n, 160, 55, 0.09, 0.9), estalo(n, 0.8), bolhas(n, 26, 380, 1700, 0.3, 0.03, 0.38))), 0.12)


def tilintos(n, tempos, f0, f1, ganho, queda=0.03):
    return somar(*[metal(n, rng.uniform(f0, f1), queda, ganho * rng.uniform(0.6, 1.0), t) for t in tempos])


def corrente():
    n = n_amostras(0.44)
    elos = tilintos(n, [0.004 + i * 0.027 for i in range(15)], 1350, 2300, 0.5, 0.022)
    return cauda(calda(somar(elos, escalar(multiplicar(banda(ruido(rng, n), varredura(n, 600, 2400), 1.3, 1), sino(n, 0.7)), 0.8)), 1.3), 0.05)


def ancora():
    n = n_amostras(0.5)
    return cauda(calda(somar(metal(n, 236, 0.17, 0.9), metal(n, 391, 0.1, 0.45), baque(n, 170, 50, 0.1, 1.2), estalo(n, 1.1, 0.004),
        jorro(n, 3000, 700, 0.002, 0.08, 0.8), bolhas(n, 12, 350, 1200, 0.25, 0.04, 0.36)), 1.6), 0.15)


def ancora_chao():
    n = n_amostras(0.62)
    pedra = tilintos(n, [rng.uniform(0.03, 0.34) for _ in range(12)], 300, 900, 0.16, 0.008)
    return cauda(calda(somar(metal(n, 214, 0.2, 0.9), baque(n, 140, 36, 0.17, 1.5), estalo(n, 1.3, 0.007), jorro(n, 1500, 300, 0.001, 0.11, 1.1), pedra), 1.8), 0.18)


def puxao():
    n = n_amostras(0.6)
    elos = tilintos(n, [0.004 + 0.55 * (i / 13) ** 1.35 for i in range(13)], 900, 1700, 0.5, 0.03)
    agua = multiplicar(banda(ruido(rng, n), varredura(n, 260, 1100, 1.3), 1.2, 1), env_ad(n, 0.02, 0.3))
    return cauda(calda(somar(elos, escalar(agua, 1.0), bolhas(n, 14, 300, 900, 0.22)), 1.3), 0.1)


def succao():
    n = n_amostras(0.7)
    agua = multiplicar(banda(ruido(rng, n), varredura(n, 1500, 300, 0.8), 1.6, 1), env_ad(n, 0.012, 0.28))
    return cauda(calda(somar(escalar(agua, 1.6), baque(n, 60, 108, 0.35, 0.55), bolhas(n, 34, 220, 1000, 0.32, 0.0, 0.6)), 1.4), 0.2)


def elos():
    n = n_amostras(0.8)
    voltas = tilintos(n, [0.002, 0.055, 0.105, 0.15, 0.19, 0.225], 700, 1500, 0.55, 0.06)
    tranca = somar(metal(n, 330, 0.16, 0.9, 0.265), metal(n, 495, 0.1, 0.4, 0.265))
    return cauda(calda(somar(voltas, tranca, baque(n, 120, 52, 0.14, 0.9), estalo(n, 0.7), jorro(n, 900, 350, 0.004, 0.25, 0.6), bolhas(n, 14, 250, 800, 0.2)), 1.4), 0.2)


def pulso():
    n = n_amostras(0.46)
    return cauda(calda(somar(baque(n, 130, 58, 0.16, 1.2), metal(n, 392, 0.12, 0.28), jorro(n, 1400, 380, 0.002, 0.1, 0.8), bolhas(n, 14, 260, 900, 0.28, 0.02, 0.34))), 0.12)


def redemoinho():
    n = n_amostras(3.5)
    base = somar(escalar(passa_baixa(ruido(rng, n), 170), 3.0), banda(ruido(rng, n), varredura(n, 300, 1100, 1.4), 0.9, 1), escalar(banda(ruido(rng, n), varredura(n, 700, 2200, 1.4), 0.9, 1), 0.5))
    fase, x = 0.0, []
    for i, v in enumerate(base):          # gira cada vez mais depressa e cresce até o punho
        u = i / n
        fase += TAU * (0.9 + 2.0 * u) / RATE
        x.append(v * (0.62 + 0.38 * math.sin(fase)) * min(1.0, i / n_amostras(0.35)) * (0.55 + 0.45 * u))
    return cauda(calda(somar(x, bolhas(n, 120, 180, 800, 0.35)), 1.3), 0.12)


def punho_gigante():
    n = n_amostras(1.05)
    abalo = multiplicar(passa_baixa(ruido(rng, n), 260), env_ad(n, 0.004, 0.3))
    return cauda(calda(somar(baque(n, 130, 30, 0.34, 1.6), escalar(abalo, 1.8), estalo(n, 1.4, 0.008), jorro(n, 3600, 350, 0.001, 0.2, 1.3), bolhas(n, 40, 180, 1000, 0.3, 0.04, 0.8)), 2.0), 0.3)


def expulsao():
    n = n_amostras(0.85)
    return cauda(calda(somar(jorro(n, 700, 3200, 0.02, 0.26, 1.5, 0.7, 0.8), baque(n, 95, 40, 0.2, 0.9), bolhas(n, 40, 400, 1900, 0.24, 0.03, 0.65))), 0.25)


def travessia():
    n = n_amostras(0.95)
    ar = multiplicar(banda(ruido(rng, n), [400 + 1300 * math.sin(math.pi * i / n) for i in range(n)], 1.0, 1), sino(n, 0.42))
    return calda(somar(escalar(ar, 1.6), bolhas(n, 36, 400, 1600, 0.22, 0.05, 0.85)), 1.3)


def corte_dagua():
    n = n_amostras(0.45)
    return cauda(calda(somar(jorro(n, 4600, 900, 0.001, 0.07, 1.5, 1.6), baque(n, 190, 70, 0.06, 0.8), estalo(n, 0.9), bolhas(n, 16, 600, 2000, 0.26, 0.03, 0.34))), 0.12)


def onda():
    n = n_amostras(3.9)
    fundo = passa_baixa(ruido(rng, n), 130)
    espuma = banda(ruido(rng, n), varredura(n, 420, 1300, 1.5), 0.8, 1)
    x = []
    for i in range(n):
        u = i / n
        x.append((3.0 * fundo[i] + (0.35 + 0.65 * u) * espuma[i]) * min(1.0, 0.15 + u / 0.4) * (0.85 + 0.15 * math.sin(TAU * 1.3 * i / RATE)))
    return cauda(calda(somar(x, bolhas(n, 110, 250, 1300, 0.3)), 1.3), 0.1)


def captura():
    n = n_amostras(0.6)
    return cauda(calda(somar(jorro(n, 2400, 500, 0.002, 0.13, 1.5, 0.7), baque(n, 140, 48, 0.12, 1.0), estalo(n, 0.6), bolhas(n, 30, 240, 1300, 0.32, 0.02, 0.45))), 0.15)


def quebra():
    n = n_amostras(1.5)
    arrebenta = multiplicar(ruido(rng, n), env_ad(n, 0.003, 0.3))
    borrifo = multiplicar(passa_alta(ruido(rng, n), 2600, 1), [min(1.0, i / n_amostras(0.18)) * math.exp(-i / RATE / 0.4) for i in range(n)])
    return cauda(calda(somar(baque(n, 105, 28, 0.42, 1.7), escalar(banda(arrebenta, [900.0] * n, 0.6, 1), 3.2), escalar(borrifo, 0.6), estalo(n, 1.2, 0.008),
        bolhas(n, 90, 200, 1500, 0.3, 0.05, 1.2)), 2.0), 0.4)


PECAS = [punho_ar, punho, punho_pesado, canhao, jato, corrente, ancora, ancora_chao, puxao, succao, elos, pulso, redemoinho, punho_gigante, expulsao,
    travessia, corte_dagua, onda, captura, quebra]


def gravar(caminho, x):
    pcm = array("h", [int(round(max(-1.0, min(1.0, v)) * 32767)) for v in x])
    with wave.open(str(caminho), "wb") as w:
        w.setparams((1, 2, RATE, 0, "NONE", "NONE"))
        w.writeframes(pcm.tobytes())


# ------------------------------------------------------------------ medidas
def ler(caminho):
    with wave.open(str(caminho), "rb") as w:
        x = array("h", w.readframes(w.getnframes()))
        c = w.getnchannels()
        return [sum(x[i:i + c]) / c / 32768.0 for i in range(0, len(x), c)] if c > 1 else [v / 32768.0 for v in x]


def db(v):
    return 20.0 * math.log10(max(v, 1e-9))


def niveis(x):
    return db(max(abs(v) for v in x)), db(math.sqrt(sum(v * v for v in x) / len(x)))


def ataque_ms(x):
    """Do começo do arquivo até o som chegar a metade (-6 dB) do pico."""
    alvo = 0.5 * max(abs(v) for v in x)
    return next(i for i, v in enumerate(x) if abs(v) >= alvo) / RATE * 1000.0


def roteiro():
    bloco = re.search(r"const ROTEIRO := (\{.*?\n\})", ROTEIRO.read_text(encoding="utf-8"), re.S).group(1)
    return json.loads(bloco)


def misturar(eventos, sons):
    fim = max(int(q / FPS * RATE) + int(len(sons[s]) / tom) for q, s, _d, tom, _l in eventos) + 1
    x = [0.0] * fim
    for q, s, d, tom, _lugar in eventos:
        g, ini, som = 10 ** (d / 20.0), int(q / FPS * RATE), sons[s]
        for i in range(int((len(som) - 1) / tom)):
            p = i * tom
            k = int(p)
            x[ini + i] += g * (som[k] + (som[k + 1] - som[k]) * (p - k))
    return x


def medir(pasta_da_mistura=None):
    sons = {p.__name__: ler(SAIDA / (p.__name__ + ".wav")) for p in PECAS}
    print("arquivo            dur s   pico dB  medio dB  ataque ms")
    for nome, x in sons.items():
        pico, medio = niveis(x)
        print("%-16s %7.2f %9.1f %9.1f %10.1f" % (nome, len(x) / RATE, pico, medio, ataque_ms(x)))
    print("tecnica (mistura)  dur s   pico dB  medio dB   (sem a atenuacao da distancia)")
    for tecla, eventos in roteiro().items():
        x = misturar(eventos, sons)
        ini = int(eventos[0][0] / FPS * RATE)
        pico, medio = niveis(x[ini:])
        print("%-16s %7.2f %9.1f %9.1f" % (tecla, len(x) / RATE, pico, medio))
        if pasta_da_mistura:
            gravar(Path(pasta_da_mistura) / ("ocean_man_%s.wav" % tecla), x)
    print("outras frutas do Codex")
    for f in sorted(SAIDA.parent.glob("*/*.wav")):
        if f.parent != SAIDA:
            print("%-16s %7s %9.1f %9.1f" % ((f.parent.name + "/" + f.stem, "") + niveis(ler(f))))


if __name__ == "__main__":
    if "--medir" not in sys.argv:
        SAIDA.mkdir(parents=True, exist_ok=True)
        for i, peca in enumerate(PECAS):
            rng.seed(2312 + i)          # cada peça tem a própria semente: mexer numa não muda as outras
            gravar(SAIDA / (peca.__name__ + ".wav"), normalizar(peca(), PICO_DB, 0.0005))
    medir(sys.argv[sys.argv.index("--mistura") + 1] if "--mistura" in sys.argv else None)
