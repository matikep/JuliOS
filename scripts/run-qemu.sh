#!/usr/bin/env sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
ISO="${1:-}"
HOST_ARCH="$(uname -m)"
TARGET_ARCH="${TARGET_ARCH:-}"
HEADLESS="${HEADLESS:-0}"
SSH_PORT="${SSH_PORT:-2222}"
WEB_PORT="${WEB_PORT:-8080}"
MEMORY_MB="${MEMORY_MB:-4096}"
CPUS="${CPUS:-4}"
DISPLAY_WIDTH="${DISPLAY_WIDTH:-1280}"
DISPLAY_HEIGHT="${DISPLAY_HEIGHT:-800}"

find_aarch64_bios() {
	for candidate in \
		/opt/homebrew/share/qemu/edk2-aarch64-code.fd \
		/usr/local/share/qemu/edk2-aarch64-code.fd \
		/opt/homebrew/opt/qemu/share/qemu/edk2-aarch64-code.fd \
		/usr/local/opt/qemu/share/qemu/edk2-aarch64-code.fd
	do
		if [ -f "$candidate" ]; then
			printf "%s\n" "$candidate"
			return 0
		fi
	done

	found="$(find /opt/homebrew /usr/local -type f -name 'edk2-aarch64-code.fd' 2>/dev/null | sort | tail -n 1)"
	if [ -n "$found" ]; then
		printf "%s\n" "$found"
		return 0
	fi

	return 1
}

if [ -z "$ISO" ]; then
	ISO="$(find "$ROOT_DIR/out" -maxdepth 1 -type f -name '*.iso' | sort | tail -n 1)"
fi

if [ -z "$ISO" ] || [ ! -f "$ISO" ]; then
	printf "usage: %s path/to/julios.iso\n" "$0" >&2
	exit 2
fi

if [ -z "$TARGET_ARCH" ]; then
	case "$(basename "$ISO")" in
		*x86_64*|*amd64*) TARGET_ARCH="x86_64" ;;
		*aarch64*|*arm64*) TARGET_ARCH="aarch64" ;;
		*)
			case "$HOST_ARCH" in
				arm64|aarch64) TARGET_ARCH="aarch64" ;;
				*) TARGET_ARCH="x86_64" ;;
			esac
			;;
	esac
fi

case "$TARGET_ARCH" in
	aarch64|arm64)
		QEMU_BIN="${QEMU_BIN:-qemu-system-aarch64}"
		BIOS="${BIOS:-$(find_aarch64_bios)}"
		if [ "$HEADLESS" = "1" ]; then
			DISPLAY_ARGS="-display none -serial mon:stdio"
		else
			DISPLAY_ARGS="-display default"
		fi
		# shellcheck disable=SC2086
		exec "$QEMU_BIN" \
			-M virt \
			-accel hvf \
			-cpu host \
			-m "$MEMORY_MB" \
			-smp "$CPUS" \
			-bios "$BIOS" \
			-cdrom "$ISO" \
			-boot d \
			-netdev user,id=net0,hostfwd=tcp::${SSH_PORT}-:22,hostfwd=tcp::${WEB_PORT}-:8080 \
			-device virtio-net-pci,netdev=net0 \
			-device virtio-gpu-pci,xres="$DISPLAY_WIDTH",yres="$DISPLAY_HEIGHT" \
			-device qemu-xhci \
			-device usb-kbd \
			-device usb-tablet \
			$DISPLAY_ARGS
		;;
	x86_64|amd64)
		QEMU_BIN="${QEMU_BIN:-qemu-system-x86_64}"
		case "$HOST_ARCH" in
			arm64|aarch64) ACCEL_ARGS="${ACCEL_ARGS:--accel tcg}" ;;
			*) ACCEL_ARGS="${ACCEL_ARGS:--accel hvf}" ;;
		esac
		if [ "$HEADLESS" = "1" ]; then
			DISPLAY_ARGS="-display none -serial mon:stdio"
		else
			DISPLAY_ARGS="-display default"
		fi
		# shellcheck disable=SC2086
		exec "$QEMU_BIN" \
			$ACCEL_ARGS \
			-m "$MEMORY_MB" \
			-smp "$CPUS" \
			-cdrom "$ISO" \
			-boot d \
			-netdev user,id=net0,hostfwd=tcp::${SSH_PORT}-:22,hostfwd=tcp::${WEB_PORT}-:8080 \
			-device virtio-net-pci,netdev=net0 \
			-device qemu-xhci \
			-device usb-kbd \
			-device usb-tablet \
			$DISPLAY_ARGS
		;;
	*)
		printf "Unsupported TARGET_ARCH: %s\n" "$TARGET_ARCH" >&2
		exit 2
		;;
esac
