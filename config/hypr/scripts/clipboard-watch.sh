#!/bin/sh
# Start cliphist watchers once per session (idempotent).

if ! pgrep -f '[w]l-paste --watch cliphist store' >/dev/null; then
	wl-paste --watch cliphist store &
fi

if ! pgrep -f '[w]l-paste --type image --watch cliphist store' >/dev/null; then
	wl-paste --type image --watch cliphist store &
fi

# Keep this process (and thus the watchers) alive for the session.
wait
