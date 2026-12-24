# Timão, rodas, âncoras, tubo, juntas e punhos do guardião (executado dentro de salto_pirata_v6.py).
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
# mangueira da nuca até as costas, com anéis
pts = [P(10, 146, 26), P(36, 138, 66), P(52, 170, 84), P(50, 210, 76), P(34, 232, 52)]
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
# labaredas dos tornozelos: línguas curvas com volume, abertas para fora e para trás
for s_, l in ((1, 'd'), (-1, 'e')):
    bm = nova()
    for dx, dd, alt, r0 in ((34, 26, 90, 17), (16, 44, 66, 14), (48, 6, 52, 12), (26, 62, 40, 10), (58, 24, 34, 9)):
        base_ = P(s_ * 80, 665, 16)
        meio_ = P(s_ * (80 + dx * 1.1), 655, 16 + dd)
        ponta_ = P(s_ * (80 + dx * .7), 665 - alt, 16 + dd * 1.9)
        pts_ = [base_.lerp(meio_, t).lerp(meio_.lerp(ponta_, t), t) + Vector((s_ * 15 * S * math.sin(t * 6.5) * t, 0, 7 * S * math.sin(t * 9) * t)) for t in np.linspace(0, 1, 16)]
        rs_ = [max(.35, r0 * (1 - t ** 1.2) * (1 + .4 * math.sin(t * 8)) * min(1, .5 + 3 * t)) * S for t in np.linspace(0, 1, 16)]
        tubo(bm, pts_, rs_, 8, mat=0, achata=.6)
        tubo(bm, pts_[:11], [r * .45 for r in rs_[:11]], 6, mat=1)
    da_bm('Stand chama ' + l, bm, g, 'canela_' + l, [AURA_CH, AURA_CH2], traco=.9)
