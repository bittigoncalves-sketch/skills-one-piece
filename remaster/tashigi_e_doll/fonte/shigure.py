"""Dimensões em metros compartilhadas pelo modelo, poses, efeitos e conferência."""
from formas import *
comprimento=1.10
cabo=.282
frente=.072
separacao=.126
lamina=comprimento-cabo
bainha_q=rot(54,-13,0)
def fio(t):
    # O dorso é convexo, a curvatura cresce em direção à ponta.
    return V((-.027*t*t,0,-lamina*t-frente))
