"""Junta em arte/formas.png tudo o que a luta desenha muitas vezes: discos,
anéis, brilho, chamas e tiros. Numa imagem só, a placa desenha tudo de uma vez.
Escreve também jogo/nucleo/formas_mapa.gd, com o lugar de cada coisa.

Uso: python3 formas.py <pasta das fotos de formas_quadros.tscn>"""
import glob, os, sys
import numpy as np
from PIL import Image

RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
fotos = sys.argv[1]
FINURAS = [0.03, 0.045, 0.065, 0.09, 0.125, 0.17, 0.23, 0.31, 0.42, 0.6]
RAIOS_ANEL = [16, 44, 110]
RAIOS_DISCO = [6, 16, 44, 110]


def branco(a):
    im = np.full(a.shape + (4,), 255, np.uint8)
    im[..., 3] = np.round(np.clip(a, 0, 1) * 255)
    return Image.fromarray(im)


def longe(r):
    n = int(r + 2) * 2
    y, x = np.mgrid[0:n, 0:n] + 0.5 - n / 2
    return np.hypot(x, y)


def foto(nome, escala):
    """As fotos vêm 6 vezes maiores e com a cor já multiplicada pela transparência."""
    im = np.asarray(Image.open(os.path.join(fotos, nome + ".png")).convert("RGBA")).astype(float) / 255
    h, w = im.shape[:2]
    p = Image.fromarray
    canais = [np.asarray(p(im[..., i].astype(np.float32)).resize((round(w * escala / 6), round(h * escala / 6)), Image.BOX)) for i in range(4)]
    a = np.clip(canais[3], 1e-4, 1)
    cor = np.stack([np.clip(c / a, 0, 1) for c in canais[:3]] + [canais[3]], -1)
    # A borda transparente leva a cor do vizinho, senão aparece um fio escuro.
    fora = canais[3] < 0.004
    if fora.any() and not fora.all():
        for _ in range(3):
            soma = np.zeros(cor.shape[:2] + (3,)); n = np.zeros(cor.shape[:2])
            for dy, dx in ((0, 1), (1, 0), (0, -1), (-1, 0)):
                v = np.roll(cor, (dy, dx), (0, 1)); f = np.roll(fora, (dy, dx), (0, 1))
                soma += v[..., :3] * ~f[..., None]; n += ~f
            pinta = fora & (n > 0)
            cor[pinta, :3] = soma[pinta] / n[pinta][:, None]; fora = fora & ~pinta
    return Image.fromarray(np.round(cor * 255).astype(np.uint8), "RGBA")


pecas = {}
for r in RAIOS_DISCO:
    pecas[f"disco_{r}"] = branco(r - longe(r) + 0.5)
for r in RAIOS_ANEL:
    for i, q in enumerate(FINURAS):
        # q é a grossura dividida pelo raio do meio do traço.
        meio = r / (1 + q / 2); d = longe(r)
        pecas[f"anel_{r}_{i}"] = branco(np.minimum(r - d + 0.5, d - (meio - meio * q / 2) + 0.5))
pecas["cheio"] = branco(np.ones((12, 12)))
pecas["risco"] = branco(np.repeat(np.clip(np.minimum(np.arange(12) + 0.5, 11.5 - np.arange(12)) / 1.5, 0, 1)[:, None], 12, 1))
pecas["brilho"] = Image.open(f"{RAIZ}/arte/sala/brilho.png").convert("RGBA").resize((128, 128), Image.LANCZOS)
pecas["chamusco"] = Image.open(f"{RAIZ}/arte/particulas/scorch_02.png").convert("RGBA")
for i in range(16):
    pecas[f"fogo_{i:02d}"] = foto(f"fogo_{i:02d}", 1.5)
    pecas[f"tocha_{i:02d}"] = foto(f"tocha_{i:02d}", 2.5)
for n in ("flecha", "faca", "multa"):
    for k in (0, 1):
        pecas[f"{n}_{k}"] = foto(f"{n}_{k}", 3)

LARGO, FOLGA = 2048, 3
x = y = alto = 0
lugares = {}
for nome, im in sorted(pecas.items(), key=lambda p: -p[1].height):
    if x + im.width + FOLGA > LARGO:
        x, y, alto = 0, y + alto + FOLGA, 0
    lugares[nome] = (x, y, im.width, im.height)
    alto = max(alto, im.height)
    x += im.width + FOLGA
folha = Image.new("RGBA", (LARGO, -(-(y + alto) // 4) * 4), (255, 255, 255, 0))
for nome, im in pecas.items():
    folha.paste(im, lugares[nome][:2])
folha.save(f"{RAIZ}/arte/formas.png", optimize=True)


def ret(n, dentro=0):
    a, b, c, d = lugares[n]
    return f"Rect2({a + dentro}, {b + dentro}, {c - 2 * dentro}, {d - 2 * dentro})"


def lista(ns):
    return "[" + ", ".join(ret(n) for n in ns) + "]"


with open(f"{RAIZ}/jogo/nucleo/formas_mapa.gd", "w") as f:
    f.write("class_name FormasMapa\n## Onde está cada forma em arte/formas.png. Gerado por arte/como_foi_feita/formas.py.\n\n")
    f.write(f"const FINURAS: Array[float] = {FINURAS}\nconst RAIOS_ANEL: Array[int] = {RAIOS_ANEL}\nconst RAIOS_DISCO: Array[int] = {RAIOS_DISCO}\n")
    f.write(f"const DISCOS: Array[Rect2] = {lista([f'disco_{r}' for r in RAIOS_DISCO])}\n")
    f.write("## Um grupo por raio, na ordem de FINURAS.\nconst ANEIS: Array[Rect2] = " + lista([f"anel_{r}_{i}" for r in RAIOS_ANEL for i in range(len(FINURAS))]) + "\n")
    f.write(f"const CHEIO := {ret('cheio', 3)}\nconst RISCO := Rect2({lugares['risco'][0] + 3}, {lugares['risco'][1]}, 6, 12)\nconst BRILHO := {ret('brilho')}\nconst CHAMUSCO := {ret('chamusco')}\n")
    for n in ("fogo", "tocha"):
        f.write(f"const {n.upper()}: Array[Rect2] = {lista([f'{n}_{i:02d}' for i in range(16)])}\n")
    for n in ("flecha", "faca", "multa"):
        f.write(f"const {n.upper()}: Array[Rect2] = {lista([f'{n}_{k}' for k in (0, 1)])}\n")
print(folha.size)
