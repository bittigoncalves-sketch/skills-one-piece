"""Sons da GORO GORO — receita NOVA (09/12/2026, relatório de teste: "o som da eletricidade precisa ser trocado"). Só biblioteca padrão.

    python3 -I tools/audio/gerar_sons_goro_v2.py

Sobrescreve assets/mine_piece/goro/sons/goro_<cue>.wav com os MESMOS nomes (nenhum ponto de uso muda). A receita anterior (`tools/generate_goro_mp_audio.py`) era
crepitar + zumbido de rede; esta imita uma descarga real em quatro camadas, cada uma com uma função na cabeça do jogador:
  1. ESTALO: transiente de banda larga de ~3 ms + "toque" metálico em 2–4 kHz (o canal de plasma que se forma) — é o que o ouvido lê como "raio".
  2. ZAP: varredura DESCENDENTE rápida (9 kHz → 400 Hz em 80–250 ms) com modulação de anel: a assinatura do arco elétrico e dos efeitos de ficção.
  3. CHIADO: ruído passa-faixa 3–9 kHz picotado por cliques ao acaso (ionização do ar), curto.
  4. TROVÃO: ruído passa-baixa com ECOS que chegam atrasados e mais graves (reflexo no relevo) + baque sub-grave que cai de frequência.
O trovão vem DEPOIS do estalo (atraso por técnica), então "caiu longe" soa longe. Pico −3 dBFS, mono 48 kHz/16 bit.
"""
import math
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sintese import *   # noqa: F401,F403

OUT = Path(__file__).resolve().parents[2] / "assets" / "mine_piece" / "goro" / "sons"


def estalo_seco(rng, n, ganho=1.0, toque_hz=3000):
    """Transiente de banda larga + toque metálico curto no início de n amostras."""
    ataque = [0.0] * n
    for k in range(min(n, 220)):
        ataque[k] = (rng.random() * 2 - 1) * math.exp(-k / 38.0) * ganho
    toque = tilintar(n, [(toque_hz, 0.7), (toque_hz * 1.52, 0.4), (toque_hz * 2.3, 0.25)], 0.05, 0.35 * ganho)
    return somar(ataque, toque)


def zap(rng, n, de=9000, ate=400, queda=0.12, anel_hz=70, ganho=1.0):
    """Varredura descendente com modulação de anel, envelope rápido."""
    fase = 0.0
    saida = []
    for i in range(n):
        t = i / n
        f = de * (ate / de) ** (t ** 0.6)
        fase += TAU * f / RATE
        v = math.sin(fase) + 0.45 * math.sin(2.01 * fase) + 0.2 * (rng.random() * 2 - 1)
        v *= 0.6 + 0.4 * math.sin(TAU * anel_hz * i / RATE)
        saida.append(v * ganho)
    return multiplicar(saida, env_ad(n, 0.001, queda))


def chiado(rng, n, densidade=160, ganho=0.6):
    base = banda(ruido(rng, n), [6000.0] * n, q=1.2)
    cliques = [0.0] * n
    for _ in range(int(densidade * n / RATE)):
        p = rng.randrange(0, max(1, n - 60))
        g = rng.uniform(0.3, 1.0)
        for k in range(60):
            cliques[p + k] += g * (rng.random() * 2 - 1) * math.exp(-k / 9.0)
    return escalar(somar(escalar(base, 0.5), cliques), ganho)


def trovao_rolando(rng, n, grave=55, cauda=1.2, ecos=5, lp=520):
    """Rumor grave com ecos (reflexos) cada vez mais graves e fracos + baque sub-grave."""
    rumor = multiplicar(passa_baixa(ruido(rng, n), lp), env_ad(n, 0.05, cauda))
    trilhas = [rumor]
    for e in range(1, ecos + 1):
        atraso = n_amostras(0.09 * e + rng.uniform(0.0, 0.07))
        if atraso >= n:
            break
        eco = passa_baixa(ruido(rng, n - atraso), lp * (0.8 ** e))
        eco = multiplicar(eco, env_ad(n - atraso, 0.08, cauda * 0.8))
        trilhas.append([0.0] * atraso + escalar(eco, 0.7 ** e))
    baque = corpo_grave(n, grave * 2.4, grave * 0.65, cauda * 0.45, 1.0)
    return somar(escalar(somar(*trilhas), 1.0), escalar(baque, 0.75))


def deslocar(trilha, seg):
    return [0.0] * n_amostras(seg) + trilha


def montar(duracao, camadas):
    n = n_amostras(duracao)
    saida = [0.0] * n
    for atraso, trilha, g in camadas:
        o = n_amostras(atraso)
        for i, v in enumerate(trilha):
            if o + i >= n:
                break
            saida[o + i] += v * g
    return saida


def carga(rng):
    n = n_amostras(0.8)
    subida = [(i / n) ** 1.6 for i in range(n)]
    arco = multiplicar(banda(ruido(rng, n), [4500.0] * n, q=2.0), subida)
    zumbe = multiplicar([math.sin(TAU * 150 * i / RATE) * (0.5 + 0.5 * math.sin(TAU * 11 * i / RATE)) for i in range(n)], [0.35 * s for s in subida])
    return somar(escalar(arco, 0.7), zumbe, multiplicar(chiado(rng, n, 220), subida))


def estalo(rng):
    return montar(0.35, [(0.0, estalo_seco(rng, n_amostras(0.12)), 1.0), (0.0, zap(rng, n_amostras(0.12), 8000, 800, 0.05), 0.5), (0.02, chiado(rng, n_amostras(0.25), 120), 0.5)])


def vari_trovao(rng):
    return montar(1.1, [(0.0, estalo_seco(rng, n_amostras(0.15), 1.0), 1.0), (0.0, zap(rng, n_amostras(0.2), 9000, 500, 0.09), 0.7),
                        (0.12, trovao_rolando(rng, n_amostras(0.95), 70, 0.5, 3, 800), 0.9), (0.03, chiado(rng, n_amostras(0.4), 160), 0.5)])


def el_thor_feixe(rng):
    n = n_amostras(1.6)
    feixe = multiplicar(somar(banda(ruido(rng, n), varredura(n, 2000, 6500, 1.0), q=1.8), [0.25 * math.sin(TAU * 110 * i / RATE) for i in range(n)]), env_ad(n, 0.02, 0.8))
    return montar(1.6, [(0.0, estalo_seco(rng, n_amostras(0.15), 1.0, 2400), 1.0), (0.0, feixe, 0.8), (0.1, chiado(rng, n_amostras(1.4), 200), 0.5),
                        (0.2, trovao_rolando(rng, n_amostras(1.3), 55, 0.7, 4, 650), 0.8)])


def el_thor_queda(rng):
    return montar(2.0, [(0.0, estalo_seco(rng, n_amostras(0.2), 1.0, 2200), 1.0), (0.0, zap(rng, n_amostras(0.3), 9500, 300, 0.14, 55), 0.8),
                        (0.18, trovao_rolando(rng, n_amostras(1.8), 46, 1.1, 6, 480), 1.0), (0.05, chiado(rng, n_amostras(0.6), 200), 0.5)])


def sango_raio(rng):
    camadas = []
    for k in range(7):
        t0 = 0.02 + 0.115 * k
        camadas.append((t0, estalo_seco(rng, n_amostras(0.06), rng.uniform(0.6, 1.0), rng.uniform(2400, 4200)), 1.0))
        camadas.append((t0, zap(rng, n_amostras(0.1), rng.uniform(7000, 10000), 700, 0.06, 60 + 8 * k), 0.55))
    camadas.append((0.25, trovao_rolando(rng, n_amostras(0.8), 80, 0.3, 2, 850), 0.7))
    return montar(1.05, camadas)


def mamaragan_trovao(rng):
    return montar(2.5, [(0.0, estalo_seco(rng, n_amostras(0.18), 1.0, 2000), 0.9), (0.0, zap(rng, n_amostras(0.35), 8000, 250, 0.16, 45), 0.7),
                        (0.25, trovao_rolando(rng, n_amostras(2.2), 42, 1.4, 7, 430), 1.0)])


def raigo_chamado(rng):
    n = n_amostras(1.2)
    sub = [0.55 * math.sin(TAU * (30 + 34 * (i / n) ** 2) * i / RATE) * (i / n) ** 1.3 for i in range(n)]
    rumor = multiplicar(passa_baixa(ruido(rng, n), 420), [0.9 * (i / n) ** 1.9 for i in range(n)])
    return somar(sub, rumor, multiplicar(chiado(rng, n, 90, 0.4), [(i / n) ** 2.4 for i in range(n)]))


def raigo_impacto(rng):
    return montar(3.0, [(0.0, estalo_seco(rng, n_amostras(0.25), 1.0, 1800), 1.0), (0.0, zap(rng, n_amostras(0.4), 9000, 200, 0.2, 40), 0.8),
                        (0.2, trovao_rolando(rng, n_amostras(2.7), 36, 1.6, 8, 380), 1.0), (0.05, chiado(rng, n_amostras(0.8), 260), 0.5)])


def kari_krash(rng):
    return montar(0.9, [(0.0, estalo_seco(rng, n_amostras(0.12), 1.0, 3400), 1.0), (0.0, zap(rng, n_amostras(0.15), 9500, 900, 0.06, 90), 0.8),
                        (0.05, trovao_rolando(rng, n_amostras(0.8), 90, 0.3, 2, 1000), 0.8), (0.0, chiado(rng, n_amostras(0.3), 260), 0.6)])


def passiva(rng):
    return montar(0.5, [(0.0, estalo_seco(rng, n_amostras(0.08), 0.7, 3800), 0.9), (0.0, zap(rng, n_amostras(0.18), 9000, 1500, 0.07, 120), 0.6), (0.02, chiado(rng, n_amostras(0.3), 180), 0.5)])


CUES = {
    "carga": carga, "estalo": estalo, "vari_trovao": vari_trovao,
    "el_thor_feixe": el_thor_feixe, "el_thor_queda": el_thor_queda, "sango_raio": sango_raio,
    "mamaragan_trovao": mamaragan_trovao, "raigo_chamado": raigo_chamado, "raigo_impacto": raigo_impacto,
    "kari_krash": kari_krash, "passiva": passiva,
}


def main():
    for i, (nome, fn) in enumerate(CUES.items()):
        salvar(OUT / f"goro_{nome}.wav", fn(random.Random(9021 + i)))
        print("ok", nome)


if __name__ == "__main__":
    main()
