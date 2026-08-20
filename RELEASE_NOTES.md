# CapsLock Indicator Doctor 0.1.2

Initial public release of the cautious macOS Caps Lock / text insertion indicator helper.

Highlights:

- read-only `status`, `plan-*`, and `backup-plan` commands;
- dry-run-first preference change plans;
- explicit long confirmation flag before a guarded change;
- target-symlink refusal and managed-backup path checks;
- no telemetry, background service, automatic reboot, or automatic logout;
- macOS and Linux CI coverage for the non-mutating test and privacy gates.

Limitations:

- The underlying preference is undocumented and may change between macOS releases.
- A guarded apply may require `sudo` and a manual reboot or logout/login.
- Linux CI validates parsing and safety behavior only; the utility itself targets macOS.