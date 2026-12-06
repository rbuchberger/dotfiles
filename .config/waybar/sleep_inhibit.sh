#!/bin/sh
# Waybar toggle for sleep-inhibit.service. Usage: sleep_inhibit.sh [toggle]
unit=sleep-inhibit.service

if [ "${1:-}" = toggle ]; then
	if systemctl --user is-active --quiet "$unit"; then
		systemctl --user stop "$unit"
	else
		systemctl --user start "$unit"
	fi
	pkill --signal RTMIN+9 --exact waybar
	exit
fi

if systemctl --user is-active --quiet "$unit"; then
	echo '{"text": "on", "alt": "activated", "class": "activated"}'
else
	echo '{"text": "off", "alt": "deactivated", "class": "deactivated"}'
fi
