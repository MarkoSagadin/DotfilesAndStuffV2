#!/usr/bin/env bash
# Turn the screen on, but only if it is actually off.
# On this AMD (Barcelo) laptop, "dpms on" power-cycles the panel even when it's
# already on (visible off/on flicker, "amdgpu ... DMCUB error"), so hypridle
# must not send it blindly.
if hyprctl monitors -j | jq -e 'any(.[]; .dpmsStatus == false)' >/dev/null; then
    hyprctl dispatch 'hl.dsp.dpms("on")'
fi
