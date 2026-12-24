"""LISTA 5 (24/12/2026), lote A: MAGICIAN'S RED, SILVER CHARIOT e STAR PLATINUM. Mesmo molde e juntas de `gerar_stands.py`; frente em -Z.
Uso, a partir da raiz: python3 -I art_src/stands/gerar_stands_2.py"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from molde import JUNTAS, Modelo
P = 'assets/models/stands/'
# ================================================================ MAGICIAN'S RED — cabeça de ave de rapina, torso nu e forte, pernas emplumadas, chamas nos punhos
m = Modelo(JUNTAS, {'pele': ('#c2452a', 0), 'pele_esc': ('#8c2a1c', 0), 'claro': ('#e2683a', 0), 'pena': ('#a81f1a', 0), 'pena_esc': ('#6d1214', 0), 'bico': ('#e8b04a', 0), 'bico_esc': ('#a8732a', 0),
    'olho': ('#fff2a0', 1), 'preto': ('#22100e', 0), 'ouro': ('#e0a431', .1), 'fogo': ('#ff7a1c', .95), 'fogo_claro': ('#ffd35a', 1)})
m.bloco('quadril', 'pena_esc', (0, 1.10, 0), (.48, .20, .32), baixo=.85); m.bloco('quadril', 'ouro', (0, 1.20, 0), (.50, .06, .34))
m.bloco('quadril', 'pena', (0, .98, -.15), (.22, .34, .05), baixo=.55); m.bloco('quadril', 'pena', (0, .96, .16), (.28, .40, .05), baixo=.5)
m.bloco('tronco', 'pele', (0, 1.34, 0), (.42, .24, .27), cima=1.12)
for y in (1.27, 1.35, 1.43): m.par('tronco', 'claro', (.09, y, -.135), (.15, .065, .04))
m.bloco('tronco', 'pele', (0, 1.65, 0), (.76, .42, .40), baixo=.68, cima=.92)
m.par('tronco', 'claro', (.18, 1.69, -.18), (.32, .23, .10), baixo=.84, r=(4, 0, -5)); m.bloco('tronco', 'pele_esc', (0, 1.66, -.215), (.03, .30, .04))
m.par('tronco', 'pele_esc', (.17, 1.87, .01), (.30, .11, .27), cima=.65, r=(0, 0, -15)); m.bloco('tronco', 'pena', (0, 1.93, .01), (.26, .20, .26), cima=.9)
for i in range(4): m.par('tronco', 'pena' if i % 2 else 'pena_esc', (.07 + i * .075, 1.90 - i * .03, .17), (.09, .26 - i * .02, .07), baixo=.4, r=(18, 0, 10 + i * 8))      # gola de penas
m.bloco('cabeca', 'pena', (0, 2.14, .02), (.30, .30, .34), cima=.86, baixo=.86); m.bloco('cabeca', 'pena_esc', (0, 2.30, .06), (.24, .10, .32), cima=.6)
m.bloco('cabeca', 'bico', (0, 2.13, -.24), (.17, .15, .24), cima=.8); m.bloco('cabeca', 'bico', (0, 2.07, -.37), (.11, .17, .12), baixo=.25, r=(18, 0, 0)); m.bloco('cabeca', 'bico_esc', (0, 2.035, -.21), (.13, .05, .20))
m.par('cabeca', 'preto', (.125, 2.19, -.145), (.09, .085, .06), r=(0, 24, 0)); m.par('cabeca', 'olho', (.135, 2.19, -.165), (.05, .05, .05), r=(0, 24, 0)); m.par('cabeca', 'pena_esc', (.115, 2.245, -.15), (.13, .04, .09), r=(0, 20, -20))
for i in range(5): m.bloco('cabeca', 'pena' if i % 2 else 'claro', (0, 2.36 - i * .055, .12 + i * .045), (.07, .20, .10), cima=.35, r=(-38 - i * 14, 0, 0))              # crista
m.par('cabeca', 'pena_esc', (.16, 2.14, .08), (.05, .22, .18), baixo=.5)
m.par('ombro', 'pele', (.47, 1.80, 0), (.27, .25, .30), cima=.72); m.par('ombro', 'claro', (.52, 1.84, -.02), (.16, .16, .24), cima=.7); m.par('ombro', 'pele', (.465, 1.58, 0), (.21, .32, .23), baixo=.86)
m.par('ombro', 'ouro', (.465, 1.66, 0), (.235, .05, .255)); m.par('cotovelo', 'pele_esc', (.47, 1.40, 0), (.18, .13, .19)); m.par('cotovelo', 'pele', (.47, 1.24, 0), (.22, .27, .24), baixo=.8)
m.par('cotovelo', 'ouro', (.47, 1.11, 0), (.21, .08, .22)); m.par('cotovelo', 'pele', (.47, .99, -.01), (.18, .19, .20))
for i in (-1, 0, 1): m.par('cotovelo', 'preto', (.47 + i * .055, .87, -.04), (.035, .09, .05), baixo=.3)
for a, h, z in ((0, .30, .10), (14, .24, .13), (-16, .22, .08)): m.par('cotovelo', 'fogo', (.47, 1.16, z), (.10, h, .09), cima=.15, r=(-150, 0, a)); m.par('cotovelo', 'fogo_claro', (.47, 1.13, z - .01), (.055, h * .6, .05), cima=.2, r=(-150, 0, a))
m.par('coxa', 'pena', (.18, .86, 0), (.28, .50, .31), baixo=.76)
for i, y in enumerate((.98, .86, .74)):
    m.par('coxa', 'pena_esc', (.18, y, -.135 + i * .012), (.24 - i * .03, .16, .06), baixo=.35); m.par('coxa', 'claro' if i == 1 else 'pena_esc', (.30 - i * .012, y, 0), (.05, .18, .20 - i * .02), baixo=.35)
m.par('joelho', 'bico_esc', (.18, .56, 0), (.17, .14, .18)); m.par('joelho', 'bico', (.18, .33, .01), (.14, .38, .15), baixo=.8)
for y in (.22, .32, .42): m.par('joelho', 'bico_esc', (.18, y, -.05), (.13, .035, .07))
for x in (-.07, 0, .07): m.par('joelho', 'bico', (.18 + x, .05, -.13), (.055, .08, .24), cima=.7, r=(0, -x * 260, 0)); m.par('joelho', 'preto', (.18 + x * 1.7, .035, -.27), (.035, .05, .09), cima=.5)
m.par('joelho', 'bico', (.18, .06, .08), (.09, .09, .16), cima=.7)
m.salvar(P + 'magicians_red.glb')
# ================================================================ SILVER CHARIOT — armadura de prata, cintura fina, elmo com fenda, florete numa junta própria (o golpe a dispara)
J = dict(JUNTAS); J['espada'] = ('cotovelo_d', (.47, .97, -.02))
c = Modelo(J, {'prata': ('#c9d2dc', 0), 'claro': ('#eef3f8', 0), 'esc': ('#7f8b99', 0), 'vao': ('#262c36', 0), 'ouro': ('#cfa24a', 0), 'olho': ('#ffd9a0', 1), 'aco': ('#f4f9ff', .25), 'azul': ('#5a6f8f', 0)})
c.bloco('quadril', 'esc', (0, 1.10, 0), (.34, .18, .24), baixo=.8); c.bloco('quadril', 'prata', (0, 1.17, 0), (.40, .07, .29))
for s in (1, -1): c.bloco('quadril', 'prata', (.19 * s, 1.04, 0), (.07, .20, .27), baixo=1.15, r=(0, 0, 14 * s))
c.bloco('tronco', 'vao', (0, 1.33, 0), (.24, .24, .18))
for y in (1.26, 1.34, 1.42): c.bloco('tronco', 'esc', (0, y, 0), (.29, .035, .22), ch=.3)                                                  # cintura em anéis
c.bloco('tronco', 'prata', (0, 1.66, 0), (.66, .38, .38), baixo=.58, cima=.92); c.par('tronco', 'claro', (.155, 1.70, -.185), (.27, .22, .09), baixo=.78, r=(5, 0, -7)); c.bloco('tronco', 'esc', (0, 1.64, -.205), (.04, .32, .05), baixo=.5)
c.bloco('tronco', 'ouro', (0, 1.80, -.20), (.10, .08, .05), cima=.6, baixo=.6); c.par('tronco', 'esc', (.24, 1.58, -.13), (.10, .05, .12), r=(0, 0, 24)); c.par('tronco', 'esc', (.22, 1.52, -.12), (.10, .05, .12), r=(0, 0, 24))
c.bloco('tronco', 'prata', (0, 1.87, 0), (.34, .09, .27), cima=.8); c.bloco('tronco', 'vao', (0, 1.93, 0), (.15, .12, .15)); c.bloco('tronco', 'claro', (0, 1.66, .19), (.09, .36, .06), baixo=.5)
c.bloco('cabeca', 'prata', (0, 2.12, .01), (.27, .32, .31), cima=.88, baixo=.76); c.bloco('cabeca', 'claro', (0, 2.29, .02), (.25, .10, .30), cima=.6)
c.bloco('cabeca', 'vao', (0, 2.155, -.145), (.23, .055, .05)); c.par('cabeca', 'olho', (.055, 2.155, -.165), (.05, .028, .02)); c.bloco('cabeca', 'claro', (0, 2.06, -.15), (.17, .15, .09), baixo=.45); c.bloco('cabeca', 'esc', (0, 2.07, -.20), (.02, .13, .02))
c.par('cabeca', 'esc', (.145, 2.14, .02), (.04, .16, .16), ch=.35); c.par('cabeca', 'ouro', (.17, 2.14, .02), (.02, .07, .07), ch=.35)
c.tubo('cabeca', 'azul', [(0, 2.30, -.06), (0, 2.42, .05), (0, 2.40, .20), (0, 2.26, .29)], .055)
c.par('ombro', 'prata', (.43, 1.84, 0), (.30, .20, .34), cima=.55); c.par('ombro', 'claro', (.47, 1.90, 0), (.22, .07, .30), cima=.6, r=(0, 0, -18)); c.par('ombro', 'esc', (.45, 1.74, 0), (.29, .04, .33)); c.par('ombro', 'vao', (.45, 1.60, 0), (.11, .30, .12))
c.par('ombro', 'prata', (.455, 1.59, 0), (.16, .18, .18), baixo=.85); c.par('cotovelo', 'claro', (.47, 1.40, 0), (.19, .13, .20), ch=.3); c.par('cotovelo', 'ouro', (.565, 1.40, 0), (.03, .07, .07), ch=.35)
c.par('cotovelo', 'prata', (.47, 1.22, 0), (.20, .26, .22), baixo=.78); c.par('cotovelo', 'claro', (.47, 1.24, -.10), (.09, .22, .05), baixo=.6); c.par('cotovelo', 'esc', (.47, 1.08, 0), (.20, .05, .21)); c.par('cotovelo', 'prata', (.47, .98, -.01), (.14, .15, .17))
# florete: cabo na mão, copo, lâmina fina apontada para onde o antebraço aponta
c.bloco('espada', 'azul', (.47, 1.01, -.02), (.05, .22, .05), ch=.3); c.bloco('espada', 'ouro', (.47, .89, -.02), (.20, .035, .20), ch=.3); c.bloco('espada', 'ouro', (.47, .92, -.02), (.12, .05, .12), cima=.6, ch=.3); c.bloco('espada', 'esc', (.47, .93, -.02), (.26, .025, .035))
c.bloco('espada', 'aco', (.47, .33, -.02), (.045, 1.10, .028), baixo=.55, ch=.4); c.bloco('espada', 'claro', (.47, -.27, -.02), (.026, .12, .016), baixo=.1, ch=.4)
c.par('coxa', 'vao', (.17, .86, 0), (.13, .50, .15)); c.par('coxa', 'prata', (.175, .85, 0), (.21, .38, .24), baixo=.78); c.par('coxa', 'claro', (.18, .88, -.115), (.10, .30, .05), baixo=.6)
c.par('joelho', 'claro', (.18, .59, -.03), (.18, .15, .21), cima=.75, baixo=.75); c.par('joelho', 'ouro', (.18, .59, -.14), (.06, .06, .03), ch=.35); c.par('joelho', 'prata', (.18, .33, .01), (.19, .36, .22), baixo=.72); c.par('joelho', 'claro', (.18, .35, -.10), (.08, .30, .05), baixo=.5)
c.par('joelho', 'esc', (.18, .14, 0), (.17, .05, .20)); c.par('joelho', 'prata', (.18, .07, -.06), (.17, .13, .33), cima=.7); c.par('joelho', 'claro', (.18, .05, -.23), (.11, .07, .12), cima=.5)
c.salvar(P + 'silver_chariot.glb')
# ================================================================ STAR PLATINUM — violeta, cabeleira negra que se funde ao diadema, ombreiras em espiral, luvas e botas, cachecol
s_ = Modelo(JUNTAS, {'pele': ('#7a5fc0', 0), 'claro': ('#9d84de', 0), 'esc': ('#523c92', 0), 'cabelo': ('#1d1836', 0), 'mecha': ('#38306a', 0), 'ouro': ('#e6b53c', .1), 'branco': ('#ebe6f2', 0), 'cinza': ('#a59fb8', 0),
    'preto': ('#15121f', 0), 'olho': ('#d8f6ff', 1), 'verm': ('#b3303e', 0), 'turq': ('#38b7b0', .1)})
q = s_
q.bloco('quadril', 'preto', (0, 1.10, 0), (.48, .20, .31), baixo=.85); q.bloco('quadril', 'ouro', (0, 1.20, 0), (.50, .06, .33)); q.bloco('quadril', 'branco', (0, .95, -.16), (.24, .42, .05), baixo=.8); q.bloco('quadril', 'ouro', (0, .76, -.165), (.20, .035, .055))
q.bloco('quadril', 'branco', (0, .95, .16), (.26, .42, .05), baixo=.8); q.bloco('quadril', 'turq', (0, 1.19, -.18), (.10, .10, .04), ch=.35)
q.bloco('tronco', 'pele', (0, 1.33, 0), (.42, .24, .28), cima=1.14)
for y in (1.27, 1.35, 1.43): q.par('tronco', 'claro', (.095, y, -.14), (.16, .068, .04))
q.bloco('tronco', 'pele', (0, 1.65, 0), (.80, .42, .42), baixo=.66, cima=.92); q.par('tronco', 'claro', (.19, 1.69, -.19), (.34, .24, .10), baixo=.84, r=(4, 0, -5)); q.bloco('tronco', 'esc', (0, 1.66, -.225), (.03, .32, .04))
q.par('tronco', 'esc', (.18, 1.87, .02), (.32, .12, .28), cima=.65, r=(0, 0, -15)); q.bloco('tronco', 'pele', (0, 1.92, 0), (.21, .18, .21))
q.bloco('tronco', 'verm', (0, 1.90, .01), (.35, .10, .32), cima=.85); q.tubo('tronco', 'verm', [(.10, 1.90, .16), (.22, 1.82, .30), (.30, 1.58, .40), (.26, 1.30, .46)], .085); q.tubo('tronco', 'verm', [(-.08, 1.90, .16), (-.14, 1.76, .32), (-.10, 1.52, .42)], .08)
q.bloco('cabeca', 'pele', (0, 2.11, 0), (.28, .30, .29), cima=.96, baixo=.72); q.bloco('cabeca', 'claro', (0, 2.10, -.155), (.05, .11, .05), cima=.6); q.bloco('cabeca', 'esc', (0, 2.015, -.145), (.13, .022, .03)); q.bloco('cabeca', 'claro', (0, 1.98, -.13), (.13, .05, .06))
q.par('cabeca', 'preto', (.07, 2.148, -.140), (.10, .045, .03)); q.par('cabeca', 'olho', (.068, 2.145, -.153), (.062, .030, .02)); q.par('cabeca', 'cabelo', (.075, 2.182, -.152), (.12, .028, .04), r=(0, 0, 16)); q.par('cabeca', 'esc', (.10, 2.075, -.135), (.035, .09, .03), r=(0, 0, 14))
q.bloco('cabeca', 'ouro', (0, 2.225, -.03), (.32, .06, .28)); q.bloco('cabeca', 'turq', (0, 2.232, -.18), (.075, .075, .03), ch=.35); q.bloco('cabeca', 'cabelo', (0, 2.31, .04), (.34, .16, .36), cima=.84)
for x, y, z, h, rx, rz in ((0, 2.42, -.02, .22, 28, 0), (.09, 2.42, .03, .26, 6, -14), (-.09, 2.42, .03, .26, 6, 14), (.04, 2.44, .12, .28, -26, -8), (-.05, 2.43, .13, .28, -30, 10), (.15, 2.33, .06, .24, -8, -42), (-.15, 2.33, .06, .24, -8, 42)):
    q.bloco('cabeca', 'cabelo' if h > .23 else 'mecha', (x, y, z), (.12, h, .13), cima=.2, r=(rx, 0, rz))
for x, y, z, h, rz in ((0, 2.12, .20, .44, 0), (.10, 2.10, .17, .40, 8), (-.10, 2.10, .17, .40, -8), (.16, 2.13, .07, .32, 6), (-.16, 2.13, .07, .32, -6)): q.bloco('cabeca', 'cabelo' if x else 'mecha', (x, y, z), (.12, h, .11), baixo=.35, r=(16, 0, rz))
q.par('ombro', 'pele', (.49, 1.77, 0), (.27, .28, .31), cima=.74); q.par('ombro', 'ouro', (.50, 1.90, 0), (.31, .10, .35), cima=.72, r=(0, 0, -14)); q.par('ombro', 'claro', (.575, 1.83, 0), (.09, .16, .22), ch=.3); q.par('ombro', 'esc', (.62, 1.83, 0), (.03, .09, .13), ch=.35); q.par('ombro', 'ouro', (.635, 1.83, 0), (.02, .04, .05), ch=.35)
q.par('ombro', 'pele', (.475, 1.57, 0), (.23, .32, .25), baixo=.86); q.par('cotovelo', 'esc', (.47, 1.40, 0), (.20, .13, .21)); q.par('cotovelo', 'pele', (.47, 1.27, 0), (.24, .20, .26), baixo=.9)
q.par('cotovelo', 'preto', (.47, 1.13, 0), (.25, .12, .27), cima=1.05, baixo=.88); q.par('cotovelo', 'ouro', (.47, 1.19, 0), (.265, .035, .285)); q.par('cotovelo', 'preto', (.47, 1.00, -.01), (.21, .20, .23)); q.par('cotovelo', 'cinza', (.47, .925, -.035), (.22, .07, .20))
for i in (-1.5, -.5, .5, 1.5): q.par('cotovelo', 'branco', (.47 + i * .05, .95, -.135), (.035, .05, .03))
q.par('coxa', 'preto', (.18, .86, 0), (.27, .50, .30), baixo=.8); q.par('coxa', 'claro', (.27, .92, -.02), (.06, .28, .20), baixo=.6); q.par('coxa', 'pele', (.18, .92, -.13), (.16, .26, .06), baixo=.6)
q.par('joelho', 'ouro', (.18, .58, -.03), (.21, .16, .25), cima=.8, baixo=.8); q.par('joelho', 'turq', (.18, .58, -.16), (.08, .08, .03), ch=.35); q.par('joelho', 'preto', (.18, .33, .01), (.23, .38, .26), baixo=.8); q.par('joelho', 'esc', (.18, .36, -.12), (.12, .26, .05), baixo=.6)
q.par('joelho', 'ouro', (.18, .17, 0), (.21, .045, .24)); q.par('joelho', 'preto', (.18, .08, -.05), (.21, .15, .36), cima=.76); q.par('joelho', 'cinza', (.18, .05, -.20), (.18, .08, .10), cima=.7)
q.salvar(P + 'star_platinum.glb')
