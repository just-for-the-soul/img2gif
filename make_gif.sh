#!/bin/bash
# glitch-zoom GIF maker — flexible & configurable
# Usage: ./make_gif.sh <image> [output] [width] [duration_sec] [zoom_strength] [rot_speed] [rgb_shift]

INPUT="${1:?Usage: $0 <image_path> [output] [width] [duration_sec] [zoom] [rot_speed] [rgb_shift]}"

# Defaults
DEF_OUTPUT="${INPUT%.*}_gif.gif"
DEF_SCALE=400
DEF_DURATION=3
DEF_ZOOM=0.3
DEF_ROT=10
DEF_RGB=3

OUTPUT="${2:-$DEF_OUTPUT}"
SCALE="${3:-$DEF_SCALE}"
DURATION="${4:-$DEF_DURATION}"
ZOOM="${5:-$DEF_ZOOM}"
ROT="${6:-$DEF_ROT}"
RGB="${7:-$DEF_RGB}"

FPS=20
FRAMES=$((DURATION * FPS))

echo "┌──────────────────────────────────────┐"
echo "│  🎞️  Glitch-Zoom GIF Maker          │"
echo "├──────────────────────────────────────┤"
echo "│  Input:    $INPUT"
echo "│  Output:   $OUTPUT"
echo "│  Width:    ${SCALE}px"
echo "│  Duration: ${DURATION}s ($FRAMES frames @ ${FPS}fps)"
echo "│  Zoom:     $ZOOM"
echo "│  Rotation: ±${ROT}°"
echo "│  RGB shift: ±${RGB}px"
echo "└──────────────────────────────────────┘"

python3 << PYEOF
from PIL import Image, ImageChops
import math, os

INPUT    = os.path.expanduser("$INPUT")
OUTPUT   = os.path.expanduser("$OUTPUT")
SCALE    = int($SCALE)
DURATION = float("$DURATION")
ZOOM     = float("$ZOOM")
ROT      = float("$ROT")
RGB      = int($RGB)
FPS      = int($FPS)
FRAMES   = int($FRAMES)

if not os.path.isfile(INPUT):
    print(f"Error: file not found: {INPUT}")
    exit(1)

img = Image.open(INPUT).convert("RGBA")
w, h = img.size
img_small = img.resize((SCALE, int(h * SCALE / w)), Image.LANCZOS)
sw, sh = img_small.size
target_size = (sw, sh)

frames = []
for i in range(FRAMES):
    t = i / FRAMES
    zoom = 1.0 + ZOOM * math.sin(t * 2 * math.pi)
    rot = ROT * math.sin(t * 4 * math.pi)
    shift = int(RGB * math.sin(t * 6 * math.pi))

    zw = int(sw / zoom)
    zh = int(sh / zoom)
    left = (sw - zw) // 2
    top = (sh - zh) // 2
    frame = img_small.crop((left, top, left + zw, top + zh)).resize(target_size, Image.LANCZOS)

    frame = frame.rotate(rot, resample=Image.BICUBIC, expand=False, fillcolor=(0, 0, 0, 0))

    r, g, b, a = frame.split()
    if shift > 0:
        r = ImageChops.offset(r, shift, 0)
        b = ImageChops.offset(b, -shift, 0)
    elif shift < 0:
        r = ImageChops.offset(r, shift, 0)
        b = ImageChops.offset(b, -shift, 0)
    frame = Image.merge("RGBA", (r, g, b, a))

    composite = Image.new("RGBA", target_size, (0, 0, 0, 0))
    composite = Image.alpha_composite(composite, frame)
    p_img = composite.convert("RGB").convert("P", palette=Image.ADAPTIVE, colors=256)
    frames.append(p_img)

    if (i + 1) % 10 == 0 or i == FRAMES - 1:
        print(f"  Frame {i+1}/{FRAMES}")

frames[0].save(
    OUTPUT,
    save_all=True,
    append_images=frames[1:],
    duration=int(1000 / FPS),
    loop=0,
    optimize=True,
    disposal=2,
)
print(f"\n✅ Done! {os.path.getsize(OUTPUT):,} bytes, {len(frames)} frames")
PYEOF
