imagens=["espadas","bando do buggy","koby sanji e ussop","bando do arlong","Bando do arlong secundários","Bando do buggy secundários"]
lotes=['espadas','bando_do_buggy','koby_usopp_sanji','bando_do_arlong','arlong_secundarios','buggy_secundarios']
def nomes(i):
    return [['espada_%02d'%n for n in range(1,7)],['mohji','cabaji','alvida'],['koby','usopp','sanji'],['arlong','kuroobi','hatchan','chew'],['pisaro','kaneshiro','take','shioyaki'],['buggy_secundario_%02d'%n for n in range(1,4)]][i]
