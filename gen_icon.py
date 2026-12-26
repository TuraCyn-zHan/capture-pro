#!/usr/bin/env python3
"""生成「录屏」App 图标：1024 master + AppIcon.iconset + AppIcon.icns"""
import os
import subprocess
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

S = 2  # 超采样
CAN = 1024
N = CAN * S
OUT = os.path.dirname(os.path.abspath(__file__))


def v_gradient(top, mid, bot, size):
    """三段纵向渐变 RGB"""
    rows = np.linspace(0, 1, size)
    img = np.zeros((size, 1, 3), dtype=np.float32)
    for i, t in enumerate(rows):
        if t < 0.5:
            c = [top[k] + (mid[k] - top[k]) * (t / 0.5) for k in range(3)]
        else:
            c = [mid[k] + (bot[k] - mid[k]) * ((t - 0.5) / 0.5) for k in range(3)]
        img[i, 0] = c
    return np.repeat(img, size, axis=1)


def radial_alpha(cx, cy, r, power=1.0):
    y, x = np.ogrid[:N, :N]
    dist = np.sqrt((x - cx) ** 2 + (y - cy) ** 2)
    return np.clip(1 - dist / r, 0, 1) ** power


def draw_line_rounded(d, p1, p2, width, fill):
    """带圆头的粗线"""
    d.line([p1, p2], fill=fill, width=width)
    rad = width / 2
    for p in (p1, p2):
        d.ellipse([p[0] - rad, p[1] - rad, p[0] + rad, p[1] + rad], fill=fill)


def main():
    # 1) 圆角方形底板（macOS Big Sur 网格：824/1024，圆角比例约 0.225）
    box = (100 * S, 100 * S, 924 * S, 924 * S)
    radius = 186 * S
    mask = Image.new("L", (N, N), 0)
    ImageDraw.Draw(mask).rounded_rectangle(box, radius=radius, fill=255)

    # 2) 深空蓝渐变底
    bg = v_gradient((44, 50, 118), (26, 30, 74), (11, 13, 32), N).astype(np.float32)
    img = Image.fromarray(bg.astype(np.uint8), "RGB").convert("RGBA")
    img.putalpha(mask)
    arr = np.array(img).astype(np.float32)

    # 3) 中心暖色氛围光（红橙）
    glow = radial_alpha(512 * S, 512 * S, 430 * S, 2.2)
    glow = (glow * 0.38 * (np.array(mask).astype(np.float32) / 255))[..., None]
    gcol = np.array([255, 96, 70], dtype=np.float32)
    arr[..., :3] = arr[..., :3] * (1 - glow) + gcol * glow
    arr[..., 3] = np.array(mask).astype(np.float32)

    # 4) 顶部柔光（玻璃感）
    gloss = radial_alpha(512 * S, 250 * S, 560 * S, 1.6) * 0.10
    gloss = (gloss * (np.array(mask).astype(np.float32) / 255))[..., None]
    arr[..., :3] = arr[..., :3] * (1 - gloss) + 255 * gloss
    img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")

    # 5) 取景框四角（白色，圆头粗线）
    corner_layer = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    cd = ImageDraw.Draw(corner_layer)
    white = (255, 255, 255, 236)
    c = 512 * S
    h = 232 * S          # 框半边长
    arm = 165 * S        # 角臂长
    stroke = 46 * S      # 线宽
    for sx in (-1, 1):
        for sy in (-1, 1):
            px, py = c + sx * h, c + sy * h
            # 水平臂
            draw_line_rounded(cd, (px, py), (px - sx * arm, py), stroke, white)
            # 垂直臂
            draw_line_rounded(cd, (px, py), (px, py - sy * arm), stroke, white)
    img.alpha_composite(corner_layer)

    # 6) 红色录制点（渐变 + 高光 + 外发光）
    dot = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    dd = ImageDraw.Draw(dot)
    r = 92 * S
    # 外发光
    halo = radial_alpha(512 * S, 512 * S, 210 * S, 2.4)
    halo = (halo * 0.55 * (np.array(mask).astype(np.float32) / 255))
    halo_img = np.zeros((N, N, 4), dtype=np.float32)
    halo_img[..., :3] = (255, 70, 55)
    halo_img[..., 3] = halo * 255
    img.alpha_composite(Image.fromarray(halo_img.astype(np.uint8), "RGBA"))
    # 点本体（略上亮下深）
    dot_grad = Image.new("RGB", (N, N))
    dg = np.linspace(0, 1, N)
    top = np.array([255, 122, 102])
    bot = np.array([226, 34, 40])
    rows = (top[None, :] * (1 - dg[:, None]) + bot[None, :] * dg[:, None]).astype(np.uint8)
    dot_grad = Image.fromarray(np.repeat(rows[:, None, :], N, axis=1), "RGB").convert("RGBA")
    m = Image.new("L", (N, N), 0)
    ImageDraw.Draw(m).ellipse([512 * S - r, 512 * S - r, 512 * S + r, 512 * S + r], fill=255)
    dot_grad.putalpha(m)
    img.alpha_composite(dot_grad)
    # 高光
    hl = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    ImageDraw.Draw(hl).ellipse(
        [512 * S - r * 0.55, 512 * S - r * 0.78, 512 * S + r * 0.05, 512 * S - r * 0.18],
        fill=(255, 255, 255, 70),
    )
    hl = hl.filter(ImageFilter.GaussianBlur(8 * S))
    img.alpha_composite(hl)

    # 7) 内侧细边高光
    edge = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    ImageDraw.Draw(edge).rounded_rectangle(
        (100 * S + 3 * S, 100 * S + 3 * S, 924 * S - 3 * S, 924 * S - 3 * S),
        radius=radius, outline=(255, 255, 255, 26), width=4 * S,
    )
    img.alpha_composite(edge)

    # 8) 缩小到 1024
    master = img.resize((CAN, CAN), Image.LANCZOS)
    master.save(os.path.join(OUT, "AppIcon_1024.png"))
    print("saved AppIcon_1024.png")

    # 9) iconset
    iconset = os.path.join(OUT, "AppIcon.iconset")
    os.makedirs(iconset, exist_ok=True)
    pairs = [
        ("icon_16x16.png", 16), ("icon_16x16@2x.png", 32),
        ("icon_32x32.png", 32), ("icon_32x32@2x.png", 64),
        ("icon_128x128.png", 128), ("icon_128x128@2x.png", 256),
        ("icon_256x256.png", 256), ("icon_256x256@2x.png", 512),
        ("icon_512x512.png", 512), ("icon_512x512@2x.png", 1024),
    ]
    for name, sz in pairs:
        master.resize((sz, sz), Image.LANCZOS).save(os.path.join(iconset, name))
    icns = os.path.join(OUT, "AppIcon.icns")
    subprocess.run(["iconutil", "-c", "icns", iconset, "-o", icns], check=True)
    print("saved AppIcon.icns")


if __name__ == "__main__":
    main()
