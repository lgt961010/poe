#!/usr/bin/env python3
"""Crop 0x72 DungeonTilesetII (CC0) sprites, recolor anormal-vfx-pix (MIT) VFX, draw item icons."""
import os, shutil
from PIL import Image, ImageDraw

ROOT = os.path.expanduser("~/workspace/exile-roguelike")
SRC = "/tmp/0x72"
sheet = Image.open(f"{SRC}/0x72_DungeonTilesetII_v1.7.png").convert("RGBA")
tiles = {}
for line in open(f"{SRC}/tile_list_v1.7"):
    p = line.split()
    if len(p) == 5:
        tiles[p[0]] = tuple(map(int, p[1:]))

os.makedirs(f"{ROOT}/assets/sprites", exist_ok=True)
os.makedirs(f"{ROOT}/assets/vfx", exist_ok=True)
os.makedirs(f"{ROOT}/assets/icons", exist_ok=True)

def crop(name, out=None):
    x, y, w, h = tiles[name]
    im = sheet.crop((x, y, x + w, y + h))
    im.save(f"{ROOT}/assets/sprites/{out or name}.png")
    return im

# heroes (idle+run+hit), monsters, boss
for hero in ["knight_m", "wizzard_m", "elf_f"]:
    for anim in ["idle", "run"]:
        for f in range(4):
            crop(f"{hero}_{anim}_anim_f{f}")
    crop(f"{hero}_hit_anim_f0")
for mon in ["skelet", "goblin", "imp", "chort", "necromancer", "orc_shaman", "orc_warrior", "masked_orc"]:
    # necromancer only has necromancer_anim_f*
    if f"{mon}_idle_anim_f0" in tiles:
        for anim in ["idle", "run"]:
            for f in range(4):
                crop(f"{mon}_{anim}_anim_f{f}")
    else:
        for f in range(4):
            crop(f"{mon}_anim_f{f}", f"{mon}_run_anim_f{f}")
            crop(f"{mon}_anim_f{f}", f"{mon}_idle_anim_f{f}")
for anim in ["idle", "run"]:
    for f in range(4):
        crop(f"big_demon_{anim}_anim_f{f}")
        crop(f"big_zombie_{anim}_anim_f{f}")
# tiles & props & items
for t in [f"floor_{i}" for i in range(1, 9)] + [
    "wall_mid", "wall_left", "wall_right", "wall_top_mid", "column", "crate", "skull",
    "wall_banner_red", "wall_banner_blue", "wall_hole_1", "wall_hole_2", "floor_spikes_anim_f0",
    "chest_full_open_anim_f0", "chest_empty_open_anim_f2", "coin_anim_f0",
    "flask_big_red", "flask_big_blue", "flask_big_green", "flask_big_yellow",
    "flask_red", "flask_blue", "flask_green",
    "weapon_knight_sword", "weapon_red_magic_staff", "weapon_bow", "weapon_waraxe",
    "weapon_golden_sword", "weapon_green_magic_staff", "ui_heart", "ui_heart_empty",
    "wall_fountain_mid_red_anim_f0", "wall_fountain_basin_red_anim_f0",
    "wall_fountain_mid_blue_anim_f0", "wall_fountain_basin_blue_anim_f0",
]:
    if t in tiles:
        crop(t)

# ---- VFX recolor: map luminance to palette ramp ----
def recolor(src, dst, ramp):
    im = Image.open(src).convert("RGBA")
    px = im.load()
    for yy in range(im.height):
        for xx in range(im.width):
            r, g, b, a = px[xx, yy]
            if a == 0:
                continue
            lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0
            # ramp: list of (pos, (r,g,b))
            for i in range(len(ramp) - 1):
                p0, c0 = ramp[i]; p1, c1 = ramp[i + 1]
                if p0 <= lum <= p1:
                    t = 0 if p1 == p0 else (lum - p0) / (p1 - p0)
                    px[xx, yy] = tuple(int(c0[k] + (c1[k] - c0[k]) * t) for k in range(3)) + (a,)
                    break
    im.save(dst)
    print(dst, im.size)

VFX = os.path.expanduser("~/workspace/tool-trials/vfx")
shutil.copy(f"{VFX}/fireball/烈焰法球_front.png", f"{ROOT}/assets/vfx/fireball.png")
recolor(f"{VFX}/flame-slash/烈焰斩_front.png", f"{ROOT}/assets/vfx/flame_slash.png",
        [(0.0, (90, 10, 0)), (0.35, (200, 40, 0)), (0.65, (255, 120, 10)), (0.85, (255, 200, 60)), (1.0, (255, 250, 220))])
recolor(f"{VFX}/thunder/雷击火花_front.png", f"{ROOT}/assets/vfx/thunder.png",
        [(0.0, (10, 20, 90)), (0.35, (30, 80, 220)), (0.65, (90, 180, 255)), (0.85, (190, 235, 255)), (1.0, (255, 255, 255))])

# ---- pixel icons drawn fresh (gems / currency / gear) 24x24 ----
def icon(name, draw_fn):
    im = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    draw_fn(d)
    im.save(f"{ROOT}/assets/icons/{name}.png")

def gem(color, dark, light):
    def f(d):
        d.polygon([(12, 1), (20, 8), (16, 22), (8, 22), (4, 8)], fill=color, outline=(20, 16, 24, 255))
        d.polygon([(12, 1), (20, 8), (12, 11), (4, 8)], fill=light)
        d.polygon([(12, 11), (16, 22), (8, 22)], fill=dark)
        d.point((9, 6), fill=(255, 255, 255, 255)); d.point((10, 5), fill=(255, 255, 255, 255))
    return f

icon("gem_red", gem((200, 40, 40, 255), (130, 20, 25, 255), (255, 120, 110, 255)))
icon("gem_green", gem((40, 180, 80, 255), (20, 110, 50, 255), (140, 255, 170, 255)))
icon("gem_blue", gem((50, 110, 230, 255), (25, 60, 150, 255), (150, 200, 255, 255)))
icon("gem_white", gem((220, 220, 235, 255), (150, 150, 175, 255), (255, 255, 255, 255)))

def orb(color, dark, light, glyph):
    def f(d):
        d.ellipse([3, 3, 20, 20], fill=color, outline=(20, 16, 24, 255))
        d.ellipse([6, 5, 12, 10], fill=light)
        d.arc([5, 5, 18, 18], 20, 160, fill=dark, width=2)
        glyph(d)
    return f

icon("cur_chaos", orb((150, 60, 200, 255), (90, 30, 130, 255), (220, 170, 255, 255),
     lambda d: d.line([(8, 15), (12, 9), (16, 15)], fill=(255, 240, 255, 255), width=2)))
icon("cur_exalt", orb((230, 180, 40, 255), (160, 110, 15, 255), (255, 240, 170, 255),
     lambda d: d.polygon([(12, 8), (14, 13), (12, 17), (10, 13)], fill=(120, 70, 0, 255))))
icon("cur_alch", orb((240, 130, 30, 255), (170, 80, 10, 255), (255, 210, 140, 255),
     lambda d: d.ellipse([9, 9, 14, 14], outline=(255, 245, 220, 255), width=2)))
icon("cur_trans", orb((90, 160, 230, 255), (50, 100, 170, 255), (190, 230, 255, 255),
     lambda d: d.line([(8, 16), (16, 8)], fill=(255, 255, 255, 255), width=2)))
icon("cur_aug", orb((70, 200, 170, 255), (35, 130, 110, 255), (180, 255, 235, 255),
     lambda d: (d.line([(12, 8), (12, 16)], fill=(255, 255, 255, 255), width=2),
                d.line([(8, 12), (16, 12)], fill=(255, 255, 255, 255), width=2))))

def gear_armor(d):
    d.polygon([(7, 3), (17, 3), (20, 7), (18, 21), (6, 21), (4, 7)], fill=(120, 130, 150, 255), outline=(20, 16, 24, 255))
    d.polygon([(7, 3), (12, 3), (12, 21), (6, 21), (4, 7)], fill=(160, 170, 195, 255))
    d.rectangle([10, 8, 13, 13], fill=(200, 60, 50, 255))
def gear_ring(d):
    d.ellipse([5, 8, 18, 21], outline=(230, 190, 60, 255), width=3)
    d.polygon([(12, 1), (16, 6), (12, 10), (8, 6)], fill=(80, 200, 255, 255), outline=(20, 16, 24, 255))
def gear_amulet(d):
    d.arc([5, 1, 18, 14], 0, 180, fill=(200, 170, 90, 255), width=2)
    d.polygon([(12, 10), (17, 15), (12, 22), (7, 15)], fill=(180, 40, 160, 255), outline=(20, 16, 24, 255))
    d.point((10, 14), fill=(255, 255, 255, 255))
def gear_boots(d):
    for x in (4, 13):
        d.polygon([(x, 3), (x + 6, 3), (x + 6, 14), (x + 8, 18), (x + 8, 21), (x, 21)], fill=(130, 85, 45, 255), outline=(20, 16, 24, 255))
        d.rectangle([x, 3, x + 6, 6], fill=(90, 55, 28, 255))
def gear_helm(d):
    d.pieslice([4, 2, 19, 20], 180, 360, fill=(150, 160, 180, 255), outline=(20, 16, 24, 255))
    d.rectangle([4, 11, 19, 15], fill=(110, 120, 140, 255))
    d.rectangle([6, 12, 17, 13], fill=(25, 22, 30, 255))
    d.polygon([(12, 0), (14, 5), (10, 5)], fill=(200, 50, 45, 255))
icon("gear_armor", gear_armor); icon("gear_ring", gear_ring); icon("gear_amulet", gear_amulet)
icon("gear_boots", gear_boots); icon("gear_helm", gear_helm)
print("sprites:", len(os.listdir(f"{ROOT}/assets/sprites")), "icons:", len(os.listdir(f"{ROOT}/assets/icons")))
