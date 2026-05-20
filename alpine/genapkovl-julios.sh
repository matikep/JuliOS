#!/bin/sh
set -eu

HOSTNAME="${1:-julios}"

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT
chmod 0755 "$tmpdir"

mkdir -p \
	"$tmpdir/etc" \
	"$tmpdir/etc/apk" \
	"$tmpdir/etc/apk/keys" \
	"$tmpdir/etc/X11" \
	"$tmpdir/etc/network" \
	"$tmpdir/etc/local.d" \
	"$tmpdir/etc/init.d" \
	"$tmpdir/etc/lightdm/lightdm.conf.d" \
	"$tmpdir/etc/skel/.config/autostart" \
	"$tmpdir/etc/skel/.config/gtk-3.0" \
	"$tmpdir/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml" \
	"$tmpdir/etc/skel/.config/xfce4/terminal" \
	"$tmpdir/etc/profile.d" \
	"$tmpdir/etc/runlevels" \
	"$tmpdir/etc/sudoers.d" \
	"$tmpdir/usr/share/backgrounds/julios" \
	"$tmpdir/home/julios/projects" \
	"$tmpdir/root"

rc_add() {
	mkdir -p "$tmpdir/etc/runlevels/$2"
	ln -sf "/etc/init.d/$1" "$tmpdir/etc/runlevels/$2/$1"
}

cat > "$tmpdir/etc/hostname" <<'EOF'
julios
EOF

cat > "$tmpdir/etc/skel/.config/autostart/julios-terminal.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=JuliOS Terminal
Exec=xfce4-terminal --maximize
OnlyShowIn=XFCE;
X-GNOME-Autostart-enabled=true
EOF

if ls "$PWD"/julios-keys/*.rsa.pub >/dev/null 2>&1; then
	cp "$PWD"/julios-keys/*.rsa.pub "$tmpdir/etc/apk/keys/"
fi

if [ -d /julios/rootfs ]; then
	cp -a /julios/rootfs/. "$tmpdir"/
	chmod 0755 "$tmpdir/usr/bin/julios" 2>/dev/null || true
fi

if [ -f /julios/wallpaper.png ]; then
	cp /julios/wallpaper.png "$tmpdir/usr/share/backgrounds/julios/wallpaper.png"
fi

cat > "$tmpdir/etc/os-release" <<'EOF'
NAME="JuliOS"
PRETTY_NAME="JuliOS 0.1.0-alpha.1 Live"
ID=julios
ID_LIKE=alpine
VERSION_ID="0.1.0-alpha.1"
VERSION="0.1.0-alpha.1"
HOME_URL="https://localhost/julios"
SUPPORT_URL="https://localhost/julios"
BUG_REPORT_URL="https://localhost/julios"
EOF

cat > "$tmpdir/etc/julios-release" <<'EOF'
JuliOS 0.1.0-alpha.1 Live
Base: Alpine Linux
Focus: web development and authorized web audit
EOF

cat > "$tmpdir/etc/network/interfaces" <<'EOF'
auto lo
iface lo inet loopback

auto eth0
iface eth0 inet dhcp
EOF

cat > "$tmpdir/etc/motd" <<'EOF'
     __      _ _  ___  ____
    / /_  __(_) |/ _ \/ __/
 __/ / / / / / / // /\ \
/___/\_,_/_/_/\___/___/

JuliOS: web dev + authorized web audit lab

Start:
  webnew <name>      create a Vite app
  audit-notes        open audit notes template
  serve-here         serve current directory on :8080
  myip               show local IP addresses

Use only on systems you own or are explicitly authorized to test.
EOF

cat > "$tmpdir/etc/X11/Xwrapper.config" <<'EOF'
allowed_users=anybody
needs_root_rights=yes
EOF

cat > "$tmpdir/etc/lightdm/lightdm.conf.d/50-julios.conf" <<'EOF'
[Seat:*]
autologin-user=julios
autologin-user-timeout=0
autologin-session=xfce
user-session=xfce
greeter-session=lightdm-gtk-greeter
allow-guest=false
minimum-vt=1
EOF

cat > "$tmpdir/etc/local.d/julios-xfce.start" <<'EOF'
#!/bin/sh
# Graphical boot is handled by LightDM. This fallback is intentionally not
# enabled by default; it can be started manually from a console if needed.
if pgrep -u julios Xorg >/dev/null 2>&1 || pgrep lightdm >/dev/null 2>&1; then
	exit 0
fi

su - julios -c "startx -- :0 vt7" >/var/log/julios-xfce.log 2>&1 &
EOF
chmod +x "$tmpdir/etc/local.d/julios-xfce.start"

cat > "$tmpdir/etc/skel/.xinitrc" <<'EOF'
#!/bin/sh
(sleep 4
if command -v julios-apply-theme >/dev/null 2>&1; then
	julios-apply-theme
fi
xfconf-query -c xfce4-panel -p /panels/panel-1/background-style -n -t int -s 1
xfconf-query -c xfce4-panel -p /panels/panel-1/background-rgba -n -a -t double -s 0.027 -t double -s 0.008 -t double -s 0.047 -t double -s 0.96
xfconf-query -c xfce4-panel -p /panels/panel-2/background-style -n -t int -s 1
xfconf-query -c xfce4-panel -p /panels/panel-2/background-rgba -n -a -t double -s 0.027 -t double -s 0.008 -t double -s 0.047 -t double -s 0.92
xfce4-terminal --maximize) &
exec startxfce4
EOF
chmod +x "$tmpdir/etc/skel/.xinitrc"


cat > "$tmpdir/etc/skel/.config/xfce4/terminal/terminalrc" <<'EOF'
[Configuration]
FontName=Monospace 11
MiscAlwaysShowTabs=FALSE
MiscBell=FALSE
MiscBordersDefault=TRUE
MiscCursorBlinks=TRUE
MiscCursorShape=TERMINAL_CURSOR_SHAPE_BLOCK
MiscDefaultGeometry=140x38
MiscMenubarDefault=FALSE
MiscToolbarDefault=FALSE
ColorForeground=#D7FBE8
ColorBackground=#06020A
ColorCursor=#FFD166
ColorBold=#FFD166
ColorPalette=#06020A;#FF4D6D;#39FF14;#FFD166;#9D4EDD;#E0AAFF;#35D0FF;#F8F2FF;#21102B;#FF6B83;#00FF88;#FFE082;#C77DFF;#F0C2FF;#4DEEEA;#FFFFFF
EOF

cat > "$tmpdir/etc/skel/.config/gtk-3.0/gtk.css" <<'EOF'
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
EOF

cat > "$tmpdir/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml" <<'EOF'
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

cat > "$tmpdir/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-desktop" version="1.0">
  <property name="backdrop" type="empty">
    <property name="screen0" type="empty">
      <property name="monitor0" type="empty">
        <property name="workspace0" type="empty">
          <property name="color-style" type="int" value="0"/>
          <property name="image-style" type="int" value="5"/>
          <property name="last-image" type="string" value="/usr/share/backgrounds/julios/wallpaper.png"/>
        </property>
      </property>
      <property name="monitorVirtual-1" type="empty">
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

cat > "$tmpdir/etc/profile.d/julios.sh" <<'EOF'
export EDITOR=nvim
export VISUAL=nvim
export PAGER=less
export JULIOS_HOME="$HOME/projects"

if [ -n "${ZSH_VERSION:-}" ]; then
	PROMPT='[%n@julios:%1~]%# '
else
	PS1='[\u@julios:\W]\$ '
fi

alias ll='ls -lah'
alias gs='git status --short'
alias gl='git log --oneline --decorate --graph -20'
alias ports='ss -tulpen'
alias headers='curl -I'
alias serve-here='python3 -m http.server 8080'
alias myip='ip -brief addr'
alias audit-notes='nvim ~/projects/audit-notes.md'
alias nikto='nikto.pl'
alias j='julios'

webnew() {
	if [ "$#" -ne 1 ]; then
		printf 'usage: webnew <name>\n' >&2
		return 2
	fi
	npm create vite@latest "$1"
}
EOF

cat > "$tmpdir/etc/skel/.zshrc" <<'EOF'
[ -f /etc/profile.d/julios.sh ] && . /etc/profile.d/julios.sh

autoload -Uz compinit
compinit
EOF

cat > "$tmpdir/etc/skel/.zprofile" <<'EOF'
[ -f /etc/profile.d/julios.sh ] && . /etc/profile.d/julios.sh

if [ -z "${DISPLAY:-}" ] && [ "$(tty)" = "/dev/tty1" ] && command -v startx >/dev/null 2>&1; then
	startx -- :0 vt7
fi
EOF

cat > "$tmpdir/usr/bin/julios-apply-theme" <<'EOF'
#!/bin/sh
wallpaper="/usr/share/backgrounds/julios/wallpaper.png"

[ -f "$wallpaper" ] || exit 0

xfconf-query -c xsettings -p /Net/ThemeName -n -t string -s "Adwaita-dark" >/dev/null 2>&1 || true
xfconf-query -c xsettings -p /Net/IconThemeName -n -t string -s "Papirus-Dark" >/dev/null 2>&1 || true

for prop in $(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep '/last-image$' || true); do
	xfconf-query -c xfce4-desktop -p "$prop" -s "$wallpaper" >/dev/null 2>&1 || true
done

for monitor in monitor0 monitorVirtual-1 monitorDefault Virtual-1 Default; do
	base="/backdrop/screen0/$monitor/workspace0"
	xfconf-query -c xfce4-desktop -p "$base/color-style" -n -t int -s 0 >/dev/null 2>&1 || true
	xfconf-query -c xfce4-desktop -p "$base/image-style" -n -t int -s 5 >/dev/null 2>&1 || true
	xfconf-query -c xfce4-desktop -p "$base/last-image" -n -t string -s "$wallpaper" >/dev/null 2>&1 || true
done

xfdesktop --reload >/dev/null 2>&1 || true
EOF
chmod +x "$tmpdir/usr/bin/julios-apply-theme"

cat > "$tmpdir/home/julios/projects/audit-notes.md" <<'EOF'
# Audit Notes

Scope:

Authorization:

Target:

Dates:

Findings:

Evidence:

Remediation:

EOF

cat > "$tmpdir/etc/sudoers.d/julios" <<'EOF'
julios ALL=(ALL) NOPASSWD: ALL
EOF
chmod 0440 "$tmpdir/etc/sudoers.d/julios"

cat > "$tmpdir/etc/init.d/julios-user" <<'EOF'
#!/sbin/openrc-run
description="Prepare JuliOS live user"

depend() {
	before julios-desktop sshd lightdm
}

start() {
	ebegin "Preparing JuliOS user"
	password_hash='$6$eZPgyjj/Xowf$pl21C25Qf4mLupTjgagX95KWJ8QUOb8RL1/M707LXP7UadBJjLjpp4r.gIGIdIBnrURezhS9Ooj/HwjASx5Ug1'

	if ! id julios >/dev/null 2>&1; then
		addgroup -S julios >/dev/null 2>&1 || true
		adduser -D -s /bin/zsh -G julios julios
		addgroup julios wheel >/dev/null 2>&1 || true
	fi

	printf "julios:julios\nroot:julios\n" | chpasswd >/dev/null 2>&1 || true
	usermod -p "$password_hash" julios >/dev/null 2>&1 || true
	usermod -p "$password_hash" root >/dev/null 2>&1 || true

	mkdir -p /home/julios
	cp -R /etc/skel/. /home/julios/ 2>/dev/null || true
	chown -R julios:julios /home/julios
	eend $?
}
EOF
chmod +x "$tmpdir/etc/init.d/julios-user"

cat > "$tmpdir/etc/init.d/julios-desktop" <<'EOF'
#!/sbin/openrc-run
description="Start JuliOS graphical desktop"

depend() {
	need dbus elogind julios-user
	after networking
}

start() {
	ebegin "Starting JuliOS graphical desktop"

	if pgrep -u julios Xorg >/dev/null 2>&1 || pgrep -u julios Xwayland >/dev/null 2>&1; then
		eend 0
		return 0
	fi

	mkdir -p /home/julios
	chown -R julios:julios /home/julios
	su - julios -c "startx -- :0 vt7" >/var/log/julios-desktop.log 2>&1 &
	eend 0
}
EOF
chmod +x "$tmpdir/etc/init.d/julios-desktop"

cat > "$tmpdir/etc/local.d/julios.start" <<'EOF'
#!/bin/sh
set -eu

if ! pgrep -u julios Xorg >/dev/null 2>&1 && [ -x /etc/init.d/julios-desktop ]; then
	/etc/init.d/julios-desktop start
fi
EOF
chmod +x "$tmpdir/etc/local.d/julios.start"

rc_add devfs sysinit
rc_add dmesg sysinit
rc_add mdev sysinit
rc_add hwdrivers sysinit
rc_add modloop sysinit

rc_add hwclock boot
rc_add modules boot
rc_add sysctl boot
rc_add hostname boot
rc_add bootmisc boot
rc_add syslog boot
rc_add networking boot
rc_add dbus boot
rc_add elogind boot
rc_add spice-vdagent boot

rc_add julios-user default
rc_add julios-desktop default
rc_add sshd default

rc_add mount-ro shutdown
rc_add killprocs shutdown
rc_add savecache shutdown

cat > "$tmpdir/etc/apk/world" <<'EOF'
alpine-base
linux-lts
linux-firmware
linux-firmware-i915
linux-firmware-amdgpu
linux-firmware-radeon
linux-firmware-rtl_nic
linux-firmware-rtlwifi
linux-firmware-rtw88
linux-firmware-rtw89
linux-firmware-ath10k
linux-firmware-ath11k
linux-firmware-brcm
linux-firmware-mediatek
e2fsprogs
dosfstools
parted
zsh
bash
tmux
neovim
git
openssh
curl
wget
rsync
ca-certificates
less
tree
file
which
sudo
shadow
jq
yq-go
ripgrep
fd
fzf
bat
delta
coreutils
findutils
grep
sed
gawk
diffutils
networkmanager
networkmanager-cli
dhcpcd
bind-tools
iproute2
iputils
tcpdump
whois
traceroute
netcat-openbsd
openssl
nodejs
npm
python3
py3-pip
pipx
go
sqlite
sqlite-dev
postgresql16-client
redis
nmap
httpie
nikto
ffuf
xorg-server
xf86-input-libinput
xf86-video-amdgpu
xf86-video-ati
xf86-video-intel
xf86-video-nouveau
xf86-video-qxl
xf86-video-vesa
xf86-video-fbdev
xf86-video-vmware
mesa-dri-gallium
mesa-egl
mesa-gl
xinit
xfce4
xfce4-terminal
lightdm
lightdm-gtk-greeter
dbus
dbus-openrc
elogind
polkit
spice-vdagent
spice-vdagent-openrc
adwaita-icon-theme
papirus-icon-theme
font-noto
firefox
EOF

tar -c -C "$tmpdir" . | gzip -9n > "$PWD/$HOSTNAME.apkovl.tar.gz"
