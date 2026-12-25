"""Mixagem local para conferir sinais e eventos sem alterar o arquivo autoral."""
import bpy
import wave

scene = bpy.context.scene
print('MIX_RANGE', scene.name, scene.frame_start, scene.frame_end,
      scene.use_preview_range, scene.frame_preview_start, scene.frame_preview_end)
bpy.ops.sound.mixdown(filepath='/tmp/seiryu_mix_final.wav', container='WAV', codec='PCM',
                      format='S16', accuracy=1024)
with wave.open('/tmp/seiryu_mix_final.wav') as audio:
    duracao = audio.getnframes() / audio.getframerate()
    esperado = (scene.frame_end - scene.frame_start + 1) * scene.render.fps_base / scene.render.fps
    if duracao < esperado - 0.1:
        raise RuntimeError(f'Mixagem truncada ({duracao:.2f}s de {esperado:.2f}s); execute no Blender com áudio disponível.')
print('SEIRYU_MIX /tmp/seiryu_mix_final.wav')
