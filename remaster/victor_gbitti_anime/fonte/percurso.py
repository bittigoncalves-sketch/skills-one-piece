"""Abertura na entrada do pátio, galeria em espaço global e desfecho no anel sul."""
def palco_local(t,ato):
    if ato==1:return P(0),1
    if ato==2:return P(1.57,-43.17),1
    dados=[(-74,3.47,-.39),(174,3.47,-.39),(222,0,-3.58),
       (235,0,-3.58),(264,-4.81,-7.57),(507,-4.81,-7.57),(520,0,-9.97),
       (526,0,-9.97),(549,2.97,-12.11),(636,2.97,-12.11)]
    return P(linha(t,*[(k,a) for k,a,b in dados]),linha(t,*[(k,b) for k,a,b in dados])),1
def projecao(tt,atos):
    return np.array([tuple(palco_local(t,a)[0]) for t,a in zip(tt,atos)]),np.ones(len(tt))
