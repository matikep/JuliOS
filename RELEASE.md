# JuliOS 0.1.0-alpha.1

Release date: 2026-05-16

This is the first usable JuliOS alpha for Apple Silicon virtual machines. It is a preinstalled Alpine-based ARM64 system with an XFCE desktop, custom JuliOS theme, web development tooling, and a small JuliOS command line workflow.

## Status

- Target: Apple Silicon / ARM64 / aarch64.
- Format: QEMU/UTM VM image, not yet a universal PC ISO.
- Base: Alpine Linux 3.20.
- Desktop: XFCE.
- Default user: `julios`.
- Default password: `julios`.
- Hostname: `julios`.

## Artifacts

```text
out/julios-aarch64.qcow2
out/julios-rootfs.ext4
out/julios-vmlinuz-lts
out/julios-initramfs-lts
out/alpine-julios-v3.20-aarch64.iso
out/alpine-julios-v3.20-x86_64.iso
```

Recommended artifact for manual VM testing is `out/julios-rootfs.ext4` with the included kernel and initramfs through `scripts/run-qemu-rootfs.sh`.

## What Works

- Graphical boot into XFCE on QEMU/HVF.
- 1920x1080 QEMU display configuration.
- USB tablet input mode for better mouse behavior on macOS.
- Custom JuliOS wallpaper and purple/gold hacker-style theme.
- Firefox, terminal-first workflow, zsh, git, tmux, neovim, curl, jq, ripgrep.
- Node.js, npm, Python, pipx, Go, SQLite, PostgreSQL client, Redis client.
- Web audit tools including nmap, httpie, nikto, ffuf, tcpdump, whois, traceroute.
- JuliOS CLI:
  - `julios version`
  - `julios new vite <name>`
  - `julios serve [path] [port]`
  - `julios dashboard [port]`
  - `julios audit headers <url>`
  - `julios audit ports <host>`

## Run

```sh
MONITOR_SOCKET=/tmp/julios-qemu-monitor.sock \
DISPLAY_WIDTH=1920 DISPLAY_HEIGHT=1080 INPUT_MODE=tablet \
MEMORY_MB=4096 SSH_PORT=22237 WEB_PORT=28095 \
./scripts/run-qemu-rootfs.sh out/julios-rootfs.ext4
```

To release mouse/keyboard capture in QEMU on macOS, use `Ctrl` + `Option` + `G`.

## Security And Ethics

JuliOS audit commands are intended only for systems you own, operate, administer, or are explicitly authorized to test. This alpha is for labs, learning, development, and defensive web auditing.

## Known Limits

- The ARM64 VM image remains the most visually tested artifact.
- The x86_64 ISO boots as a live ISO for typical Intel/AMD notebooks, but hardware coverage still needs real-machine testing.
- Installer flow is not implemented yet.
- Playwright/Lighthouse are not finalized.

## Next Release Target

JuliOS 0.2.0 should add an `x86_64` build path for common PC virtualization targets such as VirtualBox, VMware, Hyper-V, Proxmox, and QEMU on Windows/Linux.
