"""Exporta parâmetros das faixas para conferência numérica fora do Blender."""
import bpy
import json
from pathlib import Path

s=bpy.context.scene
faixas=[]
for faixa in s.sequence_editor.strips:
    if faixa.type != 'SOUND' or faixa.mute:
        continue
    faixas.append({'nome':faixa.name,'arquivo':bpy.path.abspath(faixa.sound.filepath),
                   'inicio':float(faixa.frame_start),'volume':faixa.volume,
                   'fim':float(faixa.frame_final_end)})
Path('/tmp/seiryu_faixas_mix.json').write_text(json.dumps({'fps':s.render.fps/s.render.fps_base,
    'inicio':s.frame_start,'fim':s.frame_end,'faixas':faixas},ensure_ascii=False),encoding='utf8')
print('SEIRYU_MIX_FAIXAS',len(faixas))
