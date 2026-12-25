#!/usr/bin/env python3
"""Pele do HIGUMA chefe da raid (mp_higuma, 03/12/2026), refeita pela referência do anime (art_src/references/higuma/).

Parte da skin do mod (lida direto de mapas/modelos/mp_higuma.glb — arte provisória, fora do git) e troca só o que destoa da referência:
  - casaco marrom  #6e3d2c  → BORDÔ (o casaco aberto do anime), com sombra nas bordas;
  - nas PERNAS o mesmo marrom → calça escura;
  - camisa branca  #e9e9e9  → PELE (o peito fica à mostra no casaco aberto);
  - corrente dourada #b19227 → contas LARANJA grandes (claras/escuras alternadas);
  - cabeça: laterais e nuca inteiras de cabelo preto (o cabelo longo; o volume 3D vem de cabelo_higuma.glb).
O rosto do mod (que já tem o bigode e o cavanhaque) fica como está.

    python3 -I tools/mine_piece/gerar_skin_higuma.py
Saída: assets/textures/higuma/pele_higuma.png (mesma resolução da original, 256×256 = layout 64×64 ×4).
"""
import io
import json
import struct
from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
GLB = RAIZ / "mapas" / "modelos" / "mp_higuma.glb"
SAIDA = RAIZ / "assets" / "textures" / "higuma" / "pele_higuma.png"

MARROM = (0x6E, 0x3D, 0x2C)
BRANCO = (0xE9, 0xE9, 0xE9)
OURO = (0xB1, 0x92, 0x27)
PELE = (0xB5, 0x90, 0x6D)
BORDO, BORDO_SOMBRA = (0x74, 0x22, 0x26), (0x52, 0x16, 0x1A)
CALCA = (0x2E, 0x26, 0x22)
CONTA, CONTA_ESCURA = (0xF2, 0x7A, 0x12), (0xA8, 0x42, 0x08)
CABELO = (0x12, 0x12, 0x12)

# Faces no layout 64×64 do Minecraft: (x, y, largura, altura).
CABECA_LADOS = [(0, 8, 8, 8), (16, 8, 8, 8), (24, 8, 8, 8)]          # direita, esquerda, costas da cabeça
PERNAS = [(0, 16, 16, 16), (16, 48, 16, 16)]                         # perna direita e esquerda (todas as faces)


def textura_do_glb(caminho: Path) -> Image.Image:
    dados = caminho.read_bytes()
    _, _, _ = struct.unpack_from("<III", dados, 0)
    tam_json, _ = struct.unpack_from("<II", dados, 12)
    gltf = json.loads(dados[20:20 + tam_json])
    inicio_bin = 20 + tam_json + 8
    for img in gltf["images"]:
        if img.get("name") == "corpo" or len(gltf["images"]) == 1:
            vista = gltf["bufferViews"][img["bufferView"]]
            ini = inicio_bin + vista.get("byteOffset", 0)
            return Image.open(io.BytesIO(dados[ini:ini + vista["byteLength"]])).convert("RGBA")
    raise SystemExit("textura 'corpo' não achada em " + str(caminho))


def perto(c, alvo, tol=18):
    return all(abs(c[i] - alvo[i]) <= tol for i in range(3))


def dentro(x, y, rets, k):
    return any(rx * k <= x < (rx + rw) * k and ry * k <= y < (ry + rh) * k for rx, ry, rw, rh in rets)


def gerar() -> None:
    img = textura_do_glb(GLB)
    k = img.size[0] // 64
    px = img.load()
    for y in range(img.size[1]):
        for x in range(img.size[0]):
            c = px[x, y]
            if c[3] == 0:
                continue
            gx, gy = x // k, y // k                                   # pixel na grade 64×64
            if dentro(x, y, CABECA_LADOS, k):
                px[x, y] = (*CABELO, 255)
            elif perto(c, MARROM):
                if dentro(x, y, PERNAS, k):
                    px[x, y] = (*CALCA, 255)
                else:
                    px[x, y] = (*(BORDO_SOMBRA if gy in (31, 63) else BORDO), 255)     # bainha escura na última linha do tronco/braço
            elif perto(c, BRANCO, 30):
                px[x, y] = (*PELE, 255)
            elif perto(c, OURO, 30):
                px[x, y] = (*(CONTA if (gy // 1) % 2 == 0 else CONTA_ESCURA), 255)
    SAIDA.parent.mkdir(parents=True, exist_ok=True)
    img.save(SAIDA)
    print("[higuma] pele:", SAIDA.relative_to(RAIZ), img.size)


if __name__ == "__main__":
    gerar()
