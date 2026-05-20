# JuliOS

JuliOS is a minimal Linux distribution experiment for web development, web auditing, and authorized pentesting.

The goal is not to compete with Kali, Parrot, or BlackArch. JuliOS is intentionally narrower: a fast, small, hacker-aesthetic live system for building, inspecting, testing, and auditing web applications.

## Current Direction

- Base: Alpine Linux.
- First usable artifact: preinstalled QEMU disk image.
- Target architecture: aarch64 first on Apple Silicon, x86_64 later.
- Primary interface: XFCE desktop with terminal-first workflow.
- Primary use: authorized web security testing and web development.

## Principles

- Minimal by default.
- Web-focused, not general-purpose pentesting.
- Reproducible builds.
- Terminal-first workflow.
- Dark hacker aesthetic without sacrificing usability.
- Tools should be useful for defensive testing, local labs, bug bounty work, and internal audits.

## First Prototype

The current prototype boots into XFCE and opens a terminal with:

- zsh, git, tmux, curl, jq, ripgrep, neovim.
- Node.js, npm, Python, pipx, Go.
- Firefox.
- Web audit tools such as nmap, httpie, nikto, ffuf, tcpdump, whois, traceroute.
- JuliOS CLI: `julios new vite`, `julios serve`, `julios dashboard`, `julios audit`.
- Playwright dependencies as a later milestone.

## Current Build

Release marker: `0.1.0-alpha.1`.

The current Apple Silicon VM artifacts are:

```text
out/julios-rootfs.ext4
out/julios-aarch64.qcow2
out/julios-vmlinuz-lts
out/julios-initramfs-lts
```

The current Intel/AMD live USB artifact is:

```text
out/julios-x86_64-live-desktop-0.1.5.iso
```

Validated on QEMU `aarch64`:

- Boots to XFCE visually with QEMU virtio-gpu.
- Opens a dark terminal automatically.
- User: `julios`.
- Password: `julios`.
- Hostname: `julios`.
- Network: DHCP on `eth0`.
- SSH is available through the forwarded QEMU port.
- Verified tools: `node`, `npm`, `nmap`, `ffuf`, `http`, `nikto.pl`, `firefox`.
- Verified JuliOS commands: `julios version`, `julios new vite`, `julios serve`, `julios audit headers`, `julios audit ports`, `julios dashboard`.

## JuliOS Commands

```sh
julios version
julios new vite my-app
cd my-app
npm install
julios serve
```

```sh
julios audit headers https://example.test
julios audit ports 192.168.1.10
julios dashboard 7070
```

Audit commands are intended only for systems you own, operate, administer, or are explicitly authorized to test.

Build the VM image:

```sh
./scripts/build-qemu-rootfs.sh
```

Run it visually:

```sh
./scripts/run-qemu-rootfs.sh out/julios-rootfs.ext4
```

Run it headless for diagnostics:

```sh
HEADLESS=1 ./scripts/run-qemu-rootfs.sh out/julios-rootfs.ext4
```

## Safety Boundary

JuliOS is for systems you own, operate, administer, or are explicitly authorized to test. Project docs and prompts should avoid instructions for unauthorized access, persistence, credential theft, evasion, or destructive activity.

## Repository Layout

```text
.
├── README.md
├── TODO.md
├── DECISIONS.md
├── EXPERIMENTS.md
├── manifests/
│   └── packages.alpine.txt
├── prompts/
│   ├── 00-master.md
│   ├── 01-build-profile.md
│   └── 02-audit-tooling.md
└── scripts/
    ├── build-alpine-iso.sh
    ├── build-qemu-rootfs.sh
    └── check-host.sh
```

## Next Command

```sh
./scripts/run-qemu-rootfs.sh out/julios-rootfs.ext4
```

On Apple Silicon, see [VIRTUALIZATION.md](/Users/matiaslobos/Documents/mkep/labs/JuliOS/VIRTUALIZATION.md).

For release notes and checksums, see [RELEASE.md](/Users/matiaslobos/Documents/mkep/labs/JuliOS/RELEASE.md) and [SHA256SUMS](/Users/matiaslobos/Documents/mkep/labs/JuliOS/SHA256SUMS).

For USB boot instructions, see [USB.md](/Users/matiaslobos/Documents/mkep/labs/JuliOS/USB.md).
