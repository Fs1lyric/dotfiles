#!/bin/sh
# The line being sung (synced lyrics) or "artist - title", lowercase, for the lock screen.
# Prints nothing when nothing plays.
line=$("$HOME/.local/bin/lyric-lyrics" now 2>/dev/null)
[ -n "$line" ] && { echo "$line"; exit; }
playerctl metadata --format '{{ lc(artist) }} - {{ lc(title) }}' 2>/dev/null
