# Demo Transcript

Captured locally with private paths sanitized.

```text
$ zsh capslock-indicator-doctor.zsh --version
capslock-indicator-doctor 0.1.2-private-mvp

$ zsh capslock-indicator-doctor.zsh status
CapsLock Indicator Doctor status
macOS: 26.5
Preference file: /Library/Preferences/FeatureFlags/UIKit.plist
Preference file state: missing
Known key: redesigned_text_cursor:Enabled
Observed value: plist-missing
Mode: read-only status check
Note: behavior can vary by macOS release and may require sudo plus reboot/logout.

$ zsh capslock-indicator-doctor.zsh apply-disable --dry-run
Dry-run only. No changes made.

Intended disable command sequence:
  mkdir -p "<home>/.capslock-indicator-doctor/backups"
  sudo mkdir -p "/Library/Preferences/FeatureFlags"
  sudo cp "/Library/Preferences/FeatureFlags/UIKit.plist" "<home>/.capslock-indicator-doctor/backups/UIKit.plist.<timestamp>.bak"  # if file exists
  sudo /usr/libexec/PlistBuddy -c 'Set :redesigned_text_cursor:Enabled false' "/Library/Preferences/FeatureFlags/UIKit.plist" || sudo /usr/libexec/PlistBuddy -c 'Add :redesigned_text_cursor:Enabled bool false' "/Library/Preferences/FeatureFlags/UIKit.plist"

Undo options:
  - run apply-enable/apply-disable with the opposite value after dry-run review, or
  - restore the timestamped backup with restore-plan.

$ zsh capslock-indicator-doctor.zsh apply-disable
Refusing to change system UI preference without explicit guard flag.
Run with --dry-run first.
```
