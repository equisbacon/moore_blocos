"""Gera os recortes de corpo inteiro dos personagens (assets/personagens/hq).

Fonte: código dos personagens do projeto (personagens/codigo: gen_lesson2.py gera lesson_chars2.json).
Passos (da pasta com os .py do projeto):
  1. python3 gen_lesson2.py                      -> lesson_chars2.json
  2. python3 este_script.py svgs                 -> svgs/<chave>.svg (humanos "0 -60 450 490", gatos "0 0 600 600")
  3. NODE_PATH=$(npm root -g) node render.js     -> png/<chave>.png (escala 1,5, fundo transparente)
  4. python3 este_script.py webp                 -> recorta, grava os .webp e poses_hq.dart
"""
import json, os, sys

def svgs():
    d = json.load(open('lesson_chars2.json'))
    os.makedirs('svgs', exist_ok=True)
    for k, v in d.items():
        vb = '0 0 600 600' if k.startswith('c_') else '0 -60 450 490'
        w, h = vb.split()[2:]
        open(f'svgs/{k}.svg', 'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{vb}" width="{w}" height="{h}">{v}</svg>')

def webp(dest='assets/personagens/hq'):
    from PIL import Image
    os.makedirs(dest, exist_ok=True)
    rows = []
    for f in sorted(os.listdir('png')):
        k = f[:-4]
        im = Image.open('png/' + f).convert('RGBA')
        bb = im.split()[-1].getbbox()
        im.crop(bb).save(f'{dest}/{k}.webp', 'WEBP', lossless=True, quality=100, method=6)
        y0 = 0 if k.startswith('c_') else -60
        rows.append((k, round(bb[0] / 1.5, 1), round(bb[1] / 1.5 + y0, 1), round((bb[2] - bb[0]) / 1.5, 1), round((bb[3] - bb[1]) / 1.5, 1)))
    json.dump(rows, open('poses_tab.json', 'w'))
    print(len(rows), 'poses')

if __name__ == '__main__':
    {'svgs': svgs, 'webp': webp}[sys.argv[1]]()
