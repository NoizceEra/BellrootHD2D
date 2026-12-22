"""Lebellia civic prop wave. Blender -b --factory-startup -P tools/build_lebellia_civic_wave.py"""
import bpy
import math
import os

exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "build_art.py"), encoding="utf-8").read().split("def statue():")[0])
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "art", "lebellia_civic_wave")
os.makedirs(OUT, exist_ok=True)

def root_lantern():
    bark = mat("heartroot_bark", (81, 55, 47))
    bark_light = mat("heartroot_ridge", (139, 98, 65))
    brass = mat("warm_brass", (203, 155, 76), 0.4)
    bloom = mat("bloom_glass", (255, 177, 126), 0.25, 2.5)
    leaves = mat("deep_leaf", (74, 118, 83))
    cone((0, 0, 0.12), 0.37, 0.31, 0.24, bark, 9)
    for i in range(5):
        a = math.tau * i / 5
        limb((0.24*math.cos(a), 0.24*math.sin(a), 0.1), (0.12*math.cos(a), 0.12*math.sin(a), 1.55), 0.10, 0.055, bark)
        limb((0.13*math.cos(a), 0.13*math.sin(a), 0.8), (0.23*math.cos(a), 0.23*math.sin(a), 1.6), 0.025, 0.02, bark_light)
    cone((0, 0, 1.62), 0.24, 0.30, 0.12, brass, 10)
    ball((0, 0, 1.91), (0.30, 0.30, 0.38), bloom, 2)
    cone((0, 0, 2.22), 0.32, 0.08, 0.34, brass, 10)
    for i in range(6):
        a = math.tau*i/6
        ball((0.26*math.cos(a), 0.26*math.sin(a), 2.02), (0.13,0.075,0.18), leaves, 1)
    export("lebellia_root_lantern")

def archive_stand():
    bark = mat("dark_oak", (86, 58, 48))
    carved = mat("carved_root", (150, 104, 72))
    gold = mat("brass_ink", (219, 172, 87), 0.45)
    page = mat("parchment", (230, 209, 161))
    blue = mat("bound_codex", (82, 107, 126))
    for x in (-0.55, 0.55):
        limb((x, 0.27, 0), (x*0.8, 0.14, 1.4), 0.12, 0.08, bark)
        limb((x, 0.27, 0.65), (0, 0.12, 1.17), 0.055, 0.04, carved)
    box((0, 0.0, 1.42), (1.7, 0.95, 0.16), bark, (0.18,0,0))
    box((0, -0.04, 1.54), (1.5, 0.75, 0.06), page, (0.18,0,0))
    box((0, -0.41, 1.48), (1.75, 0.09, 0.2), carved)
    for x in (-0.47, 0.47):
        box((x, -0.34, 1.57), (0.26,0.03,0.035), gold)
    box((0, 0.43, 1.63), (0.55,0.18,0.16), blue, (0.18,0,0))
    ball((0, -0.46, 1.63), (0.075,0.04,0.075), gold, 1)
    export("lebellia_archive_stand")

def bloom_cart():
    oak = mat("cart_oak", (121, 81, 51))
    dark = mat("wheel_wood", (69, 51, 45))
    brass = mat("cart_brass", (211, 166, 76), 0.45)
    leaf = mat("foliage", (65, 129, 77))
    pink = mat("coral_petals", (235, 113, 137))
    ivory = mat("ivory_petals", (240, 216, 172))
    box((0,0,0.78), (1.95,1.05,0.12), oak)
    for y in (-0.48,0.48):
        box((0,y,1.02), (1.95,0.08,0.43), oak)
    for x in (-0.9,0.9):
        box((x,0,1.02), (0.08,1.05,0.43), oak)
    for x in (-0.68,0.68):
        for y in (-0.61,0.61):
            bpy.ops.mesh.primitive_torus_add(major_radius=0.31, minor_radius=0.075, location=(x,y,0.36), rotation=(math.pi/2,0,0))
            finish(bpy.context.object,dark)
            ball((x,y,0.36),(0.08,0.08,0.08),brass,1)
    for x,y in ((-0.55,-0.23),(-0.12,0.18),(0.39,-0.16),(0.62,0.22)):
        cone((x,y,1.26),0.23,0.17,0.25,oak,8)
        for j in range(5):
            a=math.tau*j/5
            ball((x+0.12*math.cos(a),y+0.12*math.sin(a),1.48),(0.12,0.075,0.09),pink if j%2 else ivory,1)
        ball((x,y,1.49),(0.085,0.085,0.075),brass,1)
        for j in (-1,1):
            ball((x+j*0.14,y,1.33),(0.12,0.07,0.035),leaf,1)
    for y in (-0.24,0.24):
        limb((0.97,y,0.79),(1.65,y,0.69),0.055,0.045,oak)
    export("lebellia_bloom_cart")

for build in (root_lantern,archive_stand,bloom_cart):
    build()
