"""Marcas no pátio. O eixo local da luta se inverte na galeria. Sem teleporte entre setores."""
# Deslocamentos globais por trajetória, em metros. Nas ativações as marcas
# ficam fixas. Os dois deslocamentos longos usam a fuga e o lançamento de Victor.
percursos=[
 [(-74,3.47,-.39),(-44,3.47,-.39),(174,3.47,-.39),(222,0,-3.58),
  (235,0,-3.58),(264,-4.81,-7.57),(507,-4.81,-7.57),(520,0,-9.97),
  (526,0,-9.97),(549,2.97,-12.11),(990,2.97,-12.11)],
 [(76,3.46,-12.11),(174,3.46,-12.11),(219,0,-15.67),(235,0,-15.67),
  (264,4.38,-20.93),(507,4.38,-20.93),(520,0,-24.09),
  (526,0,-24.09),(549,-3.26,-27.79),(636,-3.26,-27.79)],
 [(-74,-1.66,-21.29),(-45,-2.93,-26.74),(171,-2.93,-26.74),(220,0,-34.97),
  (235,0,-34.97),(264,-2.81,-40.12),(507,-2.81,-40.12),(520,0,-42.37),
  (526,0,-42.37),(549,1.57,-43.17),(1200,1.57,-43.17)]]
def palco_local(t,ato):
    dados=percursos[ato]
    x=linha(t,*[(k,a) for k,a,b in dados])
    y=linha(t,*[(k,b) for k,a,b in dados])
    return P(x,y),(-1 if ato==1 else 1)
def projecao(tt,atos):
    desloc=np.array([tuple(palco_local(t,a)[0]) for t,a in zip(tt,atos)])
    return desloc,np.where(atos==1,-1.,1.)
