"""Converter as chaves da coreografia em montagem contínua, sem interpolar entre cortes."""
def finalizar_tempo():
    tt=np.array([origem(f) for f in range(1,TOTAL+1)])
    atos=np.array([trecho(f)[4] for f in range(1,TOTAL+1)])
    # Quantizar pontos críticos nos quadros que efetivamente recebem o impacto.
    for t in set(fortes+tiros+socos+[280,281,391,397,420,421,498,500,504,1134,1164]+[c[0] for c in planos]):
        for f in eventos(t):tt[f-1]=t
    cortes=[a for a,*_ in planos]
    posicoes,sinais=projecao(tt,atos)
    for item in s.objects:
        ad=item.animation_data
        if not ad or not ad.action:continue
        camara=item==cam
        mundo=item.parent is None
        tempo=tt.copy()
        if camara:
            for a in cortes:
                for f in eventos(a):
                    if f>1 and a>INICIO and a!=76:tempo[f-2]=min(tempo[f-2],a-1)
        curvas=ad.action.layers[0].strips[0].channelbag(ad.action_slot).fcurves
        def ler(fc):
            pts=fc.keyframe_points
            raw=np.empty(len(pts)*2,'f');pts.foreach_get('co',raw)
            return np.interp(tempo,raw[::2],raw[1::2])
        giro={}
        if mundo and not camara:
            giro={fc.array_index:ler(fc) for fc in curvas if fc.data_path=='rotation_quaternion'}
        for fc in curvas:
            pts=fc.keyframe_points
            val=ler(fc)
            i=fc.array_index
            if mundo and not camara and fc.data_path=='location' and i<2:
                val=val*sinais+posicoes[:,i]
            if mundo and not camara and fc.data_path=='rotation_quaternion':
                # Rotação de meia volta em torno de Z. A trajetória do golpe gira com o lutador.
                val=np.where(atos==1,(-1,-1,1,1)[i]*giro[(3,2,1,0)[i]],val)
            if item.get('atos') and fc.data_path=='scale':
                val[~np.isin(atos,list(item['atos']))]=.00001
            # Só guardar as mudanças. Duas chaves consecutivas delimitam os cortes.
            idx=np.where(np.r_[True,abs(np.diff(val,n=2))>1.e-7,True])[0]
            pts.clear()
            pts.add(len(idx))
            pts.foreach_set('co',np.column_stack((idx+1,val[idx])).astype('f').ravel())
            pts.foreach_set('interpolation',np.full(len(idx),1,dtype=np.int32))
            fc.update()
    return tt
