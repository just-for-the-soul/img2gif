# img2gif — Glitch-Zoom GIF Maker

🎞️ A bash script that turns any image into a hypnotic looping GIF with zoom pulse, rotation, and chromatic aberration effects.

## Features

- 🔄 **Zoom pulse** — smooth breathing/pulsing zoom effect
- 🎠 **Rotation wobble** — gentle oscillating rotation
- 🌈 **Chromatic aberration** — RGB channel split for that glitch aesthetic
- ⚡ **Fast** — uses Pillow (Python) for frame generation
- 🎛️ **Fully configurable** — all effects via CLI arguments

## Requirements

```bash
pip install Pillow
```

## Usage

```bash
./make_gif.sh <image> [output] [width] [duration] [zoom] [rot_speed] [rgb_shift]
```

| Argument | Default | Description |
|---|---|---|
| `image` | *(required)* | Input image path |
| `output` | `<name>_gif.gif` | Output GIF path |
| `width` | `400` | Output width in pixels |
| `duration` | `3` | Duration in seconds |
| `zoom` | `0.3` | Zoom pulse strength |
| `rot_speed` | `10` | Rotation amplitude (±degrees) |
| `rgb_shift` | `3` | Chromatic aberration strength (px) |

## Examples

```bash
# Default settings
./make_gif.sh photo.png

# High quality with strong effects
./make_gif.sh photo.png output.gif 800 5 0.5 20 8

# Subtle & small
./make_gif.sh photo.png subtle.gif 300 2 0.15 5 1

# Instagram-friendly square crop (pre-crop yourself)
./make_gif.sh square.png ig.gif 500 4 0.4 15 5
```

## How It Works

1. Input image is resized to target width
2. For each frame:
   - Center-crop based on zoom factor → resize back (zoom pulse)
   - Rotate by oscillating angle
   - Split RGB channels and offset red/blue (chromatic aberration)
3. All frames assembled into an optimized looping GIF

## License

MIT
