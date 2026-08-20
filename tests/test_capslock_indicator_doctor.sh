#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLI="$ROOT_DIR/products/capslock-indicator-doctor/capslock-indicator-doctor.zsh"
if [[ ! -f "$CLI" && -f "$ROOT_DIR/capslock-indicator-doctor.zsh" ]]; then
  CLI="$ROOT_DIR/capslock-indicator-doctor.zsh"
fi

if [[ ! -f "$CLI" ]]; then
  echo "missing CLI: $CLI" >&2
  exit 1
fi

zsh -n "$CLI"

version_output="$(zsh "$CLI" --version)"
[[ "$version_output" == "capslock-indicator-doctor 0.1.2" ]]

help_output="$(zsh "$CLI" help)"
[[ "$help_output" == *"Default commands are read-only"* ]]
[[ "$help_output" == *"Apply commands require an explicit long flag"* ]]
[[ "$help_output" == *"apply-disable --dry-run"* ]]

status_output="$(zsh "$CLI" status)"
[[ "$status_output" == *"CapsLock Indicator Doctor status"* ]]
[[ "$status_output" == *"Mode: read-only status check"* ]]
[[ "$status_output" == *"Known key: redesigned_text_cursor:Enabled"* ]]

dry_run_output="$(zsh "$CLI" apply-disable --dry-run)"
[[ "$dry_run_output" == *"Dry-run only. No changes made."* ]]
[[ "$dry_run_output" == *"mkdir -p"*".capslock-indicator-doctor/backups"* ]]
[[ "$dry_run_output" == *"refuse if"*"symbolic link"* ]]
[[ "$dry_run_output" == *"umask 077"* ]]
[[ "$dry_run_output" == *"chmod 700"* ]]
[[ "$dry_run_output" == *"sudo /usr/libexec/PlistBuddy"* ]]
[[ "$dry_run_output" == *"Expected limitation"* ]]

set +e
refusal_output="$(zsh "$CLI" apply-disable 2>&1)"
refusal_status=$?
set -e
[[ "$refusal_status" -eq 2 ]]
[[ "$refusal_output" == *"Refusing to change system UI preference without explicit guard flag"* ]]

symlink_cli="$(mktemp)"
cp "$CLI" "$symlink_cli"
symlink_target="$(mktemp -d)/UIKit.plist"
ln -s /tmp/capslock-doctor-test-target "$symlink_target"
python3 - "$symlink_cli" "$symlink_target" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
target = sys.argv[2]
text = path.read_text()
text = text.replace('PLIST="/Library/Preferences/FeatureFlags/UIKit.plist"', f'PLIST="{target}"', 1)
path.write_text(text)
PY
set +e
symlink_refusal_output="$(zsh "$symlink_cli" apply-disable --i-understand-this-changes-system-ui 2>&1)"
symlink_refusal_status=$?
set -e
rm -f "$symlink_cli" "$symlink_target"
[[ "$symlink_refusal_status" -eq 2 ]]
[[ "$symlink_refusal_output" == *"Refusing to change system UI preference through a symbolic link"* ]]

restore_missing_output="$(zsh "$CLI" restore-plan 2>&1 || true)"
[[ "$restore_missing_output" == *"restore-plan requires a backup file path"* ]]

temp_home="$(mktemp -d)"
trap 'rm -rf "$temp_home"' EXIT
managed_backup="$temp_home/.capslock-indicator-doctor/backups/UIKit.plist.test.bak"
mkdir -p "$(dirname "$managed_backup")"
printf 'test backup\n' > "$managed_backup"

restore_output="$(HOME="$temp_home" zsh "$CLI" restore-plan "$managed_backup")"
[[ "$restore_output" == *"Restore plan for backup"* ]]
[[ "$restore_output" == *"sudo cp"* ]]

set +e
outside_restore_output="$(HOME="$temp_home" zsh "$CLI" restore-plan "$temp_home/outside.bak" 2>&1)"
outside_restore_status=$?
set -e
[[ "$outside_restore_status" -eq 2 ]]
[[ "$outside_restore_output" == *"backup must be an existing regular"* ]]

printf 'outside backup\n' > "$temp_home/outside.bak"
set +e
traversal_restore_output="$(HOME="$temp_home" zsh "$CLI" restore-plan "$temp_home/.capslock-indicator-doctor/backups/../../outside.bak" 2>&1)"
traversal_restore_status=$?
set -e
[[ "$traversal_restore_status" -eq 2 ]]
[[ "$traversal_restore_output" == *"backup must be a managed .bak file"* ]]

echo "ok capslock-indicator-doctor smoke"
