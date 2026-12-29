#!/bin/bash

# Get distro and version
os_id=$(lsb_release -s -i)  # e.g. Ubuntu
os_release=$(lsb_release -s -r) # e.g. 26.04

# Declare installation packages
hyprland="hyprland hyprland-qtutils hypridle hyprlock hyprpaper hyprpolkitagent hyprpicker"
audio="pipewire pipewire-pulse pipewire-alsa pipewire-audio pavucontrol"
wayland_utilities_and_tools="waybar wofi swayosd wlsunset brightnessctl playerctl wl-clipboard uwsm"
misc="kitty gnome-terminal fonts-font-awesome jq git ubuntu-wallpapers bluetooth network-manager-iwd power-profiles-daemon"

# Check if host has compatible distro and version
if [ $os_id == "Ubuntu" ] && [ $os_release == "26.04" ]; then
    echo "Verified, host: $os_id $os_release."
else
    echo "STOPPED: You are using, $os_id version $os_release"
    exit
fi

# Install declared packages
sudo apt install -y $hyprland \
                    $audio \
                    $wayland_utilities_and_tools \
                    $misc

# Disable services from starting with systemd
sudo systemctl --global disable waybar.service hyprpaper.service wpa_supplicant.service
sudo systemctl disable systemd-networkd.service && sudo systemctl mask systemd-networkd.service