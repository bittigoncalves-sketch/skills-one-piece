# Rede simulada para os testes do co-op (30/11/2026)

`proxy_udp_simulado.py` põe latência, jitter e perda de pacotes UDP entre um cliente e o servidor ENet, **sem root** (o `tc netem` pede senha aqui).

```
godot --headless --path . --script tools/dev_tests/net_historia_suna_host_probe.gd &           # servidor na porta 24565
python3 tools/rede/proxy_udp_simulado.py --escuta 24600 --destino 127.0.0.1:24565 --latencia-ms 150 --jitter-ms 60 --perda 0.10 &
SOP_PORTA=24600 godot --headless --path . --script tools/dev_tests/net_historia_suna_client_probe.gd   # cliente PELO proxy
```
A latência é de IDA (o RTT é o dobro). `SOP_PORTA` nas sondas de cliente = porta do proxy (`join_room(ip, porta)`).
Não use `pkill -f proxy_udp_simulado` no mesmo comando que o contém (mata o próprio shell): guarde o PID.

## Resultados (30/11/2026, mapa de teste, 2 processos + proxy)
| Rede | Teste | Resultado |
|---|---|---|
| 80 ms ± 30, 3 % perda (RTT ~160 ms) | Suna Z do convidado | 330 de dano, 0 falhas |
| 150 ms ± 60, 10 % perda (RTT ~300 ms) | Suna Z | 330 de dano, 0 falhas |
| 150 ms ± 60, 10 % perda | Suna V (blocos → areia) | 1505 blocos, 0 falhas |
| 100 ms ± 40, 5 % perda | golpe básico, XP, vida, espelho, fruta, sumiço | 12 verificações, 0 falhas |

Limites: loopback com proxy em Python (não é internet real: sem NAT, sem rota variável, sem banda limitada); a sonda não mede o que o jogador SENTE (atraso do golpe, rubber-banding); mapa real não foi testado com perda.

## Mapa REAL sob perda (30/11/2026) — achou e corrigiu um defeito do espelho
Com `LOTE = 20` entidades por pacote e canal `unreliable_ordered`, a 100 ms ± 40 / 5 % de perda o convidado conhecia só 141 de ~220 entidades depois de 60 s (e 160-180 em 90 s). Causa provável: o pacote de 20 entidades (~2 KB) passava do MTU e fragmentava; sob perda e jitter, fragmentos se perdiam e o canal ordenado descartava os atrasados. **Correção:** `LOTE = 8` (~720 bytes, cabe num MTU) e canal `unreliable`. Depois: **220 de 220 entidades já na 1ª medida de 5 s**, tanto a 100 ms ± 40 / 5 % quanto a 150 ms ± 60 / 10 % de perda; 0 falhas; sondas de fixture sem rede também 0 falhas. (A divisão causal entre "MTU" e "canal ordenado" não foi isolada: mudei os dois juntos, o segundo teste só com o canal trocado ainda deu 180.)
`net_historia_real_client_probe` agora ESPERA até 90 s e exige >= 200 entidades conhecidas.
