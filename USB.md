# Boot JuliOS From USB

Current USB target:

```text
out/julios-x86_64-live-desktop-0.1.5.iso
```

This ISO is for typical Intel/AMD notebooks.

## Status

- Architecture: `x86_64`.
- Mode: live ISO.
- Boot metadata: ISO 9660 with DOS/MBR boot sector.
- Desktop: XFCE through LightDM by default.
- Default user: `julios`.
- Default password: `julios`.

## Safer GUI Tools

Recommended for writing the USB:

- Balena Etcher.
- Raspberry Pi Imager.
- Fedora Media Writer.

Choose the ISO, choose the USB drive, then write it.

## macOS Terminal Method

This is dangerous if the wrong disk is selected.

List disks:

```sh
diskutil list
```

Unmount the USB disk, replacing `N` with the correct disk number:

```sh
diskutil unmountDisk /dev/diskN
```

Write the ISO:

```sh
sudo dd if=out/julios-x86_64-live-desktop-0.1.5.iso of=/dev/rdiskN bs=4m status=progress
sync
```

Eject:

```sh
diskutil eject /dev/diskN
```

## Boot

On a typical notebook:

1. Insert the USB.
2. Open the boot menu during power-on.
3. Choose the USB device.
4. If Secure Boot blocks it, disable Secure Boot temporarily in firmware settings.

Common boot menu keys include `F12`, `F11`, `F10`, `Esc`, or `Del`, depending on the vendor.

## Verification

Checksum:

```text
2aa2303414ed344abffb7a84da6d2907b7dd7f23a37056be8a70f9069c8d3474  out/julios-x86_64-live-desktop-0.1.5.iso
```

Verify:

```sh
shasum -a 256 out/julios-x86_64-live-desktop-0.1.5.iso
```

## Proxmox Notes

The ISO is not Proxmox-specific, but these settings are good for testing:

- Machine: `q35` or default i440fx.
- BIOS: SeaBIOS first; OVMF/UEFI can be tested later.
- Display: Default VGA, VirtIO-GPU, or VMware compatible.
- Memory: 4096 MB or more.
- CPU: 2 cores or more.
- Boot order: CD-ROM first.

If the VM still opens a console login, make sure the uploaded ISO filename is `julios-x86_64-live-desktop-0.1.5.iso` and not an older upload.

Version `0.1.5` starts XFCE through the `julios-desktop` OpenRC service, uses the JuliOS wallpaper by default, and keeps `julios/julios` as the live login.

The boot config intentionally leaves Alpine's overlay autodetection enabled. Do not add this old broken parameter:

```text
apkovl=/media/cdrom/julios.apkovl.tar.gz
```
