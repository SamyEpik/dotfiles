#!/bin/sh
# Lid switch handler for Hyprland (bound in categories/keybinds.lua).
# Sleep on lid close is handled by systemd-logind, not here.
#
#   lid.sh close  -> if an external monitor is connected (clamshell mode),
#                    turn off the laptop panel
#   lid.sh open   -> turn the laptop panel back on, if it is off
#
# The virtual "TV" monitor (tv-cast-on.sh) does not count as external.

PANEL="eDP-1"

case "$1" in
close)
    external=$(hyprctl monitors -j | jq --arg p "$PANEL" '[.[] | select(.name != $p and .name != "TV")] | length')
    if [ "$external" -gt 0 ]; then
        hyprctl eval "hl.monitor({ output = \"$PANEL\", disabled = true })"
    fi
    ;;
open)
    disabled=$(hyprctl monitors all -j | jq --arg p "$PANEL" '.[] | select(.name == $p) | .disabled')
    # reload re-applies categories/monitors.lua, which enables the panel again
    if [ "$disabled" = "true" ]; then
        hyprctl reload
    fi
    ;;
*)
    echo "usage: $0 close|open" >&2
    exit 1
    ;;
esac
