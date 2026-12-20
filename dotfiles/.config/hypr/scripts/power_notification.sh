#!/usr/bin/env bash

# Charger plugged/unplugged notification with sound. Run by power_monitor.sh
# with "plugged" or "unplugged".

# Adwaita symbolic icons (recoloured to match the notification) in 10% steps
LEVEL=$(cat /sys/class/power_supply/BAT0/capacity)
STEP=$((LEVEL / 10 * 10))

if [[ "$1" == "plugged" ]]; then
	SOUND_FILE="power-plug"
	ICON="battery-level-${STEP}-charging-symbolic"
	[[ $STEP -eq 100 ]] && ICON="battery-level-100-charged-symbolic" # no 100-charging icon
	MESSAGE="Charger plugged in, battery at ${LEVEL}%"
else
	SOUND_FILE="power-unplug"
	ICON="battery-level-${STEP}-symbolic"
	MESSAGE="Charger unplugged, battery at ${LEVEL}%"
fi

notify-send -a "System" -i "$ICON" "Power" "$MESSAGE"

pw-play "/usr/share/sounds/freedesktop/stereo/$SOUND_FILE.oga" >/dev/null 2>&1
