#!/bin/bash

event=/dev/input/by-path/pci-0000:00:15.1-platform-i2c_designware.1-event
readonly event
case "$1" in
    
    "toggle_keyboard") # Toggle virtual keybord
	kb_visible=$(gsettings get org.gnome.desktop.a11y.applications screen-keyboard-enabled)
	readonly kb_visible
	echo $kb_visible
	if [ "$kb_visible" = "false" ]; then
	    gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled true
	else
	    gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled false
	fi
	;;
    
    "lisgd") # Wrapper to start lisgd with correct flags to make it compilation-agnostic.
	     # It reads the second line of watch_tablet.yml to determine device event on which to listen
	lisgd -d "${event}" \
	      -g "3,DU,*,*,R,tablet_util.sh toggle_keyboard" \
	      -g "2,UD,*,*,R,wofi --show=drun -I --style ~/.config/wofi/style.css" \
	      -g "3,UD,*,*,R,/home/nomad/bin/list-window" \
	      -g "2,RL,*,*,R,swaymsg workspace next" \
	      -g "2,LR,*,*,R,swaymsg workspace prev" \
              -g "3,LR,*,*,R,swaymsg move container to workspace next" \
	      -g "3,LR,*,*,R,swaymsg move container to workspace prev"	&
	;;
    
    "tablette-secondaire")
	out=$(swaymsg -t get_outputs | jq -r '.[].model' | grep U4320Q | wc -l)

	# Récupère les sorties actives avec nom + modèle
	outputs=$(swaymsg -t get_outputs -r | jq -r '.[] | select(.active) | "\(.name) \(.model)"')

	# Recherche si un écran correspond au modèle U4320Q
	primary=$(echo "$outputs" | grep "U4320Q" | awk '{print $1}')
	secondary=$(echo "$outputs" | grep -v "U4320Q" | awk '{print $1}')	

	keyboard_connected_blue=$(bluetoothctl devices Connected | grep -e AnnePro2 | wc -l)
	keyboard_connected_usb=$(lsusb | grep -e AnnePro2 | wc -l)
	
	if [ $out -eq 1 ]
	then
	    # tablet mode secondaire
	    /usr/bin/notify-send -i Pictures/ebook_book_tablet_icon_142142.svg ' tablet mode secondaire'
	    swaymsg output "$primary" pos 0 0
	    # Place l'autre écran à (3840,960) s'il existe
	    if [ -n "$secondary" ]; then
		swaymsg output "$secondary" pos 3840 960
	    fi
	    export WAYLAND_DISPLAY=wayland-1
	    waybar -b bar-0 -c ~/.config/waybar/config-tablet-top -s ~/.config/waybar/style/tablet.css &
	    waybar -b bar-1 -c ~/.config/waybar/config-tablet-bot -s ~/.config/waybar/style/tablet.css &
	    gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled false	    
	elif [ $out -eq 0 ] && [ $keyboard_connected_blue -eq 0 ] && [ $keyboard_connected_usb -eq 0 ]
	then
	    # tablet mode
	    /usr/bin/notify-send -i Pictures/ebook_book_tablet_icon_142142.svg ' tablet mode'	    
	    sleep 0.5
	    export WAYLAND_DISPLAY=wayland-1
	    waybar -b bar-0 -c ~/.config/waybar/config-tablet-top -s ~/.config/waybar/style/tablet.css &
	    waybar -b bar-1 -c ~/.config/waybar/config-tablet-bot -s ~/.config/waybar/style/tablet.css &
	    gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled true
	elif [ $out -eq 0 ] 
	then	    
	    if [ $keyboard_connected_blue -gt 0 ] || [ $keyboard_connected_usb -gt 0 ]
	    then
	       # Tablette Mode with Keyboard
	       /usr/bin/notify-send -i Pictures/ebook_book_tablet_icon_142142.svg ' tablet mode with keyboard'	    
	       waybar -b bar-0 -c ~/.config/waybar/config-tablet-top -s ~/.config/waybar/style/tablet.css &
	       waybar -b bar-1 -c ~/.config/waybar/config-tablet-bot -s ~/.config/waybar/style/tablet.css &
	       gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled false
	    fi
	fi
esac
