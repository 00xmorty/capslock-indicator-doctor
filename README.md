# CapsLock Indicator Doctor

A cautious macOS helper for understanding the Caps Lock / text insertion indicator behavior introduced in recent macOS releases.

Version: 0.1.2.

## Quick start

Requires macOS and `zsh` (included with macOS).

```sh
git clone https://github.com/00xmorty/capslock-indicator-doctor.git
cd capslock-indicator-doctor
zsh capslock-indicator-doctor.zsh status
```

To run the non-mutating test suite:

```sh
make test
```

## What it does

CapsLock Indicator Doctor is intentionally conservative:

- reports the macOS version and whether the UIKit FeatureFlags preference file exists;
- explains the known preference-based toggle path without changing it by default;
- generates dry-run-first action plans for disable/enable/restore review;
- creates backup/undo guidance before any future mutation command is used;
- only generates restore plans for existing, non-symlink `.bak` files in its managed backup directory;
- refuses guarded preference changes when the target plist is a symbolic link;
- keeps its managed backup directory private with owner-only permissions;
- makes sudo, reboot, and macOS-version variability explicit.

## What it does not do by default

- It does not run `sudo` automatically.
- It does not edit `/Library/Preferences/FeatureFlags/UIKit.plist` unless a user deliberately runs an explicit `apply-*` command.
- It does not reboot, log out, kill UI services, install daemons, phone home, collect analytics, or upload anything.
- It does not promise that the preference works on every macOS version.

## Usage

```sh
zsh capslock-indicator-doctor.zsh help
zsh capslock-indicator-doctor.zsh status
zsh capslock-indicator-doctor.zsh plan-disable
zsh capslock-indicator-doctor.zsh plan-enable
zsh capslock-indicator-doctor.zsh backup-plan
zsh capslock-indicator-doctor.zsh restore-plan "$HOME/.capslock-indicator-doctor/backups/UIKit.plist.<timestamp>.bak"
```

Mutation commands are intentionally separate and guarded:

```sh
# first inspect the exact commands; no changes happen
zsh capslock-indicator-doctor.zsh apply-disable --dry-run
zsh capslock-indicator-doctor.zsh apply-enable --dry-run

# only after review, run the explicit apply command yourself
zsh capslock-indicator-doctor.zsh apply-disable --i-understand-this-changes-system-ui
zsh capslock-indicator-doctor.zsh apply-enable --i-understand-this-changes-system-ui
```

## Important limitations

This relies on macOS preference behavior that Apple can change. On some macOS versions, the preference may require administrator privileges, may require reboot/logout, may not work, or may behave differently after system updates.

If this is a work-managed Mac, do not change system UI preferences without checking your admin/IT policy.

## Public safety promise

CapsLock Indicator Doctor is a toggle assistant, not a remover. Its default path is read-only, dry-run-first, and reversible. The project has no telemetry and makes no network requests.
