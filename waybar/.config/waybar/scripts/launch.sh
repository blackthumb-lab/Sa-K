#!/bin/bash

pkill waybar
waybar &
waybar -c ~/.config/waybar/lyrics.jsonc -s ~/.config/waybar/lyrics.css >/dev/null 2>&1 &
