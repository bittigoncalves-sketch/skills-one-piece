"""LISTA 5 (24/12/2026), lote C: CREAM (corpo de Stand, com mandíbula) e WHITE ALBUM (armadura em peças, uma por junta do corpo do jogador). Frente em -Z.
Uso, a partir da raiz: python3 -I art_src/stands/gerar_stands_4.py"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from molde import JUNTAS, Modelo
P = 'assets/models/stands/'
# ================================================================ CREAM — capuz e chifres, boca enorme, corpo largo, corações nos joelhos e na testa
J = dict(JUNTAS); J['mandibula'] = ('cabeca', (0, 2.07, .06))
c = Modelo(J, {'osso': ('#e9e2d6', 0), 'osso_esc': ('#b9ad9d', 0), 'manto': ('#6d3a78', 0), 'manto_esc': ('#46224f', 0), 'manto_c': ('#935aa0', 0), 'verm': ('#c4425c', .1), 'ouro': ('#d9a441', .1),
    'preto': ('#120c18', 0), 'olho': ('#ff5470', 1), 'dente': ('#fff8ea', .1), 'vazio': ('#7a3cff', .7)})
c.bloco('quadril', 'manto_esc', (0, 1.10, 0), (.52, .20, .34), baixo=.86); c.bloco('quadril', 'ouro', (0, 1.20, 0), (.54, .06, .36)); c.coracao('quadril', 'verm', (0, 1.17, -.20), .17)
c.bloco('quadril', 'manto', (0, .93, -.17), (.26, .36, .05), baixo=.6); c.bloco('quadril', 'manto', (0, .93, .17), (.30, .38, .05), baixo=.7)
c.bloco('tronco', 'osso', (0, 1.33, 0), (.46, .24, .30), cima=1.14)
for y in (1.27, 1.35, 1.43): c.par('tronco', 'osso_esc', (.10, y, -.15), (.17, .028, .03))
c.bloco('tronco', 'osso', (0, 1.65, 0), (.84, .42, .44), baixo=.68, cima=.94); c.par('tronco', 'manto', (.27, 1.68, -.15), (.24, .38, .20), baixo=.6, r=(4, 0, -8)); c.bloco('tronco', 'manto', (0, 1.66, .17), (.70, .44, .16), baixo=.7)
c.bloco('tronco', 'osso_esc', (0, 1.66, -.225), (.03, .30, .04)); c.bloco('tronco', 'manto_esc', (0, 1.90, .02), (.46, .16, .36), cima=.78); c.bloco('tronco', 'ouro', (0, 1.83, -.205), (.34, .04, .05))
# cabeça: capuz aberto na frente, focinho de caveira, chifres para os lados
c.bloco('cabeca', 'manto', (0, 2.24, .05), (.44, .34, .40), cima=.78); c.bloco('cabeca', 'manto_c', (0, 2.39, .01), (.34, .09, .38), cima=.6); c.par('cabeca', 'manto_esc', (.205, 2.13, .02), (.06, .30, .34), baixo=.7)
c.bloco('cabeca', 'preto', (0, 2.20, -.13), (.33, .22, .08)); c.bloco('cabeca', 'osso', (0, 2.25, -.18), (.30, .15, .12), cima=.8); c.bloco('cabeca', 'osso', (0, 2.165, -.24), (.24, .08, .16), cima=.85); c.bloco('cabeca', 'preto', (0, 2.18, -.325), (.07, .035, .02))
c.par('cabeca', 'preto', (.078, 2.255, -.235), (.10, .07, .04), r=(0, 0, 14)); c.par('cabeca', 'olho', (.078, 2.252, -.252), (.05, .035, .03)); c.coracao('cabeca', 'verm', (0, 2.36, -.185), .11)
for x in (-.09, -.045, 0, .045, .09): c.bloco('cabeca', 'dente', (x, 2.105, -.295), (.034, .06, .035), baixo=.3)
c.par('cabeca', 'osso_esc', (.25, 2.36, .03), (.16, .09, .10), r=(0, 0, 24)); c.par('cabeca', 'osso', (.35, 2.46, .03), (.075, .20, .08), cima=.25, r=(0, 0, -18))
c.bloco('mandibula', 'osso', (0, 2.03, -.13), (.25, .07, .32), baixo=.85); c.bloco('mandibula', 'verm', (0, 2.068, -.13), (.17, .02, .22)); c.par('mandibula', 'osso_esc', (.12, 2.07, .01), (.04, .12, .08))
for x in (-.07, -.023, .023, .07): c.bloco('mandibula', 'dente', (x, 2.085, -.27), (.034, .055, .035), cima=.3)
c.par('ombro', 'manto', (.51, 1.82, 0), (.34, .26, .38), cima=.7); c.par('ombro', 'ouro', (.53, 1.715, 0), (.32, .035, .36)); c.par('ombro', 'manto_c', (.55, 1.93, 0), (.20, .06, .26), cima=.6, r=(0, 0, -14))
c.par('ombro', 'osso', (.475, 1.57, 0), (.23, .32, .25), baixo=.88); c.par('cotovelo', 'osso_esc', (.47, 1.40, 0), (.20, .13, .21)); c.par('cotovelo', 'osso', (.47, 1.25, 0), (.24, .24, .26), baixo=.86)
c.par('cotovelo', 'manto', (.47, 1.12, 0), (.27, .15, .29), baixo=.86); c.par('cotovelo', 'ouro', (.47, 1.20, 0), (.28, .03, .30)); c.par('cotovelo', 'osso', (.47, .98, -.01), (.21, .20, .23)); c.par('cotovelo', 'osso_esc', (.47, .90, -.05), (.20, .07, .16))
c.par('coxa', 'osso', (.19, .86, 0), (.28, .50, .31), baixo=.78); c.par('coxa', 'manto', (.25, .94, 0), (.14, .30, .33), baixo=.6)
c.par('joelho', 'osso_esc', (.18, .58, 0), (.19, .14, .22)); c.par('joelho', 'osso', (.18, .33, .01), (.23, .38, .26), baixo=.8)
for s, l in ((1, 'd'), (-1, 'e')): c.coracao('joelho_' + l, 'verm', (.18 * s, .59, -.14), .16, .06)
c.par('joelho', 'manto', (.18, .16, 0), (.24, .12, .27)); c.par('joelho', 'manto_esc', (.18, .07, -.06), (.22, .13, .38), cima=.72); c.par('joelho', 'ouro', (.18, .22, 0), (.25, .03, .28))
c.salvar(P + 'cream.glb')
# ================================================================ WHITE ALBUM — cada peça na coordenada da SUA junta (`corpo_historia.gd`); `stand_objeto.gd` põe a peça na junta a cada quadro
O = (0, 0, 0)
N = {n: (None, O) for n in ['Chest', 'SpineMid', 'Torso', 'Head', 'elmo'] + [p + l for p in ('UpperArm_', 'ForeArm_', 'Thigh_', 'Shin_', 'Foot_') for l in 'de']}
w = Modelo(N, {'branco': ('#eef5fb', .04), 'neve': ('#ffffff', .12), 'gelo': ('#a9d8f2', .18), 'azul': ('#5fa9d6', .1), 'esc': ('#6f879c', 0), 'vao': ('#26384a', 0), 'lente': ('#2f6fa8', .55), 'aco': ('#d5e6f2', .25)})
w.bloco('Chest', 'branco', (0, .125, 0), (.54, .27, .30), ch=.18); w.par('Chest', 'neve', (.13, .15, -.150), (.21, .16, .05), baixo=.8); w.bloco('Chest', 'azul', (0, .10, -.165), (.05, .22, .03)); w.bloco('Chest', 'gelo', (0, .245, 0), (.40, .05, .30), cima=.8)
w.bloco('Chest', 'esc', (0, .13, .165), (.26, .20, .06), cima=.7); w.par('Chest', 'gelo', (.075, .13, .20), (.06, .17, .04), ch=.3)
w.bloco('SpineMid', 'vao', (0, .0, 0), (.50, .30, .26))
for y in (-.10, -.01, .08): w.bloco('SpineMid', 'branco', (0, y, 0), (.52, .065, .285), ch=.2)
w.bloco('Torso', 'branco', (0, .08, 0), (.53, .17, .29), ch=.18); w.bloco('Torso', 'azul', (0, .15, 0), (.54, .035, .30)); w.bloco('Torso', 'gelo', (0, .08, -.155), (.11, .10, .03), ch=.3)
w.par('UpperArm', 'branco', (.02, -.05, 0), (.31, .19, .31), cima=.76, ch=.2); w.par('UpperArm', 'gelo', (.05, .045, 0), (.20, .05, .24), cima=.6); w.par('UpperArm', 'branco', (0, -.22, 0), (.27, .15, .27)); w.par('UpperArm', 'azul', (0, -.145, 0), (.28, .025, .28))
w.par('ForeArm', 'branco', (0, -.10, 0), (.28, .21, .28), baixo=.94, ch=.18); w.par('ForeArm', 'azul', (0, -.015, 0), (.285, .03, .285)); w.par('ForeArm', 'gelo', (.135, -.10, 0), (.035, .16, .14), baixo=.5); w.par('ForeArm', 'neve', (0, -.225, -.01), (.25, .07, .26))
w.par('Thigh', 'branco', (0, -.17, 0), (.27, .30, .28), baixo=.94, ch=.16); w.par('Thigh', 'gelo', (.09, -.14, -.12), (.08, .20, .06), baixo=.6); w.par('Thigh', 'azul', (0, -.315, 0), (.265, .03, .275))
w.par('Shin', 'neve', (0, 0, -.12), (.18, .13, .07), cima=.7, baixo=.7); w.par('Shin', 'branco', (0, -.14, 0), (.27, .25, .28), ch=.16); w.par('Shin', 'gelo', (0, -.15, -.14), (.09, .18, .04), baixo=.5)
w.par('Foot', 'branco', (0, -.035, 0), (.27, .10, .31), cima=.86); w.par('Foot', 'azul', (0, -.075, 0), (.275, .02, .315)); w.par('Foot', 'aco', (0, -.115, -.01), (.03, .06, .40), baixo=.9, ch=.3); w.par('Foot', 'esc', (0, -.09, .10), (.05, .03, .05)); w.par('Foot', 'esc', (0, -.09, -.11), (.05, .03, .05))
# capuz sempre; o elmo fechado (lentes e queixo) só na Armadura Completa
w.bloco('Head', 'branco', (0, .505, .01), (.52, .08, .52), cima=.84, ch=.18); w.bloco('Head', 'branco', (0, .27, .235), (.52, .46, .07), ch=.18); w.par('Head', 'branco', (.245, .29, .06), (.055, .42, .34)); w.par('Head', 'gelo', (.275, .27, .05), (.03, .14, .14), ch=.35)
w.par('Head', 'branco', (.17, .60, .03), (.13, .18, .10), cima=.35, r=(0, 0, -12)); w.par('Head', 'azul', (.17, .585, -.022), (.07, .11, .02), cima=.3, r=(0, 0, -12)); w.bloco('Head', 'azul', (0, .475, -.235), (.46, .03, .03))
w.bloco('elmo', 'branco', (0, .25, -.24), (.50, .46, .06), ch=.2); w.par('elmo', 'vao', (.115, .285, -.268), (.20, .15, .03)); w.par('elmo', 'lente', (.115, .285, -.280), (.165, .11, .025), ch=.3); w.bloco('elmo', 'gelo', (0, .12, -.275), (.22, .12, .05), baixo=.6)
for y in (.09, .125, .16): w.bloco('elmo', 'esc', (0, y, -.303), (.13, .014, .012))
w.salvar(P + 'white_album.glb')
