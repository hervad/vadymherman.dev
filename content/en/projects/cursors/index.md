---
title: "Cursors for Windows 11"
description: "Six free cursor themes, rendered from the original artwork so they stay sharp at every display scale and pointer size."
weight: 1
featured: true
layout: cursors
build:
  publishResources: false   # only the resized pictures go online, not the source PNGs
featuredAlt: "Rows of Capitaine cursors in blue, red, green, amber and purple on a dark background"
themes:
  - name: "Capitaine"
    image: capitaine.png
    alt: "All 18 Capitaine variants, one per row, on a dark and a light background"
    desc: "Inspired by macOS. 18 variants, including Nord, Gruvbox, Dracula, Catppuccin and Tokyo Night."
    repo: capitaine-cursors-w11-hidpi
    by: "Keefer Rourke; some palettes by sainnhe"
    source: "https://github.com/keeferrourke/capitaine-cursors"
    license: "LGPL-3.0-or-later"
  - name: "Comix"
    image: comix.png
    alt: "Comix cursors in black, blue, green, orange, red and white"
    desc: "Bold comic-book shapes. 48 variants: six colours, regular or slim, translucent or solid, right- or left-handed."
    repo: comix-cursors-w11-hidpi
    by: "Jens Luetkens, Ben Finney and contributors"
    source: "https://gitlab.com/limitland/comixcursors"
    license: "GPL-3.0-or-later"
  - name: "Future"
    image: future.png
    alt: "Future cursors with amber, cyan and grey accents on a dark background"
    desc: "White arrows with a honeycomb spinner, in Amber, Cyan and Dark."
    repo: future-cursors-w11-hidpi
    by: "yeyushengfan258"
    source: "https://github.com/yeyushengfan258/Future-cursors"
    license: "GPL-3.0"
  - name: "Material"
    image: material.png
    alt: "Material cursors in blue grey, dark and light"
    desc: "Flat, rounded shapes in Blue Grey, Dark and Light."
    repo: material-cursors-w11-hidpi
    by: "Alexey Varfolomeev (varlesh)"
    source: "https://github.com/varlesh/material-cursors"
    license: "GPL-2.0"
  - name: "Polar"
    image: polar.png
    alt: "Polar cursors on a light and a dark background, with orange, blue and green spinners"
    desc: "A classic white set. Choose an orange, blue or green spinner."
    repo: polar-cursors-w11-hidpi
    by: "Eric Matthews (ECHM)"
    source: "https://www.gnome-look.org/p/999968"
    license: "GPL-2.0-or-later"
  - name: "Layan Gold"
    image: layan.png
    alt: "Layan Gold cursors on a light and a dark background"
    desc: "Drop-shaped pointers in warm gold."
    repo: layan-gold-cursors-w11-hidpi
    by: "vinceliuice, based on Capitaine by Keefer Rourke"
    source: "https://github.com/vinceliuice/Layan-cursors"
    license: "GPL-3.0"
---

## How to install {#install}

1. Download the zip for the variant you like and extract it.
2. Right-click `install.inf` and choose **Install**. On Windows 11 it is under **Show more options**.
3. Press Win + R, run `main.cpl`, and pick the theme on the **Pointers** tab.

## Why they stay sharp {#sharp}

Windows looks inside a cursor file for a picture of one exact size. If that size is missing, it
stretches the nearest one, and the cursor turns blurry.

The size it wants is your pointer size multiplied by a factor for your display scale. I measured that
factor on Windows 11 at 100% and 150%:

| Display scale | Pointer size 1 | Size 2 | Size 3 |
| --- | --- | --- | --- |
| 100–149% | 32 px | 48 px | 64 px |
| 150–199% | 48 px | 72 px | 96 px |

So every still cursor here contains each size Windows can ask for, drawn from the original vector
artwork instead of enlarged. For scales of 200% and more, I continued the same pattern without
measuring it. At 125% and 175% Windows does some stretching of its own, so a little softness remains.

The tool that builds them is [on GitHub](https://github.com/hervad/w11-cursor-toolkit).
