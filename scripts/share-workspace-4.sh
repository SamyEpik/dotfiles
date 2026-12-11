#!/bin/sh
# Replacement screen-share picker for xdg-desktop-portal-hyprland.
# hyprland-share-picker segfaults (2026-11-06), so every screen-share request
# is answered with the virtual "TV" monitor, which holds only workspace 4
# (created by tv-cast-on.sh). "workspace-id:4" can't be used: xdph 1.5.0
# captures workspaces at the laptop screen's size (1920x1200), which breaks
# the 1920x1080 cast. If the TV output doesn't exist, nothing is shared.
# See ~/workaround.md.
printf '[SELECTION]/screen:TV\n'
