# Safety Policy

CapsLock Indicator Doctor touches macOS system UI preference territory, so safety defaults are strict.

## Allowed

- Read-only status checks.
- Dry-run plans that print commands without changing state.
- Explicit, user-run apply commands protected by a long confirmation flag.
- Backup creation before a guarded mutation.
- Clear undo and restore guidance.

## Not allowed

- Silent preference edits.
- Automatic sudo prompts from default commands.
- Automatic reboot/logout/killall behavior.
- Remote telemetry, analytics, uploads, or external posting.
- Claims that the preference is guaranteed across all macOS versions.

## Mutation guard

Any command that changes `/Library/Preferences/FeatureFlags/UIKit.plist` must:

1. have a dry-run mode;
2. require an explicit user command;
3. create or explain a backup/undo path;
4. state that sudo and reboot/logout may be required;
5. remain reversible where the current system state allows it.
