#!/usr/bin/python3
"""Makes splash.gz, the picture that init shows while the server starts: 1080 x 2340, 32 bits.

python3 splash.py splash.gz    needs python3-pil and fonts-ubuntu
"""
import gzip
import os
import sys

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../rootfs/usr/local/lib/phone-screen"))
from brand import HULL, NAME, SAIL, logo

W, H, SIZE = 1080, 2340, 420
GROUND, BLUE, RED, GREY = (251, 253, 253), (18, 58, 92), (201, 42, 32), (93, 119, 137)

picture = Image.new("RGB", (W, H), GROUND)
points = [logo((x + 0.5) / SIZE / 3 * 100, (y + 0.5) / SIZE / 3 * 100) for y in range(SIZE * 3) for x in range(SIZE * 3)]
for kind, color in ((HULL, BLUE), (SAIL, RED)):
    mask = Image.new("L", (SIZE * 3, SIZE * 3))
    mask.putdata([255 * (p == kind) for p in points])
    picture.paste(color, ((W - SIZE) // 2, 720), mask.resize((SIZE, SIZE), Image.LANCZOS))
draw = ImageDraw.Draw(picture)


def typeface(size, weight):
    font = ImageFont.truetype("/usr/share/fonts/truetype/ubuntu/UbuntuMono[wght].ttf", size)
    font.set_variation_by_axes([weight])
    return font


big = typeface(128, 700)
left = (W - big.getlength("".join(NAME))) / 2
draw.text((left, 1290), NAME[0], BLUE, font=big, anchor="ls")
draw.text((left + big.getlength(NAME[0]), 1290), NAME[1], RED, font=big, anchor="ls")
draw.text((W / 2, 1390), "The server is starting", GREY, font=typeface(44, 400), anchor="ms")
with open(sys.argv[1], "wb") as f:
    f.write(gzip.compress(picture.convert("RGBA").tobytes("raw", "BGRA"), 9, mtime=0))
