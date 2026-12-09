#!/bin/sh
# Freeze the screen, select a region with slurp, copy it to the clipboard.
# Freezing keeps transient popups/panels visible while selecting.
set -eu

picker=
cleanup() {
	[ -n "$picker" ] && kill "$picker" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

hyprpicker -r -z -q >/dev/null 2>&1 &
picker=$!
sleep 0.2

geom=$(slurp) || exit 0

grim -g "$geom" - | wl-copy --type image/png
