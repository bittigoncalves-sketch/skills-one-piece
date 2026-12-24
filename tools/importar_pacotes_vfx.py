#!/usr/bin/env python3
"""Copia dos pacotes Vefects (zips do dono) só o que o jogo usa, para assets/textures/terceiros/ (fora do git: a licença proíbe redistribuir).
Uso, na raiz do projeto: python3 -I tools/importar_pacotes_vfx.py   e depois   tools/dev_tests/godot_seguro.sh --import
Reescreve res://Vefects/... para a pasta nova, tira os uid e adapta os shaders de tela a uma malha presa na câmera (23/12/2026)."""
import os, re, sys, zipfile

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORIGEM = os.path.join(RAIZ, "assets godot(importados pelo usuário)")
DESTINO = "assets/textures/terceiros/"
ELEMENTOS = ["Cosmos_01", "Dark_01", "Earth_01", "Electric_01", "Fire_01", "Fire_02", "Ice_01", "Nature_01", "Sound_01", "Void_01", "Water_01"]
PACOTES = {
    "vefects_trails": ("Vefects_Trails_VFX_", ["SH_Vefects_VFX_URP_Trail_New_Mesh.gdshader"] + [f"M_VFX_URP_Trail_{e}_Mesh.tres" for e in ELEMENTOS]),
    "vefects_impacto": ("Vefects_Easy_Impact_Frames_", ["SH_Vefects_Impact_Frame_Advanced_01_Always_Mesh.gdshader", "M_VFX_Impact_Frame_Advanced_01_Always.tres"]),
    "vefects_zoom": ("Vefects_Easy_Zoom_Blur_", ["SH_Vefects_VFX_Zoom_Blur_01_URP_Two_Sided_Mesh.gdshader"]),
    "vefects_topo": ("Vefects_Render_Particles_", ["VFX_Render_Particles_Always_On_Top_01_Mix.tscn", "VFX_Render_Particles_Always_On_Top_Icon_02_Once.tscn"]),
    "vefects_onda": ("Vefects_Easy_Shockwaves_", ["SH_Vefects_VFX_Easy_Shockwave_URP_Two_Sided_Mesh.gdshader", "M_VFX_Shockwave_Example_01.tres", "SM_VFX_Cyl_In_Out_Floor_01.tres"]),
}
TEXTO = (".gdshader", ".gdshaderinc", ".tres", ".tscn", ".gd")
REF = re.compile(r'res://(Vefects/[^"]+)')


def adaptar(nome, t):
    if nome == "SH_Vefects_VFX_URP_Trail_New_Mesh.gdshader":
        t = t.replace("cull_back", "cull_disabled")          # a fita vira de lado o tempo todo
    if nome == "SH_Vefects_Impact_Frame_Advanced_01_Always.gdshaderinc":
        # Na malha não existe fluxo por partícula: os sete valores viram parâmetros que o jogo anima.
        nomes = {"intensity": 1.0, "desaturation": 1.0, "contrast": 5.0, "invert": 0.0, "boost_stream": 1.0, "noise_size": 1.0, "lut_core_pan": 0.0}
        for n in nomes:
            t, k = re.subn(r"\n\tfloat %s = vfx_tc\d\.\w;" % n, "", t)
            assert k == 1, n
        t = t.replace("void fragment() {", "".join(f"uniform float {n} = {v};\n" for n, v in nomes.items()) + "\nvoid fragment() {", 1)
    if nome in ("SH_Vefects_Impact_Frame_Advanced_01_Always.gdshaderinc", "Vefects_Radial_Zoom_Blur.gdshaderinc"):
        assert "OPAQUE_DOWNSAMPLING = 2" in t
        t = t.replace("OPAQUE_DOWNSAMPLING = 2", "OPAQUE_DOWNSAMPLING = 1")          # 4 leituras da tela viram 1
    if nome == "SH_Vefects_VFX_Zoom_Blur_01_URP.gdshaderinc":
        # A textura da tela só tem objetos opacos: o miolo fica de fora para o golpe e a mira não sumirem sob o borrão.
        a = "\tVFX_OUTPUT(blur.rgb * vfx_color.rgb, mask);"
        assert a in t
        t = t.replace(a, "\tmask *= smoothstep(centro_livre * 0.5, centro_livre, length(particle_uv * 2.0 - 1.0));\n" + a)
        t = t.replace("void fragment() {", "uniform float centro_livre = 0.0;\n\nvoid fragment() {", 1)
    if nome == "SH_Vefects_VFX_Easy_Shockwave_URP.gdshaderinc":
        # Os seis valores por partícula viram parâmetros que o jogo anima (`AkumaVisual.onda`).
        nomes = {"vfx_tc0.z": ("deslocamento", 0.0), "vfx_tc0.w": ("aberracao", 0.0), "vfx_tc1.x": ("ruido", 1.0), "vfx_tc1.y": ("brilho", 2.0),
                 "vfx_tc1.z": ("sem_cor", 1.0), "vfx_tc1.w": ("erosao", 0.0)}
        for de, (n, _v) in nomes.items():
            assert de in t, de
            t = t.replace(de, n)
        t = t.replace("void fragment() {", "".join(f"uniform float {n} = {v};\n" for n, v in nomes.values()) + "uniform vec4 tinta : source_color = vec4(1.0);\n\nvoid fragment() {", 1)
        t = t.replace("vfx_color * vec4(base", "tinta * vfx_color * vec4(base", 1)
    if nome == "M_VFX_Shockwave_Example_01.tres":
        t = t.replace("Shockwave_URP.gdshader", "Shockwave_URP_Two_Sided_Mesh.gdshader")
    if nome == "M_VFX_Impact_Frame_Advanced_01_Always.tres":
        t = t.replace("Advanced_01_Always.gdshader", "Advanced_01_Always_Mesh.gdshader")
    return t


def copiar(pasta, comeco, sementes):
    zips = [z for z in os.listdir(ORIGEM) if z.startswith(comeco) and z.endswith(".zip")]
    if not zips:
        sys.exit(f"pacote {comeco} não encontrado em {ORIGEM}")
    z = zipfile.ZipFile(os.path.join(ORIGEM, zips[0]))
    onde = {}
    for n in z.namelist():
        i = n.find("Vefects/")
        if i >= 0 and not n.endswith("/"):
            onde.setdefault(n[i:], n)
    por_nome = {os.path.basename(k): k for k in onde}
    fila, feitos = [por_nome[s] for s in sementes], set()
    alvo = os.path.join(RAIZ, DESTINO, pasta)
    os.makedirs(alvo, exist_ok=True)
    while fila:
        c = fila.pop()
        if c in feitos:
            continue
        feitos.add(c)
        nome = os.path.basename(c)
        dados = z.read(onde[c])
        if nome.endswith(TEXTO):
            t = adaptar(nome, dados.decode("utf-8"))
            for r in REF.findall(t):
                if r not in onde:
                    sys.exit(f"{nome}: falta {r} no pacote")
                fila.append(r)
            t = REF.sub(lambda m: f"res://{DESTINO}{pasta}/{os.path.basename(m.group(1))}", t)
            t = re.sub(r' uid="uid://\w+"', "", t)
            dados = t.encode("utf-8")
        with open(os.path.join(alvo, nome), "wb") as f:
            f.write(dados)
    lic = [n for n in z.namelist() if n.endswith("LICENSE.txt")]
    if lic:
        open(os.path.join(alvo, "LICENSE.txt"), "wb").write(z.read(lic[0]))
    print(pasta, len(feitos), "arquivos", sum(os.path.getsize(os.path.join(alvo, f)) for f in os.listdir(alvo)) // 1024, "KB")


for pasta, (comeco, sementes) in PACOTES.items():
    copiar(pasta, comeco, sementes)
