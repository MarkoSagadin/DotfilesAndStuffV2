#!/usr/bin/env bash
# Charger and battery notifications, run as the logged-in user by
# power-monitor.service (systemd user service, no root and no cron needed).
#
# Watches power supply events: when the charger is plugged in or out, runs
# power_notification.sh. Low/critical/full battery checks (battery_alert.sh)
# run on every event and at least every 2 minutes, because not every laptop
# sends an event for each battery percent.

scripts="$(dirname "$(realpath "$0")")"

# State of the charger ("Mains" power supply, e.g. /sys/class/power_supply/AC)
charger_online() {
    local supply
    for supply in /sys/class/power_supply/*; do
        if [ "$(cat "$supply/type" 2>/dev/null)" = "Mains" ]; then
            cat "$supply/online"
            return
        fi
    done
    echo 0
}

last=$(charger_online)
"$scripts/battery_alert.sh"

udevadm monitor --udev --subsystem-match=power_supply | while true; do
    if read -r -t 120 _; then
        # Several lines arrive per event; let the burst finish, then drop it
        sleep 0.5
        while read -r -t 0.1 _; do :; done

        now=$(charger_online)
        if [ "$now" != "$last" ]; then
            if [ "$now" = 1 ]; then
                "$scripts/power_notification.sh" plugged
                # Above battery_alert.sh's "full" level, the plug notification
                # (which shows the level) is enough: mark "Battery full" as shown
                if [ "$(cat /sys/class/power_supply/BAT0/capacity)" -gt 95 ]; then
                    touch /tmp/batteryfull # FULL_FILE in battery_alert.sh
                fi
            else
                "$scripts/power_notification.sh" unplugged
            fi
            last=$now
        fi
    elif [ $? -le 128 ]; then
        exit 1 # udevadm stopped; systemd restarts the service
    fi
    "$scripts/battery_alert.sh"
done
