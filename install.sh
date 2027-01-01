#!/bin/bash

# Get distro and version
os_id=$(lsb_release -s -i)  # e.g. Ubuntu
os_release=$(lsb_release -s -r) # e.g. 26.04

# Declare installation packages
hyprland="hyprland hyprland-qtutils hypridle hyprlock hyprpaper hyprpolkitagent hyprpicker"
audio="pipewire pipewire-pulse pipewire-alsa pipewire-audio pavucontrol"
wayland_utilities_and_tools="waybar wofi swayosd wlsunset brightnessctl playerctl wl-clipboard uwsm"
misc="kitty gnome-terminal fonts-font-awesome jq git ubuntu-wallpapers bluetooth network-manager network-manager-iwd power-profiles-daemon"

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

## Disable services from starting with systemd

# Disable for all users. We enable these manually with the start of hyprland
sudo systemctl --global disable waybar.service \
                                hyprpaper.service

# We use NetworkManager and iwd instead of networkd and wpa_supplicant 
sudo systemctl disable systemd-networkd.service \
                       systemd-networkd.socket \
                       wpa_supplicant.service

 # Mask the service and socket, no one should be able to start this service file                       
sudo systemctl mask systemd-networkd.service \
                    systemd-networkd.socket

# Disable systemd-networkd wait online service, because of stalling boot
sudo systemctl disable systemd-networkd-wait-online.service && \
sudo systemctl mask systemd-networkd-wait-online.service

# Lets remove all netplan config files and create a new one for NetworkManager
sudo rm /etc/netplan/* && \
sudo netplan set --origin-hint network-manager renderer=NetworkManager && \
sudo netplan apply