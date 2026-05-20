profile_julios() {
	profile_standard
	title="JuliOS"
	desc="Minimal web development and authorized web auditing live system"
	hostname="julios"
	kernel_flavors="lts"
	apkovl="genapkovl-julios.sh"
	kernel_cmdline="console=tty0 rootflags=size=4096M"
	output_format="iso"
	case "${ARCH:-${arch:-}}" in
		x86_64) boot_addons="amd-ucode intel-ucode" ;;
	esac
	apks="$apks
		zsh bash tmux neovim git openssh curl wget rsync ca-certificates
		less tree file which sudo shadow
		jq yq-go ripgrep fd fzf bat delta coreutils findutils grep sed gawk diffutils
		networkmanager networkmanager-cli dhcpcd bind-tools iproute2 iputils
		tcpdump whois traceroute netcat-openbsd openssl
		nodejs npm python3 py3-pip pipx go sqlite postgresql16-client redis
		nmap httpie nikto ffuf
		xorg-server xf86-input-libinput mesa-dri-gallium mesa-egl mesa-gl
		xf86-video-amdgpu xf86-video-ati xf86-video-intel xf86-video-nouveau
		xf86-video-qxl xf86-video-vesa xf86-video-fbdev xf86-video-vmware
		xinit xfce4 xfce4-terminal lightdm lightdm-gtk-greeter dbus dbus-openrc
		elogind polkit spice-vdagent spice-vdagent-openrc
		linux-firmware linux-firmware-i915 linux-firmware-amdgpu linux-firmware-radeon
		linux-firmware-rtl_nic linux-firmware-rtlwifi linux-firmware-rtw88 linux-firmware-rtw89
		linux-firmware-ath10k linux-firmware-ath11k linux-firmware-brcm linux-firmware-mediatek
		adwaita-icon-theme papirus-icon-theme font-noto firefox
	"
}
