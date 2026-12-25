imagens=["marinheiros magros","nico robin e morgan","Marinheiros gordos","marinheiros capitaes","Piratas gordos","Piratas magros","capitães piratas","piratas normais","marinheiros normais"]
lotes=['marinheiros_magros','robin_morgan','marinheiros_gordos','marinheiros_capitaes','piratas_gordos','piratas_magros','capitaes_piratas','piratas_normais','marinheiros_normais']
def nomes(i):
    return ['nico_robin','morgan'] if i==1 else [lotes[i]+'_%02d'%j for j in range(1,7)]
