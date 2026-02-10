# A.HamOS ISO Build

Builds a custom Ubuntu 24.04 Noble live ISO with A.HamOS branding and KDE Plasma.

## Requirements

- **Ubuntu 24.04** or **Ubuntu 22.04** (or WSL2 with Ubuntu)
- Root/sudo access
- ~15–20 GB free disk space
- Internet connection

## Quick Build (Linux / WSL)

```bash
# From HamOS repo root
sudo bash scripts/iso/build-iso.sh
```

## Quick Build (Windows via WSL)

1. Install WSL: `wsl --install`
2. Install Ubuntu from Microsoft Store
3. Open Ubuntu terminal
4. Mount your HamOS folder (e.g. `cd /mnt/c/Users/YourName/Desktop/HamOS`)
5. Run: `sudo bash scripts/iso/build-iso.sh`

Output: `output/amos-live-amd64.iso`

## What It Does

1. Installs `live-build`, `debootstrap`, and related packages
2. Runs `lb config` with Ubuntu Noble + KDE Plasma
3. Applies A.HamOS branding (os-release, login banner)
4. Runs `lb build` (30–60+ minutes)
5. Copies the ISO to `output/amos-live-amd64.iso`

## Config Layout

```
scripts/iso/
  live-build-config/          # live-build config
    auto/config               # lb config script
    config/
      package-lists/          # Packages to install
      includes.chroot_after_packages/  # Custom files (os-release etc.)
      hooks/normal/           # Chroot hooks
  build-iso.sh                # Main build script
```

## Testing the ISO

1. Use a VM: VirtualBox, QEMU, or Hyper-V
2. Create a new VM, attach `amos-live-amd64.iso` as optical drive
3. Boot and select "Try or Install A.HamOS"
4. Or use `dd` or Rufus to write to USB for bare-metal boot

## Clean Rebuild

```bash
rm -rf output/iso-build
sudo bash scripts/iso/build-iso.sh
```
