#!/usr/bin/env bash
# Install dotfiles myDotfiles-Tide ke ~/.config
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_SRC="$REPO_DIR/config"
CONFIG_DST="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

info() { printf '\n==> %s\n' "$*"; }
warn() { printf 'Warning: %s\n' "$*" >&2; }

[[ -d "$CONFIG_SRC" ]] || { echo "Error: folder config/ tidak ditemukan di $REPO_DIR" >&2; exit 1; }

mkdir -p "$CONFIG_DST"

info "Backup config lama ke $BACKUP_DIR"
for item in "$CONFIG_SRC"/*; do
	name="$(basename "$item")"
	if [[ -e "$CONFIG_DST/$name" ]]; then
		mkdir -p "$BACKUP_DIR"
		cp -a "$CONFIG_DST/$name" "$BACKUP_DIR/"
	fi
done

info "Copy config ke $CONFIG_DST"
cp -a "$CONFIG_SRC/." "$CONFIG_DST/"

# File generated yang sengaja tidak di-commit
mkdir -p "$CONFIG_DST/kitty"
[[ -f "$CONFIG_DST/kitty/matugen-colors.conf" ]] || : > "$CONFIG_DST/kitty/matugen-colors.conf"

info "Generate warna dari wallpaper aktif (matugen)"
wallpaper=""
if command -v awww >/dev/null 2>&1; then
	wallpaper="$(awww query 2>/dev/null | sed -n 's/.*image: //p' | head -n1)"
fi
if [[ -z "$wallpaper" ]] && command -v swww >/dev/null 2>&1; then
	wallpaper="$(swww query 2>/dev/null | sed -n 's/.*image: //p' | head -n1)"
fi

if command -v matugen >/dev/null 2>&1 && [[ -n "$wallpaper" && -f "$wallpaper" ]]; then
	matugen --prefer darkness image "$wallpaper" || warn "matugen gagal, warna belum dibuat"
else
	warn "matugen/wallpaper aktif tidak terdeteksi — jalankan manual: matugen --prefer darkness image <file>"
fi

# KDE / Dolphin
if command -v kwriteconfig6 >/dev/null 2>&1 && [[ -f "$HOME/.local/share/color-schemes/Matugen.colors" ]]; then
	kwriteconfig6 --file kdeglobals --group General --key ColorScheme Matugen || true
fi

# Reload aplikasi
pkill -SIGUSR1 -x kitty 2>/dev/null || true
if command -v systemctl >/dev/null 2>&1 && systemctl --user cat tide-island.service >/dev/null 2>&1; then
	systemctl --user restart tide-island.service 2>/dev/null || true
fi

info "Selesai"
cat <<EOF
Backup : $BACKUP_DIR

Langkah manual:
  - hyprctl reload   (atau logout/login) agar config Hyprland dipakai
  - systemctl --user enable --now tide-island.service
  - Buka ulang kitty/Dolphin agar config baru terpakai
  - Sesuaikan path di ~/.config/hypr/hyprland.conf dan
    ~/.config/tide-island/userconfig.json bila username berbeda
EOF
