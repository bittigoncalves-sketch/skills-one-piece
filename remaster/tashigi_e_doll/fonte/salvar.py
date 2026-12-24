"""Câmera já enquadrada ao abrir, luzes e piso excluídos da exportação."""
s.frame_start=1;s.frame_end=start-1
for ob in [*s.objects,cam.data]:
    ad=ob.animation_data
    if ad and ad.action:
        ad.action.name=id.title()+' | '+ob.name
        for fc in ad.action.layers[0].strips[0].channelbag(ad.action_slot).fcurves:
            for k in fc.keyframe_points:k.interpolation='LINEAR'
for i in range(3):
    light=bpy.data.lights.new('Luz','SUN');light.energy=[2.3,2.6,1.1][i]
    light.color=[(.88,.81,1),(1,.86,.78),(.60,.75,1)][i]
    obj=place('Luz',light);obj.rotation_euler=rot(*[(42,-29,-32),(-69,16,39),(35,52,41)][i]).to_euler()
s.world=bpy.data.worlds.new('Porto')
s.world.color=(.16,.49,.97)
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        sp=area.spaces.active;sp.overlay.show_overlays=False
        sp.shading.type='SOLID';sp.shading.color_type='MATERIAL'
        sp.shading.show_cavity=True;sp.shading.cavity_type='WORLD'
        sp.region_3d.view_perspective='CAMERA';sp.region_3d.view_camera_zoom=11
bpy.ops.object.select_all(action='DESELECT')
bpy.context.view_layer.objects.active=rig
rig.select_set(True)
s.frame_set(clips[37 if doll else 6]['inicio']+(13 if doll else 23))
s.sync_mode='AUDIO_SYNC'
(pasta/'clipes.json').write_text(json.dumps(clips,ensure_ascii=False,indent=2))

txt=bpy.data.texts.new('00 • Guia dos golpes')
txt.write(f'Espaço para reproduzir. Shift + seta esquerda volta ao início.\n{s.render.fps} fps | escala do rig original\n')
for c in clips:txt.write('%d – %d   %s  %s\n'%(c['inicio'],c['inicio']+c['quadros'],c['tecla'],c['titulo']))
if (out/'LEIA.md').exists():txt.write((out/'LEIA.md').read_text())
for i,ficha in enumerate((out/'LEIA.md').read_text().split('## ')[1:5],2):
    bpy.data.texts.new('%02d • '%i+ficha.splitlines()[0]).write(ficha)
bpy.ops.wm.save_as_mainfile(filepath=str(pasta/('combate_'+id+'.blend')),compress=True)
print('OK',len(s.objects),s.frame_end,flush=True)
