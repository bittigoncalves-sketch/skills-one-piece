"""Monta o trailer com os seis capítulos e o WAV do Sequenciador."""
from pathlib import Path
import os, subprocess, json
from roteiro import *
destino=Path(__file__).resolve().parents[1]
tmp=Path(os.environ['OM_TMP'])
meta=';FFMETADATA1\ntitle=OCEAN MAN • Capitão das Marés\n'
for k,titulo,d in CAPITULOS:
    meta+=f'[CHAPTER]\nTIMEBASE=1/30\nSTART={INI[k]-1}\nEND={INI[k]+d-1}\ntitle={k} • {titulo}\n'
(tmp/'capitulos.txt').write_text(meta)
for i in range(1,TOTAL+1):
    with (tmp/f'filme_{i:04}.jpg').open('rb') as fp:
        fp.seek(-2,2)
        assert fp.read()==b'\xff\xd9',i
subprocess.run(['ffmpeg','-loglevel','error','-y','-framerate','30','-start_number','1','-i',str(tmp/'filme_%04d.jpg'),
    '-i',str(destino/'mare.wav'),'-f','ffmetadata','-i',str(tmp/'capitulos.txt'),'-map','0:v','-map','1:a','-map_chapters','2',
    '-map_metadata','2','-af','loudnorm=I=-15:TP=-1.8:LRA=10','-c:a','aac','-b:a','224k','-ar','48000',
    '-c:v','libx264','-pix_fmt','yuv420p','-crf','15','-preset','fast','-threads','8','-movflags','+faststart',str(destino/'trailer.mp4')],check=True)
# Oito segundos iniciais a meia velocidade, com a trilha desacelerada.
subprocess.run(['ffmpeg','-loglevel','error','-y','-i',str(destino/'trailer.mp4'),'-map_chapters','-1',
    '-vf','trim=end_frame=237,setpts=2*(PTS-STARTPTS),fps=30','-af','atrim=end=7.9,asetpts=PTS-STARTPTS,atempo=0.5,apad=pad_dur=0.1,afade=t=out:st=15.52:d=0.28',
    '-t','15.8','-c:a','aac','-b:a','192k','-c:v','libx264','-pix_fmt','yuv420p','-crf','15','-threads','7','-movflags','+faststart',str(destino/'rajadas_05x.mp4')],check=True)
