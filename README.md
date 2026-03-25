# Lenovo Conservation Mode Toggle for KDE Plasma

This repository provides a secure toggle for Lenovo conservation mode using:

- sysfs node: `/sys/bus/platform/drivers/ideapad_acpi/VPC2004:00/conservation_mode`
- a root helper for read/write
- a Polkit policy/rule for one specific user
- a desktop launcher that you can pin to KDE panel/dock

## Why this approach

Writing to the sysfs node needs root privileges. Instead of broad `sudo` access, this setup grants passwordless permission only for the dedicated conservation-mode helper and only for the user you choose.

## Install

Run once as root:

```bash
sudo ./install.sh --user <your-linux-username>
```

Optional (if launcher should be installed for a different desktop user):

```bash
sudo ./install.sh --user <allowed-user> --desktop-user <desktop-user>
```

## Command usage

After install, as your normal user:

```bash
lenovo-conservation-mode status
lenovo-conservation-mode on
lenovo-conservation-mode off
lenovo-conservation-mode toggle
```

Expected status output is `on` or `off`.

## KDE Plasma dock/panel button

The installer creates:

- `~/.local/share/applications/lenovo-conservation-mode-toggle.desktop`

To add to panel/dock:

1. Open KDE app launcher and find **Lenovo Conservation Mode Toggle**.
2. Right-click it.
3. Choose **Add to Panel** or **Pin to Task Manager** (wording depends on your Plasma setup).

Clicking it toggles conservation mode and shows a desktop notification.

## Security notes

- Helper path: `/usr/local/libexec/lenovo-conservation-mode-helper`
- User command: `/usr/local/bin/lenovo-conservation-mode`
- Polkit action: `/usr/share/polkit-1/actions/org.lenovo.conservationmode.policy`
- Polkit rule: `/etc/polkit-1/rules.d/49-lenovo-conservation-mode.rules`

Only the configured user is approved passwordlessly, and only for this helper.
