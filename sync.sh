#!/usr/bin/env bash
# Sinkronisasi konfigurasi aktif ~/.config ke repo myDotfiles-Tide
# Arah: ~/.config -> repo/config
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_SRC="$REPO_DIR/config"
CONFIG_DST="${XDG_CONFIG_HOME:-$HOME/.config}"

DRY_RUN=false
DO_COMMIT=false
DO_PUSH=false

info()  { printf '\n==> %s\n' "$*"; }
warn()  { printf 'Warning: %s\n' "$*" >&2; }
ok()    { printf '[OK] %s\n' "$*"; }
skip()  { printf '[skip] %s\n' "$*"; }

usage() {
    cat <<EOF
Usage: $0 [--dry-run] [--commit] [--push]

Sinkronisasi ~/.config ke repo/config (arah live -> repo).

Opsi:
  --dry-run   Tampilkan perbedaan tanpa menyalin file
  --commit    Buat commit setelah sinkronisasi
  --push      Push ke origin/main setelah commit (implisit --commit)

Contoh:
  $0 --dry-run      # lihat apa saja yang akan berubah
  $0 --commit --push
EOF
    exit 0
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run) DRY_RUN=true ;;
        --commit)  DO_COMMIT=true ;;
        --push)    DO_COMMIT=true; DO_PUSH=true ;;
        -h|--help) usage ;;
        *) warn "Opsi tidak dikenal: $1"; usage ;;
    esac
    shift
done

[[ -d "$CONFIG_SRC" ]] || { echo "Error: folder config/ tidak ditemukan di $REPO_DIR" >&2; exit 1; }

# File yang sengaja diabaikan (generated / binary / machine-specific)
is_ignored() {
    local rel="$1"
    case "$rel" in
        matugen/colors.json|tide-island/colors.json|kitty/matugen-colors.conf) return 0 ;;
        fish/fish_variables) return 0 ;; # internal fish universal variables (machine-specific)
        *.pkg.tar.zst|*.vectorcraft) return 0 ;;
        *) return 1 ;;
    esac
}

# Daftar folder yang di-sinkronkan
SYNC_DIRS=(btop cava fish ghostty gtk-3.0 gtk-4.0 hypr kitty matugen plaza superfile tide-island)

changed=0
new_files=()
to_copy=()

info "Memeriksa perbedaan ~/.config vs repo/config"

for dir in "${SYNC_DIRS[@]}"; do
    [[ -d "$CONFIG_DST/$dir" ]] || continue
    while IFS= read -r -d '' live_file; do
        rel="${live_file#$CONFIG_DST/}"
        repo_file="$CONFIG_SRC/$rel"

        is_ignored "$rel" && continue

        if [[ ! -e "$repo_file" ]]; then
            new_files+=("$rel")
            changed=$((changed + 1))
            continue
        fi

        if ! diff -q "$live_file" "$repo_file" >/dev/null 2>&1; then
            to_copy+=("$rel")
            changed=$((changed + 1))
        fi
    done < <(find "$CONFIG_DST/$dir" -type f -print0 2>/dev/null | sort -z)
done

# File root-level di ~/.config yang juga ada di repo (kdeglobals, mimeapps.list)
ROOT_FILES=(kdeglobals mimeapps.list)
for f in "${ROOT_FILES[@]}"; do
    [[ -f "$CONFIG_DST/$f" ]] || continue
    rel="$f"
    repo_file="$CONFIG_SRC/$rel"
    is_ignored "$rel" && continue
    if [[ ! -e "$repo_file" ]]; then
        new_files+=("$rel")
        changed=$((changed + 1))
    elif ! diff -q "$CONFIG_DST/$f" "$repo_file" >/dev/null 2>&1; then
        to_copy+=("$rel")
        changed=$((changed + 1))
    fi
done

if [[ $changed -eq 0 ]]; then
    info "Tidak ada perbedaan. Repo sudah sinkron dengan ~/.config."
    exit 0
fi

info "Ditemukan $changed file yang berbeda / baru."

if [[ ${#new_files[@]} -gt 0 ]]; then
    info "File baru (belum ada di repo):"
    printf '  + %s\n' "${new_files[@]}"
fi

if [[ ${#to_copy[@]} -gt 0 ]]; then
    info "File yang akan diperbarui:"
    printf '  * %s\n' "${to_copy[@]}"
fi

if $DRY_RUN; then
    info "Mode dry-run selesai. Tidak ada file yang disalin."
    exit 0
fi

info "Menyalin file dari ~/.config ke repo/config..."
for rel in "${new_files[@]}" "${to_copy[@]}"; do
    dst="$CONFIG_SRC/$rel"
    mkdir -p "$(dirname "$dst")"
    if [[ -f "$CONFIG_DST/$rel" ]]; then
        cp -a "$CONFIG_DST/$rel" "$dst"
        ok "Disalin: $rel"
    else
        skip "Tidak ada di ~/.config: $rel"
    fi
done

if $DO_COMMIT; then
    cd "$REPO_DIR"
    git add config/
    if git diff --cached --quiet; then
        info "Tidak ada yang baru untuk di-commit."
    else
        git commit -m "chore: sync config from ~/.config ($(date +%Y-%m-%d %H:%M))"
        ok "Commit dibuat."
    fi

    if $DO_PUSH; then
        info "Push ke origin/main..."
        git push origin main
        ok "Push selesai."
    fi
fi

info "Selesai."