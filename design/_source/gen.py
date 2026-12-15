#!/usr/bin/env python3
"""Tender.az mobil tətbiq UI ekranlarını 3 variantda HTML kimi yaradır."""
import os, sys

BUILD = os.path.dirname(os.path.abspath(__file__))

SW, SH = 390, 844
COLS, PADX, GAPX, TOP, PITCH = 5, 80, 56, 200, 954
ROWS = 3
BW = PADX * 2 + COLS * SW + (COLS - 1) * GAPX
BH = TOP + ROWS * PITCH - 70 + 80


def pos(i):
    c, r = i % COLS, i // COLS
    return PADX + c * (SW + GAPX), TOP + r * PITCH


# ---------------------------------------------------------------- data
CATS = [
    ('Tikinti və Təmir', 110, 'construction'),
    ('İT və Proqram Təminatı', 56, 'computer'),
    ('Tibb və Əczaçılıq', 19, 'medical_services'),
    ('Nəqliyyat və Ehtiyat Hissələri', 47, 'local_shipping'),
    ('Qida və Kənd Təsərrüfatı', 40, 'agriculture'),
    ('Mebel, Dəftərxana və Təsərrüfat', 29, 'chair'),
    ('Mühafizə və Təhlükəsizlik', 10, 'shield'),
    ('Energetika və Kommunal', 14, 'bolt'),
    ('Xidmətlər və Konsaltinq', 6, 'business_center'),
    ('Digər Mallar və Xidmətlər', 1027, 'category'),
]

T = [
    dict(id='363101', cat=0, title='Müəssisənin inzibati binasında əsaslı təmir və bərpa işlərinin satın alınması',
         org='Dövlət Satınalmaları Agentliyi', budget='124,500', dl='28.12 · 17:00', left='18 gün', st='ok'),
    dict(id='363102', cat=1, title='Elektron sənəd dövriyyəsi sisteminin işlənib hazırlanması və tətbiqi',
         org='Rəqəmsal İnkişaf Mərkəzi', budget='68,400', dl='12.12 · 18:00', left='2 gün', st='warn'),
    dict(id='363103', cat=2, title='Tibbi sərf materiallarının və laboratoriya reagentlərinin satın alınması',
         org='Mərkəzi Klinika PHŞ', budget='92,300', dl='20.12 · 17:00', left='10 gün', st='ok'),
    dict(id='363104', cat=5, title='Ümumtəhsil məktəbləri üçün partaların və ofis mebelinin satın alınması',
         org='Regional Təhsil İdarəsi', budget='31,800', dl='11.12 · 17:00', left='Sabah', st='danger'),
    dict(id='363105', cat=3, title='Avtomobil parkı üçün ehtiyat hissələrinin və sürtkü yağlarının alınması',
         org='Nəqliyyat Xidmətləri İdarəsi', budget='54,000', dl='31.12 · 17:00', left='21 gün', st='ok'),
    dict(id='363106', cat=6, title='Yarımstansiyaların fiziki mühafizəsi və videomüşahidə xidmətləri',
         org='Enerji Təchizatı ASC', budget='79,200', dl='15.12 · 12:00', left='5 gün', st='ok'),
]


# ---------------------------------------------------------------- atoms
def ms(n, size=None, cls='', st=''):
    s = (f'font-size:{size}px;' if size else '') + st
    return f'<span class="ms {cls}" style="{s}">{n}</span>'


def sb():
    return ('<div class="sb"><span class="sb-time">9:41</span><span class="sb-icons">'
            + ms('signal_cellular_alt', 18, 'fill') + ms('wifi', 18, 'fill')
            + ms('battery_full', 21, 'fill rot') + '</span></div>')


def ibx(icon, cls='', fill=False, dot=False):
    d = '<i class="dot"></i>' if dot else ''
    return f'<div class="ib bx {cls}">{ms(icon, 22, "fill" if fill else "")}{d}</div>'


def ab(title, back=True, right='', sub=''):
    left = ibx('arrow_back') if back else ''
    s = f'<small>{sub}</small>' if sub else ''
    return f'<div class="ab{"" if back else " nb"}">{left}<div class="ab-t">{title}{s}</div>{right}</div>'


NAV = [('home', 'Ana səhifə'), ('list_alt', 'Tenderlər'), ('notifications', 'Bildirişlər'),
       ('bookmark', 'Seçilmişlər'), ('person', 'Kabinet')]


def nav(active):
    out = '<div class="navfade"></div><div class="nav">'
    for i, (ic, l) in enumerate(NAV):
        on = ' on' if i == active else ''
        b = '<span class="bdg">3</span>' if ic == 'notifications' else ''
        out += f'<div class="it{on}">{ms(ic, 24, "fill" if i == active else "")}<span class="lbl">{l}</span>{b}</div>'
    return out + '</div>'


def steps(active):
    labels = ['Məlumatlar', 'Təsdiq', 'Ödəniş']
    out = '<div class="steps">'
    for i, l in enumerate(labels):
        if i:
            out += f'<span class="ln{" done" if i <= active else ""}"></span>'
        cls = 'done' if i < active else ('on' if i == active else '')
        inner = ms('check', 15) if i < active else str(i + 1)
        out += f'<span class="st {cls}"><i>{inner}</i>{l}</span>'
    return out + '</div>'


def tc(t, saved=False):
    name, _, icon = CATS[t['cat']]
    return f'''<div class="tc">
<div class="tc-top"><span class="pill">{ms(icon, 14)}{name}</span><span class="tc-id">#{t['id']}</span>{ms('bookmark', 21, 'tc-bm' + (' fill on' if saved else ''))}</div>
<div class="tc-title">{t['title']}</div>
<div class="tc-org">{ms('account_balance', 16)}<span>{t['org']}</span></div>
<div class="tc-foot"><div><div class="lb">Ehtimal olunan büdcə</div><div class="tc-budget">{t['budget']} ₼</div></div>
<div class="r"><div class="lb">Son müraciət</div><div class="tc-dl">{ms('schedule', 15)}{t['dl']}<span class="badge {t['st']}">{t['left']}</span></div></div></div>
</div>'''


def chip(label, cnt=None, on=False, icon=None, cls=''):
    c = f'<span class="cnt">{cnt}</span>' if cnt is not None else ''
    i = ms(icon, 16) if icon else ''
    return f'<span class="chip {cls}{" on" if on else ""}">{i}{label}{c}</span>'


def fchip(label, sel=False, cnt=None, icon=None):
    c = f'<span class="cnt">{cnt}</span>' if cnt is not None else ''
    i = ms('check', 15) if sel else (ms(icon, 15) if icon else '')
    return f'<span class="chip sm{" sel" if sel else ""}">{i}{label}{c}</span>'


# ---------------------------------------------------------------- screens
def s_splash():
    return f'''{sb()}
<div class="sp-c"><div class="rings"><i></i><i></i><i></i></div>
<div class="logo xl">{ms('handshake', 58, 'fill')}</div>
<div class="wm xl">Tender<span>.az</span></div>
<div class="tagl">AĞILLI TENDER MONİTORİNQİ</div></div>
<div class="sp-b"><div class="loader"><i></i></div>
<div class="live"><span class="ldot"></span>etender.gov.az ilə 24/7 canlı inteqrasiya</div></div>'''


def art_row(cat, amt, w):
    return f'<div class="ar"><span class="pill xs">{cat}</span><span class="sk" style="width:{w}px"></span><b class="am">{amt} ₼</b></div>'


def s_onb():
    return f'''{sb()}
<div class="ob-top"><div class="dots"><i class="on"></i><i></i><i></i></div><span class="lnk">Keç</span></div>
<div class="art"><div class="art-bg"></div>
 <div class="art-list card"><div class="al-h"><b><span class="ldot sm"></span> Canlı Tenderlər</b></div>
 {art_row('Tikinti', '124,500', 96)}{art_row('İT', '68,400', 120)}{art_row('Tibb', '92,300', 84)}{art_row('Nəqliyyat', '54,000', 60)}</div>
 <div class="art-notif card">
  <div class="an-h"><div class="an-i">{ms('mail', 18, 'fill')}</div><div class="an-t"><b>Tender.az Bildiriş</b><small>E-poçt • İndi</small></div></div>
  <div class="an-k">{ms('campaign', 15, 'fill')}YENİ TENDER ELANI!</div>
  <div class="an-b">Sumqayıt şəhərində əsaslı təmir işləri</div>
  <div class="an-f"><span class="badge ok">Aktiv</span><small>Təşkilat: İcra Hakimiyyəti</small></div>
 </div>
 <div class="art-chip">{ms('verified', 16, 'fill')}Rəsmi Dövlət Portalı</div>
</div>
<div class="ob-tx"><span class="eyebrow"><span class="ldot sm"></span>etender.gov.az ilə 24/7 inteqrasiya</span>
<div class="h1">Dövlət Satınalmalarında Fürsətləri <span class="hl">İlk Siz Qazanın</span></div>
<p class="p">Sizə uyğun tenderlər dərc olunan kimi E-poçt və WhatsApp ilə anında bildiriş alın.</p>
<div class="mstats"><div><b>3,100+</b><small>Aktiv Tender</small></div><div><b class="pri">&lt; 15 dəq</b><small>Xəbərdarlıq</small></div><div><b class="ok">100%</b><small>Rəsmi Məlumat</small></div></div>
</div>
<div class="ob-b"><div class="btn pri">Başlayaq {ms('arrow_forward', 20)}</div><div class="btn ghost">Hesabım var · <b>Daxil ol</b></div></div>'''


def s_login():
    return f'''<div class="topband hero">{sb()}
<div class="lg-hero"><div class="lg-brand"><div class="logo">{ms('handshake', 26, 'fill')}</div><div><div class="wm">Tender<span>.az</span></div><div class="tagl sm">AĞILLI TENDER MONİTORİNQİ</div></div></div>
<div class="h1 c">Hesaba Daxil Olun</div><p class="p c">Dövlət satınalmaları monitorinq kabinetinizə daxil olun</p></div></div>
<div class="body ov"><div class="overlap">
<div class="seg"><div class="on">Giriş Et</div><div>Yeni Qeydiyyat</div></div>
<div class="field mt16"><div class="flabel">E-poçt ünvanı</div><div class="input focus">{ms('mail', 20)}<span>eli@sirket.az</span><span class="caret"></span></div></div>
<div class="field"><div class="flabel">Şifrə</div><div class="input">{ms('lock', 20)}<span class="pw">••••••••••</span>{ms('visibility_off', 20, 'ml')}</div></div>
<div class="row-sb"><span class="cbl"><span class="cb on">{ms('check', 16)}</span>Məni xatırla</span><span class="lnk">Şifrəni unutmusunuz?</span></div>
<div class="btn pri mt16">Daxil Ol {ms('arrow_forward', 20)}</div>
<div class="or"><span>və ya</span></div>
<div class="btn sec">{ms('sms', 20)}SMS kodu ilə daxil ol</div>
</div>
<div class="lg-foot">Hesabınız yoxdur? <span class="lnk">Qeydiyyatdan Keç</span></div>
<div class="secure">{ms('encrypted', 16)}Məlumatlarınız SSL şifrələmə ilə qorunur</div>
</div>'''


def s_reg():
    return f'''<div class="topband">{sb()}{ab('Qeydiyyat', right='<span class="tb">1 / 3</span>')}{steps(0)}</div>
<div class="body">
<div class="field"><div class="flabel">Ad və Soyad *</div><div class="input">{ms('person', 20)}<span>Əli Məmmədov</span></div></div>
<div class="field"><div class="flabel">VÖEN (10 rəqəm) *</div><div class="frow"><div class="input okb f1">{ms('badge', 20)}<span class="mono">1402715001</span>{ms('check_circle', 20, 'fill okc ml')}</div><div class="btn sec sm w80">Yoxla</div></div></div>
<div class="field"><div class="flabel">Şirkət / Təşkilat adı <em>(VÖEN-dən avtomatik)</em></div><div class="input auto">{ms('apartment', 20)}<span>“Bakı İnşaat Qrupu” MMC</span><span class="badge ok ml">{ms('auto_awesome', 13, 'fill')}Avto</span></div></div>
<div class="field"><div class="flabel">E-poçt *</div><div class="input focus">{ms('mail', 20)}<span>eli@sirket.az</span><span class="caret"></span></div></div>
<div class="field"><div class="flabel">Mobil nömrə (SMS OTP) *</div><div class="input"><span class="pfx">🇦🇿 +994</span><span>(50) 123-45-67</span></div></div>
<div class="field"><div class="flabel">Şifrə *</div><div class="input">{ms('lock', 20)}<span class="pw">••••••••••</span>{ms('visibility_off', 20, 'ml')}</div><div class="pwm"><i class="on"></i><i class="on"></i><i class="on"></i><i></i><span>Güclü şifrə</span></div></div>
<div class="note">{ms('verified_user', 20, 'fill')}<div><b>Rəsmi VÖEN və 2 addımlı təsdiq</b>VÖEN Vergi bazasından real vaxtda yoxlanılır, sonra SMS və e-poçt təsdiqi.</div></div>
</div>
<div class="bbar"><div class="btn pri">Qeydiyyatdan Keç {ms('arrow_forward', 20)}</div></div>'''


def s_otp():
    return f'''<div class="topband">{sb()}{ab('Hesab Təsdiqi', right='<span class="tb">2 / 3</span>')}{steps(1)}</div>
<div class="body">
<div class="card pad14"><div class="row-sb"><span class="muted sm">Təsdiq statusu</span><b class="sm">1 / 2 tamamlandı</b></div><div class="bar mt10"><i style="width:50%"></i></div></div>
<div class="card mt12">
 <div class="vh"><div class="ico">{ms('sms', 20, 'fill')}</div><div class="t"><b>Mobil Nömrə (SMS OTP)</b><small>+994 (50) ***-**-67</small></div><span class="badge warn">{ms('schedule', 13)}Gözlənilir</span></div>
 <p class="p sm mt12">Nömrənizə göndərilən 6 rəqəmli kodu daxil edin</p>
 <div class="otp"><div class="f">4</div><div class="f">8</div><div class="f">2</div><div class="cur"><i></i></div><div></div><div></div></div>
 <div class="row-sb"><span class="muted sm">{ms('timer', 16)} Kod <b class="tx">04:32</b> ərzində etibarlıdır</span><span class="lnk dis">Yenidən göndər</span></div>
 <div class="btn pri mt14">SMS Kodunu Təsdiqlə</div>
</div>
<div class="card mt12">
 <div class="vh"><div class="ico okb">{ms('mark_email_read', 20, 'fill')}</div><div class="t"><b>E-poçt Ünvanı</b><small>eli@sirket.az</small></div><span class="badge ok">{ms('check', 13)}Təsdiqləndi</span></div>
 <div class="frow mt12"><div class="btn sec sm f1">Yenidən Göndər</div><div class="btn sec sm f1">Statusu Yoxla</div></div>
</div>
<div class="info mt12">{ms('info', 18)}<span>Hər iki təsdiqdən sonra profiliniz əməkdaşlarımız tərəfindən yoxlanılır (adətən 1 iş saatı).</span></div>
</div>'''


def s_home():
    return f'''<div class="topband">{sb()}
<div class="hm-h"><div class="av">ƏM</div><div class="t"><small>Xoş gəlmisiniz,</small><b>Əli Məmmədov</b></div><div class="ibtn">{ms('notifications', 22)}<i class="dot"></i></div></div>
<div class="search solid">{ms('search', 22)}<span>Tender adı, təşkilat, VÖEN və ya №...</span>{ms('tune', 22, 'ml pri')}</div>
<div class="stats"><div class="stat"><b class="pri">1358</b><small>Aktiv tender</small></div><div class="stat"><b class="ok">+12</b><small>Bugün yeni</small></div><div class="stat"><b class="warn">5</b><small>Təcili</small></div></div>
</div>
<div class="body">
<div class="plan"><div class="ico">{ms('workspace_premium', 22, 'fill')}</div><div class="t"><div class="row-sb"><b>Peşəkar (Pro) paket</b><span class="muted xs">18 gün qalıb</span></div><div class="bar mt8"><i style="width:40%"></i></div></div>{ms('chevron_right', 22, 'mut')}</div>
<div class="sec-h"><b>Kateqoriyalarım</b><a>Redaktə et</a></div>
<div class="chips">{chip('Tikinti və Təmir', 110, True, 'construction')}{chip('İT və Proqram Təminatı', 56, False, 'computer')}{chip('Tibb', 19, False, 'medical_services')}</div>
<div class="sec-h"><b>Sizə Uyğun Son Tenderlər</b><a>Hamısı</a></div>
{tc(T[0], True)}{tc(T[1])}
</div>{nav(0)}'''


def list_top():
    chips = (chip('Hamısı', on=True) + chip('<span class="cd ok"></span>Aktiv') + chip('<span class="cd warn"></span>Son 3 gün')
             + chip('Bugün') + chip('Son 7 gün') + chip('Büdcəli'))
    sub = '<span class="ldot sm"></span>etender.gov.az ilə sinxron · 2 dəq əvvəl'
    return f'''<div class="topband">{sb()}{ab('Canlı Tenderlər', back=False, sub=sub, right=ibx('swap_vert'))}
<div class="srow"><div class="search solid f1">{ms('search', 22)}<span>Tender axtar...</span></div><div class="fbtn">{ms('tune', 22)}<span class="bdg">3</span></div></div>
<div class="chips px">{chips}</div>
</div>'''


def s_list():
    return f'''{list_top()}
<div class="body"><div class="res"><span>Tapıldı: <b>1358</b> tender</span><span class="sort">Ən yenilər{ms('expand_more', 18)}</span></div>
{tc(T[0], True)}{tc(T[3])}{tc(T[2])}{tc(T[4])}</div>{nav(1)}'''


def s_filter():
    cat = (fchip('Tikinti və Təmir', True, 110) + fchip('İT və Proqram Təminatı', True, 56) + fchip('Tibb və Əczaçılıq', False, 19)
           + fchip('Nəqliyyat', False, 47) + fchip('Qida və Kənd Təsərrüfatı', False, 40) + fchip('Energetika', False, 14) + fchip('+4 kateqoriya'))
    dt = (fchip('Hamısı') + fchip('Bugün', True) + fchip('Son 3 gün') + fchip('Son 7 gün') + fchip('Son 30 gün')
          + fchip('Tarix aralığı', icon='calendar_month'))
    st = fchip('Hamısı') + fchip('Yalnız aktivlər', True) + fchip('Təcili (3 günə bitir)') + fchip('7 gün ərzində bitir')
    tp = (fchip('Açıq tender', True) + fchip('Kotirovka sorğusu') + fchip('Təkliflər sorğusu') + fchip('Qapalı tender')
          + fchip('Bir mənbədən'))
    return f'''{list_top()}<div class="body"><div class="res"><span>Tapıldı: <b>1358</b> tender</span></div>{tc(T[0], True)}{tc(T[3])}</div>{nav(1)}
<div class="dim"></div><div class="sheet"><div class="handle"></div>
<div class="sh-h"><b>Filtrlər</b><span class="lnk">Təmizlə</span></div>
<div class="fs"><div class="fs-l">Kateqoriya<span class="val">2 seçildi</span></div><div class="wrap">{cat}</div></div>
<div class="fs"><div class="fs-l">Dərc vaxtı</div><div class="wrap">{dt}</div></div>
<div class="fs"><div class="fs-l">Status</div><div class="wrap">{st}</div></div>
<div class="fs"><div class="fs-l">Ehtimal olunan büdcə<span class="val">10,000 – 250,000 ₼</span></div>
<div class="range"><i class="tr"></i><i class="fl"></i><i class="kn" style="left:14%"></i><i class="kn" style="left:62%"></i></div><div class="rl"><span>0 ₼</span><span>500,000+ ₼</span></div></div>
<div class="fs"><div class="fs-l">Satınalma növü</div><div class="wrap">{tp}</div></div>
<div class="bbar"><div class="btn sec f1">Sıfırla</div><div class="btn pri f2">214 tenderi göstər</div></div></div>'''


def s_detail():
    right = ibx('bookmark', 'pri', fill=True) + ibx('ios_share')
    return f'''<div class="topband">{sb()}{ab('Tender #363101', right=right)}</div>
<div class="body">
<div class="tags"><span class="pill">{ms('construction', 14)}Tikinti və Təmir</span><span class="pill gray">Açıq tender</span><span class="badge ok"><span class="ldot sm"></span>Aktiv</span></div>
<div class="dt-title">Müəssisənin inzibati binasında əsaslı təmir və bərpa işlərinin satın alınması</div>
<div class="org"><div class="lg">DSA</div><div class="t"><b>Dövlət Satınalmaları Agentliyi</b><small>Satınalan təşkilat · Bakı şəhəri</small></div>{ms('chevron_right', 22, 'mut')}</div>
<div class="cdn"><div class="row-sb"><span class="cdn-l">{ms('hourglass_top', 16, 'fill')}Son müraciətə qalıb</span><span class="cdn-d">28.12.2026 · 17:00</span></div>
<div class="cdn-n"><b>18</b><span>gün</span><b>07</b><span>saat</span><b>42</b><span>dəq</span></div>
<div class="bar"><i style="width:22%"></i></div></div>
<div class="grid2">
<div class="kv"><small>Ehtimal olunan büdcə</small><b class="okc">124,500 ₼</b></div>
<div class="kv"><small>Satınalma növü</small><b>Açıq tender</b></div>
<div class="kv"><small>Dərc tarixi</small><b>08.12.2026 · 09:30</b></div>
<div class="kv"><small>Təkliflərin açılışı</small><b>29.12.2026 · 11:00</b></div>
</div>
<div class="sec-h"><b>Tender sənədləri</b><a>2 fayl</a></div>
<div class="list">
<div class="row"><div class="ico red">{ms('picture_as_pdf', 20, 'fill')}</div><div class="t"><b>Tender_elani_363101.pdf</b><small>1.2 MB · PDF</small></div>{ms('download', 22, 'pri')}</div>
<div class="row"><div class="ico">{ms('description', 20, 'fill')}</div><div class="t"><b>Texniki_tapsiriq.docx</b><small>840 KB · DOCX</small></div>{ms('download', 22, 'pri')}</div>
</div>
</div>
<div class="bbar"><div class="btn sec sq">{ms('notifications_active', 22)}</div><div class="btn pri f1">Rəsmi portalda aç {ms('open_in_new', 19)}</div></div>'''


def notif(kind, kicker, title, meta, tm, unread=False, tags=()):
    icons = {'tender': ('description', ''), 'warn': ('priority_high', 'warnb'), 'sys': ('workspace_premium', 'okb'),
             'ok': ('verified_user', 'okb')}
    ic, cls = icons[kind]
    tg = ''.join(f'<span class="tag">{ms(i, 12, "fill")}{t}</span>' for i, t in tags)
    tgs = f'<div class="tags sm">{tg}</div>' if tg else ''
    kc = ' warn' if kind == 'warn' else (' ok' if kind in ('sys', 'ok') else '')
    return f'''<div class="nt{" un" if unread else ""}"><div class="ico {cls}">{ms(ic, 20, 'fill')}</div>
<div class="t"><div class="row-sb"><span class="k{kc}">{kicker}</span><span class="tm">{tm}</span></div><b>{title}</b><small>{meta}</small>{tgs}</div>{'<i class="ud"></i>' if unread else ''}</div>'''


def s_notif():
    right = '<span class="tb">' + ms('done_all', 18) + ' Oxundu</span>'
    return f'''<div class="topband">{sb()}{ab('Bildirişlər', back=False, right=right)}
<div class="px pb14"><div class="seg"><div class="on">Hamısı <span class="sc">12</span></div><div>Tenderlər</div><div>Sistem</div></div></div></div>
<div class="body">
<div class="glabel">BU GÜN</div>
<div class="list">
{notif('tender', 'YENİ TENDER ELANI!', 'Sumqayıt şəhərində əsaslı təmir işləri', 'Tikinti və Təmir · İcra Hakimiyyəti', '5 dəq', True, (('mail', 'E-poçt'), ('chat', 'WhatsApp')))}
{notif('tender', 'YENİ TENDER ELANI!', 'Elektron sənəd dövriyyəsi sisteminin hazırlanması', 'İT və Proqram Təminatı · Rəqəmsal İnkişaf Mərkəzi', '32 dəq', True, (('mail', 'E-poçt'),))}
{notif('warn', 'TƏCİLİ', '2 izlədiyiniz tenderin müddəti sabah bitir', 'Son müraciət: 11.12.2026 · 17:00', '1 saat', True)}
</div>
<div class="glabel mt16">DÜNƏN</div>
<div class="list">
{notif('tender', 'YENİ TENDER ELANI!', 'Tibbi sərf materiallarının satın alınması', 'Tibb və Əczaçılıq · Mərkəzi Klinika', '16:40')}
{notif('sys', 'ABUNƏLİK', 'Peşəkar (Pro) paketiniz aktivləşdirildi', 'Növbəti ödəniş: 28.12.2026', '10:05')}
{notif('ok', 'PROFİL', 'Profiliniz əməkdaşlarımız tərəfindən təsdiqləndi', 'İndi kateqoriya seçə bilərsiniz', '09:12')}
</div>
</div>{nav(2)}'''


def s_cats():
    rows = ''
    for i, (n, c, ic) in enumerate(CATS):
        on = i in (0, 1)
        chk = ms('check', 16) if on else ''
        rows += (f'<div class="row"><div class="ico{"" if on else " mute"}">{ms(ic, 20)}</div><div class="t"><b>{n}</b>'
                 f'<small>{c} aktiv tender</small></div><span class="cb{" on" if on else ""}">{chk}</span></div>')
    return f'''<div class="topband">{sb()}{ab('İzlənən Kateqoriyalar')}</div>
<div class="body">
<div class="plan"><div class="ico">{ms('workspace_premium', 22, 'fill')}</div><div class="t"><div class="row-sb"><b>Peşəkar (Pro) paket</b><b class="pri">2 / 3</b></div><small class="muted">3 kateqoriyaya qədər seçə bilərsiniz</small><div class="bar mt8"><i style="width:66%"></i></div></div></div>
<div class="sec-h"><b>Kateqoriyalar</b><a>Limitsiz seçim →</a></div>
<div class="list">{rows}</div>
</div>
<div class="bbar"><div class="btn pri">{ms('check', 20)}Yadda saxla · 2 kateqoriya</div></div>'''


def feat(t, strong=False, icon='check'):
    return f'<div class="feat">{ms(icon, 18)}<span>{"<b>" + t + "</b>" if strong else t}</span></div>'


def s_pricing():
    pro_feats = (feat('Hər 15 dəqiqədən bir sürətli yoxlama', True) + feat('Limitsiz E-poçt bildirişləri')
                 + feat('3 kateqoriya seçimi', True) + feat('Excel / CSV ixrac imkanı') + feat('Tarixi tender arxivi (3000+ müsabiqə)'))
    return f'''<div class="topband">{sb()}{ab('Abunəlik Paketləri')}</div>
<div class="body">
<div class="c"><span class="eyebrow">Şəffaf qiymətlər</span></div>
<div class="h2 c mt10">Aylıq və İllik Abunəlik Paketləri</div>
<div class="seg mt14"><div class="on">Aylıq Ödəniş</div><div>İllik Ödəniş <span class="badge ok">Endirimli</span></div></div>
<div class="pc cmp mt16"><span class="rd"></span><div class="t"><b>Başlanğıc (Starter)</b><small>Fərdi sahibkarlar və kiçik şirkətlər</small></div><div class="pr"><b>99 ₼</b><small>/ ay</small></div></div>
<div class="pc hl"><span class="ribbon">ƏN ÇOX SEÇİLƏN</span>
<div class="pc-h"><span class="rd on"></span><div class="t"><b>Peşəkar (Pro)</b><small>Orta biznes və aktiv tender iştirakçıları</small></div></div>
<div class="price">149 ₼<small> / ay</small></div>
{pro_feats}
<div class="btn pri mt14">1 Aylıq Abunə Ol</div></div>
<div class="pc cmp"><span class="rd"></span><div class="t"><b>Korporativ (Enterprise)</b><small>{ms('chat', 13, 'fill okc')} WhatsApp + E-poçt · limitsiz</small></div><div class="pr"><b>299 ₼</b><small>/ ay</small></div></div>
</div>'''


def s_pay():
    return f'''<div class="topband">{sb()}{ab('Ödəniş', right='<span class="tb">3 / 3</span>')}{steps(2)}</div>
<div class="body">
<div class="card pad14"><div class="vh"><div class="ico">{ms('workspace_premium', 22, 'fill')}</div><div class="t"><b>Peşəkar (Pro) · Aylıq</b><small>10.12.2026 – 09.01.2027</small></div><span class="lnk">Dəyiş</span></div>
<div class="kvr mt12"><span>Kateqoriyalar</span><b>Tikinti və Təmir, İT</b></div><div class="kvr"><span>Bildiriş kanalı</span><b>E-poçt · limitsiz</b></div></div>
<div class="sec-h"><b>Ödəniş üsulu</b></div>
<div class="pm on"><div class="pm-h"><span class="rd on"></span><div class="t"><b>Bank kartı</b><small>Visa · Mastercard · 3D Secure</small></div><span class="brand">VISA</span><span class="brand mc"><i></i><i></i></span></div>
<div class="pm-f"><div class="input sm">{ms('credit_card', 20)}<span class="mono">••••  ••••  ••••  2481</span></div><div class="frow"><div class="input sm f1"><span class="mono">08 / 28</span></div><div class="input sm f1"><span class="mono">•••</span><span class="muted ml">CVV</span></div></div></div></div>
<div class="pm"><div class="pm-h"><span class="rd"></span><div class="t"><b>Hesab-faktura (VÖEN ilə)</b><small>Şirkət hesabından bank köçürməsi</small></div>{ms('receipt_long', 22, 'mut')}</div></div>
<div class="tot"><div class="kvr"><span>Paket qiyməti</span><b>149.00 ₼</b></div><div class="kvr"><span>ƏDV</span><b>daxildir</b></div><div class="kvr big"><span>Cəmi ödəniləcək</span><b>149.00 ₼</b></div></div>
</div>
<div class="bbar col"><div class="btn pri">{ms('lock', 19, 'fill')}149.00 ₼ Ödə</div><div class="secure sm">Ödəniş bank tərəfindən 3D Secure ilə qorunur</div></div>'''


def s_profile():
    menu = [('category', 'İzlənən kateqoriyalar', '2 / 3'), ('notifications_active', 'Bildiriş kanalları', 'E-poçt'),
            ('receipt_long', 'Ödəniş tarixçəsi', ''), ('apartment', 'Şirkət məlumatları', ''),
            ('language', 'Dil', 'Azərbaycan'), ('help', 'Sual-Cavab', ''), ('logout', 'Çıxış', '')]
    rows = ''
    for ic, l, v in menu:
        red = ' red' if ic == 'logout' else ''
        vv = f'<span class="v">{v}</span>' if v else ''
        rows += f'<div class="row{red}"><div class="ico{red}">{ms(ic, 20)}</div><div class="t"><b>{l}</b></div>{vv}{ms("chevron_right", 20, "mut")}</div>'
    return f'''<div class="topband">{sb()}{ab('Şəxsi Kabinet', back=False, right=ibx('settings'))}
<div class="pf"><div class="av lg">ƏM</div><div class="t"><b>Əli Məmmədov {ms('verified', 18, 'fill vf')}</b><small>“Bakı İnşaat Qrupu” MMC</small><small class="mono">VÖEN 1402715001</small></div></div></div>
<div class="body">
<div class="subc"><div class="row-sb"><span class="sc-k">{ms('workspace_premium', 16, 'fill')}CARİ PAKET</span><span class="badge gl">Aktiv</span></div>
<div class="sc-n">Peşəkar (Pro)</div><div class="sc-p">149 ₼ / ay · Növbəti ödəniş 28.12.2026</div>
<div class="bar gl mt12"><i style="width:40%"></i></div><div class="row-sb sc-f"><span>12 gün istifadə edilib</span><span>18 gün qalıb</span></div>
<div class="btn wh sm mt12">Paketi yüksəlt {ms('north_east', 18)}</div></div>
<div class="s3"><div><b>47</b><small>Bildiriş</small></div><div><b>8</b><small>Seçilmiş</small></div><div><b>2</b><small>Kateqoriya</small></div></div>
<div class="list">{rows}</div>
</div>{nav(4)}'''


def acc(q, a=None):
    if a:
        return f'<div class="acc open"><div class="acc-h">{q}{ms("remove", 22)}</div><p>{a}</p></div>'
    return f'<div class="acc"><div class="acc-h">{q}{ms("add", 22)}</div></div>'


def s_faq():
    a1 = ('Bütün paketlərdə yeni elan edilmiş tenderlər anında qeydiyyat zamanı göstərdiyiniz <b>E-poçt</b> ünvanınıza '
          'detallı şəkildə göndərilir. Korporativ paketdə isə əlavə olaraq <b>WhatsApp</b> üzərindən də bildiriş təqdim olunur.')
    return f'''<div class="topband">{sb()}{ab('Sual-Cavab')}
<div class="search solid">{ms('search', 22)}<span>Sualınızı axtarın...</span></div></div>
<div class="body">
<div class="chips mb12">{chip('Hamısı', on=True)}{chip('Bildirişlər')}{chip('Ödəniş')}{chip('Hesab')}{chip('Məlumat')}</div>
<div class="h3">Tez-tez Verilən Suallar</div>
{acc('Bildirişlər hansı kanalla çatdırılır?', a1)}
{acc('Yalnız mənim sahəm üzrə tenderləri ala bilərəmmi?')}
{acc('Qeydiyyatdan sonra hesab necə aktivləşir?')}
{acc('Məlumatlar haradan götürülür?')}
{acc('Abunəliyi necə ləğv edə bilərəm?')}
<div class="help"><div class="ico">{ms('support_agent', 22, 'fill')}</div><div class="t"><b>Cavab tapmadınız?</b><small>Komandamız 15 dəqiqə ərzində cavab verir</small></div></div>
<div class="frow mt10"><div class="btn sec sm f1">{ms('chat', 18, 'fill okc')}WhatsApp</div><div class="btn sec sm f1">{ms('mail', 18, 'pri')}E-poçt yaz</div></div>
</div>'''


SCREENS = [
    ('01', 'Splash', s_splash, 'splash'),
    ('02', 'Onboarding', s_onb, 'onb'),
    ('03', 'Giriş', s_login, ''),
    ('04', 'Qeydiyyat', s_reg, ''),
    ('05', 'Təsdiq (SMS + E-poçt)', s_otp, ''),
    ('06', 'Ana səhifə', s_home, ''),
    ('07', 'Canlı Tenderlər', s_list, ''),
    ('08', 'Filtrlər', s_filter, ''),
    ('09', 'Tender detalı', s_detail, ''),
    ('10', 'Bildirişlər', s_notif, ''),
    ('11', 'İzlənən Kateqoriyalar', s_cats, ''),
    ('12', 'Tariflər', s_pricing, ''),
    ('13', 'Ödəniş', s_pay, ''),
    ('14', 'Şəxsi Kabinet', s_profile, ''),
    ('15', 'Sual-Cavab', s_faq, ''),
]

VARIANTS = {
    'a': ('Variant A · Klassik', 'Saytın öz üslubu: ağ fon, mavi aksent, nazik haşiyələr',
          [('#2563EB', 'Əsas'), ('#0F172A', 'Mətn'), ('#F8FAFC', 'Fon'), ('#059669', 'Büdcə'), ('#B45309', 'Təcili')]),
    'b': ('Variant B · Qradiyent', 'Mavi qradiyent başlıqlar, yumşaq kölgələr, üzən menyu',
          [('linear-gradient(135deg,#172f7a,#3b82f6)', 'Qradiyent'), ('#0B1736', 'Mətn'), ('#F3F6FC', 'Fon'),
           ('#059669', 'Büdcə'), ('#F59E0B', 'Aksent')]),
    'c': ('Variant C · Tünd rejim', 'Gecə rejimi: tünd göy fon, parlaq mavi və yaşıl aksentlər',
          [('#3B82F6', 'Əsas'), ('#EEF2F9', 'Mətn'), ('#0A0F1E', 'Fon'), ('#34D399', 'Büdcə'), ('#FBBF24', 'Təcili')]),
}


def page(v, flat):
    title, sub, sw = VARIANTS[v]
    out = ''
    for i, (num, name, fn, cls) in enumerate(SCREENS):
        x, y = pos(i)
        out += f'<div class="cap" style="left:{x}px;top:{y - 38}px"><span>{num}</span>{name}</div>'
        out += f'<div class="screen {cls}" style="left:{x}px;top:{y}px">{fn()}<div class="homeind"></div></div>'
    swh = ''.join(f'<div class="swc"><i style="background:{c}"></i>{n}</div>' for c, n in sw)
    head = f'''<div class="bh"><div class="bh-l"><div class="logo">{ms('handshake', 34, 'fill')}</div><div>
<div class="bh-t">Tender.az — Mobil Tətbiq UI · {title}</div><div class="bh-s">{sub} · 15 ekran · 390×844 · Plus Jakarta Sans</div></div></div>
<div class="sw-row">{swh}</div></div>'''
    css = open(os.path.join(BUILD, 'style.css'), encoding='utf-8').read()
    css = css.replace('__BW__', str(BW)).replace('__BH__', str(BH))
    return f'''<!DOCTYPE html><html lang="az"><head><meta charset="utf-8">
<link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=block" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Rounded:opsz,wght,FILL,GRAD@24,400,0..1,0&display=block" rel="stylesheet">
<style>{css}</style></head>
<body class="v-{v} {"flat" if flat else "board"}">{head}{out}</body></html>'''


if __name__ == '__main__':
    for v in VARIANTS:
        for flat in (False, True):
            fn = os.path.join(BUILD, f'variant-{v}{"-flat" if flat else ""}.html')
            with open(fn, 'w', encoding='utf-8') as f:
                f.write(page(v, flat))
    print(BW, BH)
