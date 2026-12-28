#!/bin/bash

IMAGE_URL="https://soggy.cat/img/soggycat.jpg"
JPG_PATH="$HOME/Pictures/soggy_wallpaper.jpg"

# Download the .jpg image
curl -sL "$IMAGE_URL" -o "$JPG_PATH"

# Detect the desktop environment and apply the wallpaper
case "$XDG_CURRENT_DESKTOP" in
    *GNOME*|*Ubuntu*)
        gsettings set org.gnome.desktop.background picture-uri "file://$JPG_PATH"
        if gsettings writable org.gnome.desktop.background picture-uri-dark &> /dev/null; then
            gsettings set org.gnome.desktop.background picture-uri-dark "file://$JPG_PATH"
        fi
        ;;
    *KDE*)
        plasma-apply-wallpaperimage "$JPG_PATH"
        ;;
    *XFCE*)
        xfconf-query -c xfce4-desktop -p /backdrop/screen0/monitor0/workspace0/last-image -s "$JPG_PATH"
        ;;
    *Cinnamon*)
        gsettings set org.cinnamon.desktop.background picture-uri "file://$JPG_PATH"
        ;;
    *MATE*)
        gsettings set org.mate.background picture-filename "$JPG_PATH"
        ;;
    *)
        if command -v feh &> /dev/null; then
            feh --bg-fill "$JPG_PATH"
        else
            echo "Unsupported desktop environment: $XDG_CURRENT_DESKTOP"
            exit 1
        fi
        ;;
esac
