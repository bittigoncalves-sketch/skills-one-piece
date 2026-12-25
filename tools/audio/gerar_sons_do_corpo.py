#!/usr/bin/env python3
"""Sons do CORPO do jogador/inimigos (09/12/2026, pedido do dono: "sons a se fazer ou baixar packs: dano, efeito de queda/pulo").

Sem internet nem pack licenciado à mão, os sons são SINTETIZADOS aqui (só biblioteca padrão) em camadas — o que separa um "pah" de brinquedo de um impacto de corpo:
  · CORPO (thud): senóide grave que cai de frequência, decaimento curto — o peso;
  · PELE/ROUPA (slap): ruído passa-faixa com ataque de 1–3 ms — o contato;
  · RESPIRO (esforço): ruído por formantes (vogal "ha"/"hup") — a voz sem palavra, para não soar de desenho animado;
  · CAUDA: ruído passa-baixa que morre devagar — o ambiente/terra;
  · ATERRISSAGEM: thud + cascalho (estalinhos esparsos) escalonados por peso (leve/média/pesada); QUEDA: vento descendente.
Cada som tem 3 variantes (sementes diferentes) para não virar metrônomo. Saída: assets/audio/corpo/*.wav (mono, 44,1 kHz, 16 bits).
Uso:  python3 tools/audio/gerar_sons_do_corpo.py            (reescreve tudo; determinístico)
"""
import math
import os
import random
import struct
import wave

TAXA = 44100
RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "audio", "corpo")


# ----------------------------------------------------------------------------- DSP básico
class Biquad:
    """Filtro biquad (RBJ). tipo: 'lp', 'hp', 'bp'."""

    def __init__(self, tipo, freq, q=0.707):
        w0 = 2 * math.pi * min(freq, TAXA * 0.45) / TAXA
        alfa = math.sin(w0) / (2 * q)
        c = math.cos(w0)
        if tipo == "lp":
            b0, b1, b2 = (1 - c) / 2, 1 - c, (1 - c) / 2
        elif tipo == "hp":
            b0, b1, b2 = (1 + c) / 2, -(1 + c), (1 + c) / 2
        else:  # bp (ganho de pico constante)
            b0, b1, b2 = alfa, 0.0, -alfa
        a0, a1, a2 = 1 + alfa, -2 * c, 1 - alfa
        self.b0, self.b1, self.b2 = b0 / a0, b1 / a0, b2 / a0
        self.a1, self.a2 = a1 / a0, a2 / a0
        self.x1 = self.x2 = self.y1 = self.y2 = 0.0

    def passo(self, x):
        y = self.b0 * x + self.b1 * self.x1 + self.b2 * self.x2 - self.a1 * self.y1 - self.a2 * self.y2
        self.x2, self.x1 = self.x1, x
        self.y2, self.y1 = self.y1, y
        return y


def n_amostras(seg):
    return int(seg * TAXA)


def ruido(rng, n):
    return [rng.uniform(-1.0, 1.0) for _ in range(n)]


def filtrar(sinal, tipo, freq, q=0.707, varredura=None):
    """Aplica o filtro; `varredura` = (freq_fim): a frequência desliza linearmente do início ao fim."""
    if varredura is None:
        f = Biquad(tipo, freq, q)
        return [f.passo(x) for x in sinal]
    saida = []
    n = len(sinal)
    f = None
    for i, x in enumerate(sinal):
        if i % 64 == 0:                       # recalcula os coeficientes a cada 64 amostras (suficiente para uma varredura suave)
            fr = freq + (varredura - freq) * i / max(n - 1, 1)
            novo = Biquad(tipo, fr, q)
            if f is not None:
                novo.x1, novo.x2, novo.y1, novo.y2 = f.x1, f.x2, f.y1, f.y2
            f = novo
        saida.append(f.passo(x))
    return saida


def env_exp(n, ataque_s, decai_s):
    """Envelope: sobe linear em `ataque_s`, cai exponencialmente com constante `decai_s`."""
    na = max(1, n_amostras(ataque_s))
    out = []
    for i in range(n):
        a = min(1.0, i / na)
        d = math.exp(-(i / TAXA) / max(decai_s, 1e-4))
        out.append(a * d)
    return out


def mult(a, b):
    return [x * y for x, y in zip(a, b)]


def soma(*sinais, n=None):
    n = n or max(len(s) for s in sinais)
    out = [0.0] * n
    for s in sinais:
        for i, v in enumerate(s):
            if i < n:
                out[i] += v
    return out


def ganho(s, g):
    return [x * g for x in s]


def atrasar(s, seg, n):
    d = n_amostras(seg)
    return ([0.0] * d + s)[:n]


def seno_caindo(n, f0, f1, decai_s, ataque_s=0.002, harm=0.0):
    """Senóide cuja frequência cai exponencialmente de f0 a f1 (o 'thud' do corpo). `harm` mistura o 2º harmônico (corpo menos puro)."""
    out = []
    fase = 0.0
    env = env_exp(n, ataque_s, decai_s)
    for i in range(n):
        t = i / TAXA
        f = f1 + (f0 - f1) * math.exp(-t / max(decai_s * 0.6, 1e-4))
        fase += 2 * math.pi * f / TAXA
        v = math.sin(fase) + harm * math.sin(2 * fase)
        out.append(v * env[i])
    return out


def formantes(rng, n, f1, f2, q=4.0, f1_fim=None, f2_fim=None):
    """Respiro/vogal sem palavra: ruído passando por dois formantes (varredura opcional)."""
    r = ruido(rng, n)
    a = filtrar(r, "bp", f1, q, f1_fim)
    b = filtrar(r, "bp", f2, q, f2_fim)
    return soma(a, ganho(b, 0.7), n=n)


def normalizar(s, pico=0.89):
    m = max(abs(x) for x in s) or 1.0
    return [x / m * pico for x in s]


def fade(s, ms=4):
    k = n_amostras(ms / 1000.0)
    s = list(s)
    for i in range(min(k, len(s))):
        g = i / k
        s[i] *= g
        s[-1 - i] *= g
    return s


def gravar(nome, s):
    os.makedirs(RAIZ, exist_ok=True)
    caminho = os.path.join(RAIZ, nome + ".wav")
    with wave.open(caminho, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(TAXA)
        w.writeframes(b"".join(struct.pack("<h", max(-32768, min(32767, int(x * 32767)))) for x in s))
    return caminho


# ----------------------------------------------------------------------------- os sons
def dano(rng, pesado):
    """Impacto num corpo: thud + tapa na roupa/pele + respiro de dor (sem voz cantada)."""
    dur = 0.46 if pesado else 0.26
    n = n_amostras(dur)
    f0, f1 = (150.0, 48.0) if pesado else (190.0, 80.0)
    f0 *= rng.uniform(0.92, 1.08)
    corpo = seno_caindo(n, f0, f1, 0.11 if pesado else 0.06, harm=0.35)
    tapa = mult(filtrar(ruido(rng, n), "bp", rng.uniform(1100, 1900), 1.1), env_exp(n, 0.0008, 0.018 if pesado else 0.010))
    estalo = mult(filtrar(ruido(rng, n), "hp", 3200), env_exp(n, 0.0005, 0.006))
    respiro = atrasar(
        mult(formantes(rng, n, rng.uniform(420, 560), rng.uniform(1250, 1500), 3.5, 360, 900),
             env_exp(n, 0.025, 0.09 if pesado else 0.06)), 0.012, n)
    cauda = mult(filtrar(ruido(rng, n), "lp", 650), env_exp(n, 0.002, 0.14 if pesado else 0.07))
    s = soma(ganho(corpo, 1.0 if pesado else 0.85), ganho(tapa, 0.85), ganho(estalo, 0.35), ganho(respiro, 0.5 if pesado else 0.32), ganho(cauda, 0.28), n=n)
    return fade(normalizar(s, 0.92 if pesado else 0.84))


def pulo(rng):
    """Esforço do pulo: 'hup' curto (formantes subindo) + roupa se mexendo + toque do pé que sai do chão."""
    n = n_amostras(0.28)
    hup = mult(formantes(rng, n, 380, 1050, 3.0, 640, 1500), env_exp(n, 0.03, 0.07))
    roupa = mult(filtrar(ruido(rng, n), "bp", 1500, 0.8, 3200), env_exp(n, 0.04, 0.09))
    pe = mult(seno_caindo(n, 120.0, 70.0, 0.04), env_exp(n, 0.001, 0.05))
    pe = atrasar(pe, 0.0, n)
    s = soma(ganho(hup, 0.55), ganho(roupa, 0.4), ganho(pe, 0.55), n=n)
    return fade(normalizar(s, 0.72))


def aterrissagem(rng, peso):
    """peso 0 leve · 1 média · 2 pesada: thud do corpo + cascalho (estalinhos) + poeira; a pesada ganha um estrondo grave e respiro de impacto."""
    dur = (0.20, 0.34, 0.62)[peso]
    n = n_amostras(dur)
    f0, f1 = ((120.0, 62.0), (96.0, 50.0), (78.0, 34.0))[peso]
    corpo = seno_caindo(n, f0 * rng.uniform(0.95, 1.05), f1, (0.05, 0.09, 0.2)[peso], harm=0.25)
    chao = mult(filtrar(ruido(rng, n), "bp", (1400, 1000, 700)[peso], 0.9), env_exp(n, 0.001, (0.025, 0.05, 0.1)[peso]))
    poeira = mult(filtrar(ruido(rng, n), "lp", (900, 700, 500)[peso]), env_exp(n, 0.004, (0.08, 0.14, 0.3)[peso]))
    cascalho = [0.0] * n
    for _ in range((3, 7, 14)[peso]):                        # estalinhos esparsos: pedrinhas
        t0 = rng.uniform(0.01, dur * 0.75)
        i0 = n_amostras(t0)
        comp = n_amostras(rng.uniform(0.002, 0.006))
        amp = rng.uniform(0.25, 0.7) * (1.0 - t0 / dur)
        for k in range(comp):
            if i0 + k < n:
                cascalho[i0 + k] += rng.uniform(-1, 1) * amp * (1 - k / comp)
    cascalho = filtrar(cascalho, "hp", 1800)
    camadas = [ganho(corpo, 1.0), ganho(chao, 0.7), ganho(poeira, 0.35), ganho(cascalho, 0.5 + 0.2 * peso)]
    if peso == 2:
        estrondo = mult(filtrar(ruido(rng, n), "lp", 160), env_exp(n, 0.004, 0.28))
        respiro = atrasar(mult(formantes(rng, n, 450, 1300, 3.5, 330, 800), env_exp(n, 0.03, 0.12)), 0.02, n)
        camadas += [ganho(estrondo, 0.9), ganho(respiro, 0.3)]
    return fade(normalizar(soma(*camadas, n=n), (0.62, 0.78, 0.95)[peso]))


def vento_de_queda(rng):
    """Vento de queda livre: ruído que fica mais agudo e mais forte (descida acelerando) — one-shot de 1,2 s."""
    n = n_amostras(1.2)
    r = ruido(rng, n)
    vento = filtrar(r, "bp", 380, 0.8, 1700)
    sub = filtrar(ruido(rng, n), "lp", 220)
    env = [min(1.0, (i / n) ** 1.4 * 1.15) * (1.0 if i < n * 0.85 else max(0.0, (n - i) / (n * 0.15))) for i in range(n)]
    return fade(normalizar(mult(soma(vento, ganho(sub, 0.5), n=n), env), 0.6), 20)


def main():
    feitos = []
    for v in range(1, 4):
        feitos.append(gravar("dano_leve_%d" % v, dano(random.Random(1000 + v), False)))
        feitos.append(gravar("dano_pesado_%d" % v, dano(random.Random(2000 + v), True)))
        feitos.append(gravar("pulo_%d" % v, pulo(random.Random(3000 + v))))
        for peso, nome in enumerate(("leve", "media", "pesada")):
            feitos.append(gravar("aterrissagem_%s_%d" % (nome, v), aterrissagem(random.Random(4000 + 10 * peso + v), peso)))
    feitos.append(gravar("queda_vento", vento_de_queda(random.Random(5000))))
    for f in feitos:
        print("ok", os.path.relpath(f))
    print("%d arquivos em %s" % (len(feitos), os.path.relpath(RAIZ)))


if __name__ == "__main__":
    main()
