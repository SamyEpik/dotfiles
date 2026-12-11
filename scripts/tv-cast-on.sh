#!/bin/sh
# Create a 1920x1080 virtual monitor "TV" and put workspace 4 on it, so
# gnome-network-displays can cast workspace 4 at the TV's resolution.
# See ~/workaround.md.
hyprctl monitors -j | grep -q '"name": "TV"' || hyprctl output create headless TV
hyprctl eval 'hl.monitor({ output = "TV", mode = "1920x1080@30", position = "6000x6000", scale = 1 })'
sleep 1
cur=$(hyprctl activeworkspace -j | sed -n 's/^    "id": \([0-9-]*\),$/\1/p' | head -1)
hyprctl eval 'hl.dispatch(hl.dsp.workspace.move({ workspace = 4, monitor = "TV" }))'
hyprctl eval 'hl.dispatch(hl.dsp.focus({ workspace = 4 }))'
[ -n "$cur" ] && [ "$cur" != 4 ] && hyprctl eval "hl.dispatch(hl.dsp.focus({ workspace = $cur }))"
