#!/usr/bin/env sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
IMAGE="${1:-$ROOT_DIR/out/julios-rootfs.ext4}"
KERNEL="${KERNEL:-$ROOT_DIR/out/julios-vmlinuz-lts}"
INITRD="${INITRD:-$ROOT_DIR/out/julios-initramfs-lts}"
MEMORY_MB="${MEMORY_MB:-4096}"
CPUS="${CPUS:-4}"
SSH_PORT="${SSH_PORT:-2222}"
WEB_PORT="${WEB_PORT:-8080}"
HEADLESS="${HEADLESS:-0}"
MONITOR_SOCKET="${MONITOR_SOCKET:-}"
DISPLAY_WIDTH="${DISPLAY_WIDTH:-1920}"
DISPLAY_HEIGHT="${DISPLAY_HEIGHT:-1080}"
INPUT_MODE="${INPUT_MODE:-tablet}"

if [ ! -f "$IMAGE" ] || [ ! -f "$KERNEL" ] || [ ! -f "$INITRD" ]; then
	printf "Missing image/kernel/initramfs. Run ./scripts/build-qemu-rootfs.sh first.\n" >&2
	exit 2
fi

if [ "$HEADLESS" = "1" ]; then
	DISPLAY_ARGS="-display none -serial mon:stdio"
else
	DISPLAY_ARGS="-display default"
fi

MONITOR_ARGS=""
if [ -n "$MONITOR_SOCKET" ]; then
	rm -f "$MONITOR_SOCKET"
	MONITOR_ARGS="-monitor unix:$MONITOR_SOCKET,server,nowait"
fi

case "$INPUT_MODE" in
	tablet)
		INPUT_ARGS="-device qemu-xhci -device usb-kbd -device usb-tablet"
		;;
	virtio)
		INPUT_ARGS="-device virtio-keyboard-pci -device virtio-tablet-pci"
		;;
	usb-mouse)
		INPUT_ARGS="-device qemu-xhci -device usb-kbd -device usb-mouse"
		;;
	*)
		printf "Unknown INPUT_MODE: %s\n" "$INPUT_MODE" >&2
		printf "Use tablet, virtio, or usb-mouse.\n" >&2
		exit 2
		;;
esac

# shellcheck disable=SC2086
exec qemu-system-aarch64 \
	-M virt \
	-accel hvf \
	-cpu host \
	-m "$MEMORY_MB" \
	-smp "$CPUS" \
	-kernel "$KERNEL" \
	-initrd "$INITRD" \
	-append "root=/dev/vda rw rootwait console=ttyAMA0 modules=virtio,ext4" \
	-drive "file=$IMAGE,format=raw,if=virtio" \
	-netdev user,id=net0,hostfwd=tcp::${SSH_PORT}-:22,hostfwd=tcp::${WEB_PORT}-:8080 \
	-device virtio-net-pci,netdev=net0 \
	-device virtio-gpu-pci,xres="$DISPLAY_WIDTH",yres="$DISPLAY_HEIGHT" \
	$INPUT_ARGS \
	$MONITOR_ARGS \
	$DISPLAY_ARGS
