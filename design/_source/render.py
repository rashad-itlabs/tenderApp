#!/usr/bin/env python3
"""HTML-ləri Chrome ilə PNG-yə çevirir, ekranları kəsir, lövhələri yaradır."""
import os, subprocess, sys
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen

BUILD = gen.BUILD
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(BUILD, 'out')
ONLY = sys.argv[2] if len(sys.argv) > 2 else 'abc'
CH = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
SLUG = ['splash', 'onboarding', 'giris', 'qeydiyyat', 'tesdiq', 'ana-sehife', 'canli-tenderler', 'filtrler',
        'tender-detali', 'bildirisler', 'kateqoriyalar', 'tarifler', 'odenis', 'sexsi-kabinet', 'sual-cavab']


def shot(html, png, scale):
    subprocess.run([CH, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--no-first-run',
                    f'--window-size={gen.BW},{gen.BH}', f'--force-device-scale-factor={scale}',
                    '--virtual-time-budget=20000', f'--screenshot={png}', 'file://' + html],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True, timeout=180)


def main():
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(os.path.join(OUT, 'boards'), exist_ok=True)
    for v in ONLY:
        vdir = os.path.join(OUT, f'variant-{v}')
        os.makedirs(vdir, exist_ok=True)
        # board (1x for overview)
        tmp = os.path.join(BUILD, f'_board_{v}.png')
        shot(os.path.join(BUILD, f'variant-{v}.html'), tmp, 2)
        im = Image.open(tmp).convert('RGB')
        im.resize((gen.BW, gen.BH), Image.LANCZOS).save(os.path.join(OUT, 'boards', f'variant-{v}.png'), optimize=True)
        # flat 2x crops
        tmp2 = os.path.join(BUILD, f'_flat_{v}.png')
        shot(os.path.join(BUILD, f'variant-{v}-flat.html'), tmp2, 2)
        fl = Image.open(tmp2).convert('RGB')
        for i, (num, name, fn, cls) in enumerate(gen.SCREENS):
            x, y = gen.pos(i)
            fl.crop((x * 2, y * 2, (x + gen.SW) * 2, (y + gen.SH) * 2)).save(
                os.path.join(vdir, f'{num}-{SLUG[i]}.png'), optimize=True)
        print('done', v, flush=True)


if __name__ == '__main__':
    main()
