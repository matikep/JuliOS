#!/usr/bin/env sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
ALPINE_BRANCH="${ALPINE_BRANCH:-v3.20}"
ALPINE_IMAGE_TAG="${ALPINE_IMAGE_TAG:-${ALPINE_BRANCH#v}}"
HOST_ARCH="$(uname -m)"

case "$HOST_ARCH" in
	arm64|aarch64)
		ARCH="${ARCH:-aarch64}"
		PLATFORM="${PLATFORM:-linux/arm64}"
		BOOT_PACKAGES="${BOOT_PACKAGES:-grub grub-efi}"
		;;
	*)
		ARCH="${ARCH:-x86_64}"
		PLATFORM="${PLATFORM:-linux/amd64}"
		BOOT_PACKAGES="${BOOT_PACKAGES:-syslinux grub grub-efi}"
		;;
esac

mkdir -p "$ROOT_DIR/out" "$ROOT_DIR/.work"
mkdir -p "$ROOT_DIR/.keys"

cat <<EOF
JuliOS Docker build
===================
Alpine branch:   $ALPINE_BRANCH
Docker image:    alpine:$ALPINE_IMAGE_TAG
Target arch:     $ARCH
Docker platform: $PLATFORM

EOF

docker run --rm \
	--platform "$PLATFORM" \
	-v "$ROOT_DIR:/julios" \
	-w /julios \
	"alpine:$ALPINE_IMAGE_TAG" \
	sh -eu -c '
		apk add --no-cache alpine-sdk alpine-conf xorriso squashfs-tools mtools doas git '"$BOOT_PACKAGES"'
		mkdir -p /root/.abuild /julios/.keys
		if ! ls /julios/.keys/*.rsa >/dev/null 2>&1; then
			(
				cd /julios/.keys
				abuild-keygen -a -n
			)
			cp /root/.abuild/*.rsa /julios/.keys/
			cp /root/.abuild/*.rsa.pub /julios/.keys/
		fi
		key="$(ls /julios/.keys/*.rsa | head -n 1)"
		pub="${key}.pub"
		printf "PACKAGER_PRIVKEY=%s\n" "$key" > /root/.abuild/abuild.conf
		cp "$pub" /etc/apk/keys/
		./scripts/build-alpine-iso.sh
		cd .work/alpine-iso
		sh scripts/mkimage.sh \
			--tag "'"$ALPINE_BRANCH"'" \
			--outdir /julios/out \
			--workdir /julios/.work/mkimage \
			--arch "'"$ARCH"'" \
			--repository "https://dl-cdn.alpinelinux.org/alpine/'"$ALPINE_BRANCH"'/main" \
			--extra-repository "https://dl-cdn.alpinelinux.org/alpine/'"$ALPINE_BRANCH"'/community" \
			--profile julios
	'
