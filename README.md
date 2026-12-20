# DotfilesAndStuffV2

## Intro

This repository contains two categories of files:

- Various dotfiles with my personal configuration for vim, neovim, tmux,
  Ghostty, zsh and others.
- Several installation scripts that are suitable for Ubuntu and Manjaro Linux
  distributions. Scripts are meant to make development machine bring up process
  easier. Scripts are separated in several different files, offering programmer
  several different layers of installed packages. What you don't need you don't
  install.

## New machine setup

1. Clone the repository anywhere and link the dotfiles:

   ```bash
   git clone https://github.com/MarkoSagadin/DotfilesAndStuffV2.git
   ./DotfilesAndStuffV2/dotfiles/place_dots.sh
   ```

2. Run the install scripts in order, from their folder (they prompt for the sudo
   password):

   ```bash
   cd DotfilesAndStuffV2/installation_scripts
   ./0_base_system_packages.sh       # build tools, Go, Rust, Node, LLVM, Lua, AI CLIs, zram
   ./1_terminal_setup.sh             # zsh (default shell), tmux, herdr, Ghostty, fonts, CLI tools
   ./2_install_neovim.sh             # latest Neovim release, tree-sitter CLI
   ./4_desktop_apps.sh               # optional: Spotify
   ```

3. If you want Hyprland:

   ```bash
   ./3_hyprland_for_ubuntu_26_04.sh  # Hyprland (via hyprbuntu), waybar, swaync, rofi, wallust
   ```

4. Create `~/.gitconfig-local` (see [Git](#git)).

5. Set up the wallpapers (see [Wallpapers](#wallpapers)).

6. Reboot and log in to the "Hyprland (uwsm)" session.

## Git

`~/.gitconfig` is linked to this repo and holds no personal data. It includes
`~/.gitconfig-local`, which is not in the repo. Log in with `gh auth login` and
`glab auth login`, then create it:

```ini
[user]
    name = Your Name
    email = you@example.com
[credential "https://github.com"]
    helper =
    helper = !gh auth git-credential
[credential "https://gitlab.com"]
    helper =
    helper = !glab auth git-credential
```

## Wallpapers

hyprlock and the wallpaper switcher (waybar button, and every 30 minutes) read
`~/wallpapers`. You can get my collection from
[Wallpapers](https://github.com/MarkoSagadin/Wallpapers) or setup your own:

```bash
git clone https://github.com/MarkoSagadin/Wallpapers.git
cd Wallpapers && ./place.sh   # links ~/wallpapers
```

## Optional

- **Swap y and z** in the US layout, to match the Slovenian QWERTZ layout:
  `installation_scripts/support_scripts/swap_yz_keys.sh`.
- **nwg-displays**, a GUI for monitor layouts:
  `installation_scripts/support_scripts/install_nwg_displ.sh`.
- **GitHub notifications** as desktop notifications,
  `~/.config/hypr/scripts/github_notifications.sh`:
  1. Log in to every GitHub host you want notifications from: `gh auth login`
     (add `--hostname big.corp.org` for GitHub Enterprise).
  2. Create `~/github_hostnames.sh`:

     ```bash
     export GITHUB_HOSTNAMES=("github.com")
     ```

  3. Run it every minute with cron (`crontab -e`):

     ```text
     * * * * * bash ~/.config/hypr/scripts/github_notifications.sh
     ```

## Machine-specific setup

Only for the hardware it is written for:

- NVIDIA: script 3 installs the proprietary driver when it finds an NVIDIA GPU.
  If the screen is corrupted after waking from suspend, add
  `nvidia.NVreg_PreserveVideoMemoryAllocations=1` to the kernel command line.
- `installation_scripts/machine_specific/61-gpu-alias.rules`: stable
  `/dev/dri/amdgpu` and `/dev/dri/nvidiagpu` names for `AQ_DRM_DEVICES` on an
  AMD + NVIDIA laptop. Instructions are in the file.
- Kernel command line that worked on the HP Omen (AMD + NVIDIA), in
  `GRUB_CMDLINE_LINUX_DEFAULT` in `/etc/default/grub`, then `sudo update-grub`:

  ```text
  quiet nvidia-drm.modeset=1 acpi_osi='Windows 2020' acpi_backlight=vendor udev.log_priority=3 loglevel=3 amd_iommu=off
  ```
