#!/bin/sh
# Clipboard history picker: cliphist + fuzzel
# Usage: clipboard.sh [copy|delete]

set -eu

mode=${1:-copy}

case "$mode" in
	delete)
		prompt="Hapus clipboard: "
		;;
	*)
		prompt="Clipboard: "
		;;
esac

selection=$(
	cliphist list |
		fuzzel --dmenu --no-sort --prompt "$prompt" --width 70 --lines 15
) || exit 0

[ -n "$selection" ] || exit 0

if [ "$mode" = "delete" ]; then
	printf '%s\n' "$selection" | cliphist delete
else
	printf '%s\n' "$selection" | cliphist decode | wl-copy
fi
