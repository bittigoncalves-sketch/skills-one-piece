#!/usr/bin/env python3
"""Quanto resta da janela de 5 h do Claude Code (ciclo de melhorias, 22/12/2026: docs/agentes/CICLO_DE_MELHORIAS.md).

Lê o que a barra de status do JJJ já grava (~/dev/jjj/dados/status_claude.json). Só a barra de status recebe esse número.
Diz SEGUIR ou PAUSAR e o horário para agendar `continuar`. Saída: 0 SEGUIR, 3 PAUSAR, 4 SEM DADO.
"""
import json, os, sys, time

ARQUIVO = os.path.expanduser("~/dev/jjj/dados/status_claude.json")
PAUSA = 5.0          # % restante em que o ciclo para
FOLGA = 180          # s depois da recarga para a mensagem `continuar`
VELHO = 900          # s sem atualização: o número pode estar atrasado

try:
    with open(ARQUIVO) as f:
        d = json.load(f)
except (OSError, ValueError):
    d = {}
resta, recarga, semana = d.get("cinco_livre"), int(d.get("cinco_reset") or 0), d.get("sete_livre")
agora = time.time()
if recarga and agora >= recarga:
    print("SEGUIR: a janela já recarregou")
    sys.exit(0)
if resta is None:
    if semana is not None:      # logo após a recarga a janela de 5 h some até a primeira resposta
        print("SEGUIR: janela de 5 h nova, ainda sem número; 7 dias: resta %.0f%%" % semana)
        sys.exit(0)
    print("SEM DADO em %s" % ARQUIVO)
    sys.exit(4)
idade = int(agora - d.get("ts", 0))
texto = "resta %.0f%% das 5 h, recarga %s; 7 dias: resta %s%s" % (resta, time.strftime("%H:%M", time.localtime(recarga)),
    "—" if semana is None else "%.0f%%" % semana, " (ATENÇÃO: leitura de %d min atrás)" % (idade // 60) if idade > VELHO else "")
if resta > PAUSA:
    print("SEGUIR: " + texto)
    sys.exit(0)
t = time.localtime(recarga + FOLGA)
print("PAUSAR: %s\ncron: %d %d %d %d *   (uma vez, mensagem: continuar)" % (texto, t.tm_min, t.tm_hour, t.tm_mday, t.tm_mon))
sys.exit(3)
