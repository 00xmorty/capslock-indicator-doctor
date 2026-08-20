#!/usr/bin/env zsh
set -euo pipefail

VERSION="0.1.2"
PLIST="/Library/Preferences/FeatureFlags/UIKit.plist"
BACKUP_DIR="${HOME}/.capslock-indicator-doctor/backups"
SW_VERS="/usr/bin/sw_vers"
PLISTBUDDY="/usr/libexec/PlistBuddy"
DATE_BIN="/bin/date"
MKDIR="/bin/mkdir"
CP="/bin/cp"
CHMOD="/bin/chmod"

print_help() {
  /bin/cat <<'HELP'
CapsLock Indicator Doctor

Usage:
  capslock-indicator-doctor.zsh help
  capslock-indicator-doctor.zsh --version
  capslock-indicator-doctor.zsh status
  capslock-indicator-doctor.zsh plan-disable
  capslock-indicator-doctor.zsh plan-enable
  capslock-indicator-doctor.zsh backup-plan
  capslock-indicator-doctor.zsh apply-disable --dry-run
  capslock-indicator-doctor.zsh apply-enable --dry-run
  capslock-indicator-doctor.zsh restore-plan <backup-file>

Guarded mutation commands:
  capslock-indicator-doctor.zsh apply-disable --i-understand-this-changes-system-ui
  capslock-indicator-doctor.zsh apply-enable --i-understand-this-changes-system-ui

Safety:
  Default commands are read-only.
  Apply commands require an explicit long flag.
  Dry-run shows the exact intended command before any change.
  System behavior may vary by macOS version and may require sudo + reboot/logout.
HELP
}

print_version() {
  print -r -- "capslock-indicator-doctor ${VERSION}"
}

macos_version() {
  if [[ -x "$SW_VERS" ]]; then
    "$SW_VERS" -productVersion 2>/dev/null || print -r -- "unknown"
  else
    print -r -- "unknown"
  fi
}

plist_value() {
  if [[ -L "$PLIST" ]]; then
    print -r -- "refused-symlink"
  elif [[ -f "$PLIST" && -x "$PLISTBUDDY" ]]; then
    "$PLISTBUDDY" -c 'Print :redesigned_text_cursor:Enabled' "$PLIST" 2>/dev/null || print -r -- "unset-or-unreadable"
  elif [[ -f "$PLIST" ]]; then
    print -r -- "present-but-plistbuddy-missing"
  else
    print -r -- "plist-missing"
  fi
}

print_status() {
  print -r -- "CapsLock Indicator Doctor status"
  print -r -- "macOS: $(macos_version)"
  print -r -- "Preference file: $PLIST"
  if [[ -L "$PLIST" ]]; then
    print -r -- "Preference file state: refused-symlink"
  elif [[ -f "$PLIST" ]]; then
    print -r -- "Preference file state: present"
  else
    print -r -- "Preference file state: missing"
  fi
  print -r -- "Known key: redesigned_text_cursor:Enabled"
  print -r -- "Observed value: $(plist_value)"
  print -r -- "Mode: read-only status check"
  print -r -- "Note: behavior can vary by macOS release and may require sudo plus reboot/logout."
}

print_backup_plan() {
  /bin/cat <<PLAN
Backup plan before any future change:
  1. Create backup directory:
     mkdir -p "$BACKUP_DIR"
  2. If the preference file exists, copy it with a timestamp:
     sudo cp "$PLIST" "$BACKUP_DIR/UIKit.plist.$(timestamp).bak"
  3. Keep the backup path for restore-plan.

If the file does not exist, record that state. Undo then means removing the newly-created file or restoring the previous backup, depending on what changed.
PLAN
}

timestamp() {
  if [[ -x "$DATE_BIN" ]]; then
    "$DATE_BIN" -u '+%Y%m%dT%H%M%SZ'
  else
    print -r -- "timestamp"
  fi
}

print_plan_disable() {
  /bin/cat <<PLAN
Disable plan (dry-run-first):
  1. Run: zsh capslock-indicator-doctor.zsh status
  2. Run: zsh capslock-indicator-doctor.zsh backup-plan
  3. Run: zsh capslock-indicator-doctor.zsh apply-disable --dry-run
  4. If you accept the risk, run the explicit apply command yourself.
  5. Reboot or log out/in if the UI does not update immediately.

Limitations:
  This preference may require sudo, may not work on every macOS version, and may be reset by macOS updates.
PLAN
}

print_plan_enable() {
  /bin/cat <<PLAN
Enable/restore plan (dry-run-first):
  1. Run: zsh capslock-indicator-doctor.zsh status
  2. Run: zsh capslock-indicator-doctor.zsh backup-plan
  3. Run: zsh capslock-indicator-doctor.zsh apply-enable --dry-run
  4. If you accept the risk, run the explicit apply command yourself.
  5. Reboot or log out/in if the UI does not update immediately.

Alternative:
  Use restore-plan with a known backup file if you want to restore the exact previous plist.
PLAN
}

print_restore_plan() {
  local backup_file="${1:-}"
  if [[ -z "$backup_file" ]]; then
    print -u2 -r -- "restore-plan requires a backup file path"
    return 2
  fi
  if [[ ! -f "$backup_file" || -L "$backup_file" ]]; then
    print -u2 -r -- "Refusing restore plan: backup must be an existing regular, non-symlink file"
    return 2
  fi
  local resolved_backup="${backup_file:A}"
  local resolved_dir="${BACKUP_DIR:A}"
  if [[ "$resolved_backup" != "$resolved_dir/"*.bak ]]; then
    print -u2 -r -- "Refusing restore plan: backup must be a managed .bak file under $BACKUP_DIR"
    return 2
  fi
  /bin/cat <<PLAN
Restore plan for backup:
  $resolved_backup

Dry-run command to inspect manually:
  sudo cp "$resolved_backup" "$PLIST"

After restore:
  reboot or log out/in if the UI does not update immediately.
PLAN
}

print_apply_commands() {
  local desired="$1"
  local label="$2"
  /bin/cat <<CMD
Dry-run only. No changes made.

Intended $label command sequence:
  refuse if "$PLIST" is a symbolic link
  umask 077
  mkdir -p "$BACKUP_DIR"
  chmod 700 "$BACKUP_DIR"
  sudo mkdir -p "$(dirname "$PLIST")"
  sudo cp "$PLIST" "$BACKUP_DIR/UIKit.plist.$(timestamp).bak"  # if file exists
  sudo /usr/libexec/PlistBuddy -c 'Set :redesigned_text_cursor:Enabled $desired' "$PLIST" || sudo /usr/libexec/PlistBuddy -c 'Add :redesigned_text_cursor:Enabled bool $desired' "$PLIST"

Undo options:
  - run apply-enable/apply-disable with the opposite value after dry-run review, or
  - restore the timestamped backup with restore-plan.

Expected limitation:
  A reboot or logout/login may be required; macOS updates may change this behavior.
CMD
}

guarded_apply() {
  local desired="$1"
  local label="$2"
  local guard="${3:-}"
  if [[ "$guard" == "--dry-run" ]]; then
    print_apply_commands "$desired" "$label"
    return 0
  fi
  if [[ "$guard" != "--i-understand-this-changes-system-ui" ]]; then
    print -u2 -r -- "Refusing to change system UI preference without explicit guard flag."
    print -u2 -r -- "Run with --dry-run first."
    return 2
  fi

  if [[ -L "$PLIST" ]]; then
    print -u2 -r -- "Refusing to change system UI preference through a symbolic link: $PLIST"
    return 2
  fi

  umask 077
  print -r -- "Creating backup directory: $BACKUP_DIR"
  "$MKDIR" -p "$BACKUP_DIR"
  "$CHMOD" 700 "$BACKUP_DIR"
  if [[ -f "$PLIST" ]]; then
    local backup_file="$BACKUP_DIR/UIKit.plist.$(timestamp).bak"
    print -r -- "Backing up existing preference to: $backup_file"
    sudo "$CP" "$PLIST" "$backup_file"
  else
    print -r -- "No existing preference file found; undo may require removing the newly-created file or applying the opposite value."
  fi

  print -r -- "Applying $label preference. You may be prompted for sudo."
  sudo "$MKDIR" -p "$(dirname "$PLIST")"
  sudo "$PLISTBUDDY" -c "Set :redesigned_text_cursor:Enabled $desired" "$PLIST" 2>/dev/null \
    || sudo "$PLISTBUDDY" -c "Add :redesigned_text_cursor:Enabled bool $desired" "$PLIST"
  print -r -- "Done. Reboot or log out/in if the UI does not update immediately."
}

main() {
  local command_name="${1:-help}"
  case "$command_name" in
    help|-h|--help) print_help ;;
    --version|version) print_version ;;
    status) print_status ;;
    plan-disable) print_plan_disable ;;
    plan-enable) print_plan_enable ;;
    backup-plan) print_backup_plan ;;
    restore-plan) print_restore_plan "${2:-}" ;;
    apply-disable) guarded_apply false "disable" "${2:-}" ;;
    apply-enable) guarded_apply true "enable" "${2:-}" ;;
    *)
      print -u2 -r -- "Unknown command: $command_name"
      print -u2 -r -- "Run: capslock-indicator-doctor.zsh help"
      return 2
      ;;
  esac
}

main "$@"
