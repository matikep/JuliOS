#!/usr/bin/env sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
OUT_DIR="$ROOT_DIR/out"
WORK_DIR="$ROOT_DIR/.work/alpine-iso"
ALPINE_BRANCH="${ALPINE_BRANCH:-v3.20}"
APORTS_BRANCH="${APORTS_BRANCH:-${ALPINE_BRANCH#v}-stable}"
HOST_ARCH="$(uname -m)"
case "$HOST_ARCH" in
  arm64|aarch64) DEFAULT_ARCH="aarch64" ;;
  *) DEFAULT_ARCH="x86_64" ;;
esac
ARCH="${ARCH:-$DEFAULT_ARCH}"
PROFILE="${PROFILE:-julios}"

mkdir -p "$OUT_DIR" "$WORK_DIR"

cat <<EOF
JuliOS Alpine ISO build
=======================
branch:  $ALPINE_BRANCH
aports:  $APORTS_BRANCH
arch:    $ARCH
profile: $PROFILE

This script prepares a local alpine-iso workspace.
Run it on Linux with apk tooling, or inside an Alpine container with the needed privileges.
EOF

if ! command -v git >/dev/null 2>&1; then
  printf "git is required.\n" >&2
  exit 1
fi

if [ ! -d "$WORK_DIR/.git" ]; then
  git clone --depth 1 --branch "$APORTS_BRANCH" https://gitlab.alpinelinux.org/alpine/aports.git "$WORK_DIR"
else
  if git -C "$WORK_DIR" fetch --depth 1 origin "$APORTS_BRANCH"; then
    git -C "$WORK_DIR" checkout "$APORTS_BRANCH"
    if ! git -C "$WORK_DIR" pull --ff-only; then
      printf "Warning: Alpine aports branch is not fast-forwardable; using existing local checkout.\n" >&2
    fi
  else
    printf "Warning: could not refresh Alpine aports; using existing local checkout.\n" >&2
    git -C "$WORK_DIR" checkout "$APORTS_BRANCH"
  fi
fi

cp "$ROOT_DIR/alpine/mkimg.julios.sh" "$WORK_DIR/scripts/mkimg.julios.sh"
cp "$ROOT_DIR/alpine/genapkovl-julios.sh" "$WORK_DIR/scripts/genapkovl-julios.sh"
cp "$ROOT_DIR/alpine/genapkovl-julios.sh" "$WORK_DIR/genapkovl-julios.sh"
mkdir -p "$WORK_DIR/julios-keys"
if ls "$ROOT_DIR/.keys"/*.rsa.pub >/dev/null 2>&1; then
  cp "$ROOT_DIR/.keys"/*.rsa.pub "$WORK_DIR/julios-keys/"
fi
chmod +x "$WORK_DIR/scripts/genapkovl-julios.sh"
chmod +x "$WORK_DIR/genapkovl-julios.sh"

cat <<EOF

Prepared Alpine profile files:
  $WORK_DIR/scripts/mkimg.julios.sh
  $WORK_DIR/scripts/genapkovl-julios.sh
  $WORK_DIR/genapkovl-julios.sh

Build from a compatible Alpine environment:

  cd "$WORK_DIR"
  sh scripts/mkimage.sh \\
    --tag "$ALPINE_BRANCH" \\
    --outdir "$OUT_DIR" \\
    --workdir "$ROOT_DIR/.work/mkimage" \\
    --arch "$ARCH" \\
    --repository "https://dl-cdn.alpinelinux.org/alpine/$ALPINE_BRANCH/main" \\
    --extra-repository "https://dl-cdn.alpinelinux.org/alpine/$ALPINE_BRANCH/community" \\
    --profile "$PROFILE"

EOF
