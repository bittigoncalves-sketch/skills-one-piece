#!/usr/bin/env python3
"""UserPromptSubmit: se o prompt fala em construir/criar/fazer skill (ou Skill Builder), lembra o Claude de ativar `construir-skill-one-piece`
(que liga as skills scenario-godot-*, o Skills Builder e o Blender). Só injeta contexto; não executa nada do prompt."""
import json, re, sys

try:
    prompt = str(json.load(sys.stdin).get("prompt", ""))
except Exception:
    sys.exit(0)

GATILHO = re.compile(
    r"(constru|cri[ae]|faz|mont|refa[zç]|ger[ae]|desenvolv|implement|remake)\w*\s+(?:\S+\s+){0,5}?skills?\b"
    r"|skills?[\s_-]*builder|nova[s]?\s+skills?\b"
    r"|(?:refa[zç]|remake|ajust|melhor|constru|cri[ae])\w*\s+(?:\S+\s+){0,3}?(?:fruta|akuma|golpe|t[ée]cnica)s?\b",
    re.IGNORECASE,
)
if GATILHO.search(prompt):
    print(json.dumps({"hookSpecificOutput": {
        "hookEventName": "UserPromptSubmit",
        "additionalContext": (
            "O pedido é de CONSTRUIR/ajustar skill do SKILLS ONE PIECE. Antes de agir, invoque a skill `construir-skill-one-piece` (Skill tool): "
            "ela orienta o uso do Skills Builder, do Blender e das skills scenario-godot-expert, -vfx, -shaders e -animation "
            "(adaptadas a Godot 4.6.3/Linux, sempre --headless)."),
    }}))
