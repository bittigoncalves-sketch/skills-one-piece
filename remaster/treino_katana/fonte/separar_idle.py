"""Exporta clipes de descanso independentes, em quadros locais, partindo da guarda."""
from pathlib import Path
import bpy,json,struct
out=Path(__file__).resolve().parents[1]
pasta=out/'idle'
pasta.mkdir(exist_ok=True)
for nome in ['Brincar','Apoiar','Sentar']:
    bpy.ops.wm.open_mainfile(filepath=str(out/'katana.blend'))
    bpy.context.preferences.filepaths.save_version=0
    s=bpy.context.scene
    s.name='Katana • '+nome
    rig=s.objects['Jogador_masculino']
    ad=rig.animation_data
    ac=bpy.data.actions['Katana_Idle_'+nome]
    for tr in list(ad.nla_tracks):ad.nla_tracks.remove(tr)
    ad.action=ac
    for outro in list(bpy.data.actions):
        if outro!=ac and not outro.users>1:bpy.data.actions.remove(outro)
    s.timeline_markers.clear()
    s.timeline_markers.new(nome,frame=1)
    s.frame_start=1;s.frame_end=int(ac.frame_range[1]);s.frame_set(1)
    path=pasta/('katana_'+nome.lower())
    bpy.ops.wm.save_as_mainfile(filepath=str(path)+'.blend',compress=True)
    bpy.ops.export_scene.gltf(filepath=str(path)+'.glb',export_format='GLB',export_animation_mode='ACTIONS',export_anim_slide_to_zero=True,export_frame_range=True)
    b=path.with_suffix('.glb').read_bytes()
    d=json.loads(b[20:20+struct.unpack_from('<I',b,12)[0]])
    assert [a['name'] for a in d['animations']]==[ac.name]
    tempo=s.frame_end
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps=30
    bpy.ops.import_scene.gltf(filepath=str(path)+'.glb')
    assert any(abs((a.frame_range[1]-a.frame_range[0])-(tempo-1))<.001 for a in bpy.data.actions)
    print('CLIP',nome,tempo,flush=True)
