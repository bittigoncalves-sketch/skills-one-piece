"""Instanciar materiais por função. A emissão dos cenários e a pele ficam intactas."""
cache_alfa={}
for ob in s.objects:
    if ob.type!='MESH':continue
    nome=ob.name
    if ob.users_collection[0] not in [magia,tempo]:continue
    if any(t in nome for t in ['fissura','Basalto','fragmentos','Lascas','Banshita','Tenshōgun']):continue
    for j,mat0 in enumerate(list(ob.data.materials)):
        em=mat0.node_tree.nodes.get('Principled BSDF').inputs['Emission Strength'].default_value
        alfa=.74 if em>0 else .42
        if 'Selo •' in nome:alfa=.32
        if 'Nuvem' in nome:alfa=.23 if em==0 else .75
        elif 'Fuligem' in nome or 'poeira' in nome:alfa=.19
        elif 'Eco ' in nome:alfa=.29
        elif 'Véu' in nome or 'Fluxo quente' in nome:alfa=.16
        elif 'Chama' in nome or 'Fogo' in nome:alfa=.33 if em<1.9 else .56
        elif 'Domínio' in nome or 'Tempo parado' in nome:alfa=.48
        elif 'Kamehameha' in nome or 'Canhão' in nome or 'Carga' in nome:alfa=.27
        elif 'Corte' in nome or 'Foice' in nome:alfa=.52 if em>0 else .21
        elif 'Partículas' in nome or 'Acerto' in nome:alfa=.86
        elif 'Pó' in nome:alfa=.68
        key=(mat0.name,alfa)
        if key not in cache_alfa:
            m=mat0.copy();m.name=f'Energia {alfa:.2f} • {mat0.name}'
            m.surface_render_method='BLENDED'
            m.use_transparency_overlap=False
            m.diffuse_color=(*m.diffuse_color[:3],alfa)
            m.node_tree.nodes.get('Principled BSDF').inputs['Alpha'].default_value=alfa
            cache_alfa[key]=m
        ob.data.materials[j]=cache_alfa[key]
print('Materiais de energia',len(cache_alfa),flush=True)
