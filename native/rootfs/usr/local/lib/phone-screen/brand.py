"""The name and logo of Sampan OS.

A sampan is the crescent-shaped boat of Chattogram. The logo is the prompt of a terminal, >_ : the sail is
the > and the hull is the _ . Shapes in a field of 100 x 100, the same as in docs/design/logo.svg.
"""
import math

NAME = ("Sampan", "OS")
# the start animation shows the maker's brand
MAKER = ("Cog", "Nova")
BYLINE = "by Sifat"
HULL, SAIL = 1, 2


def segment(x, y, a, b):
    """Distance of a point from a line."""
    dx, dy = b[0] - a[0], b[1] - a[1]
    t = max(0, min(1, ((x - a[0]) * dx + (y - a[1]) * dy) / (dx * dx + dy * dy)))
    return math.hypot(x - a[0] - t * dx, y - a[1] - t * dy)


def logo(x, y):
    """0 for the ground, HULL or SAIL."""
    if math.hypot(x - 50, y - 42) <= 46 and math.hypot(x - 50, y - 18) > 51:
        return HULL
    if min(segment(x, y, (38, 12), (62, 32)), segment(x, y, (62, 32), (38, 52))) <= 6.5:
        return SAIL
    return 0
