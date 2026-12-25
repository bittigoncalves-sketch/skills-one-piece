# Timão, rodas, âncoras, tubo, juntas e punhos do guardião (executado dentro de salto_pirata_v7.py).
g = guardiao


def timao(nome, junta, centro, R, grosso, punhos=True):
    bm = nova()
    aro(bm, centro, R, grosso, eixo=(0, 1, 0), n=28, m=8)
    aro(bm, centro, R * .3, grosso * .7, eixo=(0, 1, 0), n=16, m=6)
    for k in range(8):
        a = 2 * math.pi * k / 8
        u = Vector((math.sin(a), 0, math.cos(a)))
        tubo(bm, [centro, centro + u * R * S], [grosso * .55 * S] * 2, 7)
        if punhos:
            tubo(bm, [centro + u * (R + grosso * .5) * S, centro + u * (R * 1.3) * S, centro + u * (R * 1.52) * S],
                 [grosso * .6 * S, grosso * .9 * S, grosso * .45 * S], 8)
    bola(bm, centro + Vector((0, -grosso * S, 0)), R * .2, grosso, R * .2, mat=1)
    da_bm(nome, bm, g, junta, [STAND_F, LUZ], traco=1.0, uvf=UVS)


UVS = lambda co: ((co.x / S + 201) / 1344, 1 - (698 - co.z / S) / 756)
STAND_F = folha_mat('stand')
timao('Stand timao', 'cabeca', P(0, 96, -52), 38, 5.6)
timao('Stand timao cinto', 'quadril', P(0, 376, -66), 17, 3.6, punhos=False)
for s_ in (-1, 1):
    bm = nova()
    tubo(bm, [P(s_ * 44, 141, -4), P(s_ * 55, 141, -4)], [15 * S, 15 * S], 12)
    aro(bm, P(s_ * 56, 141, -4), 9, 3, eixo=(1, 0, 0), mat=1)
    tubo(bm, [P(s_ * 55, 141, -4), P(s_ * 68, 141, -4), P(s_ * 72, 141, -4)], [4 * S, 6 * S, 2 * S], 8, mat=1)
    da_bm('Stand roda da orelha %+d' % s_, bm, g, 'cabeca', [METAL_G, OURO])
# âncoras dos ombros: uma malha só (argola, haste, travessa, braços em arco e unhas)
for s_, l in ((1, 'd'), (-1, 'e')):
    q = Quaternion((0, 1, 0), math.radians(s_ * 34))
    c = P(s_ * 126, 194, -6)
    at = lambda x, z, y=0: c + q @ Vector((x * S, y * S, z * S))
    bm = nova()
    aro(bm, at(0, 27), 7.5, 3, eixo=(0, 1, 0))
    tubo(bm, [at(0, 20), at(0, -24)], [4.4 * S, 4.4 * S], 8, achata=.8)
    tubo(bm, [at(-13, 12), at(13, 12)], [3.4 * S] * 2, 8)
    arco = [at(23 * math.sin(a), -8 - 18 * math.cos(a)) for a in np.linspace(-1.35, 1.35, 13)]
    tubo(bm, arco, [3 * S] + [4.4 * S] * 11 + [3 * S], 8, achata=.8)
    for fim_, sx in ((arco[0], -1), (arco[-1], 1)):
        tubo(bm, [fim_ + q @ Vector((sx * 2 * S, 0, -3 * S)), fim_ + q @ Vector((sx * 4 * S, 0, 8 * S)), fim_ + q @ Vector((sx * 2 * S, 0, 17 * S))],
             [8.5 * S, 5 * S, .4 * S], 6, achata=.45)
    da_bm('Stand ancora ' + l, bm, g, 'ombreira_' + l, [OURO], traco=1.2)
# pescoço e mangueira: saem da roda da orelha e vão por trás do ombro
bm = nova()
tubo(bm, [P(0, 158, 2), P(0, 208, 2)], [27 * S, 29 * S], 14, mat=0)
aro(bm, P(0, 202, 2), 28, 3.2, eixo=(0, 0, 1), mat=1)
aro(bm, P(0, 166, 2), 26, 2.6, eixo=(0, 0, 1), mat=1)
da_bm('Stand pescoco', bm, g, 'peito', [METAL_G, OURO], traco=1.1)
pts = [P(70, 141, -4), P(88, 150, 20), P(78, 190, 52), P(52, 222, 60), P(30, 240, 46)]
curva = []
for t in np.linspace(0, 1, 40):
    q_ = [p.copy() for p in pts]
    while len(q_) > 1:
        q_ = [a_.lerp(b_, t) for a_, b_ in zip(q_, q_[1:])]
    curva.append(q_[0])
bm = nova()
tubo(bm, curva, [(6.4 if i % 3 else 4.8) * S for i in range(40)], 9)
da_bm('Stand mangueira', bm, g, 'peito', [MANGUEIRA], traco=.9)
juntas_redondas(g, METAL_G, (('braco_', 14), ('antebraco_', 13), ('coxa_', 17), ('canela_', 22), ('pe_', 14), ('mao_', 12)))
for s_, l in ((1, 'd'), (-1, 'e')):                                          # joelheira: tampa o vão entre coxa e canela
    bm = nova()
    bola(bm, g.pos['canela_' + l] + Vector((0, -12 * S, 0)), 22, 13, 24, mat=0)
    aro(bm, g.pos['canela_' + l] + Vector((0, -18 * S, 0)), 8, 2.6, eixo=(0, 1, 0), mat=1)
    da_bm('Stand joelheira ' + l, bm, g, 'canela_' + l, [OURO, LUZ], traco=1.1)
for l in 'de':
    bm = nova()
    aro(bm, g.pos['mao_' + l] + Vector((0, 0, 3 * S)), 17, 4.2, eixo=(0, 0, 1))
    da_bm('Stand pulseira ' + l, bm, g, 'mao_' + l, [OURO], traco=.8)
    mao(g, l, 'punho', STAND_F, anel=STAND_F, escala=1.02, nome='Stand', uvf=UVS)
# labaredas dos tornozelos: três línguas curtas com volume de chama, abertas para fora (tamanho da folha)
for s_, l in ((1, 'd'), (-1, 'e')):
    bm = nova()
    for out, up, back, r0 in ((34, 56, 10, 11), (14, 46, 34, 9), (24, 30, -16, 7.5)):
        pts_, rs_ = [], []
        for t in np.linspace(0, 1, 14):
            pts_.append(P(s_ * (96 + out * t + 7 * math.sin(t * 5)), 662 - up * t, 6 + back * t + 8 * math.sin(t * 4)))
            rs_.append(max(.4, r0 * math.sin(math.pi * (t * .8 + .1)) ** .9 * (1 - .35 * t)) * S)
        tubo(bm, pts_, rs_, 8, mat=0, achata=.8)
        tubo(bm, pts_[:9], [r * .5 for r in rs_[:9]], 6, mat=1, achata=.8)
    da_bm('Stand chama ' + l, bm, g, 'canela_' + l, [AURA_CH, AURA_CH2], traco=.9)
