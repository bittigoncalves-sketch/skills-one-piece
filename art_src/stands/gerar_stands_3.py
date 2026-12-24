"""LISTA 5 (24/12/2026), lote B: EMPEROR (revólver), um dos SEX PISTOLS (o jogo põe seis) e AEROSMITH (avião). Frente em -Z.
Uso, a partir da raiz: python3 -I art_src/stands/gerar_stands_3.py"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from molde import Modelo
P = 'assets/models/stands/'
# ================================================================ EMPEROR — revólver ornado, origem no punho, cano para -Z (0,62 m)
e = Modelo({'arma': (None, (0, 0, 0)), 'tambor': ('arma', (0, .10, -.09)), 'cao': ('arma', (0, .15, .05))},
    {'aco': ('#8d88a8', 0), 'claro': ('#c9c4e0', 0), 'esc': ('#4a4562', 0), 'ouro': ('#dba63a', .1), 'cabo': ('#7a3f2a', 0), 'cabo_c': ('#a55c3c', 0), 'boca': ('#15131d', 0), 'joia': ('#ff5a8a', .8)})
e.bloco('arma', 'cabo', (0, -.05, .055), (.055, .20, .085), cima=.9, r=(-20, 0, 0)); e.par('arma', 'cabo_c', (.030, -.05, .055), (.012, .15, .06), r=(-20, 0, 0)); e.bloco('arma', 'ouro', (0, -.145, .09), (.062, .025, .095), r=(-20, 0, 0)); e.bloco('arma', 'joia', (0, -.05, .055), (.082, .035, .035), ch=.35, r=(-20, 0, 0))
e.bloco('arma', 'aco', (0, .055, .0), (.062, .07, .16)); e.bloco('arma', 'aco', (0, .165, -.06), (.05, .03, .24)); e.bloco('arma', 'esc', (0, .045, -.10), (.055, .035, .16)); e.bloco('arma', 'aco', (0, .10, .03), (.07, .12, .07))
e.bloco('arma', 'claro', (0, .135, -.36), (.058, .058, .36), ch=.3); e.bloco('arma', 'esc', (0, .088, -.32), (.036, .035, .26), ch=.3); e.bloco('arma', 'ouro', (0, .135, -.215), (.074, .075, .03), ch=.3); e.bloco('arma', 'ouro', (0, .135, -.525), (.074, .074, .03), ch=.3)
e.bloco('arma', 'boca', (0, .135, -.543), (.03, .03, .012), ch=.3); e.bloco('arma', 'ouro', (0, .178, -.51), (.012, .035, .04), cima=.6); e.bloco('arma', 'claro', (0, .19, -.02), (.02, .025, .05))
for a in range(-60, 61, 30): e.bloco('arma', 'ouro', (0, -.005 - .035 * math.cos(math.radians(a)), -.045 + .035 * math.sin(math.radians(a)) * 1.3), (.018, .014, .026), r=(a, 0, 0))
for i in range(6):
    a = math.radians(i * 60); e.bloco('tambor', 'claro' if i % 2 else 'aco', (math.sin(a) * .033, .10 + math.cos(a) * .033, -.09), (.046, .046, .125), ch=.3); e.bloco('tambor', 'boca', (math.sin(a) * .035, .10 + math.cos(a) * .035, -.154), (.02, .02, .008), ch=.3)
e.bloco('cao', 'ouro', (0, .185, .065), (.022, .07, .03), cima=.7, r=(30, 0, 0))
e.salvar(P + 'emperor.glb')
# ================================================================ UM SEX PISTOL — corpinho de bala dourada, testa para o número (0,34 m); a perna chuta
s = Modelo({'corpo': (None, (0, 0, 0)), 'perna': ('corpo', (.04, .11, 0)), 'braco_d': ('corpo', (.07, .19, 0)), 'braco_e': ('corpo', (-.07, .19, 0))},
    {'ouro': ('#f2c53d', .15), 'ouro_e': ('#b9851f', 0), 'claro': ('#ffe792', .2), 'roxo': ('#6a3fa0', 0), 'preto': ('#1a1420', 0), 'olho': ('#ffffff', .9), 'dente': ('#fff8e6', .3)})
s.bloco('corpo', 'ouro', (0, .16, 0), (.12, .11, .09), cima=1.15, ch=.3); s.bloco('corpo', 'roxo', (0, .11, 0), (.11, .035, .085), ch=.3)
s.bloco('corpo', 'ouro', (0, .255, 0), (.17, .11, .15), ch=.32); s.bloco('corpo', 'ouro', (0, .325, 0), (.16, .07, .14), cima=.55, ch=.32); s.bloco('corpo', 'claro', (0, .365, 0), (.07, .03, .06), cima=.5, ch=.32)
s.bloco('corpo', 'ouro_e', (0, .205, 0), (.15, .02, .13), ch=.32); s.par('corpo', 'preto', (.038, .262, -.072), (.045, .04, .012)); s.par('corpo', 'olho', (.038, .262, -.079), (.026, .024, .006)); s.bloco('corpo', 'dente', (0, .222, -.074), (.07, .018, .012))
s.bloco('corpo', 'ouro_e', (-.04, .055, 0), (.035, .11, .04)); s.bloco('corpo', 'preto', (-.04, .012, -.012), (.045, .03, .07))
s.bloco('perna', 'ouro_e', (.04, .055, 0), (.035, .11, .04)); s.bloco('perna', 'preto', (.04, .012, -.012), (.045, .03, .07))
for x, j in ((1, 'braco_d'), (-1, 'braco_e')): s.bloco(j, 'ouro_e', (.085 * x, .15, 0), (.028, .10, .03)); s.bloco(j, 'roxo', (.085 * x, .095, 0), (.038, .035, .04), ch=.3)
s.salvar(P + 'sex_pistol.glb')
# ================================================================ AEROSMITH — caça de hélice (1,9 m de asa), metralhadoras nas asas e bomba na barriga
a = Modelo({'aviao': (None, (0, 0, 0)), 'helice': ('aviao', (0, 0, -.80)), 'bomba': ('aviao', (0, -.17, .02))},
    {'verm': ('#d23b2f', 0), 'verm_e': ('#8f2019', 0), 'azul': ('#2f5fae', 0), 'azul_e': ('#1c3a70', 0), 'creme': ('#f3e4bd', 0), 'aco': ('#9aa3ad', 0), 'preto': ('#1b1d22', 0), 'vidro': ('#8fe4ff', .55), 'ouro': ('#f0b93a', .15), 'olho': ('#fff3b0', .9)})
a.bloco('aviao', 'verm', (0, 0, -.40), (.27, .27, .55), ch=.3); a.bloco('aviao', 'verm', (0, .0, .02), (.29, .29, .40), ch=.3)
for i, (z, l) in enumerate(((.30, .25), (.50, .20), (.68, .15), (.84, .11))): a.bloco('aviao', 'verm' if i % 2 else 'verm_e', (0, .01 + i * .012, z), (l, l, .21), ch=.3)
a.bloco('aviao', 'creme', (0, 0, -.69), (.25, .25, .08), ch=.32); a.bloco('aviao', 'aco', (0, 0, -.75), (.21, .21, .07), ch=.32); a.bloco('aviao', 'preto', (0, 0, -.79), (.13, .13, .03), ch=.32)
a.bloco('aviao', 'vidro', (0, .18, -.03), (.16, .13, .34), cima=.65, ch=.25); a.bloco('aviao', 'aco', (0, .19, -.03), (.17, .115, .025), cima=.65); a.bloco('aviao', 'verm_e', (0, .15, .20), (.13, .09, .18), cima=.5)
a.par('aviao', 'azul', (.52, -.03, -.16), (.82, .05, .36), r=(0, 0, 4)); a.par('aviao', 'azul_e', (.88, -.005, -.15), (.14, .045, .30), r=(0, 0, 4)); a.par('aviao', 'creme', (.66, .012, -.16), (.17, .012, .17), ch=.32, r=(0, 0, 4)); a.par('aviao', 'verm', (.66, .02, -.16), (.09, .012, .09), ch=.32, r=(0, 0, 4))
a.par('aviao', 'preto', (.36, -.055, -.42), (.035, .035, .28), ch=.3); a.par('aviao', 'preto', (.44, -.05, -.40), (.035, .035, .24), ch=.3); a.par('aviao', 'aco', (.40, -.065, -.26), (.16, .06, .14))
a.par('aviao', 'azul', (.24, .05, .85), (.34, .035, .18)); a.bloco('aviao', 'azul', (0, .20, .87), (.035, .28, .19), cima=.6); a.bloco('aviao', 'ouro', (0, .27, .87), (.042, .06, .12), cima=.7)
a.par('aviao', 'olho', (.125, .04, -.56), (.035, .06, .10), ch=.3); a.par('aviao', 'preto', (.138, .035, -.58), (.02, .035, .04)); a.bloco('aviao', 'creme', (0, -.09, -.62), (.20, .035, .14))
for x in (-.07, -.025, .025, .07): a.bloco('aviao', 'creme', (x, -.125, -.665), (.03, .045, .03), baixo=.2)
a.par('aviao', 'aco', (.20, -.20, -.26), (.03, .17, .03)); a.par('aviao', 'preto', (.20, -.29, -.26), (.045, .11, .11), ch=.32)
for g in (0, 120, 240): a.bloco('helice', 'preto', (0, .23, -.82), (.055, .42, .02), cima=.7, eixo=(0, 0, -.82), r=(0, 0, g)); a.bloco('helice', 'ouro', (0, .41, -.82), (.05, .06, .022), eixo=(0, 0, -.82), r=(0, 0, g))
a.bloco('helice', 'ouro', (0, 0, -.84), (.10, .10, .09), ch=.32)
a.bloco('bomba', 'aco', (0, -.21, .02), (.11, .11, .24), ch=.32); a.bloco('bomba', 'ouro', (0, -.21, -.12), (.085, .085, .06), ch=.32); a.bloco('bomba', 'preto', (0, -.21, .16), (.15, .02, .06)); a.bloco('bomba', 'preto', (0, -.21, .16), (.02, .15, .06))
a.salvar(P + 'aerosmith.glb')
