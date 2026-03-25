# Lenovo Conservation Mode KDE Widget (Plasmoid)

## Note: This project is fully vibecoded. In no way does it reflect my engineering taste. (It works fine though)

This repository provides a secure toggle for Lenovo conservation mode using:

- sysfs node: `/sys/bus/platform/drivers/ideapad_acpi/VPC2004:00/conservation_mode`
- a root helper for read/write
- a Polkit policy/rule for one specific user
- a real KDE Plasma widget package (`.plasmoid`) installable via **Install Widget from File**

## Why this approach

Writing to the sysfs node needs root privileges. Instead of broad `sudo` access, this setup grants passwordless permission only for the dedicated conservation-mode helper and only for the user you choose.

## Install privileged backend (one-time)

Run once as root:

```bash
sudo ./install.sh --user <your-linux-username>
```

This installs:

- `/usr/local/libexec/lenovo-conservation-mode-helper`
- `/usr/local/bin/lenovo-conservation-mode`
- Polkit policy and user-scoped passwordless rule for the helper

## Build widget file for "Install Widget from File"

```bash
./build-widget.sh
```

This creates:

- `./lenovo-conservation-mode-widget.plasmoid`

## Install widget in Plasma

1. Right-click panel near battery area.
2. Choose **Add Widgets**.
3. Click **Install Widget from File...**.
4. Pick `lenovo-conservation-mode-widget.plasmoid`.
5. Add **Lenovo Conservation Mode** widget to panel and place it near battery.

## Command usage (optional CLI)

After install, as your normal user:

```bash
lenovo-conservation-mode status
lenovo-conservation-mode on
lenovo-conservation-mode off
lenovo-conservation-mode toggle
```

Expected status output is `on` or `off`.

## Remove old app-launcher setup (from previous version)

If you already installed the previous launcher-style version, remove it now:

```bash
sudo ./uninstall.sh --user <your-linux-username>
```

Then remove any old pinned launcher from panel/task manager manually (if still visible).

## Uninstall current widget-based setup completely

```bash
sudo ./uninstall.sh --user <your-linux-username>
```

What it removes:

- helper + wrapper binaries
- Polkit action + rule
- old launcher desktop file
- local installed plasmoid directory (`~/.local/share/plasma/plasmoids/org.lenovo.conservationmode`)

Also remove the widget instance from panel:

1. Right-click the widget on panel.
2. Choose **Remove Lenovo Conservation Mode** (or similar label).

If Plasma still shows old widget cache, restart shell:

```bash
kquitapp6 plasmashell && kstart6 plasmashell
```

## Security notes

- Helper path: `/usr/local/libexec/lenovo-conservation-mode-helper`
- User command: `/usr/local/bin/lenovo-conservation-mode`
- Polkit action: `/usr/share/polkit-1/actions/org.lenovo.conservationmode.policy`
- Polkit rule: `/etc/polkit-1/rules.d/49-lenovo-conservation-mode.rules`

Only the configured user is approved passwordlessly, and only for this helper path.
