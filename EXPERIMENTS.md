# JuliOS Experiments

Use this file to record what we tried, what broke, and what we learned.

## Experiment Template

```md
## YYYY-MM-DD - Title

Goal:

Result:

Commands:

Notes:

Decision impact:
```

## 2026-05-14 - First aarch64 ISO Build On Apple Silicon

Goal:

Build the first JuliOS live ISO for Apple Silicon using Docker and Alpine `mkimage`.

Result:

Success. Generated `out/alpine-julios-v3.20-aarch64.iso`.

Commands:

```sh
./scripts/build-in-docker.sh
```

Notes:

- Host architecture is `arm64`, so the default JuliOS build target is `aarch64`.
- Docker image tags use `3.20`, while Alpine repositories use `v3.20`.
- Alpine `aports` branch is `3.20-stable`, not `v3.20`.
- `syslinux` is x86-only and must not be required for `aarch64`.
- `mtools` is required for EFI ISO generation.
- `abuild-keygen -i` failed in Docker because `doas` was blocked; generating a key and copying the public key manually worked.
- The generated ISO is approximately 359 MB.

Decision impact:

Keep `aarch64` as the first-class local development target on Apple Silicon. Keep x86_64 support as a later compatibility target.

## 2026-05-14 - QEMU Boot And Live System Validation

Goal:

Boot JuliOS on Apple Silicon with QEMU and validate the live user experience.

Result:

Success. The ISO boots to `julios login:` on QEMU `aarch64`.

Validated:

- Hostname is `julios`.
- OpenRC startup reaches login.
- `local` service starts successfully.
- User `julios` exists and can log in without a password.
- `/home/julios` is usable.
- Network comes up with DHCP on `eth0`.
- MOTD displays the JuliOS banner.
- Verified tools: `node`, `npm`, `nmap`, `ffuf`, `http`, `nikto.pl`, `curl`.
- `~/projects/audit-notes.md` exists.

Commands:

```sh
./scripts/build-in-docker.sh
SECONDS_TO_RUN=85 ./scripts/smoke-boot-qemu.sh out/alpine-julios-v3.20-aarch64.iso
HEADLESS=1 ./scripts/run-qemu.sh out/alpine-julios-v3.20-aarch64.iso
```

Notes:

- QEMU firmware prints some expected EFI probing noise before GRUB, including failed attempts to load non-ARM boot images. The ARM64 GRUB entry boots correctly afterward.
- Alpine mounts the ISO as `/media/vda` under QEMU. Letting Alpine auto-detect `julios.apkovl.tar.gz` is more robust than hardcoding `apkovl=`.
- The overlay root directory must be `0755`; otherwise non-root login cannot traverse `/`.
- `/etc/apk/world` in the overlay must include the full desired package set, otherwise only `alpine-base` is installed into the live root.

Decision impact:

The first usable JuliOS target is now `aarch64` live ISO for Apple Silicon/QEMU/UTM.

## 2026-05-16 - Graphical QEMU Rootfs VM

Goal:

Make JuliOS visually usable on Apple Silicon with a graphical desktop, while keeping the system focused on web development and authorized web auditing.

Result:

Success. Generated a preinstalled QEMU root filesystem and booted into XFCE with a dark terminal opened automatically.

Validated:

- QEMU boots `out/julios-rootfs.ext4` with `out/julios-vmlinuz-lts` and `out/julios-initramfs-lts`.
- XFCE starts with virtio-gpu.
- User `julios` can SSH into the VM with password `julios`.
- Verified tools: Node.js, npm, nmap, ffuf, httpie, nikto, Firefox.
- Captured a QEMU screenshot showing the terminal inside XFCE.

Commands:

```sh
./scripts/build-qemu-rootfs.sh
MONITOR_SOCKET=/tmp/julios-qemu-monitor.sock ./scripts/run-qemu-rootfs.sh out/julios-rootfs.ext4
```

Notes:

- The graphical live ISO approach was fragile because Alpine live mode installs packages at boot into tmpfs.
- LightDM started but did not launch Xorg because `elogind` did not see a usable graphical seat under the minimal `mdev` setup.
- Direct `startx` worked after setting `/etc/X11/Xwrapper.config`, so JuliOS now starts XFCE from `/etc/local.d/julios-xfce.start`.
- Creating `/home/julios/projects` before `adduser` prevented `/etc/skel` from being copied; the build now copies `/etc/skel/.` into `/home/julios/` explicitly.

Decision impact:

Use the preinstalled QEMU disk image as the main usable prototype. Keep ISO work as a separate, later packaging track.

## 2026-05-16 - JuliOS Own CLI And Dashboard

Goal:

Add system-specific tooling so JuliOS is demonstrably more than a themed Alpine desktop.

Result:

Success. Added a reproducible JuliOS overlay under `rootfs/` and copied it into the VM image during build.

Validated:

- `/etc/os-release` identifies the system as `JuliOS`.
- `/etc/julios-release` records the JuliOS release and Alpine base.
- `julios version` reports JuliOS version and focus.
- `julios new vite demo` creates a Vite/React starter from the local JuliOS template.
- `julios audit headers <url>` runs a header check with an authorization notice.
- `julios audit ports <host>` runs a scoped top-port nmap check with an authorization notice.
- `julios dashboard <port>` serves the local dashboard.
- Dashboard was reachable from macOS through QEMU port forwarding.

Commands:

```sh
julios version
julios new vite demo
julios audit headers http://127.0.0.1:1
julios audit ports 127.0.0.1
julios dashboard 8080
```

Decision impact:

JuliOS now has its first distro-specific userland surface: identity files, CLI, local web template, audit wrappers, and dashboard.

## 2026-05-16 - Wallpaper-Matched Interface

Goal:

Make the JuliOS interface feel visually aligned with the custom wallpaper instead of looking like stock XFCE.

Result:

Success. Added a reproducible visual layer to the QEMU image build.

Validated:

- XFCE still boots successfully.
- The terminal opens automatically.
- Terminal background, cursor, scrollbar, and palette use the new purple/gold style.
- XFCE top and bottom panels use a dark purple background.
- The dashboard and Vite starter now use the same purple/gold palette.

Notes:

- This keeps XFCE as the desktop for stability.
- The current theming approach uses GTK CSS and `xfconf-query` panel settings applied from `.xinitrc`.
- A later iteration can replace XFCE with a more custom shell, but that is higher risk.

Decision impact:

Keep XFCE as the stable graphical base, but continue evolving a JuliOS-specific visual shell on top of it.
