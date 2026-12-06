"""Drives Drishti on the phone and captures the 8 store screens per language.

usage: python drive.py OUTDIR lang [lang ...]
"""
import json
import os
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET

ADB = os.path.join(os.environ['LOCALAPPDATA'], 'Android', 'Sdk', 'platform-tools', 'adb.exe')
DEV = '13697842470000M'
APP = r'C:\dharmik\open proj\astrology\android app'
OUT = sys.argv[1]
LANGS = sys.argv[2:]

NATIVE = dict([('en', 'English'), ('hi', 'हिन्दी'), ('mr', 'मराठी'), ('bn', 'বাংলা'), ('ta', 'தமிழ்'),
               ('te', 'తెలుగు'), ('kn', 'ಕನ್ನಡ'), ('ml', 'മലയാളം')])
THEME_Y = {'cosmic': 1447, 'traditional': 1656, 'minimal': 1865, 'black': 2074}


def adb(*args, capture=False):
    r = subprocess.run([ADB, '-s', DEV, *args], capture_output=True)
    return r.stdout if capture else None


def sh(cmd):
    adb('shell', cmd)


def tap(x, y, wait=1.5):
    sh(f'input tap {int(x)} {int(y)}')
    time.sleep(wait)


def swipe(y1, y2, ms=900, wait=1.5):
    sh(f'input swipe 540 {int(y1)} 540 {int(y2)} {ms}')
    time.sleep(wait)


def back(wait=1.5):
    sh('input keyevent 4')
    time.sleep(wait)


def nodes():
    for _ in range(3):
        sh('uiautomator dump /sdcard/ui.xml')
        raw = adb('shell', 'cat /sdcard/ui.xml', capture=True)
        try:
            root = ET.fromstring(raw.decode('utf-8', 'replace'))
            break
        except ET.ParseError:
            time.sleep(1)
    else:
        return []
    out = []
    for n in root.iter('node'):
        label = (n.get('content-desc') or '') + '\n' + (n.get('text') or '')
        b = [int(v) for v in re.findall(r'\d+', n.get('bounds'))]
        out.append({'label': label.strip(), 'b': b, 'checkable': n.get('checkable') == 'true'})
    return out


def find(pattern, tries=4):
    rx = re.compile(pattern)
    for _ in range(tries):
        for n in nodes():
            if rx.search(n['label']):
                return n
        time.sleep(1)
    raise RuntimeError(f'not found: {pattern}')


def center(n):
    x1, y1, x2, y2 = n['b']
    return (x1 + x2) / 2, (y1 + y2) / 2


def shot(name):
    png = adb('exec-out', 'screencap -p', capture=True)
    with open(os.path.join(OUT, name + '.png'), 'wb') as f:
        f.write(png)
    print('  shot', name, flush=True)


def tab(i):
    tap(108 + 216 * i, 2190, 2)


def settings():
    tab(0)
    tap(1014, 165, 2)


def set_language(lang):
    settings()
    tap(540, 462, 2)
    tap(*center(find(re.escape(NATIVE[lang]) + '$')), 2.5)
    back()


def set_theme(name):
    settings()
    tap(540, 660, 2)
    if name == 'lotus':
        swipe(2000, 1500, 400)
        tap(300, 1806, 2)
    else:
        tap(300, THEME_Y[name], 2)
    back()


def open_more(title):
    tab(4)
    for _ in range(3):
        swipe(500, 1900, 300, 0.7)
    rx = re.escape(title)
    for _ in range(6):
        hit = [n for n in nodes() if re.search(rx, n['label']) and n['b'][3] < 2100]
        if hit:
            tap(*center(hit[0]), 3)
            return
        swipe(1700, 900, 600, 1.5)
    raise RuntimeError(f'not in More: {title}')


def today(lang, s):
    tab(0)
    tap(201, 668, 2)
    rows = [n for n in nodes() if n['b'][0] == 88 and n['b'][2] == 992 and 130 <= n['b'][3] - n['b'][1] <= 180
            and ', ' in n['label']]
    n = rows[0]
    tap(*center(n), 2)
    try:
        find(re.escape(s['possTitle']), tries=1)
    except RuntimeError:
        tap(*center(n), 2)
    top = n['b'][1]
    swipe(1700, 1700 - (top - 290), 1500, 2)
    shot(f'{lang}-today')


def ask(lang, s):
    open_more(s['aiAskTitle'])
    try:
        chip = find(re.escape(s['aiSuggestCareer']), tries=2)
    except RuntimeError:
        # An earlier question is remembered: clear this profile's AI memory.
        tap(1014, 165, 2)
        tap(*center([n for n in nodes() if n['label']][1]), 2.5)
        tap(*center(find(re.escape(s['aiClearHistory']))), 2)
        tap(*center([n for n in nodes() if n['label']][-1]), 2)
        back(2)
        back(2)
        open_more(s['aiAskTitle'])
        chip = find(re.escape(s['aiSuggestCareer']))
    tap(*center(chip), 1)
    tap(980, 2195, 6)
    shot(f'{lang}-ask')
    back()


def kundli(lang, s):
    tab(1)
    tap(*center(find(r'(^|\n)Asha(\n|$)')), 3)
    shot(f'{lang}-kundli')
    tabs = sorted((n for n in nodes() if n['b'][1] == 242 and n['b'][3] == 374 and n['label']), key=lambda n: n['b'][0])
    tap(*center(tabs[2]), 3)
    n = find(re.escape(s['possWhatThisMeans']))
    swipe(1700, 1700 - (n['b'][1] - 770), 1500, 2)
    shot(f'{lang}-dasha')
    back()


def panchang(lang, s):
    tab(2)
    time.sleep(2)
    shot(f'{lang}-panchang')


def match(lang, s):
    tab(3)
    time.sleep(2)
    poru = re.escape(s['poruScore']).replace(re.escape('{score}'), r'\S+')
    score_rx = r'\d+ / 36|' + poru
    try:
        find(score_rx, tries=1)
    except RuntimeError:
        groom = find(r'^Rohan ·|Groom|' + re.escape(s.get('groom', 'Groom')))
        tap(*center(groom), 2)
        tap(*center(find(r'^Rohan ·')), 2)
        ns = [n for n in nodes() if 'Asha ·' in n['label'] or s.get('bride', 'Bride') in n['label']]
        tap(*center(ns[-1]), 2)
        tap(*center([n for n in nodes() if n['label'].startswith('Asha ·')][-1]), 2)
        tap(*center(find(re.escape(s['rewardShowResult']))), 3)
    score = find(score_rx)
    shot(f'{lang}-match')
    if '/ 36' in score['label']:
        with open(os.path.join(OUT, f'{lang}-match.crop'), 'w') as f:
            f.write(str(score['b'][3] + 190))


def palm(lang, s):
    open_more(s['palmTitle'])
    nxt = '^' + re.escape(s['palmNext']) + '$'
    try:
        btn = find(nxt, tries=1)
    except RuntimeError:
        swipe(1800, 600, 400)
        btn = find(nxt)
    tap(*center(btn), 2)
    radios = [n for n in nodes() if n['checkable']]
    if len(radios) >= 2:
        tap(*center(radios[1]), 1.5)
    shot(f'{lang}-palm')
    back()
    back()


def calendar(lang, s):
    open_more(s['calTitle'])
    shot(f'{lang}-calendar')
    back()


for lang in LANGS:
    s = json.load(open(os.path.join(APP, 'lib', 'l10n', f'app_{lang}.arb'), encoding='utf-8'))
    print(lang, flush=True)
    set_language(lang)
    set_theme('cosmic')
    today(lang, s)
    ask(lang, s)
    set_theme('traditional')
    kundli(lang, s)
    set_theme('minimal')
    panchang(lang, s)
    set_theme('lotus')
    match(lang, s)
    set_theme('black')
    palm(lang, s)
    calendar(lang, s)
