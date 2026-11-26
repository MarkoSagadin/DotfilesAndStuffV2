#! /usr/bin/env bash

# Run the battery notification script every 5 minutes.
# Note: this replaces the whole user crontab.
echo "*/5 * * * * ~/.config/hypr/scripts/battery_alert.sh" | crontab -
