# Sample Output

```text
CapsLock Indicator Doctor status
macOS: 15.x
Preference file: /Library/Preferences/FeatureFlags/UIKit.plist
Preference file state: present
Known key: redesigned_text_cursor:Enabled
Observed value: true
Mode: read-only status check
Note: behavior can vary by macOS release and may require sudo plus reboot/logout.
```

```text
Dry-run only. No changes made.

Intended disable command sequence:
  sudo mkdir -p "/Library/Preferences/FeatureFlags"
  sudo cp "/Library/Preferences/FeatureFlags/UIKit.plist" "$HOME/.capslock-indicator-doctor/backups/UIKit.plist.<timestamp>.bak"  # if file exists
  sudo /usr/libexec/PlistBuddy -c 'Set :redesigned_text_cursor:Enabled false' "/Library/Preferences/FeatureFlags/UIKit.plist" || sudo /usr/libexec/PlistBuddy -c 'Add :redesigned_text_cursor:Enabled bool false' "/Library/Preferences/FeatureFlags/UIKit.plist"

Undo options:
  - run apply-enable/apply-disable with the opposite value after dry-run review, or
  - restore the timestamped backup with restore-plan.
```
