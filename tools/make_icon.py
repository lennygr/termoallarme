"""Disegna l'icona dell'app (termometro su sfondo arancio-rosso), 1024x1024 PNG.
Uso: python3 tools/make_icon.py App/Assets.xcassets/AppIcon.appiconset/icon.png
"""
import sys
from PIL import Image, ImageDraw

S = 1024
img = Image.new("RGB", (S, S))
d = ImageDraw.Draw(img)
for y in range(S):  # sfondo sfumato
    t = y / S
    d.line([(0, y), (S, y)], fill=(int(255), int(170 - 110 * t), int(40 - 20 * t)))
white = (255, 255, 255)
red = (220, 30, 30)
cx = S // 2
d.rounded_rectangle([cx - 90, 150, cx + 90, 700], radius=90, fill=white)
d.ellipse([cx - 170, 560, cx + 170, 900], fill=white)
d.rounded_rectangle([cx - 40, 300, cx + 40, 720], radius=40, fill=red)
d.ellipse([cx - 115, 615, cx + 115, 845], fill=red)
for i, y in enumerate(range(220, 560, 70)):
    d.rectangle([cx + 120, y, cx + (230 if i % 2 == 0 else 180), y + 22], fill=white)
img.save(sys.argv[1] if len(sys.argv) > 1 else "icon.png")
