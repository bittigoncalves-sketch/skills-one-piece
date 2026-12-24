"""Síntese sincronizada aos contatos. Cada tomada fica embutida e disponível em WAV."""
som.iniciar(clip,241+i+10*doll)
som.vento(2,.32,.32,-.27,110,1640)
if not ar:
    som.pancada(6,.25,-.4,1.35)
    som.fragmentos(6,.2,.21,9)
if dash or pulo:
    som.vento(5,.58,.84,[-.55,.48],100,3120)
    som.pancada(34 if pulo else 23,.61,.29,.82)
    som.fragmentos(34 if pulo else 23,.19,.34,11)
if corte:
    som.vento(6,.19,.78,[-.49,.23],490,6200)
if tiro:
    som.lamina(12,.38,.7,-.38)
    som.vento(15,.39,.69,[-.44,.55],360,4050)
for j,h in enumerate(hits):
    if doll:som.vento(h-4,.18,.41 if rajada else .8,[-.18,.25],148,2455)
    else:som.lamina(h-3,.32,.58,.24,1.17)
    final=j==len(hits)-1
    som.pancada(h,.88 if final else .42,.3,.72 if final else 1+.09*(j%3))
    if final:som.fragmentos(h,.28,.44,13,not doll)
wav=pasta/'sons'/(acao+'.wav')
som.gravar(wav,som.fechar())
st=s.sequence_editor.strips.new_sound(acao,str(wav),i,start)
st.sound.pack()
st.sound.filepath='//sons/'+wav.name
