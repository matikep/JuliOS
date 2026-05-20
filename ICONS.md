# JuliOS Icon Inventory

JuliOS uses `Papirus-Dark` as the default icon theme in the build script. The graphical image also keeps package icons provided by Alpine packages such as `xfce4`, `xfce4-terminal`, `adwaita-icon-theme`, and `firefox`.

## Current Editable Assets

```text
wallpaper.png
```

There are no custom JuliOS icons yet in the editable project tree.

## Current Application Launchers

These are the launchers expected in the graphical system and the icon names they request:

| Launcher | Display name | Icon key |
| --- | --- | --- |
| `firefox.desktop` | Firefox | `firefox` |
| `xfce4-terminal.desktop` | Xfce Terminal | `org.xfce.terminal` |
| `xfce4-terminal-emulator.desktop` | Terminal Emulator | `org.xfce.terminalemulator` |
| `thunar.desktop` | Thunar File Manager | `org.xfce.thunar` |
| `xfce4-file-manager.desktop` | File Manager | `org.xfce.filemanager` |
| `xfce4-appfinder.desktop` | Application Finder | `org.xfce.appfinder` |
| `xfce4-run.desktop` | Run Program | `org.xfce.appfinder` |
| `xfce4-web-browser.desktop` | Web Browser | `org.xfce.webbrowser` |
| `xfce-settings-manager.desktop` | Settings Manager | `org.xfce.settings.manager` |
| `xfce-ui-settings.desktop` | Appearance | `org.xfce.settings.appearance` |
| `xfce-display-settings.desktop` | Display | `org.xfce.settings.display` |
| `xfce-keyboard-settings.desktop` | Keyboard | `org.xfce.settings.keyboard` |
| `xfce-mouse-settings.desktop` | Mouse and Touchpad | `org.xfce.settings.mouse` |
| `xfce-backdrop-settings.desktop` | Desktop | `org.xfce.xfdesktop` |
| `xfce-wm-settings.desktop` | Window Manager | `org.xfce.xfwm4` |
| `xfce-wmtweaks-settings.desktop` | Window Manager Tweaks | `org.xfce.xfwm4-tweaks` |
| `xfce-workspaces-settings.desktop` | Workspaces | `org.xfce.workspaces` |
| `xfce4-about.desktop` | About Xfce | `org.xfce.about` |
| `xfce4-session-logout.desktop` | Log Out | `xfsm-logout` |
| `xfce4-power-manager-settings.desktop` | Power Manager | `org.xfce.powermanager` |
| `xfce4-settings-editor.desktop` | Settings Editor | `org.xfce.settings.editor` |
| `xfce4-mime-settings.desktop` | Default Applications | `org.xfce.settings.default-applications` |
| `xfce4-mail-reader.desktop` | Mail Reader | `org.xfce.mailreader` |
| `panel-preferences.desktop` | Panel | `org.xfce.panel` |
| `panel-desktop-handler.desktop` | Create Launcher on the panel | `application-x-executable` |
| `thunar-settings.desktop` | File Manager Settings | `org.xfce.thunar` |
| `thunar-bulk-rename.desktop` | Bulk Rename | `org.xfce.thunar` |
| `thunar-volman-settings.desktop` | Removable Drives and Media | `org.xfce.volman` |
| `gcr-prompter.desktop` | Access Prompt | `security-medium` |
| `gcr-viewer.desktop` | View file | none |

## Existing Icon Themes From Packages

The package-provided themes are:

```text
Adwaita
hicolor
Papirus
Papirus-Dark
Papirus-Light
```

Common size folders include:

```text
16x16
22x22
24x24
32x32
48x48
64x64
96x96
128x128
192x192
256x256
384x384
512x512
scalable
symbolic
```

## Recommended Custom JuliOS Icons

To make JuliOS feel less like stock XFCE, start with these:

```text
julios-logo.svg
julios-terminal.svg
julios-files.svg
julios-browser.svg
julios-dashboard.svg
julios-vite.svg
julios-settings.svg
julios-logout.svg
```

Preferred format: SVG.

Good fallback format: PNG at 256x256 or 512x512.

Suggested delivery folder:

```text
assets/icons/
```

After the assets exist, the build can install them into:

```text
rootfs/usr/share/icons/julios/
rootfs/usr/share/pixmaps/
rootfs/usr/share/applications/
```
