"""Draws the Shubhakaryam app icon (a lit diya on kumkum red) and writes every
size Android, iOS, web and the stores need. Run: python3 tool/make_icons.py"""
import json, os
from PIL import Image, ImageDraw, ImageFilter

KUMKUM = (179, 18, 46); MAROON = (109, 15, 31); SAFFRON = (255, 159, 28)
SAFFRON_LIGHT = (255, 241, 220); SAFFRON_DARK = (180, 95, 6); CREAM = (255, 250, 243)
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
S = 2048  # draw big, then scale down


def diya(size, bg=True, scale=1.0):
    img = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if bg:
        # radial-ish background: maroon edges, kumkum centre
        for i in range(60):
            t = i / 59
            c = tuple(int(MAROON[k] + (KUMKUM[k] - MAROON[k]) * t) for k in range(3))
            r = int(S * 0.75 * (1 - t * 0.55))
            d.ellipse([S // 2 - r, S // 2 - r + 120, S // 2 + r, S // 2 + r + 120], fill=c)
        img = img.filter(ImageFilter.GaussianBlur(40))
        base = Image.new('RGBA', (S, S), MAROON + (255,))
        base.alpha_composite(img)
        img = base
        d = ImageDraw.Draw(img)
    def P(x, y):  # scale about centre
        return (S / 2 + (x - S / 2) * scale, S / 2 + (y - S / 2) * scale)
    def box(x0, y0, x1, y1):
        a, b = P(x0, y0); c, e = P(x1, y1); return [a, b, c, e]
    # glow
    glow = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse(box(640, 260, 1408, 1100), fill=SAFFRON + (150,))
    glow = glow.filter(ImageFilter.GaussianBlur(120 * scale))
    img.alpha_composite(glow)
    d = ImageDraw.Draw(img)
    # flame (teardrop): outer saffron, inner light
    def flame(cx, top, bottom, w, col):
        pts = []
        import math
        for i in range(101):
            t = i / 100
            y = top + (bottom - top) * t
            half = w * math.sin(math.pi * t ** 0.85) * (t ** 0.35 if t < 1 else 1)
            pts.append(P(cx + half, y))
        for i in range(100, -1, -1):
            t = i / 100
            y = top + (bottom - top) * t
            half = w * math.sin(math.pi * t ** 0.85) * (t ** 0.35 if t < 1 else 1)
            pts.append(P(cx - half, y))
        d.polygon(pts, fill=col)
    flame(1024, 330, 1060, 250, SAFFRON)
    flame(1024, 560, 1050, 140, SAFFRON_LIGHT)
    # wick
    d.rounded_rectangle(box(1010, 1000, 1038, 1110), radius=10 * scale, fill=MAROON)
    # lamp bowl: half ellipse with spout
    d.chord(box(470, 820, 1578, 1560), 0, 180, fill=SAFFRON_DARK)
    d.polygon([P(1500, 1190), P(1700, 1110), P(1560, 1260)], fill=SAFFRON_DARK)
    d.chord(box(520, 1060, 1528, 1360), 180, 360, fill=SAFFRON)   # oil surface rim
    d.rectangle(box(470, 1188, 1578, 1206), fill=SAFFRON_DARK)
    # base / stand
    d.rounded_rectangle(box(860, 1540, 1188, 1610), radius=30 * scale, fill=SAFFRON_DARK)
    d.rounded_rectangle(box(760, 1600, 1288, 1690), radius=40 * scale, fill=SAFFRON)
    return img.resize((size, size), Image.LANCZOS)


def save(img, rel, rgb=False):
    path = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    (img.convert('RGB') if rgb else img).save(path)


full = diya(1024)
# iOS (no alpha allowed on the 1024 marketing icon; keep all RGB)
iosdir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
for e in json.load(open(os.path.join(ROOT, iosdir, 'Contents.json')))['images']:
    n = e['filename']; pt = float(e['size'].split('x')[0]); sc = int(e['scale'][0])
    save(full.resize((round(pt * sc),) * 2, Image.LANCZOS), f'{iosdir}/{n}', rgb=True)
# Android legacy launcher icons
for dens, px in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
    save(full.resize((px, px), Image.LANCZOS), f'android/app/src/main/res/mipmap-{dens}/ic_launcher.png')
    # adaptive foreground: 108dp canvas, art in the middle 66dp
    fg = diya(px * 108 // 48, bg=False, scale=0.62)
    save(fg, f'android/app/src/main/res/mipmap-{dens}/ic_launcher_foreground.png')
os.makedirs(os.path.join(ROOT, 'android/app/src/main/res/mipmap-anydpi-v26'), exist_ok=True)
open(os.path.join(ROOT, 'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml'), 'w').write(
    '<?xml version="1.0" encoding="utf-8"?>\n<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
    '    <background android:drawable="@color/ic_launcher_background"/>\n'
    '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n</adaptive-icon>\n')
open(os.path.join(ROOT, 'android/app/src/main/res/values/ic_launcher_background.xml'), 'w').write(
    '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="ic_launcher_background">#6D0F1F</color>\n</resources>\n')
# Web
for n, px in {'Icon-192.png': 192, 'Icon-512.png': 512, 'Icon-maskable-192.png': 192, 'Icon-maskable-512.png': 512}.items():
    if os.path.exists(os.path.join(ROOT, 'web/icons')):
        save(full.resize((px, px), Image.LANCZOS), f'web/icons/{n}')
if os.path.exists(os.path.join(ROOT, 'web/favicon.png')):
    save(full.resize((32, 32), Image.LANCZOS), 'web/favicon.png')
# Store icons
save(full.resize((512, 512), Image.LANCZOS), 'store/graphics/play_icon_512.png', rgb=True)
save(full, 'store/graphics/app_store_icon_1024.png', rgb=True)
# Play feature graphic 1024x500: icon art + title band, no text baked in other than the name
fg = Image.new('RGB', (1024, 500), MAROON)
grad = Image.new('RGBA', (1024, 500)); gd = ImageDraw.Draw(grad)
for x in range(1024):
    t = x / 1023; c = tuple(int(KUMKUM[k] + (MAROON[k] - KUMKUM[k]) * t) for k in range(3))
    gd.line([(x, 0), (x, 500)], fill=c + (255,))
fg.paste(grad, (0, 0))
art = diya(420, bg=False, scale=1.0)
fg.paste(art, (30, 40), art)
from PIL import ImageFont
def font(sz, bold=True):
    for f in ['/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf', '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf']:
        if os.path.exists(f): return ImageFont.truetype(f, sz)
    return ImageFont.load_default()
d = ImageDraw.Draw(fg)
x0, room = 470, 1024 - 470 - 40
def fit(text, sz):
    while d.textlength(text, font=font(sz)) > room: sz -= 2
    return font(sz)
d.text((x0, 150), 'Shubhakaryam', font=fit('Shubhakaryam', 64), fill=CREAM)
sub = fit('for every function in Kadapa', 34)
d.text((x0 + 2, 250), 'Book poojaris and chefs', font=sub, fill=SAFFRON_LIGHT)
d.text((x0 + 2, 300), 'for every function in Kadapa', font=sub, fill=SAFFRON_LIGHT)
save(fg, 'store/graphics/play_feature_graphic_1024x500.png', rgb=True)
print('icons written')
