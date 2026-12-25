"""Sons provisórios (síntese) da Mera Mera. Uso: python3 tools/mera/gerar_audio_mera.py -> assets/mera/audio/*.wav"""
import numpy as np, wave, os
SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "mera", "audio"); os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(11)

def passa_baixa(x, k):
    y = np.cumsum(x); y[k:] = y[k:] - y[:-k]; return y / k
def ruido_cor(n, k): return passa_baixa(rng.standard_normal(n + k), k)[k:] 
def env(n, a, d): 
    t = np.arange(n) / SR; return np.minimum(t / max(a, 1e-4), 1) * np.exp(-t / d)
def crepitar(n, dens):
    x = np.zeros(n); idx = rng.random(n) < dens / SR
    x[idx] = rng.standard_normal(idx.sum()) * rng.random(idx.sum()) * 1.5
    return passa_baixa(x, 3)
def salvar(nome, x):
    x = x / (np.abs(x).max() + 1e-9) * 0.85
    with wave.open(os.path.join(OUT, nome + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())

def rugido(dur, grave, subida=0.0):
    n = int(SR * dur); t = np.arange(n) / SR
    r = ruido_cor(n, grave) * (1 + subida * t / dur)
    return r

# carga: fogo que cresce com crepitar
n = int(SR * 1.3); t = np.arange(n) / SR
salvar("mera_carga", rugido(1.3, 40, 2.0) * np.minimum(t / 1.0, 1) * 0.6 + crepitar(n, 220) * 0.6)
# hiken: whoosh agudo -> rugido
n = int(SR * 0.9); t = np.arange(n) / SR
whoosh = ruido_cor(n, 12) * np.exp(-((t - 0.25) / 0.2) ** 2)
salvar("mera_hiken", whoosh * 1.2 + rugido(0.9, 60) * env(n, 0.02, 0.35) * 0.9 + crepitar(n, 300) * 0.4)
# enjomo: giro crescente e muro acendendo
n = int(SR * 1.6); t = np.arange(n) / SR
giro = ruido_cor(n, 25) * (0.5 + 0.5 * np.sin(2 * np.pi * (2 + 6 * t / 1.6) * t)) * np.minimum(t / 0.5, 1)
salvar("mera_enjomo", giro + rugido(1.6, 70, 1.0) * np.minimum(t / 0.6, 1) * np.exp(-np.maximum(t - 1.0, 0) / 0.4) * 0.8 + crepitar(n, 350) * 0.5)
# entei: rugido grave e longo
n = int(SR * 1.9); t = np.arange(n) / SR
sub = np.sin(2 * np.pi * (55 + 25 * t) * t) * 0.6
salvar("mera_entei", rugido(1.9, 110, 1.5) * env(n, 0.3, 1.2) * 1.2 + sub * env(n, 0.4, 1.0) + crepitar(n, 250) * 0.4)
# explosao
n = int(SR * 2.0); t = np.arange(n) / SR
boom = np.sin(2 * np.pi * (80 * np.exp(-t * 2.2) + 28) * t) * np.exp(-t / 0.5)
salvar("mera_explosao", boom * 1.4 + rugido(2.0, 50) * env(n, 0.005, 0.5) + crepitar(n, 400) * np.exp(-t / 0.9) * 0.7)
print(sorted(os.listdir(OUT)))
