#!/usr/bin/env python3
"""Roda testes headless depressa: relógio solto (--fixed-fps), vários em paralelo e user:// isolado por processo.

Uso:  python3 tools/dev_tests/rodar.py alvida buggy test_faina      (nome exato ou pedaço do nome)
      -j N   processos em paralelo      --tempo-real   sem acelerar      --logs PASTA
O que falhar acelerado é repetido sozinho em tempo real: algum código usa o relógio da máquina e não o do jogo.
Testes de rede (abrem outros processos ou portas) rodam um por vez e em tempo real. O save real nunca é tocado.
"""
import argparse, concurrent.futures as cf, os, pathlib, queue, re, subprocess, sys, tempfile, time

RAIZ = pathlib.Path(__file__).resolve().parents[2]
GODOT = os.environ.get("GODOT", "/home/gabriel-bitti/Downloads/Godot_v4.6.3-stable_linux.x86_64")
FALHA = re.compile(r"❌|FALHOU|\bFALHA\s|SCRIPT ERROR")
REDE = re.compile(r"create_process|create_server|create_client")
MB_POR_PROCESSO = 900          # medido: ~550 MB por teste do Modo História, com folga


def processos() -> int:
    livre = next((int(l.split()[1]) // 1024 for l in open("/proc/meminfo") if l.startswith("MemAvailable")), 2000)
    return max(1, min(4, livre // MB_POR_PROCESSO, (os.cpu_count() or 4) // 2))


def rodar(teste: pathlib.Path, logs: pathlib.Path, casas: queue.Queue, acelerar: bool, limite: int):
    casa = casas.get()
    log = logs / f"{teste.stem}{'' if acelerar else '.tempo_real'}.log"
    cmd = [GODOT, "--headless", *(["--fixed-fps", "60"] if acelerar else []), "--path", str(RAIZ), "--script", str(teste.relative_to(RAIZ))]
    inicio = time.time()
    try:
        with open(log, "w") as saida:
            rc = subprocess.run(cmd, stdout=saida, stderr=subprocess.STDOUT, timeout=limite, env={**os.environ, "XDG_DATA_HOME": casa}).returncode
    except subprocess.TimeoutExpired:
        rc = 124
    finally:
        casas.put(casa)
    linhas = [l.strip() for l in log.read_text(errors="replace").splitlines() if FALHA.search(l)]
    return teste, rc, linhas, time.time() - inicio, log


def mostrar(r, marca=""):
    teste, rc, linhas, s, log = r
    ok = rc == 0 and not linhas
    print(f"{'ok   ' if ok else 'FALHA'} {teste.stem}  {s:.0f}s{marca}", flush=True)
    if not ok:
        for l in linhas[:5]:
            print("      " + l[:200])
        print(f"      rc={rc} log={log}", flush=True)
    return ok


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("testes", nargs="+")
    ap.add_argument("-j", type=int, default=0)
    ap.add_argument("--tempo-real", action="store_true")
    ap.add_argument("--limite", type=int, default=600, help="segundos por teste")
    ap.add_argument("--logs", default="")
    a = ap.parse_args()
    pasta = RAIZ / "tools" / "dev_tests"
    todos = sorted(pasta.glob("test_*.gd"))
    escolhidos = []
    for nome in a.testes:
        achados = [t for t in todos if t.stem == nome.removesuffix(".gd")] or [t for t in todos if nome in t.stem]
        if not achados:
            print(f"nenhum teste com '{nome}'")
            return 2
        escolhidos += [t for t in achados if t not in escolhidos]
    logs = pathlib.Path(a.logs or tempfile.mkdtemp(prefix="testes_sop_"))
    logs.mkdir(parents=True, exist_ok=True)
    j = a.j or processos()
    casas: queue.Queue = queue.Queue()
    for i in range(j):
        casas.put(str(logs / f"user_{i}"))
    de_rede = [t for t in escolhidos if REDE.search(t.read_text(errors="replace"))]
    soltos = [t for t in escolhidos if t not in de_rede]
    print(f"{len(escolhidos)} testes · {j} em paralelo · {'tempo real' if a.tempo_real else 'acelerado'} · logs em {logs}", flush=True)
    inicio = time.time()
    falharam, repetir = [], []
    with cf.ThreadPoolExecutor(j) as fila:
        for f in cf.as_completed([fila.submit(rodar, t, logs, casas, not a.tempo_real, a.limite) for t in soltos]):
            if not mostrar(f.result()):
                (falharam if a.tempo_real else repetir).append(f.result()[0])
    for t in repetir + de_rede:
        if not mostrar(rodar(t, logs, casas, False, a.limite), "  (tempo real)"):
            falharam.append(t)
    print(f"\n{len(escolhidos) - len(falharam)}/{len(escolhidos)} passaram em {time.time() - inicio:.0f}s"
          + ("; falharam: " + ", ".join(t.stem for t in falharam) if falharam else ""))
    return 1 if falharam else 0


if __name__ == "__main__":
    sys.exit(main())
