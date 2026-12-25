"""Galeria local. Cada vídeo usa um quadro do próprio golpe como capa."""
from catalogo import *
from fichas import pagina,detalhes,camera,referencia,chave
from pathlib import Path
import json
raiz=Path(__file__).resolve().parents[2]
out=raiz/'frutas_12'
cab='''<!doctype html><html lang="pt-BR"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1"><title>Frutas • Remaster 0.1</title><link rel="icon" href="data:,">
<style>
*{box-sizing:border-box} body{margin:0 auto;padding:30px 4vw 70px;max-width:1510px;background:#0a0d19;color:#f7f4ee;font:16px/1.5 system-ui,sans-serif}
h1,h2,h3,p{margin:0} h1{font-size:clamp(34px,5vw,62px);letter-spacing:-.04em;line-height:1.16}
h2{font-size:clamp(22px,3vw,34px);letter-spacing:-.025em}h3{font-size:16px;font-weight:550;display:flex;gap:10px;align-items:center;padding:14px}
a{color:#a9c9ff;text-decoration-thickness:1px;text-underline-offset:4px}a:hover{color:white}header p,footer{color:#bcc4de;margin:13px 0}
header b{color:#ffcb75;letter-spacing:3px;font-size:13px}
nav{display:flex;gap:10px 18px;flex-wrap:wrap;margin-top:18px}
section{padding:28px 0;border-top:1px solid #343a51;margin-top:32px}
.top{display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:8px 16px;margin-bottom:16px}.top a{margin-right:16px}
.top img{width:182px;max-width:40%;border-radius:9px}.top div{flex:1;min-width:220px}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,370px),1fr));gap:16px}
article{background:#181e31;border-radius:12px;overflow:hidden}video{display:block;width:100%;aspect-ratio:16/9;background:#080b13}kbd{font:bold 15px system-ui;background:#f9ce81;color:#13172a;padding:3px 10px;border-radius:5px;white-space:nowrap}
article p,article h4,article code{margin:0 14px 13px;display:block}article p{color:#dde3f1}
article code{overflow-wrap:anywhere;color:#ffd080}summary{cursor:pointer;padding:14px;color:#a9c9ff;font-weight:bold}
details{border-top:1px solid #343a51}details h4{color:#ffd080;margin-top:16px}.grid{align-items:start}
.angulos{display:flex;gap:8px;margin:12px 14px;align-items:center;flex-wrap:wrap}
.angulos a{border-radius:6px;padding:6px 11px;background:#27324c;text-decoration:none;font-size:14px;font-weight:600}
.angulos [aria-current=true]{background:#b9d6ff;color:#111629}
.angulos a:hover,.angulos a:focus-visible{outline:2px solid #ffcb75}
article h3{min-height:68px}article{scroll-margin-top:15px}article:target{outline:2px solid #ffcb75}
</style><body id="inicio"><header><b>REMASTER &nbsp; 0.1</b><h1>Frutas e técnicas</h1><p>12 frutas · 49 técnicas · 2 ângulos · 30 quadros por segundo<br>Escolha <strong>Por trás</strong> ou <strong>Estúdio</strong> para comparar o mesmo movimento. F identifica as transformações, com dois estágios na Shiro.</p><p>Abra os detalhes abaixo de cada vídeo para consultar os quadros e as propostas de combate. Os testes sugeridos dependem da integração ao jogo.</p><p>'''+camera+''' <a href="comparacao.mp4">Antes e depois dos 14 golpes</a> · <a href="../comentarios/visao_terceira_pessoa.md">Relatório de visibilidade</a></p></header>'''
nav=[];sections=[]
md=['# Frutas e técnicas','[Galeria das 49 técnicas em dois ângulos](../frutas_12/index.html) · [Antes e depois dos 14 golpes](../frutas_12/comparacao.mp4) · [Relatório de visibilidade](visao_terceira_pessoa.md) · [Frutas em 3D](../frutas_12/frutas.jpg)',
'Cada pasta em `0.1` contém o Blender editável, o GLB animado e `fruta.glb` com o item isolado. No Blender, percorra a linha do tempo pelos marcadores. Para editar o item, reative a coleção **Fruta • modelo isolado** no Outliner. Os materiais usam cor, metal e emissão, sem texturas externas.',
'As teclas identificam os clipes. O jogo continua inalterado. As transformações de Atsu, Batto, Gasu, Susu e Yuki passaram de V para F. A Shiro usa F em dois estágios, antes Z e V. A forma de Mochi, sem tecla na prancha, também usa F. O nome do arquivo da Batto na referência é `bato bato no mi.png`.',
'As formas entram e saem durante a demonstração. Cada clipe começa e termina em guarda. A direção frontal no Blender é −Y, com Z para cima. Os efeitos usam geometria animada. As áreas de prisão, projéteis e a duração dos estados são visuais. O alvo, a aplicação de dano e as colisões dependem do jogo. A prévia inclui luz, piso, sombras e halo do renderizador local. O mergulho da Numa pressupõe uma superfície opaca para esconder a parte submersa.',
'As pranchas guiaram as cores, silhuetas e movimentos. Os frutos da Oto e da Shiro são interpretações próprias com fones e torres, pois as pranchas mostram apenas os golpes. A base cinza foi mantida nas demonstrações.']
for nome in fichas:
    id=slug(nome);pasta=raiz/'0.1'/id
    titulo=nome.title()+' '+nome.title()+' no Mi'
    caminho='../0.1/'+id+'/'
    nav.append(f'<a href="#{nome}">{nome.title()}</a>')
    links=''.join(f'<a href="{caminho}{arq}" download>{txt}</a>' for arq,txt in [(id+'.blend','Blender'),(id+'.glb','GLB animado'),('fruta.glb','Fruta 3D')])
    links+=f'<a href="{caminho}LEIA.md">Ficha completa</a>'
    links+=f'<a href="../{referencia(nome)}">Prancha original</a>'
    clips=json.loads((pasta/'clipes.json').read_text())
    (pasta/'LEIA.md').write_text(pagina(nome,clips,'','../../frutas_12/index.html'))
    (raiz/'comentarios'/(id+'.md')).write_text(pagina(nome,clips,caminho,'../frutas_12/index.html'))
    html=f'<section id="{nome}"><div class="top"><a href="{caminho}previas/fruta.png"><img alt="{titulo}" src="{caminho}previas/fruta.png"></a><div><h2>{titulo}</h2>{links}</div><a href="#inicio">Topo ↑</a></div><div class="grid">'
    tab=['| Tecla | Técnica | Quadros no Blender | Vídeos |','| --- | --- | --- | --- |']
    for c in clips:
        tecla=c['tecla'];t=c['titulo'];v=caminho+'previas/'+c['previa'];f=c['inicio']
        tecla=chave(c)
        costas=caminho+'previas/costas/'+c['previa']
        ancora=nome+'-'+c['previa']
        tab.append(f"| {tecla} | [{t}](../frutas_12/index.html#{ancora}) | {f}–{f+c['quadros']} | [Por trás]({costas}.mp4) · [Estúdio]({v}.mp4) |")
        html+=f'''<article id="{ancora}"><h3><kbd>{tecla}</kbd>{t}</h3>
        <video controls playsinline loop muted preload="none" aria-label="{t}" poster="{costas}.png" src="{costas}.mp4"></video>
        <div class="angulos"><a href="{costas}.mp4" aria-current="true">Por trás</a><a href="{v}.mp4" aria-current="false">Estúdio</a></div>
        {detalhes(nome,c)}</article>'''
    sections.append(html+'</div></section>')
    md.extend([f'## [{titulo}]({id}.md)',f'[Ficha detalhada de cada técnica]({id}.md) · [Arquivos da fruta]({caminho})','\n'.join(tab)])
# Os links funcionam mesmo ao abrir a página sem JavaScript.
troca='''<script>
document.querySelectorAll('.angulos a').forEach(link => {
  link.addEventListener('click', async e => {
    if(e.ctrlKey || e.shiftKey || e.metaKey || e.altKey) return
    e.preventDefault()
    const video = link.closest('article').querySelector('video')
    if(link.getAttribute('aria-current') === 'true') return
    const tempo = video.currentTime
    const tocando = !video.paused
    video.pause()
    link.parentElement.querySelectorAll('a').forEach(a => a.setAttribute('aria-current',String(a === link)))
    video.poster = link.href.slice(0,-4)+'.png'
    // Servidores locais simples podem ignorar o pedido de intervalo do vídeo.
    // Nesses casos o arquivo em memória permite voltar ao mesmo instante.
    let src = link.href
    if (tempo > 0 && location.protocol.startsWith('http')) {
      try {
        const resposta = await fetch(src)
        if (resposta.ok) src = URL.createObjectURL(await resposta.blob())
      } catch {}
    }
    if (link.getAttribute('aria-current') !== 'true') {
      if (src.startsWith('blob:')) URL.revokeObjectURL(src)
      return
    }
    if(video.src.startsWith('blob:')) URL.revokeObjectURL(video.src)
    video.src = src
    video.onloadedmetadata = () => {
      if (tempo > 0) video.currentTime = tempo
      if (tocando) video.play().catch(()=>{})
    }
    if (tempo > 0 || tocando) video.load()
  })
})
document.addEventListener('play',e=>{
  if(e.target.tagName==='VIDEO') document.querySelectorAll('video').forEach(v=>{if(v!==e.target)v.pause()})
},true)
</script>'''
(out/'index.html').write_text(cab+'<nav>'+' '.join(nav)+'</nav>'+''.join(sections)+troca+'</body></html>')
(raiz/'comentarios/frutas_12.md').write_text('\n\n'.join(md)+'\n')
