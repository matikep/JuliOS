# JuliOS Virtualization On Apple Silicon

This Mac is `arm64`, so the best first JuliOS target is Alpine `aarch64`.

## Recommended Path

Use an ARM64 VM:

- Fast.
- Uses Apple Silicon virtualization.
- Best match for this machine.
- Good enough for developing JuliOS and testing the terminal-first web audit workflow.

## QEMU Rootfs VM

This is the current recommended path. JuliOS is generated as a preinstalled Alpine disk image plus kernel/initramfs:

```sh
./scripts/build-qemu-rootfs.sh
./scripts/run-qemu-rootfs.sh out/julios-rootfs.ext4
```

Validated on Apple Silicon with QEMU/HVF:

- Architecture: `aarch64`.
- Graphics: virtio-gpu.
- Desktop: XFCE.
- Login: `julios` / `julios`.
- SSH forward: host `2222` to guest `22` by default.
- Dev server forward: host `8080` to guest `8080` by default.

You can change ports:

```sh
SSH_PORT=22232 WEB_PORT=28090 ./scripts/run-qemu-rootfs.sh out/julios-rootfs.ext4
```

Headless diagnostics:

```sh
HEADLESS=1 ./scripts/run-qemu-rootfs.sh out/julios-rootfs.ext4
```

## UTM

Recommended for manual VM testing.

UTM can run ARM64 operating systems on Apple Silicon using Apple's Hypervisor framework at near-native speed. It can also emulate other architectures, but emulation is slower.

Install:

```sh
brew install --cask utm
```

Then create:

- Type: Virtualize.
- System: Linux.
- Architecture: ARM64 / aarch64.
- Disk: import `out/julios-aarch64.qcow2` when using a bootable-disk workflow.
- Current direct-kernel QEMU workflow uses `out/julios-vmlinuz-lts`, `out/julios-initramfs-lts`, and `out/julios-rootfs.ext4`.
- Memory: 4-6 GB for the graphical ISO.
- CPU: 2-4 cores.

## QEMU

Recommended for automated smoke tests.

Install:

```sh
brew install qemu
```

Run:

```sh
./scripts/run-qemu-rootfs.sh out/julios-rootfs.ext4
```

## x86_64 Note

An Apple Silicon Mac can emulate x86_64 with QEMU/UTM, but it is slower than virtualizing ARM64. JuliOS should support x86_64 later for compatibility, but the first local prototype should be `aarch64`.

## Legacy ISO Build

The older live ISO build is still kept for reference:

```sh
./scripts/build-in-docker.sh
```

The terminal ISO booted successfully, but the graphical live ISO approach was too fragile because Alpine live installs packages into tmpfs at boot. The preinstalled QEMU disk image is the usable path now.
