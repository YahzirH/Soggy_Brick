#!/bin/bash

IMAGE_URL="https://soggy.cat/static/ssoggycat/main/images/soggycat.webp"
WEBP_PATH="$HOME/Pictures/soggy_wallpaper.webp"
JPG_PATH="$HOME/Pictures/soggy_wallpaper.jpg"
BIN_DIR="$HOME/.local/bin"

# Ensure ~/.local/bin exists and is in PATH for this session
mkdir -p "$BIN_DIR"
export PATH="$BIN_DIR:$PATH"

# Download static FFmpeg binary into ~/.local/bin if missing 
if ! command -v ffmpeg &> /dev/null; then
    echo "Downloading standalone ffmpeg..."
    ARCH=$(uname -m)
    if [ "$ARCH" = "x86_64" ]; then
        FFMPEG_URL="https://github.com"
    elif [ "$ARCH" = "aarch64" ] || [ "$ARCH" = "arm64" ]; then
        FFMPEG_URL="https://github.com"
    else
        echo "Unsupported CPU architecture: $ARCH"
        exit 1
    fi

    TMP_TAR="/tmp/ffmpeg-static.tar.xz"
    curl -sL "$FFMPEG_URL" -o "$TMP_TAR"
    tar -xf "$TMP_TAR" --wildcards --no-anchored '*/bin/ffmpeg' --strip-components=2 -C "$BIN_DIR"
    chmod +x "$BIN_DIR/ffmpeg"
    rm -f "$TMP_TAR"
fi

# Download the .webp image
curl -sL "$IMAGE_URL" -o "$WEBP_PATH"

# Convert .webp to .jpg and clean up temp file
ffmpeg -y -i "$WEBP_PATH" "$JPG_PATH" -loglevel quiet
rm -f "$WEBP_PATH"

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

