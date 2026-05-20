#!/usr/bin/env sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
ISO="${1:-}"
SECONDS_TO_RUN="${SECONDS_TO_RUN:-45}"

if [ -z "$ISO" ]; then
	ISO="$(find "$ROOT_DIR/out" -maxdepth 1 -type f -name '*.iso' | sort | tail -n 1)"
fi

if [ -z "$ISO" ] || [ ! -f "$ISO" ]; then
	printf "usage: %s path/to/julios.iso\n" "$0" >&2
	exit 2
fi

log="$ROOT_DIR/out/qemu-smoke.log"
rm -f "$log"

printf "Booting %s for %s seconds...\n" "$ISO" "$SECONDS_TO_RUN"

(
	HEADLESS=1 SSH_PORT="${SSH_PORT:-22222}" WEB_PORT="${WEB_PORT:-28080}" "$ROOT_DIR/scripts/run-qemu.sh" "$ISO"
) >"$log" 2>&1 &

pid="$!"
sleep "$SECONDS_TO_RUN"

if kill -0 "$pid" >/dev/null 2>&1; then
	kill "$pid" >/dev/null 2>&1 || true
	wait "$pid" >/dev/null 2>&1 || true
fi

printf "Smoke boot log: %s\n" "$log"

if grep -Eiq 'kernel panic|not syncing|failed to load|no bootable|exception|fatal' "$log"; then
	printf "Smoke boot found a likely boot error.\n" >&2
	exit 1
fi

if grep -Eiq 'Welcome to GRUB|Loading Linux|Alpine Linux|login:' "$log"; then
	printf "Smoke boot reached expected boot output.\n"
	exit 0
fi

printf "Smoke boot completed, but expected boot markers were not found.\n" >&2
exit 1
