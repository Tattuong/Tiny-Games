#!/usr/bin/env python3
"""Generate Tiny Games logo (1024x1024) — modern slate + indigo hub grid."""

from PIL import Image, ImageDraw, ImageFont

SIZE = 1024

BG_TOP = (12, 14, 18)
BG_BOTTOM = (20, 24, 32)
CARD = (26, 31, 43)
BORDER = (42, 49, 64)
ACCENT = (129, 140, 248)
ACCENT_DEEP = (99, 102, 241)
WHITE = (250, 250, 250)

TILE_ACCENTS = [
    (110, 231, 183), (147, 197, 253), (165, 180, 252),
    (240, 171, 252), (196, 181, 253), (253, 186, 116),
    (148, 163, 184), (252, 165, 165), (129, 140, 248),
]


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def draw_vertical_gradient(img, top, bottom):
    px = img.load()
    for y in range(SIZE):
        c = lerp(top, bottom, y / (SIZE - 1))
        for x in range(SIZE):
            px[x, y] = c


def draw_tile_icon(d, idx, x, y, size, color):
    cx, cy = x + size // 2, y + size // 2
    s = size // 4
    c = color
    w = max(3, size // 28)

    if idx == 0:  # snake
        pts = [(cx - s, cy), (cx - s // 2, cy - s // 2), (cx, cy), (cx + s // 2, cy + s // 2), (cx + s, cy + s // 2)]
        d.line(pts, fill=c, width=w + 2, joint='curve')
        d.ellipse([cx + s - 6, cy + s // 2 - 6, cx + s + 6, cy + s // 2 + 6], fill=c)
    elif idx == 1:  # flappy bird
        d.ellipse([cx - s, cy - s // 2, cx + s // 3, cy + s // 2], fill=c)
        d.polygon([(cx + s // 4, cy - s // 4), (cx + s, cy), (cx + s // 4, cy + s // 4)], fill=c)
    elif idx == 2:  # 2048
        try:
            f = ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Bold.ttf', size // 3)
        except OSError:
            f = ImageFont.load_default()
        t = '2'
        bb = d.textbbox((0, 0), t, font=f)
        d.text((cx - (bb[2] - bb[0]) // 2, cy - (bb[3] - bb[1]) // 2 - 6), t, fill=c, font=f)
    elif idx == 3:  # pop it
        for dx, dy in [(-s // 2, -s // 2), (0, -s // 2), (s // 2, -s // 2), (-s // 2, 0), (0, 0), (s // 2, 0)]:
            d.ellipse([cx + dx - 8, cy + dy - 8, cx + dx + 8, cy + dy + 8], fill=c)
    elif idx == 4:  # memory
        d.rounded_rectangle([cx - s, cy - s // 2, cx - 4, cy + s // 2], radius=6, fill=c)
        d.rounded_rectangle([cx + 4, cy - s // 2, cx + s, cy + s // 2], radius=6, outline=c, width=w)
    elif idx == 5:  # color
        for i, a in enumerate([0, 72, 144, 216]):
            d.pieslice([cx - s, cy - s, cx + s, cy + s], a, a + 70, fill=TILE_ACCENTS[i % 4])
    elif idx == 6:  # dino
        d.rounded_rectangle([cx - s, cy - s // 3, cx + s // 2, cy + s // 2], radius=5, fill=c)
        d.rectangle([cx + s // 4, cy - s // 2, cx + s // 2 + 4, cy - s // 4], fill=c)
    elif idx == 7:  # brick
        bw, bh = s // 2, s // 4
        for row in range(3):
            off = (row % 2) * (bw // 2)
            for col in range(3):
                bx = cx - s + off + col * bw
                by = cy - s // 2 + row * (bh + 2)
                d.rounded_rectangle([bx, by, bx + bw - 2, by + bh], radius=2, fill=c)
    else:  # tic tac toe
        g = s
        d.line([(cx - g, cy - g), (cx + g, cy + g)], fill=c, width=w + 1)
        d.line([(cx + g, cy - g), (cx - g, cy + g)], fill=c, width=w + 1)


def main():
    img = Image.new('RGB', (SIZE, SIZE))
    draw_vertical_gradient(img, BG_TOP, BG_BOTTOM)
    d = ImageDraw.Draw(img)

    # Indigo glow
    glow = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    for r in range(380, 0, -12):
        a = int(50 * (1 - r / 380))
        gd.ellipse([512 - r, 492 - r, 512 + r, 492 + r], fill=(*ACCENT, a))
    img = Image.alpha_composite(img.convert('RGBA'), glow).convert('RGB')
    d = ImageDraw.Draw(img)

    panel_pad = 118
    panel_size = SIZE - panel_pad * 2
    d.rounded_rectangle(
        [panel_pad, panel_pad, panel_pad + panel_size, panel_pad + panel_size],
        radius=56, fill=CARD, outline=BORDER, width=3,
    )

    inner_pad = panel_pad + 52
    gap = 22
    tile = (panel_size - 104 - gap * 2) // 3

    for i in range(9):
        row, col = divmod(i, 3)
        x = inner_pad + col * (tile + gap)
        y = inner_pad + row * (tile + gap)
        accent = TILE_ACCENTS[i]

        d.rounded_rectangle([x, y, x + tile, y + tile], radius=26, fill=CARD, outline=BORDER, width=2)

        # Accent tint top
        wash = Image.new('RGBA', (tile, tile), (0, 0, 0, 0))
        wd = ImageDraw.Draw(wash)
        for py in range(tile // 2):
            a = int(55 * (1 - py / max(tile // 2, 1)))
            wd.line([(0, py), (tile, py)], fill=(*accent, a))
        wd.rounded_rectangle([0, 0, tile - 1, tile - 1], radius=26, outline=(*accent, 100), width=2)
        img.paste(wash, (x, y), wash)

        # Icon chip
        chip = tile // 2 + 8
        chip_x = x + (tile - chip) // 2
        chip_y = y + (tile - chip) // 2 - 4
        chip_img = Image.new('RGBA', (chip, chip), (0, 0, 0, 0))
        cd = ImageDraw.Draw(chip_img)
        cd.rounded_rectangle([0, 0, chip, chip], radius=chip // 4, fill=(*accent, 38))
        img.paste(chip_img, (chip_x, chip_y), chip_img)

        draw_tile_icon(d, i, x, y, tile, accent)

    # Controller badge
    br = 46
    bx = panel_pad + panel_size - br + 4
    by = panel_pad - br + 16
    d.ellipse([bx - br, by - br, bx + br, by + br], fill=ACCENT_DEEP, outline=(*ACCENT, 255), width=3)
    d.rounded_rectangle([bx - 18, by - 10, bx + 18, by + 10], radius=6, fill=WHITE)
    for dx, dy in [(-11, 0), (11, 0), (0, -11), (0, 11)]:
        d.ellipse([bx + dx - 5, by + dy - 5, bx + dx + 5, by + dy + 5], fill=ACCENT_DEEP)

    img.save('assets/logo.png', 'PNG', optimize=True)
    print('Saved assets/logo.png')

    fg = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    crop = img.convert('RGBA').crop((panel_pad - 24, panel_pad - 24, panel_pad + panel_size + 24, panel_pad + panel_size + 24))
    fg.paste(crop, ((SIZE - crop.width) // 2, (SIZE - crop.height) // 2 - 8))
    fg.save('assets/icon_foreground.png', 'PNG', optimize=True)
    print('Saved assets/icon_foreground.png')


if __name__ == '__main__':
    main()
