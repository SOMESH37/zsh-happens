#!/bin/sh
# Reload the extension's feature modules without logging out.
uuid=local-tweaks@style.local
gnome-extensions disable "$uuid" && gnome-extensions enable "$uuid" && echo "reloaded $uuid"
