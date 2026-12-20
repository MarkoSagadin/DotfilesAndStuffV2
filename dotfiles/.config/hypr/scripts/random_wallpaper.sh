#!/bin/bash
# Set a random wallpaper from ~/wallpapers and recolour the desktop from it.

cd ~/wallpapers || exit 1

mapfile -d '' PICS < <(find . -type f \( -name "*.jpg" -o -name "*.jpeg" -o -name "*.png" -o -name "*.gif" \) -print0)

if [ ${#PICS[@]} -eq 0 ]; then
    echo "No wallpapers in ~/wallpapers" >&2
    exit 1
fi

RANDOM_PIC=${PICS[$RANDOM % ${#PICS[@]}]}

echo "$RANDOM_PIC"

# Colour scheme from the wallpaper, without terminal colour sequences
wallust run --skip-sequences "$RANDOM_PIC"

awww img --transition-type wipe --transition-fps 144 --transition-duration 10 "$RANDOM_PIC"

# Reload swaync so it picks up the new colours
swaync-client -rs
