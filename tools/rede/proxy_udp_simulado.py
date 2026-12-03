#!/usr/bin/env python3
"""Proxy UDP que SIMULA uma rede ruim entre um cliente e um servidor ENet na mesma máquina (sem root, ao contrário do `tc netem`).
  proxy_udp_simulado.py --escuta 24600 --destino 127.0.0.1:24565 --latencia-ms 80 --jitter-ms 30 --perda 0.03 [--segundos 600]
Cada pacote, nos dois sentidos, espera `latencia ± jitter` ms e é descartado com a probabilidade `perda`. Imprime contagens ao sair (e a cada 10 s).
Atraso por pacote com fila ordenada por hora de entrega: pode reordenar (jitter), como a internet."""
import argparse, heapq, random, select, socket, sys, time

ap = argparse.ArgumentParser()
ap.add_argument("--escuta", type=int, required=True)
ap.add_argument("--destino", default="127.0.0.1:24565")
ap.add_argument("--latencia-ms", type=float, default=80.0, help="atraso de IDA (o de volta é igual: RTT = 2x)")
ap.add_argument("--jitter-ms", type=float, default=20.0)
ap.add_argument("--perda", type=float, default=0.02, help="probabilidade de descartar cada pacote (0..1)")
ap.add_argument("--segundos", type=float, default=900.0)
a = ap.parse_args()
host, porta = a.destino.rsplit(":", 1)
destino = (host, int(porta))

pub = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
pub.bind(("127.0.0.1", a.escuta))
cliente = None                      # endereço do cliente (um só por proxy)
up = None                           # socket para o servidor
fila = []                           # (hora, n, dados, sentido)
n = 0
cont = {"ida": 0, "volta": 0, "perdidos": 0}
fim = time.time() + a.segundos
prox = time.time() + 10.0

def agendar(dados, sentido):
    global n
    if random.random() < a.perda:
        cont["perdidos"] += 1
        return
    atraso = max(0.0, random.gauss(a.latencia_ms, a.jitter_ms)) / 1000.0
    n += 1
    heapq.heappush(fila, (time.time() + atraso, n, dados, sentido))

while time.time() < fim:
    socks = [pub] + ([up] if up else [])
    espera = 0.005 if fila else 0.05
    pronto, _, _ = select.select(socks, [], [], espera)
    for s in pronto:
        dados, de = s.recvfrom(65536)
        if s is pub:
            cliente = de
            if up is None:
                up = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
            agendar(dados, "ida")
        else:
            agendar(dados, "volta")
    agora = time.time()
    while fila and fila[0][0] <= agora:
        _, _, dados, sentido = heapq.heappop(fila)
        if sentido == "ida" and up is not None:
            up.sendto(dados, destino); cont["ida"] += 1
        elif sentido == "volta" and cliente is not None:
            pub.sendto(dados, cliente); cont["volta"] += 1
    if agora >= prox:
        prox = agora + 10.0
        print("proxy: ida=%d volta=%d perdidos=%d" % (cont["ida"], cont["volta"], cont["perdidos"]), flush=True)
print("proxy FIM: ida=%d volta=%d perdidos=%d" % (cont["ida"], cont["volta"], cont["perdidos"]), flush=True)
