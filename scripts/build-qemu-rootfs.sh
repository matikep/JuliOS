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
		;;
	*)
		ARCH="${ARCH:-x86_64}"
		PLATFORM="${PLATFORM:-linux/amd64}"
		;;
esac

WORK_DIR="$ROOT_DIR/.work/qemu-rootfs"
ROOTFS_DIR="$WORK_DIR/rootfs"
OUT_DIR="$ROOT_DIR/out"
IMAGE="$OUT_DIR/julios-rootfs.ext4"
IMAGE_SIZE="${IMAGE_SIZE:-8G}"

mkdir -p "$WORK_DIR" "$OUT_DIR"

cat <<EOF
JuliOS QEMU rootfs build
========================
Alpine branch:   $ALPINE_BRANCH
Docker image:    alpine:$ALPINE_IMAGE_TAG
Target arch:     $ARCH
Docker platform: $PLATFORM
Image size:      $IMAGE_SIZE

EOF

docker run --rm --privileged \
	--platform "$PLATFORM" \
	-v "$ROOT_DIR:/julios" \
	-w /julios \
	"alpine:$ALPINE_IMAGE_TAG" \
	sh -eu -c '
		apk add --no-cache apk-tools e2fsprogs shadow

		rm -rf "'"$ROOTFS_DIR"'"
		mkdir -p "'"$ROOTFS_DIR"'"/etc/apk
		cp -a /etc/apk/keys "'"$ROOTFS_DIR"'"/etc/apk/

		cat > "'"$ROOTFS_DIR"'"/etc/apk/repositories <<EOF
https://dl-cdn.alpinelinux.org/alpine/'"$ALPINE_BRANCH"'/main
https://dl-cdn.alpinelinux.org/alpine/'"$ALPINE_BRANCH"'/community
EOF

		apk add --root "'"$ROOTFS_DIR"'" --initdb --update-cache \
			alpine-base linux-lts linux-firmware-none mkinitfs e2fsprogs \
			openrc zsh bash tmux neovim git openssh curl wget rsync ca-certificates \
			less tree file which sudo shadow unzip jq yq-go ripgrep fd fzf bat delta \
			coreutils findutils grep sed gawk diffutils \
			dhcpcd bind-tools iproute2 iputils tcpdump whois traceroute netcat-openbsd openssl \
			nodejs npm python3 py3-pip pipx go sqlite sqlite-dev postgresql16-client redis \
			nmap httpie nikto ffuf \
			xorg-server xf86-input-libinput mesa-dri-gallium mesa-egl mesa-gl \
			xinit xfce4 xfce4-terminal lightdm lightdm-gtk-greeter dbus dbus-openrc \
			elogind polkit adwaita-icon-theme papirus-icon-theme font-noto firefox

		mkdir -p "'"$ROOTFS_DIR"'"/etc/network "'"$ROOTFS_DIR"'"/etc/lightdm/lightdm.conf.d \
			"'"$ROOTFS_DIR"'"/etc/X11 "'"$ROOTFS_DIR"'"/etc/local.d \
			"'"$ROOTFS_DIR"'"/etc/profile.d "'"$ROOTFS_DIR"'"/etc/sudoers.d \
			"'"$ROOTFS_DIR"'"/usr/share/backgrounds/julios \
			"'"$ROOTFS_DIR"'"/etc/skel/.config/autostart \
			"'"$ROOTFS_DIR"'"/etc/skel/.config/gtk-3.0 \
			"'"$ROOTFS_DIR"'"/etc/skel/.config/xfce4/terminal \
			"'"$ROOTFS_DIR"'"/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml \
			"'"$ROOTFS_DIR"'"/home/julios/projects

		if [ -f /julios/wallpaper.png ]; then
			cp /julios/wallpaper.png "'"$ROOTFS_DIR"'"/usr/share/backgrounds/julios/wallpaper.png
		fi

		if [ -d /julios/rootfs ]; then
			cp -a /julios/rootfs/. "'"$ROOTFS_DIR"'"/
			chmod 0755 "'"$ROOTFS_DIR"'"/usr/bin/julios
		fi

		printf "julios\n" > "'"$ROOTFS_DIR"'"/etc/hostname

		cat > "'"$ROOTFS_DIR"'"/etc/os-release <<EOF
NAME="JuliOS"
PRETTY_NAME="JuliOS 0.1 Alpine"
ID=julios
ID_LIKE=alpine
VERSION_ID="0.1"
VERSION="0.1"
HOME_URL="https://localhost/julios"
SUPPORT_URL="https://localhost/julios"
BUG_REPORT_URL="https://localhost/julios"
EOF

		cat > "'"$ROOTFS_DIR"'"/etc/julios-release <<EOF
JuliOS 0.1
Base: Alpine Linux '"$ALPINE_BRANCH"'
Focus: web development and authorized web audit
EOF

		cat > "'"$ROOTFS_DIR"'"/etc/fstab <<EOF
/dev/vda / ext4 rw,relatime 0 1
proc /proc proc defaults 0 0
sysfs /sys sysfs defaults 0 0
devpts /dev/pts devpts gid=5,mode=620 0 0
tmpfs /dev/shm tmpfs defaults 0 0
EOF

		cat > "'"$ROOTFS_DIR"'"/etc/network/interfaces <<EOF
auto lo
iface lo inet loopback

auto eth0
iface eth0 inet dhcp
EOF

		cat > "'"$ROOTFS_DIR"'"/etc/motd <<EOF
     __      _ _  ___  ____
    / /_  __(_) |/ _ \\/ __/
 __/ / / / / / / // /\\ \\
/___/\\_,_/_/_/\\___/___/

JuliOS: web dev + authorized web audit lab

Use only on systems you own or are explicitly authorized to test.
EOF

		cat > "'"$ROOTFS_DIR"'"/etc/lightdm/lightdm.conf.d/50-julios.conf <<EOF
[Seat:*]
autologin-user=julios
autologin-session=xfce
user-session=xfce
greeter-session=lightdm-gtk-greeter
allow-guest=false
EOF

		cat >> "'"$ROOTFS_DIR"'"/etc/inittab <<EOF

# JuliOS serial console for QEMU diagnostics.
ttyAMA0::respawn:/sbin/getty -L 115200 ttyAMA0 vt100
EOF

		cat > "'"$ROOTFS_DIR"'"/etc/X11/Xwrapper.config <<EOF
allowed_users=anybody
needs_root_rights=yes
EOF

		cat > "'"$ROOTFS_DIR"'"/etc/local.d/julios-xfce.start <<EOF
#!/bin/sh
if pgrep -u julios Xorg >/dev/null 2>&1; then
	exit 0
fi

su - julios -c "startx -- :0 vt7" >/var/log/julios-xfce.log 2>&1 &
EOF
		chmod 0755 "'"$ROOTFS_DIR"'"/etc/local.d/julios-xfce.start

		cat > "'"$ROOTFS_DIR"'"/etc/profile.d/julios.sh <<EOF
export EDITOR=nvim
export VISUAL=nvim
export PAGER=less
export JULIOS_HOME="\$HOME/projects"

if [ -n "\${ZSH_VERSION:-}" ]; then
	PROMPT="[%n@julios:%1~]%# "
else
	PS1="[\\u@julios:\\W]\\$ "
fi

alias ll="ls -lah"
alias gs="git status --short"
alias gl="git log --oneline --decorate --graph -20"
alias ports="ss -tulpen"
alias headers="curl -I"
alias serve-here="python3 -m http.server 8080"
alias myip="ip -brief addr"
alias audit-notes="nvim ~/projects/audit-notes.md"
alias nikto="nikto.pl"
alias j="julios"

webnew() {
	if [ "\$#" -ne 1 ]; then
		printf "usage: webnew <name>\\n" >&2
		return 2
	fi
	npm create vite@latest "\$1"
}
EOF

		cat > "'"$ROOTFS_DIR"'"/etc/skel/.config/xfce4/terminal/terminalrc <<EOF
[Configuration]
FontName=Monospace 11
MiscMenubarDefault=FALSE
MiscToolbarDefault=FALSE
ColorForeground=#D7FBE8
ColorBackground=#06020A
ColorCursor=#FFD166
ColorBold=#FFD166
ColorPalette=#06020A;#FF4D6D;#39FF14;#FFD166;#9D4EDD;#E0AAFF;#35D0FF;#F8F2FF;#21102B;#FF6B83;#00FF88;#FFE082;#C77DFF;#F0C2FF;#4DEEEA;#FFFFFF
EOF

		cat > "'"$ROOTFS_DIR"'"/etc/skel/.config/gtk-3.0/gtk.css <<EOF
@define-color julios_bg #06020a;
@define-color julios_surface #12051b;
@define-color julios_surface_2 #1f0b2f;
@define-color julios_gold #ffd166;
@define-color julios_purple #9d4edd;
@define-color julios_violet #e0aaff;
@define-color julios_text #f8f2ff;

* {
  outline-color: @julios_gold;
  caret-color: @julios_gold;
}

window,
dialog,
popover,
menu {
  background-color: @julios_bg;
  color: @julios_text;
}

headerbar,
toolbar,
.titlebar {
  background: linear-gradient(90deg, #07020d, #1f0b2f);
  color: @julios_text;
  border-color: rgba(255, 209, 102, 0.36);
}

button,
entry,
combobox,
spinbutton,
textview,
treeview {
  background-color: @julios_surface;
  color: @julios_text;
  border-color: rgba(224, 170, 255, 0.28);
}

button:hover,
menuitem:hover {
  background-color: @julios_surface_2;
  color: @julios_gold;
}

button:checked,
button:active,
selection {
  background-color: @julios_purple;
  color: #fff7d6;
}

scrollbar slider {
  background-color: @julios_gold;
  border-radius: 0;
}

#XfcePanelWindow,
.xfce4-panel {
  background: #07020d;
  color: @julios_text;
  border-color: rgba(255, 209, 102, 0.42);
}

#XfcePanelWindow button,
.xfce4-panel button {
  background: transparent;
  color: @julios_text;
  border-color: transparent;
}

#XfcePanelWindow button:hover,
.xfce4-panel button:hover {
  background: rgba(157, 78, 221, 0.35);
  color: @julios_gold;
}
EOF

		cat > "'"$ROOTFS_DIR"'"/etc/skel/.xinitrc <<EOF
#!/bin/sh
(sleep 3
xfconf-query -c xfce4-panel -p /panels/panel-1/background-style -n -t int -s 1
xfconf-query -c xfce4-panel -p /panels/panel-1/background-rgba -n -a -t double -s 0.027 -t double -s 0.008 -t double -s 0.047 -t double -s 0.96
xfconf-query -c xfce4-panel -p /panels/panel-2/background-style -n -t int -s 1
xfconf-query -c xfce4-panel -p /panels/panel-2/background-rgba -n -a -t double -s 0.027 -t double -s 0.008 -t double -s 0.047 -t double -s 0.92
xfce4-terminal --maximize) &
exec startxfce4
EOF
		chmod 0755 "'"$ROOTFS_DIR"'"/etc/skel/.xinitrc

		cat > "'"$ROOTFS_DIR"'"/etc/skel/.zshrc <<EOF
source /etc/profile.d/julios.sh
clear
cat <<BANNER
     __      _ _  ___  ____
    / /_  __(_) |/ _ \\/ __/
 __/ / / / / / / // /\\ \\
/___/\\_,_/_/_/\\___/___/

web dev + authorized web audit lab
BANNER
EOF

		cat > "'"$ROOTFS_DIR"'"/etc/skel/.config/autostart/julios-terminal.desktop <<EOF
[Desktop Entry]
Type=Application
Name=JuliOS Terminal
Exec=xfce4-terminal --maximize
OnlyShowIn=XFCE;
X-GNOME-Autostart-enabled=true
EOF

		cat > "'"$ROOTFS_DIR"'"/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Adwaita-dark"/>
    <property name="IconThemeName" type="string" value="Papirus-Dark"/>
  </property>
  <property name="Gtk" type="empty">
    <property name="FontName" type="string" value="Noto Sans 10"/>
    <property name="MonospaceFontName" type="string" value="Monospace 11"/>
  </property>
</channel>
EOF

		cat > "'"$ROOTFS_DIR"'"/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-desktop" version="1.0">
  <property name="backdrop" type="empty">
    <property name="screen0" type="empty">
      <property name="monitorVirtual-1" type="empty">
        <property name="workspace0" type="empty">
          <property name="color-style" type="int" value="0"/>
          <property name="image-style" type="int" value="5"/>
          <property name="last-image" type="string" value="/usr/share/backgrounds/julios/wallpaper.png"/>
        </property>
      </property>
      <property name="monitor0" type="empty">
        <property name="workspace0" type="empty">
          <property name="color-style" type="int" value="0"/>
          <property name="image-style" type="int" value="5"/>
          <property name="last-image" type="string" value="/usr/share/backgrounds/julios/wallpaper.png"/>
        </property>
      </property>
    </property>
  </property>
</channel>
EOF

		cat > "'"$ROOTFS_DIR"'"/home/julios/projects/audit-notes.md <<EOF
# Audit Notes

Scope:

Authorization:

Target:

Findings:

Remediation:
EOF

		cat > "'"$ROOTFS_DIR"'"/etc/sudoers.d/julios <<EOF
julios ALL=(ALL) NOPASSWD: ALL
EOF
		chmod 0440 "'"$ROOTFS_DIR"'"/etc/sudoers.d/julios

		mount -t proc proc "'"$ROOTFS_DIR"'"/proc
		mount -t sysfs sysfs "'"$ROOTFS_DIR"'"/sys
		mount --bind /dev "'"$ROOTFS_DIR"'"/dev
		trap "umount -lf '"$ROOTFS_DIR"'/dev '"$ROOTFS_DIR"'/sys '"$ROOTFS_DIR"'/proc 2>/dev/null || true" EXIT

		chroot "'"$ROOTFS_DIR"'" /bin/sh -eu <<EOF
addgroup -S julios >/dev/null 2>&1 || true
adduser -D -s /bin/zsh -G julios julios >/dev/null 2>&1 || true
addgroup julios wheel >/dev/null 2>&1 || true
printf "julios:julios\nroot:julios\n" | chpasswd
cp -a /etc/skel/. /home/julios/
chown -R julios:julios /home/julios
rc-update add sshd default
rc-update add devfs sysinit
rc-update add dmesg sysinit
rc-update add mdev sysinit
rc-update add hwdrivers sysinit
rc-update add modules boot
rc-update add sysctl boot
rc-update add hostname boot
rc-update add bootmisc boot
rc-update add networking boot
rc-update add dbus boot
rc-update add elogind boot
rc-update add local default
rc-update add mount-ro shutdown
rc-update add killprocs shutdown
rc-update add savecache shutdown
cat > /etc/mkinitfs/mkinitfs.conf <<EOC
features="base virtio ext4"
EOC
kernel="\$(ls /lib/modules | sort | tail -n 1)"
mkinitfs -c /etc/mkinitfs/mkinitfs.conf -k "\$kernel"
EOF

		umount -lf "'"$ROOTFS_DIR"'"/dev "'"$ROOTFS_DIR"'"/sys "'"$ROOTFS_DIR"'"/proc
		trap - EXIT

		cp "'"$ROOTFS_DIR"'"/boot/vmlinuz-lts /julios/out/julios-vmlinuz-lts
		cp "'"$ROOTFS_DIR"'"/boot/initramfs-lts /julios/out/julios-initramfs-lts

		rm -f /julios/out/julios-rootfs.ext4
		dd if=/dev/zero of=/julios/out/julios-rootfs.ext4 bs=1 count=0 seek="'"$IMAGE_SIZE"'"
		mkfs.ext4 -F -L JULIOS -d "'"$ROOTFS_DIR"'" /julios/out/julios-rootfs.ext4
	'

qemu-img convert -f raw -O qcow2 "$IMAGE" "$OUT_DIR/julios-aarch64.qcow2"

printf "\nGenerated:\n"
printf "  %s\n" "$IMAGE"
printf "  %s\n" "$OUT_DIR/julios-aarch64.qcow2"
printf "  %s\n" "$OUT_DIR/julios-vmlinuz-lts"
printf "  %s\n" "$OUT_DIR/julios-initramfs-lts"
