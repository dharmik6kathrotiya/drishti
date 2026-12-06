import sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter

SP = sys.argv[1]
OUT = sys.argv[2]
W, H = 1080, 1920
BOLD = 'C:/Windows/Fonts/NotoSans-Bold.ttf'
REG = 'C:/Windows/Fonts/NotoSans-Regular.ttf'

# (raw, out name, title, subtitle, bg top, bg bottom, title colour, sub colour, crop bottom)
SHOTS = [
    ('r1b', '1-today', 'Your day, read from\nyour own chart', 'Daily horoscope with advice for your job,\nbusiness, studies and family life',
     '#0B0E22', '#232A5C', '#F0C674', '#D9DCF0', None),
    ('r2', '2-kundli', 'Your Kundli\nin seconds', 'North and South Indian charts with\nplanets, yogas and doshas',
     '#FFF3E0', '#F6D2A8', '#B3470A', '#5A3A22', None),
    ('r3', '3-dasha', 'What your Dasha\nmeans for you', 'Your running period explained simply,\nwith what to be careful about',
     '#FFF3E0', '#F3C9A0', '#B3470A', '#5A3A22', None),
    ('r4', '4-panchang', 'Daily Panchang\nfor your city', 'Tithi, nakshatra, yoga, karana,\nsunrise and good times',
     '#F7F7F4', '#DCE1E6', '#1F2937', '#4B5563', None),
    ('r5', '5-match', 'Kundli matching,\nexplained honestly', 'Ashtakoot Guna Milan with clear advice\nand what you can do',
     '#FFF1F4', '#F6C6D5', '#A3285E', '#5B2440', 1330),
    ('r6', '6-palm', 'Palm reading\nguide', 'Step by step, with on-phone line detection.\nYour photo never leaves your phone',
     '#000000', '#221A3D', '#C9B8FF', '#D8D2EE', None),
    ('r7', '7-calendar', 'Hindu calendar', 'Every tithi, festival, Ekadashi\nand vrat of the month',
     '#000000', '#14213A', '#9FE3D3', '#D5E4EE', None),
    ('r8', '8-ask', 'Ask about\nyour chart', 'Career, studies, relationships -\nanswered offline, on your phone',
     '#0B0E22', '#2A2360', '#F0C674', '#D9DCF0', None),
]


def hexrgb(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def gradient(top, bottom):
    a, b = hexrgb(top), hexrgb(bottom)
    g = Image.new('RGB', (1, H))
    for y in range(H):
        t = y / (H - 1)
        g.putpixel((0, y), tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3)))
    return g.resize((W, H))


def centered(draw, y, text, font, fill, spacing):
    for line in text.split('\n'):
        w = draw.textlength(line, font=font)
        draw.text(((W - w) / 2, y), line, font=font, fill=fill)
        y += font.size + spacing
    return y


for raw, name, title, sub, top, bottom, tcol, scol, cut in SHOTS:
    img = gradient(top, bottom)
    d = ImageDraw.Draw(img)
    y = centered(d, 110, title, ImageFont.truetype(BOLD, 84), tcol, 14)
    y = centered(d, y + 24, sub, ImageFont.truetype(REG, 38), scol, 12)

    shot = Image.open(f'{SP}/{raw}.png').convert('RGB')
    # Drop the status bar and the gesture bar.
    shot = shot.crop((0, 110, shot.width, cut or 2330))
    pw = 820
    ph = int(shot.height * pw / shot.width)
    shot = shot.resize((pw, ph), Image.LANCZOS)

    # Phone body: dark rounded frame around the screen.
    bezel = 18
    fw, fh = pw + bezel * 2, ph + bezel * 2
    px = (W - fw) // 2
    py = y + 60 if not cut else y + 60 + (H - (y + 60) - fh) // 2 - 40
    shadow = Image.new('L', (W, H), 0)
    ImageDraw.Draw(shadow).rounded_rectangle((px, py + 20, px + fw, py + fh + 20), 70, fill=150)
    shadow = shadow.filter(ImageFilter.GaussianBlur(30))
    img.paste(Image.new('RGB', (W, H), (0, 0, 0)), (0, 0), shadow)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle((px, py, px + fw, py + fh), 70, fill=(22, 22, 26))
    mask = Image.new('L', (pw, ph), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, pw - 1, ph - 1), 54, fill=255)
    img.paste(shot, (px + bezel, py + bezel), mask)
    img.save(f'{OUT}/{name}.png', optimize=True)
    print(name, img.size)
