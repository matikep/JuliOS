# Build JuliOS

This guide covers the current ARM64 alpha build for Apple Silicon.

## Requirements

- macOS on Apple Silicon.
- QEMU installed with Homebrew.
- Network access for Alpine packages during image creation.

```sh
brew install qemu
```

## Build

```sh
./scripts/build-qemu-rootfs.sh
```

Expected outputs:

```text
out/julios-rootfs.ext4
out/julios-aarch64.qcow2
out/julios-vmlinuz-lts
out/julios-initramfs-lts
```

## Run

```sh
MONITOR_SOCKET=/tmp/julios-qemu-monitor.sock \
DISPLAY_WIDTH=1920 DISPLAY_HEIGHT=1080 INPUT_MODE=tablet \
MEMORY_MB=4096 SSH_PORT=22237 WEB_PORT=28095 \
./scripts/run-qemu-rootfs.sh out/julios-rootfs.ext4
```

Default login:

```text
user: julios
password: julios
```

QEMU on macOS can capture input. To release mouse and keyboard, press `Ctrl` + `Option` + `G`.

## Verify Checksums

```sh
shasum -a 256 -c SHA256SUMS
```

## Notes

This alpha is ARM64/aarch64. It is not the x86_64 PC build yet.
