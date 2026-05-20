#!/usr/bin/env sh
set -eu

missing=0

check() {
  if command -v "$1" >/dev/null 2>&1; then
    printf "[ok] %s\n" "$1"
  else
    printf "[missing] %s\n" "$1"
    missing=1
  fi
}

printf "JuliOS host check\n"
printf "=================\n"

check sh
check git
check curl

host_arch="$(uname -m)"
case "$host_arch" in
  arm64|aarch64) check qemu-system-aarch64 ;;
  *) check qemu-system-x86_64 ;;
esac

if command -v docker >/dev/null 2>&1; then
  printf "[ok] docker\n"
elif command -v podman >/dev/null 2>&1; then
  printf "[ok] podman\n"
else
  printf "[missing] docker or podman\n"
  missing=1
fi

printf "\n"

if [ "$missing" -eq 0 ]; then
  printf "Host looks ready for the first JuliOS build iteration.\n"
else
  printf "Install missing tools before building the ISO.\n"
fi

exit "$missing"
