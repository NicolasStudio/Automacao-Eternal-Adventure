"""Ajudantes para comparar itens pelo ícone.

O ícone de cada equipamento já diz o slot e a raridade, por exemplo:
    assets/img/assets/items/weapons/sword-rarity-comum.png
    pasta "weapons" -> slot weapon | "sword" -> família | "comum" -> raridade
"""
import re

# Pasta do ícone -> data-slot da tela de equipados
PASTA_PARA_SLOT = {
    "weapons": "weapon",
    "helmets": "helmet",
    "chest": "chest",
    "legs": "leg",
    "boots": "boot",
    "ring": "ring",
    "amulet": "amulet",
}

# Da mais fraca para a mais forte
RARIDADES = ["comum", "incomum", "rare", "mistico", "lendario", "ultraje"]

_ICONE = re.compile(r"items/([^/]+)/([^/]+)-rarity-([a-z]+)\.png", re.I)


def classificar_icone(src):
    """Devolve {slot, familia, raridade, nivel_raridade} ou None se não for equipamento."""
    achou = _ICONE.search(src or "")
    if not achou:
        return None
    pasta, familia, raridade = achou.group(1), achou.group(2), achou.group(3).lower()
    if pasta not in PASTA_PARA_SLOT or raridade not in RARIDADES:
        return None
    return {
        "slot": PASTA_PARA_SLOT[pasta],
        "familia": familia,
        "raridade": raridade,
        "nivel_raridade": RARIDADES.index(raridade),
    }


def itens_para_vender(equipados, itens):
    """Escolhe os itens repetidos do inventário que podem ser vendidos.

    equipados: {slot: src do ícone equipado}
    itens: lista de {uid, nome, src} do Mercado
    Vende só o que é do MESMO slot e da MESMA família do equipado
    (ex: outra "Espada") e de raridade igual ou inferior.
    """
    usados = {}
    for slot, src in equipados.items():
        info = classificar_icone(src)
        if info:
            usados[info["slot"]] = info

    vender = []
    for item in itens:
        info = classificar_icone(item["src"])
        if not info:
            continue
        equipado = usados.get(info["slot"])
        if not equipado:
            continue
        if info["familia"] == equipado["familia"] and info["nivel_raridade"] <= equipado["nivel_raridade"]:
            vender.append(dict(item, raridade=info["raridade"]))
    return vender
