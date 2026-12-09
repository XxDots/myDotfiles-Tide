# myDotfiles-Tide

Dotfiles Wayland saya: **Hyprland** + **Tide Island Extended** + theming dinamis **matugen**.

Config ini dipakai sehari-hari di Arch Linux (Hyprland 0.57.x, Wayland). Semua warna
(island, kitty, KDE/Dolphin) di-generate dari wallpaper lewat matugen.

## Isi repo

```
config/
├── hypr/          # Hyprland (config Lua: hyprland.lua + modul)
├── kitty/         # Terminal kitty (include warna matugen)
├── matugen/       # config.toml + template warna (Tide Island, KDE, kitty)
├── tide-island/   # userconfig.json, launcher, shortcut binding
├── btop/          # btop + theme
├── cava/          # shader & theme cava
├── fish/          # config fish
├── ghostty/       # config ghostty
├── plaza/         # settings plaza (AUR helper TUI)
├── superfile/     # config + theme superfile
├── gtk-3.0/       # settings.ini
├── gtk-4.0/       # settings.ini
├── kdeglobals     # ColorScheme=Matugen
└── mimeapps.list
```

File hasil generate **tidak** di-commit (dibuat ulang oleh `matugen` / `install.sh`):

- `~/.config/tide-island/colors.json`
- `~/.config/kitty/matugen-colors.conf`
- `~/.local/share/color-schemes/Matugen.colors`
- `~/.config/matugen/colors.json`

## Requirement

Arch Linux + Wayland.

```bash
# compositor, shell, terminal
sudo pacman -S --needed hyprland quickshell kitty dolphin

# audio
sudo pacman -S --needed pipewire wireplumber pipewire-pulse

# fitur Tide Island & clipboard
sudo pacman -S --needed cliphist wl-clipboard fuzzel slurp grim hyprpicker \
  brightnessctl playerctl cava btop

# theming dinamis
sudo pacman -S --needed matugen awww

# opsional
sudo pacman -S --needed fish ghostty
```

Tide Island Extended (paket binary):

```bash
curl -LO https://github.com/Bimbok/Tide-island-extended/releases/latest/download/tide-island-extended-x86_64.pkg.tar.zst
sudo pacman -U tide-island-extended-x86_64.pkg.tar.zst
```

## Instalasi

```bash
git clone https://github.com/XxDots/myDotfiles-Tide.git
cd myDotfiles-Tide
./install.sh
```

`install.sh` akan:

1. Backup config lama ke `~/.config-backup-<timestamp>/`
2. Copy `config/*` ke `~/.config/`
3. Generate warna dari wallpaper aktif (jika `matugen` + `awww` tersedia)
4. Set KDE color scheme ke `Matugen`
5. Reload kitty (`SIGUSR1`) dan restart service Tide Island

Setelah itu reload compositor:

```bash
hyprctl reload        # atau logout/login
systemctl --user enable --now tide-island.service
```

## Theming (matugen)

`config/matugen/config.toml` mendefinisikan tiga target:

| Template | Output | Dipakai oleh |
|---|---|---|
| `tide-island-colors.json` | `~/.config/tide-island/colors.json` | Island, panel, lockscreen |
| `kde-colors.colors` | `~/.local/share/color-schemes/Matugen.colors` | Dolphin & app KDE |
| `kitty-colors.conf` | `~/.config/kitty/matugen-colors.conf` | kitty (auto reload) |

Generate manual:

```bash
matugen --prefer darkness image ~/Pictures/wallpaper.png
```

`--prefer darkness` wajib saat dijalankan tanpa TTY (mis. dari wallpaper picker),
kalau tidak matugen berhenti karena gambar punya beberapa warna dominan.

Di Tide Island, wallpaper picker memakai Custom Command:

```bash
awww img "$1" --transition-type fade && matugen --prefer darkness image "$1"
```

Jadi sekali ganti wallpaper: island, kitty, dan Dolphin ikut berubah.

## Keybind penting

| Bind | Aksi |
|---|---|
| `SUPER + Space` | Spotlight |
| `SUPER + Tab` | Overview workspace |
| `SUPER + M` | Player / media |
| `SUPER + C` | Control center / calendar |
| `SUPER + P` | Power menu |
| `SUPER + N` | Notification center |
| `SUPER + V` | Clipboard history |
| `SUPER + O` | File shelf |
| `SUPER + slash` | Application launcher |
| `SUPER + G` | System glance |
| `SUPER + R` | Screen recorder |
| `SHIFT + ALT + W` | Wallpaper picker |
| `SUPER + SHIFT + W` | Toggle island |
| `SUPER + ALT + N` | Ganti gaya island / notch |
| `SUPER + ALT + L` | Lockscreen |
| `ALT + Z` | Screenshot (region) |

Daftar lengkap: `config/hypr/keybinds.lua` dan
`config/tide-island/hyprland-shortcuts.conf`.

## Catatan

- Config Hyprland memakai **Lua** (`hyprland.lua` + modul), bukan `hyprland.conf` biasa.
  Butuh Hyprland yang mendukung config Lua (0.57+).
- `hypr/hyprland.conf` meng-`source` file shortcut Tide Island dengan **path absolut**
  (`/home/oreo/...`). Sesuaikan dengan username kamu.
- `hypr/autostart.lua` menjalankan bar Quickshell `qs -n -c oreo`. Config `oreo` tidak
  disertakan di repo ini — hapus/komentari baris itu kalau tidak memakainya.
- `tide-island/userconfig.json` berisi path machine-specific
  (`/home/oreo/Pictures`). Sesuaikan lewat `tide-island-config-app`.
- `kitty.conf` meng-`include matugen-colors.conf`; file itu dibuat oleh
  `install.sh`/matugen. Kalau kosong, kitty tetap memakai warna default.
- Di `keybinds.lua`, `SUPER + C` ter-bind dua kali (control center dan calendar),
  jadi yang aktif adalah calendar. Ganti salah satunya bila perlu.

## Kredit

- [Tide Island Extended](https://github.com/Bimbok/Tide-island-extended) — dynamic island untuk Hyprland/niri
- [Quickshell](https://quickshell.org/) — shell toolkit
- [matugen](https://github.com/InioX/matugen) — Material You color generator
- [swww](https://github.com/LGFae/swww) / awww — wallpaper daemon
