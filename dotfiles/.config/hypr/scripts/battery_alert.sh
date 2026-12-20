#!/usr/bin/env bash

# Send a notification if the laptop battery is either low
# or is fully charged. Run by power_monitor.sh.

# Battery percentage at which to notify
LOW_LEVEL=30
CRITICAL_LEVEL=15
BATTERY_LEVEL=$(cat /sys/class/power_supply/BAT0/capacity)
# Adwaita symbolic icons (recoloured to match the notification); they come in 10% steps
LEVEL_ICON="battery-level-$((BATTERY_LEVEL / 10 * 10))-symbolic"
if [ "$(cat /sys/class/power_supply/BAT0/status)" = "Discharging" ]; then
	BATTERY_DISCHARGING=1
else
	BATTERY_DISCHARGING=0
fi

# Use files to store whether we've shown a notification or not (to prevent multiple notifications)
LOW_FILE=/tmp/batterylow
CRITICAL_FILE=/tmp/batterycritical
FULL_FILE=/tmp/batteryfull

# Reset notifications if the computer is charging/discharging
if [ "$BATTERY_DISCHARGING" -eq 1 ]; then
	rm -f $FULL_FILE
else
	rm -f $LOW_FILE $CRITICAL_FILE
fi

# Only mark a notification as shown if it was actually sent, so a failed one is
# retried on the next run.
if [ "$BATTERY_LEVEL" -gt 95 ] && [ "$BATTERY_DISCHARGING" -eq 0 ] && [ ! -f $FULL_FILE ]; then
	# If the battery is charging and is full (and has not shown notification yet)
	notify-send -a "System" -i battery-level-100-charged-symbolic "Battery full" \
		"Battery level is ${BATTERY_LEVEL}%" &&
		touch $FULL_FILE

elif [ "$BATTERY_LEVEL" -le $CRITICAL_LEVEL ] && [ "$BATTERY_DISCHARGING" -eq 1 ] && [ ! -f $CRITICAL_FILE ]; then
	# If the battery is critical and is not charging (and has not shown notification yet)
	notify-send -a "System" -u critical -i battery-caution-symbolic "Critical battery level" \
		"${BATTERY_LEVEL}% of battery remaining." &&
		touch $CRITICAL_FILE $LOW_FILE

elif [ "$BATTERY_LEVEL" -le $LOW_LEVEL ] && [ "$BATTERY_DISCHARGING" -eq 1 ] && [ ! -f $LOW_FILE ]; then
	# If the battery is low and is not charging (and has not shown notification yet)
	notify-send -a "System" -i "$LEVEL_ICON" "Low battery level" \
		"${BATTERY_LEVEL}% of battery remaining." &&
		touch $LOW_FILE
fi
