#!/usr/bin/python3
"""The start animation on the phone's screen, 1080 x 2340 at 32 bits.

splash.py               plays it on /dev/fb0 until phone-screen.service stops it
splash.py --first FILE  writes the first picture, gzip-compressed, for init (only the logo)

The maker's brand, CogNova, on a dark sky with faint stars and a soft glow. In the middle its mark,
a cog that turns slowly with a breathing nova star inside, sits in a ring around which a blue and a
red light run in opposite directions. Below, the maker's
name is typed letter by letter, a line grows under it and the byline fades in; at the bottom a light
runs along a thin bar under the name of the system.
Needs python3-pil and fonts-ubuntu.
"""
import gzip
import math
import multiprocessing
import os
import random
import sys
import time

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from brand import BYLINE, MAKER

W, H = 1080, 2340
SKY_TOP, SKY_LOW, GLOW = (13, 22, 38), (4, 7, 12), (30, 58, 92)
HULL, SAIL, LIGHT, GREY = (96, 164, 222), (240, 84, 64), (238, 243, 248), (126, 146, 166)
FONTS = "/usr/share/fonts/truetype/ubuntu/"
CX, CY, RING = W // 2, 880, 300        # the ring around the mark
RING_BOX = 720                         # the square band that holds the ring, redrawn every frame
TEETH, GEAR_OUT, GEAR_ROOT, GEAR_HOLE = 10, 170, 138, 104   # the cog of CogNova
NOVA = 78                              # the star in its middle
NAME_TOP, NAME_H = 1300, 200           # the typed name, its letters stand on row 160 of the band
BY_TOP, BY_H = 1500, 130               # the growing line and the byline
FOOT_TOP, FOOT_H = 2090, 150           # the system's name and the running light
FPS, CYCLE = 12, 3.0                   # frames a second, seconds for one turn of the ring and one rock
SYSTEM = "SAMPAN OS"


def font(name, size):
    return ImageFont.truetype(FONTS + name, size)


def mix(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def backdrop():
    """The night sky: dark from top to bottom, a soft glow behind the ring, and faint stars."""
    column = Image.new("RGB", (1, H))
    for y in range(H):
        column.putpixel((0, y), mix(SKY_TOP, SKY_LOW, (y / H) ** 0.8))
    image = column.resize((W, H))
    glow = Image.radial_gradient("L").point(lambda v: round(255 * max(0, 1 - v / 128) ** 2.4))
    image.paste(GLOW, (CX - 800, CY - 800), glow.resize((1600, 1600), Image.BICUBIC))
    draw = ImageDraw.Draw(image)
    stars = random.Random(7)
    for _ in range(140):
        x, y = stars.randrange(W), stars.randrange(H)
        if math.hypot(x - CX, y - CY) < RING + 60:
            continue
        r = stars.choice((1, 1, 1, 2, 2, 3))
        shade = mix(image.getpixel((x, y)), LIGHT, stars.uniform(0.15, 0.55))
        draw.ellipse((x - r, y - r, x + r, y + r), fill=shade)
    return image


def gear(c, turn, scale):
    """The cog: TEETH teeth around a ring, turned by turn degrees; its middle is left open for the star."""
    outer, root, hole = GEAR_OUT * scale, GEAR_ROOT * scale, GEAR_HOLE * scale
    pitch = 360 / TEETH
    points = []
    for k in range(TEETH):
        a = turn + k * pitch
        # root, flank up, the flat top of the tooth, flank down: as shares of one pitch
        for share, radius in ((0.0, root), (0.18, root), (0.30, outer), (0.62, outer), (0.74, root)):
            angle = math.radians(a + share * pitch)
            points.append((c + radius * math.cos(angle), c + radius * math.sin(angle)))
    return points, (c - hole, c - hole, c + hole, c + hole)


def sparkle(c, x, y, radius, points=120):
    """A four-pointed star with curved sides (an astroid), the nova."""
    shape = []
    for k in range(points):
        a = 2 * math.pi * k / points
        shape.append((c + x + radius * math.cos(a) ** 3, c + y + radius * math.sin(a) ** 3))
    return shape


class Artist:
    def __init__(self):
        self.ground = backdrop()
        self.left, self.top = CX - RING_BOX // 2, CY - RING_BOX // 2

    def piece(self, top, height, left=0, width=W):
        return self.ground.crop((left, top, left + width, top + height))

    def ring(self, t):
        """The ring band at a moment t of the cycle, 0 to 1."""
        image = self.piece(self.top, RING_BOX, self.left, RING_BOX)
        phase = 2 * math.pi * t
        scale = 2
        layer = Image.new("RGBA", (RING_BOX * scale, RING_BOX * scale))
        d = ImageDraw.Draw(layer)
        c = RING_BOX * scale / 2
        # the cog turns by one tooth in each cycle, so that the frames loop without a jump
        teeth, hole = gear(c, 360 / TEETH * t - 90, scale)
        d.polygon(teeth, fill=HULL + (255,))
        d.ellipse(hole, fill=(0, 0, 0, 0))
        inner = (GEAR_HOLE - 16) * scale
        d.ellipse((c - inner, c - inner, c + inner, c + inner), outline=mix(SKY_TOP, HULL, 0.45) + (255,),
                  width=3 * scale)
        # the nova breathes in the middle, a small star twinkles at the cog's shoulder
        pulse = 1 + 0.08 * math.sin(phase)
        d.polygon(sparkle(c, 0, 0, NOVA * pulse * scale), fill=SAIL + (255,))
        glint = max(0.0, math.sin(2 * phase))
        if glint > 0.05:
            d.polygon(sparkle(c, 128 * scale, -128 * scale, 26 * glint * scale), fill=LIGHT + (255,))
        # the ring: a faint track, a long blue light one way and a short red one the other
        r = RING * scale
        box = (c - r, c - r, c + r, c + r)
        d.ellipse(box, outline=mix(SKY_TOP, GREY, 0.3) + (255,), width=3 * scale)
        for colour, length, angle, way in ((HULL, 110, 360 * t - 90, 1), (SAIL, 60, -720 * t + 90, -1)):
            for k in range(8):                  # a tail that fades out behind the light
                tone = mix(SKY_TOP, colour, ((k + 1) / 8) ** 1.6)
                a = angle - way * length * (1 - k / 8)
                b = angle - way * length * (1 - (k + 1) / 8)
                d.arc(box, min(a, b), max(a, b) + 0.5, fill=tone + (255,), width=6 * scale)
            head = math.radians(angle)
            x, y = c + r * math.cos(head), c + r * math.sin(head)
            d.ellipse((x - 7 * scale, y - 7 * scale, x + 7 * scale, y + 7 * scale), fill=colour + (255,))
        layer = layer.resize((RING_BOX, RING_BOX), Image.LANCZOS)
        image.paste(layer, (0, 0), layer)
        return image

    def first_picture(self):
        image = self.ground.copy()
        image.paste(self.ring(0), (self.left, self.top))
        return image


def raw(image):
    return image.convert("RGBA").tobytes("raw", "BGRA")


class Screen:
    def __init__(self):
        self.fd = os.open("/dev/fb0", os.O_WRONLY)
        self.stride = int(open("/sys/class/graphics/fb0/stride").read())

    def put(self, data, top, width=W, left=0):
        row = width * 4
        for y in range(len(data) // row):
            os.pwrite(self.fd, data[y * row:(y + 1) * row], (top + y) * self.stride + left * 4)


def hide_cursor():
    """The kernel's console blinks its cursor in the corner once it takes the screen."""
    try:
        with open("/dev/tty1", "w") as tty:
            tty.write("\033[?25l")
    except OSError:
        pass


WORKER = None


def worker_start():
    global WORKER
    os.nice(5)
    WORKER = Artist()


def worker_ring(t):
    return raw(WORKER.ring(t))


def play():
    screen, art = Screen(), Artist()
    # one ring frame takes about 0.3 s, so all the cores draw them while the first frame shows
    count = int(FPS * CYCLE)
    pool = multiprocessing.Pool(os.cpu_count(), worker_start)
    coming = [pool.apply_async(worker_ring, (i / count,)) for i in range(count)]
    pool.close()
    big, small, tiny = font("Ubuntu-B.ttf", 150), font("Ubuntu-L.ttf", 46), font("Ubuntu-M.ttf", 30)
    whole = "".join(MAKER)
    left = (W - big.getlength(whole)) / 2
    ground = raw(art.first_picture())
    screen.put(ground, 0)
    turning, shown = [None] * count, None

    def name(count, cursor):
        image = art.piece(NAME_TOP, NAME_H)
        d = ImageDraw.Draw(image)
        shown = whole[:count]
        d.text((left, 160), shown[:len(MAKER[0])], LIGHT, font=big, anchor="ls")
        d.text((left + big.getlength(MAKER[0]), 160), shown[len(MAKER[0]):], SAIL, font=big, anchor="ls")
        if cursor:
            x = left + big.getlength(shown)
            d.rectangle((x + 10, 46, x + 20, 166), fill=SAIL)
        return raw(image)

    def byline(strength):
        image = art.piece(BY_TOP, BY_H)
        d = ImageDraw.Draw(image)
        reach = 130 * strength
        d.line((CX - reach, 20, CX + reach, 20), fill=mix(SKY_LOW, SAIL, 0.85), width=3)
        spaced = "  ".join(" ".join(word) for word in BYLINE.upper().split())
        d.text((CX, 100), spaced, mix(SKY_LOW, GREY, strength), font=small, anchor="ms")
        return raw(image)

    def foot(t):
        image = art.piece(FOOT_TOP, FOOT_H)
        d = ImageDraw.Draw(image)
        d.text((CX, 50), " ".join(SYSTEM), mix(SKY_LOW, GREY, 0.75), font=tiny, anchor="ms")
        x0, x1, y = CX - 170, CX + 170, 100
        d.line((x0, y, x1, y), fill=mix(SKY_LOW, GREY, 0.25), width=4)
        head = x0 - 80 + ((t * 0.6) % 1) * (x1 - x0 + 160)
        if head + 80 > x0 and head < x1:
            d.line((max(x0, head), y, min(x1, head + 80), y), fill=HULL, width=4)
        return raw(image)

    typed = [name(n, n < len(whole)) for n in range(len(whole) + 1)]
    plain = name(len(whole), False)
    fade = [byline(i / 10) for i in range(1, 11)]
    start, frame, refreshed = time.monotonic(), 0, 0.0
    while True:
        now = time.monotonic() - start
        if now - refreshed > 2:     # the kernel's console may have painted over us; the bands follow at once
            refreshed = now
            hide_cursor()
            screen.put(ground, 0)
        i = frame % count
        if turning[i] is None and coming[i].ready():
            turning[i] = coming[i].get()
        if turning[i] is not None:
            shown = turning[i]
        if shown is not None:       # until the frames are ready the ring stands still
            screen.put(shown, art.top, RING_BOX, art.left)
        letters = int(max(0, now - 0.8) / 0.14)
        if letters <= len(whole):
            screen.put(typed[letters], NAME_TOP)
        else:
            done = now - 0.8 - 0.14 * len(whole)
            screen.put(typed[-1] if done < 2.4 and int(done * 2) % 2 == 0 else plain, NAME_TOP)
            screen.put(fade[min(int(done / 0.07), len(fade) - 1)], BY_TOP)
        screen.put(foot(now), FOOT_TOP)
        frame += 1
        time.sleep(max(0, start + frame / FPS - time.monotonic()))


if __name__ == "__main__":
    if sys.argv[1:2] == ["--first"]:
        with open(sys.argv[2], "wb") as f:
            f.write(gzip.compress(raw(Artist().first_picture()), 9, mtime=0))
    else:
        play()
