import os, subprocess, sys
OUT = sys.argv[1]
CH = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
SCR = [('03-giris.png','Giriş'),('06-ana-sehife.png','Ana səhifə'),('07-canli-tenderler.png','Canlı Tenderlər'),('09-tender-detali.png','Tender detalı'),('14-sexsi-kabinet.png','Şəxsi Kabinet')]
VAR = [('a','Variant A · Klassik','saytın öz üslubu'),('b','Variant B · Qradiyent','mavi başlıqlar, üzən menyu'),('c','Variant C · Tünd rejim','gecə rejimi')]
W = 80*2 + 5*390 + 4*48
rows = ''
for v,t,s in VAR:
    cells = ''.join(f'<div class="cell"><div class="lb">{n}</div><img src="file://{OUT}/variant-{v}/{f}"></div>' for f,n in SCR)
    rows += f'<div class="vr"><div class="vt"><span class="tag {v}">{v.upper()}</span>{t}<small>{s}</small></div><div class="cells">{cells}</div></div>'
H = 170 + 3*(844+40+60) + 2*30 + 60
html = f'''<!DOCTYPE html><html lang="az"><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;700;800&display=block" rel="stylesheet">
<style>*{{margin:0;padding:0;box-sizing:border-box}}body{{width:{W}px;height:{H}px;background:#e6ebf3;font-family:'Plus Jakarta Sans';padding:56px 80px;color:#0f172a}}
h1{{font-size:34px;font-weight:800;letter-spacing:-.02em}}p.s{{font-size:17px;color:#475569;font-weight:600;margin-top:6px}}
.vr{{margin-top:34px}}.vt{{font-size:20px;font-weight:800;display:flex;align-items:center;gap:12px;height:36px}}.vt small{{font-size:15px;color:#64748b;font-weight:600}}
.tag{{font-size:13px;color:#fff;border-radius:8px;padding:4px 10px}}.tag.a{{background:#2563eb}}.tag.b{{background:linear-gradient(135deg,#172f7a,#3b82f6)}}.tag.c{{background:#0a0f1e}}
.cells{{display:flex;gap:48px;margin-top:14px}}.cell{{width:390px}}.lb{{font-size:14px;font-weight:700;color:#475569;margin-bottom:8px;height:18px}}
.cell img{{width:390px;height:844px;border-radius:40px;display:block;box-shadow:0 30px 60px -28px rgba(15,23,42,.45),0 0 0 1px rgba(15,23,42,.1)}}</style></head>
<body><h1>Tender.az — Mobil Tətbiq · 3 dizayn variantının müqayisəsi</h1><p class="s">Eyni ekranlar üç üslubda · tam dəst üçün boards/variant-a/b/c.png</p>{rows}</body></html>'''
hp = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'compare.html')
open(hp,'w',encoding='utf-8').write(html)
tmp = os.path.join(os.path.dirname(hp), '_cmp.png')
subprocess.run([CH,'--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files',f'--window-size={W},{H}','--force-device-scale-factor=1','--virtual-time-budget=15000',f'--screenshot={tmp}','file://'+hp],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=True)
from PIL import Image
Image.open(tmp).convert('RGB').save(os.path.join(OUT,'boards','muqayise.png'), optimize=True)
print(W,H)
